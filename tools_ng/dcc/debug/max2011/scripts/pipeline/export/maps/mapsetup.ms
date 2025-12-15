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
filein "rockstar/util/terrain.ms"
filein "pipeline/export/maps/preview.ms"
filein "pipeline/export/maps/scenexml.ms"
filein "rockstar/helpers/parentiser.ms"
filein "pipeline/util/file.ms"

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
idxDontExport = getattrindex "Gta Object" "Dont Export"

idxGroupLodDistance = getattrindex "Gta Group" "LOD distance"
idxGroupTXD = getattrindex "Gta Group" "TXD"
idxGroupMiloPreview = getattrindex "Gta Group" "Milo Preview"


--
-- name: RsMapDeleteStream
-- desc: Function that will completely delete the maps stream content.
--
-- Assumes that the RsMapSetupGlobals has been invoked correctly.
--
fn RsMapDeleteStream = (

	local streamdir = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/"
	local rubyFileName = RsConfig.toolslib + "/util/data_delete_tree.rb"
	local cmdline = "ruby" + " " + rubyFileName + " -r " + streamdir
	
	format "Command: %\n" cmdline
	if doscommand cmdline != 0 then (
	
		messagebox ( "Failed to delete stream for " + RsMapName )
		return false
	)	

)

--------------------------------------------------------------
-- checks that the map info has been set up
--------------------------------------------------------------
fn RsMapInfoCheck = (

	if RsMapDir == "" or RsMapName == "" then (
	
		messagebox "script error, no info set up"
		return false
	)
	
	return true
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn GetActiveBlock = (

	currentBlock = "unknown"
	
	--MWW 14/1/10: Commenting out script for old attributes.  Will clean up later.
	/*
	for obj in rootnode.children do (
		
		if classof obj == GtaBlock then (
			if (getattr obj (getattrindex "Gta Block" "In Progress")) == true then (
			
				currentBlock = obj.name			
			)
		)
	)
	*/
	
	currentBlock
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

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsCheckShaders objList = (

	progressStart "checking shaders"

	for i = 1 to objList.count do (	
	
		try
		(
			progressUpdate (100.0*i/objList.count)
		)
		catch ()
		
		if getProgressCancel() then throw("progress_cancel")
	
		model = objList[i]
	
		if getattrclass model == "Gta Object" then (
		
			RsCheckAlphaShaders model
		)
	)
	
	progressEnd()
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

	if classof obj == Editable_Mesh or classof obj == Editable_Poly then (

		if isroot then (
		
			objID = "#0"
		) else (

			objID = "#" + ((rexGetBoneHash obj.name) as string)
		)

		setuserprop obj "tag" objID
		RsCurrentTagID = RsCurrentTagID + 1
	) else (
	
		setUserPropBuffer obj ""
	)

	for childobj in obj.children do (
	
		RsSetAnimTagRec childobj
	)
)

fn RsSetAnimTag obj = (

	RsCurrentTagID = 0

	if obj != undefined then (

		RsSetAnimTagRec obj isroot:true
	)
)

fn RsSetParticleBoneTags obj isroot:false = (

	for childobj in obj.children do (

		idxAttach = undefined

		if classof childobj == RAGE_Particle then (

			idxAttach = getattrindex "RAGE Particle" "Attach"
			
		) else if classof childobj == GtaExplosion then (
		
			idxAttach = getattrindex "Gta Explosion" "Attach"
		) else if getattrclass childobj == "Gta Light" then (
		
			idxAttach = getattrindex "Gta Light" "Attach"
		) else if getattrclass childobj == "Gta LightPhoto" then (
			
			idxAttach = getattrindex "Gta LightPhoto" "Attach"
		) else if getattrclass childobj == "Gta Swayable" then (
		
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

fn RsSetupTexturePacking modelsin = (

	idxNoTXD = getattrindex "Gta Object" "No TXD"
	idxTXD = getattrindex "Gta Object" "TXD"
	idxREALTXD = getattrindex "Gta Object" "REALTXD"
	idxPackTextures = getattrindex "Gta Object" "Pack Textures"

	inputobjlist = #()
	txdlist = #()
	txdtexmaplist = #()
	txdmaxsizelist = #()
	txdisbumplist = #()
	txdusagelist = #()
	
	-- Little hack to get around peculiar bug where the first time textures are assigned to
	-- a dx shader they are not picked up by a maxscript call "gettexmap".
	for i = 1 to modelsin.count do (
		if classof modelsin[i].mat == DirectX_9_Shader then (
			--origMat = RsDxRageSwitcheroo modelsin[i]
			RsDxRageSwitcheroo modelsin[i]
			/*
			if origMat != undefined then (
				print ("Switching back material from " + (modelsin[i].mat as string) + " to " + (origMat as string))
				modelsin[i].mat = origMat
				gc()
			)
			*/
		)
	)
			
	if RsPackingForSingleTextures then (
	
		RsGetInputObjectList rootnode.children inputobjlist
		RsGetSortedTxdList rootnode.children txdlist
		
		for txdname in txdlist do (
		
			texmaplist = #()
			maxsizelist = #()
			isbumplist = #()
			usagelist = #()

			RsGetTexMapsByTxdName texmaplist maxsizelist isbumplist usagelist txdname srcobjlist:inputobjlist				
			
			append txdtexmaplist texmaplist
			append txdmaxsizelist maxsizelist
			append txdisbumplist isbumplist
			append txdusagelist usagelist
		)
	)

	progressStart "settings up texpacking"

	for i = 1 to modelsin.count do (

		model = modelsin[i]

		progressUpdate (100.0*i/modelsin.count)
		if getProgressCancel() then throw("progress_cancel")

		if getattrclass model == "Gta Object" then (
					
			valTXD = getattr model idxTXD
			setattr model idxREALTXD valTXD
			setattr model idxNoTXD false
					
			if (getattr model idxFragment) == false	then (
					
				if getattr model idxPackTextures == true then (

	--				print("pack textures: " + model.name)
					--print "SETTING NO TXD AROUND IDX PACKTEXTURE"
					setattr model idxNoTXD true

				) else if (RsPackingForSingleTextures == true) then (

--					objtexmaplist = #()
--					objmaxsizelist = #()
--					objisbumplist = #()
--					RsGetTexMapsFromObjNoStrip model objtexmaplist objmaxsizelist objisbumplist

					txdname = RsLowercase (getattr model idxTxd)

					texmaplist = #()
					maxsizelist = #()
					isbumplist = #()
					usagelist = #()					

					TxdNum = finditem txdlist txdname
					--print "TxdNum"
					--print TxdNum
					--print txdtexmaplist
					if TxdNum != 0 then (

						texmaplist = txdtexmaplist[TxdNum]
						maxsizelist = txdmaxsizelist[TxdNum]
						isbumplist = txdisbumplist[TxdNum]
						usagelist = txdusagelist[TxdNum]
					)

					parenttexmaplist = #()
					RsGetTxdParentTextureList txdname parenttexmaplist
					--print "parenttexmaplist"
					--print parenttexmaplist
					--print "texmaplist"
					--print texmaplist
					usedtexidx = #()						

					for j = 1 to texmaplist.count do (

						texmapname = texmaplist[j]					
						texmapnamestrip = RsStripTexturePath texmapname			
						idxFound = finditem texmaplist texmapnamestrip

						if ( 0 == findItem parenttexmaplist texmapnamestrip) then (
							--print "texmapnamestrip"
							--print texmapnamestrip
							if usagelist[idxFound] != 1 then (							

								append usedtexidx j
							) 
						)
					)
					--print "usedtexidx"
					--print usedtexidx
					if usedtexidx.count == 0 then (

						txdparent = RsGetTxdParent valTXD				
						--print "txdparent"
						--print txdparent
						
						if txdparent == "" then ( 
							setattr model idxNoTXD true
						) else (
						
							setattr model idxREALTXD txdparent
						)
					)
				)			
			)
		)
	)
	
	progressEnd()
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

fn RsPreScanFlagsWithXrefs modelsin = (
	
	idxPriority = getattrindex "Gta Object" "Priority"

	progressStart "settings up xref objects for export"

	for i = 1 to modelsin.count do (

		model = modelsin[i]

		progressUpdate (100.0*i/modelsin.count)	
		if getProgressCancel() then throw("progress_cancel")
		
		if getattrclass model == "Gta Object" then (
		
			if classof model == XRefObject then (
			
				if getlodattrparent model != undefined then (
				
					setattr model idxPriority 0
				)
				
			) else (
			
				setattr model idxPriority 0
			)		
		)
	)
	
	progressEnd()
)

--------------------------------------------------------------
-- make sure any dependant flags are on before continuing with export
--------------------------------------------------------------
fn RsPreScanFlags modelsin = (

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

	-- get the current block
	
	currentBlock = GetActiveBlock()
	
	-- scan through the models
 
	progressStart "settings up objects for export"

	RsPackingForSingleTextures

	for i = 1 to modelsin.count do (

		model = modelsin[i]

		progressUpdate (100.0*i/modelsin.count)
		if getProgressCancel() then throw("progress_cancel")

		if getattrclass model == "Gta Object" then (

			if RsIsAnyLOD model then (
			
				setattr model idxDynamic false
				setattr model idxFragment false
			)
			
			if getlodattrparent model != undefined then (
			
				setattr model idxPriority 0
			)

			RsSetParticleBoneTags model isroot:true

			if getattr model idxBlockID == "unknown" then (
			
				setattr model idxBlockID currentBlock 
			)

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
			
			if getattr model idxAttribute == 2 then (

				if RsIsObjectSmashable model == false then (
				
					setattr model idxAttribute 0
				)
			)
			
			if RsDoesObjUseInstanceShaderOnly model then (
			
				setattr model idxInstanced true	
			) else (
			
				setattr model idxInstanced false
			)
		)
	)
	
	progressEnd()
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsSetupBlockInfo modelsin = (

	objNames = #()
	objList = #()

	idxBlockID = getattrindex "Gta Object" "BlockID"
	idxMemModel = getattrindex "Gta Block" "MemModel"
	idxMemCollision = getattrindex "Gta Block" "MemCollision"
	idxMemTexture = getattrindex "Gta Block" "MemTexture"
	idxNumModels = getattrindex "Gta Block" "NumModels"
	idxNumXrefs = getattrindex "Gta Block" "NumXrefs"

	-- clear all of the blocks details
	for obj in rootnode.children do (
	
		if classof obj == GtaBlock then (
		
			append objNames obj.name
			append objList obj
		
--			setattr obj idxMemModel 0
--			setattr obj idxMemTexture 0
			setattr obj idxMemCollision 0
			setattr obj idxNumModels 0
			setattr obj idxNumXrefs 0
		)
	)
	
	-- go through the objects and add up the block info
	
	for model in modelsin do (

		if getattrclass model == "Gta Object" then (	
		
			blockId = getattr model idxBlockID
			id = finditem objNames blockId
		
			if id != 0 then (

				obj = objList[id]
		
				if classof model == XRefObject then (

					setattr obj idxNumXrefs ((getattr obj idxNumXrefs) + 1)
				) else (

					setattr obj idxNumModels ((getattr obj idxNumModels) + 1)
					setattr obj idxMemCollision ((getattr obj idxMemCollision) + (GetCollPolyCount model))
				)
			)
		)
	)
)

--
-- name: RsMapSetupInfo
-- desc: setup the above variables (used in exporting various info)
--
fn RsMapSetupInfo = (

	allmodels = #()
	RsGetMapObjectsWithXrefs rootnode.children allmodels
	RsPreScanFlagsWithXrefs allmodels

	objList = #()
	RsGetMapObjects rootnode.children objList
	RsPreScanFlags objList
	RsLoadParentFileList RsMapName
	RsSetupTexturePacking objList
		
	true
)


--
-- name: RsMapBuildImage
-- desc: build the map image from stream directory and convert it and IDE/IPL
--
fn RsMapBuildImage rebuild:false = (
	local rubyFileName = RsConfigGetScriptDir() + RsMapName + "/build_image.rb"	
	RsMakeSurePathExists rubyFileName
	local projname = RsConfigGetProjectName()
	local sceneXmlFile = ( RsSceneXmlDefaultFilename RsMapName )
	local rubyFile = openfile rubyFileName mode:"w+"
	
	format "require 'pipeline/config/projects'\n" to:rubyFile
	format "require 'pipeline/gui/exception_dialog'\n" to:rubyFile
	format "require 'pipeline/resourcing/convert'\n" to:rubyFile
	format "require 'pipeline/projectutil/data_convert'\n" to:rubyFile
	format "include Pipeline\n\n" to:rubyFile
	
	format "begin\n" to:rubyFile
	format "\tproject = Pipeline::Config.instance.projects[\"%\"]\n" projname to:rubyFile
	format "\tproject.load_content(nil, Pipeline::Project::ContentType::MAPS | Pipeline::Project::ContentType::OUTPUT)\n" to:rubyFile
	format "\tmap_name = \"%\"\n" RsMapName to:rubyFile
	
	format "\tmap_content_node = project.content.find_first( map_name, \"map\" )\n" to:rubyFile
	format "\tind_output_node = nil\n" to:rubyFile
	
	format "\tmap_output_list = project.content.find_by_script(\"content.name == '\" + map_name + \"' and content.xml_type == 'maprpf'\" )\n" to:rubyFile
	format "\tmap_output_list.each do | map_output_item |\n" to:rubyFile
	format "\t\tind_output_node = map_output_item\n" to:rubyFile
	format "\tend\n\n" to:rubyFile
	
	format "\tgeneric = !map_content_node.exportinstances\n" to:rubyFile
	format "\tstream_dir = (false == generic) ? project.netstream : project.netgenstream\n" to:rubyFile
	format "\tstream_dir = Pipeline::OS::Path.combine(stream_dir, \"maps\", map_name)\n" to:rubyFile
	
	format "\tpack_file_list = Pipeline::OS::FindEx.find_files(stream_dir + \"/*.i*\", false)\n" to:rubyFile
	format "\tpack_file_list.each do | pack_file |\n" to:rubyFile
	format "\t\tind_output_node.add_input(Pipeline::Content::RPF.new( Pipeline::OS::Path.get_basename( pack_file ), Pipeline::OS::Path.get_directory( pack_file ), Pipeline::OS::Path.get_extension( pack_file ), project.ind_target ))\n" to:rubyFile
	format "\tend\n\n" to:rubyFile
	
	-- Add in the SceneXml file (if exists)	
	format "\tif ( File::exists?( '%' ) ) then\n" sceneXmlFile to:rubyFile
	format "\t\tscenenode = Content::File::from_filename( '%' )\n" sceneXmlFile to:rubyFile
	format "\t\tind_output_node.add_input( scenenode )\n" to:rubyFile
	format "\tend\n\n" to:rubyFile
	
	-----------------------------------------------
	-- rebuild gets actually revised in the ruby script so the maxscript flag doesn't matter if it's set to false
	-----------------------------------------------
	format "\tconvert = Pipeline::ConvertSystem.instance()\n" to:rubyFile
	format "\tconvert.setup( project, nil, false, %, false)\n" (rebuild as string) to:rubyFile
	format "\tconvert.build(ind_output_node)\n" to:rubyFile
	
	format "\tconvert_files = []\n" to:rubyFile
	format "\tconvert_files << ind_output_node.filename\n" to:rubyFile
	format "\tif ( map_content_node.exportdefinitions ) then\n" to:rubyFile
	format "\t\tide_filename = OS::Path::replace_ext( ind_output_node.filename, 'ide' )\n" to:rubyFile
	format "\t\tconvert_files << ide_filename\n" to:rubyFile
	format "\tend\n" to:rubyFile
	
	format "\tif ( map_content_node.exportinstances ) then\n" to:rubyFile
	format "\t\tipl_filename = OS::Path::replace_ext( ind_output_node.filename, 'ipl' )\n" to:rubyFile
	format "\t\tconvert_files << ipl_filename\n" to:rubyFile
	format "\tend\n\n" to:rubyFile	
	
	if RsMapHasMetaInfo then
	(
		format "\tconvert_files << %\n" ("\""+RsStatedAnimFilename+"\"") to:rubyFile
	)
	
	format "\tProjectUtil::data_convert_file( convert_files, % )\n" (rebuild as string) to:rubyFile
	
	format "\n\n" to:rubyFile
	format "rescue Exception => ex\n" to:rubyFile
	format "\tPipeline::GUI::ExceptionDialog.show_dialog( ex )\n" to:rubyFile
	format "\texit( 1 )\n" to:rubyFile
	format "end\n\n" to:rubyFile
	
	close rubyFile
	
	local cmdline = "ruby" + " "	
	cmdline = cmdline + rubyFileName

	if doscommand cmdline != 0 then (

		messagebox ("Failed to make image for " + RsMapName )
		return false
	)	
		
	return true
	
)

--------------------------------------------------------------
-- build the map image from stream directory
--------------------------------------------------------------
fn RsMapRebuildImage = (
	
	-- delete platform files from stream folder
	
	--streamdir = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/"
	
	--RsDeleteFiles (streamdir + "*.c??")
	--RsDeleteFiles (streamdir + "*.w??")
	--RsDeleteFiles (streamdir + "*.x??")
	
	-- run build
	
	RsMapBuildImage rebuild:true
)

fn RsConvertAssetsForPreview = (
	luaFileName = RsConfigGetMapStreamDir() + "/rahhhh.rbs"	
	RsMakeSurePathExists luaFileName
	
	luaFile = openfile luaFileName mode:"w+"
	rootDir = RsConfigGetProjDir 1
	
	maxFile = filterString maxFileName "." 
	if RsConfigInfos[RsCurrentConfig].ispc == true then platform = "win32"
	else if RsConfigInfos[RsCurrentConfig].isps3 == true then platform = "ps3"
	else if RsConfigInfos[RsCurrentConfig].isxenon == true then platform = "xenon"
	
	format "require(\"X:\\\TOOLS_RELEASE\\\gta_bin\\\script\\\convert.rbs\")\n\n" to:luaFile
	
	format "myRoot = \"%/patch/maps/%\"\n" rootDir maxFile[1] to:luaFile
	format "set_root_dir(myRoot)\n" to:luaFile
	format "files = find_files(\"*.*\")\n" to:luaFile
	
	format "for key, value in files do\n" to:luaFile
	format "local filename = get_filename_from_path(value)\n" to:luaFile
	format "local basename = remove_extension_from_path(filename)\n" to:luaFile
	format "local ext = get_extension_from_path(filename)\n" to:luaFile
	format "local file = myRoot .. \"\\\\\" .. value\n" to:luaFile
	format "temp = myRoot .. \"\\\\\" .. basename .. \".\" .. get_platform_extension(ext)\n" to:luaFile
	format "convert(file, temp, \"%\")\n" platform to:luaFile	
	format "end" to:luaFile
	
	close luaFile	
		
	cmdline = RsConfigGetBinDir() + RsConfigGetRagebuilder() + " "	
	cmdline = cmdline + luaFileName

	if doscommand cmdline != 0 then (

		messagebox ("error writing assets.  ensure the patch directory is empty")
		return false
	)	
	
)

fn RsUpdateSelectionSetsRec rootobj SelDontExport SelDontAddToIPL = (

	for obj in rootobj.children do (
	
		idxDontExport = -1
		idxDontAddToIPL = -1
		idxDontAddToIDE = -1

		if GetAttrClass obj == "Gta Object" then (
			idxDontExport = GetAttrIndex "Gta Object" "Dont Export"
			idxDontAddToIPL = GetAttrIndex "Gta Object" "Dont Add To IPL"
			idxDontAddToIDE = GetAttrIndex "Gta Object" "Dont Add To IDE"
		)

		if GetAttrClass obj == "GtaAnimHierarchy" then (
			idxDontExport = GetAttrIndex "GtaAnimHierarchy" "Dont Export"
			idxDontAddToIPL = GetAttrIndex "GtaAnimHierarchy" "Dont Add To IPL"
		)

		if idxDontExport != -1 then (
			if GetAttr obj idxDontExport == true then (
				append SelDontExport obj
			)			
		)
		
		if idxDontAddToIDE != -1 then (
			if GetAttr obj idxDontAddToIDE == true then (
				append SelDontExport obj
			)			
		)		

		if idxDontAddToIPL != -1 then (
			if GetAttr obj idxDontAddToIPL == true then (
				append SelDontAddToIPL obj
			)			
		)
		
		RsUpdateSelectionSetsRec obj SelDontExport SelDontAddToIPL
	)
)


--------------------------------------------------------------
-- used by gta3.dle to figure out which objects to export.
-- this is because gta3.dle should be cross project
-- and not rely on specific data
--------------------------------------------------------------
fn RsUpdateSelectionSets = (
	-- make a selection set so that the ide export (gta3.dle) doesnt export specified objects

	SelDontExport = #()
	SelDontAddToIPL = #()

	RsUpdateSelectionSetsRec rootnode SelDontExport SelDontAddToIPL

	selectionsets["GtaDontExport"] = SelDontExport
	selectionsets["GtaIgnore"] = SelDontAddToIPL
)

RsFragmentExtension = "_frag_"
RsFragmentTempExtension = "_fragtemp_"

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsGetNonFragmentName src = (

	if src.count <= RsFragmentExtension.count then (
	
		return src
	)

	foundindex = findstring src RsFragmentExtension
	
	if foundindex == undefined then (
	
		return src
	)

	(substring src 1 (foundindex - 1))
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsGetNonFragmentTempName src = (

	if src.count <= RsFragmentExtension.count then (
	
		return src
	)

	foundindex = findstring src RsFragmentTempExtension
	
	if foundindex == undefined then (
	
		return src
	)

	(substring src 1 (foundindex - 1))
)


--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsResetAllFragments = (

	idxFragment = getattrindex "Gta Object" "Is Fragment"
	idxFragProxy = getattrindex "Gta Object" "Is FragProxy"
	idxDontExport = getattrindex "Gta Object" "Dont Export"
	idxDontAddIPL = getattrindex "Gta Object" "Dont Add To IPL"
	
	-- rename the fragments proxies back to their proper name
	
	for obj in rootnode.children do (
		
		--if classof obj == Dummy then obj = obj.children[1]
		
		if getattrclass obj == "Gta Object" then (
	
			if getattr obj idxFragProxy == true then (
				
				originalName = RsGetNonFragmentTempName(obj.name)
				
				foundNode = getnodebyname (originalName + RsFragmentExtension) exact:true
				
				if foundNode == undefined then (
				
					foundNode = getnodebyname (originalName) exact:true
				)
				
				if foundNode == undefined or getattr foundNode idxFragment == false then (
				
					setattr obj idxFragProxy false
					obj.name = RsGetNonFragmentTempName(obj.name)
				) else (
				
					if classof obj != XrefObject then (

						obj.name = RsGetNonFragmentTempName(obj.name) + RsFragmentTempExtension
						setattr obj idxDontExport true
						setattr obj idxDontAddIPL true
					) 
					--else (
					--
					--	obj.name = RsGetNonFragmentTempName(obj.name)
					--	setattr obj idxDontExport false
					--	setattr obj idxDontAddIPL false					
					--)
				)
			)
		)
	)
	
	-- rename the fragments back to their proper name
	
	for obj in rootnode.children do (
		--if classof obj == Dummy then obj = obj.children[1]
		
		if getattrclass obj == "Gta Object" then (
	
			if getattr obj idxFragment == true then (
	
				obj.name = RsGetNonFragmentName obj.name	
			)
		)
	)
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsBuildFragmRec rootobj parobj = (

	for childobj in parobj.children do (
	
		if isdeleted childobj == false then (
	
			if classof childobj == Editable_Mesh or classof childobj == Editable_Poly then (
		
				newchild = copy childobj
				newchild.material = copy childobj.material
				converttomesh newchild
				attach rootobj newchild	
			)
			
			RsBuildFragmRec rootobj childobj
		)
	)
)

fn RsRemoveAllModifiers obj = (

	modCount = obj.modifiers.count

	for i = 1 to modCount do (
	
		deletemodifier obj (modCount - i +  1)
	)
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsBuildAllFragments = (

	idxFragment = getattrindex "Gta Object" "Is Fragment"
	idxFragProxy = getattrindex "Gta Object" "Is FragProxy"
	idxDontExport = getattrindex "Gta Object" "Dont Export"
	idxDontAddIPL = getattrindex "Gta Object" "Dont Add To IPL"
	
	anyFragments = false
	
	for obj in rootnode.children do (
		if classof obj == Dummy then obj = obj.children[1]
		if obj == undefined then continue
		if getattrclass obj == "Gta Object" then (

			if getattr obj idxFragment == true then (
			
				anyFragments = true
				exit
			)
		)
	)
	
	if anyFragments == false then return true
	
	rebuildFragments = false
	
	if (RsQueryBoxTimeOut "rebuild fragments proxys?" timeout:25) then (
		
		rebuildFragments = true
	)
	
	progressStart "rebuilding fragments"	
	
	for i = 1 to rootnode.children.count do (
	
		obj = rootnode.children[i]
		
		progressUpdate (100.0*i/rootnode.children.count)
	
		if getProgressCancel() then throw("progress_cancel")
	
		if classof obj == Dummy then obj = obj.children[1]
		if obj == undefined then continue
		
		if getattrclass obj == "Gta Object" then (

			if getattr obj idxFragment == true then (

				sourceName = RsGetNonFragmentName obj.name

				newobj = getnodebyname (sourceName + RsFragmentTempExtension) exact:true

				if newobj != undefined and rebuildFragments then (
				
					delete newobj
					newobj = undefined
				)

				if newobj == undefined then (			

					newobj = copy obj
					converttomesh newobj
					newobj.name = sourceName + RsFragmentTempExtension
					RsRemoveAllModifiers newobj
					newobj.material = copy obj.material

					if rebuildFragments then (
					
						RsBuildFragmRec newobj obj
					)

					setattr newobj idxFragProxy true
					setattr newobj idxDontExport false
					setattr newobj idxDontAddIPL false
				)
			)
		)	
	)
	
	progressEnd()
	
	for i = 1 to rootnode.children.count do (
	
		obj = rootnode.children[i]
			
		if classof obj == Dummy then obj = obj.children[1]
		if obj == undefined then continue
		
		if getattrclass obj == "Gta Object" then (

			if getattr obj idxFragment == true then (

				sourceName = RsGetNonFragmentName obj.name
				obj.name = obj.name + RsFragmentExtension

				newobj = getnodebyname (sourceName + RsFragmentTempExtension) exact:true

				if newobj != undefined then (
				
					newobj.name = sourceName
				)
			)
		)	
	)
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsSetupLodGroups children = (

	sourceAll = #()
	sourceAll = sourceAll + children
	modelsAll = #()

	RsGetMapObjects sourceAll modelsAll

	idxTxd = getattrindex "Gta Object" "TXD"
	idxModelGroup = getattrindex "Gta Object" "Model Group"
	idxIsMiloLod = getattrindex "Gta Object" "Is MLO LOD"

	for obj in modelsAll do (

		if getattrclass obj == "Gta Object" then (

			setattr obj idxModelGroup "null"		
		)
	)

	orphanlods = #()

	print("RsSetupLodGroups")

	if RsMapIsGeneric == false then (

		progressStart "setting up lod groups"
	
		for i = 1 to modelsAll.count do (
		
			obj = modelsAll[i]
	
			progressUpdate (100.0*i/modelsAll.count)
			if getProgressCancel() then throw("progress_cancel")
	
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
					
						valTxd = getattr obj idxTxd
						setattr obj idxModelGroup (RsLowerCase("sl_" + valTxd))
					
						for childobj in lodChildren do (
					
							if getattrclass childobj == "Gta Object" then (
					
								setattr childobj idxModelGroup (RsLowerCase(obj.name + "_grp"))
							)
						)
					) else (
					
						found = false
						
						valTxd = getattr obj idxTxd
			
						setattr obj idxModelGroup (RsLowerCase("l_" + valTxd))
			
						for orphanset in orphanlods do (
						
							valCheckTxd = getattr orphanset[1] idxTxd
							
							if valCheckTxd == valTxd then (
							
								found = true
								append orphanset obj
							)
						)
						
						if found == false then (
						
							orphanset = #(obj)
							append orphanlods orphanset
						)
						
						------------------------------------------------------------
						-- new code that puts all detail objects into a drawable dictionary
						-- if there are no xrefs
						------------------------------------------------------------
						
						-- to be commented in soon... 9/11/2007
											
						txdname = ""
						detailsIntoModelDictionary = true
						objcount = 0						
						
						for childobj in lodChildren do (
						
							if (IsMapObject childobj) and (getattrclass childobj == "Gta Object") then (
							
								currtxdname = getattr childobj idxTxd
																
								if txdname == "" then (
								
									txdname = currtxdname
								) else if currtxdname != txdname then (
								
									detailsIntoModelDictionary = false
								)
								
								objcount = objcount + 1
							)
						)
						
						if detailsIntoModelDictionary and (objcount > 1) then (
						
							for childobj in lodChildren do (
							
								if (IsMapObject childobj) and (getattrclass childobj == "Gta Object") then (
							
									setattr childobj idxModelGroup (RsLowerCase(obj.name + "_d"))
									
									print (childobj.name + "'s txd set to " + (obj.name + "_d"))
								)
							)
						)
					)
				) 
			)
		)
	
		progressEnd()	
	)
)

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
fn RsCheckAudioMaterials amatfilename = (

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
	RsGetMapObjects rootnode.children objList
	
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

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn RsSetupBlocks doingRefresh = (

	idxBlockID = getattrindex "Gta Object" "BlockID"
	idxBlockIDMilo = getattrindex "Gta MILOTri" "BlockID"

	numObjs = 0
	currObj = 1

	for obj in rootnode.children do (
		
		if getattrclass obj == "Gta Object" then (

			setattr obj idxBlockID ""
			
		) 
		else if getattrclass obj == "Gta MILOTri" then (

			setattr obj idxBlockIDMilo ""
		)			
		else if classof obj == GtaBlock then (
		
			numObjs = numObjs + 1	
		)
	)
	
	firstblock = true
	blkcount = 0
	blksmin = [0,0,0]
	blksmax = [0,0,0]

	-- LPXO: For some reason this causes all floating panels to vanish and not come back
	-- despite us using it in many other places.  It is likely because it is a nested progress bar.  
	-- Just be warned if you uncomment this and trailing progressEnd() below
	--progressStart "setting up blocks"

	for i = 1 to rootnode.children.count do (
		
		obj = rootnode.children[i]
	
		if classof obj == GtaBlock then (
		
			blkcount = blkcount + 1
			halfWidth = obj.plane.width / 2.0
			halfHeight = obj.plane.length / 2.0
			inverseTransform = inverse obj.transform

			blkmin = [-halfWidth,-halfHeight,0] * obj.transform
			blkmax = [halfWidth,halfHeight,0] * obj.transform
					
			if firstblock then (
			
				firstblock = false
				blksmin	= blkmin
				blksmax	= blkmax
			)
			
			for j = 1 to 2 do (
			
				if blkmin[j] < blksmin[j] then (
					
					blksmin[j] = blkmin[j]
				)
				
				if blkmax[j] > blksmax[j] then (
					
					blksmax[j] = blkmax[j]
				)
			)
		
			progressUpdate (100.0*currObj/numObjs)
			if getProgressCancel() then throw("progress_cancel")
			currObj = currObj + 1
		
			shouldFreeze = getattr obj (getattrindex "Gta Block" "Freeze")
		
			for gtaobj in rootnode.children do (
			
				try
				(
					objpos = gtaobj.pos
				)
				catch
				(
					continue
				)
				
				if isproperty gtaobj "pos" == false then continue
			
				if getattrclass gtaobj == "Gta Object" or getattrclass gtaobj == "Gta MILOTri" then (
				
					if RsIsPointInBlock gtaobj.pos halfWidth halfHeight inverseTransform then (
					
						if doingRefresh then (
						
							if shouldFreeze then (
						
								freeze gtaobj
							) else (
							
								unfreeze gtaobj
							)
						)
					
						if getattrclass gtaobj == "Gta Object" then (
						
							setattr gtaobj idxBlockID obj.name
						) else (
						
							setattr gtaobj idxBlockIDMilo obj.name
						)
					)
				)
			)
		)
	)
	
	-- See comment above
	--progressEnd()
	
	local retval = true
	
	if ( 0 == blkcount ) then
	(
		format "No blocks to verify objects against.  Skipping.\n"
	)
	else
	(
		idxDontAddToIPL = GetAttrIndex "Gta Object" "Dont Add To IPL"
		idxHasAnim = GetAttrIndex "Gta Object" "Has Anim"
		idxHasUVAnim = GetAttrIndex "Gta Object" "Has UvAnim"

		global errorobjlist = #()
		global errornamelist = #()

		bufferval = 100.0

		blksmin[1] = blksmin[1] - bufferval
		blksmin[2] = blksmin[2] - bufferval

		blksmax[1] = blksmax[1] + bufferval
		blksmax[2] = blksmax[2] + bufferval

		for gtaobj in rootnode.children do 
		(
			-- Skip objects without a position
			if ( isproperty gtaobj "pos" == false ) then 
				continue

			-- Validate drawables
			if ( "Gta Object" == getattrclass gtaobj ) then 
			(
				if getattr gtaobj idxHasAnim == false and 
					getattr gtaobj idxHasUVAnim == false and 
					getattr gtaobj idxDontAddToIPL == false and 
					getattr gtaobj idxBlockID == "" then 
				(
					if (RsVector2IsGreater gtaobj.pos blksmin and RsVector2IsLess gtaobj.pos blksmax) == false then (

						append errorobjlist gtaobj	
						append errornamelist gtaobj.name
					)
				)
			) 
			else if ( Col_Mesh == classof gtaobj ) then 
			(
				if (RsVector2IsGreater gtaobj.pos blksmin and RsVector2IsLess gtaobj.pos blksmax) == false then (

					append errorobjlist gtaobj	
					append errornamelist gtaobj.name
				)			
			)
		)

		retval = true

		if ( errorobjlist.count > 0 ) then 
		(
			rollout RsMapCritErrors "Cant export ide/ipl because these objects are way outside the blocks"
			(
				listbox lstMissing items:errornamelist
				button btnOK "OK" width:100 pos:[150,150]

				on lstMissing selected item do (

					if (errorobjlist[item] != undefined) then (

						if isdeleted errorobjlist[item] == false then (

							select errorobjlist[item]
						)

						max zoomext sel
					)
				)

				on btnOK pressed do (

					DestroyDialog RsMapCritErrors
				)	
			)

			CreateDialog RsMapCritErrors width:600 modal:true

			retval = false
		)
	)
	
	retval
)


--------------------------------------------------------------
-- first create a list of the root lods and then select all the children
--------------------------------------------------------------
fn RsSelectAllDependentObjects = (

	output = #()

	idxModelGroup = getattrindex "Gta Object" "Model Group"	
	modelgroups = #()

	for obj in selection do (

		if getattrclass obj == "Gta Object" then (

			valModelGroup = getattr obj idxModelGroup

			if valModelGroup == "null" then (

				append output obj
			) 
			else if finditem modelgroups valModelGroup == 0 then (

				append modelgroups valModelGroup
			)
		) else (
		
			append output obj
		)
	)

	totalObjectList = #()
	RsGetMapObjects rootnode.children totalObjectList		

	for obj in totalObjectList do (

		if getattrclass obj == "Gta Object" then (

			valModelGroup = getattr obj idxModelGroup
	
			if finditem modelgroups valModelGroup != 0 then (
	
				append output obj
			)
		)
	)
	
	select output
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
-- name: RsMapExportIDEOnly
-- desc: Export the maps IDE file
--
fn RsMapExportIDEOnly = (

	RsUpdateSelectionSets()
	RsMakeSurePathExists (RsConfigGetMapStreamDir() + "maps/" + RsMapName)
	RsDeleteFiles RsMapIdeFilename
	
	-------------------------------------------------------------------------
	-- IDE Export
	-------------------------------------------------------------------------
	RsSceneXmlExportIDE()

	return true
)

--
-- name: RsMapExportIDEIPL
-- desc: Export the maps IDE and IPL files
--
fn RsMapExportIDEIPL = (

	progressStart "Exporting IDE/IPL..."
	progressUpdate ( 0.0 )
	
	RsUpdateSelectionSets()

	if ( not RsMapIsGeneric ) then
	(
		if ( false == RsSetupBlocks false ) then
		(
			progressEnd()
			return false
		)
	)

	RsMakeSurePathExists (RsConfigGetMapStreamDir() + "maps/" + RsMapName)
	
	amatfilename = (RsConfigGetMapStreamDir() + "amat/" + RsMapName +".amat")
	RsMakeSurePathExists amatfilename
	RsCheckAudioMaterials amatfilename

	RsDeleteFiles RsMapIdeFilename
	RsDeleteFiles RsMapIplFilename

	local totalCount = 2
	progressUpdate (100.0*1/totalCount)
		
	---------------------------------------------------------------------
	-- IDE/IPL5 Export
	---------------------------------------------------------------------
	if ( RsMapIsGeneric ) then
	(
		-- Just export new IDE file.
		RsSceneXmlExportIDE()
	)
	else
	(
		-- Export new IDE/IPL5 file.
		RsSceneXmlExportIDEIPL()
	)		

	progressUpdate (100.0*2/totalCount)
	progressEnd()

	return true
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
-- name: RsPreExport
-- desc: Map exporter pre-export initialisation.
--
fn RsPreExport map docheck:true previewMask:RsMapPreviewAll = (

	RsAssert (RsMapContainer == classof map) message:"Invalid RsMapContainer object supplied."
	
	-- Make sure the network directory exists and can be written to
	dir = RsConfigGetNetworkDir()
	if ( (RsDirectoryWriteable dir) == false ) then (
	
		messageBox ("Unable to write to / access network drive " + dir)
		return false
	)
	
	format "RsPreExport()\n"
	format "\tRsMapContainer : %\n" map
	format "\tdocheck        : %\n" docheck
	format "\tpreviewMask    : %\n" previewMask

	format "All: %\n" RsMapPreviewAll

	RsSelSave = #() + selection

	if ( RsMapSetupGlobals map == false ) then 
		return false

	-- Invoke the max object namespace pass
	RsMapNamespacePass map
	RsResetAllFragments()

	if docheck then (

		if RsCheckMap true == false then return false
	)

	if RsMapSetupInfo() == false then return false


	-- Now we only do the remainder of the PreExport if
	-- we are doing a full preview or regular export.
	if ( ( bit.and previewMask RsMapPreviewAll ) > 0 ) then
	(
		RsDoVisiblePolyCheck map.objects
		RsClearObjectGroupProxies map.objects
		RsCalculateObjectGroupProxies map.objects
		RsSetupLodGroups map.objects
		RsClearPatchDir()
		RsSelectAllDependentObjects()
		RsStoreMiloRoomPos map.objects
		RsCalculateCollisionFromMilo map.objects
		RsRemoveXrefControllers map.objects
	)
	
	-- LPXO: Move to after all pre-export calls so the scenexml data is up to date with lod group and realtxd assignments
	-- Only do the SceneXml export and validation if we are
	-- doing a preview with IDE/IPL or regular export.
	if ( ( bit.and previewMask RsMapPreviewIDEIPL ) > 0 ) then
	(
		RsSceneXmlExport map
		RsSceneXmlValidate()
	)
	true
)

--
-- name: RsPostExport 
-- desc: Map exporter post-export process; resourcing etc.
--
fn RsPostExport map patchExport:false = (
	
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
		
		RsBuildAllFragments()
	)
	
	outputFilename = (RsConfigInfos[RsCurrentConfig].genstreamdir + "mapstats/" + RsMapName + ".csv")
	streamPath = (RsConfigGetMapStreamDir() + "maps/")
	
	RsMakeSurePathExists outputFilename
	RsClearObjectGroupProxies map.objects
	RsResetGroupNames map.objects

	-- New content resourcing calls
	streamDir = RsConfigGetMapStreamDir()
	
	rubyFileName = ((streamDir) + "/mapscript/" + RsMapName + "/" + RsMapName + "_resourcing.rb")
	RsMakeSurePathExists rubyFileName
	print rubyFileName
	rubyMapResourceFile = createfile rubyFileName
	RBGenMapResourcingScriptPre rubyMapResourceFile
	if rubyMapResourceFile != undefined then (
		if RsContentScriptQueue != undefined then (
			for rubyline in RsContentScriptQueue do (
				format rubyline to:rubyMapResourceFile
			)
			RBGenResourcingScriptPost rubyMapResourceFile
			if patchExport == true then (
				RBGenResourcingScriptPatch rubyMapResourceFile
			)
			
			close rubyMapResourceFile
			cmdline = "ruby " + rubyFileName

			if doscommand cmdline != 0 then (

				messagebox "Failed to build resources"
				return false
			)
		)
	)
	else (
		messagebox ("No resource script has been generated.  Check " + rubyFileName + " is writable.  Your dildo has not been created")
	)
	
	-- Clear the script line queue
	RsContentScriptQueue = #()
	
	true
)

-- pipeline/export/maps/mapsetup.ms
