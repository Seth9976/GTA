-- Rockstar Map Test
-- Rockstar North
-- 20/4/2005
-- by Greg Smith

-- check that a map is valid for export

filein "pipeline/export/maps/collision.ms"
filein "pipeline/export/maps/collision_test.ms"
filein "pipeline/export/maps/objects.ms"
filein "pipeline/util/cloth.ms"
filein "pipeline/util/skinutils.ms"
filein "rockstar/util/anim.ms"
filein "pipeline/util/hierarchy.ms"
filein "pipeline/util/p4_utils.ms"
filein "pipeline/util/RsModelFuncs.ms"
filein "pipeline/util/treelod_utils.ms"
filein "rockstar/export/projectconfig.ms"
filein "rockstar/export/mapconfig.ms"

-----------------------------------------------------------------------------
-- Global Initialisation
-----------------------------------------------------------------------------
idxIsDynamic = getattrindex "Gta Object" "Is Dynamic"
idxDontExport = getattrindex "Gta Object" "Dont Export"
idxDontAddToIDE = getattrindex "Gta Object" "Dont Add To IDE"
idxDontAddToIPL = getattrindex "Gta Object" "Dont Add To IPL"
idxAllowLod = getattrindex "Gta Object" "Allow Any Lod Distance"
idxTXD = GetAttrIndex "Gta Object" "TXD"
idxFrag = getattrindex "Gta Object" "Is Fragment"
idxIsLadder = getattrindex "Gta Object" "Is Ladder" 
idxHasAnim = getattrindex "Gta Object" "Has Anim"
idxHasUVAnim = getattrindex "Gta Object" "Has UvAnim"
idxAutoAnim = getattrindex "Gta Object" "Autostart Anim"
idxFragProxy = getattrindex "Gta Object" "Is FragProxy"
idxAnimProxy = getattrindex "Gta Object" "Is AnimProxy"
idxGroupName = getattrindex "Gta Object" "groupName"
idxAttribute = getattrindex "Gta Object" "Attribute"
idxIsMiloLod = getattrindex "Gta Object" "Is MLO LOD"
idxDrawLast = getattrindex "Gta Object" "Draw last"
idxIPLGroup = getattrindex "Gta Object" "IPL Group"
idxCollGroup = getattrindex "Gta Object" "Collision Group"
idxPriority = getAttrIndex "Gta Object" "Priority"
idxTimeObj = getAttrIndex "Gta Object" "Is time object"
idxAllowVanish = getAttrIndex "Gta Object" "Allow Vanish Whilst Viewed"
idxUserDefinedPal = getAttrIndex "Gta Object" "User Defined Palette"
idxShouldHaveComboLink = getAttrIndex "Gta Object" "Should Have Combo Link"
idxRemoveDegen = GetAttrIndex "Gta Object" "Remove Degenerate Polys"
idxIgnoreInBoundCalc = GetAttrIndex "Gta Object" "Ignore In Bound Calculation"

idxRenderMesh = getAttrIndex "Gta Object" "Mesh"
idxShadowMesh = getAttrIndex "Gta Object" "Shadow"
idxParaReflectionMesh = getAttrIndex "Gta Object" "Paraboloid Reflection"
idxMirrorReflectionMesh = getAttrIndex "Gta Object" "Mirror"
idxWaterReflectionMesh = getAttrIndex "Gta Object" "Water"

idxCollType = getattrindex "Gta Collision" "Coll Type"
idxNoDecal = getattrindex "Gta Collision" "No Decal"

idxNetwork = getattrindex "Gta CarGen" "Network"
idxSinglePlayer = getattrindex "Gta CarGen" "Single Player"

idxNewDLC = GetAttrIndex "Gta Object" "New DLC"
idxMiloNewDLC = GetAttrIndex "Gta MILO" "New DLC"


RsUsedTintMaterials = undefined

struct mapobjerror ( object, errmsg )
struct modifierobjmap ( obj, modifiers )
struct orphanObject ( object, objectClass, errMsg, errType = #warning, exportIdx )

RsErrorSetTxdNoName = #()
RsErrorSetTxdChangeMe = #()
RsErrorSetInstanceNon = #()
RsErrorSetNoName = #()
RsErrorSetMiloWithNoChildren = #()
RsErrorSetMiloPortalError = #()
RsErrorSetMiloNoExits = #()
RsErrorSetXrefWithNoObject = #()
RsErrorSetHasScaling = #()
RsErrorSetTooManyCollFaces = #()
RsErrorZeroCollFaces = #()
RsErrorSetNameTooManyChars = #()
RsErrorSetMoreThanOneGlass = #()
RsErrorSetOldInternalRefs = #()
RsDuplicateObjects = #()
RsObjectsWithModifiers = #()
RsDuplicateNamedCollision = #()
RsIsRenameTXDFlagSet = (RsProjectConfig.GetBoolParameter "Rename Undefined TXDs")

RsSuperLodTxds = #()

RSG_TINT_CHANNEL = 13

-- Turn on deeper profiling for this script's methods
global RsDebug_MapTestProfile = False

--------------------------------------------------------------
-- Has obj been scaled?
--------------------------------------------------------------
fn RsIsScaled obj = 
(
	(distance obj.scale [1,1,1]) > 0.00001
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsIsInside pnt minBnd maxBnd = 
(
	(pnt.x >= (minBnd.x - 50.0)) and 
	(pnt.y >= (minBnd.y - 50.0)) and 
	(pnt.x <= (maxBnd.x + 50.0)) and 
	(pnt.y <= (maxBnd.y + 50.0))
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------					
fn RsGetLodLevels obj = (

	maxLevels = 0
	lodChildren = RsGetLODChildren obj
	
	for childobj in lodChildren do (
	
		newLevel = RsGetLodLevels childobj
		
		if newLevel > maxLevels then (
		
			maxLevels = newLevel
		)
	)
	
	(maxLevels + 1)
)

fn IsExclusiveShadowMesh obj = 
(
	("Gta Object" == getattrclass obj) and
	not (getattr obj idxRenderMesh) and
	(getattr obj idxShadowMesh)
)

fn RsIsObjectEditablePoly obj = 
(
	local retval = false
	if (isKindOf obj Editable_Poly) then (retval = true) else 
	(
		for childobj in obj.children while (not retval) do 
		(		
			retval = RsCheckObjectNotEditablePoly obj
		)
	)
	retval
)

fn RsHasChildMesh obj = 
(
	local retval = false
	for childobj in obj.children while (not retval) do 
	(
		if ((not (isKindOf childobj GtaProcObj)) and 
			 (canconvertto childobj Editable_Mesh)) or 
			 (RsHasChildMesh childobj == true) do 
		(
			retval = true
		)
	)
	retval
)

--fn:	RsCheckForUnlinkedCollision
--desc:	Check for unlinked ref-collision, and add to warning-list
--	if found.  
--
fn RsCheckForUnlinkedCollision obj = 
(
	local retval = false
	
	if ("Gta Collision" == getattrclass obj) do 
	(
		if (classof obj.parent == Container or obj.parent == undefined) and "None"==(RsSceneLink.getLinkType obj) do 
		(
			if (matchpattern obj.name pattern:"*_bmesh*") do 
			(
				gRsULog.LogError (obj.name + " is an unlinked ref collision mesh") context:obj
				retval = true
			)
		)
	)
	
	return retval
)

fn RsCheckInvalidCharacters str contextName stringDescription allowWhiteSpace:false = 
(
	for ci=1 to str.count do 
	(
		local charCode = bit.charAsInt str[ci]
		if charCode<33 and ((not allowWhiteSpace) or charCode!=32) then
			gRsUlog.LogError (stringDescription + " (" + str + ") contains invalid character \""+str[ci]+"\" with char code less than 0x22: \""+charCode as string+"\"") context:contextName
	)
)

fn RsCheckInconsistentLODHierFlags obj = 
(
	if "Gta Object"!=getattrclass obj then 
		return true
	local rootIsTimedObj = getattr obj idxTimeObj
	local rootAllowVanish = getattr obj idxAllowVanish
	local rootTimeFlags = for i=1 to 24 collect getattr obj (getattrindex "Gta Object" (i as string))
	
	local lowerParentLOD = RsSceneLink.GetParent LinkType_LOD obj
	while undefined!=lowerParentLOD do
	(
		if "Gta Object"!=getattrclass lowerParentLOD or RsIsContainerLod lowerParentLOD then
			exit

		local lodIsTimedObj = getattr lowerParentLOD idxTimeObj
		if lodIsTimedObj!=rootIsTimedObj then
			gRsUlog.LogWarning ("LOD hierarchy flag inconsistency: "+(getAttrName "Gta Object" idxTimeObj)+" "+obj.name+": "+rootIsTimedObj as string+" - "+lowerParentLOD.name+": "+lodIsTimedObj as string) context:lowerParentLOD
		local lodAllowVanish = getattr lowerParentLOD idxAllowVanish
		if lodAllowVanish!=rootAllowVanish then
			gRsUlog.LogWarning ("LOD hierarchy flag inconsistency: "+(getAttrName "Gta Object" idxAllowVanish)+" "+obj.name+": "+rootAllowVanish as string+" - "+lowerParentLOD.name+": "+lodAllowVanish as string) context:lowerParentLOD
		
		if lodIsTimedObj then
		(
			local timeInconsistencies = #()
			for i=1 to 24 do
			(
				local lodTimeFlag = getattr lowerParentLOD (getattrindex "Gta Object" (i as string))
				if lodTimeFlag!=rootTimeFlags[i] then
					append timeInconsistencies i
			)
			if timeInconsistencies.count>0 then
				gRsUlog.LogWarning ("LOD hierarchy flag inconsistency: <time flags> ("+obj.name+" / "+lowerParentLOD.name+") at "+(RsArrayJoin timeInconsistencies)) context:lowerParentLOD
		)
		
		lowerParentLOD = RsSceneLink.GetParent LinkType_LOD lowerParentLOD
	)
)

--
-- fn	RsCheckSceneRootObjForLODHierarchy
-- desc	Looks for LOD hierarchy objects which are passed from the scene root array
-- Note: This is done here because in the other map tests they are passed the map.objects for
--		containers, which won't contain objects which should be in map section containers (but
-- 		it would for prop files, testbeds etc).
--
fn RsCheckSceneRootObjForLODHierarchy obj = 
(
	if ( getattrclass obj == "Gta Object" ) do
	(
		sceneLODChildren = #()
		drawableLODChildren = #()
		RsSceneLink.getChildren LinkType_LOD obj &sceneLODChildren
		RsSceneLink.getChildren LinkType_DRAWLOD obj &drawableLODChildren
		if ( ( RsSceneLink.getParent LinkType_LOD obj ) != undefined or	( sceneLODChildren.count != 0 ) or
			( RsSceneLink.getParent LinkType_DRAWLOD obj ) != undefined or	( drawableLODChildren.count != 0 ) ) do
		(
			-- Warn if there is unlinked collision
			msg = (obj.name + " is in a LOD hierarchy but is not in a map container!")
			gRsULog.LogError msg context:obj			
		)
	)
	
	-- B* 1361538 - we don't want to recurse past containers at the root level as this breaks export selected and export conatiner
	-- if there are unused containers
	if ( (classof obj) != Container ) do
	(
		-- AJM: Just incase there are children attached to something in the scene root with no RsMapContainer.
		-- Like was seen in bugstar:939864
		for childObj in obj.children do
		(
			RsCheckSceneRootObjForLODHierarchy childObj
		)
	)
)

--------------------------------------------------------------
-- Recursively walks through child objects and returns a count of all the "Gta Object" objects.
--------------------------------------------------------------
fn RSCountChildObjectsRecursive obj classesToCheck:#("Gta Object")= 
(
	local childCount = 0
	for child in obj.children do
	(
		if (0!=(findItem classesToCheck (GetAttrClass child))) then
		(
			childCount = childCount + 1
		)
		childCount += RSCountChildObjectsRecursive child classesToCheck:classesToCheck
	)
	
	return childCount
)

--------------------------------------------------------------
-- Walk through the fragment hierarchy and see if a damage object has the same position as it's parent object.
-- Damage models need to have the same position as their parent node otherwise they are offset because of how the matrix calculations are done on the game side.
--------------------------------------------------------------
fn RSCheckForImproperDamageOffsets obj = 
(
	local rootObj = obj
	for childObj in rootObj.children do
	(
		local isDamage = getUserProp childObj "isdamage"
		if (isDamage != undefined and isDamage == true) then
		(
			local parentNode = childObj.parent
			
			-- Allow a tiny bit of slop
			if (distance childObj.position parentNode.position > 0.1) then
			(
				local msg = stringStream ""
				format "(%s) is a damage child of (%) but they have different positions. Please make sure their pivots match" childObj.name parentNode.name to:msg
				gRsULog.LogError (msg as string) context:childObj
			)
		)
		
		RSCheckForImproperDamageOffsets childObj
	)
)

--------------------------------------------------------------
-- Walk through the fragment hierarchy and see if a damage object has the same position as it's parent object.
-- Damage models need to have the same position as their parent node otherwise they are offset because of how the matrix calculations are done on the game side.
--------------------------------------------------------------
fn RSCheckForImproperProxyHandling obj = 
(
	local proxyObj = RsSceneLink.GetParent linkType_ShadowMesh obj
	if undefined!=proxyObj then
	(
		-- Allow a tiny bit of slop
		local transDiff = proxyObj.transform * inverse obj.transform
		if ((length transDiff.translation) > 0.1) then
		(
			local msg = stringStream ""
			format "(%) is a proxy of (%) but they have different positions. Please make sure their transforms match" proxyObj.name obj.name to:msg
			gRsULog.LogError (msg as string) context:obj
		)
		if (transDiff.rotation != (quat 0 0 0 1)) then
		(
			local msg = stringStream ""
			format "(%) is a proxy of (%) but they have different rotations. Please make sure their transforms match" proxyObj.name obj.name to:msg
			gRsULog.LogError (msg as string) context:obj
		)

		if RsObjHasXformedPivot proxyObj then
		(
			gRsULog.LogError ("Proxy object \""+proxyObj.name+"\" (linked to \""+obj.name+"\") needs its XForms reset.") context:proxyObj
		)
		
		fn RsObjsDifferInAttr obj1 obj2 attrIndex = 
		(
			(getattr obj1 attrIndex) and not (getattr obj2 attrIndex)
		)

		-- RsSceneLink direction check 
		local renderFlagsToCheck = #(idxShadowMesh, idxParaReflectionMesh, idxMirrorReflectionMesh,idxWaterReflectionMesh)
		for f in renderFlagsToCheck where
			not (getattr obj idxRenderMesh) and
			(RsObjsDifferInAttr obj proxyObj f) do
		(
			local attrName = getAttrName "Gta Object" f
			gRsUlog.LogError ("Object "+proxyObj.name+" is marked as a proxy on Render Mesh Bucket \""+attrName+"\", but got amongst the object to export. Make sure you have linked this object as a \"parent\" on the ShadowMesh channel in the RsSceneLink editor.") context:obj
		)
		
		-- container inconsistency
		local meshContainer = GetContainer obj
		local proxyContainer = GetContainer proxyObj
		if meshContainer != proxyContainer then
		(
			if undefined==meshContainer then meshContainer = "none"
			if undefined==proxyContainer then proxyContainer = "none"
			gRsUlog.LogError ("Proxy object needs to be in the same container as the mesh it's linked to. Instead it's in "+proxyContainer as string+" while the render mesh is in "+meshContainer as string)
		)
		
		-- tXD
		if (getattr obj idxTXD) != (getattr proxyObj idxTXD) then
			gRsUlog.LogError ("Object \""+proxyObj.name+"\" is marked as a proxy but has a different TXD to it's link object \""+obj.name+"\".") context:proxyObj
            
        -- B*1728508/1715577 Check for tint palette infos in channel 13 on shadow or reflection proxies 
        local isShadowOrReflectionProxy = ( getattr proxyObj idxShadowMesh ) or ( getattr proxyObj idxParaReflectionMesh ) or ( getattr proxyObj idxMirrorReflectionMesh ) or ( getattr proxyObj idxWaterReflectionMesh )
        if (meshop.getMapSupport proxyObj.mesh RSG_TINT_CHANNEL) and ( isShadowOrReflectionProxy ) then
            gRsULog.LogError ("Object \""+proxyObj.name+"\" is marked as a shadow proxy for \""+obj.name+"\" but has data in tint Channel. Clear the channel 13 for this proxy. See : https://devstar.rockstargames.com/wiki/index.php/Vertex_Channel_Clearer ") context:proxyObj
	)
)

fn RsCollectPalettes obj mat &paletteTextures = 
(
	case classOf mat of 
	(
		Rage_Shader:
		(
			local shadername = RstGetShaderName mat
			if matchPattern shadername pattern:"*_tnt*.sps" do 
			(
				texvarcount = RstGetVariableCount mat
				for i = 1 to texvarcount do (
					varname = RstGetVariableName mat i
					if RsIsTintPalette varname then (
						appendIfUnique paletteTextures (RsLowercase(RsMakeSafeSlashes(RstGetVariable mat i)))
					)
				)
			)
		)
		Multimaterial:
		(
			local mapList = #()
			RsMatGetMapIdsUsedOnObjectWithCount obj mapList
			for matIdx = 1 to mapList.count do 
			(
				RsCollectPalettes obj mat.materialList[mapList[matIdx]] paletteTextures
			)
		)

	)
	
)

--------------------------------------------------------------
-- Walk through the fragment hierarchy and see if multiple tint
-- materials are applied
--------------------------------------------------------------
fn RSCheckForMutlipleTintMaterials obj = 
(
	local mats = #()
	if getattr obj idxUserDefinedPal == true do 
	(
		append mats obj.mat
		for childObj in obj.children do
		(
			if (getattrclass child == "Gta Object") do
			(
				append mats childObj.mat
			)
		)
	)
	
	local paletteTextures = #()
	for mat in mats do
	(
		RsCollectPalettes obj mat paletteTextures
	)
	
	if paletteTextures.count > 1 do
	(
		if(RsMapObjectIsFragment obj) then
		(
			gRsUlog.LogError ("Fragment " + obj.name + " and/or any of it's children are using multiple palette materials, have User Defined Palette set but are using different palettes across the materials.  Check all palette materials applied to the fragment are pointing to the same palette.") context:obj
		)
		else
		(
			gRsUlog.LogError (obj.name + " is using multiple palette materials, has User Defined Palette set but is using different palettes across the materials.  Check all palette materials applied to the object are pointing to the same palette.") context:obj
		)
		return false
	)
    
    if (paletteTextures[1] == "") then
    (
        local logMessage = stringStream ""
        format "User defined tint palette ticked on object % but the palette is missing in one of its tint material." obj.name to:logMessage

        gRsULog.LogError (logMessage as String) context:obj
        return false
    )
       
	true
)

--------------------------------------------------------------
-- Checks the materials used on objects
--------------------------------------------------------------
fn RSCheckMapObjectMaterial obj objMat: matId: isCloth:false isColl:false isCombinerMesh:false = 
(

	local retVal = true
	
	if (objMat == unsupplied) do 
	(
		objMat = obj.material
	)
	
	-- Sub-function for outputting material-errors:
	fn matError obj errorText matId: isWarning:false = 
	(
		local msg = stringStream ""
		local matText = if (matId == unsupplied) then "material" else ("sub-material " + (matId as string))
		
		format "%'s % %" obj.name matText errorText to:msg
		
		if isWarning then
			gRsULog.LogWarning (msg as string) context:obj
		else
			gRsULog.LogError (msg as string) context:obj
		return false
	)
	
	if undefined!=objMat then
		RsCheckInvalidCharacters objMat.name obj "Material name" allowWhiteSpace:true

	case classOf objMat of 
	(
		Rage_Shader:
		(
			if isColl then 
			(
				matError obj ("is a Rage material on a collision object - please replace with a RexBoundMtl!") matId:matId
				retVal = false
			)
			else 
			(
				local shadername = RstGetShaderName objMat
				
				if ( "" == shadername ) do
				(
					matError obj "is a Rage_Shader but has no shader name" matId:matId
					retVal = false
				)
				
				if  IsExclusiveShadowMesh obj and 
					0==(findItem RsValidShadowProxyShaders shadername)
				then
				(
					gRsUlog.LogError ("Shadow mesh \""+obj.name+"\"'s material needs to be Rage_Shader with \"cutout\" or preferably the \"cpv_only\" preset, found "+shadername as string+". https://devstar.rockstargames.com/wiki/index.php/Map_Export_Errors#Wrong_Shadow_mesh_material") context:obj
					retVal = false
				)
				
				if matchPattern shadername pattern:"*_tnt*.sps" do 
				(
					-- ComboLodder source-meshes should not have tint-shaders:
					if isCombinerMesh do 
					(	

						matError obj "is a tint material on a ComboLodder source-mesh!" matId:matId
						retVal = false
					)
					
					-- Has this tint-material been used on another object?
					local findTintIdx = findItem RsUsedTintMaterials.mats objMat
					if (findTintIdx == 0) then 
					(
						append RsUsedTintMaterials.mats objMat
						append RsUsedTintMaterials.objs obj
					)
					else 
					(
						local errorObj = RsUsedTintMaterials.objs[findTintIdx]
						matError obj ("is a tint material already applied to " + errorObj.name) matId:matId
						retVal = false
					)
					
					if not (meshop.getMapSupport obj.mesh RSG_TINT_CHANNEL) do 
					(
						matError obj ("is a tint material, but there is not tint data on tint channel " + (RSG_TINT_CHANNEL as string)) matId:matId
						retVal = false
					)
					
					if (getattr obj idxHasUVAnim == true) do 
					(
						matError obj ("is a tint material and is using UV animation.  This is not supported by the runtime.") matId:matId
						retVal = false
					)
				)

				if isCloth do 
				(
					if ( RstGetIsTwoSided objMat ) then
					(
						matError obj ("is two-sided, but object is flagged as cloth.") matId:matId
						retVal = false
					)
					
					if not (matchPattern (RstGetShaderName objMat) pattern:"*cloth_*") do 
					(
						matError obj ("uses a non cloth rage shader, even though object is flagged as cloth.") matId:matId
						retVal = false
					)
				)
				
				-- breakable glass
				local idxBreakableGlass = getattrIndex "Gta Object" "Is Breakable Glass"
				if 	(getAttrClass obj=="Gta Object" and getAttr obj idxBreakableGlass) or 
					(matchPattern shadername pattern:"*glass_breakable*") do 
				(
					if not (getAttrClass obj=="Gta Object" and getAttr obj idxBreakableGlass) then
					(
						matError obj ("is a *glass_breakable material, but hasn't got the breakablae glass atribute checked.") matId:matId
					)
					else if not (matchPattern shadername pattern:"*glass_breakable*") then
					(
						matError obj ("is NOT a *glass_breakable material, although the breakable glass atribute is checked.") matId:matId
					)
					else
					(
						local alphaChannel = -2
						if 	(RsMeshPolyOp obj).getMapSupport obj alphaChannel and 
							(RsMeshPolyOp obj).getNumMapVerts obj alphaChannel > 0 then
						(
							matError obj ("is a *glass_breakable material, but has vertex alpha set. Please clear the alpha channel (-2) via the channel info tool.") matId:matId
						)
						local colorChannel = -1
						if 	(RsMeshPolyOp obj).getMapSupport obj colorChannel and 
							(RsMeshPolyOp obj).getNumMapVerts obj colorChannel > 0 then
						(
							matError obj ("is a *glass_breakable material, but has vertex colour set. Please clear the colour channel (-1) via the channel info tool.") matId:matId
						)
						local diffuseTexId = RsGetTexMapVariableIndex objMat byVarName:"Diffuse Texture"
						if ""==RstGetAlphaTextureName objMat diffuseTexId then
							matError obj ("is a *glass_breakable material, but has NO diffuse alpha texture set.") matId:matId
						local numObjMaps = (RsMeshPolyOp obj).getNumMaps obj
						for mapIndex = 1 to (numObjMaps-1) --map index is 0 based...
							where (RsMeshPolyOp obj).getmapsupport obj mapIndex 
						do
						(
							for vertIndex = 1 to ((RsMeshPolyOp obj).getNumMapVerts obj mapIndex) do
							(
								local mapVert = (RsMeshPolyOp obj).getMapVert obj mapIndex vertIndex
								if 	mapVert.x < 0.0 or mapVert.x > 1.0 or
									mapVert.y < 0.0 or mapVert.y > 1.0 then
								(
									matError obj ("is a *glass_breakable material, but has UVs in channel "+mapIndex as string+" are out of the 0-1 range:["+mapVert.x as string+","+mapVert.y as string+"].") matId:matId isWarning:true
								)
							)
						)
					) -- is right material
				) -- is glass
			)
		)
		RexBoundMtl:
		(
			if not isColl then
			(
				matError obj ("is a RexBoundMtl on a non-collision object - please replace with a Rage material!") matId:matId
				retVal = false
			)
			else
			(
			
				local boundMaterialName = RexGetCollisionName objMat
				
				if( boundMaterialName.count > 0 and (findItem (RexGetCollisionList()) boundMaterialName) == 0 ) then
				(
					local errorMessage = "Bound material type " + boundMaterialName + " is invalid"
					matError obj errorMessage matId:matId
					retVal = false
				)
				
				local proceduralName = RexGetProceduralName objMat
				
				if( proceduralName.count > 0 and (findItem (RexGetProceduralList()) proceduralName) == 0 ) then
				(
					local errorMessage = "Procedural type " + proceduralName + " is invalid"
					matError obj errorMessage matId:matId
					retVal = false
				)
			)
		)
		Multimaterial:
		(
			local errorMatIds = #{}
			local matCheckMsg = "Checking multimaterial on obj " + (obj.name as string) + ", " + (objMat.materialList.count as string) + " materials"
			if RsDebug_MapTestProfile do 
				gRsUlog.ProfileStart matCheckMsg

			-- These checks are done on all materials, not just the ones that are used on faces:
			for matIdx = 1 to objMat.materialList.count do 
			(
				local subMat = objMat.materialList[matIdx]
				local subMatNum = objMat.materialIdList[matIdx]
				
				if isColl then 
				(
					if (isKindOf subMat Rage_Shader) do 
					(
						matError obj ("is a Rage material on a collision object - please replace with a RexBoundMtl!") matId:subMatNum
						errorMatIds[subMatNum] = true
						retVal = false
					)
				)
				else 
				(
					if (isKindOf subMat RexBoundMtl) do 
					(
						matError obj ("is a RexBoundMtl on a non-collision object - please replace with a Rage material!") matId:subMatNum
						errorMatIds[subMatNum] = true
						retVal = false
					)
				)
			)
			
			-- Get the map-IDs used on the selected object, and check those materials:
			local mapList = #()
			RsMatGetMapIdsUsedOnObjectWithCount obj mapList

			-- Check materials used on object's faces, but don't check already-failed submats:
			for matNum in mapList where (matNum > 0) and (not errorMatIds[matNum]) do 
			(
				local success = true
				local submat = obj.mat.materialList[matNum]
				
				if (isKindOf subMat Multimaterial) then 
				(
					gRsULog.LogError (obj.name + "'s material (" + objMat.name + ") contains a nested submaterial.") context:obj
					success = false
				)
				else 
				(
					-- Recurse to submaterial:
					retVal = (RSCheckMapObjectMaterial obj objMat:submat isCloth:isCloth isColl:isColl isCombinerMesh:isCombinerMesh matId:matNum)
				)
			)
			if RsDebug_MapTestProfile do 
				gRsUlog.ProfileEnd context:matCheckMsg
		)
		UndefinedClass:
		(
			if isCloth then 
			(
				gRsULog.LogError (obj.name + " has no material applied, but is tagged as cloth - Need to have a cloth shader applied!") context:obj
				retVal = false
			)
			-- LPXO: Tonnes of errors from this when trying to export NG files (this error did not exist on V).  Allowing this through for now.
			--else
			--	gRsULog.LogError (obj.name + " has undefined material") context:obj
		)
	)
	
	retVal
)

--------------------------------------------------------------
-- Checks the textures used on objects
--------------------------------------------------------------
fn RSCheckMapObjectTextures obj maps: = 
(
	local returnValue = true
	
	local slotlist = #()
	local objnamelist = #()
	local texmapnamelist = #()
	local texSourcePaths = #() 

	RsGetEmptyTexMaps obj obj.material slotlist objnamelist texmapnamelist

	if slotlist.count > 0 then 
	(
		for i = 1 to slotlist.count do 
		(
			if RsIsTintPalette texmapnamelist[i] == false do 
			(
				gRsULog.LogError (obj.name + " has empty texture in slot " + (slotlist[i] as string) + " (" + texmapnamelist[i] + ") of material \"" + obj.material.name + "\"." ) context:obj
				returnValue = false
			)
		)
	)
	
	if returnValue do 
	(	
		local texmaplist = #()
		local maxsizelist = #()
		local isbumplist = #()
		local maptypelist = #()
		local texturetemplatelist = #()
		local refTextures = #()


		local objTextures = #()
		local isARefTexmap = false

		RsGetTexMapsFromObjNoStrip obj objTextures maxsizelist isbumplist maptypelist:maptypelist texturetemplatelist:texturetemplatelist

		if (isRefObj obj) then 
		(
			refTextures += objTextures
		)

		texmaplist += objTextures

		for ti =1 to texmaplist.count do
		(

			if(matchPattern texmaplist[ti] pattern:"*+*" or  matchPattern texmaplist[ti] pattern:"*>*") then (

				local partStrings = filterString texmaplist[ti] "+>"
				texmaplist[ti] = partStrings[1]
				for appendindex = 2 to partStrings.count do
					append texmaplist partStrings[appendindex]
			)

			local texMapFilename = texmaplist[ti]
			local texMapExtension = getFilenameType texmaplist[ti]
			if (findItem refTextures texMapFilename!=0) then (isARefTexmap = true)
			
			-- If a texture doesnt reside under the correct texture root then shout about it
			if not (RsCheckTexturePath texMapFilename sourcePaths:texSourcePaths ) then (
					
				ss = stringstream "texture \""
				format "%" texMapFilename to:ss
				format "\" not placed under correct texture root(s): " to:ss
				for tsps in texSourcePaths do ( format "\"%\"," tsps to:ss )
				format "\nIf they need remapping, please use the texture remapping tool: Rs Utils->Rs Material->Texture Path Remap.  You can use Check RS Utils->RS Info->Texture Stats to find objects that use the texture." to:ss
	
				msg = ss as string;
				
				if (isARefTexmap) then 
				(
					gRsULog.LogWarning msg context:texMapFilename
				)else(
					gRsULog.LogError msg context:texMapFilename
					returnValue = false
				)		
			)
			else if 0==(findItem gSupportedTextureTypes texMapExtension) then
			(
				gRsUlog.LogError (texMapFilename as string+" has not a valid texture extension: "+texMapExtension) context:texMapFilename
				continue
			)

		)
		
		local invalidChars = "&.{} []()"
		
		local map = RsMapObjectGetMapContainerFor obj maps:maps
		local textureDirectory = undefined
		local texturePrefix = undefined 
		if RsProjectMapConfig != undefined then
		(
			textureDirectory = RsProjectMapConfig.GetTextureDirectorySetting map.name
			texturePrefix = RsProjectMapConfig.GetTexturePrefixSetting map.name
		)
		
		local texFile, splitName, texMapExtension, valid
		for texmap in texmaplist do 
		(		
			--Check if this texture is underneath the directory.
			if textureDirectory != undefined then 
			(
				local index = findString texmap textureDirectory
				if index == undefined then
				(
					gRsULog.LogError("Texture " + texmap + " on object " + obj.name + " is not located within the " + textureDirectory + ".  All textures for this map must be located underneath this directory.") context:obj 
					returnValue = false
				)
			)
			
			if texturePrefix != undefined then
			(
				local textureName = getFilenameFile texmap 
				local index = findString textureName texturePrefix 				
				if index != 1 then
				(
					gRsULog.LogError("Texture " + texmap + " on object " + obj.name + " does not have the prefix \"" + texturePrefix + "\".  All textures for this map must contain this prefix.") context:obj 
					returnValue = false
				)
			)
			
			-- Check for invalid characters
			texFile = getFilenameFile texmap
			-- The extra X's show up invalid characters at start/end of string:
			splitName = filterstring ("X" + texFile + "X") invalidChars
			
			if (splitName.count != 1) do 
			(
				gRsULog.LogError (obj.name + " has texture (" + texFile + ") with disallowed char or spaces: " + invalidChars) context:obj
				returnValue = false
			)
			
			-- Check for invalid extension
			texMapExtension = toLower (getFilenameType texmap)
			if (findItem gSupportedTextureTypes texMapExtension == 0) do 
			(
				gRsULog.LogWarning (obj.name + " has texture (" + texmap + ") with unsupported file format") context:obj
				returnValue = false
			)
			
			-- Check for corrupt textures and invalid dimensions
			if RsFileExist texmap do 
			(
				local valid = true
				local b = openBitmap texmap
				
				if (b == undefined) do 
				(
					valid = false
					
					msg = (obj.name + " has texture map (" + texmap + ") that couldn't be opened" )
					gRsULog.LogError msg context:obj
					returnValue = false
				)
				
				if valid and (( ( bit.and b.width (b.width - 1) ) != 0 ) or ( ( bit.and b.height (b.height - 1) ) != 0 )) do 
				(
					msg = (obj.name + " has texture map (" + texmap + ") with invalid dimensions:" + " ( " + (b.width as string) + "x" + (b.height as string) + " )" )
					gRsULog.LogError msg context:obj
					returnValue = false
				)
			)
		)
	)
	
	return returnValue
)

-- checking whether treee shader faces are billboards by testing for horizontal normals AND only one shared edge in model
fn RsCheckTreeShaderFaceNormals objs =
(
	for obj in objs where RsIsTreeBillboard obj obj.material do
	(
		local materials = #()
		local faceLists = #()
		RsGetMaterialsOnObjFaces obj materials:materials faceLists:faceLists
		local nonHorizontalBBFaces = #{}
		local bbFacesWithMoreThanOneSharedEdge = #{}
		for mtlIndex=1 to materials.count where (RsIsBillboardMat materials[mtlIndex]) do 
		(
			local facesToCheck = faceLists[mtlIndex] as array
			for faceID in facesToCheck do
			(
				local faceNormal = undefined
				if Editable_mesh==(classof obj) then
					faceNormal = getFaceNormal obj faceID
				else
					faceNormal = polyop.getFaceNormal obj faceID
				
				if faceNormal.z > 0.01 or faceNormal.z < -0.01 then
					nonHorizontalBBFaces[faceID] = true

				local faceEdges = #{}
				if Editable_mesh==(classof obj) then
					faceEdges = meshop.getEdgesUsingface obj #{faceID}
				else
					faceEdges = polyop.getEdgesUsingface obj #{faceID}
				
				for edgeIndex in (faceEdges as array) do
				(
					local connectedFaces = #{}
					if Editable_mesh==(classof obj) then
						connectedFaces = meshop.getFacesUsingEdge obj #{edgeIndex}
					else
						connectedFaces = polyop.getFacesUsingEdge obj #{edgeIndex}
					
					if connectedFaces.numberSet>1 do 
					(
						bbFacesWithMoreThanOneSharedEdge[faceID] = true
					)
				)
			)
		)
		
		if nonHorizontalBBFaces.numberSet > 0 then
			gRsUlog.LogError ("Object "+obj.name+" has non-horizontal faces with a mtl ID of a billboard shader on faces "+nonHorizontalBBFaces as string+"! Face selection has been updated to reflect this.") context:obj
		if bbFacesWithMoreThanOneSharedEdge.numberSet > 0 then
			gRsUlog.LogError ("Object "+obj.name+" has billboard shader faces which have more than one egde shared with other polys: "+bbFacesWithMoreThanOneSharedEdge as string+"! Face selection has been updated to reflect this.") context:obj

		if nonHorizontalBBFaces.numberSet > 0 or bbFacesWithMoreThanOneSharedEdge.numberSet > 0 then
		(
			setfaceSelection obj (nonHorizontalBBFaces + bbFacesWithMoreThanOneSharedEdge)
		)
	)
)

--------------------------------------------------------------
-- Checks the HD models to see if they have "lod" texture name in their material or shader.
--------------------------------------------------------------
fn RsCheckMapLODTexture obj =
(
	-- Only check if we are the highest detail model and not part of the scene LOD hierarchy.
	sceneLODChildren = #()
	RsSceneLink.getChildren LinkType_LOD obj &sceneLODChildren
	
	if not (RsLodDrawable_HasHigherDetailModel obj) and (sceneLODChildren.count == 0) do 
	(
		local matList = RsGetMaterialsOnObjFaces obj material:obj.material
		
		for mat in matList do
		(
			-- Check to see if the shader has an "lod" in the name.
			if classof mat == Rage_Shader then
			(
				shadername = RstGetShaderName mat
				if (not matchpattern shadername pattern:"trees_lod*" and matchpattern shadername pattern:"*_lod*") then
				(
					shadername = RsRemoveExtension shadername
					local outputWarning = stringStream ""
					format "HD object (%) has a shader (%) with an *_lod* in the name." obj.name shadername to:outputWarning
					gRsULog.LogWarning outputWarning
				)
			)
		
			-- Check to see if the texture has an "lod" in the name.
			textureList = RsGetMaterialTextures mat
			for texture in textureList do
			(
				if (matchPattern texture pattern:"*_lod*") then
				(
					local outputWarning = stringStream ""
					format "HD object (%) has a texture (%) with an *_lod* in the name." obj.name texture to:outputWarning
					gRsULog.LogWarning outputWarning
				)
				
			)
		)
	)
)

fn RsFindCollisionChildrenRec root bounds:#() = 
(
	local counter = 0
	for child in root.children do
	(
		if "Gta Collision"==(GetAttrClass child) then
		(
			append bounds child
			counter += 1
		)
		else --if "Gta Object"==(GetAttrClass root) then
			counter += RsFindCollisionChildrenRec child bounds:bounds
	)
	return counter
)

-- Check rotation/scale of sub-meshes - otherwise scaling/rotation will cause object's localboundingbox to go squiffy:
fn RsCheckChildTransformRec obj hasMeshParent:True isRoot:true = 
(
	local ChildObjs = obj.children
	
	local isMeshObj = (GetAttrClass Obj == "Gta Object")
	
	if isRoot then 
	(
		-- Does this object has a Visibility Bounds-override helper?
		local hasVisibilityBound = False
		for Child in ChildObjs while (not hasVisibilityBound) do 
		(
			hasVisibilityBound = (isKindOf Child RsVisibilityBound)
		)
		
		-- If so, don't bother doing transform-checks on submeshes - their bounds are irrelevant:
		if hasVisibilityBound do return OK

		-- early bail for non-exported hierarchies
		if 	(getAttr obj idxDontAddToIPL) or (getAttr obj idxDontExport) then
			return OK
	)
	else 
	(
		-- Check transforms of submesh:
		if hasMeshParent and isMeshObj and (not GetAttr Obj idxIgnoreInBoundCalc) do 
		(
			fn SubmeshError Obj Error = 
			(
				local exportObj = (GetRootNodes #(Obj))[1]
				local Msg = StringStream ""
				format "XForms reset required on '%', underneath object '%'. The object is %. " Obj.Name ExportObj.Name Error To:Msg
				format "\nPlease reset xforms, or use RsVisibilityBound to override localbounds: \n https://devstar.rockstargames.com/wiki/index.php/Overriding_Object_Visibility_Bounds" To:Msg
				gRsUlog.LogError (Msg as String) Context:Obj
			)
			
			if (obj.rotation - obj.parent.rotation) != (quat 0 0 0 1) do 
			(
				SubmeshError Obj "rotated"
			)
			if 	(distance obj.scale obj.parent.scale) > 0.001 do 
			(
				SubmeshError Obj "scaled"
			)
		)
	)
	
	for Child in ChildObjs do
	(
		RsCheckChildTransformRec child isRoot:false hasMeshParent:isMeshObj
	)
)

--------------------------------------------------------------
-- checks a single map object for validity, used for all object
-- on every export in order to check collision etc.
--------------------------------------------------------------
fn RsCheckMapObjectAllForCritical obj ismilo:false isPropMap:false maps: = 
(
	if (maps == Unsupplied) do 
		maps = RsMapGetMapContainers()
	
	if isDeleted obj do 
	(
		obj = undefined
		return true
	)
	local scaleMin = 0.75f
	local scaleMax = 1.25f
	
	local objIsRef = (isRefObj obj)
	
	if objIsRef or (isInternalRef obj) do 
	(
		-- Modifiers can distort this object's Attribute Class:
		if (obj.modifiers.count != 0) do
		(
			append RsObjectsWithModifiers obj
			
			msg = "Reference-object has modifiers applied."
			gRsULog.LogError msg context:obj
		)
	)
	
	if isInternalRef obj then (

		local srcObj = obj.getSourceObj()

		if(srcObj == undefined) then 
		(
			local msg = "RsInternalRef object '" + (obj.name as string) + "' does not have a source defined."
			gRsUlog.LogError msg context:obj
		)else(
		
			source = getAttr srcObj idxDontExport
			current = getAttr obj idxDontExport
			
			if source != current then(
				msg = "\"Dont Export\" attribute is set on source object: \"" + srcObj.name + "\", but the internal reference \"" + obj.name + "\" isn't. Please make sure all references match."
				gRsULog.LogError msg context:obj
			)

		)


	)
	
	local gtaobjectcount = 0
	
	case (GetAttrClass obj) of 
	(
		"Gta Object":
		(
			-- Do material-check for ComboLod source-meshes, and nothing more...
			--	(these objects will usually be marked as 'Dont Export')
			local comboLodLinks = #()
			RsSceneLink.GetChildren LinkType_CombinerMesh obj &comboLodLinks
			local isCombinerMesh = (comboLodLinks.Count != 0)
			if (isCombinerMesh) do 
			(
				local matChkCmboLodMsg = "material-check for ComboLod source-meshes"
				if RsDebug_MapTestProfile do 
					gRsUlog.ProfileStart matChkCmboLodMsg
				
				RSCheckMapObjectMaterial obj isCombinerMesh:True
				if ((GetAttr obj idxRemoveDegen) == true and (getattr obj idxComboLod) == true) then 
				(
					gRsUlog.LogError "Combolod object has \"Remove Degenerate Polys\" attribute checked. Please make sure it is NOT checked." context:obj
				)
				
				if RsDebug_MapTestProfile do 
					gRsUlog.ProfileEnd context:matChkCmboLodMsg
			)
			
			if 
			(
				not (isCombinerMesh) and 
				not (getattr obj idxDontExport) and
				not (getattr obj idxFragProxy) and
				not (getattr obj idxAnimProxy)
			)
			do
			(
				local mainChecksMsg = "Main Checks"
				if RsDebug_MapTestProfile do 
					gRsUlog.ProfileStart mainChecksMsg
				
				
				local objScale = obj.scale
				if ((objScale.X < 0) or (objScale.Y < 0) or (objScale.Z < 0)) do 
				(
					local msg = stringStream ""
					format "Object has negative scaling: %" obj.name to:msg
					gRsULog.LogError (msg as String) context:obj
				)
				
				local isCloth = RsCloth.IsCloth obj
				
				-- Reference scaling test, min, max and XY uniform scaling.
				if (objIsRef or (isInternalRef obj)) then
				(
					-- Test for refs with xformed pivots:
					local badXforms = #{}
					if (objIsRef or (isInternalRef obj)) and (RsObjHasXformedPivot obj badXforms:badXforms) do 
					(
						msg = stringStream ""
						format "Ref object % has xformed pivot (" obj.name to:msg
						if badXforms[1] do format "moved%" (if badXforms.numberSet == 1 then "" else ", ") to:msg
						if badXforms[2] do format "rotated%" (if badXforms[3] == 1 then ", " else "") to:msg
						if badXforms[3] do format "scaled"	to:msg
						format ")\nSee: https://devstar.rockstargames.com/wiki/index.php/Map_Export_Errors#Ref_object_has_xformed_pivot" to:msg
						
						gRsULog.LogError (msg as String) context:obj
					)
					if objIsRef do 
					(
						local refTestMsg = "Reference Checks"
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileStart refTestMsg
						-- Is this ref-object specifically an RSref?
						local ObjIsRsRef = (isRsRef Obj)
						
						if ((abs (objScale.x - objScale.y)) > 0.00001) do
						(
							msg = stringStream ""
							format "Object has non-uniform scaling on X and Y axes (%)." objScale to:msg
							gRsULog.LogError (msg as String) context:obj
						)
						
						case of 
						(
							-- Test Dynamic props:
							((ObjIsRsRef) and (obj.refDef != undefined) and (obj.refDef.isDynamic)):
							(
								if RsIsScaled obj do
								(
									msg = stringStream ""
									format "Dynamic object (%) has scaling: %" obj.name objScale to:msg
									gRsULog.LogError (msg as String) context:obj
								)
							)
							-- Test Container props:
							(isKindOf obj RsContainerLodRef):
							(
								if RsIsScaled obj do
								(
									msg = stringStream ""
									format "ContainerLod helper (%) has scaling: %" obj.name objScale to:msg
									gRsULog.LogError (msg as String) context:obj
								)
							)
						)
						
						-- Don't allow any refs with blank names:
						if (obj.objectName == "") do 
						(		
							msg = (obj.name + " is ref without an object name linked")
							append RsErrorSetXrefWithNoObject obj
							gRsULog.LogError msg context:obj
						)	
						
						-- Don't allow Rsrefs with blank filenames:
						--	(don't bother warning if objectname is blank too)
						if (ObjIsRsRef) and (Obj.Filename == "") and (Obj.ObjectName != "") do 
						(
							local Msg = (Obj.Name + " is RSref with empty Filename - ")
							
							-- Suggest different options if RSref database is active or not:
							if (RsRefData.notLoaded) then 
							(
								append Msg "Please activate RSref Database (syncing all sourcefiles) and try again."
							)
							else 
							(
								append Msg "RSref database was unable to file a sourcefile with matching objectname!"
							)
							
							gRsULog.LogError Msg Context:Obj
						)
						
						if (ObjIsRsRef) and (obj.refDef != undefined) and (obj.refDef.hasLights) do
						(
							if ((GetAttr obj idxPriority) != 0) do
							(
								msg = stringStream ""
								format "RSRef (%) has a priority of % but there is a light attached to the source prop - it must be priority 0 if it has a light." obj.name (GetAttr obj idxPriority) to:msg
								gRsULog.LogError (msg as String) context:obj								
							)
						)
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileEnd context:refTestMsg
					)
					-- Test for old InternalRefs that should be replaced with new-types:
					if (isKindOf obj InternalRef) do 
					(
						local oldIrefTest = "Old IREF test"
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileStart oldIrefTest
						
						append RsErrorSetOldInternalRefs obj
						
						msg = stringStream ""
						format "Old-style InternalRef % should be upgraded.\nSee: https://devstar.rockstargames.com/wiki/index.php/InternalRef#Upgrading_old_InternalRefs_to_new_RsInternalRefs" obj.name to:msg
						gRsULog.LogWarning (msg as String) context:obj

						local iRefSource = getIRefSource obj
						
						if (iRefSource == undefined) then 
						(
							msg = (obj.name + " is an internal ref not pointing to a valid object")
							gRsULog.LogError msg context:obj
						)
						else 
						(
							if (getattr iRefSource idxDontExport) do 
							(
								msg = (obj.name + "'s source-object (" + iRefSource.name + ") has \"Dont Export\" attribute set")
								gRsULog.LogError msg context:obj
							)
							if (getattr iRefSource idxDontAddToIDE) do 
							(
								msg = (obj.name + "'s source-object (" + iRefSource.name + ") has \"Dont Add To IDE\" attribute set")
								gRsULog.LogError msg context:obj
							)
						)
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileEnd context:oldIrefTest
					)

					-- AJM: Check if a spawn point is overridden, an object can only have one overriden spawn point helper
					-- (at least one attribute or parameter changed from the default).  The helpers will be present in the scene
					-- as to override, they have to be visible and exist in the scene.  If none do, nothing is overridden anyway.
					local alreadyHasSpawnPointOverride = false
					for childobj in obj.children do
					(
						childattrclass = classof childobj

						if ( childattrclass == RsSpawnPointInstance ) do
						(
							if ( childobj.allChangedValueArray.count > 0 ) do
							(
								if ( alreadyHasSpawnPointOverride ) then
								(
									msg = stringstream ""
									format "% has more than one spawn point override - only one spawn point instance can have overridden values per ref object.  Red spawn point instances indicate that they have had a value changed from default." obj.name to:msg
									gRsULog.LogError msg context:childobj
									keepGoing = false									
								)
								else
								(
									alreadyHasSpawnPointOverride = true
								)
							)
						)
					)
				
				) -- end ref objects
				else
				(
					local nonrefChecks = "NonReferenceChecks"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart nonrefChecks
					
					if 	(obj.modifiers[#skin]!=undefined) and 
						(skinOps.GetNumberBones obj.modifiers[#skin])<=0 do 
					(
						gRsUlog.LogError ("Object "+obj.name+" has an empty skin modifier!") context:obj
					)
					
					-- Don't allow scaling on objects with non-default  Priority:
					if (GetAttr obj idxPriority) != 0 do 
					(
						if RsIsScaled obj do
						(
							msg = stringStream ""
							format "Lowered-Priority object (%) has scaling: %" obj.name objScale to:msg
							gRsULog.LogError (msg as String) context:obj
						)
					)

					local retlist = getnodebyname obj.name exact:true all:true
					gtaobjectcount = 0
					for retobj in retlist do 
					(		
						if 	(	getattrclass retobj == "Gta Object" and
								getattr retobj idxDontExport != false )
						do 
						(
							gtaobjectcount = gtaobjectcount + 1	
						)
					)
					
					local FragandProxyMsg = "Fragment and proxy checks"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart FragandProxyMsg
					
					-- Fragment Child Count Test
					-- Error out if a fragment has more than 26 children and tell the artist to skin the object instead.
					if (RsMapObjectIsFragment obj) then
					(
						if ((RSCountChildObjectsRecursive obj) > 26) then
						(
							msg = stringStream ""
							format "Fragment object (%) has more than 26 children. Please skin the fragment" obj.name to:msg
							gRsULog.LogError (msg as String) context:obj
						)
						if (RSCountChildObjectsRecursive obj classesToCheck:#("Gta Collision")) > 64 then
						(
							msg = stringStream ""
							format "Fragment object (%) has more than 64 collision objects. Please simplify." obj.name to:msg
							gRsULog.LogError (msg as String) context:obj
						)
					)
					
					-- Fragment Damage Model Test
					-- Make sure that a damage model has the same pivot as it's parent object otherwise on the game side, there will be an offset.
					if (RsMapObjectIsFragment obj) then
					(
						RSCheckForImproperDamageOffsets obj
					)
					
					RSCheckForImproperProxyHandling obj

					
					-- Invalid-material test:
					-- AJM: Adding this here to catch any child objects that might have been forgotten
					-- to have been converted to collision as they don't get their material checked, and only
					-- error during platform conversion instead.
					local materialObjsToCheck = #(obj)
					
					
					-- JWR: need to prevent children being included for frags
					if( not (RsMapObjectIsFragment obj) ) do 
					(
						for child in obj.children do ( if (getattrclass child == "Gta Object") do (append materialObjsToCheck child) )
					)
					
					RSCheckForMutlipleTintMaterials obj
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:FragandProxyMsg


					local cableBillboardMtlChecksMsg = "Cable & billboard material Checks"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart cableBillboardMtlChecksMsg
					
					-- Cable Check
					if (RsIsCableTexture obj.mat) and (GetAttr obj idxRemoveDegen) == true do
					(
						gRsUlog.LogError "A Cable has the \"Remove Degenerate Polys\" attribute set to true. Please change this to false or rex will optimise it out of existence!" context:obj
					)

					if( RsIsBillboardMat obj.mat ) and (GetAttr obj idxRemoveDegen) == true do
					(
						gRsUlog.LogError "An object with a billboard material has the \"Remove Degenerate Polys\" attribute set to true. Please change this to false or rex will optimise it out of existence!" context:obj	
					)

					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:cableBillboardMtlChecksMsg
					
					local materialChkMsg = "Material Check loop"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart materialChkMsg
					
					-- Check object's materials:
					for objToCheck in materialObjsToCheck do
					(
						RSCheckMapObjectMaterial objToCheck isCloth:isCloth
					)
					
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:materialChkMsg
					
					clothObjs = #()
					GetClothChildren obj clothChildren:clothObjs
					local objContainer = RsMapObjectGetMapContainerFor obj maps:maps
					
					if clothObjs.count > 0 do
					(
						local clothChecksMsg = "Cloth Checks loop"
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileStart clothChecksMsg
						
						for clothObj in clothObjs do
						(
							try
							(
								RsCloth.IsValidCloth clothObj
							)catch
							(
								msg = (getCurrentException())
								gRsULog.LogError msg context:clothObj
							)
							if clothObj.children.count>0 then
							(
								local childCount = 0
								for clothChildObj in clothObj.children do
								(
									if (classof clothChildObj != RsVisibilityBound) do
									(
										childCount += 1
									)
								)
								if (childCount > 0) do
								(
									gRsULog.LogError "Cloth is not supposed to have children. Collision is supposed to be linked via the Rs Cloth -> Cloth Collision Editor." context:clothObj
								)
							)
							local clothColl = #()
							RsSceneLink.GetChildren LinkType_ClothCollision clothObj &clothColl
							for coll in clothColl do
							(
								if(0==(findItem RsAllowedClothCollisionTypes (classof coll))) then (
									gRsULog.LogError ("Object "+clothObj.name+" has invalid collision type defined as cloth collision:"+coll as string) context:obj
								
								)
															
								local collContainer = (RsMapObjectGetMapContainerFor coll maps:maps)
								if collContainer.name != objContainer.name then(
								    msg = stringstream ""
								    format "% in container (%) cannot be a child of %, as it's in a different container (parent is in container: %)\n" coll.name collContainer.name obj.name objContainer.name to:msg
								    gRsULog.LogError (msg as string) context:coll
								)
							
							)
							if (	clothObj.transform.translation != clothObj.objecttransform.translation or 
									clothObj.transform.rotation 	!= clothObj.objecttransform.rotation) then
							(
								gRsUlog.LogError ("Cloth object \""+clothObj.name+"\" has object transforms defined. please reset.") context:clothObj
							)
						)

						local renderobj = ( RsLodDrawable_GetRenderModel obj )
						if not isCloth and undefined !=renderobj then
						(
							gRsULog.LogError "You linked an object to have a simulation-render link for cloth, but the cloth flag is not set." context:obj
						)
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileEnd context:clothChecksMsg
					)

					
					
					if (isPropMap or gRsIsOutSource) and (RsObjHasXformedPivot obj) do 
					(
						msg = (obj.name + " has a transformed pivot, please reset its xforms")
						gRsULog.LogError msg context:obj
					)
					
					

					if getattr obj idxHasAnim do 
					(
						local animChecksMsg = "Anim Checks"
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileStart animChecksMsg
						
						if RsIsObjectAnimated obj then
						(
							rootbone = rexGetSkinRootBone obj
							if undefined == rootbone then
								rootbone = obj
							if ( rootbone != undefined ) do 
							(
								savesel = #()
								RsGetBoneList rootbone savesel
								if savesel.count > 128 do 
								(
									msg = (obj.name + " is animated and has more than 128 bones.")
									gRsULog.LogError msg context:obj
								)
							)
						)
						else 
						(
							gRsULog.LogError ("Object \""+obj.name+"\" is flagged as \"Has anim\", but the object doesn't seeem to be animated?") context:obj
						)
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileEnd context:animChecksMsg
					)
					if getattr obj idxHasUVAnim then 
					(
						if not (RsIsObjectUVAnimated obj) then
							gRsULog.LogError ("Object \""+obj.name+"\" is flagged as \"Has UV anim\", but the object doesn't seeem to be animated?") context:obj
						if getattr obj idxAutoAnim then
							gRsULog.LogError ("Object \""+obj.name+"\" is flagged as \"Has UV anim\" and \"Autostart Anim\". Flags are incompatible.") context:obj
					)
					
					-- only check complexity if this is the render mesh tree itsef and not the rig of a skinned mesh
					local rootBone = rexGetSkinRootBone obj
					if rootBone==obj then
					(
						allSubModels=#()
						RsGetModelSubMeshes obj allSubModels
						local groupName = getAttr obj idxGroupName
						if allSubModels.count>MAX_SUB_MESHES and groupName=="DEFAULT" then
						(
							msg = (obj.name + " has too many children to fit into a drawable. ("+allSubModels.count as string+">16)")
							gRsULog.LogError msg context:obj
						)
					)

					if ismilo do 
					(			
						local miloChecksMsg = "Milo Check"
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileStart miloChecksMsg
						
						if RsDoesObjHaveCollRooms obj and (RsMiloObjectNeedsOwnCollision obj) do 
						(			
							msg = (obj.name + " has milo rooms set, but has unique collision")
							gRsULog.LogError msg context:obj
						)
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileEnd context:miloChecksMsg
					)

					
					-- Check mesh Skin modifiers have bones defined.
					-- rexExport crashes otherwise.
					local valDynamic = getattr obj idxIsDynamic
					if obj.modifiers.count > 0 then 
					(
						local skinBoneCheckMsg = "Skin has bones Check"
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileStart skinBoneCheckMsg

						local skinMod = ( obj.modifiers["skin"] )
						if undefined!=skinMod then
						(
							if not (valDynamic or (getattr obj idxHasAnim)) then
							(
								msg = "Skinned object either has to be a dynamic object (\"is dynamic\") or have animation flag set (\"Has Anim\")."
								gRsULog.LogError msg context:obj
							)
							
							messages = #()
							if not RsSkinUtils.TestSkinObjectDuringMapTest obj skinMod messages Then
							(
								for message in messages do
								(	
									msg = message
									gRsULog.LogError msg context:obj
								)
							)
							else
							(
								for message in messages do
								(
									msg = message
									gRsULog.LogWarning msg context:obj
								)
							)
						)
						if RsDebug_MapTestProfile do 
							gRsUlog.ProfileEnd context:skinBoneCheckMsg
					)



					local lodChecksMsg = "LOD checks"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart lodChecksMsg
					
					
					local valAllowLod = getattr obj idxAllowLod
					local valFrag = getattr obj idxFrag 
					
					-- Check object's textures
					RSCheckMapObjectTextures obj maps:maps
					RsCheckMapLODTexture obj

					-- Check LOD-distance:
					valLodDistance = RsGetObjLodDistance obj
					
					if (valLodDistance == 0.0) do 
					(
						msg = (obj.name + " has 0m LOD distance")
						gRsULog.LogError msg context:obj	
					)

					if valFrag do 
					(
						if (getattr obj idxAttribute) == (RsGetAttributeListIndex "Tree") do 
						(
							msg = (obj.name + " is a fragment object with \"Tree\" Attribute")
							gRsULog.LogError msg context:obj
						)
					)
					
					if not valFrag and not valDynamic and not (RsIsObjectAnimated obj) and IsExportRootNode obj do 
					(		
						if RsHasChildMesh obj do 
						(			
							msg = (obj.name + " isn't a fragment, dynamic or animated but has sub-meshes")
							gRsULog.LogError msg context:obj
						)
					)

					valIPLGroup = getattr obj idxIPLGroup
					
					if valIPLGroup == "undefined" then 
					(		
						valBounds = obj.max - obj.min

						if valBounds.x > 3000.0 or valBounds.y > 3000.0 or valBounds.z > 3000.0 do 
						(
							msg = (obj.name + " isnt in an ipl group and is over 3000.0 in size")
							gRsULog.LogError msg context:obj
						)
					)

					drawLODChildren = #()
					RsSceneLink.getChildren LinkType_DRAWLOD obj &drawLODChildren			
					-- Check if this is a drawable LOD and if so, only do this check if it's the top of the hierachy
					-- (which is the lowest detailed LOD).
					-- Checks to make sure the TXD and Map container is the same for everything in the LOD hierarchy
					if ( drawLODChildren.count > 0 and ( undefined == RsSceneLink.getParent LinkType_DRAWLOD obj ) ) do
					(
						hiDetailObj = undefined
						currentObj = obj
						
						-- Go to the bottom of the draw LOD hierarchy to the high detail object
						while hiDetailObj == undefined do
						(
							drawLODChildren = #()
							RsSceneLink.getChildren LinkType_DRAWLOD currentObj &drawLODChildren
							if ( drawLODChildren.count == 0 ) then
							(
								hiDetailObj = currentObj
							)
							else
							(
								currentObj = drawLODChildren[1]
							)
						)
						
						cont = (RsMapObjectGetMapContainerFor hiDetailObj maps:maps)
						contName = undefined
						if ( cont != undefined ) do contName = cont.name
						
						-- AJM: there was a case where a HD object was a collision mesh, caused crashes when trying to get TXD 
						-- attribute, so make sure it is a Gta Object
						if (getattrclass hiDetailObj == "Gta Object") then
						(
							txdName = getattr hiDetailObj idxTXD
							lodobj = hiDetailObj
							-- Now walk up the tree from the hi detail obj upwards, checking TXD Names
							-- Loops through all of the draw lod tree so that if multiple lods all have
							-- different names then they will all be output to the universal log rather 
							-- than the first incorrect one.
							while ( lodobj != undefined) do
							(
								lodobj = RsSceneLink.getParent LinkType_DRAWLOD lodobj

								if ( lodobj != undefined ) do
								(
									lodTXDName = getattr lodobj idxTXD
									lodCont = (RsMapObjectGetMapContainerFor lodobj maps:maps)
									lodContName = undefined
									if ( lodCont != undefined ) do lodContName = lodCont.name
									if lodTXDName != txdName do
									(
										msg =("The drawable LOD (" + lodobj.name + ") has a different TXD (" + lodTXDName + ") to the hi detail model's TXD (" + txdName + ") See https://devstar.rockstargames.com/wiki/index.php/Map_Export_Errors#Drawable_LOD_Errors for more details.")
										gRsULog.LogError msg context:lodobj
									)
									if lodContName != contName do
									(
										msg =("The drawable LOD (" + lodobj.name + ") is in a different map container (" + (lodContName as string) + ") to " + hiDetailObj.name + "'s container (" + (contName as string) + ") See https://devstar.rockstargames.com/wiki/index.php/Map_Export_Errors#Drawable_LOD_Errors for more details.")
										gRsULog.LogError msg context:lodobj
									)
								)					
							)
						)
						else
						(
							-- Bail out from map checks if this is the case as it will just crash later too.
							msg =(hiDetailObj.name + " is a hi detail object but is not a Gta Object (Editable_mesh, Editable_poly etc).  Run test maps after fixing this as some tests were skipped!")
							gRsULog.LogError msg context:hiDetailObj
							return false
						)
					)

					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:lodChecksMsg


					
					
					checkNameList = #("Object*","Box*","Sphere*","Shape*","Text*","Loft*","Cylinder*","Plane*","Standing*","Line*")

					for checkName in checkNameList where (matchpattern obj.name pattern:checkName) do 
					(
						msg = (obj.name + "'s name can't begin " + checkName)
						gRsULog.LogError msg context:obj
					)

					invalidChars = " *,!#&.\t"
					-- The extra X's show up invalid characters at start/end of string:
					splitName = filterstring ("X" + obj.name + "X") invalidChars

					if (splitName.count > 1) do 
					(
						msg = (obj.name + " contains invalid characters (" + invalidChars + ")")
						gRsULog.LogError msg context:obj
					)

					if obj.name == "" do 
					(
						msg = ("there is an object with no name in the scene")
						gRsULog.LogError msg context:obj
						append RsErrorSetNoName obj
					)


					if obj.name.count > 30 do 
					(
						-- DHM 2010/07/09
						-- GTA5 Bug #6548 - frags were getting picked up here.
						if ( undefined == findString obj.name "_frag_" ) then
						(
							local msg = (obj.name + " is over 30 characters long")
							gRsULog.LogError msg context:obj
							append RsErrorSetNameTooManyChars obj
						)
					)
				
					--------------------------------------------------------------------------------------------------------------------------
					-- TXD value checks
					--------------------------------------------------------------------------------------------------------------------------
					local txdValChecks = "TXD Value Checks"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart txdValChecks
					
					local map = (RsMapObjectGetMapContainerFor obj maps:maps)
					local valTxd = getattr obj idxTxd
					local txdPrefix = undefined
					
					if RsProjectMapConfig != undefined then
					(
						txdPrefix = RsProjectMapConfig.GetTextureTXDPrefixSetting map.name
					)
						
					case of 
					(
						(valTxd == ""):
						(		
							msg = (obj.name + " has a txd with no name")
							gRsULog.LogError msg context:obj
							append RsErrorSetTxdNoName obj
						)
						(valTxd == "CHANGEME"):
						(	
							if RsIsRenameTXDFlagSet and map != undefined and txdPrefix != undefined then 
							(									
								gRsULog.LogMessage ("Setting undeclared object TXD to: " + map.name + ".") context:obj
								setattr obj idxTxd txdPrefix
							)
							else
							(
								msg = (obj.name + " has a txd called CHANGEME.")
								gRsULog.LogError msg context:obj
								append RsErrorSetTxdChangeMe obj
							)
						)
						(
							local invalidChars = ",-! &.[]#\t"
							-- The extra X's show up invalid characters at start/end of string:
							splitName = filterstring ("X" + valTxd + "X") invalidChars
							splitName.count > 1
						):
						(		
							msg = (obj.name + "'s txd \"" + valTxd + "\" contains invalid characters or spaces (" + invalidChars + ")")
							gRsULog.LogError msg context:obj
						)
					)
					
					if txdPrefix != undefined then 
					(
						valTxd = getattr obj idxTxd  --May have changed in the previous logic.
						index = findString valTxd txdPrefix
						if index != 1 then
						(
							msg = ("Texture dictionary \"" + valTxd + "\" used by " + obj.name + " does not contain the proper prefix.  The TXD must be prefixed with \"" + txdPrefix + "\".")
							gRsULog.LogError msg context:obj
						)
					)
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:txdValChecks
					

					local slodChecksMsg = "SuperLod Checks"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart slodChecksMsg
					


					if (RsIsSuperLOD obj) do 
					(
						if getattr obj (getattrindex "Gta Object" "Superlod with Alpha") == false then (

							if valDrawLast == true then (

								msg = (obj.name + " can't set draw last on a super lod object")
								gRsULog.LogError msg context:obj
							)

							if ( (RsCheckIsAlphad obj) and ( not RsIsTreeBillboard obj obj.material ) ) do 
							(
								msg = (obj.name + " is a super lod object but is alpha'd.  See https://devstar.rockstargames.com/wiki/index.php/Map_Export_Errors#Super_LOD_that_is_alpha.27d")
								gRsULog.LogError msg context:obj
							)
						)
					)
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:slodChecksMsg


					local geomPivotCheckMsg = "Pivot/Geom Checks"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart geomPivotCheckMsg
					
					if (RsIsInside obj.pos obj.min obj.max) == false do 
					(		
						msg = (obj.name + " has pivot outside bounding box")
						gRsULog.LogWarning msg context:obj
					)
				
					if RsIsScaled obj do
					(		
						local msg = stringStream ""
						format "Object (%) has scaling: %" obj.name objScale to:msg
						
						gRsULog.LogError (msg as string) context:obj
						append RsErrorSetHasScaling obj
					)
				
					if (getnumfaces obj == 0) then 
					(				
						msg = (obj.name + " has zero polys")
						gRsULog.LogError msg context:obj
					)
						
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:geomPivotCheckMsg
					
					-- AJM: Added as game asserts if this flag is set but no RSLadder helper
					local checkForLadderHelper = false 
					local foundLadderHelper = false
					


					local childObjChecksMsg = "Child Object Checks"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart childObjChecksMsg
					

					local hasCollision = false
					local objCollMeshFaces = GetCollCostAsFaceCount obj
					
					for childobj in obj.children do 
					(		
						local childAttrClass = getattrclass childobj
						
						if ( childAttrClass == "RSLadder" ) then
						(
							if ( (childobj.rotation.x > 0.001) or (childobj.rotation.y > 0.001) or (childobj.rotation.x < -0.001) or (childobj.rotation.y < -0.001) ) do
							(
								local msg = ("RSLadder: " + childobj.name + " is only allowed rotation around the Z axis" )
								gRsULog.LogError msg context:childobj
								keepGoing = false
							)
							foundLadderHelper = true
						)
						else if ( childAttrClass == "GtaLadderFX" ) do
						(
							local msg = (childobj.name + " is an older GtaLadderFX helper.  Change this to be a RSLadder." )
							gRsULog.LogError msg context:childobj			
						)
					)
					
					local childBounds = #()
					local CollCount = RsFindCollisionChildrenRec obj bounds:childBounds
					if valDynamic and CollCount>255 then
					(
						gRsUlog.LogError ("Object "+obj.name+" is flagged as being dynamic, but has more than 255 collision children in its hierarchy!") context:obj
					)
					
					for b in childBounds do
					(
						if	((distance b.objectoffsetpos obj.objectoffsetpos) > 1500) do 
						(
							local msg  = ("Spasticated collision detected on " + b.name + ".  Check if you have any rogue collision.  Mesh parent's object position offset deviates from the collision's object position offset by more than 1500 metres.\n See https://devstar.rockstargames.com/wiki/index.php/Map_Export_Errors#Spasticated_Collision")
							gRsULog.LogError msg context:b
							append RsErrorSetHasScaling b
						)
						hasCollision = true
					)
					
					local ladderChecks = "Ladder Checks"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart ladderChecks
					
					-- AJM: Backwards compatibility - Old attribute checkbox might still be in older max files, so auto-set the new
					-- Attribute idx on the special attribute list, then remove the older attribute (which is hidden from UI).
					if (getattr obj idxIsLadder == true) do 
					( 
						setattr obj idxAttribute (RsGetAttributeListIndex "Is Ladder") 
						setattr obj idxIsLadder false
					)
					
					if (getattr obj idxAttribute == (RsGetAttributeListIndex "Is Ladder")) do 
					( 
						checkForLadderHelper = true 
					)
					if ( checkForLadderHelper ) do
					(
						if not foundLadderHelper do
						(
							local msg = (obj.name + " is flagged as 'Is Ladder' but has no RSLadder helper!" )
							gRsULog.LogError msg context:obj
							keepGoing = false
						)
					)
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:ladderChecks
					
					
					objList = RsGetLODChildren obj
					
					if (objList.count > 255) do 
					(			
						msg = (obj.name + " has more than 255 lod children")
						gRsULog.LogError msg context:obj
					)
					
					if hasCollision then 
					(
						case of 
						(
							(objList.count > 0):
							(			
								msg = (obj.name + " is a lod but has collision")
								gRsULog.LogError msg context:obj
							)
							(objCollMeshFaces == 0):
							(			
								msg = (obj.name + " has 0 collision faces")
								gRsULog.LogError msg context:obj
								append RsErrorZeroCollFaces obj
							)
							(valDynamic and (objCollMeshFaces > 1024)):
							(
								msg  = (obj.name + " is dynamic and has more than 1024 collision polys")
								gRsULog.LogError msg context:obj
								append RsErrorSetTooManyCollFaces obj
							)
						)
					)
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:childObjChecksMsg
					

					local comboLodChecksMsg = "ComboLod Checks"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart comboLodChecksMsg
					

					-- Error if object has 'Should Have Combo Link' flag, but it doesn't hav that link:
					if isPropMap and (getAttr obj idxShouldHaveComboLink) do 
					(
						local comboLodLinks = #()
						RsSceneLink.Getparents LinkType_CombinerMesh obj &comboLodLinks
						if (comboLodLinks.count<=0) do 
						(
							gRsUlog.LogError ("Object "+obj.name+" used to have a ComboLod source-mesh linked to it, but doesn't have it any more. Either re-link it, or uncheck its 'Should Have Combo Link' attribute!") context:obj
						)
					)
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:comboLodChecksMsg
					
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:nonrefChecks
				) -- End non ref checks
				


				-- Check for invalid characters - empty context is passed as the object name may be corrupt
				-- which would cause the uLog to fail when creating the context
				RsCheckInvalidCharacters obj.name "" "Object name"
				RSCheckForInvalidSlodObj obj
				RsCheckInconsistentLODHierFlags obj
				RsCheckChildTransformRec obj

				if RsDebug_MapTestProfile do 
					gRsUlog.ProfileEnd context:mainChecksMsg
			) -- end non-export and non-proxy objects
		)
	
		"GtaGarageArea" :
		(
			local garageAreaMsg = "Garage Area Checks"
			if RsDebug_MapTestProfile do 
				gRsUlog.ProfileStart garageAreaMsg
			
			idxGarageName = getattrindex "GtaGarageArea" "Name"
			
			if (getattr obj idxGarageName).count > 7 then 
			(
				msg = (obj.name + " is a garage with name over 7 chars")
				gRsULog.LogError msg context:obj
			)

			if (isKindOf obj BoxGizmo) do 
			(	
				val = obj.rotation as eulerangles
				
				if val.x != 0 or val.y != 0 then 
				(
					msg = (obj.name + " garage area has rotation in x or y")
					gRsULog.LogError msg context:obj
				)
			)
			if RsDebug_MapTestProfile do 
				gRsUlog.ProfileEnd context:garageAreaMsg
		)
	
		"Gta CarGen":
		(
			local cargenMsg = "CarGen Checks"
			if RsDebug_MapTestProfile do 
				gRsUlog.ProfileStart cargenMsg
			
			if (getattr obj idxNetwork != true and getattr obj idxSinglePlayer != true) then (
				msg = ("Car Generator object " + obj.name + " has neither Network nor Single Player flagged in it's attributes.  At least one must be flagged")
				gRsULog.LogError msg context:obj
			)
			if RsDebug_MapTestProfile do 
				gRsUlog.ProfileEnd context:cargenMsg
		)
		
		"Gta MILO":
		(

			local miloChkMsg = ("Milo Object checks for " + (obj.name as string))
			if RsDebug_MapTestProfile do 
				gRsUlog.ProfileStart miloChkMsg
			
			
			hasPortals = false
			foundOnePortalExit = false
		
			if obj.children.count == 0 then (
			
				msg = (obj.name + " milo has no children")
				gRsULog.LogError msg context:obj
				append RsErrorSetMiloWithNoChildren obj
			)
			
			local retlist = getnodebyname obj.name exact:true all:true
			gtaobjectcount = 0
			for retobj in retlist where
				getattrclass retobj == "Gta MILO"
			do 
			(
				gtaobjectcount = gtaobjectcount + 1	
			)
			
			portals = for po in obj.children where (isKindOf po GtaMloPortal) collect po

			for childobj in obj.children do 
			(

				attrClass = getattrclass childobj
				
				if (isRsRef childobj) then
				(
					local miloRefChildMsg = "Milo ref Child"
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileStart miloRefChildMsg
					
					local linked = false
					
					for portal in portals while not linked do(
						if(portal.portalobjects.count > 0) then (
							for po in portal.portalObjects while not linked do(
								linked = ((tolower po.name) == (tolower childObj.name))
							)
						)
					)
					
					if not linked then (
						
						linkmsg = "RsRef object \"" + (childobj.name) + "\" is dynamic, is not attached to a portal, but it is linked to milo \"" + (childobj.parent.name) + "\". You need to either: attach it to a portal, make it not dynamic, or remove it from the milo"

						local isDynamicObj = false

						if childobj.refDef != undefined then
						(
							isDynamicObj = childobj.refDef.isDynamic
						)
						else
						(
							if childobj.filename != undefined then (
								try 
								(
									local xmlContNode = RsContentTree.GetContentNode childobj.filename
									local zipNode = RsContentTree.GetMapExportZipNode xmlContNode
									local sceneXmlNode = RsContentTree.GetMapExportSceneXMLNode zipNode
									local xmlPath = sceneXmlNode.absolutepath

									local loadOptions = (dotNetClass "RSG.SceneXml.LoadOptions")
									local objects_only = loadOptions.Objects
		
									sceneXml = dotnetobject "RSG.SceneXml.Scene" xmlPath objects_only true

								)
								catch 
								(
									gRsUlog.LogError (exceptmsg + filename)
								)

								if sceneXml != undefined then
								(
									foundObj = sceneXml.FindObject childObj.objectName
								)

								if foundObj != undefined then
								(
									defDynValue = getAttrDefault "Gta Object" idxIsDynamic
									isDynamicObj = foundObj.GetAttribute "Is Dynamic" defDynValue
								)
							)
						)
						if isDynamicObj then gRsULog.LogError linkmsg context:childobj
					)
					if RsDebug_MapTestProfile do 
						gRsUlog.ProfileEnd context:miloRefChildMsg
				)
				
				case of 
				(
					(attrClass == "Gta Collision"):
					(
						msg = (obj.name + " milo has child collision")
						gRsULog.LogError msg context:obj
					)
					(isKindOf childobj GtaMloPortal):
					(
						for portalObj in childobj.PortalObjects do (
							if portalObj != undefined then (
								if classof portalObj.parent != Gta_MILO then (
									msg = (portalObj.name + " is a portal object that is not parented to the milo helper.  Is it in a room?")
									gRsULog.LogError msg context:portalObj
									append RsErrorSetMiloPortalError obj
								)
							)
						)
						if childobj.LinkFirst != undefined then (
							
							if childobj.LinkFirst.Parent != childobj.Parent then (
								msg = (childobj.LinkFirst.name + " is a room that is is parented to one milo but is linked to a portal that exists in another milo.")
								gRsULog.LogError msg context:childobj.LinkFirst
								append RsErrorSetMiloPortalError obj
							)
						)
						if childobj.LinkSecond != undefined then (
							
							if childobj.LinkSecond.Parent != childobj.Parent then (
								msg = (childobj.LinkSecond.name + " is a room that is is parented to one milo but is linked to a portal that exists in another milo.")
								gRsULog.LogError msg context:childobj.LinkFirst
								append RsErrorSetMiloPortalError obj
							)
						)
						
						if childobj.LinkFirst == childobj.LinkSecond do 
						(					
							msg = (childobj.name + " portal is linked to the same rooms")
							gRsULog.LogError msg context:childobj.LinkFirst
							append RsErrorSetMiloPortalError obj
						)
						
						if RsIsScaled childobj do
						(					
							msg = (childobj.name + " portal is scaled.  Revert to default scale and adjust width and height accordingly.")
							gRsULog.LogError msg context:childobj
							append RsErrorSetMiloPortalError obj
						)
				
						hasPortals = true
						
						if (childobj.linkfirst != undefined) or (childobj.linksecond != undefined) do 
						(
							foundOnePortalExit = true
						)						
					)
				)

			)
			
			if hasPortals == true and foundOnePortalExit == false do 
			(
				msg = ("milo " + obj.name + " doesnt have any exits")
				gRsULog.LogError msg context:obj
				append RsErrorSetMiloNoExits obj
			)
			if RsDebug_MapTestProfile do 
				gRsUlog.ProfileEnd context:miloChkMsg
		)
		
		"Gta Collision" :
		(
			(RsCollObjTester Obj isMilo:isMilo AddToLists:True).Test()
		) -- case Gta Collision		
	)
	
	if (classof obj == Editable_Patch) do
	(
		gRsULog.LogError ("Object " + obj.name + " is an Editable Patch which isn't currently supported!") context:obj
	)

	-- output former name count
	if (gtaobjectcount > 1) do 
	(		
		msg = ("There is more than one object with the name " + obj.name)
		gRsULog.LogError msg context:obj
	)

	-- Check Occlusion Boxes:
	if (isKindOf obj RsOcclusionBox) do 
	(		
		if ( (obj.rotation.x > 0.001) or (obj.rotation.y > 0.001) or (obj.rotation.x < -0.001) or (obj.rotation.y < -0.001) ) do
		(	
			local msg = stringStream ""
			format "RsOcclusionBox object (%) has non-z rotation: (x:%, y:%)" obj.name obj.rotation.x obj.rotation.y to:msg
			gRsULog.LogError (msg as string) context:obj
		)
	)
	
	local testobj = obj

	local levelcount = 0

	local lodPath = ""

	-- used to make sure object's lod-hierarchy is all in the same map container:
	local cont = (RsMapObjectGetMapContainerFor testobj maps:maps)
	local contName = undefined
	if ( cont != undefined ) do contName = cont.name 

	while testobj != undefined do 
	(
		lodPath = testobj.name + ":" + lodPath

		testobj = RsSceneLink.getparent LinkType_LOD testobj
		
		if ( testobj != undefined ) do
		(
			lodCont = (RsMapObjectGetMapContainerFor testobj maps:maps)
			lodContName = undefined
			if ( lodCont != undefined ) do lodContName = lodCont.name

			if lodContName != contName do
			(
				msg =(testobj.name + " is in a different map container (" + (lodContName as string) + ") to " + obj.name + "'s container (" + (contName as string) + ")")
				gRsULog.LogError msg context:testobj
			)

			if( (classof testobj) != RsContainerLodRef ) then
			(
				levelcount = levelcount + 1
			)
		)
	)

	if levelcount > 3 then 
	(
		msg = (lodPath + " has more than 3 lod levels")
		gRsULog.LogError msg context:obj
	)
	
	RsCheckForUnlinkedCollision obj
	

	
	if isKindOf obj GtaMloRoom and (obj.parent == undefined) do 
	(
		msg = (obj.name + " is a milo room without a parent.")
		gRsULog.LogError msg context:obj
	)

	local parnode = RsSceneLink.getparent LinkType_LOD obj
		
	if (isKindOf obj GtaMloPortal) do 
	(	
		parnode = obj.parent
		
		if (isKindOf parnode Gta_MILO) then 
		(
			door = obj.PortalObject

			if door != undefined do 
			(
				doorParent = door.Parent
				if not (isKindOf doorParent Gta_Milo) do 
				(
					msg = ("Portal " + obj.name + " has been assigned a door that is not a child of a MILO.")
					gRsULog.LogError msg context:obj
					append RsErrorSetInstanceNon obj
				)
			)
		)
		else
		(
			if(parnode == undefined) then
			(
				msg = (obj.name + " is a portal with no parent.  This portal will be ignored and will not make it to game.")
				gRsULog.LogWarning msg context:obj
			)
			else
			(
				msg = (obj.name + " is a portal with a parent '" + parnode.name + "' that is not a MILO.  This is not allowed.")
				gRsULog.LogError msg context:obj
			)
		)	
	)

	


	
	for kid in obj.children do 
	(
		case of 
		(
			(isKindOf kid Gta_Script):
			(
				if kid.children.count > 4 do 
				(
					local msg = (kid.name + " script object cannot have more than four children.")
					gRsULog.LogError msg context:kid
				)

				idxWorkType = getattrindex "Gta Script" "Work Type"
				valWorkType = getattr kid idxWorkType

				idxHome = getattrindex "Gta Script" "Home"
				valHome = getattr kid idxHome

				idxLeisureType = getattrindex "Gta Script" "Leisure Type"
				valLeisureType= getattr kid idxLeisureType

				idxFoodType = getattrindex "Gta Script" "Food Type"
				valFoodType = getattr kid idxFoodType

				local schedulesSet = #{}
				schedulesSet[1] = (valWorktype != 0)
				schedulesSet[2] = (valHome != 0)
				schedulesSet[3] = (valLeisureType != 0)
				schedulesSet[4] = (valFoodType != 0)
				
				if (schedulesSet.numberSet > 1) do 
				(
					local msg = (kid.name + " has more than one schedule type that is non-zero")
					gRsULog.LogError msg context:kid
				)
			) 
		)
	)
	OK
)

fn RsGetHyp ad op = (

	retval = sqrt ((ad * ad) + (op * op))
)

--------------------------------------------------------------
-- checks a single map object for validity, used for all object
-- on every export in order to check collision etc.
--------------------------------------------------------------
fn RsCheckMapObjectAll obj = 
(
	local finished = false

	if not isValidNode obj do 
	(
		finished = true
	)
	
	if not finished and (( isRefObj obj ) or ( isInternalRef obj )) do
	(	
		finished = true
		
		-- Only check for child references if not an interior; we support attached
		-- objects again for interiors, both references and concrete objects.
		if ( (isKindOf obj XRefObject) or ( ( isRSref obj ) and (obj.refDef != undefined) and ( not #milo == obj.refDef.objType ) ) ) do
		(
			for childObj in obj.children do 
			(
				if ( isRefObj childObj ) do 
				(
					msg = ("Ref Object" + obj.name + " has a child Ref Object")
					gRsULog.LogError msg context:obj
				)
			)
		)
		
		lodChildren = RsGetLODChildren obj
		if (classof obj != RsContainerLodRef) and (lodChildren != undefined) and (lodChildren.count > 0) do 
		(
			msg = (obj.name + " has LOD children but is a ref object.")
			gRsULog.LogWarning msg context:obj
		)
	)

	if not finished and (getattrclass obj == "Gta Object") do 
	(
		if isproperty obj "pos" == false then 
		(
			finished = true
		)
		
		valDontExport = getattr obj idxDontExport
		valLodDistance = RsGetObjLodDistance obj
		valDrawLast = getattr obj idxDrawLast
			
		if not finished do
		(
			finished = (valDontExport == true)
		)
				
		if not finished do 
		(
			minVec = obj.pivot - obj.min
			maxVec = obj.max - obj.pivot
			
			minDist = RsGetHyp (RsGetHyp minVec.x minVec.y) minVec.z
			maxDist = RsGetHyp (RsGetHyp maxVec.x maxVec.y) maxVec.z
			
			if (valLodDistance < minDist) or (valLodDistance < maxDist) do 
			(
				msg = (obj.name + " has lod distance smaller than object")
				gRsULog.LogWarning msg context:obj
				finished = true															
			)
		)
		
		if not finished and (obj.modifiers.count > 0) do 
		(
			for modidx = 1 to obj.modifiers.count do 
			(
				local modclass  = classof obj.modifiers[modidx]
				if 0 != findItem gToleratedModifierTypes modclass then 
				(
					msg = (obj.name + " is being exported with modifier " + obj.modifiers[modidx].name + ".  The exported result may not be what you're expecting")
					gRsULog.LogWarning msg context:obj
				)
				else if 0 == findItem gIgnoredModifierTypes modclass then 
				(
					msg = (obj.name + " has a modifier that is not allowed(" + obj.modifiers[modidx].name + ").  Please remove/collapse")
					gRsULog.LogError msg context:obj
				)
			)
		)
	)
)

--------------------------------------------------------------
-- checks a single map object for validity, used for all object
-- on every export in order to check collision etc.
--------------------------------------------------------------
fn RsCheckMapObjectAllRec obj = 
(
	-- Check if the UNDEFINED Flashiness value for lights is set.  This was previously the 
	-- bridge flashiness value which has been removed, which is at index 8 of the drop-down 
	-- list.
	if light == superclassof obj then
	(
		local idxLightFlashiness
		local idxLightDontExport
		case (getattrclass obj) of 
		(
			"Gta Light":
			(
				idxLightFlashiness = getattrindex "Gta Light" "Flashiness"
				idxLightDontExport = getattrindex "Gta Light" "Dont Export"
			)
			"Gta LightPhoto":
			(
				idxLightFlashiness = getattrindex "Gta LightPhoto" "Flashiness"
				idxLightDontExport = getattrindex "Gta LightPhoto" "Dont Export"
			)
		)
		if ( ( getattr obj idxLightFlashiness == 8 ) and ( getattr obj idxLightDontExport == false ) ) do
		(
			msg = (obj.name + " has it's Flashiness attribute set to UNDEFINED ( idx 8 on list )")
			gRsULog.LogError msg context:obj
		)
		local maxLight = obj
		while isProperty maxLight "delegate" do
			maxLight = maxLight.delegate
		
		if isProperty maxLight "farAttenEnd" and maxLight.farAttenEnd<=0 then 
			gRsULog.LogError ("Light object "+obj.name+" has Attenuation/Falloff value smaller than or exactly 0.0: "+maxLight.farAttenEnd as string+".") context:maxLight
		if isProperty maxLight "falloff" and maxLight.falloff<=0.0 then 
			gRsULog.LogError ("Light object "+obj.name+" has falloff value smaller than or exactly 0.0: "+maxLight.falloff as string+".") context:obj
		if isProperty maxLight "multiplier" and maxLight.multiplier<=0.0 then 
			gRsULog.LogError ("Light object "+obj.name+" has intensity value smaller than or exactly 0.0: "+maxLight.multiplier as string+".") context:obj
	)
	
	if ( RAGE_Particle == classof( obj ) ) then
	(
		if 	RsIsScaled obj do 
		(
			local msg = stringStream ""
			format "Particle Object (%) has scaling: %" obj.name obj.scale to:msg
			gRsULog.LogError (msg as string) context:obj
			
			finished = true			
		)				

		if finished == false then (

			if ( obj.name == "particle_null" ) then
			(
				msg = ("RAGE Particle " + obj.name + " has no particle effect tag set, after recent conversion.")
				gRsULog.LogWarning msg context:obj
			)
			else
			(
				nameIndex = GetAttrIndex "RAGE Particle" "Name"
				nameStr = GetAttr obj nameIndex

				if ( nameStr == "" ) then
				(
					msg = ("RAGE Particle " + obj.name + " has invalid particle effect tag set, after recent conversion.")
					gRsULog.LogWarning msg context:obj		
				)
			)			
		)
	)
	for child in obj.children do 
		RsCheckMapObjectAllRec child
)

fn RsSetupSelSets = 
(
	local SelectionSetNames = 
	#(
		"RsDuplicateObjects",
		"RsErrorSetTxdNoName",
		"RsErrorSetTxdChangeMe",
		"RsErrorSetInstanceNon",
		"RsErrorSetNoName",
		"RsErrorSetMiloWithNoChildren",
		"RsErrorSetMiloPortalError",
		"RsErrorSetMiloNoExits",
		"RsErrorSetXrefWithNoObject",
		"RsErrorSetHasScaling",
		"RsErrorZeroCollFaces",
		"RsErrorSetTooManyCollFaces",
		"RsErrorSetNameTooManyChars",
		"RsErrorSetMoreThanOneGlass",
		"RsErrorSetOldInternalRefs",
		"RsDuplicateNamedCollision", 
		"RsObjectsWithModifiers"
	)
	local setObjArray
	for setName in SelectionSetNames do 
	(
		setObjArray = execute SetName
		
		if (setObjArray == undefined) then (setObjArray = #())
		else 
		(
			setObjArray = for obj in setObjArray where isValidNode obj collect obj
		)

		if (setObjArray.count == 0) and (selectionsets[setName] != undefined) then 
		(
			deleteitem selectionsets SetName
		) else 
		(
			if (setObjArray.count != 0) do 
			(
				selectionsets[setName] = setObjArray
			)
		)
	)
)

RsReturnedOK = false

fn RsCheckModelGroupNames =
(
	sourceAll = #()
	sourceAll = sourceAll + rootnode.children
	modelsAll = #()

	RsGetMapObjects sourceAll modelsAll

	for i = 1 to modelsAll.count do
	(
		obj = modelsAll[i]

		if getattrclass obj == "Gta Object" then
		(
			lodChildren = RsGetLODChildren obj
			local LinkType_LOD = 0
			lodParent = RsSceneLink.getparent LinkType_LOD obj

			if ((lodChildren.count > 0) and (lodParent == undefined or (isRefObj lodParent)) and (getattr obj idxIsMiloLod) == false) then
			(
				valFirstTxd = ""
				
				for j = 1 to lodChildren.count do
				(
					childobj = lodChildren[j]
				
					childAttrClass = case getattrclass childobj of
					(
						"Gta Object":
							if ( valFirstTxd == "" ) then
							(
								valFirstTxd = getattr childobj idxTxd
							)
							else
							(
								if ( 0 != stricmp valFirstTxd (getattr childobj idxTxd) ) then
								(
									gRsULog.LogError ("Object "+childobj.name+" has lod children with different txd's") context:obj													
								)
							)
							
						"Gta MILO": true -- nothing, but they have the right to be in the lod hierarchy (do not "continue" : http://docs.autodesk.com/3DSMAX/15/ENU/MAXScript-Help/index.html?url=files/GUID-DEFAF4D3-ADE9-469E-963A-440996D64BE1.htm,topicNumber=d30e96127 )
						default:	gRsULog.LogError ("Object "+childobj.name+" in lod hierarchy but isnt a gta object") context:obj	
					)
				)
			)
		)
	)
)


--
-- name: RsCheckObjectPositions
-- desc: Ensure all object positions are valid
--
fn RsCheckObjectPositions = 
(
	for obj in $objects where 
	(
		local pos = obj.transform.pos
		( not bit.isFinite pos.x or not bit.isFinite pos.y or not bit.isFinite pos.z )
	)
	do
	(
		msg = (obj.name + " has invalid position.  Use RS Util -> RS Placement -> Bad Object Position Checker to select the objects and delete them.  They will not be visible in scene and can corrupt entire export." )
		gRsULog.LogError msg context:obj
	)
)

--
-- name: RsCheckUnresolvedXRefs
-- desc: Check XRefs for all objects and fail exporting if missing XRefs are found (Rage #1190)
--	 as well as if there is no propgroup specified for the XRef
--
fn RsCheckUnresolvedXRefs = (

	propGroupMILOIdx = getattrindex "Gta MILOTri" "Prop Group"
	propGroupGtaObjIdx = getattrindex "Gta Object" "Prop Group"
	dontExportGtaObjIdx = getattrindex "Gta Object" "Dont Export"
	dontExportMILOTriIdx = getattrindex "Gta MILOTri" "Don't Export Milo Tri"
	
	containersPresent = false
	isPropGroup = false
	
	-- If no containers loaded then skip the propgroup check later, so that interior
	-- objects aren't included.  (Using RsMapType == #interior isn't always true for interior maps)
	for map in RsMapGetMapContainers() do 
	(
		if (map.is_container()) do 
		(
			containersPresent = true
		)
		if (map.is_propgroup()) do (
		
			isPropGroup = true
		)
	)
	
	for obj in $objects do (
		
		if (XRefObject == classof obj) do (
		
			objClass = getattrclass obj			
			
			if ( obj.unresolved == true) do (
				
				msg = (obj.name + " is an unresolved XRef")
				gRsULog.LogError msg context:obj
			)			
			
			if (containersPresent == true or isPropGroup == true) do (
			
				if (objClass == "Gta MILOTri") then(
				
					if ((getattr obj dontExportMILOTriIdx) == false and
						(getattr obj propGroupMILOIdx) == "undefined") do (

						msg = (obj.name + " has no prop group")
						gRsULog.LogError msg context:obj
					)
				)
				else if (objClass == "Gta Object") do (
				
					if ((getattr obj dontExportGtaObjIdx) == false and
						(getattr obj propGroupGtaObjIdx) == "undefined") do (

						msg = (obj.name + " has no prop group")
						gRsULog.LogError msg context:obj	
					)
				)
			)			
		)		
	)
)

--
--fn: 	RsFindorphanObject
--desc:	Checks all objects in the current RsOrphanCheckList to find if there are orphans
--	This is executed a few times e.g. if there is only 1 propgroup or container and if the user
--	says yes to auto-adding them to them, or after orphans are shown and the user can set to Dont
--	Export.
--
fn RsFilterOrphanObjects orphanCheckList lastExecution:true = 
(		
	local orphanLightsList = #()
	local orphanRefsList = #()
	local orphanGtaObjsList = #()
	
	for orphan in orphanCheckList do 
	(
		-- If this hasn't been found in a previous execution, find it:
		if (orphan.exportIdx == undefined) do 
		(
			orphan.exportIdx = getattrindex orphan.objectClass "Dont Export"
		)

		-- If Dont Export is false, continue checking
		if ((undefined != orphan.exportIdx) and (not getattr orphan.object orphan.exportIdx)) do 
		(
			-- Lights require a drawable as a parent 
			if (( orphan.objectClass == "Gta Light" or orphan.objectClass == "Gta LightPhoto" ) and ("Gta Object" != getattrclass orphan.object.parent)) then 
			(
				orphan = orphanObject object:orphan.object objectClass:orphan.objectClass errType:#error errmsg:"Orphan light object without 'Gta Object' parent - must have a drawable parent" exportIdx:orphan.exportIdx

				append orphanLightsList orphan
			)
			else if (( orphan.objectClass == "Gta Object" or orphan.objectClass == "Gta MILOTri") and (undefined == orphan.object.parent)) do 
			(
				orphan = orphanObject object:orphan.object objectClass:orphan.objectClass errmsg:"Object is an orphan, and will not be exported." exportIdx:orphan.exportIdx
				
				if (isRefObj orphan.object) then 
				(
					append orphanRefsList orphan
				)
				else 
				(
					append orphanGtaObjsList orphan
				)
			)
		)
	)
	
	-- Replace orphanCheckList with filtered version:
	orphanCheckList.count = 0
	join orphanCheckList orphanLightsList
	join orphanCheckList orphanRefsList
	join orphanCheckList orphanGtaObjsList
	
	return orphanCheckList
)

--
-- name: RsCheckOrpanObjects
-- desc: Checks to see if there are orphans and if so, gives the user options.  If
--	 only one propgroup or container then they can choose to auto-add them to it.
--	 If not, the user can set to Dont Export unless they are orphan light objects,
--	 which can't be exported due to them causing game asserts on startup.
--
fn RsCheckOrphanObjects maps:(RsMapGetMapContainers()) = 
(
	local orphanCheckList = #()	

	for obj in $objects do 
	(
		local objClass = getattrclass obj
		
		if (objClass == "Gta Object") or (objClass == "Gta Light") or (objClass == "Gta LightPhoto") do 
		(
			local orphan = orphanObject object:obj objectClass:objClass
			append orphanCheckList orphan
		)
	)

	RsFilterOrphanObjects orphanCheckList
	
	local orphanGtaObjsList = for item in orphanCheckList where (item.objectClass == "Gta Object") collect item
	
	local autoAdded = false
	if (orphanCheckList.count > 0) do 
	(
		local conts = #()

		for map in maps where (map.cont != undefined) do 
		(
			append conts map.cont
		)

		if (conts.count == 1 and orphanGtaObjsList.count > 0) do 
		(
			local queryMsg = (orphanGtaObjsList.count as string) + " orphaned 'Gta Object' objects were found.\n\nDo you want to automatically add them to the scene's single container?"
			
			if(1 == RsQueryBoxMultiBtn queryMsg title:"Add orphans to container?" labels:#("Yes", "No") timeout:10 defaultBtn:2) then
			(
				local objs = for orphan in orphanGtaObjsList collect orphan.object
				conts[1].addNodesToContent objs
				
				autoAdded = true
			)
		)
	)

	-- Run search again if the user chose to auto-add objects to a single container or prop group
	-- to filter the list to find any remaining orphans
	if (autoAdded) do 
	(	
		RsFilterOrphanObjects orphanCheckList
	)

	-- Any remaining orphan light objects are added to critical list
	-- and filters list further if the user chose to set to 'Dont Export'
	RsFilterOrphanObjects orphanCheckList lastExecution:true
	
	-- Add final warnings/errors to log:
	if (orphanCheckList.count != 0) do 
	(
		local errMsgs = #()
		local errData = #()
		
		for orphan in orphanCheckList do 
		(
			local errNum = findItem errMsgs orphan.errmsg
			
			if (errNum == 0) do 
			(
				append errMsgs orphan.errMsg
				append errData (dataPair type:orphan.errType objs:#())
				errNum = errMsgs.count
			)
			
			append errData[errNum].objs orphan.object
		)
		
		for n = 1 to errMsgs.count do 
		(
			local errObjs = errData[n].objs
			local errMsg = errMsgs[n] + " (" + errObjs.count as string + " objects)"
			
			case errData[n].type of 
			(
				#warning:(gRsULog.LogWarning errMsg context:errObjs)
				#error:(gRsULog.LogError errMsg context:errObjs)
			)
		)
	)
)

fn RsCompareObject objA objB = 
(
	(objA != objB) and -- Same object?
	(objA.pos == objB.pos) and -- Same position?
	(not RsLodDrawable_HasRenderModel objA) and -- is not imside a cloth hierarchy
	(isKindOf objA (classof objB)) and -- Same class?
	(
		(
			(
				("Gta Object" == getattrclass objA) and 
				((getAttr objA idxIPLGroup) == (getAttr objB idxIPLGroup)) -- not in different IPL groups
			) and 
			(
				(objA.mesh.numfaces == objB.mesh.numfaces) and -- Same number of faces?
				(objA.mesh.numverts == objB.mesh.numverts) and  -- Same number of verts?
				(RsGetVertFunc objA != undefined) and
				(
					local ObjGetVert = RsGetVertFunc objA
					
					-- Are all the verts the same?
					local sameVerts = True
					for i = 1 to (GetNumVerts objA) while sameVerts do 
					(
						sameVerts = ((ObjGetVert objA i) == (ObjGetVert objB i))
					)
					sameVerts
				)
			)
		) or 
		(
			(isRefObj objA) and -- Or is objA an Xref/RSref?
			((isRsRef objA) and ((getAttr objA idxIPLGroup) == (getAttr objB idxIPLGroup))) and -- not in different IPL groups
			(objA.objectname == objB.objectname) -- Are the objectnames the same?
		) or 
		(
			(isInternalRef objA) and -- Or is objA an Rs/InternalRef?
			((getIRefSource objA) == (getIRefSource objB)) -- Are the sourceObjects the same?
		)
	) and
	(
		-- the objects are not linked together in any way
		(RsSceneLink.Getparent -1 objA) != objB and
		(RsSceneLink.Getparent -1 objB) != objA
	)
)

-- Sorts object-list by object-position:
fn cbSortObjects v1 v2 = 
(
	case of 
	(
		(v1.pos[1] < v2.pos[1]):-1
		(v1.pos[1] > v2.pos[1]):1
		(v1.pos[2] < v2.pos[2]):-1
		(v1.pos[2] > v2.pos[2]):1
		(v1.pos[3] < v2.pos[3]):-1
		(v1.pos[3] > v2.pos[3]):1
		Default:0
	)
)

--------------------------------------------------------------
-- Tells user if build-files are read-only, 
-- and offers choice to check them out,
-- make them writable, or cancel
--------------------------------------------------------------
fn RsMapReadOnlyBuildCheck maps exportFiles:#() = 
(
	local checkoutFileText = ""
	local retVal = true
	
	for map in maps do 
	(
		local sourceMapNode = RsContentTree.GetContentNode map.filename
		
		local exportZipNode = RsContentTree.GetMapExportZipNode sourceMapNode
		local processedMapNode = RsContentTree.GetMapProcessedNode exportZipNode
		local sceneXmlNode = RsContentTree.GetMapExportSceneXMLNode exportZipNode
		
		if ( ( undefined == processedMapNode ) and ( undefined == exportZipNode ) ) then 
		(
			
			strMsg = (

				"Please check that if you are exporting from \"art/ng\" that you have the \"dev_ng\" branch selected\n " + 
				"and if you are exporting from \"art\" that you have \"dev\" selected\n " + 
				"Branch is: " + gRsBranch.name + "\nFilename is: " + map.filename + "\n\n" + 

				map.name + " does not have an \"export\" or \"processed\" entry in the content tree - please verify that the content system is valid for this map.\n" + 
				"It can also happen if you are exporting with the wrong branch."
				)

			gRsUlog.LogError strMsg context:map

			retVal = false
		)
		else 
		(
			local mapFilenames = #()
			local exportPath = exportZipNode.Directory
			
			append mapFilenames exportZipNode.AbsolutePath
			append mapFilenames sceneXmlNode.AbsolutePath
			
			-- Check for .meta file if map contains statedAnim objects:
			local hasStatedAnims = false
			for obj in map.objects where (isValidNode obj) while not hasStatedAnims do 
			(
				if isKindOf obj statedAnimProxy do 
				(
					hasStatedAnims = true
					
					-- Hopefully this shouldn't duplicate if this file is added to mapzip.children:
					appendIfUnique mapFilenames ( RsMakeSafeSlashes ( toLower ( exportPath + "/" + map.name + ".meta" ) ) )
				)
			)


			join exportFiles mapFilenames
		)
	)
	
	((gRsPerforce.readOnlyP4Check exportFiles) and retVal)

)

global RsIsModalDialog = false

fn IsObjectCollisionObject objectIn =
(
	if classof objectIn == Col_Mesh or classof objectIn == Col_Box or classof objectIn == Col_Sphere or classof objectIn == Col_Capsule or classof objectIn == Col_Cylinder then
	(
		return true
	)
	
	return false
)

fn CollectCollisionObjectsRecursive objectIn collisionObjects =
(
	if IsObjectCollisionObject objectIn then
	(
		append collisionObjects objectIn
	)
	
	for childObject in objectIn.children do
	(
		CollectCollisionObjectsRecursive childObject collisionObjects
	)
)

fn FilterCollisionObjectsRecursive objectsIn =
(
	local collisionObjects = #()
	
	-- first pass, gather 'Gta Object's and collision objects
	for objectIn in objectsIn do
	(
		CollectCollisionObjectsRecursive objectIn collisionObjects
	)
	
	collisionObjects
)

fn RsIsObjectContainerObject objectIn =
(
	if classof objectIn == Container then
	(
		return true
	)
	
	return false
)

fn RsCollectContainerObjectsRecursive objectIn containerObjects =
(
	if RsIsObjectContainerObject objectIn then
	(
		append containerObjects objectIn
	)
	
	for childObject in objectIn.children do
	(
		RsCollectContainerObjectsRecursive childObject containerObjects
	)
)

fn RsFilterContainerObjectsRecursive objectsIn =
(
	local containerObjects = #()
	
	for objectIn in objectsIn do
	(
		RsCollectContainerObjectsRecursive objectIn containerObjects
	)
	
	containerObjects
)

fn RsMapCheckDuplicateNames objectsToCheck = 
(
	-- Get list of map-objects:
	local dupeNamesMsg = "RsMapCheckDuplicateNames"
	gRsUlog.ProfileStart dupeNamesMsg
	
	
	local objlist = #()
	RsGetMapObjectsWithXrefs objectsToCheck objlist ignoreExportFlags:true
	qsort objlist cbSortObjects
	
	--local timeStart = timeStamp()
	
    -- create a temporary list of non ref object to iterate on, and use as a source for context logging
    -- #(objects) and #(objNames) should match in length
    local nonRefObjs = for obj in objlist where not ((isRsRef obj) or (isInternalRef obj)) collect (obj)
	local objNames = for obj in nonRefObjs collect (toLower obj.name)
	
	-- First use quick method to see if there are any duplicated names:
	local uniqueNames = makeUniqueArray objNames
	if (uniqueNames.count != objNames.count) do 
	(
		-- If array includes non-unique object-names, let's find those specific objects:
		
		-- Find number of comparisons to be done, to even out the progress-speed:
		totalCount = objNames.count
		local progressMax = 0
		local progressVal = 0
		for i = 1 to (totalCount - 1) do
		(
			progressMax += (totalCount - i - 1)
		)
		
		progressStart "Checking Duplicate Names"
		
		for i = 1 to (totalCount - 1) while (RsMapProgress progressVal progressMax) do
		(
			local objName = objNames[i]
			
			progressVal += (totalCount - i - 1)
			
			for j = (i + 1) to totalCount do
			(
				if (objNames[j] == objName) do 
				(
					gRsULog.LogError ("Another object has this name: " + objName) context:objName
				)
			)
		)

		progressEnd()
	)
	
	gRsUlog.ProfileEnd context:dupeNamesMsg	
	OK
)

fn RsMapCheckGeometryRepeats objectsToCheck = 
(
	--local timeStart = timeStamp()
	
	local objlist = #()
	RsGetMapObjectsWithXrefs objectsToCheck objlist
	qsort objlist cbSortObjects

	progressStart "Checking Duplicate Objects"
	
	
	-- Find number of comparisons to be done, to even out the progress-speed:
	totalCount = objlist.count
	local progressMax = 0
	local progressVal = 0
	for i = 1 to (totalCount - 1) do
	(
		progressMax += (totalCount - i - 1)
	)

	for i = 1 to (totalCount - 1) while (RsMapProgress progressVal progressMax) do
	(
		local obj = objlist[i]
		
		progressVal += (totalCount - i - 1)
		
		if not (RsLodDrawable_HasRenderModel obj or RsLodDrawable_HasSimulationModel obj) do 
		(		
			local keepChecking = True

			for j = (i + 1) to totalCount while keepChecking and not RsMapExportCancelled do 
			(
				-- Ensure objects are in same interior entity set
				if ((RsGetDependent obj InteriorGroupHelper == RsGetDependent objlist[j] InteriorGroupHelper) and 
					(RsCompareObject obj objlist[j])) then 
				(
					local objCompare = objlist[j]
					
					gRsULog.LogError (obj.name + " and " + objCompare.name + " are identical") context:(obj)
					join RsDuplicateObjects #(obj, objCompare)
				) 
				else 
				(
					keepChecking = False
				)
			)
		)
	)

	--format "REPEATS: Time taken: %s\n" ((timeStamp() - timeStart) / 1000.0)


	progressEnd()
)

--------------------------------------------------------------
-- Object vs. Object Collision test functions
--------------------------------------------------------------

fn RsCollCheckTransform objA objB = (
	local eps = 0.0001

	local result = false;
	local trA = objA.transform
	local trB = objB.transform
	if (
		((abs(trA[1][1] - trB[1][1])) < eps ) and
		((abs(trA[1][2] - trB[1][2])) < eps ) and
		((abs(trA[1][3] - trB[1][3])) < eps ) and
		((abs(trA[2][1] - trB[2][1])) < eps ) and
		((abs(trA[2][2] - trB[2][2])) < eps ) and
		((abs(trA[2][3] - trB[2][3])) < eps ) and
		((abs(trA[3][1] - trB[3][1])) < eps ) and
		((abs(trA[3][2] - trB[3][2])) < eps ) and
		((abs(trA[3][3] - trB[3][3])) < eps ) and
		((abs(trA[4][1] - trB[4][1])) < eps ) and
		((abs(trA[4][2] - trB[4][2])) < eps ) and
		((abs(trA[4][3] - trB[4][3])) < eps )
	) then (result = true)

	result
)

fn RsCollCheckSamePos pos1 pos2 = (
    
    local fEpsilon = 0.0001

    if (distance pos1 pos2) < fEpsilon then 
		true
	else 
		false
)

fn RsCollCheckSameRot rot1 rot2 = (
    local fEpsilon = 0.0001
	
	((abs (rot1.angle - rot2.angle)) < fEpsilon) and
	(rot1.axis == rot2.axis)
)

fn RsCollCheckSameNumericValue val1 val2 =
(
	local fEpsilon = 0.0001

    if (val1 == val2 ) then 
		return true
	else if (val1 < (val2 + fEpsilon)) and (val1 > (val2 - fEpsilon)) then 
		return true
	else false
)

--------------------------------------------------------------
-- Tests for various collision object types.
--------------------------------------------------------------


fn RsCollCheckSphereTest objA objB = ( if(objA.radius == objB.radius) then true else false )

fn RsCollCheckBoxTest objA objB = (
    if( (objA.width == objB.width) and (objA.length == objB.length) and (objA.height == objB.height) ) then 
    (
        true
    )else(
        false
    )
)

fn RsCollCheckPlaneTest objA objB = 
(
    if (objA.length == objB.length) and (objA.width == objB.width) and (objA.Orientation == objB.Orientation) then true else false
)

fn RsCollChekMeshTest objA objB = 
(
	same = true
    bba = nodeLocalBoundingBox objA 
    bbb = nodeLocalBoundingBox objB

    if	(bba[1] == bbb[1]) and (bba[2] == bbb[2]) and
    	(GetCollPolyCount objA == GetCollPolyCount objB)
    	then
	(
		-- last resort!
		with redraw off (
			local ma = copy objA
			local mb = copy objB
			col2mesh ma
			col2mesh mb

			if 	((meshop.getNumVerts mb) == (meshop.getNumVerts ma) ) then
			(
				for i = 1 to meshop.getNumVerts ma while same do(
					-- same world position?
					same = (in coordsys world meshop.getVert mb i) == (in coordsys world meshop.getVert ma i)
				)
			)
			delete #(ma,mb)
		)
	)else(
		same = false
	)
	same
    
)

fn RsCollCheckCapsuleTest objA objB =
(
    if(objA.radius == objB.radius) and (objA.length == objB.length) then true else false
)

fn RsCollCheckCylinderTest objA objB = 
(
    if (RsCollCheckCapsuleTest objA objB) and (objA.Capcurve == objB.Capcurve) and (objA.Sidecurve == objB.Sidecurve) then true else false
)

fn RsCollCheckDiscTest objA objB = (
    RsCollCheckCapsuleTest objA objB
)

fn RsCollFlagCheck objA objB = 
(
	if(getUserPropBuffer objA) == (getUserPropBuffer objB) then true else false
)

fn RsCollAttribCheck objA objB =
(
	local cls = GetAttrClass objA
	local numAttribs = GetNumAttr cls
	--assume they are the same
	local failed = true
	for i = 1 to numAttribs while failed do(
		attrA = getAttr objA i
		attrB = getAttr objB i
		failed = (attrA == attrB)	
	)
	failed
)

--------------------------------------------------------------
-- Checks a list of collision objects for duplicates.
--------------------------------------------------------------
fn RsCheckDuplicateCollision objectsToCheck = 
(
	local dupeCollisionMsg = "Duplicate collisions (no cull)"
	gRsUlog.ProfileStart dupeCollisionMsg
	
	-- Get all lower-hirarchy objects of the target objects.
	local objList = #()
    local objList = Join objList objectsToCheck
	
	-- Gets a flat list of all objects, children, grandchildren, grand-grandchildren, etc.
	local objNum = 0
	while (objNum < objList.count) do 
	(
		objNum += 1
		local obj = objList[objNum]
		Join objList (obj.children)
	)
	
	-- Collect objects by collision-class, to speed up comparisons:
	local collClasses = #()
	local classObjPairs = #()
	
	for obj in objList where (GetAttrClass obj == "Gta Collision") do 
	(
		local objClass = (ClassOf obj)
		local classNum = (FindItem collClasses objClass)
		
		-- Add collision-class/object to list:
		if (classNum == 0) do  
		(
			Append collClasses objClass
			Append classObjPairs (DataPair class:objClass objs:#())
			classNum = collClasses.count
		)
		
		Append classObjPairs[classNum].objs obj
	)
	objList.count = 0
	
	-- Separate collision-objects out into rough positions, to reduce the number of required comparisons:
	for classObjPair in classObjPairs do 
	(
		-- Create dictionary to store rough-position strings:
		local posDict = (DotnetObject "Collections.Hashtable")
		local objLists = #()
		for obj in classObjPair.objs do 
		(
			-- Collect nearest x/y integer values for node's center-point:
			--	(NOT the position, as these can be different for otherwise-matching meshes)
			local objPos = obj.center
			local posVals = for xyz = 1 to 3 collect (Integer (Floor (objPos[xyz] + 0.5)))
			
			-- Find position-string in dictionary:
			local posStr = (posVals as String)
			local posIdx = posDict.Item posStr
			
			-- Add new position-string to dictionary:
			if (posIdx == Undefined) do 
			(
				Append objLists #()
				posIdx = objLists.count
				posDict.Add posStr posIdx
			)
			
			Append objLists[posIdx] obj
		)
		posDict.Clear()
		
		-- Replace class's objects-list with the non-singleton nearby-object lists:
		objLists = for nearList in objLists where (nearList.count > 1) collect nearList
		classObjPair.objs = objLists
	)
	
	-- Filter out classes with no nearby pairs of nodes:
	classObjPairs = for item in classObjPairs where (item.objs.count != 0) collect item
	
    -- Find number of comparisons that will be made:
	local totalCount = 0
	for classObjPair in classObjPairs do 
	(
		local objLists = classObjPair.objs
		for thisList in objLists do 
		(
			for n = 1 to (thisList.count - 1) do 
			(
				for m = (n + 1) to (thisList.count) do 
				(
					totalCount += 1
				)
			)
		)
	)
	
	local objDupes = #()
    local progressVal = 0
	
	ProgressStart "Checking Duplicated Collision"
	
	-- Compare objects with same class:
	for classObjPair in classObjPairs while (RsMapProgress progressVal totalCount) do 
	(
		local thisClass = classObjPair.class
		local objLists = classObjPair.objs
		
		-- Get comparison-function for this class:
		local CompareFunc = case thisClass of 
		(
			Col_Box:RsCollCheckBoxTest
			Col_Plane:RsCollCheckPlaneTest
			Col_Cylinder:RsCollCheckCylinderTest
			Col_Sphere:RsCollCheckSphereTest
			Col_Capsule:RsCollCheckCapsuleTest
			Col_Mesh:RsCollChekMeshTest
			Collision_Disc:RsCollCheckDiscTest
		)
		
		-- Compare nearby objects:
		for objList in objLists while (RsMapProgress progressVal totalCount) do 
		(
			for objNum = 1 to (objList.count - 1) while (RsMapProgress progressVal totalCount) do 
			(
				local obj = objList[objNum]
			
				for otherObjNum = (objNum + 1) to (objList.count) while (RsMapProgress progressVal totalCount) do
				(
					progressVal += 1
					
					local otherObj = objList[otherObjNum]
					
					-- Compare objects:
					if	(RsCollCheckSamePos obj.center otherObj.center) and
						(RsCollCheckSameRot obj.transform.rotation otherObj.transform.rotation) and
						(RsCollFlagCheck obj otherObj) and 
						(RsCollAttribCheck obj otherObj) and 
						(CompareFunc obj otherObj)
					do
					(
						local logMsg = ("Collisions " + obj.name + " and " + otherObj.name + " are identical.  Please modify or remove one, and try again.")
						gRsULog.LogError logMsg context:otherObj
						Join objDupes #(obj, otherObj)
					)
				)
			)
		)
	)
	
    ProgressEnd()
	
	-- Make single list of duplicated objects:
	objDupes = (MakeUniqueArray objDupes)
	
	gRsUlog.ProfileEnd context:dupeCollisionMsg

	if (objDupes.count > 0) then
	(
		local plurals = if (objDupes.count == 1) then "" else "s"
		local pluralIsAre = if (objDupes.count == 1) then "is" else "are"
		local ss = (Stringstream "")
		format "There % % collision object% which % exactly the same as % other collision object%. Selecting this error will select all collision objects with this issue." pluralisare objDupes.count plurals pluralisare objDupes.count plurals to:ss
		gRsUlog.LogError ss context:objDupes
	)
	-- else
	-- (
	-- 	print "Success: No duplicate collision found."
	-- )
	
	return objDupes
)

--------------------------------------------------------------
-- checks the passed in map-list for object-validity and prints up a dialog of errors
-- returns true to carry on with export or false to stop
--------------------------------------------------------------
fn RsCheckMap maps:(RsMapGetMapContainers()) modaldialog:false stopForErrors:true = 
(
	
	local numMaps = "Number of maps = " + (maps.count as string)
	gRsUlog.ProfileStart numMaps
	gRsUlog.ProfileEnd context:numMaps

	RsMapExportCancelled = false
	RsIsModalDialog = modaldialog
	
	-- DHM 21/09/2011; removing this call as we now need a map container.
	--RsMapResetGlobals()

	RsErrorSetTxdNoName = #()
	RsErrorSetTxdChangeMe = #()
	RsErrorSetInstanceNon = #()
	RsErrorSetNoName = #()
	RsErrorSetMiloWithNoChildren = #()
	RsErrorSetMiloPortalError = #()
	RsErrorSetMiloNoExits = #()
	RsErrorSetXrefWithNoObject = #()
	RsErrorSetHasScaling = #()
	RsErrorSetTooManyCollFaces = #()
	RsErrorZeroCollFaces = #()
	RsErrorSetNameTooManyChars = #()
	RsErrorSetMoreThanOneGlass = #()
	RsErrorSetOldInternalRefs = #()
	RsDuplicateObjects = #()
	RsObjectsWithModifiers = #()
	RsUsedTintMaterials = (dataPair mats:#() objs:#())
	RsDuplicateNamedCollision = #()

	gRsULog.Init "Max Scene Setup" appendToFile:false

	local sceneSetupMsg = "Max Scene Setup"
	gRsUlog.ProfileStart sceneSetupMsg
	
	
	local globalMapLog = gRsULog.Filename()
		
	if selectionsets["RsWarnings"] != undefined do 
	(
		deleteitem selectionsets "RsWarnings"
	)	

	if selectionsets["RsErrors"] != undefined do 
	(
		deleteitem selectionsets "RsErrors"
	)
	
	RsP4LogUserLabelStatus()
	
	-- Check units setup
	RsCheckUnitsSetup exporting:true

	CheckForCirclularDependecies()
	
	if not gRsULog.Validate() and stopForErrors then return false
	
	local checkGeometryRepeats = TRUE --RsQueryBoxTimeOut "do you want to check for geometry repeats?" timeout:10 yesToAll:true cancel:true
	
	if not (RsGuidTools.RsCheckForDuplicateObjGuids()) then
		return false
		


	if not RsMapExportCancelled do 
	(
		pushPrompt "Checking Orphans"
		if (RsMapIsContainer == true) do 
		(
			RsCheckOrphanObjects maps:maps
		)
		popPrompt()
		pushPrompt "Checking GroupNames"
		RsCheckModelGroupNames()
		popPrompt()
		pushPrompt "Checking Positions"
		RsCheckObjectPositions()	
		popPrompt()
		pushPrompt "Checking Xrefs"
		RsCheckUnresolvedXRefs()
		popPrompt()
		
		pushPrompt "Checking Collision Type flags"
		(
			local badFlagObjs = gRsCollTypes.findBadFlagObjs helpers fix:False

			if (badFlagObjs.count != 0) do 
			(
				gRsULog.LogError ((badFlagObjs.count as string) + " collision objects have Invalid Collision Type flag data. Please run \"Invalid Collision Type Data: Fix All Objects\" tool in the Collision Toolkit.") context:badFlagObjs
			)
		)
		popPrompt()

		-- Loop through top-level objects to check if unlinked collision
		-- This is called in the main critical object error check that goes
		-- through containers and propgroups later (RsCheckMapObjectAllForCritical)
		pushPrompt "Checking for unlinked collision/LODs"
		local unlinkedCollMsg = "Checking for unlinked collision/LODs"
		gRsUlog.ProfileStart unlinkedCollMsg
		
		for obj in rootnode.children do 
		(
			RsCheckForUnlinkedCollision obj
			
			-- Check objects in rootnode that are not in an RsMapContainer
			-- This check is done later on objects in the Map Containers being 
			-- exported too, but that wouldn't operate on these objects
			if ( classof obj != Container and RsMapObjectGetMapContainerFor obj maps:maps == undefined ) do
			(
				RsCheckSceneRootObjForLODHierarchy obj
			)
		)
		gRsUlog.ProfileEnd context:unlinkedCollMsg
		popPrompt()
	)
	

	if not gRsULog.Validate() and stopForErrors then 
 		return false
	gRsUlog.ProfileEnd context:sceneSetupMsg
	
	local testObjs = #()
	local testObjsCrit = #()
	local propMapObjs = #{}
	local testMiloObjs = #()
	local allTestObjects = #()
		
	-- Top-level RsMapContainer loop.

	local toplvlloopMsg = "Top-level RsMapContainer Loop"
	gRsUlog.ProfileStart toplvlloopMsg

	

	for map in maps while not RsMapExportCancelled do
	(
		local perMapMsg = ("map name: " + map.name)
		gRsUlog.ProfileStart perMapMsg


		pushPrompt ("Checking map: " + (if (map == undefined) or (map.name == undefined) then "undefined" else map.name))
		
		RsMapSetupGlobals map contWarning:false
	
		if not CheckSceneForLightIDProbs map:map then
			return false
		
		-- Check for containers within containers
		local childContainerObjects = RsFilterContainerObjectsRecursive map.objects
		if( childContainerObjects.count > 0 ) then
		(
			for childContainerObject in childContainerObjects do
			(
				gRsULog.LogError (map.name + " contains a child container named " + childContainerObject.name + ".  This isn't supported.") context:(childContainerObject)
			)
			
			return false
		)

		-- Don't run content-reading bits for outsourcers
		if not gRsIsOutSource do 
		(
			if (map.name != undefined) do 
			(
				if(map.is_propgroup() == true) then
				(		
					if(matchpattern map.name pattern:"*_props" == false) do
					(
						gRsULog.LogError (map.name + " is a propgroup but doesn't contain _props in it's name") context:(map.objects[1])
					)
				)		
				else if(map.is_container() == true) do
				(
					if ( map.cont.modifiers.count > 0 ) do
					(
						gRsULog.LogError (map.name + " is a container but has modifiers on it") context:(map.cont)
					)		
	
				)
			)
		)

	
		-- Check for geometry repeats
		if checkGeometryRepeats and (not RsMapExportCancelled) and (undefined!=gRsULog) and (not gRsULog.HasErrors()) do 
		(
			local checkGeomRepeatMsg = "RsMapCheckGeometryRepeats"
			gRsUlog.ProfileStart checkGeomRepeatMsg
			
			RsMapCheckGeometryRepeats map.objects

			gRsUlog.ProfileEnd context:checkGeomRepeatMsg
		)
		


		-- Check for duplicate collision
		if checkGeometryRepeats and (not RsMapExportCancelled) and (undefined!=gRsUlog) and (not gRsULog.HasErrors()) do
		(
			local checkCollisionDupeMsg = "Checking for duplicate collision"
			gRsUlog.ProfileStart checkCollisionDupeMsg
			RsCheckDuplicateCollision map.objects
			gRsUlog.ProfileEnd context:checkCollisionDupeMsg
		)


		if (not RsMapExportCancelled) then(
			local modsMsg = "Disallow Modifiers"
			gRsUlog.ProfileStart modsMsg
		
			local mcancel = false
			for o in map.objects do(
				if(classof o == Editable_poly) or (classof o == PolyMeshObject) then (
					mcancel = (RsDisallowModifiers o mods:Edit_Poly)
				)
				else if(classof o == Editable_mesh) then 
				(
					mcancel = (RsDisallowModifiers o mods:Edit_Mesh)
				)
 				if(mcancel == true) then (
 					RsMapExportCancelled = true
 				)
			)
			gRsUlog.ProfileEnd context:modsMsg
		)

		if (not RsMapExportCancelled) then(
			local checkTreShaderFaceMsg = "RsCheckTreeShaderFaceNormals"
			gRsUlog.ProfileStart checkTreShaderFaceMsg
			RsCheckTreeShaderFaceNormals map.objects
			gRsUlog.ProfileEnd context:checkTreShaderFaceMsg
		)
		local invalidCollisionNameChars = " \/:*?\"<>|\t#"
		
		


		local collisionsMsg = "Collision check loop"
		gRsUlog.ProfileStart collisionsMsg
		
		-- check collision nodes
		local existingCollisionObjectNames = #()
		local collisionObjects = FilterCollisionObjectsRecursive map.objects
		
		for collisionObject in collisionObjects do
		(
			--Check for collision with duplicate names

			collisionObjectNameLower = tolower collisionObject.Name
			-- The extra X's show up invalid characters at start/end of string:
			splitName = filterstring ("X" + collisionObjectNameLower + "X") invalidCollisionNameChars

			if (splitName.count > 1) do 
			(
				msg = ("Collision object '" + collisionObjectNameLower + "' contains invalid characters in its name (" + invalidCollisionNameChars + ")")
				gRsULog.LogError msg context:collisionObject
			)
			
			if (finditem existingCollisionObjectNames collisionObjectNameLower) != 0 then
			(
				collisionObject.name = uniqueName (collisionObjectNameLower + "_")
			)
			else
			(
				append existingCollisionObjectNames collisionObjectNameLower
			)
		)
		gRsUlog.ProfileEnd context:collisionsMsg



		if not RsMapExportCancelled do 
		(
			local dlcChecksMsg = "DLC Checks"
			gRsUlog.ProfileStart dlcChecksMsg
			local mapModels = #()
			RsGetMapObjects map.objects mapModels
			
			isDLC = RsIsDLCProj()

			if isDLC then(
				
				local nonDLCObjects = #() 
				for o in mapModels do (
					if ((GetAttrClass o == "Gta Object") and ( getattr o idxNewDLC == false )) then(
						append nonDLCObjects o
					)

					if ((GetAttrClass o == "Gta MILO") and ( getattr o idxMiloNewDLC == false )) then(
						append nonDLCObjects o
					)				
				)
				for ob in nonDLCObjects do (gRsUlog.LogWarning "DLC project found but the object has no DLC Flags. It WILL NOT be included in the export if you continue." context:ob)

			)
			gRsUlog.ProfileEnd context:dlcChecksMsg

			local slodTxdMsg = "SuperLod Txds"
			gRsUlog.ProfileStart slodTxdMsg
			
			RsSuperLodTxds = #()
			if not gRsULog.HasErrors() do
			(
				local idxTXD = getattrindex "Gta Object" "TXD"
				local valTXD

				for obj in mapModels where (RsIsSuperLOD obj) do 
				(
					valTXD = getattr obj idxTXD

					if finditem RsSuperLodTxds valTXD == 0 do 
					(
						append RsSuperLodTxds valTXD
					)
				)
			)
			
			gRsUlog.ProfileEnd context:slodTxdMsg

			local miloObjsMsg = "Milo/Critical Objects - Setup"
			gRsUlog.ProfileStart miloObjsMsg
			
			-- Add all MILO sub-objects:
			local mapMiloObjs = for obj in map.objects where (isKindOf obj Gta_MILO) collect obj
			local startMiloChildNum = mapMiloObjs.count + 1
			local objNum = 0
			while (objNum < mapMiloObjs.count) do 
			(
				objNum += 1

				for childObj in mapMiloObjs[objNum].children do 
				(
					append mapMiloObjs childObj
				)
			)
			local mapMiloChilds = for n = startMiloChildNum to mapMiloObjs.count collect (mapMiloObjs[n])
			
			local critObjsStart = testObjsCrit.count + 1
			
			-- Add map's objects to scene's test-list:
			join testObjs map.objects
			join testObjsCrit map.objects
			join testMiloObjs mapMiloChilds
			
			-- Add collision-children to critical-error test-list:
			for obj in map.objects do 
			(
				join testObjsCrit (for childObj in obj.children where (getattrclass childObj == "Gta Collision") collect childObj)
			)
			
			-- Flag objects for maps used to export props:
			if (RsMapType == #prop) do 
			(
				propMapObjs = propMapObjs + #{critObjsStart..testObjsCrit.count}
			)

			gRsUlog.ProfileEnd context:miloObjsMsg
		)


		
		if not gRsULog.Validate() and stopForErrors then
		(
			gRsUlog.ProfileEnd context:perMapMsg	
			gRsUlog.ProfileEnd context:toplvlloopMsg
			return false
		)
		else
		(
			local mapName = if (map == undefined) then "undefined" else map.name
			
		)
		
		if map.is_container() then
			join allTestObjects map.cont.children
		else
			allTestObjects = rootNode.children
	
		gRsUlog.ProfileEnd context:perMapMsg	
		popPrompt()
	)
	
	gRsUlog.ProfileEnd context:toplvlloopMsg

	if not RsMapExportCancelled and not gRsULog.HasErrors() do 
	(
		local sceneSetupPostChecksMsg = "Max Scene Setup Post Checks"
		gRsUlog.ProfileStart sceneSetupPostChecksMsg
		

		gRsULog.Init "Max Scene Setup Post Checks" forceLogFile:globalMapLog
		progressStart "testing map objects"
		
		local totalCount = testObjsCrit.count + testMiloObjs.count
		
		local currentItem = 0

		local testCritObjectsMsg = "Critical Objects - Test"
		gRsUlog.ProfileStart testCritObjectsMsg
		for obj in testObjsCrit while (RsMapProgress (currentItem += 1) totalCount) do 
		(
			RsCheckMapObjectAllForCritical obj isPropMap:(propMapObjs[currentItem]) maps:maps
		)
		gRsUlog.ProfileEnd context:testCritObjectsMsg
		
		progressEnd()
		
		progressStart "testing milo objects"
		
		local testMiloObjectsMsg = ("Milo Objects - Test")
		gRsUlog.ProfileStart testMiloObjectsMsg
		for obj in testMiloObjs while (RsMapProgress (currentItem += 1) totalCount) do 
		(
			RsCheckMapObjectAllForCritical obj isMilo:true maps:maps

			-- Objects not included below?!??!-----
			RsCheckMapObjectAll obj
			RsCheckMapObjectAllRec obj
			---------------------------------------
		)
		gRsUlog.ProfileEnd context:testMiloObjectsMsg
		progressEnd()
		gRsUlog.ProfileEnd context:sceneSetupPostChecksMsg
	)
	
	local allObjectsTestMsg = ("Checking all objects, count: " + (allTestObjects.count as string))
	gRsUlog.ProfileStart allObjectsTestMsg
	-- GD: Changing these tests (back?) torun over all objects including ones not in the maps export object list.
	for obj in allTestObjects do
	(
		RsCheckMapObjectAll obj
		RsCheckMapObjectAllRec obj
	)
	gRsUlog.ProfileEnd context:allObjectsTestMsg
	RsSetupSelSets()
	
	-- Display errors and warnings.
	if RsMapExportCancelled then False else 
 	(
		local RsReturnedOK = gRsULog.ValidateJustErrors()
		return RsReturnedOK
	)
)

--------------------------------------------------------------
-- Checks a given object and updates Map globals.  Moved to 
-- this separate function so that recursion can be done if a
-- MILO object is found
--------------------------------------------------------------
fn RsCheckMapObject obj = 
(
		-- Check object type
		if (isInternalRef obj) then 
		(
			RsMapHasIRef = true
		)
	
		if isRefObj obj then 
		(
			RsMapHasXRef = true
		)

		if getattrclass obj == "Gta Object" then 
		(
			RsMapHasGeom = true
		)
		
		if getattrclass obj == "Gta Collision" then 
		(
			RsMapHasBounds = true
		)
		
		if getattrclass obj == "Gta Object" and getattr obj idxHasAnim then 
		(
			RsMapHasAnim = true
		)
		
		if getattrclass obj == "Gta Object" and getattr obj idxHasUvAnim then 
		(
			RsMapHasAnim = true
		)
)
--------------------------------------------------------------
-- Checks and reports on the contents of the given group of objects.
-- AJM: NOTE!  If calling this, make sure it's after RsPreExport
-- as RsPreExport resets all globals.
--------------------------------------------------------------
fn RsCheckMapContents selset = (

	idxHasAnim = getattrindex "Gta Object" "Has Anim"
	idxHasUvAnim = getattrindex "Gta Object" "Has UvAnim"
	
	-- Group of objects to check
	mapobjs = #()
	mapobjs = mapobjs + selset
	
	if mapobjs.count == 0 then return false
	
	-- Iterate through the objects
	for obj in mapobjs do (
	
		if ( classof obj != Gta_MILO ) then 
		(
			RsCheckMapObject obj
		)
		else
		(
			-- If a MILO, get all children and check each child
			miloObjs = RsHierarchy_AllRootChildren obj
			for mObj in miloObjs do 
			(
				RsCheckMapObject mObj			
			)
		)
	)
	
	--format "------------------- MAP CONTENT GLOBALS\n"
	--format "RsMapHasIRef = %\n" RsMapHasIRef
	--format "RsMapHasXRef = %\n" RsMapHasXRef
	--format "RsMapHasGeom = %\n" RsMapHasGeom
	--format "RsMapHasBounds = %\n" RsMapHasBounds
	--format "------------------------------------------------------------\n"
		
	return true
)
