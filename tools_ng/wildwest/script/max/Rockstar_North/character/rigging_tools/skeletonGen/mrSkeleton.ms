-- Load the common maxscript functions 

boneTagArray =#()
BoneNameArray=#()


filein (RsConfigGetWildWestDir() + "script/3dsMax/_config_files/Wildwest_header.ms")


------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
ddListArray = #(
	"------",
	"Human",
	"Quadruped",
	"Bird",
	"Custom"
	)
	
masterMarkerArray = #() --this gets defined during skeleton defnition	
skelMarkerDefintion = undefined

	
markerParentingArray  = #() --dynamically created multi dim array with parent as first node then children as next ones	this is different to the reg version as this makes use of ensuring that only centre line nodes are used 
regularParentingMarkerArray = #() --dynamically created multi dim array with parent as first node then children as next ones	
	
skelType = ddListArray[1]	
	
defaultbonewidth = 0.05
defaultfinsize = 0.01

SkelArr = #()
skelType = undefined
	
debugPrintVal = undefined
	
rotationOffsetOffNodes = undefined --this gets defined depending upon which skeleton type we choose
planarMarkerArray = undefined  --this gets populated depending upon which skeleton type we choose
connectedMarkerNodes = undefined --this gets defined during skeleton choice. 2d array of master and child markers which get wired otgether
transTaggedBones  = undefined 
orientNodes = undefined
feetNodes = undefined
isStretchy = undefined
bonePrefix = undefined
orderedSkeletonArray = #()--populated during skeleton definition
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

fn debugPrint printStr = --this is a little function to replace the debugPrint command. This allows us then to be able to globally turn on and off debugPrint cstatements.
(
	if debugPrintVal == true do
	(
		Print printStr
	)
)	


fn removeMarkerObjects =
(
	max unhide all
	max select all
	allObs =  selection as array
	
	for i = allObs.count to 1 by -1 do
	(
		if (substring allObs[i].name 1 7) == "Marker_" do
		(
			delete allObs[i]
		)
	)
		
)

fn unparentMarkers = 
(	
	for o in objects do
	(
		if (substring o.name 1 6) == "Marker" do
		(
			o.parent = undefined
		)
	)
	print "Markers unparented"
)		

fn addSkeletonLayer layerName objectToAdd freezeLayer =
(
	foundLayer = layerManager.getLayerFromName layerName
	
	if foundLayer == undefined do
	(
		foundLayer = LayerManager.newLayerFromName layerName
	)
		
	foundLayer.addNode objectToAdd
	objectToAdd.showFrozenInGray = false		
	
	foundLayer.isFrozen = freezeLayer 
)

fn parentMarkerNodes = 
(
			--then using string matching we parent the markers once they are all made

		for skl = 1 to skelArr.count do
		(
			
			markerToFind = undefined
			if skelArr[skl][1] == "Dummy01" then
			(
				markerToFind = "Marker_Dummy01"
			)
			else
			(
				if skelArr[skl][1] == "mover" then
				(
					markerToFind = "Marker_mover"
				)
				else
				(
					markerToFind = ("Marker"+(substring skelArr[skl][1] 5 100))
				)
			)		
				
			marker = getNodeByName markerToFind
			select marker 
		)
			
		
		for skl = 1 to skelArr.count do
		(
			markerToFind = undefined
			markerParent = undefined
			if skelArr[skl][1] == "Dummy01" then
			(
				markerToFind = "Marker_Dummy01"
				markerParent = "none"
			)
			else
			(
				if skelArr[skl][1] == "mover" then
				(
					markerToFind = "Marker_mover"
					markerParent = getNodeByName "Marker_Dummy01"
				)
				else
				(
					if skelArr[skl][2] == "mover" then
					(
						markerToFind = ("Marker"+(substring skelArr[skl][1] 5 100))
						markerParent = getNodeByName "Marker_mover"
					)
					else
					(
						markerToFind = ("Marker"+(substring skelArr[skl][1] 5 100))
						markerParent = getNodeByName ("Marker"+(substring skelArr[skl][2] 5 100))						
					)
				)
			)
			
			marker = getNodeByName markerToFind
			if markerParent != "none" do
			(
				marker.parent = markerParent
			)
		)

		debugPrint "Markers parented."
)

fn alignMarkersToSkel = --this will align default martkers to a skeleton already in the scene
(
	max unhide all
	max unfreeze all
	max select all
	sceneObjects = selection as array
	clearSelection()	
	
	markerPars = #(
		#(),
		#()
		)
	
	foundMarkers = false
	for i = 1 to sceneObjects.count do
	(
		if (substring sceneObjects[i].name 1 6) == "Marker" do
		(
			foundMarkers = true
		)
	)
	
	if foundMarkers == true then
	(
		--first we need to delete the SKEL DUMMY that gets generated and rename the OLD_ shit
		for i = sceneObjects.count to 1 by -1 do
		(
			if (substring sceneObjects[i].name 1 5 ) == "SKEL_" do
			(
				delete sceneObjects[i]
			)
		)
		max select all
		sceneObjects = selection as array
		clearSelection()	
		for i = sceneObjects.count to 1 by -1 do
		(
			if (substring sceneObjects[i].name 1 4) == "OLD_" do
			(
				sceneObjects[i].name = (substring sceneObjects[i].name 5 80)
			)
		)
		
		max select all
		sceneObjects = selection as array
		clearSelection()		
		
		
		------------------------------------------

		for o = 1 to sceneObjects.count do
		(
			mkr = sceneObjects[o]
			markerName = undefined
			
			if (substring mkr.name 1 6) == "Marker" do
			(
				markerName = mkr.name
				print ("found "+MarkerName)
				
				boneName = undefined
				markerBone = undefined
				
				boneName = ("SKEL"+(substring markerName 7 100))
						
				print ("Looking for "+("SKEL"+(substring markerName 7 100)))
				markerBone = getNodeByName boneName
					
				if markerName == "Marker_Dummy01" then
				(
					boneName = "Dummy_01"
					markerBone = getNodeByName boneName
				)
				else
				(
					if markerName == "Marker_mover" then
					(
						boneName = "Marker_mover"
						markerBone = getNodeByName boneName
					)
				)
				
				if markerBone == undefined then
				(
					print ("Couldnt find "+("SKEL"+(substring markerName 7 100)))
						
					boneName = ("Stretchy"+(substring markerName 7 100))
						print ("Looking for "+("Stretchy"+(substring markerName 7 100)))
						
					markerBone = getNodeByName boneName
					if markerBone == undefined do
					(
						print ("Couldn't find "+("Stretchy"+(substring markerName 7 100)))
					)
				)
				else
				(
					print ("Found "+("Stretchy"+(substring markerName 7 100)))
				)
				
				if markerBone != undefined then
				(
					append markerPars[1] mkr
					if mkr.parent != undefined then
					(
						append markerPars[2] mkr.parent
					)
					else
					(
						append markerPars[2] "Undefined"
					)
					mkr.parent = undefined
					in coordsys world mkr.position = in coordsys world markerBone.position
-- 					in coordsys parent mkr.position = in coordsys parent markerBone.position
				)
				else
				(
					print ("Couldn't find bone match for "+markerName)
				)
			)
		)
	)
	else
	(
		messagebox ("Could not find any marker to align in the scene.") beep:true
		print ("Could not find any marker to align in the scene.")
	)
	
	for i = 1 to markerPars[1].count do
	(
		if markerPars[2][i] != "Undefined" do
		(
			markerPars[1][i].parent = markerPars[2][i]
		)
	)
)

-- Calculate a point in between two point3 positions
-- Can actually be used beyond 100% to find offsets too
fn inbetweenpoint startpoint endpoint whichpoint = (
	wp = endpoint + ((startpoint-endpoint) * (1.0 - whichpoint))
	wp
)

fn pointPlaneProj pA pB pC pD = --used for planar alignment of joints.
(
	local nABC=normalize (cross (pB-pA) (pC-pA)) 
		pD+((dot (pA-pD) nABC)*nABC)
)

-- Align the marker joints along a plane.
fn alignMarkers customPlanarMarkerArray  = 
(
-- 	Print ("Beginning planarisation...."+" with " +(customPlanarMarkerArray as string))
	
	debugPrint ("customPlanarMarkerArray = "+(customPlanarMarkerArray as string))
		mA = getNodeByName customPlanarMarkerArray[1]
	debugPrint ("Looking for "+customPlanarMarkerArray[1]+"mA = "+mA.name)
		mB = getNodeByName customPlanarMarkerArray[2]
	debugPrint ("Looking for "+customPlanarMarkerArray[2]+"mB = "+mB.name)
		mC = getNodeByName customPlanarMarkerArray[3]
	debugPrint ("Looking for "+customPlanarMarkerArray[3]+"mC = "+mC.name)
		mD = getNodeByName customPlanarMarkerArray[4]
	debugPrint ("Looking for "+customPlanarMarkerArray[4]+"mD = "+mD.name)

	pAX = (in coordsys world ma.pos[1] as double) 
	pAY = (in coordsys world ma.pos[2] as double) 
	pAZ = (in coordsys world ma.pos[3] as double) 	
	pointA = [pAX, pAY, pAZ]
		
	pBX = (in coordsys world mB.pos[1] as double) 
	pBY = (in coordsys world mB.pos[2] as double) 
	pBZ = (in coordsys world mB.pos[3] as double) 	
	pointB = [pBX, pBY, pBZ]		

	pCX = (in coordsys world mC.pos[1] as double) 
	pCY = (in coordsys world mC.pos[2] as double) 
	pCZ = (in coordsys world mC.pos[3] as double) 	
	pointC = [pCX, pCY, pCZ]		
	
	pDX = (in coordsys world mD.pos[1] as double) 
	pDY = (in coordsys world mD.pos[2] as double) 
	pDZ = (in coordsys world mD.pos[3] as double) 	
	pointD = [pDX, pDY, pDZ]			

	
	newpos = pointPlaneProj pointA pointB pointC pointD	


	testNameArray = #("Marker_L_Clavicle", "Marker_L_Finger01_NUB", "Marker_L_Finger01", "Marker_L_Forearm")

-- 			print ("\r\n"+"-------------------------------------------------")
-- 			print (mD.name+"\r\n"+" original Pos:\t"+(mD.pos as string)+"."+"\r\n"+" Adjusted pos:\t"+(newPos as string))
-- 			print ("\r\n"+"-------------------------------------------------")

	in coordsys world mD.position = newPos

)	

fn wireMarkers connectedMarkerNodes =
(
	
	for w = 1 to connectedMarkerNodes.count do
	(
		for i = 2 to connectedMarkerNodes[w].count do
		(
			m1 = connectedMarkerNodes[w][1]
			m1Obj = getNodeByName m1
			m2 = connectedMarkerNodes[w][i]
			m2Obj = getNodeByName m2

			if (m1Obj != undefined ) or (m2Obj != undefined) do
			(
				--we're gonna add a wire style callback
				execStr = ("when transform $'"+m1+"' changes do "+"\r\n"+"("+"\r\n\t"+"$'"+m2+"'.transform = $'"+m1+"'.transform"+"\r\n"+")")			
				execute execStr		
							
				m2Obj = getNodeByName m2
				hide m2Obj
			)
		)

	)
)


fn removeStretchyCallBack = 
(
	deleteAllChangeHandlers()
	print "Change handlers removed."
)

fn removeExistingSkeletonData = 
(
		clearSelection()
	for o in objects do
	(
		if (substring o.name 1 4) == "SKEL" do
		(
			selectmore o
		)
		if o.name == "Dummy01" do
		(
			selectmore o
		)
		if (o.name == "mover") or (o.name == "Mover") do
		(
			selectmore o
		)
	)
	delete selection
	debugPrint "Skeleton cleanup done."
)
	

fn defineSkeletonSettings skelType = 
(
	if skelType == ddListArray[2] do --human
	(
			rotationOffsetOffNodes = #(
		)
	)
	
	if skelType == ddListArray[3] do --quad
	(
-- 		messagebox ("setting skeleton array to Quad settings")
		
		skelMarkerDefintion = (theProjectRoot + "art/peds/Skeletons/skeletonGeneration/quadrupedMarkers.mkr") --marker file
		
		planarMarkerArray = #( --multi dimensional array of marker nodes which need to be planarised.

			#("Marker_L_Thigh", "Marker_L_Toe1_NUB-END", "Marker_L_Toe1_NUB", "Marker_L_Calf"),
			#("Marker_L_Thigh", "Marker_L_Toe1_NUB-END", "Marker_L_Toe1_NUB", "Marker_L_Foot"),
			#("Marker_L_Thigh", "Marker_L_Toe1_NUB-END", "Marker_L_Toe1_NUB", "Marker_L_Toe0"),
			#("Marker_L_Thigh", "Marker_L_Toe1_NUB-END", "Marker_L_Toe1_NUB", "Marker_L_Toe1"),

			#("Marker_R_Thigh", "Marker_R_Toe1_NUB-END", "Marker_R_Toe1_NUB", "Marker_R_Calf"),
			#("Marker_R_Thigh", "Marker_R_Toe1_NUB-END", "Marker_R_Toe1_NUB", "Marker_R_Foot"),
			#("Marker_R_Thigh", "Marker_R_Toe1_NUB-END", "Marker_R_Toe1_NUB", "Marker_R_Toe0"),
			#("Marker_R_Thigh", "Marker_R_Toe1_NUB-END", "Marker_R_Toe1_NUB", "Marker_R_Toe1"),			
			
			#("Marker_L_Clavicle", "Marker_L_Finger01_NUB-END", "Marker_L_Finger01_NUB", "Marker_L_UpperArm"),
			#("Marker_L_Clavicle", "Marker_L_Finger01_NUB-END", "Marker_L_Finger01_NUB", "Marker_L_Forearm"),
			#("Marker_L_Clavicle", "Marker_L_Finger01_NUB-END", "Marker_L_Finger01_NUB", "Marker_L_Hand"),
			#("Marker_L_Clavicle", "Marker_L_Finger01_NUB-END", "Marker_L_Finger01_NUB", "Marker_L_Finger00"),
				#("Marker_L_Clavicle", "Marker_L_Forearm", "Marker_L_Hand", "Marker_L_Finger01"),

			#("Marker_R_Clavicle", "Marker_R_Finger01_NUB-END", "Marker_R_Finger01_NUB", "Marker_R_UpperArm"),
			#("Marker_R_Clavicle", "Marker_R_Finger01_NUB-END", "Marker_R_Finger01_NUB", "Marker_R_Forearm"),
			#("Marker_R_Clavicle", "Marker_R_Finger01_NUB-END", "Marker_R_Finger01_NUB", "Marker_R_Hand"),
			#("Marker_R_Clavicle", "Marker_R_Finger01_NUB-END", "Marker_R_Finger01_NUB", "Marker_R_Finger00"),
				#("Marker_R_Clavicle", "Marker_R_Forearm", "Marker_R_Hand", "Marker_R_Finger01")

			)
		
		rotationOffsetOffNodes = #( --array of nodes which have several children and need to be handled differently so that they align along X rather than a random child
			"Stretchy_Spine1",
			"Stretchy_Pelvis",
			"Stretchy_Facial_root"
			)		
			
		connectedMarkerNodes = #( --array of coincident marker nodes which get callbacked so movement of one updates the other
			#("Marker_ROOT", "Marker_Spine_Root"),
			#("Marker_Pelvis1", "Marker_Spine0")--,
-- 			#("Marker_Spine1", "Marker_Spine2")
			)
			
		transTaggedBones = #( --array of bones which need to have export trans tag added to them
			"SKEL_L_Forearm",
			"SKEL_R_Forearm",
			"SKEL_L_Hand",
			"SKEL_R_Hand"
			)
			
		orientNodes = #( -- this is used for coincident joints which do not have an ideal lookat as their child is in the same position as them. So here we do name of the joint and 2nd element is their new lookat target
-- 			#("Stretchy_Spine1", "Marker_Spine3"),
			#("Stretchy_ROOT", "Marker_Pelvis1")
			)
			
		feetNodes = #( --used for defining which nodes to realign after creation. First element is joint itself then 2nd is node to use as alignement vector to generate offset from
			#("_R_Finger00", "_R_Hand"),
			#("_L_Finger00", "_L_Hand"),
			#("_R_Finger01", "_R_Hand"),
			#("_L_Finger01", "_L_Hand"),
			#("_R_Toe0", "_R_Foot"),
			#("_L_Toe0", "_L_Foot"),
			#("_R_Toe1", "_R_Foot"),
			#("_L_Toe1", "_L_Foot")
			)
			
		orderedSkeletonArray = #( --used during the skeleton reorientation process
			"_ROOT",
			"_Pelvis1",
			"_Pelvis",
			"_tail_01",
			"_tail_02",
			"_tail_m_01",
			"_tail_m_02",
			"_tail_m_03",
			"_tail_m_03NUB",
			"_L_Thigh",
			"_L_Calf",
			"_L_Foot",
			"_L_Toe0",
			"_L_Toe1",
			"_L_Toe1_NUB",
			"_R_Thigh",
			"_R_Calf",
			"_R_Foot",
			"_R_Toe0",
			"_R_Toe1",
			"_R_Toe1_NUB",
			"_Spine_Root",
			"_Spine0",
			"_Spine1",
			"_Spine2",
			"_Spine3",
			"_Neck_1",
			"_Neck_2",
			"_Head",
			"_Head_NUB",
			"_L_Clavicle",
			"_L_UpperArm",
			"_L_Forearm",
			"_L_Hand",
			"_L_Finger00",
			"_L_Finger01",
			"_L_Finger01_NUB",
			"_R_Clavicle",
			"_R_UpperArm",
			"_R_Forearm",
			"_R_Hand",
			"_R_Finger00",
			"_R_Finger01",
			"_R_Finger01_NUB"
			
		)			
	)
	
	if skelType == ddListArray[4] do --bird
	(
			rotationOffsetOffNodes = #(
		)		
	)	
)


fn removeStretchyRig = 
(
	removeStretchyCallback()
	
	stretchyRig = #()
	for o in objects do
	(
		debugprint o.name
		if (substring o.name 1 8 ) == "Stretchy" do
		(
			appendifUnique stretchyRig o
		)
	)
	
	delete stretchyRig
)

fn addBoneLengthCallback thisBone parentMarker childMarker = --this adds a callback to the joints on a stretchy rig so that they update their lengths as their marker are moved
(
	theBoneNode = getNodeByName thisBone
	parentNode = getNodeByName parentMarker
	childNode = getNodeByName childMarker
	
	if theBoneNode != undefined do
	(
-- 		execStr = ("when transform $'"+thisBone+"' changes do "+"\r\n"+"("+"\r\n\t"+"$'"+thisBone+"'.length = distance $'"+parentMarker+"' $'"+childMarker+"'"+"\r\n"+")")
		execStr = ("when transform $'"+parentMarker+"' changes do "+"\r\n"+"("+"\r\n\t"+"$'"+thisBone+"'.length = distance $'"+parentMarker+"' $'"+childMarker+"'"+"\r\n"+")")
		execStr = ("when transform $'"+childMarker+"' changes do "+"\r\n"+"("+"\r\n\t"+"$'"+thisBone+"'.length = distance $'"+parentMarker+"' $'"+childMarker+"'"+"\r\n"+")")
		execute execStr		
	)
)


fn applyConstraints marker markerChild thisBone = --this applies position and aim constraints to joints for stretchy rigs
(
	debugprint ("initialising constraints on "+thisBone.name)
	debugPrint ("Constraining "+thisBone.name+" positionally to "+marker.name+". Looking at "+markerChild.name)
	if thisBone.position.controller.count == 2 then
	(
		thisBone.position.controller.available.controller = Position_Constraint ()
	)
	else
	(
			thisBone.position.controller[3].controller = Position_Constraint ()
	)
	ConstraintInterface = thisBone.position.controller.position_Constraint
	ConstraintInterface.appendTarget marker 50 --setting to 50 allows bone stretchiness
	ConstraintInterface.relative = false

	--now we need to add the lookat pointing to the child of marker
	if thisBone.rotation.controller.count == 2 then
	(
		thisBone.rotation.controller.available.controller = LookAt_Constraint ()
	)
	else
	(
			thisBone.rotation.controller[3].controller = LookAt_Constraint ()
	)	

	ConstraintInterface = thisBone.rotation.controller.LookAt_Constraint
	ConstraintInterface.appendTarget markerChild 50
	ConstraintInterface.viewline_length_abs = false
	ConstraintInterface.relative = true


	--now we need to set the bone length

	thisBone.length = (distance marker markerChild)

)


--*** BEGIN HACKY ORIENTATION FIXUP
-- Had to do this like this because i couldnt figure out the cause of some joints flipping
-- likely to do with the call to the fn_rigging bone creation and the odd offset parameters rick has in there for other reasons!


fn runReorient o = --fn to orient a flipped joint to match its parent
(
	thisObj = o
	debugprint ("Re-orienting "+thisObj.name)				
	--gonna do a really hacky fix here
	--gonna find all children and unlink them
	--then rotate 180 deg in local X
	--then relink children back
	childsArray = thisObj.children
	myKids = #()
	for i = childsArray.count to 1 by -1 do
	(
		append myKids childsArray[i]
		childsArray[i].parent = undefined
	)
	
	initialX = thisRotX
	myPar = thisObj.parent
	thisObj.parent = undefined
	
	unlinkedX = thisObj.rotation.x

	in coordsys local thisObj.rotation.x = 180
		
	thisObj.parent = myPar
	
	for i = 1 to myKids.count do
	(
		myKids[i].parent = thisObj
	)
)

fn queryXRot o = --used by the skeleton reorienter to find joints which are not oriented within a tolerance of their parent. this then loops onto the runReorient fn
(
	thisRot = in coordsys parent o.rotation as eulerAngles

	thisRotX = thisRot.x

	
	if thisRotX > 1 do
	(		
		runReorient o 
	)	
	
	if thisRotX < -1 do
	(		
		runReorient o 
	)	
)

fn reOrientSkeleton bonePrefix = --this is used to ensure that all joints are oriented to a tolerance of their parent in the x rot
(
	for i = 1 to orderedSkeletonArray.count do
	(
	-- 	nodesToOperateOn = #()
		o = getNodeByName (bonePrefix+orderedSkeletonArray[i])
		queryXRot o
	)
)

--*** END HACKY ORIENTATION FIXUP

fn convertSkelToStretchyRig = --converts a standard skeleton to a stretchy one
(
	
	constrainParams = #(
		#(), --positionMarker
		#(), -- aimMarker
		#()--bone to constrain
		)
	for i = 1 to markerParentingArray.count do
	(
		wireMarkers connectedMarkerNodes
		
		for i = 1 to markerParentingArray.count do
		(
			for m = 2 to markerParentingArray[i].count do	
			(
				thisBone = getNodeByName ("Stretchy"+(substring markerParentingArray[i][1] 7 100))
-- 					thisBone.name = ("Stretchy"+(substring markerParentingArray[i][1] 7 100))
				positionMarker = getNodeByName markerParentingArray[i][1]
				aimMarker = getNodeByName markerParentingArray[i][m]
				
				if thisBone != undefined do
				(
-- 					print ("trying to constrain "+thisbone.name)

					if (classof thisBone as string) != "Editable_Poly" do
					(
						if (classof thisBone as string) != "Dummy" do
						(
							if positionMarker != undefined do
							(
								if aimMarker != undefined do
								(
									for aa = 1 to orientNodes.count do
									(
										if thisBone.name == orientNodes[aa][1] do
										(
											aimMarker = getNodeByName (orientNodes[aa][2])
										)
									)
									
									tc = appendIfUnique constrainParams[3] thisBone
									if tc == true do
									(
										append constrainParams[1] positionMarker
										append constrainParams[2] aimMarker
									)
									
-- 									applyConstraints positionMarker aimMarker thisBone  

-- 									addBoneLengthCallback thisBone.name positionMarker.name aimMarker.name
-- 									thisBone.boneEnable=false										
								)
							)
						)
					)
				)
			)
		)
	)
	
	for i = 1 to constrainParams[3].count do
	(		
		positionMarker = constrainParams[1][i]
		aimMarker = constrainParams[2][i]
		thisBone = constrainParams[3][i]
		
		applyConstraints positionMarker aimMarker thisBone
		
		addBoneLengthCallback thisBone.name positionMarker.name aimMarker.name
		thisBone.boneEnable=false	
	)
	parentMarkerNodes()
)

fn createSkeleton bonePrefix isStretchy = --this actually creates the bones
(
	removeStretchyCallBack()
		unparentMarkers()
		--now we ensure the legs are all planar
		for pln = 1 to planarMarkerArray.count do
		(
			customPlanarMarkerArray = planarMarkerArray[pln]
			alignMarkers customPlanarMarkerArray
		)
	
		parentMarkerNodes()
		
	for i = 1 to markerParentingArray.count do

	(
		for m = 2 to markerParentingArray[i].count do --only do from 2 cos 1 is always the parent
		(
			parentNode = getNodeByName markerParentingArray[i][1]
			childNode = getNodeByName markerParentingArray[i][m]
			parentPos =parentNode.position
			childPos = childNode.position
			
-- 			print ("ParentNode.name = "+parentNode.name)
-- 			print ("ChildNode.name = "+ChildNode.name)
			
			thisBoneName = (bonePrefix+(substring parentNode.name 7 100))
				debugprint ("Creating "+thisBoneName+" between "+parentNode.name+" and "+childNode.name )
			doesBoneExist = getNodeByName thisBoneName
				
			if doesBoneExist == undefined do
			(
				if parentNode.name == "Marker_Dummy01" then
				(
					createdBone = Dummy pos:[0,0,0] isSelected:on
					createdBone.boxsize = [0.585146,0.585146,0.585146]
-- 					createdBone.name = dummyName
					createdBone.name = thisBoneName
					createdBone.position = parentPos
				)
				else
				(
					if parentNode.name == "Marker_mover" then
					(
						--need to create mover
						--cannot dynamically create this as its really fiddly
						mergeMaxFile (theProjectRoot + "art/peds/Skeletons/skeletonGeneration/moverGeo.max") quiet:true
						
						createdBone = getNodeByName "moverGeo"
						createdBone.boxmode = on	
						createdBone.name = thisBoneName
					)						
					else
					(
						if thisBoneName == "Stretchy_Spine_Root" do
						(
							debugprint ("Creating "+thisBoneName+" from "+((in coordsys world parentPos) as string)+" to "+((in coordsys world childPos) as string))
						)
						
						finalBoneWidth = ((distance parentPos childPos) / 4)
						if finalBoneWidth > defaultBoneWidth do
						(
							finalBoneWidth = defaultBoneWidth
						)
						
						finalFinSize = ((distance parentPos childPos) / 6)
						if finalFinSize > defaultFinSize do
						(
							finalFinSize = defaultFinSize
						)
						
						createdBone = buildNewBoneRA thisBoneName "" parentPos childPos finalbonewidth finalfinsize  (color 255 0 0) parentNode 90.0 -1
						
					)
				)


				if ((substring createdBone.name 9 3) == "_L_") then
				(
					bCol = Green
				)
				else
				(
					if ((substring createdBone.name 5 3 ) == "_L_") then
					(
						bCol = Green						
					)
					else
					(
						if ((substring createdBone.name 9 3) == "_R_") then
						(
							bCol = Red
						)
						else
						(
							if ((substring createdBone.name 5 3 ) == "_R_")  then
							(
								bCol = Red
							)
							else
							(
								if createdBone.name == moverName then
								(
									bCol = (color 87 225 87)
								)
								else
								(
									if createdBone.name == dummyName then
									(
										bCol = (color 27 177 27)
									)
									else
									(
										bCol = Blue
									)
								)
							)
						)
					)
				)
				createdBone.wirecolor = bCol
				layerName = (bonePrefix+"_Bones")
				objectToAdd = createdBone
				freezeLayer = undefined
				
				if isStretchy == true then
				(
					freezeLayer = true
				)
				else
				(
					freezeLayer = false
				)
				addSkeletonLayer layerName objectToAdd freezeLayer 

				debugPrint ("Created: "+createdBone.name+" between "+parentNode.name+" at pos:"+(in coordsys world parentNode.position as string)+" and "+childNode.name+" at pos:"+(in coordsys world childNode.position as string))			
			)		
		)
	)

	output_name = "c:/regularParentingMarkerArray.txt"
		output_file = createfile output_name		
	
	
	--now we need to parent the skeleton
	for i = 1 to regularParentingMarkerArray.count do
	(
		for m = 2 to regularParentingMarkerArray[i].count do
		(
			parentNode = getNodeByName (bonePrefix+(substring regularParentingMarkerArray[i][1] 7 100))
			childNode = getNodeByName (bonePrefix+(substring regularParentingMarkerArray[i][m] 7 100))
			
			debugprint ("parentNode = "+(parentNode as string))
			debugprint ("childNode = "+(childNode as string))
				
			if childNode != undefined do
			(
				childNode.parent = parentNode
				debugPrint ("Linking "+childNode.name+" to "+parentNode.name)
				format (("Linking child:"+childNode.name+" to parent:"+parentNode.name)+"\r\n") to:output_file

			)
		)
	)
	
	--now we need to freeze the skeleton transforms
	clearSelection()
	for o in objects do
	(
		bonePrefixLength = bonePrefix.count
		if (substring o.name 1 (bonePrefixLength)) == bonePrefix do
		(
	-- 			selectMore o
			select o
			FreezeTransform()
			debugPrint ("Transforms Frozen on "+o.name)
		)
	)
	
	close output_file
	
		
--*****************************************************************************************************************************************	

--*****************************************************************************************************************************************		

		debugprint ("finding: "+(bonePrefix+"_Dummy01"))
		debugprint ("finding: "+(bonePrefix+"_mover"))						
		dum = getNodeByName (bonePrefix+"_Dummy01")
			if dum != undefined do ("found "+dum.name)				

		mov = getNodeByName (bonePrefix+"_mover")
			if mov != undefined do ("found "+mov.name)				

		dum.name = "Dummy01"
		mov.name = "mover"
			
		--now we'll ensure that the feet alignments are correct

		for i = 1 to feetNodes.count do
		(
			footNode = getnodeByName (bonePrefix+feetNodes[i][1])
			
			if footNode != undefined then
			(
				
-- 				print ("Running for "+footNode.name)

				footNode.rotation.controller = Euler_XYZ ()
				select footNode
				maxOps.cloneNodes $ cloneType:#copy newNodes:&nnl
				select nnl
				$.name = "CloneNode"
				cloneNode = getNodeByName "CloneNode"
				
				myEA = footNode.rotation as eulerAngles
				in coordsys parent footNode.rotation.X_Rotation = 0.0
				in coordsys parent footNode.rotation.Y_Rotation = 0.0
				in coordsys parent footNode.rotation.Z_Rotation = 0.0

				footNodePar = footNode.parent
				footNode.parent = undefined
				
			-- 	in coordsys parent footNode.rotation.Z_Rotation = (myEA.Z * -1)
				cloneX = cloneNode.rotation.X_Rotation
				cloneY = cloneNode.rotation.Y_Rotation
				cloneZ = cloneNode.rotation.Z_Rotation

				footNode.rotation.X_Rotation = 90.0
				footNode.rotation.Y_Rotation = cloneY
				footNode.rotation.Z_Rotation  = cloneZ
				
				footNode.parent = footNodePar
				
				delete CloneNode
				
				select footNode
				FreezeTransform()

			)
			else
			(
				messagebox ("WARNIGN! Couldn't find "+(bonePrefix+feetNodes[i][1])) beep:true
				print ("WARNING! Couldn't find "+(bonePrefix+feetNodes[i][1]))
			)			
		)

 	--now we need to hide nub bones and markers
	for o in objects do
	(
		oName = o.name
		onameLength = oName.count
		
		if (classof o as string) == "Point" do
		(
			if (substring o.name (oNameLength - 2) 3) == "NUB" do
			(
				hide o
			)
			
			if (substring o.name (oNameLength - 2) 3) == "END" do
			(
				hide o
			)	
		)	

		if (classof o as string) == "BoneGeometry" do
		(		
			if (substring o.name (oNameLength - 2) 3) == "NUB" do
			(
				hide o
			)		
		)
	)
	
	print "UDP Tagging initialising..."
	
	populateMappingArrays()
	
	for o in objects do
	(
		boneToTag = o
		boneName = boneToTag.name
		if (substring boneName 1 4) == "SKEL" do
		(
			udpt = findBoneTag boneName
			setUserPropBuffer boneToTag udpt
			
			for tB = 1 to transTaggedBones.count do
			(
				if boneName == (transTaggedBones[tb]) do
				(
					debugprint ("boneName = "+bonename+"\n"+" tb = "+transTaggedBones[tb])
					udpt1 = findBoneTag bonename
					debugprint ("udpt1 = "+udpt1)
					udpt2 = ("exportTrans = true")
					debugprint ("udpt2 = "+udpt2 )
					debugprint ("Final udtp = "+(udpt1+"\n"+udpt2))
					udpt = (udpt1+"\n"+udpt2)
					
	-- 				boneToTag = (getNodeByName boneName)
					setUserPropBuffer boneToTag ("tag = "+udpt1+"\r\n"+udpt2)
				)
			)
		)
	)
		print "UDP Tagging complete."

		--now we need to ensure the skeletons are oriented correctly
		print "calling reOrientSkeleton."
		reOrientSkeleton bonePrefix		

	if isStretchy == true do
	(	
		convertSkelToStretchyRig()
	)
)


fn createMarkerArrays = --this populates the various arrays used for marker data. The majority of the script is run via these.
(
	
	markerObjects = #()
	

	
	for o in objects do
	(
		if (substring o.name 1 6) == "Marker" do
		(
			debugPrint ("Found maker "+o.name)
			append markerObjects o
		)
	)
	
	debugPrint ((markerObjects.count as string)+" total Markers found in scene.")
	
	markerParentingArray = #()
	regularParentingMarkerArray = #()		
	
	for m = 1 to markerObjects.count do
	(
		ignoreThis = false
		for tst = 1 to rotationOffsetOffNodes.count do
		(
-- 			messagebox ("rotationOffsetOffNodes["+(tst as string)+"] = "+rotationOffsetOffNodes[tst]+". MarkerObjects["+(m as string)+"] = "+markerObjects[m].name)
			if ( substring rotationOffsetOffNodes[tst] 10 100 ) == (substring markerObjects[m].name 8 98) do
			(
				ignoreThis = true
			)
		)
		
			debugPrint ("current marker = "+markerObjects[m].name)
			debugPrint ("child count = "+(markerObjects[m].children.count as string))
				
			if markerObjects[m].children.count != 0 then
			(
				markerChildArray = markerObjects[m].children
				debugPrint ("markerChildArray = "+(markerChildArray as string))
				
				thisStr = ("\""+markerObjects[m].name+"\"")
				for i = 1 to markerChildArray.count do
				(
					thisStr = (thisStr+", "+"\""+(markerChildArray[i].name)+"\"")
				)
				thisStr = (thisStr)
				finalStr = ("append regularParentingMarkerArray "+"#("+thisStr+")")
				debugPrint ("finalStr = "+finalStr)
				execute finalStr
			)

		
		if ignoreThis != true then
		(
			debugPrint ("current marker = "+markerObjects[m].name)
			debugPrint ("child count = "+(markerObjects[m].children.count as string))
			if markerObjects[m].children.count != 0 then
			(
				markerChildArray = markerObjects[m].children
				debugPrint ("markerChildArray = "+(markerChildArray as string))
				
				thisStr = ("\""+markerObjects[m].name+"\"")
				for i = 1 to markerChildArray.count do
				(
					thisStr = (thisStr+", "+"\""+(markerChildArray[i].name)+"\"")
				)
				thisStr = (thisStr)
				finalStr = ("append markerParentingArray "+"#("+"\r\n"+thisStr+")")
				debugPrint ("finalStr = "+finalStr)
				execute finalStr
			)
		)
		else
		(--ok se these are nodes which run along the centreline but have multiple children so we need to find which 
			--child is closest to the centreline to know which joint to create so the spine is straight
			
			--do stuff for children nodes here
			if markerObjects[m].children.count != 0 do
			(
				--we need to look at all the children and find which child is on the same x position
				markerChildArray = markerObjects[m].children
				
				childXPos = in coordsys world markerChildArray[1].position[1]
				smallestChild = markerChildArray[1]
				for x = 1 to markerChildArray.count do
				(
					thisXPos = (in coordsys world markerChildArray[x].position[1]) 
					closeToZero = 0
					
					if thisXPos < 0 then
					(
						thisXPos = (0 - thisXpos)
					)
					else
					(
						thisXPos = (0 + thisXpos)
					)
					
					if childXPos < 0 do (childXPos = childXPos * -1) --convert so its a positive sign 
					if thisXpos < 0 do (thisXPos = thisXpos * -1) --convert so its a positive sign 
					
-- 					messagebox (markerChildArray[x].name+" x pos = "+(thisXPos as string))
					if thisXPos < childXPos do
					(
						
						childXPos = markerChildArray[x].position[1] 
						smallestChild = markerChildArray[x]
-- 						messagebox ("\r\n"+"<<<<<<<<<<< USING "+smallestChild.name+" as smallest for "+markerObjects[m].name+"\r\n")
					)
				)
				
				thisStr = ("\""+markerObjects[m].name+"\"")
				thisStr = (thisStr+", "+"\""+(smallestChild.name)+"\"")
				
				thisStr = (thisStr)
				finalStr = ("append markerParentingArray "+"#("+"\r\n"+thisStr+")")
				debugPrint ("finalStr = "+finalStr)
				execute finalStr		
			)			
		)
-- 		messagebox ("regularParentingMarkerArray.count = "+(regularParentingMarkerArray.count as string))		
		
		for o in markerObjects do
		(
			o.scale = [1,1,1]
		)
		debugPrint "---------"
	)
	
	debugPrint ("markerParentingArray.count = "+(markerParentingArray.count as string))
	debugPrint ("markerParentingArray = "+(markerParentingArray as string))
)

fn lockMarkers selArray = --set the transform locks so only move is active on objects
(
-- 	for i = 1 to selArray.count do
-- 	(
		setTransformLockFlags selArray #{4,5,6,7,8,9}
-- 	)
)

fn createMarkers usePreset = --create marker nodes
(
	SkelArr = #()
	markArr = #()


	if usePreset == true do
	(
		--need to rename any old skeleton nodes
		for o in objects do
		(
-- 			moverObj = undefined
			if (substring o.name 1 4) == "SKEL" do
			(
				oldName = o.name
				o.name = ("OLD_"+o.name)
				debugprint ("Renamed "+oldName+" to "+o.name)
				if o.parent.name == "mover" do
				(
					moverObj = o.parent
					moverObj.name = "OLD_mover"
					moverObjPar = moverObj.parent
					moverObjPar.name = ("OLD_"+moverObjPar.name)
				)
			)
			if o.name == "Dummy01" do
			(
				
			)
		)
		
		--firstLoad the definition file
		fileIn skelMarkerDefintion
		
		debugPrint ("Loaded skeleton definition. Now generating fake skeleton...")
		
			--this creates a fake skeleton based off the markers so the standard marker generation can be used.
			for m = 1 to masterMarkerArray.count do 
			(
				marker = Point pos:[0,0,0]	
				marker.transform = masterMarkerArray[m][2]
				marker.size = 0.1
				marker.cross = on
				marker.centermarker = off
				marker.axistripod = off
				marker.box = off
				marker.wirecolor = green	
				marker.name = ("SKEL_"+(substring masterMarkerArray[m][1] 8 100))
				marker.showLinks = true 
					marker.box = on
				marker.wirecolor = red
					
				marker.scale = [1,1,1]
					
				select marker
				freezeTransform()
					debugprint ("Marker "+marker.name+" made.")
					hide marker
			)

			for m = 1 to masterMarkerArray.count do
			(
				if (masterMarkerArray[m][3] as string) != "undefined" do
				(
					thisPar = getNodeByName ("SKEL_"+(substring masterMarkerArray[m][3] 8 100))
					marker = getNodeByName ("SKEL_"+(substring masterMarkerArray[m][1] 8 100))
					debugprint ("Parented "+marker.name+" to "+thisPar.name)
					marker.parent = thisPar
				)		
			)		
			debugPrint "Marker definition loading complete..."
		
	)

		--first build an array of the skeleton nodes
	
	objArray = objects as array
	
		for o = 1 to objArray.count do
		(
			if (substring objArray[o].name 1 4) == "SKEL" do
			(
				chi = objArray[o]
				par = objArray[o].parent
				
				if (par as string) != "undefined" then
				(
					skelStr = ("#(("+"\""+chi.name +"\""+"),("+"\""+par.name+"\""+"))")
						thisArr = execute skelStr

					appendIfUnique skelArr thisArr 
					debugPrint skelStr
				)
				else
				(
					par = "undefined"
					skelStr = ("#(("+"\""+chi.name +"\""+"),("+"\""+par+"\""+"))")
						thisArr = execute skelStr

					appendIfUnique skelArr thisArr 
					debugPrint skelStr					
				)
			)
			if objArray[o].name == "Dummy01" do
			(
				chi = objArray[o]
				par = objArray[o].parent
				
				if par == undefined do
				(
					par = "undefined"
				)
					skelStr = ("#(("+"\""+chi.name +"\""+"),("+"\""+par+"\""+"))")
						thisArr = execute skelStr

					appendIfUnique skelArr thisArr 
					debugPrint skelStr
				
			)
			if objArray[o].name == "mover" do
			(
				chi = objArray[o]
				par = objArray[o].parent
				
				if par != undefined do
				(
					skelStr = ("#(("+"\""+chi.name +"\""+"),("+"\""+par.name+"\""+"))")
						thisArr = execute skelStr

					appendIfUnique skelArr thisArr 
					debugPrint skelStr
				)
			)			
		)


	debugPrint "============================================================================="
	debugPrint skelArr
	debugPrint ("skelArr count = "+(skelArr.count as string))
	debugPrint "============================================================================="

	cui.commandPanelOpen = false
		
	if skelArr.count != 0 then		
	(
		--first we create the markers
		for skl = 1 to skelArr.count do
		(
			thisBone = getNodeByName skelArr[skl][1]
			if thisBone.name == "Dummy01" then
			(
				markerName = ("Marker_"+thisBone.name)
			)
			else
			(
				if (thisBone.name == "mover") or (thisBone.name == "Mover") then
				(
					markerName = ("Marker_"+"mover")
				)
				else
				(
					markerName = ("Marker"+(substring thisBone.name 5 100))
				)
			)
			doesMarkerExist = getNodeByName markerName 
				if doesMarkerExist != undefined do --remove any existing markers
				(
					delete doesMarkerExist
				)
			marker = Point pos:[3.36035,3.35986,0]
			marker.transform = thisBone.transform
			marker.size = 0.1
			marker.cross = on
			marker.centermarker = off
			marker.axistripod = off
			marker.box = off
			marker.wirecolor = green	
			marker.name = markerName
			debugPrint ("Made "+markerName)
			
			lockMarkers marker
		)
		debugPrint "Markers made..."

		unparentMarkers()
		
		--now we ensure the legs are all planar
		for pln = 1 to planarMarkerArray.count do
		(
			customPlanarMarkerArray = planarMarkerArray[pln]
			alignMarkers customPlanarMarkerArray
		)	
		
		parentMarkerNodes()
		
	)
	else
	(
		Messagebox "WARNING! Couldn't find any SKEL joints with which to generate markers." beep:true
	)
	
	wireMarkers connectedMarkerNodes
	
	cui.commandPanelOpen = true
)


fn mirrorMarker selectedMarkers =
(
	undo "Mirror Marker" on
	(
-- 	if selection.count == 1 then
-- 	(
		for s = 1 to selectedMarkers.count do
		(
			selectedMarker = selectedMarkers[s]
			if (substring selectedMarker.name 1 6) == "Marker" do 
			(
				oppositeMarkerName = undefined
				if (substring selectedMarker.name 8 1) == "L" then
				(
					oppositeMarkerName = ((substring selectedMarker.name 1 7)+"R"+(substring selectedMarker.name 9 60))
				)
				else
				(
					if (substring selectedMarker.name 8 1) == "R" then
					(
						oppositeMarkerName = ((substring selectedMarker.name 1 7)+"L"+(substring selectedMarker.name 9 60))
					)
					else
					(
						messagebox ("This node cannot be mirrored as no opposite match found.") beep:true
					)
				)
				
				if oppositeMarkerName != undefined do
				(
					oppositeMarker = getNodeByName oppositeMarkerName
					
					in coordsys world oppositeMarker.position.x = ((in coordsys world selectedMarker.position.x) * -1)
					
					print ("Opposite marker = "+oppositeMarkerName )		
				)
			)
		)
	)
-- 	else
-- 	(
-- 		messagebox ("Please mirror with only one Marker")
-- 	)
)

clearListener()





if ((skelGenGUI != undefined) and (skelGenGUI.isDisplayed)) do
	(destroyDialog skelGenGUI)

rollout skelGenGUI "Mr Skeleton"
(
	checkBox chkDebugPrnt "DebugPrint" checked:true tooltip:"Check to enable debug print output."
	dropDownList ddSkelType "Type" items:ddListArray
	
	button btnFileMarkers "Default Markers" width:160 tooltip:"Create default Markers for selected skeleton type."
	button btnStretchyGen "Stretchy Skeleton" width:160 tooltip:"Create Stretchy dev skeleton."
	button btnSkelGen "Final Skeleton" width:160 tooltip:"Create final Skeleton."
	button btnMirrorMkr "Mirror Marker" width:160 tooltip:"Mirror selected Markers."
	button btnCB_Off "<debug> CB off " width:160 tooltip:"Stretchy bone length callback off."
	button btnAlignMarkers "<debug> Align Markers to Skel" width:160 tooltip:"Generate Marker objects from current skeleton."
	button btnCreateMarkers "<debug> Markers From Skel" width:160 tooltip:"Generate Marker objects from current skeleton."
	button btnGenMarkerFile "<debug> Gen Markers File" width:160 tooltip:"Generate Marker mkr file from current Markers."
	
	on skelGenGUI open do
	(
		skelType = ddListArray[1]
		debugPrint ("skelType defaulting to "+ddListArray[1])
		defaultbonewidth = 0.05
		defaultfinsize = 0.01
		chkDebugPrnt.state = false
		debugPrintVal = chkDebugPrnt.state
	)
	
	on chkDebugPrnt changed theState do
	(
		if chkDebugPrnt.state == false then
		(
			debugPrintVal = false
			print "Debug printing disabled."
		)
		else
		(
			debugPrintVal = true
			print "Debug printing enabled."
		)
	)
	
	on ddSkelType selected i do
	(
		skelType = ddListArray[i]
		debugPrint ("You picked "+skelType)		
		defineSkeletonSettings skelType
	)
	
	
	on btnFileMarkers pressed do --Default Markers
	(
		if skelType != ddListArray[1] then
		(		
			defineSkeletonSettings skelType 			
			
			createMarkers true
-- 			buildNewMarkerSet()
		)
		else
		(
			messagebox "Please make a valid skeleton type selection"
			print "Please make a valid skeleton type selection"
		)				
	)
	
	on btnStretchyGen pressed do --Stretchy Skeleton
	(
		if skelType != ddListArray[1] then
		(	
			bonePrefix = "Stretchy"
			removeExistingSkeletonData()
			
			defineSkeletonSettings skelType 			
			createMarkerArrays()
-- 			createStretchyRig()
			createSkeleton bonePrefix true
		)
		else
		(
			messagebox "Please make a valid skeleton type selection"
			print "Please make a valid skeleton type selection"
		)		
	)
	
	on btnSkelGen pressed do --Final Skeleton
	(
		if skelType != ddListArray[1] then
		(		
			bonePrefix = "SKEL"
			--now we need ot get rid of all existing SKEL nodes
			removeExistingSkeletonData()
		
			defineSkeletonSettings skelType 						
			createMarkerArrays()
			removeStretchyRig()
			print ("Beginning Final skeleton generation...")
			
			createSkeleton bonePrefix false
			
			removeMarkerObjects()
		)
		else
		(
			messagebox "Please make a valid skeleton type selection"
			print "Please make a valid skeleton type selection"
		)		
	)
	
	on btnMirrorMkr pressed do --Mirror Markers
	(
		mirrorMarker (selection as array)
	)

	on btnCB_Off pressed do --<debug> CallBack off 
	(
		removeStretchyCallBack()
	)	

	on btnAlignMarkers pressed do
	(
		alignMarkersToSkel()
	)
	
	on btnCreateMarkers pressed do --create markers from existing skeleton
	(
		if skelType != ddListArray[1] then
		(
			defineSkeletonSettings skelType 			
			createMarkers false
		)
		else
		(
			messagebox "Please make a valid skeleton type selection"
			print "Please make a valid skeleton type selection"
		)		
	)
	
	on btnGenMarkerFile pressed do
	(
		filein RsConfigGetWildwestDir() + "script/max/Rockstar_North/character/Rigging_tools/skeletonGen/buildMarkerArrays.ms"
	)
)

CreateDialog skelGenGUI width:175 pos:[1400, 100] 