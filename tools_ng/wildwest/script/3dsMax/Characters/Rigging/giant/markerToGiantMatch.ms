-- Load the common maxscript functions 
--include "rockstar/export/settings.ms" -- This is SLOW! 
filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()
theProjectConfig = RsConfigGetProjBinConfigDir()


-- Load common functions	
filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_common.ms")
filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_bone_tagger.ms")
filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_Rigging.ms")
filein (theProjectRoot + "tools/dcc/current/max2011/scripts/pipeline/util/xml.ms")





global runningAsGiantSpot = true

giantToMarkerArray = #(--matched array f giant and corresponding marker to align to. Must be ordered hierarchically
	#(--array of giant bones
$root,
$r_up_leg,
$r_low_leg,
$r_foot,
$r_toes,
$l_up_leg,
$l_low_leg,
$l_foot,
$l_toes,
$torso_1,		
$torso_2,
$torso_3,
$torso_4,
$neck_1,
$head,
$r_shoulder,
$r_up_arm,
$r_low_arm,
$r_hand,
$r_up_fing_1,
$r_mid_fing_1,
$r_low_fing_1,
$r_low_fing_1,
$r_up_fing_2,
$r_mid_fing_2,
$r_low_fing_2,		
$r_up_fing_3,
$r_mid_fing_3,
$r_low_fing_3,	
$r_up_fing_4,
$r_mid_fing_4,
$r_low_fing_4,		
$r_up_fing_5,
$r_mid_fing_5,
$r_low_fing_5,		
$l_shoulder,
$l_up_arm,
$l_low_arm,
$l_hand,
$l_up_fing_1,
$l_mid_fing_1,
$l_low_fing_1,
$l_low_fing_1,
$l_up_fing_2,
$l_mid_fing_2,
$l_low_fing_2,		
$l_up_fing_3,
$l_mid_fing_3,
$l_low_fing_3,	
$l_up_fing_4,
$l_mid_fing_4,
$l_low_fing_4,		
$l_up_fing_5,
$l_mid_fing_5,
$l_low_fing_5					
		),
	#(--array of stretchy skeleton markers
		$Marker_Pelvis,
		$Marker_R_Thigh,
		$Marker_R_Calf,
		$Marker_R_Foot,
		$Marker_R_Toe0,
		$Marker_L_Thigh,
		$Marker_L_Calf,
		$Marker_L_Foot,
		$Marker_L_Toe0,
		$Marker_Spine0,
		$Marker_Spine1,
		$Marker_Spine2,
		$Marker_Spine3,
		$Marker_Neck1,
		$Marker_Head,
		$Marker_R_Clavicle,
		$Marker_R_UpperArm,
		$Marker_R_Forearm,
		$Marker_R_Hand,
		$Marker_R_Finger00,
		$Marker_R_Finger01,
		$Marker_R_Finger02,
		$Marker_R_Finger0Nub,
		$Marker_R_Finger10,
		$Marker_R_Finger11,
		$Marker_R_Finger12,
		$Marker_R_Finger20,
		$Marker_R_Finger21,
		$Marker_R_Finger22,		
		$Marker_R_Finger30,
		$Marker_R_Finger31,
		$Marker_R_Finger32,			
		$Marker_R_Finger40,
		$Marker_R_Finger41,
		$Marker_R_Finger42,	
		$Marker_L_Clavicle,
		$Marker_L_UpperArm,
		$Marker_L_Forearm,
		$Marker_L_Hand,
		$Marker_L_Finger00,
		$Marker_L_Finger01,
		$Marker_L_Finger02,
		$Marker_L_Finger0Nub,
		$Marker_L_Finger10,
		$Marker_L_Finger11,
		$Marker_L_Finger12,
		$Marker_L_Finger20,
		$Marker_L_Finger21,
		$Marker_L_Finger22,		
		$Marker_L_Finger30,
		$Marker_L_Finger31,
		$Marker_L_Finger32,			
		$Marker_L_Finger40,
		$Marker_L_Finger41,
		$Marker_L_Finger42		
		)
	)

	
fingerMarkerArray = #(

#($Marker_R_Finger00, $Marker_R_Finger01),
#($Marker_R_Finger01, $Marker_R_Finger02),	
#(	$Marker_R_Finger02, $Marker_R_Finger0Nub),
#($Marker_R_Finger10, $Marker_R_Finger11),
#($Marker_R_Finger11, $Marker_R_Finger12),	
#(	$Marker_R_Finger12, $Marker_R_Finger1Nub),
#($Marker_R_Finger20, $Marker_R_Finger21),
#($Marker_R_Finger21, $Marker_R_Finger22),	
#($Marker_R_Finger22, $Marker_R_Finger2Nub),
#($Marker_R_Finger30, $Marker_R_Finger31),
#($Marker_R_Finger31, $Marker_R_Finger32),	
#($Marker_R_Finger32, $Marker_R_Finger3Nub),
#($Marker_R_Finger40, $Marker_R_Finger41),
#($Marker_R_Finger41, $Marker_R_Finger42),	
#($Marker_R_Finger42, $Marker_R_Finger4Nub),
#($Marker_L_Finger00, $Marker_L_Finger01),
#($Marker_L_Finger01, $Marker_L_Finger02),	
#($Marker_L_Finger02, $Marker_L_Finger0Nub),
#($Marker_L_Finger10, $Marker_L_Finger11),
#($Marker_L_Finger11, $Marker_L_Finger12),	
#($Marker_L_Finger12, $Marker_L_Finger1Nub),
#($Marker_L_Finger20, $Marker_L_Finger21),
#($Marker_L_Finger21, $Marker_L_Finger22),
#($Marker_L_Finger22, $Marker_L_Finger2Nub),
#($Marker_L_Finger30, $Marker_L_Finger31),
#($Marker_L_Finger31, $Marker_L_Finger32),
#($Marker_L_Finger32, $Marker_L_Finger3Nub),
#($Marker_L_Finger40, $Marker_L_Finger41),
#($Marker_L_Finger41, $Marker_L_Finger42),
#($Marker_L_Finger42, $Marker_L_Finger4Nub),

#($Marker_L_Toe0, $Marker_L_Toe0Nub),
#($Marker_R_Toe0, $Marker_R_Toe0Nub)	
	)



gtaNodesL = #($HAND_ROOT_LHand,$HAND_SKEL_L_Finger20, $HAND_SKEL_L_Finger21, $HAND_SKEL_L_Finger22)
gtaNodesR = #($HAND_ROOT_RHand,$HAND_SKEL_R_Finger20, $HAND_SKEL_R_Finger21, $HAND_SKEL_R_Finger22)

giantNodes = #($Marker_L_Hand,$Marker_L_Finger20, $Marker_L_Finger21, $Marker_L_Finger22)
	
giantMarkers = #($Marker_L_Forearm, $Marker_L_Hand)	
gtaMarkers = #($HAND_SKEL_L_Forearm, $HAND_ROOT_LHand)	
	
mirrorTheseMarkers = #($Marker_R_Thigh, $Marker_R_Calf, $Marker_R_Foot, $Marker_R_Toe0, $Marker_R_Toe0Nub, $Marker_R_Clavicle, $Marker_R_UpperArm, $Marker_R_Forearm, $Marker_R_Hand, $Marker_R_Finger00, $Marker_R_Finger01, $Marker_R_Finger02, $Marker_R_Finger0Nub, $Marker_R_Finger40, $Marker_R_Finger41, $Marker_R_Finger42, $Marker_R_Finger4Nub, $Marker_R_Finger30, $Marker_R_Finger31, $Marker_R_Finger32, $Marker_R_Finger3Nub, $Marker_R_Finger20, $Marker_R_Finger21, $Marker_R_Finger22, $Marker_R_Finger2Nub, $Marker_R_Finger10, $Marker_R_Finger11, $Marker_R_Finger12, $Marker_R_Finger1Nub, $Marker_R_HandEND)

giantDataToDelete = #($root, $waist_dum, $torso_1, $torso_2, $torso_3, $torso_4, $torso_5, $torso_6, $torso_7, $neck_1, $neck_2, $neck_3, $head, $l_shoulder_dum, $l_shoulder, $l_up_arm, $l_up_arm_twist, $l_low_arm, $l_low_arm_twist, $l_hand, $l_hand_1_dum, $l_hand_1, $l_up_fing_1, $l_mid_fing_1, $l_low_fing_1, $l_hand_2_dum, $l_hand_2, $l_up_fing_2, $l_mid_fing_2, $l_low_fing_2, $l_hand_3_dum, $l_hand_3, $l_up_fing_3, $l_mid_fing_3, $l_low_fing_3, $l_hand_4_dum, $l_hand_4, $l_up_fing_4, $l_mid_fing_4, $l_low_fing_4, $l_hand_5_dum, $l_hand_5, $l_up_fing_5, $l_mid_fing_5, $l_low_fing_5, $r_shoulder_dum, $r_shoulder, $r_up_arm, $r_up_arm_twist, $r_low_arm, $r_low_arm_twist, $r_hand, $r_hand_1_dum, $r_hand_1, $r_up_fing_1, $r_mid_fing_1, $r_low_fing_1, $r_hand_2_dum, $r_hand_2, $r_up_fing_2, $r_mid_fing_2, $r_low_fing_2, $r_hand_3_dum, $r_hand_3, $r_up_fing_3, $r_mid_fing_3, $r_low_fing_3, $r_hand_4_dum, $r_hand_4, $r_up_fing_4, $r_mid_fing_4, $r_low_fing_4, $r_hand_5_dum, $r_hand_5, $r_up_fing_5, $r_mid_fing_5, $r_low_fing_5, $l_up_leg_dum, $l_up_leg, $l_low_leg, $l_foot, $l_toes, $r_up_leg_dum, $r_up_leg, $r_low_leg, $r_foot, $r_toes, $root_mesh)

operatingObjects = #()
	
	
	
---------------------------------------------------	------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------	
---------------------------------------------------	------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--HAVING TO COPY ALL THIS CLOBBER FROM THE BUILD PED RIG SCRIPT COS I CANT GET IT TO EVALUATE DURING A FILEIN	

-- *****************************************************************
-- *****************************************************************
-- Set up some variables and arrays for the rig
-- *****************************************************************

zaxis = [0,-1,0]
boneTagArray =#()
BoneNameArray=#()


-- Colours, just some useful defaults
colourCentral = (color 0 169 255) 
colourLeft = (color 112 255 0) 
colourRight = (color 197 0 0) 
colourRoot = (color 67 34 34) 
rollColour = (color 255 127 0)
dampenColour = (color 90 50 80)
physicsColour = (color 127 0 127)
helperColour = (color 108 8 136)
etmColour = (color 228 153 184)
bulgehelpercolour = (color 255 0 255)


-- useful default widths
defaultbonewidth = 0.05
defaultfinsize = 0.01
thinbone = 0.005
nofin = 0
smalldummy = 0.02
defaultTwist = 90

-- These are angle offsets for creating the finger bones.
DEFAULTfingertwists = #(90,10,0,-15,-25)
fingertwists = DEFAULTfingertwists 


-- Some text strings to parse
dropprefix = "Marker_"
boneprefix ="SKEL_" -- I prefer Skel


neckcount = 1 -- Default neck bones.


-- Define a struct to hold mass deform data
-- Use more structs!
struct massDeform (Xval =0, Yval=0, Zval=0, clampXmin=0, clampYmin=0, clampZmin=0, clampXmax=0, clampYmax=0, clampZmax=0)



rootmarkers = #()
spinemarkers = #()

leftlegmarkers = #()
rightlegmarkers = #()
leftfootmarkers = #()
rightfootmarkers = #()

leftarmmarkers = #()
rightarmmarkers = #()

lefthandmarkers1 = #()
lefthandmarkers2 = #()
lefthandmarkers3 = #()
lefthandmarkers4 = #()
lefthandmarkers5 = #()

righthandmarkers1 = #()
righthandmarkers2 = #()
righthandmarkers3 = #()
righthandmarkers4 = #()
righthandmarkers5 = #()

-- cgn = #(#(),#())
-- *****************************************************************
-- it's functions time. Sexy sexy function time.
-- *****************************************************************


-- Load the marker arrays
fn loadMarkerArrays = (
	
	test1 = (theWildWest + "etc/config/characters/Ped_Rig_Bone_Tag_Mapping.dat") as string

	test2 = "include \"" + test1 +"\""
	execute test2
	
	
)



-- Delete any bones (and IK)
fn deleteAllRigstuff = (
	try 
	(	
		selectByWildcard boneprefix
		delete $
	)
	catch()
	try (delete $'*IK*')catch()
	try (delete $'PH_*') catch()
	try (delete $'PD_*') catch()
	try (delete $'exptm_*') catch ()
	try (delete $'RB_*') catch ()
	try (delete $'MH_*') catch ()
	try (delete $'SM_*') catch ()
	try (delete $'ORIGINAL*') catch ()
	try (delete $'Extra*') catch ()
	try (delete $'MANIP *') catch ()
	try (delete $'*_NUB') catch ()
)







	

	
-- ***********************************************************************************************
-- ***********************************************************************************************
-- IK STUFF


-- Align the fingers along a plane.
fn alignFingers markerarray = 
(
	pointA = markerArray[1].pos
	pointB = markerArray[4].pos
	pointC = inbetweenpoint markerArray[2].pos markerArray[3].pos 0.5 -- Plane to midpoint of both finger joints
	pointD = markerArray[2].pos
	pointE = markerArray[3].pos

	markerArray[2].pos= pointPlaneProj pointA pointB pointC pointD	
	markerArray[3].pos = pointPlaneProj pointA pointB pointC pointE	
)	



-- We need the limbs to be straight. I align then by projecting them onto a plane.	
-- horrible bits of hardcoded vales in here!
-- clean this!
fn fixIKmarkers = (
	-- find a correct knee for IK
	pointA = $'Marker_L_Thigh'.pos
	pointB = $'Marker_L_Foot'.pos
	pointC = $'Marker_L_Foot'.pos + [0,1,0]
	pointD = $'Marker_L_Calf'.pos

	newpos = pointPlaneProj pointA pointB pointC pointD	

	buildPointHelper "ORIGINAL L KNEE" $'Marker_L_Calf'.pos smalldummy helpercolour
	$'Marker_L_Calf'.pos = newpos
	
	
	pointA = $'Marker_R_Thigh'.pos
	pointB = $'Marker_R_Foot'.pos
	pointC = $'Marker_R_Foot'.pos + [0,1,0]
	pointD = $'Marker_R_Calf'.pos

	newpos = pointPlaneProj pointA pointB pointC pointD	
	
	buildPointHelper "ORIGINAL R KNEE" $'Marker_R_Calf'.pos smalldummy helpercolour
	$'Marker_R_Calf'.pos = newpos
	
	
	pointA = $'Marker_L_UpperArm'.pos
	pointB = $'Marker_L_Hand'.pos
	pointC = $'Marker_L_Hand'.pos + [0,1,0]
	pointD = $'Marker_L_Forearm'.pos

	newpos = pointPlaneProj pointA pointB pointC pointD	
	
	buildPointHelper "ORIGINAL L ELBOW" $'Marker_L_Forearm'.pos smalldummy helpercolour
	$'Marker_L_Forearm'.pos = newpos
	
	
	pointA = $'Marker_R_UpperArm'.pos
	pointB = $'Marker_R_Hand'.pos
	pointC = $'Marker_R_Hand'.pos + [0,1,0]
	pointD = $'Marker_R_Forearm'.pos

	newpos = pointPlaneProj pointA pointB pointC pointD	
	
	buildPointHelper "ORIGINAL R ELBOW" $'Marker_R_Forearm'.pos smalldummy helpercolour
	$'Marker_R_Forearm'.pos = newpos
	
	
	-- Arrange fingers along plane
	alignFingers lefthandmarkers1
	alignFingers lefthandmarkers2
	alignFingers lefthandmarkers3
	alignFingers lefthandmarkers4
	alignFingers lefthandmarkers5
	
	alignFingers righthandmarkers1
	alignFingers righthandmarkers2
	alignFingers righthandmarkers3
	alignFingers righthandmarkers4
	alignFingers righthandmarkers5
	
)	
	



-- ***********************************************************************************************
-- ***********************************************************************************************
	


-- Mirroring markers makes the rig easier to set up
fn mirrorSelectedByName = (
	-- Get the names of all the selected markers, find their opposites
	selectedMarkers = #()
	selectedMarkerspos = #()
	mirrorMarkers = #()
	for m = 1 to selection.count do
	(
			mkname = selection[m].name
			mkpos =selection[m].pos
			append selectedMarkers mkname
			append selectedMarkerspos mkpos
		
			-- Replace "_L_" with "_R_" and vice versa
			mkprefix=substring mkname 1 8 as string
			mksuffix= substring mkname 9 255 as string
			
			newPrefix=mkprefix
		
			if mkprefix == "Marker_L" then newPrefix= "Marker_R"
			else if mkprefix == "Marker_R" then newPrefix= "Marker_L"
			
			mrname= newPrefix + mksuffix
			append mirrorMarkers mrname
	)
	
	
	clearSelection()
	
	select $'Marker*'
	
	for m = 1 to $.count do
	(
		markerToCheck = $[m].name
		
		for i = 1 to mirrorMarkers.count do
		(		
				if markerToCheck == mirrorMarkers[i] then
				(
						$[m].pos = selectedMarkerspos [i] * [-1,1,1]
				)
		)
	)

	
)



-- This function builds the bones chain, then aligns the marker to the new bone.
fn buildbonechain markerarray chainparent bonecolour tagbase bwidth bfinsize xtwist = 
(
	transTaggedBones = #( --array of bones which need to have export trans tag added to them
		"SKEL_L_Forearm",
		"SKEL_R_Forearm",
		"SKEL_L_Hand",
		"SKEL_R_Hand"
		)
	for i = 1 to (markerarray.count-1) do	
	(
		-- Construct a bone name 
		bonename = markerarray[i].name
		bonename = boneprefix + (trimleft bonename dropprefix)
	    
		-- Start and end points, taken from the array	
		mks = markerarray[i].pos --startPoint
		mke = markerarray[i+1].pos --endPoint
	

		-- User defined properties tag -  May be dropped if code drops tags
		--udpt = (tagbase+i) as string

		-- UPDATE June 2009
		-- Tags are created from a lookup now

		
		udpt = findBoneTag bonename
		
		
		-- Hardcoded at the minute
		-- should be handled better than this.
--	WHYWHYWHYWHYWHYWHYWHYWHYWHYWHYWHY???????????????????????????
		if (bonename == "SKEL_L_Foot") or (bonename == "SKEL_R_Foot")   then 
		(
				mke.x = mks.x
		)
		
		if (bonename == "SKEL_L_Toe0") or (bonename == "SKEL_R_Toe0")   then 
		(
				PRINT "TOES!"
				mks.x = chainparent.pos.x
				mke.x = mks.x
		)	




		-- Build the bone and set it to be the parent for the next bone. 
		chainparent = buildNewBoneRA bonename udpt mks mke bwidth bfinsize bonecolour chainparent xtwist -1
		
				-- UPDATE Nov 2010
		-- need to do a test against an array of bone names which need ExportTrans = true tag on them
		for tB = 1 to transTaggedBones.count do
		(
			if boneName == (transTaggedBones[tb]) do
			(
				print ("boneName = "+bonename+"\n"+" tb = "+transTaggedBones[tb])
				udpt1 = findBoneTag bonename
				print ("udpt1 = "+udpt1)
				udpt2 = ("exportTrans = true")
				print ("udpt2 = "+udpt2 )
				print ("Final udtp = "+(udpt1+"\n"+udpt2))
				udpt = (udpt1+"\n"+udpt2)
				
				boneToTag = (getNodeByName boneName)
				setUserPropBuffer boneToTag ("tag = "+udpt1+"\r\n"+udpt2)
			)
-- 			else
-- 			(
-- 				udpt = findBoneTag bonename
-- 			)
		)
	)
)


-- This function builds the bones chain, then aligns the marker to the new bone. THIS IS FOR GIANT SKELETON CREATION
-- fn buildbonechainGiant markerarray chainparent bonecolour tagbase bwidth bfinsize xtwist = 
fn buildbonechainGiantOLD markerarray chainparent bonecolour tagbase bwidth bfinsize xtwist = 
(
	transTaggedBones = #( --array of bones which need to have export trans tag added to them
		"SKEL_L_Forearm",
		"SKEL_R_Forearm",
		"SKEL_L_Hand",
		"SKEL_R_Hand"
		)
		
	
	cgN = #(
	#( --actual markers for bones to be created
		"Marker_R_Thigh",
		"Marker_R_Calf",
		"Marker_R_Foot",
		"Marker_R_Toe0",
		"Marker_R_Toe0Nub",
		"Marker_L_Thigh",
		"Marker_L_Calf",
		"Marker_L_Foot",
		"Marker_L_Toe0",
		"Marker_L_Toe0Nub"
		),
	#( --parents of the nodes in element one
		"Skel_Pelvis",
		"Marker_R_Thigh",
		"Marker_R_Calf",
		"Marker_R_Foot",
		"Marker_R_Toe0",
		"Skel_Pelvis",
		"Marker_L_Thigh",
		"Marker_L_Calf",
		"Marker_L_Foot",
		"Marker_L_Toe0"
		)
	)	
	
	for i = 1 to (markerarray.count-1) do	
	(
		-- Construct a bone name 
		bonename = markerarray[i].name
		bonename = boneprefix + (trimleft bonename dropprefix)
		
		for b = 1 to cgn[1].count do
		(
			print ("Current BONENAME = "+boneName)
-- 			if boneName (cgn[1][1]) or (cgn[1][2]) or (cgn[1][3] ) or (cgn[1][4]) or (cgn[1][5]) or (cgn[1][6]) or (cgn[1][7]) or (cgn[1][8]) or (cgn[1][9]) or (cgn[1][10]) then
			if (boneName != cgn[1][1]) or (boneName != cgn[1][2]) or (boneName != cgn[1][3]) or (boneName != cgn[1][4]) or (boneName != cgn[1][5]) or (boneName != cgn[1][6]) or (boneName != cgn[1][7]) or (boneName != cgn[1][8]) or (boneName != cgn[1][9]) or (boneName != cgn[1][10]) then
-- 			if boneName != (cgn[1][1] ) then
			(
				print ("Normal = "+boneName)				
-- 				bonename = boneprefix + (trimleft bonename dropprefix)
				
				-- Start and end points, taken from the array	
				mks = markerarray[i].pos --startPoint
				mke = markerarray[i+1].pos --endPoint
			

				-- User defined properties tag -  May be dropped if code drops tags
				--udpt = (tagbase+i) as string

				-- UPDATE June 2009
				-- Tags are created from a lookup now

				
				udpt = findBoneTag bonename

				-- Build the bone and set it to be the parent for the next bone. 
				chainparent = buildNewBoneRA bonename udpt mks mke bwidth bfinsize bonecolour chainparent xtwist -1
			)
			else --ok the node is a giant leg one so we need to buidl differently
			(
-- 				messagebox ("hit the else with "+boneName)
				startNode = getNodeByName cgn[1][b]
				
				if (b+1) > cgn[1].count then
				()
				else
				(
					

					print ("SPECIAL FOUND = "+boneName)					
					--need to put something in here to ensure we dont match a right node with a left node
					endNode = getNodeByName cgn[1][b+1]
					createdBone = boneSys.createBone startNode.pos endNode.pos [1,0,0]
					createdBone.width = bwidth 
					createdBone.height = bwidth 
					createdBone.sidefins = on
					createdBone.sidefinssize = bfinsize 
				)
			)
		
		)
				-- UPDATE Nov 2010
		-- need to do a test against an array of bone names which need ExportTrans = true tag on them
		for tB = 1 to transTaggedBones.count do
		(
			if boneName == (transTaggedBones[tb]) do
			(
-- 				print ("boneName = "+bonename+"\n"+" tb = "+transTaggedBones[tb])
				udpt1 = findBoneTag bonename
-- 				print ("udpt1 = "+udpt1)
				udpt2 = ("exportTrans = true")
-- 				print ("udpt2 = "+udpt2 )
-- 				print ("Final udtp = "+(udpt1+"\n"+udpt2))
				udpt = (udpt1+"\n"+udpt2)
				
				boneToTag = (getNodeByName boneName)
				setUserPropBuffer boneToTag ("tag = "+udpt1+"\r\n"+udpt2)
			)
-- 			else
-- 			(
-- 				udpt = findBoneTag bonename
-- 			)
		)
	)
)

fn fixGiantToes markerNub markerPar = --little tmp hack for orienting toe ends
(
	--markerPar would be the toe marker
	--markerNub would be the toe nub used to define length of the toes
	
	in coordsys world markerNub.rotation = in coordsys world markerPar.rotation
	in coordsys parent markerNub.position = [0,0,0]

	--now offset the position of the toe node so the toes have some length
	parPosY = markerPar.position.controller.y_position
	in coordsys parent markerNub.position = [0,0,0.1]
		
	--may need to do some funky unlinking cos max is shit
	markerParParent = markerPar.parent 
	markerPar.parent = undefined
	markerNub.parent = undefined

	-- now we set the height of the toe end marker to match the toe marker
	PPos = in coordsys world markerPar.position.controller.z_position
	in coordsys world markerNub.position.controller.z_position = Ppos
		
	markerPar.parent = markerParParent
	markerNub.parent = markerPar

)

fn buildGiantBits bwidth bfinsize = --hacky workaround to get legs and feet to build properly off giantScale characters
(
	
	--first delete the created legs and feet
	oldBoneNames = #( --array of previously created bone names we need to delete
		"Skel_L_Thigh",
		"Skel_L_Calf",
		"Skel_L_Foot",
		"Skel_L_Toe0",
		"Skel_R_Thigh",
		"Skel_R_Calf",
		"Skel_R_Foot",
		"Skel_R_Toe0"
	)
	
	cgN = #( --array of markers used to regenerate legs and feet
	#( --actual markers for bones to be created
		"Marker_R_Thigh",
		"Marker_R_Calf",
		"Marker_R_Foot",
		"Marker_R_Toe0",
		"Marker_R_Toe0Nub",
		"Marker_L_Thigh",
		"Marker_L_Calf",
		"Marker_L_Foot",
		"Marker_L_Toe0",
		"Marker_L_Toe0Nub"
		),
	#( --parents of the nodes in element one, used during reparenting
		"Skel_Pelvis",
		"Skel_R_Thigh",
		"Skel_R_Calf",
		"Skel_R_Foot",
		"Skel_R_Toe0",
		"Skel_Pelvis",
		"Skel_L_Thigh",
		"Skel_L_Calf",
		"Skel_L_Foot",
		"Skel_L_Toe0"
		)		
	)	
	
-- 	savemaxfile "c:/skins/giant_prefeet.max"
	
	for oB = 1 to oldBoneNames.count do
	(
		boneToDelete = getNodeByName oldBoneNames[oB]
		if boneToDelete != undefined do
		(
			print  ("Deleted old "+boneToDelete.name)
-- 			messagebox ("Deleted old "+boneToDelete.name)			
			delete boneToDelete
		)
	)
	
	--sort out the orientation of the toe markers
	fixGiantToes $Marker_L_Toe0Nub $Marker_L_Toe0 
	
	fixGiantToes $Marker_R_Toe0Nub $Marker_R_Toe0 
	
	
	--ok now we have dleeted legs and feet we need to regen
	for b = 1 to cgn[1].count do
	(
		startNode = getNodeByName cgn[1][b]
		
		boneColour = undefined
		bonename = startNode.name
		bonename = boneprefix + (trimleft bonename dropprefix)
				
		if (substring startNode.name 14 3) != "Nub" do
		(		
			
			--need to put something in here to ensure we dont match a right node with a left node
			endNode = getNodeByName cgn[1][b+1]
			createdBone = boneSys.createBone startNode.pos endNode.pos [0,0,1]
			createdBone.name = boneName
			createdBone.width = bwidth 
			createdBone.height = bwidth 
			createdBone.sidefins = on
			createdBone.sidefinssize = bfinsize 
			
			if (substring createdBone.name 6 1) == "R" then
			(
				createdBone.wirecolor = (color 197 0 0)
			)
			else
			(
				createdBone.wirecolor = (color 112 255 0)
			)
			
			nodesParent = getNodeByName cgn[2][b]
			markerParent = getNodeByName cgn[1][b]
			
			--this will align the thigh and knees to match their marker
			if (startNode.name == cgn[1][1]) or (startNode.name == cgn[1][2]) or (startNode.name == cgn[1][6]) or (startNode.name == cgn[1][7]) then 
			(
				createdBone.parent = markerParent
				in coordsys parent createdBone.rotation.controller.X_Rotation = 90
				in coordsys parent createdBone.rotation.controller.Y_Rotation = 0
				in coordsys parent createdBone.rotation.controller.Z_Rotation = -90	
			)
			else --ok so we know we have a foot or toe bone which need different orientations because we do not know if the toe marker is oriented correctly 
			(
				if (substring createdBone.name 8 3) != "Toe" then
				(
					in coordsys local createdBone.rotation.controller.X_Rotation = 90
				)
				else
				(
					in coordsys local createdBone.rotation.controller.X_Rotation = -90
				)
			)
			
			
			createdBone.parent = nodesParent
			currsel = selection
			clearSelection()
			select createdBone
			freezetransform()
			clearSelection()
			select currsel
			
			boneName = createdBone.name
			--now we need to add bone tags
			udpt = findBoneTag bonename
			setUserPropBuffer createdBone ("tag = " + udpt)
		)	
	)
)	




-- A function to split and relink the neck to set the number of bones.
-- Rick, May 2009: this is a bit messy and can probably be cleaned up.
fn neckchainsplit neckspinnervalue =
(
	howmanyneck = neckspinnervalue
	
	-- No matter how many bones, we always start and end at the same point.
	-- Update this later to read from datafile and use the bone tags
	neckstart = (getnodebyname (boneprefix +"Neck1")).pos
	neckend =  (getnodebyname (boneprefix +"Head")).pos
	
	try (
		selectByWildcard (boneprefix + "Neck")
		delete $
	) catch ()
	
	-- Create an empty array to hold any inbetween points.
	neckposarray =#()
	
	-- Find the first point along the new neck hierarchy
	neckjump = 1/howmanyneck as float
	nbpos =  (inbetweenpoint neckstart neckend neckjump)

	-- Haw far is that from the start point? Each jump will be the same.
	nbjumpstep = nbpos - neckstart
	
	baseline = [0,0,0]
	
	-- Now fill the array off all tweenpoints
	for x = 1 to howmanyneck do
	(
		baseline = baseline + nbjumpstep
		append neckposarray (baseline + neckstart)
	)
	
	-- Append start and end points
	fullneckchain = #()
	append fullneckchain neckstart
	
	na = neckposarray.count
	na = na-1
	
	for i = 1 to na do
	(
			append fullneckchain neckposarray[i]
	)
	append fullneckchain neckend
	
	
	print fullneckchain
	
	bonecolour = colourcentral  -- The colour to use for the bones
	chainparent = (getnodebyname (boneprefix +"Spine3")) -- The parent of the chain.

	p = fullneckchain.count
	p=p-1
	
	for b = 1 to p do
	(
		bonename = boneprefix + "Neck_" + b as string
		udpt = findBoneTag bonename -- new.
		mks = fullneckchain[b]
		mke = fullneckchain[b+1]
		
		chainparent = buildNewBoneRA bonename udpt mks mke 0.02 0.005 bonecolour chainparent 90 -1
	)
	
	-- parent the head bone to the last neck bone
	(getnodebyname (boneprefix +"Head")).parent = chainparent
	
)	



-- The main loop
-- Builds the core rig from the marker sets.
fn buildRigFM = (
	-- *****************************************************************
	-- Begin constructing the skeleton.

	-- Delete the old stuff first!
	deleteAllRigStuff ()
	
	-- *****************************************************************
	-- *****************************************************************

	rootbonename = boneprefix + "ROOT"
	
	--messagebox ("Rootmarkers count = "+(rootMarkers.count as string))
	
	-- We used to build the root where the markers are
	-- but now we build the root where the PELVIS is, and rotate it too.
	-- OLD BIT, kept for reference
	--rootbonestart= rootmarkers[1].pos
	--rootboneend= rootmarkers[1].pos + [0,0,0.05]
	
	-- NEW VERSION
	rootbonestart= rootmarkers[2].pos + [0,0,0.05]
	rootboneend= rootmarkers[2].pos + [0,0,-0.02]
	
	-- Set the bone metadata
	btag = findBoneTag rootbonename
	currentparent=undefined
	
	-- Build the bone
	skelroot = buildNewBoneRA rootbonename btag rootbonestart rootboneend 0.01 defaultfinsize colourRoot currentparent -90 -1
	
	-- A root rotation fixup is required for MotionBuilder
	rootRotationFixup = eulerangles 0 -90 180
	rotate skelroot rootRotationFixup
	
	-- Set the root bone to be the parent for the next part of the rig
	currentparent = (getnodebyname rootbonename)


	-- Create a Pelvis bone
	pelvisStart = rootmarkers[2].pos + [0,0,0.05]
	pelvisEnd = rootmarkers[2].pos + [0,0,-0.05]
	
	btag = findBoneTag (boneprefix+ "Pelvis")
	pelvis = buildNewBoneRA (boneprefix+ "Pelvis") btag pelvisStart pelvisEnd 0.05 defaultfinsize colourcentral currentparent defaultTwist -1
	
	-- Because of the MotionBuilder fixup, we create another bone to sit between the Root and the Spine
	-- I call it Spine_Root
	
	spineRootStart = rootmarkers[2].pos + [0,0,0.05]
	SpineRootEnd = rootmarkers[2].pos + [0,0,0.08]
	
	btag = findBoneTag (boneprefix+ "Spine_Root")
	spineroot = buildNewBoneRA (boneprefix+ "Spine_Root") btag spineRootStart spineRootEnd 0.02 defaultfinsize colourcentral currentparent defaultTwist -1
	
	currentparent =  spineroot
	

		
	-- *****************************************************************
	-- The following chains all follow the same formula:
	-- * Pick an array of marker points
	-- * Set a parent
	-- * Set a colour
	-- * Set a base number for tagging from


	-- Build the Spine chain
	markerarray = spinemarkers 	-- Which array of markers to use
	bonecolour = colourcentral  -- The colour to use for the bones
	chainparent = currentparent	-- The parent of the chain.
	buildbonechain markerarray chainparent bonecolour 11 defaultbonewidth 0.05 90


	-- Build the Left Leg
	markerarray= leftlegmarkers 	-- Which array of markers to use
	bonecolour = colourleft
	buildbonechain markerarray (getnodebyname (boneprefix +"Pelvis")) bonecolour 1 defaultbonewidth defaultfinsize defaultTwist

	-- FEET NEED ADJUSTING!
	markerarray= leftfootmarkers 	-- Which array of markers to use
	bonecolour = colourleft
	buildbonechain markerarray (getnodebyname (boneprefix +"L_Calf")) bonecolour 3 defaultbonewidth defaultfinsize defaultTwist



	-- Build the Right Leg
	markerarray= rightlegmarkers 	-- Which array of markers to use
	bonecolour = colourright
	buildbonechain markerarray (getnodebyname (boneprefix +"Pelvis")) bonecolour 6 defaultbonewidth defaultfinsize defaultTwist

	markerarray= rightfootmarkers 	-- Which array of markers to use
	bonecolour = colourright
	buildbonechain markerarray (getnodebyname (boneprefix +"R_Calf")) bonecolour 8 defaultbonewidth defaultfinsize defaultTwist



	-- Build the Left arm
	markerarray= leftarmmarkers 	-- Which array of markers to use
	bonecolour = colourleft
	buildbonechain markerarray  (getnodebyname (boneprefix +"Spine3")) bonecolour 19 defaultbonewidth defaultfinsize defaultTwist
		
	-- Make hand match the forearm
	hand = (getnodebyname (boneprefix +"L_Hand"))
	originalpos = hand.pos
	originalpar = hand.parent
	hand.parent = undefined 	
	hand.transform = originalpar.transform
	hand.pos = originalpos
	hand.parent = originalpar


	-- Build the right arm
	markerarray= rightarmmarkers 	-- Which array of markers to use
	bonecolour = colourright
	buildbonechain markerarray  (getnodebyname (boneprefix +"Spine3")) bonecolour 26 defaultbonewidth defaultfinsize defaultTwist

	-- Make hand match the forearm
	hand = (getnodebyname (boneprefix +"R_Hand"))
	originalpos = hand.pos
	originalpar = hand.parent
	hand.parent = undefined 	
	hand.transform = originalpar.transform
	hand.pos = originalpos
	hand.parent = originalpar	


		


	-- Build the Left hand
	bonecolour = colourleft
	chainparent = (getnodebyname (boneprefix +"L_Hand"))
	buildbonechain lefthandmarkers1 chainparent bonecolour 500 thinbone 0.005 fingertwists[1]
	buildbonechain lefthandmarkers2 chainparent bonecolour 510 thinbone 0.005 fingertwists[2]
	buildbonechain lefthandmarkers3 chainparent bonecolour 520 thinbone 0.005 fingertwists[3]
	buildbonechain lefthandmarkers4 chainparent bonecolour 530 thinbone 0.005 fingertwists[4] 
	buildbonechain lefthandmarkers5 chainparent bonecolour 540 thinbone 0.005 fingertwists[5] 



	-- Build the right hand
	bonecolour = colourright
	chainparent = (getnodebyname (boneprefix +"R_Hand"))
	buildbonechain righthandmarkers1 chainparent bonecolour 600 thinbone 0.005 fingertwists[1]
	buildbonechain righthandmarkers2 chainparent bonecolour 610 thinbone 0.005 -fingertwists[2] 
	buildbonechain righthandmarkers3 chainparent bonecolour 620 thinbone 0.005 -fingertwists[3] 
	buildbonechain righthandmarkers4 chainparent bonecolour 630 thinbone 0.005 -fingertwists[4]
	buildbonechain righthandmarkers5 chainparent bonecolour 640 thinbone 0.005 -fingertwists[5]
	
	
	
	-- ************************************************
	-- ************************************************
	-- fix foot

	 pa = (getnodebyname (boneprefix +"L_Foot")).pos
	 pb = (getnodebyname (boneprefix +"L_Toe0")).pos
	 pc = $'Marker_L_Toe0'.pos
	 
	footlength = distance pa pb
	offsetlength = distance pb pc

	thighswivel = 1/tan (footlength/offsetlength)
	rotate (getnodebyname (boneprefix +"L_Thigh")) (angleaxis thighswivel [0,0,1])
	
	
	 pa = (getnodebyname (boneprefix +"R_Foot")).pos
	 pb = (getnodebyname (boneprefix +"R_Toe0")).pos
	 pc = $'Marker_R_Toe0'.pos
	 
	footlength = distance pa pb
	offsetlength = distance pb pc

-- 	thighswivel = 1/tan (footlength/offsetlength)
	thighswivel = 1/tan (footlength/offsetlength)
	rotate (getnodebyname (boneprefix +"R_Thigh")) (angleaxis -thighswivel [0,0,1])
	

	-- ************************************************
	-- ************************************************
	-- Make the spine3 bigger
	select (getnodebyname (boneprefix +"Spine3"))
	$.width = 0.2


	-- ************************************************
	-- ************************************************
	-- Lets freeze and zero out the rotations on all the bones now
	selectBywildcard boneprefix	
	FreezeTransform()	
	
		
	-- Default is now two neck bones
	neckchainsplit 1		
		--bit hacky this but need to have everything re-frozen once neck bones are made
	selectBywildcard boneprefix	
	FreezeTransform()		
		
	-- ragdollhack()	-- was used as an interim measure.
)







-- The code guys like some helper objects like grip and camera bones.
fn buildCodeHelperObjects = 
(
	try (delete $'PH_*') catch()

	-- Hand Helpers
	-- These are grip bones at the centre of each hand.
	-- Get the hand details
	leftHand= getnodebyname (boneprefix +"L_Hand")
	leftPalmPos = lefthand.center
	rightHand = (getnodebyname (boneprefix +"R_Hand"))
	rightPalmPos = righthand.center
		
	-- Create the helpers, align, position, parent and tag them	
	buildPointHelper "PH_L_Hand" leftPalmPos 0.02 helpercolour
	$'PH_L_Hand'.transform= leftHand.transform
	$'PH_L_Hand'.pos = leftPalmPos
	$'PH_L_Hand'.parent = leftHand
	setUserPropBuffer $'PH_L_Hand' ("tag = " + (findBoneTag "PH_L_Hand") +"\r\n"+ "exportTrans = true")

	buildPointHelper "PH_R_Hand" rightPalmPos 0.02 helpercolour
	$'PH_R_Hand'.transform= rightHand.transform
	$'PH_R_Hand'.pos = rightPalmPos
	$'PH_R_Hand'.parent = rightHand
	setUserPropBuffer $'PH_R_Hand'  ("tag = " + (findBoneTag "PH_R_Hand") +"\r\n"+ "exportTrans = true")
)



	






fn buildSecondarySystem =
(
	-- Build the secondary layers, roll bones, helpers etc.
	
	-- ************************************************
	-- ************************************************

	-- ADD error check here to make sure skeleton exists.
	try
	(
		selectBywildcard boneprefix	
		if selection.count < 5 then return 0
	)
	catch (print "none")
	
	
	-- Build hand helper obejcts
	try
	(delete $PH* ) catch()
	buildCodeHelperObjects()

	
	
	-- ************************************************************
	-- Build the Roll bones - at this stage they are not controlled by anything.
	
	try (delete $'RB_*') catch ()
	
		
	-- Set up positions for all the bones	
	-- Left Leg
	leftThigh = getObjPos (getnodebyname (boneprefix +"L_Thigh"))
	leftKnee = getObjPos (getnodebyname (boneprefix +"L_Calf"))
	leftAnkle = getObjPos (getnodebyname (boneprefix +"L_Foot"))
	LeftThighRollStart = leftThigh
	LeftThighRollEnd = inbetweenpoint leftThigh leftKnee 0.5


	-- Right Leg
	rightThigh = getObjPos (getnodebyname (boneprefix +"R_Thigh"))
	rightKnee = getObjPos (getnodebyname (boneprefix +"R_Calf"))
	rightAnkle = getObjPos (getnodebyname (boneprefix +"R_Foot"))
	RightThighRollStart = rightThigh
	RightThighRollEnd = inbetweenpoint rightThigh rightKnee 0.5


	-- Build these bones
	-- Thigh rolls
	buildNewBoneRA "RB_L_ThighRoll" (findBoneTag "RB_L_ThighRoll") leftThighRollStart leftThighRollEnd 0.1 0.02 rollcolour (getnodebyname (boneprefix +"Pelvis")) 0 (getnodebyname (boneprefix +"L_Thigh"))
	buildNewBoneRA "RB_R_ThighRoll" (findBoneTag "RB_R_ThighRoll") rightThighRollStart rightThighRollEnd 0.1 0.02 rollcolour (getnodebyname (boneprefix +"Pelvis")) 0 (getnodebyname (boneprefix +"R_Thigh"))



	-- LeftArm
	leftClavicle = getObjPos (getnodebyname (boneprefix +"L_Clavicle"))
	leftShoulder = getObjPos (getnodebyname (boneprefix +"L_Upperarm"))
	leftElbow = getObjPos (getnodebyname (boneprefix +"L_Forearm"))
	leftWrist = getObjPos (getnodebyname (boneprefix +"L_Hand"))

	leftClavRollStart = inbetweenpoint leftClavicle leftShoulder 0.5
	leftClavRollEnd = leftShoulder

	leftArmRollStart = leftshoulder
	leftArmRollEnd = inbetweenpoint leftShoulder leftElbow 0.5

	leftForarmRollStart = inbetweenpoint leftElbow leftWrist 0.5
	leftForearmRollEnd = leftWrist


	-- RightArm
	rightClavicle = getObjPos (getnodebyname (boneprefix +"R_Clavicle"))
	rightShoulder = getObjPos (getnodebyname (boneprefix +"R_Upperarm"))
	rightElbow = getObjPos (getnodebyname (boneprefix +"R_Forearm"))
	rightWrist = getObjPos (getnodebyname (boneprefix +"R_Hand"))

	rightClavRollStart = inbetweenpoint rightClavicle rightShoulder 0.5
	rightClavRollEnd = rightShoulder 

	rightArmRollStart = rightShoulder
	rightArmRollEnd = inbetweenpoint rightShoulder rightElbow 0.5

	rightForarmRollStart = inbetweenpoint rightElbow rightWrist 0.5
	rightForearmRollEnd = rightWrist
	


	-- Upper arm rolls
-- 	buildNewBoneRA "RB_L_ArmRoll" (findBoneTag "RB_L_ArmRoll") leftArmRollStart leftArmRollEnd 0.1 0.02 rollcolour (getnodebyname (boneprefix +"L_Clavicle")) 0 (getnodebyname (boneprefix +"L_Upperarm"))
		buildNewBoneRA "RB_L_ArmRoll" (findBoneTag "RB_L_ArmRoll") leftArmRollStart leftArmRollEnd 0.1 0.02 rollcolour (getnodebyname (boneprefix +"L_Upperarm")) 0 (getnodebyname (boneprefix +"L_Upperarm"))
-- 	buildNewBoneRA "RB_R_ArmRoll" (findBoneTag "RB_R_ArmRoll") rightArmRollStart rightArmRollEnd 0.1 0.02 rollcolour (getnodebyname (boneprefix +"R_Clavicle")) 0  (getnodebyname (boneprefix +"R_Upperarm"))
		buildNewBoneRA "RB_R_ArmRoll" (findBoneTag "RB_R_ArmRoll") rightArmRollStart rightArmRollEnd 0.1 0.02 rollcolour (getnodebyname (boneprefix +"R_Upperarm")) 0  (getnodebyname (boneprefix +"R_Upperarm"))			

	-- Forearm rolls
	buildNewBoneRA "RB_L_ForeArmRoll" (findBoneTag "RB_L_ForeArmRoll") leftForarmRollStart leftForearmRollEnd 0.05 0.02 rollcolour (getnodebyname (boneprefix +"L_Forearm")) 0 (getnodebyname (boneprefix +"L_Forearm"))
	buildNewBoneRA "RB_R_ForeArmRoll" (findBoneTag "RB_R_ForeArmRoll") rightForarmRollStart rightForearmRollEnd 0.05 0.02 rollcolour (getnodebyname (boneprefix +"R_Forearm")) 0 (getnodebyname (boneprefix +"R_Forearm"))

	
	-- Neck Roll	
	neckpivot = getObjPos (getnodebyname (boneprefix +"Neck_1"))
	headpivot = getObjPos (getnodebyname (boneprefix +"Head"))
	neckRollStart = inbetweenpoint neckpivot headpivot 0.5
	neckRollEnd = headpivot 
	
	buildNewBoneRA "RB_Neck_1" (findBoneTag "RB_Neck_1")  neckRollStart neckRollEnd 0.02 0.02 rollcolour (getnodebyname (boneprefix +"Neck_1")) 0 (getnodebyname (boneprefix +"Neck_1"))
		
	
	
	-- All built
	-- Lets freeze and zero out the rotations on all the bones now
	select $RB_*
	FreezeTransform()	
	
	
	-- **************************************************
	-- WIRING SECTION
	
	-- FECTwistBone syntax = FECTwistBone theRollbone theDriver xr yr zr startExp endExp
	--any values which should be 0 are set to a miniscule value so we get a expression which effectivly drives a value to 0, thereby locking it from accidental rotation.

		
	-- Arms
	-- Upperarms, 50% of the arm, 100% y and z
	FECTwistBone $'RB_L_ArmRoll' (getnodebyname (boneprefix +"L_Upperarm")) -0.6 0.000001 0.000001 undefined undefined
	FECTwistBone $'RB_R_ArmRoll' (getnodebyname (boneprefix +"R_Upperarm")) -0.6 0.000001 0.000001 undefined undefined


	-- Forearms, 50% of the hand x rotation, 0 y and z 
	FECTwistBone $'RB_L_ForearmRoll' (getnodebyname (boneprefix +"L_Hand")) 0.5 0.000001 0.000001 undefined undefined
	FECTwistBone $'RB_R_ForearmRoll' (getnodebyname (boneprefix +"R_Hand")) 0.5 0.000001 0.000001 undefined undefined

	-- Legs
	-- Thigh rolls, 50% of the thigh rotation, 
	FECTwistBone $'RB_L_ThighRoll' (getnodebyname (boneprefix +"L_Thigh")) 0.5 1 1 undefined undefined
	FECTwistBone $'RB_R_ThighRoll' (getnodebyname (boneprefix +"R_Thigh")) 0.5 1 1 undefined undefined
	
	-- Neck
	-- 50% of head rotation on X, Y and Z
	FECTwistBone $'RB_Neck_1' (getnodebyname (boneprefix +"Head")) 0.5 0.5 0.5 undefined undefined
		

)


























fn LoadSkinPose = 
(
	thepath = maxfilepath as string
	modelname= getFilenameFile maxfilename
	xafn = thepath +"\\" + modelname + "_BASEPOSE.xaf"
	
	select $*
	
	LoadsaveAnimation.loadanimation xafn $ relative:false insert:false

	--now assume the skin pose
	select $SKEL_Root
	for p in selection do (
		p.assumeSkinPose
		if p.children != undefined do (
			selectmore p.children
		)
	)
)


-- Build the nub bones
fn buildNubs = (
	
	-- Clear any existing nubs
	try (delete $'*_NUB') catch ()
	
	nubfeetmarkerarrays =#(leftfootmarkers, rightfootmarkers)
	nubhandmarkerarrays = #(lefthandmarkers1,lefthandmarkers2, lefthandmarkers3, lefthandmarkers4, lefthandmarkers5, righthandmarkers1,righthandmarkers2,righthandmarkers3,righthandmarkers4,righthandmarkers5)
	
	
	-- Hands
	for n = 1 to nubhandmarkerarrays.count do 
	(	
		nubmarkerarray = nubhandmarkerarrays[n]
		
		-- Extract the name and positiong
		nubname = nubmarkerarray[1].name
		nubname  = boneprefix + (trimleft nubname dropprefix)
		nubname = (substring nubname 1 (nubname.count - 1)) + "_NUB"
		nubpos = nubmarkerarray[4].pos
		
		-- Get parent
		nubparentname = nubmarkerarray[3].name
		nubparent = boneprefix + (trimleft nubparentname dropprefix)
		
		buildDummyHelper nubname nubpos 0.001
		$.parent = getnodebyname nubparent		
			FreezeTransform()		
		setUserPropBuffer $ ("tag = DO_NOT_EXPORT")
	)
	

	-- Feet
	for n = 1 to nubfeetmarkerarrays.count do 
	(	
		nubmarkerarray = nubfeetmarkerarrays[n]
		
		-- Extract the name and positiong
		nubname = nubmarkerarray[2].name
		nubname  = boneprefix + (trimleft nubname dropprefix)
		nubname = (substring nubname 1 (nubname.count)) + "_NUB"
		nubpos = nubmarkerarray[3].pos
		
		-- Get parent
		nubparentname = nubmarkerarray[2].name
		nubparent = boneprefix + (trimleft nubparentname dropprefix)
		
		buildDummyHelper nubname nubpos 0.001
		$.parent = getnodebyname nubparent		
			FreezeTransform()	
		setUserPropBuffer $ ("tag = DO_NOT_EXPORT")
	)
	
	
	
	-- Head

	nubmarkerarray = spinemarkers
		
	-- Extract the name and positiong
	nubname = nubmarkerarray[6].name
	nubname  = boneprefix + (trimleft nubname dropprefix)
	nubname = (substring nubname 1 (nubname.count)) + "_NUB"
	nubpos = nubmarkerarray[7].pos
		
		-- Get parent
	nubparentname = nubmarkerarray[6].name
	nubparent = boneprefix + (trimleft nubparentname dropprefix)
		
	buildDummyHelper nubname nubpos 0.001
	$.parent = getnodebyname nubparent		
		FreezeTransform()	
	setUserPropBuffer $ ("tag = DO_NOT_EXPORT")
	

	
	
) 






rollout markerTools "Marker Tools"
(
	-- pos is horizontal then vertical
	button btnmirrorMarkersP "Mirror Pairs" pos:[10,10] width:90 height:24
	button btnmirrorMarkersN "Mirror Selected" pos:[105,10] width:90 height:24
	button btnIKfix "Fix Knees/Elbows/Fingers for IK" pos:[10,40] width:190 height:24
	
	spinner spnFinger1 "" pos:[10,75] width:37 height:60 range:[-120,120,0] scale:1 type:#integer toolTip:"Thumb"
	spinner spnFinger2 "" pos:[50,75] width:37 height:60 range:[-120,120,0] scale:1 type:#integer toolTip:"Index Finger"
	spinner spnFinger3 "" pos:[90,75] width:37 height:60 range:[-120,120,0] scale:1 type:#integer toolTip:"Middle Finger"
	spinner spnFinger4 "" pos:[130,75] width:37 height:60 range:[-120,120,0] scale:1 type:#integer toolTip:"Third Finger"
	spinner spnFinger5 "" pos:[170,75] width:37 height:60 range:[-120,120,0] scale:1 type:#integer toolTip:"Forth Finger"
	
	button btnbuildRig "Build Primary Rig from Markers" pos:[10,100] width:190 height:40
	
	--button btnsplitNeck "Serial Neck Split" pos:[10,130] width:110 height:24
	--spinner spnnecksplitspn "" pos:[125,136] width:40 height:60 range:[1,5,1] scale:1 type:#integer
	
	button btnbuildSecondary "Build Seconday Roll/Twist Bones" pos:[10,145] width:190 height:24
	
	button btnBuildShoulderRig "Build Shoulder Rig" pos:[10,175] width:190 height:24
	
	button btnBuildNubs "Build Nub Helpers" pos:[10,205] width:190 height:24
	
	button btnBsetSkinPose "Set SkinPose" pos:[10,240] width:90 height:24
	button btnBloadSkinPose "Assume SkinPose" pos:[105,240] width:90 height:24
	
	
	on markertools open do
	(
		-- Do markers exists in the scene?
		
		try (
			select $Marker_Root
			loadMarkerArrays() --shouldnt i put this in the build in a function that gets called when buttons are pressed?
			print rootmarkers 
		)
-- 		catch (messagebox "Could not find markers in the scene. Load a marker file and then rerun this tool")
		catch (print "Could not find markers in the scene. Load a marker file and then rerun this tool")
		
		--populate the finger offset spinners
		spnFinger1.value = DEFAULTfingertwists[1]
		spnFinger2.value = DEFAULTfingertwists[2]
		spnFinger3.value = DEFAULTfingertwists[3]
		spnFinger4.value = DEFAULTfingertwists[4]
		spnFinger5.value = DEFAULTfingertwists[5]
		
		-- Read in the bone tag mapping.
		-- This makes it easier to add metadata to bones
		populateMappingArrays()
	)	
	
	-- Update the finger twist values if required
	on spnFinger1 changed val do fingertwists[1] = val
	on spnFinger2 changed val do fingertwists[2] = val
	on spnFinger3 changed val do fingertwists[3] = val
	on spnFinger4 changed val do fingertwists[4] = val
	on spnFinger5 changed val do fingertwists[5] = val
					
	
	on btnmirrorMarkersP pressed do
	(
			ns = selection.count
			if ns < 2 then messagebox "You need to select at least two markers"
			
			for m = 1 to 10 do
			(
				pt=m*2
				cf=pt-1
				try (mirrorObject $[cf] $[pt]) catch()
			)
	)
	
	on btnmirrorMarkersN pressed do mirrorSelectedByName ()
	
	on btnsplitNeck pressed do neckchainsplit spnnecksplitspn.value
	
	on btnbuildRig pressed do 
	(		
		buildRigFM()
	)
	on btnIKfix pressed do fixIKmarkers()
	on btnbuildIK pressed do buildIKsystem()
	on btnbuildSecondary pressed do buildSecondarySystem()
	
	on btnBuildShoulderRig pressed do buildShoulderRig()
	
	on btnBsetSkinPose pressed do setSkinPose ()
	on btnBloadSkinPose pressed do LoadSkinPose ()
	
	on btnBuildNubs pressed do BuildNubs()
	
)


rollout optionalbones  "Mass Helper Bones"
(
	
	button btnBuildbum "Build Bum" pos:[10,10] width:90 height:24
	button btnBuildcalves "Build Calves" pos:[110,10] width:90 height:24
	
	button  btnBuildBicepCurl "Build Bicep Bulge" pos:[10,45] width:90 height:24
	button  btnBuildElbows "Build Elbows" pos:[110,45] width:90 height:24
	
	button  btnBuildComplexKnees "Complex Knees" pos:[10,80] width:90 height:24
	button  btnBuildRegKnees "Regular Knees" pos:[110,80] width:90 height:24
	
	
	on btnBuildbum pressed do buildBumRolls()
	
	on btnBuildcalves pressed do buildCalfRolls()
	on btnBuildhandcurl pressed do buildHandCurling()
	on btnClavicleRolls pressed do buildClavicleRolls()
	on btnBuildComplexKnees pressed do buildComplexKneeDeformers()
	on btnBuildRegKnees pressed do 
	(
		
		--do up and down
		nodeName = "MH_L_Knee"
		nodeParent = $SKEL_L_Thigh
		nodeChild = $SKEL_L_Calf
-- 		nodePos = [0.4,0,0]
		expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
		scalarNames = #("LCalfZ")
		scalarConts = #()
		expString = ( scalarNames[1]+" * -0.035")
		
		append scalarConts ("$SKEL_L_Calf.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
		
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 

		
		nodeName = "MH_R_Knee"
		nodeParent = $SKEL_R_Thigh
		nodeChild = $SKEL_R_Calf

		expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
		scalarNames = #("RCalfZ")
		scalarConts = #()
		expString = ( scalarNames[1]+" * -0.035")
		
		append scalarConts ("$SKEL_R_Calf.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
		
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 	
	)

	on btnBuildElbows pressed do 
	(
		
		--do up and down
		nodeName = "MH_L_Elbow"
		nodeParent = $SKEL_L_UpperArm
		nodeChild = $SKEL_L_ForeArm
		expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
		scalarNames = #("LForeArmZ")
		scalarConts = #()
		expString = ( scalarNames[1]+" * 0.025")
		
		append scalarConts ("$SKEL_L_ForeArm.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
		
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 

		--now do forwards

		expCont = ".pos.controller.Position_XYZ.controller.Y_Position.controller"

		expString = ( scalarNames[1]+" * -0.015")
			
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 		
		
		
		----------------------------------------------------------------------------
		
		--do up and down
		
		nodeName = "MH_R_Elbow"
		nodeParent = $SKEL_R_UpperArm
		nodeChild = $SKEL_R_ForeArm
		expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
		scalarNames = #("RForeArmZ")
		scalarConts = #()
		expString = ( scalarNames[1]+" * 0.025")
		
		append scalarConts ("$SKEL_R_ForeArm.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
		
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 
		
		--now do forwards
		
		expCont = ".pos.controller.Position_XYZ.controller.Y_Position.controller"
		expString = ( scalarNames[1]+" * -0.015")
		
		
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 		
		
	)	
	
	on btnTwoForeTwist pressed do (
		MultiTwist (getnodebyname (boneprefix +"L_Forearm")) (getnodebyname (boneprefix +"L_Hand")) "RB_L_ForeArmRoll" 2 1 0 0 
		MultiTwist (getnodebyname (boneprefix +"R_Forearm")) (getnodebyname (boneprefix +"R_Hand")) "RB_R_ForeArmRoll" 2 1 0 0 
	)	
-- 	on btnbuildElbows pressed do buildElbows()
	
	on btnBuildBicepCurl pressed do BuildBicepCurl()
	
)

rollout outfitBones "Clothing Bones"
(
	button  btnBuildHeels "Build Hi Heels" pos:[10,10] width:90 height:24 	
	button btnBuildskirt "Build Skirt" pos:[110,10] width:90 height:24
	
	on btnBuildHeels pressed do 
	(
		--first check we actually have a skeleton in the scene as we need this in order ot add the heels!
		skelFound = getNodeByName "SKEL_ROOT"
		if skelFound != undefined then
		(
			buildHiHeels "L"
			
			buildHiHeels "R"
		)
		else
		(
			--WARN THE USER WE NEED A FULL SKELETON
			messagebox ("WARNING! Could not find SKEL_ROOT. Please run with a skeleton.") beep:true
		)
	)
	on btnBuildskirt pressed do buildSkirtRolls()
)

-- This needs a lot of work
rollout physicsdrivenbones  "Physics Driven Bones"
(
	
	button btncbelly "Create Belly" pos:[10,10] width:80 height:32
	spinner spnHbel "Height" range:[-0.05,0.05,0] type:#float scale: 0.002 pos:[110,20] width:85
	
	button btncbreasts "Create Breasts" pos:[10,62] width:80 height:32
-- 	spinner spnHbre "Height" range:[-0.05,0.05,0] type:#float scale: 0.002 pos:[110,60] width:85
-- 	spinner spnWbre "Width" range:[-0.05,0.05,0] type:#float scale: 0.002 pos:[110,80] width:85
	
	
	on btncbelly pressed do buildPDbelly()
	on btncbreasts pressed do buildPDbreasts()
	
	on spnHBel changed val do 
	(
		try 
		(	
			thepar= $'PD_Belly'.parent
			$'PD_Belly'.parent=undefined	
			$'PD_Belly'.position.z = $'PD_Belly'.position.z+val
			$'PD_Belly'.parent=thepar
			spnHBel.value = 0
		) catch ()
	)
)

-- extra parts
rollout extra  "Misc Tools"
(
	button btnClearBones "Clear Bones and Helpers" pos:[10,10] width:190 height:30
	button btnBonetools "Bone Tools" pos:[10,50] width:190 height:30
	
	--on bonetools pressed do macros.run "Animation Tools" "BoneAdjustmentTools"
	on btnClearBones pressed do deleteAllRigStuff ()
)


-- extra parts
rollout testRollout "Test"
(
	button btnDoGiant "Giant Scaled Setup" pos:[10,10] width:190 height:30
	
	on btnDoGiant pressed do
	(
-- 		fileIn (theWildWest + "script/max/Rockstar_North/character/Rigging_tools/giant/markerToGiantMatch.ms") --align the markers
		buildRigFM() --firstly generate the skeleton in a regular fashion
		buildGiantBits defaultbonewidth defaultfinsize --now do the deletion of previously made legs and rebuild them for giant
	)
)




	-- Create UI for the tools
	global theNewFloater = newRolloutFloater "Build Rig From Markers" 220 750 1200 150

	-- Add the rollout section
	addRollout markertools theNewFloater
	addRollout optionalbones theNewFloater
	addRollout outfitBones theNewFloater
	addRollout physicsdrivenbones theNewFloater
	addRollout extra theNewFloater
	addRollout testRollout theNewFloater

	
	
	
	
	
	
	
	
---------------------------------------------------	------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------	
---------------------------------------------------	------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	
fn cleanGiantDataOut = 
(
	max unfreeze all
	max unhide all
	clearSelection()
	for i = 1 to giantDataToDelete.count do
	(
		if giantDataToDelete[i] != undefined do
		(
			selectMore giantDataToDelete[i]
			print ("Adding "+giantDataToDelete[i].name+" to selection")
		)
	)
	
	for o in objects do
	(
		if (substring o.name 1 6) == "Marker" then
		(
			selectMore o 
			print ("Adding "+o.name+" to selection")
		)
		else
		(
			if (substring o.name 1 6) == "UPNODE" do
			(
				selectMore o 
				print ("Adding "+o.name+" to selection")
			)
		)
	)
	delete selection
	$SKEL_Root.parent = $Mover
	delete $MARKER_CONTAINER
	delete $Point001
	
	
-- 	messageBox "Cleaned"
)	
	
fn performMirrorMarkers = 
(
	clearSelection()
-- 	for i = 1 to mirrorTheseMarkers.count do
-- 	(
-- 		selectMore mirrorTheseMarkers[i]
-- 	)

-- 		selArray = selection as array

	for obj = 1 to mirrorTheseMarkers.count do
	(
		currObjName = mirrorTheseMarkers[obj].name
		subsName = (substring currObjName 1 6)
		
		if subsName == "Marker" do --force to only work on markers
		(
			currPos = in coordsys world mirrorTheseMarkers[obj].position
			mirrorPos = [(currPos[1] * -1), currPos[2], currPos[3]]
			leftorRight = (substring currObjName 8 1)
			if leftOrRight == "R" then
			(
				side = "L"
			)
			else
			(
				side = "R"
			)
			mirrorNodeName = ((substring currObjName 1 7)+side+(substring currObjName 9 200))
			
				mirroredNode = getNodeByname mirrorNodeName 
				if mirroredNode != undefined do
				(
					print ("mirrring from "+currObjName+" to "+mirrorNodeName)
					in coordsys world mirroredNode.position = mirrorPos
				)
				
		)
	)
	
)

fn handMatch = 
(
	gHD1 = distance giantMarkers[1] giantMarkers[2]
	
	vHD1 = distance gtaMarkers[1] gtaMarkers[2]

	scalar = ((gHd1/ vHD1))
	
-- 	print ("Scalar = "+(scalar as string))
		gtaNodesL[1].scale = [scalar, scalar,scalar]
		gtaNodesR[1].scale = [scalar, scalar,scalar]
)



fn offsetPos marker theParentNode offsetA offsetB offsetPercent = 
(
-- 	marker = marker to be offset
-- 	offsetA = parent Object to be offset from
-- 	offsetB = child object to be constrained between
-- 	offsetPercent = percent to be offset by
	
	markerParent = marker.parent
	aP = offsetA.position
	bP = offsetB.position
	offsetDist = in coordsys parent offsetB.position
	distPerc = offsetDist / 100
	
	print ("distPerc = "+(distPerc as string))
	
	marker.parent = theParentNode
	in coordsys parent marker.position.controller.X_Position = (distPerc[1] * offsetPercent)
	in coordsys parent marker.position.controller.Y_Position = (distPerc[2] * offsetPercent)
	in coordsys parent marker.position.controller.Z_Position = (distPerc[3] * offsetPercent)		
		
	aRX = offsetA.rotation.controller.X_Rotation
	aRY = offsetA.rotation.controller.Y_Rotation
	aRZ = offsetA.rotation.controller.Z_Rotation
		
	bRX = offsetB.rotation.controller.X_Rotation
	bRY = offsetB.rotation.controller.Y_Rotation
	bRZ = offsetB.rotation.controller.Z_Rotation
		
	cRX = ((aRX + bRX) / 2)
	cRY = ((aRY + bRY) / 2)
	cRZ = ((aRZ + bRZ) / 2)	
	
	rotPerc = [(cRX /100),(cRY /100),(cRZ /100)]
	
	marker.rotation.controller.X_Rotation = (rotPerc[1] * offsetPercent)
	marker.rotation.controller.Y_Rotation = (rotPerc[2] * offsetPercent)
	marker.rotation.controller.Z_Rotation = (rotPerc[3] * offsetPercent)		
	
	marker.parent = 	markerParent
)	
	
fn fingerTipper markerObj boneParent = 
(
	print "======================="
	print ("markerObj = "+markerObj.name)
	print ("boneParent = "+boneParent.name)
-- 	markerObj.parent = boneParent
	dist = distance boneParent.parent boneParent
	print ("distance between "+boneParent.name+" and "+boneParent.parent.name+" = "+(dist as string))

	in coordsys parent markerObj.rotation = (quat 0 0 0 -1)
	
	-- golden rule should be 0.61804 but at least oin test meshes the finger tips are weird
	if substring markerObj.name 16 1 == "0" then
	(
		--messagebox "Working on a thumb"
		goldenRule = -0.81804
		xPos = 0
		yPos = dist * goldenRule
		zPos = 0
	)
	else
	(
		if substring markerObj.name 14 3 == "Nub" then
		(
			goldenRule = 0.033
			xPos = 0
			yPos = 0
			zPos = dist * goldenRule
		)
		else
		(			
			goldenRule = -1.0
			xPos = 0
			yPos = dist * goldenRule
			zPos = 0
		)
	)
		

-- 	in coordsys parent markerObj.position = transOffet
	in coordsys parent markerObj.position.controller.X_Position = xPos
	in coordsys parent markerObj.position.controller.Y_Position = yPos
	in coordsys parent markerObj.position.controller.Z_Position = zPos
		
	if substring markerObj.name 14 3 == "Nub" do
	(
		parPos = markerObj.parent.position
		myPos = markerObj.position
		
		newPos = [myPos[1],myPos[2],parPos[3]]
		markerObj.position = newPos
	)
)

fn createCleanRig stage =
(
	--dont think i can call this here - think it needs to be earleir :(
-- 	filein (theWildWest + "script/max/Rockstar_North/character/Rigging_tools/C_Build_Ped_Rig_from_Markers.ms")
	
	buildRigFM()
	
-- 	messagebox "gonna do buildGiantBitsNow"
	buildGiantBits defaultbonewidth defaultfinsize 
	
	if stage == 2 do --builds roll bones which we dont need to do first time round
	(
		buildSecondarySystem()
	)
	
	closeRolloutFloater theNewFloater

)


fn markerToGiantMatch = --this aligns the markers to the giant bones
(
-- 	mergeMaxFile "X:\\gta5\\art\\peds\\Skeletons\\giantConstrainedSkel_Male.max" #deleteOldDups
-- 		
-- 	mergeMaxFile "X:\\gta5\\art\\peds\\Story_Characters\\CS_Male_Proxy\\CS_Male_Hands.max" #deleteOldDups
	
-- 	mergeStretchy()
	
	if $Marker_Spine3 != undefined then
	(
		for i = 1 to giantToMarkerArray[1].count do
		(
			giantObj = giantToMarkerArray[1][i]
			markerObj = giantToMarkerArray[2][i]

			if markerObj.name == "Marker_Spine3" then
			(	
				offsetPos markerObj $torso_4 $torso_4 $torso_5 70
	-- 			markerObj.scale = giantObj.scale
				markerObj.scale = [1,1,1]
			)
			else
			(
				print ("Aligning "+markerObj.name+" pos of "+(markerObj.position as string)+" to "+giantObj.name+" pos of "+(giantObj.position as string) )
				markerObj.transform = giantObj.transform
				markerObj.scale = [1,1,1]
			)
		)
		
		for i = 1 to fingerMarkerArray.count  do --this ensures alll finger markers are parented correctly which is required for distance calcs for nub positions
		(
			fingerMarkerArray[i][2].parent = fingerMarkerArray[i][1]
			print ("parented "+fingerMarkerArray[i][2].name+" to "+fingerMarkerArray[i][1].name)
		)

		--now we need to sort the hand end nodes
		if $Marker_L_HandEnd != undefined do
		(
			lhand = $Marker_L_Hand
			lhandEnd = $Marker_L_HandEND

			lhandEnd.pos = lhand.pos
			in coordsys local lhandEnd.pos = [0.02,0.075,0]
			
			rhand = $Marker_R_Hand
			rhandEnd = $Marker_R_HandEND

			rhandEnd.pos = rhand.pos		
			in coordsys local rhandEnd.pos = [0.02,-0.075,0]
		)
		
		--now do the same for head nub
			head = $Marker_Head
			headEnd = $Marker_HeadNub

			headEnd.pos = head.pos
			
			in coordsys local headEnd.pos = [0.0,-0.2,0]
		
		for i = 1 to giantToMarkerArray[1].count do
		(
			giantToMarkerArray[2][i].size = 0.05
		)
		
		--now we need to align the hand prep shit
		
		$HAND_ROOT_RHand.transform = $Marker_R_Hand.transform
			in coordsys local $HAND_ROOT_RHand.rotation.Z_Rotation = -90.0
			in coordsys local $HAND_ROOT_RHand.rotation.X_Rotation = 90.0
		$HAND_ROOT_LHand.transform = $Marker_L_Hand.transform
			in coordsys local $HAND_ROOT_LHand.rotation.Z_Rotation = -90.0
			in coordsys local $HAND_ROOT_LHand.rotation.X_Rotation = 90.0
				
		--now do the hand aligning shit
			handMatch()

		--now mirro the markers
			performMirrorMarkers()
			
		--now match the markers to the scaled hand stuff
		filein (theWildWest + "script/3dsMax/Characters/Rigging/giant/handPrep.ms")		

		--now build the clean rig
		createCleanRig 2
		
		--remove the giant data which we no longer need
		cleanGiantDataOut()
		


	)
	else
	(
		messagebox ("WARNING! Please ensure you have merged in the stretchy skeleton!") beep:true
	)
)	


markerToGiantMatch()