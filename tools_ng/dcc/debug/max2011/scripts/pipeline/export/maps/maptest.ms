-- Rockstar Map Test
-- Rockstar North
-- 20/4/2005
-- by Greg Smith

-- check that a map is valid for export

filein "pipeline/util/UtilityFunc.ms"
filein "rockstar/export/mapbounds.ms"
filein "pipeline/export/maps/objects.ms"
filein "pipeline/util/cloth.ms"
filein "pipeline/util/file.ms"

-----------------------------------------------------------------------------
-- Global Initialisation
-----------------------------------------------------------------------------
RsMapCritErrorList = #()
RsMapErrorList = #()
RsMapWarningList = #()

struct mapobjerror ( object, errmsg )
struct modifierobjmap ( obj, modifiers )

RsErrorSetTxdNoName = #()
RsErrorSetTxdChangeMe = #()
RsErrorSetTxdSameAsSuper = #()
RsErrorSetInstanceNon = #()
RsErrorSetSpaceInName = #()
RsErrorSetNoName = #()
RsErrorSetMoreFacesThan = #()
RsErrorSetNoFaces = #()
RsErrorSetMiloWithNoChildren = #()
RsErrorSetMiloWithChildCollision = #()
RsErrorSetMiloPortalError = #()
RsErrorSetMiloNoExits = #()
RsErrorSetXrefWithNoObject = #()
RsErrorSetHasScaling = #()
RsErrorSetTooManyCollFaces = #()
RsErrorZeroCollFaces = #()
RsErrorSetNameTooManyChars = #()
RsErrorSetMoreThanOneGlass = #()
RsDuplicateObjects = #()
RsObjectsWithModifiers = #()

RsSuperLodTxds = #()

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsIsInside pnt minBnd maxBnd = (

	retval = true

	if pnt.x < (minBnd.x - 50.0) then retval = false
	if pnt.y < (minBnd.y - 50.0) then retval = false
--	if pnt.z < minBnd.z then retval = false
	
	if pnt.x > (maxBnd.x + 50.0) then retval = false
	if pnt.y > (maxBnd.y + 50.0) then retval = false
--	if pnt.z > maxBnd.z then retval = false
	
	retval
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

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsCheckParentLodDistances obj = (

	if obj == undefined then return true

	parentobj = getlodattrparent obj
	
	if parentobj == undefined then return true
	
	valLodDistanceA = RsGetObjLodDistance obj
	valLodDistanceB = RsGetObjLodDistance parentobj
	
	if valLodDistanceA > valLodDistanceB then return false
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsCheckLodDistances obj parentdist = (

	if obj == undefined then return true

	if getattrclass obj != "Gta Object" then return true
	
	valLodDistance = RsGetObjLodDistance obj
			
	if parentdist != undefined then (
		
		if parentdist < valLodDistance then (

			print "FOUND!"
			print obj.name
		
			return false
		)
	)
	
	objList = RsGetLODChildren obj
	
	for childobj in objList do (
	
		if RsCheckLodDistances childobj valLodDistance == false then (
		
			return false
		)
	)
	
	return true
)

fn RsIsObjectEditablePoly obj = (

	retval = false
	
	if classof obj == Editable_Poly then (
	
		retval = true
	) else (
	
		for childobj in obj.children do (
		
			if reval == false then (
		
				reval = RsCheckObjectNotEditablePoly obj
			)
		)
	)
	
	retval
)

fn RsHasChildMesh obj = (

	for childobj in obj.children do (
	
		if classof childobj != GtaProcObj then (
	
			if canconvertto childobj Editable_Mesh then (

				return true
			)
		)
		
		if RsHasChildMesh childobj == true then return true
	)
	
	return false
)

fn RsCheckObjectSmashable model = (

	idxCollType = getattrindex "Gta Collision" "Coll Type"
	idxDynamic = getattrindex "Gta Object" "Is Dynamic"
	idxAttribute = getattrindex "Gta Object" "Attribute"
	
	isSmashableOld = false
	foundRexBound = false
	glassCount = 0
	retval = false

	if getattr model idxAttribute == 2 then (

		if RsDoesObjUseGlassShader model and (getattr model idxDynamic == true) then (

			for obj in model.children do (

				if getattrclass obj == "Gta Collision" then (

					hasOther = false
					hasGlass = false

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

										if colName == "GLASS_WEAK" or colName == "GLASS_MEDIUM" or colName == "GLASS_STRONG" then ( 

											hasGlass = true		
										) else (

											hasOther = true
										)
									)
								)
							)				
						) else if classof obj.material == RexBoundMtl then (

							colName = RexGetCollisionName obj.material

							if colName == "GLASS_WEAK" or colName == "GLASS_MEDIUM" or colName == "GLASS_STRONG" then ( 

								hasGlass = true		
							) else (

								hasOther = true
							)						
						)
					)

					if foundRexBound then (

						if hasGlass then (

							if hasOther then (

								critError = mapobjerror obj (obj.name + " has collision with glass and other collision type. please seperate out")
								append RsMapCritErrorList critError						
								retval = true
							) else (

								glassCount = glassCount + 1							
							)
						)
					) else if getattr obj idxCollType == "GLASS_WEAK" or getattr obj idxCollType == "GLASS_MEDIUM" or getattr obj idxCollType == "GLASS_STRONG" then (

						glassCount = glassCount + 1
					)
				)
			)
		)	

		if retval == false and glassCount > 1 then (

			critError = mapobjerror obj (obj.name + " has more than one glass collision mesh")
			append RsMapCritErrorList critError						
			retval = true	
		)
	)
	
	retval
)

--------------------------------------------------------------
-- checks a single map object for validity, used for all object
-- on every export in order to check collision etc.
--------------------------------------------------------------
fn RsCheckMapObjectAllForCritical obj ismilo:false = (
	
	local finished = false

	if isDeleted obj then return false
	
	-- Recurse through containers
	if ( Container == classof obj ) then
	(
		for o in obj.children do
			RsCheckMapObjectAllForCritical o
	)
	
	-- LPXO: Check the mesh doesnt have rexBoundMtl applied
	-- We *could* allow this and assume the default material but 
	-- it is worth artists knowing about this.  We can change it if
	-- it becomes an issue
	if ( "Gta Object" == GetAttrClass obj ) then
	(
		if ( RexBoundMtl == classof obj.mat ) then
		(
			critError = mapobjerror obj (obj.name + " has a RexBoundMtl applied.  Replace with a Rage material")
			append RsMapCritErrorList critError
			finished = true
		)
		else if ( Multimaterial == classof obj.material ) then
		(
			for subMat in obj.material.materialList do
			(
				if ( RexBoundMtl == classof subMat ) then
				(
					critError = mapobjerror obj (obj.name + " has a RexBoundMtl applied.  Replace with a Rage material")
					append RsMapCritErrorList critError
					finished = true
				)
			)
		)
		
		-- DHM: add check for "LOD For Containers" attribute being old
		-- default "0" rather than the empty string.  No need.
		-- This is nasty and should be removed at some point soon.
		idxLODForContainers = ( GetAttrIndex "Gta Object" "LOD For Containers" )
		if ( "0" == ( GetAttr obj idxLODForContainers ) ) then
		(
			-- Set updated default.
			SetAttr obj idxLODForContainers ""
		)
		
		-- DHM: add Cloth material test.  Ensure that if its marked as cloth 
		-- the material is not marked as "Two Sided".
		if ( RsCloth.IsCloth obj ) then
		(
			if ( Rage_Shader == classof obj.mat ) then
			(
					if ( RstGetIsTwoSided obj.mat ) then
					(
						critError = mapobjerror obj (obj.name + " has a two-sided material (" + obj.mat.name + ") but is flagged as cloth.")
						append RsMapCritErrorList critError
						finished = true
					)
			)
			else if ( Multimaterial == classof obj.mat ) then
			(
				for subMat in obj.material.materialList do
				(
					if ( Rage_Shader == classof subMat ) then
					(
					
						if ( RstGetIsTwoSided subMat ) then
						(
							critError = mapobjerror obj (obj.name + " has a two-sided material (" + subMat.name + ") but is flagged as cloth.")
							append RsMapCritErrorList critError
							finished = true
						)
					)
				)
			)
		)
		if getattr obj idxHasAnim then (
			
			if RsIsObjectAnimated obj then (
				rootbone = rexGetSkinRootBone obj
								
				savesel = #()
				RsGetBoneList rootbone savesel
				if savesel.count > 128 then (
					critError = mapobjerror obj (obj.name + " is animated and has more than 128 bones.")
					append RsMapCritErrorList critError
					finished = true			
				)
			)
		)

	)
	
	if getattrclass obj == "GtaGarageArea" then (
	
		idxGarageName = getattrindex "GtaGarageArea" "Name"
		
		if (getattr obj idxGarageName).count > 7 then (
		
			critError = mapobjerror obj (obj.name + " is a garage with name over 7 chars")
			append RsMapCritErrorList critError
			finished = true											
		)
	)
	
	if getattrclass obj == "Gta CarGen" then (
		idxNetwork = getattrindex "Gta CarGen" "Network"
		idxSinglePlayer = getattrindex "Gta CarGen" "Single Player"
		
		if (getattr obj idxNetwork != true and getattr obj idxSinglePlayer != true) then (
			critError = mapobjerror obj ("Car Generator object " + obj.name + " has neither Network nor Single Player flagged in it's attributes.  At least one must be flagged")
			append RsMapCritErrorList critError
			finished = true
		)
	)
	
	if finished == false and classof obj == Gta_MILO then (

		hasPortals = false
		foundOnePortalExit = false
	
		if obj.children.count == 0 then (
		
			critError = mapobjerror obj (obj.name + " milo has no children")
			append RsMapCritErrorList critError
			append RsErrorSetMiloWithNoChildren obj
			finished = true
		)
		
		if finished == false and RsCheckLodDistances obj undefined == false then (
					
			critError = mapobjerror obj (obj.name + " has inconsistent lod hierarchy, check distances")
			append RsMapCritErrorList critError
			finished = true												
		)
	
		if finished == false then (
					
			pcount = getcollpolycount obj

			if pcount >= 16 * 1024 then (

				critError = mapobjerror obj (obj.name + " is a milo with too many collision polys (16k)")
				append RsMapWarningList critError
				finished = true															
			) else if pcount >= 64 * 1024 then (
	
				critError = mapobjerror obj (obj.name + " is a milo with too many collision polys (64k)")
				append RsMapCritErrorList critError
				finished = true												
			)
		)	
	
		for childobj in obj.children do (
			
			attrClass = getattrclass childobj
			
			if attrClass == "Gta Collision" then (
			
				critError = mapobjerror obj (obj.name + " milo has child collision")
				append RsMapCritErrorList critError
				append RsErrorSetMiloWithChildCollision obj
				finished = true			
			) 
			else if classof childobj == GtaMloPortal then (
				for portalObj in childobj.PortalObjects do (
					if portalObj != undefined then (
						if classof portalObj.parent != Gta_MILO then (
							critError = mapobjerror portalObj (portalObj.name + " is a portal object that is not parented to the milo helper.  Is it in a room?")
							append RsMapCritErrorList critError
							append RsErrorSetMiloPortalError obj
							finished = true	
						)
					)
				)
				
				if childobj.LinkFirst != undefined then (
					
					if childobj.LinkFirst.Parent != childobj.Parent then (
						critError = mapobjerror childobj (childobj.LinkFirst.name + " is a room that is is parented to one milo but is linked to a portal that exists in another milo.  My name 'a Borat")
						append RsMapCritErrorList critError
						append RsErrorSetMiloPortalError obj
						finished = true				
					)
				)
				if childobj.LinkSecond != undefined then (
					
					if childobj.LinkSecond.Parent != childobj.Parent then (
						critError = mapobjerror childobj (childobj.LinkSecond.name + " is a room that is is parented to one milo but is linked to a portal that exists in another milo.  My name 'a Borat")
						append RsMapCritErrorList critError
						append RsErrorSetMiloPortalError obj
						finished = true				
					)
				)
				
				if childobj.LinkFirst == childobj.LinkSecond then (
				
					critError = mapobjerror childobj (childobj.name + " portal is linked to the same rooms")
					append RsMapCritErrorList critError
					append RsErrorSetMiloPortalError obj
					finished = true						
				)		
		
				hasPortals = true
				
				if childobj.linkfirst != undefined or childobj.linksecond != undefined then (
				
					foundOnePortalExit = true
				)
				
			)
			else (
			
				RsCheckMapObjectAllForCritical childobj ismilo:true
			)
		)
		
		if finished == false and hasPortals == true and foundOnePortalExit == false then (
		
			critError = mapobjerror obj ("milo " + obj.name + " doesnt have any exits")
			append RsMapCritErrorList critError
			append RsErrorSetMiloNoExits obj
			finished = true				
		)
	)	
	
	if finished == false then (
	
		testobj = obj
		finished = false

		levelcount = 0

		path = ""

		while testobj != undefined do (

			path = testobj.name + ":" + path

			testobj = getlodattrparent testobj
			levelcount = levelcount + 1
		)

		if levelcount > 3 then (

			critError = mapobjerror obj (path + " has more than 3 lod levels")
			append RsMapCritErrorList critError
			finished = true								
		)
	)
	
	if finished == false and getattrclass obj == "Gta Object" then (

		if RsCheckParentLodDistances obj == false then (

			critError = mapobjerror obj (obj.name + " has inconsistent lod hierarchy, check lod distances")
			append RsMapCritErrorList critError
			finished = true												
		)
	)
	
	if classof obj == XRefObject then return false
	
	if classof obj == InternalRef then (
		
		srcObj = ixref_gettarget obj
		
		if srcObj == undefined then (
		
			critError = mapobjerror obj (obj.name + " is an internal ref not pointing to an object")
			append RsMapCritErrorList critError
			finished = true			
		)
	
		return false 
	)

	if finished == false and getattrclass obj == "Gta Collision" then (

		if 	(obj.scale.x < 0.9999) or (obj.scale.x > 1.0001) or
			(obj.scale.y < 0.9999) or (obj.scale.y > 1.0001) or 
			(obj.scale.z < 0.9999) or (obj.scale.z > 1.0001) then (
		
			critError = mapobjerror obj (obj.name + " has scaling")
			append RsMapCritErrorList critError
			append RsErrorSetHasScaling obj
			finished = true							
		)				
		
		if finished == false and ismilo == false then (
		
			if RsDoesCollMatHaveRooms obj then (
			
				critError = mapobjerror obj (obj.name + " is non milo collision with milo room set")
				append RsMapCritErrorList critError
				finished = true
			)
		)	
	)

	if finished == false and classof obj == GtaMloRoom then (
		if obj.parent == undefined then (
			critError = mapobjerror obj (obj.name + " is a milo room without a parent.")
			append RsMapCritErrorList critError
			finished = true
		)
	)

	if finished == false and getattrclass obj == "Gta Object" then (

		if finished == false and ismilo == true then (
			
			if RsDoesObjHaveCollRooms obj and RsMiloObjectNeedsOwnCollision obj then (
			
				critError = mapobjerror obj (obj.name + " has milo rooms set, but has unique collision")
				append RsMapCritErrorList critError
				finished = true
			)
		)		

		-- Check TXD name is within 20 character limit.
		if finished == false then (
			
			local idxTXD = ( GetAttrIndex "Gta Object" "TXD" )
			local txdname = ( GetAttr obj idxTXD )
			
			if ( txdname.count > 20 ) then
			(
				critError = mapobjerror obj (obj.name + " has TXD " + txdname + " that is over 20 characters long" )
				append RsMapCritErrorList critError
				finished = true
			)
		)

		-- Check mesh Skin modifiers have bones defined.
		-- rexExport crashes otherwise.
		if finished == false and obj.modifiers.count > 0 then (
		
			local skinMod = ( obj.modifiers[1] )
			if ( ( Skin == ( classof skinMod ) ) and ( 0 == skinOps.getNumberBones skinMod ) ) then 
			(
				critError = mapobjerror obj ( obj.name + " has skin modifier but no bones defined." )
				append RsMapCritErrorList critError			
				finished = true		
			)
		)

		idxIsDynamic = getattrindex "Gta Object" "Is Dynamic"
		valIsDynamic = getattr obj idxIsDynamic 
		idxDontExport = getattrindex "Gta Object" "Dont Export"
		valDontExport = getattr obj idxDontExport

		idxAllowLod = getattrindex "Gta Object" "Allow Any Lod Distance"
		valAllowLod = getattr obj idxAllowLod

		if finished == false and valIsDynamic == false then (

			for childobj in obj.children do (

				if finished == false and getattrclass childobj == "Gta Collision" then (

					if classof childobj == Col_Sphere then (
					
						critError = mapobjerror obj (obj.name + " isn't dynamic but has sphere collision")
						append RsMapCritErrorList critError			
						finished = true							
					)
				)
			)
		)

		if valDontExport == true then finished = true
		
		if finished == false then (

			slotlist = #()
			objnamelist = #()
			texmapnamelist = #()

			RsGetEmptyTexMaps obj obj.material slotlist objnamelist texmapnamelist

			if slotlist.count > 0 then (

				for i = 1 to slotlist.count do (

					critError = mapobjerror obj (obj.name + " has empty texture in slot " + (slotlist[i] as string) + " (" + texmapnamelist[i] + ")")
					append RsMapCritErrorList critError			
					finished = true				
				)
			)
		)

		if finished == false then (
		
			texmaplist = #()
			maxsizelist = #()
			isbumplist = #()
			RsGetTexMapsFromObjNoStrip obj texmaplist maxsizelist isbumplist
			
			for texmap in texmaplist do (
				
				-- Check for invalid characters
				texFile = RsRemovePathAndExtension texmap
				invalidChars = "&.{} []"
				splitName = filterstring texFile invalidChars
				
				if splitName[1] != texFile then (
				
					critError = mapobjerror obj (obj.name + " has texture map (" + texFile + ") with disallowed char or spaces: " + invalidChars)
					append RsMapCritErrorList critError			
					finished = true
				)
				
				-- Check for invalid dimensions
				if RsFileExist texmap then (
					valid = true
					b = openBitmap texmap
					if ( ( bit.and b.width (b.width - 1) ) != 0 ) then valid = false
					if ( ( bit.and b.height (b.height - 1) ) != 0 ) then valid = false
					
					if not valid then (
						critError = mapobjerror obj (obj.name + " has texture map (" + texmap + ") with invalid dimensions:" + " ( " + (b.width as string) + "x" + (b.height as string) + " )" )
						append RsMapCritErrorList critError			
						finished = true
					)
				)
			)
		)

		if finished == false then (
		
			valLodDistance = RsGetObjLodDistance obj
			
			if valLodDistance > 300.0 and valIsDynamic == false and valAllowLod == false then (
			
				hasCollision = false
			
				for childobj in obj.children do (
				
					if getattrclass childobj == "Gta Collision" then (
					
						hasCollision = true
						exit
					)
				)
				
				if hasCollision then (
				
					critError = mapobjerror obj (obj.name + " is building with lod distance over 300 and collision")
					append RsMapCritErrorList critError			
					finished = true
				)
			)
		)

		if finished == false then (

			finished = RsCheckObjectSmashable obj
		)

		idxFrag = getattrindex "Gta Object" "Is Fragment"
		idxDynamic = getattrindex "Gta Object" "Is Dynamic"
		valFrag = getattr obj idxFrag 
		valDynamic = getattr obj idxDynamic
		
		if finished == false and valFrag == false and valDynamic == false and RsIsObjectAnimated obj == false then (
		
			if RsHasChildMesh obj then (
			
				critError = mapobjerror obj (obj.name + " isn't a fragment, dynamic or animated but has sub-meshes")
				append RsMapCritErrorList critError
				finished = true											
			)
		)

		idxIPLGroup = getattrindex "Gta Object" "IPL Group"
		valIPLGroup = getattr obj idxIPLGroup
		
		if finished == false then (
		
			if valIPLGroup == "undefined" then (
		
				valBounds = obj.max - obj.min

				if valBounds.x > 3000.0 or valBounds.y > 3000.0 or valBounds.z > 3000.0 then (

					critError = mapobjerror obj (obj.name + " isnt in an ipl group and is over 3000.0 in size")
					append RsMapCritErrorList critError
					finished = true				
				)
			) else (
			
				parentobj = getlodattrparent obj
				
				if parentobj != undefined then (
				
					critError = mapobjerror obj (obj.name + " has a lod parent and as in an ipl group")
					append RsMapCritErrorList critError
					finished = true									
				)
			)
		)

		idxFragProxy = getattrindex "Gta Object" "Is FragProxy"
		valFragProxy = getattr obj idxFragProxy
		
		if valFragProxy == true then return false

		idxAnimProxy = getattrindex "Gta Object" "Is AnimProxy"
		isAnimProxy = getattr obj idxAnimProxy
		
		if isAnimProxy == true then return false
		
		idxTxd = getattrindex "Gta Object" "TXD"
		valTxd = getattr obj idxTxd

		if valTxd == "" then (
		
			critError = mapobjerror obj (obj.name + " has a txd with no name")
			append RsMapCritErrorList critError
			append RsErrorSetTxdNoName obj
			finished = true
		)
		
		retlist = getnodebyname obj.name exact:true all:true
		gtaobjectcount = 0
		
		for retobj in retlist do (
		
			if getattrclass retobj == "Gta Object" then (
			
				if getattr retobj idxDontExport == false then (
				
					gtaobjectcount = gtaobjectcount + 1	
				)
			)
		)
		
		
		if finished == false and gtaobjectcount > 1 then (
		
			critError = mapobjerror obj ("There is more than one object with the name " + obj.name)
			append RsMapCritErrorList critError
			finished = true														
		)
		
		if finished == false and valTxd == "CHANGEME" then (
		
			critError = mapobjerror obj (obj.name + " has a txd called CHANGEME")
			append RsMapCritErrorList critError
			append RsErrorSetTxdChangeMe obj
			finished = true
		)	
		
		if finished == false and RsIsSuperLOD obj then (

			if getattr obj (getattrindex "Gta Object" "Superlod with Alpha") == false then (

				if valDrawLast == true then (

					critError = mapobjerror obj (obj.name + " can't set draw last on a super lod object")
					append RsMapErrorList critError
					finished = true																									
				)

				if finished == false then (

					if RsCheckIsAlphad obj then (

						critError = mapobjerror obj (obj.name + " is a super lod object but is alpha'd")
						append RsMapErrorList critError
						finished = true
					)
				)
			)
		)
		
		invalidChars = ",-! &.[]"
		splitName = filterstring valTxd invalidChars
		
		if finished == false and splitName.count > 1 then (
		
			critError = mapobjerror obj (obj.name + "'s txd contains invalid characters or spaces (" + invalidChars + ")")
			append RsMapCritErrorList critError
			finished = true							
		)
		
		if finished == false and RsDoesObjUseInstanceShader obj then (
		
			if RsDoesObjUseInstanceShaderOnly obj == false then (
			
				critError = mapobjerror obj (obj.name + " has instance and non instance shaders")
				append RsMapCritErrorList critError
				append RsErrorSetInstanceNon obj
				finished = true				
			)
		)		
				
		

		checkNameList = #("Object","Box","Sphere","Shape","Text","Loft","Cylinder","Plane","Standing","Line")

		for checkName in checkNameList do (

			if finished == false and (findstring obj.name checkName) == 1 then (

				critError = mapobjerror obj (obj.name + "'s name can't begin " + checkName)
				append RsMapCritErrorList critError
				finished = true					
			)
		)

		invalidChars = ",!#&."
		splitName = filterstring obj.name invalidChars

		if finished == false and splitName.count > 1 then (

			critError = mapobjerror obj (obj.name + " contains invalid characters (" + invalidChars + ")")
			append RsMapCritErrorList critError
			finished = true							
		)
		
		if finished == false and RsContainsSpaces obj.name then (

			critError = mapobjerror obj (obj.name + " has spaces in its name")
			append RsMapCritErrorList critError
			append RsErrorSetSpaceInName obj
			finished = true							
		)

		if finished == false and obj.name == "" then (

			critError = mapobjerror obj ("there is an object with no name in the scene")
			append RsMapCritErrorList critError
			append RsErrorSetNoName obj
			finished = true										
		)
	)

	if finished == false and getattrclass obj == "GtaGarageArea" and classof obj == BoxGizmo then (
	
		val = obj.rotation as eulerangles
		
		if val.x != 0 or val.y != 0 then (
		
			critError = mapobjerror obj (obj.name + " garage area has rotation in x or y")
			append RsMapCritErrorList critError
			finished = true								
		)
	)

	if finished == false and classof obj == XRefObject then (
	
		if obj.objectName == "" then (
		
			critError = mapobjerror obj (obj.name + " is xref without an object name linked")
			append RsErrorSetXrefWithNoObject obj
			append RsMapCritErrorList critError
			finished = true
		)
	)

	if finished == false and (classof obj == Editable_Mesh or classof obj == Editable_Poly) then (

		if isproperty obj "pos" == false then (
		
			finished = true
		)

		if finished == false and (RsIsInside obj.pos obj.min obj.max) == false then (
		
			critError = mapobjerror obj (obj.name + " has pivot outside bounding box")
			append RsMapErrorList critError
		)
	
		if finished == false and ((obj.scale.x < 0.9999) or (obj.scale.x > 1.0001) or
			(obj.scale.y < 0.9999) or (obj.scale.y > 1.0001) or 
			(obj.scale.z < 0.9999) or (obj.scale.z > 1.0001)) then (
		
			critError = mapobjerror obj (obj.name + " has scaling")
			append RsMapCritErrorList critError
			append RsErrorSetHasScaling obj
			finished = true							
		)
	
		if finished == false and getnumverts obj > (64 * 1024) then (
		
			critError = mapobjerror obj (obj.name + " has over 64k verts")
			append RsMapCritErrorList critError
			finished = true						
		)
	
		if finished == false and getnumfaces obj == 0 then (
				
			critError = mapobjerror obj (obj.name + " has zero polys")
			append RsMapCritErrorList critError
			finished = true										
		)
			
		if finished == false and obj.name.count > 20 then (
		
			-- DHM 2010/07/09
			-- GTA5 Bug #6548 - frags were getting picked up here.
			if ( undefined == findString obj.name "_frag_" ) then
			(
				critError = mapobjerror obj (obj.name + " is over 20 characters long")
				append RsMapCritErrorList critError
				append RsErrorSetNameTooManyChars obj
				finished = true
			)
		)
		
		idxCollType = getattrindex "Gta Collision" "Coll Type"
		numGlass = 0
		hasCollision = false
		
		for childobj in obj.children do (
		
			if finished == false and getattrclass childobj == "Gta Collision" then (
		
				collMeshFaces = GetCollPolyCount childobj
				
				if collMeshFaces == 0 then (
		
					critError = mapobjerror childobj (childobj.name + " has 0 collision faces")
					append RsMapCritErrorList critError
					append RsErrorZeroCollFaces childobj
					finished = true
				)
				
				if childobj.children.count > 0 then (
		
					critError = mapobjerror childobj (childobj.name + " has children")
					append RsMapCritErrorList critError
					finished = true
				)						
				
--				if (RsIsInside childobj.transform.translationpart childobj.min childobj.max) == false then (
--				
--					critError = mapobjerror childobj (childobj.name + " has pivot outside bounding box")
--					append RsMapWarningList critError
--				)

				if 	(childobj.scale.x < 0.9999) or (childobj.scale.x > 1.0001) or
					(childobj.scale.y < 0.9999) or (childobj.scale.y > 1.0001) or 
					(childobj.scale.z < 0.9999) or (childobj.scale.z > 1.0001) then (
				
					critError = mapobjerror childobj (childobj.name + " has scaling")
					append RsMapCritErrorList critError
					append RsErrorSetHasScaling childobj
				)				

				hasCollision = true

				if getattr childobj idxCollType == "GLASS_WEAK" or getattr childobj idxCollType == "GLASS_MEDIUM" or getattr childobj idxCollType == "GLASS_STRONG" then (

					numGlass = numGlass + 1
				)
			)
		)
		
		objList = RsGetLODChildren obj
		
		if finished == false then (
		
			if objList.count > 255 then (
			
				critError = mapobjerror obj (obj.name + " has more than 255 lod children")
				append RsMapCritErrorList critError
				finished = true								
			)
		)
		
		if finished == false and hasCollision == true then (
			
			if objList.count > 0 then (
			
				critError = mapobjerror obj (obj.name + " is a lod but has collision")
				append RsMapCritErrorList critError
				append RsErrorZeroCollFaces obj
				finished = true				
			) else if collMeshFaces == 0 then (
			
				critError = mapobjerror obj (obj.name + " has 0 collision faces")
				append RsMapCritErrorList critError
				append RsErrorZeroCollFaces obj
				finished = true
			)
		)
		
		if finished == false and numGlass > 1 then (
		
			critError = mapobjerror obj (obj.name + " has more that one glass collision object")
			append RsMapCritErrorList critError
			append RsErrorSetMoreThanOneGlass obj
			finished = true
		)
	)
	
	parnode = getlodattrparent obj
		
	if finished == false and classof obj == GtaMloPortal then (
	
		parnode = obj.parent
		if classof(parnode) != Gta_MILO then (
			critError = mapobjerror obj (obj.name + " is a portal with a parent that is not a MILO")
			append RsMapCritErrorList critError
			append RsErrorSetInstanceNon obj
			finished = true
		)
		
		if finished == false then (
			door = obj.PortalObject

			if door != undefined then (
				doorParent = door.Parent
				if classof(doorParent) != Gta_Milo then (
					critError = mapobjerror obj ("Portal " + obj.name + " has been assigned a door that is not a child of a MILO.")
					append RsMapCritErrorList critError
					append RsErrorSetInstanceNon obj
					finished = true

				)
			)
		)		
	)
		
	for kid in obj.children do (

		if finished == false and classof kid == Gta_Script then (

			if kid.children.count > 4 then (

				finished = true
				critError = mapobjerror kid (kid.name + " script object cannot have more than four children.")
				append RsMapCritErrorList critError
				append RsErrorSetInstanceNon kid
			)

			if finished == false then (

				getattrclass kid

				idxWorkType = getattrindex "Gta Script" "Work Type"
				valWorkType = getattr kid idxWorkType

				idxHome = getattrindex "Gta Script" "Home"
				valHome = getattr kid idxHome

				idxLeisureType = getattrindex "Gta Script" "Leisure Type"
				valLeisureType= getattr kid idxLeisureType

				idxFoodType = getattrindex "Gta Script" "Food Type"
				valFoodType = getattr kid idxFoodType


				if valWorktype != 0 then (

					if valHome != 0 or valLeisureType != 0 or valFoodType != 0 then (

						finished = true
					)
				)
				else if valHome != 0 then (

					if valWorktype != 0 or valLeisureType != 0 or valFoodType != 0 then (

						finished = true
					)
				)
				else if valLeisureType != 0 then (

					if valHome != 0 or valWorktype != 0 or valFoodType != 0 then (

						finished = true
					)
				)
				else if valFoodType != 0 then (

					if valHome != 0 or valLeisureType != 0 or valWorktype != 0 then (

						finished = true
					)	
				)

				if finished == true then (

					critError = mapobjerror kid (kid.name + " has more than one schedule type that is non-zero")
					append RsMapCritErrorList critError
					append RsErrorSetInstanceNon kid
				)
			)			
		) else if finished == false and ismilo then (
		
			RsCheckMapObjectAllForCritical kid ismilo:true
		) else if finished == false and getattrclass kid == "Gta Collision" then (
		
			RsCheckMapObjectAllForCritical kid ismilo:ismilo
		)
	)
)

fn RsGetHyp ad op = (

	retval = sqrt ((ad * ad) + (op * op))
)

--------------------------------------------------------------
-- checks a single map object for validity, used for all object
-- on every export in order to check collision etc.
--------------------------------------------------------------
fn RsCheckMapObjectAll obj = (

	local finished = false

	if isDeleted obj then return false
	if classof obj == XRefObject then return false

	if getattrclass obj == "Gta Object" then (

		if isproperty obj "pos" == false then (
		
			finished = true
		)

		idxDontExport = getattrindex "Gta Object" "Dont Export"
		valDontExport = getattr obj idxDontExport
		valLodDistance = RsGetObjLodDistance obj
		idxDrawLast = getattrindex "Gta Object" "Draw last"
		valDrawLast = getattr obj idxDrawLast

		if finished == false and valDontExport == true then finished = true
				
		if finished == false then (
		
			minVec = obj.pivot - obj.min
			maxVec = obj.max - obj.pivot
			
			minDist = RsGetHyp (RsGetHyp minVec.x minVec.y) minVec.z
			maxDist = RsGetHyp (RsGetHyp maxVec.x maxVec.y) maxVec.z
			
			if valLodDistance < minDist or valLodDistance < maxDist then (
			
				critError = mapobjerror obj (obj.name + " has lod distance smaller than object")
				append RsMapErrorList critError
				finished = true															
			)
		)
		
		if finished == false and obj.modifiers.count > 0 then (
			if classof obj.modifiers[1] != Skin then (
				for modidx = 1 to obj.modifiers.count do (
					if classof obj.modifiers[modidx] == Bend or classof obj.modifiers[modidx] == Twist or classof obj.modifiers[modidx] == VertexPaint or classof obj.modifiers[modidx] == Noisemodifier or classof obj.modifiers[modidx] == Taper or classof obj.modifiers[modidx] == MultiRes or classof obj.modifiers[modidx] == FFD_2x2x2 or classof obj.modifiers[modidx] == FFD_3x3x3 or classof obj.modifiers[modidx] == FFD_4x4x4 or classof obj.modifiers[modidx] == FFDBox or classof obj.modifiers[modidx] == FFDCyl or classof obj.modifiers[modidx] == Uvwmap or classof obj.modifiers[1] == Edit_Poly or classof obj.modifiers[1] == Edit_Mesh or classof obj.modifiers[1] == Unwrap_UVW then (
						critError = mapobjerror obj (obj.name + " is being exported with modifier " + obj.modifiers[modidx].name + ".  The exported result may not be what you're expecting")
						append RsMapErrorList critError
					)
					else (
						critError = mapobjerror obj (obj.name + " has a modifier that is not allowed(" + obj.modifiers[modidx].name + ").  Please remove/collapse")
						append RsMapCritErrorList critError
						finished = true
					)
				)
			)
		)
		
		if finished == false then (
		
			lodChildren = RsGetLODChildren obj
			
			if lodChildren != undefined and lodChildren.count > 0 then (
			
				if finished == false and classof obj == XRefObject then (
				
					critError = mapobjerror obj (obj.name + " is a lod object but is an xref")
					append RsMapErrorList critError
					finished = true
				)
			)

			if finished == false and RsIsSuperLOD obj then (
			
				firstVal = undefined

				for childobj in lodChildren do (

					valLodDistance = RsGetObjLodDistance childobj

					if firstVal == undefined then (

						firstVal = valLodDistance
						
						if firstVal > 700.0 and valAllowLod == false then (
						
							warn = mapobjerror obj (obj.name + " has children with lod distances over 700.0")
							append RsMapWarningList warn
						)
					) else (

						if firstVal != valLodDistance then (

							critError = mapobjerror obj (obj.name + " has children with different lod distances")
							append RsMapErrorList critError
							finished = true
							exit
						)
					)
				)						
			) else  if finished == false and RsIsLOD obj then (

				parobj = getlodattrparent obj
				
				isInMilo = false
				lodchildren = getLODChildren obj
				for lodchild in lodchildren do (
					if classof lodchild == Gta_MILO then isInMilo = true
				)
				
				if parobj == undefined and isInMilo == false then (

					critError = mapobjerror obj (obj.name + " is a lod object but has no super lod")
					append RsMapErrorList critError
					finished = true				
				)
			)	
		)
	)
)

fn RsSetupSelSets = (

	if RsDuplicateObjects.count == 0 then (
		if selectionsets["RsDuplicateObjects"] != undefined then (
			deleteitem selectionsets "RsDuplicateObjects"
		)
	) else (
		selectionsets["RsDuplicateObjects"] = RsDuplicateObjects
	)

	if RsErrorSetTxdNoName.count == 0 then (
		if selectionsets["RsErrorSetTxdNoName"] != undefined then (
			deleteitem selectionsets "RsErrorSetTxdNoName"
		)
	) else (
		selectionsets["RsErrorSetTxdNoName"] = RsErrorSetTxdNoName
	)
	
	if RsErrorSetTxdSameAsSuper.count == 0 then (
		if selectionsets["RsErrorSetTxdSameAsSuper"] != undefined then (
			deleteitem selectionsets "RsErrorSetTxdSameAsSuper"
		)
	) else (
		selectionsets["RsErrorSetTxdSameAsSuper"] = RsErrorSetTxdSameAsSuper
	)

	if RsErrorSetTxdChangeMe.count == 0 then (
		if selectionsets["RsErrorSetTxdChangeMe"] != undefined then (
			deleteitem selectionsets "RsErrorSetTxdChangeMe"
		)
	) else (
		selectionsets["RsErrorSetTxdChangeMe"] = RsErrorSetTxdChangeMe
	)
	
	if RsErrorSetInstanceNon.count == 0 then (
		if selectionsets["RsErrorSetInstanceNon"] != undefined then (
			deleteitem selectionsets "RsErrorSetInstanceNon"
		)
	) else (
		selectionsets["RsErrorSetInstanceNon"] = RsErrorSetInstanceNon
	)
	
	if RsErrorSetSpaceInName.count == 0 then (
		if selectionsets["RsErrorSetSpaceInName"] != undefined then (
			deleteitem selectionsets "RsErrorSetSpaceInName"
		)
	) else (
		selectionsets["RsErrorSetSpaceInName"] = RsErrorSetSpaceInName
	)
	
	if RsErrorSetNoName.count == 0 then (
		if selectionsets["RsErrorSetNoName"] != undefined then (
			deleteitem selectionsets "RsErrorSetNoName"
		)
	) else (
		selectionsets["RsErrorSetNoName"] = RsErrorSetNoName
	)
	
	if RsErrorSetMoreFacesThan.count == 0 then (
		if selectionsets["RsErrorSetMoreFacesThan"] != undefined then (
			deleteitem selectionsets "RsErrorSetMoreFacesThan"
		)
	) else (
		selectionsets["RsErrorSetMoreFacesThan"] = RsErrorSetMoreFacesThan
	)
	
	if RsErrorSetNoFaces.count == 0 then (
		if selectionsets["RsErrorSetNoFaces"] != undefined then (
			deleteitem selectionsets "RsErrorSetNoFaces"
		)
	) else (
		selectionsets["RsErrorSetNoFaces"] = RsErrorSetNoFaces
	)
	
	if RsErrorSetMiloWithNoChildren.count == 0 then (
		if selectionsets["RsErrorSetMiloWithNoChildren"] != undefined then (
			deleteitem selectionsets "RsErrorSetMiloWithNoChildren"
		)
	) else (
		selectionsets["RsErrorSetMiloWithNoChildren"] = RsErrorSetMiloWithNoChildren
	)
	
	if RsErrorSetMiloWithChildCollision.count == 0 then (
		if selectionsets["RsErrorSetMiloWithChildCollision"] != undefined then (
			deleteitem selectionsets "RsErrorSetMiloWithChildCollision"
		)
	) else (
		selectionsets["RsErrorSetMiloWithChildCollision"] = RsErrorSetMiloWithChildCollision
	)
	
	if RsErrorSetMiloPortalError.count == 0 then (
		if selectionsets["RsErrorSetMiloPortalError"] != undefined then (
			deleteitem selectionsets "RsErrorSetMiloPortalError"
		)
	) else (
		selectionsets["RsErrorSetMiloPortalError"] = RsErrorSetMiloPortalError
	)
	
	if RsErrorSetMiloNoExits.count == 0 then (
		if selectionsets["RsErrorSetMiloNoExits"] != undefined then (
			deleteitem selectionsets "RsErrorSetMiloNoExits"
		)
	) else (
		selectionsets["RsErrorSetMiloNoExits"] = RsErrorSetMiloNoExits
	)
	
	if RsErrorSetXrefWithNoObject.count == 0 then (
		if selectionsets["RsErrorSetXrefWithNoObject"] != undefined then (
			deleteitem selectionsets "RsErrorSetXrefWithNoObject"
		)
	) else (
		selectionsets["RsErrorSetXrefWithNoObject"] = RsErrorSetXrefWithNoObject
	)
	
	if RsErrorSetHasScaling.count == 0 then (
		if selectionsets["RsErrorSetHasScaling"] != undefined then (
			deleteitem selectionsets "RsErrorSetHasScaling"
		)
	) else (
		selectionsets["RsErrorSetHasScaling"] = RsErrorSetHasScaling
	)

	if RsErrorZeroCollFaces.count == 0 then (
		if selectionsets["RsErrorZeroCollFaces"] != undefined then (
			deleteitem selectionsets "RsErrorZeroCollFaces"
		)
	) else (
		selectionsets["RsErrorZeroCollFaces"] = RsErrorZeroCollFaces
	)
	
	if RsErrorSetTooManyCollFaces.count == 0 then (
		if selectionsets["RsErrorSetTooManyCollFaces"] != undefined then (
			deleteitem selectionsets "RsErrorSetTooManyCollFaces"
		)
	) else (
		selectionsets["RsErrorSetTooManyCollFaces"] = RsErrorSetTooManyCollFaces
	)
	
	if RsErrorSetNameTooManyChars.count == 0 then (
		if selectionsets["RsErrorSetNameTooManyChars"] != undefined then (
			deleteitem selectionsets "RsErrorSetNameTooManyChars"
		)
	) else (
		selectionsets["RsErrorSetNameTooManyChars"] = RsErrorSetNameTooManyChars
	)
	
	if RsErrorSetMoreThanOneGlass.count == 0 then (
		if selectionsets["RsErrorSetMoreThanOneGlass"] != undefined then (
			deleteitem selectionsets "RsErrorSetMoreThanOneGlass"
		)
	) else (
		selectionsets["RsErrorSetMoreThanOneGlass"] = RsErrorSetMoreThanOneGlass
	)
)

RsReturnedOK = false

fn RsCheckModelGroupNames = (

	sourceAll = #()
	sourceAll = sourceAll + rootnode.children
	modelsAll = #()

	RsGetMapObjects sourceAll modelsAll

	idxTxd = getattrindex "Gta Object" "TXD"
	idxModelGroup = getattrindex "Gta Object" "Model Group"
	idxIsMiloLod = getattrindex "Gta Object" "Is MLO LOD"

	for i = 1 to modelsAll.count do (
	
		obj = modelsAll[i]

		if getattrclass obj == "Gta Object" then (

			lodChildren = RsGetLODChildren obj
			lodParent = getlodattrparent obj

			if ((lodChildren.count > 0) and (lodParent == undefined) and (getattr obj idxIsMiloLod) == false) then (

				isSuperLod = false

				for childobj in lodChildren do (

					lodChildrenChildren = RsGetLODChildren childobj

					if lodChildrenChildren.count > 0 then (

						isSuperLod = true
					)
				)
				
				if isSuperLod then (
					
					valFirstTxd = ""
					
					for j = 1 to lodChildren.count do (
					
						childobj = lodChildren[j]
					
						if getattrclass childobj == "Gta Object" then (
					
							if valFirstTxd == "" then (

								valFirstTxd = getattr childobj idxTxd
							) else (

								if valFirstTxd != (getattr childobj idxTxd) then (

									critError = mapobjerror obj ("Object " + obj.name + " has lod children with different txd's")
									append RsMapCritErrorList critError													
									continue
								)
							)
						) else (
						
							critError = mapobjerror childobj ("Object " + childobj.name + " in lod hierarchy but isnt a gta object")
							append RsMapWarningList critError													
						)
					)
					
					if obj.name.count > 16 then (
					
						critError = mapobjerror obj ("Object " + obj.name + " is over 16 character limit as its a lod group name.")
						append RsMapCritErrorList critError					
					)
				) else (
					
					if getattrclass obj == "Gta Object" then (
					
						valTxd = getattr obj idxTxd

						if valTxd.count > 18 then (

							critError = mapobjerror obj ("Txd " + valTxd + " is over 18 character limit as its a lod group name.")
							append RsMapCritErrorList critError									
						)
						
						anyXrefs = false
						
						for childobj in lodChildren do (
						
							if classof childobj == XRefObject then (
							
								anyXrefs = true	
							)
						)
						
						if anyXrefs == false and lodChildren.count > 0 then (
							
							if getattrclass lodChildren[1] == "Gta Object" then valTxd = getattr lodChildren[1] idxTxd
						
							for childobj in lodChildren do (
								if getattrclass childobj == "Gta Object" then (
									if valTxd != getattr childobj idxTxd then (

										critError = mapobjerror obj ("Children of " + obj.name + " will be grouped but don't share a txd")
										append RsMapErrorList critError
										exit
									)
								)
							)
						)						
						
					) else (
					
						critError = mapobjerror obj ("Object " + obj.name + " in lod hierarchy but isnt a gta object")
						append RsMapWarningList critError																			
					)
				)
			) 
		)
	)
)

--
-- name: RsCheckRageParticleObjects
-- desc: Test RAGE_Particle helpers for scaling and invalid particle effect name.
--
fn RsCheckRageParticleObjects modelsin = (

	for obj in modelsin do (

		finished = false

		-- Recurse
		if ( obj.children.count > 0 ) then
			RsCheckRageParticleObjects obj.children

		if ( RAGE_Particle != classof( obj ) ) then
			continue

		if 	(obj.scale.x < 0.9999) or (obj.scale.x > 1.0001) or
			(obj.scale.y < 0.9999) or (obj.scale.y > 1.0001) or 
			(obj.scale.z < 0.9999) or (obj.scale.z > 1.0001) then (

			critError = mapobjerror obj (obj.name + " has scaling")
			append RsMapCritErrorList critError
			finished = true							
		)				

		if finished == false then (

			if ( obj.name == "particle_null" ) then
			(
				warnError = mapobjerror obj ("RAGE Particle " + obj.name + " has no particle effect tag set, after recent conversion.")
				append RsMapWarningList warnError
			)
			else
			(
				nameIndex = GetAttrIndex "RAGE Particle" "Name"
				nameStr = GetAttr obj nameIndex

				if ( nameStr == "" ) then
				(
					warnError = mapobjerror obj ("RAGE Particle " + obj.name + " has invalid particle effect tag set, after recent conversion.")
					append RsMapWarningList warnError		
				)
			)			
		)
	)
)

--
-- name: RsCheckObjectPositions
-- desc: Ensure all object positions are valid
--
fn RsCheckObjectPositions = (

	for obj in $objects do
	(
		
		if ( ( Editable_Mesh != classof obj ) and ( Editable_Poly != classof obj ) and ( XRefObject != classof obj ) ) then
			continue
	
		pos = obj.transform.pos
		
		if ( bit.isFinite( pos.x ) and bit.isFinite( pos.y ) and bit.isFinite( pos.z ) ) then (
			continue
		)		
		
		errorMsg = mapobjerror obj (obj.name + " has invalid position.  Use RS Util -> RS Placement -> Bad Object Position Checker to select the objects and delete them.  They will not be visible in scene and can corrupt entire export." )
		append RsMapCritErrorList errorMsg
	)
)

--
-- name: RsCheckUnresolvedXRefs
-- desc: Check XRefs for all objects and fail exporting if missing XRefs are found (Rage #1190)
--
fn RsCheckUnresolvedXRefs = (

	for obj in $objects do
	(
		
		if ((XRefObject == classof obj ) and ( obj.unresolved == true)) then (
				
			critError = mapobjerror obj (obj.name + " has an unresolved XRef")
			append RsMapCritErrorList critError
		)
	)
)

fn RsCompareObject objA objB = (

	if objA == objB then return false
	if objA.pos != objB.pos then return false
	if classof objA != classof objB then return false
	if classof objA != Editable_Mesh and classof objA != Editable_Poly and classof objA != XRefObject then return false

	if classof objA == Editable_Mesh or classof objA == Editable_Poly then (

		if objA.numfaces != objB.numfaces then return false
		if objA.numverts != objB.numverts then return false
		
		for i = 1 to objA.numverts do (
		
			if objA.verts[i].pos != objB.verts[i].pos then return false
		)
	) else if classof objA == XRefObject then (
	
		if objA.objectname != objB.objectname then return false			
	)
	
	return true
)

fn cbSortObjects v1 v2 = (

	if v1.pos[1] < v2.pos[1] then return -1
	if v1.pos[1] > v2.pos[1] then return 1
	if v1.pos[2] < v2.pos[2] then return -1
	if v1.pos[2] > v2.pos[2] then return 1
	if v1.pos[3] < v2.pos[3] then return -1
	if v1.pos[3] > v2.pos[3] then return 1
	
	0
)

global RsIsModalDialog = false

--------------------------------------------------------------
-- checks the passed in object list for validity and prints up a dialog of errors
-- returns true to carry on with export or false to stop
--------------------------------------------------------------
fn RsCheckMap modaldialog = (
	
	RsIsModalDialog = modaldialog

	RsMapCritErrorList = #()
	RsMapErrorList = #()
	RsMapWarningList = #()
	RsErrorSetTxdNoName = #()
	RsErrorSetTxdChangeMe = #()
	RsErrorSetTxdSameAsSuper = #()
	RsErrorSetInstanceNon = #()
	RsErrorSetSpaceInName = #()
	RsErrorSetNoName = #()
	RsErrorSetMoreFacesThan = #()
	RsErrorSetNoFaces = #()
	RsErrorSetMiloWithNoChildren = #()
	RsErrorSetMiloWithChildCollision = #()
	RsErrorSetMiloPortalError = #()
	RsErrorSetMiloNoExits = #()
	RsErrorSetXrefWithNoObject = #()
	RsErrorSetHasScaling = #()
	RsErrorSetTooManyCollFaces = #()
	RsErrorZeroCollFaces = #()
	RsErrorSetNameTooManyChars = #()
	RsErrorSetMoreThanOneGlass = #()
	RsObjectsWithModifiers = #()
	
	if selectionsets["RsWarnings"] != undefined then (
		deleteitem selectionsets "RsWarnings"
	)	

	if selectionsets["RsErrors"] != undefined then (
		deleteitem selectionsets "RsErrors"
	)	

	-- Fetch both containers and prop groups.
	local maps = RsMapGetMapContainers()

	geometryRepeats = RsQueryBoxTimeOut "do you want to check for geometry repeats?"

	RsCheckModelGroupNames()
	RsCheckObjectPositions()	
	RsCheckUnresolvedXRefs()
	
	-- Top-level RsMapContainer loop.
	for map in maps do
	(	
		currentItem = 1

		outmodels = #()
		milohelpers = #()
		allmodels = #()

		RsGetMapObjects map.objects outmodels miloHelpers:milohelpers
		RsGetMapObjectsWithXrefs map.objects allmodels

		if ( geometryRepeats ) then 
		(

			objlist = #() + allmodels

			qsort objlist cbSortObjects

			progressStart ("checking repeats")
			totalCount = objlist.count * (objlist.count / 2)
			checkItem = 1

			for i = 1 to objlist.count do (

				obj = objlist[i]
				keepChecking = true

				for j = i to objlist.count do (

					checkItem = checkItem + 1		
					if keepChecking == false then continue
					if j == i then continue

					if getProgressCancel() then throw("progress_cancel")
					progressUpdate (100.0*checkItem/totalCount)

					objcompare = objlist[j]

					if RsCompareObject obj objcompare then (

							critError = mapobjerror obj (obj.name + " and " + objcompare.name + " are identical")
							append RsMapCritErrorList critError			
							append RsDuplicateObjects obj
					) else (

						keepChecking = false
					)
				)
			)

			progressEnd()
		)

		RsSuperLodTxds = #()

		idxTXD = getattrindex "Gta Object" "TXD"

		for obj in outmodels do (

			if RsIsSuperLOD obj then (

				valTXD = getattr obj idxTXD

				if finditem RsSuperLodTxds valTXD == 0 then (

					append RsSuperLodTxds valTXD
				)
			)
		)

		outmodels = #() + map.objects
		totalCount = outmodels.count * 2

		progressStart "testing map objects"
		
		-- Other global container tests
		RsCheckRageParticleObjects outmodels

		if RsMapCritErrorList.count == 0 then (

			for i = 1 to outmodels.count do (

				if getProgressCancel() then throw("progress_cancel")
				progressUpdate (100.0*currentItem/totalCount)
				currentItem = currentItem + 1

				obj = outmodels[i]

				RsCheckMapObjectAllForCritical obj
			)
		)

		if RsMapCritErrorList.count == 0 then (

			for i = 1 to outmodels.count do (

				if getProgressCancel() then throw("progress_cancel")
				progressUpdate (100.0*currentItem/totalCount)
				currentItem = currentItem + 1

				obj = outmodels[i]

				RsCheckMapObjectAll obj
			)
		)


		progressEnd()

		progressStart "testing milo objects"
		currentItem = 1
		if RsMapCritErrorList.count == 0 then (

			for i = 1 to milohelpers.count do (

				if getProgressCancel() then throw("progress_cancel")
				progressUpdate (100.0*currentItem/milohelpers.count)
				currentItem = currentItem + 1

				obj = milohelpers[i]

				RsCheckMapObjectAllForCritical obj
			)
		)

		progressEnd()
		RsSetupSelSets()
	)
	
	-- Display errors and warnings.

	if RsMapCritErrorList.count > 0 then (
	
		selset = #()
		
		for item in RsMapCritErrorList do (
		
			append selset item.object
		)
	
		selectionsets["RsCriticalErrors"] = selset
	
		global critErrorNames = #()
	
		for obj in RsMapCritErrorList do (
		
			append critErrorNames obj.errmsg
		)
	
		rollout RsMapCritErrors "Cant export because of these problems"
		(
			listbox lstMissing items:critErrorNames
			button btnOK "OK" width:100 pos:[150,150]

			on lstMissing selected item do (

				if (RsMapCritErrorList[item].object != undefined) then (
				
					if isdeleted RsMapCritErrorList[item].object == false then (
				
						select RsMapCritErrorList[item].object
					)
					
					max zoomext sel
				)
			)

			on btnOK pressed do (

				DestroyDialog RsMapCritErrors
			)	
		)
	
		CreateDialog RsMapCritErrors width:600 modal:modaldialog
	
		return false
	) 
	else (
	
		if selectionsets["RsCriticalErrors"] != undefined then (
			deleteitem selectionsets "RsCriticalErrors"
		)		
	)

	if RsMapErrorList.count > 0 then (
	
		selset = #()
		
		for item in RsMapErrorList do (
		
			append selset item.object
		)	
	
		selectionsets["RsErrors"] = selset
	)

	if RsMapWarningList.count > 0 then (

		selset = #()
		
		for item in RsMapWarningList do (
		
			append selset item.object
		)	
	
		selectionsets["RsWarnings"] = selset
	)

	if RsMapErrorList.count > 0 or RsMapWarningList.count > 0 then (
		
		global ErrorNames = #()
		global WarningNames = #()
		global countVal = 10
		
		for obj in RsMapErrorList do (
		
			append ErrorNames obj.errmsg
		)

		for obj in RsMapWarningList do (
		
			append WarningNames obj.errmsg
		)
	
		RsReturnedOK = true
	
		rollout RsMapCritErrors "Errors and Warnings"
		(
			listbox lstErrors "Errors:" items:ErrorNames
			listbox lstWarnings "Warnings:" items:WarningNames
			button btnOK "OK" width:100 pos:[150,340]
			button btnCancel "Cancel" width:100 pos:[270,340]
			button btnSave "Save" width:100 pos:[390,340]			
			timer tmrCount

			on lstErrors selected item do (

				if (RsMapErrorList[item].object != undefined) then (
					
					if isdeleted RsMapErrorList[item].object == false then (
					
						select RsMapErrorList[item].object
						max zoomext sel
					)
				)
			)

			on lstWarnings selected item do (

				if (RsMapWarningList[item].object != undefined) then (
				
					if isdeleted RsMapWarningList[item].object == false then (

						select RsMapWarningList[item].object
						max zoomext sel
					)
				)
			)

			on btnOK pressed do (

				RsReturnedOK = true
				DestroyDialog RsMapCritErrors
			)	
			
			on btnCancel pressed do (
			
				RsReturnedOK = false
				DestroyDialog RsMapCritErrors
			)
			
			on btnSave pressed do (
			
				savefilename = getSaveFileName()
				
				if savefilename != undefined then (
				
					savefile = openfile savefilename mode:"w+"
					
					if savefile != undefined then (
					
						format "Warnings\n" to:savefile
						
						for err in RsMapWarningList do (
						
							format "%\n" err.errmsg to:savefile
						)
						
						format "Errors\n" to:savefile
						
						for err in RsMapErrorList do (
						
							format "%\n" err.errmsg to:savefile
						)
					
						close savefile
					)
				)
			)
	
			on tmrCount tick do (

				if RsIsModalDialog then (

					if countVal == 0 then (

						RsReturnedOK = true
						DestroyDialog RsMapCritErrors 
					) else (

						countVal = countVal - 1
						btnOK.text = "OK (" + (countVal as string) + ")"
					)
				)
			)

			on RsMapCritErrors open do (

				btnOK.text = "OK (" + (countVal as string) + ")"
			)
		)
	
		CreateDialog RsMapCritErrors width:600 modal:modaldialog
	
		if modaldialog == false then (
		
			return false
		)

		return RsReturnedOK
	)

	return true
)

--------------------------------------------------------------
-- Checks and reports on the contents of the given group of objects.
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
				
		-- Check object type
		if classof obj == InternalRef then (
			RsMapHasIRef = true
		)
	
		if classof obj == XRefObject then (
			RsMapHasXRef = true
		)

		if getattrclass obj == "Gta Object" then (
			RsMapHasGeom = true
		)
		
		if getattrclass obj == "Gta Collision" then (
			RsMapHasBounds = true
		)
		
		if getattrclass obj == "Gta Object" and getattr obj idxHasAnim then (
			RsMapHasAnim = true
		)
		
		if getattrclass obj == "Gta Object" and getattr obj idxHasUvAnim then (
			RsMapHasAnim = true
		)
	)
	format "------------------- MAP CONTENT GLOBALS\n"
	format "RsMapHasIRef = %\n" RsMapHasIRef
	format "RsMapHasXRef = %\n" RsMapHasXRef
	format "RsMapHasGeom = %\n" RsMapHasGeom
	format "RsMapHasBounds = %\n" RsMapHasBounds
	format "------------------------------------------------------------\n"
	
	return true
)
