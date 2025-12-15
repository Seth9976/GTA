escapeEnable = true

-- This script builds a custom bone rig from a set of helpers
-- Rockstar North
-- Rick Stirling June 2008

-- Updated December 2008 to use Float Expressions
-- Updated January 2009 to freeze and zero the rotations on the created bones.
-- Updated January 2009 to go to ETMs - this will allow us to use IK and rollbones at the same time
-- Updated January 2009 to remove name dependancies. This required a new function in common functions.
-- Updated March 30 2009 to make root object a bone instead of a dummy.
-- Updated May 2009 1 neck bone is the default again
-- Updated May 2009 to use the bone name as the tag. Functionality is still there for numerical tags. Removed ragdoll hack,
-- Updated 27th May 2009 to add bone tag mapping and to move the marker arrays to a datafile
-- Updated  16th June 2009 to add clavicle rolls based on Max Payne 3 system
-- Updated 27th July 2009 to add the finger twist offsets into the UI, darkened dampened bone colour. Condensed two functions into one

-- October 13th 2009; Renamed to Build_Ped_Rig_From_Markers; changed default forearm rolls. Builds neck roll by default

-- 13th February 2010. Converting to Wildwest, removed some hardcoded paths, added support for MB root fixup



-- Load the common maxscript functions 
--include "rockstar/export/settings.ms" -- This is SLOW! 
filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()
theProjectConfig = RsConfigGetProjBinConfigDir()


-- Load common functions
filein (RsConfigGetWildWestDir() + "script/3dsMax/_common_functions/FN_RSTA_Characters.ms")
filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_common.ms")
filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_bone_tagger.ms")
filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_Rigging.ms")
filein (theProjectRoot + "tools/dcc/current/max2011/scripts/pipeline/util/xml.ms")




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
				messagebox ("hit the else with "+boneName)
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
	#( --parents of the nodes in element one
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
	
	
	for oB = 1 to oldBoneNames.count do
	(
		boneToDelete = getNodeByName oldBoneNames[oB]
		if boneToDelete != undefined do
		(
			print  ("Deleted old "+boneToDelete.name)
-- 			delete boneToDelete
		)
	)
	
	--ok now we have dleeted legs and feet we need to regen
	for b = 1 to cgn[1].count do
	(
		startNode = getNodeByName cgn[1][b]
		
		boneColour = undefined
		bonename = startNode.name
		bonename = boneprefix + (trimleft bonename dropprefix)
		

		
-- 		if (b+1) > cgn[1].count then
-- 		()
-- 		else
-- 		(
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
-- 				createdBone.wirecolor = Blue
			)
			
			nodesParent = getNodeByName cgn[2][b]
			markerParent = getNodeByName cgn[1][b]
						
			if (startNode.name == cgn[1][1]) or (startNode.name == cgn[1][2]) or (startNode.name == cgn[1][6]) or (startNode.name == cgn[1][7]) then --this will align the thigh and knees to match their marker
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
fn buildRigFM =(
	-- *****************************************************************
	-- Begin constructing the skeleton.

	-- Delete the old stuff first!
	deleteAllRigStuff ()
	
	-- *****************************************************************
	-- *****************************************************************

	rootbonename = boneprefix + "ROOT"
	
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



















-- ***************************************************************************************************
-- ***************************************************************************************************
-- Specialist Extra bones


fn buildBumRolls =
(

	try (delete $*_BumRoll) catch()

	-- Left Leg
	leftThigh = getObjPos (getnodebyname (boneprefix +"L_Thigh"))
	leftKnee = getObjPos (getnodebyname (boneprefix +"L_Calf"))

	LeftBumRollStart = leftThigh + [0,0.1,0.06]
	LeftBumRollEnd = inbetweenpoint leftThigh leftKnee 0.3


	-- Right Leg
	rightThigh = getObjPos (getnodebyname (boneprefix +"R_Thigh"))
	rightKnee = getObjPos (getnodebyname (boneprefix +"R_Calf"))

	RightBumRollStart = rightThigh  + [0,0.1,0.06]
	RightBumRollEnd = inbetweenpoint rightThigh rightKnee 0.3


	-- Thigh rolls
	buildNewBoneRA "RB_L_BumRoll" (findBoneTag "RB_L_BumRoll") leftbumRollStart leftBumRollEnd 0.1 0.02 dampenColour (getnodebyname (boneprefix +"Pelvis")) 0 (getnodebyname (boneprefix +"L_Thigh"))
	buildNewBoneRA "RB_R_BumRoll" (findBoneTag "RB_R_BumRoll") rightBumRollStart rightBumRollEnd 0.1 0.02 dampenColour (getnodebyname (boneprefix +"Pelvis")) 0 (getnodebyname (boneprefix +"R_Thigh"))

	select #($RB_L_BumRoll, $RB_R_BumRoll)
	FreezeTransform()	
	
	-- Axis, 1=x, 2=y, 3=z
	-- Rollbone, driver, axis effect
	FECTwistBone $'RB_L_BumRoll' (getnodebyname (boneprefix +"L_Thigh")) 0.3 0.2 0 undefined undefined -- We'll do the Z next	
	FECTwistBone $'RB_L_BumRoll' (getnodebyname (boneprefix +"L_Thigh")) 0 0 0.15 "min(0.5,(max(-0.8, (" "))))"
																		
	FECTwistBone $'RB_R_BumRoll' (getnodebyname (boneprefix +"R_Thigh")) 0.3 0.2 0 undefined undefined -- We'll do the Z next
	FECTwistBone $'RB_R_BumRoll' (getnodebyname (boneprefix +"R_Thigh")) 0 0 0.15 "min(0.5,(max(-0.8, (" "))))"

)


--creates hair scale node for shrinking hair inside hats
fn createHairScale = 
(
	skelHead = getNodeByName "SKEL_Head"
	
	if skelHead != undefined then
	(
		--first we need to generate the joystick
		jsn = "HairScale"
		jstyle = 2
		jPos = [-0.444,0,1.7]
		scaleIt = 1
		createJoystick jsn jstyle jpos scaleit 
		
		--first we need to generate the joystick
		jsn2 = "HairCrown"
		jPos = [-0.544,0,1.7]
		createJoystick jsn2 jstyle jpos scaleit 
		
		scaleJs = getNodeByName jsn

		setUserPropBuffer scaleJS ("translateTrackType=TRACK_GENERIC_CONTROL"+"\r\n")		
		
		scaleJs2 = getNodeByName jsn2

		setUserPropBuffer scaleJS2 ("translateTrackType=TRACK_GENERIC_CONTROL"+"\r\n")
		
		--now we need to create the bones
		
			hairScaleNode = Point pos:[0,0,0] isSelected:off
		
		hairScaleNode.name = "MH_Hair_Scale"
		
		hairScaleNode.size = 0.28
		hairScaleNode.centermarker = off
		hairScaleNode.axistripod = off
		hairScaleNode.cross = on
		hairScaleNode.Box = on
		hairScaleNode.constantscreensize = off
		hairScaleNode.drawontop = off
		
		hairCrownNode = Point pos:[0,0,0] isSelected:off
		
		hairCrownNode.name = "MH_Hair_Crown"
		
		hairCrownNode.size = 0.2
		hairCrownNode.centermarker = off
		hairCrownNode.axistripod = off
		hairCrownNode.cross = on
		hairCrownNode.Box = on
		hairCrownNode.constantscreensize = off
		hairCrownNode.drawontop = off	
		
		skelHeadLength = skelHead.length
		
		hairScaleNode.transform = skelHead.transform
		
		hairScaleNode.parent = skelHead
		
		in coordsys parent hairScaleNode.position = [(skelHeadLength / 2),0,0]
		
		hairCrownNode.transform = skelHead.transform
		
		hairCrownNode.parent = skelHead
		
		in coordsys parent hairCrownNode.position = [(skelHeadLength / 2),0,0]
				
		currSel = selection as array
		
		select hairScaleNode
		
		selectMore hairCrownNode
		freezeTransform()		

		--now we need to add controllers
		
-- 		hairScaleNode.position.controller.Available.controller = Position_XYZ()
		hairScaleNode.scale.controller.Available.controller = ScaleXYZ ()
		
		hPosCnt = hairScaleNode.position.controller
		hSclCnt = hairScaleNode.scale.controller
		
		hSclCnt.setName 3 "HairScale"
		
		setUserPropBuffer hairScaleNode "exportScale = true"
		
		hairCrownNode.position.controller.Available.controller = Position_XYZ()
		hairCrownNode.scale.controller.Available.controller = ScaleXYZ ()
		
		hPosCnt = hairCrownNode.position.controller
		hSclCnt = hairCrownNode.scale.controller
		
		hPosCnt.setName 3 "HairScale"
		hSclCnt.setName 3 "HairScaleCrown"
		
		hairCrownNode.position.controller.Available.controller = Position_XYZ()
		hPosCnt.setName 4 "HairCrown"
		
		setUserPropBuffer hairCrownNode ("exportTrans = true"+"\r\n"+"exportScale = true")
		
		--now we need to generate the scale expression for the simple HairScale bone
		
		expObj = hairScaleNode
		axis = undefined 
		expCont = undefined 
		scalarConts = undefined 
		scalarNames = undefined 
		
		scaleAxes = #(
			"X",
			"Y",
			"Z"
			)
		
			axis = "Y"
			scalarConts = #(("$"+scaleJs.name+".pos.controller.Zero_Pos_XYZ.controller.Y_position.controller"))
			scalarNames = #("HairScale")								
		

			expString = (scalarNames[1]	+ " + 1")
			
		for a = 1 to 3 do --(for x y z)
		(
	/*
	need to pass in:
		expObj:  name of object the expression is for
		expCont: controller the expression is on (as a string)
		scalarNames: name of scalars - do this as an array (of strings) so we cna loop through multiple scalars
		scalarConts: controller the scalars point to - do this as array (of strings) with an entry for each item in the scalarNames array
		expString: full expression string
	*/
-- 			expCont = hairScaleNode.scale.controller[3].controller[a]
			
-- 			axis = "Y"
-- 			expCont = ".pos.controller.HairScale.Y_Position.controller"
-- 			scalarConts = #("$"+expObj.name+".pos.controller.Zero_Pos_XYZ.controller.Y_position.controller")
-- 			scalarNames = #("HairScale")								
-- 		


			expCont = (".scale.controller.HairScale."+scaleAxes[a]+"_Scale.controller")
		
			generateExpression expObj expCont scalarNames scalarConts expString --creates the main expression		
		)
			
		
		--now we need to generate the scale controoller for the hair corwn node which gets driven by two joystick 
		--so this ends up being a concatenated expression
		
		expObj = hairCrownNode
		axis = undefined 
		expCont = undefined 
		scalarConts = undefined 
		scalarNames = undefined 	

		--we can use the already defiuned scaleAxes array		
		
		scalarConts = #(
			("$"+scaleJs.name+".pos.controller.Zero_Pos_XYZ.controller.Y_position.controller"),
			("$"+scaleJs2.name+".pos.controller.Zero_Pos_XYZ.controller.Y_position.controller")
			)
		scalarNames = #(
			"HairScale",
			"HairCrown"
			)
			
			for a = 1 to 3 do
			(
				expStr1 = ("("+scalarNames[1]+" * 0)")
				expStr2 = ("("+scalarNames[2]+" * 0)")
				
				if a != 1 do
				(
					expStr1 = ("("+scalarNames[1]+" * 0.5)")
					expStr2 = ("("+scalarNames[2]+" * 0.5)")
				)
				
				expString = (expStr1+" + "+expStr2+" + 1")
				
				expCont = (".scale.controller.HairScaleCrown."+scaleAxes[a]+"_Scale.controller")
				
				generateExpression expObj expCont scalarNames scalarConts expString --creates the main expression		
			)
			
		--now we need to do the positions for both joysticks.

		expString = (scalarNames[1]	+ "* 0.05")
		expCont = (".position.controller.hairScale.X_Position.controller")
		generateExpression expObj expCont scalarNames scalarConts expString --creates the main expression	
			
		expString = (scalarNames[2]	+ "* 0.05")
		expCont = (".position.controller.hairCrown.X_Position.controller")
		generateExpression expObj expCont scalarNames scalarConts expString --creates the main expression							
	)
	else
	(
		messagebox ("Warning! Cannot create Hair Scale system as there is no SKEL_Head node.") beep:true title:"Hair Scale Gen Failed."
	)
)



--***************************************************************

--Creates a Neck/ Shoulders rig (currently added to Michael). This rig basically uses scalable trap bones above the clavicle to get better deformation on the area.
fn buildNeckShoulders =
(
	--Some cleaning... it makes sure any existent neck/shoulder rig gets deleted.
	CleanupRig = #("MH_R_Trap", "MH_L_Trap", "Trap_R_Support", "Trap_L_Support", "Trap_R_Rot_Fix", "Trap_L_Rot_Fix", "RB_Neck")
	for i=1 to CleanupRig.count do
	(
		try (delete (getnodebyname CleanupRig[i]))catch()
	)
	
	--Creates the RB_Neck, which is the new neck roll.
	HeadPos = getObjPos (getnodebyname (boneprefix+"Head"))
	NeckPos = getObjPos (getnodebyname (boneprefix +"Neck_1"))
	buildNewBoneRA "RB_Neck" "RB_Neck" NeckPos HeadPos 0.035 0.035 dampenColour (getnodebyname (boneprefix +"Spine3")) 0 (getnodebyname (boneprefix +"Neck_1"))
	
	FECTwistBone $'RB_Neck' (getnodebyname (boneprefix +"Neck_1")) 0.5 0.7 0 undefined undefined -- Doing X and Y, z is next
	FECTwistBone $'RB_Neck' (getnodebyname (boneprefix +"Neck_1")) 0 0 1 "min(0, max(-1.8,(" ")))" -- -- NEED TO FIGURE OUT THE MIN AND MAX.
	
	-- Calculate the position and build the 2 trap bones.
	RneckCompPos = NeckPos  + [-0.039,-0.011,0.048]
	LneckCompPos = NeckPos  + [0.039,-0.011,0.048]

	-- Create 2 point helpers to be the parents of the Trap Support, this is needed to fix the orientation on the trap support helpers.
	RTrapSupport = buildPointHelper "Trap_R_Rot_Fix" RneckCompPos 0.01  helpercolour
	RTrapSupport.parent=$'SKEL_Spine3'
	updatedUPD = "tag=BONETAG_RTrap_Fix" + "\r\n"+ "translateTrackType=TRACK_BONE_TRANSLATION"	
	setUserPropbuffer RTrapSupport updatedUPD

	LTrapSupport = buildPointHelper "Trap_L_Rot_Fix" LneckCompPos 0.01  helpercolour	
	LTrapSupport.parent=$'SKEL_Spine3'
	updatedUPD = "tag=BONETAG_LTrap_Fix" + "\r\n"+ "translateTrackType=TRACK_BONE_TRANSLATION"
	setUserPropbuffer LTrapSupport updatedUPD
)

fn ExpressionsNeckShoulder =
(	
	RTrapSupport = (getnodebyname ("Trap_R_Rot_Fix"))
	LTrapSupport = (getnodebyname ("Trap_L_Rot_Fix"))
	RUpperArmPos= getObjPos (getnodebyname (boneprefix +"R_UpperArm"))
	LUpperArmPos= getObjPos (getnodebyname (boneprefix +"L_UpperArm"))		
		
	-- Create a look at just to find out the correct alignment for the trapezium bones
	RDum = Point pos:RTrapSupport.pos
	select RDum
	FreezeTransform()
	RbonesToLook = #(getnodebyname (boneprefix + "R_UpperArm"))
	RUPnode = (getnodebyname (boneprefix +"R_Clavicle"))
	LookAtCons RDum RbonesToLook RUPnode
		
	-- Create a look at just to find out the correct alignment for the trapezium bones
	LDum = Point pos:LTrapSupport.pos
	select LDum
	FreezeTransform()
	LbonesToLook = #(getnodebyname (boneprefix + "L_UpperArm"))
	LUPnode = (getnodebyname (boneprefix +"L_Clavicle"))
	LookAtCons LDum LbonesToLook LUPnode	
	
	RTrapSupport.transform = RDum.transform
	LTrapSupport.transform = LDum.transform
	delete RDum
	delete LDum
		
	-- Create 2 point helpers to be the parents of the trap bones (this is needed due to a problem with the LOOKAT which is calculated in game using the parent rotation instead of local transform like in max)
	TrapSupport = buildPointHelper "Trap_R_Support" RTrapSupport.pos 0.01  helpercolour
	TrapSupport.transform = RTrapSupport.transform
	TrapSupport.parent=RTrapSupport
	updatedUPD = "tag=BONETAG_Trap_R_Support" + "\r\n"+ "translateTrackType=TRACK_BONE_TRANSLATION"
	setUserPropbuffer TrapSupport updatedUPD
		
	TrapSupport = buildPointHelper "Trap_L_Support" LTrapSupport.pos 0.01  helpercolour
	TrapSupport.transform = LTrapSupport.transform
	TrapSupport.parent= LTrapSupport
	updatedUPD = "tag=BONETAG_Trap_L_Support" + "\r\n"+ "translateTrackType=TRACK_BONE_TRANSLATION"
	setUserPropbuffer TrapSupport updatedUPD
		
	buildNewBoneRA "MH_R_Trap" "BONETAG_R_Trap" RTrapSupport.pos RUpperArmPos 0.02 0.01 dampenColour (getnodebyname ("Trap_R_Support")) 0 $'Trap_R_Support'
	buildNewBoneRA "MH_L_Trap" "BONETAG_L_Trap" LTrapSupport.pos LUpperArmPos 0.02 0.01 dampenColour (getnodebyname ("Trap_L_Support")) 0 $'Trap_L_Support'
	
	--Use FreezeTransform() function in order to get the scale ready for the expression.
	select #($'Trap_R_Rot_Fix', $'Trap_L_Rot_Fix', $'MH_R_Trap', $'MH_L_Trap', $'Trap_R_Support', $'Trap_L_Support')
	FreezeTransform()

	--Expressions for the Support traps bones.
	--X POSITION
	SVX="Neck_X"
	SVY="Neck_Y"
	SVZ="Neck_Z"
	--X POSITION
	expCont = (".position.controller.Zero_Pos_XYZ.controller.X_Position.controller")
	scalarNames = #("Neck_Y","Neck_X", "Neck_Z")
	scalarConts = #("$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
	expString = ("-if(Neck_Y<0,0,-Neck_Y*0.09)+if(Neck_X<0,-Neck_X*0.03,Neck_X*0.01)+if(Neck_Z>0,Neck_Z*0.04,0)")
	generateExpression $'MH_R_Trap' expCont scalarNames scalarConts expString

	--Expressions for the Support traps bones.
	--X POSITION
	expCont = (".position.controller.Zero_Pos_XYZ.controller.X_Position.controller")
	scalarNames = #("Neck_Y", "Neck_X", "Neck_Z")
	scalarConts = #("$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
	expString = ("if(Neck_Y>0,0,-Neck_Y*0.09)+if(Neck_X>0,Neck_X*0.03,-Neck_X*0.01)+if(Neck_Z>0,Neck_Z*0.04,0)")
	generateExpression $'MH_L_Trap' expCont scalarNames scalarConts expString	

	-- Set LOOKAT for the Right trap support bone  (looking at the upper arm and having the clavicle as upnode)	
	RbonesToLook = #(getnodebyname (boneprefix + "R_UpperArm"))
	RUPnode = (getnodebyname (boneprefix +"R_Clavicle"))
	LookAtCons $'Trap_R_Support' RbonesToLook RUPnode
		
	-- Set LOOKAT for the Left trap support bone (looking at the upper arm and having the clavicle as upnode)	
	LbonesToLook = #(getnodebyname (boneprefix + "L_UpperArm"))
	LUPnode = (getnodebyname (boneprefix +"L_Clavicle"))
	LookAtCons $'Trap_L_Support' LbonesToLook LUPnode
		
	-- ******** Set SCALE for the traps
	-- R trapezium
	-- add tag for scaling bone in game.
	currentUDP = getUserPropbuffer	$'MH_R_Trap'
	updatedUPD = currentUDP + "\r\n"+ "exportScale = true"+ "\r\n"+ "exportTrans = true"+ "\r\n"+ "translateTrackType=TRACK_BONE_TRANSLATION"
	setUserPropbuffer $'MH_R_Trap' updatedUPD
	
	currentUDP = findBoneTag "SKEL_R_UpperArm"
	updatedUPD = "tag=" + currentUDP + "\r\n"+ "exportTrans = true"+ "\r\n"+ "translateTrackType=TRACK_BONE_TRANSLATION"
	setUserPropbuffer $'SKEL_R_UpperArm' updatedUPD
	
	$'MH_R_Trap'.scale.controller.available.controller = ScaleXYZ ()
	expObj = $'MH_R_Trap'
	scalarNames = #("R_Clavicle_Y", SVX, SVY, SVZ)
	scalarConts = #("$'SKEL_R_Clavicle'.Rotation.controller.Zero_Euler_XYZ.Y_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")

	--now we need to add the scale expressions	for X	
	expCont = (".scale.controller.ScaleXYZ.X_Scale.controller")
	expString = ("1 + (R_Clavicle_Y * 0.5 - if(Neck_Y<0,0,Neck_Y*0.4)- if(Neck_X<0,-Neck_X*0.2,0) - if(Neck_Z>0,Neck_Z*0.2,0))")
	generateExpression expObj expCont scalarNames scalarConts expString
	
	--**********Set SCALE for the traps
	-- L trapezium
	currentUDP = getUserPropbuffer	$'MH_L_Trap'
	updatedUPD = currentUDP + "\r\n"+ "exportScale = true"+ "\r\n"+ "exportTrans = true"+ "\r\n"+ "translateTrackType=TRACK_BONE_TRANSLATION"
	setUserPropbuffer $'MH_L_Trap' updatedUPD
	
	currentUDP = findBoneTag "SKEL_L_UpperArm"
	updatedUPD = "tag=" + currentUDP + "\r\n"+ "exportTrans = true"+ "\r\n"+ "translateTrackType=TRACK_BONE_TRANSLATION"
	setUserPropbuffer $'SKEL_L_UpperArm' updatedUPD
	
	$'MH_L_Trap'.scale.controller.available.controller = ScaleXYZ ()
	expObj = $'MH_L_Trap'
	scalarNames = #("L_Clavicle_Y", SVX, SVY, SVZ)
	scalarConts = #("$'SKEL_L_Clavicle'.Rotation.controller.Zero_Euler_XYZ.Y_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")

	--now we need to add the scale expressions	for X	
	expCont = (".scale.controller.ScaleXYZ.X_Scale.controller")
	expString = ("1 - (L_Clavicle_Y * 0.5 - if(Neck_Y>0,0,Neck_Y*0.4)- if(Neck_X>0,-Neck_X*0.2,0) - if(Neck_Z>0,-Neck_Z*0.2,0))")
	generateExpression expObj expCont scalarNames scalarConts expString
)

fn MirrorTrapFixBoneRtoL =
(
	RTrapSupport = (getnodebyname ("Trap_R_Rot_Fix"))
	LTrapSupport = (getnodebyname ("Trap_L_Rot_Fix"))
	LTrapSupport.position.x= -RTrapSupport.position.x
	LTrapSupport.position.y= RTrapSupport.position.y
	LTrapSupport.position.z= RTrapSupport.position.z
)

fn MirrorTrapFixBoneLtoR =
(
	RTrapSupport = (getnodebyname ("Trap_R_Rot_Fix"))
	LTrapSupport = (getnodebyname ("Trap_L_Rot_Fix"))
	RTrapSupport.position.x= -LTrapSupport.position.x
	RTrapSupport.position.y= LTrapSupport.position.y
	RTrapSupport.position.z= LTrapSupport.position.z
)
--Creates a Neck/ Shoulders rig (currently added to Michael). This rig basically uses scalable trap bones above the clavicle to get better deformation on the area.
fn buildCollar =
(
	--Some cleaning... it makes sure any existent neck/shoulder rig gets deleted.
	CleanupRig = #("MH_R_Collar", "MH_L_Collar")
	for i=1 to CleanupRig.count do
	(
		try (delete (getnodebyname CleanupRig[i]))catch()
	)

	--Creates the 2 point helpers at the front

	RClaviclePos = getObjPos (getnodebyname (boneprefix +"R_Clavicle"))
	LClaviclePos = getObjPos (getnodebyname (boneprefix +"L_Clavicle"))
	RFrontCollar = RClaviclePos + [-0.0227203,-0.0390854,0.0255966]
	LFrontCollar = LClaviclePos + [0.0227212,-0.0390855,0.0255966]	
	
	RCollar = buildPointHelper "MH_R_Collar" RFrontCollar 0.01  helpercolour
	RCollar.parent=$'SKEL_Spine3'
	updatedUPD = "tag=BONETAG_R_Collar" + "\r\n"+ "exportTrans = true"		
	setUserPropbuffer RCollar updatedUPD	
	LCollar = buildPointHelper "MH_L_Collar" LFrontCollar 0.01  helpercolour
	LCollar.parent=$'SKEL_Spine3'
	updatedUPD = "tag=BONETAG_L_Collar" + "\r\n"+ "exportTrans = true"		
	setUserPropbuffer LCollar updatedUPD	

	select #(RCollar,LCollar)
	FreezeTransform()
		
	--Expressions for the collar bones.
	--X POSITION
	expCont = (".position.controller.Zero_Pos_XYZ.controller.X_Position.controller")
	scalarNames = #("Neck_Y", "Neck_X", "Neck_Z")
	scalarConts = #("$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
	expString = ("-2*(if((Neck_X-Neck_Y+Neck_Z)>0.7,2*degToRad((Neck_X-Neck_Y+Neck_Z)-0.7),0))")
	generateExpression $'MH_L_Collar' expCont scalarNames scalarConts expString	

	expCont = (".position.controller.Zero_Pos_XYZ.controller.Z_Position.controller")
	scalarNames = #("Neck_Y", "Neck_X", "Neck_Z")
	scalarConts = #("$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
	expString = ("2*(if((Neck_X-Neck_Y+Neck_Z)>0.7,2*degToRad((Neck_X-Neck_Y+Neck_Z)-0.7),0))")
	generateExpression $'MH_L_Collar' expCont scalarNames scalarConts expString

	--X POSITION
	expCont = (".position.controller.Zero_Pos_XYZ.controller.X_Position.controller")
	scalarNames = #("Neck_Y", "Neck_X", "Neck_Z")
	scalarConts = #("$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
	expString = ("-2*(if((-Neck_X+Neck_Y+Neck_Z)>0.7,2*degToRad((-Neck_X+Neck_Y+Neck_Z)-0.7),0))")
	generateExpression $'MH_R_Collar' expCont scalarNames scalarConts expString	

	expCont = (".position.controller.Zero_Pos_XYZ.controller.Z_Position.controller")
	scalarNames = #("Neck_Y", "Neck_X", "Neck_Z")
	scalarConts = #("$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller", "$'SKEL_Neck_1'.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
	expString = ("-2*(if((-Neck_X+Neck_Y+Neck_Z)>0.7,2*degToRad((-Neck_X+Neck_Y+Neck_Z)-0.7),0))")
	generateExpression $'MH_R_Collar' expCont scalarNames scalarConts expString

)


fn buildSkirtRolls =
(

-- 	try (delete $'*SkirtRoll') catch()

	-- Left Leg
	leftThigh = getObjPos (getnodebyname (boneprefix +"L_Thigh"))
	leftKnee = getObjPos (getnodebyname (boneprefix +"L_Calf"))

	LeftSkirtBackRollStart = leftThigh + [0,0.08,0.05]
	LeftSkirtBackEnd = inbetweenpoint leftThigh leftKnee 0.8

	LeftSkirtFrontRollStart = leftThigh + [0,-0.08,0.05]
	LeftSkirtFrontEnd = inbetweenpoint leftThigh leftKnee 0.8

	LeftSideStart = [0.188859,0.0037895,0.886339]
	LeftSideEnd = [0.21,0.0155,0.56]
		
	-- Right Leg
	rightThigh = getObjPos (getnodebyname (boneprefix +"R_Thigh"))
	rightKnee = getObjPos (getnodebyname (boneprefix +"R_Calf"))

	RightSkirtBackRollStart = rightThigh + [0,0.08,0.05]
	RightSkirtBackEnd = inbetweenpoint rightThigh rightKnee 0.8

	RightSkirtFrontRollStart = rightThigh + [0,-0.08,0.05]
	RightSkirtFrontEnd = inbetweenpoint rightThigh rightKnee 0.8

	RightSideStart = [-0.188859,0.0037895,0.886339]
	RightSideEnd = [-0.21,0.0155,0.56]
		
	-- middle
	midstart = inbetweenpoint leftThigh rightThigh 0.5
	midstartB = midstart + [0,0.08,0.05]
	midendB = midstart + [0,0.08,0.01]
		
	midstartF = midstart + [0,-0.08,0.05]
	midendF = midstart + [0,-0.08,0.01]



		
	-- Thigh rolls
	ex = getNodeByName "SM_M_BackSkirtRoll"
	if ex != undefined do (delete ex)
		buildNewBoneRA "SM_M_BackSkirtRoll" (findBoneTag "SM_M_BackSkirtRoll") midStartB MidEndB 0.02 0.01 dampenColour (getnodebyname (boneprefix +"Pelvis")) 0 (getnodebyname (boneprefix +"Pelvis"))
	ex = getNodeByName "SM_M_FrontSkirtRoll"
	if ex != undefined do (delete ex)
		buildNewBoneRA "SM_M_FrontSkirtRoll" (findBoneTag "SM_M_FrontSkirtRoll") midStartF MidEndF 0.02 0.01 dampenColour (getnodebyname (boneprefix +"Pelvis")) 0 (getnodebyname (boneprefix +"Pelvis"))
	ex = getNodeByName "SM_L_BackSkirtRoll"
	if ex != undefined do (delete ex)	
		buildNewBoneRA "SM_L_BackSkirtRoll" (findBoneTag "SM_L_BackSkirtRoll") LeftSkirtBackRollStart LeftSkirtBackEnd 0.05 0.01 dampenColour $'SM_M_BackSkirtRoll' 0 (getnodebyname (boneprefix +"L_Thigh"))
	ex = getNodeByName "SM_R_BackSkirtRoll"
	if ex != undefined do (delete ex)
		buildNewBoneRA "SM_R_BackSkirtRoll" (findBoneTag "SM_R_BackSkirtRoll" ) RightSkirtBackRollStart RightSkirtBackEnd 0.05 0.01 dampenColour $'SM_M_BackSkirtRoll' 0 (getnodebyname (boneprefix +"R_Thigh"))
	ex = getNodeByName "SM_L_FrontSkirtRoll"
	if ex != undefined do (delete ex)
		buildNewBoneRA "SM_L_FrontSkirtRoll" (findBoneTag "SM_L_FrontSkirtRoll") LeftSkirtFrontRollStart LeftSkirtFrontEnd 0.05 0.01 dampenColour  $'SM_M_FrontSkirtRoll'  0 (getnodebyname (boneprefix +"L_Thigh"))
	ex = getNodeByName "SM_R_FrontSkirtRoll"
	if ex != undefined do (delete ex)
		buildNewBoneRA "SM_R_FrontSkirtRoll" (findBoneTag "SM_R_FrontSkirtRoll")RightSkirtFrontRollStart RightSkirtFrontEnd 0.05 0.01 dampenColour $'SM_M_FrontSkirtRoll'  0 (getnodebyname (boneprefix +"R_Thigh"))

	ex = getNodeByName "SM_R_Skirt"
	if ex != undefined do (delete ex)		
		buildNewBoneRA "SM_R_Skirt" ("SM_R_Skirt") RightSideStart RightSideEnd 0.05 0.01 dampenColour $'SKEL_R_Thigh'  0 (getnodebyname (boneprefix +"R_Thigh"))		
	ex = getNodeByName "SM_L_Skirt"
	if ex != undefined do (delete ex)
		buildNewBoneRA "SM_L_Skirt" ("SM_L_Skirt") LeftSideStart LeftSideEnd 0.05 0.01 dampenColour $'SKEL_L_Thigh'  0 (getnodebyname (boneprefix +"L_Thigh"))				
		

	select #($SM_R_FrontSkirtRoll, $SM_L_FrontSkirtRoll, $SM_R_BackSkirtRoll, $SM_L_BackSkirtRoll, $SM_M_BackSkirtRoll, $SM_M_FrontSkirtRoll, $SM_R_Skirt, $SM_L_Skirt)
	FreezeTransform()	

	select #($SM_R_FrontSkirtRoll, $SM_L_FrontSkirtRoll, $SM_R_BackSkirtRoll, $SM_L_BackSkirtRoll, $SM_M_BackSkirtRoll, $SM_M_FrontSkirtRoll, $SM_R_Skirt, $SM_L_Skirt)
	$.boneEnable=false

	--NOW CREATE THE SKIRT SIT JOYSTICK
		sitJs = getNodeByName "SkirtSit"
		
		if sitJs == undefined do 
		(
			-- Takes the name, style (Square =1, Vertical=2, Horizontal=3), screen position and the eventual scale
			
			jsn = "SkirtSit"
			jstyle = 2
			jPos = [-0.75,0,0.1]
			scaleIt = 1
			createJoystick jsn jstyle jpos scaleit 
			
			sitJs = getNodeByName "SkirtSit"	
			
			select sitJs
			freezeTransform()
		)
		

	rolArray = #( 
		--expObj, expCont, scalarNames, scalarConts expString
		#("SM_R_BackSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller"), #("ThighX"), #("$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller"), ("ThighX * 0.2")),
		#("SM_R_BackSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller"), #("ThighY", "ThighZ"), #("$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller", "$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), ("min(0, ((ThighY * 1) + (ThighZ * 0.2)))")),
		#("SM_R_BackSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), #("Sit", "ThighZ"), #("$SkirtSit.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller", "$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), ("((min(0.2,(max(-1.5, ( ThighZ* 1)))) / 100) * ((Sit * -100) + 100)) + (((ThighZ* 0.7) / 100) * ((((Sit * -100) + 100) * -1) + 100))")),
			
		#("SM_L_BackSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller"), #("ThighX"), #("$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller"), ("ThighX * 0.2")),
		#("SM_L_BackSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller"), #("ThighY", "ThighZ"), #("$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller", "$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), ("max(0, ((ThighY * 1) - (ThighZ * 0.2)))")),	
		#("SM_L_BackSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), #("Sit", "ThighZ"), #("$SkirtSit.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller", "$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), ("((min(0.2,(max(-1.5, ( ThighZ * 1)))) / 100) * ((Sit * -100) + 100)) + (((ThighZ * 0.7) / 100) * ((((Sit * -100) + 100) * -1) + 100))")),
			
		#("SM_R_Skirt", (".rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller"), #("ThighY"), #("$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller"), ("if("+"\n"+"\t"+"ThighY < 0,"+"\n"+"\t"+"0,"+"\n"+"\t"+"0 - ThighY"+"\n"+")") ),
		#("SM_R_Skirt", (".rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), #("ThighZ"), #("$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), ("(((min(3,(max(-0.1, ( ThighZ * 1)))))  * - 1) - (min(0.2,(max(-1.5, ( ThighZ * 1)))))) / 2") ),
		#("SM_R_Skirt", (".position.controller.Zero_Pos_XYZ.controller.Y_Position.controller"), #("ThighX"), #("$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller"), ("ThighX * 0.1") ),			
			
		#("SM_L_Skirt", (".rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller"), #("ThighY"), #("$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller"), ("if("+"\n"+"\t"+"ThighY > 0,"+"\n"+"\t"+"0,"+"\n"+"\t"+"0 - ThighY"+"\n"+")") ),
		#("SM_L_Skirt", (".rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), #("ThighZ"), #("$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), ("(((min(3,(max(-0.1, ( ThighZ * 1)))))  * - 1) - (min(0.2,(max(-1.5, ( ThighZ * 1)))))) / 2") ),
		#("SM_L_Skirt", (".position.controller.Zero_Pos_XYZ.controller.Y_Position.controller"), #("ThighX"), #("$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller"), ("ThighX * 0.1") ),
			
		#("SM_R_FrontSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller"), #("ThighX"), #("$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller"), ("ThighX * 0.2")),
		#("SM_R_FrontSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller"), #("ThighZ", "ThighY"), #("$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller", "$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller"), ("min(0, ((ThighY * 1) - (ThighZ * 0.2)))")),
		#("SM_R_FrontSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), #("RThighZ", "LThighZ"), #("$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller", "$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), ("min(3,(max(-0.1, (( RThighZ * 1) + (LThighZ * 0.2)))))")),
			
		#("SM_L_FrontSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller"), #("ThighX"), #("$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.X_Rotation.controller"), ("ThighX * 0.2")),
		#("SM_L_FrontSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller"), #("ThighZ", "ThighY"), #("$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller", "$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller"), ("max(0, ((ThighY * 1) - (ThighZ * -0.2)))")),
		#("SM_L_FrontSkirtRoll", (".rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), #("LThighZ", "RThighZ"), #("$SKEL_L_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller", "$SKEL_R_Thigh.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"), ("min(3,(max(-0.1, (( LThighZ * 1) + (RThighZ * 0.2)))))"))			

	)
	

		for i = 1 to rolArray.count do 
		(
-- 			print ("index "+(i as string))			
			expObj = getNodeByName rolArray[i][1]
			expCont = rolArray[i][2]
			scalarNames = rolArray[i][3]
			scalarConts = rolArray[i][4]
			expString = rolArray[i][5]
		
-- 			print ("expObj: "+(expObj as string))
-- 			print ("expCont: "+(expCont as string))		
-- 			print ("scalarNames: "+(scalarNames as string))
-- 			print ("scalarConts: "+(scalarConts as string))
-- 			print ("expString: "+(expString as string))

			
			generateExpression expObj expCont scalarNames scalarConts expString
		)
		
	select #($SM_M_BackSkirtRoll, $SM_M_FrontSkirtRoll)
	for sbone in selection do (
		currentUDP = getUserPropbuffer	sbone
		updatedUPD = currentUDP + "\r\n"+ "exportTrans = true"
		setUserPropbuffer sbone updatedUPD
	)		

)






fn buildCalfRolls =
(
	
	-- Set up positions for all the bones	
	-- Left Leg
	leftKnee = getObjPos (getnodebyname (boneprefix +"L_Calf"))
	leftAnkle = getObjPos (getnodebyname (boneprefix +"L_Foot"))
	LeftCalfRollStart = inbetweenpoint leftKnee leftAnkle 0.5
	LeftCalfRollEnd = leftAnkle


	-- Right Leg
	rightKnee = getObjPos (getnodebyname (boneprefix +"R_Calf"))
	rightAnkle = getObjPos (getnodebyname (boneprefix +"R_Foot"))
	RightCalfRollStart = inbetweenpoint rightKnee rightAnkle 0.5
	RightCalfRollEnd = rightAnkle
	
		-- Calf Rolls
	buildNewBoneRA "RB_L_CalfRoll" (findBoneTag "RB_L_CalfRoll")  leftCalfRollStart leftCalfRollEnd 0.1 0.02 rollcolour (getnodebyname (boneprefix +"L_Calf")) 0 (getnodebyname (boneprefix +"L_Calf"))
	buildNewBoneRA "RB_R_CalfRoll" (findBoneTag "RB_R_CalfRoll")  rightCalfRollStart rightCalfRollEnd 0.1 0.02 rollcolour (getnodebyname (boneprefix +"R_Calf")) 0 (getnodebyname (boneprefix +"R_Calf"))
 
	-- Freeze them
	select #($RB_L_CalfRoll, $RB_R_CalfRoll)
	FreezeTransform()	

	-- Calfs
	x = 1
	y = 2
	z = 3
	FECTwistBoneSpecificAxis $'RB_L_CalfRoll' x (getnodebyname (boneprefix +"L_Foot")) y 0.5
	FECTwistBoneSpecificAxis  $'RB_R_CalfRoll' x (getnodebyname (boneprefix +"R_Foot")) y 0.5
		
)	





-- update this with Eriks curl pos
fn buildHandCurling = 
(
	
	try (delete $'*_Curl') catch()	
	try (delete $'*_Fascia') catch()	
	
	-- Add an extra bone between the wrist and 4th finger
	-- do some reparenting
	leftwrist = getObjPos (getnodebyname (boneprefix +"L_Hand"))
	leftend = getObjPos (getnodebyname (boneprefix +"L_Finger30"))
	leftstart = (inbetweenpoint leftwrist leftend  0.3) 	
	fingercurl = buildNewBoneRA (boneprefix+ "L_Finger4_Curl") (findBoneTag (boneprefix+ "L_Finger4_Curl")) leftstart leftend thinbone nofin colourleft  (getnodebyname (boneprefix +"L_Hand"))  0 -1
	select fingercurl
	FreezeTransform()		
	select (getnodebyname (boneprefix +"L_Finger30"))
	selectmore (getnodebyname (boneprefix +"L_Finger40"))
	$.parent = fingercurl	

		
	rightwrist = getObjPos (getnodebyname (boneprefix +"R_Hand"))
	rightend = getObjPos (getnodebyname (boneprefix +"R_Finger30"))
	rightstart = (inbetweenpoint rightwrist rightend  0.3) 	
	fingercurl = buildNewBoneRA (boneprefix+ "R_Finger4_Curl") (findBoneTag (boneprefix+ "R_Finger4_Curl")) rightstart rightend thinbone nofin colourright  (getnodebyname (boneprefix +"R_Hand"))  0 -1
	select fingercurl
	FreezeTransform()		
	select (getnodebyname (boneprefix +"R_Finger30"))
	selectmore (getnodebyname (boneprefix +"R_Finger40"))
	$.parent = fingercurl			

		
	thumb1= getObjPos  (getnodebyname (boneprefix +"L_Finger00"))
	thumb2= getObjPos  (getnodebyname (boneprefix +"L_Finger01"))
	forefinger = getObjPos  (getnodebyname (boneprefix +"L_Finger10")) 
	faciastart = (inbetweenpoint thumb1 forefinger 0.5) 
	faciaend = (inbetweenpoint thumb2 forefinger 0.5) 
	fascia = buildNewBoneRA (boneprefix+ "L_Fascia_Curl") (findBoneTag (boneprefix+ "L_Fascia_Curl")) faciastart faciaend thinbone 0.01 colourleft  (getnodebyname (boneprefix +"L_Hand"))  60 -1
	select fascia
	FreezeTransform()	
		
		
	thumb1= getObjPos  (getnodebyname (boneprefix +"R_Finger00"))
	thumb2= getObjPos  (getnodebyname (boneprefix +"R_Finger01"))
	forefinger = getObjPos  (getnodebyname (boneprefix +"R_Finger10")) 
	faciastart = (inbetweenpoint thumb1 forefinger 0.5) 
	faciaend = (inbetweenpoint thumb2 forefinger 0.5) 
	fascia = buildNewBoneRA (boneprefix+ "R_Fascia_Curl") (findBoneTag (boneprefix+ "R_Fascia_Curl")) faciastart faciaend thinbone 0.01 colourright (getnodebyname (boneprefix +"R_Hand"))  -60 -1
	select fascia
	FreezeTransform()	
			
		
)






-- Build Clavicle Rolls
fn buildClavicleRolls = 
(

	-- Collect all the bones and their positions
	leftclavicle = getnodebyname (boneprefix +"L_Clavicle")
	leftupperarm = getnodebyname (boneprefix +"L_UpperArm")
	leftforearm = getnodebyname (boneprefix +"L_Forearm")
		
	leftclaviclepos = getObjPos leftclavicle 
	leftupperarmpos = getObjPos leftupperarm
	leftforearmpos = getObjPos leftforearm
	leftendpoint=  inbetweenpoint leftupperarmpos leftforearmpos 0.4
	
	rightclavicle = getnodebyname (boneprefix +"R_Clavicle")
	rightupperarm = getnodebyname (boneprefix +"R_UpperArm")
	rightforearm = getnodebyname (boneprefix +"R_Forearm")
		
	rightclaviclepos = getObjPos rightclavicle 
	rightupperarmpos = getObjPos rightupperarm
	rightforearmpos = getObjPos rightforearm
	rightendpoint=  inbetweenpoint rightupperarmpos rightforearmpos 0.4
	
	
	-- Create the roll bones and freeze the transforms
	buildNewBoneRA "RB_L_ClavicleRoll" "0"  leftclaviclepos leftendpoint  0.07 0.02 dampenColour leftclavicle 90 -1
	buildNewBoneRA "RB_R_ClavicleRoll" "0"  rightclaviclepos rightendpoint  0.07 0.02 dampenColour rightclavicle 90 -1
	
	select #($RB_L_ClavicleRoll, $RB_R_ClavicleRoll)
	FreezeTransform()	
	
	
	
	-- Set up the lookat constraints
	-- Make the shoulders look at the shoulder helpers
	
	clavLookL = LookAt_Constraint relative:true upnode_world: false pickUpNode: (getnodebyname (boneprefix +"L_UpperArm")) viewline_length_abs:false 
	clavLookL = LookAt_Constraint relative:true upnode_world: false pickUpNode: (getnodebyname (boneprefix +"L_Clavicle")) viewline_length_abs:false 
		
		
	clavLookL.appendTarget (getnodebyname (boneprefix +"L_UpperArm")) 50
	clavLookL.appendTarget (getnodebyname (boneprefix +"L_ForeArm")) 50
	$'RB_L_ClavicleRoll'.rotation.controller = clavLookL	
		
		
	clavLookR = LookAt_Constraint relative:true upnode_world: false pickUpNode: (getnodebyname (boneprefix +"R_UpperArm")) viewline_length_abs:false 
	clavLookR = LookAt_Constraint relative:true upnode_world: false pickUpNode: (getnodebyname (boneprefix +"R_Clavicle")) viewline_length_abs:false 
		
		
	clavLookR.appendTarget (getnodebyname (boneprefix +"R_UpperArm")) 50
	clavLookR.appendTarget (getnodebyname (boneprefix +"R_ForeArm")) 50
	$'RB_R_ClavicleRoll'.rotation.controller = clavLookR		
	
		
)





-- 	fn buildShoulderRig = 
-- 	(
-- 		rb_R_ArmRoll = $RB_R_ArmRoll 
-- 		rb_L_ArmRoll = $RB_L_ArmRoll 
-- 		
-- 		if rb_R_ArmRoll != undefined then
-- 		(
-- 			if rb_L_ArmRoll != undefined then
-- 			(
-- 				--first we will configure the positional expressions on the allready existing bones
-- 				
-- 				
-- 				scalarNames = #()
-- 					append scalarNames "R_UpperArm_RotZ"
-- 				scalarConts = #()
-- 					append scalarConts "$Skel_R_UpperArm.rotation.controller[2].controller.Z_Rotation.controller"
-- 				expString = ("if"+"\r\n"+"("+"\r\n"+"\t"+"R_UpperArm_RotZ  > 0.1,"+"\r\n"+"\t"+"degToRad(((R_UpperArm_RotZ) / 1.2952) * 5),"+"\r\n"+"\t"+"(R_UpperArm_RotZ * (R_UpperArm_RotZ * 0.05))"+"\r\n"+")")
-- 				
-- 				generateExpression $RB_R_ArmRoll ".pos.controller.Zero_Pos_XYZ.controller.X_Position.controller" scalarNames scalarConts expString

-- 				scalarNames = #()
-- 					append scalarNames "L_UpperArm_RotZ"
-- 				scalarConts = #()
-- 					append scalarConts "$Skel_L_UpperArm.rotation.controller[2].controller.Z_Rotation.controller"
-- 				expString = ("if"+"\r\n"+"("+"\r\n"+"\t"+"L_UpperArm_RotZ  > 0.1,"+"\r\n"+"\t"+"degToRad(((L_UpperArm_RotZ) / 1.2952) * 5),"+"\r\n"+"\t"+"(L_UpperArm_RotZ * (L_UpperArm_RotZ * 0.05))"+"\r\n"+")")
-- 				
-- 				generateExpression $RB_L_ArmRoll ".pos.controller.Zero_Pos_XYZ.controller.X_Position.controller" scalarNames scalarConts expString
-- 				
-- 				
-- 				--ok now we've updated the existing bones we need to add the armpits then the deltoids
-- 				--MH_r_DELTOID
-- 					deltPoint = Point pos:[0,0,0]
-- 					deltPoint.size = 0.075
-- 					deltPoint.axisTripod = on
-- 					deltPoint.box = on
-- 						deltPoint.wirecolor = [227,153,153]
-- 					deltPoint.name = "MH_R_Deltoid"
-- 					deltPoint.parent = $SKEL_R_Clavicle 
-- 	-- 				deltPoint.transform = (matrix3 [-0.921894,0.311577,-0.230286] [-0.302287,-0.950222,-0.0755172] [-0.242353,-6.19143e-006,0.970187] [-0.126309,0.0569053,1.45553])
-- 					select deltPoint
-- 					
-- 	-- 				fixDumbShitMaxRotations deltPoint
-- 					
-- 					in coordsys parent deltPoint.rotation = (quat 0 0 0 0)
-- 					in coordsys parent deltPoint.position = [0.117402,-0.0290057,-0.0209383]
-- 					FreezeTransform()	
-- 					
-- 					deltPoint.rotation.controller.Available.controller = Euler_XYZ ()
-- 				--x rotation
-- 					scalarNames = #()
-- 						append scalarNames "R_Clavicle_RotY"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_R_Clavicle.rotation.controller[2].controller.Y_Rotation.controller"
-- 					expString = ("if"+"\r\n"+"("+"\r\n"+"\t"+scalarNames[1]+" < -0.15932,"+"\r\n"+"\t"+"degToRad(((("+scalarNames[1]+" + 0.15932) / -0.717843) * -100) * -0.75567 ),"+"\r\n"+"\t"+"0"+"\r\n"+")")			
-- 					generateExpression $MH_R_Deltoid ".rotation.controller.Euler_XYZ.controller.X_Rotation.controller" scalarNames scalarConts expString

-- 				--y rotation
-- 					scalarNames = #()
-- 						append scalarNames "R_Clavicle_RotY"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_R_Clavicle.rotation.controller[2].controller.Y_Rotation.controller"
-- 					expString = ("if"+"\r\n"+"("+"\r\n"+"\t"+scalarNames[1]+" < -0.15932,"+"\r\n"+"\t"+"degToRad(((("+scalarNames[1]+" + 0.15932) / -0.717843) * -100) * 0.13996  ),"+"\r\n"+"\t"+"0"+"\r\n"+")")			
-- 					generateExpression $MH_R_Deltoid ".rotation.controller.Euler_XYZ.controller.Y_Rotation.controller" scalarNames scalarConts expString

-- 				--z rotation
-- 					scalarNames = #()
-- 						append scalarNames "R_Clavicle_RotY"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_R_Clavicle.rotation.controller[2].controller.Y_Rotation.controller"
-- 					expString = ("if"+"\r\n"+"("+"\r\n"+"\t"+scalarNames[1]+" < -0.15932,"+"\r\n"+"\t"+"degToRad(((("+scalarNames[1]+" + 0.15932) / -0.717843) * -100) * 0.43219 ),"+"\r\n"+"\t"+"0"+"\r\n"+")")			
-- 					generateExpression $MH_R_Deltoid ".rotation.controller.Euler_XYZ.controller.Z_Rotation.controller" scalarNames scalarConts expString

-- 				--MH_L_DELTOID
-- 					deltPoint = Point pos:[0,0,0]
-- 					deltPoint.size = 0.075
-- 					deltPoint.axisTripod = on
-- 					deltPoint.box = on		
-- 						deltPoint.wirecolor = [184,228,152]
-- 					deltPoint.name = "MH_L_Deltoid"
-- 					deltPoint.parent = $SKEL_L_Clavicle
-- 	-- 				deltPoint.transform = (matrix3 [0.921694,0.311886,-0.230667] [0.302574,-0.950122,-0.0756411] [0.242752,7.56234e-005,0.970088] [0.126441,0.0569476,1.45548])
-- 					
-- 					
-- 					select deltPoint
-- 	-- 				fixDumbShitMaxRotations deltPoint
-- 					
-- 								
-- 					
-- 					in coordsys parent deltPoint.rotation = (quat 0 0 0 0)
-- 					in coordsys parent deltPoint.position = [0.117549,-0.029002,0.020955]
-- 					freezeTransform()	
-- 					
-- 					deltPoint.rotation.controller.Available.controller = Euler_XYZ ()
-- 				--x rotation
-- 					scalarNames = #()
-- 						append scalarNames "L_Clavicle_RotY"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_L_Clavicle.rotation.controller[2].controller.Y_Rotation.controller"
-- 					expString = ("("+"\r\n\t"+"if"+"\r\n\t"+"("+"\r\n\t\t"+scalarNames[1]+" > 0.15932,"+"\r\n\t\t"+"degToRad(((("+scalarNames[1]+" - 0.15932) / -0.717843) * -100) * -0.75567 ),"+"\r\n\t\t"+"0"+"\r\n\t"+")"+"\r\n"+")* -1")
-- 					generateExpression $MH_L_Deltoid ".rotation.controller.Euler_XYZ.controller.X_Rotation.controller" scalarNames scalarConts expString

-- 					--y rotation
-- 					scalarNames = #()
-- 						append scalarNames "L_Clavicle_RotY"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_L_Clavicle.rotation.controller[2].controller.Y_Rotation.controller"
-- 					expString = ("if"+"\r\n"+"("+"\r\n\t"+scalarNames[1]+" > 0.15932,"+"\r\n\t"+"degToRad(((("+scalarNames[1]+" - 0.15932) / -0.717843) * -100) * 0.13996 ),"+"\r\n\t"+"0"+"\r\n"+")")
-- 					generateExpression $MH_L_Deltoid ".rotation.controller.Euler_XYZ.controller.Y_Rotation.controller" scalarNames scalarConts expString

-- 					--z rotation
-- 					scalarNames = #()
-- 						append scalarNames "L_Clavicle_RotY"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_L_Clavicle.rotation.controller[2].controller.Y_Rotation.controller"
-- 					expString = ("("+"\r\n\t"+"if"+"\r\n\t"+"("+"\r\n\t\t"+scalarNames[1]+" > 0.15932,"+"\r\n\t\t"+"degToRad(((("+scalarNames[1]+" - 0.15932) / -0.717843) * -100) * 0.43219 ),"+"\r\n\t\t"+"0"+"\r\n\t"+")"+"\r\n"+")* -1")
-- 					generateExpression $MH_L_Deltoid ".rotation.controller.Euler_XYZ.controller.Z_Rotation.controller" scalarNames scalarConts expString

-- 				--MH_R_Armpit
-- 					deltPoint = Point pos:[0,0,0]
-- 					deltPoint.size = 0.075
-- 					deltPoint.axisTripod = on
-- 					deltPoint.box = on			
-- 					deltPoint.wirecolor = [227,153,153]					
-- 					deltPoint.name = "MH_R_Armpit"
-- 					deltPoint.parent = $SKEL_R_Clavicle
-- 	-- 				deltPoint.transform = (matrix3 [-0.921894,0.311577,-0.230285] [-0.302288,-0.950221,-0.0755135] [-0.24235,-3.11434e-006,0.970187] [-0.0319196,-0.00723728,1.50068])
-- 					select deltPoint
-- 	-- 				fixDumbShitMaxRotations deltPoint
-- 					
-- 					in coordsys parent deltPoint.rotation = (quat 0 0 0 0)
-- 					in coordsys parent deltPoint.position = [0,0,0]				
-- 					freezeTransform()	
-- 					
-- 					deltPoint.rotation.controller.Available.controller = Euler_XYZ ()
-- 				--x rotation
-- 					scalarNames = #()
-- 						append scalarNames "R_Clavicle_RotX"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_R_Clavicle.rotation.controller[2].controller.X_Rotation.controller"
-- 					expString = (scalarNames[1]+" - "+scalarNames[1] )
-- 					generateExpression $MH_R_Armpit ".rotation.controller.Euler_XYZ.controller.X_Rotation.controller" scalarNames scalarConts expString

-- 					--y rotation
-- 					scalarNames = #()
-- 						append scalarNames "R_Clavicle_RotY"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_R_Clavicle.rotation.controller[2].controller.Y_Rotation.controller"
-- 					expString = (scalarNames[1]+" / 2")
-- 					generateExpression $MH_R_Armpit ".rotation.controller.Euler_XYZ.controller.Y_Rotation.controller" scalarNames scalarConts expString

-- 					--z rotation
-- 					scalarNames = #()
-- 						append scalarNames "R_Clavicle_RotZ"
-- 						append scalarNames "R_UpperArm_RotZ"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_R_Clavicle.rotation.controller[2].controller.Z_Rotation.controller"
-- 						append scalarConts "$Skel_R_UpperArm.rotation.controller[2].controller.Z_Rotation.controller"
-- 					expString = ("if"+"\r\n"+"("+"\r\n\t"+scalarNames[2]+" < 1,"+"\r\n\t"+scalarNames[1]+" / 3,"+"\r\n\t"+"0"+"\r\n"+")")
-- 					generateExpression $MH_R_Armpit ".rotation.controller.Euler_XYZ.controller.Z_Rotation.controller" scalarNames scalarConts expString

-- 					--MH_L_Armpit
-- 					deltPoint = Point pos:[0,0,0]
-- 					deltPoint.size = 0.075
-- 					deltPoint.axisTripod = on
-- 					deltPoint.box = on			
-- 					deltPoint.wirecolor = [184,228,152]					
-- 					deltPoint.name = "MH_L_Armpit"
-- 					deltPoint.parent = $SKEL_L_Clavicle

-- 	-- 				deltPoint.transform = (matrix3 [0.921894,0.311577,-0.230285] [0.302288,-0.950222,-0.0755136] [0.24235,-3.54648e-006,0.970189] [0.0319196,-0.00723726,1.50068])
-- 					select deltPoint
-- 	-- 				fixDumbShitMaxRotations deltPoint
-- 					
-- 					
-- 					
-- 					in coordsys parent deltPoint.rotation = (quat 0 0 0 0)
-- 					in coordsys parent deltPoint.position = [0,0,0]
-- 					freezeTransform()	
-- 					
-- 					deltPoint.rotation.controller.Available.controller = Euler_XYZ ()
-- 				--x rotation
-- 					scalarNames = #()
-- 						append scalarNames "L_Clavicle_RotX"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_L_Clavicle.rotation.controller[2].controller.X_Rotation.controller"
-- 					expString = ("("+scalarNames[1]+" - "+scalarNames[1]+") * -1" )
-- 					generateExpression $MH_L_Armpit ".rotation.controller.Euler_XYZ.controller.X_Rotation.controller" scalarNames scalarConts expString

-- 					--y rotation
-- 					scalarNames = #()
-- 						append scalarNames "L_Clavicle_RotY"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_L_Clavicle.rotation.controller[2].controller.Y_Rotation.controller"
-- 					expString = ("("+scalarNames[1]+" / 2)")
-- 					generateExpression $MH_L_Armpit ".rotation.controller.Euler_XYZ.controller.Y_Rotation.controller" scalarNames scalarConts expString

-- 					--z rotation
-- 					scalarNames = #()
-- 						append scalarNames "L_Clavicle_RotZ"
-- 						append scalarNames "L_UpperArm_RotZ"
-- 					scalarConts = #()
-- 						append scalarConts "$Skel_L_Clavicle.rotation.controller[2].controller.Z_Rotation.controller"
-- 						append scalarConts "$Skel_L_UpperArm.rotation.controller[2].controller.Z_Rotation.controller"
-- 					expString = ("if"+"\r\n"+"("+"\r\n\t"+scalarNames[2]+" < 1,"+"\r\n\t"+scalarNames[1]+" / 3,"+"\r\n\t"+"0"+"\r\n"+")")
-- 					generateExpression $MH_L_Armpit ".rotation.controller.Euler_XYZ.controller.Z_Rotation.controller" scalarNames scalarConts expString

-- 					clearSelection()
-- 			)
-- 			else
-- 			(
-- 				messageBox "Please ensure Secondary Roll/Twist bones are present." Beep:true
-- 			)
-- 		)
-- 		else
-- 		(
-- 			messageBox "Please ensure Secondary Roll/Twist bones are present." Beep:true
-- 		)
-- 	clearSelection()	
-- 	)
-- 		

fn buildShoulderRig side = 
(
	shoulderBoneName = ("MH_"+side+"_Shoulder")
	scapRootName = ("MH_"+side+"_Scap_ROOT")
	scapName = ("MH_"+side+"_Scap")
	
	shoulderParent = getNodeByName ("SKEL_"+side+"_Clavicle")
	
	upperArm = getNodeByName ("SKEL_"+side+"_UpperArm")


	--now we'll build the shoulderbone
	
	sourcePos = shoulderParent.position
	destPos = upperArm.position
	zaxis = [0,-1,0]
	
	shoulderBone = BoneSys.createBone sourcePos destPos zaxis
	in coordsys local rotate shoulderBone (angleaxis 90 [1,0,0])
	
	boneWidth = 0.035
	bfinsize = 0.013
	
	shoulderBone.height = bonewidth
	shoulderBone.width = bonewidth
	shoulderBone.taper = 90.0
	shoulderBone.parent = undefined
	shoulderBone.sidefins = on
	shoulderBone.sidefinssize = bfinsize
	shoulderBone.wirecolor = green
	shoulderBone.name = shoulderBoneName
	shoulderBone.parent = shoulderParent
	select shoulderBone
	$.boxmode = off
	freezeTransform()
	
	scapRoot = point pos:[0,0,0] name:scapRootName
	scapRoot.axistripod = on
	scapRoot.cross = on
	scapRoot.Box = on
	scapRoot.size = 0.11
	scapRoot.wirecolor = (color 28 28 177)
	scapRoot.parent = shoulderBone
	
	if side == "R" then
	(
		in coordsys parent scapRoot.rotation = (quat -0.120559 -0.0192621 0.980089 -0.156587)
		in coordsys parent scapRoot.position = [0.181895,0,0]
	)
	else
	(
		in coordsys parent scapRoot.rotation = (quat 0.980088 0.156588 -0.120566 0.0192634)
		in coordsys parent scapRoot.position = [0.181895,0,0]		
	)

	
	
	select scapRoot
	freezeTransform()
	
	scapBone = point pos:[0,0,0] name:scapName
	scapBone.parent = scapRoot
	scapBone.axistripod = on
	scapBone.cross = on
	scapBone.Box = on
	scapBone.wirecolor = (color 28 28 177)
	scapBone.size = 0.11
	
	
	
	if side == "R" then
	(
		in coordsys parent scapBone.rotation = (quat 0 8.39735e-007 0.159319 0.987227)
		in coordsys parent scapBone.position = [-0.016,0.072,-0.043]
	)
	else
	(
		in coordsys parent scapBone.rotation = (quat -3.81708e-007 1.15588e-006 -0.159321 0.987227)
		in coordsys parent scapBone.position = [0.0163943,0.0719995,-0.0429997]
	)
	
	
	select scapBone
		freezeTransform()
-- 		
-- 		--now we need to make the expressions
-- 		/*
-- 		need to pass in:
-- 			1) name of object the expression is for
-- 			2) controller the expression is on (as a string)
-- 			3) name of scalars - do this as an array (of strings) so we cna loop through multiple scalars
-- 			4) controller the scalars point to - do this as array (of strings) with an entry for each item in the scalarNames array
-- 			5) full expression string
-- 		*/
-- 	-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------	
-- 	-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------	
		--SHOULDER
		--first we add the eulerXYZ to shoulderBone
		shoulderBone.rotation.controller.Available.controller = Euler_XYZ ()
		
		expObj = shoulderBone
		expCont = (".rotation.controller.Euler_XYZ.controller.Z_Rotation.controller")
		scalarNames = #((side+"_Clav_Z"))
		scalarConts = #("$SKEL_"+side+"_Clavicle.rotation.controller.Zero_Euler_XYZ.controller.Z_rotation.controller")
		/*
		********************
		MAY NEED TO MOD EXPR STRING FOR OPPOSITE SIDE
		*****************
		*/
		expString = undefined
		
		if side == "R" then
		(
			--expString = ("if"+"\r\n"+"("+"\r\n\t"+scalarNames[1]+" > 0,"+"\r\n\t"+"max (-0.8, ("+scalarNames[1]+" * -1.2)),"+"\r\n\t"+"("+"\r\n\t\t"+"if"+"\r\n\t\t"+"("+"\r\n\t\t"+scalarNames[1]+ "< 0.0,"+"\r\n\t\t"+"max (("+scalarNames[1]+"), -0.4),"+"\r\n\t\t"+"0"+"\r\n\t\t"+")"+"\r\n\t"+")"+"\r\n\n"+")")
			expString = ("if "+"\n"+"("+"\r\t"ScalarNames[1]+" > 0,"+"\r\t"+"min( 0.8, ("+scalarNames[1]+" * ("+scalarNames[1]+" * 1 ))),"+"\r\t"+"max( -1, ("+scalarNames[1]+" * ("+SCALARnAMES[1]+" * -1 )))"+"\r"+")")
		)
		else
		(
			--expString = ("if"+"\r\n"+"("+"\r\n\t"+scalarNames[1]+" > 0,"+"\r\n\t"+"min (-0.8, ("+scalarNames[1]+" * 1)),"+"\r\n\t"+"("+"\r\n\t\t"+"if"+"\r\n\t\t"+"("+"\r\n\t\t"+scalarNames[1]+ "< 0.0,"+"\r\n\t\t"+"max (("+scalarNames[1]+"), -0.4),"+"\r\n\t\t"+"0"+"\r\n\t\t"+")"+"\r\n\t"+")"+"\r\n\n"+")")
			expString = ("if "+"\n"+"("+"\r\t"ScalarNames[1]+" > 0,"+"\r\t"+"min( 0.8, ("+scalarNames[1]+" * ("+scalarNames[1]+" * 1 ))),"+"\r\t"+"max( -1, ("+scalarNames[1]+" * ("+SCALARnAMES[1]+" * -1 )))"+"\r"+")")
		)
			
			generateExpression expObj expCont scalarNames scalarConts expString
-- 	-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------	
-- 	-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------	
		--MH_R_Scap_ROOT
		--first we add the eulerXYZ to shoulderBone
		scapRoot.rotation.controller.Available.controller = Euler_XYZ ()	
		
		expObj = scapRoot
		expCont = (".rotation.controller.Euler_XYZ.controller.Z_Rotation.controller")
		scalarNames = #((side+"_Clav_Z"))
		scalarConts = #("$SKEL_"+side+"_Clavicle.rotation.controller.Zero_Euler_XYZ.controller.Z_rotation.controller")
	/*
	********************
	MAY NEED TO MOD EXPR STRING FOR OPPOSITE SIDE
	*****************
	*/	
		expString = ("if"+"\r\n"+"("+"\r\n\t"+scalarNames[1]+" > 0.32,"+"\r\n\t"+"0 - ("+scalarNames[1]+" * 0.75),"+"\r\n\t"+"-0.075"+"\r\n"+")")
		
		if side == "L" do 
		(
			expString = "(if"+"\r\n"+"("+"\r\n\t"+scalarNames[1]+" > 0.32,"+"\r\n\t"+"0 - ("+scalarNames[1]+" * 0.75),"+"\r\n\t"+"-0.075"+")) * -1"
		)
		
		generateExpression expObj expCont scalarNames scalarConts expString
-- 	-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------	
-- 	-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		--MH_R_Scap_TEST this node has 2 position AND rotation
		--POS
		scapBone.position.controller.Available.controller = Position_XYZ ()
		
		expObj = scapBone
		expCont = (".pos.controller.Position_XYZ.controller.X_Position.controller")
		scalarNames = #((side+"_UpperArm_Z"))
		scalarConts = #(("$SKEL_"+side+"_UpperArm.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller"))
		expString = ("if"+"\r\n"+"("+"\r\n\t"+scalarNames[1]+" > 0,"+"\r\n\t"+"("+scalarNames[1]+" * -0.025),"+"\r\n\t"+"0"+"\r\n"+")")
		
		if side == "L" do 
		(
			expString = "(if"+"("+"\r\n\t"+scalarNames[1]+" > 0,"+"\r\n\t"+"("+scalarNames[1]+" * -0.025),"+"\r\n\t"+"0"+")) * -1"
		)
		
		generateExpression expObj expCont scalarNames scalarConts expString

		expObj = scapBone
		expCont = (".pos.controller.Position_XYZ.controller.Z_Position.controller")
		scalarNames = #((side+"_Clav_Z"))
		scalarConts = #("$SKEL_"+side+"_Clavicle.rotation.controller.Zero_Euler_XYZ.controller.Y_rotation.controller")	
		expString = ("("+"if"+"\r\n"+"("+"\r\n\t"+scalarNames[1]+" > 0,"+"\r\n\t"+scalarNames[1]+" * -0.2,"+"\r\n\t"+"0"+")) * -1" )
		
		if side == "L" do 
		(
			expString = ("if"+"\r\n"+"("+"\r\n\t"+scalarNames[1]+" > 0,"+"\r\n\t"+scalarNames[1]+" * -0.2,"+"\r\n\t"+"0"+")")
		)
		
		generateExpression expObj expCont scalarNames scalarConts expString
		
		--ROT
		scapBone.rotation.controller.Available.controller = Euler_XYZ ()	
		
		expObj = scapBone
		expCont = (".rotation.controller.Euler_XYZ.controller.Y_Rotation.controller")
		scalarNames = #((side+"_Clav_Y"))
		scalarConts = #("$SKEL_"+side+"_Clavicle.rotation.controller.Zero_Euler_XYZ.controller.Y_rotation.controller")	
		
		expString = scalarNames[1]
		generateExpression expObj expCont scalarNames scalarConts expString
		
		setUserPropBuffer scapBone "exportTrans = true"
)

fn removeOldHeels = 
(
	--first off delete any exisitng heel shit
	obArray = objects as array
	
	jsy = getNodeByName "HeelHeight"
	
	if jsY != undefined do --set the slider to 0
	(
		print "Resetting heel height."
		in coordsys parent jsY.position[2] = 0.0
	)
	
	for o = obArray.count to 1 by -1 do 
	(
		ltoe = "EO_L_Toe"
		rtoe = "EO_R_Toe"
		lFoot = "EO_L_Foot"
		rFoot = "EO_R_Foot"
		
		jys = "HeelHeight"
		jsR = "RECT_HeelHeight"
		jsT = "TEXT_HeelHeight"
				
		
		obj = obArray[o]
		
		if obj.name == lToe then
		(
			print ("Deleting "+obj.name)
			delete obj
		)
		else
		(
			if obj.name == rToe then
			(
				print ("Deleting "+obj.name)
				delete obj
			)
			else
			(
				if obj.name == lFoot then 
				(
					print ("Deleting "+obj.name)
					delete obj
				)
				else
				(
					if obj.name == rFoot then 
					(
						print ("Deleting "+obj.name)
						delete obj
					)
					else
					(
						if obj.name == jys then 
						(
							print ("Deleting "+obj.name)
							delete obj
						)					
						else
						(
							if obj.name == jsR then 
							(
								print ("Deleting "+obj.name)
								delete obj
							)
							else
							(
								if obj.name == jsT then 
								(
									print ("Deleting "+obj.name)
									delete obj
								)								
							)
						)
					)
				)
			)
		)
		
	)
	
	--now we need to clean the skel Root
	skelRoot = getNodeByName "SKEL_ROOT"
	
	srCnt = skelRoot.pos.controller.count
	
	cont = skelRoot.pos.controller
	
	for cntNo = srCnt to 1 by -1 do
	(
		contName = cont.getName cntNo
		
		if contName == "HeelHeight" do 
		(
			print "Removing old heel controller from SkelRoot"
			cont.delete cntNo
		)
	)
)

fn buildHiHeels type = 
(
	--if type is 1 then we need to add an extra offset of -0.037 to the heel offset
	
	sides = #("R", "L") 
	
-- 	side = "R"
	
	toeOffset = undefined	
	
	for side in sides do 
	(
		realFoot = getNodeByName ("SKEL_"+side+"_Foot")

-- 		toeOffset = undefined
		
		realToe = getNodeByName ("Skel_"+side+"_Toe0")
		
-- 		js = getNodeByName "HeelHeight"
-- 		jsRect = getNodeByName "RECT_HeelHeight"
-- 		jsText = getNodeByName "TEXT_HeelHeight"
-- 		
-- 		if js != undefined do (delete js)
-- 		if jsRect != undefined do (delete jsRect)
-- 		if jsText != undefined do (delete jsText)
		
		if realFoot != undefined do
		(		
			if side == "L" then
			(
	-- 			xP = 0.148
				xP = realtoe.position[1]
			)
			else
			(
				xP = -0.148
	-- 			xP = $SKEL_R_Toe0.position.controller[2].X_position
			)
	-- 		
	-- 		xP = realToe.position.controller[2].X_position
			
			heelPos = realFoot.position
			
			heelBone = bonesys.createBone heelPos [xP,-0.035331,-0.0441366] [-1,0,0]
			heelBone.parent = realFoot
			heelBone.width = 0.05
			heelBone.height = 0.05
			heelBone.sidefins = true
			heelBone.sidefinssize = 0.01
			heelBone.name = ("EO_"+side+"_Foot")
			heelBone.wirecolor = realFoot.wirecolor
			
			--now do toe
			toeBone = bonesys.createBone [xP,-0.035331,-0.0441366] [xP,-0.110433,-0.0441366] [1,0,0]
			toeBone.parent = heelBone
			toeBone.width = 0.05
			toeBone.height = 0.05
			toeBone.sidefins = true
			toeBone.sidefinssize = 0.01
			toeBone.name = ("EO_"+side+"_Toe")
			toeBone.wirecolor = heelBone.wirecolor
			
			--now we need to freeze them and then setup the expressions on the toes
			select heelBone
			FreezeTransform()
			select toeBone
			FreezeTransform()
		
			--now align the heel bone to the parent bones orientation so they point in the same angle
			in coordsys parent heelBone.rotation.controller[1].Y_Rotation = 0				
			
			toeOffset = ((in coordsys world realToe.position[3]) - (in coordsys world toeBone.position[3]))
			
			--add an euler controller to the 3rd element of the toe rotation
			toeBone.rotation.controller.Available.controller = Euler_XYZ ()
			--now add expression to toe Z axis
			
			scalarNames = #(("SKEL_"+side+"_Toe0_Z"))

			realToeBone = getNodeByName ("Skel_"+side+"_Toe0")

			toeDriverController = ("$Skel_"+side+"_Toe0.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
			
			scalarConts = #((toeDriverController))

			generateExpression toeBone ".rotation.controller[3].Z_Rotation.controller" scalarNames scalarConts (scalarNames[1]+" * 1.0")
			
			--now we need to add the clamp to the foot bone
			heelbone.rotation.controller.available.controller = Euler_XYZ()
			
			scalarNames = #((side+"FootZ"))
			
			realFootBone = getNodeByName ("Skel_"+side+"_Foot")
			
			footDriverController = ("$Skel_"+side+"_Foot.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
			
			scalarConts = #((footDriverController))
			
			expStr = ("if ("+"\n"+"\t"+scalarNames[1]+" < -0.87,"+"\n\t"+"("+scalarNames[1]+" * -1) - 0.87,"+"\n\t"+"0)")
			
			print "Running foot clamp on "+heelBone.name
			
			print ("scalarNames: "+(scalarNames as string))
			print ("realFootBone: "+(realFootBone as string))
			print ("footDriverController: "+(footDriverController as string))
			print ("scalarConts: "+(scalarConts as string))
			print ("expStr: "+(expStr as string))
			
			generateExpression heelBone ".rotation.controller[3].Z_Rotation.controller" scalarNames scalarConts expStr
		)
	)
	
	print "----------------STARTING HEEL FIXUP -----------------"

		--now we need to check if there is a heel joystick and if not then create it and then create the height offset expr on the skel_root		
		heelJs = getNodeByName "HeelHeight"
		
		if heelJS == undefined do 
		(
			-- Takes the name, style (Square =1, Vertical=2, Horizontal=3), screen position and the eventual scale
			
			jsn = "HeelHeight"
			jstyle = 2
			jPos = [-0.75,0,0.1]
			scaleIt = 1
			createJoystick jsn jstyle jpos scaleit 
			
			heelJs = getNodeByName "HeelHeight"
			
			--now we need to create the expression on the SKEL_Root node 
			skelRoot = getNodeByName "SKEL_ROOT"
			
			if skelRoot != undefined do 
			(
				--first off add a new pos xyz controller
				skelRoot.pos.controller.Available.controller = Position_XYZ ()
				skelRoot.pos.controller.setName 3 "HeelHeight"
				/*
				need to pass in:
					1) name of object the expression is for
					2) controller the expression is on (as a string)
					3) name of scalars - do this as an array (of strings) so we cna loop through multiple scalars
					4) controller the scalars point to - do this as array (of strings) with an entry for each item in the scalarNames array
					5) full expression string
				*/
				
				--*** DUE TO DISCREPANCIES BETWEEN THE MALE AND FEMALE SKELETONS, WE NEED TO ADD 1 TO THE EXPRESSION FOR MALES
				headPos = in coordsys world $SKEL_Head.position[3] -- check the height of the head bone so we can check if this is male or female
				maleVal = undefined
				if headPos > 1.6 then 
				(
					maleVal = " + 1"
				)
				else
				(
					maleVal = ""
				)
				--***
				expObj = skelRoot
				expCont = ".pos.controller.HeelHeight.Z_Position.controller"
				scalarNames = #("HeelHeightY", "SkelRootZ")
				scalarConts = #(("$"+heelJs.name+".pos.controller.Zero_Pos_XYZ.controller.Y_position.controller"),("$"+expObj.name+".pos.controller.Zero_Pos_XYZ.controller.Z_Position.controller"))

				--expString = ("if ("+"\n\t"+scalarNames[1]+" + 1 > -0.99,"+"\n\t"+"("+(toeOffset as string)+" / 1) * ("+scalarNames[1]+" + 1),"+"\n\t"+"0"+"\n"+")")
				expString = (scalarNames[2]+" + (("+scalarNames[1]+")  * "+(toeOffset as string)+")"+maleVal)
				generateExpression expObj expCont scalarNames scalarConts expString --creates the main expression
				
				--now we add the skel roots x and y onto the channels
				
				for a = 1 to 2 do 
				(
					expObj = skelRoot					
					axis = undefined 
					expCont = undefined 
					scalarConts = undefined 
					scalarNames = undefined 
					if a == 1 then 
					(
						axis = "X"
						expCont = ".pos.controller.HeelHeight.X_Position.controller"
						scalarConts = #("$"+expObj.name+".pos.controller.Zero_Pos_XYZ.controller.X_position.controller")
						scalarNames = #("SkelRootX")						
					)
					else
					(
						axis = "Y"
						expCont = ".pos.controller.HeelHeight.Y_Position.controller"
						scalarConts = #("$"+expObj.name+".pos.controller.Zero_Pos_XYZ.controller.Y_position.controller")
						scalarNames = #("SkelRootY")												
					)

					expString = scalarNames[1]

					generateExpression expObj expCont scalarNames scalarConts expString --creates the main expression
				)
				
				
				setUserPropBuffer heelJS "translateTrackType=TRACK_GENERIC_CONTROL"
				
				--now we'll do some tidyup
				freeze $RECT_HeelHeight
				freeze  $TEXT_HeelHeight
			)
		)
	
)


fn buildWristDeformers side = 
(
	wristName = ("MH_"+side+"_Wrist")
	wristParent = getNodeByName ("RB_"+side+"_ForeArmRoll")
	thumbName = ("MH_"+side+"_Thumb")
	thumbParent = getNodeByName ("SKEL_"+side+"_Hand")
	HandWebbingName = ("MH_"+side+"_HandWebbing")
	HandWebbingParent = getNodeByName ("SKEL_"+side+"_Hand")
	
	--first we build the 3 sets of marker
	wristPoint = Point pos:[0,0,0]
	wristPoint.size = 0.09
	wristPoint.cross = on
	wristPoint.box = off
	wristPoint.wirecolor = [0,228,0]
	wristPoint.name = wristName
	wristPoint.parent = wristParent

	in coordsys parent wristPoint.rotation = (quat 0 -1.19209e-007 -2.62167e-007 -1)
	in coordsys parent wristPoint.position = [0.129,0,0]	
		select wristPoint 
		freezetransform()

	thumbPoint = Point pos:[0,0,0]
	thumbPoint.size = 0.09
	thumbPoint.cross = on
	thumbPoint.box = off
	thumbPoint.wirecolor = [0,228,0]
	thumbPoint.name = thumbName
	thumbPoint.parent = thumbParent

	in coordsys parent thumbPoint.rotation = (quat 1.55531e-007 0 -3.33413e-007 -1)
	in coordsys parent thumbPoint.position = [0.029,0,0]	
		select thumbPoint 
		freezetransform()
	
	--we will have to do a side test for rotation
	handWebbingPoint = Point pos:[0,0,0]
	handWebbingPoint.size = 0.09
	handWebbingPoint.cross = on
	handWebbingPoint.box = off
	handWebbingPoint.wirecolor = [0,228,0]
	handWebbingPoint.name = handWebbingName
	handWebbingPoint.parent = handWebbingParent
		
	
	
	if side == "R" then
	(
		in coordsys parent handWebbingPoint.rotation = (quat 5.70901e-007 -9.83477e-007 0.382683 -0.92388)
	)
	else
	(
		in coordsys parent handWebbingPoint.rotation = (quat -4.91738e-007 -1.07288e-006 0.382683 -0.92388)
	)
	
	in coordsys parent handWebbingPoint.position = [0.0601314,0.0114422,0.00491005]
		select handWebbingPoint 
		freezetransform()	
	
	--now we need to create the expressions.
	
	--wrist 
	scalarNames = #()
	append scalarNames (side+"Hand_RotZ")
	scalarConts = #()
	append scalarConts ("$Skel_"+side+"_Hand.rotation.controller[2].controller.Z_Rotation.controller")
	expString = "if ("+"\n"+"\t"+side+"Hand_RotZ < 0,"+"\n"+"\t"+"("+side+"Hand_RotZ * 0.025) / 1.5,"+"\n"+"\t"+"0"+"\n"+")"
	wristPoint.pos.controller.Available.controller = Position_XYZ ()
	generateExpression wristPoint ".position.controller.Position_XYZ.controller.Y_Position.controller" scalarNames scalarConts expString	
	
	--thumb
	scalarNames = #()
	append scalarNames (side+"Hand_RotZ")
	scalarConts = #()
	append scalarConts ("$Skel_"+side+"_Hand.rotation.controller[2].controller.Z_Rotation.controller")
	expString = "if ("+"\n"+"\t"+side+"Hand_RotZ < 0,"+"\n"+"\t"+"(("+side+"Hand_RotZ * 0.025) / 1.25) * -1,"+"\n"+"\t"+"0"+"\n"+")"
	thumbPoint.pos.controller.Available.controller = Position_XYZ ()
	generateExpression thumbPoint ".position.controller.Position_XYZ.controller.Y_Position.controller" scalarNames scalarConts expString		
	
	--handWebbing X Rot
	scalarNames = #()
	append scalarNames "ThumbY"
	scalarConts = #()
	append scalarConts ("$Skel_"+side+"_Finger00.rotation.controller.Zero_Euler_XYZ.controller.Y_Rotation.controller")
	expString = "if ("+"\n"+"\t"+"ThumbY > 0,"+"\n\t"+"ThumbY * -0.35,"+"\n\t"+"ThumbY * -1.2"+"\n"+")"
	handWebbingPoint.rotation.controller.Available.controller = Euler_XYZ ()
	generateExpression handWebbingPoint ".rotation.controller.Euler_XYZ.controller.X_Rotation.controller" scalarNames scalarConts expString		
	
	--handWebbing Z Rot
	scalarNames = #()
	append scalarNames "ThumbZ"
	scalarConts = #()
	append scalarConts ("$Skel_"+side+"_Finger00.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
	expString = "if ("+"\n"+"\t"+"ThumbZ > 0,"+"\n\t"+"ThumbZ * -0.33,"+"\n\t"+"ThumbZ * 0.25"+"\n"+")"
	handWebbingPoint.rotation.controller.Available.controller = Euler_XYZ ()
	generateExpression handWebbingPoint ".rotation.controller.Euler_XYZ.controller.Z_Rotation.controller" scalarNames scalarConts expString			
	
	--now need to set udp on wrist and thumb
	setUserPropBuffer wristPoint "exportTrans = true"
	setUserPropBuffer thumbPoint "exportTrans = true"
)


-- Can I use this for all twists bones? Rick, Feb 2010.
fn MultiTwist StartBone EndBone Rollname howmany xtwist ytwist ztwist=  (
	
	chainparent = startBone
	
	-- Delete old twist bones
	clearSelection()
	try (
		selectByWildcard Rollname 
		delete $
	)	
	catch()

	
	-- Get positions for new ones
	startPos = getObjPos StartBone
	endPos = getObjPos EndBone

	
	-- Find the first point along the new neck hierarchy
	twistjump = 1/(howmany +1) as float
	p1 =  (inbetweenpoint startpos endpos twistjump)

	-- Haw far is that from the start point? Each jump will be the same.
	jumpstep = p1 - startpos
	
	
	-- Fill the array of all positions
	-- Create an empty array to hold inbetween points.
	-- Add the end point to the end of the array
	PosArray =#()
	for p = 1 to howmany do (
		append PosArray (startpos + (jumpstep * p))
	)
	append PosArray endpos
	
	
	
	-- New create the bone chain for these twist bones
	for b = 1 to howmany do
	(
		bonename = Rollname as string
		if b > 1 then bonename = rollname + "_" + ((b - 1) as string)
		udpt = findBoneTag bonename -- new.
		mks = PosArray[b]
		mke = PosArray[b+1]
		
		newbone = buildNewBoneRA bonename udpt mks mke defaultbonewidth defaultfinsize rollColour chainparent 90 chainparent
		
		freezeTransform()
		
		-- Apply the twist expression
		sharedXtwist =  sharedYtwist =  sharedZtwist =0
		if xtwist !=0  then (sharedXtwist = (xtwist/(howmany+1) as float) * b)
		if ytwist !=0  then (sharedYtwist = (ytwist/(howmany+1) as float) * b)
		if ztwist !=0  then (sharedZtwist = (ztwist/(howmany+1) as float) * b)
		
		FECTwistBone (getnodebyname bonename) endbone sharedXtwist sharedYtwist sharedZtwist undefined undefined
	)
	
)






fn buildbicepCurl = 
(

-- 	-- Create an instance of the massdeform struct, one each for move and rotate
-- 	-- All values get initialised as 0
-- 	bicepMove = massDeform()
-- 	bicepRotate = massDeform()
-- 	
-- 	-- Override specific values
-- 	bicepmove.Xval = -0.005
-- 	bicepmove.Yval = 0.01
-- 	bicepmove.clampXmin =-0.05
-- 	bicepmove.clampYmax = 0.02

-- 	
-- 	-- create the left bone
	try (delete $MH_L_Bicep) catch ()
-- 	parentBone = (getnodebyname  (boneprefix +"L_UpperArm"))
-- 	driverBone = (getnodebyname (boneprefix +"L_Forearm")) 
-- 	buildMassDeformerBone "MH_L_Bicep" 0.4 0.7 0.1 0 parentBone driverBone Z bicepMove bicepRotate

-- 	-- create the right bone
	try (delete $MH_R_Bicep) catch ()
-- 	parentBone = (getnodebyname  (boneprefix +"R_UpperArm"))
-- 	driverBone = (getnodebyname (boneprefix +"R_Forearm")) 
-- 	buildMassDeformerBone "MH_R_Bicep" 0.4 0.7 0.1 0 parentBone driverBone Z bicepMove bicepRotate


	bicep = point  pos:[0,0,0]
	bicep.parent = $SKEL_R_UpperArm
	in coordsys parent bicep.rotation = (quat 3.43192e-007 0 0.0110705 -0.999939)
	in coordsys parent bicep.pos = [0.181,0.0,0.0]
	select bicep
	freezeTransform()
	bicep.name = "MH_R_Bicep"
	bicep.size = 0.1
	setUserPropBuffer bicep ("tag = BONETAG_"+bicep.name+"\r\n"+"exportScale = true")
	bicep.wirecolor = green
	bicep.scale.controller.available.controller = ScaleXYZ ()
	
	expObj = bicep
	
	scalarNames = #("ForeArmZ")
	scalarConts = #("$SKEL_R_Forearm.Rotation.controller.Zero_Euler_XYZ.Z_Rotation.controller")

	--now we need to add the scale expressions	for X	
	expCont = (".scale.controller.ScaleXYZ.X_Scale.controller")
	expString = ("1 + ("+scalarNames[1]+" * 1 )")
	generateExpression expObj expCont scalarNames scalarConts expString
	
	--now we need to add the scale expressions	for Y	
	expCont = (".scale.controller.ScaleXYZ.Y_Scale.controller")
	expString = ("1 + ("+scalarNames[1]+" * 1.1 )")
	generateExpression expObj expCont scalarNames scalarConts expString
	
	--now we need to add the scale expressions	fr Z
	expCont = (".scale.controller.ScaleXYZ.Z_Scale.controller")
	expString = ("1 + ("+scalarNames[1]+" * 0.75 )")
	generateExpression expObj expCont scalarNames scalarConts expString	

--now do the left one

	bicep = point  pos:[0,0,0]
	bicep.parent = $SKEL_L_UpperArm
	in coordsys parent bicep.rotation = (quat 0 0 0 -1)
	in coordsys parent bicep.pos = [0.180821,0.01,0.0]
	select bicep
	freezeTransform()
	bicep.name = "MH_L_Bicep"
	bicep.size = 0.1
	setUserPropBuffer bicep ("tag = BONETAG_"+bicep.name+"\r\n"+"exportScale = true")
	bicep.wirecolor = green
	bicep.scale.controller.available.controller = ScaleXYZ ()
	
	expObj = bicep
	
	scalarNames = #("ForeArmZ")
	scalarConts = #("$SKEL_L_Forearm.Rotation.controller.Zero_Euler_XYZ.Z_Rotation.controller")

	--now we need to add the scale expressions	for X	
	expCont = (".scale.controller.ScaleXYZ.X_Scale.controller")
	expString = ("1 + ("+scalarNames[1]+" * 1 )")
	generateExpression expObj expCont scalarNames scalarConts expString
	
	--now we need to add the scale expressions	for Y	
	expCont = (".scale.controller.ScaleXYZ.Y_Scale.controller")
	expString = ("1 + ("+scalarNames[1]+" * 1.1 )")
	generateExpression expObj expCont scalarNames scalarConts expString
	
	--now we need to add the scale expressions	fr Z
	expCont = (".scale.controller.ScaleXYZ.Z_Scale.controller")
	expString = ("1 + ("+scalarNames[1]+" * 0.75 )")
	generateExpression expObj expCont scalarNames scalarConts expString	
)



fn createShortsExpression targetJoint driver =
(
	select targetJoint
	freezeTransform()
	
	targetJoint.position.controller.available.controller = position_xyz()
	
		--BEGIN CONNECTING X TRANSLATION OF JOYSTICK				
		fcStr = ( "$"+targetJoint.name+".position.controller.Position_XYZ.X_Position.controller = Float_Expression() ")
				execute fcStr
		fcStr = ( "$"+targetJoint.name+".position.controller.Position_XYZ.X_Position.controller")
			newfcStr = execute fcStr
		
		--**************************************
		
		SVN = (driver.name+ "_Rot") -- Name of Scalar Variable.	
		--driver should be a var passed to the expression 
		print ("driver = " + (driver as string) )
		fjString = ("$"+driver.name+".rotation.controller.Zero_Euler_XYZ.controller.'Z Rotation'.controller" )
			fjStr = execute fjString
		
		newfcStr.AddScalarTarget SVN fjStr --add scalar pointing to the translation of the joystick object

		expr = ("max (degToRad ("+SVN+" * ("+SVN+" * -1.86)), -0.05)")

		newfcStr.SetExpression	(expr) 
			
		print ("Expression set on "+targetJoint.name)	
)

fn buildComplexCuff = 
(
	sides = #(
		"R",
		"L"
	)
		
	for side in sides do 
	(
		paren = $SKEL_R_Forearm
		hand = $SKEL_R_Hand
		
		if side != "R" do 
		(
			paren = $SKEL_L_Forearm
			hand = $SKEL_L_Hand
		)
		
		
		cuffRoot = Point pos:[0,0,0] isSelected:off box:on Size:0.05
		cuffRoot.name = (side+"_Cuff_ROOT")
		cuffRoot.centermarker = off
		cuffRoot.axistripod = off
		cuffRoot.cross = off
		cuffRoot.box = on
		cuffRoot.constantscreensize = off
		cuffRoot.drawontop = off
		
		cuffRoot.Transform = hand.transform
		in coordsys local rotate cuffRoot (angleaxis 90 [0,0,1])
		
		rollbone = getNodeByName ("RB_"+side+"_ForeArmRoll")
		
		cuffRoot.parent = rollbone
		setUserPropBuffer cuffRoot ("tag = "+cuffRoot.name+"\r\n"+"exportTrans = false"+"\r\n"+"exportRot = false"+"\r\n"+"exportScale = false"+"\r\n")
		
		cuffNode = Point pos:[0,0,0] isSelected:off box:on Size:0.1
		cuffNode.name = ("SM_"+side+"_Cuff")
		cuffNode.centermarker = off
		cuffNode.axistripod = off
		cuffNode.cross = on
		cuffNode.box = off
		cuffNode.constantscreensize = off
		cuffNode.drawontop = off
		cuffNode.Transform = cuffRoot.transform
		
		cuffNode.parent = cuffRoot
		setUserPropBuffer cuffRoot ("tag = "+cuffNode.name+"\r\n"+"exportTrans = true"+"\r\n"+"exportRot = false"+"\r\n"+"exportScale = false"+"\r\n")
		
		cuffTilter = Point pos:[0,0,0] isSelected:off box:on Size:0.1
		cuffTilter.name = ("SM_"+side+"_Cuff_Tilter")
		cuffTilter.centermarker = off
		cuffTilter.axistripod = off
		cuffTilter.cross = on
		cuffTilter.box = on
		cuffTilter.constantscreensize = off
		cuffTilter.drawontop = off
		cuffTilter.Transform = cuffRoot.transform
		
		cuffTilter.parent = cuffNode
		setUserPropBuffer cuffRoot ("tag = "+cuffTilter.name+"\r\n"+"exportTrans = true"+"\r\n"+"exportRot = true"+"\r\n"+"exportScale = false"+"\r\n")
		
		--ok now the nodes are made we can freeze them and then build the expression
		clearSelection()
		select cuffRoot
		selectMOre cuffNode
		selectMore cuffTilter
		
		freezeTransform()
	
		cuffNode.position.controller.available.controller = Position_XYZ()
			/*
		need to pass in:
		1) name of object the expression is for
		2) controller the expression is on (as a string)
		3) name of scalars - do this as an array (of strings) so we cna loop through multiple scalars
		4) controller the scalars point to - do this as array (of strings) with an entry for each item in the scalarNames array
		5) full expression string
		*/
	
		--build the position expression on the cuffNode
		
		expObj = cuffNode
		expCont = (".position.controller[3].Y_Position.controller")
		scalarNames = #(side+"_ForeArmZ")
		scalarConts = #("$SKEL_"+side+"_Forearm.rotation.controller.Zero_Euler_XYZ.controller.'Z Rotation'.controller")
		expString = ("min( 0.035,(	(if ("+"\r\n\t\t"+scalarNames[1]+" > 0,"+"\r\n\t\t\t"+scalarNames[1]+" * 0.0175,"+"\r\n\t\t\t"+"0"+"\r\n\t\t"+")"+"\r\n\t"+")"+"\r\n"+")"+")")

		generateExpression expObj expCont scalarNames scalarConts expString

		cuffTilter.rotation.controller.available.controller = Euler_XYZ()
		--now build the X rotations for the  tilter
		
		expObj = cuffTilter
		expCont = (".rotation.controller[3].X_Rotation.controller")
		scalarNames = #((side+"_ForeArmZ"),(side+"_Hand_Y"))
		scalarConts = #(("$SKEL_"+side+"_Forearm.rotation.controller.Zero_Euler_XYZ.controller.'Z Rotation'.controller"),
				("$SKEL_"+side+"_Hand.rotation.controller.Zero_Euler_XYZ.controller.'Y Rotation'.controller")
				)
		expString = ("("+scalarNames[2]+") - ((0) - ((	min( 0.035,(	(if ("+scalarNames[1]+" >0,	"+scalarNames[1]+" * 0.0175,0))	))) * ((1 / 0.035) + 1) * -1) * ("+scalarNames[2]+") )")

		generateExpression expObj expCont scalarNames scalarConts expString
				
		--now build the X rotations for the  tilter
		
		expObj = cuffTilter
		expCont = (".rotation.controller[3].Z_Rotation.controller")
		scalarNames = #((side+"_ForeArmZ"),(side+"_Hand_Z"))
		scalarConts = #(("$SKEL_"+side+"_Forearm.rotation.controller.Zero_Euler_XYZ.controller.'Z Rotation'.controller"),
				("$SKEL_"+side+"_Hand.rotation.controller.Zero_Euler_XYZ.controller.'Z Rotation'.controller")
				)
			
		expString = ("("+scalarNames[2]+" * 1) - ((0) - ((	min( 0.035,(	(if ("+scalarNames[1]+" >0,	"+scalarNames[1]+" * 0.0175,0))	))) * ((1 / 0.045) + 1) * -1) * ("+scalarNames[2]+" * 1) )")
		if side == "L" do 
		(
			expString = ("("+scalarNames[2]+" ) - ((0) - ((	min( 0.035,(	(if ("+scalarNames[1]+" >0,	"+scalarNames[1]+" * 0.0175,0))	))) * ((1 / 0.035) + 1) * -1) * ("+scalarNames[2]+") )")
		)
				
		generateExpression expObj expCont scalarNames scalarConts expString				
	)
)

fn buildSimpleCuff = 
(
	sides = #(
		"R",
		"L"
	)
		
	for side in sides do 
	(
		paren = $SKEL_R_Forearm
		hand = $SKEL_R_Hand
		
		if side != "R" do 
		(
			paren = $SKEL_L_Forearm
			hand = $SKEL_L_Hand
		)
		
		
		cuffRoot = Point pos:[0,0,0] isSelected:off box:on Size:0.075
		cuffRoot.name = (side+"_Cuff_ROOT")
		cuffRoot.centermarker = off
		cuffRoot.axistripod = off
		cuffRoot.cross = off
		cuffRoot.box = on
		cuffRoot.constantscreensize = off
		cuffRoot.drawontop = off
		cuffRoot.Transform = hand.transform
		
		cuffRoot.parent = paren
		setUserPropBuffer cuffRoot ("tag = "+cuffRoot.name+"\r\n"+"exportTrans = false"+"\r\n"+"exportRot = false"+"\r\n"+"exportScale = false"+"\r\n")
		
		cuffNode = Point pos:[0,0,0] isSelected:off box:on Size:0.1
		cuffNode.name = ("SM_"+side+"_Cuff")
		cuffNode.centermarker = off
		cuffNode.axistripod = off
		cuffNode.cross = on
		cuffNode.box = off
		cuffNode.constantscreensize = off
		cuffNode.drawontop = off
		cuffNode.Transform = hand.transform
		
		cuffNode.parent = cuffRoot
		setUserPropBuffer cuffRoot ("tag = "+cuffNode.name+"\r\n"+"exportTrans = true"+"\r\n"+"exportRot = false"+"\r\n"+"exportScale = false"+"\r\n")
		
		--ok now the nodes are made we can freeze them and then build the expression
		clearSelection()
		select cuffRoot
		selectMOre cuffNode
		
		freezeTransform()
	
		cuffNode.position.controller.available.controller = Position_XYZ()
			/*
		need to pass in:
		1) name of object the expression is for
		2) controller the expression is on (as a string)
		3) name of scalars - do this as an array (of strings) so we cna loop through multiple scalars
		4) controller the scalars point to - do this as array (of strings) with an entry for each item in the scalarNames array
		5) full expression string
		*/
	
		expObj = cuffNode
		expCont = (".position.controller[3].X_Position.controller")
		scalarNames = #(side+"_ForeArmZ")
		scalarConts = #("$SKEL_"+side+"_Forearm.rotation.controller.Zero_Euler_XYZ.controller.'Z Rotation'.controller")
		expString = ("if"+"\r\n"+"("+"\r\n"+"\t"+scalarNames[1]+" > 0,"+"\r\n\t"+scalarNames[1]+" * -0.04,"+"\r\n\t"+"0"+"\r\n"+")")

		generateExpression expObj expCont scalarNames scalarConts expString
	)
)

fn createKneeExpression currentKneeBone LegBone =
(
	select currentKneeBone
	freezeTransform()
	
	currentKneeBone.position.controller.available.controller = position_xyz()
	
		--BEGIN CONNECTING X TRANSLATION OF JOYSTICK				
		fcStr = ( "$"+currentKneeBone.name+".position.controller.Position_XYZ.Y_Position.controller = Float_Expression() ")
				execute fcStr
		fcStr = ( "$"+currentKneeBone.name+".position.controller.Position_XYZ.Y_Position.controller")
			newfcStr = execute fcStr
		
		--**************************************
		
		SVN = (LegBone.name+ "_Rot") -- Name of Scalar Variable.	
		--legBone should be a var passed to the expression 
		print ("LEGBONE = " + (LegBone as string) )
		fjString = ("$"+LegBone.name+".rotation.controller.Zero_Euler_XYZ.controller.'Z Rotation'.controller" )
			fjStr = execute fjString
		
		newfcStr.AddScalarTarget SVN fjStr --add scalar pointing to the translation of the joystick object
		
		expCond = "if ("+SVN +" <= -0.75," --Conditional for expression
-- 		expTrue = "(("+ SVN +" / 20 ) * (" +SVN+"/3) + (-0.099))," --True condition for expression
		if (currentKneeBone.name == "ML_L_ThighBack") or (currentKneeBone.name == "ML_R_ThighBack" ) then
		(
			expTrue = "(degToRad ("+ SVN +") * 0.02)," --True condition for expression
		)
		else
		(
			expTrue = "(degToRad ("+ SVN +") * -1.86)," --True condition for expression
		)
		expFalse = "0.0)" --False condition for expression
		
		newfcStr.SetExpression	(expCond+"\r\n" +expTrue+"\r\n"+expFalse +"\r\n" ) --set the expression here (NEED TO CHANGE THIS TO USE A STRUCT PROBABLY SO DIFFERING EXPRESSIONS CAN BE ADDED ALTHOUGH MAY BE ABLE TO GET AWAY BY JUST BEING CLEVER WITH THE MULTIPLIERS)		
			
		print ("Expression set on "+currentKneeBone.name)
)

fn buildShorts = (
	if $MH_L_ShortsBack == undefined do (
		Point pos:[0,0,0] name:"MH_L_ShortsBack" size:0.1
	)
	if $MH_R_ShortsBack == undefined do	(
		Point pos:[0,0,0] name:"MH_R_ShortsBack" size:0.1
	)

		
		$MH_L_ShortsBack.parent = $SKEL_L_Thigh
		$MH_L_ShortsBack.wirecolor = green
		
		$MH_L_ShortsBack.transform = $SKEL_L_Thigh.transform
		
-- 			print ("L ShortsBack prepos = "+(in coordsys parent $MH_L_ShortsBack.pos as string))
		in coordsys parent $MH_L_ShortsBack.position = [0.345,-0.099,0] 
-- 			print ("L ShortsBack postpos = "+(in coordsys parent $MH_L_ShortsBack.pos as string))	
		in coordsys parent $MH_L_ShortsBack.rotation = (quat 0 0 0 -1)
			createShortsExpression $MH_L_ShortsBack $SKEL_L_Calf
			setUserPropBuffer $MH_L_ShortsBack ("tag = L_ShortsBack \r\n"+" exportTrans = true")
		
		$MH_R_ShortsBack.parent = $SKEL_R_Thigh
		$MH_R_ShortsBack.wirecolor = green
				
		$MH_R_ShortsBack.transform = $SKEL_R_Thigh.transform
				
		in coordsys parent $MH_R_ShortsBack.pos = [0,0,0] 
		in coordsys parent $MH_R_ShortsBack.pos = [0.345,-0.099,0] 
		in coordsys parent $MH_R_ShortsBack.rotation = (quat 0 0 0 -1)
			createShortsExpression $MH_R_ShortsBack $SKEL_R_Calf
			setUserPropBuffer $MH_R_ShortsBack ("tag = R_ShortsBack \r\n"+"exportTrans = true")
)


fn buildComplexKneeDeformers = ( --this builds the nodes on the backs of the calves and thighs to allow anti clipping of knees thru tops of thighs when crouching etc

	if $MH_L_CalfBack == undefined do (
		Point pos:[0,0,0] name:"MH_L_CalfBack" size:0.1 
	)
	if $MH_R_CalfBack == undefined do (
		Point pos:[0,0,0] name:"MH_R_CalfBack" size:0.1
	)
	if $MH_L_ThighBack == undefined do (
		Point pos:[0,0,0] name:"MH_L_ThighBack" size:0.1
	)
	if $MH_R_ThighBack == undefined do	(
		Point pos:[0,0,0] name:"MH_R_ThighBack" size:0.1
	)

		$MH_L_CalfBack.parent = $SKEL_L_Calf
		$MH_L_CalfBack.wirecolor = green
	
		$MH_L_CalfBack.transform = $SKEL_L_Calf.transform --this is a hack to get the alignment below to work correctly
	
		in coordsys parent $MH_L_CalfBack.pos = [0.064,-0.099,0]
		in coordsys parent $MH_L_CalfBack.rotation = (quat -3.12924e-007 -1.78814e-007 -0.0209612 -0.99978)
-- 			createRegKneeExpression $MH_L_CalfBack $MH_L_CalfBack.parent
		createKneeExpression $MH_L_CalfBack $SKEL_L_Calf
		setUserPropBuffer $MH_L_CalfBack ("tag = L_CalfBack \r\n"+"exportTrans = true")
		
		$MH_R_CalfBack.parent = $SKEL_R_Calf
		$MH_R_CalfBack.wirecolor = green
		
		$MH_R_CalfBack.transform = $SKEL_R_Calf.transform
		
		in coordsys parent $MH_R_CalfBack.pos = [0.064,-0.099,0] 	
		in coordsys parent $MH_R_CalfBack.rotation = (quat 0 0 0 -1)
			createKneeExpression $MH_R_CalfBack $SKEL_R_Calf
			setUserPropBuffer $MH_R_CalfBack ("tag = R_CalfBack \r\n"+"exportTrans = true")
		
		$MH_L_ThighBack.parent = $SKEL_L_Thigh
		$MH_L_ThighBack.wirecolor = green
		
		$MH_L_ThighBack.transform = $SKEL_L_Thigh.transform
		
-- 			print ("L Thighback prepos = "+(in coordsys parent $MH_L_ThighBack.pos as string))
		in coordsys parent $MH_L_ThighBack.position = [0.345,-0.099,0] 
-- 			print ("L Thighback postpos = "+(in coordsys parent $MH_L_ThighBack.pos as string))	
		in coordsys parent $MH_L_ThighBack.rotation = (quat -5.32716e-007 -1.78814e-007 0 -1)
			createKneeExpression $MH_L_ThighBack $SKEL_L_Calf
			setUserPropBuffer $MH_L_ThighBack ("tag = L_ThighBack \r\n"+" exportTrans = true")
		
		$MH_R_ThighBack.parent = $SKEL_R_Thigh
		$MH_R_ThighBack.wirecolor = green
				
		$MH_R_ThighBack.transform = $SKEL_R_Thigh.transform
				
		in coordsys parent $MH_R_ThighBack.pos = [0,0,0] 
		in coordsys parent $MH_R_ThighBack.pos = [0.345,-0.099,0] 
		in coordsys parent $MH_R_ThighBack.rotation = (quat 0 0 0 -1)
			createKneeExpression $MH_R_ThighBack $SKEL_R_Calf
			setUserPropBuffer $MH_R_ThighBack ("tag = R_ThighBack \r\n"+"exportTrans = true")
		
)

fn buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString = --this will build simple 1 bone setup that pushes out from the bend 
(
	--nodeName = name of the kneebone as a string
	--nodeParent = parent object
	--nodePos = point 3 of parent transform of nodeName object
	--expCont = string of the driving node i.e ".pos.controller.Position_XYZ.controller.X_Position.controller"
	--scalarNames = name of scalars - do this as an array (of strings) so we cna loop through multiple scalars
	--scalarConts = controller the scalars point to - do this as array (of strings) with an entry for each item in the scalarNames array
	--expString = full expression string

	thisNode = undefined
	thisNode = getNodeByName nodeName	
	if thisNode == undefined do 
	(
		thisNode = Point pos:[0,0,0] name:nodeName size:0.1 
			
		thisNode.parent = nodeParent
		thisNode.wireColor = green
		
		thisNode.transform = nodeChild.transform
-- 		in coordsys parent thisNode.position = nodePos
			currSel = selection as array
			select thisNode
		freezeTransform()
			clearselection()
			for i = 1 to currSel.count do
			(
				selectMore currSel[i]
			)
			
		thisNode.pos.controller.Available.controller = Position_XYZ ()		
	)
	


		generateExpression thisNode expCont scalarNames scalarConts expString
		setUserPropBuffer thisNode ("tag = "+nodeName+"\r\n"+"exportTrans = true")
)



fn buildElbowDeformers = 
(
		
		--do up and down
		nodeName = "MH_L_Elbow"
		nodeParent = $SKEL_L_UpperArm
		nodeChild = $SKEL_L_ForeArm
		expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
		scalarNames = #("LForeArmZ")
		scalarConts = #()
		expString = ( "(degToRad ("+scalarNames[1]+")) * 1.45")
		
		append scalarConts ("$SKEL_L_ForeArm.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
		
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 

		--now do forwards

		expCont = ".pos.controller.Position_XYZ.controller.Y_Position.controller"

		expString = ( "(degToRad ("+scalarNames[1]+")) * -0.9")
			
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 		
		
		
		----------------------------------------------------------------------------
		
		--do up and down
		
		nodeName = "MH_R_Elbow"
		nodeParent = $SKEL_R_UpperArm
		nodeChild = $SKEL_R_ForeArm
		expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
		scalarNames = #("RForeArmZ")
		scalarConts = #()
		expString = ( "(degToRad ("+scalarNames[1]+")) * 1.45")
		
		append scalarConts ("$SKEL_R_ForeArm.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
		
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 
		
		--now do forwards
		
		expCont = ".pos.controller.Position_XYZ.controller.Y_Position.controller"
		expString = ( "(degToRad ("+scalarNames[1]+")) * -0.9")
		
		
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 		
			
)

fn AddHandDeformers =
(
	-- Finds necessary nodes in the skeleton
	R_Hand_00 = (getnodebyname ("SKEL_R_Hand"))
	R_Finger_00 = (getnodebyname ("SKEL_R_Finger00"))
	R_Finger_01 = (getnodebyname ("SKEL_R_Finger01"))
	R_Finger_10 = (getnodebyname ("SKEL_R_Finger10"))
	R_Finger_40 = (getnodebyname ("SKEL_R_Finger40"))

	L_Hand_00 = (getnodebyname ("SKEL_L_Hand"))
	L_Finger_00 = (getnodebyname ("SKEL_L_Finger00"))
	L_Finger_01 = (getnodebyname ("SKEL_L_Finger01"))
	L_Finger_10 = (getnodebyname ("SKEL_L_Finger10"))		
	L_Finger_40 = (getnodebyname ("SKEL_L_Finger40"))

	R_BulgePos = R_Finger_00.position + [0.0019654,-0.00218768,-0.0510639]
	R_FingerPos = R_Finger_01.position + [-0.00388491,-0.00407131,-0.0139045]
	R_Finger1Pos = R_Finger_10.position + [-0.00929552,-0.00175131,-0.0196331]
	R_TopPos = R_Hand_00.position + [-0.049878,-0.0464258,-0.0598941]
	R_SidePos = R_Hand_00.position +  [-0.0187671,0.0307125,-0.0507864]

	L_BulgePos = L_Finger_00.position + [-0.00196618,-0.00218791,-0.0510652]
	L_FingerPos = L_Finger_01.position + [0.00388414,-0.0040715,-0.013906]
	L_Finger1Pos = L_Finger_10.position + [0.00929552,-0.00175131,-0.0196331]	
	L_TopPos = L_Hand_00.position + [0.0498775,-0.0464261,-0.0598944]
	L_SidePos = L_Hand_00.position +  [0.0187666,0.0307121,-0.0507867]

	-- Taking care of tags
	
	--Creates helpers
	MH_R_Bulge = buildPointHelper "MH_R_FingerBulge00" R_BulgePos 0.01  helpercolour
	MH_R_Bulge.parent=R_Finger_00
	MH_R_Bulge.transform = R_Finger_00.transform
	MH_R_Bulge.position = R_Finger_00.position + [0.0019654,-0.00218768,-0.0510639]
		
	MH_R_Finger_00 = buildPointHelper "MH_R_Finger00" R_FingerPos 0.01  helpercolour
	MH_R_Finger_00.parent=R_Finger_01
	MH_R_Finger_00.transform = R_Finger_01.transform
	MH_R_Finger_00.position = R_Finger_01.position + [-0.00388491,-0.00407131,-0.0139045]

	MH_R_Finger_10 = buildPointHelper "MH_R_Finger10" R_Finger1Pos 0.01  helpercolour
	MH_R_Finger_10.parent=R_Finger_10
	MH_R_Finger_10.transform = R_Finger_10.transform
	MH_R_Finger_10.position = R_Finger_10.position + [-0.00929552,-0.00175131,-0.0196331]

	MH_R_Top = buildPointHelper "MH_R_FingerTop00" R_TopPos 0.01  helpercolour
	MH_R_Top.parent=R_Hand_00
	MH_R_Top.transform = (matrix3 [-0.289921,-0.337481,-0.895575] [-0.378182,-0.81921,0.43113] [-0.87916,0.463686,0.109876] [-0.539525,-0.00465246,0.951853])
	
	MH_R_Side = buildPointHelper "MH_R_HandSide" R_SidePos 0.01  helpercolour
	MH_R_Side.parent=R_Hand_00
	MH_R_Side.transform = R_Finger_40.transform
	MH_R_Side.position = R_Hand_00.position +  [-0.0187671,0.0307125,-0.0507864]

	-- Left Hand
	MH_L_Bulge = buildPointHelper "MH_L_FingerBulge00" L_BulgePos 0.01  helpercolour
	MH_L_Bulge.parent=L_Finger_00
	MH_L_Bulge.transform = L_Finger_00.transform
	MH_L_Bulge.position = L_Finger_00.position + [-0.00196618,-0.00218791,-0.0510652]
	
	MH_L_Finger_00 = buildPointHelper "MH_L_Finger00" L_FingerPos 0.01  helpercolour
	MH_L_Finger_00.parent=L_Finger_01
	MH_L_Finger_00.transform= L_Finger_01.transform
	MH_L_Finger_00.position = L_Finger_01.position + [0.00388414,-0.0040715,-0.013906]

	MH_L_Finger_10 = buildPointHelper "MH_L_Finger10" L_Finger1Pos 0.01  helpercolour
	MH_L_Finger_10.parent=L_Finger_10
	MH_L_Finger_10.transform = L_Finger_10.transform
	MH_L_Finger_10.position = L_Finger_10.position + [0.00929552,-0.00175131,-0.0196331]

	MH_L_Top = buildPointHelper "MH_L_FingerTop00" L_TopPos 0.01  helpercolour
	MH_L_Top.parent=L_Hand_00
	MH_L_Top.transform = (matrix3 [0.28992,-0.33748,-0.895574] [0.378182,-0.819212,0.431129] [-0.879159,-0.463686,-0.109875] [0.539525,-0.00465243,0.951856])
	
	MH_L_Side = buildPointHelper "MH_L_HandSide" L_SidePos 0.01  helpercolour
	MH_L_Side.parent=L_Hand_00
	MH_L_Side.transform = L_Finger_40.transform	
	MH_L_Side.position = L_Hand_00.position +  [0.0187666,0.0307121,-0.0507867]
	
	HandHelpersArray = #(MH_R_Bulge, MH_L_Bulge, MH_R_Finger_00, MH_L_Finger_00, MH_R_Finger_10, MH_L_Finger_10, MH_R_Top, MH_L_Top, MH_R_Side, MH_L_Side)
	select HandHelpersArray
	FreezeTransform()

	movementTags = " \n\n exportScale = true \n\n exportTrans = true"
	
	for o in HandHelpersArray do (
		entiretag = "tag =" + o.name + movementTags
		setUserPropBuffer o entiretag
	)
	
	-- Merging the sliders
	mergemaxfile "X:\\gta5\\art\\peds\\Ped_Parts\\Sliders\\Hand_Wrinkle_Sliders.max" #deleteOldDups
)



-- ************************************************************************************************************************
-- Physics deformer section
-- Needs code support
-- ************************************************************************************************************************


fn buildPDbelly =
(
	
	try (delete $'PD_Belly') catch()	
	
	-- Add an extra bone between the wrist and 4th finger
	-- do some reparenting
	bstartpoint = getObjPos (getnodebyname (boneprefix +"Spine0"))
	bendpoint = bstartpoint - [0.2,0,0]
		
	PD_Belly = buildNewBoneRA ("PD_Belly") (findBoneTag "PD_Belly") bstartpoint bendpoint defaultbonewidth defaultfinsize physicsColour  (getnodebyname (boneprefix +"Spine0"))  0 -1
	rotate $ (angleaxis 90 [0,0,1])
	FreezeTransform()		
		
)



fn buildPDbreasts =
(
	--first off we'll deleet any pre-existing breast bones
	lb = getNodeByName "SPR_L_Breast"
	if lb != undefined do (delete lb)
	rb = getNodeByName "SPR_R_Breast"
	if rb != undefined do (delete rb)	
	
	leftBoob = Point pos:[0,0,0] isSelected:off box:on Size:0.16
		leftBoob.parent = $SKEL_Spine3
		leftBoob.position = [0.0945025,-0.154763,1.28056]
		leftBoob.name = "SPR_L_Breast"
		select leftBoob
		FreezeTransform()

		leftBoob.pos.controller.Available.controller = RsSpring ()
		leftBoob.pos.controller.RsSpring.controller.preserveXFormsOnFreeze = on
		leftBoob.pos.controller.RsSpring.controller.strengthX = 50
		leftBoob.pos.controller.RsSpring.controller.DampenX = 3.8
		leftBoob.pos.controller.RsSpring.controller.strengthY = 50
		leftBoob.pos.controller.RsSpring.controller.DampenY = 3.8
		leftBoob.pos.controller.RsSpring.controller.strengthZ = 50
		leftBoob.pos.controller.RsSpring.controller.DampenZ = 3.8		
		leftBoob.pos.controller.RsSpring.controller.linkParams = off
		leftBoob.pos.controller.RsSpring.controller.xLimitMin = (-0.1)
		leftBoob.pos.controller.RsSpring.controller.yLimitMin = (-0.025)
		leftBoob.pos.controller.RsSpring.controller.zLimitMin = (-0.25)
		leftBoob.pos.controller.RsSpring.controller.xLimitMax = (.1)
		leftBoob.pos.controller.RsSpring.controller.yLimitMax = (.025)
		leftBoob.pos.controller.RsSpring.controller.zLimitMax = (.1)
		setUserPropbuffer leftBoob ("tag = SPR_L_Boob"+"\r\n"+"exportTrans = true")
		
	rightBoob = Point pos:[0,0,0] isSelected:off box:on Size:0.16
		rightBoob.parent = $SKEL_Spine3
		rightBoob.position = [-0.0945025,-0.154763,1.28056]
		rightBoob.name = "SPR_R_Breast"
		select rightBoob
		FreezeTransform()

		rightBoob.pos.controller.Available.controller =  RsSpring ()
		rightBoob.pos.controller.RsSpring.controller.preserveXFormsOnFreeze = on
		rightBoob.pos.controller.RsSpring.controller.strengthX = 50
		rightBoob.pos.controller.RsSpring.controller.DampenX = 3.8
		rightBoob.pos.controller.RsSpring.controller.strengthX = 50
		rightBoob.pos.controller.RsSpring.controller.DampenX = 3.8
		rightBoob.pos.controller.RsSpring.controller.strengthX = 50
		rightBoob.pos.controller.RsSpring.controller.DampenX = 3.8		
		rightBoob.pos.controller.RsSpring.controller.linkParams = off
		rightBoob.pos.controller.RsSpring.controller.xLimitMin = -0.1
		rightBoob.pos.controller.RsSpring.controller.yLimitMin = -0.025
		rightBoob.pos.controller.RsSpring.controller.zLimitMin = -0.25
		rightBoob.pos.controller.RsSpring.controller.xLimitMax = 0.1
		rightBoob.pos.controller.RsSpring.controller.yLimitMax = 0.025
		rightBoob.pos.controller.RsSpring.controller.zLimitMax = 0.1
		setUserPropbuffer rightBoob ("tag = SPR_R_Boob"+"\r\n"+"exportTrans = true")
		
		--now we'll add the expression objects into an expression set
		
		filein (theWildWest + "/script/3dsMax/Characters/Rigging/findExpressionObjects.ms")

)







fn setSkinPose = 
(
	thepath = maxfilepath as string
	modelname= getFilenameFile maxfilename
	xafn = thepath +"\\" + modelname + "_BASEPOSE.xaf"
	
	-- this is a bugfix from a forum
	attArray = #()
	usrArray = #()
			
	-- save out the animation, 1 frame only.
	currentanimrange = animationrange
	animationRange = interval 0f 1f
	
	select $*
	
	try
	(	
		$IK_LeftLeg.transform.controller.swivelAngle = 0
		$IK_RightLeg.transform.controller.swivelAngle = 0
		$IK_LeftArm.transform.controller.swivelAngle = 0
		$IK_RightArm.transform.controller.swivelAngle = 0
	) catch ()		
		
	LoadSaveAnimation.saveanimation xafn $ attArray usrArray segInterval: (interval 0f 1f)
	-- reset the animation range
	animationRange = currentanimrange

	selectByWildcard boneprefix
	allBones = selection As Array
	for obj in allBones do
	(
		obj.setSkinPose()
	)
	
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

fn prepRegKnees = 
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
	
	----------------------------------------------------------------------------
	
	--do up and down
	
	nodeName = "MH_R_Knee"
	nodeParent = $SKEL_R_Thigh
	nodeChild = $SKEL_R_Calf
-- 		nodePos = [0.4,0,0]
	expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
	scalarNames = #("RCalfZ")
	scalarConts = #()
	expString = ( scalarNames[1]+" * -0.035")
	
	append scalarConts ("$SKEL_R_Calf.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
	
	buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 
	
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
	
	--button btnBuildShoulderRig "Build Shoulder Rig" pos:[10,175] width:190 height:24
	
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
		RSTA_populatePedBoneTagMappingArrays()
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
-- 				-- Do markers exists in the scene?
-- 		
-- 		try (
-- 			select $Marker_Root
-- 			loadMarkerArrays()
-- 			print rootmarkers 
-- 			
-- 						--populate the finger offset spinners
-- 			spnFinger1.value = DEFAULTfingertwists[1]
-- 			spnFinger2.value = DEFAULTfingertwists[2]
-- 			spnFinger3.value = DEFAULTfingertwists[3]
-- 			spnFinger4.value = DEFAULTfingertwists[4]
-- 			spnFinger5.value = DEFAULTfingertwists[5]
-- 			
-- 			-- Read in the bone tag mapping.
-- 			-- This makes it easier to add metadata to bones
-- 			RSTA_populatePedBoneTagMappingArrays()
-- 			
-- 			buildRigFM()
-- 		)
-- 		catch (messagebox "Could not find markers in the scene. Load a marker file and then rerun this tool")
		
		buildRigFM()
		
		--now we need to add the knee and elbow deformers
		nodeName = "MH_L_Knee"
		nodeParent = $SKEL_L_Thigh
		nodeChild = $SKEL_L_Calf
-- 		nodePos = [0.4,0,0]
		expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
		scalarNames = #("LCalfZ")
		scalarConts = #()
-- 		expString = ( scalarNames[1]+" * -0.035")
		expString = ( "(degToRad ("+scalarNames[1]+") * -2)")
		
		append scalarConts ("$SKEL_L_Calf.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
		
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 
		
		nodeName = "MH_R_Knee"
		nodeParent = $SKEL_R_Thigh
		nodeChild = $SKEL_R_Calf
-- 		nodePos = [0.4,0,0]
		expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
		scalarNames = #("RCalfZ")
		scalarConts = #()
-- 		expString = ( scalarNames[1]+" * -0.035")
		expString = ( "(degToRad ("+scalarNames[1]+") * -2)")
		
		append scalarConts ("$SKEL_R_Calf.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
		
		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 
		
		--elbows now
		buildElbowDeformers()
				--do up and down
-- 		nodeName = "MH_L_Elbow"
-- 		nodeParent = $SKEL_L_UpperArm
-- 		nodeChild = $SKEL_L_ForeArm
-- 		expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
-- 		scalarNames = #("LForeArmZ")
-- 		scalarConts = #()
-- 		expString = ( scalarNames[1]+" * 0.025")
-- 		
-- 		append scalarConts ("$SKEL_L_ForeArm.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
-- 		
-- 		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 

-- 		--now do forwards

-- 		expCont = ".pos.controller.Position_XYZ.controller.Y_Position.controller"

-- 		expString = ( scalarNames[1]+" * -0.015")
-- 			
-- 		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 		
-- 		
-- 		
-- 		----------------------------------------------------------------------------
-- 		
-- 		--do up and down
-- 		
-- 		nodeName = "MH_R_Elbow"
-- 		nodeParent = $SKEL_R_UpperArm
-- 		nodeChild = $SKEL_R_ForeArm
-- 		expCont = ".pos.controller.Position_XYZ.controller.X_Position.controller"
-- 		scalarNames = #("RForeArmZ")
-- 		scalarConts = #()
-- 		expString = ( scalarNames[1]+" * 0.025")
-- 		
-- 		append scalarConts ("$SKEL_R_ForeArm.rotation.controller.Zero_Euler_XYZ.controller.Z_Rotation.controller")
-- 		
-- 		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 
-- 		
-- 		--now do forwards
-- 		
-- 		expCont = ".pos.controller.Position_XYZ.controller.Y_Position.controller"
-- 		expString = ( scalarNames[1]+" * -0.015")
-- 		
-- 		
-- 		buildRegKneeDeformers nodeName nodeParent nodeChild expCont scalarNames scalarConts expString 	

	)
	on btnIKfix pressed do fixIKmarkers()
	on btnbuildIK pressed do buildIKsystem()
	on btnbuildSecondary pressed do buildSecondarySystem()
	
	--on btnBuildShoulderRig pressed do buildShoulderRig()
	
	on btnBsetSkinPose pressed do setSkinPose ()
	on btnBloadSkinPose pressed do LoadSkinPose ()
	
	on btnBuildNubs pressed do BuildNubs()
	
)


rollout optionalbones  "Mass Helper Bones"
(
	
	button btnBuildbum "Build Bum" pos:[10,10] width:90 height:24
	button btnBuildcalves "Build Calves" pos:[110,10] width:90 height:24
	
	
-- 	button btnBuildhandcurl "Build Hand Curl" pos:[110,45] width:90 height:24
	
-- 	button btnClavicleRolls "Build Clav Rolls" pos:[10,80] width:90 height:24
-- 	button btnTwoForeTwist "2 Foretwist" pos:[110,80] width:90 height:24
	
	button  btnBuildBicepCurl "Build Bicep Bulge" pos:[10,45] width:90 height:24
	button  btnBuildElbows "Build Elbows" pos:[110,45] width:90 height:24
	
	button  btnBuildComplexKnees "Complex Knees" pos:[10,80] width:90 height:24
	button  btnBuildRegKnees "Regular Knees" pos:[110,80] width:90 height:24
	button btnComplexHands "Complex Wrists" pos:[10,115] width:90 height:24
	button btnBuildShoudlerRig "Complex Shoulder " pos:[110,115] width:90 height:24
	-- Button for the Neck/ shoulders setup.
	button btnBuildNeckShoulders "Neck/ Traps" pos:[10,150] width:90 height:24
	button btnBuildCollar "Complex Collar" pos:[110,150] width:90 height:24
	
	button btnBuildHairScale "Hair Scale" pos:[10,185] width:90 height:24
	button btnBuildHandDeformers "Hand Deformers" pos:[110,185] width:90 height:24

	on btnBuildbum pressed do buildBumRolls()
	
	on btnBuildcalves pressed do buildCalfRolls()
	on btnBuildhandcurl pressed do buildHandCurling()
	on btnClavicleRolls pressed do buildClavicleRolls()
	on btnBuildComplexKnees pressed do 
	(
		prepRegKnees()
		buildComplexKneeDeformers()
	)
	on btnBuildRegKnees pressed do 
	(
		prepRegKnees()
	)

	on btnBuildElbows pressed do 
	(
		buildElbowDeformers()
	)	
	
	on btnTwoForeTwist pressed do (
		MultiTwist (getnodebyname (boneprefix +"L_Forearm")) (getnodebyname (boneprefix +"L_Hand")) "RB_L_ForeArmRoll" 2 1 0 0 
		MultiTwist (getnodebyname (boneprefix +"R_Forearm")) (getnodebyname (boneprefix +"R_Hand")) "RB_R_ForeArmRoll" 2 1 0 0 
	)	
-- 	on btnbuildElbows pressed do buildElbows()
	
	on btnBuildBicepCurl pressed do BuildBicepCurl()
	
	on btnComplexHands pressed do 
	(
		buildWristDeformers "R"
		
		buildWristDeformers "L"
	)
	
	on btnBuildShoudlerRig pressed do 
	(
		buildShoulderRig "R"
		buildShoulderRig "L"
	)		
	on btnBuildNeckShoulders pressed do 
	(
		buildNeckShoulders ()
		
		TrapsRollout = rolloutCreator "TrapsRollout" "Adjust Trap_L/R_Rot_Fix positions"
		TrapsRollout.begin()
		TrapsRollout.addControl #button #MirrorRtoL "Mirror helper position R->L"
		TrapsRollout.addControl #button #MirrorLtoR "Mirror helper position L->R"
		TrapsRollout.addControl #button #ExpressionsSetup "Apply Expressions"		
		TrapsRollout.addHandler #MirrorRtoL #pressed filter:on codeStr:"MirrorTrapFixBoneRtoL()"
		TrapsRollout.addHandler #MirrorLtoR #pressed filter:on codeStr:"MirrorTrapFixBoneLtoR()"
		TrapsRollout.addHandler #ExpressionsSetup #pressed filter:on codeStr:"ExpressionsNeckShoulder()"
		createDialog (TrapsRollout.end())
		
	)
	
	on btnBuildCollar pressed do 
	(
		buildCollar ()
	)
	
	on btnBuildHairScale pressed do 
	(
		createHairScale()
	)

	on btnBuildHandDeformers pressed do 
	(
		AddHandDeformers()
	)	
	
)

rollout outfitBones "Clothing Bones"
(
	button  btnBuildHeels "Build Heels" pos:[10,10] width:90 height:24 	
	button  btnBuildHiHeels "Build Hi Heels" pos:[10,40] width:90 height:24 	
	button btnBuildskirt "Build Skirt" pos:[110,10] width:90 height:24
	button btnBuildShorts "Build Shorts" pos:[110,40] width:90 height:24
	button btnComplexCuff "Complex Cuff" pos:[10,70] width:90 height:24
	button btnSimpleCuff "Simple Cuff" pos:[110,70] width:90 height:24
	
	on btnBuildHeels pressed do 
	(
		--first check we actually have a skeleton in the scene as we need this in order ot add the heels!
		skelFound = getNodeByName "SKEL_ROOT"
		if skelFound != undefined then
		(
			removeOldHeels()
			buildHiHeels 0 
			
		)
		else
		(
			--WARN THE USER WE NEED A FULL SKELETON
			messagebox ("WARNING! Could not find SKEL_ROOT. Please run with a skeleton.") beep:true
		)
	)
	
	on btnBuildHiHeels pressed do 
	(
		--first check we actually have a skeleton in the scene as we need this in order ot add the heels!
		skelFound = getNodeByName "SKEL_ROOT"
		if skelFound != undefined then
		(
			removeOldHeels()
			buildHiHeels 1
			
		)
		else
		(
			--WARN THE USER WE NEED A FULL SKELETON
			messagebox ("WARNING! Could not find SKEL_ROOT. Please run with a skeleton.") beep:true
		)
	)
	
	on btnBuildskirt pressed do buildSkirtRolls()
	
	on btnBuildShorts pressed do
	(
		buildShorts()
	)
	
	on btnComplexCuff pressed do 
	(
		buildComplexCuff()
	)
	
	on btnSimpleCuff pressed do
	(
		buildSimpleCuff()
	)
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
-- 	button btnBonetools "Bone Tools" pos:[10,50] width:190 height:30
	
	button btnIKBones "Add IK Bones" pos:[10,50] width:190 height:30
	
	--on bonetools pressed do macros.run "Animation Tools" "BoneAdjustmentTools"
	on btnClearBones pressed do deleteAllRigStuff ()
	
	on btnIKBones pressed do
	(
		filein (RsConfigGetWildWestDir() + "script/3dsMax/Characters/Rigging/addExtraIKbones.ms")
		--filein ("X:/gta5/tools/wildwest/script/3dsMax/Characters/Rigging/addIKHandBones.ms")
	)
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
global theNewFloater = newRolloutFloater "Build Rig From Markers" 220 970 1200 100

-- Add the rollout section
addRollout markertools theNewFloater
addRollout optionalbones theNewFloater
addRollout outfitBones theNewFloater
addRollout physicsdrivenbones theNewFloater
addRollout extra theNewFloater
addRollout testRollout theNewFloater
