-- 
-- pipeline/util/collision_funcs.ms
--
-- Rockstar Collision Functions
--   Contains functions used by collision tools
--
-- 08/07/2011
-- Neal D Corbett
-- R* Leeds

global RsIdxCollType = getAttrIndex "Gta Collision" "Coll Type"
global RsIdxNoDecal = getAttrIndex "Gta Collision" "No Decal"

filein "pipeline/util/colours.ms"
filein (RsConfigGetWildWestDir() + "script/3dsMax/General_tools/Collision/collision_edit_funcs.ms")

global RsCollisionMatListFilename = (RsConfigGetCommonDir core:true) + "data/materials/materials.dat"
global RsProceduralMatListFilename = (RsConfigGetCommonDir core:true) + "data/materials/procedural.meta"

-- Directory used to cache text-format procedural-object meshes:
global RsProcObjMeshDir = (RsConfigGetCacheDir() + "procObjs/")

global RsSurfaceTypeData

-- Minimum collision-primitive size: coll-prims will not be created with dimensions smaller than this
global RsMinCollSize = 0.01

-- Make list of additional object-attrib-only names:
global RsCollisionAttrs = RexGetCollisionFlagNames()
join RsCollisionAttrs #("PROCCULLIMMUNE", "Use Procedural Tint", "Is Cloth Collision")

-- Create index-list for named attribs:
global RsCollisionAttrIdxs = for attr in RsCollisionAttrs collect getAttrIndex "Gta Collision" attr

-------------------------------------------------------------------------------------------------
-- Returns True if "mat" material or "flags" integer includes flag-bit for "flagName"
-------------------------------------------------------------------------------------------------
fn RsCollMatFlagged flagName mat: flags:0 = 
(
	local flagBit = RexGetCollisionFlagBit flagName
	
	if (flagBit == undefined) then return false else 
	(
		if (mat != unsupplied) do 
		(
			flags = RexGetCollisionFlags mat
		)
		
		return (flags == bit.or flags (bit.shift 1 flagBit))
	)
)

------------------------------------------------------------------------------------
-- Creates flags-integer with bits set for specified known flag-names:
------------------------------------------------------------------------------------
fn RsCollMatMakeFlagsInt flagNames = 
(
	local flagsInt = 0
	
	for flagName in flagNames do 
	(
		local flagBit = RexGetCollisionFlagBit flagName
		
		if (flagBit != undefined) do 
		(
			flagsInt = bit.or flagsInt (bit.shift 1 flagBit)
		)
	)

	return flagsInt
)

--------------------------------------------------------------------------------------------
-- Returns list of flag-names from bits set in "mat" material or "flags" integer:
--------------------------------------------------------------------------------------------
fn RsCollMatFlagList mat: flags:0 = 
(
	if (mat != unsupplied) do 
	(
		flags = RexGetCollisionFlags mat
	)
	local rexFlagNames = RexGetCollisionFlagNames()
	local flagList = for n = 1 to rexFlagNames.count where (flags == (bit.or flags (bit.shift 1 (n - 1)))) collect rexFlagNames[n]

	return flagList
)

--------------------------------------------------------------------------------------------
-- Returns bitarray for collision-material flags with matching name(s)
--	(Accepts wildcards)
--------------------------------------------------------------------------------------------
fn RsCollMatFlagsByName FindNames = 
(
	-- Convert single flagname to array:
	if (not isKindOf FindNames Array) do 
	(
		FindNames = #(FindNames)
	)
	
	local OutFlags = #{}
	local FlagNames = (RexGetCollisionFlagNames())
	OutFlags.Count = FlagNames.Count
	
	-- Collect bitarray of flag-bits with matching names:
	for n = 1 to FlagNames.Count do 
	(
		local FlagName = FlagNames[n]
		local isMatch = False
		
		for FindName in FindNames while (not isMatch) do 
		(
			isMatch = (MatchPattern FlagName Pattern:FindName)
		)
		
		OutFlags[n] = isMatch
	)
	
	return OutFlags
)

------------------------------------------------------------------------------------
-- Structure for storing data on collision-materials used in scene:
------------------------------------------------------------------------------------
struct RsCollMatDef 
(
	type = "default", flags = 0, pedDensity = 0, procCullImmune = false,
	procType = "", procTint = "", procScaleZ = "", procScaleXYZ = "", procDensity = "",
	--roomNode,
	hash, usedInScene = false,
	
	-- Names of columns to show in material-lister (as a function, so it's not stored for each struct instance)
	fn listNames = 
	(
		#("Used", 			"Surface Type",	"Ped Density",	"Flags",	"ProcObj: Type",	"Tint",		"ScaleZ",		"ScaleXYZ",	"Density", 	"ProcCullImmune")
	), 
	
	-- Names of columns to show in material-lister:
	fn listVals = 
	(
		#(usedInScene, 	type,					pedDensity,	flags,		procType,			procTint, 	procScaleXYZ,	procScaleXYZ,	procDensity, procCullImmune)
	),
	
	fn hashGen = 
	(
		local vals = #(type, flags, pedDensity, procCullImmune, procType, procTint, procScaleZ, procScaleXYZ, procDensity)
		hash = getHashValue (with printAllElements on (vals as string)) 1
	),
	
	fn createFromMat mat = 
	(
		flags = RsCollMatFlagList mat:mat
		type = RexGetCollisionName mat
		procType = RexGetProceduralName mat
		pedDensity = RexGetPopDensity mat
		procCullImmune = RexGetProcCullImmune mat
		
		--roomNode = RexGetRoomNode mat
	), 
	
	------------------------------------------------------------------------------------
	-- Load collision-material data from material.dat:
	------------------------------------------------------------------------------------
	fn loadCollisionEntries filtered:false = 
	(
		if not doesFileExist RsCollisionMatListFilename then return #()

		local lineList = (dotNetClass "System.IO.File").ReadAllLines RsCollisionMatListFilename
		local outList = #()

		-- Ignore the first line, which shows the version-number:
		for lineNum = 2 to lineList.count do 
		(
			local getLine = trimLeft lineList[lineNum]
			
			if (getLine.count > 0) and (getLine[1] != "#") do 
			(
				local getTokens = filterstring getLine " \t"
				
				local collMatDef = (DataPair name:getTokens[1] category:getTokens[2])
				
				case of 
				(
					-- Don't add unused/body/temp collision-types to list:
					(filtered and matchPattern collMatDef.name pattern:"UNUSED_*"):()
					(filtered and matchPattern collMatDef.category pattern:"NATURAL_MOTION"):()
					(filtered and matchPattern collMatDef.name pattern:"TEMP_??"):()
					default:(append outList collMatDef)
				)
			)
		)
		
		return outList
	)
)

------------------------------------------------------------------------------------
-- Set up RexBoundMtl "Material Type" list:
------------------------------------------------------------------------------------
fn RsSetRexCollisionList = 
(
	if (RexAddCollisionOption == undefined) do return false
	
	RexClearCollisionList()
	
	RsSurfaceTypeData = RsCollMatDef.loadCollisionEntries() --filtered:true
	
	for item in RsSurfaceTypeData do 
	(
		local pedDensity = 0
		
		if (matchPattern item.name pattern:"PAVING_SLAB") do 
		(
			pedDensity = 3
		)


		RexAddCollisionOption item.name pedDensity
	)
	
	OK
)

------------------------------------------------------------------------------------
-- Returns list of procedural-type names used in procedural.pso.meta
-- (in this order: non-plants, plants)
-- Output should match .names value for output of RsProcObjDef.loadProceduralEntries()
------------------------------------------------------------------------------------
fn RsLoadProceduralNames = 
(
	local outVal = #()
	local ProcMatsFilename = RsProceduralMatListFilename 
	if (not doesFileExist ProcMatsFilename) do return outVal

	pushPrompt ("Reading names from " + (filenameFromPath ProcMatsFilename) + "...")
	
	local procTagTableNames = #()	
	try 
	(
		local readStream = (replace_CRLF_with_LF ((dotNetClass "System.IO.File").ReadAllText ProcMatsFilename)) as stringStream

		skipToString readStream "</procTagTable>"
		local procTagTableNamesEnd = filePos readStream	

		-- Head back up file, and read procObj names, stopping when we get down to plants list again:
		seek readStream 0
		skipToString readStream "<procTagTable>"
		while (not eof readStream) and (filePos readStream < procTagTableNamesEnd) do 
		(
			skipToString readStream "<name>"

			if (not eof readStream) and (filePos readStream < procTagTableNamesEnd) do 
			(
				local readName = readDelimitedString readStream "<"
				if (readName != "null" and readName != "empty" and readName != undefined) do
				(
					append procTagTableNames readName
				)
			)
		)
		close readStream

		outVal = makeUniqueArray procTagTableNames
	)
	catch
	(
		gRsUlog.LogError ("Exception while trying to read in procedural values: " + getCurrentException())
	)
	popPrompt()
	
	return outVal
)

------------------------------------------------------------------------------------
-- Set up RexBoundMtl "Procedural Type" list:
------------------------------------------------------------------------------------
fn RsSetRexProceduralList names: = 
(
	if (RexAddProceduralOption == undefined) do return false

    format "RsSetRexProceduralList(): Clearing current names\n"
	RexClearProceduralList()
		
	if (names == unsupplied) do 
	(
        format "RsSetRexProceduralList(): Loading names for %|%\n" grsProject.Name grsBranch.Name
		names = RsLoadProceduralNames()
	)
	
    local procPath = RsProceduralMatListFilename
    
    local msg = stringStream ""
    format "RsSetRexProceduralList(): Adding % names from %" names.count procPath to:msg
    gRsUlog.LogMessage (msg as string)
    
	for item in names do 
	(
		RexAddProceduralOption item
	)
	
	OK
)

------------------------------------------------------------------------------------
-- Find minimal bounding-box for object "objMesh"
-- "rotZ" makes function search for minimal boxes around Z-axis
-- "rotYZ" also searches around the Y-axis.  
-- "lockLong" and "lockWide" stops Y-rotation on longest & shortest axes.
------------------------------------------------------------------------------------
fn RsFindMinBox objMesh rotZ:false rotYZ:false rotXYZ:false wideRamp:false longRamp:false node: useVerts: edges: showProgress:true = 
(
	local timeStart = timeStamp()
	
	local axisCount = case of 
	(
		rotZ:1
		rotYZ:2
		rotXYZ:3
		default:0
	)
	
	local stepSizes = #(5.0, 1.0, 0.1, 0.01, 0.001, 0.0001)
	
	-- Progress-bar will only be shown if process takes longer than this time:
	local showProgressAtTime = timeStart + 1000
	
	local elemEdges = unsupplied
	
	if isKindOf objMesh Array then 
	(
		vertPosList = objMesh
		
		if (node == unsupplied) do (return false)
	)
	else 
	(		
		case (classOf objMesh) of 
		(
			TriMesh:
			(
				if (node == unsupplied) do (return false)
			)
			default:
			(
				if (node == unsupplied) do 
				(
					node = objMesh
				)
				
				objMesh = objMesh.mesh
			)
		)
		
		if (useVerts == unsupplied) do 
		(
			useVerts = (for n = 1 to objMesh.numverts collect n) as bitArray
		)
		
		-- Convert edge-list to indexes in this element's cut-down vert-list:
		if (edges != unsupplied) do 
		(
			local elemVertNums = useVerts as array
			elemEdges = for edgeItem in edges collect 
			(
				for vertNum in edgeItem collect 
				(
					findItem elemVertNums vertNum
				)
			)
		)
		
		-- List of vert-positions from mesh:
		vertPosList = for vertNum in useVerts collect (meshop.getVert objMesh vertNum)
	)
	
	local notCancelled = true
	local showingProgress = false
	
	-- Work out how many iterations this is going to take:
	local progressLength = -1
	local angleCounts = case of 
	(
		rotZ:#(45)
		rotYZ:#((if (wideRamp or longRamp) then 90 else 45), 45, 45)
		rotXYZ:#(180,180, 180)
		default:#()
	)
	for angleCount in angleCounts do 
	(
		local progSteps = #(angleCount)
		join progSteps stepSizes
		
		for n = 1 to (progSteps.count - 1) do 
		(
			local thisStep = progSteps[n]
			local thatStep = progSteps[n + 1]
			
			for m = -thisStep to thisStep by thatStep where m != 0 do 
			(
				progressLength += 1
			)
			
			progressLength -= 2
		)

		progressLength += 1
	)
	
	local progressIncrement = 100.0 / progressLength
	local progressVal = 0.0
	
	-- Set up default, non-rotated, axis-aligned values:
	struct boxStruct (width, length, height, transform = (matrix3 1))
	local minBoxMatrix = (matrix3 1)
	local minBox, minBoxSize, minBoxVol
	
	(
		-- Get default bounds:
		local minPos, maxPos
		RsGetBBox vertPosList &minPos &maxPos
		
		local boxSize = maxPos - minPos
		minBoxVol = (boxSize.x + 0.00001) * (boxSize.y + 0.00001) * (boxSize.z + 0.00001)
		
		local boxRadius = 0.5 * boxSize
		minBox = boxStruct length:boxRadius.x width:boxRadius.y height:boxRadius.z transform:(transMatrix (minPos + boxRadius))
	)

	fn findMinBbox vertPosList edges: rotAxis: wideRamp:false longRamp:false checkRange: stepSizes: \ 
		&notCancelled: &progressVal: &progressIncrement: &showProgress: &showingProgress: &showProgressAtTime: &minBox: &minBoxVol: = 
	(		
local makeDebugObj = False
/*
local pointer = point transform:minBox.transform centermarker:false cross:False axistripod:true
pointer.name = uniqueName "Axispoint"
pointer.pos = $.pos
*/		
		local startMatrix = (inverse minBox.transform)
		local testVerts = for vert in vertPosList collect (vert * startMatrix)
/*
local clr = random white black
for vert in testVerts do (point pos:vert centermarker:false cross:False axistripod:true wirecolor:clr)
*/
		local startAng = 0.0
		local endAng
		
		-- If edges are supplied, work out the best axis to start aligning to:
		if (edges != unsupplied) do 
		(
			-- Collect edge-vectors for this vertex-arrangement, flattened along rotation-axis:
			local flattenAxis = rotAxis
			local edgeVecs = for edgeItem in edges collect 
			(
				local vec = testVerts[edgeItem[1]] - testVerts[edgeItem[2]]
				vec[flattenAxis] = 0
				
				if ((distance vec [0,0,0]) > 0.01) then vec else dontCollect
			)
			
			if (edgeVecs.count != 0) do 
			(
				local planeDirs = #{1,2,3}
				planeDirs[flattenAxis] = False
				planeDirs = planeDirs as array

				local planeNormal = [0, 0, 0]
				planeNormal[flattenAxis] = 1
				
				local vecData = #()
				
				for vec in edgeVecs do 
				(
					local useVec = vec
					
					-- Rotate vectors around to +values...					
					-- Does vector have any negative values?
					if (useVec[planeDirs[1]] < 0) or (useVec[planeDirs[2]] < 0) do 
					(
						-- If vector has only only negaval, find perpendicular vector:
						if (useVec[planeDirs[1]] > 0) or (useVec[planeDirs[2]] > 0) do 
						(
							useVec = cross useVec (useVec + planeNormal)
						)
						
						-- If vector is negative, mirror it:
						if (useVec[planeDirs[1]] < 0) do 
						(
							useVec = -useVec
						)
					)
					
					local vecLength = length useVec
					local normVec = normalize useVec
					
					local notFound = True
					for item in vecData while notFound do 
					(
						if ((distance normVec item.norm) < 0.001) do 
						(
							item.length += vecLength
							notFound = False
						)
					)
					
					if notFound do 
					(
						append vecData (dataPair norm:normVec length:vecLength)
					)
				)
				
				-- Sort vectors by total length, and use longest as start-angle:
				fn vecSorterB v1 v2 = (v2.length - v1.length)
				qsort vecData vecSorterB
				
--format "%: %\n" rotAxis (vecData as string)
				
				-- Get angle from vector:
				local bestVec = vecData[1].norm
/*
print bestVec
local newMesh = editable_Mesh  name:(uniqueName "tempyC")
newMesh.pos = $.pos
setMesh newMesh verts:testVerts
local newPyr = pyramid pos:$.pos width:5 depth:5 height:10 wirecolor:yellow dir:bestVec name:(uniqueName "tempyA") parent:newMesh
local newBox = box transform:minbox.transform width:(2 * minbox.Length) length:(2 * minbox.Width) height:(2 * minbox.Height) name:(uniqueName "tempyB") parent:newMesh
newBox.pos = $.pos
preTranslate newBox.transform [0, 0, -minbox.height]

showProgress = false
sleep 0.5
forcecompleteRedraw()
*/
				startAng = -(Atan2 bestVec[planeDirs[1]] -bestVec[planeDirs[2]])
			)
		)
		
		local minAngle = (copy startAng)
		
		-- Values for checking ramp-direction:
		local rampCheck = (wideRamp or longRamp)
		local rampAxis = if (rotAxis == 3) then 2 else rotAxis
		local rampDir = if (rampAxis == 1) then (if (rotAxis == 1) then 1 else 2) else 1
		
		local rotateFunc = case rotAxis of 
		(
			1:(rotateXMatrix)
			2:(rotateYMatrix)
			3:(rotateZMatrix)
		)
		
local testSpline
if makeDebugObj do 
(
	local newObj = copy $
	newObj.name = uniqueName "testo"
	newObj.transform = inverse (minBox.transform)
	
	local testSpline = SplineShape()
	for vertNum = 1 to testVerts.count do 
	(
		addNewSpline testSpline
		point pos:testVerts[vertNum] centermarker:True cross:False axistripod:false
	)
)

		-- Work down through the angle-step sizes:
		local prevStepSize
		for stepSizeNum = 1 to stepSizes.count while notCancelled do 
		(
			local angleList
			
			-- Collect list of angles to test for this stepsize iteration:
			(
				local firstStep = (stepSizeNum == 1)
				local stepSize = stepSizes[stepSizeNum]
				
				if firstStep then
				(
					endAng = (startAng + checkRange - stepSizes[1])
				)
				else 
				(
					-- Further iterations, homing in on minimum-volume box-angle - test the values inside the previous-iteration's error-band:
					local newStepRange = (prevStepSize - stepSize)
					startAng = (minAngle - newStepRange)
					endAng = (minAngle + newStepRange)
/*
print newStepRange
print startAng
print endAng
*/
				)
					
					
				-- Don't collect already-tested angles:
				angleList = for ang = startAng to endAng by stepSize where firstStep or (ang != minAngle) collect ang
				
				prevStepSize = stepSize
			)
			
--print (angleList as string)
			
			for testAngle in angleList while notCancelled do 
			(
				progressVal += 1
				
				-- Only show progress if a set amount of time has already elapsed:
				if showProgress and not showingProgress and (timeStamp() > showProgressAtTime) do 
				(
					showingProgress = true
					progressStart "Finding minimal box:"
				)
				
				if showingProgress do 
				(
					notCancelled = (progressUpdate (progressIncrement * progressVal))
				)
				
				local testMatrix = rotateFunc testAngle
				
				local rotVertPosList = for vert in testVerts collect (vert * testMatrix)

if makeDebugObj do 
(
for vertNum = 1 to rotVertPosList.count do 
(
	addKnot testSpline vertNum #corner #line rotVertPosList[vertNum]
)
)
				local minPos, maxPos
				RsGetBBox rotVertPosList &minPos &maxPos
				
				local boxSize = maxPos - minPos
				
				-- Don't allow rotations around box's long axis for rotYZ
				if not rampCheck or 
				(
					(wideRamp and (boxSize[rampDir] >= boxSize[rampAxis])) or 
					(longRamp and (boxSize[rampDir] <= boxSize[rampAxis]))
				) do 
				(
					-- Calculate box-volume (adding extra units to volume calculation to avoid zeroing on flat objects)
					local boxVol = (boxSize.x + 0.00001) * (boxSize.y + 0.00001) * (boxSize.z + 0.00001)
					
--						format "testAngle: %=%, boxVol: % (minAngle: %, minBoxVol: %)\n" #("x","y","z")[rotAxis] testAngle boxVol minAngle minBoxVol
					
					-- Store current box-details if it has the smallest volume so far:
					if (boxVol < minBoxVol) do 
					(
						minAngle = testAngle
						minBoxVol = boxVol
--format "minAngle:% minVolume: %\n" minAngle minBoxVol
						
						local boxRadius = 0.5 * boxSize
						minBox.length = boxRadius.x
						minBox.width = boxRadius.y
						minBox.height = boxRadius.z

						local newCentrePos = (minPos + boxRadius)
						minBox.transform = (inverse testMatrix) * ((transMatrix (newCentrePos * (inverse testMatrix))) * (inverse startMatrix))
					)
				)
			)
		)
/*
print ""
print minAngle
print ""
*/
if makeDebugObj do 
(
	updateShape testSpline
)

		return minBox
	)
	
	-- Find minimal box by rotating on each axis in turn:
	case of 
	(
		(rotZ or rotYZ):
		(
			-- Find initial Z-rotation:
			findMinBbox vertPosList edges:elemEdges rotAxis:3 checkRange:(if (wideRamp or longRamp) then 180 else 90) wideRamp:wideRamp longRamp:longRamp stepSizes:stepSizes \ 
				progressVal:&progressVal progressIncrement:&progressIncrement \ 
				showProgress:&showProgress showingProgress:&showingProgress showProgressAtTime:&showProgressAtTime \
				notCancelled:&notCancelled minBox:&minBox minBoxVol:&minBoxVol

			-- Try X/Y axes to find best second axis to rotate around:
			if notCancelled and rotYZ do 
			(
				local minBoxes = #()
				local minBoxVols = #()
				
				for rotAxis = 1 to 2 while notCancelled do 
				(
					local thisMinBox = copy minBox
					local thisMinBoxVol =copy minBoxVol
					
					findMinBbox vertPosList edges:elemEdges rotAxis:rotAxis checkRange:90 wideRamp:wideRamp longRamp:longRamp stepSizes:stepSizes \ 
						progressVal:&progressVal progressIncrement:&progressIncrement \ 
						showProgress:&showProgress showingProgress:&showingProgress showProgressAtTime:&showProgressAtTime \
						notCancelled:&notCancelled minBox:&thisMinBox minBoxVol:&thisMinBoxVol
					
					append minBoxes thisMinBox
					append minBoxVols thisMinBoxVol
				)
				
				local secondAxis = case of 
				(
					wideRamp:
					(
						if (minBoxes[1].width < minBoxes[2].length) then 1 else 2
					)
					longRamp:
					(
						if (minBoxes[1].length < minBoxes[2].width) then 1 else 2
					)
					default:
					(
						if (minBoxVols[1] < minBoxVols[2]) then 1 else 2
					)
				)
				
				minBox = minBoxes[secondAxis]
				minBoxVol = minBoxVols[secondAxis]
			)
		)
		(rotXYZ):
		(
			-- We're going to be iterating at least twice:
			progressIncrement *= 0.5
			
			local iterateRotate = True
			local iterateNum = 0
			local axisList = #(3,2,1)
			
			-- Do three-axis fitting iteratively - retry every time an iteration throws up a sufficient volume-difference:
			while iterateRotate do 
			(
				iterateNum += 1
				local startMinVol = minBoxVol
				--print iterateNum
				
				for axisNum in axisList while notCancelled do 
				(
					findMinBbox vertPosList edges:elemEdges rotAxis:axisNum checkRange:360 stepSizes:stepSizes \ 
						progressVal:&progressVal progressIncrement:&progressIncrement \ 
						showProgress:&showProgress showingProgress:&showingProgress showProgressAtTime:&showProgressAtTime \
						notCancelled:&notCancelled minBox:&minBox minBoxVol:&minBoxVol
				)
				
				-- Check to see if volume-difference big was enough to make another iteration worthwhile:
				-- (stops iterating if it's taken unusually many attempts, just in case there's some weird infinite-repeat edge-case)
				local volDiff = (startMinVol - minBoxVol)				
				iterateRotate = (iterateNum < 6) and (volDiff > 0.001) and notCancelled
				
				if iterateRotate and (iterateNum != 1) do 
				(
					-- If we're going to iterate again, more than two times, changing progressIncrement will scale current progress to give space for next iteration:
					local progMult = 1.0 * iterateNum / (iterateNum + 1)
					progressIncrement *= progMult
				)
			)
			
--print iterateNum
		)
	)
	
	--format "[%/%]\n" progressVal progressLength
	
	minBox.transform *= node.objectTransform
	
	if showingProgress do 
	(
		progressEnd()
	)
	
	if not notCancelled do 
	(
		return false
	)
	
	-- DEBUG-PRINT BITS --
	if false do
	(
		if (::RsColDebugWindow == undefined) or (::RsColDebugWindow.parent == undefined) do 
		(
			global RsColDebugWindow = RScreateTextWindow title:"Collision Debug" readonly:False
		)
	
		local outString = stringStream ""
		format "Vol: % Matrix:%\r\n" minBoxVol minBoxMatrix to:outString
		format "%, %, [%/%] BBox Time taken: %ms\r\n\r\n" checkRanges stepSizes[1] progressVal progressLength (Timestamp() - TimeStart) to:outString
		RsColDebugWindow.text += (outString as string)
		RsColDebugWindow.Parent.BringToFront()
		RsColDebugWindow.ScrollToCaret()
	)
	
	return minBox
)

------------------------------------------------------------------------------------
-- Approximates the minimal bounding-sphere for a set of points
-- (using Badoiu-Clarson Iteration algorithm)
-- "thinkTime" argument allows function to run for a set amount of time (in ms)
------------------------------------------------------------------------------------
fn RsFindMinSphere points inaccuracy:0.05 iterations: thinkTime: showProgress:true = 
(
	struct sphereStruct (pos, radius)
	local outSphere = sphereStruct()
	
	local timeStart = timeStamp()
	
	-- Progress-bar will only be shown if process takes longer than this time:
	local showProgressAtTime = timeStart + 1000
	local showingProgress = false
	local notCancelled = true
	
	local endTime
	local nonTimed = (thinkTime == unsupplied)
	
	if nonTimed then 
	(
		if (iterations == unsupplied) do 
		(
			iterations = 1 + ceil (1.0 / (inaccuracy * inaccuracy))
		)
	)
	else 
	(
		endTime = timeStamp() + thinkTime
	)
	
	local i, iter, winner, distmax, dist, progressIncrement

	-- choose any point of the set as the initial circumcenter
	outSphere.pos = points[1]

	local continueIter = true
	local iteration = 0
	while continueIter do --and not keyboard.escpressed do 
	(
		iteration += 1
		
		if showProgress and not showingProgress and ((nonTimed and (timeStamp() > showProgressAtTime)) or (not nonTimed and (endTime > showProgressAtTime))) do 
		(
			showingProgress = true
			
			if iterations != unsupplied do 
			(
				progressIncrement = 100.0 / iterations
			)
			
			progressStart "Finding minimal sphere:"
		)
		
		-- Iteration can be cancelled by either time-out, iteration-count, or progress-cancelling:
		if showingProgress do 
		(
			local progressVal = if nonTimed then (iteration * progressIncrement) else (100.0 * (timeStamp() - timeStart) / thinkTime)
			
			notCancelled = progressUpdate progressVal
			
			continueIter = notCancelled
		)
		
		if notCancelled do 
		(
			if nonTimed then 
			(
				if (iteration == iterations) do (continueIter = false)
			)
			else 
			(
				if (timeStamp() > endTime) do (continueIter = false)
			)
			
			winner = 0
			distmax = -1

			-- Maximum distance point
			for i = 1 to points.count do 
			(
				dist = distance outSphere.pos points[i]
				
				if (dist > distmax) do 
				(
					winner = i
					distmax = dist
				)
			)
			
			-- Update
			outSphere.pos += (1.0 / iteration) * (points[winner] - outSphere.pos)
		)
	)
	
	if notCancelled do 
	(
		-- Finalise radius:
		for i = 1 to points.count do 
		(
			dist = distance outSphere.pos points[i]
			
			if (dist > distmax) do 
			(
				distmax = dist
			)
		)
		outSphere.radius = distmax
	)
	
	if showingProgress do 
	(
		progressEnd()
	)
	
	if notCancelled then (return outSphere) else (return false)
)

------------------------------------------------------------------------------------
-- Generates cylinder from minimal YZ-rotated bounding-box:
-- Length is aligned along box's longest axis.
-- Radius is taken from largest other axis.
-- (Won't necessarily contain all the source verts)
------------------------------------------------------------------------------------
fn RsFindMinCylinder objMesh useVerts: edges: node: showProgress:true longCyl:true = 
(
	struct cylinderStruct (transform, radius, length)
	local outCylinder = cylinderStruct()
	
	local boundBox = RsFindMinBox objMesh useVerts:useVerts edges:edges node:node rotYZ:true longRamp:true showProgress:showProgress
--delete $point*
	if (boundBox == false) then 
	(
		return false
	)
	else 
	(
		local boxSize = [boundBox.height, boundBox.length, boundBox.width]
		
		local cylLength
		local cylRadius, cylDir
		for n = 1 to 3 do 
		(
			if (cylLength == undefined) or (longCyl and (boxSize[n] > cylLength)) or (not longCyl and (boxSize[n] < cylLength)) do 
			(
				cylLength = boxSize[n]
				cylRadius = 0
				
				cylDir = [0,0,0]
				cylDir[n] = 1
				
--local testPoint = point transform:boundBox.transform cross:off centermarker:on wirecolor:yellow
--move testPoint cylDir
				
				for m = 1 to 3 where (m != n) do 
				(
					if boxSize[m] > cylRadius do 
					(
						cylRadius = boxSize[m]
					)
				)
			)
		)
		
		cylLength *= 2
		
		local rotMatrix = matrixFromNormal cylDir
		
		return (cylinderStruct transform:(preRotate boundBox.transform rotMatrix) length:cylLength radius:cylRadius)
	)
)

------------------------------------------------------------------------------------
-- Creates minimal bounding-geometry for collision-primitives:
------------------------------------------------------------------------------------
fn RsCreateCollisionGeometry objs:selection collClass: padding:[0.0,0.0,0.0] createAsGeometry:false \
	createPerElement:false longCyl:true rotZ:false rotYZ:false rotXYZ:false wideRamp:false longRamp:false inaccuracy:0.05 minSize:RsMinCollSize showProgress:true = 
(
	local newObjs = #()
	local StartTime = timeStamp()
	local undoText
	
	case collClass of 
	(
		#box:
		(
			undoText = "create collision box"
		)
		#sphere:
		(
			undoText = "create collision sphere"
		)
		#cylinder:
		(
			undoText = "create collision cylinder"
		)
		#capsule:
		(
			undoText = "create collision capsule"
		)
		default:
		(
			messageBox "INVALID COLLISION-CLASS SUPPLIED" title:"RsCreateCollisionGeometry error"
			return #()
		)
	)
	
	undo undoText on 
	(
		local cancelled = false
		
		local subObjLev = subobjectLevel
		
		local meshObjs = for obj in objs where (isProperty obj "mesh") collect obj
		
		for obj in meshObjs do 
		(
			local msg = stringStream ""
			

			
			case of 
			(
				((distance obj.scale [1,1,1]) > 0.00001):
				(
					format "Can't create collision:\n% is scaled:\n\n%" obj.name obj.scale to:msg
				)
				(
					local badXforms = #{}
					RsObjHasXformedPivot obj badXforms:badXforms
					badXforms[3]
				):
				(
					format "Can't create collision:\n% has scaled pivot.\n\nPlease reset object's transforms." obj.name obj.scale to:msg
				)
			)

			if (filePos msg) != 0 do 
			(
				messageBox (msg as string) title:"Error: Scaled Object"
				return #()
			)
		)

		local meshCount = meshObjs.count
		for objNum = 1 to meshCount while not cancelled do 
		(
			local obj = meshObjs[objNum]
			local objCont = RsGetObjContainer obj
			
			local useMesh = undefined
			local selVerts = RsGetSelVertNums obj useMesh:&useMesh delUnusedFaces:true
			
			local useVertsByElement = #()
			
			-- Chop selected-verts list up by element, if checkbox is ticked:
			local useVertsByElement = if createPerElement then 
			(
				RsGetMeshVertElements useMesh useVerts:selVerts
			)
			else #(selVerts)
			
			local useVertsByElement = for useVerts in useVertsByElement where (useVerts.count > 1) collect useVerts
			local elemCount = useVertsByElement.count
			
			-- Get list of edges used by mesh:
			local meshEdges = RsGetEdgeVertLists useMesh
			local edgeBitArrays = for item in meshEdges collect (item as bitArray)
			
			for elemNum = 1 to elemCount while not cancelled do 
			(
				local useVerts = useVertsByElement[elemNum]
				local newObj = undefined
				
				-- Get list of edges used by this element's verts:
				local elemEdges = for edgeNum = 1 to meshEdges.count 
					where ((edgeBitArrays[edgeNum] * useVerts).numberSet == 2) 
					collect meshEdges[edgeNum]
				
				-- Display status-prompt text:
				local msg = stringStream ""
				format "Creating collision % " (toLower collClass) to:msg
				if (meshCount > 1) do (format "(object %/%) " objNum meshCount to:msg)
				if (elemCount > 1) do (format "(element %/%) " elemNum elemCount to:msg)
				format "[Press Esc to cancel]" to:msg
				pushPrompt (msg as string)
				
				case collClass of 
				(
					#box:
					(
						if not cancelled do 
						(
							local boundBox = RsFindMinBox useMesh useVerts:useVerts edges:elemEdges node:obj rotZ:rotZ rotYZ:rotYZ rotXYZ:rotXYZ wideRamp:wideRamp longRamp:longRamp showProgress:showProgress
							
							if (boundBox == false) then 
							(
								cancelled = true
							)
							else 
							(
								local boxWidth = boundBox.width + padding.x
								local boxLength = boundBox.length + padding.y
								local boxHeight = boundBox.height + padding.z
								
								if (boxWidth < minSize) do (boxWidth = minSize)
								if (boxLength < minSize) do (boxLength = minSize)
								if (boxHeight < minSize) do (boxHeight = minSize)
								
								if createAsGeometry then 
								(
									preTranslate boundBox.transform [0, 0, -boundBox.height]
									
									newObj = box transform:boundBox.transform width:(2 * boxLength) length:(2 * boxWidth) height:(2 * boxHeight)
								)
								else 
								(
									newObj = col_box transform:boundBox.transform width:boxWidth length:boxLength height:boxHeight wirecolor:yellow
								)
							)
						)
					)
					#sphere:
					(				
						local vertPosList = for vertNum in useVerts collect (getVert useMesh vertNum)
						
						local boundSphere = RsFindMinSphere vertPosList inaccuracy:inaccuracy showProgress:showProgress

						if (boundSphere == false) then 
						(
							cancelled = true
						)
						else 
						(
							local sphRadius = boundSphere.radius + padding.x
							
							if (sphRadius < minSize) do (sphRadius = minSize)
							
							if createAsGeometry then 
							(
								newObj = sphere transform:(preTranslate obj.objectTransform boundSphere.pos) radius:sphRadius
							)
							else 
							(
								newObj = col_sphere transform:(preTranslate obj.objectTransform boundSphere.pos) radius:sphRadius wirecolor:yellow
							)
						)
					)
					#cylinder:
					(
						local boundCylinder = RsFindMinCylinder useMesh useVerts:useVerts edges:elemEdges node:obj showProgress:showProgress longCyl:longCyl
						
						if (boundCylinder == false) then 
						(
							cancelled = true
						)
						else 
						(
							local cylRadius = boundCylinder.radius + padding.x
							local cylLength = boundCylinder.length + (2 * padding.y)
							
							if (cylRadius < minSize) do (cylRadius = minSize)
							if (cylLength < minSize) do (cylLength = minSize)
							
							if createAsGeometry then 
							(
								preTranslate boundCylinder.transform [0, 0.5 * cylLength, 0]
								preRotateX boundCylinder.transform 90
								newObj = cylinder transform:boundCylinder.transform height:cylLength radius:cylRadius
							)
							else 
							(
								newObj = col_cylinder transform:boundCylinder.transform length:cylLength radius:cylRadius wirecolor:yellow
							)
						)
					)
					#capsule:
					(
						local boundCylinder = RsFindMinCylinder useMesh useVerts:useVerts node:obj showProgress:showProgress longCyl:longCyl
						
						if (boundCylinder == false) then 
						(
							cancelled = true
						)
						else 
						(
							local capsRadius = boundCylinder.radius + padding.x
							local capsLength = boundCylinder.length + (2 * padding.y) - (if createAsGeometry then 0 else (2 * capsRadius))
							
							if (capsRadius < minSize) do (capsRadius = minSize)
							if (capsLength < minSize) do (capsLength = minSize)
							
							if createAsGeometry then 
							(
								preTranslate boundCylinder.transform [0, (0.5 * capsLength), 0]
								preRotateX boundCylinder.transform 90
								newObj = capsule transform:boundCylinder.transform height:capsLength radius:capsRadius heightType:0
							)
							else 
							(
								newObj = col_capsule transform:boundCylinder.transform length:capsLength radius:capsRadius wirecolor:yellow
							)
						)
					)
				)
				
				if not cancelled and (newObj != undefined) do 
				(
					-- Add new object to same container:
					if (objCont != undefined) do 
					(
						objCont.addNodesToContent newObj
					)
					
					newObj.parent = obj
					append newObjs newObj
				)
				
				popPrompt()
				
				cancelled = cancelled or (keyboard.escPressed)
			)
		)
		
		if cancelled do 
		(
			delete newObjs
		)
		
		if (subObjLev != undefined) do 
		(
			subobjectLevel = subObjLev
		)
		
		completeRedraw()
	)
	
	format "Collision-create took %ms\n" (TimeStamp() - StartTime)
	
	newObjs = for obj in newObjs where isValidNode obj collect obj

	-- Set collision-settings on new objects if Collision Toolkit is open:
	if not createAsGeometry do 
	(
		if (::RsCollEditRoll != undefined) and (::RsCollEditRoll.open) do 
		(
			::RsCollEditRoll.SetCollAndSurfType newObjs
		)
	)
	
	return newObjs
)

------------------------------------------------------------------------------------
-- creates a collision mesh for the currently selected object
------------------------------------------------------------------------------------
fn CreateCollisionMesh = 
(
	local objSel = for obj in selection where (superClassOf obj == GeometryClass) collect obj 

	if objSel.count != 1 do
	(
		messagebox "error: only have one geometry-object selected at a time"
		return 0
	)
	
	local obj = objSel[1]
	
	if (obj.scale.x != 1.0) or (obj.scale.y != 1.0) or (obj.scale.z != 1.0) do 
	(
		messagebox "error: object is scaled"
		return 0
	)	
	
	-- Get all the previous collision children
	previousChildren = #()
	for childobj in obj.children do
	(
		if getattrclass childobj == "Gta Collision" then
		(
			append previousChildren childobj
		)
	)
	
	-- volumecreatemod selection[1]
	volcreate = VolumeCreate()
	
	addModifier obj volcreate
	volumecreatemod volcreate
	deleteModifier obj volcreate

	currentChildrenCount = obj.children.count
	
	local newObj = undefined
	for childobj in obj.children where (isValidNode childobj) and (getattrclass childobj == "Gta Collision") do
	(
		newObj = childobj -- need to get the last child that is a collision mesh
	)
	
	-- Make sure new object isn't in the previous list
	for obj in previousChildren do
	(
		print ("Testing object: " + (obj as string)) 
		if newObj == obj do 
		(
			newObj = undefined
		)
	)
	
	if (newObj == undefined) then 
	(
		messagebox "error: collision mesh wasn't created, did you have valid faces selected?"
	)
	else 
	(
		savetrans = newobj.transform		
		col2mesh newobj
		newsubmat = RexBoundMtl()
		newsubmat.name = "Default"
		submatlist = #(newsubmat)
		
		newmat = Multimaterial()
		newmat.numsubs = submatlist.count
		newmat.materialList = submatlist
		
		newobj.material = newmat

		mesh2col newobj
		newobj.transform = savetrans
	)
)

------------------------------------------------------------------------------------
-- creates a collision mesh for the currently selected object
------------------------------------------------------------------------------------
fn CreateShadowMesh = (

	if selection.count != 1 then
	(
		messagebox "error: only have one object selected at a time"	
		return 0
	)
	
	if (selection[1].scale.x != 1.0) or (selection[1].scale.y != 1.0) or (selection[1].scale.z != 1.0) then
	(
		messagebox "error: object is scaled"
		return 0
	)
	
	volcreate = VolumeCreate()
	
	addModifier selection[1] volcreate
	volumecreateshad volcreate
	deleteModifier selection[1] volcreate
	subobjectLevel = 4
)

fn CreateCollisionMeshRemoved = (

	if selection.count != 1 then
	(
		messagebox "error: only have one object selected at a time"	
		return 0
	)
	
	--make a list of all this objects children
	parentObj = selection[1]
	if (getAttrClass parentObj)!="Gta Object" then
	(
		messagebox "has to be mesh class!"
		return false
	)
	
	origChildObjs = #()
	
	for childObj in parentObj.children do (
		append origChildObjs childObj
	)

	--create the collision mesh
	CreateCollisionMesh()

	--find the new object
	newObj = undefined 	
	
	for childObj in parentObj.children do (
	
		found = false
	
		for compareObj in origChildObjs do (
			if compareObj == childObj then (
				found = true
			)
		)
		
		if found == false then (
			newObj = childObj
		)
	)
	
	if newObj != undefined then (
		newObj.parent = parentObj.parent
		
		savetrans = newobj.transform		
		col2mesh newobj
		newsubmat = RexBoundMtl()
		newsubmat.name = "Default"
		submatlist = #(newsubmat)
		
		newmat = Multimaterial()
		newmat.numsubs = submatlist.count
		newmat.materialList = submatlist
		
		newobj.material = newmat

		mesh2col newobj
		newobj.transform = savetrans		
	)
	
	select parentObj
	subobjectLevel = 4
	
	-- delete the selected faces in the object we
	-- we are creating from

	meshop.deletefaces parentObj (getfaceselection parentObj)

	return unwrapuvw
)

------------------------------------------------------------------------------------
-- Returns list of unique collision-material definitions used on specified 
-- collision-mesh objects
------------------------------------------------------------------------------------
fn RsGetCollMatDefsFromColMeshes objs:objects showProgress:true = 
(
	local StartTime = TimeStamp()
	
	local objList = for obj in objs where (isKindOf obj Col_Mesh) collect obj
	
	local procTint_chanNum = 11
	local procScaleDensity_chanNum = 12
	
	local procScaleZ_subchanNum = 1
	local procScaleXYZ_subchanNum = 2
	local procDensity_subchanNum = 3
	
	local matList = #()
	local matHashList = #()
	
	-- Gets the colour/position of the first vert on a particular face on a UV-channel:
	fn getFaceData objMesh channelNum faceNum colour:false = 
	(
		local faceVert = (meshop.getMapFace objMesh channelNum faceNum)[1]
		local getVal = meshop.getMapVert objMesh channelNum faceVert
		
		if colour then 
		(
			for n = 1 to 3 do 
			(
				-- Colour-values are stepped into 16 increments:
				local setVal = 16 * (floor (getVal[n] * 17))
				
				case of 
				(
					(setVal > 255):(getVal[n] = 255)
					(setVal < 0):(getVal[n] = 0)
					default:(getVal[n] = setVal)
				)
			)
			
			return getVal as color
		)
		else 
		(
			getVal
		)
	)
	
	local notCancelled = true
	
	if showProgress do 
	(
		progressStart "Getting collision materials:"
	)
	
	for objNum = 1 to objList.count where (isKindOf objList[objNum] Col_Mesh) while (not showProgress or (notCancelled = progressUpdate (100.0 * objNum / objList.count))) do 
	(
		local obj = objList[objNum]
		local objMat = obj.material
		
		local objMatList = #(undefined)
		local objBaseMatDefsList = #()
		local collMats = #{}
		local procMats = #{}
				
		-- Flatten object's material-list:
		case classOf objMat of 
		(
			RexBoundMtl:
			(
				objMatList = #(objMat)
			)
			MultiMaterial:
			(
				objMatList.count = objMat.count
				
				for n = 1 to objMat.materialIdList.count do 
				(
					objMatList[objMat.materialIdList[n]] = objMat.materialList[n]
				)
			)
		)
		
		local matCount = objMatList.count
		
		procMats.count = collMats.count = objBaseMatDefsList.count = matCount
		
		for n = 1 to matCount where (isKindOf objMatList[n] RexBoundMtl) do 
		(
			collMats[n] = true
		)
		
		if (collMats.numberSet != 0) do 
		(
			local objMesh = getColMesh obj
			
			local hasProcTintChan = meshop.getMapSupport objMesh procTint_chanNum
			local hasProcScaleDensityChan = meshop.getMapSupport objMesh procScaleDensity_chanNum
			
			local objCollMatDefs = #()
			local objCollMatDefHashes = #()
			
			for faceNum = 1 to objMesh.numFaces do 
			(
				local faceMatId = getFaceMatId objMesh faceNum
				
				if (faceMatId > matCount) do 
				(
					faceMatId = mod faceMatId matCount
					if (faceMatId == 0) do 
					(
						faceMatId = matCount
					)
					
					collMats
				)
				
				if collMats[faceMatId] do 
				(
					-- Get material's default RsCollMatDef:
					local faceMatDef = copy objBaseMatDefsList[faceMatId]
					if (faceMatDef == undefined) do 
					(
						faceMatDef = RsCollMatDef usedInScene:true
						faceMatDef.createFromMat objMatList[faceMatId]
						
						if (faceMatDef.procType != "") do 
						(
							procMats[faceMatId] = true
						)
						
						objBaseMatDefsList[faceMatId] = copy faceMatDef
					)

					-- Get extra data for this face:
					
					-- If material uses procedural object, look at the proc-obj channels:
					if procMats[faceMatId] do 
					(
						if hasProcTintChan do 
						(
							faceMatDef.procTint = getFaceData objMesh procTint_chanNum faceNum colour:true
						)
						
						if hasProcScaleDensityChan do 
						(
							local faceScaleDensity = getFaceData objMesh procScaleDensity_chanNum faceNum
							
							faceMatDef.procScaleZ = (getFaceData objMesh procScaleDensity_chanNum faceNum)[procScaleZ_subchanNum]
							faceMatDef.procScaleXYZ = (getFaceData objMesh procScaleDensity_chanNum faceNum)[procScaleXYZ_subchanNum]
							faceMatDef.procDensity = (getFaceData objMesh procScaleDensity_chanNum faceNum)[procDensity_subchanNum]
						)
					)
					
					faceMatDef.hashGen()
					if (appendIfUnique objCollMatDefHashes faceMatDef.hash) do 
					(
						append objCollMatDefs faceMatDef
					)
				)
			)
			
			for item in objCollMatDefs do 
			(
				if (appendIfUnique matHashList item.hash) do (append matList item)
			)
		)
	)
	
	if showProgress do 
	(
		progressEnd()
	)
	
	format "Collision-material listing took %ms\n" (TimeStamp() - StartTime)
	
	return matList
)

------------------------------------------------------------------------------------
-- RsGetCollFacesByName:
--	Returns list of faces on an object that use collision-surface with 
--	a given surfacetype-name (accepts wildcards)
------------------------------------------------------------------------------------
fn RsGetCollFacesByName Obj NamePattern Mat: = 
(
	if (Mat == unsupplied) and (isValidNode Obj) do 
	(
		Mat = Obj.Material
	)
	
	-- Get trimesh from collision-mesh:
	if (isKindOf Obj ColMesh) do (Obj = GetColMesh Obj)
	
	-- Object can be a collision-mesh or editable-poly/mesh:
	if not ((isKindOf Obj TriMesh) or (isEditPolyMesh Obj)) do return #{}
	
	-- Get collision-material descriptors for object:
	local MatInfos = (gRsMaterials.GetObjMatData Obj Mat:Mat GetFaces:True FlatList:True)
	MatInfos = for MatInfo in MatInfos where (MatInfo.isCollisionMat) collect MatInfo
	
	-- Collect faces used on DEEP surfaces:
	local FoundFaces = #{}
	FoundFaces.Count = (GetNumFaces Obj)
	for MatInfo in MatInfos where (MatchPattern MatInfo.SurfaceType Pattern:NamePattern) do 
	(
		FoundFaces += MatInfo.Faces
	)
	
	return FoundFaces
)
------------------------------------------------------------------------------------
-- RsGetCollFacesByName:
--	Returns list of faces on an object that use collision-surface with 
--	particular material-flags set.
--	'Flags' can be an integer, bitarray, or array of integers
--	If 'MatchAll' is false, faces will match if any of their flags match.
------------------------------------------------------------------------------------
fn RsGetCollFacesByFlags Obj Flags Mat: MatchAll:False = 
(
	if (Mat == unsupplied) and (isValidNode Obj) do 
	(
		Mat = Obj.Material
	)
	
	-- Get trimesh from collision-mesh:
	if (isKindOf Obj ColMesh) do (Obj = GetColMesh Obj)
	
	-- Object can be a collision-mesh or editable-poly/mesh:
	if not ((isKindOf Obj TriMesh) or (isEditPolyMesh Obj)) do return #{}
	
	-- Get collision-material descriptors for object:
	local ObjMats = (gRsMaterials.GetObjMatData Obj Mat:Mat GetFaces:True FlatList:True)
	local ColMats = for MatInfo in ObjMats where (MatInfo.isCollisionMat) collect MatInfo
	
	-- Convert flags-integer to bitarray:
	if (isKindOf Flags Integer) do 
	(
		local FlagsArray = #{}
		local FlagNames = (RexGetCollisionFlagNames())
		
		for FlagIdx = 1 to FlagNames.Count do 
		(
			FlagsArray[FlagIdx] = (Bit.Get Flags FlagIdx)
		)
		
		Flags = FlagsArray
	)
	
	-- Collect faces with matching flags:
	local FoundFaces = #{}
	FoundFaces.Count = (GetNumFaces Obj)
	
	for MatInfo in ColMats do 
	(
		-- Get collision-flags integer for this material:
		local MatFlags = (RexGetCollisionFlags MatInfo.Mat)
		
		-- If 'MatchAll', loop until non-match is found; otherwise loop until a match is found.
		local Matched = (MatchAll)
		for FlagIdx in Flags while (if MatchAll then Matched else (not Matched)) do 
		(
			Matched = (Bit.Get MatFlags FlagIdx)
		)
		
		-- Collect material's faces if its collision-flags matched:
		if Matched do 
		(
			FoundFaces += MatInfo.Faces
		)
	)
	
	return FoundFaces
)

----------------------------------------------------------------------------------------
-- RsApplyDeepen:
--	Applies modifiers to Obj, to push down verts for 'DeepFaces'
--		Pushed down by 'PushVal', with +/- 'NoiseRange' variation.
--	'PathFaces' are set to (PushVal + NoiseRange) (i.e. shallow, no variation)
----------------------------------------------------------------------------------------
fn RsCollDeepenFaces Obj DeepFaces: RoadFaces: PushVal:-0.3 NoiseRange:0.15 NoiseScale:3.0 = 
(
	local isColMesh = (isKindOf Obj ColMesh)
	if not (isColMesh or (isEditPolyMesh Obj)) do return #{}
	
	-- Get Deep Collision faces on object:
	if (DeepFaces == unsupplied) do 
	(
		DeepFaces = (RsGetCollFacesByName Obj "*DEEP*")
	)
	-- Get Road-flagged faces:
	if (RoadFaces == unsupplied) do 
	(
		local RoadFlags = (RsCollMatFlagsByName "*Road*")
		RoadFaces = RsGetCollFacesByFlags Obj RoadFlags MatchAll:False
	)
	
	-- Abort if no Deep collision-materials were found:
	if (DeepFaces.NumberSet == 0) do return False
	
	with redraw off undo "Add Deepening Modifiers" on
	(
		-- Allows undo to work right:
		Select (GetCurrentSelection())
		
		-- Make sure we're on Modify tab:
		if (GetCommandPanelTaskMode() != #Modify) do 
		(
			SetCommandPanelTaskMode #Modify
		)
		
		-- Convert collision to mesh:
		if isColMesh do 
		(
			Col2Mesh Obj
			
			-- Ensure that edges between materials are visible, 
			--	to avoid messing up matids when collision is converted to Poly by modifiers:
			RsMakeMeshMatBordersVisible Obj
			
			-- Reselect single-selected converted collision-mesh, otherwise it'll still show as a colmesh:
			if (isKindOf (ModPanel.GetCurrentObject()) ColMesh) do 
			(
				Select Obj
			)
		)
		
		ModPanel.SetCurrentObject Obj.BaseObject
		SetSelectionLevel Obj.BaseObject #Face
		
		local ObjOp = RsMeshPolyOp Obj
		local ObjGetFaceSelection, ObjSetFaceSelection, ObjGetVertSelection, ObjSetVertSelection
		local BaseObj, SelModClass
		
		-- Get commands for this object-class:
		case ObjOp of 
		(
			PolyOp:
			(
				BaseObj = Obj.BaseObject
				SelModClass = Poly_Select
				ObjGetFaceSelection = PolyOp.GetFaceSelection
				ObjSetFaceSelection = PolyOp.SetFaceSelection
				ObjGetVertSelection = PolyOp.GetVertSelection
				ObjSetVertSelection = PolyOp.SetVertSelection
			)
			MeshOp:
			(
				BaseObj = Obj.BaseObject.Mesh
				SelModClass = Mesh_Select
				ObjGetFaceSelection = GetFaceSelection
				ObjSetFaceSelection = SetFaceSelection
				ObjGetVertSelection = GetVertSelection
				ObjSetVertSelection = SetVertSelection
			)
		)
		
		-- Store current baseobject-selection:
		local CurrFaceSel = ObjGetFaceSelection BaseObj
		local CurrVertSel = ObjGetVertSelection BaseObj
		
		(
			local NonDeepVerts = #{}
			
			-- Get verts on non-deep faces - we don't want these to ever be pushed:
			if (DeepFaces.NumberSet != DeepFaces.Count) do 
			(
				-- Select non-deep collision-faces on baseobject:
				--	(HACKY METHOD BECAUSE MAX IS SHIT: SELECTION BY MODIFIER IS BUGGED TO BUGGERY)
				ObjSetFaceSelection BaseObj (-DeepFaces)
				local PolyMod = Edit_Poly Name:"Temp_EditPolyB"
				ModPanel.AddModtoSelection PolyMod
				
				PolyMod.ConvertSelection #Face #Vertex
				PolyMod.SetEPolySelLevel #Vertex
				NonDeepVerts = (PolyMod.GetSelection #Vertex)
				
				-- Delete temp modifier:
				DeleteModifier Obj PolyMod
			)
			
			-- Select deep collision-faces on baseobject:
			ObjSetFaceSelection BaseObj (DeepFaces)
			
			-- Add temp EditPoly modifier to build subobject-selection:
			local PolyMod = Edit_Poly Name:"Temp_EditPolyA"
			ModPanel.AddModtoSelection PolyMod
			
			-- Convert face-selection to edges, and shrink it:
			PolyMod.SetEPolySelLevel #Edge
			PolyMod.ConvertSelection #Face #Edge
			PolyMod.SetOperation #ShrinkSelection
			PolyMod.ConvertSelection #Edge #Vertex
			PolyMod.SetEPolySelLevel #Vertex
			
			-- These verts will been moved when deepening mesh:
			local DeepenVerts = (PolyMod.GetSelection #Vertex)
			
			-- Don't move any verts found on non-deep faces!
			DeepenVerts -= NonDeepVerts
			Free NonDeepVerts
			
			if (DeepenVerts.NumberSet != 0) do 
			(
				-- Get verts on border of elements with deep verts on their borders:
				--	(these border-verts will be xformed instead of pushed)
				PolyMod.ConvertSelection #Vertex #Border
				PolyMod.ConvertSelection #Border #Vertex
				local BorderVerts = (PolyMod.GetSelection #Vertex)
				
				ModPanel.SetCurrentObject Obj.BaseObject
				
				-- Do we have any deep-road faces?  If so, get those verts.
				local DeepRoadFaces = (RoadFaces * DeepFaces)
				local DeepRoadVerts = #{}
				if (DeepRoadFaces.NumberSet != 0) do 
				(
					-- Delete previous temp poly-modifier:
					DeleteModifier Obj PolyMod
					
					-- Select deep-road collision-faces on baseobject:
					SetSelectionLevel Obj.BaseObject #Face
					ObjSetFaceSelection BaseObj DeepRoadFaces
					
					-- Add another temp EditPoly modifier to build subobject-selection:
					local PolyMod = Edit_Poly Name:"Temp_EditPolyC"
					ModPanel.AddModtoSelection PolyMod
					
					-- Convert face-selection to verts:
					PolyMod.ConvertSelection #Face #Vertex
					PolyMod.SetEPolySelLevel #Vertex
					
					-- Deep road-verts will not be as deep as other 'DeepenVerts':
					DeepRoadVerts = (PolyMod.GetSelection #Vertex)
					
					-- Remove roads from the other Deep verts:
					DeepenVerts -= DeepRoadVerts
				)
				
				ModPanel.SetCurrentObject PolyMod
				
				local AddedMods = #()
				
				-- Add modifiers to deepen non-road/road Deep Collision verts:
				for Item in #(DataPair Prefix:"DeepColl" DeepVerts:DeepenVerts, DataPair Prefix:"DeepRoad" DeepVerts:DeepRoadVerts) where (Item.DeepVerts.NumberSet != 0) do 
				(
					local Prefix = Item.Prefix
					local isRoad = (Prefix == "DeepRoad")
					
					local TheseVerts = Item.DeepVerts
					local ThisPushVal = if isRoad then (PushVal + NoiseRange) else PushVal
					
					-- Separate deep verts that are or are not on borders:
					local BorderDeeps = (TheseVerts * BorderVerts)
					local NonBorderDeeps = (TheseVerts - BorderVerts)
					
					-- Add vertical noise to non-road Deep verts:
					if (not isRoad) do 
					(
						-- Don't bother adding extra modifier if only one set of verts will be selected in lower modifiers:
						--	(these selections are all being added to the bottom of the stack)
						local MultiMods = ((BorderDeeps.NumberSet != 0) and (NonBorderDeeps.NumberSet != 0))
						
						if (MultiMods) do 
						(
							-- Change selection on base selection-modifier:
							ModPanel.SetCurrentObject PolyMod
							PolyMod.SetSelection #Vertex TheseVerts
							
							-- Add Poly Select modifier, which takes on selection from 'PolyMod':
							local SelMod = SelModClass Name:(Prefix + ": Noise Sel")
							ModPanel.AddModtoSelection SelMod
							SetSelectionLevel SelMod #Vertex
						)
						
						local DeepNoise = (NoiseModifier Strength:[0,0,NoiseRange] Scale:NoiseScale Name:(" " + Prefix + ": Noise"))
						ModPanel.AddModtoSelection DeepNoise
						append AddedMods DeepNoise
						
						-- Moved Noise-modifier's gizmo to world-origin, to ensure that adjacent objects' mesh-noise matches up:
						DeepNoise.Gizmo.Transform = (Inverse Obj.Transform) * (GetModContextTM Obj DeepNoise)
					)
					
					-- Move down mesh-border Deep verts:
					if (BorderDeeps.NumberSet != 0) do 
					(
						-- Change selection on base selection-modifier:
						ModPanel.SetCurrentObject PolyMod
						PolyMod.SetSelection #Vertex BorderDeeps
						
						-- Add Poly Select modifier, which takes on selection from 'PolyMod':
						local SelMod = SelModClass Name:(Prefix + ": Move Sel")
						ModPanel.AddModtoSelection SelMod
						SetSelectionLevel SelMod #Vertex
						
						local MoverMod = (Xform Name:(" " + Prefix + ": Move"))
						MoverMod.Gizmo.Position = [0,0,ThisPushVal]
						ModPanel.AddModtoSelection MoverMod
						append AddedMods MoverMod
					)
					
					-- Push in non-border Deep verts:
					if (NonBorderDeeps.NumberSet != 0) do 
					(
						-- Change selection on base selection-modifier:
						ModPanel.SetCurrentObject PolyMod
						PolyMod.SetSelection #Vertex NonBorderDeeps
						
						-- Add Poly Select modifier, which takes on selection from 'PolyMod':
						local SelMod = SelModClass Name:(Prefix + ": Push Sel")
						ModPanel.AddModtoSelection SelMod
						SetSelectionLevel SelMod #Vertex
						
						local PusherMod = (Push Push_Value:ThisPushVal Name:(" " + Prefix + ": Push"))
						ModPanel.AddModtoSelection PusherMod
						append AddedMods PusherMod
					)
				)
				
				-- Show topmost modifier:
				ModPanel.SetCurrentObject AddedMods[1]
			)
			
			-- Remove temp poly-modifier:
			DeleteModifier Obj PolyMod
		)
		
		-- Revert baseobject face-selection:
		ObjSetFaceSelection BaseObj CurrFaceSel
		ObjSetVertSelection BaseObj CurrVertSel
	)
)
