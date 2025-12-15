-- Rockstar Anim Export
-- Rockstar North
-- 16/5/2005
-- by Greg Smith
-- by Luke Openshaw
-- by Marissa Warner-Wu

-- animation export

filein "rockstar/export/settings.ms"
filein "pipeline/export/peds/validation.ms"
filein "pipeline/export/rb_image.ms"
filein "rockstar/export/ragebuilder.ms"
filein "rockstar/util/pedbonetag.ms"
filein "rockstar/util/anim.ms"
filein "rockstar/util/material.ms"
filein "pipeline/util/string.ms"
filein "pipeline/util/file.ms"
filein "pipeline/util/xml.ms"
filein "rockstar/util/rexreport.ms"

filein "pipeline/util/rb_script_generator.ms"
filein "pipeline/util/xml.ms"

RsDefTransTol = 0.0005
RsDefRotTol = 0.0005

RsInitBoneSet = #()
RsCutsBatchWarnings = #()
suppressWarnings = false

RsDefaultTransTolerances = #()
RsDefaultTransToleranceNames = #()
RsDefaultRotTolerances = #()
RsDefaultRotToleranceNames = #()
RsDoNotExportBoneList = #("l_calf_roll", "r_calf_roll", "char_l_foretwist", "l_armroll", "r_armroll", "neck_roll", "l_upperarmroll", "r_upperarmroll", "char_l_toe0nub", "char_r_toe0nub", "char_l_finger0nub", "char_r_finger0nub", "char_l_finger1nub", "char_r_finger1nub", "char_l_finger2nub", "char_r_finger2nub", "char_l_finger3nub", "char_r_finger3nub", "char_headnub")
RsTolerancePath = "X:\\gta\\gta_art\\anim\\tolerances\\"
RsFaceExportList = #("l_loCheekJnt", "r_loCheekJnt", "l_cornerLipJnt", "r_cornerLipJnt", "l_uppLipJnt", "r_uppLipJnt", "l_browbJnt", "l_browaJnt", "C_forehead", "l_EyeJnt", "l_uppCheekJnt", "l_uppLidJnt", "l_loLidJnt", "r_browaJnt", "r_EyeJnt", "r_uppLidJnt", "r_loLidJnt", "r_browbJnt", "r_uppCheekJnt", "C_jawJnt", "C_tongue_a_Jnt", "C_tongue_b_Jnt", "r_loLipJnt", "l_loLipJnt")
RsAltFaceExportList = #("FB_C_Brow", "FB_C_Cheeks", "FB_L_Brow", "FB_L_Crn_Mouth", "FB_L_Eyeball", "FB_L_Eyelid", "FB_R_Brow", "FB_R_Crn_Mouth", "FB_R_Eyeball", "FB_R_Eyelid", "FB_L_LipUpper", "FB_R_LipLower", "FB_L_LipLower", "FB_R_LipUpper", "FB_C_Jaw", "PointFB_C_Jaw", "PointFB_L_LipLower", "PointFB_R_LipLower", "PointFB_L_LipUpper", "PointFB_R_LipUpper")


-- For conversion form old to new rig
RsBipedBones = #( "Char", "Char Pelvis", "Char L Thigh", "Char L Calf", "Char L Foot", "Char L Toe0", "Char L Toe0Nub", 
				"L Calf Roll", "Char R Thigh", "Char R Calf", "Char R Foot", "Char R Toe0", "Char R Toe0Nub", "R Calf Roll", 
				"", "", "", "", "Char Spine", "Char Spine1", "Char Spine2", "Char Spine3", "Char Neck", "Neck_Roll", "", 
				"Char Head", "Char HeadNub", "Char L Clavicle", "Char L UpperArm", "Char L Forearm", "Char L Hand", "Char L ForeTwist",
				"L UpperArmRoll", "L ArmRoll", "", "Char R Clavicle", "Char R UpperArm", "Char R Forearm", "Char R Hand", 
				"Char R ForeTwist", "R UpperArmRoll", "R ArmRoll", "", "Char R Finger0", "Char R Finger01", "Char R Finger02",
				"Char R Finger0Nub", "Char R Finger1", "Char R Finger11", "Char R Finger12", "Char R Finger1Nub", "Char R Finger2",
				"Char R Finger21", "Char R Finger22", "Char R Finger2Nub", "Char R Finger3", "Char R Finger31", "Char R Finger32",
				"Char R Finger3Nub", "", "", "", "FB_C_Brow", "FB_C_Cheeks", "FB_L_Brow", "FB_L_Crn_Mouth", "FB_L_Eyeball", "FB_L_Eyelid",
				"FB_R_Brow", "FB_R_Crn_Mouth", "FB_R_Eyeball", "FB_R_Eyelid", "PointFB_C_Jaw", "FB_C_Jaw", "PointFB_R_LipLower", "FB_R_LipLower",
				"PointFB_L_LipLower", "FB_L_LipLower", "PointFB_L_LipUpper", "FB_L_LipUpper", "PointFB_R_LipUpper", "FB_R_LipUpper", "Extra_01",
				"Extra_02", "Extra_03" )
				
RsBipedBonesFullBody = #( "Char", "Char Pelvis", "Char L Thigh", "Char L Calf", "Char L Foot", "Char L Toe0", "Char L Toe0Nub", 
				"L Calf Roll", "Char R Thigh", "Char R Calf", "Char R Foot", "Char R Toe0", "Char R Toe0Nub", "R Calf Roll", 
				"", "", "", "", "Char Spine", "Char Spine1", "Char Spine2", "Char Spine3", "Char Neck", "Neck_Roll", "", 
				"Char Head", "Char HeadNub", "Char L Clavicle", "Char L UpperArm", "Char L Forearm", "Char L Hand", "Char L ForeTwist",
				"L UpperArmRoll", "L ArmRoll", "", "Char R Clavicle", "Char R UpperArm", "Char R Forearm", "Char R Hand", 
				"Char R ForeTwist", "R UpperArmRoll", "R ArmRoll", "", "Char R Finger0", "Char R Finger01", "Char R Finger02",
				"Char R Finger0Nub", "Char R Finger1", "Char R Finger11", "Char R Finger12", "Char R Finger1Nub", "Char R Finger2",
				"Char R Finger21", "Char R Finger22", "Char R Finger2Nub", "Char R Finger3", "Char R Finger31", "Char R Finger32",
				"Char R Finger3Nub" )				
		
RsBoneBones = #( 	"SKEL_ROOT", "SKEL_Pelvis", "SKEL_L_Thigh", "SKEL_L_Calf", "SKEL_L_Foot", "SKEL_L_Toe0", "", "RB_L_CalfRoll", "SKEL_R_Thigh", 
		"SKEL_R_Calf", "SKEL_R_Foot", "SKEL_R_Toe0", "", "RB_L_CalfRoll", "RB_L_ThighRoll", "RB_R_ThighRoll", "RB_L_BumRoll", "RB_R_BumRoll",
		"SKEL_Spine0", "SKEL_Spine1", "SKEL_Spine2", "SKEL_Spine3", "SKEL_Neck_1", "", "SKEL_Neck_2", "SKEL_Head", "", "SKEL_L_Clavicle", 
		"SKEL_L_UpperArm", "SKEL_L_Forearm", "SKEL_L_Hand", "RB_L_ForeArmRoll", "", "RB_L_ArmRoll", "PH L Hand", "SKEL_R_Clavicle", "SKEL_R_UpperArm",
		"SKEL_R_Forearm", "SKEL_R_Hand", "RB_R_ForeArmRoll", "", "RB_R_ArmRoll", "PH R Hand", "SKEL_R_Finger00", "SKEL_R_Finger01", "SKEL_R_Finger02",
		"", "SKEL_R_Finger10", "SKEL_R_Finger11", "SKEL_R_Finger12", "", "SKEL_R_Finger20", "SKEL_R_Finger21", "SKEL_R_Finger22", "", "SKEL_R_Finger30",
		"SKEL_R_Finger31", "SKEL_R_Finger32", "", "SKEL_R_Finger40", "SKEL_R_Finger41", "SKEL_R_Finger42", "", "", "", "", "", "", "", "", "", "", "", "",
		"", "", "", "", "", "", "", "", "", "", "" )


RsBatchAnimErrors = #()
RsBatchBlend = false
RsShaveInterval = Interval 0 0
RsLoadSaveInitDir = RsConfigGetAnimDir() + "exported_bips/in.bip"

RsAnimResourceQueue = #()
RsCutPropResourceQueue = #()
RsSelSetArrayAsStrings = #()

global DO_NOT_RESOURCE_STR = "_DO_NOT_RESOURCE"


struct SceneInfoStruct (sceneName, charName)


--////////////////////////////////////////////////////////////
fn RsLoadToleranceFile inputfilename isdefault:false = (
		
	trackfile = openfile inputfilename mode:"r"
	
	
	if trackfile == undefined then (

		messagebox "couldnt open the tolerance file to read from"
	) else (

		state = #readingNone

		while eof trackfile == false do (

			trackfileline = readline trackfile

			if trackfileline == "[TransTolerances]" then (

				state = #readingTrans
			) else if trackfileline == "[RotTolerances]" then (

				state = #readingRot
			) else if trackfileline != "[/TransTolerances]" and trackfileline != "[/RotTolerances]" then (

				readingTokens = filterstring trackfileline "="
				foundObj = getnodebyname readingTokens[1] exact:true

				if foundObj != undefined then (

					buf = getuserpropbuffer foundObj

					if buf[buf.count] != "\n" then

						buf = buf + "\r\n"

						setuserpropbuffer foundObj buf
					end

					if state == #readingTrans then (

						setuserprop foundObj "exportTransTolerance" (readingTokens[2] as float)
						
						if isdefault then (
						
							append RsDefaultTransToleranceNames readingTokens[1]
							append RsDefaultTransTolerances (readingTokens[2] as float)
						)
						
					) else if state == #readingRot then (

						setuserprop foundObj "exportRotTolerance" (readingTokens[2] as float)
						
						if isdefault then (
						
							append RsDefaultRotToleranceNames readingTokens[1]
							append RsDefaultRotTolerances (readingTokens[2] as float)
						)						
					)
				)
			)
		)

		close trackfile			
	)
)

--////////////////////////////////////////////////////////////
fn RsFindParentMostBoneForExportRec rootbone = (

	while rootbone.parent != rootnode and rootbone.parent != undefined do (
	
		rootbone = rootbone.parent
	)
	
	rootbone
)

--////////////////////////////////////////////////////////////
fn RsGetDepth obj = (

	depth = 0
	
	if obj != undefined then (

		depth = 1

		while (obj.parent != rootnode) and (obj.parent != undefined) do (

			obj = obj.parent
			depth = depth + 1
		)
	)
	
	depth
)

--////////////////////////////////////////////////////////////
fn RsFindParentMostBoneForExport selset = (

	highest = undefined
	
	for obj in selset do (
	
		parentmost = RsFindParentMostBoneForExportRec obj
		
		if highest == undefined or RsGetDepth highest > RsGetDepth obj then (
		
			highest = parentmost
		)
	)
	
	highest
)

--////////////////////////////////////////////////////////////
fn RsFindParentMostBone rootbone = (

	while classof rootbone.parent == Biped_Object or classof rootbone.parent == BoneGeometry do (
	
		rootbone = rootbone.parent
	)
	
	rootbone
)

--////////////////////////////////////////////////////////////
fn RsFindFirstValidBoneForTracksRec rootbone = (

	if classof rootbone == Biped_Object or classof rootbone == BoneGeometry then (
		print rootbone
		if rootbone.controller.keys.count > 0 then (
		
			return rootbone
		)
		
		for childobj in rootbone.children do (
		
			retobj = RsFindFirstValidBoneForTracksRec childobj
			
			if retobj != undefined then (
			
				return retobj
			)
		)
	)
	
	undefined
)

--////////////////////////////////////////////////////////////
fn RsFindFirstValidBoneForTracks rootbone = (

	if classof rootbone == Biped_Object or classof rootbone == BoneGeometry then (
		
		if rootbone.controller.keys.count > 0 then (
		
			return rootbone
		)
		
		for childobj in rootbone.children do (
		
			retobj = RsFindFirstValidBoneForTracksRec childobj
			
			if retobj != undefined then (
			
				return retobj
			)
		)
		
		return rootbone
	)
	
	undefined
)

--////////////////////////////////////////////////////////////
fn RsGetAnimFlagsForClip selbone = (

	checkobj = RsFindParentMostBone selbone
--	checkobj = RsFindFirstValidBoneForTracks checkobj
	
	flags = 0
	
	if checkobj != undefined then (
	
		numnotetrks = numnotetracks checkobj	
		
		if numnotetrks > 0 then (
		
			foundEffectKeys = false
			
			for i = 1 to numnotetrks do (					
			
				notetrk = getnotetrack checkobj i
				if notetrk.name == "Event_Track" then (
					if notetrk.keys.count > 0 then flags = flags + 2
				)
				else if notetrk.name == "Audio_Track" then (
					if notetrk.keys.count > 0 then flags = flags + 8			
				)
				else if notetrk.name == "GestureSpeakerTrack" then (
					if notetrk.keys.count > 0 then flags = flags + 16			
				)
				else if notetrk.name == "GestureListenerTrack" then (
					if notetrk.keys.count > 0 then flags = flags + 32			
				)
				else if notetrk.name == "FacialSpeakerTrack" then (
					if notetrk.keys.count > 0 then flags = flags + 64			
				)
				else if notetrk.name == "FacialListenerTrack" then (
					if notetrk.keys.count > 0 then flags = flags + 128							
				)
				else if notetrk.name == "AmbientFlags_Track" then (
					if notetrk.keys.count > 0 then flags = flags + 256
				)
			)
		)
	)
	extraMoverNode = getnodebyname "mover" exact:true
		
	if extraMoverNode != undefined then flags = flags + 4
	
	flags
)

--////////////////////////////////////////////////////////////
fn RsGetAnimFlags selbone = (

	checkobj = RsFindParentMostBone selbone
--	checkobj = RsFindFirstValidBoneForTracks checkobj
	
	flags = 0
	
	if checkobj != undefined then (
	
		numnotetrks = numnotetracks checkobj	
		
		if numnotetrks > 0 then (
		
			flags = flags + 2

			foundEffectKeys = false
			
			for i = 1 to numnotetrks do (					
			
				notetrk = getnotetrack checkobj i
				
				if notetrk.name == "Event_Track" then (
				
					for notetrkkey in notetrk.keys do (
										
						checkVal = notetrkkey.value as integer
						
						if checkVal != undefined then (
					
							if 	(bit.and checkVal (bit.shift 1 20) > 0) or \
								(bit.and checkVal (bit.shift 1 21) > 0) or \
								(bit.and checkVal (bit.shift 1 22) > 0) or \
								(bit.and checkVal (bit.shift 1 23) > 0) or \
								(bit.and checkVal (bit.shift 1 24) > 0) or \
								(bit.and checkVal (bit.shift 1 25) > 0) or \
								(bit.and checkVal (bit.shift 1 26) > 0) then (
	
								foundEffectKeys = true
							)
						)
					)
				)
			)
			
			if foundEffectKeys then (
			
				flags = flags + 512
			)
		)
	)
	
	extraMoverNode = getnodebyname "mover" exact:true
	
	if extraMoverNode != undefined then flags = flags + 4
	
	flags
)

rollout RsAnimRoll "Anim Export"
(


	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	button btnLoadBip "Load Bip"
	checkbox chkExportClipsOnly "Only Export Clips" visible:true
	checkbox chkUncompress "Export Uncompressed" visible:false
	checkbox chkAdditive "Additive" 
	button btnSaveBip "Save Bip"
	dropdownlist cboSkelType items:#("PLAYER.MAX", "MALE.MAX", "FEMALE.MAX") 
	button btnExport "Export"
	button btnBuildAll "Build All"
	button btnPatch "Patch"
	checkbox chkRange "Ranged"
	checkbox chkBlendShape "Blend Shape Only"
	checkbox chkBlendShapeToggle "Blend Shape"
	checkbox chkBikeAnim "Is Bike Anim"
	spinner spnStart "Start" range:[0,10000.0,0.0] scale:1.0
	spinner spnEnd "End" range:[0,10000.0,0.0] scale:1.0
	button btnExportCsHead "Export CS Head"
	button btnBuildCsImage "Build CS Image"
	spinner spnBeginShave pos:[10,420]range:[0,10000.0,0.0] scale:1.0
	spinner spnEndShave pos:[10,440] range:[0,10000.0,0.0] scale:1.0
	button btnShave "Shave" pos:[105,430]
	
	
	
	
	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////
	
	
	
	fn AddController axis timeValue channelstr newMoverNode keyIdx type = (
		
		tokenList = filterstring channelstr " "
		for i=1 to tokenlist.count do (
				if tokenlist[i] == "\n" then deleteitem tokenlist i
		)
		
		
		mvalue = tokenList[1] as number
		inTangent = tokenList[2] as number
		outTangent = tokenList[3] as number
		inTangentType = (substring tokenList[4] 2 (tokenList[4].count - 1)) as Name
		outTangentType = (substring tokenList[5] 2 (tokenList[5].count - 1)) as Name
		inTangentLength = tokenList[6] as number
		outTangentLength = tokenList[7] as number
		freeHandle = tokenList[8] as BooleanClass
		x_locked = tokenList[9] as BooleanClass
		y_locked = tokenList[10] as BooleanClass
		z_locked = tokenList[11] as BooleanClass
		constantVelocity = tokenList[12] as BooleanClass
		
		
		newKey == undefined
		if type == "pos" then (
			if axis == "x" then (
				addnewkey newMoverNode.position.controller.x_position.controller.keys timeValue
				newKey = newMoverNode.position.controller.x_position.controller.keys[keyIdx]	
			)
			else if axis == "y" then (
				addnewkey newMoverNode.position.controller.y_position.controller.keys timeValue
				newKey = newMoverNode.position.controller.y_position.controller.keys[keyIdx]	
			)
			else if axis == "z" then (
				addnewkey newMoverNode.position.controller.z_position.controller.keys timeValue
				newKey = newMoverNode.position.controller.z_position.controller.keys[keyIdx]	
			)
			else (
				messagebox ("Invalid axis (" + (axis as string) + ") supplied in AddPosController.  move3 entries may not be keyed correctly.")
			)
		)
		else if type == "rot" then (
			
			if axis == "x" then (
				addnewkey newMoverNode.rotation.controller.x_rotation.controller.keys timeValue
				newKey = newMoverNode.rotation.controller.x_rotation.controller.keys[keyIdx]	
			)
			else if axis == "y" then (
				addnewkey newMoverNode.rotation.controller.y_rotation.controller.keys timeValue
				newKey = newMoverNode.rotation.controller.y_rotation.controller.keys[keyIdx]	
			)
			else if axis == "z" then (
				addnewkey newMoverNode.rotation.controller.z_rotation.controller.keys timeValue
				newKey = newMoverNode.rotation.controller.z_rotation.controller.keys[keyIdx]	
			)
			else (
				messagebox ("Invalid axis (" + (axis as string) + ") supplied in AddPosController.  move3 entries may not be keyed correctly.")
			)
		)
		
		
		if newKey != undefined then (
		
			newKey.value = mvalue
			newKey.inTangent = inTangent
			newKey.outTangent = outTangent
			newKey.inTangentLength = inTangentLength
			newKey.outTangentLength = outTangentLength
			newKey.freeHandle = freeHandle
			newKey.x_locked = x_locked
			newKey.y_locked = y_locked
			newKey.z_locked = z_locked
			newKey.constantVelocity = constantVelocity
			newKey.inTangentType = inTangentType
			newKey.outTangentType = outTangentType
		)
		
		
	)
	
	--------------------------------------------------------------------------------------------
	-- Retrieve mover node data as srtings for storage as proeprties.  This should
	-- be temprorary as the move to MB will mean we can store the mover as animation
	--------------------------------------------------------------------------------------------
	fn GetMoverKeysAsString = (
		moverHeader = #()
		moverKeyMegaString = ""

		moverNode = getnodebyname "mover" exact:true
		if moverNode != undefined then (
			parentNodeName = "undefined"

			if moverNode.parent != undefined then (

				parentNodeName = moverNode.parent.name
			)
		

			posCtrl = moverNode.position.controller
			rotCtrl = moverNode.rotation.controller

			numKeysPos = posCtrl.x_position.controller.keys.count
			numKeysRot = rotCtrl.x_rotation.controller.keys.count

			if posCtrl.x_position.controller.keys.count == numKeysPos and posCtrl.y_position.controller.keys.count == numKeysPos and posCtrl.z_position.controller.keys.count == numKeysPos and rotCtrl.x_rotation.controller.keys.count == numKeysRot and rotCtrl.y_rotation.controller.keys.count == numKeysRot and rotCtrl.z_rotation.controller.keys.count == numKeysRot then (

				startPos = 1

				moverHeader = "[move3 " + (numKeysPos as string) + " " + (numKeysRot as string) + " " + parentNodeName + "]" 

				moverKeyMegaString = moverHeader 

				for i = startPos to numKeysPos do (

					keyTime = posCtrl.x_position.controller.keys[i].time

					xKey = posCtrl.x_position.controller.keys[i]
					xValue = xKey.value
					xinTangent = xKey.inTangent
					xoutTangent = xKey.outTangent
					xinTangentType = xKey.inTangentType
					xoutTangentType = xKey.outTangentType
					xinTangentLength = xKey.inTangentLength
					xoutTangentLength = xKey.outTangentLength
					if xKey.freeHandle == true then xfreeHandle = "t"
					else xfreeHandle = "f"
					if xKey.x_locked == true then xx_locked = "t"
					else xx_locked = "f"
					if xKey.y_locked == true then xy_locked = "t"
					else xy_locked = "f"
					if xKey.z_locked == true then xz_locked = "t"
					else xz_locked = "f"
					if xKey.constantVelocity == true then xconstantVelocity = "t"
					else xconstantVelocity = "f"
					--xfreeHandle = xKey.freeHandle
					--xx_locked = xKey.x_locked
					--xy_locked = xKey.y_locked
					--xz_locked = xKey.z_locked
					--xconstantVelocity = xKey.constantVelocity

					yKey = posCtrl.y_position.controller.keys[i]
					yValue = yKey.value
					yinTangent = yKey.inTangent
					youtTangent = yKey.outTangent
					yinTangentType = yKey.inTangentType
					youtTangentType = yKey.outTangentType
					yinTangentLength = yKey.inTangentLength
					youtTangentLength = yKey.outTangentLength
					if yKey.freeHandle == true then yfreeHandle = "t"
					else yfreeHandle = "f"
					if yKey.x_locked == true then yx_locked = "t"
					else yx_locked = "f"
					if yKey.y_locked == true then yy_locked = "t"
					else yy_locked = "f"
					if yKey.z_locked == true then yz_locked = "t"
					else yz_locked = "f"
					if yKey.constantVelocity == true then yconstantVelocity = "t"
					else yconstantVelocity = "f"
					--yfreeHandle = yKey.freeHandle
					--yx_locked = yKey.x_locked
					--yy_locked = yKey.y_locked
					--yz_locked = yKey.z_locked
					--yconstantVelocity = yKey.constantVelocity

					zKey = posCtrl.z_position.controller.keys[i]
					zValue = zKey.value
					zinTangent = zKey.inTangent
					zoutTangent = zKey.outTangent
					zinTangentType = zKey.inTangentType
					zoutTangentType = zKey.outTangentType
					zinTangentLength = zKey.inTangentLength
					zoutTangentLength = zKey.outTangentLength
					if zKey.freeHandle == true then zfreeHandle = "t"
					else zfreeHandle = "f"
					if zKey.x_locked == true then zx_locked = "t"
					else zx_locked = "f"
					if zKey.y_locked == true then zy_locked = "t"
					else zy_locked = "f"
					if zKey.z_locked == true then zz_locked = "t"
					else zz_locked = "f"
					if zKey.constantVelocity == true then zconstantVelocity = "t"
					else zconstantVelocity = "f"
					--zfreeHandle = zKey.freeHandle
					--zx_locked = zKey.x_locked 
					--zy_locked = zKey.y_locked
					--zz_locked = zKey.z_locked
					--zconstantVelocity = zKey.constantVelocity

					tempLine = ""
					tempLine = (keyTime as string) + " " 
					tempLine = tempLine + (xValue as string) + " " +  (xinTangent as string) + " " + (xoutTangent as string) + " " + (xinTangentType as string) + " " + (xoutTangentType as string) + " " + (xinTangentLength as string) + " " + (xoutTangentLength as string) + " " + (xfreeHandle as string) + " " + (xx_locked as string) + " " + (xy_locked as string) + " " + (xz_locked as string) + " " + (xconstantVelocity as string) + " "  
					tempLine = tempLine + (yValue as string) + " " +  (yinTangent as string) + " " + (youtTangent as string) + " " + (yinTangentType as string) + " " + (youtTangentType as string) + " " + (yinTangentLength as string) + " " + (youtTangentLength as string) + " " + (yfreeHandle as string) + " " + (yx_locked as string) + " " + (yy_locked as string) + " " + (yz_locked as string) + " " + (yconstantVelocity as string) + " "  
					tempLine = tempLine + (zValue as string) + " " +  (zinTangent as string) + " " + (zoutTangent as string) + " " + (zinTangentType as string) + " " + (zoutTangentType as string) + " " + (zinTangentLength as string) + " " + (zoutTangentLength as string) + " " + (zfreeHandle as string) + " " + (zx_locked as string) + " " + (zy_locked as string) + " " + (zz_locked as string) + " " + (zconstantVelocity as string)

					moverKeyMegaString = moverKeyMegaString + "," + tempLine
				)
				
				for i = startPos to numKeysRot do (
				
					keyTime = rotCtrl.x_rotation.controller.keys[i].time

					xKey = rotCtrl.x_rotation.controller.keys[i]
					xValue = xKey.value
					xinTangent = xKey.inTangent
					xoutTangent = xKey.outTangent
					xinTangentType = xKey.inTangentType
					xoutTangentType = xKey.outTangentType
					xinTangentLength = xKey.inTangentLength
					xoutTangentLength = xKey.outTangentLength
					
					if xKey.freeHandle == true then xfreeHandle = "t"
					else xfreeHandle = "f"
					if xKey.x_locked == true then xx_locked = "t"
					else xx_locked = "f"
					if xKey.y_locked == true then xy_locked = "t"
					else xy_locked = "f"
					if xKey.z_locked == true then xz_locked = "t"
					else xz_locked = "f"
					if xKey.constantVelocity == true then xconstantVelocity = "t"
					else xconstantVelocity = "f"
					--xfreeHandle = xKey.freeHandle
					--xx_locked = xKey.x_locked
					--xy_locked = xKey.y_locked
					--xz_locked = xKey.z_locked
					--xconstantVelocity = xKey.constantVelocity

					yKey = rotCtrl.y_rotation.controller.keys[i]
					yValue = yKey.value
					yinTangent = yKey.inTangent
					youtTangent = yKey.outTangent
					yinTangentType = yKey.inTangentType
					youtTangentType = yKey.outTangentType
					yinTangentLength = yKey.inTangentLength
					youtTangentLength = yKey.outTangentLength
					if yKey.freeHandle == true then yfreeHandle = "t"
					else yfreeHandle = "f"
					if yKey.x_locked == true then yx_locked = "t"
					else yx_locked = "f"
					if yKey.y_locked == true then yy_locked = "t"
					else yy_locked = "f"
					if yKey.z_locked == true then yz_locked = "t"
					else yz_locked = "f"
					if yKey.constantVelocity == true then yconstantVelocity = "t"
					else yconstantVelocity = "f"
					--yfreeHandle = yKey.freeHandle
					--yx_locked = yKey.x_locked
					--yy_locked = yKey.y_locked
					--yz_locked = yKey.z_locked
					--yconstantVelocity = yKey.constantVelocity

					zKey = rotCtrl.z_rotation.controller.keys[i]
					zValue = zKey.value
					zinTangent = zKey.inTangent
					zoutTangent = zKey.outTangent
					zinTangentType = zKey.inTangentType
					zoutTangentType = zKey.outTangentType
					zinTangentLength = zKey.inTangentLength
					zoutTangentLength = zKey.outTangentLength
					if zKey.freeHandle == true then zfreeHandle = "t"
					else zfreeHandle = "f"
					if zKey.x_locked == true then zx_locked = "t"
					else zx_locked = "f"
					if zKey.y_locked == true then zy_locked = "t"
					else zy_locked = "f"
					if zKey.z_locked == true then zz_locked = "t"
					else zz_locked = "f"
					if zKey.constantVelocity == true then zconstantVelocity = "t"
					else zconstantVelocity = "f"
					--zfreeHandle = zKey.freeHandle
					--zx_locked = zKey.x_locked
					--zy_locked = zKey.y_locked
					--zz_locked = zKey.z_locked
					--zconstantVelocity = zKey.constantVelocity

					tempLine = ""
					tempLine = (keyTime as string) + " " 
					tempLine = tempLine + (xValue as string) + " " +  (xinTangent as string) + " " + (xoutTangent as string) + " " + (xinTangentType as string) + " " + (xoutTangentType as string) + " " + (xinTangentLength as string) + " " + (xoutTangentLength as string) + " " + (xfreeHandle as string) + " " + (xx_locked as string) + " " + (xy_locked as string) + " " + (xz_locked as string) + " " + (xconstantVelocity as string) + " "  
					tempLine = tempLine + (yValue as string) + " " +  (yinTangent as string) + " " + (youtTangent as string) + " " + (yinTangentType as string) + " " + (youtTangentType as string) + " " + (yinTangentLength as string) + " " + (youtTangentLength as string) + " " + (yfreeHandle as string) + " " + (yx_locked as string) + " " + (yy_locked as string) + " " + (yz_locked as string) + " " + (yconstantVelocity as string) + " "  
					tempLine = tempLine + (zValue as string) + " " +  (zinTangent as string) + " " + (zoutTangent as string) + " " + (zinTangentType as string) + " " + (zoutTangentType as string) + " " + (zinTangentLength as string) + " " + (zoutTangentLength as string) + " " + (zfreeHandle as string) + " " + (zx_locked as string) + " " + (zy_locked as string) + " " + (zz_locked as string) + " " + (zconstantVelocity as string)
					
					moverKeyMegaString = moverKeyMegaString + "," + tempLine
				)

			)
		
		)
		return moverKeyMegaString

	)
	
	--------------------------------------------------------------------------------------------
	-- Create a mover node from a string
	--------------------------------------------------------------------------------------------
	fn CreateMoverFromString moverstr = (
		if moverstr != "" then (
			
			tokens = filterstring moverstr ","
			
			tokenList = filterstring tokens[1] " "
			numPosKeys = tokenList[2] as number
			numRotKeys = tokenList[3] as number
			nameParent = ""

			for i = 4 to tokenList.count do (

				if i > 4 then (

					nameParent = nameParent + " "
				)

				nameParent = nameParent + tokenList[i]
			)

			nameParent = substring nameParent 1 (nameParent.count - 1)
			nodeParent = getnodebyname nameParent exact:true
			
			moverNode = getnodebyname "mover" exact:true
			
			if moverNode != undefined then (

				delete moverNode
			)


			newMoverNode = Dummy()
			newMoverNode.name = "mover"
			newMoverNode.parent = nodeParent
			newMoverNode.boxsize = [.3,.3,.3]

			for i = 1 to numPosKeys do (
				j = i+1
				linebuffer = tokens[j]
				
				tokenList = filterstring linebuffer " "
				
				tokenList[1] = substring tokenList[1] 1 (tokenList[1].count - 1)
				timeValue = (tokenList[1] as number) as time

				xValue = tokenList[2] as number
				xinTangent = tokenList[3] as number
				xoutTangent = tokenList[4] as number
				xinTangentType = tokenList[5] as Name
				xoutTangentType = tokenList[6] as Name
				xinTangentLength = tokenList[7] as number
				xoutTangentLength = tokenList[8] as number
				if tokenList[9] == "t" or tokenList[9] == "true" then xfreeHandle = true
				else xfreeHandle = false
				if tokenList[10] == "t" or tokenList[10] == "true" then xx_locked = true
				else xx_locked = false
				if tokenList[11] == "t" or tokenList[11] == "true" then xy_locked = true
				else xy_locked = false
				if tokenList[12] == "t" or tokenList[12] == "true" then xz_locked = true
				else xz_locked = false
				if tokenList[13] == "t" or tokenList[13] == "true" then xconstantVelocity = true
				else xconstantVelocity = false
				--xfreeHandle = tokenList[9] as BooleanClass
				--xx_locked = tokenList[10] as BooleanClass
				--xy_locked = tokenList[11] as BooleanClass
				--xz_locked = tokenList[12] as BooleanClass
				--xconstantVelocity = tokenList[13] as BooleanClass

				addnewkey newMoverNode.position.controller.x_position.controller.keys timeValue
				xNewKey = newMoverNode.position.controller.x_position.controller.keys[i]									
				xNewKey.value = xValue
				xNewKey.inTangent = xinTangent
				xNewKey.outTangent = xoutTangent
				xNewKey.inTangentLength = xinTangentLength
				xNewKey.outTangentLength = xoutTangentLength
				xNewKey.freeHandle = xfreeHandle
				xNewKey.x_locked = xx_locked
				xNewKey.y_locked = xy_locked
				xNewKey.z_locked = xz_locked
				xNewKey.constantVelocity = xconstantVelocity
				xNewKey.inTangentType = xinTangentType
				xNewKey.outTangentType = xoutTangentType

				yValue = tokenList[14] as number
				yinTangent = tokenList[15] as number
				youtTangent = tokenList[16] as number
				yinTangentType = tokenList[17] as Name
				youtTangentType = tokenList[18] as Name
				yinTangentLength = tokenList[19] as number
				youtTangentLength = tokenList[20] as number
				if tokenList[21] == "t" or tokenList[21] == "true" then yfreeHandle = true
				else yfreeHandle = false
				if tokenList[22] == "t" or tokenList[22] == "true" then yx_locked = true
				else yx_locked = false
				if tokenList[23] == "t" or tokenList[23] == "true" then yy_locked = true
				else yy_locked = false
				if tokenList[24] == "t" or tokenList[24] == "true" then yz_locked = true
				else yz_locked = false
				if tokenList[25] == "t" or tokenList[25] == "true" then yconstantVelocity = true
				else yconstantVelocity = false
				--yfreeHandle = tokenList[21] as BooleanClass
				--yx_locked = tokenList[22] as BooleanClass
				--yy_locked = tokenList[23] as BooleanClass
				--yz_locked = tokenList[24] as BooleanClass
				--yconstantVelocity = tokenList[25] as BooleanClass

				addnewkey newMoverNode.position.controller.y_position.controller.keys timeValue
				yNewKey = newMoverNode.position.controller.y_position.controller.keys[i]									
				yNewKey.value = yValue
				yNewKey.inTangent = yinTangent
				yNewKey.outTangent = youtTangent
				yNewKey.inTangentLength = yinTangentLength
				yNewKey.outTangentLength = youtTangentLength
				yNewKey.freeHandle = yfreeHandle
				yNewKey.x_locked = yx_locked
				yNewKey.y_locked = yy_locked
				yNewKey.z_locked = yz_locked
				yNewKey.constantVelocity = yconstantVelocity
				yNewKey.inTangentType = yinTangentType
				yNewKey.outTangentType = youtTangentType

				zValue = tokenList[26] as number
				zinTangent = tokenList[27] as number
				zoutTangent = tokenList[28] as number
				zinTangentType = tokenList[29] as Name
				zoutTangentType = tokenList[30] as Name
				zinTangentLength = tokenList[31] as number
				zoutTangentLength = tokenList[32] as number
				if tokenList[33] == "t" or tokenList[33] == "true" then zfreeHandle = true
				else zfreeHandle = false
				if tokenList[34] == "t" or tokenList[34] == "true" then zx_locked = true
				else zx_locked = false
				if tokenList[35] == "t" or tokenList[35] == "true" then zy_locked = true
				else zy_locked = false
				if tokenList[36] == "t" or tokenList[36] == "true" then zz_locked = true
				else zz_locked = false
				if tokenList[37] == "t" or tokenList[37] == "true" then zconstantVelocity = true
				else zconstantVelocity = false
				--zfreeHandle = tokenList[33] as BooleanClass
				--zx_locked = tokenList[34] as BooleanClass
				--zy_locked = tokenList[35] as BooleanClass
				--zz_locked = tokenList[36] as BooleanClass
				--zconstantVelocity = tokenList[37] as BooleanClass

				addnewkey newMoverNode.position.controller.z_position.controller.keys timeValue
				zNewKey = newMoverNode.position.controller.z_position.controller.keys[i]									
				zNewKey.value = zValue
				zNewKey.inTangent = zinTangent
				zNewKey.outTangent = zoutTangent
				zNewKey.inTangentLength = zinTangentLength
				zNewKey.outTangentLength = zoutTangentLength
				zNewKey.freeHandle = zfreeHandle
				zNewKey.x_locked = zx_locked
				zNewKey.y_locked = zy_locked
				zNewKey.z_locked = zz_locked
				zNewKey.constantVelocity = zconstantVelocity
				zNewKey.inTangentType = zinTangentType
				zNewKey.outTangentType = zoutTangentType
			)

			for i = 1 to numRotKeys do (
				j = i+numPosKeys+1
				linebuffer = tokens[j]
				
				tokenList = filterstring linebuffer " "
				tokenList[1] = substring tokenList[1] 1 (tokenList[1].count - 1)

				timeValue = (tokenList[1] as number) as time

				xValue = tokenList[2] as number
				xinTangent = tokenList[3] as number
				xoutTangent = tokenList[4] as number
				xinTangentType = tokenList[5] as Name--(substring tokenList[5] 2 (tokenList[5].count - 1)) as Name
				xoutTangentType = tokenList[6] as Name--(substring tokenList[6] 2 (tokenList[6].count - 1)) as Name
				xinTangentLength = tokenList[7] as number
				xoutTangentLength = tokenList[8] as number
				if tokenList[9] == "t" or tokenList[9] == "true" then xfreeHandle = true
				else xfreeHandle = false
				if tokenList[10] == "t" or tokenList[10] == "true" then xx_locked = true
				else xx_locked = false
				if tokenList[11] == "t" or tokenList[11] == "true" then xy_locked = true
				else xy_locked = false
				if tokenList[12] == "t" or tokenList[12] == "true" then xz_locked = true
				else xz_locked = false
				if tokenList[13] == "t" or tokenList[13] == "true" then xconstantVelocity = true
				else xconstantVelocity = false
				--xfreeHandle = tokenList[9] as BooleanClass
				--xx_locked = tokenList[10] as BooleanClass
				--xy_locked = tokenList[11] as BooleanClass
				--xz_locked = tokenList[12] as BooleanClass
				--xconstantVelocity = tokenList[13] as BooleanClass

				addnewkey newMoverNode.rotation.controller.x_rotation.controller.keys timeValue
				xNewKey = newMoverNode.rotation.controller.x_rotation.controller.keys[i]									
				xNewKey.value = xValue
				xNewKey.inTangent = xinTangent
				xNewKey.outTangent = xoutTangent
				xNewKey.inTangentLength = xinTangentLength
				xNewKey.outTangentLength = xoutTangentLength
				xNewKey.freeHandle = xfreeHandle
				xNewKey.x_locked = xx_locked
				xNewKey.y_locked = xy_locked
				xNewKey.z_locked = xz_locked
				xNewKey.constantVelocity = xconstantVelocity
				xNewKey.inTangentType = xinTangentType
				xNewKey.outTangentType = xoutTangentType

				yValue = tokenList[14] as number
				yinTangent = tokenList[15] as number
				youtTangent = tokenList[16] as number
				yinTangentType = tokenList[17] as Name--(substring tokenList[17] 2 (tokenList[17].count - 1)) as Name
				youtTangentType = tokenList[18] as Name--(substring tokenList[18] 2 (tokenList[18].count - 1)) as Name
				yinTangentLength = tokenList[19] as number
				youtTangentLength = tokenList[20] as number
				if tokenList[21] == "t" or tokenList[21] == "true" then yfreeHandle = true
				else yfreeHandle = false
				if tokenList[22] == "t" or tokenList[22] == "true" then yx_locked = true
				else yx_locked = false
				if tokenList[23] == "t" or tokenList[23] == "true" then yy_locked = true
				else yy_locked = false
				if tokenList[24] == "t" or tokenList[24] == "true" then yz_locked = true
				else yz_locked = false
				if tokenList[25] == "t" or tokenList[25] == "true" then yconstantVelocity = true
				else yconstantVelocity = false
				--yfreeHandle = tokenList[21] as BooleanClass
				--yx_locked = tokenList[22] as BooleanClass
				--yy_locked = tokenList[23] as BooleanClass
				--yz_locked = tokenList[24] as BooleanClass
				--yconstantVelocity = tokenList[25] as BooleanClass

				addnewkey newMoverNode.rotation.controller.y_rotation.controller.keys timeValue
				yNewKey = newMoverNode.rotation.controller.y_rotation.controller.keys[i]									
				yNewKey.value = yValue
				yNewKey.inTangent = yinTangent
				yNewKey.outTangent = youtTangent
				yNewKey.inTangentLength = yinTangentLength
				yNewKey.outTangentLength = youtTangentLength
				yNewKey.freeHandle = yfreeHandle
				yNewKey.x_locked = yx_locked
				yNewKey.y_locked = yy_locked
				yNewKey.z_locked = yz_locked
				yNewKey.constantVelocity = yconstantVelocity
				yNewKey.inTangentType = yinTangentType
				yNewKey.outTangentType = youtTangentType

				zValue = tokenList[26] as number
				zinTangent = tokenList[27] as number
				zoutTangent = tokenList[28] as number
				zinTangentType = tokenList[29] as Name--(substring tokenList[29] 2 (tokenList[29].count - 1)) as Name
				zoutTangentType = tokenList[30] as Name--(substring tokenList[30] 2 (tokenList[30].count - 1)) as Name
				zinTangentLength = tokenList[31] as number
				zoutTangentLength = tokenList[32] as number
				if tokenList[33] == "t" or tokenList[33] == "true" then zfreeHandle = true
				else zfreeHandle = false
				if tokenList[34] == "t" or tokenList[34] == "true" then zx_locked = true
				else zx_locked = false
				if tokenList[35] == "t" or tokenList[35] == "true" then zy_locked = true
				else zy_locked = false
				if tokenList[36] == "t" or tokenList[36] == "true" then zz_locked = true
				else zz_locked = false
				if tokenList[37] == "t" or tokenList[37] == "true" then zconstantVelocity = true
				else zconstantVelocity = false
				--zfreeHandle = tokenList[33] as BooleanClass
				--zx_locked = tokenList[34] as BooleanClass
				--zy_locked = tokenList[35] as BooleanClass
				--zz_locked = tokenList[36] as BooleanClass
				--zconstantVelocity = tokenList[37] as BooleanClass

				addnewkey newMoverNode.rotation.controller.z_rotation.controller.keys timeValue
				zNewKey = newMoverNode.rotation.controller.z_rotation.controller.keys[i]									
				zNewKey.value = zValue
				zNewKey.inTangent = zinTangent
				zNewKey.outTangent = zoutTangent
				zNewKey.inTangentLength = zinTangentLength
				zNewKey.outTangentLength = zoutTangentLength
				zNewKey.freeHandle = zfreeHandle
				zNewKey.x_locked = zx_locked
				zNewKey.y_locked = zy_locked
				zNewKey.z_locked = zz_locked
				zNewKey.constantVelocity = zconstantVelocity
				zNewKey.inTangentType = zinTangentType
				zNewKey.outTangentType = zoutTangentType
			)			
		)
	)

	--------------------------------------------------------------------------------------------
	-- Save out a clip with necessary tag, property data and associated anim link
	--------------------------------------------------------------------------------------------
	fn SaveClipFile filename = (

		selset = ""
		
		rootbone = (RsFindParentMostBone(selection[1]))
		projectFlags = RsGetAnimFlagsForClip rootbone

		-- Store the selection set as an array of strings
		for sel in selection do (
			if classof sel == Biped_Object or classof sel == BoneGeometry then (
				selset = selset + sel.name + ","
			)
		)

		clipfilename = (RsRemoveExtension filename) + ".clip"	
		if RsIsFileReadOnly clipfilename then (

			messagebox (clipfilename + " is read only")
			return false
		)

		animBipDir = RsRemoveFilename filename
		animExportDir = RsConfigGetAnimDir() + "export/"
		animExportTokens = filterstring animExportDir "/"
		animBipTokens = filterstring animBipDir "/"
		tokenDiff = animBipTokens.count - animExportTokens.count

		subDir = ""
		for i=1 to tokenDiff do (
			subdir = subdir + "/" + animBipTokens[animExportTokens.count + i]
		)


		assetname = RsRemovePath( RsRemoveExtension filename )
		assetpathname = RsConfigGetAnimDir() + "export/" + subDir + "/" + assetname
			

		clipEditInst = clipEditor assetpathname

		clipSetProperty clipEditInst (GetMoverKeysAsString()) 6 ("Mover" + DO_NOT_RESOURCE_STR)
		clipSetProperty clipEditInst (selset as string) 6 ("SelectionSet" + DO_NOT_RESOURCE_STR)
		clipSetProperty clipEditInst maxfilename 6 ("Maxfilename" + DO_NOT_RESOURCE_STR)
		clipSetProperty clipEditInst chkAdditive.tristate 2 ("Additive" + DO_NOT_RESOURCE_STR) 
		clipSetProperty clipEditInst projectFlags 2 ("ProjectFlags") 

		clipsave assetpathname (RsFindParentMostBone(selection[1])) clipEditInst
		true

	)

	--------------------------------------------------------------------------------------------
	-- Load in a clip with necessary tag and property data 
	--------------------------------------------------------------------------------------------
	fn LoadClipFile filename = (
		selset = #()
		
		rootbone = (RsFindParentMostBone(selection[1]))
		--delete existing note tracks
		for i=1 to numnotetracks rootbone do deleteNotetrack rootbone (getNotetrack rootbone 1)
		
		animBipDir = RsRemoveFilename filename
		animExportDir = RsConfigGetAnimDir() + "export/"
		animExportTokens = filterstring animExportDir "/"
		animBipTokens = filterstring animBipDir "/"
		tokenDiff = animBipTokens.count - animExportTokens.count

		subDir = ""
		for i=1 to tokenDiff do (
			subdir = subdir + "/" + animBipTokens[animExportTokens.count + i]
		)


		assetname = RsRemovePath( RsRemoveExtension filename )
		assetpathname = RsConfigGetAnimDir() + "export/" + subDir + "/" + assetname
		
		clipEditInst = clipEditor assetpathname
		clipLoad assetpathname (RsFindParentMostBone(selection[1])) clipEditInst

		moverstr = clipGetProperty clipEditInst 6 ("Mover" + DO_NOT_RESOURCE_STR)
		selsetstr = clipGetProperty clipEditInst 6 ("SelectionSet" + DO_NOT_RESOURCE_STR)
		maxfilenamestr = clipGetProperty clipEditInst 6 ("Maxfilename" + DO_NOT_RESOURCE_STR)
		chkAdditive.tristate = clipGetProperty clipEditInst 2 ("Additive" + DO_NOT_RESOURCE_STR) 
		
		clipCleanup clipEditInst
		
		moverNode = getnodebyname "mover" exact:true
		
		if moverNode != undefined then (

			delete moverNode
		)
		
		if moverstr != "" then (
			try (
				CreateMoverFromString moverstr
			)
			catch (
				print ("Failed on: " + filename)
			)
		)
		
		if selsetstr != "" then (
			clearselection()
			tokens = filterstring selsetstr ","
			for token in tokens do (
				-- For the FBX export store the selection set in a 
				-- global array so we can access it for bone name
				-- substitution
				append RsSelSetArrayAsStrings token
				foundobj = getnodebyname token exact:true
				
				if foundobj != undefined then (
					selectmore foundobj
				)
			)
		)
		
		
		
		true


	)
	
	fn LoadMoverFromTrackFile filename = (
		checkobj = RsFindParentMostBone selection[1]
		
		moverNode = getnodebyname "mover" exact:true

		if moverNode != undefined then (

			delete moverNode
		)

		trackfilename = (RsRemoveExtension filename) + ".trk"
		trackfile = openfile trackfilename mode:"r"
		
		
		if trackfile != undefined then (
			
			
			 print "start of file"	
			while eof trackfile == false do (

				linebuffer = readline trackfile
				-- print "Read new line......................."

				if currentState == undefined then (
												
					if substring linebuffer 1 6 == "[move3" then (

						tokenList = filterstring linebuffer " "
						numPosKeys = tokenList[2] as number
						numRotKeys = tokenList[3] as number
						nameParent = ""

						for i = 4 to tokenList.count do (

							if i > 4 then (

								nameParent = nameParent + " "
							)

							nameParent = nameParent + tokenList[i]
						)

						nameParent = substring nameParent 1 (nameParent.count - 1)
						nodeParent = getnodebyname nameParent exact:true
						
						print "making mover"
						newMoverNode = Dummy()
						newMoverNode.name = "mover"
						newMoverNode.parent = nodeParent
						newMoverNode.boxsize = [.3,.3,.3]

						for i = 1 to numPosKeys do (

							linebuffer = readline trackfile
							tokenList = filterstring linebuffer " "
							tokenList[1] = substring tokenList[1] 1 (tokenList[1].count - 1)

							timeValue = (tokenList[1] as number) as time

							xValue = tokenList[2] as number
							xinTangent = tokenList[3] as number
							xoutTangent = tokenList[4] as number
							xinTangentType = (substring tokenList[5] 2 (tokenList[5].count - 1)) as Name
							xoutTangentType = (substring tokenList[6] 2 (tokenList[6].count - 1)) as Name
							xinTangentLength = tokenList[7] as number
							xoutTangentLength = tokenList[8] as number
							xfreeHandle = tokenList[9] as BooleanClass
							xx_locked = tokenList[10] as BooleanClass
							xy_locked = tokenList[11] as BooleanClass
							xz_locked = tokenList[12] as BooleanClass
							xconstantVelocity = tokenList[13] as BooleanClass

							addnewkey newMoverNode.position.controller.x_position.controller.keys timeValue
							xNewKey = newMoverNode.position.controller.x_position.controller.keys[i]									
							xNewKey.value = xValue
							xNewKey.inTangent = xinTangent
							xNewKey.outTangent = xoutTangent
							xNewKey.inTangentLength = xinTangentLength
							xNewKey.outTangentLength = xoutTangentLength
							xNewKey.freeHandle = xfreeHandle
							xNewKey.x_locked = xx_locked
							xNewKey.y_locked = xy_locked
							xNewKey.z_locked = xz_locked
							xNewKey.constantVelocity = xconstantVelocity
							xNewKey.inTangentType = xinTangentType
							xNewKey.outTangentType = xoutTangentType

							yValue = tokenList[14] as number
							yinTangent = tokenList[15] as number
							youtTangent = tokenList[16] as number
							yinTangentType = (substring tokenList[17] 2 (tokenList[17].count - 1)) as Name
							youtTangentType = (substring tokenList[18] 2 (tokenList[18].count - 1)) as Name
							yinTangentLength = tokenList[19] as number
							youtTangentLength = tokenList[20] as number
							yfreeHandle = tokenList[21] as BooleanClass
							yx_locked = tokenList[22] as BooleanClass
							yy_locked = tokenList[23] as BooleanClass
							yz_locked = tokenList[24] as BooleanClass
							yconstantVelocity = tokenList[25] as BooleanClass

							addnewkey newMoverNode.position.controller.y_position.controller.keys timeValue
							yNewKey = newMoverNode.position.controller.y_position.controller.keys[i]									
							yNewKey.value = yValue
							yNewKey.inTangent = yinTangent
							yNewKey.outTangent = youtTangent
							yNewKey.inTangentLength = yinTangentLength
							yNewKey.outTangentLength = youtTangentLength
							yNewKey.freeHandle = yfreeHandle
							yNewKey.x_locked = yx_locked
							yNewKey.y_locked = yy_locked
							yNewKey.z_locked = yz_locked
							yNewKey.constantVelocity = yconstantVelocity
							yNewKey.inTangentType = yinTangentType
							yNewKey.outTangentType = youtTangentType

							zValue = tokenList[26] as number
							zinTangent = tokenList[27] as number
							zoutTangent = tokenList[28] as number
							zinTangentType = (substring tokenList[29] 2 (tokenList[29].count - 1)) as Name
							zoutTangentType = (substring tokenList[30] 2 (tokenList[30].count - 1)) as Name
							zinTangentLength = tokenList[31] as number
							zoutTangentLength = tokenList[32] as number
							zfreeHandle = tokenList[33] as BooleanClass
							zx_locked = tokenList[34] as BooleanClass
							zy_locked = tokenList[35] as BooleanClass
							zz_locked = tokenList[36] as BooleanClass
							zconstantVelocity = tokenList[37] as BooleanClass

							addnewkey newMoverNode.position.controller.z_position.controller.keys timeValue
							zNewKey = newMoverNode.position.controller.z_position.controller.keys[i]									
							zNewKey.value = zValue
							zNewKey.inTangent = zinTangent
							zNewKey.outTangent = zoutTangent
							zNewKey.inTangentLength = zinTangentLength
							zNewKey.outTangentLength = zoutTangentLength
							zNewKey.freeHandle = zfreeHandle
							zNewKey.x_locked = zx_locked
							zNewKey.y_locked = zy_locked
							zNewKey.z_locked = zz_locked
							zNewKey.constantVelocity = zconstantVelocity
							zNewKey.inTangentType = zinTangentType
							zNewKey.outTangentType = zoutTangentType
						)

						for i = 1 to numRotKeys do (

							linebuffer = readline trackfile
							tokenList = filterstring linebuffer " "
							tokenList[1] = substring tokenList[1] 1 (tokenList[1].count - 1)

							timeValue = (tokenList[1] as number) as time

							xValue = tokenList[2] as number
							xinTangent = tokenList[3] as number
							xoutTangent = tokenList[4] as number
							xinTangentType = (substring tokenList[5] 2 (tokenList[5].count - 1)) as Name
							xoutTangentType = (substring tokenList[6] 2 (tokenList[6].count - 1)) as Name
							xinTangentLength = tokenList[7] as number
							xoutTangentLength = tokenList[8] as number
							xfreeHandle = tokenList[9] as BooleanClass
							xx_locked = tokenList[10] as BooleanClass
							xy_locked = tokenList[11] as BooleanClass
							xz_locked = tokenList[12] as BooleanClass
							xconstantVelocity = tokenList[13] as BooleanClass

							addnewkey newMoverNode.rotation.controller.x_rotation.controller.keys timeValue
							xNewKey = newMoverNode.rotation.controller.x_rotation.controller.keys[i]									
							xNewKey.value = xValue
							xNewKey.inTangent = xinTangent
							xNewKey.outTangent = xoutTangent
							xNewKey.inTangentLength = xinTangentLength
							xNewKey.outTangentLength = xoutTangentLength
							xNewKey.freeHandle = xfreeHandle
							xNewKey.x_locked = xx_locked
							xNewKey.y_locked = xy_locked
							xNewKey.z_locked = xz_locked
							xNewKey.constantVelocity = xconstantVelocity
							xNewKey.inTangentType = xinTangentType
							xNewKey.outTangentType = xoutTangentType

							yValue = tokenList[14] as number
							yinTangent = tokenList[15] as number
							youtTangent = tokenList[16] as number
							yinTangentType = (substring tokenList[17] 2 (tokenList[17].count - 1)) as Name
							youtTangentType = (substring tokenList[18] 2 (tokenList[18].count - 1)) as Name
							yinTangentLength = tokenList[19] as number
							youtTangentLength = tokenList[20] as number
							yfreeHandle = tokenList[21] as BooleanClass
							yx_locked = tokenList[22] as BooleanClass
							yy_locked = tokenList[23] as BooleanClass
							yz_locked = tokenList[24] as BooleanClass
							yconstantVelocity = tokenList[25] as BooleanClass

							addnewkey newMoverNode.rotation.controller.y_rotation.controller.keys timeValue
							yNewKey = newMoverNode.rotation.controller.y_rotation.controller.keys[i]									
							yNewKey.value = yValue
							yNewKey.inTangent = yinTangent
							yNewKey.outTangent = youtTangent
							yNewKey.inTangentLength = yinTangentLength
							yNewKey.outTangentLength = youtTangentLength
							yNewKey.freeHandle = yfreeHandle
							yNewKey.x_locked = yx_locked
							yNewKey.y_locked = yy_locked
							yNewKey.z_locked = yz_locked
							yNewKey.constantVelocity = yconstantVelocity
							yNewKey.inTangentType = yinTangentType
							yNewKey.outTangentType = youtTangentType

							zValue = tokenList[26] as number
							zinTangent = tokenList[27] as number
							zoutTangent = tokenList[28] as number
							zinTangentType = (substring tokenList[29] 2 (tokenList[29].count - 1)) as Name
							zoutTangentType = (substring tokenList[30] 2 (tokenList[30].count - 1)) as Name
							zinTangentLength = tokenList[31] as number
							zoutTangentLength = tokenList[32] as number
							zfreeHandle = tokenList[33] as BooleanClass
							zx_locked = tokenList[34] as BooleanClass
							zy_locked = tokenList[35] as BooleanClass
							zz_locked = tokenList[36] as BooleanClass
							zconstantVelocity = tokenList[37] as BooleanClass

							addnewkey newMoverNode.rotation.controller.z_rotation.controller.keys timeValue
							zNewKey = newMoverNode.rotation.controller.z_rotation.controller.keys[i]									
							zNewKey.value = zValue
							zNewKey.inTangent = zinTangent
							zNewKey.outTangent = zoutTangent
							zNewKey.inTangentLength = zinTangentLength
							zNewKey.outTangentLength = zoutTangentLength
							zNewKey.freeHandle = zfreeHandle
							zNewKey.x_locked = zx_locked
							zNewKey.y_locked = zy_locked
							zNewKey.z_locked = zz_locked
							zNewKey.constantVelocity = zconstantVelocity
							zNewKey.inTangentType = zinTangentType
							zNewKey.outTangentType = zoutTangentType
						)

						linebuffer = readline trackfile
					)
			
				) 
				
			)
			close trackfile
		)
		
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn LoadBipFile filename loadclip:true = (

		--at time 0 (
		with animate off (

		RsLoadToleranceFile (RsTolerancePath + "default.txt") isdefault:true
		
		if selection.count > 0 then (

			if classof selection[1] == Biped_Object then (
				
				checkobj = RsFindFirstValidBoneForTracks selection[1]
				rexBindPose checkobj false
				if checkobj == undefined then (
					
					return 0
				)

				
				biped.clearAllAnimation checkobj.controller
				redrawViews()
				

				
				-- Move dummy hack has to go here
				charBone = RsFindParentMostBone(selection[1])
				
				dummyobj = charBone.parent
				if dummyobj != undefined then (
					charBone.parent = undefined
					--if chkBikeAnim.checked then dummyobj.pos.z = 1.0
					--else dummyobj.pos.z = charBone.transform[4].z
					dummyobj.pos.z = charBone.transform[4].z
					charBone.parent = dummyobj
				)
				
				
				try (
					biped.loadbipfile checkobj.controller filename
				) catch(
					append RsBatchAnimErrors (filename + " could not be loaded and the animation has not been exported.  Try loading it manually.")

				)
				

				totaltime = 0

				if checkobj.controller.keys.count > 0 then (	

					totaltime = checkobj.controller.keys[checkobj.controller.keys.count].time
				)

				if classof checkobj.controller == Vertical_Horizontal_Turn then (

					if totaltime == 0 then (

						if checkobj.controller.vertical.controller.keys.count > 0 then (	

							totaltime = checkobj.controller.vertical.controller.keys[checkobj.controller.vertical.controller.keys.count].time
						)
					)

					if totaltime == 0 then (

						if checkobj.controller.horizontal.controller.keys.count > 0 then (

							totaltime = checkobj.controller.horizontal.controller.keys[checkobj.controller.horizontal.controller.keys.count].time	
						)
					)
				)

				if totaltime == 0 then (

					messagebox ("Couldnt determine animation end time on " + checkobj.name + ". Please add an end key") title:filename
					--append RsBatchAnimErrors (filename + " was not exported because there is no end key on " + checkobj.name)
					--return false
				) else (

					animationrange = interval 0 totaltime
				)


				checkobj = RsFindParentMostBone checkobj

				moverNode = getnodebyname "mover" exact:true

				if moverNode != undefined then (

					delete moverNode
				)

				trackfilename = (RsRemoveExtension filename) + ".trk"
				--trackfile = openfile trackfilename mode:"r"
				if loadclip == true then LoadClipFile trackfilename
				
				
				--for i=1 to numnotetracks checkobj do deleteNotetrack checkobj (getNotetrack checkobj 1)
				
				trackfile = undefined 
				if trackfile != undefined then (

					eventTrack           = undefined
					ambientTrack         = undefined
					audioTrack	     = undefined
					gestureSpeakerTrack  = undefined
					gestureListenerTrack = undefined
					facialSpeakerTrack   = undefined
					facialListenerTrack  = undefined
					visemeTrack 	     = undefined

					currentNoteTrack = #defaultTrack

					notetrk = undefined

					currentState = #readNone
					noteTime = undefined
					noteData = undefined
					selectedNodes = #()
					setUnwind = false
					setBlendShape = false
					isBike = false

					-- print "start of file"	
					while eof trackfile == false do (

						linebuffer = readline trackfile
						-- print "Read new line......................."
						
						if currentState == #readNone then (
							-- print "currentState == #readNone"
							-- MARK
							if linebuffer == "[EventTrack]" then (

								-- print "linebuffer == [EventTrack]"
								currentState = #readEventTrack								
							) 
							else if linebuffer == "[Unwind]" then (

								setUnwind = true
							)
							--else if linebuffer == "[MotorBike]" then (

							--	isBike = true
							--) 
							else if linebuffer == "[TransTolerances]" then (

								currentState = #readTransTolerances
							) 
							else if linebuffer == "[RotTolerances]" then (

								currentState = #readRotTolerances
							) 					
							else if linebuffer == "[AmbientTrack]" then (

								-- print "linebuffer == [AmbientTrack]"
								currentState = #readAmbientTrack
							)															
							else if linebuffer == "[AudioTrack]" then (

								-- print "linebuffer == [AudioTrack]"
								currentState = #readAudioTrack
							)
							else if linebuffer == "[GestureSpeakerTrack]" then (

								-- print "linebuffer == [GestureSpeakerTrack]"
								currentState = #readGestureSpeakerTrack
							)
							else if linebuffer == "[GestureListenerTrack]" then (

								-- print "linebuffer == [GestureListenerTrack]"
								currentState = #readGestureListenerTrack
							)
							else if linebuffer == "[FacialSpeakerTrack]" then (

								-- print "linebuffer == [FacialSpeakerTrack]"
								currentState = #readFacialSpeakerTrack
							)
							else if linebuffer == "[FacialListenerTrack]" then (

								-- print "linebuffer == [FacialListenerTrack]"
								currentState = #readFacialListenerTrack
							)							
							else if linebuffer == "[VisemeTrack]" then (

								-- print "linebuffer == [VisemeTrack]"
								currentState = #readVisemeTrack
							)
							else if linebuffer == "[ExportBlendShape]" then (
								setBlendShape = true
							)
							else if substring linebuffer 1 5 == "[note" then (

								-- print "substring linebuffer 1 5  == [note"
								if notetrk == undefined then (			

									notetrk = NoteTrack "Event_Track"
									addnotetrack checkobj notetrk
								)

								noteTime = ((substring linebuffer 7 (linebuffer.count - 8)) as number)
								currentState = #readNote
								noteData = ""
							)
							else if linebuffer == "[sel]" then (

								-- print "linebuffer == [sel]"
								currentState = #readSelection
							)
							--MARK
						

							else if linebuffer == "[SelectionSet]" then (

								-- print "linebuffer == [SelectionSet]"
								currentState = #readSelection
							)							
							else if substring linebuffer 1 6 == "[move3" then (

								tokenList = filterstring linebuffer " "
								numPosKeys = tokenList[2] as number
								numRotKeys = tokenList[3] as number
								nameParent = ""

								for i = 4 to tokenList.count do (

									if i > 4 then (

										nameParent = nameParent + " "
									)

									nameParent = nameParent + tokenList[i]
								)

								nameParent = substring nameParent 1 (nameParent.count - 1)
								nodeParent = getnodebyname nameParent exact:true

								newMoverNode = Dummy()
								newMoverNode.name = "mover"
								newMoverNode.parent = nodeParent
								newMoverNode.boxsize = [.3,.3,.3]

								for i = 1 to numPosKeys do (

									linebuffer = readline trackfile
									tokenList = filterstring linebuffer " "
									tokenList[1] = substring tokenList[1] 1 (tokenList[1].count - 1)

									timeValue = (tokenList[1] as number) as time

									xValue = tokenList[2] as number
									xinTangent = tokenList[3] as number
									xoutTangent = tokenList[4] as number
									xinTangentType = (substring tokenList[5] 2 (tokenList[5].count - 1)) as Name
									xoutTangentType = (substring tokenList[6] 2 (tokenList[6].count - 1)) as Name
									xinTangentLength = tokenList[7] as number
									xoutTangentLength = tokenList[8] as number
									xfreeHandle = tokenList[9] as BooleanClass
									xx_locked = tokenList[10] as BooleanClass
									xy_locked = tokenList[11] as BooleanClass
									xz_locked = tokenList[12] as BooleanClass
									xconstantVelocity = tokenList[13] as BooleanClass

									addnewkey newMoverNode.position.controller.x_position.controller.keys timeValue
									xNewKey = newMoverNode.position.controller.x_position.controller.keys[i]									
									xNewKey.value = xValue
									xNewKey.inTangent = xinTangent
									xNewKey.outTangent = xoutTangent
									xNewKey.inTangentLength = xinTangentLength
									xNewKey.outTangentLength = xoutTangentLength
									xNewKey.freeHandle = xfreeHandle
									xNewKey.x_locked = xx_locked
									xNewKey.y_locked = xy_locked
									xNewKey.z_locked = xz_locked
									xNewKey.constantVelocity = xconstantVelocity
									xNewKey.inTangentType = xinTangentType
									xNewKey.outTangentType = xoutTangentType

									yValue = tokenList[14] as number
									yinTangent = tokenList[15] as number
									youtTangent = tokenList[16] as number
									yinTangentType = (substring tokenList[17] 2 (tokenList[17].count - 1)) as Name
									youtTangentType = (substring tokenList[18] 2 (tokenList[18].count - 1)) as Name
									yinTangentLength = tokenList[19] as number
									youtTangentLength = tokenList[20] as number
									yfreeHandle = tokenList[21] as BooleanClass
									yx_locked = tokenList[22] as BooleanClass
									yy_locked = tokenList[23] as BooleanClass
									yz_locked = tokenList[24] as BooleanClass
									yconstantVelocity = tokenList[25] as BooleanClass

									addnewkey newMoverNode.position.controller.y_position.controller.keys timeValue
									yNewKey = newMoverNode.position.controller.y_position.controller.keys[i]									
									yNewKey.value = yValue
									yNewKey.inTangent = yinTangent
									yNewKey.outTangent = youtTangent
									yNewKey.inTangentLength = yinTangentLength
									yNewKey.outTangentLength = youtTangentLength
									yNewKey.freeHandle = yfreeHandle
									yNewKey.x_locked = yx_locked
									yNewKey.y_locked = yy_locked
									yNewKey.z_locked = yz_locked
									yNewKey.constantVelocity = yconstantVelocity
									yNewKey.inTangentType = yinTangentType
									yNewKey.outTangentType = youtTangentType

									zValue = tokenList[26] as number
									zinTangent = tokenList[27] as number
									zoutTangent = tokenList[28] as number
									zinTangentType = (substring tokenList[29] 2 (tokenList[29].count - 1)) as Name
									zoutTangentType = (substring tokenList[30] 2 (tokenList[30].count - 1)) as Name
									zinTangentLength = tokenList[31] as number
									zoutTangentLength = tokenList[32] as number
									zfreeHandle = tokenList[33] as BooleanClass
									zx_locked = tokenList[34] as BooleanClass
									zy_locked = tokenList[35] as BooleanClass
									zz_locked = tokenList[36] as BooleanClass
									zconstantVelocity = tokenList[37] as BooleanClass

									addnewkey newMoverNode.position.controller.z_position.controller.keys timeValue
									zNewKey = newMoverNode.position.controller.z_position.controller.keys[i]									
									zNewKey.value = zValue
									zNewKey.inTangent = zinTangent
									zNewKey.outTangent = zoutTangent
									zNewKey.inTangentLength = zinTangentLength
									zNewKey.outTangentLength = zoutTangentLength
									zNewKey.freeHandle = zfreeHandle
									zNewKey.x_locked = zx_locked
									zNewKey.y_locked = zy_locked
									zNewKey.z_locked = zz_locked
									zNewKey.constantVelocity = zconstantVelocity
									zNewKey.inTangentType = zinTangentType
									zNewKey.outTangentType = zoutTangentType
								)

								for i = 1 to numRotKeys do (

									linebuffer = readline trackfile
									tokenList = filterstring linebuffer " "
									tokenList[1] = substring tokenList[1] 1 (tokenList[1].count - 1)

									timeValue = (tokenList[1] as number) as time

									xValue = tokenList[2] as number
									xinTangent = tokenList[3] as number
									xoutTangent = tokenList[4] as number
									xinTangentType = (substring tokenList[5] 2 (tokenList[5].count - 1)) as Name
									xoutTangentType = (substring tokenList[6] 2 (tokenList[6].count - 1)) as Name
									xinTangentLength = tokenList[7] as number
									xoutTangentLength = tokenList[8] as number
									xfreeHandle = tokenList[9] as BooleanClass
									xx_locked = tokenList[10] as BooleanClass
									xy_locked = tokenList[11] as BooleanClass
									xz_locked = tokenList[12] as BooleanClass
									xconstantVelocity = tokenList[13] as BooleanClass

									addnewkey newMoverNode.rotation.controller.x_rotation.controller.keys timeValue
									xNewKey = newMoverNode.rotation.controller.x_rotation.controller.keys[i]									
									xNewKey.value = xValue
									xNewKey.inTangent = xinTangent
									xNewKey.outTangent = xoutTangent
									xNewKey.inTangentLength = xinTangentLength
									xNewKey.outTangentLength = xoutTangentLength
									xNewKey.freeHandle = xfreeHandle
									xNewKey.x_locked = xx_locked
									xNewKey.y_locked = xy_locked
									xNewKey.z_locked = xz_locked
									xNewKey.constantVelocity = xconstantVelocity
									xNewKey.inTangentType = xinTangentType
									xNewKey.outTangentType = xoutTangentType

									yValue = tokenList[14] as number
									yinTangent = tokenList[15] as number
									youtTangent = tokenList[16] as number
									yinTangentType = (substring tokenList[17] 2 (tokenList[17].count - 1)) as Name
									youtTangentType = (substring tokenList[18] 2 (tokenList[18].count - 1)) as Name
									yinTangentLength = tokenList[19] as number
									youtTangentLength = tokenList[20] as number
									yfreeHandle = tokenList[21] as BooleanClass
									yx_locked = tokenList[22] as BooleanClass
									yy_locked = tokenList[23] as BooleanClass
									yz_locked = tokenList[24] as BooleanClass
									yconstantVelocity = tokenList[25] as BooleanClass

									addnewkey newMoverNode.rotation.controller.y_rotation.controller.keys timeValue
									yNewKey = newMoverNode.rotation.controller.y_rotation.controller.keys[i]									
									yNewKey.value = yValue
									yNewKey.inTangent = yinTangent
									yNewKey.outTangent = youtTangent
									yNewKey.inTangentLength = yinTangentLength
									yNewKey.outTangentLength = youtTangentLength
									yNewKey.freeHandle = yfreeHandle
									yNewKey.x_locked = yx_locked
									yNewKey.y_locked = yy_locked
									yNewKey.z_locked = yz_locked
									yNewKey.constantVelocity = yconstantVelocity
									yNewKey.inTangentType = yinTangentType
									yNewKey.outTangentType = youtTangentType

									zValue = tokenList[26] as number
									zinTangent = tokenList[27] as number
									zoutTangent = tokenList[28] as number
									zinTangentType = (substring tokenList[29] 2 (tokenList[29].count - 1)) as Name
									zoutTangentType = (substring tokenList[30] 2 (tokenList[30].count - 1)) as Name
									zinTangentLength = tokenList[31] as number
									zoutTangentLength = tokenList[32] as number
									zfreeHandle = tokenList[33] as BooleanClass
									zx_locked = tokenList[34] as BooleanClass
									zy_locked = tokenList[35] as BooleanClass
									zz_locked = tokenList[36] as BooleanClass
									zconstantVelocity = tokenList[37] as BooleanClass

									addnewkey newMoverNode.rotation.controller.z_rotation.controller.keys timeValue
									zNewKey = newMoverNode.rotation.controller.z_rotation.controller.keys[i]									
									zNewKey.value = zValue
									zNewKey.inTangent = zinTangent
									zNewKey.outTangent = zoutTangent
									zNewKey.inTangentLength = zinTangentLength
									zNewKey.outTangentLength = zoutTangentLength
									zNewKey.freeHandle = zfreeHandle
									zNewKey.x_locked = zx_locked
									zNewKey.y_locked = zy_locked
									zNewKey.z_locked = zz_locked
									zNewKey.constantVelocity = zconstantVelocity
									zNewKey.inTangentType = zinTangentType
									zNewKey.outTangentType = zoutTangentType
								)

								linebuffer = readline trackfile
							)
						-- MARK 2
						) else if currentState == #readNote then (

							-- print "currentState == #readNote"	
							if linebuffer == "[end]" then (

								-- print "linebuffer == [end]"								
								noteData = substring noteData 1 (noteData.count - 2)				
								addNewNoteKey notetrk.keys noteTime
								notetrk.keys[notetrk.keys.count].value = noteData
								currentState = #readNone								
							) else (
								-- print "read note"									
								noteData = noteData + linebuffer + "\r\n"
							)
						-- MARK 2
						) else if currentState == #readSelection then (

							-- print "currentState == #readSelection"	
							if linebuffer == "[end]" then (	
								-- print "linebuffer == [end]"
								currentState = #readNone								
							) 
							else if linebuffer == "[/SelectionSet]" then (
								-- print "linebuffer == [/SelectionSet]"
								currentState = #readNone
							) 							
							else (
								-- print "read bone"						
								foundobj = getnodebyname linebuffer exact:true

								if foundobj != undefined then (

									append selectedNodes foundobj
								)
							)
						-- MARK 3
						) else if currentState == #readEventTrack then (

							-- print "currentState == #readEventTrack"
							if linebuffer == "[/EventTrack]" then (
								-- print "linebuffer == [/EventTrack]"
								currentState = #readNone
							) 
							else if substring linebuffer 1 5 == "[note" then (

								if eventTrack == undefined then (			

									eventTrack = NoteTrack "Event_Track"
									addnotetrack checkobj eventTrack
								)

								noteTime = ((substring linebuffer 7 (linebuffer.count - 8)) as number)
								currentState = #readEventTrack 
								noteData = ""													
							) 
							else if linebuffer == "[/note]" then (
								noteData = substring noteData 1 (noteData.count - 2)																	
								addNewNoteKey eventTrack.keys noteTime
								eventTrack.keys[eventTrack.keys.count].value = noteData								
								currentState = #readEventTrack
							)	
							else (																
								noteData = noteData + linebuffer + "\r\n"
							)

						) else if currentState == #readAmbientTrack then (
							-- print "currentState == #readAmbientTrack"
							if linebuffer == "[/AmbientTrack]" then (
								-- print "linebuffer == [/AmbientTrack]"
								currentState = #readNone
							) 
							else if substring linebuffer 1 5 == "[note" then (

								if ambientTrack == undefined then (			

									ambientTrack = NoteTrack "AmbientFlags_Track"
									addnotetrack checkobj ambientTrack
								)

								noteTime = ((substring linebuffer 7 (linebuffer.count - 8)) as number)
								currentState = #readAmbientTrack 
								noteData = ""													
							) 
							else if linebuffer == "[/note]" then (
								noteData = substring noteData 1 (noteData.count - 2)																	
								addNewNoteKey ambientTrack.keys noteTime
								ambientTrack.keys[ambientTrack.keys.count].value = noteData
							)								
							else (																
								noteData = noteData + linebuffer + "\r\n"
							)				

						) else if currentState == #readAudioTrack then (
							-- print "currentState == #readAudioTrack"
							if linebuffer == "[/AudioTrack]" then (
								-- print "linebuffer == [/AudioTrack]"
								currentState = #readNone
							) 
							else if substring linebuffer 1 5 == "[note" then (

								if audioTrack == undefined then (			

									audioTrack = NoteTrack "Audio_Track"
									addnotetrack checkobj audioTrack
								)

								noteTime = ((substring linebuffer 7 (linebuffer.count - 8)) as number)
								currentState = #readAudioTrack 
								noteData = ""					
							) 
							else if linebuffer == "[/note]" then (
								noteData = substring noteData 1 (noteData.count - 2)
								addNewNoteKey audioTrack.keys noteTime
								audioTrack.keys[audioTrack.keys.count].value = noteData
							)								
							else (																
								noteData = noteData + linebuffer + "\r\n"
							)				

						) else if currentState == #readGestureSpeakerTrack then (
							-- print "currentState == #readGestureSpeakerTrack"
							if linebuffer == "[/GestureSpeakerTrack]" then (
								-- print "linebuffer == [/GestureSpeakerTrack]"
								currentState = #readNone
							) 
							else if substring linebuffer 1 5 == "[note" then (
								if gestureSpeakerTrack == undefined then (			

									gestureSpeakerTrack = NoteTrack "GestureSpeakerTrack"
									addnotetrack checkobj gestureSpeakerTrack
								)

								noteTime = ((substring linebuffer 7 (linebuffer.count - 8)) as number)
								currentState = #readGestureSpeakerTrack
								noteData = ""
							)
							else if linebuffer == "[/note]" then (
								noteData = substring noteData 1 (noteData.count - 2)
								addNewNoteKey gestureSpeakerTrack.keys noteTime
								gestureSpeakerTrack.keys[gestureSpeakerTrack.keys.count].value = noteData
							)
							else (						
								noteData = noteData + linebuffer + "\r\n"
							)					

						) else if currentState == #readGestureListenerTrack then (
							-- print "currentState == #readGestureListenerTrack"							
							if linebuffer == "[/GestureListenerTrack]" then (
								-- print "linebuffer == [/GestureListenerTrack]"
								currentState = #readNone
							) 
							else if substring linebuffer 1 5 == "[note" then (
								if gestureListenerTrack == undefined then (											
									gestureListenerTrack = NoteTrack "GestureListenerTrack"
									addnotetrack checkobj gestureListenerTrack
								)

								noteTime = ((substring linebuffer 7 (linebuffer.count - 8)) as number)
								currentState = #readGestureListenerTrack
								noteData = ""
							)							
							else if linebuffer == "[/note]" then (
								noteData = substring noteData 1 (noteData.count - 2)
								addNewNoteKey gestureListenerTrack.keys noteTime
								gestureListenerTrack.keys[gestureListenerTrack.keys.count].value = noteData
							)
							else (						
								noteData = noteData + linebuffer + "\r\n"
							)							

						) else if currentState == #readFacialSpeakerTrack then (
							-- print "currentState == #readFacialSpeakerTrack"
							if linebuffer == "[/FacialSpeakerTrack]" then (
								-- print "linebuffer == [/FacialSpeakerTrack]"
								currentState = #readNone
							) 
							else if substring linebuffer 1 5 == "[note" then (
								if facialSpeakerTrack == undefined then (			

									facialSpeakerTrack = NoteTrack "FacialSpeakerTrack"
									addnotetrack checkobj facialSpeakerTrack
								)

								noteTime = ((substring linebuffer 7 (linebuffer.count - 8)) as number)
								currentState = #readFacialSpeakerTrack
								noteData = ""
							)
							else if linebuffer == "[/note]" then (
								noteData = substring noteData 1 (noteData.count - 2)
								addNewNoteKey facialSpeakerTrack.keys noteTime
								facialSpeakerTrack.keys[facialSpeakerTrack.keys.count].value = noteData
							)
							else (						
								noteData = noteData + linebuffer + "\r\n"
							)					

						) else if currentState == #readFacialListenerTrack then (
							-- print "currentState == #readFacialListenerTrack"							
							if linebuffer == "[/FacialListenerTrack]" then (
								-- print "linebuffer == [/FacialListenerTrack]"
								currentState = #readNone
							) 
							else if substring linebuffer 1 5 == "[note" then (
								if facialListenerTrack == undefined then (											
									facialListenerTrack = NoteTrack "FacialListenerTrack"
									addnotetrack checkobj facialListenerTrack
								)

								noteTime = ((substring linebuffer 7 (linebuffer.count - 8)) as number)
								currentState = #readFacialListenerTrack
								noteData = ""
							)							
							else if linebuffer == "[/note]" then (
								noteData = substring noteData 1 (noteData.count - 2)
								addNewNoteKey facialListenerTrack.keys noteTime
								facialListenerTrack.keys[facialListenerTrack.keys.count].value = noteData
							)
							else (						
								noteData = noteData + linebuffer + "\r\n"
							)							

						) else if currentState == #readVisemeTrack then (
							-- print "currentState == #readVisemeTrack"							
							if linebuffer == "[/VisemeTrack]" then (
								-- print "linebuffer == [/VisemeTrack]"
								currentState = #readNone
							) 
							else if substring linebuffer 1 5 == "[note" then (									
								if VisemeTrack == undefined then (											
									visemeTrack = NoteTrack "Viseme_Track"
									addnotetrack checkobj visemeTrack
								)

								noteTime = ((substring linebuffer 7 (linebuffer.count - 8)) as number)
								currentState = #readVisemeTrack 
								noteData = ""													
							) 
							else if linebuffer == "[/note]" then (
								noteData = substring noteData 1 (noteData.count - 2)																	
								addNewNoteKey visemeTrack.keys noteTime
								VisemeTrack.keys[VisemeTrack.keys.count].value = noteData
							)								
							else (																
								noteData = noteData + linebuffer + "\r\n"
							)
						/*
						) else if currentState == #readTransTolerances then (

							if linebuffer == "[/TransTolerances]" then (

								currentState = #readNone
							) else (

								toleranceTokens = filterstring linebuffer "="

								append toleranceTransListNames toleranceTokens[1]
								append toleranceTransListVals (toleranceTokens[2] as float)
							)
						) else if currentState == #readRotTolerances then (

							if linebuffer == "[/RotTolerances]" then (

								currentState = #readNone
							) else (

								toleranceTokens = filterstring linebuffer "="

								append toleranceRotListNames toleranceTokens[1]
								append toleranceRotListVals (toleranceTokens[2] as float)
							)
						-- MARK 3
						*/
						) 
					)

					--chkUnwind.checked = setUnwind
					chkBlendShapeToggle.checked = setBlendShape
					--chkBikeAnim.checked = isBike
					-- print "end of file"

					if selectedNodes.count > 0 then (
						-- print "selectedNodes.count > 0"					
						select selectedNodes
					) else (
						-- print "selectedNodes.count ><= 0"
						select RsInitBoneSet
					)



					close trackfile
				) else (

					--chkUnwind.checked = false
					--select RsInitBoneSet
				)

				

			) else (

				messagebox "not a biped object selected"
				return false
			)
		) else (

			messagebox "not a biped object selected"
			return false
			)
		)

		return true
	)

	
	

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn SaveBipFile filename = (
	
		if selection.count > 0 then (
	
			checkobj = RsFindParentMostBone selection[1]
	
			if classof checkobj == Biped_Object then (
				if RsIsFileReadOnly filename == false then (

					if chkRange.checked == false then (
						biped.savebipfile checkobj.controller filename
					)
					else (
						biped.saveBipFileSegment checkobj.controller filename (spnEnd.value as integer) (spnStart.value as integer)
					)

					clipfilename = (RsRemoveExtension filename) + ".clip"	
					SaveClipFile clipfilename
						
				) else (
					messagebox "File is read only, bailing out without saving"
				)
		
			) else (
			
				messagebox "not a biped object selected"
			)
		) else (
		
			messagebox "not a biped object selected"
		)
	)

	--------------------------------------------------------------
	-- check that we have valid data for export
	--------------------------------------------------------------	
	fn IsValidForExport isBatch:false = (
		rootBoneNode = getnodebyname "Char"
		if rootBoneNode != undefined then (
			getUserPropBuffer rootBoneNode
			getval = getUserPropBuffer rootBoneNode 
			findstring getval "\n"

			tokens = filterstring getval "\n"
			for line in tokens do (
				tokenval = filterstring line "="
				if tokenval.count > 2 then (
					if isBatch then (
						append RsBatchAnimErrors ("The user defined properties are fucked on the root bone on " + maxfilename + " and animation cannot be exported.  Speak to a tools programmer if you're unsure what to do.")
					)
					else (
						messagebox "The user defined properties are fucked on the root bone and animation cannot be exported on this skeleton.  Speak to a tools programmer if you're unsure what to do."
					)
					return false
				)
			)
		)
		
		rootBoneNode = getnodebyname "Char Spine"
		if rootBoneNode != undefined then (
			getUserPropBuffer rootBoneNode
			getval = getUserPropBuffer rootBoneNode 
			findstring getval "\n"

			tokens = filterstring getval "\n"
			for line in tokens do (
				tokenval = filterstring line "="
				if tokenval.count > 2 then (
					if isBatch then (
						append RsBatchAnimErrors ("The user defined properties are fucked on the root bone on " + maxfilename + " and animation cannot be exported.  Speak to a tools programmer if you're unsure what to do.")
					)
					else (
						messagebox "The user defined properties are fucked on the spine bone and animation cannot be exported on this skeleton.  Speak to a tools programmer if you're unsure what to do."
					)
					return false
				)
			)
		)
		
		
		
		

--		if selection.count != 1 then (
--		
--			messagebox "please select just one object"
--			return false			
--		)

--		if classof(selection[1]) != Editable_mesh then (
--		
--			messagebox "object has to be an editable mesh (the skin)"
--			return false
--		)
	
--		if selection[1].parent != undefined then (
--			
--			messagebox "has to be a root object"
--			return false
--		)
		
--		if rexGetSkinRootBone selection[1] == undefined then (
--		
--			messagebox "selected object has no skin"
--			return false
--		)
	
		return true
	)
	
	--------------------------------------------------------------
	-- build the animation resource file
	--------------------------------------------------------------		
	fn BuildClipResource animDir = (
		animDir = RsRemoveFilename animDir
		--if removedir == true then animDir = RsRemoveFile animDir
		
		animDir = RsMakeSafeSlashes(animDir)
		animFolder = RsMakeSafeSlashes(RsConfigGetProjRootDir() + RsConfigGetProjectName() + "_art" + "/anim/export/")
		animFolderComp = RsMakeSafeSlashes(RsConfigGetProjRootDir() + RsConfigGetProjectName() + "_art" + "/anim/export_compressed/")
		subDir = substring animDir (animFolder.count + 1) (animDir.count - animFolder.count - 1)

		streamdir = RsConfigGetStreamDir() + "clip/"
		RsMakeSurePathExists streamdir
		RsMakeSurePathExists animFolderComp
		
		
		if subDir == "" then return false


		subFile = RsRemovePathAndExtension subDir

		weldName = ""

		for i = 1 to subDir.count do (

			item = subDir[i]

			if item != "/" then (
				weldName = weldName + item
			) 
		)
		
		if weldName.count > 20 then (
			append RsBatchAnimErrors (weldname + " is too long (greater than 20 characters) and the dictionary will not be added to the clip image")
		) else (
		
			script_str = "ped_prop_content = Pipeline::Content::ClipGroup.new( \"" + (animFolder + subdir) + "\", \"" + (animFolderComp + subdir) + "\", \"" + weldname + "\", project, \"" + streamdir + "\" )\n"
			--script_str = "ped_prop_content = Pipeline::Content::ClipGroup.new( \"" + (animFolder + subdir) + "\", \"" + weldname + "\", project, \"" + streamdir + "\" )\n"

			script_str = script_str + "component_group.add_child(ped_prop_content)\n\n"
			append RsAnimResourceQueue script_str
		)
		return true
	)
	
	fn BuildResource animDir isPatch:false = (
		
		if removedir == true then animDir = RsRemoveFile animDir

		
		animDir = RsMakeSafeSlashes(animDir)
		animFolder = RsMakeSafeSlashes(RsConfigGetProjRootDir() + RsConfigGetProjectName() + "_art" + "/anim/export/")
		subDir = substring animDir (animFolder.count + 1) (animDir.count - animFolder.count)
		subDir = RsRemoveFile subDir
		
		

		streamdir = RsConfigGetStreamDir() + "anim/"


		if subDir == "" then return false


		subFile = RsRemovePathAndExtension subDir

		weldName = ""

		for i = 1 to subDir.count do (

			item = subDir[i]

			if item != "/" then (
				weldName = weldName + item
			) 
		)

		script_str = "ped_prop_content = Pipeline::Content::AnimGroup.new( \"" + (animFolder + subdir) + "\", \"" + weldname + "\", project, \"" + streamdir + "\" )\n"

		script_str = script_str + "component_group.add_child(ped_prop_content)\n\n"
		append RsAnimResourceQueue script_str


		return true
	)

/*  Old approach.  Slow.  marked for deletion
	--------------------------------------------------------------
	-- build the animation resource file
	--------------------------------------------------------------		
	fn BuildResource animDir isPatch:false = (
		
		animDir = RsRemoveFile animDir
	
		animDir = RsMakeSafeSlashes(animDir)
		animFolder = RsMakeSafeSlashes(RsConfigGetProjRootDir() + RsConfigGetProjectName() + "_art" + "/anim/export/")
		subDir = substring animDir (animFolder.count + 1) (animDir.count - animFolder.count - 1)
		
		if subDir == "" then return false
		
		
		subFile = RsRemovePathAndExtension subDir
		
		weldName = ""
		
		for i = 1 to subDir.count do (
		
			item = subDir[i]
		
			if item != "/" then (
				weldName = weldName + item
			) 
		)
		
		scriptstr = "anim_prop_content = project.content.find_first('" + weldName + "', 'animdict')\n"
		scriptstr = scriptstr + "component_group.add_child(anim_prop_content) if anim_prop_content != nil\n\n"
		append RsAnimResourceQueue scriptstr
		
			
		return true
	)	
*/

	fn DoesVectorMatch check checkAgainst tolerance = (
	
		if check.x + tolerance < checkAgainst.x then return false
		if check.y + tolerance < checkAgainst.y then return false
		if check.z + tolerance < checkAgainst.z then return false			
		if check.x - tolerance > checkAgainst.x then return false
		if check.y - tolerance > checkAgainst.y then return false
		if check.z - tolerance > checkAgainst.z then return false
		
		return true
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	fn DoAnimCheck selset objdontcheck = (
	
		timeFrame = animationRange
	
		for animsel in selset do (
		
			if animsel == objdontcheck then continue
		
			transVal = getuserprop animsel "exportTrans"
			
			if transVal == undefined or transVal == false then (
			
				-- check that there there is no translational animation on the bone
				
				if classof animsel == Biped_Object then (
				
				) else (
				
					local startPos = undefined
					
					at time timeFrame.start (
					
						matparent = matrix3 1 
						
						if animsel.parent != undefined then (
						
							matparent = animsel.parent.transform
						)
					
						startPos = (animsel.transform * (inverse matparent)).translation
					)
	
					for t = timeFrame.start to timeFrame.end do (
					
						at time t (
	
							matparent = matrix3 1 
							
							if animsel.parent != undefined then (
							
								matparent = animsel.parent.transform
							)
						
							checkPos = (animsel.transform * (inverse matparent)).translation
						
							if (DoesVectorMatch checkPos startPos 0.05) == false then (
							
								retval = yesnocancelbox (animsel.name + " has translational animation but doesnt have exportTrans. Turn on?")
							
								if retval == #yes then (
								
									buff = getuserpropbuffer animsel
									setuserpropbuffer animsel (buff + "\r\nexportTrans = true\r\n")
								
	--								setuserprop animsel "exportTrans" "true"
									exit
								) else if retval == #no then (
									
									exit
								) else (
									
									return false
								)
							)					
						)
					)
				)
			)
			else (
				if animsel.name == "Char Spine" then (
					messagebox "Model has translation DOF active on spine bone.  Not exporting"
					return false
				)
			)
		)

		true
	)

	--------------------------------------------------------------
	-- export the animation
	--------------------------------------------------------------		
	fn ExportFileToNoBuild filepath isbatchexport:false isCsHead:false = (
		
		if filepath == undefined then return false
		
		if RsIsFileReadOnly filepath then (
		
			messagebox (filepath + " is read only")
			return false
		)
		
		savesel = #()
		
		if isCsHead == true then (
			clearSelection()
			for boneName in RsFaceExportList do (
				thisBone = getnodebyname boneName exact:true
				if thisBone != undefined then selectmore thisBone
			)
			
			if selection.count == 0 then (
				for boneName in RsAltFaceExportList do (
					thisBone = getnodebyname boneName exact:true
					if thisBone != undefined then selectmore thisBone
				)
			)
		)
		
		for selitem in selection do (
			if finditem RsDoNotExportBoneList (RsLowercase(RsRemoveSpaces(selitem.name))) == 0 then append savesel selitem
		)
		
		selobj = undefined
		
		if isCsHead == true or (classof selection[1] == Biped_Object or classof selection[1] == BoneGeometry) then selobj = RsFindParentMostBone selection[1]
		else selobj = RsFindParentMostBoneForExport selection
		
		if isbatchexport == false then (
			
			if DoAnimCheck savesel selobj == false then return false
			
		)
		
		select selobj
		
		moverTrack = true
		
		moverTrackVal = getuserprop selobj "exportMoverTrack"
				
		if moverTrackVal == false then moverTrack = false
		
		projectFlags = RsGetAnimFlags selobj
		
		--if chkUnwind.checked then projectFlags = projectFlags + 1
		
		if suppressWarnings = false then RsCheckPedExport selobj
		
		animName = RsRemovePathAndExtension filepath
		animPath = RsRemoveFilename filepath
		
		select savesel
		
		specfilename = sysInfo.tempdir + "spec.xml"
		
		(RsCreateSpecFileNew selobj specfilename chkBlendShape.checked true false)
		
		select selobj
		
		-- Temporary hard code until CS decides how they want to input facial compression
		if isCsHead == true then specfilename = "X:/gta/gta_bin/gta_general/animconfig/ASpec.xml"
		
		rexReset()
		graphRoot = rexGetRoot()
		
		print "moverTrack"
		print moverTrack
		
		animation = rexAddChild graphRoot animName "Animation"
		rexSetPropertyValue animation "OutputPath" animPath
		rexSetPropertyValue animation "ExportCtrlFile" specfilename
		rexSetPropertyValue animation "AnimMoverTrack" (moverTrack as string)
		rexSetPropertyValue animation "AnimExportSelected" "true"
		rexSetPropertyValue animation "AnimAuthoredOrient" "true"
		
		
		rexSetPropertyValue animation "AnimMaximumBlockSize" "65536"
		if chkUncompress.checked == false then rexSetPropertyValue animation "AnimCompressionTolerance" "0.0005"
		rexSetPropertyValue animation "AnimExtraMoverTrack" "mover"
		rexSetPropertyValue animation "AnimProjectFlags" (projectFlags as string)
		if chkBlendShapeToggle.checked == true or RsBatchBlend == true then rexSetPropertyValue animation "AnimMorphWeightTracks" ("head_000_r")
		else rexSetPropertyValue animation "AnimMorphWeightTracks" ("")
		
		rexSetNodes animation
	
		select savesel
		
		RsRexExportWithReport()
		--rexExport()
	
		--if isCsHead == false then deletefile specfilename
		
		
		true
	)
	
	fn GetNumberOfCSSections sceneName charName = (
		cutSceneDir = RsConfigGetCutsceneDir()

		fileName = maxfilename

		


		cutFile = openFile (cutSceneDir + sceneName + ".cut")
		

		tokens = #()
		if cutFile != undefined then (
			found = false
			while eof cutFile == false and found==false do (
				buffer = readLine cutFile
				
				if buffer == "[CUTSCENE_HEADER]" then (
					buffer = readLine cutFile
					while buffer != "[/CUTSCENE_HEADER]" and tokens.count == 0 do (
					--buffer = readLine cutFile
					--while buffer[1] != "[" and tokens.count == 0 do (	
						
						tokens = filterstring buffer "	"
						buffer = readLine cutFile
						
					)
					found = true
				)
			)
			close cutFile
		)
		
		
		-- Offset each value by the start frame to
		-- synch motionbuilder frames to frame
		-- range from image metrics
		tCount = 1
		frameOffset = 0
		frameSections = #()
		for token in tokens do (
			if tCount == 1 then frameOffset = token
		
			newFrame = (token as integer) - (frameOffset as integer)
			append frameSections (newFrame as string)
			tCount = tCount + 1
		)
		
		return frameSections
		
	)
	

	fn GetCsExportDetailsFromString fileString sceneAndCharName isCClass:false = (
		
		tokens = filterstring fileString " "
		
		if tokens.count == 4 then (
			sceneName = tokens[1]
			charName = substring tokens[4] 1 (tokens[4].Count - 9)
			if RsLowercase(charName) != "player" and isCClass == false then charName = "cs_" + (RsLowercase charName)
			sceneAndCharName.sceneName = sceneName 
			sceneAndCharName.charName = charName
			
			return true
		)
		else (
			return false
		)
		
		
	)
	
	--------------------------------------------------------------
	-- Double check the interpolation problem has been resolved
	--------------------------------------------------------------		
	fn ValidateMover = (
		movernode = getnodebyname "mover" exact:true  
		if movernode != undefined then (
			poskeys = movernode.pos.controller.keys
			rotkeys = movernode.rotation.controller.keys

			if poskeys.count > 0 and rotkeys.count > 0 then (
				firstkey = if poskeys[1].time < rotkeys[1].time then poskeys[1].time else rotkeys[1].time
				lastkey = if poskeys[poskeys.count].time < rotkeys[rotkeys.count].time then poskeys[poskeys.count].time else rotkeys[rotkeys.count].time

				for i = firstkey to lastkey do (
					objtransform = undefined
					at time i objtransform = movernode.transform

					for i=1 to 4 do (

						if not bit.isFinite(objtransform[i].x) or not bit.isFinite(objtransform[i].y) or not bit.isFinite(objtransform[i].z) then (

							return false
						)
					)
				)
			)			

		)
	)
	
	/* Marked for deletion
	--------------------------------------------------------------
	-- Fixes the interpolation problem when keyframing
	--------------------------------------------------------------		
	fn TrackViewFixupHack = (
		trackview.open "animfixup"
		hackTrackView = trackviews.gettrackview "animfixup"
		hackTrackView.setTangentType #custom effect:#allKeys
		trackview.close "animfixup"
		
	)
	*/
	--------------------------------------------------------------
	-- export the animation
	--------------------------------------------------------------		
	fn ExportFileTo filepath isPatch:false = (
		--TrackViewFixupHack()
		
		
		if ValidateMover() == false then (
			messagebox "Animation mover has keys at infinite.  Bailing out"
			return false
		)
		
		
		if chkExportClipsOnly.checked == false then (
			if (ExportFileToNoBuild filepath) == false then return false
		)
		if SaveClipFile filepath == false then return false
		if (BuildClipResource filepath isPatch:isPatch) == false then return false
		
		true
	)
	
	--------------------------------------------------------------
	-- export the animation
	--------------------------------------------------------------		
	fn ExportCsFileTo filepath = (

		if (ExportFileToNoBuild filepath isCSHead:true) == false then return false

		true
	)	


	--------------------------------------------------------------
	-- export the animation
	--------------------------------------------------------------		
	fn ExportFile filepath:"" isPatch:false = (
		
		print "ExportFile"
		RsMakeSurePathExists (RsConfigGetAnimDir() + "export/")
		
		if filepath == "" then (
			filepath = getsavefilename filename:(RsConfigGetAnimDir() + "export/new.anim") types:"rage anim file (*.anim)|*.anim"
		)
		m_animFilePath = filePath
		ExportFileTo filepath isPatch:isPatch
	)
	
	
	
	--------------------------------------------------------------
	-- export the animation
	--------------------------------------------------------------		
	fn ExportCsFile sceneName charName faceShape:false  = (

		-- Stick this in a loop
		--animationrange = interval 0 10
		RsMakeSurePathExists (RsConfigGetCutsceneDir() + sceneName)
		sectionFrames = GetNumberOfCSSections sceneName charName
		sectionCount = sectionFrames.count - 1
		intervals = #()
		
		-- Get the section information from the cut file
		if sectionCount > 0 then (
			for i = 1 to sectionCount  do (
				sBegin = sectionFrames[i] as time
				sEnd = sectionFrames[i+1] as time
				--if i == 1 then (
					sBegin = sBegin + RsShaveInterval.start
					sEnd = sEnd + RsShaveInterval.start
				--)
				
				if i == sectionCount then (
					
					sEnd = sEnd - RsShaveInterval.end 
					
				)
				append intervals (interval (sBegin as time)  (sEnd as time))
				i = i + 1
			)
		)
		else (
			messagebox "Section info not found in cutfile.  This cut file probably hasn't been exported since the sectioning changes have gone in.  I'm assuming there is only one section and continuing..."
			sectionCount = 1
			append intervals (interval (animationRange.start + RsShaveInterval.start) (animationRange.end - RsShaveInterval.end))
		)
		
		-- Run the export per section so our facial animation is sectioned the same as the animation
		-- exported from motionbuilder
		for i = 1 to sectionCount do (
			animationRange = (interval intervals[i].start intervals[i].end)
			
			if faceshape == false then (
				cutsDir = RsConfigGetCutsceneDir()

				filepath = cutsDir + sceneName + "/" + charName  + "_head_" + ((i-1) as string) + ".anim"
			)
		
			ExportCsFileTo filepath
		)
	)	
	
	--------------------------------------------------------------
	-- build all the anim directories
	--------------------------------------------------------------
	fn BuildAnims = (
		contenttype = bit.or RS_CONTENT_OUTPUT RS_CONTENT_PLATFORM
		rbscript= ""
		
		rubyFileName = RsConfigGetScriptDir() + "/anim/image.rb"
		RsMakeSurePathExists rubyFileName
		deletefile rubyFileName
		rubyFile = createfile rubyFileName


		RBGenDynamicResourcingScript rubyFile (RsConfigGetProjectName()) "clip" "clip"

		close rubyFile

		cmdline = "ruby" + " "	
		cmdline = cmdline + rubyFileName

		if doscommand cmdline != 0 then (

			messagebox ("failed to make clip image: " + rbscript)
			return false
		)
		return true	
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn BuildDirRec folder = (

		dirs = getdirectories (folder + "*.*")
		
		if dirs.count == 0 then (
			BuildClipResource (RsMakeSafeSlashes(folder))
			
		) else (
		
			for dir in dirs do (
			
				BuildDirRec (RsMakeSafeSlashes(dir))
			)	
		)
	)
	
	fn BuildAnimQueueContent isPatch:false = (
		
		rubyFileName = RsConfigGetScriptDir() + "/anim/batchresource.rb"
		RsMakeSurePathExists rubyFileName
		deletefile rubyFileName
		rubyFile = createfile rubyFileName
				
		RBGenClipResourcingScriptPre rubyFile
		for scriptstr in RsAnimResourceQueue do (
			format scriptstr to:rubyFile
		)
		RBGenResourcingScriptPost rubyFile
		if isPatch == true then (
			RBGenResourcingScriptPatch rubyFile
		)
		
		close rubyFile
				
		cmdline = "ruby " + rubyFileName
		print("Command line " + cmdline)
		if doscommand cmdline != 0 then (

			messagebox "failed to build model resource"
			return false
		)
		
		RsAnimResourceQueue = #()
		
		
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn BuildAll = (
		RsAnimResourceQueue = #()
		rubyFileName = RsConfigGetScriptDir() + "/anim/batchresource.rb"
		RsMakeSurePathExists rubyFileName
		rubyFile = createfile rubyFileName
		
		RBGenAnimResourcingScriptPre rubyFile
		
		if RsCreateSetupScript() == false then return false
		
		streamDirWc = ""
		streamDirWc = (RsConfigGetStreamDir() + "clip/*.*")
	
		RsDeleteFiles streamDirWc
		
		BuildDirRec (RsConfigGetAnimDir() + "export/")
		
		for scriptstr in RsAnimResourceQueue do (
			format scriptstr to:rubyFile
		)
		
		RBGenResourcingScriptPost rubyFile
		
		close rubyFile
		
		cmdline = "ruby " + rubyFileName
		print("Command line " + cmdline)
		if doscommand cmdline != 0 then (

			messagebox "failed to build model resources"
			return false
		)
		
		
		BuildAnims()		
	)
	
	
	fn RestrictAnimToTwoFrames objs keyNo filepath = (
			
		if objs.count < 1 then messagebox "No Bones selected."

		rotations = #()
		translations = #()
		animate on (


			for obj in objs do (
				sliderTime = keyNo

				startRotation = obj.controller.rotation
				startTranslation = obj.controller.position
				sliderTime = keyNo + 1
				endRot = obj.controller.rotation
				endTrans = obj.controller.position

				append rotations endRot
				append translations endTrans

				obj.controller.rotation = startRotation
				obj.controller.position = startTranslation

			)
		)
		oldInterval = animationRange
		myInterval = interval keyNo (keyNo + 1)
		animationRange = myInterval

		ExportFile filepath:filepath
		animationRange = oldInterval

		animate on (
			i = 1

			for obj in objs do (
				sliderTime = keyNo + 1


				obj.controller.rotation = rotations[i]
				obj.controller.position = translations[i]

				i = i + 1
			)
		)
	)
	
	
	fn UpdateCutFile sceneName charName animPath = (
		cutSceneDir = RsConfigGetCutsceneDir()
		
		--fileName = maxfilename
		
		--sceneName = substring fileName 1 6
		--sceneName = RsLowercase sceneName
		--tokens = filterstring fileName " "
		--charName = substring tokens[4] 1 (tokens[4].Count - 9)
		--charName = "cs_" + (RsLowercase charName)
		
		cutFileArray = #()
		cutFile = openFile (cutSceneDir + sceneName + ".cut")
		
		print (cutSceneDir + sceneName + ".cut")
		if cutFile != undefined then (
			while eof cutFile == false do (
				buffer = readLine cutFile
				if buffer != "" then (--buffer = "\n"
					append cutFileArray buffer
				)
			)
		
			
			
			charFound = false
			--int sectionCount = 0
			sectionIdx = 0
			for i = 1 to cutFileArray.count do (


				if cutFileArray[i] == "[MODELS]" then (
					
					while cutFileArray[i] != "[/MODELS]" do (


						modelTokens = filterstring cutFileArray[i] " "
						if modelTokens.count > 2 then (
							animTokens = filterstring modelTokens[3] "_"
							animComparisonName = ""
							for j = 1 to animTokens.count - 1 do (
								animComparisonName = animComparisonName + animTokens[j] 
								if j != animTokens.count - 1 then animComparisonName = animComparisonName + "_"
							)
							
							if RsLowercase(animComparisonName) == RsLowercase charName then (
								cutFileArray[i] = modelTokens[1] + " " + modelTokens[2] + " " + modelTokens[3] + " "  + charName + "_head_" + (sectionIdx as string) + "\n"
								
								charFound = true
							)
						)
						i = i + 1
					)
				sectionIdx = sectionIdx + 1
				)
			i = i + 1
			)
			close cutFile
			
			if charFound == true then (
				RsMakeSurePathExists (RsConfigGetPatchDir())

				cutFile = createFile (RsConfigGetPatchDir() + sceneName + ".cut")

				for cutFileLine in cutFileArray do (
					if cutFileLine[1] == "[" then cutFileLine = cutFileLine + "\n"
					format (cutFileLine + "\n") to:cutFile

				)
				close cutFile

				-- Delete existing verison of file and replace with newly exported one sitting in the patch folder
				if deleteFile (cutSceneDir + sceneName + ".cut") == false then (
					messagebox ("could not replace the cut file " + (cutSceneDir + sceneName + ".cut") + ", you may have to do it manually.  Check it is writeable.  Patch update should be ok.")
					return false
				)
				copyfile (RsConfigGetPatchDir() + sceneName + ".cut") (cutSceneDir + sceneName + ".cut")
				deleteFile (RsConfigGetPatchDir() + sceneName + ".cut")
			)
			else (
				messagebox ("Character " + charName + " not found.  Check the filename's format and that an entry for this character appears in the cutfile.")
				return false
				
			)
		)
		else (
			messagebox ("cut file for " + sceneName + " could not be found in " + cutSceneDir + ".  Cut file not updated.")
			return false
		)
		return sceneName
		
	)
	
	fn ClearPatchDir = (
		searchString = RsConfigGetPatchDir() + "*.*"

		patchFiles = getFiles searchString

		for file in patchFiles do (
			deleteFile file
		)


	)
	
	fn QSortFunction value1 value2 = (
		if value1.name < value2.name then
			return -1
		else if value2.name < value1.name then
			return 1
		else if value1.name == value2.name then
			return 0
		else 
			messagebox "An error has occured"

	)

		
		
	fn SortSelection = (
		selectionArr = selection as array
		clearselection()
		qsort selectionArr QSortFunction
		for obj in selectionArr do selectmore obj

		return true
	)


	fn DoExportHeadAnim filename isBatch:false isCClass:false = (
		ClearPatchDir()
		
		if RsCreateSetupScript() == false then return false
		if IsValidForExport() == false then return false

		projectName = RsConfigGetProjectName()
		sceneAndCharName = #()
		
		sceneInfo = SceneInfoStruct sceneName:"" charName:""
		if GetCsExportDetailsFromString filename sceneInfo isCClass:isCClass == false then (
			if isBatch == true then append RsBatchAnimErrors ("Animation file name for " + filename + " is not in the correct format and has not been exported.")
			else messagebox "Animation file name is in an incorrect format.  Scene and character name cannot be derived.  Bailing out."
			return false
		)
		
		
		
		if ExportCsFile sceneInfo.sceneName sceneInfo.charName == false then return false

		if UpdateCutFile sceneInfo.sceneName sceneInfo.charName filename == false then return false --m_animFilePath
		
		/*
		cmdline = RsConfigGetBinDir() + RsConfigGetRagebuilder() + " x:/"+ projectName + "/" + projectName + "_bin/" + projectName + "_pc/script/buildforPatch.rbs -input " +  sceneName
		if doscommand cmdline != 0 then (
			messagebox "failed to build animation dictionary for head.  check file is writable if it already exists."
			return false
		)
		*/
	)

	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////

	--------------------------------------------------------------
	-- on load bip pressed
	--------------------------------------------------------------
	on btnLoadBip pressed do (
	
		RsInitBoneSet = #() + selection
	
		--searchFolder = RsConfigGetAnimDir() + "exported_bips/in.bip"
		safeSearchFolder = RsMakeBackSlashes RsLoadSaveInitDir
	
		file = getopenfilename caption:"bip file to open" filename:safeSearchFolder types:"Bip (*.bip)|*.bip|"
		
		if file != undefined then (
			RsLoadSaveInitDir = RsRemoveFile file
			RsAnimRoll.LoadBipFile file
		)
	)

	--------------------------------------------------------------
	-- on save bip pressed
	--------------------------------------------------------------	
	on btnSaveBip pressed do (
		--TrackViewFixupHack()
		if ValidateMover() == false then (
			messagebox "Animation mover has keys at infinite.  Bailing out"
			return false
		)
		else (
			
			safeSearchFolder = RsMakeBackSlashes RsLoadSaveInitDir

			file = getsavefilename caption:"bip file to save" filename:safeSearchFolder types:"Bip (*.bip)|*.bip|"

			if file != undefined then (
				RsLoadSaveInitDir = RsRemoveFile file
				RsAnimRoll.SaveBipFile file
			)
		)
	)

	--------------------------------------------------------------
	-- on export pressed
	--------------------------------------------------------------
	on btnExport pressed do (
		if SortSelection() == false then return false
		if RsCreateSetupScript() == false then return false
		if IsValidForExport() == false then return false
		if ExportFile() == false then return false
		if BuildAnimQueueContent() == false then return false
		if (querybox "do you wish to build the anim image?") == true then (
		
			if BuildAnims() == false then return false
		)
	)
	
	on btnPatch pressed do (
		RsClearPatchDir()
		if SortSelection() == false then return false
		if RsCreateSetupScript() == false then return false
		if IsValidForExport() == false then return false
		if ExportFile isPatch:true == false then return false
		if BuildAnimQueueContent isPatch:true == false then return false
		
	)
	
	--------------------------------------------------------------
	-- on export pressed
	--------------------------------------------------------------
	on btnExportCsHead pressed do (
		RsShaveInterval.start = spnBeginShave.value
		RsShaveInterval.end = spnEndShave.value
		DoExportHeadAnim maxfilename
		
		
	)
	
	on btnBuildCsImage pressed do (
		ClearPatchDir()
		cmdline = RsConfigGetBinDir() + RsConfigGetRagebuilder() + " X:/GTA/gta_bin/gta_pc/script/fullRebuildCuts.rbs"
		if doscommand cmdline != 0 then (
				
			messagebox "failed to build cd image.  check it is writable"
			return false
		)

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	on btnBuildAll pressed do (
		if (queryBox "Are you sure you want to build a new image?") == true then BuildAll()
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	on btnShave pressed do (
		newStart = animationRange.start + (spnBeginShave.value as integer)
		newEnd = animationRange.end - (spnEndShave.value as integer)
		
		animationRange = interval newStart newEnd
	)
	
	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	on RsAnimRoll close do (
	
		RsSettingWrite "rsanim" "rollup" (not RsAnimRoll.open)
	)
)

rollout RsToleranceRoll "Tolerance Templates"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////

	button btnLoad "Load"
	button btnSave "Save"

	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////

	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////

	on btnLoad pressed do (
	
		inputfilename = getopenfilename filename:(RsTolerancePath + "load.txt")
		
		if inputfilename != undefined then (
		
			RsLoadToleranceFile inputfilename
		)
	)

	on btnSave pressed do (
	
		outputfilename = getsavefilename filename:(RsTolerancePath + "new.txt")
		
		if outputfilename != undefined then (
		
			trackfile = openfile outputfilename mode:"w"
			
			if trackfile == undefined then (
			
				messagebox "couldnt open the file to write to, could be read only"
			) else (
			
				format "[TransTolerances]\n" to:trackfile

				for obj in selection do (

					transTol = getuserprop obj "exportTransTolerance"

					if transTol != undefined then (

						format "%=%\n" obj.name transTol to:trackfile
					) else (
					
						format "%=%\n" obj.name RsDefTransTol to:trackfile
					)
				)

				format "[/TransTolerances]\n" to:trackfile

				format "[RotTolerances]\n" to:trackfile

				for obj in selection do (

					rotTol = getuserprop obj "exportRotTolerance"

					if rotTol != undefined then (

						format "%=%\n" obj.name rotTol to:trackfile
					) else (
					
						format "%=%\n" obj.name RsDefRotTol to:trackfile
					)
				)

				format "[/RotTolerances]\n" to:trackfile
			
				close trackfile
			)
		)
	)

	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	on RsToleranceRoll close do (
	
		RsSettingWrite "rstolerance" "rollup" (not RsToleranceRoll.open)
	)
)

rollout RsBatchAnimRoll "Batch Export"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	--button btnExportAll "All"
	--button btnExportAll3 "All 3 Skeleton Files"
	checkbox chkSaveFileName "Save Filename to track" 
	checkbox chkExportFileMatchOnly "Only export filename matches"
	
	button btnExportFolder "Folder"
	button btnExportAll3Fast "Fast 3 skel batch export"
	button btnExportAllToFbx "Export All To FBX"
	button btnImportAllFromFbx "Import All From FBX"
	button btnUpdateMovers "Update Movers From File" 
	dropdownlist lstCsChars "Char Name" width:140
	dropdownlist lstCsScene "Scene Name" width:140
	button btnExportCSHeads "CS Heads"
	
	
	dropdownlist lstCsScene2 "Scene Name" width:80
	button btnInitCsScene2 "Initialise" offset:[40, -30]
	button btnExportCSHeadsForScene "CS Heads For Scene"
	button btnExportEyelines "CS Eyelines"


	local RsMaleAnimList = #()
	local RsFemaleAnimList = #()
	local RsPlayerAnimList = #()
	local RsUndefAnimList = #()
	local RsMaleAnimListSelSet = #()
	local RsFemaleAnimListSelSet = #()
	local RsPlayerAnimListSelSet = #()
	local RsUndefAnimListSelSet = #()
	
	local RsCutscenesByScene = #()
	
	struct CutsceneGroup (charName, eyeLineFiles=#(), sceneNames=#())
	struct CutsceneSceneGroup (sceneName, characters=#(), xmlelems=#())
	
	
	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////
		
	fn QSortCutsceneGroup value1 value2 = (
		if value1.charName < value2.charName then
			return -1
		if value1.charName > value2.charName then
			return 1
		else if value1.charName == value2.charName then
			return 0
		else 
			messagebox "Quicksort error has occured"
		
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn BuildBatchSkelArraysRec dir = (
		filelist = getfiles (dir + "*.clip")
		
		for file in filelist do (
			
			clipEditInst = clipEditor file
			clipLoad file (RsFindParentMostBone(selection[1])) clipEditInst
			
			
			maxfilenamestr = clipGetProperty clipEditInst 6 ("Maxfilename" + DO_NOT_RESOURCE_STR)
			selectionsetstr = clipGetProperty clipEditInst 6 ("SelectionSet" + DO_NOT_RESOURCE_STR)
			rootDir = RsConfigGetAnimDir()
			bipFile = replace file (rootDir.count + 1) 6 "exported_bips"
			
			if RsLowerCase(maxfilenamestr) == "player.max" then (
				
				append RsPlayerAnimList ((RsRemoveExtension bipFile) + ".bip")
				append RsPlayerAnimListSelSet selectionsetstr
				continue
			)
			else if RsLowerCase(maxfilenamestr) == "male.max" then (
				
				append RsMaleAnimList ((RsRemoveExtension bipFile) + ".bip")
				append RsMaleAnimListSelSet selectionsetstr
				continue
			)
			else if RsLowerCase(maxfilenamestr) == "female.max" then (
				append RsFemaleAnimList ((RsRemoveExtension bipFile) + ".bip")
				append RsFemaleAnimListSelSet selectionsetstr
				continue
			)
			else (
				append RsUndefAnimList ((RsRemoveExtension bipFile) + ".bip")
				append RsUndefAnimListSelSet selectionsetstr
				continue
			)
					
			clipCleanup clipEditInst
		)
		
		
		childdirarray = getdirectories (dir + "*")
		
		
		for childdir in childdirarray do (
			BuildBatchSkelArraysRec childdir
		)
	)
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn BuildBatchSkelArrays = (
		RsMaleAnimList = #()
		RsFemaleAnimList = #()
		RsPlayerAnimList = #()
		RsUndefAnimList = #()
		
		RsMaleAnimListSelSet = #()
		RsFemaleAnimListSelSet = #()
		RsPlayerAnimListSelSet = #()
		RsUndefAnimListSelSet = #()

		
		dirPath = RsConfigGetAnimDir() + "export/"
		

		if dirPath == undefined then return false

		selset = #()
		selset = selset + selection

		dirarray = getdirectories (dirPath + "*")
		
		
		for thisDir in dirarray do (
			
			BuildBatchSkelArraysRec thisDir
		)
		
		
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn ThrowWarnings batchWarnings = (
		if batchWarnings.count > 0 then (
			global gBatchWarnings = batchWarnings

			rollout RsBatchWarningsRoll "Batch Export Warnings"
			(
				listbox lstMissing items:gBatchWarnings
				button btnOK "OK" width:100 pos:[375,150]

				on btnOK pressed do (

					DestroyDialog RsBatchWarningsRoll
				)	
			)

			CreateDialog RsBatchWarningsRoll width:850 modal:true
		)
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn IsCorrectMaxFileForAnim filename = (
		trackfilename = (RsRemoveExtension filename) + ".trk"
		
		fstream = openfile trackfilename
		if fstream != undefined then (
			while eof fstream == false do (
				buffer = readline fstream
				
				if buffer == "[MaxFilename]" then (
					mfilename = readline fstream
					
					if RsLowercase mfilename != RsLowercase maxfilename then (
						close fstream
						return false
					)
					else (
						close fstream
						return true
					)
				)
			)
		)
		
		return false
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn DoExportFolderRecFast bipList selset = (
	
		currentFile = 0				
		fileCount = bipList.count
		
--		selset = #()
--		selset = selset + selection
		
		if fileCount > 0 then (
			
			SetQuietMode true
			
			progressStart "exporting anims"
	
			for file in bipList do (
				
				select selset
	
				progressUpdate (100.0*currentFile/fileCount)
				if getProgressCancel() then throw("progress_cancel")
				
				leadingPath = RsConfigGetAnimDir() + "exported_bips\\"
				leadingPathCount = leadingPath.count
				outputFileName = RsConfigGetAnimDir() + "export\\" + ((substring file leadingPathCount (file.count - leadingPathCount - 3)) +  ".anim")
				
--				select selset
				fileExists = #()
				fileExists = getFiles outputFileName
				writeReady = true
				if fileExists.count == 1 then (
					if getfileattribute outputFileName #readOnly == true then setFileAttribute outputFileName #readOnly false--writeReady = false
				)
				
				
				if writeReady then (
					
					if RsAnimRoll.LoadBipFile file == true then (
						RsAnimRoll.ExportFileTo outputFileName
					)
					else (
						print ("Failed to load " + file + ".") 
						
					)
				)
				else messagebox "File read only"

				currentFile = currentFile + 1
				
			)
			
			progressEnd()

			SetQuietMode false
			
			
				
			dir = RsMakeSafeSlashes(dir)
			tokens = filterstring dir "/"
			pathconstruct = ""
			for token in tokens do (
				if pathconstruct == "" then pathconstruct = token
				else if token == "exported_bips" then pathconstruct = pathconstruct + "/" + "export"
				else pathconstruct = pathconstruct + "/" + token
			)
			-- Hack cause im pissed off at maxscript.  default.anim gets removed immmediately
			RsAnimRoll.BuildClipResource(RsMakeSafeSlashes(pathconstruct + "/"))
			
					
		)
		
		
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn DoExportFolderRec searchFolder dir selset = (
	
		currentFile = 0
	
		removeCount = searchFolder.count
	
		buildDir = dir
		buildDir = RsConfigGetAnimDir() + "export" + (substring buildDir (RsFindLast buildDir "\\") -1)
		
			
		-- just count up how many files we have for the progress bar

		
		filearray = getfiles (dir + "*.bip")	
		
		


		fileCount = filearray.count
		
--		selset = #()
--		selset = selset + selection
		
		if fileCount > 0 then (
			
			SetQuietMode true
			

			progressStart "exporting anims"
	
			for file in filearray do (
				
				
				select selset
				
				progressUpdate (100.0*currentFile/fileCount)
				if getProgressCancel() then throw("progress_cancel")
	
				outputFileName = RsConfigGetAnimDir() + "export" + ((substring file removeCount (file.count - removeCount - 3)) + ".anim")
	
--				select selset
				fileExists = #()
				fileExists = getFiles outputFileName
				writeReady = true
				if fileExists.count == 1 then (
					if getfileattribute outputFileName #readOnly == true then writeReady = false
				)
				
				if writeReady then (
					
					if RsAnimRoll.LoadBipFile file == true then (
						
						if chkExportFileMatchOnly.checked == true then (
							
							if IsCorrectMaxFileForAnim file == true then (
								
								RsAnimRoll.ExportFileToNoBuild outputFileName isbatchexport:true
							)
							else ( 
								--print "rejected"
								--print file
							)
						)
						else RsAnimRoll.ExportFileToNoBuild outputFileName isbatchexport:true
						
						
						RsAnimRoll.SaveClipFile outputFileName 
					)
				)

				currentFile = currentFile + 1
				
			)
			
			progressEnd()

			SetQuietMode false
			
			
			dir = RsMakeSafeSlashes(dir)
			tokens = filterstring dir "/"
			pathconstruct = ""
			for token in tokens do (
				if pathconstruct == "" then pathconstruct = token
				else if token == "exported_bips" then pathconstruct = pathconstruct + "/" + "export"
				else pathconstruct = pathconstruct + "/" + token
			)
			-- Hack cause im pissed off at maxscript.  default.anim gets removed immmediately
			RsAnimRoll.BuildClipResource(RsMakeSafeSlashes(pathconstruct + "/"))
			
		)
		
		dirarray = getdirectories (dir + "*")
		dircount = dirarray.count

		for newdir in dirarray do (
		
			DoExportFolderRec searchfolder newdir selset
		)
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn DoExportFolder = (
		RsBatchAnimErrors = #()
	
		searchFolder = RsConfigGetAnimDir() + "exported_bips"
		safeSearchFolder = RsMakeBackSlashes searchFolder
		
		dir = getSavePath caption:"choose an anim path" initialDir:(safeSearchFolder)
		searchFolder = searchFolder + "/"
		
		if dir == undefined then return false
		
		selset = #()
		selset = selset + selection
		
		DoExportFolderRec searchFolder dir selset
		
		
		ThrowWarnings RsBatchAnimErrors
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	fn DoExportAll = (

		searchFolder = RsConfigGetAnimDir() + "exported_bips"
		safeSearchFolder = RsMakeBackSlashes searchFolder
		
		dir = RsConfigGetAnimDir() + "exported_bips/"
		searchFolder = searchFolder + "/"
		
		if dir == undefined then return false
		
		selset = #()
		selset = selset + selection

		dirarray = getdirectories (dir + "*")
		dircount = dirarray.count

		for newdir in dirarray do (
		
			DoExportFolderRec searchfolder newdir selset
		)
		
		
		
	)
	
	
	
	fn BuildCSCharList = (
		projectName = RsConfigGetProjectName()
		charList = #()

		-- Load the XML file
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load ( RsConfigGetProjBinConfigDir() + "\\anim\\CutsceneHeadAnims.xml" )
	
		gtarootelement = xmlDoc.document.DocumentElement
		rootchildren = gtarootelement.childnodes
		
		-- Find the project node
		for i = 0 to ( rootchildren.Count - 1 ) do (
			child = rootchildren.itemof(i)
			if child.name == projectName then gtarootelement = child
		)

		if gtarootelement != undefined then (
			gtaelement = gtarootelement.firstchild
			gtaelement = gtaelement.firstchild

			-- Loop through every element in the XML group and open and export it.
			if gtaelement.name == "objects" then (
				entries = gtaelement.childnodes
			
				for i = 0 to ( entries.Count - 1 ) do (
					elem = entries.itemof(i)
					append charList elem.name
				)
			) else (
				messagebox "Error: Could not parse XML, objects node not found"
			)
		) --if gtarootelement != undefined
		else print ("Warning: Missing head anim list for " + projectName + ". Update CutsceneHeadAnims.xml.")
		return charList

	)
	

	fn BuildSceneList charName = (
		projectName = RsConfigGetProjectName()
		sceneList = #("All")

		-- Load the XML file
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load ( RsConfigGetProjBinConfigDir() + "\\anim\\CutsceneHeadAnims.xml" )
	
		gtarootelement = xmlDoc.document.DocumentElement
		rootchildren = gtarootelement.childnodes
		
		-- Find the project node
		for i = 0 to ( rootchildren.Count - 1 ) do (
			child = rootchildren.itemof(i)
			if child.name == projectName then gtarootelement = child
		)

		if gtarootelement != undefined then (

			gtaelement = gtarootelement.firstchild
			gtaelement = gtaelement.firstchild
			
			if gtaelement.name == "objects" then (
				entries = gtaelement.childnodes
			
				for i = 0 to ( entries.Count - 1 ) do (
					elem = entries.itemof(i)
					
					if elem.name == charName then (
						gtaelement = elem
					) 
					else continue
				)
			) 
			else (
				messagebox "Error: Could not parse XML, objects node not found"
			) -- if gtaelement.name == "objects"

			-- Loop through every element in the XML group and open and export it.
			elementchildren = gtaelement.childnodes
			
			for i = 0 to ( elementchildren.Count - 1 ) do (
				child = elementchildren.itemof(i)
				
				sceneInfo = SceneInfoStruct sceneName:"" charName:""
				if RsAnimRoll.GetCsExportDetailsFromString child.innertext sceneInfo == true then (
					append sceneList sceneInfo.sceneName
				)


			)
		)
		else print ("Warning: Missing scene info for " + projectName + ". Update CutsceneHeadAnims.xml.")
		return sceneList
	)
	
	fn BuildCsCharMaxFileName charName = (
		return (RsConfigGetAnimDir() + "cutscenes/eyeMControls/" + charName + ".max")
	)
	
	fn BuildCsCharMaxFileName2 charName = (
		if RsLowercase charName == "player" then return (RsConfigGetProjRootDir() + RsConfigGetProjectName() + "_art/peds/Player_model/player_may/player.max")
		else return (RsConfigGetProjRootDir() + RsConfigGetProjectName() + "_art/peds/Story_Characters/CS_" + charName + "/Base_CS_" + charName + ".max")
	)
	
	fn PrepareCutscenesByScene charList = (
		RsCutscenesByScene = #()
		
		for charName in charList do (
			sceneList = BuildSceneList charName
			
			for sceneName in sceneList do (
				foundScene = false
				for cutsceneObj in RsCutscenesByScene while foundScene == false do (	
					if RsLowercase cutsceneObj.sceneName == RsLowercase sceneName then (
						append cutsceneObj.characters charName
						foundScene = true
					)
				)
				
				if foundScene == false then (
					
					sceneGroupObj = CutsceneSceneGroup sceneName:sceneName characters:#(charName)
					append RsCutscenesByScene sceneGroupObj 
				)
			)
			
		)
		
		
	)
	
	fn InitCutsceneByScene charList = (
		PrepareCutscenesByScene charList
		sceneList = #()
		for sceneObj in RsCutscenesByScene do (
			append sceneList sceneObj.sceneName
		)
		lstCsScene2.items = sceneList
	)
	
	fn ExportCsHead elem sceneList faceBoneList = (
		projectName = RsConfigGetProjectName()
		projpath = RsLowercase(RsMakeBackSlashes(RsConfigGetProjRootDir()))
		fileString = elem.innertext

		sceneInfo = SceneInfoStruct sceneName:"" charName:""
		if RsAnimRoll.GetCsExportDetailsFromString fileString sceneInfo == true then (

			if sceneInfo.sceneName == sceneList.selected or sceneList.selected == "All" then (

				animXMLfilename =  projpath + projectName + "_art\\anim\\cutscenes\\facial\\" + fileString
				RsBatchBlend = false
				isCClass = false
				
				RsBatchBlend = ( elem.GetAttribute( "blend" ) as booleanClass )
				RsShaveInterval.start = ( elem.GetAttribute( "shaveStart" ) as time )
				RsShaveInterval.end = ( elem.GetAttribute( "shaveEnd" ) as time )
				isCClass = ( elem.GetAttribute( "cclass" ) as booleanClass )
				
				-- If it's a c-class we'll be loading animation onto the bones
				if isCClass == true then (
					for boneName in RsAltFaceExportList do (
						thisBone = getnodebyname boneName exact:true
						if thisBone != undefined then selectmore thisBone
					)
					
					for faceBone in selection do (
						deleteKeys faceBone.position.controller #allKeys 
						deleteKeys faceBone.rotation.controller #allKeys 
						deleteKeys faceBone.scale.controller #allKeys 
					)
				)
				-- If its not then we load the animation onto the circle controllers
				else (
					select $*Circle
					for circle in selection do (
						deleteKeys circle.position.controller #allKeys 
						deleteKeys circle.rotation.controller #allKeys 
						deleteKeys circle.scale.controller #allKeys 
					)
				)
				
				
				if LoadSaveAnimation.loadAnimation animXMLfilename selection insert:false == false then append RsBatchAnimErrors ("Couldn't load xaf file " + fileString + ".  Make sure it exists.") 
				else (
					clearselection()
					for fbone in faceBoneList do selectmore fbone
					if RsAnimRoll.DoExportHeadAnim fileString isBatch:true isCClass:isCClass == false then append RsBatchAnimErrors ("Couldn't export or update cut file for animation " + fileString + ".  Export it on its own for more detail on why it failed")
				)
				gc()
			)
		)
	)
	
	fn BuildXafFileName sceneName charname = (
		return (RsConfigGetAnimDir() + "cutscenes/Facial/" + sceneName + " v1_c1 - " + charname + "_sor3.xaf")
	)
	
	fn ExportToFbx thisbip selset = (
		fbxDir = RsConfigGetAnimDir() + "exported_fbx"
		bipdir = RsConfigGetAnimDir() + "exported_bips"
		
		bipDirTokens = filterstring bipdir "/"
		
		thisBipSafe = RsMakeSafeSlashes thisbip
		thisBipTokens = filterstring thisBipSafe "/"
		
		RsAnimRoll.LoadBipFile thisBipSafe loadclip:false

		bipSubPath = ""
		for i = bipDirTokens.count + 1 to thisBipTokens.count do (
			bipSubPath = bipSubPath + "/" + thisBipTokens[i]
		)

		bipSubPath = (RsRemoveExtension bipSubPath) + ".fbx"
		fbxOutPath = fbxDir + bipSubPath

		RsMakeSurePathExists fbxOutPath

		clearselection()
		
		selsetTokens = filterstring selset ","

		for sel in selsetTokens do (
			foundobj = getnodebyname sel exact:true
			
			if foundobj != undefined then (
				selectmore foundobj
			)
		)
		
		if selection.count == 0 then (
			for sel in RsBipedBonesFullBody do (
				foundobj = getnodebyname sel exact:true
			
				if foundobj != undefined then (
					selectmore foundobj
				)		
			)
		)
		
		exportfile fbxOutPath #noPrompt selectedOnly:true using:FBX
	)
	
	fn SetAnimRange checkobj = (
		totaltime = 0
		print "checkobj"
		print checkobj
		if checkobj.rotation.controller.keys.count > 0 then (	

			totaltime = checkobj.rotation.controller.keys[checkobj.rotation.controller.keys.count].time
		)
		
		if checkobj.position.controller.keys.count > 0 then (	
		
			totaltime = checkobj.position.controller.keys[checkobj.position.controller.keys.count].time
		)

		if classof checkobj.controller == Vertical_Horizontal_Turn then (

			if totaltime == 0 then (

				if checkobj.controller.vertical.controller.keys.count > 0 then (	

					totaltime = checkobj.controller.vertical.controller.keys[checkobj.controller.vertical.controller.keys.count].time
				)
			)

			if totaltime == 0 then (

				if checkobj.controller.horizontal.controller.keys.count > 0 then (

					totaltime = checkobj.controller.horizontal.controller.keys[checkobj.controller.horizontal.controller.keys.count].time	
				)
			)
		)

		if totaltime == 0 then (

			messagebox ("Couldnt determine animation end time on " + checkobj.name + ". Please add an end key") 
		) else (

			animationrange = interval 0 totaltime
		)		
	)
	
	

	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	on btnExportFolder pressed do (
	
		if selection.count > 0 then (
	
			RsInitBoneSet = #() + selection
			setquietmode true
			DoExportFolder()
			RsAnimRoll.BuildAnimQueueContent()
			setquietmode false
			if (querybox "do you wish to build the anim image?") == true then (	
				if RsAnimRoll.BuildAnims() == false then return false
			)
		) else (
		
			messagebox "no node selected"	
		)		
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	on btnExportAllToFbx pressed do (
		
		
		
		
		setquietmode true
		try (
			
			BuildBatchSkelArrays()
	
			for i = 1 to RsUndefAnimList.count do (
				ExportToFbx RsUndefAnimList[i] RsUndefAnimListSelSet[i]
													
			)
			

		)
		catch (
			setquietmode false
		)
		setquietmode false
		
	)
	
	on btnImportAllFromFbx pressed do (
		
		
		
		if selection.count != 1 then messagebox "Please select the root bone"
		else (
			setquietmode true
			BuildBatchSkelArrays()

			rootAnimDir = RsConfigGetAnimDir()
			fbxImportRoorDir = rootAnimDir + "exported_fbx_bone"
			
			
			for i = 1 to RsPlayerAnimList.count do (
				exportedFbxFile = (RsRemoveExtension (replace RsPlayerAnimList[i] (rootAnimDir.count + 1) 13 "exported_fbx_bone")) + ".fbx"
				RsMakeSurePathExists exportedFbxFile
				
				
				if importfile exportedFbxFile #noprompt using:FBXIMP == true then (
						
					selset =  RsPlayerAnimListSelSet[i]
					selsetTokens = filterstring selset ","

					clearselection()
					selset = #()
					for sel in selsetTokens do (
						realbonenameidx = finditem RsBipedBones sel
						if realbonenameidx != 0 then (

							realbonename = RsBoneBones[realbonenameidx]
							foundobj = getnodebyname realbonename exact:true

							if foundobj != undefined then (
								append selset foundobj
								selectmore foundobj
							)
						)
					)

					targetAnimFile = (RsRemoveExtension (replace RsPlayerAnimList[i] (rootAnimDir.count + 1) 13 "export")) + ".anim"
					for sel in selset do selectmore sel

					RsAnimRoll.LoadClipFile targetAnimFile

					for sel in selset do selectmore sel

					checkobj = RsFindFirstValidBoneForTracks selection[1]
					
					if checkobj != undefined then (
						SetAnimRange checkobj

						RsAnimRoll.ExportFileToNoBuild targetAnimFile isbatchexport:true
					)
					else (
						print (targetAnimFile + " had no sel set " )
					)
				)
				
				
			)
			
			for i = 1 to RsFemaleAnimList.count do (
				exportedFbxFile = (RsRemoveExtension (replace RsFemaleAnimList[i] (rootAnimDir.count + 1) 13 "exported_fbx_bone")) + ".fbx"
				RsMakeSurePathExists exportedFbxFile
				
				if importfile exportedFbxFile #noprompt using:FBXIMP == true then (
										
					selset =  RsFemaleAnimListSelSet[i]
					selsetTokens = filterstring selset ","

					clearselection()
					selset = #()
					for sel in selsetTokens do (
						realbonenameidx = finditem RsBipedBones sel
						if realbonenameidx != 0 then (

							realbonename = RsBoneBones[realbonenameidx]
							foundobj = getnodebyname realbonename exact:true

							if foundobj != undefined then (
								append selset foundobj
								selectmore foundobj
							)
						)
					)

					targetAnimFile = (RsRemoveExtension (replace RsFemaleAnimList[i] (rootAnimDir.count + 1) 13 "export")) + ".anim"
					for sel in selset do selectmore sel

					RsAnimRoll.LoadClipFile targetAnimFile

					for sel in selset do selectmore sel

					checkobj = RsFindFirstValidBoneForTracks selection[1]

					if checkobj != undefined then (
						SetAnimRange checkobj

						RsAnimRoll.ExportFileToNoBuild targetAnimFile isbatchexport:true
					)
					else (
						print (targetAnimFile + " had no sel set " )
					)
				)
				
			)
			
			
			
			for i = 1 to RsMaleAnimList.count do (
				exportedFbxFile = (RsRemoveExtension (replace RsMaleAnimList[i] (rootAnimDir.count + 1) 13 "exported_fbx_bone")) + ".fbx"
				RsMakeSurePathExists exportedFbxFile
				print exportedFbxFile
				
				
				if importfile exportedFbxFile #noprompt using:FBXIMP == true then (
					
					selset =  RsMaleAnimListSelSet[i]
					selsetTokens = filterstring selset ","

					clearselection()
					selset = #()
					for sel in selsetTokens do (
						realbonenameidx = finditem RsBipedBones sel
						if realbonenameidx != 0 then (

							realbonename = RsBoneBones[realbonenameidx]
							foundobj = getnodebyname realbonename exact:true

							if foundobj != undefined then (
								append selset foundobj
								selectmore foundobj
							)
						)
					)
				
					targetAnimFile = (RsRemoveExtension (replace RsMaleAnimList[i] (rootAnimDir.count + 1) 13 "export")) + ".anim"
					for sel in selset do selectmore sel
					
					RsAnimRoll.LoadClipFile targetAnimFile
					
					for sel in selset do selectmore sel
					
					checkobj = RsFindFirstValidBoneForTracks selection[1]
					

					if checkobj != undefined then (
						SetAnimRange checkobj

						RsAnimRoll.ExportFileToNoBuild targetAnimFile isbatchexport:true
					)
					else (
						print (targetAnimFile + " had no sel set " )
					)
				)
				
			)
			
			for i = 1 to RsUndefAnimList.count do (
				exportedFbxFile = (RsRemoveExtension (replace RsUndefAnimList[i] (rootAnimDir.count + 1) 13 "exported_fbx_bone")) + ".fbx"
				RsMakeSurePathExists exportedFbxFile
				print exportedFbxFile

				
				if importfile exportedFbxFile #noprompt using:FBXIMP == true then (

					selset =  RsUndefAnimListSelSet[i]
					selsetTokens = filterstring selset ","

					clearselection()
					selset = #()
					for sel in selsetTokens do (
						realbonenameidx = finditem RsBipedBones sel
						if realbonenameidx != 0 then (

							realbonename = RsBoneBones[realbonenameidx]
							foundobj = getnodebyname realbonename exact:true

							if foundobj != undefined then (
								append selset foundobj
								selectmore foundobj
							)
						)
					)
					
					if selset.count == 0 then (
						for sel in RsBoneBones do (
							print sel
							foundobj = getnodebyname sel exact:true

							if foundobj != undefined then (
								append selset foundobj
							)		
						)
					)
					
					
					
					targetAnimFile = (RsRemoveExtension (replace RsUndefAnimList[i] (rootAnimDir.count + 1) 13 "export")) + ".anim"
					trackfilename = (RsRemoveExtension (replace targetAnimFile (rootAnimDir.count + 1) 6 "exported_bips")) + ".trk"
					for sel in selset do selectmore sel
					
					
					RsAnimRoll.LoadClipFile targetAnimFile
					for sel in selset do selectmore sel
					
					moverNode = getnodebyname "mover" exact:true
							
					if moverNode == undefined then (
						RsAnimRoll.LoadMoverFromTrackFile trackfilename
					)

					for sel in selset do selectmore sel

					checkobj = RsFindFirstValidBoneForTracks selection[1]


					if checkobj != undefined then (
						SetAnimRange checkobj

						RsAnimRoll.ExportFileToNoBuild targetAnimFile isbatchexport:true
					)
					else (
						print (targetAnimFile + " had no sel set " )
					)
				)
				

			)
			
			
			
		)
		setquietmode false
		
		
	)
	local RsClipArray = #()
	
	fn FindClipsRec dir cliparray = (
		filelist = getfiles (dir + "*.clip")
		childdirarray = getdirectories (dir + "*")	
		
		for file in filelist do (
			append cliparray file
		)
		
		for childdir in childdirarray do (
			
			FindClipsRec childdir cliparray
		)
	)
	
	on btnUpdateMovers pressed do (
		setquietmode true
		
		struct clipentry (dictname, path, name, ex, ey, ez, ea)
		
		if selection.count != 1 then (
			messagebox "Select 1 bone only"
			return false
		)
		
		rootbone = RsFindParentMostBone selection[1]
		
		cliparray = #()
		clipsforupdate = #()
		clipentryarray = #()
				
		dirPath = RsConfigGetAnimDir() + "export/"
		dirarray = getdirectories (dirPath + "*")
		dirPathTokens = filterstring dirPath "/"


		for thisDir in dirarray do (
			FindClipsRec thisDir cliparray
		)
		
		for clip in cliparray do (
			clipfiletokens = filterstring clip "\\"
			clipdict = ""
			for i = dirPathTokens.count + 1 to clipfiletokens.count - 1 do (
				clipdict = clipdict + clipfiletokens[i]
			)
			clipobj = clipentry clipdict clip clipfiletokens[clipfiletokens.count] false false false false
			
			append clipentryarray clipobj
		)
		

		srcfile = openfile "c:/animFlags.csv" mode:"r"
				
				
		if srcfile == undefined then (	
			messagebox "Source file is undefined."
		) 
		else (
				 
			while eof srcfile == false do (
		
				linebuffer = readline srcfile
				linetokens = filterstring linebuffer ","
				
				clipdictname = (substitutestring linetokens[1] " " "")
				clipname = (substitutestring linetokens[2] " " "") + ".clip"
				
				print clipname
				print clipdictname
				
				ex = linetokens[3] as integer
				ey = linetokens[4] as integer
				ez = linetokens[5] as integer
				ea = linetokens[6] as integer
				
				found = false
				
				--print clipdictname
				for clipobj in clipentryarray while found == false do (
					
					if RsLowercase clipobj.dictname == RsLowercase clipdictname and RsLowercase clipobj.name == RsLowercase clipname then (
						if ex == 1 then clipobj.ex = true
						if ey == 1 then clipobj.ey = true
						if ez == 1 then clipobj.ez = true
						if ea == 1 then clipobj.ea = true
						found = true
						append clipsforupdate clipobj
					)	
				)
			)
			close srcfile
			
			for clipobj in clipsforupdate do (
				--bipdir = RsConfigGetAnimDir() + "exported_bips"
				rootanimdir = RsConfigGetAnimDir()
				bipfile = replace clipobj.path (rootanimdir.count+1) 6 "exported_bips"
				bipfile = (RsRemoveExtension bipfile) + ".bip"
				bipfile = RsMakeSafeSlashes bipfile
				
				clearselection()
				selectmore rootbone
				
				RsAnimRoll.LoadBipFile bipfile loadclip:true
				
				RsCreateDummyAndMover rootbone			
				RsUpdateMover clipobj.ex clipobj.ey clipobj.ez clipobj.ea false false
				
				clearselection()
				selectmore rootbone
				RsAnimRoll.SaveClipFile clipobj.path
				
			)
		)
		setquietmode false
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	on btnExportAll3Fast pressed do (
		
		
		BuildBatchSkelArrays()
		print RsMaleAnimList
		print RsFemaleAnimList
		print RsPlayerAnimList
		
		RsBatchAnimErrors = #()

		RsInitBoneSet = #() + selection

		if (querybox "are you sure you want to do this?") == true then (
			setquietmode true
			
			
			loadmaxfile "X:\\gta\\gta_art\\anim\\BATCH_SCENES\\PLAYER.max"
			if (RsAnimRoll.IsValidForExport isBatch:true) then (
				for i = 1 to getNumNamedSelSets() do (
					if getNamedSelSetName i == "EXPORT" then select selectionSets[i]
				)
				DoExportFolderRecFast RsPlayerAnimList selection 
				gc()
			)
			loadmaxfile "X:\\gta\\gta_art\\anim\\BATCH_SCENES\\FEMALE.max"
			if (RsAnimRoll.IsValidForExport isBatch:true) then (
				for i = 1 to getNumNamedSelSets() do (
					if getNamedSelSetName i == "EXPORT" then select selectionSets[i]
				)	
				DoExportFolderRecFast RsFemaleAnimList selection
				gc()
			)
			loadmaxfile "X:\\gta\\gta_art\\anim\\BATCH_SCENES\\MALE.max"
			if (RsAnimRoll.IsValidForExport isBatch:true) then (
				for i = 1 to getNumNamedSelSets() do (
					if getNamedSelSetName i == "EXPORT" then select selectionSets[i]
				)
				DoExportFolderRecFast RsMaleAnimList selection
			)
			if (RsAnimRoll.IsValidForExport isBatch:true) then (
				for i = 1 to getNumNamedSelSets() do (
					if getNamedSelSetName i == "EXPORT" then select selectionSets[i]
				)
				DoExportFolderRecFast RsUndefAnimList selection
			)
			RsAnimRoll.BuildAnims()
			
			setquietmode false
		)
		if RsBatchAnimErrors.count > 0 then ThrowWarnings RsBatchAnimErrors
		
	)
	
	
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	on btnExportCSHeads pressed do (
		projectName = RsConfigGetProjectName()
		
		-- Load the XML file
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load ( RsConfigGetProjBinConfigDir() + "\\anim\\CutsceneHeadAnims.xml" )
	
		gtarootelement = xmlDoc.document.DocumentElement
		rootchildren = gtarootelement.childnodes
		
		-- Find the project node
		for i = 0 to ( rootchildren.Count - 1 ) do (
			child = rootchildren.itemof(i)
			if child.name == projectName then gtarootelement = child
		)

		gtaelement = gtarootelement.firstchild
		gtaelement = gtaelement.firstchild
			
		if gtaelement.name == "objects" then (
			entries = gtaelement.childnodes
		
			for i = 0 to ( entries.Count - 1 ) do (
				elem = entries.itemof(i)
				
				if elem.name == lstCsChars.selected then (
					gtaelement = elem
				) 
				else continue
			)
		) 
		else (
			messagebox "Error: Could not parse XML, objects node not found"
		) -- if gtaelement.name == "objects"
		
		faceBoneList = #()
		for obj in selection do (
			if classof obj == Point or classof obj == Biped_Object then append faceBoneList obj
		)
		
		--Suppress Max warnings before loading and disable redrawing
		SetQuietMode true
		disableSceneRedraw()
		-- Loop through every element in the XML group and open and export it.
		RsBatchAnimErrors = #()
		
		entries = gtaelement.childnodes
		for i = 0 to ( entries.Count - 1 ) do (
			elem = entries.itemof(i)
			ExportCsHead elems lstCsScene faceBoneList
		)
		enableSceneRedraw()
		SetQuietMode false
		if RsBatchAnimErrors.count > 0 then ThrowWarnings RsBatchAnimErrors
		
		
	)
	
	

	--------------------------------------------------------------
	-- Batch exporter on per scene basis
	--------------------------------------------------------------
	on btnExportCSHeadsForScene pressed do (
		RsBatchAnimErrors = #()
		SetQuietMode true
		disableSceneRedraw()
		
		projectName = RsConfigGetProjectName()
				
		-- Load the XML file
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load ( RsConfigGetProjBinConfigDir() + "\\anim\\CutsceneHeadAnims.xml" )
	
		gtarootelement = xmlDoc.document.DocumentElement
		rootchildren = gtarootelement.childnodes
		
		-- Find the project node
		for i = 0 to ( rootchildren.Count - 1 ) do (
			child = rootchildren.itemof(i)
			if child.name == projectName then gtarootelement = child
		)

		gtaelement = gtarootelement.firstchild
		gtaelement = gtaelement.firstchild
		gtachars = gtaelement.childnodes
		
		if gtaelement.name != "objects" then (
			messagebox "Error: Could not parse XML, objects node not found"
		)
		
		sceneFound = false
		for sceneObj in RsCutscenesByScene while sceneFound == false do (
			if sceneObj.sceneName == lstCsScene2.selected then (
				for csChar in sceneObj.characters do (
					
					charMaxFilename = BuildCsCharMaxFileName2 csChar
					--print charMaxFilename
					if loadmaxfile charMaxFilename == true then (
						xafFilename = BuildXafFileName sceneObj.sceneName csChar
						
						faceBoneList = #()
						for obj in selection do (
							if classof obj == Point or classof obj == Biped_Object then append faceBoneList obj
						)
						
						for thischar in gtachars do (
							if thischar.name == csChar then gtaelement = thischar
							else continue
						)
						
						xmlEntryFound = false
						for i = 0 to ( entries.Count - 1 ) while xmlEntryFound == false do (
							elem = entries.itemof(i)
					
							fileString = elem.innertext
							isCClass = ( elem.GetAttribute( "cclass" ) as booleanClass )
							
							sceneInfo = SceneInfoStruct sceneName:"" charName:""
							if RsAnimRoll.GetCsExportDetailsFromString fileString sceneInfo isCClass:isCClass == true then (
								if sceneObj.sceneName == sceneInfo.sceneName then (
									ExportCsHead elem lstCsScene2 faceBoneList
									xmlEntryFound = true
								)
							)
						)
							
					)
					else append RsBatchAnimErrors ("Failed to load max file " + charMaxFilename + ".  Check the file exists")
				)
				sceneFound = true
			)
		)
		
		enableSceneRedraw()
		SetQuietMode false
		if RsBatchAnimErrors.count > 0 then ThrowWarnings RsBatchAnimErrors
		
	)
	
	

	--------------------------------------------------------------
	--  Batch export eyelines for cutscene facials 
	--------------------------------------------------------------	
	on btnExportEyelines pressed do (
		eyelineProgressList = #()
		
		eyelineProgressFilename = RsConfigGetProjBinDir() + "/eyelineprogress.txt"
		
		eyelineProgressFile = openfile eyelineProgressFilename
		if eyelineProgressFile == undefined then eyelineProgressFile = createfile eyelineProgressFilename
		else (
			
			while eof eyelineProgressFile == false do (
				
				eyeLineEntry = readline eyelineProgressFile
				if eyeLineEntry.count > 0 then append eyelineProgressList eyeLineEntry
			)
			
		)
		close eyelineProgressFile
		
		if eyelineProgressList.count > 0 then messagebox ("Progress file found at " + eyelineProgressFilename + ".  Export will continue from " + eyelineProgressList[eyelineProgressList.count] + ".")
		
		
		RsBatchAnimErrors = #()
		eyeLineList = getFiles (RsConfigGetAnimDir() + "cutscenes/eyelines/*")
		cutScenesByCharacter=#()
		
		SetQuietMode true
		
		eyelineProgressFile = openfile eyelineProgressFilename mode:"a"
		for eyeLineFile in eyeLineList do (
			eyeLineFileName = RsRemovePath eyeLineFile
			tokens = filterstring eyeLineFileName "-"

			if tokens.count == 3 then (
				foundChar = false

				sceneName = tokens[1]
				charName = tokens[3]

				charName = substring charName 1 (charName.count - 3)
				for cutsceneObj in cutScenesByCharacter do (
					if RsLowercase cutsceneObj.charName == RsLowercase charName then (
						append cutsceneObj.eyeLineFiles eyeLineFile
						append cutsceneObj.sceneNames sceneName
						foundChar = true
					)

				)

				-- If character does not already exist in the cutscenelist then add new entry
				if foundChar == false then (
					append cutScenesByCharacter (CutsceneGroup charName:charName eyeLineFiles:#(eyeLineFile) sceneNames:#(sceneName))
				)
			)
			
		)
		qsort cutScenesByCharacter QSortCutsceneGroup
		

		
		for cutsceneObj in cutScenesByCharacter do (
			if findItem eyelineProgressList cutsceneObj.charName == 0 then (
			
				maxFile = BuildCsCharMaxFileName cutsceneObj.charName
				-- Load the original xaf

				if loadmaxfile maxFile == true then (
					eyesObj = getNodeByName "Eyes_Circle" exact:true
					if eyesObj != undefined then (
						i = 1
						for eyeLineScript in cutsceneObj.eyeLineFiles do (
							xafFileName = BuildXafFileName cutsceneObj.sceneNames[i] cutsceneObj.charName --(RsConfigGetAnimDir() + "cutscenes/Facial/" + cutsceneObj.sceneNames[i] + " v1_c1 - " + cutsceneObj.charName + "_sor3.xaf")

							select $*Circle
							if LoadSaveAnimation.loadAnimation xafFileName $ == false then append RsBatchAnimErrors ("Failed to load xaf file " + xafFileName + " for " + cutsceneObj.charName)
							else (

								-- First delete the existing keys
								deleteKeys eyesObj.pos.controller[1].controller[1]
								deleteKeys eyesObj.pos.controller[2].controller[1]


								-- Then run the script
								fileIn eyeLineScript

								-- this is a bugfix from a forum
								attArray = #()
								usrArray = #()

								select $*Circle


								animStart = 100000
								animEnd = 0

								for cCircle in (selection as array) do (
									currIntvl = getTimeRange cCircle.pos.controller #children

									if currIntvl.start < animStart and currIntvl.start >= 0 then animStart = currIntvl.start
									if currIntvl.end > animEnd then animEnd = currIntvl.end
									

								)
								
								animIntvl = interval animStart animEnd
								

								if LoadSaveAnimation.saveAnimation xafFileName $ attArray usrArray includeConstraints:false keyableTracks:true saveSegment:true segInterval:animIntvl == false then append RsBatchAnimErrors ("Failed to save xaf file " + xafFileName + " for " + cutsceneObj.charName + ".  Check it is writable")
							)

							i = i + 1 

						)

					)
					else (
						append RsBatchAnimErrors ("Couldn't find Eye node 'Eyes_Circle' for " + cutsceneObj.charName) --messagebox "Couldn't find Eye node 'Eyes_Circle'" 
					)

					format (cutsceneObj.charName + "\n") to:eyelineProgressFile
				)
				else (
					append RsBatchAnimErrors ("Failed to to open max file " + maxFile + ".") --messagebox ("Failed to to open max file " + maxFile + ".")
				)


			)
			else
				print "skipping"
		
		)
		
		close eyelineProgressFile
		
		eyelineProgressList = #()
		
		eyelineProgressFile = openfile eyelineProgressFilename
		while eof eyelineProgressFile == false do (
						
			eyeLineEntry = readline eyelineProgressFile
			if eyeLineEntry.count > 0 then append eyelineProgressList eyeLineEntry
		)
		
		SetQuietMode false
		close eyelineProgressFile
		
		if exportCount == eyelineProgressList.count then (
			if deletefile eyelineFilename == false then messagebox ("Couldn't delete progress file " + eyelineFilename + ".  It may be open in a text editor")
		)
		if RsBatchAnimErrors.count > 0 then ThrowWarnings RsBatchAnimErrors	
			
	)
	
	on btnInitCsScene2 pressed do (
		InitCutsceneByScene lstCsChars.items
	)
	
	on lstCsChars selected newsel do (
		lstCsScene.items = BuildSceneList lstCsChars.selected
	)
	
	on RsBatchAnimRoll open do (
		charList = BuildCSCharList()
		
		
		
		if lstCsChars.selected != undefined then (
			lstCsChars.items = charList
			lstCsScene.items = BuildSceneList lstCsChars.selected
		)
	)

	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	on RsBatchAnimRoll close do (
	
		RsSettingWrite "rsbatchanim" "rollup" (not RsBatchAnimRoll.open)
	)
)

/*
rollout RsCutAnimRoll "Cutscene Export"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	edittext edtCutfile "File:" width:150
	button btnLoad "..." width:15 offset:[80,-24]
	label lblPos "Pos:" offset:[-70,0]
	spinner spnXPos "" width:40 offset:[-70,-21] range:[-10000,10000,0]
	spinner spnYPos "" width:40 offset:[-20,-21] range:[-10000,10000,0]
	spinner spnZPos "" width:40 offset:[30,-21] range:[-10000,10000,0]
	button btnExport "Export"

	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////

	function getCharRoot searchObj nameBegin = (
		
		if searchObj == undefined then return undefined
	
		if nameBegin == undefined then (
		
			colonIndex = findstring searchObj.name ":"
		
			if colonIndex != undefined then (
		
				nameBegin = substring searchObj.name 1 (colonIndex - 1)
			)
		)
		
		if nameBegin != undefined then (
		
			nameLower = RsLowercase searchObj.name	
			nameBegin = RsLowercase nameBegin
		
			if nameLower == (nameBegin + ":char") then (
		
				return searchObj
			)
		)
	
		for obj in searchObj.children do (
		
			foundObj = getCharRoot obj nameBegin
			
			if foundObj != undefined then (
			
				return foundObj
			)
		)
		
		return undefined
	)

	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	on btnLoad pressed do (
	
		newCutfile = getopenfilename caption:"cut file to load" filename:edtCutfile.text types:"cutscene file (*.cut)|*.cut"	
	
		if newCutfile != undefined then (
	
			edtCutfile.text = newCutfile
		)
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	on btnExport pressed do (

		rexReset()
	
		for obj in rootnode.children do (
		
			if obj.name == "CameraExport" then (
		
				select obj 
							
				graphRoot = rexGetRoot()
						
				animation = rexAddChild graphRoot "camera" "Animation"
				rexSetPropertyValue animation "OutputPath" "c:/"
				rexSetPropertyValue animation "ChannelsToExport" "(projectData1;)(cameraTranslation;)(cameraRotation;)"
				rexSetPropertyValue animation "AnimMoverTrack" "false"
				rexSetPropertyValue animation "AnimExportSelected" "false"
				rexSetPropertyValue animation "AnimAuthoredOrient" "true"
				rexSetPropertyValue animation "AnimCompressionTolerance" "0.0005"
				rexSetPropertyValue animation "AnimProjectFlags" ""
				
				rexSetNodes animation
			)
			else (
		
--			if findstring obj.name ":Fbx_Root" != undefined then (
			
				rootObj = getCharRoot obj undefined 
						
				if rootObj != undefined then (
						
					animName = RsRemoveSpaces rootObj.name
					animName = (filterstring animName ":")[1]
				
					select rootObj 
					
					RsPedBoneTag rootObj
					
					RSCheckBoneObj rootObj 
				
					graphRoot = rexGetRoot()
							
					animation = rexAddChild graphRoot animName "Animation"
					rexSetPropertyValue animation "OutputPath" "c:/"
					rexSetPropertyValue animation "ChannelsToExport" "(translateX*;translateY*;translateZ*;)(rotateX;rotateY;rotateZ;)(projectData;projectData0;projectData1;projectData2;projectData3;projectData4;projectData5;projectData6;projectData7;)"
					rexSetPropertyValue animation "AnimMoverTrack" "false"
					rexSetPropertyValue animation "AnimExportSelected" "false"
					rexSetPropertyValue animation "AnimAuthoredOrient" "true"
					rexSetPropertyValue animation "AnimCompressionTolerance" "0.0005"
					rexSetPropertyValue animation "AnimProjectFlags" ""
					rexSetPropertyValue animation "AnimMorphWeightTracks" (rootObj.name)
					
					rexSetNodes animation
				)
			)
		)
	)

	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	on RsBatchAnimRoll close do (
	
		RsSettingWrite "rscutanim" "rollup" (not RsCutAnimRoll.open)
	)
)
*/

rollout RsCameraRoll "Camera Import"
(
	button btnExport "Import"

	on btnExport pressed do (
	
		cameraFilename = getopenfilename caption:"Select camera file" types:"Camera file(*.anim)|*.anim|"
	
		cam = rexLoadCamera cameraFilename
		
		if cam.count > 0 then (
		
			newcam = FreeCamera()
			
			animationRange = (Interval 0 (cam.count - 1))
			
			with animate on (
			
				for i = 1 to cam.count do (
				
					at time (i - 1) newcam.transform = cam[i]
				)
			)
		)		
	)
	
	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	on RsCameraRoll close do (
	
		RsSettingWrite "rscameraroll" "rollup" (not RsCameraRoll.open)
	)
)

rollout RsPropRoll "Prop Export"
(
	button btnExport "Export"
	button btnPatchExport "Patch Export"
	button btnRebuildAll "Rebuild All"
	button btnBatchExport "Batch Export"
	
--	button btnTagBones "Tag Bones"
	
	
	--------------------------------------------------------------
	-- export the textures require for specific txd's
	--------------------------------------------------------------
	fn ExportTextures texmaplist isbumplist exportDir = (

		RsMakeSurePathExists exportDir

		for i = 1 to texmaplist.count do (

			texmap = texmaplist[i]
			isbump = isbumplist[i]

			stripName = RsStripTexturePath(texmap)
			singleName = (filterstring texmap "+")[1]

			foundFiles = getfiles singleName

			if foundFiles.count > 0 then (

				outputFile = (exportDir + stripName + ".dds")

				if isbump then (

					rexExportBumpTexture texmap outputFile
				) else (

					rexExportTexture texmap outputFile
				)
			)
		)
	)
	
	fn BuildTexList obj texmaplistexport = (
		idxFragment = getattrindex "Gta Object" "Is Fragment"
		idxModelGroup = getattrindex "Gta Object" "Model Group"
		idxTxd = getattrindex "Gta Object" "TXD"
		idxPackTextures = getattrindex "Gta Object" "Pack Textures"
		
		model = obj
				
		if getattrclass model == "Gta Object" then (

			if getattr model idxFragment == true then (

				continue
			)

			if classof model == SpeedTree_4 then (

				continue
			)

			if getattr model idxPackTextures == true then (

				texmaplist = #()
				maxsizelist = #()
				isbumplist = #()

				RsGetTexMapsFromObj model texmaplist maxsizelist isbumplist

				

				for texmapname in texmaplist do (

					append texmaplistexport texmapname
				)

				
			) else if RsPackingForSingleTextures == true then (

				objtexmaplist = #()
				objmaxsizelist = #()
				objisbumplist = #()

				RsGetTexMapsFromObj model objtexmaplist objmaxsizelist objisbumplist

				txdname = RsLowercase (getattr model idxTxd)

				texmaplist = #()
				maxsizelist = #()
				isbumplist = #()
				usagelist = #()					


				for j = 1 to objtexmaplist.count do (

					texmapname = objtexmaplist[j]
					maxsize = objmaxsizelist[j]

					addToList = false

					idxFound = finditem texmaplist texmapname

					if idxFound != 0 then (

						if usagelist[idxFound] == 1 then (

							addToList = true	
						)
					)

					if addToList then (

						append texmaplistexport texmapname
					)
				)

				
			)
		)
	)

	
	fn TagPropBones = (
		-- LPXO: Set bone tag to bone name.
		meshobj = selection[1]

		for obj in selection do (

			if stricmp obj.name bonename == 0 and classof obj == Dummy then (
				setuserprop obj obj.name
			)
		)

		select meshobj

		return true
	
	)
	
	fn CreateModelLists model = (
		
		cutPropRootDir = RsConfigGetStreamDir() + "cutsprops/"
		cutPropDir = cutPropRootDir + selection[1].name
		
		outfilename = RsConfigGetStreamDir() + "mapscript/cutsprops/" + model.name + "/map.xml"
		
		idxFragment = getattrindex "Gta Object" "Is Fragment"
		idxModelGroup = getattrindex "Gta Object" "Model Group"
		idxTxd = getattrindex "Gta Object" "TXD"
		idxPackTextures = getattrindex "Gta Object" "Pack Textures"
		
		-- init xml doc
		modelXml = XmlDocument()
		modelXml.init()


		modelXmlRoot = modelXml.createelement("mapgeom")
		modelXml.document.AppendChild modelXmlRoot
		geoTexElem = modelXml.createelement("geotex")
		geoTexTexElem = modelXml.createelement("geotextex")
		
		modelXmlRoot.AppendChild(geoTexElem)
		modelXmlRoot.AppendChild(geoTexTexElem)
		
		if getattrclass model == "Gta Object" then (
		
			if getattr model idxFragment == true then (

				continue
			)

			if classof model == SpeedTree_4 then (

				continue
			)

			texFilename = cutPropRootDir + "/" + model.name + "/entity.textures"
			RsMakeSurePathExists texFilename

			RsDeleteFiles texFilename
			
			-- Always pack the textures for cutscene props
			--if getattr model idxPackTextures == true then (

				texmaplist = #()
				maxsizelist = #()
				isbumplist = #()

				RsGetTexMapsFromObjNoStrip model texmaplist maxsizelist isbumplist

				texFile = openfile texFilename mode:"w+"

				for j = 1 to texmaplist.count do (

					texmapname = texmaplist[j]
					maxsize = maxsizelist[j]
					texmapnamestrip = RsStripTexturePath texmapname
					texmapnamestrip = (filterstring texmapnamestrip ".")[1]

					outputFile = RsConfigGetTexDir() + texmapnamestrip + ".dds"			

					if isbumplist[j] then (

						rexExportBumpTexture texmapname outputFile maxsize
					) else (

						rexExportTexture texmapname outputFile maxsize
					)

					format "%\n" texmapnamestrip to:texFile
				)

				close texFile


				texmaplist = #()
				maxsizelist = #()
				isbumplist = #()

				RsGetTexMapsFromObj model texmaplist maxsizelist isbumplist
				
				objElem = modelXml.CreateElement(model.name)
				geoTexTexElem.AppendChild(objElem)

				for texmapname in texmaplist do (

					texMapElem = modelXml.CreateElement(texmapname)
					objElem.AppendChild(texMapElem)
				)
				
				objElem = modelXml.CreateElement(model.name)
				geoTexElem.AppendChild(objElem)
		
			--)
			
			
		)
		
		RsMakeSurePathExists outfilename
		result = modelXml.save outfilename
		rubyString = "geo_content = Pipeline::Content::CutscenePropGeo.new(\"" + outfilename + "\", project )\n"
		rubyString = rubyString + "component_group.add_child(geo_content)\n\n"
		append RsCutPropResourceQueue rubyString
		result
		
	)
	
	fn BuildCutPropsQueueContent patchExport:false = (
		print "entered BuildCutPropsQueueContent"
		rubyFileName = RsConfigGetScriptDir() + "/cutsprops/batch_resource.rb"
		RsMakeSurePathExists rubyFileName
		deletefile rubyFileName
		rubyFile = createfile rubyFileName

		RBGenCutPropResourcingScriptPre rubyFile
		for scriptstr in RsCutPropResourceQueue do (
			format scriptstr to:rubyFile
		)
		RBGenResourcingScriptPost rubyFile
		if patchExport == true then (
			RBGenResourcingScriptPatch rubyFile
		)

		close rubyFile

		cmdline = "ruby " + rubyFileName
		print("Command line " + cmdline)
		if doscommand cmdline != 0 then (

			messagebox "failed to build model resource"
			return false
		)

		RsCutPropResourceQueue = #()
			
			
	)
	
	
	fn ExportProps patchExport:false = (
		
		infoFileName = RsConfigGetBinDir() + "info.rbs"
		
		infoFile = openfile infoFileName mode:"w+"
		format "set_mipmapcount_max(1)\n" to:infoFile 
		format "set_mipmap_interleaving(0)\n" to:infoFile 
		close infoFile
			
		if TagPropBones() == false then (
			messagebox "Failed to load bone id xml file.  Please check you have latest tools_release\gta_bin and try exporting again."
			return false
		)
		
		if RsCreateSetupScript() == false then return false

		if selection.count != 1 then (

			messagebox "select just one object to export"
			return 0
		)

		
		texmaplist = #()
		maxsizelist = #()
		isbumplist = #()
		
		txdList = #()
		
		txdtexmaplist = #()
		txdmaxsizelist = #()
		txdisbumplist = #()
		txdusagelist = #()
		
		
		RsGetSortedTxdList rootnode.children txdlist
		
		
		for txdname in txdlist do (
				
			inputobjlist = #()
			texmaplist = #()
			maxsizelist = #()
			isbumplist = #()
			usagelist = #()
			
			
			RsGetInputObjectList rootnode.children inputobjlist
			RsGetTexMapsByTxdName texmaplist maxsizelist isbumplist usagelist txdname srcobjlist:inputobjlist isCutsceneObject:true				

			append txdtexmaplist texmaplist
			append txdmaxsizelist maxsizelist
			append txdisbumplist isbumplist
			append txdusagelist usagelist
		)
		
		

		-- export files
		cutPropRootDir = RsConfigGetStreamDir() + "cutsprops/"
		cutPropDir = cutPropRootDir + selection[1].name					

		obj = selection[1]
		objDir = cutPropDir + "/" + (obj.name)

		rexReset()
		graphRoot = rexGetRoot()
		
		
		

		select obj

		entity = rexAddChild graphRoot "entity" "Entity"
		rexSetPropertyValue entity "OutputPath" cutPropDir
--		
		
		select obj
		
		meshobj = rexAddChild entity "mesh" "Mesh"
		rexSetPropertyValue meshobj "OutputPath" cutPropDir
		rexSetPropertyValue meshobj "ExportTextures" "true"
		rexSetPropertyValue meshobj "TextureOutputPath" (RsConfigGetTexDir())
		rexSetPropertyValue meshobj "MeshForSkeleton" "false"
--		rexSetPropertyValue meshobj "MeshAsAscii" "false"
--		rexSetPropertyValue meshobj "MeshSkinOffset" "false"
		rexSetNodes meshobj
		
		RsGetTexMapsFromObj obj texmaplist maxsizelist isbumplist
		
		select obj
		
		skeleton = rexAddChild entity "skeleton" "Skeleton"
		rexSetPropertyValue skeleton "OutputPath" cutPropDir
		rexSetPropertyValue skeleton "ChannelsToExport" "(transX;transY;transZ;)(rotX;rotY;rotZ;)"
		rexSetPropertyValue skeleton "SkeletonWriteLimitAndLockInfo" "true"
		rexSetPropertyValue skeleton "SkeletonRootAtOrigin" "true"
		rexSetPropertyValue skeleton "SkeletonUseBoneIDs" "true"
		rexSetNodes skeleton

			
		select obj
		
		RsSetMapsFlags true true true true
		
		rexExport()
		
			/*
		-- build script file

		cutFile = "cutsprops/" + obj.name
		luaFileName = RsConfigGetScriptDir() + "cutsprops/" + obj.name + ".rbs"
		RsMakeSurePathExists luaFileName

		testlist = #()

		--BuildTexList obj testlist

		luaFile = openfile luaFileName mode:"w+"

		format "require(\"%config.rbs\")\n" (RsConfigGetProjBinDir()) to:luaFile
		format "require(dirBin .. \"script/buildtxd.rbs\")\n" to:luaFile
		format "require(dirBin .. \"script/buildmodeldictionary.rbs\")\n" to:luaFile
		format "require(dirBin .. \"script/buildMapGeometries.rbs\")\n" to:luaFile
		format "require(dirBin .. \"script/convert.rbs\")\n" to:luaFile

		--format "require(dirBin .. \"script/buildMapDynamicBounds.rbs\")\n\n" to:luaFile

		if patchExport == true then (
			patchDir = RsConfigGetPatchDir()
			RsMakeSurePathExists patchDir
			format "dirPatch = \"%\"\n" patchDir to:luaFile
		)
		format "dirCutProps = dirStream .. \"cutsprops/\"\n" cutFile to:luaFile
		
		format "cutPropName = \"%\"\n" selection[1].name to:luaFile
		format "cutPropFile = dirCutProps .. cutPropName\n\n" to:luaFile

		format "objWithTexTexList = {\n" to:luaFile
		
		idxFragment = getattrindex "Gta Object" "Is Fragment"
		idxModelGroup = getattrindex "Gta Object" "Model Group"
		idxTxd = getattrindex "Gta Object" "TXD"
		idxPackTextures = getattrindex "Gta Object" "Pack Textures"
				
		model = obj
		

		if getattrclass model == "Gta Object" then (

			if getattr model idxFragment == true then (

				continue
			)

			if classof model == SpeedTree_4 then (

				continue
			)

			texFilename = cutPropRootDir + "/" + obj.name + "/entity.textures"
			RsMakeSurePathExists texFilename
								
			RsDeleteFiles texFilename

			if getattr model idxPackTextures == true then (
				
				texmaplist = #()
				maxsizelist = #()
				isbumplist = #()

				RsGetTexMapsFromObjNoStrip model texmaplist maxsizelist isbumplist

				texFile = openfile texFilename mode:"w+"

				for j = 1 to texmaplist.count do (

					texmapname = texmaplist[j]
					maxsize = maxsizelist[j]
					texmapnamestrip = RsStripTexturePath texmapname
					texmapnamestrip = (filterstring texmapnamestrip ".")[1]

					outputFile = RsConfigGetTexDir() + texmapnamestrip + ".dds"			

					if isbumplist[j] then (

						rexExportBumpTexture texmapname outputFile maxsize
					) else (

						rexExportTexture texmapname outputFile maxsize
					)

					format "%\n" texmapnamestrip to:texFile
				)

				close texFile
				
				
				texmaplist = #()
				maxsizelist = #()
				isbumplist = #()

				RsGetTexMapsFromObj model texmaplist maxsizelist isbumplist

				format "\t{" to:luaFile

				for texmapname in texmaplist do (

					format "\"%\"," texmapname to:luaFile
				)

				format "},\n" to:luaFile
			) else if RsPackingForSingleTextures == true then (

				objtexmaplist = #()
				objmaxsizelist = #()
				objisbumplist = #()

				RsGetTexMapsFromObj model objtexmaplist objmaxsizelist objisbumplist

				txdname = RsLowercase (getattr model idxTxd)

				texmaplist = #()
				maxsizelist = #()
				isbumplist = #()
				usagelist = #()					

				TxdNum = finditem txdlist txdname

				if TxdNum != 0 then (

					texmaplist = txdtexmaplist[TxdNum]
					maxsizelist = txdmaxsizelist[TxdNum]
					isbumplist = txdisbumplist[TxdNum]
					usagelist = txdusagelist[TxdNum]
				)

--					RsGetTexMapsByTxdName texmaplist maxsizelist isbumplist usagelist txdname srcobjlist:inputobjlist

				format "\t{" to:luaFile
				
				
				for j = 1 to objtexmaplist.count do (

					texmapname = objtexmaplist[j]
					
					maxsize = objmaxsizelist[j]

					addToList = false

					idxFound = finditem texmaplist texmapname
					
					if idxFound != 0 then (
						
						if usagelist[idxFound] == 1 then (

							addToList = true	
						)
					)

					if addToList then (

						format "\"%\"," texmapname to:luaFile
					)
				)

				format "},\n" to:luaFile
			)
		)

			
		format "}\n\n" to:luaFile
		

		format "modelList = {\n" to:luaFile

		format "\"%\"\n" (obj.name) to:luaFile


		format "}\n\n" to:luaFile

		format "setConfigOverride(dirBin .. \"info.rbs\")\n" to:luaFile

		if patchExport == false then (
			format "buildMapGeometriesWithTex(dirCutProps,modelList,objWithTexTexList)\n" to:luaFile
		)
		else (
			format "buildMapGeometriesWithTexPatch(dirCutProps,dirPatch,modelList,objWithTexTexList)\n" to:luaFile
			format "if configurations.win32.enabled == true then\n" to:luaFile
			format "\tconvert(dirPatch .. cutPropName ..\".idr\",dirPatch .. cutPropName .. \".wdr\",\"win32\")\n" to:luaFile
			format "end\n" to:luaFile
			format "if configurations.xenon.enabled == true then\n" to:luaFile
			format "\tconvert(dirPatch .. cutPropName ..\".idr\",dirPatch .. cutPropName .. \".xdr\",\"xenon\")\n" to:luaFile
			format "end\n" to:luaFile
			format "if configurations.ps3.enabled == true then\n" to:luaFile
			format "convert(dirPatch .. cutPropName ..\".idr\",dirPatch .. cutPropName .. \".cdr\",\"ps3\")\n" to:luaFile
			format "end\n" to:luaFile
		)
		
		

		close luaFile

		cmdline = RsConfigGetBinDir() + RsConfigGetRagebuilder() + " " + luaFileName
		print("Command line " + cmdline)
		if doscommand cmdline != 0 then (

			messagebox "failed to build model resource"
			return false
		)
		*/

		return true
	)
	
	
	fn BatchExportProps projectname = (
		
		-- Load the XML file
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load ( RsConfigGetProjBinConfigDir() + "\\anim\\BatchCutscenes.xml" )
	
		gtarootelement = xmlDoc.document.DocumentElement
		rootchildren = gtarootelement.childnodes
		
		-- Find the project node
		for i = 0 to ( rootchildren.Count - 1 ) do (
			child = rootchildren.itemof(i)
			if child.name == projectName then gtarootelement = child
		)
		
		gtaelement = gtarootelement.firstchild
		gtaelement = gtaelement.firstchild
		gtachildren = gtaelement.childnodes
		
		if gtaelement.name != "objects" then (
			messagebox "Error: Could not parse XML, objects node not found"
		)

		SetQuietMode true
		
		-- Loop through every element in the XML group and open and export it.
		for i = 0 to ( gtachildren.Count - 1 ) do (
			elems = gtachildren.itemof(i)
			
			projpath = RsLowercase(RsMakeBackSlashes(RsConfigGetProjRootDir()))
			propfilename =  projpath + projectName + "_art\\anim\\cutscenes\\Models\\props\\" + RsLowercase(elems.innertext)
					
			if RsCheckFileHasLoaded propfilename == true then (
				tokens = filterstring ( RsLowercase(elems.innertext) ) "."
				for obj in rootnode.children do (
					if RsLowercase(obj.name) == RsLowercase(tokens[1]) then select obj
				)
				if selection.count == 1 then (
					if ExportProps() == true then (
						CreateModelLists selection[1]
					)
				)
				else append RsCutsBatchWarnings ("Could not find mesh " + RsLowercase(tokens[1]) " in " + elems.innertext)
			)
			else append RsCutsBatchWarnings ("Could not load " + elems.innertext)
			
		)
		SetQuietMode false
		BuildCutPropsQueueContent()
	)
	
	fn ThrowWarnings batchWarnings = (
		if RsCutsBatchWarnings.count > 0 then (
			global gBatchWarnings = RsCutsBatchWarnings

			rollout RsBatchWarningsRoll "Batch Export Warnings"
			(
				listbox lstMissing items:gBatchWarnings
				button btnOK "OK" width:100 pos:[250,150]

				on btnOK pressed do (

					DestroyDialog RsBatchWarningsRoll
				)	
			)

			CreateDialog RsBatchWarningsRoll width:750 modal:true
		)
	)
	
	
	on btnRebuildAll pressed do (
		rbscript = "content.name == 'cutsprops' and content.xml_type == 'rpf'"
			contenttype = bit.or RS_CONTENT_OUTPUT RS_CONTENT_PLATFORM
			contenttype = bit.or contenttype RS_CONTENT_PEDS
			RsBuildAndConvertImage (RsConfigGetStreamDir() + "cutsprops/") rbscript (RsConfigGetProjectName()) contenttype dorebuild:true
	)
	
	on btnExport pressed do (
		if ExportProps() == true then (
			CreateModelLists selection[1]
		)
		BuildCutPropsQueueContent()
		if querybox "Wanna build the image?" == true then (
			rbscript = "content.name == 'cutsprops' and content.xml_type == 'rpf'"
			contenttype = bit.or RS_CONTENT_OUTPUT RS_CONTENT_PLATFORM
			contenttype = bit.or contenttype RS_CONTENT_PEDS
			RsBuildAndConvertImage (RsConfigGetStreamDir() + "cutsprops/") rbscript (RsConfigGetProjectName()) contenttype
			
		)
	)
	
	on btnPatchExport pressed do (
		RsClearPatchDir()
		if ExportProps patxhExport:true == true then (
			CreateModelLists selection[1]
		)
		BuildCutPropsQueueContent patchExport:true
	)
	
	on btnBatchExport pressed do (
		BatchExportProps RsSettingsRoll.lstConfig.selected
		if querybox "Wanna build the image?" == true then (
			rbscript = "content.name == 'cutsprops' and content.xml_type == 'rpf'"
			contenttype = bit.or RS_CONTENT_OUTPUT RS_CONTENT_PLATFORM
			contenttype = bit.or contenttype RS_CONTENT_PEDS
			RsBuildAndConvertImage (RsConfigGetStreamDir() + "cutsprops/") rbscript (RsConfigGetProjectName()) contenttype
			
		)
	)
	
--	on btnTagBones pressed do (
--		TagPropBones()
--	)

)

/*
rollout RsFourthFingerRoll "The Four Finger Club"
(
	button btnBatchFinger "Batch Finger"
	button btnFixTrks "Fix Tracks"
	
	
	fn SortTrackFiles = (
		SetQuietMode true
		
		bipList2 = #()
		dirList2 = #()
		
		dirList2 = getDirectories "x:\\gta\\gta_art\\anim\\exported_bips\\*"
		for dirs in dirList2 do (
			join dirList2 (getDirectories (dirs + "*"))
		)

		for dirs in dirList2 do (
			join bipList2 (getFiles (dirs + "*.bip"))
		)
		
		
		
		for files in bipList2 do (
			if files != undefined then (
			
				trkFile = substring files 1 (files.count - 4)
				trkFile = trkFile + ".trk"
				

				fileArr = getFiles trkFile

				if fileArr.count == 0 then ( 
					trkFile = false
				)
				else (
					trkFile = true
				)
				
				nodeRoot = getnodebyname "Char" exact:true
				select nodeRoot

				RsAnimRoll.LoadBipFile files				
				fingerbone = getnodebyname "Char R Finger4" exact:true
				selectmore fingerbone
				
				fingerbone = getnodebyname "Char R Finger41" exact:true
				selectmore fingerbone
				
				fingerbone = getnodebyname "Char R Finger42" exact:true
				selectmore fingerbone
				
				fingerbone = getnodebyname "Char L Finger4" exact:true
				selectmore fingerbone
				
				fingerbone = getnodebyname "Char L Finger41" exact:true
				selectmore fingerbone
				
				fingerbone = getnodebyname "Char L Finger42" exact:true
				selectmore fingerbone
				
				
				
				RsAnimRoll.SaveBipFile files
			)
		)
		
		SetQuietMode false
	)
	
	fn CopyAnimToWeeFingerBone obj sourceObj moveKey = (

		sliderTime = moveKey.time
		obj.transform = sourceobj.transform


	)

	fn CopyAnimToWeeFingerBones = (

		bipList = #()
		dirList = #()
		
		
		join dirList (getDirectories "x:\\gta\\gta_art\\anim\\exported_bips\\MISS\\*")
		join dirList (getDirectories "x:\\gta\\gta_art\\anim\\exported_bips\\MOVE_GNG@\\*")
		join dirList (getDirectories "x:\\gta\\gta_art\\anim\\exported_bips\\MOVE_M@\\*")
		
		
		for dirs in dirList do (
			join bipList (getFiles (dirs + "*.bip"))
		)
		

--		
		errorList = #()
		
		nodeRoot = getnodebyname "Char" exact:true
		select nodeRoot
		nodeRoot.transform.controller.figureMode = false
		--SetQuietMode true

		garboCount = 0
		for files in bipList do (

			if garboCount == 20 then (
				gc()
				garboCount = 0
			)

			if files != undefined then (
				nodeRoot = getnodebyname "Char" exact:true
				select nodeRoot

				RsAnimRoll.LoadBipFile files

				nodePel = getnodebyname "Char Pelvis" exact:true

				animate on (
					for moveKey in nodePel.transform.controller.keys do (

						obj = $'Char R Finger4'
						sourceObj = $'Char R Finger3'
						CopyAnimToWeeFingerBone obj sourceObj moveKey

						obj = $'Char R Finger41'
						sourceObj = $'Char R Finger31'
						CopyAnimToWeeFingerBone obj sourceObj moveKey

						obj = $'Char R Finger42'
						sourceObj = $'Char R Finger32'
						CopyAnimToWeeFingerBone obj sourceObj moveKey

						obj = $'Char L Finger4'
						sourceObj = $'Char L Finger3'
						CopyAnimToWeeFingerBone obj sourceObj moveKey

						obj = $'Char L Finger41'
						sourceObj = $'Char L Finger31'
						CopyAnimToWeeFingerBone obj sourceObj moveKey

						obj = $'Char L Finger42'
						sourceObj = $'Char L Finger32'
						CopyAnimToWeeFingerBone obj sourceObj moveKey

					)
				)


				RsAnimRoll.SaveBipFile files
				
			)
			else (
				append errorList (files + " could not be saved")	
			)
		)

		SetQuietMode false

		if errorList.count > 0 then (
			rollout RsAnimCopyErrs "Errors and Warnings"
			(
				listbox lstErrors "Errors:" items:errorList
				button btnOK "OK" width:100 pos:[150,340]

				on btnOK pressed do (
					DestroyDialog RsAnimCopyErrs
				)	


			)

			CreateDialog RsAnimCopyErrs width:400 modal:modaldialog
		)
		garboCount = garboCount + 1
		
	)
	
	on btnFixTrks pressed do (
		if queryBox "Are you sure you want to load and save all bips?" == true then SortTrackFiles()
	)
	
	
	on btnBatchFinger pressed do (
		if queryBox "Are you sure you want to copy the 3rd finger keys to the 4th finger on all bips?" == true then CopyAnimToWeeFingerBones()
	)
	
	
)
*/

try CloseRolloutFloater RsAnimUtil catch()
RsAnimUtil = newRolloutFloater "Rockstar Anim Exporter" 200 430 50 126
addRollout RsSettingsRoll RsAnimUtil rolledup:(RsSettingsReadBoolean "rssettings" "rollup" false)
addRollout RsAnimRoll RsAnimUtil rolledup:(RsSettingsReadBoolean "rsanim" "rollup" false)
addRollout RsToleranceRoll RsAnimUtil rolledup:(RsSettingsReadBoolean "rstolerance" "rollup" false)
addRollout RsBatchAnimRoll RsAnimUtil rolledup:(RsSettingsReadBoolean "rsbatchanim" "rollup" false)
--addRollout RsCutAnimRoll RsAnimUtil rolledup:(RsSettingsReadBoolean "rscutanim" "rollup" false)
addRollout RsCameraRoll RsAnimUtil rolledup:(RsSettingsReadBoolean "rscameraroll" "rollup" false)
addRollout RsPropRoll RsAnimUtil rolledup:(RsSettingsReadBoolean "rsproproll" "rollup" false)
--addRollout RsFourthFingerRoll RsAnimUtil rolledup:(RsSettingsReadBoolean "rsfourthfingerroll" "rollup" false)
