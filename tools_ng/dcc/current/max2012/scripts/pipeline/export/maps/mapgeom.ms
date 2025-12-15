--
-- File:: pipeline/export/maps/mapgeom.ms
-- Description:: Map exporter geometry export logic functions.
--
-- Author:: David Muir <david.muir@rockstarnorth.com>
-- Date:: 10 June 2009
--
-----------------------------------------------------------------------------
-- HISTORY
-----------------------------------------------------------------------------
-- Rockstar Map Export
-- Rockstar North
-- 1/3/2005
-- by Greg Smith
-- Export a map section into the game
-- Modified 11/07/2005
-- by Shaun
-- Now only only deal with geometry export
--

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------
filein "pipeline/export/maps/globals.ms"
filein "pipeline/util/cloth.ms"
filein "pipeline/export/maps/ptxd.ms"
filein "rockstar/util/anim.ms"
filein "rockstar/export/settings_funcs.ms"
filein "pipeline/export/maps/fragment.ms"
filein "pipeline/util/assert.ms"
filein "pipeline/export/maps/mapsetup.ms"
filein "pipeline/export/utils.ms"
filein "pipeline/util/scripttimer.ms"

global exportMeshesAsASCII = (false as string)
global syncNewTCSDependencies = true --Triggers new pathway to compute proper TCS dependencies.

struct RsModelTextureInfoList
(	
	-- Member Data
	model = undefined,
	textureInfoList = undefined,
	materialPresetList = undefined
)

fn RsGetHierarchyToLookForTextures obj = 
(
	local allTexObjs = #()
	local currentobj = obj
	while ( undefined!=currentobj ) do 
	(
		append allTexObjs currentobj
		local shadowobj = RsSceneLink.GetParent LinkType_ShadowMesh currentobj
		if ( undefined!=shadowobj ) do 
		(
			append allTexObjs shadowobj
		)
		currentobj = (RsLodDrawable_GetLowerDetailModel currentobj)
	)
	return allTexObjs
)

-----------------------------------------------------------------------------
-- Functions
-----------------------------------------------------------------------------

fn RsGetModelTextures exportDir model &parentTxdStruct tcsDir texExportInfoList materialpresetlist \
							txdlist txdtexmaplist txdtexmaptypelist txdmaxsizelist txdisbumplist txdusagelist txdresizeexemptionlist txdtexturetemplatelist = 
(
	local objtexmaplist = #()
	local objtexmaptypelist = #()
	local objmaxsizelist = #()
	local objisbumplist = #()
	local objexemptionlist = #()
	local objtexmapobjlist = #()
	local objtexturetemplatelist = #()
	local txdnames = #()
	local refTextures = #()

	local hitxdname = RsLowercase (getattr model idxTxd)
	append txdnames hitxdname
	local allTexModels = RsGetHierarchyToLookForTextures model
	for currentobj in allTexModels do
	(	


		txdname = RsLowercase (getattr currentobj idxTxd)
		if txdname != undefined then (
			if findItem txdnames txdname == 0 then append txdnames txdname
		)

		-- B*: 1692228
		local objTextures = #()

		RsGetTexMapsFromObjNoStrip currentobj objTextures objmaxsizelist objisbumplist exemptionlist:objexemptionlist texmapobjlist:objtexmapobjlist maptypelist:objtexmaptypelist texturetemplatelist:objtexturetemplatelist materialpresetlist:materialpresetlist

		if (isRefObj currentobj) then
		(
			refTextures += objTextures
		)

		objtexmaplist += objTextures
		
	)
	
	for mapi =1 to objtexmaplist.count where
		txdnames[mapi] == undefined and
		objtexmaptypelist[mapi]=="LightMap" do
	(
		txdnames[mapi] = hitxdname
	)

	if RsProcessGTXDDependencies == true then
	(
		-- Fetch our parent TXDs texture list
		parenttexmaplist = #()
		for txdname in txdnames do (
			RsGetTxdParentTextureList txdname parenttexmaplist
		)
	)

	texmaplist = #()
	texmaptypelist = #()
	maxsizelist = #()
	isbumplist = #()
	usagelist = #()					
	exemptionlist =#()
	texturetemplatelist = #()

	
	for txdname in txdnames do (

		TxdNum = finditem txdlist txdname

		if TxdNum != 0 then (

			texmaplist = texmaplist + txdtexmaplist[TxdNum]
			texmaptypelist = texmaptypelist + txdtexmaptypelist[TxdNum]
			maxsizelist = maxsizelist + txdmaxsizelist[TxdNum]
			isbumplist = isbumplist + txdisbumplist[TxdNum]
			usagelist = usagelist + txdusagelist[TxdNum]
			exemptionlist = exemptionlist + txdresizeexemptionlist[TxdNum]
			texturetemplatelist = texturetemplatelist + txdtexturetemplatelist[TxdNum]
		)
	)

	foundAnItem = false
	foundNoTXD = true

	if RsProcessGTXDDependencies == true then
	(
		-- At this point we need to remove any textures from the above lists that have been promoted up.
		for i = 1 to parentTxdStruct.mapTxdList.count do
		(
			local txdName = getattr model idxTxd
			if ( 0 == stricmp parentTxdStruct.mapTxdList[i] txdName ) do
			(
				for j = 1 to parentTxdStruct.promotedTextureList[i].count do
				(
				
					result = findItem texmaplist parentTxdStruct.promotedTextureList[i][j]
					if ( result != 0 ) do
					(
						if (texmaplist[result] != undefined) do deleteItem texmaplist result
						if (maxsizelist[result] != undefined) do deleteItem maxsizelist result
						if (isbumplist[result] != undefined) do deleteItem isbumplist result
						if (usagelist[result] != undefined) do deleteItem usagelist result
						if (exemptionList[result] != undefined) do deleteItem exemptionList result
						if (texmaptypelist[result] != undefined) do deleteItem texmaptypelist result
						if (texturetemplatelist[result] != undefined) do deleteItem texturetemplatelist result
					)

					result = findItem objtexmaplist parentTxdStruct.promotedTextureList[i][j]
					if ( result != 0 ) do
					(
						if (objtexmaplist[result] != undefined) do deleteItem objtexmaplist result
						if (objmaxsizelist[result] != undefined) do deleteItem objmaxsizelist result
						if (objisbumplist[result] != undefined) do deleteItem objisbumplist result
						if (objexemptionlist[result] != undefined) do deleteItem objexemptionlist result
						if (objtexmapobjlist[result] != undefined) do deleteItem objtexmapobjlist result
						if (objtexmaptypelist[result] != undefined) do deleteItem objtexmaptypelist result
						if (objtexturetemplatelist[result] != undefined) do deleteItem objtexturetemplatelist result
					)
				)
			)
		)
	)

	for j = 1 to objtexmaplist.count do (

		texmapname = objtexmaplist[j]
		texmaptype = objtexmaptypelist[j]
		texmapobj = objtexmapobjlist[j]
		maxsize = objmaxsizelist[j]
		texmapnamestrip = RsStripTexturePath texmapname
		texturetemplate = objtexturetemplatelist[j]
		isbump = objisbumplist[j]
		
		local isLightMap = "LightMap"==texmaptype

		tokens = filterstring texmapname "/"

		addToList = false

		idxFound = finditem texmaplist texmapnamestrip							

		if idxFound != 0 then (

			gRsUlog.LogMessage ("mapgeom: "+texmapnamestrip as string+" is used "+usagelist[idxFound] as string+" times.")

			-- url:bugstar:1945367 we WANT the light texture to go in the SHARED TXD, and NOT in the drawable.
			if usagelist[idxFound] == 1 and not isLightMap then 
			(
				addToList = true	

				if foundAnItem == false then (

					foundAnItem = true									
				)
			) else (

				foundNoTXD = false
			)
		)
		else
			gRsUlog.LogWarning ("textmap "+texmapnamestrip+" NOT found in txd texture list. Check your txd namings.")

		if RsProcessGTXDDependencies == true then
		(
			if 0 != findItem parenttexmaplist texmapnamestrip do 
			(
				gRsUlog.LogMessage ("Found texture "+texmapnamestrip as string+" in parent txd.") context:model
				addToList = false
			)
		)

		if addToList then 
		(
			texmapnamestrip = RsRemoveSpacesFromString (filterstring texmapnamestrip ".")[1]

			local extension = getFilenameType texmapname
			local outputFile = ""

			case extension of
			(
				RsMapExportTextureExtensionPassthrough:
					outputFile = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(texmapnamestrip) + RsMapExportTextureExtensionPassthrough)
				default:
					outputFile = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(texmapnamestrip) + RsMapExportTextureExtension)	
			)			

			texmapname = RsMakeSafeTextureName texmapname

			local texExportInfo = RsExportMapTexInfo tcsDir:tcsDir texmap:texmapobj texMapFilename:texmapname outputFile:outputFile \ 
				textureTemplate:texturetemplate resizeExempt:objexemptionlist[j] texmapType:texmaptype isbump:isbump
			append texExportInfoList texExportInfo
		)
		
	)
	

	-- If we have no TXD then check our parent texture list
	-- in case we are using any of those.
	if ( RsProcessGTXDDependencies and foundNoTXD ) do 
	(
		local usesParentTxd = false
		parenttexmaplist = #()
		for txdname in txdnames do 
		(
			RsGetTxdParentTextureList txdname parenttexmaplist
		)

		for ntex = 1 to objtexmaplist.count while foundNoTXD do 
		(
			local texName = RsRemovePathAndExtension(objtexmaplist[ntex])
			
			if ((findItem parenttexmaplist texName) != 0) do 
			(
				foundNoTXD = false
			)
		)
	)
)

fn RsCreateTexturesFileNew exportDir model tcsDir texExportInfoList = 
(
	local texFilename = exportDir + "/entity.textures"
	local texFile
	local pathExistsSuccess = false
	try
	(
		pathExistsSuccess = RsMakeSurePathExists texFilename
		RsDeleteFiles texFilename
		-- Create .textures file handle.
		texFile = openfile texFilename mode:"w+"		
	)
	catch
	(
		gRsUlog.LogError ("Exception while trying to create " + texFilename + " : " + getCurrentException())
	)
	
	if (texFile == undefined or not pathExistsSuccess) do
	(
		gRsUlog.LogError ("Failed to create file: " + texFilename)
		return false
	)

	for j = 1 to texExportInfoList.count do (

		local texExportInfo = texExportInfoList[j]
		texmapnamestrip = RsStripTexturePath texExportInfo.texMapFilename
		texmapnamestrip = RsRemoveSpacesFromString (filterstring texmapnamestrip ".")[1]

		param = ""

		if texExportInfo.isbump do 
		(
			param = " { Flags 1 }"
		)
		format "%%\n" texmapnamestrip param to:texFile
	)
	-- Ensure we clean up the file handle.
	if ( undefined != texFile ) then
	(
		close texFile
	)
)

--Acquires a list of all textures to export.
fn RSGetModelTexturesPacked exportDir model &parentTxdStruct tcsDir texExportInfoList materialpresetlist = 
(	
	local texmaplist = #()
	local maxsizelist = #()
	local isbumplist = #()
	local exemptionList = #()
	local texmapobjlist = #()
	local texmaptypelist = #()
	local texturetemplatelist = #()
	local refTextures = #()

	local allTexModels = RsGetHierarchyToLookForTextures model
	for currentobj in allTexModels do
	(
		-- B*: 1692228
		local objTextures = #()

		RsGetTexMapsFromObjNoStrip currentobj texmaplist maxsizelist isbumplist exemptionList:exemptionList texmapobjlist:texmapobjlist maptypelist:texmaptypelist texturetemplatelist:texturetemplatelist materialpresetlist:materialpresetlist

		if (isRefObj currentobj) then
		(
			refTextures += objTextures
		)

		texmaplist += objTextures
	)
	
	-- At this point we need to remove any textures from the above lists that have been promoted up.
	if RsProcessGTXDDependencies then 
	(
		for i = 1 to parentTxdStruct.mapTxdList.count do
		(
			local txdName = getattr model idxTxd
			if ( 0 == stricmp parentTxdStruct.mapTxdList[i] txdName ) do
			(			
			
				for j = 1 to parentTxdStruct.promotedTextureList[i].count do
				(
				
					result = findItem texmaplist parentTxdStruct.promotedTextureList[i][j]
					if ( result != 0 ) do
					(
						if (texmaplist[result] != undefined) do deleteItem texmaplist result
						if (maxsizelist[result] != undefined) do deleteItem maxsizelist result
						if (isbumplist[result] != undefined) do deleteItem isbumplist result
						if (exemptionList[result] != undefined) do deleteItem exemptionList result
						if (texmaptypelist[result] != undefined) do deleteItem texmaptypelist result
						if (texturetemplatelist[result] != undefined) do deleteItem texturetemplatelist result
					)
				)
			)
		)
	)

	for j = 1 to texmaplist.count do (

		texmapname = RsRemoveSpacesFromString texmaplist[j]
		maxsize = maxsizelist[j]
		texmaptype = texmaptypelist[j]
		texmapnamestrip = RsStripTexturePath texmapname
		texmapnamestrip = (filterstring texmapnamestrip ".")[1]
		texmapobj = texmapobjlist[j]
		texturetemplate = texturetemplatelist[j]

		tokens = filterstring texmapname "/\\"

		local extension = getFilenameType texmapname
		local outputFile = ""

		case extension of
		(
			RsMapExportTextureExtensionPassthrough:
				outputFile = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(texmapnamestrip) + RsMapExportTextureExtensionPassthrough)
			default:
				outputFile = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(texmapnamestrip) + RsMapExportTextureExtension)	
		)						

		param = ""		

		local texExportInfo = RsExportMapTexInfo tcsDir:tcsDir texMap:texmapobj texMapFilename:texmapname outputFile:outputFile \ 
			textureTemplate:texturetemplate resizeExempt:exemptionList[j] texmapType:texmaptype
		append texExportInfoList texExportInfo
	)



)

fn RsCreateTexturesFilePackedNew exportDir model tcsDir texExportInfoList = 
(
	local texFilename = exportDir + "/entity.textures"
	local texFile
	local pathExistsSuccess = false
	try
	(
		pathExistsSuccess = RsMakeSurePathExists texFilename
		RsDeleteFiles texFilename
		-- Create .textures file handle.
		texFile = openfile texFilename mode:"w+"		
	)
	catch
	(
		gRsUlog.LogError ("Exception while trying to create " + texFilename + " : " + getCurrentException())
	)
	
	if (texFile == undefined or not pathExistsSuccess) do
	(
		gRsUlog.LogError ("Failed to create file: " + texFilename)
		return false
	)

	for j = 1 to texExportInfoList.count do (

		local texExportInfo = texExportInfoList[j]
		
		texmapname = texExportInfo.texMapFilename
		texmapnamestrip = RsStripTexturePath texmapname
		texmapnamestrip = (filterstring texmapnamestrip ".")[1]
	
		param = ""		
		
		if texExportInfo.isbump do 
		(
			param = " { Flags 1 }"
		)			

		format "%%\n" texmapnamestrip param to:texFile
	)
	close texFile
)

--
-- struct: RsMapGeometry
-- desc: Map geometry export logic
--
struct RsMapGeometry
(
	------------------------------------------------------------------------------
	-- Go through LOD hierarchy and check for render model flag is set 
	------------------------------------------------------------------------------
	fn checkForRenderModelFlag rootObj = 
	(
		case of 
		(
			(RsLodDrawable_IsRenderModel rootObj):
				(true)
			(RsLodDrawable_HasLowerDetailModel rootObj):
				(RsMapGeometry.checkForRenderModelFlag (RsLodDrawable_GetLowerDetailModel rootObj))
			default:
				(false)
		)
	),

	--------------------------------------------------------------
	-- check that the models that we want export are valid
	--------------------------------------------------------------	
	fn RsFilterExportModels modelsin = 
	(
		local modelslst = #()

		RsGetMapObjects modelsin modelslst exportGeometryCheck:true
		
		local modelsout = for obj in modelslst where
		(
			-- Filter out all reference objects; we don't export geometry for these!
			not ( ( isInternalRef obj ) or ( isRefObj obj ) ) and 
			-- If the geometry has a Higher Detail Drawable,
			-- then don't append to list.  We want the LOD
			-- textures exported but not the geometry.
			( IsExportRootNode obj ) and 
			( not RsMapGeometry.checkForRenderModelFlag obj )
		) collect obj

		modelsout
	),
	
	--------------------------------------------------------------
	-- removed meshs that are unused by this map section
	--------------------------------------------------------------
	fn RemoveUnused models = (

		if RsMapInfoCheck() == false then return false

		-- get a list of all the map objects in the scene
		idxIsFragment = getattrindex "Gta Object" "Is Fragment"

		totalObjectList = #()
		sourcemapObjectList = #()	
		mapObjectList = #()	
		fragObjectList = #()
		RsGetMapObjects models totalObjectList exportGeometryCheck:true
		sourcemapObjectList = RsMapGeometry.RsFilterExportModels totalObjectList

		for i = 1 to sourcemapObjectList.count do (

			if (getattrclass sourcemapObjectList[i] == "Gta Object") and (getattr sourcemapObjectList[i] idxIsFragment == true) then (

				append fragObjectList (RsLowercase(sourcemapObjectList[i].name))
			) else (

				append mapObjectList (RsLowercase(sourcemapObjectList[i].name))
			)
		)

		-- get a list of geometry objects

		geomFileList = getfiles ((RsConfigGetMapStreamDir()) + "maps/" + RsMapName + "/*.?dr.zip")

		-- get a list of fragment objects and append

		fragmentFileList = getfiles ((RsConfigGetMapStreamDir()) + "maps/" + RsMapName + "/*.?ft.zip")

		-- all to lower case

		for i = 1 to geomFileList.count do (

			geomFileList[i] = RsLowercase(RsRemovePathAndExtension(geomFileList[i]))
		)

		for i = 1 to fragmentFileList.count do (

			fragmentFileList[i] = RsLowercase(RsRemovePathAndExtension(fragmentFileList[i]))
		)
		
		-- Check which drawable objects are missing
		toDeleteList = #()
		for objName in geomFileList do (

			-- check that it has geometry

			if finditem mapObjectList objName == 0 then (

				append toDeleteList objName
			)
		)
		for objName in toDeleteList do (

			objFilename = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/" + objName + ".?dr.zip"			
			RsDeleteFiles objFilename
		)

		-- Check which frag objects are missing
		toDeleteList = #()
		for objName in fragmentFileList do (

			-- check that it has geometry
			if finditem fragObjectList objName == 0 then (

				append toDeleteList objName
			)
		)
		for objName in toDeleteList do (

			objFilename = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/" + objName + ".?ft.zip"			
			RsDeleteFiles objFilename
		)

		true
	),

	--------------------------------------------------------------
	-- gets a list of all the objects that need exporting for the map
	-- exportobj - a list of objects that you are about to export (so that they are ignored)
	-- notFoundList - filled in with all the objects that are missing
	--------------------------------------------------------------
	fn GetMissing exportobjs:  = 
	(
		pushPrompt "Finding objects that need to be exported..."
		
		local idxFragment = getattrindex "Gta Object" "Is Fragment"
		local notFoundList = #()

		for map in RsMapGetMapContainers() where map.is_exportable() do 
		(
			RsMapSetupGlobals map

			local mapObjectList = RsMapGeometry.RsFilterExportModels map.objects

			-- get a list of geometry-object filenames:
			local exportPath = RsConfigGetMapStreamDir() + "maps/" + RsMapName

			local geomFileList = getfiles (exportPath + "/*.?dr.zip")
			geomFileList = for filename in geomFileList collect (toLower (RsRemovePathAndExtension filename))

			-- get a list of fragment objects and append
			local fragmentFileList = getfiles (exportPath + "/*.?ft.zip")
			fragmentFileList = for filename in fragmentFileList collect (toLower (RsRemovePathAndExtension filename))

			-- Add in the object that are about to be exported:
			if (exportObjs != unsupplied) do 
			(
				for obj in exportObjs where (getattrclass obj == "Gta Object") do 
				(
					local objName = toLower obj.name
					
					if (getattr obj idxFragment == true) then 
					(
						append fragmentFileList objName
					) 
					else 
					(
						append geomFileList objName
					)
				)
			)

			-- Check to see which objects are missing:
			for obj in mapObjectList where (getattrclass obj == "Gta Object") do 
			(
				local objName = toLower obj.name

				if (getattr obj idxFragment == true) then 
				(
					if finditem fragmentFileList objName == 0 then 
					(
						append notFoundList obj
					)
				) 
				else 
				(
					if finditem geomFileList objName == 0 then 
					(
						append notFoundList obj
					)
				)
			)
		)
		
		popPrompt()

		return notFoundList
	),

	--------------------------------------------------------------
	-- brings up a dialog of the objects that need exporting
	--------------------------------------------------------------
	fn checkMissing exportobjs = 
	(
		global RsDialogCountVal = 30
		local retVal = true
		
		local notFoundObjList = RsMapGeometry.getMissing exportObjs:exportObjs
		
		if (notFoundObjList.count != 0) do 
		(
			global RsDialogList = for obj in notFoundObjList collect obj.name

			rollout RsMissingObjs "These objects aren't exported. Add them to export?"
			(
				listbox lstMissing items:RsDialogList selection:0
				button btnYes "Yes" width:100 pos:[30,150]
				button btnNo "No" width:100 pos:[150,150]
				button btnCancel "Cancel" width:100 pos:[270,150]
				timer tmrCount

				on btnYes pressed do 
				(
					::RsDialogReturnVal = #yes
					DestroyDialog RsMissingObjs
				)	

				on btnNo pressed do 
				(
					::RsDialogReturnVal = #no
					DestroyDialog RsMissingObjs
				)	

				on btnCancel pressed do 
				(
					::RsDialogReturnVal = #cancel
					DestroyDialog RsMissingObjs
				)	
				
				fn setTimeBtn = 
				(
					btnNo.text = "No (" + (RsDialogCountVal as string) + ")"
				)

				on tmrCount tick do 
				(
					if RsDialogCountVal == 0 then 
					(
						::RsDialogReturnVal = #no
						DestroyDialog RsMissingObjs
					) 
					else 
					(
						::RsDialogCountVal -= 1
						setTimeBtn()
					)
				)

				on RsMissingObjs open do 
				(
					setTimeBtn()
				)
			)
			CreateDialog RsMissingObjs width:400 modal:true
			
			case RsDialogReturnVal of 
			(
				#yes:
				(
					join exportobjs notFoundObjList
				)
				#no:()
				#cancel:
				(
					RsMapExportCancelled = true
					retVal = false
				)
			)
		)

		return retVal
	),

	--------------------------------------------------------------------------
	-- Creates Asset Pack XML
	--------------------------------------------------------------------------
	fn CreateGeometryAssetPack modelsin allmodels parentTxdStruct outFileName = (

		inputobjlist = #()
		txdlist = #()
		txdtexmaplistnostrip = #()
		txdtexmaplist = #()
		txdtexmapTypelist = #()
		txdmaxsizelist = #()
		txdisbumplist = #()
		txdusagelist = #()

		-- indices we'll need for determining object type
		idxFragment = getattrindex "Gta Object" "Is Fragment"
		idxTxd = getattrindex "Gta Object" "TXD"
		idxPackTextures = getattrindex "Gta Object" "Pack Textures"

		local result = true
		local dirTargetFolder = (RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/")
		local geometryAssetPackFile = AP3AssetFile()
		geometryAssetPackFile.Initialize filename:outFileName

		RsGetInputObjectList allmodels inputobjlist -- All non packed tetxured objects
		RsGetSortedTxdList allmodels txdlist -- All txds for give objects
		
		for txdname in txdlist do 
		(
			texmaplistnostrip = #()
			texmaplist = #()
			texmapTypeList = #()
			maxsizelist = #()
			isbumplist = #()
			usagelist = #()

			-- get texmap list for all objects that use given txd
			RsGetTexMapsByTxdName texmaplist maxsizelist isbumplist usagelist txdname srcobjlist:inputobjlist texmaplistnostrip:texmaplistnostrip texmaptypelist:texmapTypeList
			
			append txdtexmaplistnostrip texmaplistnostrip
			append txdtexmapTypelist texmapTypeList
			append txdtexmaplist texmaplist
			append txdmaxsizelist maxsizelist
			append txdisbumplist isbumplist
			append txdusagelist usagelist
		)
		
		local idxNewDLC = getattrindex "Gta Object" "New DLC"		
		
		for i = 1 to modelsin.count do (

			model = modelsin[i]		
			
			-- If a DLC project then only export stuff with New DLC ticked.
			local isGtaObj = (getattrclass model == "Gta Object")				
			local exportThisModelGeometry = true
			if (isGtaObj and RsIsDLCProj()) do
			(
				exportThisModelGeometry = getattr model idxNewDLC
			)		

			if (exportThisModelGeometry) do
			(					
				-- Ensure we don't have a reference object.
				RsAssert (classof model != RsInternalRef) message:"Internal Error: RsInternalRef should not export geometry!"
				RsAssert (classof model != InternalRef) message:"Internal Error: InternalRef should not export geometry!"
				RsAssert (classof model != RsRefObject) message:"Internal Error: RsRefObject should not export geometry!"
				RsAssert (classof model != XRefObject) message:"Internal Error: XRefObject should not export geometry!"
				
				local isFragment = getattr model idxFragment
				local geometryFilename = dirTargetFolder + "/" + model.name
				case isFragment of
				(
					true: geometryFilename = geometryFilename + ".ift.zip"
					false: geometryFilename = geometryFilename + ".idr.zip"
				)
				local geometryZipElement = ( geometryAssetPackFile.AddZipArchive geometryFilename )
				local geometryDirectory = dirTargetFolder + "/" + model.name
				geometryAssetPackFile.AddDirectory geometryZipElement geometryDirectory						
				
				if getattrclass model == "Gta Object" then (

					-- If we're packing all textures with the object...
					if getattrclass model == "Gta Object" and getattr model idxPackTextures == true then (	

						local texmaplistnostrip = #()
						local texmaplist = #()
						local texmapTypelist = #()
						local maxsizelist = #()
						local isbumplist = #()

						-- DHM FIX ME: this sucks; we're always fetching textures from objects.
						local allTexModels = RsGetHierarchyToLookForTextures model
						for currentobj in allTexModels do
							RsGetTexMapsFromObjNoStrip currentobj texmaplistnostrip maxsizelist isbumplist maptypelist:texmapTypelist

						texmaplist = copy texmaplistnostrip #nomap
						RsStripPaths texmaplist

						-- At this point we need to remove any textures from the above lists that have been promoted up.
						if RsProcessGTXDDependencies then 
						(
							modelTxdNameLower = toLower (getattr model idxTxd)
							for i = 1 to parentTxdStruct.mapTxdList.count do
							(
								if ( 0 == stricmp parentTxdStruct.mapTxdList[i] modelTxdNameLower ) do
								(
				
									for j = 1 to parentTxdStruct.promotedTextureList[i].count do
									(
					
										result = findItem texmaplist parentTxdStruct.promotedTextureList[i][j]
										if ( result != 0 ) do
										(
											if (texmaplistnostrip[result] != undefined) do deleteItem texmaplistnostrip result
											if (texmaplist[result] != undefined) do deleteItem texmaplist result
											if (texmapTypelist[result] != undefined) do deleteItem texmapTypelist result
											if (maxsizelist[result] != undefined) do deleteItem maxsizelist result
											if (isbumplist[result] != undefined) do deleteItem isbumplist result
											if (usagelist[result] != undefined) do deleteItem usagelist result
										)
									)
								)
							)
						)
					
						for i = 1 to texmaplist.count do
						(
							local texmapname = texmaplist[i]
							local texmapfilename = texmaplistnostrip[i]
							local mapType = texmapTypelist[i]
							
							-- GD: Light textures are not found in the drawable dictionary and must go into the TXD
							if "LightMap"==mapType then
								continue
													
							local extension = getFilenameType texmapfilename
							local textureFilename = ""
							if ( matchPattern texmapname pattern:"*_pal" ) then
								textureFilename = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(texmapname) + RsMapExportTintTextureExtension)
							else
							(
								case extension of
								(
									RsMapExportTextureExtensionPassthrough:
										textureFilename = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(texmapname) + RsMapExportTextureExtensionPassthrough)
									default:
										textureFilename = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(texmapname) + RsMapExportTextureExtension)
								)
							)
							
							local textureTcsFilename = RsConfigGetStreamDir() + "/maps/tcls/" + texmapname + ".tcl"
							geometryAssetPackFile.AddFile geometryZipElement textureTcsFilename
						)

					-- Else only pack textures that do not exist in the parent txd 	 
					) 
					else 
					(
						local objtexmaplist = #()
						local objtexmaplistnostrip = #()
						local objmaxsizelist = #()
						local objisbumplist = #()
						local objMapTypeList = #()
						local txdnames = #()

						-- DHM FIX ME: this sucks; we're always fetching textures from objects.
						-- DHM FIX ME: this sucks; we're always fetching textures from objects.
						local allTexModels = RsGetHierarchyToLookForTextures model
						for currentobj in allTexModels do
							RsGetTexMapsFromObjNoStrip currentobj objtexmaplistnostrip objmaxsizelist objisbumplist maptypelist:objMapTypeList

						objtexmaplist = copy objtexmaplistnostrip #nomap
						RsStripPaths objtexmaplist

						hitxdname = RsLowercase (getattr model idxTxd)
						append txdnames hitxdname
						local allTexModels = RsGetHierarchyToLookForTextures model
						for currentobj in allTexModels do
						(
							txdname = RsLowercase (getattr currentobj idxTxd)
							if txdname != undefined then (
								if findItem txdnames txdname == 0 then append txdnames txdname
							)
						)

						-- Fetch our parent TXDs texture list
						if RsProcessGTXDDependencies then 
						(
							parenttexmaplist = #()
							for txdname in txdnames do (
								RsGetTxdParentTextureList txdname parenttexmaplist
							)
						)

						texmaplistnostrip = #()
						texmaplist = #()
						mapTypeList = #()
						maxsizelist = #()
						isbumplist = #()
						usagelist = #()					

						for txdname in txdnames do (

							TxdNum = finditem txdlist txdname

							if TxdNum != 0 then (

								texmaplistnostrip = texmaplistnostrip + txdtexmaplistnostrip[TxdNum]
								texmaplist = texmaplist + txdtexmaplist[TxdNum]
								mapTypeList = mapTypeList + txdtexmapTypelist[TxdNum]
								maxsizelist = maxsizelist + txdmaxsizelist[TxdNum]
								isbumplist = isbumplist + txdisbumplist[TxdNum]
								usagelist = usagelist + txdusagelist[TxdNum]
							)
						)				

						-- At this point we need to remove any textures from the above lists that have been promoted up.
						if RsProcessGTXDDependencies then 
						(
							modelTxdNameLower = toLower (getattr model idxTxd)
							for i = 1 to parentTxdStruct.mapTxdList.count do
							(
								if ( 0 == stricmp parentTxdStruct.mapTxdList[i] modelTxdNameLower ) do
								(
								
									for j = 1 to parentTxdStruct.promotedTextureList[i].count do
									(
					
										result = findItem texmaplist parentTxdStruct.promotedTextureList[i][j]
										if ( result != 0 ) do
										(
											if (texmaplistnostrip[result] != undefined) do deleteItem texmaplistnostrip result
											if (texmaplist[result] != undefined) do deleteItem texmaplist result
											if (mapTypeList[result] != undefined) do deleteItem mapTypeList result
											if (maxsizelist[result] != undefined) do deleteItem maxsizelist result
											if (isbumplist[result] != undefined) do deleteItem isbumplist result
											if (usagelist[result] != undefined) do deleteItem usagelist result
										)

										result = findItem objtexmaplist parentTxdStruct.promotedTextureList[i][j]
										if ( result != 0 ) do
										(
											if (objtexmaplistnostrip[result] != undefined) do deleteItem objtexmaplistnostrip result
											if (objtexmaplist[result] != undefined) do deleteItem objtexmaplist result
											if (objMapTypeList[result] != undefined) do deleteItem objMapTypeList result
											if (objmaxsizelist[result] != undefined) do deleteItem objmaxsizelist result
											if (objisbumplist[result] != undefined) do deleteItem objisbumplist result
										)
									)
								)
							)
						)

						for j = 1 to objtexmaplist.count do (

							texmapfilename = objtexmaplistnostrip[j]
							texmapname = objtexmaplist[j]
							maxsize = objmaxsizelist[j]
							mapType = objMapTypeList[j]
							
							local isLightMap = "LightMap"==texmaptype
							addToList = false

							idxFound = finditem texmaplist texmapname

							if idxFound != 0 then (

								-- url:bugstar:1945367 we WANT the light texture to go in the SHARED TXD, and NOT in the drawable.
								if usagelist[idxFound] == 1 and not isLightMap then (

									addToList = true	
								)
							)
							-- Post-process, don't add textures that are in our parent txd
							if RsProcessGTXDDependencies then 
							(
								if 0 != findItem parenttexmaplist texmapname then
								(
									addToList = false
								)
							)

							if addToList then (
									local extension = getFilenameType texmapfilename
									local textureFilename = ""
									if ( matchPattern texmapname pattern:"*_pal" ) then
										textureFilename = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(texmapname) + RsMapExportTintTextureExtension)
									else
									(
										case extension of
										(
											RsMapExportTextureExtensionPassthrough:
												textureFilename = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(texmapname) + RsMapExportTextureExtensionPassthrough)
											default:
												textureFilename = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(texmapname) + RsMapExportTextureExtension)
										)									
									)
									
									local textureTcsFilename = RsConfigGetStreamDir() + "/maps/tcls/" + texmapname + ".tcl"
									geometryAssetPackFile.AddFile geometryZipElement textureTcsFilename
							)
						)			
					)
				)
			)
		)
		
		-- Write out AP3 Asset Pack Schedule file.
		geometryAssetPackFile.WriteXmlFile outFileName
		RsMapAddContent RsMapName outFileName
		
		if ( not geometryAssetPackFile.ValidateXml() ) then
		(
			gRsULog.LogError "Failed to create TXD Asset Pack XML.  See errors above."
			result = false
		)
		
		result
	),

	--------------------------------------------------------------
	-- preinstance the passed in model set and destroy the source files
	--------------------------------------------------------------
	fn ResourcifyModels modelsin allmodels parentTxdStruct = 
	(
		pushPrompt "Resourcifying models..."
		
		-- Create the script
		xmlFileName = RsConfigGetScriptDir() + RsMapName + "/assetpack_geometry.xml"	
		RsMakeSurePathExists xmlFileName

		RsMapGeometry.CreateGeometryAssetPack modelsin allmodels parentTxdStruct xmlFileName
		
		popPrompt()

		return true
	),
	
	--
	-- name: CreateCustomRagebuilderScripts
	-- desc: Create our custom Ragebuilder scripts to be included in our vehicle 
	--       IFT/IDR files for conversion.
	--
	fn RsMapDealWithCustomRagebuilderScripts needsScripts exportDir modelname = (

		if needsScripts then
		(
			-- Create Ragebuilder scripts to be included into our independent image.
			luaFileName = exportDir + "/custom.rbs"
			luaFile = openfile luaFileName mode:"w+"
			format "ppu_only_hint(1)\n" to:luaFile
			close luaFile

			luaFileName = exportDir + "/custom_finish.rbs"
			luaFile = openfile luaFileName mode:"w+"
			format "ppu_only_hint(0)\n" to:luaFile
			close luaFile
		)
		else
		(
			local customFiles = getFiles (exportDir + "/custom*.rbs")
			for f in customFiles do deleteFile f
		)
		true
	),	
	
	--
	-- name: SyncModelDependenciesInner
	-- desc: Syncs all model dependencies up front
	--
	fn SyncModelDependenciesInner map models allmodels rootfolder parentTxdStruct &textureExportInfoDictionary rexExportTests:false = 
	(		
		if rexExportTests then return
	
		RsAssert (RsMapContainer == classof map) message:"Invalid RsMapContainer object supplied."
	
		local tcsDir = RsConfigGetTCSMapsRoot()
		
		RsMapExportCancelled = false
		local buildSuccess = true
		
		local inputobjlist = #()
		local txdlist = #()
		local txdtexmaplist = #()
		local txdtexmaptypelist = #()
		local txdmaxsizelist = #()
		local txdisbumplist = #()
		local txdusagelist = #()
		local txdresizeexemptionlist = #()
		local txdtexturetemplatelist = #()
		local txdmaterialpresetlist = #()

		(
			RsGetInputObjectList allmodels inputobjlist
			RsGetSortedTxdList allmodels txdlist

			reducedobjlist = #()

			for obj in inputobjlist do (

				if classof obj != SpeedTree_4 then (

					append reducedobjlist obj
				)				
			)

			for txdname in txdlist do (

				texmaplist = #()
				texmaptypelist = #()
				maxsizelist = #()
				isbumplist = #()
				usagelist = #()
				resizeexemptionlist = #()
				texturetemplatelist = #()
				materialtemplatelist = #()

				RsGetTexMapsByTxdName texmaplist maxsizelist isbumplist usagelist txdname srcobjlist:reducedobjlist resizeexemptionlist:resizeexemptionlist texmaptypelist:texmaptypelist texturetemplatelist:texturetemplatelist materialpresetlist:materialtemplatelist
				
				append txdtexmaplist texmaplist
				append txdtexmaptypelist texmaptypelist
				append txdmaxsizelist maxsizelist
				append txdisbumplist isbumplist
				append txdusagelist usagelist
				append txdresizeexemptionlist resizeexemptionlist
				append txdtexturetemplatelist texturetemplatelist
				append txdmaterialpresetlist materialtemplatelist
			)
		)

		idxFragment = getattrindex "Gta Object" "Is Fragment"
		idxNewFrag = getattrindex "Gta Object" "New Frag"
		idxPackTextures = getattrindex "Gta Object" "Pack Textures"
		idxNewDLC = getattrindex "Gta Object" "New DLC"
		
		local modelCount = models.count		
		local buildSuccess = true
		
		-- Collect list of texture-export info-structs:
		for i = 1 to modelCount while buildSuccess and (RsMapProgress i modelCount) do 
		(
			local model = models[i]		
			exportDir = rootfolder + model.name
				
			local isGtaObj = (getattrclass model == "Gta Object")			
			-- If a DLC project then only export stuff with New DLC ticked.
			local exportThisModelGeometry = true
			if (isGtaObj and RsIsDLCProj()) do
			(
				exportThisModelGeometry = getattr model idxNewDLC
			)			
			
			if isGtaObj and exportThisModelGeometry then 
			(
				local texExportInfoList = #()
				local materialPresetList = #()
				
				if getattr model idxPackTextures == true then 
				(
					RsGetModelTexturesPacked exportDir model &parentTxdStruct tcsDir texExportInfoList materialPresetList
				)
				else if ( ( getattr model idxFragment == true ) or ( getattr model idxNewFrag == true ) ) then 
				(
					RsGetModelTextures exportDir model &parentTxdStruct tcsDir texExportInfoList materialPresetList \
												txdlist txdtexmaplist txdtexmaptypelist txdmaxsizelist txdisbumplist txdusagelist txdresizeexemptionlist txdtexturetemplatelist
				) 
				else 
				(
					RsGetModelTextures exportDir model &parentTxdStruct tcsDir texExportInfoList materialPresetList \
												txdlist txdtexmaplist txdtexmaptypelist txdmaxsizelist txdisbumplist txdusagelist txdresizeexemptionlist txdtexturetemplatelist
				)

				append textureExportInfoDictionary (RsModelTextureInfoList model:model textureInfoList:texExportInfoList materialPresetList:materialPresetList)
			)
		)

		if RsMapExportCancelled do (buildSuccess = false)
		
		if (RsGenerateTCSFiles == true) then
		(
			local tcsFileList = #()		
			for item in textureExportInfoDictionary do 
			(
				for textureInfo in item.textureInfoList do
				(
					local tcsFile = textureInfo.setTcsFileName()
					append tcsFileList tcsFile
				)
			)
			
			local tcsTemplatesDir = RsConfigGetAssetsDir() + "metadata/textures/templates/..."
			append tcsFileList tcsTemplatesDir
			gRsPerforce.syncChanged tcsFileList silent:true showProgress:true progressTitle:"Syncing TCS files"
		)

		return buildSuccess
	),
	
	--------------------------------------------------------------
	-- export the models and fragments for the whole map
	--------------------------------------------------------------
	fn ExportModelsInnerNew map models allmodels rootfolder parentTxdStruct textureExportInfoDictionary rexExportTests:false = 
	(
		RsAssert (RsMapContainer == classof map) message:"Invalid RsMapContainer object supplied."
	
		RsMapExportCancelled = false
		local buildSuccess = true

		local specfilename = sysInfo.tempdir + "spec.xml"
		
		local usedTintMaterials = #()
		local reusedTintMaterials = #()
		
		local hasPalettelist = #()
		
		pushPrompt "Generating tint palettes..."
		
		local palFilesToAdd = #()
		local palFilesToEdit = #()
		local palFilesUserDefinedToSync = #()
		
		-- LPXO: We need to set the MeshTintRexProperty for the LOD chain as a unit.  If this causes a problem I'm going to have to
		-- change the type of rexProperty I'm passing through..
		local idxUserDefinedPal =  getattrindex "Gta Object" "User Defined Palette"
		
		local iLoopModels = ((map.name as string) + " - Model setup export (" + (models.count as string) + " models)")
		gRsUlog.ProfileStart iLoopModels
				
		idxNewDLC = getattrindex "Gta Object" "New DLC"	
		
		for i = 1 to models.count do 
		(			
			local hasPalette = false
			local model = models[i]
			local isGtaObj = (getattrclass model == "Gta Object")
			
			-- If a DLC project then only export stuff with New DLC ticked.
			local exportThisModelGeometry = true
			if (isGtaObj and RsIsDLCProj()) do
			(
				exportThisModelGeometry = getattr model idxNewDLC
			)
			
			if isGtaObj and exportThisModelGeometry do 
			(
				-- ensure that LOD object for that model are picked up and tested for tint
				local allTexModels = RsGetHierarchyToLookForTextures model
				
				local isTintShader = false
                for subModel in allTexModels while (not isTintShader) do
				(
					local matIds = RsGetMatIdsUsedByObj subModel
					local modelMat = subModel.material
					
					if (isKindOf modelMat Multimaterial) then 
					(
						for matId in matIds while (not isTintShader)  do
						(
							local matIdx = findItem modelMat.materialIdList matId
							
							if (matIdx != 0) and (isKindOf subModel.material.materialList[matIdx] material) do 
							(
								isTintShader = RstGetIsTintShader subModel.material.materialList[matIdx]
							)
						)
					)
					else if( isKindOf modelMat material ) then
					(
						isTintShader = RstGetIsTintShader modelMat
					)
				)
                
				if (isTintShader or (getAttr model idxFragment))do 
				(
					if (getattr model idxUserDefinedPal) then 
					(
						hasPalette = true
						local texmaplist = #()
						RsGetTexMapsFromObjNoStrip model texmaplist #() #()
						
						local tintPaletteSourceFilenames = #()
						
						-- There might be a few tint palettes in the materials this object chain uses (L1 etc)
						for texmap in texmaplist do
						(
							if (matchpattern texmap pattern:("*tint_palettes*" + RsMapExportTintTextureSuffix)) do
							(
								appendIfUnique tintPaletteSourceFilenames texmap
							)
						)
                        
						if ( tintPaletteSourceFilenames.count > 0) then
						(
							for tintPal in tintPaletteSourceFilenames do
							(
								-- Add the user defined palette name to a list to get sync'd to make sure it's up to date
								appendIfUnique palFilesUserDefinedToSync tintPal
							)
						)
						else
						(
                            local logMessage = stringStream ""
                            format "User defined tint palette ticked on object % but user defined tint textures are missing in the material." model.name to:logMessage
                            
							gRsULog.LogError (logMessage as String) context:model
						)
					)
					else 
					(

						
						
						local paletteFilename = RsConfigGetMapsTintTexDir() + model.name + RsMapExportTintTextureSuffix
						
						if ( RsFileExists paletteFilename ) then
						(
							setFileAttribute paletteFilename #readOnly false						
							appendIfUnique palFilesToEdit paletteFilename
							deletefile paletteFilename
						)
						else
						(
							appendIfUnique palFilesToAdd paletteFilename
						)
						
						local hasPalette = false
						if RsGenerateAndAssignTexturePalette model paletteFilename usedTintMaterials reusedTintMaterials == true then 
						(
							hasPalette = true					
						)
						else
						-- tint palette not generated so remove from whichever perforce list it was in
						(
							local idx = findItem palFilesToEdit paletteFilename
							if ( idx != 0 ) then
							(
								deleteItem palFilesToEdit idx
							)
							else (
								idx = findItem palFilesToAdd paletteFilename
								if ( idx != 0 ) do ( deleteItem palFilesToAdd idx )
							)
						)

						
						lodGroupCount = 0
						local modellodobjs = RsLodDrawable_SetUserProps model &lodGroupCount
						for lodobj in modellodobjs where lodobj != model do
                        (
							local lodPaletteFilename = RsConfigGetMapsTintTexDir() + lodobj.name + RsMapExportTintTextureSuffix
							
							if ( RsFileExists lodPaletteFilename ) then
							(
								setFileAttribute lodPaletteFilename #readOnly false	
								appendIfUnique palFilesToEdit lodPaletteFilename
								deletefile lodPaletteFilename
							)
							else
							(
								appendIfUnique palFilesToAdd lodPaletteFilename
							)

							if RsGenerateAndAssignTexturePalette lodobj lodPaletteFilename usedTintMaterials reusedTintMaterials == true then 
							(
								hasPalette = true
							)
							else
							(
								-- tint palette not generated so remove from whichever perforce list it was in
								local idx = findItem palFilesToEdit lodPaletteFilename
								if ( idx != 0 ) then
								(
									deleteItem palFilesToEdit idx
								)
								else 
								(
									idx = findItem palFilesToAdd lodPaletteFilename
									if ( idx != 0 ) do ( deleteItem palFilesToAdd idx )
								)
							)
						) -- for lodobjs in modellodobjs
					) -- end if else  (getattr model idxUserDefinedPal)
				) -- end if is isTintShader
			) -- end if isGtaObj
			
			append hasPalettelist hasPalette
		
		) --end for i = 1 to models.count
		gRsUlog.ProfileEnd context:iLoopModels
		
		popPrompt() -- End "Generating tint palettes..." prompt
			

		local syncDepInner = "SyncModelDependenciesInner"
		gRsUlog.ProfileStart syncDepInner
		RsMapGeometry.SyncModelDependenciesInner map models allmodels rootfolder parentTxdStruct &textureExportInfoDictionary
		gRsUlog.ProfileEnd context:syncDepInner									

		if not rexExportTests then
		(
			pushPrompt "Auto-submitting or deleting tint palettes changelist"

			-- Mark the auto-generated palette source textures for add or edit:
			if ( palFilesToAdd.count > 0 ) do (gRsPerforce.add palFilesToAdd silent:true switches:#("-t", "binary+m"))
			if ( palFilesToEdit.count > 0 ) do (gRsPerforce.edit palFilesToEdit silent:true switches:#("-t", "binary+m"))
			-- Sync user defined tint palettes
			if ( palFilesUserDefinedToSync.count > 0) do (gRsPerforce.sync palFilesUserDefinedToSync silent:true)
			
			-- Add new/edited files to changelist
			local allFiles = #()
			join allFiles palFilesToAdd 
			join allFiles palFilesToEdit

			if (allFiles.count > 0) do 
			(
				-- Ensure that checked-out/added files are resolved before checkin, just in case other submits have happened while we were exporting:
				gRsPerforce.resolveToLatest palFilesToEdit	
								
				-- Create new changelist, and add files to it:
				gRsPerforce.addToChangelist map.changelist allFiles silent:true
			)

			popPrompt()
		)

		idxFragment = getattrindex "Gta Object" "Is Fragment"
		idxNewFrag = getattrindex "Gta Object" "New Frag"
		idxDynamic = getattrindex "Gta Object" "Is Dynamic"
		idxPackTextures = getattrindex "Gta Object" "Pack Textures"
		idxTxd = getattrindex "Gta Object" "TXD"
		idxHasUvAnim = GetAttrIndex "Gta Object" "Has UvAnim"
		idxAuthoredOrients = GetAttrIndex "Gta Object" "Authored Orients"
		idxNewAmbient = getattrindex "Gta Object" "Day/Night Ambient"
		idxKeepBoneRot = getattrindex "Gta Object" "Keep Bone Rotations"
		idxGroupName = getattrindex "Gta Object" "groupName"
		idxRemoveDegen = GetAttrIndex "Gta Object" "Remove Degenerate Polys"
		idxWeldWithoutQuant = GetAttrIndex "Gta Object" "Weld Without Quantise"
		idxWeld = GetAttrIndex "Gta Object" "Weld Mesh"
		idxUseWeightedNormals = GetAttrIndex "Gta Object" "Use Weighted Normals"
		
		progressStart "exporting models"
		garbageCollectCount = 0
		local modelCount = models.count
		
		local buildSuccess = true
		
		-- Collect list of texture-export info-structs:

		local exportMainLoop = ((map.name as string) + " - Export (Rex main loop) " + (modelCount as string) + " models")
		gRsUlog.ProfileStart exportMainLoop
		
		for i = 1 to modelCount while buildSuccess and (RsMapProgress i modelCount) do 
		(	
			local lodGroupCount = 0
			local model = models[i]
			
			local texExportInfoList = undefined 
			local materialPresetList = undefined
			for textureInfoStruct in textureExportInfoDictionary 
				while undefined==texExportInfoList do
			(
				if textureInfoStruct.model == model then
				(
					texExportInfoList = textureInfoStruct.textureInfoList
					materialPresetList = textureInfoStruct.materialPresetList
				)
			)
			
			RsSpecularMapHack model model.material

			exportDir = rootfolder + model.name
			RsDeleteDirectory exportDir
			RsDeleteFiles (exportDir + ".?dr")

			select model

			rexReset()
			graphRoot = rexGetRoot()
			
			local isGtaObj = (getattrclass model == "Gta Object")			
			-- If a DLC project then only export stuff with New DLC ticked.
			local exportThisModelGeometry = true
			if (isGtaObj and RsIsDLCProj()) do
			(
				exportThisModelGeometry = getattr model idxNewDLC
				if (not exportThisModelGeometry) do
				(
					gRsULog.LogMessage ("DLC Project but this object is not ticked as New DLC, skipping geometry export: " + model.name)
				)
			)
			
			if (isGtaObj and exportThisModelGeometry) then 
			(
				local needsPPUOnlyRegisterScript = false
				
				--Build Textures.
				if getattr model idxPackTextures == true then 
				(
					RSCreateTexturesFilePackedNew exportDir model tcsDir texExportInfoList
				
				) 
				else 
				(
					RSCreateTexturesFileNew exportDir model tcsDir texExportInfoList
				)

				-------------------------------------------------------------------------------
				-- triggering dump of report file for this rex export.
				if getattr model idxHasUvAnim then 
				(
					rexSetReportFile (exportDir+"/rexReport.xml")
				)

				if ( ( getattr model idxFragment == true ) or ( getattr model idxNewFrag == true ) ) then 
				(
					tunePath = RsConfigGetCommonDir() + "data/fragments/"
					tuneFile = model.name + ".tune" -- (substring model.name 1 (model.name.count-5)) + ".tune"

					safeTunePath = RsMakeBackSlashes tunePath
					safeExportDir = RsMakeBackSlashes exportDir

					makeDir safeExportDir
					copyFile (safeTunePath + tuneFile) (safeExportDir + "\\" + tuneFile) 

					RsTotalSurfProperty = ""

					rexReset()
					graphRoot = rexGetRoot()

					entity = rexAddChild graphRoot "entity" "Entity"
					rexSetPropertyValue entity "OutputPath" exportDir
					rexSetPropertyValue entity "SkipBoundSectionOfTypeFile" "true"
					rexSetPropertyValue entity "EntityWriteBoundSituations" "true"
					rexSetPropertyValue entity "EntityFragmentWriteMeshes" "false"

					local params = #(hasCloth=false, hasOnlyCloth=true)
					TraverseHierarchyRec model CheckForCloth &params
					local hasCloth = params[1]
					local hasOnlyCloth = params[2]

					if hasCloth then
					(
						rexSetPropertyValue entity "EntitySplitLODGroupsByFlags" "true"
						rexSetPropertyValue entity "EntitySplitFlagGroupsToDrawables" "true"

  						rexSetPropertyValue entity "EntityBoundListName" "collisionbounds"
  						rexSetPropertyValue entity "EntityAllowEmptyFragSection" "true"
					)
					else
					(
 						rexSetPropertyValue entity "EntityAllowEmptyFragSection" "false"
					)

					if model.modifiers.count > 0 and classof model.modifiers[1] == Skin then 
					(
						boneroot = rexGetSkinRootBone model
					) 
					else 
					(
						boneroot = model 
					)
					
					RsSetupFragBounds boneroot entity exportDir
					rexSetPropertyValue entity "SurfaceType" RsTotalSurfProperty

					select model

					boneroot = rexGetSkinRootBone model
					if boneroot == undefined then boneroot = model
					select boneroot
					RsCreateSpecFile boneroot specfilename foranim:false formap:true
					select model

					skeleton = rexAddChild entity "skeleton" "Skeleton"
					rexSetPropertyValue skeleton "SkeletonAuthoredOrient" "true"
					rexSetPropertyValue skeleton "OutputPath" exportDir
					--rexSetPropertyValue skeleton "ChannelsToExport" "(transX*;transY*;transZ*;)(rotX;rotY;rotZ;)"
					--rexSetPropertyValue skeleton "ChannelsToExport" "(transX;transY;transZ;)(rotX;rotY;rotZ;)"
					rexSetPropertyValue skeleton "ExportCtrlFile" specfilename
					rexSetPropertyValue skeleton "SkeletonWriteLimitAndLockInfo" "true"
					rexSetPropertyValue skeleton "SkeletonRootAtOrigin" "true"
					rexSetPropertyValue skeleton "SkeletonBoneTypes" (GetToleratedSkelBoneTypeClassIdString())
					rexSetNodes skeleton

					-- RAGE Drawable LOD Support
					local allFragMeshes = #()
					local clothLodGroup = if hasOnlyCloth then "lodgroup" else "lodgroupcloth"
					local params = #(allFragMeshes, lodGroupCount, hasCloth, clothLodGroup)
					TraverseHierarchyRec model SetLinkUserProps &params
					if allFragMeshes.count>1 then 
						lodGroupCount = lodGroupCount+1
--					messagebox (allFragMeshes as string)
					selectMore (GetRootNodes allFragMeshes)

					local exportNodeRotations = not hasCloth
					
					meshobj = rexAddChild entity "mesh" "Mesh"
					rexSetPropertyValue meshobj "OutputPath" exportDir
					rexSetPropertyValue meshobj "ExportTextures" "false"
					rexSetPropertyValue meshobj "MeshForSkeleton" (exportNodeRotations as string)
					rexSetPropertyValue meshobj "MeshAsAscii" exportMeshesAsASCII
					rexSetPropertyValue meshobj "MeshSkinOffset" "false"
					rexSetPropertyValue meshobj "MeshRemoveDegenerates" ((GetAttr model idxRemoveDegen) as string)
					rexSetPropertyValue meshobj "MeshWeldWithoutQuantize" ((GetAttr model idxWeldWithoutQuant) as string)
					rexSetPropertyValue meshobj "MeshWeld" ((GetAttr model idxWeld) as string)
					rexSetPropertyValue meshobj "MeshGenerateTintIndices" (hasPalettelist[i] as string)
					rexSetPropertyValue meshobj "UseWeightedNormals" ((GetAttr model idxUseWeightedNormals) as string)
					
					if getattr model idxNewAmbient or (not RsMapIsGeneric) do 
					(
						rexSetPropertyValue meshobj "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"
					)

					local savesel = selection as array
					local clothMeshes = #()
					TraverseHierarchyRec model CollectClothMeshes &clothMeshes
					if clothMeshes.count>0 then
					(
						RsCloth.SetupClothExpectedVertCount meshobj meshes:clothMeshes
					)
					select savesel
					
					grsulog.logMessage ("mesh and fragment selection:"+((selection as array) as string)) context:meshobj
					rexSetNodes meshobj

					local frag = rexAddChild entity "fragment" "Fragment"
					rexSetPropertyValue frag "OutputPath" exportDir

					rexSetNodes frag

					-- Cloth Support
					local exclusiveClothMeshes = selection as array
					if clothMeshes.count>0 then
					(
						RsCloth.SetupEnvClothForExport (clothMeshes as array) entity meshobj

						if (RsMapIsGeneric) then -- if not, imap will contain the bound info.
							RsCloth.ExportClothCollisionXML (clothMeshes as array) exportDir
					)
					
					-- breakable window
					local glassCollectionParams = #("", "")
					TraverseHierarchyRec model CollectGlassNodeNames &glassCollectionParams
					if glassCollectionParams[1].count>0 then
						rexSetPropertyValue frag "FragmentBreakableGlass" glassCollectionParams[1]
					
					if glassCollectionParams[2].count>0 then
					(
						setUserProp model "glasstype" glassCollectionParams[2]
					)
					
					select model

				) 
				else 
				(

					entity = rexAddChild graphRoot "entity" "Entity"
					rexSetPropertyValue entity "OutputPath" exportDir

					if getattr model idxHasUvAnim then (

						rexSetPropertyValue entity "MeshOptimiseMaterials" "false"
					) else (

						rexSetPropertyValue entity "MeshOptimiseMaterials" "true"
					)

					--local modellodobjs = #()
					-- RAGE Drawable LOD Support - just for root. naimated objects get traversed through above
					local modellodobjs = RsLodDrawable_SetUserProps model &lodGroupCount
					if modellodobjs.count>1 then lodGroupCount = lodGroupCount+1

					local params = #(hasCloth=false, hasOnlyCloth=true)
					TraverseHierarchyRec model CheckForCloth &params
					local hasCloth = params[1]
					local hasOnlyCloth = params[2]

					if getattr model idxDynamic == true or RsIsObjectAnimated model then 
					(

						skeleton = rexAddChild entity "skeleton" "Skeleton"
						rexSetPropertyValue skeleton "SkeletonAuthoredOrient" "true"
						rexSetPropertyValue skeleton "OutputPath" exportDir
						rexSetPropertyValue skeleton "SkeletonWriteLimitAndLockInfo" "true"
						rexSetPropertyValue skeleton "SkeletonRootAtOrigin" "true"
						rexSetPropertyValue skeleton "SkeletonBoneTypes" (GetToleratedSkelBoneTypeClassIdString())

						boneroot = rexGetSkinRootBone model
						if boneroot == undefined then boneroot = model
						select boneroot
						RsCreateSpecFile boneroot specfilename foranim:false formap:true
						select modellodobjs
						rexSetPropertyValue skeleton "ExportCtrlFile" specfilename

						if getattr model idxAuthoredOrients then (

							rexSetPropertyValue skeleton "SkeletonAuthoredOrient" "true"
						) else (

							rexSetPropertyValue skeleton "SkeletonAuthoredOrient" "false"
						)

						rexSetNodes skeleton	

						-- check complexity of SUBMODELS if this is the render mesh tree itsef and not the rig of a skinned mesh
						-- GD: edit 14/04/2011
						-- otherwise check SHADERGROUP COUNT
						local groupName = getAttr model idxGroupName
						if groupName!="DEFAULT" and gRsStatedAnimTool.IsInValidAnimGroup groupName then
						(
							needsPPUOnlyRegisterScript = true
						)
						
						local allLodAndHiearchyMeshes = #()
						local clothLodGroup = if hasOnlyCloth then "lodgroup" else "lodgroupcloth"
						local params = #(allLodAndHiearchyMeshes, lodGroupCount, hasCloth, clothLodGroup)
						TraverseHierarchyRec model SetLinkUserProps &params
					)
					select model
					selectMore modellodobjs
					
					meshobj = rexAddChild entity "mesh" "Mesh"
					rexSetPropertyValue meshobj "OutputPath" exportDir
					rexSetPropertyValue meshobj "ExportTextures" "false"
					rexSetPropertyValue meshobj "TextureOutputPath" (RsConfigGetMapsTexDir())
					rexSetPropertyValue meshobj "MeshAsAscii" exportMeshesAsASCII
					rexSetPropertyValue meshobj "MeshSkinOffset" "false"
					rexSetPropertyValue meshobj "MeshExportTextureList" "false"
					rexSetPropertyValue meshobj "MeshForSkeleton" ((GetAttr model idxKeepBoneRot) as string)
					rexSetPropertyValue meshobj "MeshRemoveDegenerates" ((GetAttr model idxRemoveDegen) as string)
					rexSetPropertyValue meshobj "MeshWeldWithoutQuantize" ((GetAttr model idxWeldWithoutQuant) as string)
					rexSetPropertyValue meshobj "MeshWeld" ((GetAttr model idxWeld) as string)
					rexSetPropertyValue meshobj "UseWeightedNormals" ((GetAttr model idxUseWeightedNormals) as string)
					
					lodIsTreeBillboard = false
					for lodobj in modellodobjs do (
						if RsIsTreeBillboard lodobj lodobj.mat then lodIsTreeBillboard = true
					)
					if RsIsTreeBillboard model model.mat or lodIsTreeBillboard then (
						rexSetPropertyValue meshobj "ForcedAdditionalUVCount" "3"
					)

					if getattr model idxNewAmbient or (not RsMapIsGeneric) then (

						rexSetPropertyValue meshobj "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"
					)
					
					rexSetPropertyValue meshobj "MeshGenerateTintIndices" (hasPalettelist[i] as string)

					-- LPXO: Aside from being sub-optimal, this was causing issues with additional primitives randomly making their way into
					-- the mesh data.  We may need to handle this another way but this isnta good solution.
					/*
					if getattr model idxHasUvAnim then (

						rexSetPropertyValue meshobj "MeshOptimiseMaterials" "false"
					) else (

						rexSetPropertyValue meshobj "MeshOptimiseMaterials" "true"
					)
					*/

					gRsUlog.LogMessage ("rex MESH object input selection:"+(selection as array) as string) context:model
					rexSetNodes meshobj
				)


				buildSuccess = RexExport false (gRsUlog.Filename())
				buildSuccess = gRsULog.ValidateJustErrors()
					
				if buildSuccess do 
				(
					RsMapGeometry.RsMapDealWithCustomRagebuilderScripts needsPPUOnlyRegisterScript exportDir model.name
				)
			)-- end if getattrclass model == "Gta Object" then 

		)
		
		gRsUlog.ProfileEnd context:exportMainLoop
		-- Write out drawable IDE files
		if buildSuccess and not RsMapExportCancelled and not rexExportTests do 
			buildSuccess = RsSceneXmlExportIDEForObject rootfolder

		progressEnd()
		
		
		-- Export textures:
		if buildSuccess and not RsMapExportCancelled do 
		(
			local exportTexturesMsg = ("Export Textures: textureExportInfoDictionary.count = " + (textureExportInfoDictionary.count as string))
			gRsUlog.ProfileStart exportTexturesMsg
			

			local texExportInfoList = #()
			local materialPresetList = #()

			for textureExportInfoStruct in textureExportInfoDictionary do
			(
				for textureInfo in textureExportInfoStruct.textureInfoList do
					append texExportInfoList textureInfo

				for presetInfo in textureExportInfoStruct.materialPresetList do
					append materialPresetList presetInfo
			)
			
			buildSuccess = RsExportMapTextures map texExportInfoList materialPresetList
			
			-- Mark the auto-generated palette source textures for add or edit:
			if ( palFilesToAdd.count > 0 ) do (gRsPerforce.add palFilesToAdd silent:true switches:#("-t", "binary+m"))
			if ( palFilesToEdit.count > 0 ) do (gRsPerforce.edit palFilesToEdit silent:true switches:#("-t", "binary+m"))
			-- Sync user defined tint palettes
			if ( palFilesUserDefinedToSync.count > 0) do (gRsPerforce.sync palFilesUserDefinedToSync silent:true)
			
			-- Add new/edited files to changelist
			local allFiles = #()
			join allFiles palFilesToAdd 
			join allFiles palFilesToEdit

			if (allFiles.count > 0) do 
			(
				-- Ensure that checked-out/added files are resolved before checkin, just in case other submits have happened while we were exporting:
				gRsPerforce.resolveToLatest palFilesToEdit	
								
				-- Create new changelist, and add files to it:
				gRsPerforce.addToChangelist map.changelist allFiles silent:true
			)

			gRsUlog.ProfileEnd context:exportTexturesMsg

			popPrompt()
		)
		
		gc()

		return buildSuccess
	),

	--------------------------------------------------------------
	-- export the geometry of the passed in set
	--------------------------------------------------------------
	fn ExportModels map modelsin allmodels rootfolder parentTxdStruct = 
	(
		RsAssert (RsMapContainer == classof map) message:"Invalid RsMapContainer object supplied."
	
		pushPrompt ("Exporting models... (" + (modelsin.count as string) + " objects)")
		
		local cursel = selection as array

		-- set export options

		local models = #()
		join models modelsin
		
		-- do sync and then export
		local textureExportInfoDictionary = #()
		--local buildSuccess = RsMapGeometry.SyncModelDependenciesInner map models allmodels rootfolder parentTxdStruct &textureExportInfoDictionary
		
		local ExportModelsInnerNewMsg = "ExportModelsInnerNew"
		gRsUlog.ProfileStart ExportModelsInnerNewMsg
		
		buildSuccess = RsMapGeometry.ExportModelsInnerNew map models allmodels rootfolder parentTxdStruct textureExportInfoDictionary

		gRsUlog.ProfileEnd context:ExportModelsInnerNewMsg
		
		clearSelection()
		select cursel
		
		popPrompt()

		return buildSuccess
	),

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn GenerateProxys = 
	(
	
		RsMapExportCancelled = false

		idxFragment = getattrindex "Gta Object" "Is Fragment"

		-- create deletion list

		local miloDeletionList = #()

		for obj in rootnode.children do (

			if classof obj == Gta_MILOTri then (

				append miloDeletionList obj
			)
		)

		miloset = #()

		-- regenerate

		progressStart "generating proxys"

		local miloObjs = for obj in rootnode.children where isKindOf obj Gta_MILO collect obj
		local objCount = miloObjs.count
		
		
		for i = 1 to objCount while (RsMapProgress i objCount) do 
		(
			local obj = miloObjs[i]


			numObjects = 0
			maxObjects = 400

			newobj = Editable_Mesh()				
			newobj.transform = obj.transform
			
			for childobj in obj.children do (
				if classof childobj == Editable_Mesh or classof childobj == Editable_Poly then (

					addToPreview = true

					if getattrclass childobj == "Gta Object" then (

						idxMiloPreview = GetAttrIndex "Gta Object" "Milo Preview"
						addToPreview = GetAttr childobj idxMiloPreview
					)

					if addToPreview then (
						if numObjects < maxObjects then (
							numObjects = numObjects + 1

							try (
								local tmp = copy childobj
								tmp.mat = undefined
								meshop.attach newobj tmp
							)
							catch (
								gRsUlog.LogError ( "GenerateProxy: failed to attach Editable Mesh/Poly " + childobj.name )
							)
						)
					)
				) else if classof childobj == GtaMloPortal then (
					-- Add a marker to portal areas
					newMarker = plane() 
					newMarker.length = 0.1
					newMarker.width = 0.1
					newMarker.lengthsegs = 2
					newMarker.widthsegs = 2
					convertToMesh newMarker
					newMarker.transform = childobj.transform

					try
					(
						meshop.attach newobj newMarker attachMat:#MatToID deleteSourceNode:false
					)
					catch
					(
						gRsUlog.LogError "Error attaching portal marker." context:newobj
						
					)
					delete newMarker

				) else (

					for actualobj in childobj.children do (
						if classof actualobj == Editable_Mesh or classof actualobj == Editable_Poly then (

							addToPreview = true

							if getattrclass actualobj == "Gta Object" then (

								idxMiloPreview = GetAttrIndex "Gta Object" "Milo Preview"
								addToPreview = GetAttr actualobj idxMiloPreview
							)

							if addToPreview then (

								if numObjects < maxObjects then (

									numObjects = numObjects + 1							
									try (
										local tmp = copy actualobj
										tmp.mat = undefined
										meshop.attach newobj tmp 
									)
									catch (
										gRsUlog.LogError ("GenerateProxy: failed to attach Editable Mesh/Poly child: " + actualobj.name) context:actualobj
									)
								)
							)
						) else if classof childobj == GtaMloPortal then (
							newMarker = plane() 
							newMarker.length = 0.1
							newMarker.width = 0.1
							newMarker.lengthsegs = 2
							newMarker.widthsegs = 2
							convertToMesh newMarker
							newMarker.transform = childobj.transform

							meshop.attach newobj newMarker attachMat:#MatToID deleteSourceNode:false

							delete newMarker
						)
					)
				)
			)
			
			tempnewobj = getnodebyname (obj.name + "_milo_") exact:true

			if tempnewobj != undefined then (
				if classof tempnewobj == Col_Mesh then (
					delete tempnewobj 
					tempnewobj = undefined
				) else (
					addmodifier tempnewobj (MeshSelect())
					collapsestack tempnewobj

--					convertto tempnewobj editable_patch
--					convertto tempnewobj editable_mesh

					tempnewobj.mesh = copy newobj.mesh
					local deletionIndex = (finditem miloDeletionList tempnewobj)
					if deletionIndex>0 then
					(
						deleteitem miloDeletionList deletionIndex
					)
					delete newobj
					newobj = tempnewobj
				)
			)

			if tempnewobj == undefined then (

				newobj.name = obj.name + "_milo_"					
			)

			mesh2milo newobj
			append miloset newobj
		)
		
		progressEnd()

		for obj in miloDeletionList do (

			delete obj
		)

		selectionsets["R* MiloMeshes"] = for obj in objects where (isKindOf obj Gta_MILOTri) collect obj

		return (not RsMapExportCancelled)
	),

	--------------------------------------------------------------
	-- export the passed in models and build all the data for a map section
	--------------------------------------------------------------
	fn ExportMap map modelsin allmodels filter:true modelsOut:#() = 
	(
		RsAssert (RsMapContainer == classof map) message:"Invalid RsMapContainer object supplied."
	
		rootfolder = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/"

		if (RsMapGeometry.GenerateProxys()) == false then return false
		RsMapGeometry.RemoveUnused allmodels

		if (true == filter) do
		(
			if (modelsin = RsMapGeometry.RsFilterExportModels modelsin) == false then return false
		)
		
		if modelsin.count == 0 do
		(
			local warnMsg = "RsFilterExportModels returned an empty list - no objects to export!"
			if (RsIsDLCProj()) do
			(
				warnMsg = warnMsg + "  Have you ticked the 'New DLC' flag?"
			)
			gRsULog.LogWarning warnMsg
		)
		
		-- Resolve the promoted textures here so we are only doing it once for the geometry export and pass the 
		-- parentTxd structure into the follow two functions
		txdList = #()
		RsGetSortedTxdList allmodels txdlist -- All txds for give objects

		-- Create structure to load up the parent txd file and find promoted textures
		local parentTxdStruct = ParentTxd()
		if ( RsProcessGTXDDependencies ) then
		(
			parentTxdStruct.Load (RsConfigGetAssetsDir core:true + "/maps/ParentTxds.xml") txdlist
		)
		
		if (RsMapGeometry.ExportModels map modelsin allmodels rootfolder parentTxdStruct) == false then return false
		if (RsMapGeometry.ResourcifyModels modelsin allmodels parentTxdStruct) == false then return false

		join modelsout modelsin 
		return true
	),
	
	--
	-- name: ExportAll
	-- desc: Export all map geometry
	--
	fn ExportAll = 
	(
		local maps = RsGetSceneMaps exportAll:true
		idxNewDLC = getattrindex "Gta Object" "New DLC"
		for map in maps do (
		
			local objectsToExport = #()
			if (RsIsDLCProj() and RsMapType != #interior) then
			(
				objectsToExport = for obj in map.exportObjects where (getattrclass obj == "Gta Object" and getattr obj idxNewDLC == true) collect obj
			)
			else
			(
				objectsToExport = map.exportObjects
			)
			
			RsMapGeometry.ExportMap map objectsToExport map.exportObjects
		)
	),
	
	--
	-- name: ExportMissing
	-- desc: Export all map geometry not previously exported (to stream directory)
	--
	fn ExportMissing = 
	(	local maps = RsGetSceneMaps()
		local notFoundList = RsMapGeometry.GetMissing()
		for map in maps do (
			if ( 0 == notFoundList.count ) then 
			(
				MessageBox "Nothing to export"
				return true
			)
			else 
			(
				RsMapGeometry.ExportMap map notFoundList map.exportObjects
			)
		)
	),
	
	--
	-- name: ExportSelected
	-- desc: Export selected map geometry
	--
	fn ExportSelected = 
	(
		local maps = RsGetSceneMaps()
		local exportsel = selection as array
		for map in maps do (
			if (RsMapGeometry.CheckMissing exportsel) then 
			(
				RsMapGeometry.ExportMap map exportsel map.exportObjects
			)
			else 
			(
				return false
			)
		)
	)

) -- RsMapGeometry struct

-- pipeline/export/maps/mapgeom.ms
