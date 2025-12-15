-- This line loads the custom header
filein (RsConfigGetWildWestDir() + "script/3dsMax/_config_files/Wildwest_header.ms")

fn amb_addNamespace = (
	namespace = (filterstring $.name ":")[1]
	controllerList = ($*Ambient_UI/...* as array)
	for i in controllerList do (
		if i.name != (namespace+":Ambient_UI") then (
			if (filterstring i.name ":")[1] != namespace then (
				lName = i.name
				i.name = namespace + ":" + lName
			)
			else (
				lName = (filterstring i.name ":")[2]
				i.name = lName as string
			)
		)
	)
)

fn amb_fixUIPos = (
	controllerList = ($*Ambient_UI/...* as array)
	for i in controllerList do (
		if (substring i.name 1 5) != "CTRL_" do (
			if (substring i.name 1 9) != "TEMPLATE_" do (			
				i.pos.controller = Position_XYZ ()
				newName = "TEMPLATE_" + i.name
				i.pos = execute("$"+newName+".pos")
			)
		)
	)
	controllerList = ($Template*/...* as array)
	delete controllerList
)


fn amb_fixMovieplane = (
/****************************************************************************************/
-- Title: fix Movie Plane (MAX PAYNE 3)
-- Version: 1.1
-- Author: Thanh Phan, 2011
-- Tooltip:
--
-- Resizes, scales, rotates and repositions the movieplane to comply with max payne 3.
-- Creates a layer and moves the movieplane onto that new layer.
--
/****************************************************************************************/
	
	
	
	-- MoviePlane attributes (MAX PAYNE 3):
	IM_MoviePlane = $FacewareMoviePlane*
	if IM_MoviePlane.count == 1 then (
		select IM_MoviePlane
		temp_Ratio = $.length/$.width
		-- the 4 possible values are: .666  .75   1.333 1.5
		-- 480x720, 480x640, 640x480, 720x480
		clearSelection()
		
		
		headJointPosX = ($SKEL_Head.pos.x + -.2)
		headJointPosY = ($SKEL_Head.pos.y - 0.05)
		headJointPosZ = ($SKEL_Head.pos.z + 0.03)
		
		if temp_Ratio <= .7 then (
			IM_MoviePlane.width = 0.267
			IM_MoviePlane.length = 0.2
			IM_MoviePlane.pos = [headJointPosX,headJointPosY,headJointPosZ]
		)
		else if temp_Ratio > .7 and temp_Ratio < 1.0 then (
			IM_MoviePlane.width = 0.2
			IM_MoviePlane.length = 0.267
			IM_MoviePlane.pos = [headJointPosX,headJointPosY,headJointPosZ]
		)
		else if temp_Ratio >= 1.0 and temp_Ratio < 1.35 then (
			IM_MoviePlane.width = 0.2
			IM_MoviePlane.length = 0.377
			IM_MoviePlane.pos = [headJointPosX,headJointPosY,headJointPosZ]
		)
		else if temp_Ratio >= 1.35 then (
			IM_MoviePlane.width = 0.377
			IM_MoviePlane.length = 0.2
			IM_MoviePlane.pos = [headJointPosX,headJointPosY,headJointPosZ]
		)
		
		
		
		IM_MoviePlane.scale = [1,1,1]
		IM_MoviePlane.rotation.x_rotation = 90
		IM_MoviePlane.rotation.y_rotation = 0
		IM_MoviePlane.rotation.z_rotation = 10
		IM_MoviePlane_LayerName = "MoviePlane_Layer"
		
		-- Deletes animation keys from MoviePlane
		deleteKeys IM_MoviePlane

		-- If a layer for the movieplane does not exist, create it.
		if ( LayerManager.getLayerFromName IM_MoviePlane_LayerName == undefined ) then (
			layer1 = LayerManager.newLayerFromName IM_MoviePlane_LayerName
		)
		
		-- Select and place movieplanes into the movieplane layer.
		select IM_MoviePlane
		for obj in selection do (
			layer1 = LayerManager.getLayerFromName IM_MoviePlane_LayerName
			layer1.addNode obj
		)
	)
	else (
		if IM_MoviePlane.count == 0 then (
			messagebox "There is no compatible movieplane.\n\nPlease use this button to fix the movieplane outputted from the retargeter only.\nCompatible movieplanes are named: $FacewareMoviePlane*"
		)
		else (
			messagebox "There are too many movieplanes in the scene."
		)
	)
)

fn amb_setupViewport = (
	
	viewport.setLayout #layout_3vl
	
	
	
	
	
	
	
	viewport.activeViewport = 1
	camera_name = "ambCam_Front"
	if (execute("$" + camera_name )) != undefined do ( delete( execute("$" + camera_name )))
	
	-- Create Camera
	newCamera = freeCamera()
	newCamera.name = camera_name
	newCamera.clipManually = true
	newCamera.nearclip = 0
	
	rotate newCamera (eulerangles 90 0 0)
	headJointPosX = ($SKEL_Head.pos.x + 0)
	headJointPosY = ($SKEL_Head.pos.y - .60)
	headJointPosZ = ($SKEL_Head.pos.z + .020)
	rotate newCamera (eulerangles 0 0 10)
	newCamera.pos = [headJointPosX,headJointPosY,headJointPosZ]
		
	viewport.setCamera newCamera
	viewport.SetTransparencyLevel 2
	if viewport.isWire() then ( actionMan.executeAction 0 "272" )
	setTransformLockFlags newCamera #all
	deletekeys newCamera
	if $AMBIENT_CAMERAS != undefined then (
		newCamera.parent = $AMBIENT_CAMERAS
	)
	else (
		dummyObj = dummy()
		dummyObj.name = "AMBIENT_CAMERAS"
		newCamera.parent = dummyObj
	)
	
	-- Gets layer or adds new one (Components)
	if LayerManager.getLayerFromName "FACIALUI_Cameras" == undefined then (
		layer1 = LayerManager.newLayerFromName "FACIALUI_Cameras"
	)
	else (
		layer1 = LayerManager.getLayerFromName "FACIALUI_Cameras"
	)
	
	-- Adds camera to layer
	layer1.addNode newCamera
	
	
	
	
	
	
	
	
	
	
	viewport.activeViewport = 2
	camera_name = "ambCam_Side"
	if (execute("$" + camera_name )) != undefined do ( delete( execute("$" + camera_name )))
	
	-- Create Camera
	newCamera = freeCamera()
	newCamera.name = camera_name
	newCamera.clipManually = true
	newCamera.nearclip = 0
		
	rotate newCamera (eulerangles 90 0 0)
	headJointPosX = ($SKEL_Head.pos.x + .35)
	headJointPosY = ($SKEL_Head.pos.y - .55)
	headJointPosZ = ($SKEL_Head.pos.z +.010)
	rotate newCamera (eulerangles 0 0 40)
	newCamera.pos = [headJointPosX,headJointPosY,headJointPosZ]
	
	viewport.setCamera newCamera
	viewport.SetTransparencyLevel 2
	if viewport.isWire() then ( actionMan.executeAction 0 "272" )
	setTransformLockFlags newCamera #all
	deletekeys newCamera
	if $AMBIENT_CAMERAS != undefined then (
		newCamera.parent = $AMBIENT_CAMERAS
	)
	else (
		dummyObj = dummy()
		dummyObj.name = "AMBIENT_CAMERAS"
		newCamera.parent = dummyObj
	)
	
	-- Gets layer or adds new one (Components)
	if LayerManager.getLayerFromName "FACIALUI_Cameras" == undefined then (
		layer1 = LayerManager.newLayerFromName "FACIALUI_Cameras"
	)
	else (
		layer1 = LayerManager.getLayerFromName "FACIALUI_Cameras"
	)
	
	-- Adds camera to layer
	layer1.addNode newCamera
	
	
	
	
	-- Setup zooms
	viewport.activeViewport = 3
	viewport.setType #view_front
	if ($*CTRL_Tongue_In_Out != undefined) then (select (($*RECT_Jaw as array)+($*Ambient_UI as array)))
	actionMan.executeAction 0 "311"
	actionMan.executeAction 0 "311"
	if viewport.isWire() then ( actionMan.executeAction 0 "272" )
	clearSelection()
	
	-- Setup Display settings
	hideByCategory.geometry = false
	hideByCategory.shapes = false
	hideByCategory.lights = true
	hideByCategory.helpers = true
	hideByCategory.spacewarps = true
	hideByCategory.particles = true
	hideByCategory.bones = true
	hideByCategory.cameras = true
	
	
	-- Turn on Auto Key
	animButtonState = true

)


fn amb_setupGUI = (
	
	tempLayer = LayerManager.getLayerFromName "FacialUI_Controls"
	tempLayer.isHidden = false
	tempLayer.isFrozen = false
	
	tempLayer = LayerManager.getLayerFromName "FacialUI_Visuals"
	tempLayer.isHidden = false
	tempLayer.isFrozen = true
	
	$mover.isHidden = true

)


fn amb_exportFBX = (
	select ($*Ambient_UI...* as array)
	FbxExporterSetParam "Animation" true
	FbxExporterSetParam "EmbedTextures" false
	FbxExporterSetParam "Preserveinstances" false
	FbxExporterSetParam "ConvertUnit" "cm"
	FbxExporterSetParam "UpAxis" "Y"
	FbxExporterSetParam "FileVersion" "FBX201000"
	FbxExporterSetParam "ASCII" false
	FbxExporterSetParam "BakeAnimation" true
	tempFileName = substituteString (maxfilepath+maxfilename) ".max" ".fbx"
	newFileName = replace tempFileName (tempFileName.count-3) 0 "_ANIM"
	exportFile (newFileName) #noPrompt selectedOnly:true
	messageBox "Success!"
)




fn gta5_3LDelete = (
	clearselection()
	select $FacialAttrGUI...*
	selectmore $faceControls_OFF...*
	selectmore $facialRoot_C_OFF...*
	selectmore $FACIAL_facialRoot...*
	delete selection
	print "3LDelete Complete"
)

fn gta5_3LDelete2 = (
	delete $SKEL_Spine3*
	delete $SKEL_L_Clavicle...*
	delete $SKEL_R_Clavicle...*
	delete $Dummy01...*
	delete $RECT_ScaleOffset...*
	delete $TEXT_Normals...*
	delete $*uppr*
	delete $*lowr*
	delete $*feet*
	delete $*hand*
	delete $*accs*
	delete $p_eyes_*
	delete $decl_*
	deletekeys $SKEL_Neck_1...*
	print "3LDelete2 Complete"
)

fn gta5_showHide = (
	tempBoolean = selection[1].ishidden
	for i in selection do (
		if tempBoolean == true then i.ishidden = false else i.ishidden = true
	)
)

fn gta5_freeze = (
	tempFrozen = selection[1].isfrozen
	for i in selection do (
		if tempFrozen == true then i.isfrozen = false else i.isfrozen = true
	)
)

fn gta5_selectionSets = (
	--Define selection sets
	grp_mouth = #(
		$jaw_CTRL,
		$tongueMove_CTRL,
		$tongueRoll_CTRL,
		$nose_R_CTRL,
		$nose_L_CTRL,
		$tongueInOut_CTRL,
		$mouth_CTRL,
		$cheek_L_CTRL,
		$cheek_R_CTRL,
		$CIRC_closeOuterL,
		$CIRC_mouthSuckUL,
		$CIRC_narrowWide,
		$CIRC_clench,
		$CIRC_backFwd,
		$CIRC_nasolabialFurrowL,
		$CIRC_nasolabialFurrowR,
		$CIRC_funnelDL,
		$CIRC_smileL,
		$CIRC_openSmileR,
		$CIRC_openSmileL,
		$CIRC_frownR,
		$CIRC_frownL,
		$CIRC_scream,
		$CIRC_lipsNarrowWideR,
		$CIRC_lipsNarrowWideL,
		$CIRC_lipsStretchOpenR,
		$CIRC_lipsStretchOpenL,
		$CIRC_funnelUL,
		$CIRC_lipBite,
		$CIRC_chinRaiseLower,
		$CIRC_closeOuterR,
		$CIRC_suckPuffL,
		$CIRC_puckerR,
		$CIRC_puckerL,
		$CIRC_oh,
		$CIRC_funnelUR,
		$CIRC_funnelDR,
		$CIRC_mouthSuckUR,
		$CIRC_mouthSuckDR,
		$CIRC_suckPuffR,
		$CIRC_pressL,
		$CIRC_dimpleR,
		$CIRC_dimpleL,
		$CIRC_mouthSuckDL,
		$CIRC_chinRaiseUpper,
		$CIRC_chinWrinkle,
		$CIRC_smileR,
		$CIRC_rollIn,
		$CIRC_press,
		$CIRC_pressR,
		$CIRC_thinThick_F,
		$CIRC_thinThick_H,
		$CIRC_thinThick_G,
		$CIRC_thinThick_D,
		$CIRC_thinThick_B,
		$CIRC_thinThick_C,
		$CIRC_stickyLips_A,
		$CIRC_stickyLips_E,
		$lowerLip_C_CTRL,
		$lowerLip_R_CTRL,
		$lipCorner_L_CTRL,
		$lowerLip_L_CTRL,
		$upperLip_L_CTRL,
		$upperLip_C_CTRL,
		$upperLip_R_CTRL,
		$lipCorner_R_CTRL
	)

	grp_eyes = #(
		$CIRC_blinkL, 
		$CIRC_squeezeR,
		$CIRC_openCloseDL,
		$CIRC_squintInnerUR,
		$CIRC_openCloseDR,
		$CIRC_squintInnerUL,
		$CIRC_openCloseUR,
		$CIRC_squeezeL,
		$CIRC_squintInnerDR,
		$CIRC_blinkR,
		$CIRC_squintInnerDL,
		$CIRC_openCloseUL,
		$eye_L_CTRL,
		$eye_R_CTRL,
		$eye_C_CTRL,
		$eyelidUpperInner_L_CTRL,
		$eyelidLowerOuter_L_CTRL,
		$eyelidLowerInner_L_CTRL,
		$eyelidUpperInner_R_CTRL,
		$eyelidLowerInner_R_CTRL,
		$eyelidUpperOuter_R_CTRL,
		$eyelidUpperOuter_L_CTRL,
		$eyelidLowerOuter_R_CTRL
	)

	grp_brows = #(
		$innerBrow_L_CTRL,
		$outerBrow_L_CTRL,
		$innerBrow_R_CTRL,
		$outerBrow_R_CTRL
	)

	--Clear existing selection sets
	selectionSetCount = NamedSelectionSetManager.GetNamedSelSetName 0
	while selectionSetCount != undefined do (
		NamedSelectionSetManager.RemoveNamedSelSetByIndex 0
		selectionSetCount = NamedSelectionSetManager.GetNamedSelSetName 0
	)
	
	--Create selection sets from groups defined above.
	NamedSelectionSetManager.AddNewNamedSelSet grp_mouth "Mouth"
	NamedSelectionSetManager.AddNewNamedSelSet grp_eyes "Eyes"
	NamedSelectionSetManager.AddNewNamedSelSet grp_brows "Brows"
	
	Print "Facial Selection sets created!"
)

-- cycle through translation and rotation and zero out the key on the current frame.
fn gta5_zeroCtrls = (
	for i in selection do (
		-- cycles through translation
		for j = 1 to 2 do (
			-- cycles through rotation
			for k = 1 to 3 do (
				-- checks for the controller
				if i.controller[j][2][k] != undefined do (
					i.controller[j][2][k].value = 0
				)
			)
		)
	)
)

-- This script converts Standard Paradise Face RIG GUI Wire Params from 2-way to 1-way
fn gta5_convert2WayTo1Way = (

	wireFrom = #(
		$CIRC_nasolabialFurrowR,
		$CIRC_nasolabialFurrowL,
		$CIRC_pressR,
		$CIRC_pressL,
		$CIRC_dimpleR,
		$CIRC_dimpleL,
		$CIRC_suckPuffR,
		$CIRC_suckPuffL,
		$CIRC_lipBite,
		$CIRC_funnelUL,
		$CIRC_funnelDL,
		$CIRC_mouthSuckUL,
		$CIRC_mouthSuckDL,
		$CIRC_chinRaiseUpper,
		$CIRC_chinRaiseLower,
		$CIRC_closeOuterR,
		$CIRC_closeOuterL,
		$CIRC_puckerR,
		$CIRC_puckerL,
		$CIRC_oh,
		$CIRC_funnelUR,
		$CIRC_funnelDR,
		$CIRC_mouthSuckUR,
		$CIRC_mouthSuckDR,
		$CIRC_smileR,
		$CIRC_smileL,
		$CIRC_openSmileR,
		$CIRC_openSmileL,
		$CIRC_frownR,
		$CIRC_frownL,
		$CIRC_scream,
		$CIRC_lipsNarrowWideR,
		$CIRC_lipsNarrowWideL,
		$CIRC_lipsStretchOpenR,
		$CIRC_lipsStretchOpenL,
		$CIRC_chinWrinkle,
		$CIRC_clench, -- 37 Mouth Ctrls
		$CIRC_backFwd, -- 1 Jaw Ctrl
		$CIRC_narrowWide,
		$CIRC_press, -- 2 Main Tongue Ctrls
		$CIRC_rollIn, -- 1 Secondary Tongue Ctrl
		$CIRC_stickyLips_A,
		$CIRC_thinThick_B,
		$CIRC_thinThick_C,
		$CIRC_thinThick_D,
		$CIRC_stickyLips_E,
		$CIRC_thinThick_F,
		$CIRC_thinThick_G,
		$CIRC_thinThick_H, -- 8 Individual Mouth Circles
		$CIRC_blinkL,
		$CIRC_squeezeR,
		$CIRC_squeezeL,
		$CIRC_squintInnerDL,
		$CIRC_openCloseDR,
		$CIRC_squintInnerUR,
		$CIRC_squintInnerDR,
		$CIRC_squintInnerUL,
		$CIRC_openCloseDL,
		$CIRC_openCloseUR,
		$CIRC_blinkR,
		$CIRC_openCloseUL -- 12 Eye Ctrls
	)
	
	wireTo = #(
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A, -- 37 mouth ctrls
		$jaw_CTRL.modifiers[#Attribute_Holder].jaw_CTRL_A, -- 1 Jaw Ctrl
		$tongueInOut_CTRL.modifiers[#Attribute_Holder].tongueInOut_CTRL_A,
		$tongueInOut_CTRL.modifiers[#Attribute_Holder].tongueInOut_CTRL_A, -- 2 Main Tongue Ctrls
		$tongueRoll_CTRL.modifiers[#Attribute_Holder].tongueRoll_CTRL_A, -- 1 Secondary Tongue Ctrl
		$lipCorner_R_CTRL.modifiers[#Attribute_Holder].lipCorner_R_CTRL_A,
		$upperLip_R_CTRL.modifiers[#Attribute_Holder].upperLip_R_CTRL_A,
		$upperLip_C_CTRL.modifiers[#Attribute_Holder].upperLip_C_CTRL_A,
		$upperLip_L_CTRL.modifiers[#Attribute_Holder].upperLip_L_CTRL_A,
		$lipCorner_L_CTRL.modifiers[#Attribute_Holder].lipCorner_L_CTRL_A,
		$lowerLip_L_CTRL.modifiers[#Attribute_Holder].lowerLip_L_CTRL_A,
		$lowerLip_C_CTRL.modifiers[#Attribute_Holder].lowerLip_C_CTRL_A,
		$lowerLip_R_CTRL.modifiers[#Attribute_Holder].lowerLip_R_CTRL_A, -- 8 Individual Mouth Circles
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A -- 12 Eye Ctrls
	)
	
	-- Progress Rollout
	rollout progressWire "Re-Wire Progress"
	(
		progressbar wire_prog color:white -- a red progress bar
	)
	createDialog progressWire 200 30
	
	for i = 1 to wireFrom.count do (
		
		-- Update Progress Bar
		progressWire.wire_prog.value = 100.*i/wireFrom.count
		
		-- Define subAnim for wireFrom
		wireFromCtrl = wireFrom[i].controller[1][2][1][1]
		
		-- Check for Wire
		if (classOf wireFromCtrl.controller == Float_Wire) then (
			
			-- Define subAnim for wireTo
			wireFromIndex = wireFromCtrl.controller.getWireSubNum 1
			wireToCtrl = wireTo[i][wireFromIndex]
			
			-- Validate 2-Way Wire
			if wireToCtrl.controller.isTwoWay then (
				
				-- Discconnect 2-way, connect 1-way
				paramWire.disconnect2Way wireFromCtrl.controller wireToCtrl.controller
				paramWire.connect wireFromCtrl wireToCtrl "Limited_Controller__Bezier_Float"
				print ("Sucessfully Re-Wired " + wireFrom[i].name)
			)
			else (
				print ("WARNING: " + wireFrom[i].name + " was NOT hooked up.  Controller heirarchy may be broken.  Skipping...")
			)
		
		)
		else (
			print ("WARNING: " + wireFrom[i].name + " was NOT hooked up.  Wire controller not compatible. Skipping...")
		)
		
	)
	
	destroyDialog progressWire
	print "Re-Wiring Completed"
)

fn gta5_convert1WayTo2Way i j = (
	
	
	print ("Converting 1-way to 2-way on: " + i[j] as string)
	otherWire_parent = i[j].controller.getWireParent 1
	subAnimName = (getSubAnimName i j) as string
	otherWire = (refs.dependents otherWire_parent)[1][1][1]
	
	if (i[j].controller.isSlave) then (
		paramWire.disconnect i[j].controller
		paramWire.connect2Way otherWire i[j] subAnimName "Limited_Controller__Bezier_Float"
		print ("  **Success** " + i[j] as string + " connected.")
	)
	else (
		print " *Failed to connect."
	)
	
)

fn gta5_wireConvert = (
	
	mainCtrls = #(
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$jaw_CTRL.modifiers[#Attribute_Holder].jaw_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$lowerLip_C_CTRL.modifiers[#Attribute_Holder].lowerLip_C_CTRL_A,
		$lowerLip_R_CTRL.modifiers[#Attribute_Holder].lowerLip_R_CTRL_A,
		$lowerLip_L_CTRL.modifiers[#Attribute_Holder].lowerLip_L_CTRL_A,
		$upperLip_C_CTRL.modifiers[#Attribute_Holder].upperLip_C_CTRL_A,
		$upperLip_L_CTRL.modifiers[#Attribute_Holder].upperLip_L_CTRL_A,
		$lipCorner_L_CTRL.modifiers[#Attribute_Holder].lipCorner_L_CTRL_A,
		$upperLip_R_CTRL.modifiers[#Attribute_Holder].upperLip_R_CTRL_A,
		$lipCorner_R_CTRL.modifiers[#Attribute_Holder].lipCorner_R_CTRL_A,
		$tongueInOut_CTRL.modifiers[#Attribute_Holder].tongueInOut_CTRL_A,
		$tongueRoll_CTRL.modifiers[#Attribute_Holder].tongueRoll_CTRL_A
	)
	
	for i in mainCtrls do (
		
		for j = 1 to i.numSubs do (
			
			if i[j].controller.isTwoWay != true then (
				gta5_convert1WayTo2Way i j
			)
		)
	)
)



fn gta5_wireDisconnect = (
	mainCtrls = #(
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$jaw_CTRL.modifiers[#Attribute_Holder].jaw_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$lowerLip_C_CTRL.modifiers[#Attribute_Holder].lowerLip_C_CTRL_A,
		$lowerLip_R_CTRL.modifiers[#Attribute_Holder].lowerLip_R_CTRL_A,
		$lowerLip_L_CTRL.modifiers[#Attribute_Holder].lowerLip_L_CTRL_A,
		$upperLip_C_CTRL.modifiers[#Attribute_Holder].upperLip_C_CTRL_A,
		$upperLip_L_CTRL.modifiers[#Attribute_Holder].upperLip_L_CTRL_A,
		$lipCorner_L_CTRL.modifiers[#Attribute_Holder].lipCorner_L_CTRL_A,
		$upperLip_R_CTRL.modifiers[#Attribute_Holder].upperLip_R_CTRL_A,
		$lipCorner_R_CTRL.modifiers[#Attribute_Holder].lipCorner_R_CTRL_A,
		$tongueInOut_CTRL.modifiers[#Attribute_Holder].tongueInOut_CTRL_A,
		$tongueRoll_CTRL.modifiers[#Attribute_Holder].tongueRoll_CTRL_A
	)
	for i in mainCtrls do (
		for j = 1 to i.numSubs do (
			if i[j].controller.isTwoWay != true then (
				paramwire.disconnect i[j].controller
				print (i[j].name + " disconnected.")
			)
			else (
				otherWire = i[j].controller.getCoController 1
				if (classOf otherWire == Float_Wire) then (
					paramWire.disconnect2Way i[j].controller otherWire
				print (i[j].name + " disconnected.")
				)
			)
		)
	)
	print "GUI disconnect complete"
)

fn gta5_delKeys = (
	checkUpdate = querybox "Proceed?\n\nThis will delete ALL keys on selected controllers!!\nRemember to 'update' these poses in the Retargeter!!\nNot doing say may result in loss of work."
	if checkUpdate then (
		print "Deleting keys on selected..."
		for i in selection do (
			deletekeys i
			print ("Keys deleted from " + i.name)
		)
		print ("Delete Keys on Selected - Done!")
	)
	else (
		print "Delete Keys on Selected - User aborted."
	)
	
)

-- Sets up assets to display properly.
fn gta5_setupShading = (
	for i in selection do (
		i.showFrozenInGray = false
		i.showVertexColors = false
		i.displayByLayer = false
	)
)


fn gta5_setupLayers = (
	
	-- get the default layer
	defaultLayer = LayerManager.getLayer 0

	-- Makes default layer the active layer
	defaultLayer.current = true

	-- Move all objects to default layer
	for obj in objects do (
		if obj.layer.name != "Components" then (
			defaultLayer.addNode obj
		)
	)

	-- Deletes all other layers
	for i = 1 to LayerManager.count-1 do (
		theLayer = LayerManager.getLayer 1
		
		if theLayer != undefined do (
			LayerManager.deleteLayerByName theLayer.name
		)
	)

	-- Layer names
	layerNames = #(
		"Components",
		"GUI",
		"GUIControls",
		"GUIFrames",
		"GUIHelpers",
		"GUIText",
		"Geometry",
		"MoviePlane_Layer",
		"Skeleton",
		"Skeleton_FACIAL"
	)

	-- Create Layers with Layernames
	for i = 1 to layerNames.count do (

		if LayerManager.getLayerFromName layerNames[i] == undefined then (
			LayerManager.newLayerFromName layerNames[i]
			print ("Layer created!!! " + layerNames[i])
		)
	)



	-- Layers - Components
	tempLayer = LayerManager.getLayerFromName "Components"
	for each in lights do ( tempLayer.addNode each )
	for each in cameras do ( tempLayer.addNode each )
	tempLayer.isHidden = true
	tempLayer.isFrozen = true

	-- Layers - Skeleton
	x = $FACIAL_facialRoot
	while x.parent != undefined do ( x = x.parent )
	tempLayer = LayerManager.getLayerFromName "Skeleton"
	tempLayer.isHidden = true
	tempLayer.isFrozen = true
	for each in (execute ("$" + x.name + "...*")) do ( tempLayer.addNode each )

	-- Layers - GUI Helpers
	tempLayer = LayerManager.getLayerFromName "GUIHelpers"
	tempLayer.isHidden = true
	tempLayer.isFrozen = true
	for each in helpers do ( tempLayer.addNode each )

	-- Layers - Facial Skeleton helpers
	tempLayer = LayerManager.getLayerFromName "Skeleton_FACIAL"
	tempLayer.isHidden = true
	tempLayer.isFrozen = true
	for each in $FACIAL_facialRoot...* do ( tempLayer.addNode each )

	-- Layers - Geometry
	tempLayer = LayerManager.getLayerFromName "Geometry"
	tempLayer.isHidden = false
	tempLayer.isFrozen = true
	headItem = $head_*
	if headItem.count == 1 then (
		hp = headItem[1].parent
		for each in (execute ("$" + hp.name + "...*")) do ( tempLayer.addNode each )
	)
	else ( print "Too many head items" )

	-- Layers - Components
	tempLayer = LayerManager.getLayerFromName "Components"
	tempLayer.isHidden = true
	tempLayer.isFrozen = true
	for each in $gta5_HeadCam* do ( tempLayer.addNode each )


	-- Layers GUI Controls
	tempLayer = LayerManager.getLayerFromName "GUIControls"
	tempLayer.isHidden = false
	tempLayer.isFrozen = false
	for each in $*CIRC* do ( tempLayer.addNode each )
	for each in $*CTRL* do ( tempLayer.addNode each )

	-- Layers - GUI Frames
	tempLayer = LayerManager.getLayerFromName "GUIFrames"
	tempLayer.isHidden = false
	tempLayer.isFrozen = true
	for each in $*FRAME* do ( tempLayer.addNode each )
	for each in $*RECT* do ( tempLayer.addNode each )


	-- Layers - GUI Text
	textItems = #(
		$Tongue,
		$JAW,
		$NOSE,
		$MOUTH,
		$Eyes,
		$LIPS
	)
	tempLayer = LayerManager.getLayerFromName "GUIText"
	tempLayer.isHidden = false
	tempLayer.isFrozen = true
	for each in textItems do ( tempLayer.addNode each )
	for each in $*TEXT* do ( tempLayer.addNode each )



	--Layers - GUI
	guiItems = #(
		$faceControls_OFF,
		$FacialAttrGUI
	)
	tempLayer = LayerManager.getLayerFromName "GUI"
	tempLayer.isHidden = false
	tempLayer.isFrozen = true
	for each in guiItems do ( tempLayer.addNode each )

	-- Layers - Movieplane Layer
	tempLayer = LayerManager.getLayerFromName "MoviePlane_Layer"
	tempLayer.isHidden = false
	tempLayer.isFrozen = false
	for each in $FacewareMoviePlane* do ( tempLayer.addNode each )
)

-- **********************
--  ANIM Transfer Tools
-- **********************

-- This function imports the face template
fn importFiles = (
	facialTransferFile = (RsConfigGetWildWestDir() + "script/face/max/toolbox/FULL/Scripts/FacialTransfer_Template.fbx")
	importFile facialTransferFile
	
	
	-- The list of controllers to be copied from
	global copyFromList = #(
		$jaw_CTRL.controller[1][2][1][1].controller,
		$jaw_CTRL.controller[1][2][2][1].controller,
		$mouth_CTRL.controller[1][2][1][1].controller,
		$mouth_CTRL.controller[1][2][2][1].controller,
		$tongueRoll_CTRL.controller[1][2][1][1].controller,
		$tongueRoll_CTRL.controller[1][2][2][1].controller,
		$tongueMove_CTRL.controller[1][2][1][1].controller,
		$tongueMove_CTRL.controller[1][2][2][1].controller,
		$tongueInOut_CTRL.controller[1][2][2][1].controller,
		$nose_L_CTRL.controller[1][2][1][1].controller,
		$nose_L_CTRL.controller[1][2][2][1].controller,
		$nose_R_CTRL.controller[1][2][1][1].controller,
		$nose_R_CTRL.controller[1][2][2][1].controller,
		$cheek_L_CTRL.controller[1][2][2][1].controller,
		$cheek_R_CTRL.controller[1][2][2][1].controller,
		$eye_C_CTRL.controller[1][2][1][1].controller,
		$eye_C_CTRL.controller[1][2][2][1].controller,
		$eye_L_CTRL.controller[1][2][1][1].controller,
		$eye_L_CTRL.controller[1][2][2][1].controller,
		$eye_R_CTRL.controller[1][2][1][1].controller,
		$eye_R_CTRL.controller[1][2][2][1].controller,
		$innerBrow_L_CTRL.controller[1][2][1][1].controller,
		$innerBrow_L_CTRL.controller[1][2][2][1].controller,
		$innerBrow_R_CTRL.controller[1][2][1][1].controller,
		$innerBrow_R_CTRL.controller[1][2][2][1].controller,
		$outerBrow_L_CTRL.controller[1][2][2][1].controller,
		$outerBrow_R_CTRL.controller[1][2][2][1].controller, -- END faceControls_OFF
		$CIRC_press.controller[1][2][1][1].controller, -- BEGIN facialAttrGUI
		$CIRC_rollIn.controller[1][2][1][1].controller,
		$CIRC_narrowWide.controller[1][2][1][1].controller,
		$CIRC_clench.controller[1][2][1][1].controller,
		$CIRC_backFwd.controller[1][2][1][1].controller,
		$CIRC_nasolabialFurrowL.controller[1][2][1][1].controller,
		$CIRC_nasolabialFurrowR.controller[1][2][1][1].controller,
		$CIRC_smileR.controller[1][2][1][1].controller,
		$CIRC_smileL.controller[1][2][1][1].controller,
		$CIRC_openSmileR.controller[1][2][1][1].controller,
		$CIRC_openSmileL.controller[1][2][1][1].controller,
		$CIRC_frownR.controller[1][2][1][1].controller,
		$CIRC_frownL.controller[1][2][1][1].controller,
		$CIRC_scream.controller[1][2][1][1].controller,
		$CIRC_lipsNarrowWideR.controller[1][2][1][1].controller,
		$CIRC_lipsNarrowWideL.controller[1][2][1][1].controller,
		$CIRC_lipsStretchOpenR.controller[1][2][1][1].controller,
		$CIRC_lipsStretchOpenL.controller[1][2][1][1].controller,
		$CIRC_chinWrinkle.controller[1][2][1][1].controller,
		$CIRC_chinRaiseUpper.controller[1][2][1][1].controller,
		$CIRC_chinRaiseLower.controller[1][2][1][1].controller,
		$CIRC_closeOuterR.controller[1][2][1][1].controller,
		$CIRC_closeOuterL.controller[1][2][1][1].controller,
		$CIRC_puckerR.controller[1][2][1][1].controller,
		$CIRC_puckerL.controller[1][2][1][1].controller,
		$CIRC_oh.controller[1][2][1][1].controller,
		$CIRC_funnelUR.controller[1][2][1][1].controller,
		$CIRC_funnelDR.controller[1][2][1][1].controller,
		$CIRC_mouthSuckUR.controller[1][2][1][1].controller,
		$CIRC_mouthSuckDR.controller[1][2][1][1].controller,
		$CIRC_pressR.controller[1][2][1][1].controller,
		$CIRC_pressL.controller[1][2][1][1].controller,
		$CIRC_dimpleR.controller[1][2][1][1].controller,
		$CIRC_dimpleL.controller[1][2][1][1].controller,
		$CIRC_suckPuffR.controller[1][2][1][1].controller,
		$CIRC_suckPuffL.controller[1][2][1][1].controller,
		$CIRC_lipBite.controller[1][2][1][1].controller,
		$CIRC_funnelUL.controller[1][2][1][1].controller,
		$CIRC_funnelDL.controller[1][2][1][1].controller,
		$CIRC_mouthSuckUL.controller[1][2][1][1].controller,
		$CIRC_mouthSuckDL.controller[1][2][1][1].controller,
		$CIRC_blinkL.controller[1][2][1][1].controller,
		$CIRC_squeezeR.controller[1][2][1][1].controller,
		$CIRC_squeezeL.controller[1][2][1][1].controller,
		$CIRC_blinkR.controller[1][2][1][1].controller,
		$CIRC_openCloseDR.controller[1][2][1][1].controller,
		$CIRC_squintInnerUR.controller[1][2][1][1].controller,
		$CIRC_squintInnerDR.controller[1][2][1][1].controller,
		$CIRC_openCloseUR.controller[1][2][1][1].controller,
		$CIRC_openCloseDL.controller[1][2][1][1].controller,
		$CIRC_squintInnerUL.controller[1][2][1][1].controller,
		$CIRC_squintInnerDL.controller[1][2][1][1].controller,
		$CIRC_openCloseUL.controller[1][2][1][1].controller,
		$CIRC_thinThick_B.controller[1][2][1][1].controller,
		$CIRC_stickyLips_E.controller[1][2][1][1].controller,
		$CIRC_thinThick_F.controller[1][2][1][1].controller,
		$CIRC_thinThick_H.controller[1][2][1][1].controller,
		$CIRC_thinThick_C.controller[1][2][1][1].controller,
		$CIRC_thinThick_D.controller[1][2][1][1].controller,
		$CIRC_thinThick_G.controller[1][2][1][1].controller,
		$CIRC_stickyLips_A.controller[1][2][1][1].controller, -- END FacialAttrGUI
		$lipCorner_L_CTRL.controller[1][2][1].controller, -- BEGIN facialRoot_C_OFF
		$lipCorner_L_CTRL.controller[1][2][2].controller,
		$lipCorner_L_CTRL.controller[1][2][3].controller,
		$lipCorner_L_CTRL.controller[2][2][1].controller,
		$lipCorner_L_CTRL.controller[2][2][2].controller,
		$lipCorner_L_CTRL.controller[2][2][3].controller,
		$lipCorner_R_CTRL.controller[1][2][1].controller,
		$lipCorner_R_CTRL.controller[1][2][2].controller,
		$lipCorner_R_CTRL.controller[1][2][3].controller,
		$lipCorner_R_CTRL.controller[2][2][1].controller,
		$lipCorner_R_CTRL.controller[2][2][2].controller,
		$lipCorner_R_CTRL.controller[2][2][3].controller,
		$upperLip_R_CTRL.controller[1][2][1].controller,
		$upperLip_R_CTRL.controller[1][2][2].controller,
		$upperLip_R_CTRL.controller[1][2][3].controller,
		$upperLip_R_CTRL.controller[2][2][1].controller,
		$upperLip_R_CTRL.controller[2][2][2].controller,
		$upperLip_R_CTRL.controller[2][2][3].controller,
		$upperLip_C_CTRL.controller[1][2][1].controller,
		$upperLip_C_CTRL.controller[1][2][2].controller,
		$upperLip_C_CTRL.controller[1][2][3].controller,
		$upperLip_C_CTRL.controller[2][2][1].controller,
		$upperLip_C_CTRL.controller[2][2][2].controller,
		$upperLip_C_CTRL.controller[2][2][3].controller,
		$upperLip_L_CTRL.controller[1][2][1].controller,
		$upperLip_L_CTRL.controller[1][2][2].controller,
		$upperLip_L_CTRL.controller[1][2][3].controller,
		$upperLip_L_CTRL.controller[2][2][1].controller,
		$upperLip_L_CTRL.controller[2][2][2].controller,
		$upperLip_L_CTRL.controller[2][2][3].controller,
		$lowerLip_L_CTRL.controller[1][2][1].controller,
		$lowerLip_L_CTRL.controller[1][2][2].controller,
		$lowerLip_L_CTRL.controller[1][2][3].controller,
		$lowerLip_L_CTRL.controller[2][2][1].controller,
		$lowerLip_L_CTRL.controller[2][2][2].controller,
		$lowerLip_L_CTRL.controller[2][2][3].controller,
		$lowerLip_C_CTRL.controller[1][2][1].controller,
		$lowerLip_C_CTRL.controller[1][2][2].controller,
		$lowerLip_C_CTRL.controller[1][2][3].controller,
		$lowerLip_C_CTRL.controller[2][2][1].controller,
		$lowerLip_C_CTRL.controller[2][2][2].controller,
		$lowerLip_C_CTRL.controller[2][2][3].controller,
		$lowerLip_R_CTRL.controller[1][2][1].controller,
		$lowerLip_R_CTRL.controller[1][2][2].controller,
		$lowerLip_R_CTRL.controller[1][2][3].controller,
		$lowerLip_R_CTRL.controller[2][2][1].controller,
		$lowerLip_R_CTRL.controller[2][2][2].controller,
		$lowerLip_R_CTRL.controller[2][2][3].controller,
		$eyelidUpperOuter_R_CTRL.controller[1][2][1].controller,
		$eyelidUpperOuter_R_CTRL.controller[1][2][2].controller,
		$eyelidUpperOuter_R_CTRL.controller[1][2][3].controller,
		$eyelidUpperOuter_R_CTRL.controller[2][2][1].controller,
		$eyelidUpperOuter_R_CTRL.controller[2][2][2].controller,
		$eyelidUpperOuter_R_CTRL.controller[2][2][3].controller,
		$eyelidUpperInner_R_CTRL.controller[1][2][1].controller,
		$eyelidUpperInner_R_CTRL.controller[1][2][2].controller,
		$eyelidUpperInner_R_CTRL.controller[1][2][3].controller,
		$eyelidUpperInner_R_CTRL.controller[2][2][1].controller,
		$eyelidUpperInner_R_CTRL.controller[2][2][2].controller,
		$eyelidUpperInner_R_CTRL.controller[2][2][3].controller,
		$eyelidUpperInner_L_CTRL.controller[1][2][1].controller,
		$eyelidUpperInner_L_CTRL.controller[1][2][2].controller,
		$eyelidUpperInner_L_CTRL.controller[1][2][3].controller,
		$eyelidUpperInner_L_CTRL.controller[2][2][1].controller,
		$eyelidUpperInner_L_CTRL.controller[2][2][2].controller,
		$eyelidUpperInner_L_CTRL.controller[2][2][3].controller,
		$eyelidUpperOuter_L_CTRL.controller[1][2][1].controller,
		$eyelidUpperOuter_L_CTRL.controller[1][2][2].controller,
		$eyelidUpperOuter_L_CTRL.controller[1][2][3].controller,
		$eyelidUpperOuter_L_CTRL.controller[2][2][1].controller,
		$eyelidUpperOuter_L_CTRL.controller[2][2][2].controller,
		$eyelidUpperOuter_L_CTRL.controller[2][2][3].controller,
		$eyelidLowerOuter_R_CTRL.controller[1][2][1].controller,
		$eyelidLowerOuter_R_CTRL.controller[1][2][2].controller,
		$eyelidLowerOuter_R_CTRL.controller[1][2][3].controller,
		$eyelidLowerOuter_R_CTRL.controller[2][2][1].controller,
		$eyelidLowerOuter_R_CTRL.controller[2][2][2].controller,
		$eyelidLowerOuter_R_CTRL.controller[2][2][3].controller,
		$eyelidLowerInner_R_CTRL.controller[1][2][1].controller,
		$eyelidLowerInner_R_CTRL.controller[1][2][2].controller,
		$eyelidLowerInner_R_CTRL.controller[1][2][3].controller,
		$eyelidLowerInner_R_CTRL.controller[2][2][1].controller,
		$eyelidLowerInner_R_CTRL.controller[2][2][2].controller,
		$eyelidLowerInner_R_CTRL.controller[2][2][3].controller,
		$eyelidLowerInner_L_CTRL.controller[1][2][1].controller,
		$eyelidLowerInner_L_CTRL.controller[1][2][2].controller,
		$eyelidLowerInner_L_CTRL.controller[1][2][3].controller,
		$eyelidLowerInner_L_CTRL.controller[2][2][1].controller,
		$eyelidLowerInner_L_CTRL.controller[2][2][2].controller,
		$eyelidLowerInner_L_CTRL.controller[2][2][3].controller,
		$eyelidLowerOuter_L_CTRL.controller[1][2][1].controller,
		$eyelidLowerOuter_L_CTRL.controller[1][2][2].controller,
		$eyelidLowerOuter_L_CTRL.controller[1][2][3].controller,
		$eyelidLowerOuter_L_CTRL.controller[2][2][1].controller,
		$eyelidLowerOuter_L_CTRL.controller[2][2][2].controller,
		$eyelidLowerOuter_L_CTRL.controller[2][2][3].controller -- END facialRoot_C_OFF
	)
	-- The list of controllers to be copied to
	global copyToList = #(
		($facialTransfer*jaw_CTRL)[1].controller[1][1].controller,
		($facialTransfer*jaw_CTRL)[1].controller[1][2].controller,
		($facialTransfer*mouth_CTRL)[1].controller[1][1].controller,
		($facialTransfer*mouth_CTRL)[1].controller[1][2].controller,
		($facialTransfer*tongueRoll_CTRL)[1].controller[1][1].controller,
		($facialTransfer*tongueRoll_CTRL)[1].controller[1][2].controller,
		($facialTransfer*tongueMove_CTRL)[1].controller[1][1].controller,
		($facialTransfer*tongueMove_CTRL)[1].controller[1][2].controller,
		($facialTransfer*tongueInOut_CTRL)[1].controller[1][2].controller,
		($facialTransfer*nose_L_CTRL)[1].controller[1][1].controller,
		($facialTransfer*nose_L_CTRL)[1].controller[1][2].controller,
		($facialTransfer*nose_R_CTRL)[1].controller[1][1].controller,
		($facialTransfer*nose_R_CTRL)[1].controller[1][2].controller,
		($facialTransfer*cheek_L_CTRL)[1].controller[1][2].controller,
		($facialTransfer*cheek_R_CTRL)[1].controller[1][2].controller,
		($facialTransfer*eye_C_CTRL)[1].controller[1][1].controller,
		($facialTransfer*eye_C_CTRL)[1].controller[1][2].controller,
		($facialTransfer*eye_L_CTRL)[1].controller[1][1].controller,
		($facialTransfer*eye_L_CTRL)[1].controller[1][2].controller,
		($facialTransfer*eye_R_CTRL)[1].controller[1][1].controller,
		($facialTransfer*eye_R_CTRL)[1].controller[1][2].controller,
		($facialTransfer*innerBrow_L_CTRL)[1].controller[1][1].controller,
		($facialTransfer*innerBrow_L_CTRL)[1].controller[1][2].controller,
		($facialTransfer*innerBrow_R_CTRL)[1].controller[1][1].controller,
		($facialTransfer*innerBrow_R_CTRL)[1].controller[1][2].controller,
		($facialTransfer*outerBrow_L_CTRL)[1].controller[1][2].controller,
		($facialTransfer*outerBrow_R_CTRL)[1].controller[1][2].controller, -- END faceControls_OFF
		($facialTransfer*CIRC_press)[1].controller[1][1].controller, -- BEGIN facialAttrGUI
		($facialTransfer*CIRC_rollIn)[1].controller[1][1].controller,
		($facialTransfer*CIRC_narrowWide)[1].controller[1][1].controller,
		($facialTransfer*CIRC_clench)[1].controller[1][1].controller,
		($facialTransfer*CIRC_backFwd)[1].controller[1][1].controller,
		($facialTransfer*CIRC_nasolabialFurrowL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_nasolabialFurrowR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_smileR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_smileL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_openSmileR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_openSmileL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_frownR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_frownL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_scream)[1].controller[1][1].controller,
		($facialTransfer*CIRC_lipsNarrowWideR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_lipsNarrowWideL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_lipsStretchOpenR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_lipsStretchOpenL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_chinWrinkle)[1].controller[1][1].controller,
		($facialTransfer*CIRC_chinRaiseUpper)[1].controller[1][1].controller,
		($facialTransfer*CIRC_chinRaiseLower)[1].controller[1][1].controller,
		($facialTransfer*CIRC_closeOuterR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_closeOuterL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_puckerR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_puckerL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_oh)[1].controller[1][1].controller,
		($facialTransfer*CIRC_funnelUR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_funnelDR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_mouthSuckUR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_mouthSuckDR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_pressR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_pressL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_dimpleR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_dimpleL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_suckPuffR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_suckPuffL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_lipBite)[1].controller[1][1].controller,
		($facialTransfer*CIRC_funnelUL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_funnelDL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_mouthSuckUL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_mouthSuckDL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_blinkL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_squeezeR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_squeezeL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_blinkR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_openCloseDR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_squintInnerUR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_squintInnerDR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_openCloseUR)[1].controller[1][1].controller,
		($facialTransfer*CIRC_openCloseDL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_squintInnerUL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_squintInnerDL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_openCloseUL)[1].controller[1][1].controller,
		($facialTransfer*CIRC_thinThick_B)[1].controller[1][1].controller,
		($facialTransfer*CIRC_stickyLips_E)[1].controller[1][1].controller,
		($facialTransfer*CIRC_thinThick_F)[1].controller[1][1].controller,
		($facialTransfer*CIRC_thinThick_H)[1].controller[1][1].controller,
		($facialTransfer*CIRC_thinThick_C)[1].controller[1][1].controller,
		($facialTransfer*CIRC_thinThick_D)[1].controller[1][1].controller,
		($facialTransfer*CIRC_thinThick_G)[1].controller[1][1].controller,
		($facialTransfer*CIRC_stickyLips_A)[1].controller[1][1].controller, -- END FacialAttrGUI
		($FacialTransfer*lipCorner_L_CTRL)[1].controller[1][1].controller, -- BEGIN facialRoot_C_OFF
		($FacialTransfer*lipCorner_L_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*lipCorner_L_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*lipCorner_L_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*lipCorner_L_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*lipCorner_L_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*lipCorner_R_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*lipCorner_R_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*lipCorner_R_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*lipCorner_R_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*lipCorner_R_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*lipCorner_R_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*upperLip_R_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*upperLip_R_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*upperLip_R_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*upperLip_R_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*upperLip_R_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*upperLip_R_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*upperLip_C_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*upperLip_C_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*upperLip_C_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*upperLip_C_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*upperLip_C_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*upperLip_C_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*upperLip_L_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*upperLip_L_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*upperLip_L_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*upperLip_L_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*upperLip_L_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*upperLip_L_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*lowerLip_L_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*lowerLip_L_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*lowerLip_L_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*lowerLip_L_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*lowerLip_L_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*lowerLip_L_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*lowerLip_C_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*lowerLip_C_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*lowerLip_C_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*lowerLip_C_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*lowerLip_C_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*lowerLip_C_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*lowerLip_R_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*lowerLip_R_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*lowerLip_R_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*lowerLip_R_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*lowerLip_R_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*lowerLip_R_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*eyelidUpperOuter_R_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*eyelidUpperOuter_R_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*eyelidUpperOuter_R_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*eyelidUpperOuter_R_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*eyelidUpperOuter_R_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*eyelidUpperOuter_R_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*eyelidUpperInner_R_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*eyelidUpperInner_R_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*eyelidUpperInner_R_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*eyelidUpperInner_R_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*eyelidUpperInner_R_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*eyelidUpperInner_R_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*eyelidUpperInner_L_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*eyelidUpperInner_L_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*eyelidUpperInner_L_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*eyelidUpperInner_L_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*eyelidUpperInner_L_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*eyelidUpperInner_L_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*eyelidUpperOuter_L_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*eyelidUpperOuter_L_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*eyelidUpperOuter_L_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*eyelidUpperOuter_L_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*eyelidUpperOuter_L_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*eyelidUpperOuter_L_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*eyelidLowerOuter_R_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*eyelidLowerOuter_R_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*eyelidLowerOuter_R_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*eyelidLowerOuter_R_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*eyelidLowerOuter_R_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*eyelidLowerOuter_R_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*eyelidLowerInner_R_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*eyelidLowerInner_R_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*eyelidLowerInner_R_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*eyelidLowerInner_R_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*eyelidLowerInner_R_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*eyelidLowerInner_R_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*eyelidLowerInner_L_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*eyelidLowerInner_L_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*eyelidLowerInner_L_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*eyelidLowerInner_L_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*eyelidLowerInner_L_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*eyelidLowerInner_L_CTRL)[1].controller[2][3].controller,
		($FacialTransfer*eyelidLowerOuter_L_CTRL)[1].controller[1][1].controller,
		($FacialTransfer*eyelidLowerOuter_L_CTRL)[1].controller[1][2].controller,
		($FacialTransfer*eyelidLowerOuter_L_CTRL)[1].controller[1][3].controller,
		($FacialTransfer*eyelidLowerOuter_L_CTRL)[1].controller[2][1].controller,
		($FacialTransfer*eyelidLowerOuter_L_CTRL)[1].controller[2][2].controller,
		($FacialTransfer*eyelidLowerOuter_L_CTRL)[1].controller[2][3].controller -- END facialRoot_C_OFF
	)
)

-- This function converts Standard Paradise Face RIG GUI Wire Params from 2-way to 1-way
fn doTheConvertTo1Way = (

	wireFrom = #(
		$CIRC_nasolabialFurrowR,
		$CIRC_nasolabialFurrowL,
		$CIRC_pressR,
		$CIRC_pressL,
		$CIRC_dimpleR,
		$CIRC_dimpleL,
		$CIRC_suckPuffR,
		$CIRC_suckPuffL,
		$CIRC_lipBite,
		$CIRC_funnelUL,
		$CIRC_funnelDL,
		$CIRC_mouthSuckUL,
		$CIRC_mouthSuckDL,
		$CIRC_chinRaiseUpper,
		$CIRC_chinRaiseLower,
		$CIRC_closeOuterR,
		$CIRC_closeOuterL,
		$CIRC_puckerR,
		$CIRC_puckerL,
		$CIRC_oh,
		$CIRC_funnelUR,
		$CIRC_funnelDR,
		$CIRC_mouthSuckUR,
		$CIRC_mouthSuckDR,
		$CIRC_smileR,
		$CIRC_smileL,
		$CIRC_openSmileR,
		$CIRC_openSmileL,
		$CIRC_frownR,
		$CIRC_frownL,
		$CIRC_scream,
		$CIRC_lipsNarrowWideR,
		$CIRC_lipsNarrowWideL,
		$CIRC_lipsStretchOpenR,
		$CIRC_lipsStretchOpenL,
		$CIRC_chinWrinkle,
		$CIRC_clench, -- 37 Mouth Ctrls
		$CIRC_backFwd, -- 1 Jaw Ctrl
		$CIRC_narrowWide,
		$CIRC_press, -- 2 Main Tongue Ctrls
		$CIRC_rollIn, -- 1 Secondary Tongue Ctrl
		$CIRC_stickyLips_A,
		$CIRC_thinThick_B,
		$CIRC_thinThick_C,
		$CIRC_thinThick_D,
		$CIRC_stickyLips_E,
		$CIRC_thinThick_F,
		$CIRC_thinThick_G,
		$CIRC_thinThick_H, -- 8 Individual Mouth Circles
		$CIRC_blinkL,
		$CIRC_squeezeR,
		$CIRC_squeezeL,
		$CIRC_squintInnerDL,
		$CIRC_openCloseDR,
		$CIRC_squintInnerUR,
		$CIRC_squintInnerDR,
		$CIRC_squintInnerUL,
		$CIRC_openCloseDL,
		$CIRC_openCloseUR,
		$CIRC_blinkR,
		$CIRC_openCloseUL -- 12 Eye Ctrls
	)
	
	wireTo = #(
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A,
		$mouth_CTRL.modifiers[#Attribute_Holder].mouth_CTRL_A, -- 37 mouth ctrls
		$jaw_CTRL.modifiers[#Attribute_Holder].jaw_CTRL_A, -- 1 Jaw Ctrl
		$tongueInOut_CTRL.modifiers[#Attribute_Holder].tongueInOut_CTRL_A,
		$tongueInOut_CTRL.modifiers[#Attribute_Holder].tongueInOut_CTRL_A, -- 2 Main Tongue Ctrls
		$tongueRoll_CTRL.modifiers[#Attribute_Holder].tongueRoll_CTRL_A, -- 1 Secondary Tongue Ctrl
		$lipCorner_R_CTRL.modifiers[#Attribute_Holder].lipCorner_R_CTRL_A,
		$upperLip_R_CTRL.modifiers[#Attribute_Holder].upperLip_R_CTRL_A,
		$upperLip_C_CTRL.modifiers[#Attribute_Holder].upperLip_C_CTRL_A,
		$upperLip_L_CTRL.modifiers[#Attribute_Holder].upperLip_L_CTRL_A,
		$lipCorner_L_CTRL.modifiers[#Attribute_Holder].lipCorner_L_CTRL_A,
		$lowerLip_L_CTRL.modifiers[#Attribute_Holder].lowerLip_L_CTRL_A,
		$lowerLip_C_CTRL.modifiers[#Attribute_Holder].lowerLip_C_CTRL_A,
		$lowerLip_R_CTRL.modifiers[#Attribute_Holder].lowerLip_R_CTRL_A, -- 8 Individual Mouth Circles
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A,
		$eye_C_CTRL.modifiers[#Attribute_Holder].eye_C_CTRL_A -- 12 Eye Ctrls
	)
	
	-- Progress Rollout
	rollout progressWire "Re-Wire Progress"
	(
		progressbar wire_prog color:white -- a white progress bar
	)
	createDialog progressWire 200 30
	
	
	
	
	for i = 1 to wireFrom.count do (
		
		-- Update Progress Bar
		progressWire.wire_prog.value = 100.*i/wireFrom.count
		
		-- Define subAnim for wireFrom
		wireFromCtrl = wireFrom[i].controller[1][2][1][1]
		
		-- Check for Wire
		if (classOf wireFromCtrl.controller == Float_Wire) then (
			
			-- Define subAnim for wireTo
			wireFromIndex = wireFromCtrl.controller.getWireSubNum 1
			wireToCtrl = wireTo[i][wireFromIndex]
			
			-- Validate 2-Way Wire
			if wireToCtrl.controller.isTwoWay then (
				
				-- Discconnect 2-way, connect 1-way
				paramWire.disconnect2Way wireFromCtrl.controller wireToCtrl.controller
				paramWire.connect wireFromCtrl wireToCtrl "Limited_Controller__Bezier_Float"
				print ("Sucessfully Re-Wired " + wireFrom[i].name)
			)
			else (
				print ("WARNING: " + wireFrom[i].name + " was NOT hooked up.  Controller heirarchy may be broken.  Skipping...")
			)
		
		)
		else (
			print ("WARNING: " + wireFrom[i].name + " was NOT hooked up.  Wire controller not compatible. Skipping...")
		)
		
	)
	
	destroyDialog progressWire
	print "Re-Wiring Completed"
)

-- This function copies keys from one controller to another
fn copyAnim copyFrom copyTo = (
	for i = 1 to copyFrom.keys.count do (
		addNewKey copyTo copyFrom.keys[i].time
		copyTo.keys[i].value = copyFrom.keys[i].value
	)
)

-- This function calls the copyAnim for all controllers in the two lists below.
fn doTheCopy copyFromL copyToL = (
	
	-- Progress Rollout
	rollout progressCopy "Transfer Progress"
	(
		progressbar copy_prog color:orange -- a white progress bar
	)
	createDialog progressCopy 200 30
	
	for i = 1 to copyFromL.count do (
		
		-- Update Progress Bar
		progressCopy.copy_prog.value = 100.*i/copyFromL.count
		
		copyAnim copyFromL[i] copyToL[i]
	)
	
	destroyDialog progressCopy
	
)

-- This function exports the FBX
fn doTheExport = (
	select ($facialTransfer* as array)
	FbxExporterSetParam "Animation" true
	FbxExporterSetParam "EmbedTextures" false
	FbxExporterSetParam "Preserveinstances" false
	FbxExporterSetParam "ConvertUnit" "cm"
	FbxExporterSetParam "UpAxis" "Y"
	FbxExporterSetParam "FileVersion" "FBX201000"
	FbxExporterSetParam "ASCII" false
	tempFileName = substituteString (maxfilepath+maxfilename) ".max" ".fbx"
	newFileName = replace tempFileName (tempFileName.count-3) 0 "_ANIM"
	exportFile (newFileName) #noPrompt selectedOnly:true
	messageBox "Success!"
)




-- RIGGING TOOLS STUFF


fn reorderTags tagMe = 
(
		currentUDP = getUserPropbuffer tagMe
		filterUDP = filterString currentUDP "\r\n"
		alphUDP = sort filterUDP
	
		tag = ""	
		for t = 1 to alphUDP.count do
		(
			tag = tag + alphUDP[t] + "\r\n"
			setUserPropbuffer tagMe tag
		)
)-- end reorderTags

--****************************************************************************************
-- delete any mesh info tags.  this includes selection sets and meshnames
-- deleteFromThese = the meshes to delete from
fn delFileInfoTags deleteThisMesh =
(
	keepUDP = #()
	currentUDP = getUserPropbuffer	deleteThisMesh
	filterUDP = filterString currentUDP "\r\n"

	for f = 1 to filterUDP.count do (
		tempUDP = uppercase filterUDP[f]
		shortUDP = substring tempUDP 1 7

		if (shortUDP != "MAXFILE") then
		append keepUDP tempUDP
	)

	tag = ""

	if keepUDP.count == 0 then setUserPropbuffer deleteThisMesh tag

	else 

	for k = 1 to keepUDP.count do
	(
		tag = tag + keepUDP[k] + "\r\n"
		setUserPropbuffer deleteThisMesh tag
	)
	reorderTags deleteThisMesh
)-- end delFileInfoTags

--****************************************************************************************
-- go through all geometry and tag it with the maxscene name
fn tagFileNameInfo meshToTag =
(
	tagThis = ""
		
	tagThis = "MaxFile=" + maxfilepath + maxfilename
	
	oldTag = getUserPropbuffer meshToTag
	tagThis = oldTag+"\r\n"+tagThis
	tagThis = uppercase tagThis
	setUserPropbuffer meshToTag tagThis

	reorderTags meshToTag --tidy up the tags
)-- end tagFileNameInfo

--****************************************************************************************
--function for writing out the selection sets to a text file
fn writeSelectionSets =
(
	everything = #()
	
	outputFolder = maxfilepath  --output folder is the same as the max file
	outputFile = outputFolder + "SelectionSets.txt"  --save the file as "SelectionSets.txt"
	selectionSetFile = createFile outputFile  --now we make the text file using the above settings
	
	--fileHeadText = ("Created on " + localtime)
	--print fileHeadText to: selectionSetFile --write the system time to the text file

	for ss = 1 to selectionsets.count do
	(
		singleSelSet = #(infoText = ("Selection Set " + ss as string + " of " + selectionsets.count as string)) --some header information
		selSetName = SelectionSets[ss].name --the name of the selection set
		append singleSelSet selSetName
		matchSS = for obj in SelectionSets[ss] collect obj.name --turn sel.set into array
		append singleSelSet matchSS
		
		append everything singleSelSet
	)
	
	print everything to: selectionSetFile
	
	close selectionSetFile  --housekeeping.  this closes the txt file
)--end writeSelectionSets

--****************************************************************************************
--attempt to find the export dummy
fn findTheDummy =
(
	characterNode = undefined
	try
	(
		selectByWildCard "head_000" --there should always be a head mesh
		if selection.count > 0 then --if we find at least 1 mesh
		(
			obj = selection[1]
			exportDummy = WWfindRootObject obj
			clearSelection()
			exportDummy --pass out the export dummy
		)
		else
		(
			print "I couldn't find my head"
		)
	)catch()
)--end findTheDummy

--****************************************************************************************
-- collects all children recursively. arguments:
-- found on http://forums.cgsociety.org/showpost.php?p=4427477&postcount=2
fn collectChildren obj &allChildren includeParent:false includeHidden:false =
(
	-- check if object should be collected
	if (includeHidden or not obj.isHiddenInVpt) and includeParent and finditem allChildren obj == 0 then
	
	append allChildren obj

	-- collect current object's children
	for c in obj.children do collectChildren c &allChildren includeParent:true includeHidden:includeHidden
) -- end collectChildren

--****************************************************************************************
fn showSkinningAndBones = 
(
	if ((progBar != undefined) and (progBar.isDisplayed)) do (destroyDialog progBar)
	CreateDialog progBar width:300 Height:30
	progBar.prog.color = [225, 110, 35] --green
	
	max modify mode

	exportMeshes = #()
	skinningBones = #()
	objectsToShow = #()
	
	characterNode = findTheDummy() --find the export dummy
	
	if classOf characterNode == Dummy do--we are going to tag the dummy with the filename
	(
		delFileInfoTags characterNode --delete the tags off the children of the export dummy
		tagFileNameInfo characterNode --tag mesh information
	)
	
	if characterNode != undefined then
	(
		progBar.prog.value = 20
		
		collectChildren characterNode &exportMeshes includeParent:false includeHidden:true --collect all the skeleton heirarchy
		if  exportMeshes.count > 0 do
		(
			progBar.prog.value = 40
			
			for checkMesh = 1 to exportMeshes.count while skinningBones.count == 0 do
			(
				if (isMeshSkinned exportMeshes[checkMesh]) == true do--if the mesh is skinned
				(
					progBar.prog.value = 60
					skinMod = exportMeshes[checkMesh].modifiers[#Skin]
					modPanel.setCurrentObject skinMod
					skinnedBoneCount = skinops.getNumberBones skinMod
					if skinnedBoneCount > 0 do --if there are bones in the skin modifier
					(
						progBar.prog.value = 80
						realBone = getBoneFromSkin skinMod 1 --find a real bone in the scene
						rootObj = WWfindRootObject realBone --find the root of the heirarchy
						collectChildren rootObj &skinningBones includeParent:true includeHidden:true --collect all the skeleton heirarchy
						progBar.prog.value = 100
					)
				)--if the mesh is skinned remember it
			)
		)
		objectsToShow = exportMeshes
		join objectsToShow skinningBones
		appendIfUnique objectsToShow characterNode
		selectionsets["*CS Export"] = objectsToShow --create selection set of everything
		
		hideByCategory.none() -- unhide all by categry
		max unhide all -- unhide all
		
		clearSelection()
		
		select objectsToShow
		max hide inv
		(destroyDialog progBar)
	)
	else
	(
		progBar.prog.color = [255,0,0]--red
		progBar.prog.value = 100
		print "Couldn't find the export dummy!"
		(destroyDialog progBar)
	)
	
	exportMeshes--pass out the meshes for the shader change
)--end showSkinningAndBones

--****************************************************************************************
fn unskinnedProp theProp =
--theProp = a single mesh
(
	convertto theProp editable_poly --convert mesh to edit poly
	ResetTransform theProp --reset xforms
	convertto theProp editable_poly --convert mesh to edit poly again to be sure
	
	--move selected to 0,0,0 worldspace
	in coordsys world theProp.pos = [0,0,0]
	print "Prop defined and moved to center"
	
	newRootSystem = BuildRigRootSystem theProp
	
	rootObj = newRootSystem[2][1]--this should be the dummy
	movObj = newRootSystem[2][2]--this should be the mover
	if classOf rootObj == Dummy do--we are going to tag the dummy with the filename
	(
		delFileInfoTags rootObj --delete the tags off the children of the export dummy
		tagFileNameInfo rootObj --tag mesh information
	)
	
	for boneDel=1 to newRootSystem[1].count do delete newRootSystem[1][boneDel]

	theProp.parent = movObj--parent the prop to the mover
	
	exportMeshes = #()
	collectChildren rootObj &exportMeshes includeParent:true includeHidden:true --collect all the skeleton heirarchy
	appendIfUnique exportMeshes theProp
	
	hideByCategory.none() -- unhide all by categry
	max unhide all -- unhide all
	
	clearSelection()
	
	select exportMeshes
	max hide inv
	
	--hacky export selected as method.  needs better way.
	actionMan.executeAction 0 "40373"  -- File: Export Selected
)--end unskinnedProp

--****************************************************************************************
fn skinnedProp theProp =
--theProp = a single mesh
(
	exportMeshes = #(theProp)
	skinningBones = #()
	objectsToShow = #()
	rootObj = undefined
	
	if (isMeshSkinned theProp) == true do--if the mesh is skinned
	(
		skinMod = theProp.modifiers[#Skin]
		modPanel.setCurrentObject skinMod
		skinnedBoneCount = skinops.getNumberBones skinMod
		if skinnedBoneCount > 0 do --if there are bones in the skin modifier
		(
			realBone = getBoneFromSkin skinMod 1 --find a real bone in the scene
			rootObj = WWfindRootObject realBone --find the root of the heirarchy
			collectChildren rootObj &skinningBones includeParent:true includeHidden:true --collect all the skeleton heirarchy
		)
	)--if the mesh is skinned remember it
	
	if classOf rootObj == Dummy do--we are going to tag the dummy with the filename
	(
		delFileInfoTags rootObj --delete the tags off the children of the export dummy
		tagFileNameInfo rootObj --tag mesh information
	)
	
	objectsToShow = exportMeshes
	join objectsToShow skinningBones
	
	selectionsets["*CS Export"] = objectsToShow --create selection set of everything
	
	hideByCategory.none() -- unhide all by categry
	max unhide all -- unhide all
	
	clearSelection()
	
	select objectsToShow
	max hide inv
	
	--hacky export selected as method.  needs better way.
	actionMan.executeAction 0 "40373"  -- File: Export Selected
)--end skinnedProp
--****************************************************************************************
fn vehicleSetup =
--copied from vehicle_export_setup.ms
(
	savePath = theProjectRoot + "/art/animation/resources/vehicles/"
	
	maxName = undefined
	vehicleMesh = #()
	parentDummy = undefined
	vehicleSkel = #()
	everything = #()

	--this is a neater way of getting all children.  alt method to using actionMan.executeAction 0 "40180"
	fn selectHierarchy whatGeo =
	(
		for p in whatGeo do
		(
			if p.children != undefined do
			(
				selectmore p.children
			)
		)
	)--end selectHierarchy
	
	maxName = filterstring maxFileName "_" --this should get the prefix of vehicle name which is always vehiclename_skinned.max
	chassisBoneName = (maxName[1]+"_Skel")

	try (delete $Dummy01) catch()--try and delete a dummy mesh if it exists already
	
	parentDummy = dummy pos:[0,0,0]
	parentDummy.name = "Dummy01"

	skel = getNodeByName chassisBoneName
	skel.parent = parentDummy

	print (chassisBoneName+" parented to "+parentDummy.name)
	
	hideByCategory.none()--unhide everything by category
	unhide (for obj in objects where obj.ishidden collect obj) --unhide all
	
	maxName = filterstring maxFileName "_"
	meshName = maxName[1] + "_skin"
	try
	(
		vehicleMesh = getNodeByName meshName
	) catch (print ("Couldn't find " +meshName))

	hideByCategory.none()--unhide everything by category
	unhide (for obj in objects where obj.ishidden collect obj) --unhide all
	try
	(
		selectHierarchy parentDummy --select the children (and children's children) of the parentdummy
		selectmore parentDummy --add the dummy to the selection
		selectionsets["*vehicleSkel"] = selection --create selection set of everything
		vehicleSkel = getCurrentSelection()
		clearSelection()

		print "vehicle skeleton found"
	) catch (messagebox "Can't Find Parent Dummy") --attempt to select the export dummy

	everything = vehicleSkel
	appendIfUnique everything vehicleMesh
	select everything
	
	saveFile = savePath + maxName[1]
    exportFile saveFile #noPrompt selectedOnly:true using:FBXEXP
	
	messageText = maxName[1] + " exported as FBX to " + saveFile + ".fbx"
	messageBox messageText
)--end vehicleSetup

-- ****************************************************************************************
--function for getting the shader/material values and storing them
fn switchRageToStd matID = 
(
	if classof mlib[MatID] == Multimaterial then  --if the material is a multisub then we want to look in it
	(
		for SubID = 1 to mlib[MatID].numSubs do --for every multisub in this material
		(
			if classof mlib[matid][subid] == Rage_Shader then
			(
				varValue = ""--set an undefined value for the bitmap path
				
				for x=1 to RstGetVariableCount mlib[matid][subid] do
				(
					if (uppercase (RstGetVariableType mlib[matid][subid] x)) == "TEXMAP" and (findstring (uppercase (RstGetVariableName mlib[matid][subid] x)) "DIFFUSE") != undefined and (RstGetVariable mlib[matid][subid] x) != "" do --if the variable type is texmap, the map type is diffuse and the path is not undefined
					(
						varValue = RstGetVariable mlib[matid][subid] x--store the bitmap path
					)
				)
				mlib[matid][subid] = Standardmaterial () --change it to a standard material
				mlib[matid][subid].diffusemap = Bitmaptexture fileName:varValue --set the diffuse map to the value we found in the rage shader
				mlib[matid][subid].showInViewport = true
			)
			else
			(
				if classof mlib[matid][subid] == Standardmaterial then
				(
					if mlib[matid][subid].diffusemap != undefined do
					(
						varValue = mlib[matid][subid].diffusemap.filename
						if varValue != undefined do
						(
							mlib[matid][subid] = Standardmaterial () --change it to a standard material
							mlib[matid][subid].diffusemap = Bitmaptexture fileName:varValue --set the diffuse map to the value we found in the rage shader
							mlib[matid][subid].showInViewport = true
						)
					)
				)
				else()
			)
		)
	)
	else
	(
		if classof mlib[matid] == Rage_Shader then
		(
			varValue = ""--set an undefined value for the bitmap path
			
			for x=1 to RstGetVariableCount mlib[matid] do
			(
				if (uppercase (RstGetVariableType mlib[matid] x)) == "TEXMAP" and (findstring (uppercase (RstGetVariableName mlib[matid] x)) "DIFFUSE") != undefined and (RstGetVariable mlib[matid] x != "") do --if the variable type is texmap, the map type is diffuse and the path is not undefined
				(
					varValue = RstGetVariable mlib[matid] x--store the bitmap path
				)
			)
			mlib[matid] = Standardmaterial () --change it to a standard material
			mlib[matid].diffusemap = Bitmaptexture fileName:varValue --set the diffuse map to the value we found in the rage shader
			mlib[matid].showInViewport = true
		)
		else
		(
			if classof mlib[matid] == Standardmaterial then
			(
				if mlib[matid].diffusemap != undefined do
				(
					varValue = mlib[matid].diffusemap.filename
					if varValue != undefined do
					(
						mlib[matid] = Standardmaterial () --change it to a standard material
						mlib[matid].diffusemap = Bitmaptexture fileName:varValue --set the diffuse map to the value we found in the rage shader
						mlib[matid].showInViewport = true
					)
				)
			)
			else()
		)
	)
)--end switchRageToStd

-- ****************************************************************************************
--function to filter selection and switch materials
fn sortAndSwitch meshesToSort =
--meshesToSort = an array of objects
(
	if ((progBar != undefined) and (progBar.isDisplayed)) do (destroyDialog progBar)
	CreateDialog progBar width:300 Height:30
	progBar.prog.color = [10,210,10] --green
	
	meshesToChange = #()
	
	if meshesToSort.count > 0 do
	(
		for allSel=1 to meshesToSort.count do
		(
			if superClassOf meshesToSort[allSel] == GeometryClass do append meshesToChange meshesToSort[allSel]
		)
		
		if meshesToChange.count > 0 do
			(	
			print "vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv"
			print "Starting Texture Swtich"
			startTimer = timestamp()
			print ("Converting "+ (meshesToChange.count as string) + " mesh materials.")

			for selMesh=1 to meshesToChange.count do
			(
				if meshesToChange[selMesh].material != undefined do
				(
					mlib[24] = meshesToChange[selMesh].material
					switchRageToStd 24
					meshesToChange[selMesh].material = mlib[24]
				)
				progBar.prog.value = ((100* selMesh)/meshesToChange.count)
			)
			endTimer = timeStamp()
	
			print "Texture Switch Complete"
			format "Time taken: %s\n" ((endTimer - startTimer) / 1000.0)
			print "^^^^^^^^^^^^^^^^^^^^^^"
		)
	)
	(destroyDialog progBar)
)--end sortAndSwitch

-- ****************************************************************************************
--function to setup map for cs export
--copied code from cs_enviroment_setup.ms
fn csMapExport =
(
	--Unhide & unfreeze the dummy01 node
		max unhide all
		max unfreeze all
			
	--Select the original scene root, it can be called either Dummy01 or Dummy001
	try( 
			select $Point01 
			$.name = "PointOrig"
	)catch()

	try( 
			select $Point001 
			$.name = "PointOrig"
	)catch()

	--Copy the "Point Orig" and rename
			Copy $
			select $PointOrig001 
			$.name = "SetRoot"

	--Set selection filter to select the geo and parent selection to the setroot
			setSelectFilter 2 
			max select all
			$.parent = $SetRoot
			
	--Return Selection filter to all
			SetSelectFilter 1
			
	--Clear the selection
			clearSelection()
		
	--Create "PointZerod2"
			Point pos:[0,0,0] isSelected:on
			$.name = "PointZerod2"

	--Align Setroot to "PointZerod2"
			select $SetRoot
			$.pos = $PointZerod2.pos

	--Parent the "PointZerod2" &  "Point Orig" to the SetRoot 
			select  $PointZerod2
			$.parent = $SetRoot
			select $PointOrig
			$.parent = $SetRoot
			
	--Clear the selection
			clearSelection()
			
	--select the "PointOrig" & Get offset information 
			select $PointOrig
			offsetposition = $PointOrig.pos 
			Positionfilter = (offsetposition as string)
			Position_offset_values = filterstring Positionfilter "[ ]"
			PointOrigangle = $PointOrig.rotation as eulerAngles
			offsetrotation= PointOrigangle.Z
			Rotation_offset_values = (offsetrotation as string )
			
	--Time & user stamp 
			timedate = localtime 
			Updatedby = sysInfo.username
			Filename = maxFileName as string 
			Setname = filterString Filename "." 
		
	-- create an offset co-ordinate file 
	makeDir @"X:\gta5\art\animation\resources\sets\Offsets" 
	output_name =  ("X:\\gta5\\art\\animation\\resources\\sets\\Offsets\\"+ Setname[1] +".log")
	outputFile = createfile output_name
		format (("<<<<<< " +Setname[1] +" >>>>>>" )+"\n") to:outputFile
		format (("Last updated by " + Updatedby + " on the " + timedate)+"\n") to:outputFile
		format (("" )+"\n") to:outputFile
		format (("Position Offset = " + Position_offset_values[1] )+"\n") to:outputFile
		format (("Rotation Offset = " + Rotation_offset_values )+"\n") to:outputFile
	close outputFile
)--csMapExport


fn cleanAmbient = (
	
	print "Awesome."
	delete $SkinData*
	temp1 = $TEMPLATE*
	
	if temp1.count != 0 do (
		amb_fixUIPos()
	)
	
	delete ($*'-L'*/...* as array)
	delete ($accs_* as array)
	delete ($decl_* as array)
	delete ($feet_* as array)
	delete ($hair_* as array)
	delete ($jbib_* as array)
	delete ($lowr_* as array)
	delete ($p_* as array)
	delete ($task_* as array)
	delete ($uppr_* as array)
	delete ($Target00* as array)
	
	updateObjects = objects
	for i in updateObjects do (
		i.isHidden = False
		i.showFrozenInGray = false
		i.showVertexColors = false
		i.displayByLayer = false
		deletekeys i
		print ("Keys deleted from " + i.name)
	)
	
	for i in ($head_00* as array) do (
		if i.name[8] != "0" do (
			i.isHidden = True
		)
	)
	
	messagebox "Done."
	
)