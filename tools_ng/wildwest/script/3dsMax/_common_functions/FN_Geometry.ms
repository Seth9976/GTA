FileIn "FN_Tool.ms"
FileIn "FN_RSTA_string.ms"

/*--------------------------------------------------
Aliased functions - apparently make things run a little quicker if call very frequently
*/--------------------------------------------------

MeshOp_GetMapFace = MeshOp.GetMapFace
MeshOp_GetMapVert = MeshOp.GetMapVert
MeshOp_SetMapVert = MeshOp.SetMapVert
MeshOp_GetNumVerts = MeshOp.GetNumVerts
MeshOp_GetNumFaces = MeshOp.GetNumFaces
MeshOp_SetFaceMatID = SetFaceMatID
MeshOp_GetFaceMatID = GetFaceMatID
MeshOp_GetFaceCenter = MeshOp.GetFaceCenter
MeshOp_GetVert = MeshOp.GetVert
MeshOp_DeleteVerts = MeshOp.DeleteVerts
MeshOp_ApplyUVWMap = MeshOp.ApplyUVWMap
MeshOp_GetMapSupport = MeshOp.GetMapSupport
MeshOp_DeleteIsoMapVertsAll = MeshOp.DeleteIsoMapVertsAll

PolyOp_GetNumFaces = PolyOp.GetNumFaces
PolyOp_GetFaceMatID = PolyOp.GetFaceMatID
PolyOp_SetFaceMatID = PolyOp.SetFaceMatID
PolyOp_GetFaceSelection = PolyOp.GetFaceSelection
PolyOp_GetFacesUsingVert = PolyOp.GetFacesUsingVert
PolyOp_GetFaceEdges = PolyOp.GetFaceEdges
Polyop_GetEdgeFaces = Polyop.GetEdgeFaces
Polyop_GetEdgeVerts = Polyop.GetEdgeVerts
PolyOp_GetFaceVerts = PolyOp.GetFaceVerts
PolyOp_GetVertsByColor = PolyOp.GetVertsByColor
PolyOp_GetMapFace = PolyOp.GetMapFace
PolyOp_GetMapVert = PolyOp.GetMapVert
PolyOp_SetMapFace = PolyOp.SetMapFace
PolyOp_SetMapVert = PolyOp.SetMapVert
PolyOp_GetFaceCenter = PolyOp.GetFaceCenter
PolyOp_CollapseDeadStructs = PolyOp.CollapseDeadStructs
PolyOp_SetNumMapVerts = PolyOp.SetNumMapVerts
PolyOp_GetNumMapVerts = PolyOp.GetNumMapVerts 
PolyOp_GetFaceArea = PolyOp.GetFaceArea
PolyOp_ApplyUVWMap = PolyOp.ApplyUVWMap
PolyOp_GetVert = PolyOp.GetVert

/*--------------------------------------------------
RS*TYPE*_*Get/Set**SubObject*_*Description*

*SubObject*
RSPoly_GetVert_Position
RSPoly_GetFace_SubVertList
RSPoly_GetFace_VertPositionList
RSPoly_GetFaceList_MatID
RSMesh_SetFaceList_MatID
*/--------------------------------------------------

/*--------------------------------------------------------------------------
GEOMETRY FUNCTIONS
---------------------------------------------------------------------------------------------------
RSGeom_* - Will only work on either Editable_Mesh or Editable_Poly objects.
*/--------------------------------------------------------------------------

/*--------------------------------------------------
Returns a list of smoothing groups used on the passed face
*/--------------------------------------------------
fn RSGeom_GetFace_SmoothGroupList InputGeom InputFaceIndex =
(
	local sgroup_val
	local sg_bitarray=#{}
	
	if (classOf InputGeom == editable_mesh) then sgroup_val = getFaceSmoothGroup InputGeom InputFaceIndex
	else sgroup_val = polyop.getFaceSmoothGroup InputGeom InputFaceIndex
	
	if sgroup_val < 0 do
	(
		sg_bitarray[32]=true
		sgroup_val -= 2^31
	)
	
	for i = 1 to 31 do
	(
		sg_bitarray[i] = (mod sgroup_val 2 > .5)
		sgroup_val /= 2
	)
	
	sg_bitarray
)

/*--------------------------------------------------
Returns the material applied to the passed face
*/--------------------------------------------------
fn RSGeom_GetFace_Material InputObject InputFaceIndex =
(
	case ( ClassOf InputObject.Material ) of
	(
		--If it's a multimaterial we'll get the corresponding material by the face MatID
		MultiMaterial:
		(
			SourceMatID = 1
			--Get the current material ID and source material
			if( ClassOf InputObject == Editable_Mesh ) then
			( SourceMatID = MeshOp_GetFaceMatID InputObject InputFaceIndex )
			else
			( SourceMatID = PolyOp_GetFaceMatID InputObject InputFaceIndex )
			
			return InputObject.Material[SourceMatID]
		)
		Default:
		(
			return InputObject.Material
		)	
	)
)

/*--------------------------------------------------
Get a bit array of the all faces
*/--------------------------------------------------
fn RSGeom_SetFace_SmoothGroupList InputGeom InputFaceIndex InputSmoothGroupList =
(
	local sgroup_val = 0
	
	for i in InputSmoothGroupList do sgroup_val += 2^(i-1)
	
	if (classof InputGeom == editable_Mesh) then
		setFaceSmoothGroup InputGeom InputFaceIndex sgroup_val
	else
		polyop.setFaceSmoothGroup InputGeom InputFaceIndex sgroup_val
	
	update InputGeom
)

/*--------------------------------------------------
Returns a face list reduced by the passed percentage
*/--------------------------------------------------
fn RSGeom_GetFaceList_DistanceReduced_WIP InputGeom InputFaceList InputDistance =
(
	--Create our SpatialHashSet
	ProcessedFaceSpatialHashSet = SpatialHashSet() 
	ProcessedFaceSpatialHashSet.CellSize = InputDistance / 2
	ProcessedFaceSpatialHashSet.SetCellSearchBreadth 1
	
	RSPushPrompt "Processing selection..." 
	
	ProcessedFaceList = #()
	for FaceIndex in InputFaceList do
	(
		TargetFaceCenter 
		if( ClassOf InputGeom == Editable_Mesh ) then
		( TargetFaceCenter = MeshOp_GetFaceCenter InputGeom FaceIndex )
		else
		( TargetFaceCenter = PolyOp_GetFaceCenter InputGeom FaceIndex )
		
		SelectFace = True
		ProximateProcessedFaceList = ProcessedFaceSpatialHashSet.GetEntriesWithOffset TargetFaceCenter
		if( ProximateProcessedFaceList != Undefined ) then
		(
			for ProximateProcessedFace in ProximateProcessedFaceList do
			(
				if( Distance ProximateProcessedFace.Position TargetFaceCenter <= InputDistance ) then 
				( 
					SelectFace = False
					exit()
				)
			)
		)
		else ( SelectFace = False )
		
		if( SelectFace ) then 
		( 
			Append ProcessedFaceList FaceIndex 
			ProcessedFaceSpatialHashSet.AddEntry TargetFaceCenter Undefined
		)
	)
	
	RSPopPrompt()
	
	ProcessedFaceSpatialHashSet.Dispose()
	return( ProcessedFaceList as BitArray )
)

/*--------------------------------------------------
Returns a face list from the input face list where all faces are garanteed to be a certain distance 
*/--------------------------------------------------
-- fn RSGeom_GetFaceList_DistanceDistributed InputGeom InputFaceList InputDistance =
-- (
-- 	RSPushPrompt "Processing selection..." 
-- 	
-- 	ProcessedFaceList = #()
-- 	for FaceIndex in InputFaceList do
-- 	(
-- 		TargetFaceCenter 
-- 		if( ClassOf InputGeom == Editable_Mesh ) then
-- 			( TargetFaceCenter = MeshOp_GetFaceCenter InputGeom FaceIndex )
-- 			else
-- 			( TargetFaceCenter = PolyOp_GetFaceCenter InputGeom FaceIndex )
-- 				
-- 		SelectFace = True
-- 		for ProcessedFaceIndex in ProcessedFaceList do
-- 		(
-- 			ProcessedFaceCenter
-- 			if( ClassOf InputGeom == Editable_Mesh ) then
-- 				( ProcessedFaceCenter = MeshOp_GetFaceCenter InputGeom ProcessedFaceIndex )
-- 				else
-- 				( ProcessedFaceCenter = PolyOp_GetFaceCenter InputGeom ProcessedFaceIndex )
-- 			
-- 			if( Distance ProcessedFaceCenter TargetFaceCenter <= InputDistance ) then 
-- 			( 
-- 				SelectFace = False
-- 				exit()
-- 			)
-- 		)

-- 		if( SelectFace ) then 
-- 		( 
-- 			Append ProcessedFaceList FaceIndex 
-- 		)
-- 	)
-- 	
-- 	RSPopPrompt()

-- 	return( ProcessedFaceList as BitArray )
-- )

/*-------------------------------------------------------------------------------------------------
MESH FUNCTIONS
---------------------------------------------------------------------------------------------------
RSMesh_* - Will only work on Editable_Mesh objects.
*/-------------------------------------------------------------------------------------------------

/*--------------------------------------------------
Get a bit array of the all faces
*/--------------------------------------------------
fn RSMesh_GetFaceList_All InputMesh =
(
	return ( InputMesh.Faces as BitArray )
)

/*--------------------------------------------------
Get a bit array of the currently selected faces
*/--------------------------------------------------
fn RSMesh_GetFaceList_Selection InputMesh =
(
	return ( InputMesh.SelectedFaces as BitArray )
)

/*--------------------------------------------------
Converts a named set parameter into a face bit array 
*/--------------------------------------------------
fn RSMesh_GetFaceList_NamedParameter InputMesh InputNamedParameter =
(
	if InputNamedParameter == #All then
	(
		return RSMesh_GetFaceList_All InputMesh
	)
	
	if InputNamedParameter == #Selection then
	(
		return RSMesh_GetFaceList_Selection InputMesh
	)
	
	if InputNamedParameter == #None then
	(
		return #{}
	)
)

/*--------------------------------------------------
Resets the passed channel
*/--------------------------------------------------
fn RSMesh_ResetMapChannel InputMesh InputMapChannel InputMapValue =
(
	--Wipe all faces down to a default
	MeshOp_ApplyUVWMap InputMesh #Face Channel:InputMapChannel
	
	MapVertCount = MeshOp.GetNumMapVerts InputMesh InputMapChannel
	
	--Now go back through and set them
	for MapVertIndex = 1 to MapVertCount do
	(
		MeshOp_SetMapVert InputMesh InputMapChannel MapVertIndex InputMapValue
	)
	
	--Collapse any dead map verts/faces
	MeshOp_DeleteIsoMapVertsAll InputMesh
)

/*--------------------------------------------------
Returns a map value average of all the map verts that the passed face uses on the passed map channel.
*/--------------------------------------------------
fn RSMesh_GetFace_MapValue InputMesh InputFaceIndex InputMapChannel =
(
	--Get the map verts that are used on the passed face
	FaceMapVertPoint3 = MeshOp_GetMapFace InputMesh InputMapChannel InputFaceIndex
	
	--Create an array to store our map values
	MapValueArray = #()
	
	--For each map vert in the point3
	for MapVertIndex = 1 to 3 do
	(
		--Get the map value and add it to the array
		CurrentMapValue = MeshOp_GetMapVert InputMesh InputMapChannel FaceMapVertPoint3[MapVertIndex]
		Append MapValueArray CurrentMapValue
	)
	
	ReturnMapValue = [0,0,0]
	
	for MapValue in MapValueArray do
	(
		ReturnMapValue += MapValue
	) 
	
	return ( ReturnMapValue / MapValueArray.Count )
)	

/*--------------------------------------------------
Sets the passed face to the passed map value on the passed channel.
*/--------------------------------------------------
fn RSMesh_SetFace_MapValue InputMesh InputFaceIndex InputMapChannel InputMapValue =
(
	--Get the map verts that are used on the passed face
	FaceMapVertArray = MeshOp_GetMapFace InputMesh InputMapChannel InputFaceIndex
	
	--For each map vert in the point3
	for MapVertIndex = 1 to 3 do
	(
		--Set the value of the MapVert
		MeshOp_SetMapVert InputMesh InputMapChannel FaceMapVertArray[MapVertIndex] InputMapValue
	)
)

/*--------------------------------------------------
Safe attach. Will preserve the UVs even if there are no verts contained in the Editable_Mesh.
Will also prevent condensing of the UVs which MeshOps forces.
*/--------------------------------------------------
fn RSMesh_Attach AttachTarget AttachSource =	
(
	--First we backup and kill the materials so the MeshOps.Attach doesn't mess up the materials
	MaterialBackup = AttachTarget.Material
	AttachTarget.Material = Undefined
	AttachSource.Material = Undefined
	
	if( MeshOp_GetNumVerts AttachTarget == 0 ) then
	(
		--If the mesh has no data yet we must attach a box, then attach the actual mesh then delete the box. Otherwise we lose UV info.
		TempBox = Box()
		Attach AttachTarget TempBox
		RemoveVertIDBitArray = #{1..AttachTarget.NumVerts}
		Attach AttachTarget AttachSource
		MeshOp_DeleteVerts AttachTarget RemoveVertIDBitArray
	)
	else
	(
		Attach AttachTarget AttachSource
	)
	
	AttachTarget.Material = MaterialBackup
)

/*--------------------------------------------------
Attaches all the meshes in the passed array to the target mesh. 
Uses a chunking algorithm which is vastly faster than sequential attaching.
*/--------------------------------------------------
fn RSMesh_AttachArray AttachTarget AttachSourceArray =
(
	if( AttachSourceArray.Count > 0 ) then
	(
		i = 1
		while AttachSourceArray.Count > 1 do
		(	
			--Attach the current mesh to the next one
			RSMesh_Attach AttachSourceArray[i] AttachSourceArray[i+1]
			DeleteItem AttachSourceArray (i+1)
			i += 1
			
			--If we are now over the bounds of the array then go back to beginning
			if (i + 1) > AttachSourceArray.Count then i = 1
		)
	
	--Finally attach what we are left with
	RSMesh_Attach AttachTarget AttachSourceArray[1]
	)
)

/*--------------------------------------------------
Gets a mesh copy of the object at the current point on the timeline. Very similar to Snapshot but 
breaks the object away from any hierarchies and is more reliable than straight Snapshot which can 
bring across some very strange inherited transforms. Also the standard snapshot seems to blitz the 
objects UVs sometimes. Which is nice.
*/--------------------------------------------------
fn RSMesh_Snapshot InputObj =
(
	ClonedMeshes = #()
	MaxOps.CloneNodes InputObj newNodes:&ClonedMeshes
	
	ReturnMesh = Editable_Mesh()
	ReturnMesh.Transform = InputObj.Transform
	ReturnMesh.Material = InputObj.Material
	RSMesh_Attach ReturnMesh ClonedMeshes[1]
	
	return ReturnMesh
)

/*--------------------------------------------------
Creates a combined snapshot of all the objects in the passed array at the current point on the timeline.
Doesn't honour materials - they will be stripped. Mainly used for creating geometry proxies and raycasting meshes.
*/--------------------------------------------------
fn RSMesh_BasicSnapshotFromArray InputArray RefTransform:(Matrix3 1) =
(
	SnapshotArray = #()
	for SubObj in InputArray do
	(
		CurrentSnaphot = RSMesh_Snapshot SubObj
		CurrentSnaphot.Material = Undefined
		Append SnapshotArray CurrentSnaphot
	)
		
	ReturnMesh = Editable_Mesh()
	ReturnMesh.Transform = RefTransform
	RSMesh_AttachArray ReturnMesh SnapshotArray
	
	return ReturnMesh
)

/*--------------------------------------------------
Checks the mesh for passed material ID
*/--------------------------------------------------
fn RSMesh_HasMaterialID TargetMesh QueryID = 
(
	FaceCount = MeshOp_GetNumfaces TargetMesh
			
	for FaceID = 1 to FaceCount do 
		(
		CurrentMatID = GetFaceMatID TargetMesh FaceID
		if (CurrentMatID == QueryID) then
			(
				return True
			)
		)
		
	return False
)

/*--------------------------------------------------
Returns an array of MaterialIDs used on the TargetMesh
*/--------------------------------------------------
fn RSMesh_GetFaceList_MatIDList InputMesh InputFaceList =
(
	--Check if we have been passed a named parameter #All #Selection #None
	if( ClassOf InputFaceList == Name ) then
	(
		--Convert to proper bitarray
		InputFaceList = RSMesh_GetFaceList_NamedParameter InputMesh InputFaceList
	)
	
	ReturnMaterialIDArray = #()
	
	for FaceIndex in InputFaceList do 
	(
		CurrentMatID = MeshOp_GetFaceMatID InputMesh FaceIndex
		AppendIfUnique ReturnMaterialIDArray CurrentMatID
	)

	return ReturnMaterialIDArray
)	

/*--------------------------------------------------
Returns a face list reduced by the passed percentage
*/--------------------------------------------------
fn RSMesh_GetFaceList_RandomReduced InputMesh InputFaceList InputReductionPercentage =
(
	WorkingFaceList = InputFaceList as Array
	TargetFaceListCount = InputFaceList.Count * InputReductionPercentage
	while( WorkingFaceList.Count > TargetFaceListCount ) do
	(
		RandomIndex = Random 1 WorkingFaceList.Count
		DeleteItem WorkingFaceList RandomIndex
	)
	return( WorkingFaceList as BitArray )
)	

/*--------------------------------------------------
Gets the face BitArray of the passed MatID
*/--------------------------------------------------
fn RSMesh_GetFaceBitArrayByMaterialID TargetMesh QueryID =
(
	FaceBitArray = #{}
	FaceCount = MeshOp_GetNumFaces TargetMesh
	for FaceID = 1 to FaceCount do 
	(
		CurrentMatID = GetFaceMatID TargetMesh FaceID
		if( CurrentMatID == QueryID ) then
		(
			Append FaceBitArray FaceID
		)
	)
	
	return FaceBitArray
)

/*--------------------------------------------------
Changes all the IDs of the passed FaceBitArray to the InputMatID. If FaceBitArray is empty it does all the faces in the mesh.
*/--------------------------------------------------
fn RSMesh_SetMaterialID TargetMesh InputMatID FaceBitArray:#{} =
(
	FaceCount = MeshOp_GetNumfaces TargetMesh
	if( FaceBitArray.Count == 0 ) then
	(
		FaceBitArray = #{1..FaceCount}
	)

	for FaceID in FaceBitArray do 
	(
		SetFaceMatID TargetMesh FaceID InputMatID
	)
)

/*--------------------------------------------------
Applys the passed multimaterial to the passed editable_mesh. Will alter ID(s) appropriately. 
If IDs are out of range or the material is invalid faces will be set to ID 1.
*/--------------------------------------------------
fn RSMesh_ApplyMultiMaterial TargetMesh InputMultiMat =
(
	--Check if material is already applied
	if( TargetMesh.Material == InputMultiMat ) then
	(
		return()
	)
	
	--Store off the source material
	SourceMat = TargetMesh.Material
	
	--Stores all the information about how face matID will get remapped to new MultiMat
	FaceRemapSetArray = #()
	
	--Get the ID for any InvalidMaterialIDs
	InvalidMaterialID = MultiMat_ResolveEquivalentMaterialID InputMultiMat (CreateInvalidMaterial())
	
	case ClassOf SourceMat of
	(
		Rage_Shader:
		(	
			--Get the ID we will need to remap to
			FaceRemapID = MultiMat_ResolveEquivalentMaterialID InputMultiMat SourceMat
			Append FaceRemapSetArray #( FaceRemapID, #{} )
		)
		MultiMaterial:
		(			
			--Get all the material IDs on object
			MaterialIDArray = RSMesh_GetMaterialIDArray TargetMesh
			for MatID in MaterialIDArray do
			(
				--Get the current material. 
				CurrentMaterial = SourceMat[MatID]
				
				--Get the target face bitarray and tentively set the remap ID to invliad
				FaceRemapBitArray = RSMesh_GetFaceBitArrayByMaterialID TargetMesh MatID
				FaceRemapID = InvalidMaterialID
				
				if( ClassOf CurrentMaterial == Rage_Shader ) then
				(
					--Get new remap ID
					FaceRemapID = MultiMat_ResolveEquivalentMaterialID InputMultiMat CurrentMaterial
				)
				
				--Add collected info
				Append FaceRemapSetArray #( FaceRemapID, FaceRemapBitArray )
			)
		)
		Default:
		(
			--Invalid material or out of range.
			Append FaceRemapSetArray #( InvalidMaterialID, #{} )
		)
	)

	--Perform the remapping from info collect above
	for FaceRemapSet in FaceRemapSetArray do
	(
		RSMesh_SetMaterialID TargetMesh FaceRemapSet[1] FaceBitArray:FaceRemapSet[2]
	)
	
	--Finally we apply the material
	TargetMesh.Material = InputMultiMat
)

/*--------------------------------------------------
Get sub vert map value
*/--------------------------------------------------
fn RSMesh_GetSubVert_MapValue InputMesh InputVertIndex InputFaceIndex InputMapChannel =
(
	local FaceVertIndices = GetFace InputMesh InputFaceIndex
	local FaceVertIndexList = #()
	
	for i = 1 to 3 do append FaceVertIndexList FaceVertIndices[i]
	
	local MapVertIndex = findItem FaceVertIndexList InputVertIndex
	
	if( MapVertIndex != 0 ) then
	(
		MapVertList = Meshop.GetMapFace InputMesh InputMapChannel InputFaceIndex
		MapValue = Meshop.GetMapVert InputMesh InputMapChannel MapVertList[MapVertIndex]
		return MapValue
	)
	else
	(
		return Undefined
	)
)

/*--------------------------------------------------
Sets sub vert map value
meshop.deleteIsoMapVertsAll InputMesh --refresh the mesh to see the vertex colors after the operation
*/--------------------------------------------------
fn RSMesh_SetSubVert_MapValue InputMesh InputVertIndex InputFaceIndex InputMapChannel InputMapValue =
(
	local FaceVertIndices = GetFace InputMesh InputFaceIndex
	local FaceVertIndexList = #()
	
	for i = 1 to 3 do append FaceVertIndexList FaceVertIndices[i]
	
	MapVertIndex = FindItem FaceVertIndexList InputVertIndex
	
	if (MapVertIndex != 0) then
	(
		MapVertList = meshop.GetMapFace InputMesh InputMapChannel InputFaceIndex
		meshop.SetMapVert InputMesh InputMapChannel MapVertList[MapVertIndex] InputMapValue
	)
)

/*--------------------------------------------------
Gets the average map value of all the sub verts connected to the passed vert for editable_mesh
*/--------------------------------------------------
fn RSMesh_GetVert_MapValue InputMesh InputVertIndex InputMapChannel =
(
	local FaceList = meshop.GetFacesUsingVert InputMesh InputVertIndex
	local SubVertMapValueList = #()
	local SubVertMapValueSum = [0,0,0]
	
	for FaceIndex in FaceList do
	(
		Append SubVertMapValueList (RSMesh_GetSubVert_MapValue InputMesh InputVertIndex FaceIndex InputMapChannel)
	)	
	
	for SubVertMapValue in SubVertMapValueList do
	(
		SubVertMapValueSum = SubVertMapValueSum + SubVertMapValue
	)
	
	return (SubVertMapValueSum / SubVertMapValueList.Count)
)

/*--------------------------------------------------
Sets map value of all the sub verts connected to the passed vert for editable_mesh
use meshop.deleteIsoMapVertsAll InputMesh to refresh map values on InputMesh
*/--------------------------------------------------
fn RSMesh_SetVert_MapValue InputMesh InputVertIndex InputMapChannel InputMapValue =
(
	FaceList = meshop.GetFacesUsingVert InputMesh InputVertIndex
	
	for FaceIndex in FaceList do
	(
		RSMesh_SetSubVert_MapValue InputMesh InputVertIndex FaceIndex InputMapChannel InputMapValue
	)
)

/*--------------------------------------------------
Returns an array of all the positions of the verts in the passed face
*/--------------------------------------------------
fn RSMesh_GetFace_VertPositionList InputMesh InputFaceIndex =
(
	VertPositionList = #()
	VertIndexList = GetFace InputMesh InputFaceIndex
	
	for VertIndex = 1 to 3 do
	(
		VertPosition = MeshOp_GetVert InputMesh VertIndexList[VertIndex]
		Append VertPositionList VertPosition
	)
	
	return VertPositionList
)

/*--------------------------------------------------
Returns a bitarray of faces that are duplicated. Takes a threshold as input.
Note this operation can take some time on meshes with high face counts.
*/--------------------------------------------------
fn RSMesh_GetFaceList_Duplicated InputMesh Threshold:0.005 =
(
	FaceList = RSMesh_GetFaceList_All InputMesh
	FaceMatchList = #{}
	
	CellSize = 0.1
	if( Threshold > CellSize ) then
	(
		CellSize = Threshold
	)
	FaceSpatialHashSet = SpatialHashSet CellSize:CellSize
	
	for FaceIndex in FaceList do
	(
		FaceCenter = MeshOp_GetFaceCenter InputMesh FaceIndex
		FaceSpatialHashSet.AddEntry FaceCenter FaceIndex
	)
	
	for FaceIndex in FaceList do
	(			
		FaceCenter = MeshOp_GetFaceCenter InputMesh FaceIndex
		EntryList = FaceSpatialHashSet.GetEntriesWithOffset FaceCenter
		
		for Entry in EntryList do
		(
			--Get entry face index 
			EntryFaceIndex = Entry.Value
			
			if( EntryFaceIndex != FaceIndex and ( Distance Entry.Position FaceCenter ) <= Threshold ) then
			(
				FaceAVertPositionList = RSMesh_GetFace_VertPositionList InputMesh FaceIndex
				FaceBVertPositionList = RSMesh_GetFace_VertPositionList InputMesh EntryFaceIndex
				
				FacesMatch = true
				
				for FaceAVertPosition in FaceAVertPositionList do
				(
					VertMatched = false
					for FaceBVertPosition in FaceBVertPositionList do
					(
						if( ( Distance FaceAVertPosition FaceBVertPosition ) <= Threshold ) then
						(
							VertMatched = true
						)
					)
					
					if not( VertMatched ) then
					(
						FacesMatch = false
						exit()
					)
				)
				
				if( FacesMatch) then
				(
					FaceMatchList += #{ Entry.Value, FaceIndex }
				)
			)
		)
	)
	
	return FaceMatchList
)

/*-------------------------------------------------------------------------------------------------
POLY FUNCTIONS
---------------------------------------------------------------------------------------------------
RSPoly_* - Will only work on Editable_Poly objects.
*/-------------------------------------------------------------------------------------------------

/*--------------------------------------------------
Returns a list of MaterialIDs used on the TargetPoly
*/--------------------------------------------------
fn RSPoly_GetFaceList_MatIDList InputPoly InputFaceList =
(
	--Check if we have been passed a named parameter #All #Selection #None
	if( ClassOf InputFaceList == Name ) then
	(
		--Convert to proper bitarray
		InputFaceList = RSPoly_GetFaceList_NamedParameter InputPoly InputFaceList
	)
	
	ReturnMaterialIDArray = #()
	
	for FaceIndex in InputFaceList do 
	(
		CurrentMatID = Polyop_GetFaceMatID InputPoly FaceIndex
		AppendIfUnique ReturnMaterialIDArray CurrentMatID
	)

	return ReturnMaterialIDArray
)

/*--------------------------------------------------
Applys the passed multimaterial to the passed editable_poly. Will alter ID(s) appropriately. 
If IDs are out of range or the material is invalid polys will be set to ID 1.
*/--------------------------------------------------
fn RSPoly_ApplyMultiMaterial InputPoly InputMultiMat =
(
	--Check if material is already applied
	if( InputPoly.Material == InputMultiMat ) then
	(
		return()
	)
	
	--Store off the source material
	SourceMat = InputPoly.Material
	
	--Stores all the information about how face matID will get remapped to new MultiMat
	FaceRemapSetArray = #()
	
	--Get the ID for any InvalidMaterialIDs
	InvalidMaterialID = MultiMat_ResolveEquivalentMaterialID InputMultiMat (CreateInvalidMaterial())
	
	case ClassOf SourceMat of
	(
		Rage_Shader:
		(	
			--Get the ID we will need to remap to
			FaceRemapID = MultiMat_ResolveEquivalentMaterialID InputMultiMat SourceMat
			Append FaceRemapSetArray #( FaceRemapID, #All )
		)
		MultiMaterial:
		(			
			--Get all the material IDs on object
			MaterialIDArray = RSPoly_GetFaceList_MatIDList InputPoly #All
			for MatID in MaterialIDArray do
			(
				--Get the current material. 
				CurrentMaterial = SourceMat[MatID]
				
				--Get the target face bitarray and tentively set the remap ID to invliad
				FaceRemapList = RSPoly_GetMatID_FaceList InputPoly MatID
				FaceRemapID = InvalidMaterialID
				
				if( ClassOf CurrentMaterial == Rage_Shader ) then
				(
					--Get new remap ID
					FaceRemapID = MultiMat_ResolveEquivalentMaterialID InputMultiMat CurrentMaterial
				)
				
				--Add collected info
				Append FaceRemapSetArray #( FaceRemapID, FaceRemapList )
			)
		)
		Default:
		(
			--Invalid material or out of range.
			Append FaceRemapSetArray #( InvalidMaterialID, #All )
		)
	)

	--Perform the remapping from info collect above
	for FaceRemapSet in FaceRemapSetArray do
	(
		RSPoly_SetFaceList_MatID InputPoly FaceRemapSet[2] FaceRemapSet[1]
	)
	
	--Finally we apply the material
	InputPoly.Material = InputMultiMat
)

/*--------------------------------------------------
Sets the facelist to the passed material ID
*/--------------------------------------------------
fn RSPoly_SetFaceList_MatID InputPoly InputFaceList InputMatID =
(
	PolyOp_SetFaceMatID InputPoly InputFaceList InputMatID
)
	
/*--------------------------------------------------
Get a facelist by material ID
*/--------------------------------------------------
fn RSPoly_GetMatID_FaceList InputPoly InputQueryID =
(
	FaceList = #{}
	FaceCount = PolyOp_GetNumFaces InputPoly
	for FaceID = 1 to FaceCount do 
	(
		CurrentMatID = PolyOp_GetFaceMatID InputPoly FaceID
		if( CurrentMatID == InputQueryID ) then
		(
			Append FaceList FaceID
		)
	)
	
	return FaceList
)

/*--------------------------------------------------
Get a bit array of the all faces
*/--------------------------------------------------
fn RSPoly_GetFaceList_All InputPoly =
(
	return ( InputPoly.Faces as BitArray )
)

/*--------------------------------------------------
Get a bit array of the currently selected faces
*/--------------------------------------------------
fn RSPoly_GetFaceList_Selection InputPoly =
(
	return ( InputPoly.SelectedFaces as BitArray )
)

/*--------------------------------------------------
Converts a named set parameter into a face bit array 
*/--------------------------------------------------
fn RSPoly_GetFaceList_NamedParameter InputPoly InputNamedParameter =
(
	if InputNamedParameter == #All then
	(
		return RSPoly_GetFaceList_All InputPoly
	)
	
	if InputNamedParameter == #Selection then
	(
		return RSPoly_GetFaceList_Selection InputPoly
	)
	
	if InputNamedParameter == #None then
	(
		return #{}
	)
)

/*--------------------------------------------------
Returns a face list from the input face list where all faces are garanteed to be a certain distance 
*/--------------------------------------------------
fn RSPoly_GetFaceList_DistanceDistributed InputPoly InputFaceList InputDistance =
(
	RSPushPrompt "Processing selection..." 
	
	ProcessedFaceList = #()
	for FaceIndex in InputFaceList do
	(
		FaceCenter = PolyOp_GetFaceCenter InputPoly FaceIndex
		
		FaceVertList = PolyOp.GetFaceVerts InputPoly FaceIndex
		FaceLargerThanDistance = True
		for FaceVertIndex in FaceVertList do
		(
			FaceVert = PolyOp.GetVert InputPoly FaceVertIndex
			if( Distance FaceVert FaceCenter <= InputDistance ) then
			(
				FaceLargerThanDistance = False
				exit()
			)
		)
		if( FaceLargerThanDistance ) then 
		( 
			Append ProcessedFaceList FaceIndex
			continue() 
		)
		
		SelectFace = True
		for ProcessedFaceIndex in ProcessedFaceList do
		(
			ProcessedFaceCenter = PolyOp_GetFaceCenter InputPoly ProcessedFaceIndex
			
			if( Distance ProcessedFaceCenter FaceCenter <= InputDistance ) then 
			( 
				SelectFace = False
				exit()
			)
		)

		if( SelectFace ) then 
		( 
			Append ProcessedFaceList FaceIndex 
		)
	)
	
	RSPopPrompt()

	return( ProcessedFaceList as BitArray )
)


/*--------------------------------------------------
	Returns a pair of verts which form the internal edge of a requested poly quad
*/--------------------------------------------------
fn RSPoly_GetPolyInternalEdgeVerts polyObj faceIdx =
(
	if not (polyop.getFaceDeg polyObj faceIdx == 4) then
	(
		return #{}
	)
	
	local polyverts = polyop.getVertsUsingFace polyObj faceIdx
	
	local meshfaces = meshop.getFacesUsingVert polyObj.mesh polyverts
	
	local meshfaceverts = #()
 	for face in (meshfaces as array) do
 	(
 		append meshfaceverts (DataPair index:face verts:(meshop.getVertsUsingFace polyObj.mesh face))
 	)
	
	local polytris = #()
	for item in meshfaceverts do
	(
		local intersection = polyverts * item.verts
		if intersection.numberset == 3 then 	--its a tri
		(
			append polytris item.index
		)
	)
	
	
	--now find the common edge
	local commonEdges = #()
	for face in polytris do
	(
		append commonEdges (meshop.getedgesusingface polyObj.mesh face)
	)
	
	local commonverts = (meshop.getVertsUsingEdge polyObj.mesh commonEdges[1]) * (meshop.getVertsUsingEdge polyObj.mesh commonEdges[2])
	
	commonverts
	
)

/*--------------------------------------------------
Functions that related to map channel data. 
Allows us to work woth UVW/Color values interchangably.
If we want to work with colors they should be clamped to [1,1,1] (White). 
So [255,0,0] is not red and will not give the result expected - [1,0,0] will be red.

MapValue = Point3 or Color or UVW

It is important to note that if you set the MapValue of a face using these functions it may also
alter the map value of adjoining face in the uv space. If they are 'stitched' together. The work around 
for this is to add a UVW map modifier to the poly object you are editing and set the mapping to 'face'. 
This breaks away every face into it's own UV island and allows us to safely set a face's map value 
without affecting other faces. ALternatively using the UVW Xform tool has a similar result.
*/--------------------------------------------------	
/*--------------------------------------------------
Gets a bitarray of all the faces which have the passed map value applied
*/--------------------------------------------------
fn RSPoly_GetFaceList_MapValue InputPoly InputSearchMapValue InputMapChannel InputTolerance =
(
-- 		FaceCount = PolyOp.GetNumFaces InputPoly
-- 		ReturnFaceBitArray = #{}
-- 		
-- 		for CurrentFaceIndex = 1 to FaceCount do
-- 		(
-- 			CurrentFaceMapValue = RSPoly_GetFace_MapValue InputPoly CurrentFaceIndex InputMapChannel
-- 			if( CurrentFaceMapValue == InputSearchMapValue ) then
-- 			(
-- 				Append ReturnFaceBitArray CurrentFaceIndex
-- 			)
-- 		)
-- 		
-- 		return ReturnFaceBitArray
			
	--Get all the verts which have the passed map value
	AffectedVertBitArray = PolyOp_GetVertsByColor InputPoly InputSearchMapValue InputTolerance InputTolerance InputTolerance Channel:InputMapChannel
	ReturnFaceList = #{}
	
	--Get face count and start iterating through them
	FaceCount = PolyOp_GetNumFaces InputPoly
	for CurrentFaceIndex = 1 to FaceCount do
	(
		--Get the verts that compose this face
		CurrentVertBitArray = (PolyOp_GetFaceVerts InputPoly CurrentFaceIndex) as BitArray
		
		--If this face's verts all have the passed map value then we should add it to the return array
		--We do this by comparing the bit arrays. One is whole contained in the other we will be returned an empty array.
		if( (CurrentVertBitArray - AffectedVertBitArray).IsEmpty ) then
		(
			Append ReturnFaceList CurrentFaceIndex
		)
	)
	
	--Return the faces which have the passed MapValue
	return ReturnFaceList
)
	
/*--------------------------------------------------
Returns a map value average of all the map verts composing the passed face on the passed map channel.
*/--------------------------------------------------
fn RSPoly_GetFace_MapValue InputPoly InputFaceIndex InputMapChannel =
(
	--Get the map verts that are used on the passed face
	FaceMapVertArray = PolyOp_GetMapFace InputPoly InputMapChannel InputFaceIndex
	
	--Create an array to store our map values
	MapValueArray = #()
	
	--For each map vert 
	for MapVertIndex in FaceMapVertArray do
	(
		--Get the map value and add it to the array
		CurrentMapValue = PolyOp_GetMapVert InputPoly InputMapChannel MapVertIndex
		Append MapValueArray CurrentMapValue
	)
	
	ReturnMapValue = [0,0,0]
	for MapValue in MapValueArray do
	(
		ReturnMapValue += MapValue
	)
	
	return ( ReturnMapValue /  MapValueArray.Count )
)	

/*--------------------------------------------------
Sets the passed face to the passed map value on the passed channel.
*/--------------------------------------------------
fn RSPoly_SetFace_MapValue InputPoly InputFaceIndex InputMapChannel InputMapValue =
(
	--Get the map verts that are used on the passed face
	FaceMapVertArray = PolyOp_GetMapFace InputPoly InputMapChannel InputFaceIndex
	
	--For each map vert 
	for MapVertIndex in FaceMapVertArray do
	(
		--Set the value of the MapVert
		PolyOp_SetMapVert InputPoly InputMapChannel MapVertIndex InputMapValue
	)
)
/*--------------------------------------------------
Randomises map values for every face across the input poly
*/--------------------------------------------------
fn RSPoly_RandomMapValues InputPoly InputMapChannel =
(
	--Get face count
	FaceCount = GetNumFaces InputPoly

	--Wipe all faces down to a default
	PolyOp_ApplyUVWMap InputPoly #Face Channel:InputMapChannel
	
	--Now go back through and set them
	for FaceIndex = 1 to FaceCount do
	(
		X = ( Random 0 255 as Float ) / 255.0
		Y = ( Random 0 255 as Float ) / 255.0
		Z = ( Random 0 255 as Float ) / 255.0
		RandomMapValue = [  X,Y,Z ]
		RSPoly_SetFace_MapValue InputPoly FaceIndex InputMapChannel RandomMapValue
	)
	
	PolyOp_CollapseDeadStructs InputPoly
)

/*--------------------------------------------------
Resets the passed channel and floods it with the passed map value 
*/--------------------------------------------------
fn RSPoly_ResetMapChannel InputPoly InputMapChannel InputMapValue =
(
	--Wipe all faces down to a default
	PolyOp_ApplyUVWMap InputPoly #Face Channel:InputMapChannel
	
	MapVertCount = PolyOp.GetNumMapVerts InputPoly InputMapChannel
	
	--Now go back through and set them
	for MapVertIndex = 1 to MapVertCount do
	(
		PolyOp_SetMapVert InputPoly InputMapChannel MapVertIndex InputMapValue
	)
	
	--Collapse any dead map verts/faces
	PolyOp_CollapseDeadStructs InputPoly
)


/*--------------------------------------------------
Sets up each face to be completely unique in map space
*/--------------------------------------------------
fn RSPoly_MakeMapSpaceUnique InputPoly InputMapChannel =
(
	--Get face count
	FaceCount = GetNumFaces InputPoly
	
	--First we record old map values
	FaceMapValueList = #()
	FaceMapValueList[FaceCount] = undefined
	for FaceIndex = 1 to FaceCount do
	(
		--Get current average map value of face
		FaceMapValue = RSPoly_GetFace_MapValue InputPoly FaceIndex InputMapChannel
		
		FaceMapValueList[FaceIndex] = FaceMapValue
	)

	--Wipe all faces down to a default
	PolyOp_ApplyUVWMap InputPoly #Face Channel:InputMapChannel
	
	--Now go back through and set them
	for FaceIndex = 1 to FaceCount do
	(
		RSPoly_SetFace_MapValue InputPoly FaceIndex InputMapChannel FaceMapValueList[FaceIndex]
	)
	
	PolyOp_CollapseDeadStructs InputPoly
)

/*--------------------------------------------------
Sets all the faces in the passed bitarray to the passed map value on the passed channel.
*/--------------------------------------------------
fn RSPoly_SetFaceList_MapValue InputPoly InputFaceList InputMapChannel InputMapValue =
(
	--Check if we have been passed a named parameter #All #Selection #None
	if( ClassOf InputFaceList == Name ) then
	(
		--Convert to proper bitarray
		InputFaceList = RSPoly_GetFaceList_NamedParameter InputPoly InputFaceList
	)

	--For each face in the bit array.
	for FaceIndex in InputFaceList do
	(
		--Set the map value on the face
		RSPoly_SetFace_MapValue InputPoly FaceIndex InputMapChannel InputMapValue
	)
)

/*--------------------------------------------------
Get sub vert map value
*/--------------------------------------------------
fn RSPoly_GetSubVert_MapValue InputPoly InputVertIndex InputFaceIndex InputMapChannel =
(
	FaceVertIndexList = PolyOp_GetFaceVerts InputPoly InputFaceIndex
	
	MapVertIndex = FindItem FaceVertIndexList InputVertIndex
	
	if( MapVertIndex != 0 ) then
	(
		MapVertList = PolyOp_GetMapFace InputPoly InputMapChannel InputFaceIndex
		MapValue = PolyOp_GetMapVert InputPoly InputMapChannel MapVertList[MapVertIndex]
		return MapValue
	)
	else
	(
		return Undefined
	)
)

/*--------------------------------------------------
Sets sub vert map value
use polyop.CollapseDeadStructs InputPoly to refresh new map colours
*/--------------------------------------------------
fn RSPoly_SetSubVert_MapValue InputPoly InputVertIndex InputFaceIndex InputMapChannel InputMapValue =
(
	FaceVertIndexList = PolyOp_GetFaceVerts InputPoly InputFaceIndex
	
	MapVertIndex = FindItem FaceVertIndexList InputVertIndex
	
	if( MapVertIndex != 0 ) then
	(
		MapVertList = PolyOp_GetMapFace InputPoly InputMapChannel InputFaceIndex
		PolyOp_SetMapVert InputPoly InputMapChannel MapVertList[MapVertIndex] InputMapValue
	)
)

/*--------------------------------------------------
Gets the average map value of all the sub verts connected to the passed vert
*/--------------------------------------------------
fn RSPoly_GetVert_MapValue InputPoly InputVertIndex InputMapChannel =
(
	FaceList = PolyOp_GetFacesUsingVert InputPoly InputVertIndex
	
	SubVertMapValueList = #()
	for FaceIndex in FaceList do
	(
		Append SubVertMapValueList (RSPoly_GetSubVert_MapValue InputPoly InputVertIndex FaceIndex InputMapChannel)
	)
	
	SubVertMapValueSum = [0,0,0]
	for SubVertMapValue in SubVertMapValueList do
	(
		SubVertMapValueSum = SubVertMapValueSum + SubVertMapValue
	)
	
	return ( SubVertMapValueSum / SubVertMapValueList.Count )
)

/*--------------------------------------------------
Sets map value of all the sub verts connected to the passed vert
use polyop.CollapseDeadStructs InputPoly
*/--------------------------------------------------
fn RSPoly_SetVert_MapValue InputPoly InputVertIndex InputMapChannel InputMapValue =
(
	FaceList = PolyOp_GetFacesUsingVert InputPoly InputVertIndex
	
	for FaceIndex in FaceList do
	(
		RSPoly_SetSubVert_MapValue InputPoly InputVertIndex FaceIndex InputMapChannel InputMapValue
	)
)

/*--------------------------------------------------
Returns an array of all the positions of the verts in the passed face
*/--------------------------------------------------
fn RSPoly_GetFace_VertPositionList InputPoly InputFaceIndex =
(
	VertPositionList = #()
	VertIndexList = PolyOp_GetFaceVerts InputPoly InputFaceIndex
	
	for VertIndex in VertIndexList do
	(
		VertPosition = PolyOp_GetVert InputPoly VertIndex
		Append VertPositionList VertPosition
	)
	
	return VertPositionList
)

/*--------------------------------------------------
Returns the a list of edges that sit on the border (outer edges) of the passed face list
*/--------------------------------------------------
fn RSPoly_GetFaceList_BorderEdgeList InputPoly InputFaceList =
(
	ReturnEdgeList = #{}
	TrackingEdgeList = #{}
	
	--Go through each face
	for FaceIndex in InputFaceList do
	(
		--Collect all the edges
		FaceEdgeList = PolyOp_GetFaceEdges InputPoly FaceIndex
		
		--For each of our face edges
		for FaceEdge in FaceEdgeList do
		(

			if TrackingEdgeList[FaceEdge] then
			(
				--If the face edge is already on the tracking edge 
				--list then this must be the second or more occurance of the edge 
				--so we need to make sure it doesn't appear in the return edge list. 
				ReturnEdgeList[FaceEdge] = False
			)
			else
			(
				--If it's not in the trackng edge list then this is the first time 
				--we have encountered the edge so we tentively add it the return edge list.
				ReturnEdgeList[FaceEdge] = True
			)
			
			--Regardless we add the edge to the tracking list
			TrackingEdgeList[FaceEdge] = True
		)
	)

	--Return the edge list
	return ReturnEdgeList
)

----------------------------------------------------------------------------------------------
-- Returns bitarray of verts surrounding the passed face-list
--	onlyBetween:True - We will only return verts shared by faces and other faces
----------------------------------------------------------------------------------------------
fn RsGeom_GetFaceBorderVerts obj faces onlyBetween:False = 
(
	local ObjOp = (RsMeshPolyOp obj)
	if (ObjOp == Undefined) do return Undefined
	
	-- Make sure faces-list is full-length, otherwise (-faces) might not be correct:
	faces.count = (ObjOp.GetNumFaces obj)
	
	-- Get verts used by requested faces, and by other faces:
	local theseFacesVerts = ObjOp.GetVertsUsingFace obj (faces)
	local notTheseFacesVerts = ObjOp.GetVertsUsingFace obj (-faces)
	
	-- Gets verts shared by the two sets of faces:
	local borderVerts = (theseFacesVerts * notTheseFacesVerts)
	notTheseFacesVerts.count = 0
	
	-- Add in faces' open-edge verts:
	if (not onlyBetween) do 
	(
		-- Find faces' open-edge verts:
		local outerEdges = ObjOp.GetOpenEdges obj
		local outerVerts = ObjOp.GetVertsUsingEdge obj outerEdges
		outerVerts *= theseFacesVerts
		outerEdges.count = 0
		
		-- Add open-edge verts to border:
		if (outerVerts.numberSet != 0) do 
		(
			borderVerts += outerVerts
		)
	)
	
	theseFacesVerts.count = 0
	
	return borderVerts
)


/*--------------------------------------------------
Returns the a list of faces that sit on the border (outer edges) of the passed face list but also appear within the original passed face list (internal)
*/--------------------------------------------------
fn RSPoly_GetFaceList_InternalBorderFaceList InputPoly InputFaceList =
(
	BorderEdgeList = RSPoly_GetFaceList_BorderEdgeList InputPoly InputFaceList
	BorderFaceList = PolyOp.GetFacesUsingEdge InputPoly BorderEdgeList
	
	ReturnFaceList = InputFaceList * BorderFaceList
	
	return ReturnFaceList
)

/*--------------------------------------------------
Shrinks the passed facelist
*/--------------------------------------------------
fn RSPoly_GetFaceList_Reduced InputPoly InputFaceList =
(
	BorderVertList = RsGeom_GetFaceBorderVerts InputPoly InputFaceList
	BorderFaceList = PolyOp.GetFacesUsingVert InputPoly BorderVertList
	ReturnFaceList = InputFaceList - BorderFaceList
	
	return ReturnFaceList
)

/*--------------------------------------------------
Returns the combined area of the faces in the passed list
*/--------------------------------------------------
fn RSPoly_GetFaceList_Area InputPoly InputFaceList =
(
	ReturnFaceArea = 0.0
	
	for FaceIndex in InputFaceList do
	(
		ReturnFaceArea += ( PolyOp.GetFaceArea InputPoly FaceIndex )
	)
	
	return ReturnFaceArea
)

/*--------------------------------------------------
Returns the length of the passed edge
*/--------------------------------------------------
fn RSPoly_GetEdge_Length InputPoly InputEdgeIndex =
(
	EdgeVertList = PolyOp.GetEdgeVerts InputPoly InputEdgeIndex
	EdgeVertA = PolyOp.GetVert InputPoly EdgeVertList[1]
	EdgeVertB = PolyOp.GetVert InputPoly EdgeVertList[2]
	return ( Distance EdgeVertA EdgeVertB )
)

/*--------------------------------------------------
Returns the combined length of the passed edge list
*/--------------------------------------------------
fn RSPoly_GetEdgeList_Length InputPoly InputEdgeList =
(
	ReturnEdgeLength = 0.0
	
	for EdgeIndex in InputEdgeList do
	(
		ReturnEdgeLength += ( RSPoly_GetEdge_Length InputPoly EdgeIndex )
	)
	
	return ReturnEdgeLength
)

/*--------------------------------------------------
Reduces the passed face list by a passed distance. Returns a new face list. Target distances should be in metres.
*/--------------------------------------------------
fn RSPoly_GetFaceList_DistanceReduced InputPoly InputFaceList InputTargetDistanceReduction =
(
	--Get starting border edge list from input face list
	BorderEdgeList = RSPoly_GetFaceList_BorderEdgeList InputPoly InputFaceList
	
	--Get the total length of all the border edges
	BorderEdgeListLength = RSPoly_GetEdgeList_Length InputPoly BorderEdgeList
	
	--Get the starting facelist area
	CurrentFaceListArea = RSPoly_GetFaceList_Area InputPoly InputFaceList

	--Get the target area reduction value
	TargetAreaReduction = CurrentFaceListArea - ( BorderEdgeListLength * InputTargetDistanceReduction )
	
	CurrentFaceList = Copy InputFaceList
	if TargetAreaReduction > 0 then
	(
		while CurrentFaceListArea > TargetAreaReduction do
		(
			CurrentFaceList = RSPoly_GetFaceList_Reduced InputPoly CurrentFaceList
			CurrentFaceListArea = RSPoly_GetFaceList_Area InputPoly CurrentFaceList
		)
	)
	else
	(
		return #{}
	)
	
	return CurrentFaceList
)


/*--------------------------------------------------
Struct is only used with the RSPoly_GetFaceList_DistanceReduced_SLOW
*/--------------------------------------------------
struct WeightedEdge
(
	Parent,
	Index,
	Length,
	Weight,
	
	
	HasBeenProcessed = false
)

/*--------------------------------------------------
Reduces the passed face list by a passed distance. Returns a new face list. Target distances should be in metres.
More acurate but slower.
*/--------------------------------------------------
fn RSPoly_GetFaceList_DistanceReduced_SLOW InputPoly InputFaceList InputTargetDistanceReduction InputThreshold: 1.0 =
(
	--Get starting border edge list from input face list
	BorderEdgeList = RSPoly_GetFaceList_BorderEdgeList InputPoly InputFaceList
	
	--Get the total length of all the border edges
	BorderEdgeListLength = RSPoly_GetEdgeList_Length InputPoly BorderEdgeList
	
	--Get the target area reduction value
	TargetAreaReduction = BorderEdgeListLength * InputTargetDistanceReduction
	
	--Work out how much weight should be added per 1m
	BorderEdgeWeightMultiplier = TargetAreaReduction / BorderEdgeListLength
	
	--Create a working border edge list
	WorkingEdgeList = #()
	
	--For each border edge
	for BorderEdgeIndex in BorderEdgeList do
	(
		--Get border length
		BorderEdgeLength = RSPoly_GetEdge_Length InputPoly BorderEdgeIndex
		
		--Using the length get the weight we need to assign to the edge
		BorderEdgeWeight = BorderEdgeLength * BorderEdgeWeightMultiplier
		
		--Create our WeightedEdge for this edge
		CurrentWorkingEdge = WeightedEdge Index:BorderEdgeIndex Weight:BorderEdgeWeight
		Append WorkingEdgeList CurrentWorkingEdge
	)
	
	--While we still have edges that can be walked
	ProcessedSomeEdges = True
	TrackingFaceList = InputFaceList
	while ProcessedSomeEdges do
	(	
		--Setup for another pass
		ProcessedSomeEdges = False
		
		--Get the internal border faces
		TargetFaceList = RSPoly_GetFaceList_InternalBorderFaceList InputPoly TrackingFaceList
		
		--For each face
		for TargetFaceIndex in TargetFaceList do
		(
			--Get a list of all edges that use the face 
			TargetFaceEdgeList = ( PolyOp.GetFaceEdges InputPoly TargetFaceIndex ) as BitArray
			ProcessEdgeList = #( )
			for WorkingEdge in WorkingEdgeList do
			(
				--If the edge is used by the target face then add it to our processing list
				if TargetFaceEdgeList[ WorkingEdge.Index ] then
				(
					Append ProcessEdgeList WorkingEdge
				)					
			)
			
			--Add up the area values stored on each of the process edges
			ProcessEdgeListWeight = 0.0
			for ProcessEdge in ProcessEdgeList do
			(
				ProcessEdgeListWeight += ProcessEdge.Weight
			)

			--Get the area of the target face
			TargetFaceArea = PolyOp.GetFaceArea InputPoly TargetFaceIndex
			
			--If the combined weight value of all edges is larger than the internal face area 
			if( ProcessEdgeListWeight / TargetFaceArea > InputThreshold ) then
			(
				--Subtract the area of the face from the combined weight value 
				NewEdgeListWeight = ProcessEdgeListWeight - TargetFaceArea
				
				--Get the edges that the face uses that are not on the working edge list ( new edges )
				NewEdgeList = #()
				for TargetFaceEdgeIndex in TargetFaceEdgeList do
				(
					--See if the edge is on our process list
					MatchingEdgeList = for WorkingEdge in WorkingEdgeList where WorkingEdge.Index == TargetFaceEdgeIndex collect WorkingEdge
					if( MatchingEdgeList.Count == 0 ) then
					(
						Append NewEdgeList TargetFaceEdgeIndex
					)
				)
				
				--Get the total length of all the new edges
				NewEdgeListLength = RSPoly_GetEdgeList_Length InputPoly NewEdgeList
				
				--Work out how much weight should be added per 1m
				NewEdgeWeightMultiplier = NewEdgeListWeight / NewEdgeListLength
				
				--Add entry to working list with the edge and the area weight ( based on edge length )
				for NewEdgeIndex in NewEdgeList do
				(
					NewEdgeLength = RSPoly_GetEdge_Length InputPoly NewEdgeIndex
					NewWorkingEdge = WeightedEdge Index:NewEdgeIndex Weight:( NewEdgeLength * NewEdgeWeightMultiplier)
					Append WorkingEdgeList NewWorkingEdge
				)
				
				--Take the face off the face list
				TrackingFaceList[ TargetFaceIndex ] = False
				
				--Remove the processed edges from the list
				for ProcessEdge in ProcessEdgeList do
				(
					ProcessEdgeIndex = FindItem WorkingEdgeList ProcessEdge
					DeleteItem WorkingEdgeList ProcessEdgeIndex
				) 
				
				--Set that we have processed some edges
				ProcessedSomeEdges = True
			)			
		)
	)

	--Return the face list
	return TrackingFaceList
)
	
/*--------------------------------------------------
Copies map value information between a set of source polys and a target poly
*/--------------------------------------------------
fn RSPoly_CopyMapValueInformation InputSourcePolyList InputTargetPoly InputSourceChannel InputTargetChannel =
(
	InputSourcePolyList = MakeUniqueArray InputSourcePolyList
	
	SourceSpatialHashSet = SpatialHashSet() 
	SourceSpatialHashSet.SetCellSearchBreadth 1
	
	for SourcePoly in InputSourcePolyList do
	(
		VertCount = GetNumVerts SourcePoly
		for VertIndex = 1 to VertCount do
		(
			VertPosition = PolyOp_GetVert SourcePoly VertIndex
			VertMapValue = RSPoly_GetVert_MapValue SourcePoly VertIndex InputSourceChannel
			
			SourceSpatialHashSet.AddEntry VertPosition VertMapValue
		)
	)

	TargetPolyVertCount = GetNumVerts InputTargetPoly
	PolyOp.ApplyUVWMap InputTargetPoly #Face Channel:InputTargetChannel	
	for VertIndex = 1 to TargetPolyVertCount do
	(
		VertPosition = PolyOp_GetVert InputTargetPoly VertIndex

		SourceVertEntry = SourceSpatialHashSet.GetClosestEntry VertPosition
		if( SourceVertEntry != Undefined ) then
		(
			RSPoly_SetVert_MapValue InputTargetPoly VertIndex InputTargetChannel SourceVertEntry.Value
		)
		else
		(
			RSPoly_SetVert_MapValue InputTargetPoly VertIndex InputTargetChannel [1,1,1]
		)
	)
)

/*------------------------------------------------------------------------------------------------------------------------------------
Script returns the map vertex id for a given face and vertex combination for a specified map channel
*/------------------------------------------------------------------------------------------------------------------------------------
fn RSPoly_GetSubVert_ID InputPoly InputVertIndex InputFaceIndex InputMapChannel =
(
	local MapVert = undefined
	local FaceVertIndexList = PolyOp_GetFaceVerts InputPoly InputFaceIndex	
	local MapVertIndex = FindItem FaceVertIndexList InputVertIndex
	
	if( MapVertIndex != 0 ) then
	(
		MapVertList = PolyOp_GetMapFace InputPoly InputMapChannel InputFaceIndex
		MapVert = MapVertList[MapVertIndex]
	)
	
	return MapVert
)

/*--------------------------------------------------
struct data type to represent a vertex face, or vertex within a face, aka subvert
*/--------------------------------------------------
struct RSSubvert
(
	vertID,
	faceID
)

/*-------------------------------------------------------------------------------------------------
NORM FUNCTIONS
---------------------------------------------------------------------------------------------------
RSNorm_* - Will only work on Editable_Poly objects which have a Edit_Normals on top
*/-------------------------------------------------------------------------------------------------

/*--------------------------------------------------
--function gets a vertex normal at a vertex by averaging the vertex normal of the surrounding faces
--obj: object (editable_poly or editable_mesh)
--vert: vert id
--returns normalized vertex normal vector as a point3
*/--------------------------------------------------
fn RSNorm_GetVertexNormal obj vert =
(
	if (classof obj == editable_mesh) then
	(
		return getNormal obj vert
	)
	
	else
	(
		local faces = polyop.getFacesUsingVert obj #{vert}
		local vertexNormal = [0,0,0]
		for face in faces do
		
		(
			vertexNormal += polyop.getFaceNormal obj face
		)
		
		return (normalize vertexNormal)
	)
)

/*--------------------------------------------------
gets the normal vector of a subvert on an editable poly model
obj: editable poly
subvert: vertex face as defined by RSSubvert struct
*/--------------------------------------------------
fn RSNorm_GetSubVert_NormalVector InputPoly SubVert =
(
	local normalID = RSNorm_GetSubVert_NormalID InputPoly SubVert
	local normalVector = InputPoly.edit_normals.GetNormal normalID
	
	return normalVector
)

/*--------------------------------------------------
gets the normal id of a subvert on an editable poly model
InputPoly: editable poly with an edit_normals modifier
subvert: vertex face as defined by RSSubvert struct
*/--------------------------------------------------
fn RSNorm_GetSubVert_NormalID InputPoly SubVert =
(
	local faceVertIndexList = polyop.GetFaceVerts InputPoly SubVert.faceID
	local normalIndex = findItem faceVertIndexList SubVert.vertID
	local normalID = -1
	
	if (normalIndex != 0) then
	(
		normalID = InputPoly.edit_normals.GetNormalID SubVert.faceID normalIndex
	)
	
	return normalID
)

/*-------------------------------
Aliased to be deprecated
*/-------------------------------

fn RSGeom_GetSmoothingGroups obj face =
(
	RSGeom_GetFace_SmoothGroupList obj face
)

fn RSGeom_SetSmoothingGroups obj face sg_bitarray =
(
	RSGeom_SetFace_SmoothGroupList obj face sg_bitarray
)

fn RSMesh_GetMaterialIDArray InputMesh =
(
	return ( RSMesh_GetFaceList_MatIDList InputMesh #All )
)

fn RSPoly_GetMapVert InputPoly InputVertIndex InputFaceIndex InputMapChannel =
(
	return ( RSPoly_GetSubVert_ID InputPoly InputVertIndex InputFaceIndex InputMapChannel )
)

/*-------------------------------------
Returns a list of used map channels
InObject: geometry (must be editable_poly or editable_mesh
returns: array of used channels
*/-------------------------------------
fn RSGeom_GetMapChannels InObject =
(
	local MapChannels = #()
	local GetMapSupport
	local NumMaps
	
	if classOf InObject == Editable_Poly or classOf InObject == PolyMeshObject then
	(
		NumMaps = polyop.getNumMaps InObject
		GetMapSupport = polyop.getMapSupport
	)
	if classOf InObject == Editable_Mesh then
	(				
		NumMaps = meshop.getNumMaps InObject
		GetMapSupport = meshop.getMapSupport
	)

	for channelID = -2 to (NumMaps - 1) do
	(
		if (GetMapSupport InObject channelID) then
			append MapChannels channelID
	)
	
	MapChannels
)

fn RSGeom_SetMapChannels InObject ChannelID State =
(
	local SetMapSupport
	
	if classOf InObject == Editable_Poly or classof InObject == PolyMeshObject then
	(
		SetMapSupport = polyop.setMapSupport
	)
	
	if classOf InObject == Editable_Mesh then
	(
		SetMapSupport = meshop.setMapSupport
	)
	
	SetMapSupport InObject ChannelID State
)


--Returns true or false whether a given Point3 is within the defined triangle ABC
--	Z-component of points is ignored.
fn RSGeom_PointInTriangle A B C pt =
(
	
	--T den = 1 / ((b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y));
	--
	--	lambda.x = ((b.y - c.y) * (vec.x - c.x) + (c.x - b.x) * (vec.y - c.y)) * den;
	--	lambda.y = ((c.y - a.y) * (vec.x - c.x) + (a.x - c.x) * (vec.y - c.y)) * den;
	--	lambda.z = 1 - lambda.x - lambda.y;
	
	-- Compute barycentric coordinates
	ptYcY = pt.y - c.y
	ptXcX = pt.x - c.x
	bycy = b.y - c.y
	axcx = a.x - c.x
	cxbx = c.x - b.x
	
	invDenom = 1.0 / (bycy * axcx + cxbx * (a.y - c.y))
	
	u = (bycy * ptXcX + cxbx * ptYcY) * invDenom
	v = ((c.y - a.y) * ptXcX + axcx * ptYcY) * invDenom

	-- Check if point is in triangle
	return ((u >= 0.) and (v >= 0.) and (u + v < 1.0))
	--baryPt = [u, v, 0]
)


/***
	Tests a 2D point against a 2D polygon
	Returns true if the testPoint is inside the supplied polyPoints
***/
fn RSGeom_PointInPolygon testPoint polyPoints =
(
	local isInside = true
	for p=1 to polyPoints.count do
	(
		local thisPoint = polyPoints[p]
		local nextPoint = if ((p+1) > polyPoints.count) then polyPoints[1] else polyPoints[p+1]
		local test = ((testPoint.y as Double) - (thisPoint.y as Double)) * ((nextPoint.x as Double) - (thisPoint.x as Double)) - ((testPoint.x as Double) - (thisPoint.x as Double)) * ((nextPoint.y as Double) - (thisPoint.y as Double))
		
		if (test < 0) then isInside = false
	)
	
	--retval
	isInside
)


/***
	InputFaceList == BitArray
	return BitArray
***/
fn RSPoly_GetFaceList_BorderEdgeList InObject InputFaceList =
(
	if (classOf InputFaceList != BitArray) then
	(
		return undefined
	)
	
	Op_GetFaceEdges = polyop.getEdgesUsingFace
	
	local posEdges = Op_GetFaceEdges InObject InputFaceList
	local negEdges = Op_GetFaceEdges InObject (-InputFaceList)
	
	return (posEdges * negEdges)
	
)



-- FN_Math used in RsGeom_GetFaceList_Duplicated bellow
fn snapPoint3ToZero input  =
(
	if (abs input.x < 0.0001) do input.x = 0
	if (abs input.y < 0.0001) do input.y = 0
	if (abs input.z < 0.0001) do input.z = 0
	return input
)

/*--------------------------------------------------
	Returns a bitarray of faces that are duplicated. Takes a threshold as input.
	Note this operation can take some time on meshes with high face counts.
*/--------------------------------------------------
fn RsGeom_GetFaceList_Duplicated InputMesh Threshold:0.01 IgnoreOnce:True =
(	
	local timestart = timestamp()
	
	local FaceList = (InputMesh.Faces as BitArray)
	local FaceCount = FaceList.Count
	
	local DupeFaces = #{}
	DupeFaces.Count = FaceCount
	
	local CellSize = (0.1 * 10)
	if( Threshold > CellSize ) then
	(
		CellSize = Threshold
	)
	
	local ObjOp = RsMeshPolyOp InputMesh
	local ObjGetFaceCenter = ObjOp.GetFaceCenter
	local ObjGetFace = RsGetFaceFunc InputMesh
	local ObjGetFaceVertPosList = if (ObjOp == PolyOp) then RSPoly_GetFace_VertPositionList else RSMesh_GetFace_VertPositionList
	
	--For each face get the face centre:
	local FaceCenters = for FaceIndex in FaceList collect 
	(
		SnapPoint3ToZero (ObjGetFaceCenter InputMesh FaceIndex)
	)
	
	-- Collect hash-data for face-centres:
	local FaceSpatialHashSet = SpatialHashSet CellSize:CellSize
	for FaceIndex in FaceList do
	(				
		FaceSpatialHashSet.AddEntry FaceCenters[FaceIndex] FaceIndex			
	)
	
	local PromptMsg = "Finding Duplicate Faces..."
	local PromptUpdateInterval = (FaceCount / 21)
	local NextProgUpdate = PromptUpdateInterval
	PushPrompt (RsProgressString PromptMsg 0)
	
	local DupeFaceLists = #()
	if IgnoreOnce do 
	(
		DupeFaceLists.Count = FaceCount
	)
	
	for FaceIndex in FaceList where (not DupeFaces[FaceIndex]) do
	(
		-- Update progress-print every so often:
		if (FaceIndex > NextProgUpdate) do 
		(
			ReplacePrompt (RsProgressString PromptMsg (1.0 * FaceIndex / FaceCount))
			NextProgUpdate += PromptUpdateInterval
		)
		
		-- Get faces with face-centres close to this one:
		local FaceCenter = FaceCenters[FaceIndex]
		local EntryList = FaceSpatialHashSet.GetEntriesWithOffset FaceCenter
		
		local FaceAVertPositionList = ObjGetFaceVertPosList InputMesh FaceIndex
		local ThisFaceDupes = undefined
		
		for Entry in EntryList do
		(
			-- Get entry face index:
			local EntryFaceIndex = Entry.Value
			
			-- if distance between two face center is below threshold, then we potentially have a dupe face
			if (EntryFaceIndex != FaceIndex) and ((Distance Entry.Position FaceCenter ) <= Threshold) do 
			(
				-- If so, get the vert positions for this face:
				local FaceBVertPositionList = ObjGetFaceVertPosList InputMesh EntryFaceIndex
				
				--then compare the vert position between the faces
				local FacesMatch = true
				for FaceAVertPosition in FaceAVertPositionList while FacesMatch do
				(
					local VertMatched = false
					for FaceBVertPosition in FaceBVertPositionList while (not VertMatched) do
					(
						--if the vert position is also below the threshold then we can confirm we have a dupe face
						if( ( Distance FaceAVertPosition FaceBVertPosition ) <= Threshold ) then
						(
							VertMatched = true
						)
					)
					
					if (not VertMatched) do 
					(						
						FacesMatch = false
					)
				)
				
				if FacesMatch do 
				(
					-- Collect list of duplicates for FaceIndex:
					if IgnoreOnce do 
					(
						if (ThisFaceDupes == undefined) then 
						(
							ThisFaceDupes = #(FaceIndex, EntryFaceIndex)
						)
						else 
						(
							append ThisFaceDupes EntryFaceIndex
						)
					)
					
					DupeFaces[FaceIndex] = True
					DupeFaces[EntryFaceIndex] = True
				)
			)
		)
		
		-- Collect list of duplicate faces for each of a face's duplicates:
		if (ThisFaceDupes != undefined) do 
		(
			for ThatFace in ThisFaceDupes do 
			(
				DupeFaceLists[ThatFace] = ThisFaceDupes
			)
		)
	)
	
	-- Remove one copy of each duped face, so originals aren't selected for deletion:
	if IgnoreOnce do 
	(
		local ObjGetElementsUsingFace = ObjOp.GetElementsUsingFace
		
		local PromptMsg = "Deselecting original faces..."
		local ProgCount = DupeFaces.NumberSet
		local ProgVal = 0.0
		local PromptUpdateInterval = (ProgCount / 21)
		local NextProgUpdate = PromptUpdateInterval
		ReplacePrompt (RsProgressString PromptMsg 0)
		
		local NewDupeFaces = #{}
		NewDupeFaces.Count = DupeFaces.Count
		
		-- Loop through each duplicated face - we'll retain FaceNum and any other dupes found on its face-element:
		for FaceNum in DupeFaces where (DupeFaces[FaceNum]) and (not NewDupeFaces[FaceNum]) do 
		(
			-- Update progress-print every so often:
			if (FaceNum > NextProgUpdate) do 
			(
				ReplacePrompt (RsProgressString PromptMsg (ProgVal / ProgCount))
				NextProgUpdate += PromptUpdateInterval
			)
			
			-- Get all faces used on this face's element:
			local ElemFaces = (ObjGetElementsUsingFace InputMesh FaceNum)
			
			-- Don't process this element's faces again in main loop:
			DupeFaces -= ElemFaces
			
			-- Process all faces on this element, seeing if duplicates were found for them:
			for ElemFace in ElemFaces do 
			(
				-- Get face's duplicates-array:
				local FaceDupes = DupeFaceLists[ElemFace]
				
				if (FaceDupes != undefined) and (FaceDupes.Count != 0) do 
				(
					ProgVal += FaceDupes.Count
					
					for ThatFace in FaceDupes where (ThatFace != ElemFace) do 
					(
						-- Mark element's other-faces as unwanted duplicates:
						NewDupeFaces[ThatFace] = True
						
						-- Don't bother processing that face again:
						DupeFaces[ThatFace] = False
					)
					
					-- Don't process these faces again, if the're on the same element as this:
					FaceDupes.Count = 0
				)
			)
			
			-- Don't include any of this element's faces in final list:
			--NewDupeFaces -= ElemFaces
		)
		
		-- Replace duplicates-list:
		DupeFaces = NewDupeFaces
	)
	
	PopPrompt()
	
	format "Duplicate Faces Search Time: %s\n" ((timestamp() - timeStart) / 1000.0)
	
	return DupeFaces
)




/***

***/
fn RsGeom_MapVertsUsingVert inObject mapChannel vertIndex =
(
    --array to return
	local mapVerts = #()
	
	--get the TriMesh into memory
	--local theMesh = snapshotasmesh inObject 
	local theMesh = inObject.mesh
    
    -- Get all faces using the vert as array
    local faceArray = meshop.getFacesUsingVert theMesh #{vertIndex}
    
	--iterate over the faces
	for f in faceArray do
    (
		--Get geometry face - vertex is either its first, second or third component    
		local geoFace = getFace theMesh f
		local mapFace = meshop.getMapFace theMesh mapChannel f
		
		-- Find order inside the mesh face - vertex (component) order will be the same in both
		mapVert = case of
		(
			(geoFace.x == vertIndex): mapFace.x
			(geoFace.y == vertIndex): mapFace.y
			(geoFace.z == vertIndex): mapFace.z
		)
		
		--collect the mapVert values found
		appendIfUnique mapVerts mapVert
	
	)
	
	--return the mapVert values found
	mapVerts
)


/***
	RETURNS THE SHARED EDGE NUMBER FROM 2 GIVEN VERTS
***/
fn RsGeom_getEdgeBetweenVerts obj v1 v2 =
(
	local b1 = polyop.getEdgesUsingVert obj #{v1}
	local b2 = polyop.getEdgesUsingVert obj #{v2}	
	return b1 * b2
)


------------------------------------------------------------------------------------
-- Split the supplied mesh in tow along its longest axis
------------------------------------------------------------------------------------
fn RsMesh_SplitLongestAxis obj &NewObjs selectionMode: =
(
	GetFaceCenterOp = undefined
	GetNumFacesOp = undefined
	
	if (classOf obj == Editable_mesh) then
	(
		GetFaceCenterOp = MeshOp_GetFaceCenter
		GetNumFacesOp = MeshOp_GetNumFaces
	)
	else
	(
		GetFaceCenterOp = PolyOp_GetFaceCenter
		GetNumFacesOp = PolyOp_GetNumFaces
	)
	
	-- Find object's longest x/y axis:
	local ObjSize = (obj.Max - obj.Min)
	local LongAxisIdx = if (ObjSize.X > ObjSize.Y) then 1 else 2
	local MidAxis = obj.Min[LongAxisIdx] + (ObjSize[LongAxisIdx] / 2)
	
	local NumFaces = GetNumFacesOp obj
	
	local SliceFaces = #{}
	SliceFaces.Count = NumFaces
	
	if (selectionMode == unsupplied) then	--original method
	(
		-- Find faces on one side of the MidAxis line:
		for FaceNum = 1 to NumFaces while not keyboard.escPressed do
		(
			local FacePos = GetFaceCenterOp obj FaceNum
			
			if (FacePos[LongAxisIdx] > MidAxis) do
			(
				SliceFaces[FaceNum] = True
			)
		)
	)
	else	-- volume select modifier mode
	(
		local bbCentre = obj.Min + (0.5 * ObjSize)
		local volCentreAxis = (0.5 * (obj.Max[LongAxisIdx] - bbCentre[LongAxisIdx]))
		
		local volCentre = [0,0,0]
		volCentre[LongAxisIdx] = volCentreAxis
		
		local volScale = [1,1,1]
		volScale[LongAxisIdx] = 0.51
			
		setCommandPanelTaskMode #modify
			
		modPanel.setCurrentObject obj
		modPanel.addModToSelection (Vol__Select())
		
		obj.modifiers[1].level = 2
		obj.modifiers[1].type = 1
		obj.modifiers[1].gizmo.position = volCentre
		obj.modifiers[1].gizmo.scale = volScale
			
		--get face selection
		local faceSel = getFaceSelection obj.mesh
		
		SliceFaces += faceSel
			
		--remove the volume Select mod
		deleteModifier obj 1
	)
	
	
	--format "%Slice? % (% , %) %\n" ObjPrintTabs ((SliceFaces.NumberSet != 0) and (-SliceFaces.NumberSet != 0)) (SliceFaces.NumberSet) (-SliceFaces.NumberSet) SliceFaces
	
	-- Detatch those faces to make new collision:
	--	(don't do this if, for some reason, slice will leave no faces in one of the objects)
	if (SliceFaces.NumberSet != 0) and (-SliceFaces.NumberSet != 0) do
	(
		local CopyObj = (copy obj)
		convertToMesh CopyObj
		
		if (classOf obj == Editable_mesh) then
		(
			CopyObj.mesh = meshop.detachFaces obj SliceFaces Delete:True asMesh:True
		)
		else
		(
			local detachedName = "detached_" + (gethashvalue localtime 1) as String
			polyop.detachFaces obj SliceFaces delete:True asNode:True name:detachedName
			local detached = getNodeByName detachedName
			convertToMesh detached
			CopyObj.mesh = detached.mesh
			delete detached
		)
		update CopyObj
		
		-- Add split-off object to list:
		append NewObjs CopyObj
	)
)

------------------------------------------------------------------------------------
-- Interface for handling Editable Poly elements
------------------------------------------------------------------------------------

struct RSPoly_Elements
(
	elements,
	
	fn Process poly =
	(
		this.elements = #()
		local numFaces = poly.faces.count
		local faceArray = #{1..numFaces}
		
		while (faceArray as array).count > 0 do
		(
			local newElement = polyop.getElementsUsingFace poly (faceArray as array)[1]
			append this.elements newElement
			faceArray -= newElement
		)
		
		this.elements
	),
	
	fn FormatElements poly refresh:true =
	(
		if refresh then
			this.Process poly
		print this.Elements
	),
	
	--set refresh to false if you have already processed the object and just want to select the faces
	fn SelectElement poly id refresh:true =
	(
		local faces
		if refresh then
			this.Process poly
		if id <= this.elements.count and id > 0 then
		(
			select poly
			subObjectLevel = 4
			polyop.setFaceSelection poly this.elements[id]
			redrawViews()
			this.elements[id]
		)
		else
		(
			polyop.setFaceSelection poly #{}
			redrawViews()
			"invalid element"
		)
	),
	
	fn NumElements poly refresh:true =
	(
		if refresh then
			this.Process poly
		elements.count
	)
)

RSPoly_Elements = RSPoly_Elements()
