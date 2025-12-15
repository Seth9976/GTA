-- Rockstar Map Info
-- Rockstar North
-- 16/3/2005
-- by Greg Smith

-- Global info for exporting map sections

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------
filein "pipeline/export/maps/globals.ms"
filein "pipeline/util/rb_script_generator.ms"
filein "pipeline/export/maps/preview.ms"
filein "pipeline/export/maps/scenexml.ms"
filein "pipeline/util/p4_utils.ms"
filein "pipeline/export/maps/ptxd.ms"
filein "rockstar/helpers/parentiser.ms"
filein "pipeline/util/assert.ms"
filein "pipeline/util/ruby.ms"
filein "pipeline/export/maps/maptest.ms"
filein "pipeline/export/maps/collision.ms"
filein "pipeline/util/collision_type_mapping.ms"
filein "pipeline/util/terrain_utilities_globals.ms"
filein "pipeline/helpers/terrain/terrain_funcs.ms"
filein "pipeline/util/treelod_utils.ms"
filein "pipeline/helpers/arrays.ms"
filein "pipeline/util/scene.ms"

-----------------------------------------------------------------------------
-- Script Globals
-----------------------------------------------------------------------------

RsMapDir = ""
RsMapName = ""
RsMapObjectPrefix = ""
RsMapPrefixes = #()
RsMapIsGeneric = undefined
RsMapIsPatch = false

idxTemporary = getattrindex "Gta Object" "Temporary"
idxTXD = getattrindex "Gta Object" "TXD"
idxMiloPreview = getattrindex "Gta Object" "Milo Preview"
idxLodDistance = getattrindex "Gta Object" "LOD distance"
idxChildLodDistance = getattrindex "Gta Object" "Child LOD distance"
idxDontExport = getattrindex "Gta Object" "Dont Export"
idxGenerateCollision = getattrindex "Gta Object" "Generate Collision From Mesh"
idxCollisionIsTemporary = getattrindex "Gta Collision" "Is Temporary"
idxHdDistance = getattrindex "Gta Object" "HD Textures Distance"

idxGroupLodDistance = getattrindex "Gta Group" "LOD distance"
idxGroupTXD = getattrindex "Gta Group" "TXD"
idxGroupMiloPreview = getattrindex "Gta Group" "Milo Preview"
idxComboLod = getattrindex "Gta Object" "Is ComboLod"
idxShouldHaveComboLink = getAttrIndex "Gta Object" "Should Have Combo Link"
idxCoronaZBias = GetAttrIndex "Gta LightPhoto" "Corona Z-Bias"

defHdDistance = getAttrDefault "Gta Object" idxHdDistance
defChildLodDistance = getAttrDefault "Gta Object" idxChildLodDistance

global meshRenderFlags = #(
	getattrindex "Gta Object" "Mesh",
	getattrindex "Gta Object" "Shadow",
	getattrindex "Gta Object" "Paraboloid Reflection",
	getattrindex "Gta Object" "Mirror",
	getattrindex "Gta Object" "Water"
)

--
-- name: RsMapDeleteStream
-- desc: Function that will completely delete the maps stream content.
--
-- Assumes that the RsMapSetupGlobals has been invoked correctly.
--
fn RsMapDeleteStream = (

	
	local rubyFileName = (RsConfigGetLibDir()) + "/util/data_delete_tree.rb"
	
	local result = true

	local stream_map_dir = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/*"
	
	if((getDirectories(stream_map_dir)).count > 0) then (
	
		if ( RsRunRubyScript rubyFilename args:#("-r", stream_map_dir) != 0 ) then (
		
			gRsULog.LogWarning ("Failed to delete maps stream for " + (RsMapName as string) + " at " + (stream_map_dir as string))
			result = false
		)
	)

	local stream_script_dir = RsConfigGetMapStreamDir() + "script/" + RsMapName + "/*"
	
	if((getDirectories(stream_script_dir)).count > 0) then (

		if ( RsRunRubyScript rubyFilename args:#("-r", stream_script_dir) != 0 ) then
		(
			gRsULog.LogWarning ("Failed to delete scripts stream for" + (RsMapName as string) + " at " + (stream_script_dir as string))
			result = false
		)
	)
	
	result
)

--------------------------------------------------------------
-- checks that the map info has been set up
--------------------------------------------------------------
fn RsMapInfoCheck = (

	-- T.L. - Not sure if this is required for AP3.
	/*
	if RsMapDir == "" or RsMapName == "" then (
	
		gRsULog.LogError "Script error, RsMapName (and possibly other globals) not set up!"
		return false
	)
	*/
	
	return true
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn IsValidCollName collName = (

	retval = false

	if 	collName == "GLASS_WEAK" or \
		collName == "GLASS_MEDIUM" or \
		collName == "GLASS_STRONG" or \
		collName == "WINDSCREEN_WEAK" or \
		collName == "WINDSCREEN" or \
		collName == "WINDSCREEN_STRONG" or \
		collName == "WINDSCREEN_MED_WEAK" or \
		collName == "WINDSCREEN_MED_STRONG" then (
	
		retval = true
	)
	
	retval
)

idxCollType = getattrindex "Gta Collision" "Coll Type"
idxDynamic = getattrindex "Gta Object" "Is Dynamic"
idxFragment = getattrindex "Gta Object" "Is Fragment"

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsIsObjectSmashableRec model rootobj = (

	glassCount = 0
	foundRexBound = false

	if getattrclass model == "Gta Object" then (
		
		if RsDoesObjUseGlassShader model then (
		
			for obj in model.children do (

				if getattrclass obj == "Gta Collision" then (

					if classof obj == Col_Mesh then (

						hasGlass = false
						hasOther = false

						if obj.material != undefined then (

							if classof obj.material == MultiMaterial then (

								matList = #()
								RsMatGetMapIdsUsedOnObject obj matList

								for i = 1 to matlist.count do (

									matidx = finditem obj.material.materialIDList matlist[i]

									if matidx != 0 then (

										mat = obj.material.materiallist[matidx]

										if classof mat == RexBoundMtl then (

											foundRexBound = true

											colName = RexGetCollisionName mat									

											if (IsValidCollName colName) then (

												hasGlass = true		
											) else (

												hasOther = true
											)
										)
									)
								)				
							) else if classof obj.material == RexBoundMtl then (

								foundRexBound = true

								colName = RexGetCollisionName obj.material

								if IsValidCollName colName then ( 

									hasGlass = true		
								) else (

									hasOther = true
								)						
							)
						)

						if foundRexBound then (

							if hasGlass then (

								if (hasOther == false) then (

									glassCount = glassCount + 1
								) else (

									messagebox ("glass and non glass collision on object " + model.name)
								)
							)
						) else (

							colName = getattr obj idxCollType

							if IsValidCollName colName then (

								glassCount = glassCount + 1			
							)
						)
					) else (
					
						colName = getattr obj idxCollType

						if IsValidCollName colName then ( 

							messagebox ("glass set on box collision: " + obj.name)
						)
					)
				)
			)
						
			if glassCount == 0 then (
			
				messagebox ("no glass collision on object with glass shader " + model.name)
			)
						
			if glassCount > 1 then (

				messagebox ("more than one glass collision on object " + model.name)
				glassCount = 0
			)
		)		
		
		for obj in model.children do (
		
			glassCount = glassCount + RsIsObjectSmashableRec obj rootobj
		)
	)
	
	glassCount
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsIsObjectSmashable model = (

	isSmashable = false

	if getattr model idxDynamic == false then (
	
		messagebox ("smashable turned off because " + model.name + " isn't dynamic")
	) else (

		if getattr model idxFragment == false then (
		
			isSmashable = true
		) else (

			glassCount = RsIsObjectSmashableRec model model

			if glassCount > 0 then (

				isSmashable = true
			) else (

				messagebox ("no glass found on " + model.name + " so smashable turned off")
			)
		)
	)
	
	isSmashable
)

global RsCurrentTagID = 0


fn RsSetAnimTagRec obj isroot:false = (
	
	local objID = undefined

	if not isProperty obj "name" and undefined!=getuserprop obj "tag" then
	(
		gRsUlog.LogWarning ("Bone "+obj as string+" has no \"name\" property and cannot be tagged.")
		RsUserProp_Clear obj "tag"
	)
	
	local tagProp = getuserprop obj "tag"
	if undefined==tagProp or tagProp.count<=0 or tagProp[1]!="#" then
	(
		if undefined!=tagProp and tagProp.count>0 and RsBoneTagMap.containsKey tagProp then
		(
			local newBoneTag = RsBoneTagMap.item tagProp
			gRsUlog.LogMessage ("Bone "+obj as string+" is tagged as "+tagProp as string+". Replacing with tag "+newBoneTag as string+".")
			setuserprop obj "tag" newBoneTag
		)
		else
		(
			if isroot then 
			(
				objID = "#0"
			) else (
				objID = "#" + ((rexGetBoneHash obj.name) as string)
			)

			setuserprop obj "tag" objID
			RsCurrentTagID = RsCurrentTagID + 1
		)
	)
	for childobj in obj.children do (
	
		RsSetAnimTagRec childobj
	)
)

fn RsSetAnimTag obj = (

	RsCurrentTagID = 0

	if obj != undefined then 
	(
		local boneroot = rexGetSkinRootbone obj
		if undefined!=boneroot then
			obj = boneroot
		
		RsSetAnimTagRec obj isroot:true
	)
)

fn RsSetParticleBoneTags obj isroot:false = (
	
	for childobj in obj.children do (

		idxAttach = undefined

		if "RAGE Particle"==(getattrclass childobj) then 
		(
			idxAttach = getattrindex "RAGE Particle" "Attach"
		) 
		else if classof childobj == GtaExplosion then 
		(
			idxAttach = getattrindex "Gta Explosion" "Attach"
		) 
		else if getattrclass childobj == "Gta Light" then 
		(
			idxAttach = getattrindex "Gta Light" "Attach"
		) 
		else if getattrclass childobj == "Gta LightPhoto" then 
		(
			idxAttach = getattrindex "Gta LightPhoto" "Attach"
		) 
		else if getattrclass childobj == "Gta Swayable" then 
		(
			idxAttach = getattrindex "Gta Swayable" "Attach"
		)
		
		if idxAttach == undefined then (
		
			RsSetParticleBoneTags childobj
		) else (
		
			boneid = 0
		
			if isroot == false then (
			
				boneid = rexGetBoneHash obj.name
			)
			setattr childobj idxAttach boneid	
		)
	)
)

fn RsSetupTexturePacking allmodels modelsin = 
(
	RsMapExportCancelled = false

	local idxNoTXD = getattrindex "Gta Object" "No TXD"
	local idxTXD = getattrindex "Gta Object" "TXD"
	local idxREALTXD = getattrindex "Gta Object" "REALTXD"
	local idxPackTextures = getattrindex "Gta Object" "Pack Textures"

	local txdlist = #()
	RsGetSortedTxdList allmodels txdlist

	gRsUlog.ProfileStart "Setting up texpacking"
	progressStart "Setting up texpacking"
	-- Make sure that progress-bar appears early on:
	progressUpdate 100.0
	progressUpdate 0.0

	--Create structure to load up the parent txd file and find promoted textures
	local parentTxdStruct = ParentTxd() 
	
	if ( RsProcessGTXDDependencies ) then
	(
		local txdFile = (RsConfigGetAssetsDir core:true + "maps/ParentTxds.xml")
		gRsPerforce.sync txdFile
		if (parentTxdStruct.Load txdFile txdlist) == false then
		(
			RsMapExportCancelled = true
			return (not RsMapExportCancelled)
		)
	)
	
	for i = 1 to modelsin.count while (RsMapProgress i modelsin.count) do 
	(
		local model = modelsin[i]

		if getattrclass model == "Gta Object" then (
					
			valTXD = getattr model idxTXD
			setattr model idxREALTXD valTXD
			setattr model idxNoTXD false		
					
			if getattr model idxPackTextures == true then (

				setattr model idxNoTXD true

			) 
			else 
			(
				txdname = RsLowercase (getattr model idxTxd)

				texmaplist = #()
				maxsizelist = #()
				isbumplist = #()				

				RsGetTexMapsFromObj model texmaplist maxsizelist isbumplist
				for i = 1 to parentTxdStruct.mapTxdList.count where
							undefined != parentTxdStruct.promotedTextureList[i]
						do
				(
					if (toLower parentTxdStruct.mapTxdList[i] == txdname) do
					(
						for j = 1 to parentTxdStruct.promotedTextureList[i].count do
						(
							result = findItem texmaplist parentTxdStruct.promotedTextureList[i][j]
							if ( result != 0 ) do
							(
								if (texmaplist[result] != undefined) do deleteItem texmaplist result
								if (maxsizelist[result] != undefined) do deleteItem maxsizelist result
								if (isbumplist[result] != undefined) do deleteItem isbumplist result
							)
						)
					)
				)
				if texmaplist.count == 0 then (

					setattr model idxNoTXD true
				)
			)			
		)
	)
	
	progressEnd()
	
	gRsUlog.ProfileEnd context:"Setting up texpacking"
	return (not RsMapExportCancelled)
)

fn RsHasChildMeshes model = (

	for obj in model.children do (
	
		if classof obj != GtaProcObj then (
	
			if canconvertto obj Editable_Mesh then (

				return true
			)
		)
	)
	
	false
)

fn RsPreScanFlagsWithXrefs modelsin = 
(
	RsMapExportCancelled = false
	
	idxPriority = getattrindex "Gta Object" "Priority"

	progressStart "setting up ref-objects for export"

	for i = 1 to modelsin.count while (RsMapProgress i modelsin.count) do 
	(
		local model = modelsin[i]

		if getattrclass model == "Gta Object" then (
		
			if isRefObj model then (
			
				if RsSceneLink.getparent LinkType_LOD model != undefined then (
				
					setattr model idxPriority 0
				)
				
			) else (
			
				setattr model idxPriority 0
			)		
		)
	)
	
	progressEnd()
	
	return (not RsMapExportCancelled)
)

--------------------------------------------------------------
-- make sure any dependant flags are on before continuing with export
--------------------------------------------------------------
fn RsPreScanFlags modelsin = 
(
	RsMapExportCancelled = false

	idxBlockID = getattrindex "Gta Object" "BlockID"
	idxDynamic = getattrindex "Gta Object" "Is Dynamic"
	idxFragment = getattrindex "Gta Object" "Is Fragment"
	idxAttribute = getattrindex "Gta Object" "Attribute"
	idxInstanced = getattrindex "Gta Object" "Instanced"
	idxPackTextures = getattrindex "Gta Object" "Pack Textures"
	idxTXD = getattrindex "Gta Object" "TXD"
	idxAnim = getattrindex "Gta Object" "Anim"
	idxHasAnim = getattrindex "Gta Object" "Has Anim"
	idxHasUvAnim = getattrindex "Gta Object" "Has UvAnim"
	idxIsFixed = getattrindex "Gta Object" "Is Fixed"
	idxPriority = getattrindex "Gta Object" "Priority"
	idxEnAmbMultiplier = getattrindex "Gta Object" "Enable Ambient Multiplier"
	
	-- scan through the models
 
	progressStart "Setting up objects for export"

	for i = 1 to modelsin.count while (RsMapProgress i modelsin.count) do 
	(
		model = modelsin[i]
		
		if getattrclass model == "Gta Object" then (

			if RsIsAnyLOD model then (
			
				setattr model idxDynamic false
				setattr model idxFragment false
			)
			
			if RsSceneLink.getparent LinkType_LOD model != undefined then (
			
				setattr model idxPriority 0
			)

			-- gunnard: particles can be attached to skeltons which need not be geometry
			RsSetParticleBoneTags model isroot:true
			local boneroot = rexGetSkinRootbone model
			if undefined!=boneroot then
				RsSetParticleBoneTags boneroot isroot:true

			if getattr model idxFragment == true then (

				setattr model idxDynamic true
			)
			
			/*else if RsHasChildMeshes model and getattr model idxDynamic == true and getattr model idxIsFixed == false then (
			
				setattr model idxFragment true	
			)*/
			
			if getattr model idxFragment == true then (
			
				setattr model idxIsFixed false
			)
			
			if getattr model idxHasAnim then (
				
				RsIsObjectAnimated model
			)

			if getattr model idxHasUvAnim then (
				
				RsIsObjectUVAnimated model
			)		
			
			if getattr model idxHasAnim or getattr model idxHasUvAnim then (
			
				RsSetAnimTag model
			
				setattr model idxAnim RsMapName
			) else (
			
				setattr model idxAnim ""
			)
			
			-- We don't have 'instanced' shaders any more...
			setattr model idxInstanced false
			
			if RsIsTreeBillboard model model.material then
			(
				setuserprop model "rexFlipUV3" true
			)
			else
			(
				RsUserProp_Clear model "rexFlipUV3"
			)
			
			--AJM: bug:244752
			-- All Gta Object's that aren't in actual prop files are to have this Enable
			-- Ambient Multiplier option set to false (default of the attribute is true, but leaving it
			-- that way to not change how artists set up the props).
			-- Updated to not do this for interiors either - bug:532406
			if RsMapType != #prop and RsMapType != #interior then 
			if 	RsMapType != #prop and RsMapType != #interior then
			if 	RsMapType != #prop and RsMapType != #interior and
				-- GD adding esception case for combo'ed veg - Neal's sorting out that combolods have the right state of this multiplier.
				not getattr model idxComboLod then 
			(
				setattr model idxEnAmbMultiplier false
			)			
			
			if 	RsMapType == #prop then
			(
				local comboLodLinks = #()
				RsSceneLink.Getparents LinkType_CombinerMesh model &comboLodLinks
				if comboLodLinks.count>0 then
					setAttr model idxShouldHaveComboLink true
			)
			
		)
	)
	
	progressEnd()

	-- Blank out the progress-text, as proper redraw won't happen for a while:
	progressStart ""; progressUpdate 100.0; progressEnd()
	
	return (not RsMapExportCancelled)
)

--
-- name: RsMapConvertOldAttributes
-- desc: Used to do any conversions from old attributes to new attributes
-- as required.  Useful to add a date so after 4 or 5 months we can remove
-- each once they should've phased across.
--
fn RsMapConvertOldAttributes objList = (

	idxMirror = getattrindex "Gta MloPortal" "Mirror"
	idxMirrorFloor = getattrindex "Gta MloPortal" "Mirror Floor"
	idxMirrorType = getattrindex "Gta MloPortal" "Mirror Type"
	
	for obj in objList do
	(
		if getattrclass obj == "Gta MloPortal" then
		(
			-- 12/09/12 - AJM: bug:736701 - 2 new portal mirror flags were added, so now we have a drop-down list to 
			-- choose from in the attributes.  The older current flags are now hidden ("Mirror" and "Mirror Floor") and 
			-- checked here to see if they're set, and then sets the appropriate value in the new "Mirror Type" int attribute
			local MIRROR_VAL = 1
			local MIRROR_FLOOR_VAL = 2

			if (getattr obj idxMirrorFloor == true) then
			(
				setattr obj idxMirrorType MIRROR_FLOOR_VAL				

				-- Set the values to false now so they don't get checked in future.
				setattr obj idxMirror false
				setattr obj idxMirrorFloor false
			)
			else if (getattr obj idxMirror == true) do
			(
				setattr obj idxMirrorType MIRROR_VAL

				-- Set the values to false now so they don't get checked in future.
				setattr obj idxMirror false
				setattr obj idxMirrorFloor false
			)
		)
	)
)

--
-- name: RsMapSetupInfo
-- desc: setup the above variables (used in exporting various info)
--
fn RsMapSetupInfo map = 
(
	RsMapExportCancelled = false

	RsMapConvertOldAttributes $objects

	allmodels = #()
	RsGetMapObjectsWithXrefs map.exportObjects allmodels
	
	if not RsMapExportCancelled do 
	(
		RsPreScanFlagsWithXrefs allmodels
	)

	objList = #()
	
	if not RsMapExportCancelled do 
	(
		RsGetMapObjects map.exportObjects objList
	)

	if not RsMapExportCancelled do 
	(
		RsPreScanFlags objList
	)
	
	if not RsMapExportCancelled do 
	(
		RsLoadParentFileList RsMapName
	)
	
	if not RsMapExportCancelled do 
	(
		RsSetupTexturePacking map.exportObjects objList
	)
		
	return (not RsMapExportCancelled)
)


--
-- name: RsMapBuildImages
-- desc: Build the map asset resources and zips from stream directory.
--
fn RsMapBuildImages maps rebuild:false patchExport:false patchCollision:false selectedExport:false lookupDependencies:true resource:true = (
	
	local buildSuccess = true
	buildSuccess = ( RsMapAsset.Build maps rebuild:rebuild patchExport:patchExport patchCollision:patchCollision selectedExport:selectedExport resource:resource )
	
	if (not buildSuccess) do 
	(
		gRsULog.LogError "Platform conversion failed.  See errors above." 
	)
	
	buildSuccess	
)

struct RsMapExportFragments 
(
	RsFragmentExtension = "_frag_",
	RsFragmentTempExtension = "_fragtemp_",
	
	idxFragment = getattrindex "Gta Object" "Is Fragment",
	idxFragProxy = getattrindex "Gta Object" "Is FragProxy",
	idxDontExport = getattrindex "Gta Object" "Dont Export",
	idxDontAddIPL = getattrindex "Gta Object" "Dont Add To IPL",
	freezeProxies = true,
	fragObjs = #(),

	--------------------------------------------------------------
	-- Removes "_frag_" suffix(es) from object-name:
	--------------------------------------------------------------
	fn getNonFragmentName src = 
	(
		RsStripSuffix src RsFragmentExtension
	),

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn getNonFragmentTempName src = 
	(
		RsStripSuffix src RsFragmentTempExtension
	),
	
	fn GetCheckObjs objs:objects = 
	(
		for obj in objs where 
			undefined==obj.parent and
			IsExportRootNode obj 
		collect obj
	),

	--------------------------------------------------------------
	-- Frag-proxies are given _fragtemp_ suffixes, 
	-- and frag-objects have their suffixes removed,
	-- to provide correct names to game.
	--------------------------------------------------------------
	fn preExportRename = 
	(
		-- This is printed before the first rename-message:
		local statusHeaderText = "Pre-export frag renames:\n"
		local printStatusHeader = true
		
		local checkObjs = GetCheckObjs()
		
		-- Rename the fragment-root objects back to their proper name:
		for obj in checkObjs where (getattr obj idxFragProxy == true) do 
		(
			-- Strip fragtemp suffix, if found:
			local nonFragName = getNonFragmentTempName obj.name
			
			-- Find node in scene with matching frag-suffix:
			local foundNode = getnodebyname (nonFragName + RsFragmentExtension) exact:true
			
			-- Alternatively, find node in scene without the suffix:
			if (foundNode == undefined) do 
			(				
				foundNode = getnodebyname (nonFragName) exact:true
			)
			
			if (foundNode == undefined) or (getattr foundNode idxFragment == false) then 
			(
				-- If no matching non-proxy object was found, make this object be the non-proxy:
				setattr obj idxFragProxy false
				
				if (obj.name != nonFragName) do 
				(
					if printStatusHeader do 
					(
						format statusHeaderText
						printStatusHeader = false
					)
					obj.name = nonFragName
				)
			) 
			else 
			(
				if not isRefObj obj do 
				(
					-- Add fragtemp suffix to proxy-object name:
					local newName = nonFragName + RsFragmentTempExtension
					if (obj.name != newName) do 
					(
						if printStatusHeader do 
						(
							format statusHeaderText
							printStatusHeader = false
						)
						
						obj.name = newName
						
					)
				) 
			)
		)
		
		-- Ensure that all fragtemp-suffixed objects in scene, flagged or not, are set to not export:
		local fragTempPattern = "*" + RsFragmentTempExtension
		for obj in objects where (matchPattern obj.name pattern:fragTempPattern) do 
		(
			setattr obj idxDontExport true
			setattr obj idxDontAddIPL true
		)		
		
		-- Rename frag-objects to their proper export-names:
		for obj in checkObjs where (getattr obj idxFragment == true) do 
		(
			local newName = getNonFragmentName obj.name
			if (obj.name != newName) do 
			(
				if printStatusHeader do 
				(
					format statusHeaderText
					printStatusHeader = false
				)
				
				obj.name = getNonFragmentName obj.name
				
			)
		)
	),
	
	fn postExportRename = 
	(
		local checkObjs = GetCheckObjs()
		
		-- This is printed before the first rename-message:
		local statusHeaderText = "Post-export frag renames:\n"
		local printStatusHeader = true
		
		-- Add frag suffix to frag-objects:
		for obj in checkObjs where (getattr obj idxFragment == true) do 
		(
			local newName = obj.name
			if not matchPattern newName pattern:("*"+RsFragmentExtension) then
				append newName RsFragmentExtension
			if (obj.name != newName) do 
			(
				if printStatusHeader do 
				(
					format statusHeaderText
					printStatusHeader = false
				)
				

			
				obj.name = newName
				
			)
		)
		
		-- Strip fragtemp suffix from fragment-proxy names:
		for obj in checkObjs where (getattr obj idxFragProxy == true) do 
		(
			local newName = getNonFragmentTempName obj.name
			if (obj.name != newName) do 
			(
				if printStatusHeader do 
				(
					format statusHeaderText
					printStatusHeader = false
				)
				
				obj.name = newName
				
			)
		)
	),

	fn tryRemoveMaterialFromSceneMaterials mat =
	(
		if undefined==mat then
			return false
		mat_index = finditem scenematerials mat
		if( mat_index > 0 ) then
		(
			deleteitem scenematerials mat_index
		)
	),

	--------------------------------------------------------------
	-- Build frag-proxy mesh:
	--------------------------------------------------------------
	fn buildObjFrags rootobj parobj = 
	(
		for childobj in parobj.children where 
			isValidNode childobj 
		do 
		(
			if 	(getAttrClass childobj == "Gta Object") and 
				((getUserProp childobj "isdamage") != True) and
				not (RsLodDrawable_HasHigherDetailModel childobj) and
				not (RsLodDrawable_IsRenderModel childobj) do 
			(
				newchild = copy childobj
				convertToMesh childobj
				
				cloned_material = copy childobj.material-- take reference to material for tidy up
				if undefined==cloned_material then
					gRsUlog.LogWarning ("Object \""+childobj.name+"\" has no material.") context:childobj
				newchild.material = cloned_material
				previous_rootobj_material = rootobj.material-- take reference to material for tidy up
				local attachMat = #IDToMat
				if newchild.material == undefined then 
					attachMat = #neither
				meshop.attach rootobj newchild attachMat:attachMat condenseMat:true
				
				if(freezeProxies) then freeze rootobj

				tryRemoveMaterialFromSceneMaterials cloned_material
				tryRemoveMaterialFromSceneMaterials previous_rootobj_material
			)
			
			buildObjFrags rootobj childobj
		)
	),


	fn removeAllModifiers obj = 
	(
		modCount = obj.modifiers.count

		for i = 1 to modCount do 
		(
			deletemodifier obj 1
		)
	),

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn buildAllFragments silent:false objs:objects = 
	(
		
		RsMapExportCancelled = false
		
		local anyFragments = false
		local checkObjs = GetCheckObjs objs:objs
		
		for obj in checkObjs while not anyFragments do 
		(
			if isKindOf obj Dummy do obj = obj.children[1]

			if (isValidNode obj) and (getattrclass obj == "Gta Object") and (getattr obj idxFragment == true) do 
			(
				anyFragments = true
			)
		)
		
		if not anyFragments do return true
		
		local rebuildFragments = false
		
		if silent or (RsQueryBoxTimeOut "rebuild fragment proxies?" timeout:25 yesToAll:true cancel:true) do 
		(		
			rebuildFragments = true
		)
		
		progressStart "Rebuilding fragments"
		
		local buildFragsMsg = "Building All Fragments"
		gRsUlog.ProfileStart buildFragsMsg

		local fragObjs = for obj in checkObjs collect 
		(
			if isKindOf obj Dummy do obj = obj.children[1]
				
			if (isValidNode obj) and (getattrclass obj == "Gta Object") and (getattr obj idxFragment == true) then obj else dontCollect 
		)
		
		local objCount = fragObjs.count
		
		for i = 1 to objCount while (RsMapProgress i objCount) do 
		(
			local obj = fragObjs[i]
			
			local sourceName = getNonFragmentName obj.name
			local fragTempName = sourceName + RsFragmentTempExtension

			-- Tidy up, deleting copies with same name too:
			local fragTempObjs = for obj in geometry where (matchPattern obj.name pattern:fragTempName) collect obj
			if rebuildFragments and (fragTempObjs.count != 0) do 
			(
				for thisObj in fragTempObjs do 
				(
					tryRemoveMaterialFromSceneMaterials thisObj.material
				)
				
				delete fragTempObjs
				
				fragTempObjs.count = 0
			)

			-- Rebuild the proxy object, if required:
			if (fragTempObjs.count == 0) and (isValidNode obj) do 
			(
				if (obj.name != sourceName) do (obj.name = sourceName)

				fragTempObj = copy obj
				removeAllModifiers fragTempObj
				convertToMesh fragTempObj
				fragTempObj.name = fragTempName
				
				if rebuildFragments do 
				(
					buildObjFrags fragTempObj obj
				)

				setattr fragTempObj idxFragProxy true
				setattr fragTempObj idxDontExport false
				setattr fragTempObj idxDontAddIPL false
			)
		)
		gRsUlog.ProfileEnd context:buildFragsMsg
		
		progressEnd()
		
		-- Give frag/proxy objects their non-export-time names:
		postExportRename()
		
		return (not RsMapExportCancelled)
	)
)
global gRsMapExportFragments = RsMapExportFragments()


struct audiomat (objectname,bonehash,amat)
idxCollisionMaterial = getattrindex "Gta Collision" "Audio Material"
RsDialogState = #yes

--------------------------------------------------------------
--
--------------------------------------------------------------
fn RsCheckAudioMaterialsOnObject obj rootobj audiomatobjlist newaudiomatobjectlist = (

	if getattrclass obj == "Gta Object" then (
	
		foundFirst = false
		valFirstCollisionMaterial = ""
	
		for childobj in obj.children do (

			if getattrclass childobj == "Gta Collision" then (

				valCollisionMaterial = getattr childobj idxCollisionMaterial
				valBoneID = atHash16(obj.name)
				
				if obj == rootobj then (

					valBoneID = 0
				)

				if valCollisionMaterial != "" and foundFirst == false then (

					for item in audiomatobjlist do (

						if item.bonehash == valBoneID then (

							if item.amat != valCollisionMaterial then (								
								
								if RsDialogState != #yesall and RsDialogState != #noall then (
								
									RsDialogState = RsQueryBoxAll (obj.name + " has " + valCollisionMaterial + " audio mat but was last exported as " + item.amat + ". Revert to exported data?")
								)
								
								if RsDialogState == #yesall or RsDialogState == #yes then (
																
									valCollisionMaterial = item.amat
								)
							)
						)
					)
				
					valFirstCollisionMaterial = valCollisionMaterial
					foundFirst = true
					append newaudiomatobjectlist (audiomat rootobj.name valBoneID valCollisionMaterial)			
				)
			)
		)
		
		for childobj in obj.children do (

			if getattrclass childobj == "Gta Collision" then (
			
				setattr childobj idxCollisionMaterial valFirstCollisionMaterial
			)
		)
	)
	
	for childobj in obj.children do (
	
		RsCheckAudioMaterialsOnObject childobj rootobj audiomatobjlist newaudiomatobjectlist
	)
)

--------------------------------------------------------------
--
--------------------------------------------------------------
fn RsCheckAudioMaterials amatfilename allobjects = (

	RsDialogState = #yes
	
	audiomatlist = #()
	newaudiomatlist = #()

	-- load in a current amat file
	
	amatfile = openfile amatfilename mode:"r"
	
	if amatfile != undefined then (
	
		while (eof amatfile) == false do (

			amatfileline = readline amatfile
			amatfiletokens = filterstring amatfileline ", "

			amat = amatfiletokens[3]

			if amat == undefined then amat = ""

			append audiomatlist (audiomat amatfiletokens[1] (amatfiletokens[2] as integer64) amat)
		)

		close amatfile
	)

	objList = #()
	RsGetMapObjects allobjects objList
	
	for obj in objList do (
	
		audiomatobjlist = #()
		newaudiomatobjlist = #()
	
		for audiomatentry in audiomatlist do (
		
			if audiomatentry.objectname == obj.name then (
			
				append audiomatobjlist audiomatentry
			)
		)
	
		RsCheckAudioMaterialsOnObject obj obj audiomatobjlist newaudiomatobjlist
		
		newaudiomatlist = newaudiomatlist + newaudiomatobjlist
	)
	
	amatfile = openfile amatfilename mode:"w"
	
	if amatfile != undefined then (
	
		for entry in newaudiomatlist do (
		
			format "%,%,%\n" entry.objectname entry.bonehash entry.amat to:amatfile			
		)
		
		close amatfile
	)
	
	true
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsVector2IsLess a b = (

	retval = true

	for i = 1 to 2 do (
	
		if retval == true and a[i] >= b[i] then (
		
			retval = false
		)
	)
	
	retval
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsVector2IsGreater a b = (

	retval = true

	for i = 1 to 2 do (
	
		if retval == true and a[i] <= b[i] then (
		
			retval = false
		)
	)
	
	retval	
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsIsPointInBlock pnt halfWidth halfHeight inverseTransform = (

	retval = false

	pnt = pnt * inverseTransform
	blkmin = [-halfWidth,-halfHeight,0]
	blkmax = [halfWidth,halfHeight,0]

	if (RsVector2IsGreater pnt blkmin) and (RsVector2IsLess pnt blkmax) then (
	
		retval = true
	)

	retval
)

idxRoomID = getattrindex "Gta Collision" "Room ID"

fn RsCalculateCollisionFromMilo objs = (

	roomID = 1

	for obj in objs do ( 
	
		if classof obj == GtaMloRoom then (
		
			roomID = roomID + 1
		
			for childobj in obj.children do (
			
				if getattrclass childobj == "Gta Collision" then (
				
					setattr childobj idxRoomID roomID
				)
			)
		) else if getattrclass obj == "Gta Collision" then (
		
			setattr obj idxRoomID 0
		)
		
		--RsCalculateCollisionFromMilo obj.children
	)
)

fn RsStoreMiloRoomPos objs = (
	
	for childobj in objs do ( 
		if classof childobj == GtaMloRoom then (
			if getUserProp childobj "initPos" == Undefined or getUserProp childobj "initPos" == "undefined" then (

				setUserProp childobj "initPos" childobj.pos
			)
		)
		if childobj.children.count > 0 then (
			RsStoreMiloRoomPos childobj.children
		)
	)
)


--
-- name: RsMapExportITYPIMAP
-- desc: Export the maps ITYP and IMAP files
--
fn RsMapExportITYPIMAP map = 
(
	local buildSuccess = true

	progressStart "Exporting ITYP/IMAP..."
	progressUpdate 0.0
	local totalCount = 2

	RsMakeSurePathExists (RsConfigGetMapStreamDir() + "maps/" + RsMapName)
	
	amatfilename = (RsConfigGetMapStreamDir() + "amat/" + RsMapName +".amat")
	RsMakeSurePathExists amatfilename
	RsCheckAudioMaterials amatfilename map.exportObjects

	if not (RsMapProgress 1 totalCount) do (return false)

	---------------------------------------------------------------------
	-- ITYP/IMAP Export
	---------------------------------------------------------------------
	buildSuccess = RsSceneXmlExportITYPIMAP()
	
	RsMapProgress 2 totalCount
	progressEnd()

	return (buildSuccess and not RsMapExportCancelled)
)


--
--
--
--
fn DoAttachMeshesExistingRec attachobj inobj = (

	currentobj = snapshot inobj

	if classof currentobj == Editable_Mesh then (

		attachNumFaces = attachobj.numfaces
		attachNumVerts = attachobj.numverts
		currentNumFaces = currentobj.numfaces
		currentNumVerts = currentobj.numverts

		setnumfaces attachobj (attachNumFaces + currentNumFaces) true
		setnumverts attachobj (attachNumVerts + currentNumVerts) true		

		for i = 1 to currentNumVerts do (

			currentVertex = (getVert currentobj i)
			currentNormal = (getNormal currentobj i)
			attachIndex = (i + attachNumVerts)

			setVert attachobj attachIndex currentVertex
			setNormal attachobj attachIndex currentNormal
		)

		for i = 1 to currentNumFaces do (

			currentFace = getFace currentobj i
			currentFaceMatID = getFaceMatID currentobj i
			currentSmoothGroup = getFaceSmoothGroup currentobj i
			attachFace = (i + attachNumFaces)

			currentFace[1] = currentFace[1] + attachNumVerts
			currentFace[2] = currentFace[2] + attachNumVerts
			currentFace[3] = currentFace[3] + attachNumVerts

			setFace attachobj attachFace currentFace
			setFaceMatID attachobj attachFace currentFaceMatID
			setFaceSmoothGroup attachobj attachFace currentSmoothGroup
		)

		currentNumMaps = meshop.getnummaps currentobj
		attachNumMaps = meshop.getnummaps attachobj

		if attachNumMaps < currentNumMaps then (

			meshop.setnummaps attachobj currentNumMaps keep:true

			for i = (attachNumMaps + 1) to currentNumMaps do (

				mapChannel = i - 1

				meshop.setmapsupport attachobj mapChannel true
				meshop.setnummapverts attachobj mapChannel 0
			)
		)

		for i = -2 to (currentNumMaps - 1) do (

			mapChannel = i

			if mapChannel == -1 then continue
			if mapChannel == -2 then continue

			if meshop.getmapsupport currentobj mapChannel then (

				currentNumVerts = meshop.getnummapverts currentobj mapChannel
				attachNumVerts = 0

				if meshop.getmapsupport attachobj mapChannel then (

					attachNumVerts = meshop.getnummapverts attachobj mapChannel
				) else (

					meshop.setmapsupport attachobj mapChannel true
				)

				meshop.setnummapverts attachobj mapChannel (attachNumVerts + currentNumVerts) keep:true
				meshop.setnummapfaces attachobj mapChannel (attachNumFaces + currentNumFaces) keep:true

				for j = 1 to currentNumVerts do (

					currentVertex = (meshop.getMapVert currentobj mapChannel j)
					attachIndex = (j + attachNumVerts)

					meshop.setMapVert attachobj mapChannel attachIndex currentVertex
				)

				for j = 1 to currentNumFaces do (

					currentFace = meshop.getMapFace currentobj mapChannel j
					attachFace = (j + attachNumFaces)

					currentFace[1] = currentFace[1] + attachNumVerts
					currentFace[2] = currentFace[2] + attachNumVerts
					currentFace[3] = currentFace[3] + attachNumVerts

					meshop.setMapFace attachobj mapChannel attachFace currentFace
				)

			) else (

				attachNumVerts = 0
				currentNumVerts = 1

				if meshop.getmapsupport attachobj mapChannel then (

					attachNumVerts = meshop.getnummapverts attachobj mapChannel
				) else (

					meshop.setmapsupport attachobj mapChannel true
				)

				meshop.setnummapverts attachobj mapChannel (attachNumVerts + currentNumVerts) keep:true
				meshop.setMapVert attachobj mapChannel (attachNumVerts + currentNumVerts) [1,1,1]

				for j = 1 to currentNumFaces do (

					currentFace = [0,0,0]
					attachFace = (j + attachNumFaces)

					currentFace[1] = (attachNumVerts + currentNumVerts)
					currentFace[2] = (attachNumVerts + currentNumVerts)
					currentFace[3] = (attachNumVerts + currentNumVerts)

					meshop.setMapFace attachobj mapChannel attachFace currentFace
				)
			)
		)
		
		update attachobj
	)
	
	delete currentobj
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsAppendMesh targetobj sourceobj = (

	srcMaterial = sourceobj.material
	
	if classof srcMaterial == Xref_material then (
	
		srcMaterial = srcMaterial.getsrcitem()
	)
	
	if classof srcMaterial != Multimaterial then (
		
		return false
	)
	
	targetMatCount = targetobj.material.materiallist.count
	srcMatCount = srcMaterial.materiallist.count
	targetMatHighestID = targetobj.material.materialIDList[targetMatCount]
	currentFaces = getnumfaces targetobj
	
	for i = 1 to srcMatCount do (
	
		append targetobj.material.materialIDList (srcMaterial.materialIDList[i] + targetMatHighestID)
		
		targetobj.material.materialList[targetMatCount + i] = copy srcMaterial.materialList[i]
	)
	
	DoAttachMeshesExistingRec targetobj sourceobj
	update targetobj
		
	newFaces = (getnumfaces targetobj) - currentFaces
	
	for i = 1 to newFaces do (
	
		currFace = (i + currentFaces)
	
		setfacematid targetobj currFace ((getfacematid targetobj currFace) + targetMatHighestID)
	)
)

fn RsCalculateObjectGroupProxiesObj obj = (

	if isdeleted obj then return 0
	if classof obj != GtaGroup then return 0

	newobj = Editable_Mesh()
	newobj.material = multimaterial()
	newobj.name = obj.name
	newobj.parent = obj.parent
	newobj.pos = obj.pos
	setnumfaces newobj.mesh 0
	setnumverts newobj.mesh 0
	update newobj.mesh

	obj.name = obj.name + "_temp"

	setattr newobj idxTemporary true
	setattr newobj idxTXD (getattr obj idxGroupTXD)
	setattr newobj idxLodDistance (getattr obj idxGroupLodDistance)
	setattr newobj idxMiloPreview (getattr obj idxGroupMiloPreview)

	for childobj in obj.children do (

		if getattrclass childobj == "Gta Object" then (

			if getattr childobj idxDontExport == true then continue			

			RsAppendMesh newobj childobj
		)
	)

	if obj.isselected then (

		newobj.isselected = true
	)
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsCalculateObjectGroupProxies objlist = (

	for obj in objlist do (
	
		RsCalculateObjectGroupProxiesObj obj
	
		RsCalculateObjectGroupProxies obj.children
	)
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsClearObjectGroupProxiesRec objlist dellist = (

	objCount = objlist.count

	for i = 1 to objCount do (
		
		obj = objlist[i]
				
		if obj == undefined then continue
		if isdeleted obj then continue

		RsClearObjectGroupProxiesRec obj.children dellist
	
		if getattrclass obj == "Gta Object" then (
		
			if getattr obj idxTemporary == true then (
			
				append dellist obj
			)
		)
	)
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsClearObjectGroupProxies objlist = (

	dellist = #()
	RsClearObjectGroupProxiesRec objlist dellist
	delete dellist
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsResetGroupNames objlist = (

	for i = 1 to objlist.count do (
	
		obj = objlist[i]
				
		if obj == undefined then continue
		if isdeleted obj then continue
		
		RsResetGroupNames obj.children
		
		if classof obj == GtaGroup then (
		
			obj.name = substring obj.name 1 (obj.name.count - 5)
		)
	)
)

RsSelSave = #()

fn RsRemoveXrefControllers objlist = (

	for childobj in objlist do (
	
		if getattrclass childobj == "Gta Object" and classof childobj == XrefObject then (
		
			if classof childobj.controller != prs then (		

--				print childobj.name
--				print (classof childobj.controller)
		
				childobj.controller = prs()
			)
		)
		else if getattrclass childobj == "Gta Object" and (classof childobj == Editable_mesh or classof childobj == Editable_Poly) then (
			if classof childobj.controller == XRef_Controller then (
				childobj.controller = prs()
			)
		)
				
		RsRemoveXrefControllers childobj.children
	)
)

fn RsDoVisiblePolyCheck objlist = (

	for obj in objlist do (
	
		if classof obj == Editable_Poly then (
		
			polyop.unhideallfaces obj
			polyop.unhideallverts obj
		)
	
		RsDoVisiblePolyCheck obj.children 
	)
)

--
-- name: RsAreAny24HourBoxesTicked
-- desc: Goes through the given object and determines whether any of the 24 hour tickboxes are currently ticked
--
fn RsAreAny24HourBoxesTicked obj = (
		
	attrClass = GetAttrClass obj
	if ( attrClass != "Gta Light" and attrClass != "Gta LightPhoto" ) then
		return false
	
	result = false
	for i = 1 to 24 do
	(
		if ( GetAttrIndex attrClass (i as string) != undefined ) then
		(
			if ( GetAttr obj (GetAttrIndex attrClass (i as string)) ) then
			(
				result = true
			)
		)
	)
	
	result
)

--
-- name: RsHasLightingAttributeConflict
-- desc: Goes through the given object and determines whether any of the 24 hour tickboxes are currently ticked and
-- if the day/night flags are ticked. 
-- Returns 0 if no conflict and 24hour boxes aren't ticked
-- Returns 1 if no conflict and 24hour boxes are ticked
-- Returns 2 if there is a conflict and we need to give prioity to the 24 hour boxes
fn RsHasLightingAttributeConflict obj = (
	
	result = 0
	attrClass = GetAttrClass obj

	if ( attrClass == "Gta Light" or attrClass == "Gta LightPhoto" ) then
	(
		if ( RsAreAny24HourBoxesTicked obj == true ) then
		(			
			dayIndex = GetAttrIndex attrClass "Day"
			nightIndex = GetAttrIndex attrClass "Night"
			
			if ( ( dayIndex != undefined and GetAttr obj dayIndex ) or ( nightIndex != undefined and GetAttr obj nightIndex ) ) then
			(
				result = 2
			)
			else
			(
				result = 1
			)			
		)	
	)

	result
)


--
-- name: RsDoLightFlagCheck
-- desc: Goes through the given objects and makes sure that all of them have the correct time settings if they have a light
-- attribute class.
--
fn RsDoLightFlagCheck objList lightConflictList lightConflictObjectList = (
	
	for obj in objList do
	(
		attrClass = GetAttrClass obj
		if ( attrClass == "Gta Light" or attrClass == "Gta LightPhoto" ) then
		(
 			conflict = RsHasLightingAttributeConflict obj
			
 			dayIndex = GetAttrIndex attrClass "Day"
 			nightIndex = GetAttrIndex attrClass "Night"
 			if ( conflict == 0 ) then
			(
 				-- no conflict and 24hour boxes aren't ticked just set the 24hours to the default day/night times
 				if ( dayIndex != undefined and GetAttr obj dayIndex ) then
 				(
 					for i = 6 to 20 do
 					(
 						if (GetAttrIndex attrClass (i as string) != undefined) then
 							SetAttr obj (GetAttrIndex attrClass (i as string)) true
 					)
 				)
 				if ( nightIndex != undefined and GetAttr obj nightIndex ) then
 				(
 					for i = 1 to 5 do
 					(
 						if (GetAttrIndex attrClass (i as string) != undefined) then
 							SetAttr obj (GetAttrIndex attrClass (i as string)) true
 					)
 					for i = 21 to 24 do
 					(
 						if (GetAttrIndex attrClass (i as string) != undefined) then
 							SetAttr obj (GetAttrIndex attrClass (i as string)) true
 					)
 				)
 				
 				SetAttr obj  dayIndex false
 				SetAttr obj  nightIndex false
 			)
 			else if ( conflict == 1 ) then
 			(
 				-- no conflict and 24hour boxes are ticked so just set the day and night boxes to false
 				SetAttr obj  dayIndex false
 				SetAttr obj  nightIndex false
 			)
 			else if ( conflict == 2 ) then
 			(
 				-- we have a conflict and need to add it to the conflict list
 				append lightConflictList (obj.Name as string)
				append lightConflictObjectList (obj)
 			)
 		)
	)
)

--
-- name: RsResolveLightConflict
-- desc: Resolves the lighting conflict by unsetting the day/night flag and keeping the 24hour tick boxes as is
--
fn RsResolveLightConflict obj = (
	
	attrClass = GetAttrClass obj
	if ( attrClass == "Gta Light" or attrClass == "Gta LightPhoto" ) then
	(
 		dayIndex = GetAttrIndex attrClass "Day"
 		nightIndex = GetAttrIndex attrClass "Night"

 		SetAttr obj  dayIndex false
 		SetAttr obj  nightIndex false
	)
)


--
-- name: RsGenerateCollisionFromMeshes
-- desc: Generates collision meshes from the graphical mesh if the 
-- "Generate Collision From Mesh" attribute is turned on.
--
fn RsGenerateCollisionFromMeshes map = 
(
	local objList = map.objects
	
	local genCollObjs = #()
	local delObjs = #()
	
	for obj in objList do 
	(
		for childObj in obj.children do 
		(
			if (getattrclass child == "Gta Collision") and ((GetAttr child idxCollisionIsTemporary) == True) do 
			(
				append delObjs childObj
			)
		)
		
		if (RsMapObjectIsGeometry obj) and (GetAttr obj idxGenerateCollision) == true then 
		(
			--Verify that this is terrain mesh.
			if ((RsIsTerrainMesh obj) == False) then
			(
				gRsUlog.LogError ("A non-terrain mesh is using the \"Generate Collision from Mesh\" attribute.  This attribute is reserved specifically and only for terrain.")
			)
			else 
			(
				append genCollObjs obj
			)
		)
	)
	
	if (delObjs.count != 0) do 
	(
		delete delObjs
	)
	
	if (genCollObjs.count != 0) do 
	(
		if (gRsCollPaintTool == undefined) do 
		(
			fileIn (::RsConfigGetWildWestDir() + "script/3dsMax/General_tools/Collision/ProcPainter_Funcs.ms")
		)
		
		-- Make sure Procedural data is loaded, we'll need it if gRsCollPaintTool is called:
		RsProcDataLoad()
		
		for obj in genCollObjs do 
		(
			local prev_selection = selection
			local newCollision = copy obj
			collapsestack newCollision
			resetxform newCollision
			convertToMesh newCollision
			
			--Apply any matching rexBoundMtl to the collision
			local dropperMultiMaterial = undefined
			for sceneMaterial in sceneMaterials while (dropperMultiMaterial == undefined) do
			(
				if (sceneMaterial.name == RsTerrainGlobals.ProcMaterialName) then
				(
					dropperMultiMaterial = sceneMaterial 
				)					
			)

			if (dropperMultiMaterial != undefined) and (meshOp.getMapSupport newCollision RsTerrainGlobals.ProcGrassMapChannel) then
			(	
				newCollision.material = dropperMultiMaterial
				
				for faceIndex=1 to newCollision.faces.count do
				(
					targetFace = meshOp.getMapFace newCollision RsTerrainGlobals.ProcGrassMapChannel faceIndex
					targetMaterialPoint = meshOp.getMapVert newCollision RsTerrainGlobals.ProcGrassMapChannel targetFace[1]  --TODO: Find most prominent point.
					
					targetSubMaterialHash = RsGetPointAsHash targetMaterialPoint
					
					local rexBoundMat = undefined
					local rexBoundMatId = -1
					local currentIndex = 1
					for subMaterial in dropperMultiMaterial.materialList do
					(
						subMaterialHash = getHashValue subMaterial.name 1

						if targetSubMaterialHash == subMaterialHash then
						(
							rexBoundMat = subMaterial 
							rexBoundMatId = dropperMultiMaterial.materialIDList[currentIndex]
							exit
						)
						
						currentIndex = currentIndex + 1
					)
					
					if ( rexBoundMat != undefined ) then
					(
						setFaceMatId newCollision faceIndex rexBoundMatId
					)
				)
			)

			mesh2col newCollision
			SetAttr newCollision idxCollisionIsTemporary true 		
			append map.objects newCollision
			newCollision.parent = obj
			
			--Assign collision materials.
			select obj
			
			-- see mapsetup rev #17 if we need that bit
                        ----Apply any procedural object data to the collision mesh for export.
			--gRsCollPaintTool.applyGeometryToCollision #(obj)
			select prev_selection
		)
	)
	
	return OK
)

--
-- name: RsRemoveGeneratedCollision
-- desc:Removes all generated collision meshes marked as temporary.
--
fn RsRemoveGeneratedCollision map = (
	local objlist = map.objects
	for obj in objlist do 
	(
		if (not isDeleted obj) and (RsMapObjectIsGeometry obj) and (GetAttr obj idxGenerateCollision) == true then 
		(
			for i = 1 to obj.children.count do
			(
				local child = obj.children[i]
				if (classof child) == Col_Mesh then
				(
					delete obj.children[i]
					i = i - 1
				)
			)
		)
	)
)

--
-- name: RsImportSceneOverrides
-- desc: checks for Scene overrides that apply to the objects in this map
--
fn RsImportSceneOverrides mapContainer = 
(	
	local mapContainerNode = RsContentTree.GetContentNode mapContainer.filename
	local mapContainerName = mapContainer.name
	
	local mapType = undefined
	if (mapContainerNode != undefined) then mapType = RsContentTree.GetMapType mapContainerNode
	
	if( mapContainerNode != undefined and (mapType == "map_container" or mapType == "props" or mapType == "lod_container" ) ) then
	(
		local idxLODDistance = getattrindex "Gta Object" "LOD distance"
		local idxChildLODDistance = getattrindex "Gta Object" "Child LOD distance"
		local idxDoNotCastShadows = getattrindex "Gta Object" "Dont cast shadows"
		local idxDoNotRenderInShadows = getattrindex "Gta Object" "Dont Render In Shadows"
		local idxDoNotRenderInReflections = getattrindex "Gta Object" "Dont Render In Reflections"
		local idxOnlyRenderInReflections = getattrindex "Gta Object" "Only Render In Reflections"
		local idxDoNotRenderInWaterReflections = getattrindex "Gta Object" "Dont Render In Water Reflections"
		local idxOnlyRenderInWaterReflections = getattrindex "Gta Object" "Only Render In Water Reflections"
		local idxDoNotRenderInMirrorReflections = getattrindex "Gta Object" "Dont Render In Mirror Reflections"
		local idxOnlyRenderInMirrorReflections = getattrindex "Gta Object" "Only Render In Mirror Reflections"
		local idxLowPriority = getattrindex "Gta Object" "Low Priority"
		local idxPriority = getattrindex "Gta Object" "Priority"

		local sceneOverrideManagerFactory_class = dotnetclass "RSG.Model.Map.SceneOverride.SceneOverrideManagerFactory"
		local xmlDataDirectory = RsMakeSafeSlashes ( RsConfigGetAssetsDir() + "/maps/scene_overrides/" )
		gRsPerforce.sync (xmlDataDirectory + "...")
		local sceneOverrideManager = sceneOverrideManagerFactory_class.CreateXmlSceneOverrideManager gRsBranch RsContentTree.contentTreeHelper xmlDataDirectory false

		
		
		local containerAttrGuid = undefined
		if( mapContainer.cont != undefined ) then
		(
			containerAttrGuid = getattrguid mapContainer.cont
			containerAttrGuid = substituteString containerAttrGuid "{" ""
			containerAttrGuid = substituteString containerAttrGuid "}" ""
		)
		else
		(
			local mapZipNode = RsContentTree.GetMapExportZipNode mapContainerNode
			local mapXmlNode = RsContentTree.GetMapExportSceneXMLNode mapZipNode
			local xmlPathname = mapXmlNode.AbsolutePath
			containerAttrGuid = substituteString xmlPathname "/" "\\"
		)
		
		objectsToDelete = #()
		
		for obj in mapContainer.objects do
		(
			local nodeAttrClass = getattrclass obj
			
			if( nodeAttrClass == "Gta Object" ) then
			(
				local nodeAttrGuid = getattrguid obj
				nodeAttrGuid = substituteString nodeAttrGuid "{" ""
				nodeAttrGuid = substituteString nodeAttrGuid "}" ""
			
				local archetypeName = ""
				local nodeClass = classof obj
				if( nodeClass == Editable_Poly or nodeClass == Editable_Mesh ) then
				(
					archetypeName = obj.name
				)
				else if ( nodeClass == RSrefObject ) then
				(
					archetypeName = obj.objectName
				)
			
				if( archetypeName.count > 0 ) then
				(
					local dccEntityKey = dotnetobject "RSG.Model.Map.SceneOverride.DCCEntityKey" mapContainerName containerAttrGuid nodeAttrGuid archetypeName
					
					if( sceneOverrideManager.IsEntityMarkedForDeletion dccEntityKey ) then
					(
						append objectsToDelete obj
					)
					else
					(
						if( sceneOverrideManager.HasLODDistanceOverrideForObject dccEntityKey ) then
						(
							local overridenLODDistance = sceneOverrideManager.GetLODDistanceOverrideForObject dccEntityKey
							local currentLODDistance = getattr obj idxLODDistance
							if( currentLODDistance != overridenLODDistance ) then
							(
								setattr obj idxLODDistance overridenLODDistance
								format "Overrode LOD distance of '%' to %\n" obj.name overridenLODDistance
							)
						)
						
						if( sceneOverrideManager.HasChildLODDistanceOverrideForObject dccEntityKey ) then
						(
							local overridenChildLODDistance = sceneOverrideManager.GetChildLODDistanceOverrideForObject dccEntityKey
							local currentChildLODDistance = getattr obj idxChildLODDistance
							if( currentChildLODDistance != overridenChildLODDistance ) then
							(
								setattr obj idxChildLODDistance overridenChildLODDistance
								format "Overrode child LOD distance of '%' to %\n" obj.name overridenChildLODDistance
							)
						)

						if( sceneOverrideManager.HasAttributeOverridesForObject dccEntityKey ) then
						(
							local overridenDontCastShadows = sceneOverrideManager.GetDontCastShadowsAttributeValue dccEntityKey
							local currentDontCastShadows = getattr obj idxDoNotCastShadows
							if( currentDontCastShadows != overridenDontCastShadows ) then
							(
								setattr obj idxDoNotCastShadows overridenDontCastShadows
								format "Overrode do not cast shadows attribute of '%' to %\n" obj.name overridenDontCastShadows
							)

							local overridenDontRenderInShadows = sceneOverrideManager.GetDontRenderInShadowsAttributeValue dccEntityKey
							local currentDontRenderInShadows = getattr obj idxDoNotRenderInShadows
							if( currentDontRenderInShadows != overridenDontRenderInShadows ) then
							(
								setattr obj idxDoNotRenderInShadows overridenDontRenderInShadows
								format "Overrode do not render in shadows attribute of '%' to %\n" obj.name overridenDontRenderInShadows
							)

							local overridenDontRenderInReflections = sceneOverrideManager.GetDontRenderInReflectionsAttributeValue dccEntityKey
							local currentDontRenderInReflections = getattr obj idxDoNotRenderInReflections
							if( currentDontRenderInReflections != overridenDontRenderInReflections ) then
							(
								setattr obj idxDoNotRenderInReflections overridenDontRenderInReflections
								format "Overrode do not render in reflections attribute of '%' to %\n" obj.name overridenDontRenderInReflections
							)

							local overridenOnlyRenderInReflections = sceneOverrideManager.GetOnlyRenderInReflectionsAttributeValue dccEntityKey
							local currentOnlyRenderInReflections = getattr obj idxOnlyRenderInReflections
							if( currentOnlyRenderInReflections != overridenOnlyRenderInReflections ) then
							(
								setattr obj idxOnlyRenderInReflections overridenOnlyRenderInReflections
								format "Overrode only render in reflections attribute of '%' to %\n" obj.name overridenOnlyRenderInReflections
							)

							local overridenDontRenderInWaterReflections = sceneOverrideManager.GetDontRenderInWaterReflectionsAttributeValue dccEntityKey
							local currentDontRenderInWaterReflections = getattr obj idxDoNotRenderInWaterReflections
							if( currentDontRenderInWaterReflections != overridenDontRenderInWaterReflections ) then
							(
								setattr obj idxDoNotRenderInWaterReflections overridenDontRenderInWaterReflections
								format "Overrode do not render in water reflections attribute of '%' to %\n" obj.name overridenDontRenderInWaterReflections
							)

							local overridenOnlyRenderInWaterReflections = sceneOverrideManager.GetOnlyRenderInWaterReflectionsAttributeValue dccEntityKey
							local currentOnlyRenderInWaterReflections = getattr obj idxOnlyRenderInWaterReflections
							if( currentOnlyRenderInWaterReflections != overridenOnlyRenderInWaterReflections ) then
							(
								setattr obj idxOnlyRenderInWaterReflections overridenOnlyRenderInWaterReflections
								format "Overrode only render in water reflections attribute of '%' to %\n" obj.name overridenOnlyRenderInWaterReflections
							)

							local overridenDontRenderInMirrorReflections = sceneOverrideManager.GetDontRenderInMirrorReflectionsAttributeValue dccEntityKey
							local currentDontRenderInMirrorReflections = getattr obj idxDoNotRenderInMirrorReflections
							if( currentDontRenderInMirrorReflections != overridenDontRenderInMirrorReflections ) then
							(
								setattr obj idxDoNotRenderInMirrorReflections overridenDontRenderInMirrorReflections
								format "Overrode do not render in mirror reflections attribute of '%' to %\n" obj.name overridenDontRenderInMirrorReflections
							)

							local overridenOnlyRenderInMirrorReflections = sceneOverrideManager.GetOnlyRenderInMirrorReflectionsAttributeValue dccEntityKey
							local currentOnlyRenderInMirrorReflections = getattr obj idxOnlyRenderInMirrorReflections
							if( currentOnlyRenderInMirrorReflections != overridenOnlyRenderInMirrorReflections ) then
							(
								setattr obj idxOnlyRenderInMirrorReflections overridenOnlyRenderInMirrorReflections
								format "Overrode only render in mirror reflections attribute of '%' to %\n" obj.name overridenOnlyRenderInMirrorReflections
							)

							local overridenStreamingPriorityLow = sceneOverrideManager.GetStreamingPriorityLowAttributeValue dccEntityKey
							local currentStreamingPriorityLow = getattr obj idxLowPriority
							if( currentStreamingPriorityLow != overridenStreamingPriorityLow ) then
							(
								setattr obj idxLowPriority overridenStreamingPriorityLow
								format "Overrode streaming priority low attribute of '%' to %\n" obj.name overridenStreamingPriorityLow
							)

							local overridenPriority = sceneOverrideManager.GetPriorityAttributeValue dccEntityKey
							local currentPriority = getattr obj idxPriority
							if( currentPriority != overridenPriority ) then
							(
								setattr obj idxPriority overridenPriority
								format "Overrode streaming priority low attribute of '%' to %\n" obj.name overridenPriority
							)
						)
					)
				)
			)
		)
		
		for objectToDelete in objectsToDelete do
		(
			local objectToDeleteIndex = findItem mapContainer.objects objectToDelete
			if( objectToDeleteIndex > 0 ) then
			(
				-- before deleting the object itself, delete it from the various object collections
				deleteItem mapContainer.objects objectToDeleteIndex
				objectToDeleteIndex = findItem mapContainer.exportObjects objectToDelete
				if( objectToDeleteIndex > 0 ) then deleteItem mapContainer.exportObjects objectToDeleteIndex
				objectToDeleteIndex = findItem mapContainer.selObjects objectToDelete
				if( objectToDeleteIndex > 0 ) then deleteItem mapContainer.selObjects objectToDeleteIndex
				
				format "Deleted  '%' from scene as an entity delete override is in place\n" objectToDelete.name
				delete objectToDelete
			)
		)
	)
)

--
-- name: RsPopulateChildLODDistances
-- desc: Populates the Child LOD Distance attribute of any objects that have LOD children but the child LOD distance set to 0
--
fn RsPopulateChildLODDistances mapName objs =
(	
	local mapSourceFile = RsGetMapSourceFile mapName
	local mapNode = RsContentTree.GetContentNode mapSourceFile
	local mapType = undefined
	
	if (mapNode != undefined) then mapType = RsContentTree.GetMapType mapNode
	
	if( mapNode != undefined and (mapType == "map_container" or mapType == "props" or mapType == "lod_container" ) ) then
	(
		local lodDistanceIndex = getattrindex "Gta Object" "LOD distance"
		local childLODDistanceIndex = getattrindex "Gta Object" "Child LOD distance"
		local interContainerLODHelper = undefined -- delay creating this as it's startup is non-trivial
		
		for obj in objs do
		(
			local objClass = classof obj
			local attributeClass = getattrclass obj
			if( (attributeClass == "Gta Object") and (objClass != RsContainerLodRef) ) then
			(
				local childLODDistance = getattr obj childLODDistanceIndex
				if( childLODDistance == 0 ) then
				(
					local lodLevels = RsGetLodLevels obj
					
					if( mapType == "lod_container" and lodLevels == 1 ) then
					(
						if(interContainerLODHelper == undefined) then
						(
							interContainerLODHelper = dotnetobject "RSG.MaxUtils.InterContainerLODHelper"
							interContainerLODHelper.Startup()
						)
						
						local newChildLODDistance = interContainerLODHelper.GetMaxChildLODDistance mapName obj.name
						setattr obj childLODDistanceIndex newChildLODDistance
					)
					else
					(
						-- Nice and easy, we just find the largest lod distance of our children
						local lodChildren = RsGetLODChildren obj
						if( lodChildren.count > 0 ) then
						(
							local newChildLODDistance = 0
							for childObj in lodChildren do
							(
								local childAttributeClass = getattrclass childObj
								if( childAttributeClass == "Gta Object" ) then
								(
									local lodDistance = getattr childObj lodDistanceIndex
									if( lodDistance > newChildLODDistance ) then 
									(
										newChildLODDistance = lodDistance
									)
								)
							)
							
							setattr obj childLODDistanceIndex newChildLODDistance
						)
					)
				)
			)
		)-- end for obj in objs
		
		if(interContainerLODHelper != undefined) then
		(
			interContainerLODHelper.Shutdown()
		)
	)
	
	true
)

fn SetupDOFsForVisibilityExport objs = 
(
	for b in objs do
	(
		if undefined != (getVisController b) then
			setuserprop b "exportScale" true
		local skel = rexGetSkinRootBone b
		if undefined!=skel then
			SetupDOFsForVisibilityExport skel.children
	)
)

fn SetupMeshRenderFlagUDPsRec obj = 
(
	if "Gta Object"==getattrclass obj then
	(
		local flags = 0
		for i=1 to meshRenderFlags.count do
		(	
			if undefined!=meshRenderFlags[i] and not getattr obj meshRenderFlags[i] then
			(
				flags = bit.or flags (bit.shift 1 (i-1))
			)
		)
		flags = bit.not flags
		flags = bit.and flags 255
		gRsUlog.LogMessage ("Mesh "+obj as string+" has bucketmask "+flags as string) context:obj
		if flags!=0xFF then
			setUserProp obj "renderBucketMask" flags
		else
			RsUserProp_Clear obj "renderBucketMask"
	)	
	for c in obj.children do
		SetupMeshRenderFlagUDPsRec c
)

fn RsCheckHDTextureSettings map = 
(
	if RsMapIsGeneric then 
		return true
	for o in map.objects do
	(
		if not (isRefObj o) and "Gta Object"==(getAttrClass o) and defHdDistance==(getattr o idxHdDistance) then
		(
			local lodDistance = getattr o idxLodDistance
			if undefined!=o.parent and "Gta Object"==(getAttrClass o.parent) and defChildLodDistance!=(getAttr o.parent idxChildLodDistance) then
				lodDistance = getAttr o.parent idxChildLodDistance
			lodDistance *= 0.5
			gRsUlog.LogWarning ("Archetype Object \""+o.name+"\" has a default HD texture distance set which is likely to be problematic. Changing to half LOD distance "+lodDistance as string+".") context:o
			setAttr o idxHdDistance lodDistance
		)
	)
)

fn RsCheckTerrainShaderVariablesRec mtl = 
(
	case (classof mtl) of
	(
		multimaterial:
		(
			for m in mtl.materiallist do RsCheckTerrainShaderVariablesRec m
		)
		Rage_Shader:
		(
			gMtlSystem.DriveVariables mtl
		)
	)
)

fn RsCheckTerrainShaderVariables map = 
(
	for o in map.objects where "Gta Object"==(getAttrClass o) do
	(
		RsCheckTerrainShaderVariablesRec o.material
	)
)

--
-- name: RsPreExport
-- desc: Map exporter pre-export initialisation.
--		batchValidation allows to skip individual SceneXmlValidate() and call that after that on all maps at once
fn RsPreExport map docheck:true previewMask:RsMapPreviewBits_All sceneXmlExport:true batchValidation:false= 
(

	local preExpInnerMsg = "Inside RsPreExport"
	gRsUlog.ProfileStart preExpInnerMsg
	
	

	RsAssert (RsMapContainer == classof map) message:"Invalid RsMapContainer object supplied."

	-- load all links from meta files into scene cache
	if useMetaLinks then
	(
		gRsLinkMgr.FlushCache()
		gRsLinkMgr.LoadSceneLinks()
	)
	
	RsAddMapReference map

	gRsULog.Init "Max Map Export"

	format "All: %\n" RsMapPreviewBits_All

	RsSelSave = #() + selection

	if ( RsMapSetupGlobals map == false ) then 
		return false
	
	gRsStatedAnimTool.PreExportSetup()
	
	local namespacePassMsg = "Map Namespace Pass"
	gRsUlog.ProfileStart namespacePassMsg
	
	-- Invoke the max object namespace pass
	-- There is a first pass to gather a list of anything that needs changing, to
	-- show the user what's going to be changed and if they select for it to not happen,
	-- it stops export.
	local prefixChangeList = #()
	RsMapNamespacePass map dummyPass:true prefixChangeList:prefixChangeList
	
	-- > 1 because the first line is always the map prefix even if nothing else is added
	if (prefixChangeList.count > 1 ) do 
	(
		print ("Prefix additions: " + ((prefixChangeList.count - 1) as string))
		
		local queryVal = RsQueryBoxMultiBtn "Prefixes to be added to:" title:"Prefix additions" timeout:30 labels:#("OK", "NO (Cancel Export)") listItems:(makeUniqueArray prefixChangeList)
	
		case queryVal of 
		(
			1:
			(
				RsMapNamespacePass map
			)
			2:
			(
				RsMapExportCancelled = true
				return false
			)
		)
	)
	gRsUlog.ProfileEnd context:namespacePassMsg
	
	local preexprenameMsg = "Pre-Export rename"
	gRsUlog.ProfileStart preexprenameMsg
	gRsMapExportFragments.preExportRename()
	gRsUlog.ProfileEnd context:preexprenameMsg
	
	

	local particleMeshUpdateMsg = ("Particle helper Mesh Update")
	gRsUlog.ProfileStart particleMeshUpdateMsg
	-- reset mesh to reload effects for particle helpers so attributes can be updated.
	max modify mode -- open mod panel
	for o in objects 
		where "RsRageParticleHelper"==((classof o) as string)
		do 
	(
		select o
		if o.meshobj!=undefined then
			o.meshobj=undefined
		redrawViews()
		if not o.updateAttributes() then
			gRsUlog.LogError ("Failed to update attributes on particle object "+o.name + ".")
	)

	-- Force corona z-bias to 0.1 - url:bugstar:1979641
	for o in objects where ((getAttrClass o) == "Gta LightPhoto") do(
		setAttr o idxCoronaZBias 0.1
	)

	gRsUlog.ProfileEnd context:particleMeshUpdateMsg
	
	local lightsExpMsg = "Light/LODLights adding"
	gRsUlog.ProfileStart lightsExpMsg
	
	-- Attribute was renamed, adding in pass here to convert to new attribute name
	idxAddToLODLights = getattrindex "Gta LightPhoto" "Add To Lod Lights"
	idxAddToVIPLODLights = getattrindex "Gta LightPhoto" "Add To VIP LOD Lights"		
	for o in objects where (getattrclass o == "Gta LightPhoto") do
	(		
		if(getattr o idxAddToLODLights == true) do
		(
			format "Updating attribute on object: %\n" o.name
			setattr o idxAddToVIPLODLights true
			
			-- Turn off the old attribute flag
			setattr o idxAddToLODLights false
		)
	)
	gRsUlog.ProfileEnd context:lightsExpMsg
	

	local treelodPrepMsg = "Tree Lod Prep"
	gRsUlog.ProfileStart treelodPrepMsg
	

	-- Tree LOD stuff
	if ( RsMapIsGeneric ) then 
	(
		-- Reproduces RSCheckForLegacySlodUDF's functionality as part of its run:
		RsCopyBillboardDimensionsToShaders map.objects optimiseMultiMtls:false
	)
	else 
	(
		RSCheckForLegacySlodUDF objs:map.objects
	)
	gRsUlog.ProfileEnd context:treelodPrepMsg

	if docheck do 
	(
		local mapCheckMsg = "RsMapCheck from mapsetup"
		gRsUlog.ProfileStart mapCheckMsg
		if (RsCheckMap maps:#(map) modalDialog:true) == false then return false
		gRsUlog.ProfileEnd context:mapCheckMsg
		
	)

	local RsMapSetupInfoMsg = "RsMapSetupInfo"
	gRsUlog.ProfileStart RsMapSetupInfoMsg
	if RsMapSetupInfo map == false then return false
	gRsUlog.ProfileEnd context:RsMapSetupInfoMsg

	-- Now we only do the remainder of the PreExport if
	-- we are doing a full preview or regular export.
	if ( ( bit.and previewMask RsMapPreviewBits_All ) > 0 ) then
	(
		pushPrompt "Do Visible Poly Check"
		local visPolyCheckMsg = "Do Visible Poly Check"
		gRsUlog.ProfileStart visPolyCheckMsg
		RsDoVisiblePolyCheck map.objects
		gRsUlog.ProfileEnd context:visPolyCheckMsg

		popPrompt(); pushPrompt "Clear Object Group Proxies"
		local clrObjGrpProxMsg = "Clear Object Group Proxies"
		gRsUlog.ProfileStart clrObjGrpProxMsg
		RsClearObjectGroupProxies map.objects
		gRsUlog.ProfileEnd context:clrObjGrpProxMsg

		popPrompt(); pushPrompt "Calculate Object Group Proxies"
		local calcObjGrpProx = "Calculate Object Group Proxies"
		gRsUlog.ProfileStart calcObjGrpProx
		RsCalculateObjectGroupProxies map.objects
		gRsUlog.ProfileEnd context:calcObjGrpProx

		popPrompt(); pushPrompt "Store Milo Room Pos"
		local storeMiloRoomOpsMsg = "Store Milo Room Pos"
		gRsUlog.ProfileStart storeMiloRoomOpsMsg
		RsStoreMiloRoomPos map.objects
		gRsUlog.ProfileEnd context:storeMiloRoomOpsMsg

		popPrompt(); pushPrompt "Calculate Collision From Milo"
		local calcColfromMiloMsg = "Calculate Collision From Milo"
		gRsUlog.ProfileStart calcColfromMiloMsg
		RsCalculateCollisionFromMilo map.objects
		gRsUlog.ProfileEnd context:calcColfromMiloMsg
		
		popPrompt(); pushPrompt "Remove Xref Controllers"
		local remXRefCtrlMsg = "Remove Xref Controllers"
		gRsUlog.ProfileStart remXRefCtrlMsg
		RsRemoveXrefControllers map.objects
		gRsUlog.ProfileEnd context:remXRefCtrlMsg

		popPrompt()
	)

	local RsApplyCollisionTypeMappingsMsg = "RsApplyCollisionTypeMappings"
	gRsUlog.ProfileStart RsApplyCollisionTypeMappingsMsg
	RsApplyCollisionTypeMappings map.objects
	gRsUlog.ProfileEnd context:RsApplyCollisionTypeMappingsMsg
	
	local RsGenerateCollisionFromMeshesMsg = "RsGenerateCollisionFromMeshes"
	gRsUlog.ProfileStart RsGenerateCollisionFromMeshesMsg
	RsGenerateCollisionFromMeshes map
	gRsUlog.ProfileEnd context:RsGenerateCollisionFromMeshesMsg

	local RsImportSceneOverridesMsg = "RsImportSceneOverrides"
	gRsUlog.ProfileStart RsImportSceneOverridesMsg
	RsImportSceneOverrides map
	gRsUlog.ProfileEnd context:RsImportSceneOverridesMsg

	local RsPopulateChildLODDistancesMsg = "RsPopulateChildLODDistances"
	gRsUlog.ProfileStart RsPopulateChildLODDistancesMsg
	RsPopulateChildLODDistances (tolower map.name) map.objects
	gRsUlog.ProfileEnd context:RsPopulateChildLODDistancesMsg
	
	-- This is required for RsMapHasIRef to be correct

	local checkMapContMsg = "RsCheckMapContents"
	gRsUlog.ProfileStart checkMapContMsg
	if not RsCheckMapContents map.objects then(
		return false
	)
	gRsUlog.ProfileEnd context:checkMapContMsg
	
	
	local dupeNamesMsg = "Checking Duplicate names"
	gRsUlog.ProfileStart dupeNamesMsg
	RsMapCheckDuplicateNames map.objects
	gRsUlog.ProfileEnd context:dupeNamesMsg
	
	local dofVisSupportMsg = "SetupDOFsForVisibilityExport"
	gRsUlog.ProfileStart dofVisSupportMsg
	SetupDOFsForVisibilityExport map.objects
	gRsUlog.ProfileEnd context:dofVisSupportMsg
	
	local SetupMeshRenderFlagUDPsRecMsg = "SetupMeshRenderFlagUDPsRec"
	
	gRsUlog.ProfileStart SetupMeshRenderFlagUDPsRecMsg
	
	for o in map.objects do
		SetupMeshRenderFlagUDPsRec o
	
	gRsUlog.ProfileEnd context:SetupMeshRenderFlagUDPsRecMsg
	
	if RsMapHasIRef and (RsQueryBoxTimeOut "rebuild iref collision?" timeout:10 yesToAll:true cancel:true) do 
	(
		if not RsBoundsRoll.CreateStaticBoundsForInternalRefs map.objects then
			return false
	)

	RsCheckHDTextureSettings map
	if gMtlSystem.Init() then
		RsCheckTerrainShaderVariables map
	
	-- Find or create single changelist for the map.
	local changelistDesc = stringStream ""
	format "Map % export changes." map.Name to:changelistDesc
	
	local changelistNumber = gRsPerforce.findChangelistByName (changelistDesc as String)
	if ( undefined == changelistNumber ) then
	(	
		changelistNumber = gRSPerforce.CreateChangelist (changelistDesc as String)
	)	
	map.changelist = changelistNumber
	
	local changelistLogMsg = stringStream ""
	format "Map % changelist % created." map.Name map.changelist to:changelistLogMsg
	gRsUlog.LogMessage (changelistLogMsg as String)
	
	gRsUlog.ProfileEnd context:preExpInnerMsg	

	
	-- Validate.
	if not gRsULog.ValidateJustErrors() then
		return false
	



	if ( batchValidation == false ) then 
	(
		-- LPXO: Move to after all pre-export calls so the scenexml data is up to date with lod group and realtxd assignments
		-- Only do the SceneXml export and validation if we are
		-- doing a preview with IDE/IPL or regular export.
		local metadataPreviewFlagSet = ( bit.and previewMask RsMapPreviewBits_Metadata ) > 0
		local validatePreviewFlagSet = ( bit.and previewMask RsMapPreviewBits_Validate ) > 0
		local collisionPreviewFlagSet = ( bit.and previewMask RsMapPreviewBits_Collision ) > 0
		local sceneXmlResult = false
		if ( ( metadataPreviewFlagSet or collisionPreviewFlagSet ) and ( sceneXmlExport == true ) ) then
		(
			sceneXmlResult = RsSceneXmlExport map
			
			if not sceneXmlResult then
				return false
			
			if( metadataPreviewFlagSet and validatePreviewFlagSet ) then
			(
				return RsSceneXmlValidate()
			)
		)
		
	)
	else
	(
		if ( sceneXmlExport == true ) then
		(
			sceneXmlResult = RsSceneXmlExport map
		)
	)
	

	return true
)

--
-- name: RsBatchSceneXmlValidate
-- desc: collects current maps or get supplied maps to batch the call to the MapExportValidator and validate all at once
-- 
fn RsBatchSceneXmlValidate previewMask:RsMapPreviewBits_All loadedMaps:unsupplied skipXmlExport:false =
(
	-- LPXO: Move to after all pre-export calls so the scenexml data is up to date with lod group and realtxd assignments
	-- Only do the SceneXml export and validation if we are doing a preview with IDE/IPL or regular export.
	local metadataPreviewFlagSet = ( bit.and previewMask RsMapPreviewBits_Metadata ) > 0
	local validatePreviewFlagSet = ( bit.and previewMask RsMapPreviewBits_Validate ) > 0
	local collisionPreviewFlagSet = ( bit.and previewMask RsMapPreviewBits_Collision ) > 0
	local sceneXmlResult = false
	
	if ( metadataPreviewFlagSet or collisionPreviewFlagSet  ) then
	(
		-- if no array of maps is supplied, fall back to the current RsMapSceneXmlFilename global
		if ( loadedMaps == unsupplied ) then
		(
			gRsUlog.LogWarning "No maps provided, falling back to the current filename"
			loadedMaps = #( RsMapSceneXmlFilename )
		)

		if( metadataPreviewFlagSet and validatePreviewFlagSet ) then
		(
			-- FD : problem is RsPreExport is almost always called in for-loops
			-- we just cant rework that part like this, otherwise we would throw a validation for all the maps, times the number of maps
			-- rewrite PreExport as a loop itself ?
			
			-- collect local containers and the scene 
			local filenames = #()
			
			gRsUlog.LogMessage "Batch SceneXml Validation Called"
			for container in loadedMaps do
			(
				if ( container.is_exportable() and container.filename != undefined ) then
				(
					-- if PreExport has already been called, just skip sceneXmlExport
					if ( skipXmlExport ) then
					(
						sceneXmlResult = true
					)
					else
					(
						sceneXmlResult = RsSceneXmlExport container
					)

					if sceneXmlResult then
					(
						local contentNode = RsContentTree.GetContentNode container.filename
						local exportZip = RsContentTree.GetMapExportZipNode contentNode
						local sceneXml = RsContentTree.GetMapExportSceneXMLNode exportZip
						gRsUlog.LogMessage ("scene : " + (sceneXml.AbsolutePath as string))
						append filenames (sceneXml.AbsolutePath)
					)
				)
				else
				(
					gRsULog.LogError ( container.name +" is not exportable. Filename: "+ container.filename ) context:container
					messagebox ("One or more map/containers are not exportable. Validation canceled")
					return false
				)
			)		
			
			return RsSceneXmlValidate filenames:filenames
		)
	)
	return true
)

--
-- name: RsPostExport 
-- desc: Map exporter post-export process; resourcing etc.
--
fn RsPostExport map patchExport:false = 
(
	RsAssert (RsMapContainer == classof map) message:"Invalid RsMapContainer object supplied."
		
	if ( RsMapIsGeneric ) then 
	(
		sellist = #()
		for obj in RsSelSave do (
		
			if isdeleted obj == false then (
			
				append sellist obj
			)
		)
		
		if sellist.count > 0 then (
		
			select sellist
		)
		
		gRsMapExportFragments.buildAllFragments()
	)
	
	outputFilename = (RsConfigGetCacheDir() + "mapstats/" + RsMapName + ".csv")
	streamPath = (RsConfigGetMapStreamDir() + "maps/")
	
	RsRemoveGeneratedCollision map
	RsMakeSurePathExists outputFilename
	RsClearObjectGroupProxies map.objects
	RsResetGroupNames map.objects
	
	-- Handle map changelist submission.
	-- Calling this directly as the main p4 run wrapper will insist on passing a path in, but I'm not keen on telling it to
	-- revert everything under //depot/gta5/... just incase the changelist messes up somehow.
	if ( RsProjectGetPerforceIntegration() ) do
	(
		if ( map.changelist != -1) then(
			gRsPerforce.p4.run "revert" #("-a", "-c", (map.changelist as string)) silent:true
		)else(
			gRsUlog.LogWarning ("map: '" + (map.name as string) + "' has a changelist of -1!")
		)
	)
	
	-- If network export then write out the networkExportChangelistNumber.txt file so the clientworker
	-- can get the files later.  bugstar:1468536 made us realise that this has to be done in this step
	-- and can't be moved to PostBuild without changes to the clientworker etc
	if (not RsAutoSubmitChangelists and RsAutomatedExport == true) then
	(
		changelistFileName = RsConfigGetCacheDir() + "maps/networkExportChangelistNumber.txt"
		changelistNumFile = openfile changelistFileName mode:"w+"
		format "%\n" map.changelist to:changelistNumFile
		close changelistNumFile
	)
	true
)

fn RsPostBuild maps: = 
(
	gRsULog.init "Post Export Checks"
		
	local spans = RsPerforceUtils.GetTimeSinceLastImageCommit maps:maps
	local MAX_TIMESPAN = 3
	try(
		for span in spans where span.count>0 do
		(
			if span[2].days>MAX_TIMESPAN then
				gRsUlog.LogWarning ("Map "+span[1]+" has not been checked in for "+span[2].days as string+" (more than "+MAX_TIMESPAN as string+") days. Please consider checking-in your export!")
			else
				gRsUlog.LogMessage ("Map "+span[1]+" has not been checked in for "+span[2].days as string+" days.")
		)
	)
	catch
	(
		gRsUlog.LogError ("Error with calculating Last check-in date: "+(getCurrentException()))
	)
	
	for map in maps where (map != undefined) and (map.changelist != undefined) do
	(
		if (RsAutoSubmitChangelists) then
		(
			gRsUlog.LogMessage ("Handling map changelist for " + (map.name as string) + "(changelist: " + (map.changelist as string) + ")")

			-- bugstar:1468536 Move the zip and xml to the same changelist to avoid textures + TCS files not being submitted at 
			-- the same time.  Done here so as to minimise script disruption this late in the project.
			-- Also can't do it in RsPostExport as the zip file hasn't been created/re-made by that point!
			local mapZipNode = ( RsProjectContentFind (toLower map.name) type:"mapzip" )		
			if ( undefined == mapZipNode ) then 
			(
				gRsULog.LogWarning (map.name + " does not have MAPZIP entry in the content tree!") context:map
			)
			else 
			(			
				zipFile = mapZipNode.filename
				xmlFile = substituteString zipFile ".zip" ".xml"

				gRsPerforce.addToChangelist map.changelist (RsMakeSafeSlashes zipFile) silent:true
				gRsPerforce.addToChangelist map.changelist (RsMakeSafeSlashes xmlFile) silent:true
			)

			--B*1398993 disabled automatic data submission
			local p4Success = gRsPerforce.deleteChangelistIfItHasNoChanges map.changelist

			if ((not p4Success) and RsProjectGetPerforceIntegration()) do
			(
				local logMessage = stringStream ""
				format "Automatic deletion of empty changelist % failed." map.changelist to:logMessage

				gRsUlog.LogWarning (logMessage as String)
				RsQueryBoxMultiBtn (logMessage as String) title:"Perforce Error!" timeout:30 labels:#("OK")
			)
		)
	)
)

-- pipeline/export/maps/mapsetup.ms
