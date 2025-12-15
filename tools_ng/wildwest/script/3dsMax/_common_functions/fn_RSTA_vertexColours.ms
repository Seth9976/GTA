RSTA_LoadCommonFunction #("FN_Geometry.ms", "FN_RSTA_GetSelection.ms")

-- Vertex-colour functions --
struct RsVertChanInfo (id, name, defaultColour = White, keywords = #())
-- These channels will be preserved by default for geometry meshes:
global RsNamedMeshVertChannels = 
#(
	RsVertChanInfo id:-2 name:"Vert Alpha | Terrain_CB:Mask" \
		keywords:#(#Alpha, #TerrainCBMask),
	RsVertChanInfo id:-1 defaultColour:Black name:"Vert Illum|Puddle Wetness|AO Bake:Artificial|Ped Rim|Vehicle:Dmg Scale" \
		keywords:#(#Illum, #AOBakeArtificial, #TerrainWetness, #VehicleDmgScale),
	RsVertChanInfo id:0 name:"Vert Colours | AO Bake:Natural | Vehicle:AO" \
		keywords:#(#VC, #AOBakeNatural, #VehicleAO),
	RsVertChanInfo id:1 name:"Texture UVs | Billboards:Planar | Terrain:Diff/Lookup UVs" \
		keywords:#(#Mapping, #BBPlanar, #UV1),
	RsVertChanInfo id:2 name:"Mask UVs|Billboards:Texmap UVs|Terrain:Diff/Lookup UVs|TerrainLod:Cliff Map" \
		keywords:#(#BBMapping, #UV2),
	RsVertChanInfo id:3 defaultColour:Black name:"Billboards:Scale | Terrain:Lookup UVs" \
		keywords:#(#BBScale, #UV3),
	RsVertChanInfo id:4 defaultColour:Black name:"Billboards: Axis Aligned | POM Masking" \
		keywords:#(#BBAxisAligned, #PomMask, #Curvature),
	RsVertChanInfo id:5 defaultColour:Black name:"Terrain_Uber:Masking" \
		keywords:#(#TerrainMask),
	RsVertChanInfo id:6 defaultColour:(White / 2) name:"Layer blend control" \
		keywords:#(#LayerBlend),
	RsVertChanInfo id:7 defaultColour:Black name:"Normal Expose control" \
		keywords:#(#NormalExpose),
	RsVertChanInfo id:8 name:"Simplygon" \
		keywords:#(#Simplygon),
	RsVertChanInfo id:9 defaultColour:Black name:"Terrain Shader Lookup | TerrainLod:Cliff Map Mask" \
		keywords:#(#TerrainLookup, #TerrainLodCliffMask),
	RsVertChanInfo id:11 name:"Micromovements" \
		keywords:#(#MicroMovements),
	RsVertChanInfo id:13 name:"Mesh-tint" \
		keywords:#(#MeshTint),
	RsVertChanInfo id:14 name:"Ped Env Effects | Emissive Intensity" \
		keywords:#(#PedEnvEffects, #EmissiveIntensity),
	RsVertChanInfo id:15 name:"Ped Fatness" \
		keywords:#(#PedFatness),
	RsVertChanInfo id:16 name:"Tree Stiffness (rgb)" \
		keywords:#(#TreeStiffnessRGB),
	RsVertChanInfo id:17 name:"Tree Stiffness (a)" \
		keywords:#(#TreeStiffnessA),
	RsVertChanInfo id:18 name:"Cloth Morph Simulation" \
		keywords:#(#ClothMorphSim),
	RsVertChanInfo id:19 name:"Mesh-tint (Palette Index)" \
		keywords:#(#MeshTintIndex),
	-- 20, 21, 22: Reserved as Working Channels
	RsVertChanInfo id:23 name:"Steep Terrain Override" \
		keywords:#(#SteepOverride) defaultColour:(Color 127 127 127),
	RsVertChanInfo id:25 name:"Backup terrain UVs (Channel 1)" \
		keywords:#(#TerrainBackup1),
	RsVertChanInfo id:26 name:"Backup terrain UVs (Channel 2)" \
		keywords:#(#TerrainBackup2),
	RsVertChanInfo id:27 name:"Backup terrain UVs (Channel 3)" \
		keywords:#(#TerrainBackup3),
	RsVertChanInfo id:30 name:"AO Bake Overlay" \
		keywords:#(#AOBakeOverlay),
	RsVertChanInfo id:31 name:"Procedural Paint Data" \
		keywords:#(#ProcPaintData)
)

-- These channels will be preserved by default for collision meshes:
global RsNamedCollVertChannels = 
#(
	RsVertChanInfo id:10 name:"Second Surface" keywords:#(#SecondSurface),
	RsVertChanInfo id:11 name:"Procedural-Object Tint" keywords:#(#ProcTint),
	RsVertChanInfo id:12 name:"Procedural-Object Scale" keywords:#(#ProcScale),
	RsVertChanInfo id:13 name:"Procedural-Object Density " keywords:#(#ProcDensity)
)

-- Build keyword-lookup dictionary from channel-lists:
global RsChanLookupDict = (DotnetObject "Collections.Hashtable")
for chanIdx = 1 to RsNamedMeshVertChannels.count do 
(
	local chanItem = RsNamedMeshVertChannels[chanIdx]
	
	-- Add channel-number lookup-key:
	RsChanLookupDict.Add chanItem.id chanIdx
	
	-- Add keyword lookup-keys:
	for keyword in chanItem.keywords do 
	(
		keyword = ToLower (keyword as String)
		RsChanLookupDict.Add keyword chanIdx
	)
)

-- Gets channel info by keyword or channel-number:
fn RsGetChannelInfo key = 
(
	if (not IsKindOf key Number) do 
	(
		key = ToLower (key as String)
	)
	
	local chanIdx = RsChanLookupDict.Item key
	local chanInfo = Undefined
	if (chanIdx != Undefined) do 
	(
		chanInfo = RsNamedMeshVertChannels[chanIdx]
	)
	return chanInfo
)

-- Returns channel-id corresponding to given keyword:
fn RsGetChanByName keyword = 
(
	-- Return numbers back out again:
	if (IsKindOf chanName Number) do return keyword
	
	local chanInfo = (RsGetChannelInfo keyword)
	local chanNum = Undefined
	if (chanInfo != Undefined) do 
	(
		chanNum = chanInfo.id
	)
	return chanNum
)

-- Returns default colour to be applied to newly-activated vertex-colour channels:
fn RsGetDefaultChannelColour chan = 
(
	local thisClr = White
	
	local chanInfo = (RsGetChannelInfo chan)
	if (chanInfo != Undefined) do 
	(
		thisClr = chanInfo.defaultColour
	)
	
	return thisClr
)

-- Show a particular vertex-colour channel on a set of objects:
fn RsShowObjVertChannel chan updateListSel:True objs:(GetCurrentSelection()) =  
(
	if (chan == undefined) do return False
	
	-- (-3) is used to denote 'None' channel:
	local resetChans = (chan < -2)
	
	-- Only bother touching valid objects:
	objs = for obj in objs where (IsKindOf obj GeometryClass) collect obj
	
	case chan of 
	(
		(-4):() -- object color
		(-3):() -- material color
		(-2):(objs.vertexColorType = #alpha)
		(-1):(objs.vertexColorType = #illum)
		(0):(objs.vertexColorType = #color)
		Default:
		(
			objs.vertexColorType = #map_channel
			objs.vertexColorMapChannel = chan
		)
	)

	-- Set to Object Shaded mode to show textures/colours:
	displayColor.shaded = if (chan == -3) then #material else #object
	
	-- Turn vertexcolours off/on to force them to update:
	objs.showVertexColors = False
	if (not resetChans) do 
	(
		objs.showVertexColors = True
	)
	
	-- Update the Vertex Colour Toolkit to show the selected-channel's item:
	if updateListSel and (::RsVertClrToolCommonRoll != undefined) and RsVertClrToolCommonRoll.open do 
	(
		RsVertClrToolCommonRoll.SetChanControls chan:chan
	)
	
	return OK
)

-- Creates a temporary object for making vertex-colour edits.
-- (Removes existing temp-objects)
fn RsVertClr_makeTempObj obj copyChan: = 
(
	local tempObjName = "TEMP_VertChanTool"
	delete (getNodeByName tempObjName all:true)
	
	local tempCopy
	local objOp = RsMeshPolyOp obj
	
	-- Allow for non-editable objects that have meshes:
	if (objOp == undefined) and (isproperty obj #mesh) do 
	(
		objOp = meshOp
	)
	
	local converter = case objOp of 
	(
		polyOp:convertToPoly
		meshOp:convertToMesh
		default:undefined
	)
	
	if (converter != undefined) do 
	(
		-- Make instance-copy, to ensure that modifiers are copied correctly:
		local newNodes
		maxOps.CloneNodes #(obj) cloneType:#instance newNodes:&newNodes
		
		-- Collapse new instance to mesh/poly:
		tempCopy = newNodes[1]
		converter tempCopy
		tempCopy.name = tempObjName
		
		-- Make sure that temp object has requisite map-channel:
		if (copyChan != unsupplied) do 
		(
			-- Convert to array, unless it already is one:
			if (isKindOf CopyChan Number) do 
			(
				CopyChan = #(CopyChan)
			)
			
			-- Activate channels:
			for ThisChan in CopyChan do 
			(
				if not (objOp.getMapSupport tempCopy ThisChan) do 
				(
					objOp.setFaceColor tempCopy ThisChan #all black
				)
			)
		)
		
		-- Stop copy from exporting, if it still exists after its instigating function fails:
		setAttr tempCopy (getAttrIndex "Gta Object" "Dont Export") true
		setAttr tempCopy (getAttrIndex "Gta Object" "Dont Add To IPL") true
	)
	
	return tempCopy
)

-- Applies vertex-channel data to obj from tempObj, with a named UVW-paste modifier.
-- Existing paste-modifiers for that channel are removed, unless their name matches those in 'ignoreExistingMods' list.
fn RsVertClr_applyTempData tempObj obj Chans ModName: ignoreExistingMods:#() = 
(
	-- Convert channels/names to arrays, to allow multiple channel-edits at once:
	if (not isKindOf Chans Array) do 
	(
		Chans = #(Chans)
	)
	if (not isKindOf ModName Array) do 
	(
		ModName = #(ModName)
	)
	
	local Pasted = False
	
	for ChanIdx = 1 to Chans.Count do 
	(
		local RetVal = #()
		
		local Chan = Chans[ChanIdx]
		local ChanModName = ModName[ChanIdx]
		
		-- Generate default modifier-name for channel:
		if (not isKindOf ChanModName String) do 
		(
			ChanModName = ("VertClrEdit [channel " + (Chan as string) + "]")
		)
		
		-- Remove this modName from non-delete list, as we presumably want to replace it:
		local ignoreModNum = (findItem ignoreExistingMods ChanModName)
		if (ignoreModNum != 0) do 
		(
			deleteItem ignoreExistingMods ignoreModNum
		)	
	
		local objOp = RsMeshPolyOp tempObj
	
		-- Only continue if TempObj has data on this channel:
		if (objOp.getMapSupport tempObj chan) do 
		(
			Pasted = True
			
			-- Remove existing UV-pastes for this channel:
			local removeMods = #()
			for thisMod in obj.modifiers where (isKindOf thisMod UVW_Mapping_Paste) and (thisMod.mapId == chan) do 
			(
				-- Don't remove if name matches any string/wildcard on ignore-list:
				local allowRemove = true
				for item in ignoreExistingMods while allowRemove do 
				(
					allowRemove = not (matchPattern thisMod.name pattern:item)
				)
				
				if allowRemove do 
				(
					append removeMods thisMod
				)
			)
			
			for thisMod in removeMods do 
			(
				--format "deleteModifier: %\n" (thisMod as string)
				deleteModifier obj thisMod
			)	
			
			local oldMods = for thisMod in obj.modifiers where (isKindOf thisMod UVW_Mapping_Paste) collect thisMod
			
			-- Transfer data from temp-object:
			ChannelInfo.CopyChannel tempObj 3 chan
			ChannelInfo.PasteChannel obj 3 chan
			
			-- Find the new modifier:
			local pasteUVs
			for thisMod in obj.modifiers where (isKindOf thisMod UVW_Mapping_Paste) while (pasteUVs == undefined) do 
			(
				if (findItem oldMods thisMod == 0) do 
				(
					pasteUvs = thisMod
				)
			)

			-- Set paste-modifier's name/id:
			pasteUVs.name = ChanModName
			pasteUVs.mapId = Chan
		)
	)
	
	-- Delete the temp object:
	with undo off 
	(
		Delete TempObj
	)
	
	-- Make sure that modifier-names update on-screen, and we're returned to our selection-panel:
	if Pasted do 
	(
		local currMod = modPanel.getCurrentObject()
		if (currMod != undefined) do 
		(
			modPanel.setCurrentObject currMod node:obj ui:true
		)
	)
	
	return RetVal
)

-- RsMatchPositions:
--	Finds fromPoint index matching each toPoint (within "accuracy" arg's range)
--		(or closest fromPoint if "findNearest" is True)
--	Returns False if progress is cancelled
--	If ignoreSame is set, it won't match points to the same index (used if matching point-list against self)
fn RsMatchPositions fromPoints toPoints showProgress:True findNearest:True accuracy:0.001 ignoreSame:False progressVal: progressTotal: localitySizes:#(100.0, 20.0, 5.0, 1.0) = 
(
	-- False if progressbar is being run by calling-function:
	local localProgress = showProgress and (progressTotal == unsupplied)
	
	if localProgress do 
	(
		progressStart "Matching points:"
		progressUpdate 100.0
		progressUpdate 0.0
	)
	
	pushPrompt "Position-matcher: Building search-localities"
		
	local timeStart = timeStamp()
	local success = True
	
	-- Search will range over these cell-scales:
	local localityCount = localitySizes.count
	
	-- Function used to sort/search locality-lists:
	fn hashListSorter v1 v2 = (v1.Hash - v2.Hash)
	
	local FromPointsCount = FromPoints.Count
	
	-- Data-node for building locality-search tree:
	struct SearchNode 
	(
		Hash = 0, SearchNodes = #(), VertNums = #{}, 
		
		fn Dispose = 
		(
			for ThisNode in SearchNodes do 
			(
				ThisNode.Dispose()
			)
			
			SearchNodes.Count = 0
			VertNums.Count = 0
		),
		
		fn InitRoot VertCount = 
		(
			VertNums.Count = VertCount
			VertNums = (-VertNums)
		)
	)
	
	-- Generate root of source-mesh search-tree:
	local SearchRoot = SearchNode()
	SearchRoot.InitRoot FromPointsCount
	
	-- Used as search-key for bsearch:
	local TheSearchNode = SearchNode()
	
	-- Add points to locality-search tree:
	for pntIdx = 1 to FromPointsCount do 
	(
		-- Get point:
		local pnt = fromPoints[pntIdx]
		
		-- Get first-level list of search-localities:
		local searchList = SearchRoot.SearchNodes --searchRoot[2]
		
		-- Put positions into a sorted search-tree, branching by locality:
		for localityIdx = 1 to localityCount do 
		(
			-- Generate hash-value for this point, for this locality-level:
			local LocalitySize = LocalitySizes[LocalityIdx]
			TheSearchNode.Hash = (GetHashValue [integer (pnt.X / LocalitySize), integer (pnt.Y / LocalitySize), integer (pnt.Z / LocalitySize)] 1)
			
			-- Find matching locality-node using Bsearch:
			local LocalityNode = bsearch TheSearchNode searchList hashListSorter
			
			-- Add locality to list, if new:
			if (LocalityNode == undefined) do 
			(
				LocalityNode = (SearchNode Hash:TheSearchNode.Hash)
				append searchList LocalityNode
				
				-- Re-sort searchList, to allow bsearch to work:
				qsort searchList hashListSorter
			)
			
			-- Store point-index to this locality-node's bitarray:
			LocalityNode.VertNums[pntIdx] = True
			
			-- Get this locality's search-list for next loop-iteration:
			searchList = LocalityNode.SearchNodes --[2]
		)
	)
	
	popPrompt()
	pushPrompt "Position-matcher: Searching for matches"
	
	-- Build list of unit-offsets (positions around [0,0,0])
	local offsets = #([0,0,0])
	for x = -1 to 1 do 
	(
		for y = -1 to 1 do 
		(
			for z = -1 to 1 do 
			(
				if [x,y,z] != [0,0,0] do 
				(					
					append offsets [x,y,z]
				)
			)
		)
	)
	local multOffsets = for size in localitySizes collect 
	(
		for offset in offsets collect (size * offset)
	)
	
	if (progressTotal == unsupplied) do 
	(
		progressVal = 0
	)
	if (progressTotal == unsupplied) do 
	(
		progressTotal = toPoints.count		
	)
	
	local matches = for findVertNum = 1 to toPoints.count while (not showProgress) or (success = progressUpdate (100.0 * (progressVal += 1) / progressTotal)) collect 
	(
		local FindPos = ToPoints[findVertNum]
		local BestLocality = searchRoot
		
		-- Search through localities-tree to find locality that contains  this point (if any)
		local LocalityFound = True
		for localityIdx = 1 to localityCount while LocalityFound do 
		(
			local localitySize = localitySizes[localityIdx]
			LocalityFound = False
			
			-- Search for hash-match for position's search-cell, or adjacent ones:
			for offset in multOffsets[localityIdx] while (not LocalityFound) do 
			(
				local HashPos = (findPos + offset) / LocalitySize
				TheSearchNode.Hash = (GetHashValue [integer HashPos.X, integer HashPos.Y, integer HashPos.Z] 1)
				
				-- Search BestLocality's list for item with this cell-hash:
				local FoundNode = bsearch TheSearchNode BestLocality.SearchNodes hashListSorter
				
				if (FoundNode != undefined) do 
				(
					BestLocality = FoundNode
					LocalityFound = True
				)
			)
		)
		
		-- Look for the closest point in matching locality:
		local MinDist, ClosestVertNum
		local First = True
		for TestVertNum in BestLocality.VertNums do 
		(
			if not (ignoreSame and (testVertNum == findVertNum)) do 
			(
				local ThisDist = distance findPos fromPoints[testVertNum]
				
				if First or (ThisDist < MinDist) do 
				(
					ClosestVertNum = TestVertNum
					MinDist = ThisDist
					First = False
				)
			)
		)
		
		-- Set to undefined if closest vert wasn't close enough:
		if (ClosestVertNum != undefined) and (not findNearest) and (minDist > accuracy) do 
		(
			ClosestVertNum = undefined
		)
		
		-- Collect index of vert closest to search-position:
		ClosestVertNum
	)
	
	popPrompt()
	
	if localProgress do 
	(
		progressEnd()
	)
	
	-- Dispose of locality-search data:
	SearchRoot.Dispose()
	
	/*
		if success then 
		(
			format "Mesh-matching took %s\n" ((timeStamp() - timeStart) / 1000.0)
		)
		else 
		(
			format "Mesh-matching cancelled!\n"
		)
	*/	
	
	if success then (return matches) else (return False)
)


-- RsWeldMapBorderVerts:
--	Threshold-welds object's mapping-verts on a given channel.
--	If 'Verts' is supplied, welding will be limited to those geometry-verts.
--	If 'IsMapChan' is True, we'll use 2D vert-comparisons instead of 3D.
fn RsWeldMapBorderVerts obj chan isMapChan:False verts: threshold:0.001 quiet:False = 
(
	-- Abort if empty vert-list was passed in:
	local WithVertSel = (isKindOf Verts BitArray)
	if WithVertSel and (Verts.NumberSet == 0) do return 0
	
	local BaseObj = if (isValidNode Obj) then (Obj.BaseObject) else Obj
	local ObjOp = RsMeshPolyOp BaseObj
	if (ObjOp == MeshOp) do 
	(
		BaseObj = Obj.Mesh
	)
	
	-- Abort if channel isn't activated for this object:
	if (not objOp.GetMapSupport baseObj Chan) do return 0
	
	-- Abort if object has no faces:
	local facesCount = (objOp.GetNumFaces baseObj)
	if (FacesCount == 0) do return 0
	
	local VertsCount = (ObjOp.GetNumVerts BaseObj)
	
	if (not quiet) do 
	(
		PushPrompt ("Welding adjacent " + (if IsMapChan then "Mapping" else "Colour") + " verts...")
	)
	
	-- Get mesh/poly-appropriate functions:
	local ObjGetFaceVerts = (RsGetFaceFunc BaseObj)
	local ObjGetMapFaceVerts = (RsGetMapFaceFunc BaseObj)
	local ObjSetMapFace = (RsSetMapFaceFunc BaseObj)
	local ObjGetMapVert = (ObjOp.GetMapVert)
	
	local GeomMapVerts = for n = 1 to VertsCount collect undefined
	local GeomMapPos = for n = 1 to VertsCount collect (if IsMapChan then #([0,0]) else #([0,0,0]))
	
	local ChangeCount = 0
	
	for FaceNum = 1 to FacesCount do with undo off
	(
		local GeomFaceVerts = ObjGetFaceVerts BaseObj FaceNum
		local MapFaceVerts = ObjGetMapFaceVerts BaseObj Chan FaceNum
		
		local Changed = False
		
		for VertIdx = 1 to GeomFaceVerts.Count do 
		(
			local GeomVert = GeomFaceVerts[VertIdx]
			local MapVert = MapFaceVerts[VertIdx]
			
			-- Get stored mapvert/map-position for this geometry-vert:
			local ArrayValList = GeomMapVerts[GeomVert]
			local ArrayPosList = GeomMapPos[GeomVert]
			
			case of 
			(
				-- If this is first time this geometry-vert has been processed:
				(ArrayValList == undefined):
				(
					-- Store map-vert in new array:
					GeomMapVerts[GeomVert] = #(MapVert)
					
					-- Store map-position:
					local ThisPos = (ObjGetMapVert BaseObj Chan MapVert)
					
					if IsMapChan then 
					(
						local ArrayPos = ArrayPosList[1]
						ArrayPos.X = ThisPos.X
						ArrayPos.Y = ThisPos.Y
					)
					else 
					(
						ArrayPosList[1] = ThisPos
					)
				)
				
				Default:
				(
					-- If this map-vert wasn't found on geom-vert's accepted-list, see if any are close enough to weld:
					if ((FindItem ArrayValList MapVert) == 0) do 
					(
						local ThisPos = (ObjGetMapVert BaseObj Chan MapVert)
						
						if IsMapChan do 
						(
							ThisPos = [ThisPos.X, ThisPos.Y]
						)
						
						-- Are any of the other mapverts for this geometry-vert close enough for a weld?
						local MatchVert = undefined
						for n = 1 to ArrayValList.Count while (MatchVert == undefined) do 
						(
							if ((Distance ArrayPosList[n] ThisPos) <= Threshold) do 
							(
								MatchVert = ArrayValList[n]
							)
						)
						
						if (MatchVert != undefined) then 
						(
							-- Weld map-vert to previously-recorded vert if close enough:
							MapFaceVerts[VertIdx] = MatchVert
							Changed = True
						)
						else 
						(
							-- Add new distant position to geometry-vert's weld-targets list:
							append ArrayValList MapVert
							append ArrayPosList ThisPos
						)
					)
				)
			)
			
			-- Change face to use different mapverts:
			if Changed do 
			(
				ObjSetMapFace BaseObj Chan FaceNum MapFaceVerts
				ChangeCount += 1
			)
		)
		
		geomFaceVerts.count = 0
		mapFaceVerts.count = 0
	)
	
	for item in geomMapVerts where (item != Undefined) do (item.count = 0)
	for item in geomMapPos where (item != Undefined) do (item.count = 0)
	geomMapVerts.count = 0
	geomMapPos.count = 0
	
	if (not quiet) do 
	(
		PopPrompt()
	)
	
	return ChangeCount
)

-- Some processes (such as Simplygon) can weld mapping-verts for different geometry-verts into one, which can play havoc with our functions.
-- This function finds such meshes (returns True) and splits up the faces of any it finds.
fn RsHasCompressedVertChan obj chan fix:False = 
(
	local objOp = RsMeshPolyOp obj
	
	-- Abort if channel isn't activated for this object:
	if (not objOp.GetMapSupport Obj Chan) do return False
	
	pushPrompt ("Checking for compressed UVs... (channel " + (chan as string) + ")")
	
	if (isKindOf Obj Editable_mesh) do 
	(
		Obj = Obj.Mesh
	)
	
	local objGetFace = (RsGetFaceFunc obj)
	local objGetMapFace = (RsGetMapFaceFunc obj)
	
	local faceCount = (objOp.GetNumFaces obj)
	local vertCount = (objOp.getNumVerts obj)
	local mapVertCount = (objOp.getNumMapVerts obj chan)
	
	-- Find mapping-verts that are used by multiple geometry-verts:
	local MapGeomVertsFound = #()
	MapGeomVertsFound.Count = VertCount
	
	local SharedFound = False
	local FaceVertTotalCount = 0
	
	for FaceNum = 1 to FaceCount do 
	(
		-- Get geometry/map face-verts:
		local faceGeomVerts = (objGetFace obj faceNum)
		local faceMapVerts = (objGetMapFace obj chan faceNum)
		
		-- Keep a running total of how many verts a non-welded fixed-version of mesh will require:
		FaceVertTotalCount += FaceGeomVerts.Count
		
		-- Process each of face's geom/map verts:
		for vertIdx = 1 to FaceGeomVerts.Count while (not SharedFound) do 
		(
			local GeomVert = FaceGeomVerts[vertIdx]
			local MapVert = FaceMapVerts[vertIdx]
			
			-- Has this mapping-vert already been found for another geometry-vert?
			local PrevGeomVert = MapGeomVertsFound[MapVert]
			case of 
			(
				(PrevGeomVert == undefined):
				(
					MapGeomVertsFound[MapVert] = GeomVert
				)
				(PrevGeomVert != GeomVert):
				(
					SharedFound = True
				)
			)
		)
	)
	
	mapGeomVertsFound.count = 0
	
	-- Separate out all verts, so none are welded:
	if (SharedFound and Fix) do with undo off
	(
		ReplacePrompt ("Compressed UVs found!  Fixing... (channel " + (chan as string) + ")")
		
		-- Pre-get functions that used to process verts, to speed up lookup:
		local ObjGetMapVert = (ObjOp.GetMapVert)
		local ObjSetMapVert = (ObjOp.SetMapVert)
		local ObjSetMapFace = (RsSetMapFaceFunc Obj)
		
		-- Collect colours from current channel's verts:
		local mapVertColours = for vertNum = 1 to mapVertCount collect 
		(
			ObjGetMapVert obj chan vertNum
		)
		
		-- Set vert-count so that each face can have its own separate verts:
		objOp.setNumMapVerts obj chan faceVertTotalCount keep:False
		
		local nextStartVert = 1
		
		-- Reapply colour-data to affected faces:
		for FaceNum = 1 to FaceCount do 
		(
			local oldFaceVerts = (objGetMapFace obj chan faceNum)
			local oldFaceClrs = for vertNum in oldFaceVerts collect mapVertColours[vertNum]
			
			-- Choose next set of verts to give to face:
			local faceVertCount = oldFaceVerts.count
			local newFaceVerts = (for vertNum = nextStartVert to (nextStartVert + faceVertCount - 1) collect vertNum)
			nextStartVert += faceVertCount
			
			-- Give face its new verts:
			ObjSetMapFace obj chan faceNum newFaceVerts
			
			-- Set new verts to use original-verts' colours:
			for vertIdx = 1 to oldFaceVerts.count do 
			(
				ObjSetMapVert obj chan newFaceVerts[vertIdx] oldFaceClrs[vertIdx]
			)
		)
		
		mapVertColours.count = 0
		
		-- Re-weld edges:
		RsWeldMapBorderVerts Obj Chan Threshold:0.001
	)
	
	PopPrompt()

	return sharedFound
)

-- Copies vert-colours for matching verts from source-object to destination-object:
fn RsCopyVertColours srcObj dstObj matchChannel:0 = 
(
	-- Find suitable commands for working with each object:
	local dstObjOp = RsMeshPolyOp dstObj
	local srcObjOp = RsMeshPolyOp srcObj
	local dstObjGetFace = RsGetFaceFunc dstObj
	local srcObjGetFace = RsGetFaceFunc srcObj
	local dstObjGetMapFace = RsGetMapFaceFunc dstObj
	local srcObjGetMapFace = RsGetMapFaceFunc srcObj
	
	-- Abort if source-object doesn't support the requested channel:
	if not (srcObjOp.getMapSupport srcObj matchChannel) do 
	(
		return false
	)

	-- Find matching verts for dstObj in srcObj:
	local dstPoints = for n = 1 to (dstObjOp.getNumVerts dstObj) collect (dstObjOp.getVert dstObj n)
	local srcPoints = for n = 1 to (srcObjOp.getNumVerts srcObj) collect (srcObjOp.getVert srcObj n)
	
	-- Set up search-locality-sizes - 'RsMatchPositions' uses these to speed up its position-matching process:
	local LocalitySizes = #()
	(
		-- Find size of box encompassing srcPoints:
		local MinPos, MaxPos
		RsGetBBox SrcPoints &MinPos &MaxPos
		
		-- Collect decreasing locality-sizes - this allows us to chop area up into quickly-searchable sections:
		local LocalitySize = (distance MinPos MaxPos)		
		LocalitySizes = for n = 1 to 4 collect (LocalitySize /= 4)
	)
	
	local matches = RsMatchPositions srcPoints dstPoints findNearest:False accuracy:0.01 LocalitySizes:LocalitySizes
	
	-- Abort if matching was cancelled...
	if (matches == False) do return false
	
	pushPrompt "Finding matched edges..."
	
	-- Make list of verts with matching versions on the other object:
	local dstMatchVertNums = for n = 1 to matches.count where (matches[n] != undefined) collect n
	local srcMatchVertNums = for n = 1 to matches.count where (matches[n] != undefined) collect matches[n]
	dstMatchVertNums = dstMatchVertNums as bitarray
	srcMatchVertNums = srcMatchVertNums as bitarray
	
	-- Get faces with matching verts:
	local dstMatchVertFaces = dstObjOp.getFacesUsingVert dstObj dstMatchVertNums
	local srcMatchVertFaces = srcObjOp.getFacesUsingVert srcObj srcMatchVertNums
	
	-- Get object edges:
	local srcMatchedEdges = (RsGetMeshEdges srcObj)
	
	-- Find edges on srcObj that have been fully matched:
	local srcNonEdgeMatchedVerts = (copy srcMatchVertNums)
	
	-- Collect edges that have matched verts:
	for n = 1 to srcMatchedEdges.Count do 
	(
		local ThisEdge = srcMatchedEdges[n]
		
		if (srcMatchVertNums[ThisEdge[1]] and srcMatchVertNums[ThisEdge[2]]) then 
		(
			-- Take note of verts that have matched edges:
			for EdgeVert in ThisEdge do 
			(
				srcNonEdgeMatchedVerts[EdgeVert] = False
			)
			
			srcMatchedEdges[n] = (ThisEdge as String)
		)
		else 
		(
			-- Blank non-matched edge:
			srcMatchedEdges[n] = undefined
		)
	)
	
	-- Sort edges alphabetically, and add indices:
	srcMatchedEdges = for Item in srcMatchedEdges where (Item != undefined) collect Item
	qsort srcMatchedEdges StriCmp
	srcMatchedEdges = for n = 1 to srcMatchedEdges.Count collect (DataPair Str:srcMatchedEdges[n] Idx:n)
	
	-- Function for bsearching:
	fn EdgeFinder v1 v2 = 
	(
		StriCmp v1.Str v2.Str
	)
	local FinderVal = (DataPair Str:"" Idx:0)

	popPrompt()
	pushPrompt "Getting source-colours..."
	
	-- Collect source-colour data for matching verts and edges:
	local srcEdgeColours = for n = 1 to srcMatchedEdges.Count collect 0
	local srcVertColours = for n = 1 to srcPoints.count collect [0,0,0]
	
	-- Struct generates/returns reusable lists of per-edge vert-lists:
	--	e.g. #( #(1,2), #(2,3), #(3,1) )
	struct EdgeVertIdxLists_Def 
	(
		Lists = #(),
		
		fn GetList EdgeCount = 
		(
			local ThisList = Lists[EdgeCount]
			
			if (EdgeVertIdxs == undefined) do 
			(
				ThisList = for n = 1 to (EdgeCount - 1) collect #(n, n + 1)
				append ThisList #(EdgeCount, 1)
				
				Lists[EdgeCount] = ThisList
			)
			
			return ThisList
		)
	)
	local EdgeVertIdxLists = EdgeVertIdxLists_Def()
	
	-- Get colour-data from source-object:
	for faceNum in srcMatchVertFaces do 
	(
		local faceVerts = srcObjGetFace srcObj faceNum
		local faceMapVerts = srcObjGetMapFace srcObj matchChannel faceNum
		local faceVertCount = faceVerts.count
		
		-- Collect matchedness of face's verts :
		local matchedFaceVerts = for vertNum in faceVerts collect srcMatchVertNums[vertNum]
		
		-- Get vert-index list each of face's edges - reused for every faces with this number of edges:
		local EdgeVertIdxs = EdgeVertIdxLists.GetList faceVertCount
		
		-- Get colour-data for matched edges:
		for edgeNum = 1 to edgeVertIdxs.count do 
		(
			local vertIdxs = edgeVertIdxs[edgeNum]

			if (matchedFaceVerts[vertIdxs[1]] and matchedFaceVerts[vertIdxs[2]]) do 
			(
				local FindEdge = for vertIdx in vertIdxs collect faceVerts[vertIdx]
				FinderVal.Str = (FindEdge as string)
				local matchedEdge = bsearch FinderVal srcMatchedEdges EdgeFinder
				
				if (matchedEdge != undefined) do 
				(
					local thisEdgeCols = for vertIdx = 1 to 2 collect 
					(
						local edgeVert = findEdge[vertIdx]
						
						local faceVertIdx = edgeNum + vertIdx - 1
						if (faceVertIdx > faceVertCount) do (faceVertIdx = 1)

						local mapVert = faceMapVerts[faceVertIdx]
						
						-- Matched-edge colours will always overwrite existing value:
						srcVertColours[edgeVert] = (srcObjOp.getMapVert srcObj matchChannel mapVert)
					)
					
					-- Get index from found array:
					local matchedEdgeNum = matchedEdge.Idx
					srcEdgeColours[matchedEdgeNum] = thisEdgeCols
				)
			)
		)
		
		-- Get colours of matched non-edge verts:
		for vertIdx = 1 to faceVerts.count do 
		(
			local vertNum = faceVerts[vertIdx]
			
			-- Only overwrite array-value if not found on another face yet:
			if srcNonEdgeMatchedVerts[vertNum] and (srcVertColours[vertNum] == undefined) do 
			(
				srcVertColours[vertNum] = srcObjOp.getMapVert srcObj matchChannel faceMapVerts[vertIdx]
			)
		)
	)
	
	PopPrompt()
	PushPrompt "Applying colours..."
	
	-- Apply colour-data to destination-object:
	dstObjOp.setMapSupport dstObj matchChannel true	
	for faceNum in dstMatchVertFaces do 
	(
		local faceVerts = dstObjGetFace dstObj faceNum
		local faceMapVerts = dstObjGetMapFace dstObj matchChannel faceNum
		local faceVertCount = faceVerts.count
		
		-- Verts on face that are going to be replaced:
		local matchedFaceVerts = for vertNum in faceVerts collect dstMatchVertNums[vertNum]

		local doneVerts = #{}
		doneVerts.count = faceVertCount
		
		-- Get existing non-matched colours, don't bother getting matched ones here:
		local faceCols = for vertIdx = 1 to faceMapVerts.count collect 
		(
			if matchedFaceVerts[vertIdx] then [0,0,0] else 
			(
				dstObjOp.getMapVert dstObj matchChannel faceMapVerts[vertIdx]
			)
		)
		
		-- Collect matched mesh-edges used by face:
		local EdgeVertIdxs = EdgeVertIdxLists.GetList faceVertCount
		
		-- Get colour-data for matched edges:
		for edgeNum = 1 to edgeVertIdxs.count do 
		(
			local vertIdxs = edgeVertIdxs[edgeNum]
			
			if (matchedFaceVerts[vertIdxs[1]] and matchedFaceVerts[vertIdxs[2]]) do 
			(
				-- Look for inverted edge in other-object's edge-list:
				local inverseEdge = #(faceVerts[vertIdxs[2]], faceVerts[vertIdxs[1]])
				FinderVal.Str = (for vertNum in inverseEdge collect matches[vertNum]) as string
				
				-- Find matching edge in list:
				local matchedEdge = bsearch FinderVal srcMatchedEdges EdgeFinder
				
				if (matchedEdge != undefined) do 
				(
					-- Get edge-index from array:
					local matchedEdgeNum = matchedEdge.Idx
					
					local thatEdgeColours = srcEdgeColours[matchedEdgeNum]
					local thisEdgeColours = #(thatEdgeColours[2], thatEdgeColours[1])
					
					-- Copy found edge-colour values over to new colour-list:
					for vertIdx = 1 to 2 do 
					(
						local faceVertIdx = edgeNum + vertIdx - 1
						if (faceVertIdx > faceVertCount) do (faceVertIdx = 1)
						
						faceCols[faceVertIdx] = thisEdgeColours[vertIdx]
						doneVerts[faceVertIdx] = True
					)
				)
			)
		)
		
		-- Now set colours for verts that weren't on matched edgesmatched non-edge verts:
		for vertIdx = 1 to faceMapVerts.count where matchedFaceVerts[vertIdx] and (not doneVerts[vertIdx]) do 
		(
			local objVert = faceVerts[vertIdx]
			local matchedVert = matches[objVert]
			
			faceCols[vertIdx] = srcVertColours[matchedVert]
		)

		-- Seperate face off, unwelding its verts:
		dstObjOp.SetFaceColor dstObj matchChannel #(faceNum) black
		
		-- Update stored map-vert nums:
		faceMapVerts = (dstObjGetMapFace dstObj matchChannel faceNum)

		-- Restore/set vert-colours:
		for vertIdx = 1 to faceMapVerts.count do 
		(
			dstObjOp.setMapVert dstObj matchChannel faceMapVerts[vertIdx] faceCols[vertIdx]
		)
	)
	PopPrompt()
	
	-- Update onscreen colours:
	case dstObjOp of 
	(
		polyOp:(polyOp.collapseDeadStructs dstObj)
		meshOp:(update dstObj)
	)
	
	OK
)

-- Copy face-colours (meshTint by default) from srcObj to dstObj
fn RsCopyFaceColours srcObj dstObj showProgress:True chan:gRsMeshTintFuncs.tintChannel = 
(
	local srcObjOp = RsMeshPolyOp srcObj
	local dstObjOp = RsMeshPolyOp dstObj
	
	-- If source-object doesn't support the requested channel, just set destination-object's channel to white:
	if not (srcObjOp.getMapSupport srcObj chan) do 
	(
		dstObjOp.setFaceColor dstObj chan #all white
		return True
	)
	
	local srcInvXform = inverse (srcObj.objectTransform)
	local dstInvXform = inverse (dstObj.objectTransform)
	
	-- Collect face-centres:
	local srcFacePosList = for faceNum = 1 to (srcObjOp.GetNumFaces srcObj) collect ((srcObjOp.getFaceCenter srcObj faceNum) * srcInvXform)
	local dstFacePosList = for faceNum = 1 to (dstObjOp.GetNumFaces dstObj) collect ((dstObjOp.getFaceCenter dstObj faceNum) * dstInvXform)
	
	local matches = RsMatchPositions dstFacePosList srcFacePosList findNearest:True showProgress:showProgress
	if (matches == False) do return False
	
	-- Do all the destination-faces have face-matches?
	local matchedDstFaceNums = (matches as bitArray)
	matchedDstFaceNums.count = dstFacePosList.count
	local unmatchedDstFaceNums = ((-matchedDstFaceNums) as array)
	
	local altDstFaces = #()
	
	-- If not, match them against the closest faces that have been matched:
	if (unmatchedDstFaceNums.count != 0) do 
	(
		matchedDstFaceNums = (matchedDstFaceNums as array)
		
		local matchedDstFacePosList = for faceNum in matchedDstFaceNums collect dstFacePosList[faceNum]
		local unmatchedDstFacePosList = for faceNum in unmatchedDstFaceNums collect dstFacePosList[faceNum]
		
		local altMatches = RsMatchPositions matchedDstFacePosList unmatchedDstFacePosList findNearest:True showProgress:showProgress
		if (altMatches == False) do return False
		
		for unmatchedFaceIdx = 1 to unmatchedDstFacePosList.count do 
		(
			altDstFaces[unmatchedDstFaceNums[unmatchedFaceIdx]] = matches[1]
		)
	)
	
	local clrPalette = #()
	local dstClrs = for faceNum = 1 to dstFacePosList.count collect #()
	
	-- Get source-colours, and add them to dstClrs list:
	for faceNum = 1 to srcFacePosList.count do  
	(	
		local faceVerts = srcObjOp.getMapFace srcObj chan faceNum
		local faceClr = srcObjOp.getMapVert srcObj chan faceVerts[1]
		
		local clrIdx = findItem clrPalette faceClr
		
		if (clrIdx == 0) do 
		(
			append clrPalette faceClr
			clrIdx = clrPalette.count
		)
		
		local dstFaceClrList = dstClrs[matches[faceNum]]
		
		if (dstFaceClrList.count < clrIdx) do 
		(
			join dstFaceClrList (for n = (dstFaceClrList.count + 1) to clrIdx collect 0)
		)
		
		dstFaceClrList[clrIdx] += 1
	)
	
	-- Find most-used colours for each destination-face:
	local faceClrIdxList = for faceNum = 1 to dstClrs.count collect 
	(
		local faceDstClrs = dstClrs[faceNum]
	
		if (faceDstClrs.count == 0) then 0 else 
		(
			findItem faceDstClrs (aMax faceDstClrs)
		)
	)
	
	-- Collect faces for each palette-entry:
	local clrFaces = for clr in clrPalette collect #{}
	
	for faceNum = 1 to dstClrs.count do 
	(
		local palIdx = faceClrIdxList[faceNum]
		
		-- Deal with destination-faces that weren't the first match-choice for any source-faces:
		if (palIdx == 0) do 
		(
			palIdx = faceClrIdxList[altDstFaces[faceNum]]
		)
		
		clrFaces[palIdx][faceNum] = True
	)
	
	-- Apply found colours to destination faces:
	(
		for clrIdx = 1 to clrPalette.count do 
		(
			if (clrFaces[clrIdx].numberSet != 0) do 
			(
				local palClr = 255 * clrPalette[clrIdx]
				dstObjOp.setFaceColor dstObj chan clrFaces[clrIdx] palClr
			)
		)
	)
	
	return True
)

-- Struct for defining/applying vertex-colour edits:
struct RsVertClrsEditDef 
(
	Chan = 0, 
	Action = #Set, 
	InputVal = [1,1,1], Opacity = 1.0,
	SubChans = #{1,2,3},
	ModName,
	DoWeld = False,
	
	-- #custom Action allows for non-standard function/arguments to be supplied:
	customFunc, customFuncArgs, 
	
	-- Optional function to be run on verts after blending colours:
	postBlendFunc,
	
	-- Allows functions to use geometry-vertex positions as colour-input:
	useVertPosInput = False, 
	
	-- Clamp a point3-value between 0 and 1:
	fn ClampVal Val = 
	(
		for n = 1 to 3 do 
		(
			val[n] = Amax (Amin val[n] 1.0) 0.0
		)
		
		return Val
	),
	
	-- Returns appropriate colour-changing function for this edit's Action:
	fn GetColourFunc = 
	(
		case Action of 
		(
			#custom:
			(
				this.customFunc
			)
			#colourise:
			(
				fn colFunc srcClr inputVal = 
				(
					local editClr = (255.0 * srcClr) as color
					editClr.hue = inputVal.hue
					editClr.saturation = inputVal.saturation
					return ((editClr as point3) / 255.0)
				)
			)
			#hue:
			(
				fn colFunc srcClr inputVal = 
				(
					local editClr = (255.0 * srcClr) as color
					editClr.hue = inputVal.hue
					return ((editClr as point3) / 255.0)
				)
			)
			#saturation :
			(
				fn colFunc srcClr inputVal = 
				(
					local editClr = (255.0 * srcClr) as color
					editClr.saturation = inputVal.saturation
					return ((editClr as point3) / 255.0)
				)
			)
			#luminosity:
			(
				fn colFunc srcClr inputVal = 
				(
					local editClr = (255.0 * srcClr) as color
					editClr.value = inputVal.value
					return ((editClr as point3) / 255.0)
				)
			)
			#multiply:
			(
				fn colFunc srcClr inputVal = 
				(
					srcClr * inputVal
				)
			)
			#screen:
			(
				fn colFunc srcClr inputVal clampVal: = 
				(
					clampVal ([1,1,1] - (([1,1,1] - srcClr) * ([1,1,1] - inputVal)))
				)
			)
			#overlay:
			(
				fn colFunc srcClr inputVal clampVal: = 
				(
					local outVal = copy (clampVal srcClr)
					for c = 1 to 3 do 
					(
						local srcVal = outVal[c]
						
						
						if (srcVal < 0.5) then
						(
							outVal[c] = (2 * srcVal * inputVal[c])
						)
						else
						(
							outVal[c] = (1 - (2 * (1 - srcVal) * (1 - inputVal[c]) ) )
						)
					)
					return outVal
				)
			)		
			#invert:
			(
				fn colFunc srcClr inputVal clampVal: = 
				(
					[1,1,1] - srcClr
				)
			)
			Default:
			(
				-- Pass input-colour back out:
				fn ClrFunc srcClr inputVal = 
				(
					return inputVal
				)
			)
		)
	),
	
	-- Modify an object's vert/face vertex-colours
	--	This isn't undoable for some reason, so is best used with RsVertClr_makeTempObj/RsVertClr_applyTempData
	fn DoEdit Obj SubObjs SubObjType:#Vertex = 
	(		
		-- Do nothing if change is fully transparent/masked:
		if (This.Opacity == 0) or (This.SubChans.NumberSet == 0) do return False
		
		-- Are we applying edits with opacity?
		local hasOpacity = (This.Opacity != 1.0)
		
		-- Are we applying to a subset of rgb-subchannels?
		This.SubChans.Count = 3
		local doSubChans = (This.SubChans.NumberSet != 3)
		
		local hasSoftSelect = (SubObjType == #SoftSelect)
		local SoftSelMapVals = #()
		
		if hasSoftSelect do 
		(
			hasOpacity = True
			
			-- Soft-selection is special-case vertex-selection:
			subObjType = #vertex
		)
		
		if ((hasOpacity or doSubChans) and (action == #set)) or (action == #multiply) or (action == #screen) or (action == #overlay) do 
		(
			if isKindOf inputVal color do 
			(
				inputVal = (inputVal as point3) / 255.0
			)
		)
		
		-- Get Mesh if this is an EditableMesh's baseobject:
		--	(GetFace command doesn't work with that)
		local baseObj = obj
		if (IsKindOf obj Editable_Mesh) and (not IsValidNode obj) do 
		(
			baseObj = obj.mesh
		)
		
		-- Activate mapping-channel, if not active:
		local objOp = (RsMeshPolyOp baseObj)
		if not (objOp.getMapSupport baseObj this.chan) then 
		(
			objOp.SetFaceColor baseObj this.chan #All Black
		)
		else 
		(
			-- Weld object's adjacent verts:
			if This.DoWeld do 
			(
				RsWeldMapBorderVerts baseObj This.Chan
			)
		)
		
		-- Object-selection is special-case version of Face:
		if (subObjType == #Object) do 
		(
			subObjType = #Face
		)
		
		if ((not (hasOpacity or doSubChans)) and (action == #set)) then 
		(
			case subObjType of 
			(
				#face:
				(
					objOp.SetFaceColor baseObj chan subObjs inputVal
				)
				#vertex:
				(
					objOp.SetVertColor baseObj chan subObjs inputVal
				)
			)
		)
		else 
		(
			local objGetMapFace = RsGetMapFaceFunc baseObj
			local objGetMapVert = objOp.getMapVert
			local objSetMapFace = RsSetMapFaceFunc baseObj
			local objSetFaceColor = objOp.SetFaceColor
			local objGetFace = RsGetFaceFunc baseObj
			local objSetMapVert = objOp.setMapVert
			
			-- 'EditMapVerts' will list all map-verts that will be edited by this command,
			-- 'MapVertSrcClrs' lists the original colours of these verts.
			local editMapVerts = #()
			local mapVertSrcClrs = #()
			case of 
			(
				(subObjType == #face):
				(
					local selFaceNums = (subObjs as array)
					
					-- Collect current vertexcolours for selected faces:
					local startMapVertClrs = #()
					startMapVertClrs.count = (objOp.GetNumMapVerts baseObj chan)
					
					-- Get original colours before separating faces off:
					local startFaceMapClrs = for faceNum in selFaceNums collect 
					(
						local faceMapVerts = objGetMapFace baseObj chan faceNum
						
						local faceClrs = for mapVertNum in faceMapVerts collect 
						(
							local vertClr = startMapVertClrs[mapVertNum]
							if (vertClr == undefined) do  
							(
								vertClr = objGetMapVert baseObj chan mapVertNum
								startMapVertClrs[mapVertNum] = vertClr
							)

							vertClr
						)
						
						faceClrs
					)
					
					-- This array is no longer needed:
					startMapVertClrs.count = 0
					
					-- Use Detach to unweld edges of selected faces, unless all faces are selected:
					local faceCount = (objOp.GetNumMapFaces baseObj chan)
					if (selFaceNums.count != faceCount) do 
					(
						-- Detach selected faces, on a temp copy of baseobject:
						local copyBaseObj = if (IsValidNode baseObj) then (Copy baseObj.baseObject) else (Copy baseObj)
						objOp.DetachFaces copyBaseObj selFaceNums
						
						-- Transfer detached mapping-verts/faces over from temp copy:
						local numMapVerts = objOp.GetNumMapVerts copyBaseObj chan
						objOp.SetNumMapVerts baseObj chan numMapVerts keep:False
						for n = 1 to numMapVerts do 
						(
							local vertPos = objGetMapVert copyBaseObj chan n 
							objSetMapVert baseObj chan n vertPos
						)
						for faceNum = 1 to faceCount do 
						(
							local mapFace = objGetMapFace copyBaseObj chan faceNum
							objSetMapFace baseObj chan faceNum mapFace
						)
						
						copyBaseObj = Undefined
					)
					
					-- Set array-sizes base on new vert-count:
					local mapVertCount = 0
					for faceClrs in startFaceMapClrs do 
					(
						mapVertCount += faceClrs.count
					)
					editMapVerts.count = mapVertCount
					mapVertSrcClrs.count = mapVertCount
					
					-- Update mapvert/colour lists to point to new vert-numbers:
					local mapVertIdx = 0
					for faceIdx = 1 to selFaceNums.count do 
					(
						local faceNum = selFaceNums[faceIdx]
						
						local faceMapVerts = objGetMapFace baseObj chan faceNum
						local oldFaceClrs = startFaceMapClrs[faceIdx]
						
						for vertIdx = 1 to faceMapVerts.count do 
						(
							mapVertIdx += 1
							editMapVerts[mapVertIdx] = faceMapVerts[vertIdx]
							mapVertSrcClrs[mapVertIdx] = oldFaceClrs[vertIdx]
						)
					)
					
					startFaceMapClrs.count = 0
					selFaceNums.count = 0
				)
				(subObjType == #vertex):
				(
					local MapVertCount = (objOp.GetNumMapVerts baseObj chan)
					editMapVerts = #{}
					editMapVerts.count = MapVertCount
					mapVertSrcClrs.count = MapVertCount
					
					SoftSelMapVals.Count = MapVertCount
					local SoftSelGeomVals
					
					if (hasSoftSelect) do 
					(
						-- Convert soft-selected 'subObjs' values to bitarray (keeping float-data available too)
						softSelGeomVals = subObjs
						
						subObjs = #{}
						subObjs.Count = softSelGeomVals.Count
						for VertNum = 1 to softSelGeomVals.Count where (softSelGeomVals[VertNum] != 0.0) do 
						(
							subObjs[vertNum] = True
						)
					)
					
					local objGetFace = RsGetFaceFunc baseObj
					local objGetMapFace = RsGetMapFaceFunc baseObj
					
					-- Work out which map-verts correspond to geometry-vert selection:
					local faceCount = objOp.GetNumFaces baseObj
					for faceNum = 1 to faceCount do 
					(
						local faceVerts = objGetFace baseObj faceNum
						local faceMapVerts
						
						for vertIdx = 1 to faceVerts.count do 
						(
							local vertNum = faceVerts[vertIdx]
							
							if subObjs[vertNum] do 
							(
								if (faceMapVerts == undefined) do 
								(
									faceMapVerts = objGetMapFace baseObj chan faceNum
								)
								
								local mapVertNum = faceMapVerts[vertIdx]
								editMapVerts[mapVertNum] = true
								
								-- Collect soft-selection value for this map-vert:
								if (hasSoftSelect) do 
								(
									SoftSelMapVals[mapVertNum] = softSelGeomVals[vertNum]
								)
							)
						)
					)
					
					editMapVerts = (editMapVerts as array)
					mapVertSrcClrs = for mapVertNum in editMapVerts collect 
					(
						objGetMapVert baseObj chan mapVertNum 
					)
					
					SoftSelMapVals = (for Val in SoftSelMapVals where (Val != undefined) collect Val)
				)
			)
			
			-- Do we need to get colour-values based on geometry-verts?
			local usePerGeomVertVals = (this.useVertPosInput) or (this.action == #VertAverage) or (this.action == #Curvature)
			
			local perGeomVertVals = #()
			if usePerGeomVertVals do 
			(
				local faceCount = objOp.GetNumFaces baseObj
				
				-- Build map->geometry vert-lookup array:
				local mapGeomVertLookup = #()
				mapGeomVertLookup.count = objOp.getNumMapVerts baseObj chan
				
				for faceNum = 1 to faceCount do 
				(
					local faceGeomVerts = objGetFace baseObj faceNum
					local faceMapVerts = objGetMapFace baseObj chan faceNum
					for n = 1 to faceMapVerts.count do 
					(
						mapGeomVertLookup[faceMapVerts[n]] = faceGeomVerts[n]
					)
				)
				
				case of 
				(
					-- Get geometry-vertex positions per map-vert:
					(this.useVertPosInput):
					(
						local objGetVert = objOp.GetVert
						perGeomVertVals = for mapVert in editMapVerts collect (objGetVert baseObj mapGeomVertLookup[mapVert])
					)
					
					-- Get average map-value for map-verts' geometry-vert:
					(this.action == #VertAverage):
					(
						-- Get geometry-verts used by requested map-verts:
						local geomVerts = MakeUniqueArray (for mapVert in editMapVerts collect mapGeomVertLookup[mapVert])
						local geomVertClrs = #()
						geomVertClrs.count = (Amax geomVerts)
						for geomVert in geomVerts do 
						(
							geomVertClrs[geomVert] = #()
						)
						
						-- Build list of colour-arrays per geometry-vert:
						for mapVert in editMapVerts do 
						(
							local geomVert = mapGeomVertLookup[mapVert]
							local thisClr = (ObjGetMapVert baseObj chan mapVert)
							Append geomVertClrs[geomVert] thisClr
						)
						
						for geomVert in geomVerts do 
						(
							-- Find average colour per geometry-vert:
							local avgClr = [0,0,0]
							local thisVertClrs = geomVertClrs[geomVert]
							for thisClr in thisVertClrs do 
							(
								avgClr += thisClr
							)
							avgClr /= thisVertClrs.count
							
							-- Replace array with average value:
							geomVertClrs[geomVert] = avgClr
						)
						geomVerts.count = 0
						
						-- Collect average colour of map-verts per geometry-vert:
						perGeomVertVals = for mapVert in editMapVerts collect 
						(
							local geomVert = mapGeomVertLookup[mapVert]
							geomVertClrs[geomVert]
						)
						
						geomVertClrs.count = 0
					)
					
					-- Get curvature-values per geometry-vert:
					(this.action == #Curvature):
					(
						local vertCurvatures = (RsGeometry_GetVertCurvatures baseObj)
						perGeomVertVals = for mapVert in editMapVerts collect ([1,1,1] * vertCurvatures[mapGeomVertLookup[mapVert]])
					)
				)
				
				mapGeomVertLookup.count = 0
			)
			
			-- Get function we'll use to apply changes to source/input colours:
			local colourFunc = this.GetColourFunc()
			
			-- Are we using optional function after blending colours?
			--	(used to legalise Terrain-lookup colours)
			local postBlendFunc = this.postBlendFunc
			local hasPostBlendFunc = (postBlendFunc != undefined)
			
			local isFaceMode = (subObjType == #face)
			
			for vertIdx = 1 to editMapVerts.count do 
			(
				local mapVertNum = editMapVerts[vertIdx]
				local srcClr = mapVertSrcClrs[vertIdx]
				
				-- Use input-colour, or vertex-positon?
				local vertInputVal = if usePerGeomVertVals then 
				(
					perGeomVertVals[vertIdx]
				)
				else 
				(
					this.inputVal
				)
				
				-- Apply Action's colour-modification function to source-colour:
				local setClr = colourFunc srcClr vertInputVal clampVal:clampVal args:this.customFuncArgs
				
				-- Mix new/old colours using opacity-value as alpha:
				if hasOpacity do 
				(
					local VertOpacity = if hasSoftSelect then (Opacity * SoftSelMapVals[VertIdx]) else (Opacity)
					SetClr = VertOpacity * SetClr + (1 - VertOpacity) * SrcClr
					
					-- Apply post-blend colour-function:
					if hasPostBlendFunc do 
					(
						setClr = postBlendFunc setClr args:this.customFuncArgs
					)
				)
				
				-- Mask out rgb subchannels that we want to retain:
				if doSubChans do 
				(
					for SubChan in (-SubChans) do 
					(
						SetClr[SubChan] = SrcClr[SubChan]
					)
				)
				
				-- Apply new colour to mapvert, if changed. (in face mode, colour will always be considered to be changed)
				if (isFaceMode or (SetClr != SrcClr)) do 
				(
					objSetMapVert baseObj Chan MapVertNum SetClr
				)
			)
			
			editMapVerts.count = 0
			mapVertSrcClrs.count = 0
			perGeomVertVals.count = 0
		)
	)
)

-- Apply multiple colour-changes to objects' subobject-selection:
fn RsApplyVertClrChanges editDefs objs: selItems: allowSoftSelect:False useModifier:False doCollapse:False facesOnly:False selPanel: selType: = 
(
	local timeStart = TimeStamp()
	
	SetWaitCursor()
	PushPrompt "Changing VertexColours..."
	
	local copyChans = for item in editDefs collect item.chan
	local modNames = for item in editDefs collect item.modName
	
	-- Get current modify-panel settings:
	local doPanelRevert = False
	if (selPanel == Unsupplied) do 
	(
		doPanelRevert = True
		selPanel = ModPanel.GetCurrentObject()
		
		-- This will only be defined if a single object is being shown in Modify tab:
		if (selPanel == Undefined) do   
		(
			doPanelRevert = False
		)
	)
	
	local subObjLev = SubObjectLevel
	local showEndResultWas = ShowEndResult
	if (selPanel == Unsupplied) do 
	(
		selPanel = ModPanel.GetCurrentObject()
	)
	
	-- Get subobject-selection descriptors:
	if (selItems == Unsupplied) do 
	(
		-- These will describe 'objs' selection, if supplied - otherwise it describes the current object/subobject selection:
		selItems = (RSTAGeometry_GetSelectionDetails objs:objs allowSoftSelect:allowSoftSelect facesOnly:facesOnly selPanel:selPanel selType:selType)
		objs = for item in selItems collect item.obj
	)
	
	if (selPanel == Undefined) then 
	(
		-- 'useModifier' must be set to True for modified/non-Editable Mesh/Poly object-selection:
		for obj in objs while (not useModifier) do 
		(
			if (obj.modifiers.count != 0) or not ((IsKindOf obj Editable_Mesh) or (IsKindOf obj Editable_Poly)) do 
			(
				useModifier = True
			)
		)
	)
	else 
	(
		-- 'useModifier' must be set to True for non-Editable Mesh/Poly subobject-selection:
		if not ((IsKindOf selPanel Editable_Mesh) or (IsKindOf selPanel Editable_Poly)) do 
		(
			useModifier = True
		)
	)
	
	-- Don't bother collapsing if we're not adding modifiers:
	if (not useModifier) do 
	(
		doCollapse = False
	)
	
	-- Collect valid selected objects:
	local selObjs = for obj in GetCurrentSelection() where (IsKindOf obj GeometryClass) collect obj
	
	-- Collect soft-select values for reversion after stack-collapse:
	local softVals = #()
	local hasSoftSel = False
	for selItem in selItems while (not hasSoftSel) do 
	(
		hasSoftSel = (selItem.objSelType == #SoftSelect)
	)
	if hasSoftSel and doPanelRevert do 
	(
		local softValNames = #(#useSoftSel, #ssUseEdgeDist, #ssEdgeDist, #affectBackfacing, #falloff, #pinch, #bubble)
		
		case of 
		(
			(IsKindOf selClass Editable_Mesh):
			(
				softVals = for valName in softValNames collect 
				(
					local val = case valName of 
					(
						#useSoftSel:(Meshop.GetSoftSel selPanel)
						#ssUseEdgeDist:(Meshop.GetSSUseEdgeDist selPanel)
						#ssEdgeDist:(Meshop.GetSSEdgeDist selPanel)
						#affectBackfacing:(Meshop.GetAffectBackfacing selPanel)
						#falloff:(Meshop.GetFalloff selPanel)
						#pinch:(Meshop.GetPinch selPanel)
						#bubble:(Meshop.GetBubble selPanel)
					)
					DataPair name:valName value:val
				)
			)
			(IsKindOf selClass Editable_Poly):
			(
				softVals = for valName in softValNames collect 
				(
					DataPair name:valName value:(GetProperty selObjs[1] valName)
				)
			)
		)
	)
	
	-- Apply edits:
	undo "edit vertex colours" on 
	(
		for selItem in selItems do 
		(
			local obj = selItem.obj
			local ObjSelType = SelItem.ObjSelType
			local SelSubObjs = SelItem.SelSubObjs
			
			-- Create copy of object/baseobject, to apply edits to:
			local copyObj = Undefined
			if useModifier then 
			(
				copyObj = RsVertClr_MakeTempObj obj CopyChan:CopyChans
			)
			else 
			(
				copyObj = Copy obj.baseObject
			)
			
			with undo off 
			(
				-- Apply changes to temp-object:
				for editDef in editDefs do 
				(
					EditDef.DoEdit copyObj selSubObjs subObjType:objSelType
				)
			)
			
			selSubObjs.count = 0
			
			if useModifier then 
			(
				-- Copy changes back to original object:
				RsVertClr_ApplyTempData copyObj obj copyChans modName:modNames
			)
			else 
			(
				-- Replace object's baseobject with edited copy:
				obj.baseObject = copyObj
			)
			
			-- Update onscreen colours:
			case (ClassOf obj) of 
			(
				(Editable_Poly):(PolyOp.collapseDeadStructs obj)
				(Editable_Mesh):(Update obj.mesh)
			)
		)
		
		-- Clear this subobjects-array:
		selItems.count = 0
		
		--ResumeEditing()
		
		-- Revert selection-panel states:
		if doPanelRevert do 
		(
			if useModifier and (ModPanel.GetCurrentObject() != selPanel) do 
			(
				ModPanel.SetCurrentObject SelPanel ui:True
			)
			
			-- Revert selection-level:
			if (subObjLev != undefined) and (NumSubObjectLevels != 0) do 
			(
				if (ClassOf SubObjLev == Integer) then 
				(
					if (SubObjectLevel != subObjLev) do 
					(
						SubObjectLevel = subObjLev
					)
				)
				else 
				(
					if (GetSelectionLevel selPanel != subObjLev) do 
					(
						SetSelectionLevel selPanel subObjLev
					)
				)
			)
			
			-- Revert object's soft-selection states:
			if (IsKindOf selPanel Editable_Mesh) then 
			(
				for item in softVals do 
				(
					case item.name of 
					(
						#useSoftSel:(Meshop.SetSoftSel selPanel item.value)
						#ssUseEdgeDist:(Meshop.SetSSUseEdgeDist selPanel item.value)
						#ssEdgeDist:(Meshop.SetSSEdgeDist selPanel item.value)
						#affectBackfacing:(Meshop.SetAffectBackfacing selPanel item.value)
						#falloff:(Meshop.SetFalloff selPanel item.value)
						#pinch:(Meshop.SetPinch selPanel item.value)
						#bubble:(Meshop.SetBubble selPanel item.value)
					)
				)
			)
			else 
			(
				for item in softVals do 
				(
					SetProperty selObjs[1] item.name item.value
				)
			)
			
			-- Force to True if we've still got modifiers (otherwise vertex-ticks would be hidden)
			showEndResult = True
			showEndResult = (useModifier and (not doCollapse)) or (showEndResultWas)
		)
	)
	
	PopPrompt()
	SetArrowCursor()
	
	DisplayTempPrompt ("Colour-Edit took " + ((TimeStamp() - TimeStart) / 1000.0) as String + " seconds") 3000
	
	return OK
)

-- Apply colour-changes to object's subobject-selection:
fn RsApplyVertColourChange objs: chan:0 action:#set inputVal:[255,255,255] opacity:1.0 SubChans:#{1,2,3} facesOnly:false allowSoftSelect:False modName: useModifier:False selPanel: selType: = 
(
	-- Define vertex-colour edit:
	local EditDef = (RsVertClrsEditDef chan:chan action:action inputVal:inputVal opacity:opacity subChans:subChans modName:modName)
	
	-- Apply edit to selection:
	RsApplyVertClrChanges #(editDef) allowSoftSelect:allowSoftSelect facesOnly:facesOnly selPanel:selPanel selType:selType useModifier:useModifier
)

-- Gets list of unique colours used on an object's subobjects:
fn RsGetVertColourPal obj subObjs:#{} subObjType:#object chan:0 sanitise:True uniques:True sorted:True = 
(
	local objOp = RsMeshPolyOp obj
	
	if not ((objOp != undefined) and (objOp.getMapSupport obj chan)) do return #()
	
	-- Initialise mapverts bitarray:
	local MapVerts = #{}
	MapVerts.Count = (objOp.getNumMapVerts obj chan)
	
	local useMesh = obj
	
	case subObjType of 
	(
		#object:
		(
			-- Use all mapverts:
			MapVerts = -MapVerts
		)
		#face:
		(
			useMesh = copy obj.mesh
			objOp = meshOp
			
			-- Get mapVerts for these faces:
			for faceNum = subObjs do 
			(
				for MapVert in (RsMeshGetMapFace useMesh chan faceNum) do 
				(
					MapVerts[MapVert] = True
				)
			)
		)
		#vertex:
		(
			useMesh = copy obj.mesh
			objOp = meshOp
			
			-- Find faces containing requested verts:
			for faceNum = 1 to useMesh.numFaces do 
			(
				local faceVerts = getFace useMesh faceNum
				local faceMapVerts
				
				for vertIdx = 1 to 3 do 
				(
					local vertNum = faceVerts[vertIdx]
					
					-- Get mapping-vert index, if this is one of the requested verts:
					if subObjs[vertNum] do 
					(
						if (faceMapVerts == undefined) do 
						(
							faceMapVerts = meshOp.getMapFace useMesh chan faceNum
						)

						mapVerts[faceMapVerts[vertIdx]] = true
					)
				)
			)
		)
	)
	
	-- Get vertex-colours from mapping-verts:
	local vertClrs = for vertNum = mapVerts collect 
	(	
		objOp.getMapVert useMesh chan vertNum
	)
	
	-- Convert point3's to colours:
	vertClrs = for item in vertClrs collect 
	(
		item *= 255
		
		if sanitise do 
		(
			for n = 1 to 3 do 
			(
				local num = item[n]
				case of 
				(
					(num < 0):(item[n] = 0)
					(num > 255):(item[n] = 255)
					Default:(item[n] = (integer num))
				)
			)
		)
		
		item as color
	)
	
	if uniques do 
	(
		vertClrs = (makeUniqueArray vertClrs)
	)
	
	return vertClrs
)

-- Gets list of vert-colours from scene-selection.
-- "Sorted" sorts the list by number of times each colour is used (with most-used at start of list)
fn RsGetSelVertColours chan:0 sorted:True maxCount: = 
(
	pushPrompt "Getting colours from selection"
	
	-- Get current selection-panel state:
	local selPanel = modPanel.getCurrentObject()
	local selClass = classOf selPanel
	local subObjType = RsGetSubObjLevelName selClass:selClass

	-- Convert edge-selection to vert-selection:
	if (subObjType == #edge) do 
	(
		subObjType = #vertex
	)
	
	local vertClrs = #()
	
	for obj in selection do 
	(
		local subObjSel = #{}
		case subObjType of 
		(
			#vertex:
			(
				subObjSel = RsGetSelVertNums obj
			)
			#face:
			(
				subObjSel = RsGetSelFaceNums obj
			)
		)
	
		local objClrs = RsGetVertColourPal obj subObjs:subObjSel subObjType:subObjType chan:chan uniques:(not sorted)
		
		join vertClrs objClrs
	)
	
	local doMaxCount = (maxCount != unsupplied)
	
	local retVal = #()
	
	if sorted or doMaxCount then 
	(
		-- Sort colour-list by number of times each colour is used:
		local usedClrs = #()
		local clrCounts = #()
		
		for clr in vertClrs do 
		(
			local clrNum = findItem usedClrs clr
			
			if (clrNum == 0) do 
			(
				append usedClrs clr
				append clrCounts 0
				clrNum = usedClrs.count
			)
			
			clrCounts[clrNum] += 1
		)
		
		local sorterList = for n = 1 to usedClrs.count collect (dataPair colour:(usedClrs[n] as point3) count:clrCounts[n])
		fn clrListSorter v1 v2 = (v2.count - v1.count)
		qsort sorterList clrListSorter
		
		if doMaxCount and (sorterList.count > maxCount) do 
		(
			local msg = stringStream ""
			format "Optimising colour-list (from % to % colours)" sorterList.count maxCount to:msg
			pushPrompt (msg as string)
			
			local lastCount = 0
			while (sorterList.count > maxCount) and (sorterList.count != lastCount) do 
			(
				lastCount = sorterList.count

				local matchList = for item in sorterList collect item.colour
				local matches = RsMatchPositions matchList matchList findNearest:True ignoreSame:True showProgress:False localitySizes:#(128, 64, 32)
	
				-- See if less-popular colours have nearby more-popular alternatives:
				for n = sorterList.count to (maxCount + 1) by -1 while (sorterList.count > maxCount) do 
				(
					local matchNum = matches[n]
					
					if (matchNum != undefined) do 
					(
						if sorterList[matchNum].count > sorterList[n].count then 
						(
							sorterList[matchNum].count += sorterList[n].count
							sorterList[n].count = 0
						)
						else 
						(
							sorterList[n].count += sorterList[matchNum].count
							sorterList[matchNum].count = 0
						)
					)
				)
				
				sorterList = for item in sorterList where (item.count != 0) collect item
	
				if (sorterList.count != lastCount) do 
				(
					qsort sorterList clrListSorter
				)
			)

			-- Lop off end of list if earlier matching failed to make an impact:
			if (sorterList.count > maxCount) do 
			(
				sorterList = for n = 1 to maxCount collect sorterList[n]
			)
			
			popPrompt()
		)
		
		vertClrs = for item in sorterList collect (item.colour as color)
		
		retVal = (vertClrs)
	)
	else 
	(
		retVal = (makeUniqueArray vertClrs)
	)
	
	popPrompt()
	
	return retVal
)

-- Returns vert-colours used on an object, and the verts/faces that use them:
fn RsGetColourSubobjLists obj chan:0 colours:#() verts:#() faces:#() = 
(
	if not (isProperty obj #mesh) do return False
	
	local objOp = RsMeshPolyOp obj
	
	-- Return blank result if object is valid but channel isn't active:
	if (not objOp.getMapSupport obj chan) do return #()
	
	local objGetFace = RsGetFaceFunc obj
	local objGetMapFace = RsGetMapFaceFunc obj
	
	local faceCount = objOp.getNumFaces obj
	
	local uvCount = objOp.getNumMapVerts obj chan
	local uvVertClrs = for vertNum = 1 to uvCount collect 
	(
		local getVal = 255 * (objOp.getMapVert obj chan vertNum)
		
		(color (getVal.x as integer) (getVal.y as integer) (getVal.z as integer))
	)
	
	for faceNum = 1 to faceCount do 
	(
		local geomFace = objGetFace obj faceNum
		local mapFace = objGetMapFace obj chan faceNum
		
		for vertIdx = 1 to geomFace.count do 
		(
			local geomVert = geomFace[vertIdx]
			local vertClr = uvVertClrs[mapFace[vertIdx]]
			
			local clrNum = findItem colours vertClr
			
			if (clrNum == 0) do 
			(
				append colours vertClr
				append verts #{}
				append faces #{}
				clrNum = colours.count
			)
			
			verts[clrNum][geomVert] = True
			faces[clrNum][faceNum] = True
		)
	)

	return colours
)

-- Shows colour-wheel, returns picked colour:
fn RsChooseFromColours clrList createAt:(mouse.screenpos) = 
(
	global clrPick_retVal = undefined
	
	global clrPick_BoxSize = 40.0
	global clrPick_Forms = #()
	global clrPick_Pos = createAt
	
	-- First colour-box sets up the rest when it opens:
	fn startFunc sender arg = 
	(
		sender.backColor = (dotNetClass "System.Drawing.Color").Black
		
		if (sender.tag != 1) or (clrPick_Forms.count < 1) do return OK
		
		pushPrompt "Showing colour-picker"
		
		local boxSize = clrPick_BoxSize

		local radius = 0.0
		
		local originPos = clrPick_Pos
		local boxPosList = #(originPos)
		local boxSizeList = #(boxSize)
		
		local itemCount = clrPick_Forms.count
		local toAddCount = (itemCount - 1)
		
		-- Work out where each colour-box should go:
		while (toAddCount > 0) do 
		(
			if (boxSize > 20) then 
			(
				boxSize *= 0.8
			)
			else 
			(
				boxSize = 20
			)
			
			local boxSpacing = 1.5 * boxSize
			radius += boxSpacing
			
			local circleLength = 2.0 * pi * radius
			
			local maxCircleKnots = floor (circleLength / boxSpacing)
			
			local circleKnotCount = if (maxCircleKnots > toAddCount) then toAddCount else maxCircleKnots
			
			local knotAngle = 360.0 / circleKnotCount
			
			-- Start at top, work around anti-clockwise:
			for useAngle = 90 to 449 by knotAngle do 
			(
				local addPos = (originPos + (radius * [cos useAngle, sin useAngle]))
				append boxPosList addPos
				append boxSizeList boxSize
			)
			
			toAddCount -= circleKnotCount
		)
		
		-- Set up and show colour-boxes:
		for n = 1 to clrPick_Forms.count do 
		(
			local thisForm = clrPick_Forms[n]
			local boxPos = boxPosList[n]
			local boxSize = boxSizeList[n]

			-- First box will already be visible
			if (n != 1) do 
			(
				thisForm.Location.X = -100
				thisForm.Location.Y = -100
				RsShowMaxform thisForm modal:False
			)
			
			boxPos -= (0.5 * [boxSize, boxSize])
			thisForm.width = boxSize
			thisForm.height = boxSize
			thisForm.Location.X = boxPos.X
			thisForm.Location.Y = boxPos.Y
			
			if (thisForm.Controls.Count != 0) do 
			(
				local clrBox = thisForm.Controls.item[0]
				clrBox.Height = boxSize - 4
				clrBox.Width = boxSize - 4
			)
		)
		
		popPrompt()
		
		setArrowCursor()
	)
	
	fn clickFunc sender arg = 
	(
		-- Rightclick cancels...
		clrPick_retVal = if (arg.button.equals arg.button.right) then 0 else sender.Tag
		
		for n = clrPick_Forms.count to 1 by -1 do 
		(
			local form = clrPick_Forms[n]
			form.close()
		)
	)
	
	-- Set box-outline to thick green on mouse-enter:
	fn mouseEnterFunc sender arg = 
	(
		sender.Parent.BackColor = (dotNetClass "System.Drawing.Color").LimeGreen

		sender.Location.X = 3
		sender.Location.Y = 3
		sender.Height = sender.Parent.Height - 6
		sender.Width = sender.Parent.Width - 6
	)
	
	-- Set box-outline to thin black on mouse-leave:
	fn mouseLeaveFunc sender arg = 
	(
		sender.Parent.BackColor = (dotNetClass "System.Drawing.Color").Black

		sender.Location.X = 2
		sender.Location.Y = 2
		sender.Height = sender.Parent.Height - 4
		sender.Width = sender.Parent.Width - 4
	)
	
	setWaitCursor()
	
	pushPrompt "Generating colour-picker"
	clrPick_Forms = for n = 1 to clrList.count collect 
	(
		local clr = clrList[n]
		
		local newForm = dotNetObject "MaxCustomControls.MaxForm"
		newForm.FormBorderStyle = newForm.FormBorderStyle.None
		newForm.location.X = -100
		newForm.location.Y = -100

		local clrBox = dotnetobject "PictureBox"
		clrBox.BackColor = (dotNetClass "System.Drawing.Color").FromArgb clr.r clr.g clr.b
		clrBox.Location.X = 2
		clrBox.Location.Y = 2
		newForm.Controls.add clrBox
		DotNet.SetLifetimeControl clrBox #Dotnet
		
		newForm.tag = n
		clrBox.tag = n
		
		dotnet.addEventHandler newForm "Shown" startFunc
		dotnet.addEventHandler newForm "Click" clickFunc
		
		dotnet.addEventHandler clrBox "Click" clickFunc		
		dotnet.addEventHandler clrBox "MouseEnter" mouseEnterFunc
		dotnet.addEventHandler clrBox "MouseLeave" mouseLeaveFunc
		
		newForm
	)
	popPrompt()

	-- Start first form, which brings in the rest:
	local startForm = clrPick_Forms[1]
	RsShowMaxform startForm modal:True
	
	local retVal = if (clrPick_retVal == 0) then undefined else clrList[clrPick_retVal]
	
	-- Remove temp globals:
	clrPick_Forms.count = 0
	globalVars.remove "clrPick_retVal"
	globalVars.remove "clrPick_Forms"
	globalVars.remove "clrPick_BoxSize"
	globalVars.remove "clrPick_Pos"
	
	return retVal
)

-- Returns colour picked from selected objects' vertex-colours:
fn RsChooseColourFromSelObjs chan:0 createAt:(mouse.screenpos) = 
(
	setWaitCursor()
	
	local colours = RsGetSelVertColours chan:chan sorted:True maxCount:44
	
	if (colours.count == 0) then 
	(
		setArrowCursor()
		
		messagebox ("No colours found in selection on channel " + (chan as string)) title:"No colours found"
		return undefined
	)
	else 
	(
		return (RsChooseFromColours colours createAt:createAt)
	)
)

-- User click on an object's mesh, and the face-colour at that point is returned.
--	If 'showOptions' is chosen, the colours of clicked-face's verts are shown as colour-boxes, which user can choose from.
fn RsPickColourFromObj obj chan:0 showOptions:False = 
(
	-- Deactivate VertexPaint's paint-mode, if active:
	local vPaintTool = VertexPaintTool()
	local curPaintMode = vPaintTool.curPaintMode
	vPaintTool.curPaintMode = 0
	
	local objOp = RsMeshPolyOp obj
	
	-- Abort if object isn't compatible, or doesn't support requested map-channel:
	if (objOp == undefined) or not (objOp.getMapSupport obj chan) do return undefined
	
	-- Set up temp globals, to pass info to/from mouse-tool:
	global temp_obj = obj
	global temp_objOp = objOp
	global temp_objChan = chan
	global temp_showOptions = showOptions
	global temp_chosenClr = undefined
	
	-- Set up RayMesh for object:
	global temp_rayMesh = RayMeshGridIntersect()
	temp_rayMesh.Initialize 10
	temp_rayMesh.addNode obj
	temp_rayMesh.BuildGrid()
	
	-- Use mouse-tool to pick colour from selected object:
	tool RsFaceClrPickerTool 
	(
		on mousePoint clickNum do 
		(
			-- Cast ray at object:
			local mouseRay = (MapScreenToWorldRay mouse.pos)
			local hits = temp_rayMesh.IntersectRay mouseRay.pos mouseRay.dir False
			
			-- Get index of closest ray-hit:
			local hitIdx = temp_rayMesh.GetClosestHit() 
			local hitFace = temp_rayMesh.GetHitFace hitIdx
			
			-- Abort if no face was clicked:
			if (hitFace == 0) do return False
			
			-- Collect colours from face-triangle's corners:
			local objMesh = if (temp_objOp == polyOp) then (copy temp_obj.mesh) else temp_obj.mesh
			local mapVerts = meshOp.getMapFace objMesh temp_objChan hitFace
			local colours = for n = 1 to 3 collect (255.0 * (meshOp.getMapVert objMesh temp_objChan mapVerts[n]))
			
			-- Add mix of colours based on where user clicked on face:
			--	(the triangle-barycentre is a ratio of distance from each vert)
			local hitBary = temp_rayMesh.GetHitBary hitIdx
			local mixClr = [0,0,0]
			for n = 1 to 3 do 
			(
				mixClr += (hitBary[n] * colours[n])
			)
			
			if temp_showOptions then 
			(
				-- Add mixed colour as first in list, so it'll show as central picker-box:
				InsertItem mixClr colours 1
			)
			else 
			(
				-- We'll just return the colour from the pick-position:
				colours = #(mixClr)
			)
			
			-- Convert values to clamped integered colours:
			colours = for val in colours collect 
			(
				for n = 1 to 3 do 
				(
					case of 
					(
						(val[n] > 255):(val[n] = 255)
						(val[n] < 0):(val[n] = 0)
						Default:(val[n] = val[n] as integer)
					)
				)
				(val as color)
			)
			colours = makeUniqueArray colours
			
			if (not temp_showOptions) or (colours.count == 1) then 
			(
				temp_chosenClr = colours[1]
			)
			else 
			(
				-- Show colour-selection wheel to allow user to choose from colours:
				temp_chosenClr = (RsChooseFromColours colours)
			)
			
			return #stop
		)
	)
	StartTool RsFaceClrPickerTool prompt:"Pick face"
	
	-- Collect resulting colour-value:
	local outClr = temp_chosenClr
	
	-- Remove temp globals:
	GlobalVars.Remove #temp_obj
	GlobalVars.Remove #temp_objOp
	GlobalVars.Remove #temp_objChan
	GlobalVars.Remove #temp_rayMesh
	GlobalVars.Remove #temp_chosenClr
	
	-- Restore previous VertexPaint mode:
	vPaintTool.curPaintMode = curPaintMode
	
	return outClr
)

-- Converts colour from RGB to XYZ colour-space (used to convert RGB to CIE-L*ab)
-- (from http://www.easyrgb.com)
fn RsRGBtoXYZ clr = 
(
	local editClr = (clr as point3) / 255
	
	for n = 1 to 3 do 
	(
		if (editClr[n] > 0.04045) then 
		(
			editClr[n] = ((editClr[n] + 0.055 ) / 1.055 ) ^ 2.4
		)
		else 
		(
			editClr[n] /= 12.92
		)
	)
	
	editClr *= 100
	
	local XYZ = [0,0,0]
	
	-- Observer. = 2°, Illuminant = D65
	XYZ.X = (editClr[1] * 0.4124) + (editClr[2] * 0.3576) + (editClr[3] * 0.1805)
	XYZ.Y = (editClr[1] * 0.2126) + (editClr[2] * 0.7152) + (editClr[3] * 0.0722)
	XYZ.Z = (editClr[1] * 0.0193) + (editClr[2] * 0.1192) + (editClr[3] * 0.9505)
	
	return XYZ
)

-- Converts colour from XYZ to CIE-L*ab colour-space (good for finding perceptually close colours)
-- (from http://www.easyrgb.com)
fn RsXYZtoCIELAB xyz = 
(
	-- Observer. = 2°, Illuminant = D65
	local refXYZ = [95.047, 100.000, 108.883]

	for n = 1 to 3 do 
	(
		xyz[n] /= refXYZ[n]
		
		if (xyz[n] > 0.008856) then 
		(
			xyz[n] = xyz[n] ^ (1.0/3)
		)
		else 
		(
			xyz[n] = (7.787 * xyz[n]) + ( 16.0 / 116 )
		)
	)

	local LAB = [0,0,0]
	
	LAB.X = (116 * xyz.Y) - 16
	LAB.Y = 500 * (xyz.X - xyz.Y)
	LAB.Z = 200 * (xyz.Y - xyz.Z)
	
	return LAB
)

-- Returns list of colour/uv-channels used on an object/trimesh:
fn RsGetActiveChannels Obj = 
(
	local retVal = #()
	
	local baseObj = case of 
	(
		(not IsValidNode obj):(obj)
		(IsKindOf obj Col_Mesh):(GetColMesh Obj)
		Default:(obj.baseObject)
	)
	local ObjOp = RsMeshPolyOp BaseObj
	
	for n = -2 to ((ObjOp.GetNumMaps BaseObj) - 1) do 
	(
		if (ObjOp.GetMapSupport BaseObj n) do 
		(
			append retVal n
		)
	)
	
	return retVal
)

-- Some processes (e.g. Simplygon) can weld mapping-verts for different geometry-verts into one, which can play havoc with our functions.
-- This function finds such meshes (returns True) and splits up the faces of any it finds.
mapped fn RsDecompressVertChan obj chan = 
(
	local objOp = RsMeshPolyOp obj
	
	-- Abort if channel isn't activated for this object:
	if (not objOp.GetMapSupport Obj Chan) do return False
	
	pushPrompt ("Checking for compressed UVs... (channel " + (chan as string) + ")")
	
	if (IsKindOf Obj Editable_mesh) do 
	(
		obj = obj.mesh
	)
	local isMesh = (IsKindOf obj TriMesh)
	
	-- Remove any isolated map-verts
	case ObjOp of 
	(
		PolyOp:
		(
			obj.DeleteIsoMapVerts()
			PolyOp.CollapseDeadStructs obj
		)
		MeshOp:
			MeshOp.DeleteIsoMapVertsAll obj
	)
	
	-- Pre-get functions that used to process verts, to speed up lookup:
	local ObjGetMapVert = (ObjOp.GetMapVert)
	local ObjSetMapVert = (ObjOp.SetMapVert)
	local ObjGetFace = if isMesh then GetFace else PolyOp.GetFaceVerts
	local ObjGetMapFace = (ObjOp.GetMapFace)
	local ObjSetMapFace = (ObjOp.SetMapFace)
	
	local faceCount = (objOp.GetNumFaces obj)
	local vertCount = (objOp.GetNumVerts obj)
	local mapVertCount = (objOp.GetNumMapVerts obj chan)
	
	-- Find any mapping-verts that are used by multiple geometry-verts:
	local sharedFound = False
	local mapGeomVertsFound = #()
	mapGeomVertsFound.count = vertCount
	for faceNum = 1 to faceCount while (not sharedFound) do 
	(
		-- Get geometry/map face-verts:
		local faceGeomVerts = (objGetFace obj faceNum)
		local faceMapVerts = (objGetMapFace obj chan faceNum)
		local faceVertCount = if isMesh then 3 else faceGeomVerts.count		
		
		-- Process each of face's geom/map verts:
		for vertIdx = 1 to faceVertCount while (not sharedFound) do 
		(
			local mapVert = faceMapVerts[vertIdx]
			local geomVert = faceGeomVerts[vertIdx]
			
			-- Has this mapping-vert already been found for another geometry-vert?
			local prevGeomVert = mapGeomVertsFound[mapVert]
			case of 
			(
				--Store geometry-vert for mapping-vert, if new:
				(prevGeomVert == Undefined):
				(
					mapGeomVertsFound[mapVert] = geomVert
				)
				-- Stop searching if different geometry-vert was found for mapping-vert:
				(prevGeomVert != geomVert):
				(
					sharedFound = True
				)
			)
		)
	)
	mapGeomVertsFound.count = 0
	
	-- Separate out mapping-verts, so none are welded to ones from other geometry-verts:
	if sharedFound do with undo off
	(
		ReplacePrompt ("Compressed UVs found!  Fixing... (channel " + (chan as string) + ")")
		
		-- Collect total number of face-corners, which is the theoretical max number of mapping-verts:
		local faceCornersCount = 0
		
		-- Collect faces used by each geometry-vert:
		local geomVertFaces = for n = 1 to vertCount collect #()
		for faceNum = 1 to faceCount do 
		(
			local faceVerts = ObjGetFace obj faceNum
			local faceVertCount = if isMesh then 3 else faceVerts.count
			faceCornersCount += faceVertCount
			
			for vertIdx = 1 to faceVertCount do 
			(
				local vertNum = faceVerts[vertIdx]
				AppendIfUnique geomVertFaces[vertNum] faceNum
			)
		)
		
		-- Collect colours from current channel's verts:
		local oldMapVertColours = for vertNum = 1 to mapVertCount collect (ObjGetMapVert obj chan vertNum)
		
		-- Set object's mapping-verts count to maximum possible value:
		--	(Don't decrease it if mesh already has more mapping-verts than it needs)
		if (mapVertCount < faceCornersCount) do 
		(
			objOp.SetNumMapVerts obj chan faceCornersCount keep:False
		)
		
		-- Keep track of new number of verts used:
		local newMapVertCount = 0
		
		local oldFaceMapVertNums = #()
		local newFaceMapVertNums = #()
		
		--for geomVertNum = 1 to 10 do 
		for geomVertNum = 1 to vertCount do 
		(
			-- Get faces used by this geometry-vert:
			local vertFaces = geomVertFaces[geomVertNum]
			
			for faceNum in vertFaces do 
			(
				-- Get geometry-vert's index on this face:
				local faceGeomVerts = ObjGetFace obj faceNum
				local vertIdx = if isMesh then 
				(
					case geomVertNum of 
					(
						(faceGeomVerts.x):1
						(faceGeomVerts.y):2
						(faceGeomVerts.z):3
					)
				)
				else 
				(
					FindItem faceGeomVerts geomVertNum
				)
				
				-- Find current mapping-vert index for this face-corner:
				local mapFaceVerts = ObjGetMapFace obj chan faceNum
				local oldMapVertNum = mapFaceVerts[vertIdx]
				
				local findNum = (FindItem oldFaceMapVertNums oldMapVertNum)
				local newMapVertNum = 0
				if (findNum == 0) then 
				(
					-- Apply copy of colour to mesh's colour-list:
					newMapVertCount += 1
					newMapVertNum = newMapVertCount
					
					local thisClr = Copy oldMapVertColours[oldMapVertNum]
					ObjSetMapVert obj chan newMapVertNum thisClr
					
					Append oldFaceMapVertNums oldMapVertNum
					Append newFaceMapVertNums newMapVertNum
				)
				else 
				(
					newMapVertNum = newFaceMapVertNums[findNum]
				)
				
				-- Modify face's mapping-vert list, and send back to mesh:
				mapFaceVerts[vertIdx] = newMapVertNum
				ObjSetMapFace obj chan faceNum mapFaceVerts
			)
			
			--Format "% - %\n" (oldFaceMapVertNums as String) (newFaceMapVertNums as String)
			oldFaceMapVertNums.count = 0
			newFaceMapVertNums.count = 0
		)
		
		geomVertFaces.count = 0
		oldMapVertColours.count = 0
		
		-- Resize mapping-verts list to fit used indices:
		objOp.SetNumMapVerts obj chan newMapVertCount keep:True
		
		if isMesh do 
		(
			Update obj
		)
	)
	
	PopPrompt()

	return sharedFound
)
-- Run 'RsDecompressVertChan' on an object for multiple channels
--	(Defaults to all of object's active channels)
mapped fn RsDecompressVertChans obj chans: = 
(
	if (not IsValidNode obj) do return OK
	
	if (chans == Unsupplied) do 
	(
		chans = (RsGetActiveChannels obj)
	)
	
	-- Reverse order, to make it easier to see progress:
	chans = (for chan in chans collect chan)
	fn RevSort v1 v2 = (v2 - v1)
	Qsort chans RevSort
	
	for chan in chans do 
	(
		RsDecompressVertChan obj chan
	)
	
	return OK
)

-- Remove vertexcolour/uv channels from object/mesh:
mapped fn RsRemoveClrChans Obj RemoveChans: KeepChans: = 
(
	local baseObj = if (not IsValidNode obj) then obj else (obj.baseObject)
	local ObjOp = RsMeshPolyOp BaseObj
	
	-- Abort if object is of invalid type:
	if (ObjOp == undefined) do return OK
	
	-- Get list of channels currently active on Obj:
	local UsedChans = (RsGetActiveChannels Obj)
	
	case of 
	(
		-- If 'RemoveChans' is supplied, just remove those channels:
		(isKindOf RemoveChans Array):
		(
			removeChans = for chan in removeChans collect chan
			KeepChans = for Chan in UsedChans where (FindItem RemoveChans Chan == 0) collect Chan
		)
		
		-- Keep channels that are on object, and marked for keeping:
		(isKindOf KeepChans Array):
		(
			RemoveChans = for Chan in UsedChans where (findItem KeepChans Chan == 0) collect Chan
			KeepChans = for Chan in UsedChans where (findItem KeepChans Chan != 0) collect Chan
		)
		
		-- Remove all channels:
		Default:
		(
			RemoveChans = UsedChans
			KeepChans = #()
		)
	)
	
	-- Are we processing a node or just a mesh/baseobject?
	local isNodeObj = (isValidNode Obj)
	
	if isNodeObj then 
	(
		-- What's the highest channel that's currently active?
		local topChannelNum = (objOp.GetNumMaps baseObj) - 1
		
		-- What's the highest channel that we want to keep?
		local topKeepChan = (Amax keepChans)
		if (topKeepChan == Undefined) or (topKeepChan < -1) do 
		(
			topKeepChan = -1
		)
		
		-- Add any extra channels to remove-list, if they're not listed already:
		--	(this includes deactivated channels)
		for n = (TopKeepChan + 1) to TopChannelNum do 
		(
			Append removeChans n
		)
		
		if (RemoveChans.Count != 0) do with undo off 
		(
			SuspendEditing()
			
			removeChans = (MakeUniqueArray removeChans)
			Sort removeChans
			
			local timeClass = (DotnetClass "System.DateTime")
			local timeStart = (timeClass.now)
			
			-- Deactivate unwanted channels (remove data)
			for chan in removeChans where (chan <= topChannelNum) do 
			(
				ObjOp.SetMapSupport baseObj chan False
			)
			
			-- Add modifiers to remove mapping-channels specified as unwanted:
			--	(Channels are removed in reverse order, to allow channel-list to shrink)
			local hasModifiers = (obj.modifiers.count != 0)
			
			for n = removeChans.count to 1 by -1 do 
			(
				local chan = removeChans[n]
				
				-- Don't bother removing channels below last active channel, as list shrink any further:
				if (chan > topKeepChan) do 
				(
					DisplayTempPrompt ("Removing vertex channel: " + (chan as String)) 5000
					
					-- Remove the chosen channel, via UVW_Mapping_Clear modifier:
					ChannelInfo.ClearChannel obj chan
					
					if hasModifiers do 
					(
						local newMod = obj.modifiers[1]
						AddModifier obj newMod before:(obj.modifiers.count)		-- Copy the modifier to the start of the modifier stack
						DeleteModifier obj 1 									-- Delete the original clear modifier.
						MaxOps.CollapseNodeTo obj obj.modifiers.count True		-- collapse the modifier we left at the bottom of the stack
					)
				)
			)
			
			if (not hasModifiers) and (obj.modifiers.count != 0) do  
			(
				DisplayTempPrompt ("Removing vertex channels...") 5000
				CollapseStack obj
			)
			
			RemoveTempPrompt()
			
			--Format "RsRemoveClrChans time taken: %s\n" ((timeClass.now.Subtract timeStart).totalSeconds as Float)
			ResumeEditing()
		)
	)		
	else 
	(
		-- Deactivate mapping-channels specified as unwanted:
		for Chan in RemoveChans do 
		(
			ObjOp.SetMapSupport BaseObj Chan False
		)
		
		-- Get current topmost channel-index:
		local TopChannelNum = (ObjOp.GetNumMaps BaseObj) - 1
		
		-- Get lowest channel-index that we want to keep:
		local LowestKeep = if (KeepChans.Count == 0) then -1 else KeepChans[1]
		
		if (LowestKeep != -1) then 
		(
			-- Remove any vertex-channels above the maximum keep-channel:
			if (TopChannelNum > KeepChans[KeepChans.Count]) do 
			(
				ObjOp.SetNumMaps BaseObj (keepChans[keepChans.count] + 1)
			)
		)
		else 
		(
			-- Remove all vertex-channels if no keep-channel is in use:
			if (TopChannelNum < LowestKeep) do 
			(
				ObjOp.SetNumMaps BaseObj 0
			)
		)
		-- (Sadly, polyOp.setNumMaps doesn't actually seem to work; deactivating the channels is good enough though)
	)
	
	return OK
)

fn RsSplitVertRgbToChannels targetObjList sourceChannel rgbChans:#(20,21,22) =
(
	for targetobj in targetObjList  do
	(
		-- Since we put the modifiers on the bottom of the stack we need to make sure to clear previous transfers. Otherwise they will end up above us.
		(
			local modList = targetObj.modifiers
			local pasteMods = for mod in modList where (classOf(mod) == UVW_Mapping_Paste) collect mod
			for i = pasteMods.count to  1 by -1 where ((pasteMods[i].mapId == 20) or (pasteMods[i].mapId == 21) or (pasteMods[i].mapId == 22)) do
			(
				deleteModifier targetObj pasteMods[i]
			)
			--return OK -- TEST
		)
		for i=1 to 3 do
		(
			-- Paste entire source channel into the target channels to make sure we get the right UVs
			local tarChannel = rgbChans[i]
			RsApplyVertColourChange chan:tarChannel action:#set inputVal:Black opacity:1 AllowSoftSelect:False useModifier:True	-- This will activate the channel. Without which the paste can fail.
			ChannelInfo.CopyChannel targetObj 3 sourceChannel
			ChannelInfo.PasteChannel targetObj 3 tarChannel
			
			-- Copy the relevant channel into all three colour channels of the target vertex channel
			ChannelInfo.CopySubChannel targetObj 3 sourceChannel (i-1)
			ChannelInfo.PasteSubChannel targetObj 3 (tarChannel) 0
			ChannelInfo.PasteSubChannel targetObj 3 (tarChannel) 1
			ChannelInfo.PasteSubChannel targetObj 3 (tarChannel) 2
			
			
			-- Create a copy of the merged channel which we then make a copy of at the bottom of the queue
			ChannelInfo.CopyChannel targetObj 3 tarChannel
			
			
			-- Delete the five modifiers we created.
			for i = 1 to 5 do
			(
				deleteModifier targetObj 1
			)
			
			ChannelInfo.PasteChannel targetObj 3 tarChannel
			local newMod = targetObj.modifiers[1]
			if i == 1 then (newMod.name = "RED to Channel 20"; newMod.mapId = 20)
			else if i == 2 then (newMod.name = "GREEN to Channel 21"; newMod.mapId = 21)
			else if i == 3 do (newMod.name = "BLUE to Channel 22"; newMod.mapId = 22)
			
			--MaxOps.CollapseNodeTo targetObj targetObj.modifiers.count true	-- collapse the copy of the merged channels.
		)
	)
	select targetObjList -- Trick to get the Modifier pannel to update the data shown to the user.
)

fn RsCombineVertRgbChannels targetObjList orgChannel rgbChans:#(20,21,22) =
(
	for targetobj in targetObjList do
	(
		-- Check to see if rgb working-channels are active on object:
		local activeChans = RsGetActiveChannels targetobj
		local hasRgbChans = True
		for rgbChan in rgbChans while hasRgbChans do 
		(
			hasRgbChans = (FindItem activeChans rgbChan != 0)
		)
		
		-- Ignore object if it's missing any source-channels:
		if hasRgbChans do 
		(
			select targetObj
			RsApplyVertColourChange chan:orgChannel action:#set inputVal:Black opacity:1 AllowSoftSelect:False useModifier:True
			for i=1 to 3 do
			(
				if i ==1 then -- Pastes all the first time to make sure we get nice UVs.
				(
					ChannelInfo.CopyChannel targetObj 3 (rgbChans[i])
					ChannelInfo.PasteChannel targetObj 3 orgChannel
				)
				else
				(
					ChannelInfo.CopySubChannel targetObj 3 (rgbChans[i]) (i-1) -- uses zero based index for r/g/b subchannel
					ChannelInfo.PasteSubChannel targetObj 3 orgChannel (i-1)
				)
			)
			-- Create a copy of the merged channel which we then make a copy of at the bottom of the queue
			ChannelInfo.CopyChannel targetObj 3 orgChannel
			
			
			-- Remove old transfer if there is one.
			local pasteMods = for mod in targetObj.modifiers where (classOf(mod) == UVW_Mapping_Paste) collect mod
			for aMod in pasteMods where (aMod.mapId == orgChannel ) do (deleteModifier targetObj aMod)
			
			-- Delete the three paste modifiers we created.
			for i = 1 to 3 do
			(
				deleteModifier targetObj 1
			)
			
			ChannelInfo.PasteChannel targetObj 3 orgChannel
			local newMod = targetObj.modifiers[1]
			newMod.name = "Work Channel to Current"
			newMod.mapId = orgChannel
		)
	)
	select targetObjList -- Trick to get the Modifier pannel to update the data shown to the user.
)

--////////////////////////////////////////////////////////////////////////////////
-- Project vertex map vert data form one mesh to another
-- using closest face
-- Defaults to vertex colour but any channel can be used
--////////////////////////////////////////////////////////////////////////////////
fn RsProjectVertexMap source target SRCchannel:0 TGTchannel:0 subChannels:"all" rayDir: sampleBomb:false  pushVal:0.0 samplingFn: showMessages:true = 
(	
	--local timerStart = timeStamp()
	local timeNow = (dotnetClass "System.DateTime").Now.GetHashCode()
	local targetMods = #()
	local hasSkinMod = false
	local targetSkinSavePath = ((getdir #temp) + "\\" +  target.name + (timeNow as string) + ".env")
	
	--was an editable poly?
	local targetWasPoly = classof target.baseobject == Editable_Poly
	
	--does the target have any modifiers?
	if (target.modifiers.count > 0) do
	(
		local q = RsQueryBoxMultiBtn "Target mesh has modifiers" title:"What about the modifiers?" labels:#("Preserve", "Collapse", "Cancel") timeout:20
		local hasSkinMod = if (target.modifiers[Skin] != undefined) then target.modifiers[Skin]
		case q of
		(
			1:		--preserve
			(
				targetMods = for tmod in target.modifiers collect tmod
				if (hasSkinMod != false) do
				(
					skinOps.SaveEnvelope hasSkinMod targetSkinSavePath 
				)
			)
			2: collapseStack target		--collapse
			default: return ok
		)
	)
	
	local sourceMesh = snapshotAsMesh source
	local targetMesh = convertToMesh target --needs to be editable mesh
	
	--return if mesh has no faces
	if (targetMesh.numFaces == 0 ) do return false
	
	--get a list of face normals from the target object
	local targetFaceNormals = for face=1 to targetMesh.numFaces collect (normalize(getFaceNormal targetMesh face))
		
	
	--check map support on SRCchannel
	if meshop.getMapSupport sourceMesh SRCchannel != true then
	(
		if( showMessages ) then
		(
			messageBox (source.name + " does not have the specified map channel" + (SRCchannel as String) +" available!") title:"Missing Map Channel"
		)
		return false
	)
	
	--make sure we have some faces otherwise the script will hang
	if( getNumFaces sourceMesh == 0 or getNumFaces targetMesh == 0 ) then return false
			
	--check map support, enable if currently unsupported
	if meshop.getMapSupport targetMesh TGTchannel == false then
	(
		print "missing map channel"
		local numChannels = meshop.getNumMaps targetMesh 
		if numChannels < (TGTchannel + 1) then meshop.setNumMaps targetMesh (TGTchannel + 1)
		meshop.setMapSupport targetMesh TGTchannel true
	)
	
	--setup flags for colour channels to project
	local subChannelMask = [0,0,0]
	local subChannelInvMask = [1,1,1]
	if subChannels == "all" then
	(
		subChannelMask = [1,1,1]
		subChannelInvMask = [0,0,0]
	)
	else
	(
		if (findString subChannels "r" != undefined) do
		(
			subChannelMask.x = 1
			subChannelInvMask.x = 0
		)
		if (findString subChannels "g" != undefined) do
		(
			subChannelMask.y = 1
			subChannelInvMask.y = 0
		)
		if (findString subChannels "b" != undefined) do
		(
			subChannelMask.z = 1
			subChannelInvMask.z = 0
		)
	)
	
	--setup RayMeshGridIntersect
	local rayMesh = RayMeshGridIntersect()
	rayMesh.Initialize 10
	rayMesh.addNode source
	raymesh.BuildGrid()
	
	--samples is the verts to sample from
	local samples = #()
	
	--function lookups
	local meshopGetVert = meshop.getVert
	local meshopGetFacesUsingVert = meshop.getFacesUsingVert
	local meshopGetFaceCenter = meshop.getFaceCenter
	local meshopGetFaceArea = meshop.getFaceArea
	local meshopGetMapFace = meshop.getMapFace
	local meshopGetMapVert = meshop.getMapVert
	local meshopGetFacesUsingVert = meshop.getFacesUsingVert
	local meshopSetMapVert = meshop.setMapVert

	--raycast from target vert normal into the the source
	progressStart "Projecting..."
	local numVerts = getNumVerts targetMesh
	for vtx=1 to numVerts while not (getProgressCancel()) do
	(
		
		--the Position
		local position = in coordsys #world (meshopGetVert targetMesh vtx node:target)
		local samples = #(position)
		local sampleColours = #()
		
		--sampleBomb?
		--take a sample poistion inside each face for each face this vert belongs to
		if sampleBomb then
		(
			local vFaces = (meshopGetFacesUsingVert targetMesh vtx) as array
			for f in vFaces do --find some point in each face to be a sample point
			(
				local fCentre = meshopGetFaceCenter targetMesh f
				local ptToCentreVec = normalize(fCentre - position)
				
				--local samplePoint = position + ptToCentreVec * (sqrt(meshopGetFaceArea targetMesh f) * (2.0 * (distance position fCentre)))
				local samplePoint = position + ptToCentreVec * (distance position fCentre)
				--point pos:samplePoint
				
				appendifunique samples samplePoint
			)
		)
		
		--get the normal
		local normal = [0,0,1]
		if (rayDir == unsupplied) then
		(
			--get the average face normal
			local vtxFaces = (meshop.getfacesusingvert targetMesh vtx) as Array
			local normal = [0,0,0]
			for idx in vtxFaces do normal += targetFaceNormals[idx]
			normal = normalize(normal / vtxFaces.count)
		)
		
		for position in samples do
		(
			position += (normal * pushVal)
			--cast a ray
			local hits = raymesh.intersectRay position -normal true
			
			--if we get a hit then....
			if (hits > 0) do
			(
				--get the face hit
				local theIndex = rayMesh.getClosestHit() --get the index of the closest hit by the ray
				local theFace = rayMesh.getHitFace theIndex
				
				--get the barycentric coords of the face hit
				local baryPt = rayMesh.getHitBary theIndex
				
				--get the mapverts for the face hit
				local faceMapVerts = meshopGetMapFace sourceMesh SRCchannel theFace	--will be in index order
				
				--get the mapvert values for the face hit
				local mapVertValues = #((meshopGetMapVert sourceMesh SRCchannel faceMapVerts.x),
										(meshopGetMapVert sourceMesh SRCchannel faceMapVerts.y),
										(meshopGetMapVert sourceMesh SRCchannel faceMapVerts.z))
				
				--result is the barycentric offset weighted value of the mapvert values
				local colour = (baryPt.x * mapVertValues[1]) + (baryPt.y * mapVertValues[2]) + (baryPt.z * mapVertValues[3])
				
				append sampleColours colour
			)
		)
		
		--average colour at vtx or use samplingFn supplied
		local colour = [0,0,0]
		if (sampleColours.count > 0) do
		(
			if (samplingFn == unsupplied) then
			(
				for c in sampleColours do colour += c
				colour /= sampleColours.count
			)
			else
			(
				colour = samplingFn sampleColours
			)
		)
		
		--set the colour
		local geoFaces = (meshopGetFacesUsingVert targetMesh vtx) as Array
		for f in geoFaces do
		(
			local geoFaceVerts = getFace targetMesh f
			local mapFaceVerts = meshopGetMapFace targetMesh TGTchannel f	--will be in index order
			
			--match up indices
			mapVert = case of
			(
				(geoFaceVerts.x == vtx): mapFaceVerts.x
				(geoFaceVerts.y == vtx): mapFaceVerts.y
				(geoFaceVerts.z == vtx): mapFaceVerts.z
			)
			
			--set by subChannels
			if subChannels == "all" then
			(
				meshopSetMapVert targetMesh TGTchannel mapVert colour
			)
			else --set channels specified
			(
				local currentTGTColour = meshopGetMapVert targetMesh TGTchannel mapVert
				
				local maskedExisting = currentTGTColour * subChannelInvMask
				local maskedSample = colour * subChannelMask
				
				--collect up the channels in the final colour
				colour = maskedExisting + maskedSample
				
				--set it
				meshopSetMapVert targetMesh TGTchannel mapVert colour
			)
		)
		progressUpdate (100.0 * (vtx as Float / numVerts))
	)
	progressEnd()
	
	update target
	
	if targetWasPoly do convertToPoly target
		
	--replace target mods if some were preserved
	if (targetMods.count > 0) do
	(
		setCommandPanelTaskMode #modify
		modPanel.setCurrentObject target
		for i=targetMods.count to 1 by -1 do
		(
			modPanel.addModToSelection targetMods[i]
		)
		
		--reload skin weights
		if (hasSkinMod != false) do
		(
			max modify mode
			modPanel.setCurrentObject target.modifiers[Skin]
			
			DialogMonitorOPS.RegisterNotification LSW_EnvelopeCallbackFunction ID:#VtxProject
			DialogMonitorOPS.Enabled = true
		
			completeRedraw()
			skinOps.LoadEnvelope hasSkinMod targetSkinSavePath
			
			DialogMonitorOPS.Enabled = false
			DialogMonitorOPS.UnRegisterNotification ID:#VtxProject
		)
	)
	rayMesh.free()
	gc()
	
	--format "RsProjectVertexColour timer: % \n" ((timeStamp()) - timerStart)
	ok
)

-- Show/Create vertexpaint modifier for given channel:
fn RsShowVertPaintMod chan chanName:"VertexPaint" = 
(
	-- Get all the modifiers on the selected objects with the given channel
	--	If 1 mod was found, instance modifier on other objects if needed
	--	If no mod was found (or more than one), create a new one and apply it to all the selected objects	
	local selObjs = GetCurrentSelection()
	if (GetCommandPanelTaskMode() != #Modify) do (SetCommandPanelTaskMode #Modify)
	
	-- Find existing VertexPaint modifiers:
	local foundPaintModifiers = #()
	for selObj in selObjs where (IsEditPolyMesh selObj) do
	(
		for thisMod in selObj.modifiers do 
		(
			-- Is this a VP modifier with matching channel?
			if (IsKindOf thisMod VertexPaint) and (thisMod.mapChannel == chan) do 
			(
				AppendIfUnique foundPaintModifiers thisMod
			)
		)
	)
	
	if (foundPaintModifiers.count == 1) then 
	(
		-- Use existing modifier if only one was found:
		local paintModifier = foundPaintModifiers[1]
	)
	else 
	(
		-- Add new modifier if multiple/none were found:
		local paintModifier = VertexPaint mapChannel:chan name:chanName
	)
	
	for selObj in selObjs where (IsEditPolyMesh selObj) do
	(
		if ((FindItem selObj.modifiers paintModifier) == 0) do
		(
			AddModifier selObj paintModifier
		)
	)
	
	Select selObjs
	
	-- ModPanel.SetCurrentObject only works on one object (you lose your selection if you have more than one selected)
	if (selObjs.count == 1) do 
	(
		ModPanel.SetCurrentObject paintModifier
	)
	
	return OK
)


--TEST
IF FALSE DO 
(
	clearlistener()
	--gc()
	local TimeStart = TimeStamp()
	
	--local val = RsHasCompressedVertChan $.baseobject 9 fix:True
	local copyObj = copy $
	format "Welded verts: %\n" (RsWeldMapBorderVerts copyObj 1 isMapChan:True)
	delete copyObj
	--local val = RsGetVertColourPal $ chan:1 --subObjType:#face subObjs:#{1..getnumfaces $}
	
	--RsCopyVertColours $Sphere002 $Sphere001 matchChannel:5
	--RsCopyVertColours $k_15_02 $k_15_01 matchChannel:5
	
	--print ((RsGetActiveChannels $) as string)
	--RsRemoveClrChans $ KeepChans:#(-2, 0, 1, 5, 9, 13)
	--RsRemoveClrChans $ RemoveChans:#(3)
	--print ((RsGetActiveChannels $) as string)
	
	--RsApplyVertClrChanges #(RsVertClrsEditDef chan:9 action:#Set inputVal:[0,1,0]) allowSoftSelect:True --doCollapse:True
	
	--RsChooseFromColours #((color 25 68 255), (color 255 255 255), (color 0 0 255), (color 0 255 255))
	--RsPickColourFromObj obj chan:0 showOptions:True
	
	/*
	(
		fn GetTerrainVertLookupNoise srcClr vertPos args: = 
		(
			-- Collect four 0-1 weight-values, based on 3d-noise methods:
			local totalWeight = 0.0
			local weights = for noiseShift in args.noiseShifts collect 
			(
				if (noiseShift == undefined) then 0.0 else 
				(
					local val = 1.0 + Noise3 ((vertPos + noiseShift) / args.noiseScale)
					totalWeight += val
					val
				)
			)
			
			-- Legalise weights - they should add up to 1.0:
			weights = for weight in weights collect (weight / totalWeight)
			return [weights[1], weights[2], weights[3]]
		)
		
		local rndSeed = 123565123
		Seed rndSeed
		local noiseShifts = #()
		noiseShifts.count = 4
		for n = #{1,3} do (noiseShifts[n] = random [-1000,-1000,-1000] [1000,1000,1000])
		
		local noiseScale = 1.0
		local editDefs = #(RsVertClrsEditDef chan:9 action:#Custom useVertPosInput:True customFunc:GetTerrainVertLookupNoise customFuncArgs:(DataPair noiseShifts:noiseShifts noiseScale:noiseScale))
		RsApplyVertClrChanges editDefs allowSoftSelect:True
	)
	*/
	
	format "Took % seconds (%)\n" ((TimeStamp() - TimeStart) / 1000.0) (Val as string)
)
