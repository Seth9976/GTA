-- 
-- File:: pipeline/export/vehicle.ms
-- Description:: Main Vehicle Export Functions
--
-- Author:: David Muir <david.muir@rockstarnorth.com>
-- Date:: 6 October 2008
--
-- Refactored the original from 16/5/2005 by Greg Smith.
--
-- Modded:: Luke Openshaw <luke.openshaw@rockstarnorth.com>
-- date::   26/5/2010
-- Use spec files to define degrees of freedom for the skel file

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------
filein "pipeline/export/vehicles/globals.ms"
filein "pipeline/export/vehicles/ruby_script_generator.ms"
filein "pipeline/export/vehicles/textures.ms"
filein "pipeline/export/vehicles/utils.ms"
filein "pipeline/export/vehicles/validation.ms"
filein "pipeline/util/batch_export_list.ms"
filein "pipeline/export/maps/fragment.ms"
filein "pipeline/util/cloth.ms"
filein "pipeline/util/p4_utils.ms"

filein "rockstar/util/attribute.ms"
filein "rockstar/util/rexreport.ms"
filein "rockstar/util/anim.ms"

filein "pipeline/helpers/rigging/collapseChildMeshesAndSkin.ms"
filein "pipeline/helpers/rigging/weldSkinnedMeshes.ms"

-----------------------------------------------------------------------------
-- Export Functions
-----------------------------------------------------------------------------

global gBatchExportIsRunning = false

fn HandleNonMeshChild childobj skelobj =
(
	local handledClasses = #(Point, dummy, BoneGeometry, RsRotationConstraint, RsTranslationConstraint)
	if (getattrclass childobj == "Gta Collision" or 
		0!=(finditem handledClasses (classof childobj)) ) then
	(
		local needsRetransform = childobj.parent != skelobj
		childobj.parent = skelobj
		if needsRetransform and (getattrclass childobj == "Gta Collision") then
		(
			col2mesh childobj
			ResetXForm childobj
			converttomesh childobj
			mesh2col childobj
		)
		print ("HandleNonMeshChild with "+childobj.name+"("+(classof childobj) as string+"/"+(getattrclass childobj) as string+"), "+skelobj.name+"("+(classof skelobj) as string+"/"+(getattrclass skelobj) as string+")")
	)
	else
		print ("HandleNonMeshChild IGNORED with "+childobj.name+"("+(classof childobj) as string+"/"+(getattrclass childobj) as string+"), "+skelobj.name+"("+(classof skelobj) as string+"/"+(getattrclass skelobj) as string+")")
)

fn LinkWheelNodes srcobj = 
(
	local skelobj = rexGetSkinRootBone srcobj
	if undefined==skelobj then
	(
		gRsUlog.LogError ("Attempt to link wheels but this object doesn't seem to have a skeleton attached...")
		return false
	)
	
	local rotorNode1 = getnodebyname ("static_rotor1") exact:true ignorecase:true
	local rotorNode2 = getnodebyname ("static_rotor2") exact:true ignorecase:true

	local wheelNode = getnodebyname ("wheelmesh_lf") exact:true ignorecase:true
	local wheelNodeL1 = getnodebyname ("wheelmesh_lf_l1") exact:true ignorecase:true
	local wheelNodeL2 = getnodebyname ("wheelmesh_lf_l2") exact:true ignorecase:true
	local wheelNodeNG = getnodebyname ("wheelmesh_lf_ng") exact:true ignorecase:true

	local wheelNodeR = getnodebyname ("wheelmesh_lr") exact:true ignorecase:true
	local wheelNodeRL1 = getnodebyname ("wheelmesh_lr_l1") exact:true ignorecase:true
	local wheelNodeRL2 = getnodebyname ("wheelmesh_lr_l2") exact:true ignorecase:true
	local wheelNodeRNG = getnodebyname ("wheelmesh_lr_ng") exact:true ignorecase:true

	local wheelNodeBF = getnodebyname ("wheelmeshbk_f") exact:true ignorecase:true
	local wheelNodeBFL1 = getnodebyname ("wheelmeshbk_f_l1") exact:true ignorecase:true
	local wheelNodeBFL2 = getnodebyname ("wheelmeshbk_f_l2") exact:true ignorecase:true
	local wheelNodeBFNG = getnodebyname ("wheelmeshbk_f_ng") exact:true ignorecase:true

	local wheelNodeBR = getnodebyname ("wheelmeshbk_r") exact:true ignorecase:true
	local wheelNodeBRL1 = getnodebyname ("wheelmeshbk_r_l1") exact:true ignorecase:true
	local wheelNodeBRL2 = getnodebyname ("wheelmeshbk_r_l2") exact:true ignorecase:true
	local wheelNodeBRNG = getnodebyname ("wheelmeshbk_r_ng") exact:true ignorecase:true

	local leftWheels 	= #(wheelNode  , wheelNodeL1, wheelNodeL2, wheelNodeBF, wheelNodeBFL1, wheelNodeBFL2, wheelNodeNG, wheelNodeBFNG)
	local rightWheels = #(wheelNodeR, wheelNodeRL1, wheelNodeBR, wheelNodeBRL1, wheelNodeRL2, wheelNodeBRL2, wheelNodeRNG, wheelNodeBRNG)
	local allWheels = #(rotorNode1, rotorNode2) + leftWheels + rightWheels
	
	for w in allWheels where undefined!=w do
	(
		if not RsVehicleIsValidForSkinning w then
			gRsUlog.LogError "Error during wheel attaching." context:w
	)
	if not gRsUlog.Validate() then
	(
		return false
	)

	RsVehicleUtil.AttachWheelsToSkeleton skelobj leftWheels rightWheels
	RsVehicleUtil.AttachRotorToSkeleton skelobj rotorNode1
	RsVehicleUtil.AttachRotor2ToSkeleton skelobj rotorNode2
)

fn FindBikeDiscObjsRec obj bikeObjs = 
(
	for ch in obj.children do 
	(
		if matchPattern ch.name pattern:"*bikedisc*" then 
		(
			append bikeObjs ch
		)
		FindBikeDiscObjsRec ch bikeObjs
	)
)


fn FixBikeBrakeDiscs obj = 
(
	
	local skelObj = rexGetSkinRootBone obj
	if (undefined == skelObj) then 
	(
		--requires skeleton

		return false
	)

	local bikeObjs = #()

	(FindBikeDiscObjsRec skelObj bikeObjs)
	if bikeObjs.count < 1 then return false


	format "Fixing brake discs:\n"

	for bikeBone in bikeObjs do
	(
		local found = false
		for sib in bikeBone.parent.children while not found do
		(
			if ( matchPattern sib.name pattern:"*wheel*") do
			(
				bikeBone.parent = sib
				found = true

				format "Fixed %\n" (bikeBone.name as string)
			)
		)
	)
	format "Done.\n"
)


--
-- name: RsVehicleCreateSkinnedNonCustom
-- desc: Create skinned vehicle with no custom skinned component (old method).
--       This has been kept for speed, rather than always using the Skin Wrap
--       modifier.

fn RsVehicleBaking srcobj &skelobj &tempName &tempSkelName savetrans:undefined boneList:undefined  =
(
	clearSelection()
	RsSelectHierarchy srcobj
	
	gRsUlog.LogMessage ("current selection:"+(selection as array) as string)
	gRsUlog.LogMessage ("srcobj:"+srcobj as string)
	
	local haveToBakeAnimations = not RsVehicleUtil.SkinOnAnyChildren srcobj
	if haveToBakeAnimations then
	(
		gRsUlog.LogMessage "Starting baking object animations to bones..."
		if undefined!=skelobj then
		(
			RsVehicleUtil.AddExisting srcobj savetrans tempName boneList
			srcobj = selection[1]
		)
		else if not bakeAnimToPoints &srcobj then
		(
			gRsUlog.LogError "Error with baking object animations."
		)
		if not gRsUlog.Validate() then
			return false

		skelobj = rexGetSkinRootBone srcobj
		gRsUlog.LogMessage ("Skeleton object:"+skelobj as string)
		select srcobj
	)
	else
	(
		if undefined==skelobj then
		(
			skelobj = Dummy()
			skelobj.name = tempSkelName
			skelobj.boxsize = [.2,.2,.2]
			skelobj.transform = srcobj.transform
		)
		gRsUlog.LogMessage "Starting welding bone animations..."
		if not weldSelection name:tempName skelRoot:skelobj perObjCallback:HandleNonMeshChild then
		(
			gRsUlog.LogError "Error with  welding bone animations."
			if not gRsUlog.Validate() then
				return false
		)
		gRsUlog.LogMessage ("New welded source object:"+(srcobj as string))
	)
	
	return true
)

--
fn RsVehicleCreateSkinned srcobj haveToBakeAnimations:false = (
	
	-- srcobj comes in as dummy but changes to mesh after welding conversion
	format "Creating vehicle skin for %\n" srcobj.name
	
	gRsUlog.init "Vehicle Skinning"

	local oldName = srcobj.name
	local tempName = oldName+ "_skin"
	local tempSkelName = srcobj.name + "_skel"
	-----
	-- Then the actual hierarchy
	-----
	
	clearSelection()
	RsSelectHierarchy srcobj
	
	local srcobjlod1 = getnodebyname (srcobj.name + "_l1")
	local srcobjlod2 = getnodebyname (srcobj.name + "_l2") 
	local srcobjlod3 = getnodebyname (srcobj.name + "_l3") 
	local srcobjNG = getnodebyname (srcobj.name + "_ng") 
	local srcobjhi = undefined
	if (substring srcobj.name (srcobj.name.count - 2) 3) == "_lo" then 
	(
		srcobjhi = getnodebyname ((substring srcobj.name 1 (srcobj.name.count - 3)) + "_hi")
	)
	local skelobj = undefined
	
	if 	(srcobjlod1 == undefined) then
	(
		gRsUlog.LogWarning ("No first LOD level could be found. To prevent extinction-level nuclear apocolypse, we are going to copy the finished vehicle skin to the lods.") context:srcobj
	)
	if 	(srcobjlod2 != undefined or
		 srcobjlod3 != undefined ) and
		(srcobjlod2 == undefined or
		 srcobjlod3 == undefined ) then
	(
		gRsUlog.LogWarning ("Either the second or third LOD level couldn't be found. Use all or none. To prevent extinction-level nuclear apocolypse, we are going to copy the finished vehicle skin to the lods."+\
			"\nLOD2: "+srcobjlod2 as string+\
			"\nLOD3: "+srcobjlod3 as string) context:srcobj
	)
		
	RsVehicleIsValidForSkinning srcobj 
	if srcobjlod1 != undefined then 
		RsVehicleIsValidForSkinning srcobjlod1
	if srcobjlod2 != undefined then 
		RsVehicleIsValidForSkinning srcobjlod2
	if srcobjlod3 != undefined then 
		RsVehicleIsValidForSkinning srcobjlod3
	if srcobjNG != undefined then 
		RsVehicleIsValidForSkinning srcobjNG

	if not gRsUlog.Validate() then 
		return false
	
	if not RsVehicleBaking srcobj &skelobj &tempName &tempSkelName then
		return false
	
	-- srcobj comes in as dummy but changes to mesh after welding conversion
	srcobj = (selection as array)[1]
	local bonelist = GetBoneListFromSkin srcobj
	print ("srcobj:"+srcobj as string)

	-----
	-- handle the LODs first
	-----
	local savetranslod1 = undefined
	local savetranslod2 = undefined
	local savetranshi = undefined
	local namelod1 = undefined
	local oldNameLod1 = undefined
	local namelod2 = undefined
	local oldNameLod2 = undefined
	local namehi = undefined
	local oldnaneHi = "???"

	if srcobjlod1 != undefined then 
	(
		local savetranslod1 = srcobjlod1.transform
		srcobjlod1.transform = srcobj.transform
		local oldNameLod1 = srcobjlod1.name
		local namelod1 = oldNameLod1 + "_skin"
		
		local lodSkelObj = undefined
		local lodTempSkelName = ""
		if not RsVehicleBaking srcobjlod1 &skelobj &namelod1 &lodTempSkelName savetrans:savetranslod1 bonelist:bonelist then
			return false

		local lod1Obj = getnodebyname oldNameLod1 exact:true
		gRsUlog.LogMessage ("Deleting LOD1 object:"+lod1obj as string)
		if lod1Obj != undefined then RsVehicleUtil.DeleteRec lod1Obj
	)
	if srcobjlod2 != undefined then 
	(
		local savetranslod2 = srcobjlod2.transform
		srcobjlod2.transform = srcobj.transform
		local oldNameLod2 = srcobjlod2.name
		local namelod2 = oldNameLod2 + "_skin"
		
		local lodSkelObj = undefined
		local lodTempSkelName = ""
		RsSelectHierarchy srcobjlod2
		if not RsVehicleBaking srcobjlod2 &skelobj &namelod2 &lodTempSkelName savetrans:savetranslod2 bonelist:bonelist then
			return false

		local lod2Obj = getnodebyname oldNameLod2 exact:true
		gRsUlog.LogMessage ("Deleting LOD2 object:"+lod2obj as string)
		if lod2Obj != undefined then RsVehicleUtil.DeleteRec lod2Obj
	)
	if srcobjlod3 != undefined then 
	(
		local savetranslod3 = srcobjlod3.transform
		srcobjlod3.transform = srcobj.transform
		local oldNameLod3 = srcobjlod3.name
		local namelod3 = oldNameLod3 + "_skin"
		
		local lodSkelObj = undefined
		local lodTempSkelName = ""
		RsSelectHierarchy srcobjlod3
		if not RsVehicleBaking srcobjlod3 &skelobj &namelod3 &lodTempSkelName savetrans:savetranslod3 bonelist:bonelist then
			return false

		local lod3Obj = getnodebyname oldNameLod3 exact:true
		gRsUlog.LogMessage ("Deleting LOD2 object:"+lod3obj as string)
		if lod3Obj != undefined then RsVehicleUtil.DeleteRec lod3Obj
	)
	if srcobjhi != undefined then
	(
		savetranshi = srcobjhi.transform
		srcobjhi.transform = srcobj.transform
		oldnaneHi = srcobjhi.name
		namehi = oldnaneHi + "_skin"
		
		RsVehicleUtil.AddExisting srcobjhi savetranshi namehi boneList		
		local hiObj = getnodebyname oldnaneHi exact:true
		gRsUlog.LogMessage ("Deleting HI object:"+hiObj as string)
		if hiObj != undefined then RsVehicleUtil.DeleteRec hiObj
	)	
	if srcobjNG != undefined then 
	(
		local savetrans = srcobjNG.transform
		srcobjNG.transform = srcobj.transform
		local oldNameNG = srcobjNG.name
		local nameNG = oldNameNG + "_skin"
		
		local lodSkelObj = undefined
		local lodTempSkelName = ""
		RsSelectHierarchy srcobjNG
		if not RsVehicleBaking srcobjNG &skelobj &nameNG &lodTempSkelName savetrans:savetrans bonelist:bonelist then
			return false

		local ngObj = getnodebyname oldNameNG exact:true
		gRsUlog.LogMessage ("Deleting NG object:"+ngObj as string)
		if ngObj != undefined then RsVehicleUtil.DeleteRec ngObj
	)
	
	if not gRsUlog.Validate() then
		return false

	local tempObj = getnodebyname oldName exact:true
	if tempObj != undefined then RsVehicleUtil.DeleteRec tempObj
	if not gRsUlog.Validate() then
		return false

	DeleteLodChildren skelobj
	
	RsVehicleUtil.ReplaceLegacyWheels skelobj

	--Crude fix for brake discs 
	FixBikeBrakeDiscs srcobj
	
	if undefined!=srcobj then
	(
		LinkWheelNodes srcobj
	)
	else
		gRsULog.LogWarning "Srcmesh not defined for linking wheelnodes!"
	
	return (gRsUlog.Validate())
)


--
-- name: RsVehicleReplaceWheel
-- desc:
--
fn RsVehicleReplaceWheel targetPath wheelNode wheelID = 
(
	wheelFilename = targetPath + RsVehicleName + (wheelID as string) + ".bnd"
	RsMakeSurePathExists wheelFilename

	wheelFile = openfile wheelFilename mode:"wt"

	if wheelFile == undefined then 
	(
		gRsUlog.LogError ("Couldn't write to file:"+wheelFilename)
		return false
	)

	marginVal = (wheelNode.grid.width / 2.0f)
	heightVal = (wheelNode.grid.length / 2.0f) - marginVal

	format "version: 1.10\n" to:wheelFile
	format ";;;written from maxscript!;;;\n\n" to:wheelFile
	format "type: geometry_curved\n" to:wheelFile
	format "\n" to:wheelFile
	format "curved_edges: 2\n" to:wheelFile
	format "curved_faces: 0\n" to:wheelFile
	format "\n" to:wheelFile
	format "verts: 2\n" to:wheelFile
	format "\n" to:wheelFile
	format "margin: %\n" marginVal to:wheelFile
	format "materials: 2\n" to:wheelFile
	format "polys: 0\n" to:wheelFile
	format "\n" to:wheelFile
	format "\n" to:wheelFile
	format "\n" to:wheelFile
	format "v 0.0 0.0 -%\n" heightVal to:wheelFile
	format "v 0.0 0.0  %\n" heightVal to:wheelFile
	format "\n" to:wheelFile
	format "type: BASE\n" to:wheelFile
	format "mtl rubber {\n" to:wheelFile
	format "	elasticity: 0.100000 \n" to:wheelFile
	format "	friction: 0.500000 \n" to:wheelFile
	format "}\n" to:wheelFile
	format "\n" to:wheelFile
	format "type: BASE\n" to:wheelFile
	format "mtl rubber {\n" to:wheelFile
	format "	elasticity: 0.100000 \n" to:wheelFile
	format "	friction: 0.500000 \n" to:wheelFile
	format "}\n" to:wheelFile
	format "\n" to:wheelFile
	format "curved_edge	0 1 % 1.0 0.0 0.0  1.0 0.0 0.0\n" heightVal to:wheelFile
	format "curved_edge 1 0 % 1.0 0.0 0.0 -1.0 0.0 0.0	\n" heightVal to:wheelFile	

	close wheelFile
)



fn LookForTranslationConstraintsRec root = 
(
	if undefined!=root.parent and RsTranslationConstraint==(classof root) then
		setuserprop root.parent "exportTrans" true
	
	-- DHM GTA5 #30701; vehicle animation transforms not making it to runtime.
	--                  don't remove the user property if there is no constraint.
	--else
	--	setuserprop root.parent "exportTrans" ""
	
	for c in root.children do LookForTranslationConstraintsRec c
)

fn RsSetupVehicleCloth rexmeshobj entity lod = (
	-- cloth
	clearSelection()
	select $cloth_*
	local clothMeshes = selection as array
	local meshesToOptimise = #()
	local toSelect = #()
	for clothIndex=1 to clothMeshes.count do
	(
		local lodgroupCount = 0
		local clothMesh = clothMeshes[clothIndex]

		local simModel = RsLodDrawable_GetSimulationModel clothMesh
		local renderModel = RsLodDrawable_GetRenderModel clothMesh
		if undefined!=renderModel or (RsLodDrawable_HasHigherDetailModel clothMesh) then
		(
			gRsUlog.LogMessage ("Skipping "+clothMesh.name+" as its a sim mesh and will hopefully be handled with the render model.") context:clothMesh quiet:false
			continue
		)

		append meshesToOptimise clothMesh
		-- set center to fragment's center for correct offset
		RsVehicleUtil.SetBaseMeshPivot clothMesh $chassis.pivot
		if undefined!=simModel then
		(
			append meshesToOptimise simModel -- optimise sim model 

			local difference = simModel.pivot - $chassis.pivot
			if (length difference)>0.001 then
				gRsUlog.LogError ("Model "+simModel.name+" needs to be exported in the chassis vertex space ("+(simModel.pivot as string)+"/"+($chassis.pivot as string)+"). Please align the pivot (cloth LODs need the same offset!).") context:simModel

			if not RsCloth.IsCloth simModel then 
				gRsUlog.LogError ("Model "+simModel.name+" is linked up to be a cloth simulation model, but is not flagged up as being cloth.") context:simModel

			clothMeshes[clothIndex] = simModel
			local clothGroup = RsLodDrawable_SetUserProps simModel &lodgroupCount hasCloth:true clothTypeGroup:"lodgroupcloth"
			join toSelect clothGroup
		)
		else
		(
			if not RsCloth.IsCloth clothMesh then 
				gRsUlog.LogError ("Model "+clothMesh.name+" has a cloth_ prefix, but is not flagged up as being cloth.") context:clothMesh
			local clothGroup = RsLodDrawable_SetUserProps clothMesh &lodgroupCount hasCloth:true clothTypeGroup:"lodgroupcloth"
			join toSelect clothGroup
		)

		appendIfUnique toSelect clothMesh
	)

	if meshesToOptimise.count>0 then
	(
--		RsCloth.SetupClothMeshesForExport meshesToOptimise
		RsCloth.SetupClothExpectedVertCount rexmeshobj meshes:meshesToOptimise
	)

	if clothMeshes.count>0 then
	(
		rexSetPropertyValue entity "EntitySplitLODGroupsByFlags" "true"
		rexSetPropertyValue entity "EntitySplitFlagGroupsToDrawables" "true"

		setUserProp lod.chassisNode "exclusiveTypeGroups" "lodgroup"
		setUserProp lod.chassisNode "specialFlags" "lodgroup"
		
		RsCloth.SetupEnvClothForExport clothMeshes entity rexmeshobj
	)
	return toSelect
)

fn RsExportVehicleTextures vehicleDir nodes overwriteTCS vehtcsclno: = (
	
	local texmaps = ::RsVehicleTextureStruct()
	for na in nodes where undefined!=na do
	(
		RsGetTexMapsFromObjNoStrip na \
			texmaps.texmaplist \
			texmaps.maxsizelist \
			texmaps.isbumplist \
			texmapobjlist:texmaps.texmapobjlist \
			maptypelist:texmaps.maptypelist \
			texturetemplatelist:texmaps.texturetemplatelist
	)
	gAllCurrentVehicleTextures = texmaps.texmaplist

	local texturestring = "texmaplist before filtering:\n"
	for t in texmaps.texmaplist do
		append texturestring ((t as string)+",\n")
	gRsUlog.LogMessage texturestring quiet:false

	sharedTextureList = #()		
	for sharedTXDStruct in RsVehicleSharedTXDStructs do
	(
		sharedTXDStruct.texListXML.reload()
		for textureNode in sharedTXDStruct.texListXML.textures do
		(
			appendIfUnique sharedTextureList (RsMakeSafeSlashes textureNode.file)
		)
	)
	local texturestring = "sharedTextureList:\n"
	for t in sharedTextureList do
		append texturestring ((t as string)+",\n")
	gRsUlog.LogMessage texturestring quiet:false

	texmaps.RemoveSharedFromTexMapList sharedTextureList 

	local texturestring = "texmaplist after filtering:\n"
	for t in texmaps.texmaplist do
		append texturestring ((t as string)+",\n")
	gRsUlog.LogMessage texturestring quiet:false
	local success = texmaps.Export vehicleDir RsVehicleName overwriteTCS:overwriteTCS changelistNum:vehtcsclno
	--success = texmaps.Export vehicleDir RsVehicleName overwriteTCS:overwriteTCS changelistNum:vehtcsclno ExportMPModels:true


)

struct RsVehicleLod (lodlevel, chassisNode, allNodes)

fn RsGetClothNodes = (
	return ($'cloth_*')
)

fn RsGetTransNodes = (
	local transnodes = #(
		wheelBoneL = getnodebyname ("wheel_lf") exact:true ignorecase:true,
		wheelBoneLR = getnodebyname ("wheel_lr") exact:true ignorecase:true,
		wheelBoneR = getnodebyname ("wheel_rf") exact:true ignorecase:true,
		wheelBoneRR = getnodebyname ("wheel_rr") exact:true ignorecase:true,
		chassisBone = getnodebyname ("chassis") exact:true ignorecase:true
	)
	return transnodes
)

fn RsGetLod0 = (
	local meshLodNode = getnodebyname (RsVehicleName + "_ng_skin") exact:true ignorecase:true
	local lodnodes = #(
		wheelNode = getnodebyname ("wheelmesh_lf_ng") exact:true ignorecase:true,
		wheelNodeR = getnodebyname ("wheelmesh_lr_ng") exact:true ignorecase:true,
		wheelNodeBF = getnodebyname ("wheelmeshbk_f_ng") exact:true ignorecase:true,
		wheelNodeBR = getnodebyname ("wheelmeshbk_r_ng") exact:true ignorecase:true,
		meshLodNode
	)
	lodNode = RsVehicleLod lodlevel:0 chassisNode:meshLodNode allNodes:lodnodes
	return lodNode
)


fn RsGetLod1 = (
	local meshLodNode = getnodebyname (RsVehicleName + "_skin") exact:true ignorecase:true
	local lodnodes = #(
		wheelNode = getnodebyname ("wheelmesh_lf") exact:true ignorecase:true,
		wheelNodeR = getnodebyname ("wheelmesh_lr") exact:true ignorecase:true,
		wheelNodeBF = getnodebyname ("wheelmeshbk_f") exact:true ignorecase:true,
		wheelNodeBR = getnodebyname ("wheelmeshbk_r") exact:true ignorecase:true,
		tireNode = getnodebyname ("tire") exact:true ignorecase:true,
		meshLodNode
	)
	lodNode = RsVehicleLod lodlevel:1 chassisNode:meshLodNode allNodes:lodnodes
	return lodNode
)

fn RsGetLod2 = (
	local meshLodNode = getnodebyname (RsVehicleName + "_l1_skin") exact:true ignorecase:true
	local lodnodes = #(
		wheelNodeL1 = getnodebyname ("wheelmesh_lf_l1") exact:true ignorecase:true,
		wheelNodeRL1 = getnodebyname ("wheelmesh_lr_l1") exact:true ignorecase:true,
		wheelNodeBFL1 = getnodebyname ("wheelmeshbk_f_l1") exact:true ignorecase:true,
		wheelNodeBRL1 = getnodebyname ("wheelmeshbk_r_l1") exact:true ignorecase:true,
		meshLodNode
	)
	lodNode = RsVehicleLod lodlevel:2 chassisNode:meshLodNode allNodes:lodnodes
	return lodNode
)

fn RsGetLod3 = (
	local meshLodNode = getnodebyname (RsVehicleName + "_l2_skin") exact:true ignorecase:true
	local lodnodes = #(
		wheelNodeL2 = getnodebyname ("wheelmesh_lf_l2") exact:true ignorecase:true,
		wheelNodeRL2 = getnodebyname ("wheelmesh_lr_l2") exact:true ignorecase:true,
		wheelNodeBFL2 = getnodebyname ("wheelmeshbk_f_l2") exact:true ignorecase:true,
		wheelNodeBRL2 = getnodebyname ("wheelmeshbk_r_l2") exact:true ignorecase:true,
		meshLodNode
	)
	lodNode = RsVehicleLod lodlevel:3 chassisNode:meshLodNode allNodes:lodnodes
	return lodNode
)

fn RsGetLod4 = (
	local meshLodNode = getnodebyname (RsVehicleName + "_l3_skin") exact:true ignorecase:true
	local lodnodes = #(
		meshLodNode
	)
	lodNode = RsVehicleLod lodlevel:4 chassisNode:meshLodNode allNodes:lodnodes
	return lodNode
)

fn RsGetUtilNodes = (
	local utilnodes = #(
		rotorNode1 = getnodebyname ("static_rotor1") exact:true ignorecase:true,
		rotorNode2 = getnodebyname ("static_rotor2") exact:true ignorecase:true,
		moveRotorNode1 = getnodebyname ("moving_rotor1") exact:true ignorecase:true,
		moveRotorNode2 = getnodebyname ("moving_rotor2") exact:true ignorecase:true,
		trackNodeL = getnodebyname ( "track_l" ) exact:true ignorecase:true,
		trackNodeR = getnodebyname ( "track_r" ) exact:true ignorecase:true
	)
	return utilnodes
)

fn RsGetExportNodes = (
	local exportNodes = 
		(RsGetLod0()).allNodes +
		(RsGetLod1()).allNodes + 
		(RsGetLod2()).allNodes +
		(RsGetLod3()).allNodes +
		(RsGetLod4()).allNodes +
		RsGetUtilNodes() + 
		RsGetClothNodes()
		
	return (exportNodes)
)

fn RsGetLodNodes = (
	local lodNodes = #()
	append lodNodes (RsGetLod0())
	append lodNodes (RsGetLod1())
	append lodNodes (RsGetLod2())
	append lodNodes (RsGetLod3())
	append lodNodes (RsGetLod4())
)

-- 
-- name: RsVehicleExportModelSkinned
-- desc: export the vehicles model
-- param: ExportLowerModels, flag that marks the second recursive invokation to export the lower model if found in scene
--
fn RsVehicleExportModelSkinnedFlat overwriteTCS:false exportLodSkels:false = 
(
	local success = true
	local cursel = selection as array
	
		
	RsVehicleSetupGlobals()
		
	meshNode = cursel[1]	
	local boneroot = rexGetSkinRootBone meshNode
	gRsUlog.LogMessage ("boneroot:"+boneroot as string)
	if undefined==boneroot then
	(
		gRsUlog.LogError ("Can't find boneroot for model "+meshNode as string)
		return gRsUlog.Validate()
	)
	
	local wheels = #((getNodeByName "wheelmesh_lf"),(getNodeByName "wheelmesh_lr"),(getNodeByName "wheelmeshbk_f"),(getNodeByName "wheelmeshbk_r"))

	for i = wheels.count to 1 by -1 do 
	(
		if(wheels[i] == undefined) then deleteItem wheels i
	)
	format "wheels: %\n" (wheels as string)

	local neededLods = #("_ng_skin",undefined, "_l1_skin", "_l2_skin","_l3_skin")
	for i = 1 to neededLods.count where neededLods[i]!= undefined do
	(
		local lodSuffix = neededLods[i]
		local moveDir = i - 2;
		local lodName = (RsVehicleName + lodSuffix)
		
		
		local lodNode = getNodeByName lodName
		if (lodNode == undefined) then
		(
			-- WUT? NO LOD? DO IT ANYWAY!	
			newLod = copy meshNode
			select newLod

			-- Need to do some skin black magic, or we'll get spaghetification. I'm not 100% sure
			-- why this works, but you need to redraw otherwise it gets borked.
			local sk = newLod.modifiers[#skin]

			sk.backTransform = false
			update newLod
			redrawViews()
			

			newLod.name = lodName

			for wh in wheels do
			(
				if(wh != undefined) then
				(
					local newWheel = copy wh
					newWheel.name = wh.name + substring lodSuffix 1 3 
					format "wheel copied: %\n" (wh as string)
				)
			)
		)
	)

	select meshNode


	RsVehicleUtil.CreateVehInst meshNode
	
	local clothNodes = RsGetClothNodes()
	local transnodes = RsGetTransNodes()		
	local exportNodes = RsGetExportNodes()
	
	for n in transnodes where undefined!=n do
		setuserprop n "exportTrans" "true"

	gObjsWithTerrainVertChannel = #()
		
	vehicleFile = RsVehicleSettings.GetStreamDir() + "/" + RsVehicleName

	RsDeleteDirectory vehicleFile
	RsDeleteFiles (vehicleFile + ".*")

	gRsUlog.LogMessage ("Selected and flagged nodes:")
	for n in exportNodes do
	(
		gRsUlog.LogMessage ("meshNode:"+n as string)
		if undefined==n then
			continue

		if not matchPattern n.name pattern:("*"+RsVehicleName+"*") then
		(
			setuserprop n "fragonly" "true"
		)
		
		-- Export everything as HD so we can assemble LOD hiearchies in the pipeline.
		setuserprop n "lod" "0"	

		if CheckForVertexChannels n then
			appendIfUnique gObjsWithTerrainVertChannel n
		
	)
	RsTreatTerrainChannelData()

	lodcount = 0
	local vehtcsclno = gRsPerforce.createChangelist "vehicle tcs auto checkin"
	for lod in RsGetLodNodes() do (
		
		if undefined==lod.chassisNode then
		(
			gRsUlog.LogError ("Couldn't find mesh node for vehicle LOD level "+lod.lodlevel as string+". Please make sure this vehicle is set up for next-gen export.")
			return (gRsUlog.Validate())
		)
		
		local newFolder = lodcount as string
		vehicleDir = vehicleFile + "/" + newFolder + "/"

		gRsUlog.LogMessage ("vehicleDir:"+vehicleDir as string)

		-- set user prop to export translations if contraints are found
		LookForTranslationConstraintsRec boneroot

		RsSelectHierarchy boneroot
		specfilename = sysInfo.tempdir + "spec.xml"
		gRsUlog.LogMessage ("specfilename:"+specfilename)
		RsCreateSpecFile boneroot specfilename useWildcard:false
		if not gRsUlog.Validate() do 
			return false

	--	select meshnode
		rexReset()
		graphRoot = rexGetRoot()

		local entity = rexAddChild graphRoot "entity" "Entity"
		rexSetPropertyValue entity "OutputPath" vehicleDir
		rexSetPropertyValue entity "SkipBoundSectionOfTypeFile" "true"
		rexSetPropertyValue entity "EntityWriteBoundSituations" "true"
		rexSetPropertyValue entity "EntityFragmentWriteMeshes" "true"
		rexSetPropertyValue entity "FragmentForceLoadCommonDrawable" "1"

		wheelListObjs = #()
		wheelListIds = #()

		RsVehicleUtil.SetupFragBounds boneroot entity vehicleDir wheelobjs:wheelListObjs wheelids:wheelListIds

		select lod.chassisNode

		skel = rexAddChild entity "skeleton" "Skeleton"
		rexSetPropertyValue skel "OutputPath" vehicleDir
		rexSetPropertyValue skel "SkeletonRootAtOrigin" "true"
		rexSetPropertyValue skel "SkeletonUseBoneIDs" "true"
		rexSetPropertyValue skel "ExportCtrlFile" specfilename
		--rexSetPropertyValue skel "ChannelsToExport" "(transX*;transY*;transZ*;)(rotX;rotY;rotZ;)"
		rexSetPropertyValue skel "SkeletonWriteLimitAndLockInfo" "true"
		rexSetPropertyValue skel "SkeletonOmitMissingTracks" "true"
		gRsUlog.LogMessage ("rex SKELETON node selection: "+(selection as array) as string)
		rexSetNodes skel

		toSelect = #()
		join toSelect lod.allNodes
		join toSelect (RsGetUtilNodes())

		local rexmeshobj = rexAddChild entity "mesh" "Mesh"
		rexSetPropertyValue rexmeshobj "OutputPath" vehicleDir
		rexSetPropertyValue rexmeshobj "ExportTextures" "false"
		rexSetPropertyValue rexmeshobj "TextureOutputPath" vehicleDir
		rexSetPropertyValue rexmeshobj "MeshForSkeleton" "true"		
		rexSetPropertyValue rexmeshobj "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"
		rexSetPropertyValue rexmeshobj "MeshAsAscii" (RsVehicleAsAscii as string)
		
		-- Cloth setup
		join toSelect (RsSetupVehicleCloth rexmeshobj entity lod)
		
		toSelect = makeUniqueArray toSelect
		for i=toSelect.count to 1 by -1 where undefined==toSelect[i] do
			deleteItem toSelect i
		for s in toSelect do
			print ("toSelect:"+s as string)
		select toSelect

		gRsUlog.LogMessage ("rex MESH node selection: "+(selection as array) as string)
		rexSetNodes rexmeshobj

		select lod.chassisNode
		
		fragment = rexAddChild entity "fragment" "Fragment"
		rexSetPropertyValue fragment "OutputPath" vehicleDir
		gRsUlog.LogMessage ("rex FRAGMENT node selection: "+(selection as array) as string) quiet:false
		rexSetNodes fragment

		boundobjs = #()
		RsCollCount = 0

		-- delete old bounds
		if RsDeleteFiles (vehicleDir + "/*.bnd") == false then 
		(
			gRsUlog.LogWarning ("couldnt delete bounds files for vehicle export")
		)
		if not gRsUlog.Validate() then
			return false

		print ("gRsUlog.Filename():"+gRsUlog.Filename())
		RexExport false (gRsUlog.Filename())
		--RsRexExportWithReport()
		if not gRsUlog.Validate() then
			return false

		deletefile specfilename

		for i = 1 to wheelListObjs.count do 
		(
			RsVehicleReplaceWheel vehicleDir wheelListObjs[i] wheelListIds[i]
		)
		if not gRsUlog.Validate() then
			return false
		
		select cursel
		
		forTextures = #()
		join forTextures lod.allNodes
		join forTextures (RsGetUtilNodes())
		join forTextures (RsGetClothNodes())
		
		RsExportVehicleTextures (vehicleDir + "/textures/") forTextures overwriteTCS vehtcsclno:vehtcsclno
		
		lodcount = lodcount + 1
	)
	
	
	
	if success do 
	(
		-- Export vehicle texture variations:
		local textureVariationList = sharedTextureListXML()
		textureVariationList.load ( maxFilePath + RsVehicleName + ".xml" )

		local texmapsVariations = ::RsVehicleTextureStruct texmaplist:textureVariationList.textures
		texmapsVariations.ExportVariations (vehicleFile + "/textures/") RsVehicleName overwriteTCS:overwriteTCS changelistNum:vehtcsclno

		RsVehicleUtil.CreateCustomRagebuilderScripts exportLodSkels
	)

	-- Auto submit any auto-generated tcs changelists:
	--RsP4SubmitOrDeleteChangelist vehtcsclno
	gRsPerforce.deleteChangelistIfItHasNoChanges vehtcsclno

	success = gRsUlog.Validate()

	select cursel

	return success
)

fn RsIsHDModelExport exportLower exportMp = (
	return (not (exportLower or exportMp))
)

fn RsIsLoModelExport exportLower exportMp = (
	return (exportLower and (not exportMp))
)

fn RsIsHDMPModelExport exportLower exportMp = (
	return ((not exportLower) and exportMp)
)

fn RsIsLoMPModelExport exportLower exportMp = (
	return (exportLower and exportMp)
)

-- 
-- name: RsVehicleExportModelSkinned
-- desc: export the vehicles model
-- param: ExportLowerModels, flag that marks the second recursive invokation to export the lower model if found in scene
--
fn RsVehicleExportModelSkinned ExportLowerModels:false ExportMPModels:false overwriteTCS:false exportLodSkels:false = 
(
	local success = true
	local cursel = selection as array
	
	if RsIsHDModelExport ExportLowerModels ExportMPModels  then
		RsVehicleSetupGlobals()
	
	meshNode = cursel[1]	
	local boneroot = rexGetSkinRootBone meshNode
	gRsUlog.LogMessage ("boneroot:"+boneroot as string)
	if undefined==boneroot then
	(
		gRsUlog.LogError ("Can't find boneroot for model "+meshNode as string)
		return gRsUlog.Validate()
	)

	RsVehicleUtil.CreateVehInst meshNode

	local clothNodes = $'cloth_*'
	local transnodes = #(
		wheelBoneL = getnodebyname ("wheel_lf") exact:true ignorecase:true,
		wheelBoneLR = getnodebyname ("wheel_lr") exact:true ignorecase:true,
		wheelBoneR = getnodebyname ("wheel_rf") exact:true ignorecase:true,
		wheelBoneRR = getnodebyname ("wheel_rr") exact:true ignorecase:true,
		chassisBone = getnodebyname ("chassis") exact:true ignorecase:true
	)
	
	local exportNodes = 
	(	lod0nodes = #(
		wheelNode = getnodebyname ("wheelmesh_lf") exact:true ignorecase:true,
		wheelNodeR = getnodebyname ("wheelmesh_lr") exact:true ignorecase:true,
		wheelNodeBF = getnodebyname ("wheelmeshbk_f") exact:true ignorecase:true,
		wheelNodeBR = getnodebyname ("wheelmeshbk_r") exact:true ignorecase:true,
		tireNode = getnodebyname ("tire") exact:true ignorecase:true
	)) +
	(	lod1nodes = #(
		wheelNodeL1 = getnodebyname ("wheelmesh_lf_l1") exact:true ignorecase:true,
		wheelNodeRL1 = getnodebyname ("wheelmesh_lr_l1") exact:true ignorecase:true,
		wheelNodeBFL1 = getnodebyname ("wheelmeshbk_f_l1") exact:true ignorecase:true,
		wheelNodeBRL1 = getnodebyname ("wheelmeshbk_r_l1") exact:true ignorecase:true,
		meshLodNode1 = getnodebyname (RsVehicleName + "_l1_skin") exact:true ignorecase:true
	)) + 
	(	lod2nodes = #(
		wheelNodeL2 = getnodebyname ("wheelmesh_lf_l2") exact:true ignorecase:true,
		wheelNodeRL2 = getnodebyname ("wheelmesh_lr_l2") exact:true ignorecase:true,
		wheelNodeBFL2 = getnodebyname ("wheelmeshbk_f_l2") exact:true ignorecase:true,
		wheelNodeBRL2 = getnodebyname ("wheelmeshbk_r_l2") exact:true ignorecase:true,
		meshLodNode2 = getnodebyname (RsVehicleName + "_l2_skin") exact:true ignorecase:true
	)) +
	(	lod3nodes = #(
		meshLodNode3 = getnodebyname (RsVehicleName + "_l3_skin") exact:true ignorecase:true
	)) +
	(	utilnodes = #(
		rotorNode1 = getnodebyname ("static_rotor1") exact:true ignorecase:true,
		rotorNode2 = getnodebyname ("static_rotor2") exact:true ignorecase:true,
		moveRotorNode1 = getnodebyname ("moving_rotor1") exact:true ignorecase:true,
		moveRotorNode2 = getnodebyname ("moving_rotor2") exact:true ignorecase:true,
		trackNodeL = getnodebyname ( "track_l" ) exact:true ignorecase:true,
		trackNodeR = getnodebyname ( "track_r" ) exact:true ignorecase:true
	))+ 
		clothNodes

	for n in transnodes where undefined!=n do
		setuserprop n "exportTrans" "true"
	
	gObjsWithTerrainVertChannel = #()
	if CheckForVertexChannels meshNode then
		appendIfUnique gObjsWithTerrainVertChannel meshNode

	gRsUlog.LogMessage ("Selected and flagged nodes:")
	for n in exportNodes do
	(
		gRsUlog.LogMessage ("meshNode:"+n as string)
		if undefined==n then
			continue
		
		if not matchPattern n.name pattern:("*"+RsVehicleName+"*") then
		(
			setuserprop n "fragonly" "true"
		)
		
		-- If it's a multiplayer vehicle export we shift the LOD hierarchy up by 1.
		if ExportMPModels then 
		(
			if 0!=(finditem lod1nodes n) then
				setuserprop n "lod" "0"
			else if 0!=(finditem lod2nodes n) then
				setuserprop n "lod" "0"
			else if 0!=(finditem lod3nodes n) then
				setuserprop n "lod" "1"
			else
				setuserprop n "lod" "2"
		)
		else
		(
			if 0!=(finditem lod0nodes n) then
				setuserprop n "lod" "0"
			else if 0!=(finditem lod1nodes n) then
				setuserprop n "lod" "0"
			else if 0!=(finditem lod2nodes n) then
				setuserprop n "lod" "1"
			else
				setuserprop n "lod" "2"
		)
		
		if CheckForVertexChannels n then
			appendIfUnique gObjsWithTerrainVertChannel n
	)
	RsTreatTerrainChannelData()
		
	RsIsLodScene = false
	
	if undefined!=meshLodNode1 and undefined!=meshLodNode2 do
		RsIsLodScene = true
	gRsUlog.LogMessage ("is LOD scene?:"+ RsIsLodScene as string)

	vehicleFile = RsVehicleSettings.GetStreamDir() + "/" + RsVehicleName

	-- do this before appending the new LOD folder names to catch transitions from oold scenes to LOD scenes.
	-- but only do it on first LOD exported!!
	if RsIsHDModelExport ExportLowerModels ExportMPModels then
	(
		RsDeleteDirectory vehicleFile
		RsDeleteFiles (vehicleFile + ".*")
	)
	
	local newFolder = "hi"
	if RsIsLoModelExport ExportLowerModels ExportMPModels then newFolder = "low" 
	else if RsIsHDMPModelExport ExportLowerModels ExportMPModels then newFolder =  "mp_hi"
	else if RsIsLoMPModelExport ExportLowerModels ExportMPModels then newFolder =  "mp_low"
	vehicleFile = vehicleFile + "/" + newFolder
	
	vehicleDir = vehicleFile + "/"
	gRsUlog.LogMessage ("vehicleDir:"+vehicleDir as string)

	-- set user prop to export translations if contraints are found
	LookForTranslationConstraintsRec boneroot

	RsSelectHierarchy boneroot
	specfilename = sysInfo.tempdir + "spec.xml"
	gRsUlog.LogMessage ("specfilename:"+specfilename)
	RsCreateSpecFile boneroot specfilename useWildcard:false
	if not gRsUlog.Validate() do 
		return false
	
--	select meshnode
	rexReset()
	graphRoot = rexGetRoot()

	local entity = rexAddChild graphRoot "entity" "Entity"
	rexSetPropertyValue entity "OutputPath" vehicleDir
	rexSetPropertyValue entity "SkipBoundSectionOfTypeFile" "true"
	rexSetPropertyValue entity "EntityWriteBoundSituations" "true"
	rexSetPropertyValue entity "EntityFragmentWriteMeshes" "true"
	rexSetPropertyValue entity "FragmentForceLoadCommonDrawable" "1"

	wheelListObjs = #()
	wheelListIds = #()

	RsVehicleUtil.SetupFragBounds boneroot entity vehicleDir wheelobjs:wheelListObjs wheelids:wheelListIds

	select meshNode

	skel = rexAddChild entity "skeleton" "Skeleton"
	rexSetPropertyValue skel "OutputPath" vehicleDir
	rexSetPropertyValue skel "SkeletonRootAtOrigin" "true"
	rexSetPropertyValue skel "SkeletonUseBoneIDs" "true"
	rexSetPropertyValue skel "ExportCtrlFile" specfilename
	--rexSetPropertyValue skel "ChannelsToExport" "(transX*;transY*;transZ*;)(rotX;rotY;rotZ;)"
	rexSetPropertyValue skel "SkeletonWriteLimitAndLockInfo" "true"
	rexSetPropertyValue skel "SkeletonOmitMissingTracks" "true"
	gRsUlog.LogMessage ("rex SKELETON node selection: "+(selection as array) as string)
	rexSetNodes skel

	toSelect = #()
	if RsIsHDModelExport ExportLowerModels ExportMPModels then
	(
		append toSelect meshNode
		join toSelect lod0nodes
	)
	else if RsIsHDMPModelExport ExportLowerModels ExportMPModels then
	(
		join toSelect lod1nodes
	)
	else if RsIsLoModelExport ExportLowerModels ExportMPModels then
	(
		join toSelect lod1nodes
		join toSelect lod2nodes
		join toSelect lod3nodes
	)
	else if RsIsLoMPModelExport ExportLowerModels ExportMPModels then
	(
		join toSelect lod2nodes
		join toSelect lod3nodes	
	)
	else
	(
		gRsUlog.LogError ("Not a valid vehicle export type.  Contact tools.")
		return false
	)
	join toSelect utilnodes
	
	local rexmeshobj = rexAddChild entity "mesh" "Mesh"
	rexSetPropertyValue rexmeshobj "OutputPath" vehicleDir
	rexSetPropertyValue rexmeshobj "ExportTextures" "false"
	rexSetPropertyValue rexmeshobj "TextureOutputPath" vehicleDir
	rexSetPropertyValue rexmeshobj "MeshForSkeleton" "true"		
	rexSetPropertyValue rexmeshobj "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"
	rexSetPropertyValue rexmeshobj "MeshAsAscii" (RsVehicleAsAscii as string)
	
	-- cloth
	clearSelection()
	select $cloth_*
	local clothMeshes = selection as array
	local meshesToOptimise = #()
	for clothIndex=1 to clothMeshes.count do
	(
		local lodgroupCount = 0
		local clothMesh = clothMeshes[clothIndex]

		local simModel = RsLodDrawable_GetSimulationModel clothMesh
		local renderModel = RsLodDrawable_GetRenderModel clothMesh
		if undefined!=renderModel or (RsLodDrawable_HasHigherDetailModel clothMesh) then
		(
			gRsUlog.LogMessage ("Skipping "+clothMesh.name+" as its a sim mesh and will hopefully be handled with the render model.") context:clothMesh quiet:false
			continue
		)

		append meshesToOptimise clothMesh
		-- set center to fragment's center for correct offset
		RsVehicleUtil.SetBaseMeshPivot clothMesh $chassis.pivot
		if undefined!=simModel then
		(
			append meshesToOptimise simModel -- optimise sim model 

			local difference = simModel.pivot - $chassis.pivot
			if (length difference)>0.001 then
				gRsUlog.LogError ("Model "+simModel.name+" needs to be exported in the chassis vertex space ("+(simModel.pivot as string)+"/"+($chassis.pivot as string)+"). Please align the pivot (cloth LODs need the same offset!).") context:simModel

			if not RsCloth.IsCloth simModel then 
				gRsUlog.LogError ("Model "+simModel.name+" is linked up to be a cloth simulation model, but is not flagged up as being cloth.") context:simModel

			clothMeshes[clothIndex] = simModel
			local clothGroup = RsLodDrawable_SetUserProps simModel &lodgroupCount hasCloth:true clothTypeGroup:"lodgroupcloth"
			join toSelect clothGroup
		)
		else
		(
			if not RsCloth.IsCloth clothMesh then 
				gRsUlog.LogError ("Model "+clothMesh.name+" has a cloth_ prefix, but is not flagged up as being cloth.") context:clothMesh
			local clothGroup = RsLodDrawable_SetUserProps clothMesh &lodgroupCount hasCloth:true clothTypeGroup:"lodgroupcloth"
			join toSelect clothGroup
		)

		appendIfUnique toSelect clothMesh
	)

	if meshesToOptimise.count>0 then
	(
--		RsCloth.SetupClothMeshesForExport meshesToOptimise
		RsCloth.SetupClothExpectedVertCount rexmeshobj meshes:meshesToOptimise
	)

	if clothMeshes.count>0 then
	(
		rexSetPropertyValue entity "EntitySplitLODGroupsByFlags" "true"
		rexSetPropertyValue entity "EntitySplitFlagGroupsToDrawables" "true"

		if not ExportLowerModels then
		(
			setUserProp meshNode "exclusiveTypeGroups" "lodgroup"
			setUserProp meshNode "specialFlags" "lodgroup"
		)
		else
		(
			if undefined!=meshLodNode1 then
			(
				setUserProp meshLodNode1 "exclusiveTypeGroups" "lodgroup"
				setUserProp meshLodNode1 "specialFlags" "lodgroup"
			)
			if undefined!=meshLodNode2 then
			(
				setUserProp meshLodNode2 "exclusiveTypeGroups" "lodgroup"
				setUserProp meshLodNode2 "specialFlags" "lodgroup"
			)
			if undefined!=meshLodNode3 then
			(
				setUserProp meshLodNode3 "exclusiveTypeGroups" "lodgroup"
				setUserProp meshLodNode3 "specialFlags" "lodgroup"
			)
		)
		RsCloth.SetupEnvClothForExport clothMeshes entity rexmeshobj
	)
	
	toSelect = makeUniqueArray toSelect
	for i=toSelect.count to 1 by -1 where undefined==toSelect[i] do
		deleteItem toSelect i
	for s in toSelect do
		print ("toSelect:"+s as string)
	select toSelect

	gRsUlog.LogMessage ("rex MESH node selection: "+(selection as array) as string)
	rexSetNodes rexmeshobj
	
	
	if RsIsHDModelExport ExportLowerModels ExportMPModels then
	(
		select meshNode
	)
	else if RsIsLoModelExport ExportLowerModels ExportMPModels then
	(
		clearSelection()
		if meshLodNode1 != undefined then selectmore meshLodNode1
		if meshLodNode2 != undefined then selectmore meshLodNode2
		if meshLodNode3 != undefined then selectmore meshLodNode3

		if selection.count<=0 then
		gRsUlog.LogError ("Scene is a LOD scene but no skinned LODs were found.")
	)
	else if RsIsHDMPModelExport ExportLowerModels ExportMPModels then
	(
		clearSelection()
		if meshLodNode1 == undefined then 
		(
			gRsUlog.LogError ("Attempting a multiplayer vehicle export with no LOD1 node.")
			return false
		)	
		else
		(
			selectmore meshLodNode1
		)
	)
	else if RsIsLoMPModelExport ExportLowerModels ExportMPModels then
	(
		clearSelection()
		if meshLodNode2 != undefined then selectmore meshLodNode2
		if meshLodNode3 != undefined then selectmore meshLodNode3

		if selection.count<=0 then
		gRsUlog.LogError ("Scene is an MP LOD scene but no skinned LODs were found.")
	)
	else
	(
		gRsUlog.LogError ("Not a valid vehicle export type.  Contact tools.")
		return false
	)

	fragment = rexAddChild entity "fragment" "Fragment"
	rexSetPropertyValue fragment "OutputPath" vehicleDir
	gRsUlog.LogMessage ("rex FRAGMENT node selection: "+(selection as array) as string) quiet:false
	rexSetNodes fragment

	boundobjs = #()
	RsCollCount = 0

	-- delete old bounds
	if RsDeleteFiles (vehicleDir + "/*.bnd") == false then 
	(
		gRsUlog.LogWarning ("couldnt delete bounds files for vehicle export")
	)
	if not gRsUlog.Validate() then
		return false

	print ("gRsUlog.Filename():"+gRsUlog.Filename())
	RexExport false (gRsUlog.Filename())
	--RsRexExportWithReport()
	if not gRsUlog.Validate() then
		return false
		
	deletefile specfilename

	for i = 1 to wheelListObjs.count do 
	(
		--RsVehicleReplaceWheel vehicleDir wheelListObjs[i] wheelListIds[i]
	)
	if not gRsUlog.Validate() then
		return false

	select cursel

	local vehtcsclno = undefined

	if (RsGenerateVehicleTCSFiles) do 
	(
		vehtcsclno = gRsPerforce.createChangelist "vehicle tcs auto checkin"
	)
	
	-- only on first run. Export ALL textures instead of split _hi version.
	if not ExportLowerModels then
	(
		local texmaps = ::RsVehicleTextureStruct()
		
		local allLodNodes = #(lod1nodes, lod2nodes, lod3nodes)
		for na in allLodNodes do
		(
			for n in na where undefined!=n do
			(
				RsGetTexMapsFromObjNoStrip n \
					texmaps.texmaplist \
					texmaps.maxsizelist \
					texmaps.isbumplist \
					texmapobjlist:texmaps.texmapobjlist \
					maptypelist:texmaps.maptypelist \
					texturetemplatelist:texmaps.texturetemplatelist
			)
		)
		local allNonLodNodes = #(#(meshNode), lod0nodes, utilNodes, clothNodes)
		for na in allNonLodNodes do
		(
			for n in na where undefined!=n do
			(
				RsGetTexMapsFromObjNoStrip n \
					texmaps.texmaplist \
					texmaps.maxsizelist \
					texmaps.isbumplist \
					texmapobjlist:texmaps.texmapobjlist \
					maptypelist:texmaps.maptypelist \
					texturetemplatelist:texmaps.texturetemplatelist
			)
		)

		gAllCurrentVehicleTextures = texmaps.texmaplist

		local texturestring = "texmaplist before filtering:\n"
		for t in texmaps.texmaplist do
			append texturestring ((t as string)+",\n")
		gRsUlog.LogMessage texturestring quiet:false
		
		sharedTextureList = #()		
		for sharedTXDStruct in RsVehicleSharedTXDStructs do
		(
			sharedTXDStruct.texListXML.reload()
			for textureNode in sharedTXDStruct.texListXML.textures do
			(
				appendIfUnique sharedTextureList (RsMakeSafeSlashes textureNode.file)
			)
		)
		local texturestring = "sharedTextureList:\n"
		for t in sharedTextureList do
			append texturestring ((t as string)+",\n")
		gRsUlog.LogMessage texturestring quiet:false

		texmaps.RemoveSharedFromTexMapList sharedTextureList 
		
		local texturestring = "texmaplist after filtering:\n"
		for t in texmaps.texmaplist do
			append texturestring ((t as string)+",\n")
		gRsUlog.LogMessage texturestring quiet:false

		local success = texmaps.Export vehicleDir RsVehicleName overwriteTCS:overwriteTCS changelistNum:vehtcsclno ExportMPModels:ExportMPModels
	)

	if success do 
	(
		-- Export vehicle texture variations:
		local textureVariationList = sharedTextureListXML()
		textureVariationList.load ( maxFilePath + RsVehicleName + ".xml" )
		
		local texmapsVariations = ::RsVehicleTextureStruct texmaplist:textureVariationList.textures
		texmapsVariations.ExportVariations vehicleDir RsVehicleName overwriteTCS:overwriteTCS changelistNum:vehtcsclno ExportMPModels:ExportMPModels

		RsVehicleUtil.CreateCustomRagebuilderScripts exportLodSkels
	)
	gRsPerforce.deleteChangelistIfItHasNoChanges vehtcsclno

	success = gRsUlog.Validate()
	
	select cursel
	
	return success
)

--
-- name: RsVehicleResourceModelSkinned
-- desc: resourcify the model data
--
fn RsVehicleResourceModelSkinned isPatch mods:false = 
(
	gRsUlog.init "Vehicle Resourcing"

	local vehicleName = RsVehicleName
	if matchPattern vehicleName pattern:"*_skin" then
	(
		vehicleName = (substring vehicleName 1 ((findString vehicleName "_skin")-1))
	)
	if matchPattern vehicleName pattern:"*_skel" then
	(
		vehicleName = (substring vehicleName 1 ((findString vehicleName "_skel")-1))
	)
	
	local rbFileName = RsVehicleSettings.GetScriptDir() + vehicleName
	if mods then
		rbFileName += "_mods"
	rbFileName += ".rb"
	gRsUlog.LogMessage ("rbFileName:"+rbFileName)
	RsMakeSurePathExists rbFileName

	local meshLodNode1 = getnodebyname (vehicleName + "_l1_skin") exact:true ignorecase:true
	local RsIsLodScene = false
	if meshLodNode1 != undefined then 
		RsIsLodScene = true
	
	gRsUlog.LogMessage ("is LOD scene?:"+RsIsLodScene as string)

	if mods then
	(
		RBGenVehicleResourcingScriptMods()
	)
	else
	(
		if ::gFlatLods then (
			RBGenVehicleResourcingScriptModelFlat()
		)
		else (
			RBGenVehicleResourcingScriptModel()
		)
	)
	if not gRsUlog.Validate() then
		return false
	
	gRsPerforce.postExportAdd()

	
	return (true)
)


--
-- name: RsVehicleSkinnedBatchExport
-- desc: Batch export vehicles listed in $(content)/batch/vehicles_skinned.xml
--
fn RsVehicleSkinnedBatchExport_Trigger batch_files breakForErrors saveSkinnedFiles needsSkinning:false overwriteTCS:false ngExport:false modExport:false = 
(
	gRsUlog.init "Vehicle Batch Export"

	RsP4LogUserLabelStatus()
	
	for maxfile in batch_files do 
	(
		gRsUlog.LogMessage ("Batch exporting: "+ maxfile)
		local retval = true
		
		--Suppress Max warnings before loading
		SetQuietMode true
		gRsUlog.quietMode = true
		gRsUlog.LogMessage ("gRsUlog quiet mode state:"+gRsUlog.quietMode as string)
		
		if loadMaxFile maxfile == false then 
		(
			gRsUlog.LogWarning (maxfile + " failed to load")
		)
		else 
		(
			if modExport then
			(
				retVal = ::RsVehicleRoll.ExportMods()
			)
			else 
			(
				if needsSkinning then
					skinMeshname = (substring maxfilename 1 (maxfilename.count - 4))
				else
					-- maxfile name has _skinned attached: Take off and replace with _skin
					skinMeshname = (substring maxfilename 1 (maxfilename.count - 7))
					
				gRsUlog.LogMessage ("Skin meshname:"+skinMeshname)
				
				sel = getNodeByName skinMeshname

				if sel ==  undefined or meshFound == false then 
				(
					gRsUlog.LogWarning (skinMeshname + " not found. File not exported.")
				)
				else 
				(
					select sel
					saveName = skinMeshname
					
					if needsSkinning then
					(
						local hasSkinObjects =  RsVehicleUtil.SkinOnAnyChildren sel
						gRsUlog.LogMessage("Vehicle has custom skinning: " + hasSkinObjects as string )
						retval = (RsVehicleCreateSkinned sel haveToBakeAnimations:(not hasSkinObjects))
						if retVal and saveSkinnedFiles then
						(
							local savepath = ((substring maxfile 1 (maxfile.count-4)) +"_skinned.max")
							gRsUlog.LogMessage ("Trying to check out and save skinned file: "+savepath)
							if gRsPerforce.edit savepath then
							(
								if not (saveMaxFile savepath quiet:true) then
								(
									gRsUlog.LogWarning ("Saving failed for skinned file: "+savepath)
								)
							)
							else
								gRsUlog.LogWarning ("Check out and saving failed for skinned file: "+savepath)
						)
					)
	-- 				else
	-- 				(
	-- 					sel.name = substring skinMeshname 1 (sel.name.count - 5)
	-- 				)
		
					if retval then
						retVal = ::RsVehicleRoll.ExportSkinned false overwriteTCS:overwriteTCS 
					
				)
			)
		)
		if breakForErrors and not retval then
			exit
	)
	
	RsVehicleCheckBatchExport RsVehicleBatchWarnings
	RsVehicleBatchWarnings = #()
	SetQuietMode false
	gRsUlog.quietMode = false
	gRsUlog.LogMessage "Batch export successfully finished. Resourcing to come..."
	return gRsUlog.Validate()
)

fn RsVehicleSkinnedBatchExport = 
(

	RsVehicleSetupGlobals()
	print "RsVehicleSkinnedBatchExport"
-- 	batch_list = BatchExportList()
-- 	batch_list.Load( RsConfigGetContentDir() + "/batch/vehicles_skinned.xml" )
-- 	
-- 	-- Loop through every batch export file.
-- 	batch_files = batch_list.GetMaxFilenames()

	try CloseRolloutFloater ::gRsBatchConvertFloater catch()
	::gRsBatchConvertFloater = newRolloutFloater "Batch export files" 300 600

	rollout RsTriggerBatchRollout "Invoke"
	(
		group "Batch process type"
		(
			radiobuttons processType "" labels:#("Not Skinned", "Already Skinned   ", "Mods") default:1 columns:3 offset:[25,0]
		)
		group "Options"
		(
			checkbox checkBreak "Break for errors " checked:false
			checkbox checkSaveSkinned "Save out _skinned files" checked:true
			checkbox overrideTcs "Override tcs files" checked:false
			checkbox chkNGExport "NG Export" checked:gFlatLods
			checkbox chkBuildImage "Build Vehicle Image" checked:true
		)
		group "Select"
		(
			label lblSelinfo "Collapse rollouts to ignore entire directories."
			button buttCheckAll "Check all" across:2
			button buttCheckNone "Check none"
		)
		group "Invoke"
		(
			button buttStart "Start" align:#center width:180
		)
		
		fn getFilesToBatchExport withSkinning =
		(

			if withSkinning then(
				::gRsBatchConvertFloater.rollouts[1].buttStart.text = "Start (Skin and Export)"
			)else(
				::gRsBatchConvertFloater.rollouts[1].buttStart.text = "Start (Export only)"
			)
			

			for r in ::gRsBatchConvertFloater.rollouts where not (matchPattern r.name pattern:"RsTriggerBatchRollout") do
				removeRollout r
			local dirindex = 1
			local rollouts = #()

			local searchDir = (RsConfigGetVehiclesSourceDir() + "*")
			
			-- dev_ng horrible hard coded fix for veh dir
			if (gRsBranch.name == "dev_ng") or (gRsBranch.name == "dev_gen9") then (
				searchDir = substitutestring searchDir "ng/" ""

			)

			local allDirectories = getDirectories (searchDir)
			

			for d in allDirectories do 
			(
				local allFiles = (getFiles (d + "/*.max"))
				d = substituteString d "\\" "/"
				local rolloutName = ("RsBatchExportRoll_"+dirindex as string)
				dirindex = dirindex+1
				local rolloutLabel = filterString d "/\\"
				rolloutLabel = rolloutLabel[rolloutLabel.count]
				for fi=allFiles.count to 1 by -1 where 
					(withSkinning and matchPattern allFiles[fi] pattern:"*_skinned*")  or
					(not withSkinning and not matchPattern allFiles[fi] pattern:"*_skinned*")  do
				(
					deleteItem allFiles fi 
				)
				if allFiles.count<1 then continue	
				
				local rc = rolloutCreator rolloutName rolloutLabel
				rc.begin()
				local index = 1
				for f in allFiles do
				(
					local controlName = "checkFileExport_"+index as string
					local controlLabel = filterString f "/\\"
					controlLabel = controlLabel[controlLabel.count]
					rc.addControl #checkbox controlName controlLabel paramstr:("checked:true")
					index = index+1
				)
				rc.addtext ("\nfn getCheckedFiles = for c in "+rolloutName+".controls where c.checked == true collect (\""+d+"\"+c.text)\n")
				rc.addtext ("\nfn checkFiles onOff = for c in "+rolloutName+".controls do c.checked = onOff \n")
				append rollouts (rc.end())
			)
			
			for r in rollouts do 
				AddRollout r ::gRsBatchConvertFloater
		)

	
		on RsTriggerBatchRollout open do
		(
			getFilesToBatchExport true
		)

		on buttCheckAll pressed do
		(
			if ::gRsBatchConvertFloater != undefined then
			(
				for ri=2 to ::gRsBatchConvertFloater.rollouts.count do
					::gRsBatchConvertFloater.rollouts[ri].checkFiles true
			)
		)

		on chkNGExport changed val do
		(
			gFlatLods = val
		)
		on buttCheckNone pressed do
		(
			if ::gRsBatchConvertFloater != undefined then
			(
				for ri=2 to ::gRsBatchConvertFloater.rollouts.count do
					::gRsBatchConvertFloater.rollouts[ri].checkFiles false
			)
		)
		
		on processType changed val do
		(
			getFilesToBatchExport (2!=val)
		)
		
		on buttStart pressed do
		(
			local files = #()
			local isModExport = (processType.state==3)
			
			if ::gRsBatchConvertFloater != undefined then
			(
				for ri=2 to ::gRsBatchConvertFloater.rollouts.count do
				(
					if(::gRsBatchConvertFloater.rollouts[ri].open == true) do
						join files (::gRsBatchConvertFloater.rollouts[ri].getCheckedFiles())
				)
			)
			if files.count>0 then
			(
				-- New: no success check for carrying on.
				gBatchExportIsRunning = true

				RsVehicleSkinnedBatchExport_Trigger files checkBreak.state checkSaveSkinned.state needsSkinning:(processType.state!=2) overwriteTCS:overrideTcs.state ngExport:chkNGExport modExport:isModExport
				
				gBatchExportIsRunning = false

				if not isModExport and chkBuildImage.checked then(
					if( 0 != BuildVehicleImage() ) then return false
				)
			)
		)
	)
	
	AddRollout RsTriggerBatchRollout ::gRsBatchConvertFloater
	
	return true
)