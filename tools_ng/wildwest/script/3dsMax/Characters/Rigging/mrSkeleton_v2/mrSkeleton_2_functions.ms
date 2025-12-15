-- filein "X:/wildwest/script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_functions.ms"

--function file for mrSkeleton v2
--

global RSTA_buildBoneFromMarker
global RSTA_getAllChildren
global RSTA_prepBoneStructobj
global RSTA_alignNodeToTarget
global RSTA_moveBonesToMarkers
global RSTA_buildMarkersFromSkeleton
global RSTA_buildDummyMover
global RSTA_generateSkelFromMarkers
global RSTA_createStretchyRig	

-- global lastUp = undefined
global nodesToDelete = #()

global testValueBuildAsProp = undefined 

struct boneLinkages (boneObject, boneParent, boneChild, boneColour) --struct for storing hierarchical info

----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
fn rsta_derivePropRigBoneRoot propNode = 
(
	--this will poll the skin modifier on a picked propNode object
	--and build a list of the bones used so we canderive which rig
	--is used.
	
	skinModIndex = undefined 
	for m = 1 to propNode.modifiers.count do
	(
		if classof propNode.modifiers[m] == Skin do
		(
			skinModIndex = m
		)
	)
	
	skinMod = propNode.modifiers[skinModIndex]
	
	boneNodes = #()
	skinnedBonesCount = skinOps.GetNumberBones skinMod
	
	for b = 1 to skinnedBonesCount do
	(
		thisBone = getNodeByName (skinOps.GetBoneName skinMod b 0)
		
		append boneNodes thisBone
	)
	
	dummyNode = undefined
	
	for boneOb in boneNodes do 
	(
		tn = boneOb
		
		while dummyNode == undefined do
		(
			if tn.parent != undefined then
			(
				tn = tn.parent
			)
			else
			(
				dummyNode = tn
			)
		)
	)
	
	return dummyNode
)


fn RSTA_getVersionNumber rootObj = 
(
	--first off we need to query the version number set on the rootObj attr
	local versionNumber = "0.0"
	
	if rootObj.modifiers[#VersionNumber] != undefined do 
	(
		versionNumber = rootObj.modifiers[#VersionNumber].Ver
	)

	
	--now we loop through scriptfile array and add each ones version no to versionNumber
	
	local scriptFileArray = #(
		(theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_ui.ms"),
		(theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_functions.ms"),
		(theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_weaponRigging_functions.ms"),
		(theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_propRigging_functions.ms"),
		(theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_propRigging_subRollouts.ms")		
		)
		
	for toolFileName in scriptFileArray do 
	(
		versionNumber = RSTA_getToolRevision toolFileName versionNumber
	)
			
-- 	versionTag = ("Generated with tool revision: "+(versionNumber as string)+"\n")
	
-- 	return versionTag
	return versionNumber
)

fn RSTA_addPhNodes = 
(
	renameArrayA = #(
		#("PH_L_Hand", "BONETAG_L_PH_Hand"),
		#("PH_R_Hand", "BONETAG_R_PH_Hand"),
		#("IK_L_Hand", "IK_L_Hand"),
		#("IK_R_Hand", "IK_R_Hand"),
		#("IK_L_Hand", "IK_L_Hand"),
		#("PH_L_Foot", "BONETAG_L_PH_Foot"),
		#("PH_R_Foot", "BONETAG_R_PH_Foot"),
		#("IK_R_Foot", "IK_R_Foot"),
		#("IK_L_Foot", "IK_L_Foot")
		)	
	
	phParents = #(
-- 		#("SKEL_L_Hand", "PH_L_Hand","IK_L_Hand"),
-- 		#("SKEL_R_Hand", "PH_R_Hand","IK_R_Hand"),
-- 		#("SKEL_L_Foot", "PH_L_Foot", "IK_L_Foot"),
-- 		#("SKEL_R_Foot", "PH_R_Foot", "IK_R_Foot")
		#("SKEL_L_Finger00", "PH_L_Hand","IK_L_Hand"),
		#("SKEL_R_Finger00", "PH_R_Hand","IK_R_Hand"),
		#("SKEL_L_Toe0", "PH_L_Foot", "IK_L_Foot"),
		#("SKEL_R_Toe0", "PH_R_Foot", "IK_R_Foot")		
		)
		
-- 	cSel  = selection as array
	for i = 1 to phParents.count do 
	(
		parNode = getNodeByName phParents[i][1]
		
		if parNode != undefined then
		(
			for mn = 2 to 3 do
			(
				mkrNode = getNodeByName phParents[i][mn]
			
				if mkrNode == undefined then
				(
-- 					print ("Couldn't find "+phParents[i][mn])
-- 				)
-- 				else
-- 				(
					marker = point pos:[0,0,0] name:phParents[i][mn] size:0.1 centermarker:off axisTripod:off cross:on constantscreensize:off drawontop:off
					marker.position = parNode.position
					marker.parent = parNode
					marker.wirecolor = color 135 59 8
					
					udp = ("tag = "+marker.name+"\r\n"+"exportTrans = true")
					
					for item = 1 to renameArrayA.count do 
					(
						if marker.name == renameArrayA[item][1] do
						(
							udp = ("tag = "+renameArrayA[item][2]+"\r\n"+"exportTrans = true")
						)	
					)
					setUserPropBuffer marker ("tag = "+marker.name+"\r\n"+"exportTrans = true")
					
					select marker 
					freezeTransform()
				)
			)
		)
		else
		(
			format ("Couldn't find parent node: "+phParents[i][1]+"\n")
		)
	)
)



fn RSTA_forceOrientRigRoot = 
(
	local currsel = selection as array
	orientData = #( --index1 = the node, index2 = the rotation
		#("Dummy01", (quat 0 0 0 1)),
		#("mover", (quat 0 0 0 1)),
		#("SKEL_ROOT", (quat 0 0 -1 0)),
		#("SKEL_Spine_Root", (quat -0.707107 0 -0.707107 0))
		)
		
	for i = 1 to orientData.count do 
	(		
		local obj = getNodeByName orientData[i][1]
		
		if obj != undefined do 
		(
			local desiredRot = orientData[i][2]
			
			local objKids = #()
			local objParent = obj.parent
			local objPos = in coordsys world obj.position
				
			for kid in obj.children do 
			(
				append objKids kid
				kid.parent = undefined
			)
			
			obj.parent = undefined
			
			in coordsys world obj.rotation = desiredRot
			in coordsys world obj.position = objPos	
			select obj
			RSTA_FreezeTransform()
			
			obj.parent = objParent
			select currSel
			for kid in objKids do 
			(
				kid.parent = obj
			)		
			
			format ("Orientation forced for "+orientData[i][1]+"\n")
		)
	)
)

fn RSTA_extractSkelFileFromZip = 
(
	--ok finding the zip file may be a big hack as it could be a component ped, a streamed ped or a cs ped
	--what i'm gonna do firstly is to look in all three locations and then if i find duplicates, then use the latest file
	
	local zipFileArray = #()
	
	local thisMaxFile = (filterString maxfileName ".")[1]
	--X:\gta5\assets_ng\export\models\cdimages\componentpeds\a_c_cat_01.ped.zip
	local extension = ".ped.zip"
	local componentPedPath = rsMakeSafeSlashes(theProjectRoot+"assets_ng/export/models/cdimages/componentpeds/")
	local streamedPedPath = rsMakeSafeSlashes(theProjectRoot+"assets_ng/export/models/cdimages/streamedpeds/")
	local csPedPath = rsMakeSafeSlashes(theProjectRoot+"assets_ng/export/levels/gta5/generic/cutspeds")
	
	local cPed = doesFileExist (componentPedPath+thisMaxFile+extension)
	if cPed == true do
	(
		append zipFileArray (componentPedPath+thisMaxFile+extension)
	)
	
	local sPed = doesFileExist (streamedPedPath+thisMaxFile+extension)
	if sPed == true do
	(
		append zipFileArray (streamedPedPath+thisMaxFile+extension)
	)
	
	local csPed = doesFileExist (csPedPath+thisMaxFile+extension)
	if csPed == true do
	(
		append zipFileArray (csPedPath+thisMaxFile+extension)
	)	
	
	if zipFileArray.count == 0 then
	(
		format ("Couldn't find zip file for "+thisMaxFile+extension)
		messagebox ("Couldn't find zip file for: \n"+thisMaxFile+extension+"\n"+"Skel extraction failed.") beep:true title:"WARNING!"
	)
	else
	(
		newestFile = zipFileArray[1]
		
		timeData = #(
			#(), -- month 1
			#(), -- day 2
			#(), -- year 3
			#(), --am/Pm 4
			#(), -- hour 5
			#(), --mins 6
			#() --secs 7
			)
		
		for zipFile in zipFileArray do 
		(
			local fileDate = getFileModDate zipFile
			
			local strip = filterstring fileDate "/"
			local month = strip[1]
				append timeData[1] month
			local day = strip[2]
				append timeData[2] day
			local strip2 = filterstring strip[3] " "
			
			local year = strip2[1]
				append timeData[3] year
			local amPm = strip2[3]
			
				if amPm == "AM" then
				(
					amPm = 1
				)
				else
				(
					amPm = 2
				)
				append timeData[4] amPm
			local strip3 = filterString strip2[2] ":"
			
			local hour = strip3[1]
				append timeData[5] hour
			local mins = strip3[2]
				append timeData[6] mins
			local secs = strip3[3]
				append timeData[7] secs
		)
		
		newestFile = zipFileArray[1]
		
		local year = timeData[1][3]
		local month = timeData[1][1]
		local day = timeData[1][2]
		
		local amPm = timeData[1][4]
		local hour = timeData[1][5]
		local mins = timeData[1][6]
		local secs = timeData[1][7]
		
		newestDataIndex = 1
		for t = 2 to timeData[1].count do 
		(
			local thisYear = timeData[t][3]
			local thisMonth = timeData[t][1]
			local thisDay = timeData[t][2]
			
			local thisAmPm = timeData[t][4]
			local thisHour = timeData[t][5]
			local thisMins = timeData[t][6]
			local thisSecs = timeData[t][7]
			
			if thisYear > year then --ok we'll just overwrite everything
			(
				newestFile = zipFileArray[t]
				year = thisYear
				month =thisMonth
				day = thisDay
				amPm = thisAmPm
				hour = thisHour
				mins = thisMins
				secs = thisSecs
			)
			else
			(
				if year == thisYear do
				(
					if thisMonth > month then
					(
						newestFile = zipFileArray[t]
						year = thisYear
						month =thisMonth
						day = thisDay
						amPm = thisAmPm
						hour = thisHour
						mins = thisMins
						secs = thisSecs
					)
					else
					(
						if month == thisMonth do
						(
							if thisDay > day then
							(
								newestFile = zipFileArray[t]
								year = thisYear
								month =thisMonth
								day = thisDay
								amPm = thisAmPm
								hour = thisHour
								mins = thisMins
								secs = thisSecs								
							)
							else
							(
								if thisDay == day do 
								(
									if thisAmPm > amPm then
									(
										newestFile = zipFileArray[t]
										year = thisYear
										month =thisMonth
										day = thisDay
										amPm = thisAmPm
										hour = thisHour
										mins = thisMins
										secs = thisSecs												
									)
									else
									(
										if thisAmPm == amPm do
										(
											if thisHour > hour then
											(
												newestFile = zipFileArray[t]
												year = thisYear
												month =thisMonth
												day = thisDay
												amPm = thisAmPm
												hour = thisHour
												mins = thisMins
												secs = thisSecs													
											)
											else
											(
												if thisHour == hour do
												(
													if thisMins > mins then
													(
														newestFile = zipFileArray[t]
														year = thisYear
														month =thisMonth
														day = thisDay
														amPm = thisAmPm
														hour = thisHour
														mins = thisMins
														secs = thisSecs	
													)
													else
													(
														if thisMins == mins do 
														(
															if thisSec > secs do 
															(
																newestFile = zipFileArray[t]
																year = thisYear
																month =thisMonth
																day = thisDay
																amPm = thisAmPm
																hour = thisHour
																mins = thisMins
																secs = thisSecs																	
															)
														)
													)
												)
											)
										)
									)
								)
							)
						)
					)
				)
			)
		)
		
		format ("Most recently exported zip was "+(newestFile as string)+"\n")
		
		--now we can actually extract what we want!
		
		
		local zipFile = (dotNetClass "Ionic.Zip.ZipFile").Read newestFile
		local extractPath = "c:/temp/SkelFile"
		
		makeDir extractPath --just a failsafe
		
		--now we'll ensure that the extractPath is empty
		local files = getFiles (extractPath+"/*.*")
		for f = files.count to 1 by -1 do
		(
			deleteFile files[f]
		)
		
		--firstly extract the ift
		
		local selectionCriteria = ("name = "+thisMaxFile+".ift.zip")
		local directoryPathInArchive = "" --these zips dont have a folder structure
		
		zipFile.ExtractSelectedEntries selectionCriteria directoryPathInArchive extractPath (dotNetClass "Ionic.Zip.ExtractExistingFileAction").OverwriteSilently

		--clean
		zipFile.dispose()
		
		local iftFile = undefined
		files = getFiles (extractPath+"/*.*")
		if files.count == 1 then
		(
			iftFile = files[1]
			
			--now extract the skel file from the ift
			format "Found the ift!\n"
			
			local zipFile = (dotNetClass "Ionic.Zip.ZipFile").Read iftFile
			
			selectionCriteria = ("name = "+"skeleton.skel")
			
			zipFile.ExtractSelectedEntries selectionCriteria directoryPathInArchive extractPath (dotNetClass "Ionic.Zip.ExtractExistingFileAction").OverwriteSilently
			
			--clean
			zipFile.dispose()		

			skelFiles = getFiles (extractPath+"/skeleton.skel")
			
			if skelFiles.count == 1 then
			(
				format "Skel file extracted from zip sucessfully\n"
				
				--now we need to rename the skel file
				lToolsRoot = RsConfigGetToolsRootDir()
				output_name = rsMakeSafeSlashes(lToolsRoot+"/etc/config/anim/skeletons/"+thisMaxFile+".skel")
-- 				renameFile (extractPath+"/skeleton.skel") (extractPath+"/"+thisMaxFile+".skel")
				renameFile (extractPath+"/skeleton.skel") output_name
				
				format ("Renamefile "+(extractPath+"/skeleton.skel")+" "+output_name+"\n")
				
				--now we need to copy this file to X:\gta5\tools_ng\etc\config\anim\skeletons
				
				
-- 				output_name = rsMakeSafeSlashes(lToolsRoot+"/etc/config/anim/skeletons/"+thisMaxFile+".skel")
				
				RSTA_addEditFileInPerforce output_name
				
-- 				existing = doesFileExist output_name
-- 				
-- 				if existing == true then  
-- 				(
-- 					gRsPerforce.sync output_name silent:true 
-- 					gRsPerforce.edit output_name silent:true
-- 					
-- 					format ("Updated "+output_name+" in p4.\n")
-- 				)	
-- 				else --ok we need to add to p4
-- 				(
-- 					gRsPerforce.add #(output_name) silent:true
-- 					format ("Added "+output_name+" to p4.\n")
-- 				)				
			)
			else
			(
				format "Skel extraction has failed during skel extraction.\n" 
				messagebox "Skel extraction has failed during skel extraction." beep:true
			)
		)
        else
		(
			format "Skel extraction has failed during ift extraction.\n" 
			messagebox "Skel extraction has failed during ift extraction." beep:true
		)
	)
)

fn boneDebugPositioner masterUi childUi = 
(
	/**
	USED TO POSITION THE BONE DEBUG WINDOW
	TO THE LEFT OR RIGHT OF MRSKELETON
	**/
	--need to test if the masterUI position is at the extents of the screen
	--if its on the right edge we need to position boneDebug window on left
	--otherwise onthe right
	totalScreensize = sysInfo.DesktopSize 
	
	pos = getDialogPos masterUi
	
	maxuiWidth = masterUi.Width+childUi.width

	maxRightSide = (totalScreenSize[1] - masterUi.width)
	
	padding = 12
	
	if pos[1] > maxRightSide then
	(
		--ok we need to position on Left side
		pos = [(pos[1] - (childUi.width + padding)),pos[2]]
	)
	else
	(
		pos = [(pos[1] + (masterUi.width + padding)),pos[2]]
	)
	
	if childUi != undefined do
	(
		setDialogPos childUi pos
	)
)

fn RSTA_outputBoneDataToUI parsedData = 
(
	/**
	USED TO PREPARE PARSED DATA INTO TEXT FOR OUTPUT TO THE
	TEXTBOX ON THE BONEDEBUG FLOATER
	**/
	outputText = ""
	for i = 1 to parsedData.count do 
	(
		thisData = parsedData[i]
		
		str0 = ("----------"+thisData.boneName+"-------------\n\n")
		str1 = ("Bone name:         "+thisData.boneName)
		str2 = ("Bone name Hash:    "+(thisData.boneNameHash as string))
		str3 = ("Bone tag:          "+thisData.boneTag)
		str4 = ("Bone tag Hash:     "+(thisData.boneTagHash as string)+"\n")
		str5 = ("Transform Locks T:        "+(thisData.TransformLocks_T as string))
		str6 = ("Transform Locks R:        "+(thisData.TransformLocks_R as string))
		str7 = ("Transform Locks S:        "+(thisData.TransformLocks_S as string)+"\n")
		str8 = ("exportTrans enabled:  "+(thisData.TransEnableTag as string))
		str9 = ("exportRot enabled:    "+(thisData.RotEnableTag as string))
		str10 = ("exportScale enabled: "+(thisData.ScaleEnableTag as string)+"\n")
		str11 = ("animEnabled:             "+(thisData.animEnabled as string))
		str12 = ("ik enabled:              "+(thisData.ikEnabled as string)+"\n")
		str13 = ("Translation expressions: "+(thisData.expressionsPresent_T as string))
		str14 = ("Rotation expressions:    "+(thisData.expressionsPresent_R as string))
		str15 = ("Scale expressions:       "+(thisData.expressionsPresent_S as string)+"\n")
		str16 = ("Translation springs: "+(thisData.springsPresent_T as string))
		str17 = ("Rotation springs:    "+(thisData.springsPresent_R as string)+"\n")
		str18 = ("LookAts: "+(thisData.lookAtsPresent as string)+"\n")
		
			
		op = (str0+str1+"\n"+str2+"\n"+str3+"\n"+str4+"\n"+str5+"\n"+str6+"\n"+str7+"\n"+str8+"\n"+str9+"\n"+str10+"\n"+str11+"\n"+str12+"\n"+str13+"\n"+str14+"\n"+str15+"\n"+str16+"\n"+str17+"\n"+str18+"\n")
		outputText = (outputText+op	)
	)
	
	outputText = replace_LF_with_CRLF outputText
	return outputText
)	

fn RSTA_boneDebugGen boneArray = 
(
	/**
	PARSES OBJECTS IN boneArray TO CREATE DATA TO BE
	PASSED TO RSTA_outputBoneDataToUI FOR OUTPUT TO THE
	BONEDEBUG FLOATER
	**/	
	outputData = #()
		
	struct boneDebugData (boneName,boneNameHash,boneTag,boneTagHash,TransformLocks_T,TransformLocks_R,TransformLocks_S,TransEnableTag,RotEnableTag,ScaleEnableTag,animEnabled,ikEnabled,expressionsPresent_T,expressionsPresent_R,expressionsPresent_S,springsPresent_T,springsPresent_R,lookAtsPresent)
		
	for obj in boneArray do 
	(
		local thisData = boneDebugData()

		thisData.boneName = obj.name
		thisData.boneNameHash = athash16U thisData.boneName
		thisData.boneTag = getUserProp obj "tag"
		
		
		if thisData.boneTag == undefined then
		(
			thisData.boneTag = "undefined"
			thisData.boneTagHash = "undefined"
		)
		else
		(
			thisData.boneTagHash = atHash16U thisData.boneTag
		)
		
		tLocks = getTransformLockFlags obj
		thisData.TransformLocks_T = false
		thisData.TransformLocks_R = false
		thisData.TransformLocks_S = false
		for i in tLocks do 
		(
			for t = 1 to 3 do
			(
				if i == t do
				(
					thisData.TransformLocks_T = true
				)
			)				
			for t = 4 to 6 do
			(
				if i == t do
				(
					thisData.TransformLocks_R = true
				)
			)							
			for t = 7 to 9 do
			(
				if i == t do
				(
					thisData.TransformLocks_S = true
				)
			)									
		)

		thisData.TransEnableTag = getUserProp obj "exportTrans"
		thisData.RotEnableTag = getUserProp obj "exportRot"
		thisData.ScaleEnableTag = getUserProp obj "exportScale"
		thisData.animEnabled = getUserProp obj "animEnable"
		thisData.ikEnabled = getUserProp obj "ikEnable"		
		
		returnData = RSTA_expressionCostQuery obj
	
		thisData.expressionsPresent_T = returnData[1] --posExpressionControllers.count
		thisData.expressionsPresent_R = returnData[2] --rotExpressionControllers.count
		thisData.expressionsPresent_S = returnData[3] --scaleExpressionControllers.count
		
		thisData.springsPresent_T = returnData[4] --posSpringControllers.count
		thisData.springsPresent_R = returnData[5] --rotSpringControllers.count
		
		thisData.lookAtsPresent = returnData[6] --rotLookAtControllers.count
		
		append outputData thisData
	)
	
	return outputData
)

fn RSTA_genTextData = 
(
	/**
	USED BY BONEDEBUG FLOATER 
	**/
	local currSel = selection as array
	thisText = ""
	if currSel.count > 0 then
	(
		local parsedData = RSTA_boneDebugGen currSel
	
		thisText = RSTA_outputBoneDataToUI parsedData
	)
	
	
	return thisText
)	

fn RSTA_formatTextBox tb =
(
	/**
	SOME PREP FUNCTION FOR THE TEXTBOX
	IN BONEDEBUG FLOATER
	**/

	tb.multiline = true
	tb.wordwrap = false
	tb.acceptsreturn = true
	tb.scrollbars = (dotnetclass "System.Windows.Forms.ScrollBars").vertical	
	thisText = RSTA_genTextData()
	
	tb.text = thisText		
)

fn RSTA_removeDebugTextBoxCallBack = 
(
	callbacks.removeScripts id:#RSTA_BoneDebugText
)

fn RSTA_generateBoneDebugWindow pos widthHeight = 
(
	/**
	FUNCTION FOR GENERATING THE BONEDEBUG FLOATER
	**/
	if boneDebugTextBoxRollout != undefined then destroyDialog boneDebugTextBoxRollout

	rollout boneDebugTextBoxRollout "Bone Debug"
	(
		dotnetcontrol tb "System.Windows.Forms.TextBox" width:240 height:(widthHeight[2] - 10) align:#center
		
		on boneDebugTextBoxRollout open do
		(
			callbacks.addScript #selectionSetChanged "RSTA_formatTextBox boneDebugTextBoxRollout.tb" id:#RSTA_BoneDebugText
			RSTA_formatTextBox boneDebugTextBoxRollout.tb
		)
			
		on boneDebugTextBoxRollout close do 
		(
			RSTA_removeDebugTextBoxCallBack()
		)
	)
	
	createdialog boneDebugTextBoxRollout pos:pos width:widthHeight[1] height:widthHeight[2]
	return boneDebugTextBoxRollout
)

fn RSTA_incrementObjectName nodeName = 
(
	/**
	WILL LOOP THROUGH ALL OBJECTS AND FIND ALL MATCHING NODENAME
	THEN RETURN WHAT NUMBER NEEDS TO BE ADDED AS A SUFFIX.
	USED FOR ENSURING WE GET INCREMENTAL BONE NUMBERING WHEN ADDING NEW MARKERS
	**/
	foundExistingNodes = #()

	nodeNameCount = nodeName.count
	for obj in objects do
	(
		if toLower(substring obj.name 1 nodeNameCount) == toLower(nodeName) do 
		(
			appendIfUnique foundExistingNodes obj
		)
	)
	
	newSuffix = foundExistingNodes.count
	newNodeName = (nodeName+"_"+(newSuffix as string))
	return newNodeName
)

fn RSTA_collectRiggingObjects = 
(
	local objectList = getCurrentSelection()
	local riggingMesh = #()
	local bonelist =#()
	local geocount = 0
	
	local riggingList = #() -- this will be returned
	
	-- collect all the data
	for obj in objectList do
	(
		--Find the bones, all point helpers in this function
		if (isKindOf obj Point) do 
		(
			append bonelist obj
		)	
		
		-- Find the mesh
		if superclassof obj == GeometryClass then 
		(	
			-- Discard the mover mesh - if n
			if toLower(substring obj.name 1 6) != toLower("mover_") then 
			(
				geocount += 1
				
				-- Is it a LOD?
				local flod = findString obj.name "LOD"
				
				if (flod == undefined) or (queryBox "A selected mesh seems to be a LOD - add it?" beep:false) do 
				(
					append riggingMesh obj
				)
			)
		)
	)		

	append riggingList riggingMesh[1] -- populate array with first mesh found.
	append riggingList bonelist -- add the bones
	
	-- Check that the meshes are valid
	if (riggingMesh.count < 1) then 
	(
		messageBox "No meshes found in selection." title:"Invalid Selection"
		riggingList = undefined
	)
	
	if (riggingMesh.count > 1) then 
	(
		messageBox "More than 1 geometry in selection, please include only one." title:"Invalid Selection"
		riggingList = undefined
	)
	
	-- check that bone lists is valid too!
	local bonenames = #()
	local uniquebonenames = #()
	for thebone in bonelist do 
	(
		append bonenames thebone.name
	)
	
	for thebone in bonenames do 
	(
		appendIfUnique uniquebonenames thebone
	)
		
	if (bonenames.count != uniquebonenames.count) then
	(
		messageBox "Duplicate bone names found - please check the names of the bones (I've selected the bones for you.)"
		select bonelist
		riggingList = undefined
	)
-- 	format ("Returning: "+(riggingList as string)+"\n")
	return riggingList
)

fn RSTA_genSpecFile = 
(
	/**
	generates a spec file for the anim export based off tags on joints then adds to p4
	**/
	if maxfilename != "" then
	(
		--get all of the nodes which are skel nodes
		skelNodes = #()
		for o in objects do 
		(
			if toLower(substring o.name 1 4) == "skel" do 
			(
				oname = o.name
				onameLength = oname.count
				
				if toLower (substring oname (oNameLength - 2) -1 ) != toLower "NUB" do 
				(
					append skelNodes o
				)
			)
		)
		
		output_name = getSaveFileName caption:"Save Spec file" types:"RsAnimData (*.xml)|*.xml|All Files (*.*)|*.*|"

		if output_name != undefined then 
		(		
			existing = doesFileExist output_name
			
			if existing == true do  
			(
				gRsPerforce.sync output_name silent:true 
				gRsPerforce.edit output_name silent:true
				
				--this is a little hacky but we'll now delete the file if it exists
				deleteFile output_name
			)
			
			if output_name != undefined then 
			(		
				output_file = createfile output_name		
				
				--first off we create the header
				
				hc1 = ("<rage__AnimExportCtrlSpec>"+"\r"+"\t"+"<TrackSpecs>"+"\r\t\t"+"<Item>"+"\r\t\t\t"+"<nameExpr>root</nameExpr>"+"\r\t\t\t"+"<bIncludeChildren value="+"\""+"false"+"\""+"/>")
				hc2 = ("\r\t\t\t"+"<Tracks>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>translate</inputName>"+"\r\t\t\t\t\t"+"<outputName>trans</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>"+"\r\t\t\t\t\t"+"<compressionTol value="+"\""+"0.0"+"\""+" />")
				hc3 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>rotate</inputName>"+"\r\t\t\t\t\t"+"<outputName>rot</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>"+"\r\t\t\t\t\t"+"<compressionTol value="+"\""+"0.0"+"\""+" />")
				hc4 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>cameraFOV</inputName>"+"\r\t\t\t\t\t"+"<outputName>fov</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>"+"\r\t\t\t\t\t"+"<compressionTol value="+"\""+"0.0"+"\""+" />")
				hc5 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>projectData0</inputName>"+"\r\t\t\t\t\t"+"<outputName>projectData0</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>")
				hc6 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>projectData1</inputName>"+"\r\t\t\t\t\t"+"<outputName>projectData1</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>")
				hc7 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>projectData2</inputName>"+"\r\t\t\t\t\t"+"<outputName>projectData2</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>")
				hc8 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>projectData3</inputName>"+"\r\t\t\t\t\t"+"<outputName>projectData3</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>")
				hc9 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>projectData4</inputName>"+"\r\t\t\t\t\t"+"<outputName>projectData4</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>")
				hc10 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>projectData5</inputName>"+"\r\t\t\t\t\t"+"<outputName>projectData5</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>")
				hc11 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>projectData6</inputName>"+"\r\t\t\t\t\t"+"<outputName>projectData6</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>")
				hc12 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t\t"+"<Item>"+"\r\t\t\t\t\t"+"<inputName>projectData7</inputName>"+"\r\t\t\t\t\t"+"<outputName>projectData7</outputName>"+"\r\t\t\t\t\t"+"<components>X,Y,Z</components>")
				hc13 = ("\r\t\t\t\t"+"</Item>"+"\r\t\t\t"+"</Tracks>"+"\r\t\t"+"</Item>")
				
				
				hc = (hc1+hc2+hc3+hc4+hc5+hc6+hc7+hc8+hc9+hc10+hc11+hc12+hc13)
				
				for sN = 1 to skelNodes.count do 
				(
					--we need to check the bone tag and if export trans == true then we add trans			
					udp = getUserPropBuffer skelNodes[sN]
					transTrue = findString udp "exportTrans = true"

					hc1 = "\r\t\t"+"<Item>"
					
					tagTag = getUserProp skelNodes[sN] "tag"
					
					hc2 = ("\r\t\t\t"+"<nameExpr>"+skelNodes[sN].name+"</nameExpr>") --do we need to query this via tag?
					hc3 = "\r\t\t\t"+"<Tracks>"
					
					hc = (hc+hc1+hc2+hc3)
					
					if transTrue != undefined do 
					(
						hc4 = "\r\t\t\t\t"+"<Item>"
						hc5 = "\r\t\t\t\t\t"+"<inputName>translate</inputName>"
						hc6 = "\r\t\t\t\t\t"+"<outputName>trans</outputName>"
						hc8 = "\r\t\t\t\t\t"+"<components>X,Y,Z</components>"
						hc9 = "\r\t\t\t\t\t"+"<compressionTol value="+"\""+"0.0"+"\""+" />"
						hc10 = "\r\t\t\t\t"+"</Item>"
						
						hc = (hc+hc4+hc5+hc6+hc8+hc9+hc10)
					)

					hc4 = "\r\t\t\t\t"+"<Item>"
					hc5 = "\r\t\t\t\t\t"+"<inputName>rotate</inputName>"
					hc6 = "\r\t\t\t\t\t"+"<outputName>rot</outputName>"
					hc8 = "\r\t\t\t\t\t"+"<components>X,Y,Z</components>"
					hc9 = "\r\t\t\t\t\t"+"<compressionTol value="+"\""+"0.0"+"\""+" />"
					hc10 = "\r\t\t\t\t"+"</Item>"

					
					hc = (hc+hc4+hc5+hc6+hc8+hc9+hc10)
					
					scaleTrue = findString udp "exportScale = true"
					
					if scaleTrue != undefined do 
					(	
						hc4 = "\r\t\t\t\t"+"<Item>"
						hc5 = "\r\t\t\t\t\t"+"<inputName>scale</inputName>"
						hc6 = "\r\t\t\t\t\t"+"<outputName>scale</outputName>"
						hc8 = "\r\t\t\t\t\t"+"<components>X,Y,Z</components>"
						hc9 = "\r\t\t\t\t\t"+"<compressionTol value="+"\""+"0.0"+"\""+" />"
						hc10 = "\r\t\t\t\t"+"</Item>"
							
						hc = (hc+hc4+hc5+hc6+hc8+hc9+hc10)
					)
					
				)
				
				hc11 = "\r\t\t\t"+"</Tracks>"
				hc12 = "\r\t\t"+"</Item>"				
				hc1 = ("\r\t"+"</TrackSpecs>"+"\r"+"</rage__AnimExportCtrlSpec>")
				hc = (hc+hc11+hc12+hc1)
					
				format hc to:output_file
			
				
				print ("Created "+output_name)
			)
			close output_file
			
			if existing == false do --ok we need to add to p4
			(
				gRsPerforce.add #(output_name) silent:true
				print ("Added "+output_name+" to p4.")
			)
		)
		else
		(
			format ("No output file selected. Skipping Spec file save.\n")
		)
	)
	else
	(
		messagebox ("This scene has not been saved so we cannot generate spec file.")
	)
)

fn RSTA_buildPointBoneObj markerName markerPos markerSize markerCenterMarker markerAxisTripod markerCross markerBox markerConstantScreenSize markerDrawonTop = 
(
--   .size : worldUnits
--   .centermarker (Center_Marker) : boolean
--   .axistripod (Axis_Tripod) : boolean
--   .cross : boolean
--   .box : boolean
--   .constantscreensize (Constant_Screen_Size) : boolean
--   .drawontop (Draw_On_Top) : boolean	

	marker = Point pos:markerPos name:markerName isSelected:off boxSize:[0.0075,0.0075,0.0075] wirecolor:(color 0 255 0) 	

	marker.Size = markerSize 
	marker.CenterMarker = markerCenterMarker 
	marker.AxisTripod = markerAxisTripod 
	marker.Cross = markerCross 
	marker.Box = markerBox 
	marker.ConstantScreenSize = markerConstantScreenSize 
	marker.DrawonTop = markerDrawonTop 
	
	return marker
)

fn RSTA_buildDummyNubObj markerName markerPos =
(
	/**
	BUILDS A DUMMY OBJECT
	**/
	
	marker = Dummy pos:markerPos name:markerName isSelected:off boxSize:[0.0075,0.0075,0.0075] wirecolor:(color 0 255 0) 	
	
	if markerName == "Dummy01" do 
	(
		RSTA_addDummyData()
	)
	
	return marker
)

fn RSTA_buildMarkerObj markerName markerPos =
(
	/**
	BUILDS A POINT HELPER OBJECT
	**/
	
	marker = Point pos:markerPos name:markerName isSelected:off size:0.1 centermarker:off axistripod:off cross:on Box:off constantscreensize:off drawontop:off wirecolor:(color 0 255 0) 	
	
	local isMuscle = (findString marker.name "Muscle")
	if isMuscle != undefined do 
	(
		marker.wirecolor = color 177 88 27
	)
	
	--format ("Built "+marker.Name+"\n")
	
	return marker
)

fn RSTA_buildPropMover = 
(
	initSel = selection as array
	
	fn setTextParams obj = 
	(
		obj.size = 0.025
		obj.steps = 0 
		obj.render_renderable = false
		obj.render_mapcoords = false
		obj.render_viewport_thickness = 1.0
		obj.render_viewport_sides = 3
		obj.render_viewport_angle = 0.0
		obj.render_displayRenderMesh = false
		obj.render_useViewportSettings = true
		obj.render_displayRenderSettings = true
		obj.thickness = 1.0
		obj.sides = 3
		obj.angle = 0.0
		obj.optimize = true
		obj.adaptive = false
		obj.render_viewport_length = 6.0
		obj.render_viewport_width = 2.0
		obj.render_viewport_angle2 = 0.0
		obj.render_rectangular = false
		obj.render_viewport_rectangular = false
		obj.render_aspect_locked = false
		obj.render_viewport_aspect_locked = false
		obj.render_auto_smooth = false
		obj.realWorldMapSize = false
		obj.kerning = 0.0
		obj.leading = 0.0
		obj.font = "Arial"
		obj.italic = false
		obj.underline = false
		obj.alignment = 1
		obj.render_thickness = 1.0
		obj.render_sides = 3
		obj.render_angle = 0.0
		obj.render_width = 2.0
		obj.render_length = 6.0
		obj.render_angle2 = 0.0
		obj.render_threshold = 40.0			
	)
	
	moverName = "_S_Mover"
	
	mover = Cylinder smooth:on heightsegs:1 capsegs:1 sides:6 height:0.115 radius:0.001 mapcoords:on name:moverName pos:[0,0,0] isSelected:on
		
	modPanel.addModToSelection (Edit_Poly ()) ui:on
	subobjectLevel = 4
	$.modifiers[#Edit_Poly].SetSelection #Face #{}
	$.modifiers[#Edit_Poly].Select #Face #{8}

	$.modifiers[#Edit_Poly].SetOperation #Bevel
	$.modifiers[#Edit_Poly].bevelOutline = 0.003
	$.modifiers[#Edit_Poly].Commit ()
		
	$.modifiers[#Edit_Poly].SetOperation #ExtrudeFace
	$.modifiers[#Edit_Poly].extrudeFaceHeight = 0.02
	$.modifiers[#Edit_Poly].Commit ()

	$.modifiers[#Edit_Poly].ButtonOp #CollapseFace
		
	subobjectLevel = 0
		
	maxOps.cloneNodes mover cloneType:#copy newNodes:&nnl
	select nnl
		$.name = "TEMP_X"
		rotate $ (angleaxis 90 [0,1,0])
	
	maxOps.cloneNodes mover cloneType:#copy newNodes:&nnl
	select nnl
		$.name = "TEMP_Y"	
		rotate $ (angleaxis -90 [1,0,0])
		
	select mover
	$.modifiers[#Edit_Poly].Attach $TEMP_X editPolyNode:$
	$.modifiers[#Edit_Poly].Attach $TEMP_Y editPolyNode:$
	
	xText = text size:0.025 kerning:0 leading:0 transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0.142793,0,-0.00866953]) isSelected:on text:"X" name:"xText"
		setTextParams xText
		modPanel.addModToSelection (Edit_Poly ()) ui:on
			
	yText = text size:0.025 kerning:0 leading:0 transform:(matrix3 [0,-1,0] [0,0,1] [-1,0,0] [-2.92659e-005,0.143397,-0.00848174]) isSelected:on text:"Y" name:"yText"
		setTextParams yText
		modPanel.addModToSelection (Edit_Poly ()) ui:on
			
	zText = text size:0.025 kerning:0 leading:0 transform:(matrix3 [-1,1.50996e-007,0] [0,0,1] [1.50996e-007,1,0] [-2.92659e-005,0,0.143018]) isSelected:on text:"Z" name:"zText"
		setTextParams zText
		modPanel.addModToSelection (Edit_Poly ()) ui:on

	select mover
	$.modifiers[#Edit_Poly].Attach xText editPolyNode:$		
	$.modifiers[#Edit_Poly].Attach yText editPolyNode:$
	$.modifiers[#Edit_Poly].Attach zText editPolyNode:$
	resetXform $ 
	maxOps.CollapseNodeTo $ 1 off	
			
	select initSel
		
	return mover
)


-- fn RSTA_recordBindPose boneArray = 
fn RSTA_recordBindPose rootObj= 	
(
	/**
	this function takes an array of bones
	then saves out a new maxscript which is saved
	with the prefix bpos. This script will set the transforms 
	on boneArray to match the transforms they had when this 
	script was run. This gives the functionality of a fig
	file like in character studio.
	**/
	
	local output_name = getSaveFileName caption:"BindPose file" types:"BPos Data (*.bPos)|*.bpos|All Files (*.*)|*.*|"
	
	if output_name != undefined then 
	(
		
-- 		if (doesFileExist output_name) == true do
-- 		(	
-- 			deleteFile output_name
-- 		)
		
		local existing = doesFileExist output_name
		
		if existing == true do  
		(
			gRsPerforce.sync output_name silent:true 
			gRsPerforce.edit output_name silent:true
			
			--this is a little hacky but we'll now delete the file if it exists
			deleteFile output_name
			
			existing = doesFileExist output_name
		)			
-- 		local output_file = createfile output_name		
-- 	
-- 		for b = 1 to boneArray.count do
-- 		(
-- 			local nom = boneArray[b].name
-- 			if toLower(substring nom 1 4) == "skel" do
-- 			(
-- 				local bTrans = in coordsys parent boneArray[b].transform
-- 				local arrStr = ("if $"+nom+" != undefined do ("+("in coordsys parent $"+nom+".transform = "+(in coordsys parent boneArray[b].transform as string))+")")
-- 				format ((arrStr as string)+"\r") to:output_file
-- 			)
-- 		)
-- 		
-- 		close output_file

-- 		rsta_bindpose.LoadPose rootObj filePath nameFilter:"*.*" zeroHeel:false
		rsta_bindpose.SavePose rootObj filepath:output_name quiet:false		
		
-- 		--now we need to add this file to p4
-- 		if existing == false do --ok we need to add to p4
-- 		(
-- 			gRsPerforce.add #(output_name) silent:true
-- 			print ("Added "+output_name+" to p4.")
-- 		)		
		
	)	
	
	
)

fn RSTA_buildVersionNumberAttribute obj = 
(
	--will add a version number attr to the Marker_Dummy01
	--WILL NEED TO ENSURE THIS GETS SAVED OUT TO THE MARKER FILE AND CAN GET READ BACK IN
	
	addModifier obj (EmptyModifier()) 					
	local modif = obj.modifiers[#MrSkelAttrs]	
	modif.name = "VersionNumber"
		
	local str1 = ("attributes VersionNo"+"\n")
	local str2 = ("("+"\n")
	local str3 = ("\t"+"Parameters main rollout:params"+"\n")
	local str4 = ("\t"+"("+"\n")
	local str5 = ("\t\t"+"'Ver' Type:#integer UI:'Ver' Default:0"+"\n")
	local str6 = ("\t"+")"+"\n")
	local str7 = ("\t"+"Rollout Params "+"\""+"VersionNo"+"\""+"\n")	
	local str8 = ("\t"+"("+"\n")
	local str9 = ("\t\t"+"spinner 'Ver' "+"\""+"Ver:"+"\""+" Width:100 Height:16 Align:#Center Offset:[0,0] Type:#integer Range:[0,1000,0]")
	local str10 = ("\t"+")"+"\n")
	local str11 = (")"+"\n")
		
	local attrDef = (str1+str2+str3+str4+str5+str6+str7+str8+str9+str10+str11)
	--format (attrDef +"\n")
		
	local newCaDefinition = execute attrDef
			
	custAttributes.add modif newCaDefinition	
	
	obj.modifiers[#VersionNumber].VersionNo.Ver.controller = bezier_float ()
)

fn RSTA_buildMarkerAttributes obj = 
(
	/**
	FUNCTION TO BUILD A CHECKBOX CUSTOM ATTRIBUTE WHICH 
	CAN THEN BE USED TO TELL ITS PARENT BONE TO AIM AT IT
	**/
	
	--we NEVER want to add these to the marker_dummy, mover or skel root as we need to force their orientation.
	
	local nodesToIgnore = #(
		"Marker_Dummy01",
		"Marker_mover",
		"Marker_SKEL_ROOT"
		)
	
	local ignoreThisNode = false
		
	for ignore in nodesToIgnore do 
	(
		if (toLower obj.name) == (toLower ignore) do 
		(
			ignoreThisNode = true
		)
	)
	
	if obj.name == "Marker_Dummy01" do 
	(
		RSTA_buildVersionNumberAttribute obj 
	)
	
		addModifier obj (EmptyModifier()) 					
		local modif = obj.modifiers[#MrSkelAttrs]
			
		local str1 = ("attributes Custom_Attributes"+"\n")
		local str2 = ("("+"\n")
			
		local strA1 = ("\t"+"Parameters main rollout:params"+"\n")
		local strA2 = ("\t"+"("+"\n")
		local strA3 = ("\t"+"\t"+"'AlignWithMarker'"+" Type:#BOOLEAN UI:'AlignWithMarker' Default:False"+"\n")
		local strA4 = ("\t"+"\t"+"'LookAtMe'"+" Type:#BOOLEAN UI:'LookAtMe' Default:False"+"\n")
		local strA5 = ("\t"+"\t"+"'AlignToOpposite'"+" Type:#BOOLEAN UI:'AlignToOpposite' Default:False"+"\n")
		local strA6 = ("\t"+"\t"+"'FlipMe'"+" Type:#BOOLEAN UI:'FlipMe' Default:False"+"\n")
		local strA7 = ("\t"+"\t"+"'ForceYForward'"+" Type:#BOOLEAN UI:'ForceYForward' Default:False"+"\n")
		local strA8 = ("\t"+"\t"+"'DontStraighten'"+" Type:#BOOLEAN UI:'DontStraighten' Default:False"+"\n")
		local strA9 = ("\t"+"\t"+"'CreateAsPoint'"+" Type:#BOOLEAN UI:'CreateAsPoint' Default:False"+"\n")
		local strA9b = ("\t"+"\t"+"'CreateAsDummy'"+" Type:#BOOLEAN UI:'CreateAsDummy' Default:False"+"\n")
		local strA10 = ("\t"+"\t"+"'EnableTrans'"+" Type:#BOOLEAN UI:'EnableTrans' Default:False"+"\n")
		local strA11 = ("\t"+"\t"+"'EnableRot'"+" Type:#BOOLEAN UI:'EnableRot' Default:False"+"\n")
		local strA12 = ("\t"+"\t"+"'EnableScale'"+" Type:#BOOLEAN UI:'EnableScale' Default:False"+"\n")
		
		local strMid = ("\t"+")"+"\n")			
			
		local strB1 = ("\n"+"\t"+"Rollout Params "+"\""+"Custom Attributes"+"\""+"\n")
		local strB2 = ("\t"+"("+"\n")
		local strB3 = ("\t"+"\t"+"checkbox 'AlignWithMarker' "+"\""+"AlignWithMarker"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		local strB4 = ("\t"+"\t"+"checkbox 'LookAtMe' "+"\""+"LookAtMe"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		local strB5 = ("\t"+"\t"+"checkbox 'AlignToOpposite' "+"\""+"AlignToOpposite"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		local strB6 = ("\t"+"\t"+"checkbox 'FlipMe' "+"\""+"FlipMe"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		local strB7 = ("\t"+"\t"+"checkbox 'ForceYForward' "+"\""+"ForceYForward"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		local strB8 = ("\t"+"\t"+"checkbox 'DontStraighten' "+"\""+"DontStraighten"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		local strB9 = ("\t"+"\t"+"checkbox 'CreateAsPoint' "+"\""+"CreateAsPoint"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		local strB9b = ("\t"+"\t"+"checkbox 'CreateAsDummy' "+"\""+"CreateAsDummy"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		local strB10 = ("\t"+"\t"+"checkbox 'EnableTrans' "+"\""+"EnableTrans"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		local strB11 = ("\t"+"\t"+"checkbox 'EnableRot' "+"\""+"EnableRot"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		local strB12 = ("\t"+"\t"+"checkbox 'EnableScale' "+"\""+"EnableScale"+"\""+" Width:110 Height:15 Align:#Center Offset:[0,0] Type:#BOOLEAN"+"\n")
		
		local str3 = ("\n"+"\t"+")"+"\n"+")")


		local attrDefInit = (str1+str2)
			--format (attrDefInit +"\n")
		local attrDefA = (strA1+strA2+strA3+strA4+strA5+strA6+strA7+strA8+strA9+strA9b+strA10+strA11+strA12)
			--format (attrDefA +"\n")
		local attrDefMid = strMid
			--format (attrDefMid +"\n")
		local attrDefB = (strB1+strB2+strB3+strB4+strB5+strB6+strB7+strB8+strB9+strb9b+strB10+strB11+strB12)
			--format (attrDefB +"\n")
		local attrDefEnd = str3
			--format (attrDefEnd +"\n")
		local attrDef = (attrDefInit+attrDefA+strMid+attrDefB+attrDefEnd)
			--format (attrDef +"\n")
		

		local newCaDefinition = execute attrDef
			
		custAttributes.add modif newCaDefinition	
		
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = true	
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.AlignToOpposite = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = false
		
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = true
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = false

		if ignoreThisNode == true do
		(
			obj.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = false
			obj.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = false
			obj.modifiers[#MrSkelAttrs].Custom_Attributes.AlignToOpposite = false
			obj.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
			obj.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
			obj.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = false
			obj.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = false			
		)
)

fn RSTA_buildIK_PH_Nodes obj = 
(
	--how do we decide what offset from the main bone these have?
	format ("RSTA_buildIK_PH_Nodes called but has no functionality!\n")
)

fn RSTA_buildBoneFromMarker bname btag sourcePos destPos bcolour boneWidth = 
(
	/**
	function to build a new bone
	we dont bother setting its position
	or length etc, as this is later done
	via rsta_alignNodeToTarget
	**/
	
	/**
	bname = name of bone
	btag = bone udp tag
	sourcePos = start position
	destPos = end position
	bcolour = colour of joint	
	**/
	local zaxis = [0,-1,0]
	
	local newBone = BoneSys.createBone sourcePos destPos zaxis

	newBone.width = boneWidth
	newBone.height = boneWidth
	newBone.wirecolor = bcolour
	newBone.name = bname

	return newbone
)


fn old_RSTA_saveMarkerFile markerFile markerArray = 
(
	/**
	fn to save out a .mkr file
	this is a text file which stores
	the transforms and hierarchy
	of all nodes in the markerArray
	**/
	
	if markerFile != undefined then 
	(
		markerFile = RsMakeSafeSlashes markerFile
		
		local existing = doesFileExist markerFile
		
		if existing == true do  
		(
			gRsPerforce.sync markerFile silent:true 
			gRsPerforce.edit markerFile silent:true
			
			--this is a little hacky but we'll now delete the file if it exists
			deleteFile markerFile
			
			existing = doesFileExist markerFile
		)	
		
		local output_file = createfile markerFile		
		
		--now find the marker version number
		local markerRoot = getNodeByName "Marker_Dummy01"
		local versionNo = 0.0
		if markerRoot != undefined do 
		(
			if markerRoot.modifiers[#VersionNumber] != undefined do 
			(
				versionNo = markerRoot.modifiers[#VersionNumber].Ver
			)
		)		

		for md = 1 to markerArray.count do
		(
			local markerData = markerArray[md]
			local markerName = markerData.name
			local markerTransform = (markerData.transform as string)
			local markerParent = "undefined"
			local AlignWithMarkerVal = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker as string)
			local markerLookAtMeValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe as string)
			local markerAlignToOppositeValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.AlignToOpposite as string)
			local FlipMeValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe as string)
			local ForceYForwardValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward as string)
			local DontStraightenValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten as string)
			local CreateAsPointValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint as string)
			local CreateAsDummyValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy as string)
			local EnableTransValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans as string)
			local EnableRotValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot as string)
			local EnableScaleValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale as string)		
			
			local MuscleStretch = ""
			
			if markerData.modifiers[#muscleMarker_Settings] != undefined do
			(
				MuscleStretch = ("¬"+(markerData.modifiers[#muscleMarker_Settings].muscleMarkerAttrs.squashAndStretchVal as string))
			)
			
			local endStr = ""

			if markerData.parent != undefined do 
			(
				markerParent = markerData.parent.name
			)	

			markerString = ("\""+markerName+"\""+"¬"+markerTransform+"¬"+"\""+(markerParent)+"\""+"¬"+AlignWithMarkerVal+"¬"+markerLookAtMeValue+"¬"+markerAlignToOppositeValue+"¬"+FlipMeValue+endStr+"¬"+ForceYForwardValue+"¬"+DontStraightenValue+"¬"+CreateAsPointValue+"¬"+CreateAsDummyValue+"¬"+EnableTransValue+"¬"+EnableRotValue+"¬"+EnableScaleValue+"¬"+(versionNo as string)+MuscleStretch+"\n")
			format ((markerString as string)) to:output_file
		)
		
		
		--format ("versionNo:"+(versionNo as string)+"\n") to:output_file
		
		close output_file
		
		format ("Saved "+(markerFile as string)+"\n")
	)--end if	
	
	
	
	--now we need to add this file to p4
	if existing == false do --ok we need to add to p4
	(
		gRsPerforce.add #(markerFile) silent:true
		print ("Added "+markerFile+" to p4.")
	)
)

fn RSTA_saveMarkerFile markerRoot markerFile markerArray = 
(
	if markerArray.count > 0 then
	(
		local versionNo = undefined
		if markerRoot != undefined do 
		(
			if markerRoot.modifiers[#VersionNumber] != undefined do 
			(
				versionNo = markerRoot.modifiers[#VersionNumber].Ver
			)
		)		
			
		--we dont need to keep an existing version so we'll just blanke delete it.
		fileExists = doesFileExist markerFile
		if fileExists == true do
		(
			deleteFile markerFile
		)
		
		/*build a format class so we indent out output. makes it readable */
		local xmlFormatter = dotnetobject "System.Xml.XmlWriterSettings"
		xmlFormatter.IndentChars = "\t"
		xmlFormatter.Indent = true
	 
		/*Instantiate our xml writer class */
		local XMLWriter = dotnetclass "System.Xml.XmlWriter"
		format ("Trying to create "+markerFile+"\n")
		XMLWriter = XMLWriter.Create markerFile xmlFormatter
	 
		/*write the start of our document*/
		XmlWriter.WriteStartDocument()

			XmlWriter.WriteStartElement("markerData") --start scene objects
			(
				for md = 1 to markerArray.count do
				(
					XmlWriter.WriteStartElement("markerNode") --start skelton objects
					(
						local markerData = markerArray[md]
						
						XMLWriter.WriteStartElement("markerName")
							local markerName = markerData.name
							XmlWriter.WriteAttributeString ("value") markerName
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("markerTransform")
							local markerTransform = (markerData.transform as string)
							XmlWriter.WriteAttributeString ("value") markerTransform
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("markerParent")				
							local markerParent = "undefined"
							if markerData.parent != undefined do 
							(
								markerParent = markerData.parent.name
							)					
							XmlWriter.WriteAttributeString ("value") markerParent
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("AlignWithMarkerVal")				
							local AlignWithMarkerVal = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker as string)
							XmlWriter.WriteAttributeString ("value") AlignWithMarkerVal
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("LookAtMeValue")				
							local markerLookAtMeValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe as string)
							XmlWriter.WriteAttributeString ("value") markerLookAtMeValue
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("AlignToOppositeValue")				
							local markerAlignToOppositeValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.AlignToOpposite as string)
							XmlWriter.WriteAttributeString ("value") markerAlignToOppositeValue
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("FlipMeValue")				
							local FlipMeValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe as string)
							XmlWriter.WriteAttributeString ("value") FlipMeValue 
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("ForceYForwardValue")				
							local ForceYForwardValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward as string)
							XmlWriter.WriteAttributeString ("value") ForceYForwardValue 
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("DontStraightenValue")				
							local DontStraightenValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten as string)
							XmlWriter.WriteAttributeString ("value") DontStraightenValue 
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("CreateAsPointValue")				
							local CreateAsPointValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint as string)
							XmlWriter.WriteAttributeString ("value") CreateAsPointValue 
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("CreateAsDummyValue")				
							local CreateAsDummyValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy as string)
							XmlWriter.WriteAttributeString ("value") CreateAsDummyValue 
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("EnableTransValue")				
							local EnableTransValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans as string)
							XmlWriter.WriteAttributeString ("value") EnableTransValue 
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("EnableRotValue")				
							local EnableRotValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot as string)
							XmlWriter.WriteAttributeString ("value") EnableRotValue 
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("EnableScaleValue")				
							local EnableScaleValue = (markerData.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale as string)		
							XmlWriter.WriteAttributeString ("value") EnableScaleValue 
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("VersionNo")				
							XmlWriter.WriteAttributeString ("value") (versionNo as string)
						XmlWriter.WriteEndElement() 
						XMLWriter.WriteStartElement("MuscleStretch")				
							local MuscleStretch = "undefined"
							if markerData.modifiers[#muscleMarker_Settings] != undefined do
							(
								MuscleStretch = (markerData.modifiers[#muscleMarker_Settings].muscleMarkerAttrs.squashAndStretchVal as string)
							)
							XmlWriter.WriteAttributeString ("value") MuscleStretch 
						XmlWriter.WriteEndElement()		
						XMLWriter.WriteStartElement("Colour")				
							local markerNodeColour = markerData.wirecolor							
							--format ("Wirecolor for "+markerData.name+" should be "+(markerNodeColour as string)+"\n")
							XmlWriter.WriteAttributeString ("value") ("["+(markerNodeColour.red as string)+","+(markerNodeColour.green as string)+","+(markerNodeColour.blue as string)+"]")
						XmlWriter.WriteEndElement()		
					)				
					XmlWriter.WriteEndElement() 

				)
			)	
			XmlWriter.WriteEndElement() --end scene
		XmlWriter.WriteEndDocument()
		XmlWriter.Close()
		format ("Saved "+markerFile+"\n")	
	)
	else
	(
		format "MarkerArray empty. Cannot continue xml save\n"
	)
-- 	return boneList
)

fn rsta_parseXmlMarkerFile markerFile = 
(
	local masterMarkerArray = #()
	if markerFile != undefined then
	(		
		local xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load markerFile
		local xmlRoot = xmlDoc.document.DocumentElement	

		--format ("Loading markers from "+(markerFile)+"\n")
		
		-- Parse the XML
		local rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
		
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			local rootElement = rootNodeElement.itemof(i)
			
			if rootElement.name == "markerNode" do
			(	
				local tempData = #()

				local childNodeElement = rootElement.childNodes
				
				local colourArray = #(1,2,3)
				
				for obj = 0 to (childNodeElement.count - 1) do 
				(
					local childElement = childNodeElement.itemof(obj)
					
					local propName = childElement.name
					
					local boneNameValue = childElement.getAttribute "value"
					append tempData boneNameValue 					
				)
				
				append masterMarkerArray tempData
			)
		)					
	)
	return masterMarkerArray 
)


fn RSTA_buildMarkerFromMarkerFile markerFile addToExisting= 
(
	/**
	fn to build all markers contained inside
	markerFile
	**/
	
	format ("Loading markers from "+(markerFile)+"\n")
	
	local masterMarkerArray = #()
	local xmlString = ("<?xml version="+"\""+"1.0"+"\""+" encoding="+"\""+"utf-8"+"\""+"?>")
	f = openfile markerFile
	local isXml = skipToString f xmlString
	close f	
	local i = 0
	if isXml == undefined then
	(	
		format ("Parsing "+markerFile+" as NOT xml.\n")
		f = openfile markerFile
		while not eof f do
		(	
-- 			i = i + 1
			local thisLine = readLine f
			
			local tempData = #()
			
			local thisLineFilt = filterString thisLine "¬"
					
			local objName = (substring thisLineFilt[1] 2 (thisLineFilt[1].count - 2)) --strip off the " 
				append tempData objName --1
			local trans = thisLineFilt[2]
				append tempData trans --2
			local objPar = (substring thisLineFilt[3] 2 (thisLineFilt[3].count - 2)) --strip off the " 
				append tempData objPar --3
			local AlignWithMarkerVal = thisLineFilt[4]
				append tempData AlignWithMarkerVal  --4
			local lookatMeVal = thisLineFilt[5]
				append tempData lookatMeVal --5
			local alignOpp = thisLineFilt[6]
				append tempData alignOpp --6 
			local flipMeVal = thisLineFilt[7]
				append tempData flipMeVal --7
			local forceYForwardVal = thisLineFilt[8]
				append tempData forceYForwardVal --8
			local DontStraightenValue = thisLineFilt[9]
				append tempData DontStraightenValue  --9
			local CreateAsPointValue = thisLineFilt[10]
				append tempData CreateAsPointValue 	--10		
			local CreateAsDummyValue = thisLineFilt[11]
				append tempData CreateAsDummyValue 	--11						
			local EnableTransValue = thisLineFilt[12]
				append tempData EnableTransValue --12
			local EnableRotValue = thisLineFilt[13]
				append tempData EnableRotValue --13
			local EnableScaleValue = thisLineFilt[14]
				append tempData EnableScaleValue --14
			local versionNo = thisLineFilt[15]
				append tempData versionNo --15
			
			if thisLineFilt.count > 15 do
			(
				local squashAndStretchVal = thisLineFilt[16]
					append tempData squashAndStretchVal --16
			)
-- 			format ("i: "+(i as string)+"\n")
			append masterMarkerArray tempData
		)
		close f	
	)
	else
	(
		format ("Parsing "+markerFile+" as xml.\n")
		masterMarkerArray = rsta_parseXmlMarkerFile markerFile 
	)
-- 	close f	
	
	format ("masterMarkerArray.count: "+(masterMarkerArray.count as string)+"\n")
	
	--now we can loop through each item there.
	--index 1 is obj name
	--index 2 is transform
	--index 3 is parent node
	
	createDialog progBar width:300 height:30
	
	for mData = 1 to masterMarkerArray.count do 
	(
		local markerName = masterMarkerArray[mData][1]
		
		local existingMarkerNode = getNodeByName markerName
		
		if addToExisting == false then
		(
			if existingMarkerNode  != undefined do 
			(
				delete existingMarkerNode 
			)
		)
		
		local marker = getNodeByName markerName
		
		if marker == undefined then 
		(
			local markerTransform = execute masterMarkerArray[mData][2]
			marker = RSTA_buildMarkerObj markerName [0,0,0]
			marker.transform = markerTransform
			
			--now we'll add the look at me attr
			RSTA_buildMarkerAttributes marker
			
			if marker.name == "Marker_Dummy01" do 
			(
				local versionNumber = masterMarkerArray[mData][15]
				format ("versionNumber: "+((masterMarkerArray[mData][15]) as string)+"\n")
				if (versionNumber as string) == "undefined" do
				(
					versionNumber = 0.0
					format ("versionNumber overridden to 0.0\n")
				)
				
				marker.modifiers[#VersionNumber].Ver = (versionNumber as float)
			)
			
			local AlignWithMarkerVal = masterMarkerArray[mData][4]
			marker.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = (AlignWithMarkerVal as booleanClass)
			
			local lookAtVal = masterMarkerArray[mData][5]
			marker.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = (lookAtVal as booleanClass)
			
			if masterMarkerArray[mData][6] != undefined do 
			(
				local alignToOppositeVal = masterMarkerArray[mData][6]
				marker.modifiers[#MrSkelAttrs].Custom_Attributes.alignToOpposite = (alignToOppositeVal as booleanClass)
			)
			
			if masterMarkerArray[mData][7] != undefined do 
			(
				local flipMeVal = masterMarkerArray[mData][7]
				marker.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = (flipMeVal as booleanClass)
			)

			if masterMarkerArray[mData][8] != undefined do 
			(
				local forceYForwardVal = masterMarkerArray[mData][8]
				marker.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = (forceYForwardVal as booleanClass)
			)	

			if masterMarkerArray[mData][9] != undefined do 
			(
				local DontStraightenValue = masterMarkerArray[mData][9]
				marker.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = (DontStraightenValue as booleanClass)
			)			

			if masterMarkerArray[mData][10] != undefined do 
			(
				local CreateAsPointValue = masterMarkerArray[mData][10]
				marker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = (CreateAsPointValue as booleanClass)
			)					

			if masterMarkerArray[mData][11] != undefined do 
			(
				local CreateAsDummyValue = masterMarkerArray[mData][11]
				marker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = (CreateAsDummyValue as booleanClass)
			)	
			
			if masterMarkerArray[mData][12] != undefined do 
			(
				local EnableTransValue = masterMarkerArray[mData][12]
				marker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = (EnableTransValue as booleanClass)
			)			
			
			if masterMarkerArray[mData][13] != undefined do 
			(
				local EnableRotValue = masterMarkerArray[mData][13]
				marker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = (EnableRotValue as booleanClass)
			)					
			
			if masterMarkerArray[mData][14] != undefined do 
			(
				local EnableScaleValue = masterMarkerArray[mData][14]
				marker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = (EnableScaleValue as booleanClass)
			)					
			
			if masterMarkerArray[mData][16] != undefined do 
			(		
				local squashAndStretchVal = (masterMarkerArray[mData][16] as float)
				
				if squashandStretchVal != undefined do 
				(
					format ("Setting squash and stretch value for muscle on "+marker.name+"\n")
					rsta_addMuscleMarkerSettingsAttributes marker 1.0
										
					marker.modifiers[#muscleMarker_Settings].muscleMarkerAttrs.squashAndStretchVal  = squashAndStretchVal
				)
	-- 			marker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = (EnableScaleValue as booleanClass)
			)	
			
			if masterMarkerArray[mData][17] != undefined do 
			(
				local wireCol = execute masterMarkerArray[mData][17]
				wireCol = wireCol as color
				marker.wirecolor = wireCol
			)	
		)
		else
		(
			format ("Skipping construction of "+markerName+" as it already exists.\n")
		)
		--format ("mData: "+(mData as string)+"\n")
		progBar.prog.value = (100.*mData/masterMarkerArray.count)
	)
	
	destroyDialog progBar
	
	--now we've made all the markers we can now link them
	for mData = 1 to masterMarkerArray.count do 
	(
		local markerName = masterMarkerArray[mData][1]
		local markerParent = masterMarkerArray[mData][3]
		
		local marker = getNodeByName markerName
		if markerParent != "undefined" do 
		(			
			local mP = getNodeByName markerParent
			if mp != undefined then
			(
				marker.parent = mp
			)
			else
			(
				format ("Error: couldn't find parent ("+(markerParent as string)+") for "+(markerName as string)+"\n")
			)
		)
	)	
)

fn RSTA_prepBoneStructObj objArray existingArray = 
(
	/**
	function to store all bone data for query later, initially hierarchical data. 
	Pass in an array of objects to work across. (objArray)
	Pass in existingArray which it will append Data to.
	Will return an array.
	**/
	
	local boneDataArray = existingArray
	
	for obj in objArray do 
	(	
		local nodesToIgnore = #(
			"MB_Muscle",
			"MC_Muscle",
			"Collision" 
			)
-- 		local isMuscle = findstring obj.name "MB_Muscle"
			
		local validTest = true
			
		for ignore in nodesToIgnore do 
		(
			ignoreMe = findstring obj.name ignore
			
			if ignoreMe != undefined do
			(
				validTest = false
			)
		)
		
-- 		if isMuscle == undefined do 
-- 		(
-- 			local isCollision = findstring obj.name "Collision" 
			
-- 			if isCollision == undefined do
			if validTest == true do
			(
				local boneOb = obj
				local bonePar = obj.parent
			
				--format ("building boneObject struct for "+boneOb.name+"\n")
				
				local boneChi = undefined
				
				local side = toLower(substring boneOb.name 5 3)
				if boneOb.children.count > 1 then
				(
					/**need to modify this so we get the children to point at. 
					Can do this the same way as we derive the tmpMarker 
					node for lookatme properties maybe?
					**/
					local lookAtMeNodes = #()
					
					--format "blahBLAHblahBLAHblahBLAHblahBLAHblahBLAHblahBLAHblahBLAH\n"
					
					for chi in boneOb.children do 
					(
						/**
						NEED TO TEST IF WE'RE ON BONES OR MARKERS AND 
						SUBSTITUTE MARKERS IF SO, SO WE CAN QUERY THE ATTRIBUTES
						**/
						
						if toLower(substring boneOb.name 1 4) == "skel" then
						(
							--ok we're working on bones
							local mkrChi = getNodeByName ("Marker_"+chi.name)
							if mkrChi != undefined do 
							(
								if mkrChi.modifiers[#MrSkelAttrs] != undefined then 
								(
									if mkrChi.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe == true do 
									(
										--format ("a)"+chi.name+" LookAtMe == true\n")
										append lookAtMeNodes chi
									)
								)
							)	
						)
						else
						(
							if chi.modifiers[#MrSkelAttrs] != undefined then 
							(
								if chi.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe == true do 
								(
									--format ("b)"+chi.name+" LookAtMe == true\n")
									append lookAtMeNodes chi
								)
							)
							else					
							(
								--format (chi.name+" has no custom attributes\n")
							)				
						)
					)			

					if lookatMeNodes.count != 0 then
					(
						--we cant use the position of the bones as they may be in un aligned positions thus far so we have to use the markers
						
						local lmPos = [0,0,0]
						if toLower(substring boneOb.name 1 4) == "skel" then
						(
							--ok we're on bones so need to do this as markers
							
							local markerBoneOb = getNodeByName ("Marker_"+boneOb.name)
							
							for lam in lookatmeNodes do 
							(
								local markerLam = getNodeByName ("Marker_"+lam.name)
								lmPos = lmPos + markerLam.position
							)
							
							lmPos = lmPos / lookAtMeNodes.count
						)
						else
						(
							--ok we're working on markers
							for lam in lookatmeNodes do 
							(
								lmPos = lmPos + lam.position
							)
							
							lmPos = lmPos / lookAtMeNodes.count
						)

						if toLower(substring boneOb.name 1 4) == "skel" do				
						(
							boneChi = getNodeByName ("lookatMeNodeFor_"+boneOb.name) 
							if boneChi == undefined do 
							(
								--gonna try and only make the lookatme node if we're bones

								--format ("lookatMeNodes.count for "+(boneOb.name)+": "+(lookatMeNodes.count as string)+"\n")
								--format ("boneChi undefined for "+boneOb.name+"\n")
								boneChi = point pos:lmPos name:("lookatMeNodeFor_"+boneOb.name) size:0.1
								append nodesToDelete boneChi
								--format ("built "+boneChi.name+"\n")
							)
							
							boneChi.position = lmPos
							--format ("built "+boneChi.name+"\n")	
						)
					)
					else
					(
						--ok so if no lookatme are set we want this node to be zeroed in parent space
						obj = boneOb
						markerKids = #()
						childToUsePos = 0.15
						
						if toLower(substring boneOb.name 1 4) == "skel" do				
						(
							if toLower(substring obj.name 5 3) == "_l_" then
							(
								--format ((obj.name)+" is skel LEFT\n")
								markerKids = obj.children
								
								for kid in markerKids do
								(
									if (substring obj.name 5 3) == (substring kid.name 5 3) do
									(
										--ok we'll now get the markers and do distance based on them.
										mObj = getNodeByName ("Marker_"+obj.name)
										mKid = getNodeByName ("Marker_"+kid.name)
										
										if mObj != undefined then
										(
											if mKid != undefined then
											(
												childToUsePos = distance mObj mKid 
											)
											else
											(
												format ("Couldn't find mKid: "+("Marker_"+kid.name)+"\n")
											)
										)
										else
										(
											--format ("Couldn't find mObj: "+("Marker_"+obj.name)+"\n")
										)
									)
								)
							)
							else
							(
								if toLower(substring obj.name 5 3) == "_r_" then
								(
									--format ((obj.name)+" is skel RIGHT\n")
									markerKids = obj.children
									
									for kid in markerKids do
									(
										if (substring obj.name 5 3) == (substring kid.name 5 3) do
										(
											--ok we'll now get the markers and do distance based on them.
											mObj = getNodeByName ("Marker_"+obj.name)
											mKid = getNodeByName ("Marker_"+kid.name)

											if mObj != undefined then
											(
												if mKid != undefined then
												(
													childToUsePos = distance mObj mKid 
												)
												else
												(
													format ("Couldn't find mKid: "+("Marker_"+kid.name)+"\n")
												)
											)
											else
											(
												format ("Couldn't find mObj: "+("Marker_"+obj.name)+"\n")
											)
										)
									)										
								)
								else
								(
									--format ("\nCentreline test for "+obj.name+"\n")
									--ok its a centreline one
									markerKids = obj.children
									nodeToLookat = undefined
									objNameLength = obj.name.count
									
									for kid in markerKids do
									(
										--format (kid.name+" is child of "+obj.name+" <>"+"\n")
										if toLower(substring kid.name 5 3) != "_r_" then
										(
											--format ("not _R_\n")
											if toLower(substring obj.name 5 3) != "_l_" then
											(
												--format "not _l_\n"
												ind = RSTA_findNumberInString obj.name
												tmpKid = kid
												--format ("ind: "+(ind as string)+"\n")
												if ind != undefined then 
												(
													--format ("Found a number in name: "+obj.name[ind]+"\n")
													preName = substring obj.name 1 (ind - 1)
													--format ("preName: "+preName+" tmpKidName: "+(substring tmpKid.name 1 (ind - 1))+"\n")
													--format ("Testing if "+(substring tmpKid.name 1 (ind - 1))+" matches "+preName+"\n")
													if (substring tmpKid.name 1 (ind - 1)) == preName do
													(
														--format ((substring tmpKid.name 1 (ind - 1))+" matches "+preName+"\n")
														--ok we'll now get the markers and do distance based on them.
														mObj = getNodeByName ("Marker_"+obj.name)
														mKid = getNodeByName ("Marker_"+tmpkid.name)
														
														nodeToLookat  = mKid
														
														--format ("Distance: "+((distance mObj mKid) as string)+"\n")
														
														if mObj != undefined do
														(
															childToUsePos = in coordsys parent mKid.position.controller.x_position
															--format ("Parentpos: "+(childToUsePos  as string)+"\n")
															format ("Using "+kid.name+" as lookat for "+obj.name+" dist: "+(childToUsePos as string)+"\n")												
														)
													)
												)
												else
												(
													objNameLength = obj.name.count
													--format ("TESTING: if "+(substring tmpKid.name 1 (obj.name.count))+" == "+obj.name+"\n")
													if (substring tmpKid.name 1 (obj.name.count)) == obj.name then
													(
														format ((substring tmpKid.name 1 (obj.name.count))+" == "+obj.name+"\n")
														mObj = getNodeByName ("Marker_"+obj.name)
														mKid = getNodeByName ("Marker_"+tmpkid.name)
														
														nodeToLookat  = mKid
														
														--format ("Distance: "+((distance mObj mKid) as string)+"\n")
														
														if mObj != undefined do
														(
															childToUsePos = in coordsys parent mKid.position.controller.x_position
															--format ("Parentpos: "+(childToUsePos  as string)+"\n")
															format ("Using "+kid.name+" as lookat for "+obj.name+" dist: "+(childToUsePos as string)+"\n")												
														)
													)
												)
												--format("\n\n")
											)
										)
									)
								)									
							)

							--format ("Building lookatmeNode for "+boneOb.name+" at "+(childToUsePos as string)+"\n")
							boneChi = point pos:[0,0,0] name:("lookatMeNodeFor_"+boneOb.name) size:0.1
							boneChi.parent = boneOb
							append nodesToDelete boneChi		

							if bonePar != undefined then
							(
								in coordsys bonePar boneChi.position = [childToUsePos,0,0]
							)
							else
							(
								in coordsys world boneChi.position = [childToUsePos,0,0]
							)
								
						)
									
					)
				)
				else
				(
					boneChi = boneOb.children[1]
				)
				
				local thisData = boneLinkages boneObject:boneOb boneParent:bonePar boneChild:boneChi boneColour:boneOb.wirecolor
			
				appendIfUnique boneDataArray thisData
			)
-- 		)
	)
	return boneDataArray
)


fn RSTA_correctOneEightyFlip skeletonArray overRide = 
(
	/**
	USED FOR 180 FLIPPING JOINT ORIENTATIONS
	**/
	
	if overRide == false then
	(
		for obj in skeletonArray do
		(
	 	 	--format ("Testing "+obj.name+"\n")
			if ((in coordsys parent obj.rotation.X_Rotation) as string) == "-180.0" then
			(
				format (obj.name+" needed flipping"+"\n")
				
				local obKids = #()		
				for obKid in obj.children do 
				(
					append obKids obKid
					obKid.parent = undefined
				)
				
				in coordsys parent obj.rotation.X_rotation = 0.0
					
				for obKid in obKids do 
				(
					obKid.parent = obj
				)
			)
			else
			(
				if ((in coordsys parent obj.rotation.X_Rotation) as string)== "180.0" do
				(
					format (obj.name+" needed flipping"+"\n")
					local obKids = #()		
					for obKid in obj.children do 
					(
						append obKids obKid
						obKid.parent = undefined
					)
					
					in coordsys parent obj.rotation.X_rotation = 0.0
						
					for obKid in obKids do 
					(
						obKid.parent = obj
					)			
					
				)
			)
		)
	)
	else
	(
		for obj in skeletonArray do
		(
			if toLower(obj.name) != toLower("Dummy01") do --ie we're pelvis
			(
				if toLower(obj.name) != "mover" do --ie dummy
				(
					if toLower(obj.name) != toLower("SKEL_ROOT") do
					(
						if obj.parent != $SKEL_ROOT do
						(
							local flipMeVal = undefined
							local markerNode = getNodeByName ("Marker_"+obj.name)
							
							local parentFlipMeVal = undefined
							local markerParent = markerNode.parent
							
							if markerNode != undefined do 
							(
								if markerParent != undefined do 
								(
									parentFlipMeVal = markerParent.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe
								)
								flipMeVal = markerNode.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe
							)

							local obKids = #()		
							for obKid in obj.children do 
							(
								append obKids obKid
								obKid.parent = undefined
							)
														
							local nodeflipped = false
							
							local rotValx = ((obj.transform * inverse obj.parent.transform).rotation as eulerangles).x
							local rotValxFlip = ((obj.transform * inverse obj.parent.transform).rotation as eulerangles).x * -1

							if parentFlipMeVal == true then
							(
								if flipMeVal != true do 
								(
									local pPoint = getNodeByName "ppPoint"
									if pPoint == undefined do 
									(
										pPoint = point name:"ppPoint" 
									)

									pPoint.transform = obj.transform
									
-- 									if obj.name != "SKEL_R_UpperArm" do 
-- 									(
										format ("a) Re flipping "+obj.name+"\n")
										in coordsys pPoint obj.rotation.x_rotation = 180
-- 									)
									
									delete pPoint
								)
							)
							else
							(
								if flipMeVal == true do 
								(
									local pPoint = getNodeByName ("ppPoint"+obj.name)
									if pPoint == undefined do 
									(
										pPoint = point name:("ppPoint"+obj.name)
									)

									pPoint.transform = obj.transform
									
									format ("b) Re flipping "+obj.name+"\n")
									in coordsys pPoint obj.rotation.x_rotation = 180
									delete pPoint									
								)
							)
							
							for obKid in obKids do 
							(
								obKid.parent = obj
							)				
						)
					)
				)
			)
		)
	)
)



fn rsta_test_orientation parNode chiNode = 	
(	
	local upAndDown = false
	local nodeVec = parNode.position - chiNode.position
		
	--format ("nodeVec: "+(nodeVec  as string)+"\n")
		
	if abs(nodeVec[3]) > abs(nodeVec[2]) then
	(
		if abs(nodeVec[3]) > abs (nodeVec[1]) then
		(
			--format (parNode.name+" appears to be up and down\n")
			upAndDown = true
		)
		else
		(
			--format (parNode.name+" appears to be Across\n")
			upAndDown = false
		)
	)
	else
	(
		--format (parNode.name+" appears to be Across\n")
		upAndDown = false
	)
	
-- 	if parNode.name == "SKEL_R_Thigh" do 
-- 	(
-- 		--format ("Up and down between "+parNode.name+" and "+chiNode.name+" is "+(upAndDown as string)+"\n\n")
-- 		
-- 		--**************MASSIVE HACK!
-- 		
-- 		upAndDown = true
-- 	)

-- 	if parNode.name == "SKEL_L_Thigh" do 
-- 	(
-- 		--format ("Up and down between "+parNode.name+" and "+chiNode.name+" is "+(upAndDown as string)+"\n\n")
-- 		
-- 		--**************MASSIVE HACK!
-- 		
-- 		upAndDown = true
-- 	)	
	
-- 	if parNode.name == "SKEL_R_Calf" do 
-- 	(
-- 		format ("Up and down between "+parNode.name+" and "+chiNode.name+" is "+(upAndDown as string)+"\n\n")
-- 	)	

	
	return upAndDown
)

fn RSTA_planarizePairBones boneArray parallelAlignNodes = 
(
	/**
	THIS WILL PLANARIZE BONES SO WE DONT HAVE TWISTS
	**/
	--format ("Aligning "+boneArray[1].name+"\n")
	
	local down = getNodeByName ("down")
	if down == undefined do 
	(
		down = point name:("down")
	)

	local xVectNode = getNodeByName ("xVect")
	if xVectNode == undefined do 
	(
		xVectNode = point name:("xVect")
	)

	local yVectNode = getNodeByName ("yVect")
	if yVectNode == undefined do 
	(
		yVectNode = point name:("yVect")
	)
	local zVectNode = getNodeByName ("zVect")
	if zVectNode == undefined do 
	(
		zVectNode = point name:("zVect")
	)
	
	local parentNode = boneArray[1] 
-- 	local parentNodeTmp = parentNode
	
	local parentNodeParent  = undefined
	
	if parentNode.parent != undefined do 
	(
		parentNodeParent = parentNode.parent
		parentNode.parent = undefined
	)
	
	append nodesToDelete down
	append nodesToDelete xVectNode
	append nodesToDelete yVectNode
	append nodesToDelete zVectNode
	
	
	local childNode = boneArray[2]
	local parentNodeChildren = parentNode.children
	local parentNodeChildrenArray = #()
	for chi in parentNodechildren do 
	(
		chi.parent = undefined
		append parentNodeChildrenArray chi
	)
	
	--1) CREATE A NODE THAT IS OFFSET FROM ORIGIN AT PARENTS X POSITION AND ZERO IN OTHERS
	down.position = [0,0,0]
	
	--N.B. WE OFFSET THE Y POSITION BY 10 TO ENSURE THE PLANE WE GENERATE IS NICE AND LARGE 
	--AS SMALL NARROW PLANES CAN THROW OFF THE VECTOR GENERATION
	
	--NEED TO DO A TEST HERE TO SEE IF THE JOINT VECTOR IS POINTING UP AND DOWN OR FRONT TO BACK	
	
	upAndDown = rsta_test_orientation parentNode childNode
	
	if upAndDown == true then
	(
		down.position = [parentNode.position[1],(parentNode.position[2] - 10),0] --(x is along the length of the bone ie pivot to child position)
	)
	else
	(
		down.position = [parentNode.position[1],(parentNode.position[2]),-10] --(x is along the length of the bone ie pivot to child position)
	)

	--2) GET WORLD OFFSET CHILD POSITION BY SUBTRACTING THE POSITION OF THE DOWN NODE FROM THE PARENT POSITION
	local childPos 	= normalize (childNode.position - down.position)
	
	--3) GET THE PARENT POSITION RELATIVE TO WORLD BY ALSO SUBTRACTING DOWN FROM THE PARENT POSITION
	local parentPos 	= normalize (parentNode.position - down.position)

	--4) GET THE X VECTOR BY NORMALIZING THE DIFFERENCE OF  PARENTPOS FROM CHILDPOS
	local xVect 	= normalize ( (childNode.position - down.position) - (parentNode.position - down.position)) --vector along length of bone
		
	--5) GET THE Z VECTOR BY DOING A CROSS PRODUCT OF CHILDPOS AND PARENTPOS 
	--(IE THE NORMAL FROM THE PLANE OF THE PARENTPOS, CHILDPOS AND THE ORIGIN)
	local zVect 	= normalize ( cross childPos parentPos ) --vector out to sides	
	
	--WHAT WE NOW NEED TO DO IS SEE IF parentNode IS CONTAINED IN THE parallelAlignNodes ARRAY.
	--IF IT IS THEN WE NEED TO USE IT FOR THE yVect

	for pan in parallelAlignNodes do --this will adjust the zVect if we are to an alignToOpposite
	(
		if (substring pan.name 8 -1) == parentNode.name do
		(
			--format ((substring pan.name 8 -1) +" == "+parentNode.name+"\n")
			--ok this parentNode need aligning to its opposite bone
			--so we need to see if its opposite node exists...
			local side = toLower(substring parentNode.name 5 3)
			if side == "_r_" then
			(
				--ok we need to find the left bone
				local oppositeNodeName = ((substring parentNode.name 1 4)+"_L_"+(substring parentNode.name 8 -1))
				
				local oppositeNode = getNodeByName oppositeNodeName
				
				if oppositeNode != undefined then
				(
-- 					yVect = normalize (oppositeNode.position - parentNode.position)
					zVect = normalize (parentNode.position - oppositeNode.position )
					format ("Using "+oppositeNode.name+" for Y Vect for "+parentNode.name+"\n")
				)
				else
				(
					format ("WARNING! Could not find opposite node for "+parentNode.name+"\n")
				)
			)
			else
			(
				if side == "_l_" then
				(
					--ok find the right bone
					local oppositeNodeName = ((substring parentNode.name 1 4)+"_R_"+(substring parentNode.name 8 -1))
					
					local oppositeNode = getNodeByName oppositeNodeName
					
					if oppositeNode != undefined then
					(
-- 						yVect = normalize (oppositeNode.position - parentNode.position)
						zVect = normalize (parentNode.position - oppositeNode.position )
						format ("Using "+oppositeNode.name+" for Y Vect for "+parentNode.name+"\n")
					)
					else
					(
						format ("WARNING! Could not find opposite node for "+parentNode.name+"\n")
					)					
				)
				else
				(
					--do a warning cos we cant find the side!
					format ("WARNING! Naming of "+parentNode.name+" does not allow finding of an opposite node.\n Please uncheck the AlignToOpposite checkbox on its marker.")
				)
			)
		)
	)
	
	--6)GET THE YVECTOR BY DOING A CROSS PRODUCT OF ZVECT AND XVECT
	--IE THE NORMAL OF THE PLANE COMPRISED FROM ZVECT XVECT AND ORIGIN
	local yVect = normalize ( cross zVect xVect   ) --vector above/below bone
	
	local thisMarker = getNodeByName ("Marker_"+parentNode.name)

	if thisMarker != undefined do 
	(
		if thisMarker.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward == true do
		(
			--messagebox ("Forcing Y Forward on "+parentNode.name+"\n")
			format ("Forcing Y Forward on "+parentNode.name+"\n")
			
			local yNodeTmpPos = [parentNode.position[1],parentNode.position[2],(parentNode.position[3] - 10)] --force it forward
			
			local tmpY = normalize (yNodeTmpPos - down.position)
-- 			yVect = normalize (cross xVect tmpY)
			
			yVect = normalize (cross tmpY xVect )
			
			if thisMarker.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe == true do 
			(
				yVect = normalize (cross xVect tmpY)
			)
			format ("generated forced y forward position for "+parentNode.name+"\n")
		)
		
		if thisMarker.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe == true do
		(
			format ("Flipping yVector for "+parentNode.name+"\n")
			format ("Initial yVect: "+(yVect as string)+" flipped: "+((yVect * -1) as string)+"\n")
-- 			yVect = yVect * -1
			 normalize ( cross xVect zVect   ) 
		)
	)
	
	
	--7) GET THE Z VECTOR AGAIN BY DOING A CROSS PRODUCT OF XVECTOR ND YECTOR 
	-- IE THE NORMAL OF THE PLANE MADE BY XVECT YVECT AND ORIGIN
	-- THIS HAS TO BE DONE TO REMOVE ANY TWIST WHICH MAY HAVE BEEN INTRODUCED BY EARLIER CHANGES TO YVECT

	zVect = normalize (cross xVect yVect ) --redo this again to remove any squint introduced by the opposite node 
	
	xVectNode.position = xVect

	yVectNode.position = -yVect

	zVectNode.position = zVect
		
	parentNode.transform = matrix3 xVectNode.position yVectNode.position -zVectNode.position parentNode.position

	local thisMarker = getNodeByName ("Marker_"+parentNode.name)

	if thisMarker != undefined do 
	(
		--if force y is forward to only way to get this to work is to turn off bone mode on the bone and align the pivot to world
		if thisMarker.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward == true do
		(
			parentNode.boneEnable=false
			
			WorldAlignPivot parentNode
		)
	)
	
	if parentNodeParent != undefined do 		
	(
		parentNode.parent = parentNodeParent
	)
	

	
	for chi in parentNodeChildrenArray do 
	(
		chi.parent = parentNode
	)
	
		
	--we will delete the down, xVect etc once this alignment process has been finished with ie when all bones have been aligned.
	
-- 	if parentNode.name == "SKEL_L_Calf" do
-- 	(
-- 		nodesToCLone = #(
-- 			downTmp = getNodeByName ("down"),
-- 			childNodeTmp = childNode,
-- 			xVectNodeTmp = getNodeByName ("xVect"),
-- 			yVectNodeTmp = getNodeByName ("yVect"),
-- 			zVectNodeTmp = getNodeByName ("zVect"),
-- 			parentNodeTmp
-- 		)
-- 			
-- 		for obj in nodesToClone do
-- 		(
-- 			nnl = #()
-- 			newName = (obj.name+"_DEBUG")
-- 			maxOps.cloneNodes obj cloneType:#copy actualNodeList:&c newNodes:&nnl
-- 			newNode = nnl[1]
-- 			newNode.name = newName	
-- 		)

-- 	)
)


fn RSTA_alignNodeToTarget node target = 
(
	-- 		/**
	-- 		fn to align 'node' to the 'target'
	-- 		we may want to later pass in an extra
	-- 		parameter in order to specify a custom upnode
	-- 		**/
	-- 		
	-- 		--tweaked from 
	-- 		--http://forums.cgsociety.org/showthread.php?f=98&t=1064270&highlight=matrixFromNormal
	-- 		--format ("\n"+"Aligning "+node.name+" to "+target.name+"\n"+"\n")
	-- 	-- 	local sourceTM = node.transform -- store for future use
	-- 	-- 	
	-- 	-- 	local front = normalize (-target.pivot + node.pivot) -- front vector
	-- 	-- 		--format ("front " + (front as string) + "\n")
	-- 	-- 	
	-- 	-- 	--is the Y direction up or down?
	-- 	-- 	if target.pivot[2] >= node.pivot[2] then
	-- 	-- 	(
	-- 	-- 		local side = normalize (cross [0,0,-1] front) -- side vector		
	-- 	-- 	)else
	-- 	-- 	(
	-- 	-- 		local side = normalize (cross [0,0,1] front) -- side vector
	-- 	-- 	)
	-- 	-- 		--format ("side  " + (side as string) + "\n")
	-- 	-- 	local up = normalize (cross side front) -- real up vector
	-- 	-- 		--format ("up    " + (up as string) + "\n")
	-- 	-- 	local tm = matrix3 front side up [0,0,0] -- the lookat matrix
	-- 	-- 		--format ("tm    " + (tm  as string) + "\n")
	-- 	-- 	node.transform = translate (rotate (scalematrix node.transform.scale) tm.rotation) node.transform.pos -- rotate the node to look at
	-- 			--format ((node.rotation as eulerAngles) as string + "\n")
)

fn RSTA_removeExistingHierarchy rootObj = 
(
	/**
	fn to find all children of rootObj
	then delete them
	this is manily used for rmeoving old rigs
	**/
	
	--rootObj will be $Dummy01 ie the root of the skeleton
	local rootHierarchyArray = #() --array of all chidlren of root Obj
	
 	rootHierarchyArray = RSTA_getAllChildren rootObj arr:rootHierarchyArray#()
	
	append rootHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren

	delete rootHierarchyArray
	
	nodesToDelete = #()
)

fn RSTA_moveBonesToMarkers rootObj = 
(
	/**
	function to align all children of rootObj
	to their corresponding marker
	**/
	--rootObj will be $Dummy01 ie the root of the skeleton
	local rootHierarchyArray = #() --array of all chidlren of root Obj
	
 	rootHierarchyArray = RSTA_getAllChildren rootObj arr:rootHierarchyArray#()
	
	append rootHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren
		
	local boneDataArray= #() --struct of hierarchy
	
	boneDataArray = RSTA_prepBoneStructobj rootHierarchyArray boneDataArray
	
	for obj in rootHierarchyArray do 
	(
		obj.parent = undefined
	)
		
	--now we'll get rid of Datarray as we no longer need it
	rootHierarchyArray = undefined	
	
	--actually move the joints
	for boneInfo in boneDataArray do 
	(
		local obj = boneInfo.boneObject
		local markerName = ("Marker_"+obj.name)
				
		local markerObj = getNodeByName markerName
		
		if markerObj != undefined then
		(
			in coordsys world obj.position = in coordsys world markerObj.position
			--format ("Positioned "+obj.name+" to "+(obj.position as string)+" matching "+markerObj.name+" position: "+(markerObj.position as string)+"\n")
		)
		else
		(
			format (markerName+" not found so skipping."+"\n")
		)		
	)
		
	--now we'll re-align them
	local parallelAlignNodes = #()	
	
	for boneInfo in boneDataArray do 
	(
		local obj = boneInfo.boneObject
		local boneChi = boneInfo.boneChild
		--format ("Looking for "+("Marker_"+obj.name)+"\n")
		markerObj = getNodeByName ("Marker_"+obj.name)
		
		if markerObj != undefined then
		(
			if markerObj.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker == true then
			(
				--ok we can do a simple transform set on this bone.
				--first off we'll get all of its children so we can unlink
				obKids = #()
				for obKid in obj.children do 
				(
					obKid.parent = undefined
				)
				
				obj.transform = markerObj.transform
				
				for obKid in obKids do 
				(
					obKid.parent = obj
				)
				--format ("Aligned "+obj.name+" with Marker. Skipping other options.\n")
			)
			else
			(
				--format (obj.name+" AlignWithMarker == false. boneChi: "+(boneChi as string)+"\n")
				
				if boneChi != undefined do 
				(
					--ok what we'll do here is look at all of the children of the bone and then query their LookAtMe property.
					--if we have more than one child with that set to true we need to find the average rotation of them and create a temporary lookat node there
					--if we only have one with that enabled then we just pass that to it
					
					lookAtMeArray = #()

					for ch = 1 to markerObj.children.count do
					(
						if markerObj.children[ch].modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe == true do 
						(
							append lookAtMeArray markerObj.children[ch]
						)
						
						if markerObj.children[ch].modifiers[#MrSkelAttrs].Custom_Attributes.AlignToOpposite == true do 
						(
							append parallelAlignNodes markerObj.children[ch]
						)				
					)
					
					local ignoreThisNode = false
					
					local nodesToNotAlign = #(
-- 						toLower("Dummy01"),
-- 						toLower("mover"),
-- 						toLower("SKEL_ROOT"),
-- 						toLower("SKEL_Spine_Root")
						"dummy",
						"mover",
						"root",
						"main"
						)
									
					--NEED TO FIND A BETTER WAY FOR DEFINING THE NODES TO IGNORE HERE SO IT WORKS WITH PROPS
					for nti in nodesToNotAlign do
					(
						if (findstring (toLower(obj.name)) nti) != undefined do
-- 						if toLower(obj.name) == nti do 
						(
							ignoreThisNode = true
							format ("Trying to ignore alignment for "+obj.name+"\n")
						)
					)
						
					--format ("Counted lookat of "+(lookAtMeArray.count as string)+" for "+markerObj.name+"\n")
					
					if lookAtMeArray.count == 1 then
					(						
						if ignoreThisNode == false then
						(
							--format ("Running RSTA_planarizePairBones #("+obj.name+", "+boneChi.name+") "+(parallelAlignNodes as string)+"\n")
							RSTA_planarizePairBones #(obj, boneChi) parallelAlignNodes
						)
						else
						(
							format ("1) Ignoring planarization on "+obj.name+"\n")
						)						
					)
					else
					(
						if lookAtMeArray.count > 1  then
						(
							--now look for a lookatMeNodeFor_boneName node
							local tmpMarkerNode = getNodeByName ("lookatMeNodeFor_"+obj.name)
							if tmpMarkerNode == undefined do
							(
								--ok we need to find the average position of these nodes
								dPos = [0,0,0]
								
								for ch = 1 to lookAtMeArray.count do 
								(
									mePos = lookAtMeArray[ch].position
									
									dPos = dPos + mePos
								)
								
								dPos = dPos / lookAtMeArray.count
								--ok now we make a temp marker at dPos
								local tmpMarkerNode = point pos:dPos name:("lookatMeNodeFor_"+obj.name)
								append nodesToDelete tmpMarkerNode
							)
							if ignoreThisNode == false then
							(
								RSTA_planarizePairBones #(obj, tmpMarkerNode) parallelAlignNodes
							)
							else
							(
								format ("2) Ignoring planarization on "+obj.name+"\n")
							)
						)
						else
						(
							format ("Building tmpMarkerNode for "+obj.name+"\n")
							--ok need to make a new boneChi as we dont want to actually use the real child...
							--now look for a lookatMeNodeFor_boneName node
							local tmpMarkerNode = getNodeByName ("lookatMeNodeFor_"+obj.name)
							if tmpMarkerNode == undefined do
							(
								local tmpMarkerNode = point pos:[0,0,0] name:("lookatMeNodeFor_"+obj.name)
								
								markerNode = getNodeByName ("Marker_"+obj.name)
								tmpMarkerNode.parent = markerNode
								in coordsys parent tmpMarkerNode.position = [0,0,0.1]
									
								--OK WE NEED TO CHANGE THE WAY WE POSITION THIS TEMP MARKER NODE.
								--WE WILL FIRST DECIDE IF THIS NODE IS A CENTRELINE NODE OR L OR R
								--IF ITS CENTRELINE THEN WE FIND ITS CHILDREN AND FIND THE ONLY ONES THAT ARE CENTRELINE TO IT
								--IF ITS _L_ WE FIND THE NEXT _L_ CHILD
								--IF ITS RIGHT WE DO THE SAME AS FOR _L_
								
								markerKids = #()
								childToUsePos = [0,0,0.1]
								if toLower(substring obj.name 5 3) == "_l_" then
								(
									markerKids = obj.children
									
									for kid in markerKids do
									(
										if (substring obj.name 5 3) == (substring kid.name 5 3) do
										(
											childToUsePos = distance kid obj
										)
									)
								)
								else
								(
									if toLower(substring obj.name 5 3) == "_r_" then
									(
										markerKids = obj.children
										
										for kid in markerKids do
										(
											if (substring obj.name 5 3) == (substring kid.name 5 3) do
											(
												childToUsePos = distance kid obj
											)
										)										
									)
									else
									(
										--ok its a centreline one
										markerKids = obj.children
										
										objNameLength = obj.name.count
										
										for kid in markerKids do
										(
											if (substring kid.name 1 objNameLength) == (substring obj.name 1 objNameLength) do
											(
												format ("Using "+kid.name+" as lookat for "+obj.name+"\n")
												childToUsePos = distance kid obj
											)
										)
									)									
								)
								
								in coordsys parent tmpMarkerNode.position = childToUsePos
							
								append nodesToDelete tmpMarkerNode
							)
							if ignoreThisNode == false then
							(
								RSTA_planarizePairBones #(obj, tmpMarkerNode) parallelAlignNodes
							)
							else
							(
								format ("3) Ignoring planarization on "+obj.name+"\n")
							)							
						)
					)
				)
			)
		)
		else
		(
			format ("WARNING! Couldn't find "+("Marker_"+obj.name)+"\n")
		)
	)
	
	--now we need to do a little hackery for the dummy, mover and skel root
	local rootNodeHier = #(
		"Dummy01",
		"mover",
		"SKEL_ROOT"
		)
	
	for item in rootNodeHier do 
	(
		thisNode = getNodeByName item
		
		if thisNode != undefined then
		(
			if item == rootNodeHier[3] then
			(
				thisNode.rotation = (quat 0 0 -1 0)
				
				rootMarker = getNodeByName "Marker_SKEL_ROOT"
				if rootMarker != undefined do 
				(
					thisNode.position = rootMarker.position
				)
			)
			else
			(
				thisNode.rotation = (quat 0 0 0 1)
				if thisNode.name == rootNodeHier[2] then
				(
					moverMarker = getNodeByName ("Marker_"+thisNode.name)
					
					if moverMarker != undefined do 
					(
						thisNode.position = moverMarker.position
					)
				)
				else
				(
					thisNode.position = [0,0,0]
				)
			)
		)
	)

	--now reparent the bones	
	for boneInfo in boneDataArray do 
	(
		local obj = boneInfo.boneObject
		local objPar = boneInfo.boneParent
		
		if objPar != undefined do
		(
			obj.parent = objPar
		)
	)

	--now we'll set the bone length
	for boneInfo in boneDataArray do 
	(
		local obj = boneInfo.boneObject
		local boneChi = boneInfo.boneChild
		
		if boneChi != undefined then 
		(
			if classof obj == BoneGeometry do 
			(
				if toLower(obj.name) == "skel_root" then
				(
					obj.length = obj.width
				)
				else
				(
					obj.length = distance obj boneChi
-- 					format ("Setting length between "+obj.name+" & "+boneChi.name+": "+(distance obj boneChi as string)+" l: "+(obj.length as string)+"\n")
					local obwidth = obj.length / 4
					local maxWidth = 0.055
					
					if obWidth > maxWidth do 
					(
						--format ("setting "+obj.name+" to "+(obWidth as string)+"\n")
						obWidth = maxWidth
					)
					obj.width = obWidth
					obj.height = obWidth
				)
			)
		)
		else --now we'll align nubs
		(
			--format ("boneChi undefined for "+obj.name+"\n")
			nameLength = obj.name.count
			if toLower(substring obj.name (nameLength - 2) 3) == "nub" do
			(
				boneParent = obj.parent
				objPos = obj.position
				obj.transform = boneParent.transform
				obj.position = objPos
			)
		)
	)	
			
	--now we'll freezeTransform the bones

	local boneObjs = #()
	for boneInfo in boneDataArray do 
	(
		append boneObjs boneInfo.boneObject
	)

	delete nodesToDelete
	
	local currSel = selection as array
	
	select boneObjs
	RSTA_FreezeTransform()
	
	boneObjs = #()
	
	for boneInfo in boneDataArray do 
	(
		markerObject = getNodeByName ("Marker_"+boneInfo.boneObject.name)
		
		if markerObject != undefined do 
		(
			if markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker != true then
			(			
				append boneObjs boneInfo.boneObject
			)
		)
	)	
	

	if boneObjs.count > 0 do
	(
		--now we run the 180 fixer first to ensure everything is zeroed
		RSTA_correctOneEightyFlip boneObjs false
		--then we run it a second time to take into account any flipme nodes on markers
		RSTA_correctOneEightyFlip boneObjs true
	)
	
	boneObjs = undefined
	select currSel
	currrSel = undefined
	
	forceCompleteRedraw()	
	
	deleteMe = #()
	for obj in objects do 
	(
		if toLower (substring obj.name 1 12) == "lookatmenode" do 
		(
			append deleteMe obj
		)
	)
	
	delete deleteMe
	
	--now we will force the orientation of the root nodes.
	RSTA_forceOrientRigRoot()
)

fn RSTA_moveMarkersToBones rootObj = 
(
	/**
	function to align all children of rootObj
	to their corresponding SKEL_ joint
	**/
	
	local rootHierarchyArray = #() --array of all chidlren of root Obj
	
 	rootHierarchyArray = RSTA_getAllChildren rootObj arr:rootHierarchyArray#()
	
	append rootHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren
		
	local boneDataArray= #() --struct of hierarchy
	
	boneDataArray = RSTA_prepBoneStructobj rootHierarchyArray boneDataArray
	
	for obj in rootHierarchyArray do 
	(
		obj.parent = undefined
	)
	
	--now we'll get rid of Datarray as we no longer need it
	rootHierarchyArray = undefined		

	--actually move the markers
	for markerInfo in boneDataArray do 
	(
		local obj = markerInfo.boneObject
		if obj != undefined do 
		(
			local skelName = obj.name
			
			format ("obj.name: "+(obj.name as string)+"\n")
			mobj = getNodeByName ("Marker_"+obj.name)
			
			if mobj != undefined do 
			(
				local skelObj = getNodeByName skelName
			
				if skelObj != undefined do
				(
					format ("Aligned "+mobj.name+" to "+skelObj.name+"\n")
					in coordsys world mobj.position = in coordsys world skelObj.position
				)
			)
		)
	)
	
	--now reparent the markers	
	for markerInfo in boneDataArray do 
	(
		local obj = markerInfo.boneObject
		local objPar = markerInfo.boneParent
		
		if objPar != undefined do
		(
			obj.parent = objPar
			--format ("Relinked "+(obj.name as string)+" to "+(obj.parent.name as string)+"\n")
		)
	)	
)

-- 	fn RSTA_addMissingNubNodes boneArray = 
-- 	(
-- 		/**
-- 		WILL LOOK THROUGH BONEARRAY AND CHECK THAT ALL END NODES HAVE A NUB 
-- 		**/
-- 		for obj in boneArray do 
-- 		(
-- 			if (obj.children.count == 0) or (toLower(obj.name) == toLower("SKEL_Head")) do 
-- 			(
-- 				nubFound = getNodeByName (obj.name+"_NUB")
-- 				
-- 				if nubFound == undefined do 
-- 				(
-- 	-- 			format "hasnoKids\n"
-- 					obName = obj.name
-- 					obNameLength = obName.count
-- 					if toLower (substring obj.name (obNameLength - 2) 3) != "nub" do 
-- 					(
-- 						--ok we need to build a nub
-- 		-- 				format "buildanub\n"
-- 						
-- 						markerName = (obj.name+"_NUB")

-- 						markerPos = obj.position
-- 						
-- 						nubNode = RSTA_buildDummyNubObj markerName markerPos
-- 						
-- 						if classof obj as string == "BoneGeometry" then
-- 						(
-- 							nubNode.transform = obj.transform
-- 						
-- 							nubNode.parent = obj			
-- 							
-- 							offsetPos = obj.length
-- 							
-- 							in coordsys parent nubNode.position = [offsetPos,obj.position[2],obj.position[3]]
-- 						)	
-- 						format ("Nub added to "+obj.name+"\n")
-- 					)
-- 				)
-- 			)
-- 		)
-- 	)

fn rsta_testIfBonesNeedNubs boneArray = 
(
	for obj in boneArray do 
	(
		if classof obj == BoneGeometry do
		(
			if obj.children.count == 0 do
			(
				--ok we need to add a nub
				
				nubDummy = dummy pos:obj.position 
				nubDummy.boxsize = [0.025,0.025,0.025]
				nubDummy.name = (obj.name+"_NUB")
				
				nubDummy.transform = obj.transform
				nubDummy.parent = obj
				
				in coordsys parent nubDummy.position = [obj.length,0,0]
					
				format ("Created "+nubDummy.name+" pos:"+(in coordsys parent nubDummy.position as string)+"\n")
			)
		)
	)
	
	local rootObj = boneArray[1]
	local newBoneArray = #()
	append newBoneArray rootObj
	
	local newBoneArray = RSTA_getAllChildren rootObj arr:newBoneArray#()
	
	return newBoneArray
)

fn RSTA_buildMarkersFromSkeleton rootObj = --get user to select the Root of the skeleton and build from that
(
	/**
	FUNCTION TO BUILD A SET OF MARKERS FROM A PRE EXISTING SKELETON
	**/
	
	nodesToDelete = #()
	/**
	first of we'll get a list of all the childen of rootObj
	then we will just make a marker for each.
	once we have all of these markers made, we will run RSTA_moveMarkersToBones
	**/
	local old_rootHierarchyArray = #()
	local rootHierarchyArray = #() --array of all chidlren of root Obj
	local TMP_rootHierarchyArray = #()
	
	--now ensure we have valid nubs
	append TMP_rootHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren
	TMP_rootHierarchyArray = RSTA_getAllChildren rootObj arr:TMP_rootHierarchyArray#()
		
	boneArray = #()
	for obj in TMP_rootHierarchyArray do 
	(
		if toLower(substring obj.name 1 4) == "skel" do 
		(
			append boneArray obj
		)
	)

-- 	RSTA_addMissingNubNodes boneArray	

	rootHierarchyArray = rsta_testIfBonesNeedNubs TMP_rootHierarchyArray 	
		
--  	rootHierarchyArray = RSTA_getAllChildren rootObj arr:rootHierarchyArray#()
	
-- 	append rootHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren

	format ("rootHierarchyArray.count: "+(rootHierarchyArray.count as string)+"\n")
	
	local rigNodes= #() --struct of hierarchy
	
	rigNodes = RSTA_prepBoneStructobj rootHierarchyArray rigNodes

	createDialog progBar width:300 height:30
	
	for obj = 1 to rigNodes.count do 
	(
		local markerName = ("Marker_"+rigNodes[obj].boneObject.name)
		local markerColour = rigNodes[obj].boneObject.wirecolor
				
		--local marker = Point pos:[0,0,0] name:markerName isSelected:off size:0.1 centermarker:off axistripod:off cross:on Box:off constantscreensize:off drawontop:off wirecolor:(color 0 255 0) 
		local markerPos = [0,0,0]
			
		local marker = RSTA_buildMarkerObj markerName markerPos
		marker.wirecolor = markerColour
		
		marker.transform = rigNodes[obj].boneObject.transform
		
		RSTA_buildMarkerAttributes marker
		
		--now we need to query the transforms locks on the joints so we can set the relevant attrs on the markers
		RSTA_getTransformLocksFromBone rigNodes[obj].boneObject marker
		
		--going to try and set the marker attribute to match the source bone.
		
		sourceClass = classof rigNodes[obj].boneObject
		
		if sourceClass == Dummy then
		(
			marker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = on
		)
		else
		(
			if sourceClass == Point then
			(
				--format ("===Attempting to set "+marker.name+" to create as point\n")
				marker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = on
			)
		)
		
		progBar.prog.value = (100.*obj/rigNodes.count)
	)
	
	destroyDialog progbar
	--OK WHAT WE NEED TO DO NOW IS CHECK FOR ANY NODES IN THE rootHierarchyArray THAT HAVE A PREFIX MATCHING SOMETHING IN THE 
	--noneSkelNodePrefixes ARRAY IN THE mrSkeletonConfig file. IF THEY DO THEN WE NEED TO MARK THEM AS BUILD AS POINT.
	
	for prefix in noneSkelNodePrefixes do
	(
		prefixCount = prefix.count
		for obj in rootHierarchyArray do 
		(
			if (substring obj.name 1 prefixCount) == prefix do 
			(
				markerObj = getNodeByName ("Marker_"+obj.name)
				markerObj.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = on --this will prevent the offset back to centreline
			)
		)
	)	
	
	--now we'll get rid of Datarray as we no longer need it
	rootHierarchyArray = undefined	
	
	format ("Starting marker parenting\n")
	--now we've made all the markers we can parent them the same way as the bones
	for obj = 1 to rigNodes.count do
	(
		local markerName = ("Marker_"+rigNodes[obj].boneObject.Name)
		
-- 		local isMuscle = findstring markerName.name "MS_Muscle"
		local isMuscle = findstring markerName "MS_Muscle"
		if isMuscle != undefined do
		(
			local rigNode = getNodeByName (substring markerName 8 -1)

			local markerSquashVal = rigNode.modifiers[#Muscle_Settings].muscleAttrs.squashAndStretchMult
			
			thisMarker = getNodeByName markerName
			rsta_addMuscleMarkerSettingsAttributes thisMarker markerSquashVal
		)
		
		local markerParentName = undefined --decvlaring for scope purposes
			
		if rigNodes[obj].boneParent != undefined do 
		(
			markerParentName = ("Marker_"+(rigNodes[obj].boneParent.name))
		)
			
		if rigNodes[obj].boneObject.Name == "Dummy01" then
		(
			markerName = ("Marker_"+rigNodes[obj].boneObject.Name)
			
			--we can set this to undefined as dummy is the root
			markerParentName = undefined
		)

		local marker = getNodeByName markerName
		
		if markerParentName != undefined do 
		(
			markerParent = getNodeByName markerParentName
			
			if markerParent != undefined do 
			(
				--format ("Attempting to parent "+(marker as string)+" to "+(markerParent as string)+"\n")
				marker.parent = markerParent
			)
		)
	)

	format ("Marker parenting completed. Version numbering...\n")
	--now we need to query if a version has been set on the skeleton and if so set the versionNumber attr to match the first part of that number
	local versionTag = getUserProp rootObj "Version:"
	local versionNo = "0"
	
	if versionTag != undefined do 
	(
		local versionString = filterString versionTag "."
		versionNo = (versionString[1] as integer)
	)
		

	local markerDummy = getNodeByName ("Marker_"+rootObj.name)
		
	RSTA_buildVersionNumberAttribute markerDummy 
	
	if markerDummy.modifiers[#VersionNumber].ver != undefined do
	(
		markerDummy.modifiers[#VersionNumber].ver = (versionNo as float)
	)
	
	format ("Marker versioning complete.\n")
	
	delete nodesToDelete
	
	nodesToDelete = #()
	
)

fn RSTA_buildDummyMover itemType itemName creationPos = 
(
	/**
	--function to build the Dummy01 and mover objects
	
	--we will have functionality here to build the dummy and the mover.
	-- itemType specifies if this is the Dummy (1) or the mover (2), so that
	--they can be built differently
	**/
	createdBone = undefined
	
	if itemType == 1 then
	(
		--MAKE THE DUMMY01
		local createdBone = Dummy pos:[0,0,0] isSelected:on
		createdBone.boxsize = [0.585146,0.585146,0.585146]
		createdBone.name = ItemName
		createdBone.position = creationPos
		
		--try and link the mover
		local moverNode = getNodeByName "mover"
		
		if moverNode != undefined do 
		(
			moverNode.parent = createdBone
		)
	)
	
	if itemType == 2 then
	(
		--MAKE THE MOVER
		--need to create mover		
		createdBone = RSTA_buildMoverNode()
		local creationPosOverride = [creationPos[1], creationPos[2], 1]
		createdBone.position = creationPosOverride
		createdBone.pivot = [creationPosOverride[1], creationPosOverride[2], creationPos[3]]
		--try and parent it now			
		local dummyNode = getNodeByName "Dummy01"
		
		if dummyNode != undefined do 
		(
			createdBone.parent = dummyNode
		)
		
		--try and link the root bone
		local skelRoot = getNodeByName "SKEL_ROOT"
		
		if skelRoot != undefined do 
		(
			skelRoot.parent = createdBone
		)
	)

	return createdBone
)

fn RSTA_straightenMarkerNodes rootObj = 
(
	/**
	THIS WILL STRAIGHTEN ANY MARKERS - THIS IS USED MAINLY ON SPINE JOINTS AS IF THEY ARE NOT ALIGNED IN THE
	X AXIS THEN JOINT TWISTING OCCURS.
	THIS CAN BE OVERRIDDEN BY MARKER CUSTOM ATTRIBUTES
	**/
	format ("Initialising Straighten..."+"\n")
	local markerHierarchyArray = #() --array of all chidlren of root Obj
	
	append markerHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren ***THIS HAS OT BE THE FIRST ITEM IN THE ARRAY
	
 	markerHierarchyArray = RSTA_getAllChildren rootObj arr:#(rootObj) --this will build a list of all the children of rootObj
	
	--now we have all the markers we need to build the struct data from it
	
	local markerData= #() --struct of hierarchy
	
	markerData = RSTA_prepBoneStructobj markerHierarchyArray markerData
	
	local markerSides= #(
		#(), --left
		#(), -- right
		#() --centre
		)

	if markerData != undefined then
	(
		--straighten the centreline markers (ie spine stuff)
		for m = 1 to markerData.count do 
		(				
			obj = markerData[m].boneObject
			
			--format ("markerData["+(m as string)+"].boneObject: "+(markerData[m].boneObject as string)+"\n")
			
			if obj.modifiers[1].Custom_Attributes.DontStraighten != true do 
			(		
				--now try and ensure the centreline markers are aligned nicely		
				local sideText = toLower(substring obj.name 12 3)
				
				local sideTextArray = #(
					"_l_",
-- 					"_L_",
-- 					"_R_",
					"_r_",
					"_muscle_"
				)
								
				local continueStraighten = true

				for st in sideTextArray do 
				(
					if findString (toLower(obj.name)) st != undefined do
					(
						continueStraighten = false
						
						--format ("Found "+st+" for "+obj.name+"\n")
					)
				)
				
				if continueStraighten == true do 
				(
					--format (obj.name+" != "+"_R_"+"\n")
					markerParent = markerData[m].boneParent
					append markerSides[3] markerData[m]
					if markerParent != undefined do
					(
						format ("Straightening "+obj.name+"\n")
						--format ("markerParent "+markerParent.name+"\n" )
						--format ("obj: "+((in coordsys parent obj.position[1]) as string)+"\n")
						--format ("parent: "+((in coordsys parent markerParent.position[1]) as string)+"\n")
						thisPos = in coordsys parent obj.position
						--format (obj.name+" initial pos: "+((in coordsys world obj.position) as string)+"\n")
						parentX = in coordsys world markerParent.position[1]

						in coordsys world obj.position = [0.0, (in coordsys world obj.position[2]),(in coordsys world obj.position[3])]
						--format (obj.name+" final pos: "+((in coordsys world obj.position) as string)+"\n")
					)
				)
			)
		)
	)
	markerSides = undefined --clear it out again
)

fn RSTA_getTransformLocksFromBone boneObject markerObject = 
(
	lockFlags = getTransformLockFlags boneObject
	
	enableT = true
	enableR = true
	enableS = true
	
	if lockFLags[1] == true then (enableT = false)
	if lockFLags[2] == true then (enableT = false)
	if lockFLags[3] == true then (enableT = false)
	
	if lockFLags[4] == true then (enableR = false)
	if lockFLags[5] == true then (enableR = false)
	if lockFLags[6] == true then (enableR = false)
	
	if lockFLags[7] == true then (enableS = false)
	if lockFLags[8] == true then (enableS = false)
	if lockFLags[9] == true then (enableS = false)
	
	if enableT == true then
	(
-- 		markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = true
		markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = true
	)
	else
	(
		markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = false
	)

	if enableR == true then
	(
		markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = true
	)
	else
	(
		markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = false
	)	
	
	if enableS == true then
	(
		markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = true
	)
	else
	(
		markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = false
	)		
)

fn RSTA_setTransfromLocksFromMarker markerObject boneObject = 
(
	lockFlags = #(
-- 		0,
-- 		0,
-- 		0,
-- 		0,
-- 		0,
-- 		0,
-- 		0,
-- 		0,
-- 		0		
		)
	
	if markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans != undefined do 
	(
		if markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans == false then
		(
-- 			lockFlags[1] = 1
			append lockFlags 1
-- 			lockFlags[2] = 1
			append lockflags 2
-- 			lockFlags[3] = 1
			append lockFlags 3
			
-- 			setUserProp boneObject "enableTrans" "false"
			setUserProp boneObject "exportTrans" "false"
		)
		else
		(
-- 			setUserProp boneObject "enableTrans" "true"
			setUserProp boneObject "exportTrans" "true"
		)
		if markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot == false then
		(
-- 			lockFlags[4] = 1
			append lockFlags 4
-- 			lockFlags[5] = 1
			append lockFlags 5
-- 			lockFlags[6] = 1
			append lockFlags 6
			
-- 			setUserProp boneObject "enableRot" "false"
			setUserProp boneObject "exportRot" "false"
		)
		else
		(
-- 			setUserProp boneObject "enableRot" "true"
			setUserProp boneObject "exportRot" "true"
		)
		if markerObject.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale == false then
		(
-- 			lockFlags[7] = 1
			append lockFlags 7
-- 			lockFlags[8] = 1
			append lockFlags 8
-- 			lockFlags[9] = 1
			append lockFlags 9
			
-- 			setUserProp boneObject "enableScale" "false"
			setUserProp boneObject "exportScale" "false"
		)	
		else
		(
-- 			setUserProp boneObject "enableScale" "true"
			setUserProp boneObject "exportScale" "true"
		)		
	)	
	
	lockFlags = lockflags as bitArray
	
	--format ("Setting locks on "+boneObject.name+" to: "+(lockflags as string)+"\n")
	setTransformLockFlags boneObject lockFlags

)

fn RSTA_ensureMarkersNotZeroLength rootObj = 
(
	/**
	WILL TEST THAT NO PARENT/CHILD OBJECTS IN HEIRARCHY HAVE ZERO DISTANCE
	**/
	
	zeroDistanceNodes = #()
	
	local markerHierarchyArray = #() --array of all chidlren of root Obj
	
	append markerHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren ***THIS HAS OT BE THE FIRST ITEM IN THE ARRAY
	
 	markerHierarchyArray = RSTA_getAllChildren rootObj arr:#(rootObj) --this will build a list of all the children of rootObj	
	
	for m in markerHierarchyArray do
	(
		if (m.name != "Marker_mover") do
		(
			if m.name != "Marker_SKEL_ROOT" do
			(
				if m.name != "Marker_SKEL_Spine_Root" do
				(
					mChildren = m.children
					
					for c = 1 to mChildren.count do
					(
						mKid = mChildren[c]
						
-- 						try(
-- 							format ("Testing distance between "+(m as string)+" and "+(mKid as string)+": "+((distance m mKid) as string)+"\n"))catch(
-- 							format ("Testing distance between "+(m as string)+" and "+(mKid as string)+"\n"))
						
						if distance m mKid < 0.001 do
						(
							local thisData = #(m.name,mkid.name)
							append zeroDistanceNodes thisData
						)
					)
				)
			)
		)
	)
	return zeroDistanceNodes
)

fn rsta_createMuscleMarkers sourceObj = 
(
	--first off we need to find any muscles already present in the scene
	
	local muscleMarkers = #()
	local muscleNo = 0
	
	local sourceName = (substring sourceObj.name 8 -1)
-- 	local isSide = "_"
-- 	
-- 	sides = #(
-- 		"_l_",
-- 		"_r_"
-- 		)
-- 	
-- 		for side in sides do
-- 		(
-- 			this = findstring sourceName side
-- 			
-- 			if this != undefined do 
-- 			(
-- 				isSide = side
-- 			)
-- 		)
-- 	
-- 	local markerStartName = ("Marker_Muscle"+isSide+"MS_"+sourceName)
-- 	local markerEndName = ("Marker_Muscle"+isSide+"ME_"+sourceName)

	local markerStartName = ("Marker_Muscle_"+"MS_"+sourceName)
	local markerEndName = ("Marker_Muscle_"+"ME_"+sourceName)
		
	local markerStart = RSTA_buildMarkerObj markerStartName sourceObj.position
		markerStart.wirecolor = color 177 88 27
	local markerEnd = RSTA_buildMarkerObj markerEndName [(markerStart.position[1]),(markerStart.position[2]),(markerStart.position[3] - 0.1)]
		markerEnd.wirecolor = color 177 88 27
	markerStart.parent = sourceObj
	
-- 	rsta_addMuscleMarkerSettingsAttributes markerStart markerSquashVal
	
	RSTA_buildMarkerAttributes markerStart
	RSTA_buildMarkerAttributes markerEnd
	rsta_addMuscleMarkerSettingsAttributes markerStart 1.0
		
	local madeMkrs = #(markerStart, markerEnd)
		
	return madeMkrs
)

fn rsta_buildMuscleSystem muscleData =
(
	index = -1
	
	nodeNames = #(
		(substring muscleData[1].name 8 -1),
		(substring muscleData[2].name 8 -1)
		)
	muscleNodes = RSTA_createMuscleSystem index muscleData[1] muscleData[2] nodeNames
		
-- 	rsta_makeMuscleMesh muscleNodes[1]
	rsta_makeMuscleMesh muscleNodes
)


fn RSTA_generateSkelFromMarkers rootObj = 
(
	/**
	--this will build a brand new skeleton based off the hierarchy of the marker objects linked to rootObj
	**/
	zeroDistanceNodes = RSTA_ensureMarkersNotZeroLength rootObj
	
	allowZeroLength = true
	
	if zeroDistanceNodes.count != 0 then
	(
		local queryText = "We have potential zero length bones. Click Yes to Continue.\n"
		
		for i = 1 to zeroDistanceNodes.count do 
		(
			local thisDist = ("distance between "+zeroDistanceNodes[i][1]+" and "+zeroDistanceNodes[i][2]+" is less than 0.001\n")
			format thisDist
			queryText = (queryText+thisDist)
		)
		
		allowZeroLength = queryBox queryText title:"WARNING!" beep:true
	)
	
	if allowZeroLength == true then
	(
		format ("running "+"RSTA_generateSkelFromMarkers"+"\n")
		--first off we will ensure we have straightened the spine and the limb ends
		
		nodesToDelete = #()
		
		if testValueBuildAsProp != true do
		(
			RSTA_straightenMarkerNodes rootObj 	--this should likely be disabled for none human/animals
		)
		
		local markerHierarchyArray = #() --array of all chidlren of root Obj
		
		append markerHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren ***THIS HAS OT BE THE FIRST ITEM IN THE ARRAY
		
		markerHierarchyArray = RSTA_getAllChildren rootObj arr:#(rootObj) --this will build a list of all the children of rootObj
				
		--now we have all the markers we need to build the struct data from it
		
		local markerData= #() --struct of hierarchy
		
		markerData = RSTA_prepBoneStructobj markerHierarchyArray markerData
		
		versionTag = RSTA_getVersionNumber rootObj
		--now we have all of the marker data we need to now build the bones.
		
		local muscleNodeArray = #()
		
		for md = 1 to markerData.count do 
		(
			local bname = undefined
			
			if markerData[md].boneObject.name == "Marker_Dummy01" then --we need to handle dummy and mover differently
			(
				bName = "Dummy01"
				bObj = getNodeByName bName 
				if bObj == undefined then
				(
					format ("Making dummy "+bName+"\n")
					local creationPos = markerData[md].boneObject.position
					marker = RSTA_buildDummyMover 1 bName creationPos
										
					--now force the marker pivot to match that of the marker					
					format ("Marker data: "+(markerData[md].boneObject  as string)+"\n")
					format ("Bone node: "+(marker as string)+"\n")
					RSTA_setTransfromLocksFromMarker markerData[md].boneObject marker
					
					setUserProp marker "Version:" versionTag
				)
				else
				(
					format (bName+" already present in scene. Skipping creation."+"\n")
				)
			)
			else
			(
				if markerData[md].boneObject.name == "Marker_mover" then
				(
					bName = "mover"
					bObj = getNodeByName bName 
					if bObj == undefined then
					(			
						format ("Making mover "+bName+"\n")
						local creationPos = markerData[md].boneObject.position
						marker = RSTA_buildDummyMover 2 bName creationPos
						
						RSTA_setTransfromLocksFromMarker markerData[md].boneObject marker
						setUserProp marker "Version:" versionTag
					)
					else
					(
						format (bName+" already present in scene. Skipping creation."+"\n")
					)				
				)
				else
				(
					local nameLength = markerData[md].boneObject.name.count
					
					if toLower(substring markerData[md].boneObject.name (nameLength - 2) 3) == "nub" then
					(
						--ok we need to make the nub as a dummy
						bname = (substring markerData[md].boneObject.name 8 -1)
						bObj = getNodeByName bName 
						if bObj == undefined then 
						(		
							--format ("Making Nub "+bName+"\n")						
							local marker = RSTA_buildDummyNubObj bname [0,0,0]

							RSTA_setTransfromLocksFromMarker markerData[md].boneObject marker
							setUserProp marker "Version:" versionTag
						)
						else
						(
							format (bName+" already present in scene. Skipping creation."+"\n")
						)					
					)
					else
					(
						--if (findstring markerData[md].boneObject.name "MS_Muscle") != undefined then
						if (findstring markerData[md].boneObject.name "Muscle_MS") != undefined then
						(
							markerStart = markerData[md].boneObject
							
							--markerEndName = substituteString markerStart.name "MS_Muscle" "ME_Muscle"
							markerEndName = substituteString markerStart.name "Muscle_MS" "Muscle_ME"
							markerEnd = getNodeByName markerEndName
							
							thisData = #(markerStart, markerEnd)

							append muscleNodeArray thisData
						)
						else
						(
							--if (findstring markerData[md].boneObject.name "ME_Muscle") == undefined then
							if (findstring markerData[md].boneObject.name "Muscle_ME") == undefined then
							(
								--format ("Marker name = "+markerData[md].boneObject.name+"\n" )
								bname = (substring markerData[md].boneObject.name 8 -1)
									
								--format ("Change tag generation...\n")
								local btag = ("tag = "+bname+"\r\n")
								local sourcePos = [0,1,0] --we can set this to anything as the bones will get realigned anyway
								local destPos = [0,-1,0] --we can set this to anything as the bones will get realigned anyway
								local bcolour = undefined
									
								sideText = toLower(substring markerData[md].boneObject.name 12 3)
								if sideText == "_l_" then
								(
									bcolour = Green
								)
								else
								(
									if sideText == "_r_" then
									(
										bcolour = Red
									)
									else
									(
										bcolour = blue
									)
								)
								
								bObj = getNodeByName bName 
								if bObj == undefined then
								(
									--now we need to test if this is an AAP node (for weapons which need to be point helpers
									if markerData[md].boneObject.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint == true then
									(
										format ("Making Point bone via attr "+bName+"\n")
										--ok build as point helper
										--messagebox ("Building "+bName+" as point helper")
										marker = RSTA_buildMarkerObj bName sourcePos
										RSTA_setTransfromLocksFromMarker markerData[md].boneObject marker
										setUserProp marker "Version:" versionTag
									)
									else
									(
										local marker = undefined
										if markerData[md].boneObject.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy == true then
										(
											format ("Making Dummy bone via attr "+bName+"\n")
											--ok build as Dummy helper
											--messagebox ("Building "+bName+" as point helper")
											marker = RSTA_buildDummyNubObj bname sourcePos
											setUserProp marker "Version:" versionTag
										)							
										else
										(
											if (substring bName 1 9) != "Collision" then
											(
												--format ("Making BoneGeometry bone "+bName+"\n")
												marker = RSTA_buildBoneFromMarker bname btag sourcePos destPos bcolour 0.05
												setUserProp marker "Version:" versionTag
												--format "Bum\n"
											)
											else
											(
												format ("Forcing generation of "+bName+" to a Point as this is an unsupported object type."+"\n")
												marker = RSTA_buildMarkerObj bName sourcePos
												marker.wirecolor = red
												marker.size = 0.1
												setUserProp marker "Version:" versionTag
											)
										)
										if marker != undefined do
										(
											RSTA_setTransfromLocksFromMarker markerData[md].boneObject marker							
										)
									)
								)
								else
								(
									format (bName+" already present in scene. Skipping creation."+"\n")
								)	
							)
						)							
					)
				)
			)
		)
		
		--now we have generated all the bones we will link them up
		for md = 1 to markerData.count do 
		(	
			local markerNode = markerData[md].boneObject
			
			local markerParent = markerData[md].boneParent
			
			if markerParent != undefined do 
			(
				local boneNode = getNodeByName (substring markerNode.name 8 -1)

				if boneNode != undefined then
				(
					local boneParentNode = undefined 
					if markerParent != undefined then
					(
						boneParentNode = getNodeByName (substring markerParent.name 8 -1)
						boneNode.parent = boneParentNode	

						if markerData[md].boneColour != (color 0 255 0) do 
						(
							boneNode.wirecolor = markerData[md].boneColour						
						)
					)
				)
				else
				(
					format ("Skipping parenting process as "+markerNode.name+" does not have a rig node constructed.\n")
				)
			)
		)

		--now we'll get them all aligned
		skelRootObj = RSTA_findRootObj "Dummy" undefined
		
		if skelRootObj == undefined do 
		(
			skelRootObj = getNodeByName (substring rootObj.name 8 -1)
		)
--*****************************		
		format ("moving bones via skelRootObj:"+skelRootObj.name+"\n")
		RSTA_moveBonesToMarkers skelRootObj

--*****************************				
		--now we'll tag the bones
		local boneHierArray = #() --array of all chidlren of root Obj
		
		append boneHierArray skelRootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren ***THIS HAS OT BE THE FIRST ITEM IN THE ARRAY
		
		boneHierArray = RSTA_getAllChildren skelRootObj arr:#(skelRootObj) --this will build a list of all the children of rootObj	
		
		format "boneHierArray generated\n"
		
		--boneTagMappingXmlFile = rsMakeSafeSlashes(toolsRoot + "/etc/content/animconfig/bone_tags.xml")
		
		format ("Reading tags from "+boneTagMappingXmlFile+"\n")
		tagDataArray = RSTA_populateBoneTagMappingArray boneTagMappingXmlFile
		
		for thisObj in boneHierArray do 
		(
			bTag = RSTA_findBoneTag thisObj.name tagDataArray	

			if bTag != "UNKNOWN" then 
			(
				--format ("Tagging "+thisObj.name+" via "+boneTagMappingXmlFile+" to "+bTag+"\n")
				setUserProp thisObj "tag" bTag
			)		
			else
			(
				--format ("Tagging "+thisObj.name+" via "+" bone name as joint not found in "+boneTagMappingXmlFile+"\n")
				setUserProp thisObj "tag" thisObj.name
			)
		)
		
		--now we need to build the muscles. We have to buidl these at the end as if we build inline then some nodes wont be present for parenting.
		
		for muscleData in muscleNodeArray do 
		(
			rsta_buildMuscleSystem muscleData
		)
	)
	else
	(
		format ("Quitting out due to potential Zero Length bones.")
	)
)



fn old_RSTA_mirrorMarker mrFrom mrTo rootObj = --pass in prefix (ie Marker_) mrFrom (mirror From ie _L_) & mrTo (mirror To ie _R_)
(	
	/**
	function to mirror the position of MrFrom to mrTo
	pass in prefix (ie Marker_ ) mrFrom (mirror From ie _L_) & mrTo (mirror To ie _R_)
	**/

	--first off straighten the centreline and end of limbs
	--this ahs to be doen before the following due to parenting.
	RSTA_straightenMarkerNodes rootObj 
	
	format ("Mirroring "+mrFrom+" to "+mrTo+"\n")
	
	local mirrorPairs = #(
		#(), --source
		#() --target
	)
	
	local markerHierarchyArray = #() --array of all chidlren of root Obj
	
	append markerHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren ***THIS HAS OT BE THE FIRST ITEM IN THE ARRAY
	
 	markerHierarchyArray = RSTA_getAllChildren rootObj arr:#(rootObj) --this will build a list of all the children of rootObj
	
	--now we have all the markers we need to build the struct data from it
	
	local markerData= #() --struct of hierarchy
	
	markerData = RSTA_prepBoneStructobj markerHierarchyArray markerData	
	
	format ("mdc: "+(markerData.count as string)+"\n")
	
	for obj in markerHierarchyArray do 
	(
		obj.parent = undefined
	)
	
	
	for m = 1 to markerData.count do 
	(
		obj = markerData[m].boneObject
		
		local foundFrom = matchPattern (toLower(obj.name)) pattern:("*"+toLower(mrFrom)+"*")-- returns true
			
		if foundFrom == true do
		(
			format ("foundFrom for "+obj.name+": "+(foundFrom as string)+"\n")
			--now we need to find the opposite version
			local strt = findString obj.name mrFrom
			
			if strt != undefined do
			(
				--format ("strt: "+(strt as string)+"\n")
				append mirrorPairs[1] obj
				
				local oppObj = undefined
				local opposite = undefined
				
						
-- 				if mrTo != undefined then
-- 				(
-- 					oppObj = getNodeByName mrTo
-- 				)
-- 				else
-- 				(
					opposite = replace obj.name strt 3 mrTo				
					oppObj = getNodeByName opposite
					if oppObj == undefined do 
					(
						format ("Couldn't find obj "+(opposite as string)+"\n")
					)
-- 				)
				if oppObj != undefined do
				(
					append mirrorPairs[2] oppObj
					
					format (obj.name+" mirrors to "+oppObj.name+"\n")
				)
			)
		)	

-- 		--now try and ensure the centreline markers are aligned nicely
-- 		sideText = (substring obj.name 12 3)
-- 		--format ("sideText: "+sideText+"\n")
-- 		if sideText != "_L_" then
-- 		(
-- 			if sideText != "_R_" then
-- 			(
-- 				markerParent = markerData[m].boneParent
-- 				if markerParent != undefined do
-- 				(
-- 					format ("Straightening "+obj.name+"\n")
-- 					format ("obj: "+((in coordsys parent obj.position[1]) as string)+"\n")
-- 					format ("parent: "+((in coordsys parent markerParent.position[1]) as string)+"\n")
-- 					(in coordsys parent obj.position[1]) = (in coordsys parent markerParent.position[1])
-- 				)
-- 			)
-- 		)
		

	)
	
	--do the mirroring
	for m = 1 to mirrorPairs[1].count do 
	(
		local sourcePos = in coordsys world mirrorPairs[1][m].position
		local destPos = in coordsys world mirrorPairs[1][m].position
		destPos[1] = destPos[1] * -1
				
		if mirrorPairs[2][m] != undefined do
		(
			--now we need to do the rotations
			mirrorPairs[2][m].rotation = mirrorPairs[1][m].rotation * matrix3 [1,0,0] [0,-1,0] [0,0,-1] [0,0,0] --this will mirror the rotation part across the Y and Z plane
			--now we'll set the position
			in coordsys world mirrorPairs[2][m].position = destPos
			format ("Mirroring "+mirrorPairs[2][m].name+" from "+(in coordsys world mirrorPairs[2][m].position as string)+" to "+(destPos as string)+"\n")
		)
	)
	
	
	
	--now reparent the markers	
	for markerInfo in markerData do 
	(
		local obj = markerInfo.boneObject
		local objPar = markerInfo.boneParent
		
		if objPar != undefined do
		(
			obj.parent = objPar
		)
	)
)	

fn RSTA_mirrorMarker mrFrom mrTo rootObj selectedMarkers = 
(
	mirrorErrorCount = 0
	--first off straighten the centreline and end of limbs
	--this ahs to be doen before the following due to parenting.
	RSTA_straightenMarkerNodes rootObj 
	
	format ("Mirroring "+mrFrom+" to "+mrTo+"\n")	
	
	local markerHierarchyArray = #() --array of all chidlren of root Obj
	
	append markerHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren ***THIS HAS OT BE THE FIRST ITEM IN THE ARRAY
	
 	markerHierarchyArray = RSTA_getAllChildren rootObj arr:#(rootObj) --this will build a list of all the children of rootObj	
	
	local markerData= #() --struct of hierarchy
	
	markerData = RSTA_prepBoneStructobj markerHierarchyArray markerData	
	
	format ("mdc: "+(markerData.count as string)+"\n")
	
	for obj in markerHierarchyArray do 
	(
		obj.parent = undefined
	)	
	
	for marker in selectedMarkers do 
	(
		local sourcePos = in coordsys world marker.position
		local destPos = [(sourcePos[1] * -1), sourcePos[2], sourcePos[3]]
		
		--now we need to find the opposite marker
		
		oppMarkerName = substituteString marker.Name mrFrom mrTo
		oppMarker = getNodeByName oppMarkerName
		
		if oppMarker != undefined then 
		(
			oppMarker.rotation = marker.rotation * matrix3 [1,0,0] [0,-1,0] [0,0,-1] [0,0,0] --this will mirror the rotation part across the Y and Z plane
-- 			oppMarker.rotation = marker.rotation * matrix3 [-1,0,0] [0,1,0] [0,0,-1] [0,0,0] --this will mirror the rotation part across the Y and Z plane

			in coordsys local oppMarker.rotation.Z_Rotation = 180
			
			format ("Mirroring "+oppMarker.name+" from "+(in coordsys world oppMarker.position as string)+" to "+(destPos as string)+"\n")			
			in coordsys world oppMarker.position = destPos			
		)
		else
		(
			format ("Failed to find a node called "+oppMarkerName+"\n")
			mirrorErrorCount = (mirrorErrorCount + 1)
			
		)
	)
	
	--now reparent the markers	
	for markerInfo in markerData do 
	(
		local obj = markerInfo.boneObject
		local objPar = markerInfo.boneParent
		
		if objPar != undefined do
		(
			obj.parent = objPar
		)
	)	
	
	if mirrorErrorCount > 0 then
	(
		messagebox ("We had "+(mirrorErrorCount as string)+" failures to mirror. Please read the listeenr for more info.") beep:true title:"Mirror errors encountered!"
	)
)

fn RSTA_buildMirroredMarkers existingMarkers = 
(
	
	/**
	THIS WILL TAKE THE USER SUPPLIED ARRAY OF MARKERS AND BUILD 
	OPPOSITE VERSIONS IF THEY ARENT ALREADY PRESENT
	**/
	existingSel = selection as array
	
	nodePairing = #(
		#(), --original node
		#(), --new node
		#() --new parent
		)
		
	for itm = 1 to existingMarkers.count do 
	(
		obj = getNodeByName existingMarkers[itm] --obj: $Marker_Muscle_MS_R_UpperArm
		existingName = obj.name --existingName: "Marker_Muscle_MS_R_UpperArm"
		
		parentName = undefined
		
		sideStart = findString existingName "_L_"
		side = 1
		
		if sideStart == undefined then
		(
			sideStart = findString existingName "_R_"
			side = 2
		)
		
		cloneName = undefined
		--format ("obj.Name: "+obj.Name+"\n")
		if sideStart != undefined do  --sideStart: 17
		(
			if side == 1 then
			(
				cloneName = replace existingName sideStart 3 "_R_" -- cloneName: "Marker_Muscle_MS_L_UpperArm"
				existingParent = obj.parent
				parentOk = findString existingParent.name "_L_" --parentOk: 7
				
				if parentOk != undefined then
				(
-- 					parentName = replace existingParent.name sideStart 3 "_R_"
					parentName = substituteString existingParent.name "_L_" "_R_"
					--format ("1"+"\n")
				)
				else
				(
					parentName = existingParent.name
					--format ("2"+"\n")
				)
			)
			else
			(
				cloneName = replace existingName sideStart 3 "_L_"
				existingParent = obj.parent
				parentOk = findString existingParent.name "_R_"

				if parentOk != undefined then
				(
-- 					parentName = replace existingParent.name sideStart 3 "_L_"
					parentName = substituteString existingParent.name "_R_" "_L_"
					--format ("3"+"\n")
				)
				else
				(
					parentName = existingParent.name
					--format ("4"+"\n")
				)			
			)
		)
		
		if cloneName != undefined then
		(
			existingNode = getNodeByName cloneName

			nnl = undefined
			if existingNode == undefined then
			(
				nnl = undefined
				maxOps.cloneNodes obj cloneType:#copy newNodes:&nnl
				select nnl
				nnl[1].name = cloneName
				format ("Generated new "+cloneName+"\n")
			)
			else
			(
				nnl = #()
				append nnl existingNode
				format ("Using existing "+existingNode.name+"\n")
			)
			append nodePairing[1] obj.name
			append nodePairing[2] nnl[1].name
			append nodePairing[3] parentName
		)
		else
		(
			format ("Not cloning "+obj.name+" as this doesnt appear to be a left or right node.\n")
		)
	)
	select existingSel
	
-- 	for ind = 1 to nodePairing[1].count do 
-- 	(
-- 		obj = getNodeByName nodePairing[2][ind]
-- 		parent = getNodeByName nodePairing[3][ind]
-- 		
-- 		obj.parent = parent
-- 		--format ("Parent of "+obj.name+" = "+parent.name+"\n")
-- 	)
	
-- 	rootObj = getNodeByName "Marker_Dummy01"
	rootObj = RSTA_findRootObj "Marker_Dummy"
	
	for ind = 1 to nodePairing[1].count do 
	(
		mrFrom = getNodeByName nodePairing[1][ind]
		mrTo = getNodeByName nodePairing[2][ind]
		
		local sourcePos = in coordsys world mrFrom.position
		local destPos = in coordsys world mrFrom.position
		destPos[1] = destPos[1] * -1
				
		if mrTo != undefined do
		(
			--now we need to do the rotations
			mrTo.rotation = mrFrom.rotation * matrix3 [1,0,0] [0,-1,0] [0,0,-1] [0,0,0] --this will mirror the rotation part across the Y and Z plane
			
			in coordsys local mrTo.rotation.Z_Rotation = 180
			
			--now we'll set the position
			in coordsys world mrTo.position = destPos
			format ("Mirroring "+mrTo.name+" from "+(in coordsys world mrTo.position as string)+" to "+(destPos as string)+"\n")		
		
			obj = getNodeByName nodePairing[2][ind]
			parent = getNodeByName nodePairing[3][ind]
			
			obj.parent = parent
		)			
			
-- 		RSTA_mirrorMarker mrFrom mrTo rootObj 
	)
	
		
)

fn RSTA_ninetyRotAnim = 
(
	/**
	FUNCTION WILL FIND ALL SKEL JOINTS
	AND THEN APPLY SOME 90 DEGREE
	ROTATIONS AS KEYFRAMES FOR SKIN TESTING
	**/
	
	jointArray = #()
	for o in objects do
	(
		if toLower(substring o.name 1 5) == "skel_" do 
		(
			nameLength = o.name.count
			if toLower(substring o.name (nameLength - 3) 4) != "_nub" do
			(
				appendIfUnique jointArray o.name
			)			
		)
	)
	
	animationRange = interval 0 (jointArray.count * 55)
	--------------------------------------------------------------------------------------------------------------------------------------------
	
	frameA = -50
	frameB = -45
	frameC = -40
	
	frameD = -35
	frameE = -30
	frameF = -25
	frameG = -20
	frameH = -15
	frameI = -10
	frameJ = -5
	frameK = 0
	
	for a = 1 to jointArray.count do
	(
		thisJoint = getNodeByName jointArray[a]
		frameA = frameA + 55
		frameB = frameB + 55
		frameC = frameC + 55
		frameD = frameD + 55
		frameE = frameE + 55
		frameF = frameF + 55
		frameG = frameG + 55
		frameH = frameH + 55
		frameI = frameI + 55
		frameJ = frameJ + 55
		frameK = frameK + 55
		--now we need to do a 90 degree rotation on X for frameA etc etc

		sliderTime = 0 --get the rotations in the bind pose
		initX = in coordsys parent thisJoint.rotation.controller[2].X_Rotation
		initY = in coordsys parent thisJoint.rotation.controller[2].Y_Rotation
		initZ = in coordsys parent thisJoint.rotation.controller[2].Z_Rotation
		set animate on
		sliderTime = (frameA - 5) --this sets us a 'bind' pose so everything is zeroed out
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY		
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ
		sliderTime = frameA		
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = (thisJoint.rotation.controller[2].X_Rotation + 90)
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ

		sliderTime = frameB
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY		
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ		
		
		sliderTime = frameC
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = (thisJoint.rotation.controller[2].X_Rotation - 90)
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ
		
		sliderTime = frameD		
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY		
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ
			
		sliderTime = frameE
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = (thisJoint.rotation.controller[2].Y_Rotation + 90)		
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ

		sliderTime = frameF
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY		
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ		
		
		sliderTime = frameG
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = (thisJoint.rotation.controller[2].Y_Rotation - 90)
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ

		sliderTime = frameH
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY		
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ
		
		sliderTime = frameI
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = (thisJoint.rotation.controller[2].Z_Rotation + 90)		
	
		sliderTime = frameJ
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY		
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ
			
		sliderTime = frameK
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = (thisJoint.rotation.controller[2].Z_Rotation - 90)
		
		sliderTime = (frameK + 5) --set everything back to the bind
		in coordsys parent thisJoint.rotation.controller[2].X_Rotation = initX
		in coordsys parent thisJoint.rotation.controller[2].Y_Rotation = initY		
		in coordsys parent thisJoint.rotation.controller[2].Z_Rotation = initZ
		set animate off
	)
	
	--animationRange = interval 0 frameK
)

fn RSTA_createStretchyRig boneDataArray markerHierarchyArray = 
(
	/**
	--function to create a stretchyRig on objects contained in boneDataArray
	**/
	format ("Generating stretchy rig..."+"\n")
	
	--we take the bone, position constrain it to its own marker
	--then we aim constrain it to its child
	max create mode --to deactivate redraw of command panel

-- 	--we need to unlink all the bones otherwise when they try to stretch their children will go nuts
-- 	for boneInfo in boneDataArray do 
-- 	(	
-- 		rootObjName = "Dummy01"
-- 		rootObj = getNodeByName rootObjName
-- 		RSTA_removeExistingHierarchy rootObj		
-- 		
-- 		for obj in markerHierarchyArray do 
-- 		(
-- 			obj.showLinks = true
-- 			maxops.affectchildren = false
-- 		)
-- 	)
	
	rootObjName = "Dummy01"
-- 	rootObj = getNodeByName rootObjName
	rootObj = RSTA_findRootObj "Dummy"
	RSTA_removeExistingHierarchy rootObj		
	
	for obj in markerHierarchyArray do 
	(
		format ("making "+obj.name+" stretchy\n")
		obj.showLinks = true
		maxops.affectchildren = false
	)
)

fn RSTA_buildRigViaFatArray fatSkelData = 
(
	/**
	Function to build skeleton via data parsed from fat skeleton data
	**/	
	
	format ("Running buildRigViaFatArray"+"\n")
		
	for i = 1 to fatSkelData.count do 
	(
		--first off we'll build a marker for each item
		
		local bName = fatSkelData[i].bnName

		local markerName = ("Marker_"+bName)
		
-- 		local marker = Point pos:[0,0,0] name:markerName isSelected:off size:0.1 centermarker:off axistripod:off cross:on Box:off constantscreensize:off drawontop:off wirecolor:(color 0 255 0) 
		local marker = RSTA_buildMarkerObj markerName [0,0,0]
		
		--do i need to add the attrs?
		RSTA_buildMarkerAttributes marker
		
		if fatSkelData[i].bnObType == "Point" do 
		(
			marker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = true
		)
		
		if fatSkelData[i].bnObType == "Dummy" do 
		(
			marker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = true
			--format ("Find a way to set size of dummy points to bounding box\n")
		)		
	)
	
	--now we'll loop through and parent all the markers
	for i = 1 to fatSkelData.count do 
	(
		local bName = fatSkelData[i].bnName
-- 		local bPosX = fatSkelData[i].bnPosX
-- 		local bPosY = fatSkelData[i].bnPosY
-- 		local bPosZ = fatSkelData[i].bnPosZ
-- 	-- 		local bRotX = radToDeg((fatSkelData[i].bnEulerX) as float)
-- 	-- 		local bRotY = radToDeg((fatSkelData[i].bnEulerY) as float)
-- 	-- 		local bRotZ = radToDeg((fatSkelData[i].bnEulerZ) as float)
-- 		local bRotX = ((fatSkelData[i].bnEulerX) as float)
-- 		local bRotY = ((fatSkelData[i].bnEulerY) as float)
-- 		local bRotZ = ((fatSkelData[i].bnEulerZ) as float)		
		local bParentName = undefined
		local bParent = undefined
		local bParentRealName = fatSkelData[i].bnParent
		if fatSkelData[i].bnParent != undefined do
		(
			bParentName = ("Marker_"+fatSkelData[i].bnParent)
			bParent = getNodeByName bParentName
		)
		--format ("bParentName:"+(bParentName as string)+"\n")
		local markerNode = getNodeByName ("Marker_"+bName)
		
		if bParent != undefined then 
		(
			--format ("Parenting "+markerNode.name+" to "+bParent.name+"\n")
			markerNode.parent = bParent
		)	
		else
		(
			format ("Cannot parent "+markerNode.name+" to "+(bParent as string)+"\n")
		)
-- 					
-- 		eAng = eulerAngles bRotX bRotY bRotZ
-- 		quatRot = eAng as quat
-- 		
-- 		in coordsys parent markerNode.rotation = quatRot
-- 			
-- 		in coordsys parent markerNode.position = [bPosX,bPosY,bPosZ]
-- 		
		--FOLLOWING ON FROM USING THE PARGEN PLUGIN IM GOING TO TRY AND JUST SET THE TRANSFORM OF THE JOINT DIRECTLY
		
		markerNode.transform = fatSkelData[i].bnFriendlyTransform
		
		--BECAUSE SKEL FILES DONT CONTAIN NUBS WE HAVE TO GET THE LENGTH OF THE PARENT BONE
		--THEN USE ITS LENGTH TO OFFSET THE NUB NODE THAT DISTANCE FROM THE PARENT
		
		--format ("markerNode: "+markerNode.name+"\n")
		local markerNameLength = markerNode.name.count
		if tolower(substring markerNode.name (markerNameLength - 2) 3) == "nub" do
		(
			--format ("markerNode: "+markerNode.name+" is a nub. Searching for parent to set length via "+bParentRealName+"\n")
			local markerParentLength = 0.05
			for pData = 1 to fatSkelData.count do 
			(
				if fatSkelData[pData].bnName == bParentRealName do 
				(
					if fatSkelData[pData].bnLength != undefined do
					(
						markerParentLength = fatSkelData[pData].bnLength
						
						--format ("Setting "+markerNode.name+" X POsition to "+(markerParentLength as string)+"\n")
					)
				)
			)
			
			markerNode.transform = bParent.transform 
			
			in coordsys parent markerNode.position.controller.X_Position = markerParentLength
		)
		
-- 		in coordsys world markerNode.rotation = quatRot
-- 			
-- 		in coordsys world markerNode.position = [bPosX,bPosY,bPosZ]		
	)
	
	--now we have all the markers made and parented we can make the skeleton via the standard methods.
-- 	local rootObj = getNodeByName "Marker_Dummy01"
	local rootObj = RSTA_findRootObj "Marker_Dummy"
	
	RSTA_generateSkelFromMarkers rootObj
	
	--now we need to now scan through bones and find matches for those in fatSkelData so we can set the bone properties already stored from the fat data
	for i = 1 to fatSkelData.count do 
	(
		--first of we'll look for obType
		--then we know which properties we need to set
		
		local obType = fatSkelData[i].bnObType
		--format ("obType: "+(obType as string)+"\n")
		
		--format ("Setting parameters on "+fatSkelData[i].bnName+"\n")		
		
		if obType == "Bone" do 
		(
			local newBone = getNodeByName fatSkelData[i].bnName
			
			if newBone != undefined do 
			(
				--format ("Setting properties on "+newBone.name+"\n")
				newBone.Width = (fatSkelData[i].bnWidth as float)
				newBone.Height = (fatSkelData[i].bnHeight as float)
				newBone.Taper = (fatSkelData[i].bnTaper as float)
				newBone.length = (fatSkelData[i].bnLength as float)
				newBone.Sidefins = (fatSkelData[i].bnSidefins as booleanClass)
				newBone.Sidefinssize = (fatSkelData[i].bnSidefinssize as float)
				newBone.Sidefinsstarttaper = (fatSkelData[i].bnSidefinsstarttaper as float)
				newBone.Sidefinsendtaper = (fatSkelData[i].bnSidefinsendtaper as float)
				newBone.Frontfin = (fatSkelData[i].bnFrontfin as booleanClass)
				newBone.Frontfinsize = (fatSkelData[i].bnFrontfinsize as float)
				newBone.Frontfinstarttaper = (fatSkelData[i].bnFrontfinstarttaper as float)
				newBone.Frontfinendtaper = (fatSkelData[i].bnFrontfinendtaper as float)
				newBone.Backfin = (fatSkelData[i].bnBackfin as booleanClass)
				newBone.Backfinsize = (fatSkelData[i].bnBackfinsize as float)
				newBone.Backfinstarttaper = (fatSkelData[i].bnBackfinstarttaper as float)
				newBone.Backfinendtaper = (fatSkelData[i].bnBackfinendtaper as float)
				newBone.Genmap = (fatSkelData[i].bnGenmap as booleanClass)
				
				local bnCol = (fatSkelData[i].bnColor)

				--format ("bnCol: "+(bnCol as string)+"\n")

				--newBone.wirecolor = (color bnCol[1] bnCol[2] bnCol[3])
				bnCol = RSTA_ConvertStrToPoint3 bnCol
				newBone.wirecolor = (bnCol as color)
			)
		)
		
		
		if obType == "Dummy" do 
		(
			local newBone = getNodeByName fatSkelData[i].bnName
			
			if newBone != undefined do 
			(
				--format (newBone.name+"\n")
				newVal = RSTA_ConvertStrToPoint3 fatSkelData[i].bnBoxSize
				--newVal = fatSkelData[i].bnBoxSize
				
				newBone.boxSize = (newVal)
				
				local bnCol = RSTA_ConvertStrToPoint3 (fatSkelData[i].bnColor)
				--local bnCol = (fatSkelData[i].bnColor)

				--newBone.wirecolor = (color bnCol[1] bnCol[2] bnCol[3])	
				bnCol = RSTA_ConvertStrToPoint3 bnCol
				newBone.wirecolor = (bnCol as color)		

				--need to set the boundingBox of the Dummy here.
				--bboxData = fatSkelData[i].bnBoundingBox
				bboxData = #(fatSkelData[i].bnBoundingBoxMin,fatSkelData[i].bnBoundingBoxMax)
				
				--format ("cl: "+(cl as string)+"\n")
					--now we need to set the bounding box shit cos dummy objects are fucking rubbish.					
					RSTA_scaleDummytoBoundingBox newBone bboxData
			)			
		)
		
		if obType == "Point" do 
		(
			local newBone = getNodeByName fatSkelData[i].bnName		
			
			if newBone != undefined do 
			(
				newBone.size = (fatSkelData[i].bnSize as float)
				newBone.centerMarker = (fatSkelData[i].bnCenterMarker as booleanClass)
				newBone.axisTripod = (fatSkelData[i].bnAxisTripod as booleanClass)
				newBone.cross = (fatSkelData[i].bnCross as booleanClass)
				newBone.box = (fatSkelData[i].bnBox as booleanClass)
				newBone.constantscreensize = (fatSkelData[i].bnConstantScreenSize as booleanClass)
				newBone.drawontop = (fatSkelData[i].bnDrawOnTop as booleanClass)

				local bnCol = (fatSkelData[i].bnColor)

				--newBone.wirecolor = (color bnCol[1] bnCol[2] bnCol[3])				
				bnCol = RSTA_ConvertStrToPoint3 bnCol
				newBone.wirecolor = (bnCol as color)				
			)			
		)
		
		--now we need to set the dof params.
		local newBone = getNodeByName fatSkelData[i].bnName

		local tfFlagsArray = #(
			(fatSkelData[i].bnDoftX as booleanClass), --tx
			(fatSkelData[i].bnDoftY as booleanClass), --ty
			(fatSkelData[i].bnDoftZ as booleanClass), --tz
			(fatSkelData[i].bnDofrX as booleanClass), --rx
			(fatSkelData[i].bnDofrY as booleanClass), --ry
			(fatSkelData[i].bnDofrZ as booleanClass), --rz
			(fatSkelData[i].bnDofsX as booleanClass), --sx
			(fatSkelData[i].bnDofsY as booleanClass), --sy
			(fatSkelData[i].bnDofsZ as booleanClass) --sz
		)
		
		local flagBitArray = #{}
		
		for i = 1 to tfFlagsArray.count do 
		(
			if tfFlagsArray[i] == true do 
			(
				flagBitArray[i] = true
			)
		)
		
		setTransformLockFlags newBone flagBitArray
		
		--now we need to set the sowlinks properties
		newBone.ShowLinks = fatSkelData[i].bnShowLinks
		newBone.ShowLinksOnly = fatSkelData[i].bnShowLinksOnly
	)
	

)

fn RSTA_BuildBaseMarkers = 
(
	/**
	FUNCTION TO BUILD THE MINIMUM NO OF MARKERS WE NEED
	IE THE DUMMY MOVER AND SKEL_ROOT
	**/
	
		defM = #(
			#(
				"Marker_Dummy01",
				"Marker_mover",
				"Marker_SKEL_ROOT"
			), --itemName
			#(
				[0,0,0],
				[0,0,0],
-- 				[0,0,0.1]
				[0,0,0.0]
				) --creationPos
			)
			
			bName = defM[1][1]
			creationPos = defM[2][1]
-- 			RSTA_buildDummyMover 1 bName creationPos
			marker = RSTA_buildMarkerObj bName creationPos
			RSTA_buildMarkerAttributes marker
			
			bName = defM[1][2]
			creationPos = defM[2][2]
-- 			RSTA_buildDummyMover 2 bName creationPos
			marker = RSTA_buildMarkerObj bName creationPos
			RSTA_buildMarkerAttributes marker
			
			bName = defM[1][3]
			creationPos = defM[2][3]
-- 			RSTA_buildDummyNubObj bname creationPos
			marker = RSTA_buildMarkerObj bName creationPos
			RSTA_buildMarkerAttributes marker
			

-- 		
		for b = defM[1].count to 1 by -1 do 
		(
			--format ("Looking for "+defM[1][b]+"\n")
			thisNode = getNodeByName defM[1][b]
			
			thisPar = undefined
			if b != 1 do 
			(
				thisPar = getNodeByName defM[1][b - 1]
				--format ("thisPar: "+(defM[1][b - 1] as string)+"\n")
			)
			
			if thisPar != undefined do 
			(
				--format ("Parenting "+(thisNode as string)+" to "+(thisPar as string)+"\n")
				thisNode.parent = thisPar
			)
		)	
		
		format ("Base Markers generated.\n")
)

fn RSTA_AdjustMarkerAttrs selectedObjs chk_AlignWithMarkerVal chk_LookAtMeVal chk_AlignToOppositeVal chk_FlipMeVal chk_ForceYForwardVal chk_DontStraightenVal chk_CreateAsPointVal chk_CreateAsDummyVal chk_EnableTransVal chk_EnableRotVal chk_EnableScaleVal= 
(
	/**
	FUNCTION WHICH WILL GLOBALLY SET CUSTOM ATTRIBUTE 
	PARAMETERS ON A SELECTION OF MARKERS
	**/
	
	for obj in selectedObjs do 
	(
		if substring obj.name 1 7 == "Marker_" do 
		(
			if obj.modifiers[#MrSkelAttrs].Custom_Attributes != undefined do
			(				
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = chk_AlignWithMarkerVal	
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = chk_LookAtMeVal
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.AlignToOpposite = chk_AlignToOppositeVal
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = chk_FlipMeVal
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = chk_ForceYForwardVal
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = chk_DontStraightenVal
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = chk_CreateAsPointVal
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = chk_CreateAsDummyVal
				
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = chk_EnableTransVal
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = chk_EnableRotVal
				obj.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = chk_EnableScaleVal
			)
		)
	)
	format ("Marker settings applied."+"\n")
)

fn RSTA_repairMarkers rootObj =
(
	/**
	THIS FUNCTION CAN BE USED TO REGENERATE A SET OF CLEAN MARKERS FROM AN EXISTING SET.
	THIS IS USEFUL SOMETIMES WHEN PEOPLE HAVE GOT ODD TRANSFORMATIONS SOMEWHERE IN THEIR MARKER
	SET WHICH CAN THROW OFF JOINT ORIENTATIONS ETC
	**/
	max create mode
	
	local markerHierarchyArray = #() --array of all chidlren of root Obj
	
-- 	rootObj = getNodeByName "Marker_Dummy01"
	rootObj = RSTA_findRootObj "Marker_Dummy"

	append markerHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren ***THIS HAS OT BE THE FIRST ITEM IN THE ARRAY

	markerHierarchyArray = RSTA_getAllChildren rootObj arr:#(rootObj) --this will build a list of all the children of rootObj

	goodMarkerArray = #()
	
	for badMarker in markerHierarchyArray do
	(
		bName = badMarker.name
		badMarker.name = ("BAD_"+bName)

		maxOps.cloneNodes badMarker cloneType:#copy newNodes:&nnl
		select nnl		
		$.name = bName
		
		$.parent = undefined
		$.transform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
		
		append goodMarkerArray $
	)
	
	for obj in goodMarkerArray do 
	(
		badMarker = getNodeByName ("BAD_"+obj.name)
		badMarkerParent = badMarker.parent
		
		obj.position = badMarker.position
	)

	for obj in goodMarkerArray do 
	(
		badMarker = getNodeByName ("BAD_"+obj.name)
		badMarkerParent = badMarker.parent
		if badMarkerParent != undefined then
		(
			goodMarkerParent = getNodeByName (substring badMarkerParent.name 5 -1)
			
			if goodMarkerParent != undefined then
			(
				obj.parent = goodMarkerParent
			)
			else
			(
				format ("Couldn't parent "+obj.name+": "+(substring badMarkerParent.name 5 -1)+" not found\n")
			)
		)
		else
		(
			format ("BadMarkerParent for "+badMarker.name+" not found\n")
		)
	)	
	
	--now we have repositioned, we need to guess what paramaters these good markers need
	
	for obj in goodMarkerArray do 
	(
		deleteModifier obj 1
		
		RSTA_buildMarkerAttributes obj		
		
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = false	
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = true
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.AlignToOpposite = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = true
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = false
		obj.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = false
		
		sideNode = false
		sideText = #(
			"_L_",
			"_R_"
			)
		
		for side in sideText do 
		(
			if (substring obj.name 12 3) == side then
			(
				if obj.parent != undefined do 
				(
					if (substring obj.parent.name 12 3) != side do 
					(
						sideNode = true
					)
				)
			)
		)
		
		if sideNode == true do 
		(
			format ("Turning off LookAtMe on "+obj.name+"\n")
			obj.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = false
		)
	)
	
	--ok theyre now reposition so eventually we can delete the badMarkers
	delete markerHierarchyArray	
	
	format ("Markers repaired!\n")
)



fn RSTA_createMarkerAtFaceCentre thisLclObj faceNo boneName isFace alignToNormal createAsBone buildOneBone rigType markerSize buildPerElem skinElements = 
(
	local elementData = undefined
	
	testValueBuildAsProp = undefined
	
	fn rsta_getelements obj =
	(
		try
		(
			noFaces = obj.numfaces
			eles=#()
			done=#()
			for i= 1 to noFaces do
			(
				if (finditem done i) == 0 then
				(
					case (classof obj.baseObject) of
					(
						editable_mesh:(faces=(meshop.getElementsUsingFace obj.baseObject #(i)) as array)
						editable_poly:(faces=(polyop.getElementsUsingFace obj.baseObject #(i)) as array)
					)
					append eles faces
					join done faces
				)
			)
		)
		catch(eles=undefined)
		
		if eles == undefined do 
		(
			format ("Element search failed on "+(obj as string)+"\n")
		)
		return eles
	)	
	
	lclRigRoot = undefined
	
	
	if rigType == 1 then --we need to look for Marker_Dummy01 as its a character rig
	(
		lclRigRoot = getNodeByName "Marker_SKEL_ROOT"
		
		if lclRigRoot == undefined do 
		(
			RSTA_BuildBaseMarkers()
			
			lclRigRoot = getNodeByName "Marker_SKEL_ROOT"
		)
	)
	else 
	(
		if rigType == 2 then --its a prop rig we're looking for
		(
			--we need to get root node via prop naming convention
			lclRigRoot = getNodeByName ("Marker_Main_"+thisLclObj.name+"_P_S")
			if lclRigRoot == undefined do 
			(
				RSTA_buildPropRoot thisLclObj true true
				lclRigRoot = getNodeByName ("Marker_Main_"+thisLclObj.name+"_P_S")
			)	

			format ("lclRigRoot: "+(lclRigRoot as string)+"\n")
-- 			messagebox ("building as prop. lclRigRoot: "+(lclRigRoot as string)+"\n")
			
-- 			break()
		)
	)
-- 				
	fn rsta_getNormalFromEpolyVert thisLclObj vert =
	(
		local vertFaces = polyOp.getFacesUsingVert thisLclObj vert
		local tNormal = [0,0,0]; for i in vertFaces do tNormal += polyOp.getFaceNormal thisLclObj i
		tNormal / vertFaces.numberSet
		
		return normalize (tNormal)
	)
	
	if buildPerElem == true then
	(
		maxOps.cloneNodes thisLclObj cloneType:#copy newNodes:&nnl
		select nnl

		$.name = "tmpElementObject"
		
		elemObj = getNodeByName "tmpElementObject"
		elementData = rsta_getelements elemObj
		convertToPoly elemObj
		
		if elementData != undefined then
		(
			for ele = 1 to elementData.count do 
			(			
				polyOp.detachFaces elemObj (elementData[ele] as bitArray) delete:false asNode:true name:(elemObj.name+"_ELEMENTNODE")

				local newNode = getNodeByName (elemObj.name+"_ELEMENTNODE")
				select newNode
							
				convertToMesh newNode
				
				local newMarker = RSTA_buildMarkerObj (boneName+"_"+(ele as string)) newNode.center
					
				RSTA_buildMarkerAttributes newMarker
					
				local CreateAsPointValue = true
				if createAsBone == true then 
				(
					CreateAsPointValue = false
					
					markerNub = point size:(markerSize/10) 
					
					markerNub.parent = newMarker
					
					markerNub.transform = newMarker.transform
					
					in coordsys parent markerNub.position = [markerSize,0,0]
						
					markerNub.name = (newMarker.name+"_NUB")
					
					RSTA_buildMarkerAttributes markerNub
					
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = true
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.alignToOpposite = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = true		
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = true
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = false				
				)
				else
				(				
				)
				
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = true
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = (false)
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.alignToOpposite = false
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = true			
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = CreateAsPointValue 
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = false
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = true
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = false
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = false	

				newMarker.parent = lclRigRoot
				
				delete newNode		
			)
		)
		else
		(
			format ("Unable to continue due to element search failure.\n")
			messagebox ("Unable to continue due to element search failure.")
			break()
		)
		delete elemObj
	)
	else
	(
		if buildOneBone == true then
		(		
			local nodesToDeleteB = #() --used to store the ancillary objects we make to make the transormations easier to visualize which we can later delete
			local pointPos = undefined
			local theNormal = undefined		
			
			if isFace == true then
			(		
				--need to loop thru the faceNo array then we can get the average position and the average normal
				local lcl_pointpos = #()
				local lcl_theNormal = #()
				
				for f = 1 to faceNo.count do 
				(
					if classof thisLclObj == Editable_Poly then
					(
						local l_pointPos = polyOp.getFaceCenter thisLclObj faceNo[f]
						local l_theNormal = polyop.getFaceNormal thisLclObj faceNo[f]
						
						append lcl_pointpos l_pointpos
						append lcl_theNormal l_theNormal
					)
					else
					(
						if classOf thisLclObj == Editable_Mesh then
						(
							local l_pointPos = meshop.getFaceCenter thisLclObj faceNo[f]
							local l_theNormal = getFaceNormal thisLclObj faceNo[f]
							
							append lcl_pointpos l_pointpos
							append lcl_theNormal l_theNormal					
						)
					)
				)
				
				pointPos = 0
				thenormal = [0,0,0]
				for f = 1 to lcl_Pointpos.count do 
				(
					pointPos = pointpos + lcl_Pointpos[f] 
					theNormal = theNormal + lcl_theNormal[f]
				)
				
				pointpos = pointpos / lcl_Pointpos.count
				
				theNormal[1] = (theNormal[1] / lcl_theNormal.count)
				theNormal[2] = (theNormal[2] / lcl_theNormal.count)
				theNormal[3] = (theNormal[3] / lcl_theNormal.count)
			)
			else
			(
				--ok its a vertex
				local lcl_pointpos = #()
				local lcl_theNormal = #()
				
				for f = 1 to faceNo.count do 
				(
					if classof thisLclObj == Editable_Poly then
					(
						local l_pointPos = polyop.getVert thisLclObj faceNo[f]
						local l_theNormal = rsta_getNormalFromEpolyVert thisLclObj faceNo[f]
						
						append lcl_pointpos l_pointpos
						append lcl_theNormal l_theNormal
					)
					else
					(
						if classOf thisLclObj == Editable_Mesh then
						(
							local l_pointPos = getVert thisLclObj faceNo[f]
							local l_theNormal = getNormal thisLclObj faceNo[f]
							
							append lcl_pointpos l_pointpos
							append lcl_theNormal l_theNormal					
						)
					)
				)
				
				pointPos = 0
				thenormal = [0,0,0]
				for f = 1 to lcl_Pointpos.count do 
				(
					pointPos = pointpos + lcl_Pointpos[f] 
					theNormal = theNormal + lcl_theNormal[f]
				)
				
				pointpos = pointpos / lcl_Pointpos.count
				
				theNormal[1] = (theNormal[1] / lcl_theNormal.count)
				theNormal[2] = (theNormal[2] / lcl_theNormal.count)
				theNormal[3] = (theNormal[3] / lcl_theNormal.count)
			)	

			if alignToNormal != true do 
			(
				theNormal = ([0,1,0] - [0,0,0])
				
				format ("alignToNormal was false. Making normal vertical.")
			)
				
			centreNodeTransform = matrixFromNormal theNormal
			
			centreNode = point pos:pointPos name:"centreNode"
			append nodesToDeleteB centreNode
			centreNode.transform = centreNodeTransform
			centreNode.position = pointPos --reset the position back to the centre
			centreNodeChild = point name:"centreNodeChild"
			append nodesToDeleteB centreNodeChild
			centreNodeChild.transform = centreNode.transform
			centreNodeChild.parent = centreNode
			in coordsys parent centreNodeChild.position = [0,0,1]
			
			local down = getNodeByName ("down")
			if down == undefined do 
			(
				down = point name:("down")
			)	
			append nodesToDeleteB down
			--1) CREATE A NODE THAT IS OFFSET FROM ORIGIN AT PARENTS X POSITION AND ZERO IN OTHERS
			down.position = [0,0,0]
			down.position = [centreNode.position[1],0,0]				
			--2) GET WORLD OFFSET CHILD POSITION BY SUBTRACTING THE POSITION OF THE DOWN NODE FROM THE PARENT POSITION
			local childPos 	= normalize (centreNodeChild.position - down.position)	
			--3) GET THE PARENT POSITION RELATIVE TO WORLD BY ALSO SUBTRACTING DOWN FROM THE PARENT POSITION
			local parentPos = normalize (centreNode.position - down.position)
			--4) GET THE X VECTOR BY NORMALIZING THE DIFFERENCE OF  PARENTPOS FROM CHILDPOS
			local xVect 	= normalize ( (centreNodeChild.position - down.position) - (centreNode.position - down.position)) --vector along length of bone
				
			--5) GET THE Z VECTOR BY DOING A CROSS PRODUCT OF CHILDPOS AND PARENTPOS 
			--(IE THE NORMAL FROM THE PLANE OF THE PARENTPOS, CHILDPOS AND THE ORIGIN)
			local zVect 	= normalize ( cross childPos parentPos ) --vector out to sides	
			--6)GET THE YVECTOR BY DOING A CROSS PRODUCT OF ZVECT AND XVECT
			--IE THE NORMAL OF THE PLANE COMPRISED FROM ZVECT XVECT AND ORIGIN
			local yVect = normalize ( cross zVect xVect   ) --vector above/below bone
				
			--7) GET THE Z VECTOR AGAIN BY DOING A CROSS PRODUCT OF XVECTOR ND YECTOR 
			-- IE THE NORMAL OF THE PLANE MADE BY XVECT YVECT AND ORIGIN
			-- THIS HAS TO BE DONE TO REMOVE ANY TWIST WHICH MAY HAVE BEEN INTRODUCED BY EARLIER CHANGES TO YVECT
			zVect = (cross xVect yVect ) --redo this again to remove any squint introduced by the opposite node 		
			
			xVectNode = getNodeByName ("xVect")
			if xVectNode == undefined do 
			(
				xVectNode = point name:("xVect")
			)
			append nodesToDeleteB xVectNode
			
			yVectNode = getNodeByName ("yVect")
			if yVectNode == undefined do 
			(
				yVectNode = point name:("yVect")
			)
			append nodesToDeleteB yVectNode
			
			zVectNode = getNodeByName ("zVect")
			if zVectNode == undefined do 
			(
				zVectNode = point name:("zVect")
			)	
			append nodesToDeleteB zVectNode
			
			xVectNode.position = xVect
			yVectNode.position = -yVect
			zVectNode.position = zVect
			
			zaxis = [0,-1,0]
			
			newBone = BoneSys.createBone [0,0,0] [1,0,0] zaxis
				
			newBone.length = distance xVect down.position

			newBone.name = (boneName+"_bone")
			
			newBone.position = pointPos
			newBone.transform = matrix3 xVectNode.position yVectNode.position -zVectNode.position centreNode.position	
			
			newMarker = RSTA_buildMarkerObj boneName pointPos
			newMarker.transform = newBone.transform				
			RSTA_buildMarkerAttributes newMarker
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = (alignToNormal as booleanClass)
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = (false)
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.alignToOpposite = false
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = true
			
			local CreateAsPointValue = true
			if createAsBone == true then 
			(
				CreateAsPointValue = false
				
				markerNub = point size:(markerSize/10) 
				
				markerNub.parent = newMarker
				
				markerNub.transform = newMarker.transform
				
				in coordsys parent markerNub.position = [markerSize,0,0]
					
				markerNub.name = (newMarker.name+"_NUB")
				
				RSTA_buildMarkerAttributes markerNub
				
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = true
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.alignToOpposite = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = true		
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = true
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = false				
			)
			else
			(				
			)
			
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = CreateAsPointValue 
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = false
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = true
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = false
			newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = false
			newMarker.parent = lclRigRoot
			
			delete newBone
						
			delete nodesToDeleteB
		)
		else
		(
			--ok we need to build a bone per selected item
			
			for fNo = 1 to FaceNo.count do 
			(
				local nodesToDeleteB = #() --used to store the ancillary thisLclObjects we make to make the transormations easier to visualize which we can later delete
				local pointPos = undefined
				local theNormal = undefined			
				
				local thisBoneName = (boneName+"_"+(fNo as string))
				
				local indivFaceNo = #(FaceNo[fNo] )
							
				if isFace == true then
				(		
					--need to loop thru the faceNo array then we can get the average position and the average normal
					
					local lcl_pointpos = #()
					local lcl_theNormal = #()
					
					for f = 1 to indivFaceNo.count do 
					(
						if classof thisLclObj == Editable_Poly then
						(
							local l_pointPos = polyOp.getFaceCenter thisLclObj indivFaceNo[f]
							local l_theNormal = polyop.getFaceNormal thisLclObj indivFaceNo[f]
							
							append lcl_pointpos l_pointpos
							append lcl_theNormal l_theNormal
						)
						else
						(
							if classOf thisLclObj == Editable_Mesh then
							(
								local l_pointPos = meshop.getFaceCenter thisLclObj indivFaceNo[f]
								local l_theNormal = getFaceNormal thisLclObj indivFaceNo[f]
								
								append lcl_pointpos l_pointpos
								append lcl_theNormal l_theNormal					
							)
						)
					)
					
					pointPos = 0
					thenormal = [0,0,0]
					for f = 1 to lcl_Pointpos.count do 
					(
						pointPos = pointpos + lcl_Pointpos[f] 
						theNormal = theNormal + lcl_theNormal[f]
					)
					
					pointpos = pointpos / lcl_Pointpos.count
					
					theNormal[1] = (theNormal[1] / lcl_theNormal.count)
					theNormal[2] = (theNormal[2] / lcl_theNormal.count)
					theNormal[3] = (theNormal[3] / lcl_theNormal.count)
				)
				else
				(
					--ok its a vertex
					local lcl_pointpos = #()
					local lcl_theNormal = #()
					
					for f = 1 to indivFaceNo.count do 
					(
						if classof thisLclObj == Editable_Poly then
						(
							local l_pointPos = polyop.getVert thisLclObj indivFaceNo[f]
							local l_theNormal = rsta_getNormalFromEpolyVert thisLclObj indivFaceNo[f]
							
							append lcl_pointpos l_pointpos
							append lcl_theNormal l_theNormal
						)
						else
						(
							if classOf thisLclObj == Editable_Mesh then
							(
								local l_pointPos = getVert thisLclObj indivFaceNo[f]
								local l_theNormal = getNormal thisLclObj indivFaceNo[f]
								
								append lcl_pointpos l_pointpos
								append lcl_theNormal l_theNormal					
							)
						)
					)
					
					pointPos = 0
					thenormal = [0,0,0]
					for f = 1 to lcl_Pointpos.count do 
					(
						pointPos = pointpos + lcl_Pointpos[f] 
						theNormal = theNormal + lcl_theNormal[f]
					)
					
					pointpos = pointpos / lcl_Pointpos.count
					
					theNormal[1] = (theNormal[1] / lcl_theNormal.count)
					theNormal[2] = (theNormal[2] / lcl_theNormal.count)
					theNormal[3] = (theNormal[3] / lcl_theNormal.count)
				)			
				
				if alignToNormal != true do 
				(
					theNormal = ([0,1,0] - [0,0,0])
					
					format ("alignToNormal was false. Making normal vertical.")
				)				
				
				centreNodeTransform = matrixFromNormal theNormal
				
				centreNode = point pos:pointPos name:"centreNode"
				append nodesToDeleteB centreNode
				centreNode.transform = centreNodeTransform
				centreNode.position = pointPos --reset the position back to the centre
				centreNodeChild = point name:"centreNodeChild"
				append nodesToDeleteB centreNodeChild
				centreNodeChild.transform = centreNode.transform
				centreNodeChild.parent = centreNode
				in coordsys parent centreNodeChild.position = [0,0,1]
				
				local down = getNodeByName ("down")
				if down == undefined do 
				(
					down = point name:("down")
				)	
				append nodesToDeleteB down
				--1) CREATE A NODE THAT IS OFFSET FROM ORIGIN AT PARENTS X POSITION AND ZERO IN OTHERS
				down.position = [0,0,0]
				down.position = [centreNode.position[1],0,0]
				
				--2) GET WORLD OFFSET CHILD POSITION BY SUBTRACTING THE POSITION OF THE DOWN NODE FROM THE PARENT POSITION
				local childPos 	= normalize (centreNodeChild.position - down.position)	
				
				--3) GET THE PARENT POSITION RELATIVE TO WORLD BY ALSO SUBTRACTING DOWN FROM THE PARENT POSITION
				local parentPos = normalize (centreNode.position - down.position)
				
				--4) GET THE X VECTOR BY NORMALIZING THE DIFFERENCE OF  PARENTPOS FROM CHILDPOS
				local xVect 	= normalize ( (centreNodeChild.position - down.position) - (centreNode.position - down.position)) --vector along length of bone
					
				--5) GET THE Z VECTOR BY DOING A CROSS PRODUCT OF CHILDPOS AND PARENTPOS 
				--(IE THE NORMAL FROM THE PLANE OF THE PARENTPOS, CHILDPOS AND THE ORIGIN)
				local zVect 	= normalize ( cross childPos parentPos ) --vector out to sides	
					
				--6)GET THE YVECTOR BY DOING A CROSS PRODUCT OF ZVECT AND XVECT
				--IE THE NORMAL OF THE PLANE COMPRISED FROM ZVECT XVECT AND ORIGIN
				local yVect = normalize ( cross zVect xVect   ) --vector above/below bone
					
				--7) GET THE Z VECTOR AGAIN BY DOING A CROSS PRODUCT OF XVECTOR ND YECTOR 
				-- IE THE NORMAL OF THE PLANE MADE BY XVECT YVECT AND ORIGIN
				-- THIS HAS TO BE DONE TO REMOVE ANY TWIST WHICH MAY HAVE BEEN INTRODUCED BY EARLIER CHANGES TO YVECT
				zVect = (cross xVect yVect ) --redo this again to remove any squint introduced by the opposite node 		
				
				xVectNode = getNodeByName ("xVect")
				if xVectNode == undefined do 
				(
					xVectNode = point name:("xVect")
				)
				append nodesToDeleteB xVectNode
				
				yVectNode = getNodeByName ("yVect")
				if yVectNode == undefined do 
				(
					yVectNode = point name:("yVect")
				)
				append nodesToDeleteB yVectNode
				
				zVectNode = getNodeByName ("zVect")
				if zVectNode == undefined do 
				(
					zVectNode = point name:("zVect")
				)	
				append nodesToDeleteB zVectNode
				
				xVectNode.position = xVect
				
				yVectNode.position = -yVect
				
				zVectNode.position = zVect
				
				zaxis = [0,-1,0]
				
				local newBone = BoneSys.createBone [0,0,0] [1,0,0] zaxis
					
				newBone.length = distance xVect down.position				
				
				newBone.name = (thisBoneName+"_Bone")
				
				newBone.position = pointPos
				
				newBone.transform = matrix3 xVectNode.position yVectNode.position -zVectNode.position centreNode.position	
							
				newMarker = RSTA_buildMarkerObj thisBoneName pointPos
				newMarker.transform = newBone.transform
							
				RSTA_buildMarkerAttributes newMarker
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = (alignToNormal as booleanClass)
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = (false)
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.alignToOpposite = false
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = true
				
				local CreateAsPointValue = true
				if createAsBone == true then 
				(
					CreateAsPointValue = false
					
					markerNub = point size:(markerSize/10) 
					
					markerNub.parent = newMarker
					
					markerNub.transform = newMarker.transform
					in coordsys parent markerNub.position = [markerSize,0,0]
						
					markerNub.name = (newMarker.name+"_NUB")			

					RSTA_buildMarkerAttributes markerNub
					
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = true
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.alignToOpposite = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = true		
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = true
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = false
					markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = false						
				)
				else
				(					
				)				
								
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = CreateAsPointValue 
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = false
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = true
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = false
				newMarker.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = false
				
				newMarker.parent = lclRigRoot
					
				delete newBone				
					
				delete nodesToDeleteB		
			)
		)
	)

	if buildPerElem == true do
	(
		--break()
		
		if skinElements == true do 
		( 
			--ok first off we need to build the rig
			local rootObj = undefined
			local rigMainNode = undefined
			
			if rigType == 1 then
			(
				rootObj = RSTA_findRootObj "Marker_Dummy"
			)
			else
			(
				testValueBuildAsProp = true
				
-- 				rootObj = getNodeByName ("Marker_Main_"+thisLclObj.name+"_P_S")
				rigMainNode = getNodeByName ("Marker_Dummy_"+thisLclObj.name+"_P_S")
				rootObj = getNodeByName ("Marker_Main_"+thisLclObj.name+"_P_S")
			)
			
			--local rootObj = lclRigRoot
			
			if rigType == 1 then
			(
				RSTA_generateSkelFromMarkers rootObj
			)
			else
			(
				RSTA_generateSkelFromMarkers rigMainNode
			)
			
			local foundSkin = false
			for m = thisLclObj.modifiers.count to 1 by -1 do
			(
				if classof thisLclObj.modifiers[m] == Skin() do
				(
					foundSkin = true
					
					deleteModifier thisLclObj m
				)
			)
			
			
			convertToPoly thisLclObj 
			
			addModifier thisLclObj (Skin ())
			
			select thisLclObj
			SetCommandPanelTaskMode mode:#modify
			modPanel.setCurrentObject $.modifiers[#Skin]
			
			local skinMod = thisLclObj.modifiers[#Skin]
			
			skeletalRootObj = getNodeByName (substring rootObj.name 8 -1)
				
			if skeletalRootObj == undefined then
			(
				format ("Couldn't find "+(substring rootObj.name 8 -1)+"\n")
			)
			else
			(
				try(
				skinOps.addbone skinMod skeletalRootObj 1)catch(format "Failed to add "+(skeletalRootObj as string)+" to skin modifier.\n")
			)

			if rigType == 2 then
			(
				realRoot = getNodeByName (substring ("Marker_Root_"+thisLclObj.name+"_P_S") 8 -1)
				
				if realRoot != undefined do
				(
					format "Adding realRoot.\n"
					skinOps.addbone skinMod realRoot 1		
				)
			)
			
			for ele = 1 to elementData.count do
			(				
				local faceList = elementData[ele]
				
				local vertList = #()
				
				for face in facelist do 
				(
					thisVert = polyop.getFaceVerts thisLclObj face
					
					for vert in thisVert do 
					(
						appendIfUnique vertList vert
					)
				)
				
				boneToAdd = getNodeByName ((substring boneName 8 -1)+"_"+(ele as string))
				
				if boneToAdd != undefined then
				(
					local initialBones = skinOps.GetNumberBones skinMod 
						
					skinOps.addbone skinMod boneToAdd 1
					
					local boneIndex = (initialBones + 1)
					
					for vert in vertList do 
					(						
						skinOps.SetVertexWeights skinMod vert boneIndex 1.0
					)				
				)
				else
				(
					format ("Couldn't find "+(boneName+"_"+(ele as string))+"\n")
				)
			)		
		)
	)
)


fn RSTA_prepDataForCreateMarkerAtFaceCentre boneName alignToNormal buildAsBone buildOneBone rigType markerSize buildPerElem skinElements = 
(	
	boneName = ("Marker_"+boneName)
	
	if selection.count == 1 then
	(
		foundSkin = false
		
		for m = $.modifiers.count to 1 by -1 do 
		(
			if classof $.modifiers[m] == Skin() do
			(
				foundSkin = true
				
				deleteModifier thisLclObj m
			)			
		)
		
		if (classof $.baseObject == Editable_Poly ) or (classof $.baseObject == Editable_Mesh ) do
		(
			local thisLclObj = $
			local faceNo = undefined
			local isFace = undefined
			local elementData = undefined
			
			format ("It's a "+(classof $.baseObject as string)+"\n")
			
			if buildPerElem == false then
			(
				if subObjectLevel == 1 then
				(
					isFace = false
					
					faceNo = getVertSelection thisLclObj as array
					
					format ("Building via vert\n"+"via "+(faceNo.count as string)+" verts.\n")
				)
				else
				(
					messagebox "Please make a sub object selection and try again!"
				)
				
				if classof thisLclObj.baseObject == Editable_Poly then
				(
					if subObjectLevel == 4 then
					(
						isFace = true
						
						faceNo = getFaceSelection thisLclObj as array
						
						format ("Building via face\n"+"via "+(faceNo.count as string)+" faces.\n")
					)
				)
				
				if classof thisLclObj.baseObject == Editable_Mesh then
				(
					if subObjectLevel == 3 then
					(
						isFace = true
						
						faceNo = getFaceSelection thisLclObj as array
						
						format ("Building via face\n"+"via "+(faceNo.count as string)+" faces.\n")
					)
					
					if subObjectLevel == 4 then
					(
						isFace = true
						
						faceNo = getFaceSelection thisLclObj as array
						
						format ("Building via face\n"+"via "+(faceNo.count as string)+" faces.\n")
					)			
				)	
			)
			else
			(
				alignToNormal = false
				faceNo = 1
				isFace = false
			)
						
			
			if alignToNormal != undefined do
			(
				
				if alignToNormal == true then
				(
					format "Aligning to normal.\n"
				)
				else
				(
					format "Not aligning to normal.\n"
				)
				
				format ("\n===================================================================\n")
				format ("thisLclObj: "+(thisLclObj as string)+"\n")
				format ("faceNo: "+(faceNo as string)+"\n")
				format ("boneName: "+(boneName as string)+"\n")
				format ("isFace: "+(isFace as string)+"\n")
				format ("alignToNormal: "+(alignToNormal as string)+"\n")

				format ("buildAsBone: "+(buildAsBone as string)+"\n")
				format ("buildOneBone: "+(buildOneBone as string)+"\n")
				format ("rigType: "+(rigType as string)+"\n")
				format ("markerSize: "+(markerSize as string)+"\n")
				format ("buildPerElem: "+(buildPerElem as string)+"\n")
				format ("skinElements: "+(skinElements as string)+"\n")
				format ("===================================================================\n\n")
				
				if faceNo != undefined then
				(
					if boneName != undefined then
					(
						if isFace != undefined then
						(
							RSTA_createMarkerAtFaceCentre thisLclObj faceNo boneName isFace alignToNormal buildAsBone buildOneBone rigType markerSize buildPerElem skinElements
							
						)
					)
				)
				
			)
		)
	)
	else
	(
		format ("Please pick only 1 thisLclObject.\n")
		messagebox ("Please pick only 1 thisLclObject.\n")
	)
)


fn rsta_BuildBoneChainFromSpline splineObj = 
(
	--first off need to se if there is a rig root system and if not then make one
	local dummyObj = getNodeByName "Marker_Dummy01"
-- 	local rootObj = undefined
	
	if dummyObj == undefined then
	(
		--make the system
		RSTA_BuildBaseMarkers()		
	)
	
	local rootObj = getNodeByName "Marker_SKEL_ROOT"
	
-- 	new_z = $.pos.z
	for s = 1 to (numSplines splineObj) do
	(
		for k = 1 to (numKnots splineObj s) do
		(
			knt = getKnotPoint splineObj s k
			
			format ((s as string)+"_"+(k as string)+" "+(knt as string)+"\n")			
			local knotPoint = RSTA_buildMarkerObj ("Marker_"+splineObj.name+"_Knot_"+(s as string)+"_"+(k as string)) knt
			
			RSTA_buildMarkerAttributes knotPoint
			
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = false
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = true
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.alignToOpposite = false
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = true		
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = false
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = false
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = false
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = false
			knotPoint.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = false					
				
			if splineObj.parent == undefined then
			(
				format ("Attempting to parent "+knotPoint.name+" to "+(rootObj as string)+"\n")
				knotPoint.parent = rootObj
			)
			else
			(
				knotPoint.parent = splineObj.parent
			)
			
			rootObj = knotPoint
			
			if k == (numKnots splineObj s) then
			(
				--ok we need to make a nub
				markerNub = point size:(1/10) 
					
				markerNub.parent = knotPoint
				
				markerNub.transform = knotPoint.transform
				in coordsys parent markerNub.position = [0.1,0,0]
					
				markerNub.name = (knotPoint.name+"_NUB")			

				RSTA_buildMarkerAttributes markerNub
				
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.AlignWithMarker = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.LookAtMe = true
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.alignToOpposite = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.FlipMe = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.ForceYForward = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = true		
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsPoint = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.CreateAsDummy = true
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableTrans = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableRot = false
				markerNub.modifiers[#MrSkelAttrs].Custom_Attributes.EnableScale = false										
				
				markerNub.parent = knotPoint
				
				rootObj = getNodeByName "Marker_SKEL_ROOT"
			)
				
		)--end k loop
	)--end s loop
)

fn mirrorMarkerAttribute sourceSide = 
(
	fn mirrorMarkerAttributeData fromMarker toMarker = 
	(
		--easiest way to do this is to just copy the attrs from the fromMarker and pasting onto the toMarker
		--doing it this way means we dont have to factor in any later changes to marker attr names etc
		
-- 		sourceMod = undefined
		sourceModArray = #()
		
		for m = 1 to fromMarker.modifiers.count do
		(
			if classof fromMarker.modifiers[m] == EmptyModifier do
			(
				sourceMod = copy fromMarker.modifiers[m]
				
				append sourceModArray sourceMod
			)		
		)
		
		for m = toMarker.modifiers.count to 1 by -1 do
		(
			if classof toMarker.modifiers[m] == EmptyModifier do
			(
				deleteModifier toMarker m
			)
		)
		
		for sourceMod in sourceModArray do
		(
			addModifier toMarker sourceMod
		)
	)	
	
	leftMarkers = #()
	rightMarkers = #()
	
	for obj in objects do 
	(
		if classof obj == Point do 
		(
			if (substring obj.name 1 7) == "Marker_" do 
			(
				isL = findstring obj.name "_L_"
				
				if isL != undefined then
				(
					append leftMarkers obj
				)
				isR = findstring obj.name "_R_"
				
				if isR != undefined do
				(
					append rightMarkers obj
				)
			)
		)
	)
	
	if sourceSide == "L" then
	(
		for leftObj in leftMarkers do
		(
			rightName = (substituteString leftObj.name "_L_" "_R_")
			rightObj = getNodeByName rightName
			
			mirrorMarkerAttributeData leftObj rightObj
		)
	)
	else
	(
		for rightObj in rightMarkers do
		(
			leftName = (substituteString rightObj.name "_R_" "_L_")
			leftObj = getNodeByName leftName
			
			mirrorMarkerAttributeData rightObj leftObj
		)
	)
)

fn rsta_findParent obj arrayToUse = 
(
	obToUse = obj

	appendIfUnique arrayToUse obToUse
	
	if obToUse.parent != undefined do 
	(
		obToUse = obToUse.parent
		rsta_findParent obToUse arrayToUse 
	)
	return arrayToUse
)

fn rsta_saveMarkerSubset sela rootObj markerFileName = 
(
	local markerArray = #()
	append markerArray rootObj
	
	for obj in sela do 
	(
-- 		appendIfUnique markerArray obj
		markerArray = rsta_findParent obj markerArray
		
	)
	
	format ("markerArray:\n")
	
	for obj in markerArray do 
	(
		format (obj.name+"\n")
	)
	
	RSTA_saveMarkerFile rootObj markerFileName markerArray
)