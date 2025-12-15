clearListener()

escapeEnable = true

filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()

theProjectConfig = RsConfigGetProjBinConfigDir()

toolsRoot = RsConfigGetToolsRootDir()

-- filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_North\\character\\Includes\\FN_Rigging.ms")	
filein (theWildWest + "script/3dsMax/_config_files/Wildwest_header.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_Rigging.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_UI.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_debug.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_Rigging.ms")

-- filein (theWildWest + "script/3dsMax/Characters/Rigging/deltaMushSkinning/deltaMushSetup.ms")

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

debugRay = rsta_debug_visual()

-- cylMeshFile = (theWildWest + "script/3dsMax/Characters/Rigging/deltaMushSkinning/cylVolumes.max")
volNodeFile_M = (theWildWest + "script/3dsMax/Characters/Rigging/deltaMushSkinning/geoCYL_Male.max")
volNodeFile_F = (theWildWest + "script/3dsMax/Characters/Rigging/deltaMushSkinning/geoCYL_Female.max")
     
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

fn RSTA_getUiPosFile = 
(
	--THIS HAS TO BE DECLARED FROM  WITHIN THIS SCRIPT 
	
	uiPosFile = ((getThisScriptFilename()))
-- 	format (uiPosFile+"\n")

	filePath = filterString uiPosFile "."
		
	uiPosFile = (filePath[1]+"_UIPOSFILE.TXT")
		
	format ("final "+uiPosFile+"\n")
		
	return uiPosFile
)

fn RSTA_input_DM_BonesData geo input_name = 
(
	/**
	FUNCTION TO SAVE OUT AN INHOUSE TEXT FILE WHICH SIMPLY
	CONTAINS ALL BONES USED IN A SKIN MODIFIER ON geo
	**/
	local skinMod = geo.modifiers[#Skin]
	if skinMod != undefined then
	(
		select geo
		boneList = #() --reinitialise to empty
		
		if input_name != undefined then
		(
			f = openfile input_name
			inputData = #() -- define as array
			
			while not eof f do
			(
			append inputData (filterstring (readLine f) ",")
			)
			close f

			for i in inputData do --read in all the bone name data to an array
			(
				currBonename = (i as string)
				currBoneLength = currBonename.count
				currBone = ((substring currBonename 4 (currBonelength - 5)))
					
					currentBone = getNodeByName currBone
					if currentBone != undefined then	
					(
						appendIfUnique boneList currentBone
					)
					else
					(
						print ("Couldn't find "+currBone+" in this scene.")
					)
			)
			
			select geo
			SetCommandPanelTaskMode mode:#modify			
			modPanel.setCurrentObject $.modifiers[#Skin]
			
			for i = 1 to boneList.count do --add the bones into the skin modifier
			(				
				boneToAdd = bonelist[i]
				
				boneUpdateInt = undefined
				if i != bonelist.count then
				(
					boneUpdateInt = 0
				)
				else
				(
					--ok we're at the count so we need to refresh
					boneUpdateInt = 1
				)
				
				if boneToAdd != undefined do
				(
					skinOps.addbone skinMod boneToAdd boneUpdateInt
				)
				
			)
		)
		else
		(
			format ("Failed to load "+(input_name as string)+" on "+geo.name+"\n")
		)
-- 		print ("Loaded Bones:"+input_name+" on to "+geo.name)
	)
	else
	(
		format ("couldn't find a skin modifier on "+geo.name+" during bone addition")
	)
)	   

fn RSTA_input_DM_SkinData geo boneFileName skinFileName =
(
	/**
	FUNTION TO LOAD BONE AND ENVELOPE FILES FOR SKINNED MESHES
	**/
	select geo
-- 			local thisSkin = (Skin())
-- 			addmodifier $ thisSkin			
	
	local skinMod = geo.modifiers[#Skin]
	skinMod.bone_Limit = 1
	skinMod.showNoEnvelopes = on		
				
	fn RSTA_EnvelopeCallbackFunction =
	(
		/**
		THIS AUTO PRESSES THE LOAD BUTTONS ON THE SKIN ENVELOPE LOADING DIALOG
		**/
		WindowHandle = DialogMonitorOPS.GetWindowHandle()
		theDialogName = UIAccessor.GetWindowText WindowHandle

		if theDialogName != undefined and matchpattern theDialogName pattern:"*Load Envelopes*" do
			UIAccessor.PressButtonByName WindowHandle "Match by Name"	
			
		if theDialogName != undefined and matchpattern theDialogName pattern:"*Load Envelopes*" do
			UIAccessor.PressButtonByName WindowHandle "OK"

		true
	)	
	

	max modify mode
	modPanel.setCurrentObject $.modifiers[#Skin]
	
	--RSTA_input_DM_BonesData geo boneFileName
	--print ("Found skin: "+skinFileName)
-- 						envFile = skinFiles[i]
	
	--applySkinning geo skinFile
	DialogMonitorOPS.RegisterNotification RSTA_EnvelopeCallbackFunction  ID:#ANoon_Envelopes
	DialogMonitorOPS.Enabled = true
	
	completeRedraw()
	skinOps.loadEnvelope geo.modifiers[#Skin] skinFileName

	completeRedraw()

	DialogMonitorOPS.Enabled = false
	DialogMonitorOPS.UnRegisterNotification ID:#ANoon_Envelopes	
	
	format ("Skinning added on "+geo.name+"\n")
)	   

fn RSTA_output_DM_SkinBoneData geo bonefileName skinFileName = 
(
	/**
	FUNCTION TO SAVE A CUSTOM BON FILE WHICH SIMPLY LISTS ALL BONES USED IN SKIN MODIFIER ON geo
	**/
	
	select geo
	max modify mode
	
	modPanel.setCurrentObject $.modifiers[#Skin]	

	local skinMod = geo.modifiers[#Skin]

	
-- 	local skinMod = geo.modifiers[#Skin]
	boneList = #()
	if skinMod != undefined then
	(
		local totalSkinModBones = skinOps.getNumberBones skinMod

		if totalSkinModBones > 0 then
		(	
			if bonefileName != undefined then 
			(
				local output_file = createfile bonefileName		

				for i = 1 to totalSkinModBones do
				(
					local thebonename = skinOps.getBoneName skinMod  i 1
-- 					append boneList theBoneName
					format ((theBoneName as string)+"\n") to:output_file
				)
				
				close output_file
				
				format ("Saved "+(output_file as string)+"\n")
					--edit output_name --opens the file in a maxscript window so it can be checked.
				
			)--end if
			else
			(
				for i = 1 to totalSkinModBones do
				(
					local thebonename = skinOps.getBoneName skinMod  i 1
-- 					append boneList theBoneName
-- 					format ((theBoneName as string)+"\n") to:output_file
					append boneList theBoneName
				)				
			)
		)--end if
		
		--now save the envelopes				
		skinOps.saveEnvelope skinMod skinFileName
	)
	else
	(
		format ("Skin modifier not found on "+geo.name+"\n")
	)
	return boneList
)	

fn rsta_transferSkinning sourceMesh = 
(
	--this will get the skinning from sourceMesh and propogate that across to the others
	
	/*
	--ok we have the following suffixes:
	_bindMesh_bindAnim
	_bindMesh_relaxAnim
	
	--so we first need to see if the sourceMesh has one of these as a suffix. We can then use that to derive the meshes to act as targets
	*/
	
	local meshSuffixes = #(
-- 		"_bindMesh_bindAnim",
-- 		"_bindMesh_relaxAnim"
		"_deltaMush_bindAnim",
		"_deltaMush_relaxAnim"		
		)
	
	local nameLength = sourceMesh.name.count

	local meshType = undefined
			
	for s = 1 to  meshSuffixes.count do 
	(
		local suffix = meshSuffixes[s]
		local suffixLength = suffix.count
		
		if nameLength > suffixLength do
		(
			local thisNameStr = (substring sourceMesh.name ((nameLength - suffixLength) + 1) (-1)) 
			
			if thisNameStr == suffix do
			(
				meshType = s
			)
		)
	)
	
	local targetMeshes = #()
	
	if meshType == undefined then
	(
		for s = 1 to meshSuffixes.count do 
		(
			local suffix = meshSuffixes[s]
			local thisNodeName = (sourceMesh.name+suffix)
			--format ("thisNodeName: "+thisNodeName+"\n")
			local thisNode = getNodeByName thisNodeName
			append targetMeshes thisNode
		)
	)
	else
	(
		--now because the sourceMesh is acually one of the suffix ones we need to strip the suffix 
		--off the name to find the actual mesh that this sourceMesh was derived from

		local thisSuffix = meshSuffixes[meshType]
		local suffixLength = thisSuffix.count		
		local sMeshName = (substring sourceMesh.name 1 (sourceMesh.name.count - suffixLength))
		--format ("(substring sourceMesh.name 1 (sourceMesh.name.count - suffixLength)): "+sMeshName+"\n")
		local sMesh = getNodeByName sMeshName
		--format ("sMesh: "+(sMesh as string)+"\n")	
		append targetMeshes sMesh		
		
		for s = 1 to meshSuffixes.count do 
		(
			if s != meshType do
			(
				local suffix = meshSuffixes[s]
				local thisNode = getNodeByName (sMesh.name+suffix)
				--format ("s:"+(s as string)+" "+(thisNode as string)+"\n")
				
				append targetMeshes thisNode
			)
		)
	)
	
	--first off we'll save skin data from the sourceMesh
-- 	local bonefileName = ("c:/skins/deltaMushXfer.bon")
	local skinFileName = ("c:/skins/deltaMushXfer.env")
	
	--format ("bonefileName: "+(bonefileName as string)+" skinFileName: "+(skinFileName as string)+"\n")
-- 	RSTA_output_DM_SkinBoneData sourceMesh bonefileName skinFileName
	
	local sourceSkin = sourceMesh.modifiers[#Skin]
	modPanel.setCurrentObject sourceMesh.modifiers[#Skin]
	skinOps.saveEnvelope sourceSkin skinFileName
	
	for tgtMesh in targetMeshes do
	(
		--format ("tgtMesh: "+tgtMesh.name+"\n")
		
		--now we need to find the skin modifier
		
		local modIndex = undefined
		for m = 1 to tgtMesh.modifiers.count do 
		(
			if (classof tgtMesh.modifiers[m]) == Skin do 
			(
				modIndex = m
				--format ("set modIndex to "+(m as string)+" for obj "+tgtMesh.name+"\n")
			)
		)
		
		if modIndex != undefined then
		(
			--format ("classof modIndex: "+((classof modIndex) as string)+"\n")
			
-- 			addModifier tgtMesh (skin()) before:modIndex
			addModifier tgtMesh (copy sourceSkin) before:modIndex --we do a copy of the modifier which is faster than loading bones in but it doesnt copy the vertex weights as max is shite!
			tgtMesh.modifiers[#Skin].always_deform = false
			tgtMesh.modifiers[#Skin].always_deform = true				
			deleteModifier tgtMesh modIndex
				
			RSTA_input_DM_SkinData tgtMesh boneFileName skinFileName	
			
			format ("propogated skinning to "+tgtMesh.name+"\n")
		)
		else
		(
			format ("Failed to find a skin modifier on "+tgtMesh.name+"\n")
			break()
		)
	)
)

fn rsta_SkinHardWeightMesh meshToSkin skinDataArray =
(
	if meshToSkin.modifiers.count >= 1 do
	(
		for m = meshToSkin.modifiers.count to 1 by -1 do
		(
			deleteModifier meshToSkin m
		)
	)
	
	addModifier meshToSkin (Skin())
	max modify mode
	modPanel.setCurrentObject meshToSkin.modifiers[#Skin]	
	local skinMOd = meshToSkin.modifiers[#Skin]	
	skinMOd.bone_limit = 1
	skinMod.showNoEnvelopes = on

	--first off add the pelvis bone into the skin modifier and skin and bake the verts to it.
-- 	pelvisBone = getNodeByName "SKEL_Pelvis"
-- 	skinOps.addBone skinMod pelvisBone 1
-- 	local vertCount	
-- 	for v = 1 to meshop.getNumVerts meshToSkin do
-- 	(
-- 		skinOps.SetVertexWeights skinMod v 1 1.0
-- 	)
		
	for i = 1 to skinDataArray.count do --add the bones into the skin modifier
	(	
		--format ((skinDataArray[i][1] as string)+" skinDataArray["+(i as string)+"][3]: "+(skinDataArray[i][3] as string)+"\n")
		
		local boneToAdd = skinDataArray[i][1]
		
		--format ("Adding "+(boneToAdd as string)+" to "+meshToSkin.name+"\n")
		
		local boneUpdateInt = undefined
		if i != skinDataArray.count then
		(
			boneUpdateInt = 0
		)
		else
		(
			--ok we're at the count so we need to refresh
			boneUpdateInt = 1
		)
		
		if boneToAdd != undefined do
		(
			skinOps.addbone skinMod boneToAdd boneUpdateInt
		)
	)
	completeRedraw ()
	local boneCount = skinOps.GetNumberBones skinMod
	
	local gbg = ClassOf meshToSkin --hacky way to try and stop the Runtime error: Exceeded the vertex count error
	
	for thisData in skinDataArray do
	(
		local thisBone = thisData[1]
		local thisVertArray = thisData[2]
		
		--find the skin modifier index for thisBone
		for b = 1 to boneCount do 
		(
			local tb = skinOps.GetBoneName skinMod b 0
			if tb == thisBone.name do 
			(
				--format ("Setting weights for "+thisBone.name+"\n")
				--ok we need to skin all the verts in thisVertArray to this bone
				for v in thisVertArray do 
				(
					--format ("Setting vert "+(v as string)+" for bone "+(b as string)+" "+thisBone.name+"\n")
					skinOps.SetVertexWeights skinMod v b 1.0
				)
			)
		)
	)
	
)

fn RSTA_TestMeshToSkinVsGeoSkel meshDataArray meshToSkin geoSkelArray = 
(
	max create mode
	createDialog progBar width:300 height:30	
	
	local meshDataArrayCount = meshDataArray.count 

	local rm = RayMeshGridIntersect ()	
	
	for meshVertIndex = 1 to meshDataArrayCount do 
	(
		for geo = 1 to geoSkelArray.count do 
		(
			local geoSkelMesh = geoSkelArray[geo][1]
			
			if classof geoSkelMesh != Editable_mesh do 
			(
				convertToMesh geoSkelMesh
			)
			
			--ok so now we test between the meshVerts and the geoSkelVerts

			rm.Initialize 10
			rm.addNode geoSkelMesh
			rm.buildGrid()
			
			local meshToSkinVert = in coordsys world getVert meshToSkin meshVertIndex
			
			local theHits = rm.closestFace meshToSkinVert

			if theHits > 0 then
			(
				local theIndex = rm.getClosestHit() --get the index of the closest hit by the ray

				local theDist = rm.getHitDist theIndex
				
				if theDist < meshDataArray[meshVertIndex][1] do
				(	
					--format ((theDist as string)+"\n")
-- 					if meshVertIndex == 2672 do 
-- 					(
-- 						mvIpoint = getNodeByName "mviPoint"
-- 						if mvIpoint == undefined do
-- 						(
-- 							mvIpoint = point pos:meshToSkinVert name:"mviPoint" size:0.1
-- 						)
-- 						
-- 						local bary = rm.getHitBary theIndex

-- 						local faceVerts = getFace geoSkelMesh theHitFace
-- 						local pointpos = (((in coordsys world getVert geoSkelMesh faceVerts[1]) * bary.x) + ((in coordsys world getVert geoSkelMesh faceVerts[2]) * bary.y) + ((in coordsys world getVert geoSkelMesh faceVerts[3]) * bary.z))
-- 						
-- 						testPoint = point pos:pointPos name:("mvi_"+(theHitFace as string)+"_"+(geoSkelArray[geo][2].name)) size:0.1
-- 						
-- 						format ("Changing vert 2672 from distance "+(meshDataArray[meshVertIndex][1] as string)+" & "+(meshDataArray[meshVertIndex][2] as string)+" to "+(theDist as string)+" & "+(geoSkelArray[geo][2] as string)+"\n")
-- 					)
					meshDataArray[meshVertIndex][1] = theDist
					meshDataArray[meshVertIndex][2] = geoSkelArray[geo][2]					
				)
			)
			rm.free()
		)
		progBar.prog.value = (100.*meshVertIndex/meshDataArrayCount)	
	)
	destroyDialog progBar
	meshDataArray
)

fn RSTA_RayMeshHitTests originalMeshToSkin geoSkelArray  = 
(
	local start = timestamp()
	
	local meshDataArray = #()
		
	local meshToSkin = snapShotAsMesh originalMeshToSkin --do a snapshot as mesh as raymeshGridIntersect works on meshes not epoly
	local meshVertCount = meshop.getNumVerts meshToSkin
	
	if meshVertCount != undefined do
	(
		--first we add an entry for each vert to the meshDataArray
		for v = 1 to meshVertCount do 
		(
			--tmpData will be index 1 = distance, index2 = the bone
			local tmpData = #(10000, undefined) --we set a huge distance on initialisation so we can shrink it as we iterate through
			append meshDataArray tmpData
		)
	)
	
	meshDataArray = RSTA_TestMeshToSkinVsGeoSkel meshDataArray meshToSkin geoSkelArray 
	
	format ("meshDataArray.count: "+(meshDataArray.count as string)+"\n")
	format ("meshVertCount: "+(meshVertCount as string)+"\n")
	
-- 	delete meshToSkin --delete the snapshot as we dont need it anymore
	
	--now we need to sort the meshDataArray into data we can pass to the skinning fucntion.
	
	local skinDataArray = #()
	
	local undefCount = 0
	for vert = 1 to meshDataArray.count do 
	(
		local thisBone = meshDataArray[vert][2]
		
		if thisBone == undefined do 
		(f
			format ("Bone for vert "+(vert as string)+" was undefined...\n")
			undefCount = undefCount + 1
		)
		
		local foundThisBone = undefined
		for s = 1 to skinDataArray.count do
		(
			if skinDataArray[s][1] == thisBone do
			(
				foundThisBone = s
			)
		)
		
		if foundThisBone == undefined then
		(
			local tmpData = #(thisBone,#(vert))
			append skinDataArray tmpData
		)
		else
		(
			append skinDataArray[foundThisBone][2] vert
		)
	)
	
	format ((undefCount as string)+" verts with an undefined bone...\n")
	
-- 	for sd in skinDataArray do 
-- 	(
-- 		format ((sd as string)+"\n")
-- 	)
	
	local end  = timestamp()
	
	format ("Completing hit testing for "+originalMeshToSkin.name+" took "+(((end - start) / 1000.0) as string)+" seconds in total.\n")
	
	local startSkin = timestamp()
	rsta_SkinHardWeightMesh originalMeshToSkin skinDataArray 
	
	local endSkin = timestamp()
	
	format ("Hard skinning for "+originalMeshToSkin.name+" took "+(((endSkin - startSkin) / 1000.0) as string)+" seconds in total.\n")
)

fn RSTA_RayMeshIntersectSkinning meshesToSkinArray geoSkelArray = 
(
	if meshesToSkinArray.count > 0 then
	(
		for meshToSkin in meshesToSkinArray do
		(
			if superclassof meshToSkin == GeometryClass then
			(
				RSTA_RayMeshHitTests meshToSkin geoSkelArray 
			)
			else
			(
				format ("WARNING! Cannot skin "+meshToSkin.name+" as it is not of superclass GeometryClass.\n")
			)
		)
	)
	else
	(
		format ("No meshes to skin passed to RSTA_RayMeshIntersectSkinning.\n")
	)

)

-- meshesToSkinArray = selection as array

-- RSTA_RayMeshIntersectSkinning meshesToSkinArray 


fn rsta_setVertsToPlanar meshObj vertArray = 
(
	--maybe get the average distance in the x direction from the bone the mesh is for
	--then iun bonespace set the verta x position to this
	
	local boneNode = getNodeByName (substring meshObj.name 5 -1)
	
	if boneNode != undefined then
	(
		--format ("boneNode: "+(boneNode.name)+"\n")
		local vertPosMax = undefined
		local vertPosMin = undefined
		
		local vPoint = getNodeByName "vPoint"
		if vPoint == undefined do 
		(
			vPoint = point name:"vPoint"
		)
		
-- 		vPminNode = undefined
-- 		vPMaxNode = undefined
		
		for v in vertArray do 
		(
			local vert = meshop.getVert meshObj v --node:<node=unsupplied>
			vPoint.position = vert
			
			local vPos = vert
			
			thisPoint = point pos:vert name:("vInit_"+(v as string)) size:0.05 wireColor:green
			
			thisPoint.parent = boneNode
			tpAll = (in coordsys parent thisPOint.position)
			tp = tpAll[1]
				
			if vertPosMax == undefined do 
			(
				vertPosMax = tp
				--vPmaxNode = thisPOint
			)
			if tp > vertPosMax do
			(
				vertPosMax = tp
				--vPmaxNode = thisPOint
			)
			
			if vertPosMin == undefined do
			(
				vertPosMin = tp
				--vPminNode = thisPOint
			)
			
			if tp < vertPosMin do 
			(
				vertPosMin = tp
				--vPminNode = thisPOint
			)
		)
-- 		
-- 		format ("Using "+vpmaxNode.name+" for max node\n")
-- 		format ("Using "+vpminNode.name+" for min node\n")
		
		--now what we need to do is find the diff between vertPosMax and vertPos Min
		--then get the midPoint between them

-- 		vertPos = ((vertPosMax - vertPosMin) / 2 + vertPosMin)
		
		vertPos = vertPosMax
		
		--format ("vertPos: "+(vertPos as string)+"\n")
		
		for v in vertArray do
		(			
			local pointNode = getNodeByName ("vInit_"+(v as string))
				
			--format ("init pos:"+(in coordsys boneNode pointNode.position as string)+"\n")
			local pointNode2 = point name:("vInit_"+(v as string)+"_B") size:0.05 wirecolor:red
				
			in coordsys boneNode pointNode2.position = [vertPos, pointNode.position[2],pointNode.position[3]]
			local vert = pointNode2.position
				
			--format ("vert: "+(vert as string)+"\n")
			
			meshop.setVert meshObj v vert
			
			delete pointNode
			delete pointNode2
		)
		
		update meshObj
		
		delete vPoint
	)
	else
	(
		format ("Couldn't find boneNode for "+meshObj.name+" with name "+(substring meshObj.name 5 -1)+"\n")
	)
)

fn rsta_volumeAdjustViaHit volMesh skinMesh vertsToTest missedVerts rm drawDebugData = 
(
-- 	for vNo = 1 to volMeshVertCount do
	
	local vertArray = #()
	local faceCentreArray = #()
	
	local skinMeshFaceCount = meshop.getNumFaces skinMesh
	
	for f = 1 to skinMeshFaceCount do 
	(
		local faceCentre = meshop.getFaceCenter skinMesh f
		
		append faceCentreArray #(f,faceCentre)
	)
	
	for vNo in vertsToTest do
	(
		local vert = meshop.getVert volMesh vNo
		--local vertNormal = -(getNormal volMesh vNo)	
		
		--local theRay = ray vert vertNormal
		
		--MAYBE INSTEAD OF USING THE VERT NORMAL WE SHOULD FIND THE CLOSEST FACE CENTRE AND THEN USE THAT TO CREATE THE NORMAL VECTOR
		
		local closestFace = #(10000,undefined)
		
		for f = 1 to faceCentreArray.count do
		(
			local dist = distance vert faceCentreArray[f][2]
			if dist < closestFace[1] do
			(
				closestFace = #(dist,faceCentreArray[f][2])
			)
		)
		
		local theRay = ray vert -(vert - closestFace[2])
		
		local interR = intersectRay skinMesh theRay
-- 		if interR == undefined do 
-- 		(
-- 			--try and flip the normal
-- 			vertNormal = -vertNormal
-- 			theRay = ray vert vertNormal
-- 			interR = intersectRay skinMesh theRay
-- 		)
		
		--format ((vNo as string)+": "+(interR as string)+"\n")
		
		if interR != undefined then
		(
			--SHALL WE DO SOME KIND OF DISTANCE TEST OR SOMETHIGN HERE SO IT ONLY AFFECTS THE MESH VERT
			--IF ITS WITHIN A CERTAIN DISTANCE MAYBE? THIS WAY WE COULD GET AN UPPR TO MOVE CERTAIN BITS OF THE HAND
			--VOLUME PERHAPS.
			
			append vertArray #(vNo,interR.position )

		)
		else
		(		
			append missedVerts vNo
		)
		
		if drawDebugData == true do 
		(
			debugRay.add_ray theRay h:undefined
		)
-- 		update volMesh
	)
	
	--now we have all the hit data we can set the verts
	--dont set the verts whiler testing as this fucks the normals
	for vData in vertArray do 
	(
		meshop.setvert volMesh vData[1] vData[2]
	)
	
	update volMesh
		
	return missedVerts	
)

fn rsta_fitVolumeMeshToSkinMesh volMesh skinMesh drawDebugData = 
(
	--this will use intersect ray to cast a ray from the normal of each vert on volMesh and cast to find the nearest bary hit coord
	-- on skin mesh. Allowing us to then place the volMesh vert at that position so the volMesh fits the skinMesh
	
	local volMeshVertCount = meshop.getNumVerts volMesh
	
	--first we will invert the normals on the skinMesh
-- 	addModifier skinMesh (Edit_Mesh())
	convertToMesh skinMesh
-- 	meshop.flipNormals skinMesh #{1..skinMesh.numfaces}
	update skinMesh --update the mesh
	
	local missedVerts = #()
	
	local vertsToTest = #{1..volMeshVertCount}
	
	local rm = RayMeshGridIntersect ()	
	rm.ClearStats()
	rm.Initialize 10
	rm.addNode skinMesh
	rm.buildGrid()	
	
	missedVerts = rsta_volumeAdjustViaHit volMesh skinMesh vertsToTest missedVerts rm drawDebugData
	
	--rm.PrintStats()
	
	rm.free()

)

fn rsta_fitVolumeMeshToSkinMeshSetup skinMesh geoSkelArray drawDebugData =
(
	format ("Initialising volume fit for "+skinMesh.name+"\n")
	convertToMesh skinMesh
	for v = 1 to geoSkelArray.count do
	(
		local volMesh = geoSkelArray[v][1]
		
		convertToMesh volMesh

-- 		if volMesh.name != "CYL_SKEL_Head" do --we have to skin head fitting as the open mouths cause all manner of intersections :(
-- 		(
			rsta_fitVolumeMeshToSkinMesh volMesh skinMesh drawDebugData
		
			--now see if we need to planarise the end verts
			if geoSkelArray[v][3] != undefined do
			(
				local vertArray = geoSkelArray[v][3]
				rsta_setVertsToPlanar volMesh vertArray
			)
-- 		)
	)
	format ("Completed volume fit for "+skinMesh.name+"\n")
)	

fn rsta_ImportAndConfigureVolumeNodes volNodeFile skelRigDummy = 
(
	fn RSTA_getAllChildren obj &arr:#() =
	(
		/**
		--this will find all objects that are branched from obj and will return an array of all these children.
		-- example usage:
		--DataArray = RSTA_getAllChildren rootObj arr:rootHierarchyArray#()
		**/
		
		--this will populate the array DataArray
		--we pass in an object stored in the rootObj variable
		--we can also pass in an array of  data which we want to append to if so desired, 
		--as long as this array (passed via the arr: parameter) is the same as the array to be returned
		
		
		--got this from onmline very VERY fast hierarchy selector
		--http://forums.cgsociety.org/archive/index.php/t-734159.html	
		
		for c in obj.children do
		(
			append arr c
	-- 		append hierArray c
			RSTA_getAllChildren c arr:arr
		)
		
	-- 	format ("Found "+obj.name+" has "+(arr.count as string)+" total children."+"\n")
		arr
	)	
	
	--ok we get the whole rig via skelRig Dummy
	--store the transforms on that into skelRigTransArray
	--the we merge in volNodeFile
	--set the transforms of the volNodeSkeleton to match those in skelRigTransArray
	--then for each GEOCYL_ node we snapshot as mesh and remove the first 3 characters as the name
	--then we delete the merged nodes.
	
	local skelRigArray = #(skelRigDummy)
	local skelRigTransArray = #()
	
	local skelRigArray = RSTA_getAllChildren skelRigDummy arr:skelRigArray#()
	
	sliderTime = 0f
	
	for obj in skelRigArray do 
	(
		append skelRigTransArray obj.transform
		--format ("Appended transform for "+obj.name+"\n")
	)
	
	--format ("Attempting to merge "+(volNodeFile as string)+"\n")
	mergeMaxFile volNodeFile
	
	local geoNodes = #()
	local geoSkelNodes = #()
	
	for o = 1 to skelRigArray.count do 
	(
		local obj = skelRigArray[o]
		
		local cylSkelNode = getNodeByName ("CYLSKEL_"+obj.name)
		
		if cylSkelNode != undefined then
		(
			cylSkelNode.transform = skelRigTransArray[o]
			
			append geoSkelNodes cylSkelNode
			
			local geoSkelNode = getNodeByName ("GEOCYL_"+obj.name)
			
			if geoSkelNode != undefined then
			(
				append geoNodes geoSkelNode
				
				--format ("Found matching GEOCYL_ node: "+geoSkelNode.name+"\n")
			)
			else
			(
				--format ("GEOCYL_ node not found for "+cylSkelNode.name+" skipping.\n")
			)
		)
		else
		(
			--format ("Skipping "+obj.name+" as we cant find a matching CYLSKEL_ node: "+("CYLSKEL_"+obj.name)+".\n")
		)
	)
	
	for obj in geoNodes do 
	(
		maxOps.cloneNodes obj cloneType:#copy actualNodeList:&c newNodes:&nnl
		local geoNode = nnl[1]	
		geoNode.Name = (substring obj.name 4 -1)
		
		convertToMesh geoNode
		
		geoNode.parent = undefined
		--format ("Generated "+geoNode.name+"\n")
	)
	
	delete geoNodes
	delete geoSkelNodes
	local cylMaster = getNodeByName "CYL_Master"
	if cylMaster != undefined do 
	(
		delete cylMaster
	)
)

fn rsta_initialiseVolumeFit skinMeshes keepCyl charSex = 
(
	-- skinMesh = $SkinSphere
	
	local geoSkelArrayLowerAndFeet = #(
		#("CYL_SKEL_Pelvis", undefined, undefined),
		#("CYL_RB_R_ThighRoll", undefined, undefined),
		#("CYL_SKEL_R_Thigh", undefined, undefined),
		#("CYL_SKEL_R_Calf", undefined, undefined),
		#("CYL_SKEL_R_Foot", undefined, undefined),
		#("CYL_SKEL_R_Toe0", undefined, undefined),
		
		#("CYL_RB_L_ThighRoll", undefined, undefined),
		#("CYL_SKEL_L_Thigh", undefined, undefined),
		#("CYL_SKEL_L_Calf", undefined, undefined),
		#("CYL_SKEL_L_Foot", undefined, undefined),
		#("CYL_SKEL_L_Toe0", undefined, undefined)	
		)

	local geoSkelArrayLower = #(
		#("CYL_SKEL_Pelvis", undefined, undefined),
		#("CYL_RB_R_ThighRoll", undefined, undefined),
		#("CYL_SKEL_R_Thigh", undefined, undefined),
		#("CYL_SKEL_R_Calf", undefined, undefined),
		#("CYL_SKEL_R_Foot", undefined, undefined),
				
		#("CYL_RB_L_ThighRoll", undefined, undefined),
		#("CYL_SKEL_L_Thigh", undefined, undefined),
		#("CYL_SKEL_L_Calf", undefined, undefined),
		#("CYL_SKEL_L_Foot", undefined, undefined)
				)

	local geoSkelArrayFeet = #(
		#("CYL_SKEL_R_Foot", undefined, undefined),
		#("CYL_SKEL_R_Toe0", undefined, undefined),
		
		#("CYL_SKEL_L_Foot", undefined, undefined),
		#("CYL_SKEL_L_Toe0", undefined, undefined)	
		)		
		
	local geoSkelArrayUpper = #(
		#("CYL_SKEL_Pelvis", undefined, undefined),		
		#("CYL_SKEL_Spine0", undefined, undefined),	
		#("CYL_SKEL_Spine1", undefined, undefined),	
		#("CYL_SKEL_Spine2", undefined, undefined),
		#("CYL_SKEL_Spine3", undefined, undefined),		

		#("CYL_SKEL_Neck_1", undefined, undefined),	
		#("CYL_RB_Neck_1", undefined, undefined),	
		#("CYL_SKEL_Head", undefined, undefined),	
		
		#("CYL_SKEL_R_Clavicle", undefined, undefined),
		#("CYL_RB_R_ArmRoll", undefined, undefined),
		#("CYL_SKEL_R_UpperArm", undefined, undefined),
		#("CYL_SKEL_R_ForeArm", undefined, undefined),
		#("CYL_RB_R_ForeArmRoll", undefined, #{16,15,14,20,13,21,18,17}),
		#("CYL_SKEL_R_Hand", undefined, #{16,15,14,20,13,21,18,17}),
		
		#("CYL_SKEL_L_Clavicle", undefined, undefined),
		#("CYL_RB_L_ArmRoll", undefined, undefined),
		#("CYL_SKEL_L_UpperArm", undefined, undefined),
		#("CYL_SKEL_L_ForeArm", undefined, undefined),
		#("CYL_RB_L_ForeArmRoll", undefined, #{16,15,14,20,13,21,18,17}),
		#("CYL_SKEL_L_Hand", undefined, #{16,15,14,20,13,21,18,17})

		)	
		
	local geoSkelArrayHeadAndHands = #(
		#("CYL_SKEL_Spine3", undefined, undefined),		
		#("CYL_SKEL_Neck_1", undefined, undefined),		
		#("CYL_RB_Neck_1", undefined, undefined),		
		#("CYL_SKEL_Head", undefined, undefined),		
		#("CYL_RB_L_ForeArmRoll", undefined, undefined),		
		#("CYL_SKEL_L_Hand", undefined, undefined),		
		#("CYL_SKEL_L_Finger00", undefined, undefined),		
		#("CYL_SKEL_L_Finger01", undefined, undefined),		
		#("CYL_SKEL_L_Finger02", undefined, undefined),		
		#("CYL_SKEL_L_Finger10", undefined, undefined),		
		#("CYL_SKEL_L_Finger11", undefined, undefined),		
		#("CYL_SKEL_L_Finger12", undefined, undefined),		
		#("CYL_SKEL_L_Finger20", undefined, undefined),		
		#("CYL_SKEL_L_Finger21", undefined, undefined),		
		#("CYL_SKEL_L_Finger22", undefined, undefined),		
		#("CYL_SKEL_L_Finger30", undefined, undefined),		
		#("CYL_SKEL_L_Finger31", undefined, undefined),		
		#("CYL_SKEL_L_Finger32", undefined, undefined),		
		#("CYL_SKEL_L_Finger40", undefined, undefined),		
		#("CYL_SKEL_L_Finger41", undefined, undefined),		
		#("CYL_SKEL_L_Finger42", undefined, undefined),		
		
		#("CYL_RB_R_ForeArmRoll", undefined, undefined),		
		#("CYL_SKEL_R_Hand", undefined, undefined),		
		#("CYL_SKEL_R_Finger00", undefined, undefined),		
		#("CYL_SKEL_R_Finger01", undefined, undefined),		
		#("CYL_SKEL_R_Finger02", undefined, undefined),		
		#("CYL_SKEL_R_Finger10", undefined, undefined),		
		#("CYL_SKEL_R_Finger11", undefined, undefined),		
		#("CYL_SKEL_R_Finger12", undefined, undefined),		
		#("CYL_SKEL_R_Finger20", undefined, undefined),		
		#("CYL_SKEL_R_Finger21", undefined, undefined),		
		#("CYL_SKEL_R_Finger22", undefined, undefined),		
		#("CYL_SKEL_R_Finger30", undefined, undefined),		
		#("CYL_SKEL_R_Finger31", undefined, undefined),		
		#("CYL_SKEL_R_Finger32", undefined, undefined),		
		#("CYL_SKEL_R_Finger40", undefined, undefined),		
		#("CYL_SKEL_R_Finger41", undefined, undefined),		
		#("CYL_SKEL_R_Finger42", undefined, undefined)
		)
		
	local geoSkelArrayHead = #(
		#("CYL_SKEL_Spine3", undefined, undefined),		
		#("CYL_SKEL_Neck_1", undefined, undefined),		
		#("CYL_RB_Neck_1", undefined, undefined),		
		#("CYL_SKEL_Head", undefined, undefined)
		)
		
	local geoSkelArrayHands = #(
	
		#("CYL_RB_L_ForeArmRoll", undefined, undefined),		
		#("CYL_SKEL_L_Hand", undefined, undefined),		
		#("CYL_SKEL_L_Finger00", undefined, undefined),		
		#("CYL_SKEL_L_Finger01", undefined, undefined),		
		#("CYL_SKEL_L_Finger02", undefined, undefined),		
		#("CYL_SKEL_L_Finger10", undefined, undefined),		
		#("CYL_SKEL_L_Finger11", undefined, undefined),		
		#("CYL_SKEL_L_Finger12", undefined, undefined),		
		#("CYL_SKEL_L_Finger20", undefined, undefined),		
		#("CYL_SKEL_L_Finger21", undefined, undefined),		
		#("CYL_SKEL_L_Finger22", undefined, undefined),		
		#("CYL_SKEL_L_Finger30", undefined, undefined),		
		#("CYL_SKEL_L_Finger31", undefined, undefined),		
		#("CYL_SKEL_L_Finger32", undefined, undefined),		
		#("CYL_SKEL_L_Finger40", undefined, undefined),		
		#("CYL_SKEL_L_Finger41", undefined, undefined),		
		#("CYL_SKEL_L_Finger42", undefined, undefined),		
		
		#("CYL_RB_R_ForeArmRoll", undefined, undefined),		
		#("CYL_SKEL_R_Hand", undefined, undefined),		
		#("CYL_SKEL_R_Finger00", undefined, undefined),		
		#("CYL_SKEL_R_Finger01", undefined, undefined),		
		#("CYL_SKEL_R_Finger02", undefined, undefined),		
		#("CYL_SKEL_R_Finger10", undefined, undefined),		
		#("CYL_SKEL_R_Finger11", undefined, undefined),		
		#("CYL_SKEL_R_Finger12", undefined, undefined),		
		#("CYL_SKEL_R_Finger20", undefined, undefined),		
		#("CYL_SKEL_R_Finger21", undefined, undefined),		
		#("CYL_SKEL_R_Finger22", undefined, undefined),		
		#("CYL_SKEL_R_Finger30", undefined, undefined),		
		#("CYL_SKEL_R_Finger31", undefined, undefined),		
		#("CYL_SKEL_R_Finger32", undefined, undefined),		
		#("CYL_SKEL_R_Finger40", undefined, undefined),		
		#("CYL_SKEL_R_Finger41", undefined, undefined),		
		#("CYL_SKEL_R_Finger42", undefined, undefined)
		)		

	--turn off the gta callbacks
	callbacks.removeScripts id:#RsGlobalCallbacks		
	
	if skinMeshes.count > 0 then
	(
		local volNodeFile = volNodeFile_M 
		if charSex == 2 then
		(
			volNodeFile = volNodeFile_F
			--format ("volNodeFile set to "+(volNodeFile as string)+"\n")
		)
		
		
		for skinMesh in skinMeshes do
		(
	-- 		skinMesh = $uppr_000_u
			if superClassof skinMesh == GeometryClass then
			(
				--first off align the pivot of the mesh to world
				
				format ("Deriving array type for "+skinMesh.name+"\n")
				
				local worldPoint = point name:"WorldPoint" pos:[0,0,0]
				
				AlignPivotTo skinmesh worldPoint
				
				delete worldPoint
				
				local geoSkelArray = undefined
				
				if (toLower(substring skinMesh.name 1 4)) == "uppr" then
				(
					geoSkelArray = deepCopy geoSkelArrayUpper
					format ("Using geoSkelArrayUpper.\n")
				)
				else
				(
					if (toLower(substring skinMesh.name 1 4)) == "feet" then
					(
						geoSkelArray = deepCopy geoSkelArrayFeet
						format ("Using geoSkelArrayFeet.\n")
					)
					else
					(
						if (toLower(substring skinMesh.name 1 4)) == "lowr" then
						(							
							volSphere = sphere name:"volSphere"
							volSphere.transform = $Skel_L_Toe0_NUB.transform
							volSphere.radius = $Skel_L_Toe0.length
							
							addModifier volSphere (Vol__Select())
							volSelMod = volSPhere.modifiers[1]
							volSelMod.level = 1
							volSelMod.volume = 3

							volSphere.modifiers[#Vol__Select].node = skinMesh
								
							if volSphere.mesh.selectedVerts.count == 0 then
							(
								--ok have no feet
								format (skinMesh.name+" appears to have no feet geo.\n")
								geoSkelArray = deepCopy geoSkelArrayLower
							)
							else
							(
								--has feet
								format (skinMesh.name+" appears to have some feet geo.\n")
								geoSkelArray = deepCopy geoSkelArrayLowerAndFeet
							)
							
							delete volSphere
							geoSkelArray = deepCopy geoSkelArrayLower						
							format ("Using geoSkelArrayLower.\n")
						)
						else
						(
							if (toLower(substring skinMesh.name 1 4)) == "head" then
							(
								--geoSkelArray = deepCopy geoSkelArrayHeadHands
								--format ("Using geoSkelArrayHeadHands.\n")
								
								--ok now we need to test if this head mesh has hand geo
								volSphere = sphere name:"volSphere"
								volSphere.transform = $Skel_L_Hand.transform
								volSphere.radius = $Skel_L_Hand.length
								
								addModifier volSphere (Vol__Select())
								volSelMod = volSPhere.modifiers[1]
								volSelMod.level = 1
								volSelMod.volume = 3

								volSphere.modifiers[#Vol__Select].node = skinMesh
									
								if volSphere.mesh.selectedVerts.count == 0 then
								(
									--ok have no hands
									format (skinMesh.name+" appears to have no hand geo.\n")
									geoSkelArray = deepCopy geoSkelArrayHead
								)
								else
								(
									--has hands
									format (skinMesh.name+" appears to have some hand geo.\n")
									geoSkelArray = deepCopy geoSkelArrayHeadAndHands
								)
								
								delete volSphere
							)
							else
							(
								if (toLower(substring skinMesh.name 1 4)) == "hand" then
								(
									geoSkelArray = deepCopy geoSkelArrayHands
									format ("Using geoSkelArrayHeadHands.\n")
								)
								else
								(
									format ("No geoSkel arrays defined for "+(toLower(substring skinMesh.name 1 4))+"\n")
								)
							)
						)
					)
				)
				
				if geoSkelArray != undefined then
				(
					format ("Initialising skinning of "+skinMesh.name+"...\n")
					
					local skelRigDummy = $Dummy01					
					rsta_ImportAndConfigureVolumeNodes volNodeFile skelRigDummy
					

					
					for b = 1 to geoSkelArray.count do 
					(
						local volNode = getNodeByName geoSkelArray[b][1]
						geoSkelArray[b][1] = volNode
						
						format (volNode.name+"\n")
					)					
					
					rsta_fitVolumeMeshToSkinMeshSetup skinMesh geoSkelArray false
					--what we do now is merge in the cylinder file
					--fit the cylinder meshes then add a prefix of the geo name

					local obArray = objects as array
					--for obj in objects do
					
					local cylObjects = #()
					
					for o = obArray.count to 1 by -1 do
					(
						local obj = obArray[o]
						if obj.name != "CYL_Master" do
						(
							if (substring obj.name 1 4) == "CYL_" do
							(
								--now we need to test if this cyl is found in the geoSkelArray.
								--if it isnt we delete it
								
								keepthis = false
								for b = 1 to geoSkelArray.count do 
								(
									if geoSkelArray[b][1] == obj do
									(
										keepthis = true
									)
								)
								
								if keepthis == true then
								(
									local boneNode = getNodeByName (substring obj.name 5 -1)
									obj.name = (skinMesh.name+"_"+obj.name)
									
									append cylObjects #(obj,boneNode)
								)
								else
								(
									delete obj
								)
							)
						)
					)
					
					local cylMaster = getNodeByName "CYL_Master"
					if cylMaster != undefined do 
					(
						delete cylMaster
					)
format 	("RSTA_RayMeshIntersectSkinning  starting...\n")		
-- break()					
					RSTA_RayMeshIntersectSkinning #(skinMesh) cylObjects
format 	("RSTA_RayMeshIntersectSkinning  complete.\n")
					if keepCyl != true do
					(
						for i = cylObjects.count to 1 by -1 do 
						(
							delete cylObjects[i][1]
						)
					)
					
					--now we add the deltaMushSetup modifier
					addModifier skinmesh (DeltaMushSetup())
				)
			)
			else
			(
				format ("WARNING! We cannot fit volume meshes to "+skinMesh.name+" as its superclass "+(superclassof skinmesh as string)+" != GeometryClass.\n")
			)
		)
	)
	else
	(
		format ("No work done. No meshes passed in.\n")
		messagebox ("No mesh picked.") beep:true title:"WARNING!"
	)
	--turn back on the gta callbacks

	filein (toolsRoot+ "/dcc/current/max2012/scripts/pipeline/util/global_callbacks.ms")
	
	-- geoSkelArray = 	geoSkelArrayLower
	-- skinMesh = $lowr_000_u	
		
)

fn rsta_removeMeshAids sourceMeshes = 
(
	newMeshes = #()
	
	for sourceMesh in sourceMeshes do
	(
		sourceMeshName = sourceMesh.name
		sourceMeshParent = sourceMesh.parent
		
		newMesh = sphere segments:4
		
		convertToPoly newMesh
		
		nmFaces = polyop.getNumFaces newMesh
				
		for f = nmFaces to 1 by -1 do
		(
			polyop.deleteFaces newMesh f
		)
				
		polyop.attach newMesh sourceMesh
		
		newMesh.name = sourceMeshName
		
		newMesh.parent = sourceMeshParent
		
		append newMeshes newMesh
	)
	
	return newMeshes
)

--//////////////////////////////////////////////////////////////////////////////////////////////
--			UI
--//////////////////////////////////////////////////////////////////////////////////////////////
if deltaMushTool_UI != undefined then destroyDialog deltaMushTool_UI
	
rollout deltaMushTool_UI "Mush UI" --this is the main rollout that contains all the tabs and sub rollouts.
(
	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////

	local tabRollouts = #(::deltaMushing)

	--//////////////////////////////////////////////////////////////////////////////
	-- 	CONTROLS
	--//////////////////////////////////////////////////////////////////////////////
	dotNetControl rsBannerPanel "Panel" pos:[0,0] height:32 width:deltaMushTool_UI.width
	local banner = makeRsBanner dn_Panel:rsBannerPanel wiki:"DeltaMush" filename:(getThisScriptFilename())
		
-- 	dotNetControl dnTabs "system.windows.forms.tabControl" width:deltaMushTool_UI.width height:25 offset:[-12, 0]
	dotNetControl dnTabs "system.windows.forms.tabControl" width:deltaMushTool_UI.width height:20 offset:[-12, 0]
	
	subRollout theSubRollout width:(deltaMushTool_UI.width - 2) height:(deltaMushTool_UI.Height - (dnTabs.height + rsBannerPanel.height))offset:[-12, 0]--pos:[-1, dnTabs.pos.y + 50]
		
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
		
-- 		if index == 1 do --ie markers
-- 		(
-- 			AddSubRollout theSubRollout markerSubRolls[1] rolledup:true border:false
-- 			AddSubRollout theSubRollout markerSubRolls[2] rolledup:true border:false
-- 		)

	)		
		
	--//////////////////////////////////////////////////////////////////////////////
	-- 	EVENTS
	--//////////////////////////////////////////////////////////////////////////////
	on dnTabs Click do
	(
			local tabNum = dnTabs.SelectedIndex + 1
			local tabName = tabRollouts[tabNum].name
			
			SetPage tabNum
	)
	
	on deltaMushTool_UI open do
	(
		banner.setup()
		
-- 		dnTabs.multiline = true --this lets us have multiple lines of tabs
		
		for tab in tabRollouts do dnTabs.tabPages.Add tab.title
		SetPage 1
		
		--now we need to find a previous saved position and apply that if found
		uiPosFile = RSTA_getUiPosFile() --get the dialogPos file
		dialogPos = RSTA_DialogPosLoad uiPosFile --get the position form the dialog pos file
		format ("Attempting to set dialog pos to "+(dialogPos as string)+"\n")
		SetDialogPos deltaMushTool_UI dialogPos
	)
	
	on deltaMushTool_UI close do 
	(
		gc light:true		
	)	
	
	on deltaMushTool_UI moved position do 
	(
		uiPosFile = RSTA_getUiPosFile() --get the dialogPos file
		RSTA_DialogPosRec deltaMushTool_UI uiPosFile
	)
)

rollout deltaMushing "deltaMushing"
(
	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////	
	
	local imagePath = (theWildWest+"script/3dsMax/Characters/Rigging/mrSkeleton_v2/images/")
	local seppBtn_Img = #(
		(imagePath+"seppBtn_Img.bmp")
		)
	
	local keepCyl = false
	local charSex = undefined	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	CONTROLS
	--//////////////////////////////////////////////////////////////////////////////	
		

	
-- 	dropdownlist ddl_Sex "Sex:" items:#("Male", "Female")
	dropdownlist ddl_Sex items:#("Male", "Female") tooltip:"Select if the character is male or female"
	button btn_SetupInitialWeightsAndMush "Initialise Mush Skin" height:30 tooltip:"Initialise Delta Mush hard skinning on selected meshes"	
	checkBox chk_KeepCylNodes "Keep Cylinder Nodes" checked:false tooltip:"Prevent deletion of volume cylinders."	
	
	button btnSepp height:4 width:120
		
	button btn_PropogateSkinning "Propogate Skinning" height:30 tooltip:"Propogate any skinning changes from the selected mesh to all other Delta Mush nodes"	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////

	on chk_KeepCylNodes changed theState do 
	(
		keepCyl = theState
	)
	
	on ddl_Sex selected i do
	(
		format "You selected '%'!\n" ddl_Sex.items[i]
		
		charSex = i
	)
		
	on btn_SetupInitialWeightsAndMush pressed do 
	(
		max create mode
		meshesToSkin = selection as array
		
		meshesToSkin = rsta_removeMeshAids meshesToSkin 
		
		charSex = ddl_Sex.selection
		--format ("charSex:"+(charSex as string)+"\n")
		rsta_initialiseVolumeFit meshesToSkin keepCyl charSex
	)
	
	on btn_PropogateSkinning pressed do 
	(
		if selection.count == 1 then
		(
			rsta_transferSkinning $
		)
		else
		(
			messagebox ("ERROR! Please read the message in the listener.") beep:true title:"Progate fail"
			format ("Skin propogation requires you pick the object you want to transfer skinning from.")
		)
		
	)
)

createDialog deltaMushTool_UI width:150 height:220 style:#(#style_titlebar, #style_border, #style_sysmenu)

