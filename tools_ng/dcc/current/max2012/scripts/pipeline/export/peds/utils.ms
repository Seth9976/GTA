--
-- File:: pipeline/export/peds/utils.ms
-- Description:: Ped/player exporter utilities.
--
-- Author:: David Muir <david.muir@rockstarnorth.com>
-- Date:: 9 April 2010
--
global PlayerNamePrefix = "Player*"
global CSName = "CS_*"
global DefaultXML = "5_Male"

global RsTextureList = #()
global RsTextureLoad = "targa file (*.tga)|*.tga|bitmap file (*.bmp)|*.bmp"
global RsSupressWarnings = false
global RsPedResourceQueue = #()
global RsPedTypeDontAskAgain = false

-- Flag to see if we should be generating TCS files. RDR3 doesn't require .tcs files to be generated if they are using a material preset template.
global RsGeneratePedTCSFiles = (RsProjectConfig.GetBoolParameter "Enable Max Ped TCS Generation")
global RsToolsCurrentLabelName = "tools_current"

-- flags for avoiding multiple reads of ped's meta file.
global RsPedTxdParents = #()
global RsPedTxdChildren = #()
global RsPedTxdList = #()
global RsPedTxdListInitialised = false

-- Used to read in xml file for export type overrides
global RsPedInfoList = #()
struct RsPedInfo 
(
	name = "", 
	type = "", 
	file = "", 
	splitSkel = false,
	streamedProps = false,
	useBlendWriteBuffer = false
)

global gPedTextureExportOps

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------
--filein "pipeline/util/file.ms" -- loaded on startup by startup.ms
filein "pipeline/export/peds/ruby_script_generator.ms"
filein "pipeline/util/cloth.ms"
filein "pipeline/export/peds/ruby_script_generator.ms"
filein "pipeline/export/rb_image.ms"
filein "pipeline/util/cloth.ms"
filein "pipeline/util/rb_script_generator.ms"
filein "pipeline/util/skinutils.ms"
filein "pipeline/util/texturemetatag_utils.ms"
filein "pipeline/util/p4_utils.ms"
filein "pipeline/export/AP3Asset.ms"

-----------------------------------------------------------------------------
-- Functions
-----------------------------------------------------------------------------

--------------------------------------------------------------
-- 
--------------------------------------------------------------	
fn RsClearPatchFolder = (
	patchDir = RsConfigGetPatchDir()
		
	RsDeleteDirectory patchDir
	
	return true
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------		
fn PropGetActualName objname = (

	namebits = filterstring objname "_"
	newname = ""
	
	for i = 1 to 3 do (
	
		if i <= namebits.count then (
	
			newname += namebits[i]
			
			if i < 3 then newname += "_"
		)
	)
	
	newname
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------		
fn ObjIsProp obj = 
(
	matchPattern obj.name pattern:"p_*"
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------		
fn CountCollision objnode = (

	numBones = 0

	if objnode == undefined then (
	
		return 0
	)

	if classof objnode == Col_Capsule then (
	
		numBones += 1
	)

	for childobj in objnode.children do (
	
		numBones += CountCollision childobj
	)
	
	return numBones
)

fn CheckBones objnode = (

	if classof objnode == Editable_Mesh or classof objnode == Biped_Object or classof objnode == Point then (
	
		objname = RsRemoveSpacesFromString(rslowercase(objnode.name))
	
		if findstring objname "footsteps" == undefined then (
	
			tagval = getuserprop objnode "tag"
			
			if tagval == undefined then (
			
				gRsULog.LogError (objnode.name + " bone not tagged") context:objnode
				return false
			)
		)
	)
	
	if RsSkinUtils.IsBone objnode then
	(
		local theCtrl = objnode.position.controller
		if 	RsSpringPositionController == (classof theCtrl) or
			(position_list == (classof theCtrl) and undefined!=theCtrl[#RsSpring]) then
		setuserprop objnode "exportTrans" true
	)

	for childobj in objnode.children do (
	
		if CheckBones childobj == false then return false
	)

	return true	
)

fn RsCheckTextureNamesOK = (

	-- Check for spaces in texture names
	for texfile in RsTextureList do (

		if matchpattern texfile pattern:"*\* *.tga" do (

			gRsULog.LogError ("Export Failed: Texture name contains a space: \n " + texfile) context:texfile
			return false
		)
	)
	true
)

--
-- name: RsResolvePath
-- desc: Blanket covers both possible directories to avoid having to remember if we are comparing to core or not.
--		 Alot of tcs/tcl files in dlc were being explictly referenced as they were being compared against local not core
--
fn RsResolvePath path = 
(
	path = substituteString path (RsConfigGetAssetsDir()) "$(assets)/"
	path = substituteString path (RsConfigGetAssetsDir core:true) "$(core_assets)/"
	return path
)

struct RsPedTextureExportDetails (

	TextureSourcePathname,
	TextureFileName,
	TCLPathname,
	TCSTemplate,
	TCSPathname,
	TextureExportPathname
)

--------------------------------------------------------------
-- Struct to contain a list of texture and tcs files to add and edit during an entire export
-- to handle texture exports, extra texture export and prop texture exports all together 
--------------------------------------------------------------
struct RsPedTextureExportOps (

	DDSfiles 		= #(),
	TCSfiles		= #(),
	tcsHelper = dotnetclass "RSG.MaxUtils.Textures.TCSHelper", 
	changelistNum,
	TextureExportDetails = #(),

	fn addTextureToExport texfile texName tclfile tcstemplate tcsFile pedName = (
	
		local DDSFilename = texName + ".dds"
		texOutputPathname = RsConfigGetAssetsDir core:false + "characters/textures/" + pedName + "/" + (toLower DDSFilename)
		
		appendIfUnique TextureExportDetails (RsPedTextureExportDetails TextureSourcePathname:texfile TextureFileName:texName \
												TCLPathname:tclfile TCSTemplate:tcstemplate TCSPathname:tcsFile \
												TextureExportPathname:texOutputPathname)
	),

	fn exportTex texExpDetail overwriteTCS = (
		
		RsMakeSurePathExists texExpDetail.TextureExportPathname
		local ddsFileExistsLocally = doesFileExist texExpDetail.TextureExportPathname
		if (ddsFileExistsLocally) then 
		(
			setFileAttribute texExpDetail.TextureExportPathname #readOnly false
			deleteFile texExpDetail.TextureExportPathname				
		)
		appendIfUnique DDSfiles texExpDetail.TextureExportPathname

		RsRexExportTexture texExpDetail.TextureSourcePathname texExpDetail.TextureExportPathname

		-- TCS generation
		local tcsFileExistsLocally = doesFileExist texExpDetail.TCSPathname
		local tcsFileHasResourceTexturesElement = tcsFileExistsLocally and (tcsHelper.HasResourceTexturesElement texExpDetail.TCSPathname)				

		if (tcsFileExistsLocally) then
		(
			setFileAttribute texExpDetail.TCSPathname #readOnly false
			-- Only delete the file if overwriting, as TCS file gets regenerated
			if (overwriteTCS) do ( deleteFile texExpDetail.TCSPathname )
		)
		appendIfUnique TCSfiles texExpDetail.TCSPathname

		if (overwriteTCS or (not tcsFileExistsLocally)) do
		(	
			RsGenerateTemplateReferenceFile texExpDetail.TCSPathname texExpDetail.TCSTemplate sourceTextures:#(texExpDetail.TextureSourcePathname) exportTexture:texExpDetail.TextureExportPathname changelistNum:changelistNum useSCC:false
		)

		if (tcsFileExistsLocally and (not tcsFileHasResourceTexturesElement)) do
		(
			if (texExpDetail.TextureExportPathname == undefined) do
			(
				gRsUlog.LogError("The resourceTextures path is empty. This will generate a bad .tcs file.")
				return false
			)
			if (texExpDetail.TextureSourcePathname == undefined) do
			(
				gRsUlog.LogError("The sourceTextures path is empty. This will generate a bad .tcs file.")
				return false
			)
			if ((findString texExpDetail.TextureSourcePathname "cache" != undefined) or (findString texExpDetail.TextureExportPathname "cache" != undefined)) do
			(
				gRsUlog.LogError("The resource or source texture paths are pointing to the cache! Call over a tools programmer to look at this.\nresourceTexture:" + texExpDetail.TextureExportPathname + "\nsouceTexture:" + texExpDetail.TextureSourcePathname)
				return false
			)

			try(
				tcsHelper.GenerateResourceTexturesElement texExpDetail.TCSPathname #(texExpDetail.TextureSourcePathname) texExpDetail.TextureExportPathname
			)catch(
				gRsUlog.LogError ("Texture template resourceTexture element creation failed for tcs:"+texExpDetail.TCSPathname as string+ \
									" \ntexmap:"+texExpDetail.TextureSourcePathname as string+"\nand dds:"+ \
									texExpDetail.TextureExportPathname as string+"\n due to dotnet exception:"+(getCurrentException()))
			)
		)
		
		-- TCL generation
		tcsreference = RsResolvePath(RsMakeSafeSlashes (RsRemoveExtension texExpDetail.TCSPathname))
		RsGenerateTemplateReferenceFile texExpDetail.TCLPathname tcsreference
		
		format "TCS File: %\n" tcsreference
		format "TCL File: %\n" texExpDetail.TCLPathname
	),
	
	-- Exports each texture in the queue of TextureExportDetails (struct containing texture name, input and output pathnames etc)
	fn exportTextures overwriteTCS:false = (
	
		for textureExportDetail in TextureExportDetails do
		(
			exportTex textureExportDetail overwriteTCS
		)
		
		-- Clear the list of structs of pending textures to export.
		TextureExportDetails = #()
	),
	
	-- Uses the lists to mark for add or edit files, and moves them to the changelist if it is set.
	-- Call this at the very end as the arrays are cleared here.
	fn doPerforceCommands revertUnchanged:false = (
	
		if (TCSfiles.count > 0) do (gRsPerforce.add_or_edit TCSfiles silent:false)
		if (DDSfiles.count > 0) do (gRsPerforce.add_or_edit DDSfiles switches:#("-t", "binary+m") silent:false)	
		local allFiles = TCSfiles + DDSfiles
		if (allFiles.count > 0 and changelistNum != undefined) do (gRsPerforce.addToChangelist changelistNum allFiles silent:true)

		-- Submit or delete changelist
		if (revertUnchanged and changelistNum != undefined) do 
		(
			-- Revert unchanged files
			gRsPerforce.run "revert" #("-a", "-c", (changelistNum as string)) silent:true
		)		
		
		-- Clear arrays
		TCSFiles = DDSFiles = #()
	)	
)

--------------------------------------------------------------
-- Exports extra textures which are supposed to be only ever diffuse
-- so the tcs template is written out manually
--------------------------------------------------------------
fn RsPedExportExtraTextures pedDir tcsDir pedName texmaplist:#() overwriteTCS:false pedPropsExport:false streamedPropExport:false streamedExport:false cutsceneExport:false = 
(
	RsMakeSurePathExists pedDir		
	if RsCheckTextureNamesOK() == false then return false

	filesToExport = #()

	for texture in RsTextureList do
	(
		tfilename = RsLowercase(RsRemovePathAndExtension texture)
		if ( (not pedPropsExport) and (not streamedPropExport)) then
		(
			if ( substring tfilename 1 2 != "p_" ) do
			(
				append filesToExport texture
			)
		)
		else
		(
			if ( substring tfilename 1 2 == "p_" ) do
			(
				append filesToExport texture
			)
		)
	)
	
	join texmaplist filesToExport
	
	for texfile in filesToExport do (
		
		texName = (RsRemovePathAndExtension texfile)

		tclfile = pedDir + texName + ".tcl"		

		-- Only ever diffuse textures for ped variations
		tcsFile = substituteString tcsDir ( RsConfigGetCacheDir() ) ( RsConfigGetAssetsDir core:false + "metadata/textures/" )	
		tcsFile += (RsRemovePathAndExtension texfile) + ".tcs"						
		templateType = if (streamedExport or streamedPropExport or cutsceneExport) then "Streamed/" else "Component/"
		
		--[THP] 11/12/13 Hack for horse .tcs overwrite. This shouldn't be a problem once we implement Material Preset. 
		templateName = "Diffuse"
		if (matchPattern maxFileName pattern:"*Horse*") do 
		(
			templateName = "DiffuseHorse"
		)
		
		tcstemplate = "$(core_assets)/metadata/textures/templates/peds/"+ templateType + templateName
	
		gPedTextureExportOps.addTextureToExport texfile texName tclfile tcstemplate tcsFile pedName
	)
	
	gPedTextureExportOps.exportTextures overwriteTCS:overwriteTCS
	
	true
)

--------------------------------------------------------------
-- SetupAndResourcePedXml
--------------------------------------------------------------	
fn SetupAndResourcePedXml objectName subfolder isPedPropExport texmaplist meshObjs morphobjs:undefined isStreamedExport:false createFragment:true microMorphs:false =
(
	gRsULog.LogMessage ("SetupAndResourcePedXml")
	local assetFile = AP3AssetFile()
	assetFile.Initialize()
	
	local outputFolder = (RsConfigGetCacheDir() + subfolder)
	local pedFolder = (RsConfigGetCacheDir() + subfolder + "/" + objectName + "/")
	
	local streamedAssetFolder = (RsConfigGetCacheDir() + subfolder + "/" + objectName + "/assets/")
	local streamedPedFolder = (RsConfigGetCacheDir() + subfolder + "/" + objectName + "/" + objectName + "/")
	
	local textureDictionaryExt = ".itd.zip"
	local drawableDictionaryExt = ".idd.zip"
	local drawableExt = ".idr.zip"
	local fragmentExt = ".ift.zip"
	local blendshapesExt = ".ibs.zip"
	local clothExt = ".ild.zip"
	
	-- Texture Dictionary
	if isStreamedExport then
	(
		local addedList = #()
		
		for tex in texmaplist do
		(
			local filename = (getFilenameFile tex)
			if not isPedPropExport and matchPattern filename pattern:"p_*" then continue
			
			local foundDupe = false
			
			-- Check for duplicate textures, AP3 doesn't like them!
			for dupe in addedList while not foundDupe do
			(
				if (matchPattern dupe pattern:filename) then
					foundDupe = true
			)
			
			if foundDupe then continue
			append addedList filename
			
			if isPedPropExport then
			(
				-- We only want the diffuse textures to be packed in the TXD
				if matchPattern filename pattern:"*diff*" then
				(
					local textureFile = (pedFolder +  filename + ".tcl")
					if not RsFileExists textureFile then
					(
						local errorMsg = stringStream ""
						format "Could not find texture file: %" textureFile to:errorMsg
						gRsULog.LogError errorMsg
						return gRsULog.Validate()
					)
					
					textureZip = assetFile.AddZipArchive (pedFolder + filename + textureDictionaryExt)
					assetFile.AddFile textureZip textureFile
				)
			)
			else
			(
				local textureFile = (streamedPedFolder + filename + ".tcl")
				if not RsFileExists textureFile then
				(
					local errorMsg = stringStream ""
					format "Could not find texture file: %" textureFile to:errorMsg
					gRsULog.LogError errorMsg
					return gRsULog.ValidateJustErrors()
				)
				
				textureZip = assetFile.AddZipArchive (streamedAssetFolder + "/" + objectName + "/" + filename + textureDictionaryExt)
				assetFile.AddFile textureZip textureFile
			)
		)
	)
	else
	(
		textureZip = assetFile.AddZipArchive (outputFolder + "/" + objectName + textureDictionaryExt) forceCreateIfEmpty:true
		assetFile.AddFilesFromFolder textureZip pedFolder includeExtensions:#("dds", "tcl")
	)
	
	-- Drawable/Cloth Dictionary
	if isStreamedExport then
	(
		if isPedPropExport then
		(
			fileList = getFiles (pedFolder + "*")
			
			for componentMesh in meshObjs do
			(
				local meshName = componentMesh.name
				local component = substring meshName 1 6
				local componentNum = substring meshName 8 10
				
				-- Because of our horrid naming conventions (gone wrong), do this special treatment for wrist meshes, as they're named p_rwrist_006 for example.  
				-- Instead of just being 6 character long e.g p_eyes_002
				if(matchPattern meshName pattern:"*wrist*") then
				(
					component = substring meshName 1 8
					componentNum = substring meshName 10 12
				)

				local wildcard = "*" + component + "_*_" + componentNum + "*"
				
				-- Find all the packed textures needed for this mesh
				local packedTextures = #()
				for file in fileList do
				(
					-- Grab all the component specific textures but ignore the diffuse ones as they will already be packed inside the txd
					if matchPattern file pattern:wildcard and not matchPattern file pattern:"*diff*" then
						append packedTextures file
				)

				drawableDictionaryZip = assetFile.AddZipArchive (pedFolder + meshName + drawableDictionaryExt)
				
				-- Add custom RBS scripts if they exist
				local customRBS = (pedFolder + "custom.rbs")
				local customFinishRBS = (pedFolder + "custom_finish.rbs")
				
				local streamedMeshDir = (pedFolder + meshName)
				assetFile.AddDirectory drawableDictionaryZip streamedMeshDir destination:meshName
				
				for packedTexture in packedTextures do
				(
					assetFile.AddFile drawableDictionaryZip packedTexture destination:meshName
				)
				
				if RsFileExists customRBS then
					assetFile.AddFile drawableDictionaryZip customRBS
				if RsFileExists customFinishRBS then
					assetFile.AddFile drawableDictionaryZip customFinishRBS
			)
		)
		else
		(
			for componentMesh in meshObjs do
			(
				if ObjIsProp componentMesh then continue

				local meshName = componentMesh.name
				local hasCloth = false
				local clothParentLink = undefined
				local zipDestFolder = meshName
				local zipExtension = drawableDictionaryExt
				
				if (RsCloth.IsCloth componentMesh and RsLodDrawable_IsSimulationModel componentMesh) then
				(
					hasCloth = true
					clothParentLink = RsLodDrawable_GetRenderModel componentMesh
					zipDestFolder = clothParentLink.name
					zipExtension = clothExt
				)
				
				drawableDictionaryZip = assetFile.AddZipArchive (streamedAssetFolder +  "/" + objectName + "/" + zipDestFolder + zipExtension)
				
				-- Add custom RBS scripts if they exist
				local customRBS = (pedFolder + "custom.rbs")
				local customFinishRBS = (pedFolder + "custom_finish.rbs")
				
				local streamedMeshDir = (pedFolder + meshName)
				
				if hasCloth then
				(
					streamedMeshDir = (pedFolder + clothParentLink.name+ "/" + meshName)
				)

				-- Pack single .idr for each micro-morph mesh
				if microMorphs then
				(
					local microMorphFolder = (streamedMeshDir + "/micro_morphs/")

					if (doesFileExist microMorphFolder) then
					(
						microMorphFiles = getFiles (microMorphFolder + "*.mesh")
						
						for microMorphFile in microMorphFiles do
						(
							local morphName = RsFileSafeString (getFilenameFile microMorphFile)
							microMorphZip = assetFile.AddZipArchive (streamedAssetFolder + "/" + objectName + "/" + morphName + drawableExt)
							assetFile.AddFile microMorphZip microMorphFile
							
							-- Incredibly hacky way to make an entity.type for the micro morphs
							local morphFolder = (microMorphFolder + morphName)
							local entityFile = morphFolder + "\\entity.type"
							local svaFile = morphFolder + "\\default_sva.sva"
							
							if (doesFileExist entityFile) then
								deleteFile entityFile
							
							if (doesFileExist svaFile) then
								deleteFile svaFile
							
							RsMakeSurePathExists morphFolder
							RsWriteMicroMorphEntityFile morphName entityFile svaFile
							
							assetFile.AddFile microMorphZip entityFile
							assetFile.AddFile microMorphZip svaFile
							
							if RsFileExists customRBS then
								assetFile.AddFile microMorphZip customRBS
							if RsFileExists customFinishRBS then
								assetFile.AddFile microMorphZip customFinishRBS
						)
					)
				)
				
				format " ADDING FILES from folder %\n" streamedMeshDir
				
				assetFile.AddFilesFromFolder drawableDictionaryZip streamedMeshDir destination:zipDestFolder
				
				if RsFileExists customRBS then
					assetFile.AddFile drawableDictionaryZip customRBS
				if RsFileExists customFinishRBS then
					assetFile.AddFile drawableDictionaryZip customFinishRBS
			)
		)
	)
	else
	(
		drawableDictionaryZip = assetFile.AddZipArchive (outputFolder + "/" + objectName + drawableDictionaryExt)
		clothDictionaryZip = assetFile.AddZipArchive (outputFolder + "/" + objectName + clothExt)
		
		for componentMesh in meshObjs do
		(
			if not isPedPropExport and ObjIsProp componentMesh then continue
			local meshDir = (pedFolder + componentMesh.name)
			
			if (RsCloth.IsCloth componentMesh and RsLodDrawable_IsSimulationModel componentMesh) then
			(
				local clothParentLink = RsLodDrawable_GetRenderModel componentMesh
				meshDir = (pedFolder + clothParentLink.name+ "/" + componentMesh.name)
				assetFile.AddDirectory clothDictionaryZip meshDir destination:clothParentLink.name
			)
			else
				assetFile.AddDirectory drawableDictionaryZip meshDir destination:componentMesh.name
		)
	)
	
	-- Blendshapes
	if isStreamedExport then
	(
		
	)
	else
	(
		if morphobjs != undefined and morphobjs.count > 0 then
		(
			blendshapesDictionaryZip = assetFile.AddZipArchive (outputFolder + "/" + objectName + blendshapesExt)
			for morphObj in morphobjs do
			(
				local meshDir = (pedFolder + morphObj.name)
				assetFile.AddFilesFromFolder blendshapesDictionaryZip meshDir
			)
		)
	)
	
	-- Fragment
	if createFragment then
	(
		if isStreamedExport then
		(
			fragmentZip = assetFile.AddZipArchive (streamedAssetFolder + "/" + objectName + fragmentExt)
			assetFile.AddFilesFromFolder fragmentZip streamedPedFolder excludeExtensions:#("dds", "tcl")
		)
		else
		(
			if not isPedPropExport then
			(
				fragmentZip = assetFile.AddZipArchive (outputFolder + "/" + objectName + fragmentExt)
				assetFile.AddFilesFromFolder fragmentZip pedFolder excludeExtensions:#("dds", "tcl")
			)
		)
	)
	
	-- Cache all the .*.zip files we need to build
	join RsPedResourceQueue (assetFile.GetCurrentAssetFiles())
	
	gRsULog.LogMessage ("SetupAndResourcePedXml BuildAssetFiles")
	-- Build out the zips for this resource
	return assetFile.BuildAssetFiles()
)

fn RsWriteMicroMorphEntityFile meshName entityFilename svaFilename =
(
	-- HACK HACK HACK HACK HACK HACK HACK HACK HACK HACK HACK
	-- I hate my life for having to do this.....
	
	local typeFile = createFile entityFilename
	local svaFile = createFile svaFilename
	local svaFilenameNoPath = getFilenameFile svaFilename
	
	format "Version: 103\n" to:typeFile
	format "shadinggroup {\n" to:typeFile
	format "\tshadinggroup {\n" to:typeFile
	format "\t\tCount 1\n" to:typeFile
	format "\t\t\tShaders 1 {\n" to:typeFile
	format "\t\t\t\tVers: 1\t\t\tdefault.sps 1 %.sva\n" svaFilenameNoPath to:typeFile
	format "\t\t\t}\n" to:typeFile
	format "\t}\n" to:typeFile
	format "}\n" to:typeFile
	format "lodgroup {\n" to:typeFile
	format "\tmesh {\n" to:typeFile
	format "\t\toptimize 0\n" to:typeFile
	format "\t\thigh 1\n" to:typeFile
	format "\t\t\t%.mesh 0\n" meshName to:typeFile
	format "\t\t\t9998.000000\n" to:typeFile
	format "\t\tmed none 9998.000000\n" to:typeFile
	format "\t\tlow none 9998.000000\n" to:typeFile
	format "\t\tvlow none 9998.000000\n" to:typeFile
	format "\t\tcenter 0.000000 0.000000 0.000000\n" to:typeFile
	format "\t\tradius 0.000000\n" to:typeFile
	format "\t\tbox 0.000000 0.000000 0.000000 0.000000 0.000000 0.000000\n" to:typeFile
	format "\t}\n" to:typeFile
	format "}\n" to:typeFile
	
	flush typeFile
	close typeFile
	
	format "DiffuseTex {\n" to:svaFile
	format "\tgrcTexture givemechecker\n" to:svaFile
	format "}\n\n" to:svaFile
	format "WetnessMultiplier {\n" to:svaFile
	format "\tfloat 1.000000\n" to:svaFile
	format "}\n\n" to:svaFile
	format "UseTessellation {\n" to:svaFile
	format "\tfloat 0.000000\n" to:svaFile
	format "}\n\n" to:svaFile
	format "HardAlphaBlend {\n" to:svaFile
	format "\tfloat 1.000000\n" to:svaFile
	format "}\n" to:svaFile
	
	flush svaFile
	close svaFile
)

--
--fn:		RsGetPedTcsFilenames
--desc:	Returns a list of filenames in the right texture metadata
--		folder depending on player or component ped export.
--
fn RsGetPedTcsFilenames objectName texPathList streamedExport:false propExport:false streamedPropExport:false cutsceneExport:false = 
(
	local filenameList = #()
	
	local subPath = case of 
	(
		cutsceneExport:			"metadata/textures/cutspeds/"
		streamedExport:			"metadata/textures/streamedpeds/" 
		streamedPropExport:	"metadata/textures/streamedpedprops/"
		propExport:					"metadata/textures/pedprops/"
		Default:						"metadata/textures/componentpeds/"
	)
	
	local assetsDir = ((RsConfigGetAssetsDir core:false) + subPath)
	
	for texPath in texPathList do
	(
		local texName = (RsStripTexturePath texPath)
		local tcsFilename = (assetsDir + objectName + "/" + texName + ".tcs")
		
		RsMakeSurePathExists tcsFilename
		append filenameList tcsFilename
	)
	
	return filenameList
)

--
--fn:		GetTCSDir
--desc:	Returns the TCS directory of the ped being exported
--
fn GetTCSDir objectName streamedExport:false propExport:false streamedPropExport:false cutsceneExport:false = (
	
	dir = RsConfigGetAssetsDir core:false
	if ( true == cutsceneExport ) then
	(
		dir += "metadata/textures/cutspeds/"
	)
	else if ( true == streamedExport ) then
	(
		dir += "metadata/textures/streamedpeds/" 
	)
	else if ( true == streamedPropExport ) then 
	(
		dir += "metadata/textures/streamedpedprops/"
	)
	else if ( true == propExport ) then 
	(
		dir += "metadata/textures/pedprops/"
	)
	else
	(
		dir += "metadata/textures/componentpeds/"
	)
	dir += objectName + "/"		
	RsMakeSurePathExists dir
	
	dir
)

--
-- RsPedCheckTexturePath:
-- 	Check for correct texture path for this project on this file path.
--	If empty array is passed to 'sourcePaths', the generated sourcepath strings can be reused.
fn RsPedCheckTexturePath texmapPath sourcePaths:#() = 
(
	if (sourcePaths.count == 0) do 
	(
		-- Core-project texture-source path:
		append sourcePaths (RsConfigGetPedArtDir Core:True)
		append sourcePaths (RsConfigGetArtDir core:false)
		
		-- Check DLC texture-source path too, if a DLC project is active:
		if (RsIsDLCProj()) do 
		(
			append sourcePaths (RsConfigGetPedArtDir Core:False)
		)
	)
	
	-- Return false if path is undefined, etc:
	if (not isKindOf texmapPath String) do return false
	
	local isValidPath = False
	
	for sourcePath in sourcePaths while (not isValidPath) do 
	(
		-- Find relative path from 'sourcePath' to 'texmapPath':
		local relPath = (pathConfig.convertPathToRelativeTo texmapPath sourcePath)
		
		-- Relative path begins with '.\' if 'texmapPath' is under 'sourcePath':
		isValidPath = (matchPattern relPath pattern:".\\*")
	)
	
	if not isValidPath do (
		ss = stringstream "texture \""
		format "%" texmapPath to:ss
		format "\" not placed under correct texture root(s): " to:ss
		for tsps in sourcePaths do ( format "\"%\"," tsps to:ss )
		format "\nIf they need remapping, please use the texture remapping tool." to:ss

		msg = ss as string;
		gRsULog.LogError msg context:texmapPath
	)		
		
	return isValidPath
)

--------------------------------------------------------------
-- check if the texmaps exist locally
--------------------------------------------------------------
fn RsPedCheckTextures texmaplist = 
(
	result = true

	for i = 1 to texmaplist.count do 
	(
		if doesFileExist texmaplist[i] == false then (
			result = false
			gRsULog.LogError ("Texture doesn't exist locally '" + texmaplist[i] + "'")
		)
		else
		(
			result = RsPedCheckTexturePath texmaplist[i]
		)
	)

	return result
) 

--------------------------------------------------------------
-- export the textures require for specific txd's
--------------------------------------------------------------
fn RsPedExportTextures texPathList isbumplist exportDir objectName texmapobjlist:undefined maptypelist:undefined texturetemplatelist:undefined \
	streamedExport:false propExport:false streamedPropExport:false cutsceneExport:false overwriteTCS:false objDir:"" = 
(	
	if (RsPedCheckTextures texPathList == false) do 
	(
		gRsULog.ValidateJustErrors()
		return false
	)
	
	local bumpFileName
	-- Used to put the .textures file into the proper object dir to stop
	-- overwriting of the .textures in the main ped prop stream folder.
	objDir += "/"
	
	if ( true == streamedExport or true == streamedPropExport ) then
	(
		bumpFileName = objDir + "entity.textures"
	)
	else
	(
		bumpFileName = objDir + objectName + ".textures"
	)
	
	local idxTemplate = getattrindex "Gta Texture" "Processing Template"
	
	-- Check that the tex dimensions are valid
	RsCheckTexDimension texPathList
	
	-- Get list of shared-texture texnames for this ped:
	local SharedTexNames = ::RsPedGetSharedTXDTextures objectName

	-- Convert paths to lowercase texturenames:
	SharedTexNames = for TexPath in SharedTexNames collect (toLower (getFilenameFile TexPath))
	
	if (gRsULog.ValidateJustErrors()) then 
	(				
		RsMakeSurePathExists bumpFileName
		local bumpFile = openfile bumpFileName mode:"w+"
		
		local fileListForScript = ""
		
		local tcsPaths = (RsGetPedTcsFilenames objectName texPathList streamedExport:streamedExport propExport:propExport streamedPropExport:streamedPropExport cutsceneExport:cutsceneExport)
				
		for i = 1 to texPathList.count do 
		(
			local texPath = texPathList[i]
			local texName = RsStripTexturePath texPath	-- Strip paths from texPath for texture-name
			local diffusePath = (filterstring texPath "+")[1]	-- Strip alpha from texPath to give the diffuse
			
			-- Does source texturefile exist?
			if (doesFileExist diffusePath) do 
			(
				local tcsFile = tcsPaths[i]
				local isbump = isbumplist[i]
				
				local outputFile = (exportDir + texName + ".dds")
				local tcloutputfile = (exportDir + texName + ".tcl")
				
				if texmapobjlist != undefined then
				(					
					local texmapobj = texmapobjlist[i]
					local typename = ""
					local tcstemplate = ""
					
					-- AJM: Only check for the template attribute IF it's a new tcs file to get generated,
					-- or we're force overwriting the TCS files, so as not to interfere with TCS template
					-- editing done via other tools
					if ( overwriteTCS or (not doesFileExist tcsFile) ) do
					(
						-- LPXO: With the ped exporter, we need to check if the type has been set
						--	in the texmap's attributes
						local usersettypename = getattr texmapobj idxTemplate
						
						-- If texmap was tagged with a template, use that as the 'typename':
						if ( usersettypename != "" ) then
						(
							typename = usersettypename
							
							-- Resolve typename to an appropriate template-path:
							local templateXML = if streamedExport then "/texture/streamedpedtemplates.xml" else "/texture/componentpedtemplates.xml"
							tcstemplate = RsResolveTypeNameToTemplate typename templatesXmlFilename:( RsConfigGetEtcDir() + templateXML )
						)
						else if (texturetemplatelist != undefined) and (texturetemplatelist[i] != "") then 
						(
							-- Templates are now seperate for streamed and component peds
							pedTemplateType = if (streamedExport or streamedPropExport or cutsceneExport) then "Streamed/" else "Component/"
							
							if (findString texturetemplatelist[i] "/" == undefined) then 
							(
								tcstemplate = (RsConfigGetTCPPedsRoot core:true) + pedTemplateType + texturetemplatelist[i]	
							)
							-- If our path is relative it needs to be applied to the root
							else 
							(
								tcstemplate = (RsConfigGetTCPRoot core:true) + pedTemplateType + texturetemplatelist[i]
							)	
							tcstemplate = RsResolvePath tcstemplate
						)
						else 
						(
							gRsULog.LogError ("No template found for " + texmap + " of type " + maptypelist[i]) context:texmap
						)
					)

					if isbump then 
					(
						format "% { Flags 1 }\n" texName to:bumpFile
					)
					else 
					(			
						format "% \n" texName to:bumpFile
					)
					
					--[THP] 1/24/2014 B*: 1734669 Don't add shared textures to export:
					local bAddTexture = True
					if (findItem SharedTexNames (toLower texName) != 0) do 
					(
						bAddTexture = False
					)
					
					if bAddTexture do
					(
						gPedTextureExportOps.addTextureToExport TexPath TexName TclOutputFile TcsTemplate TcsFile ObjectName
					)
				)
			)
		)			
		gPedTextureExportOps.exportTextures overwriteTCS:overwriteTCS
		
		close bumpFile
		return true
	)
	else return false
)

--
-- name: RsPedCheckTexture
-- desc: Check a texture name and path
--
fn RsPedCheckTexture texmap = (

	-- Array of source paths where textures are allowed,
	-- Must be specified for peds
	local sourceRootPaths = #()
	append sourceRootPaths (RsConfigGetPedArtDir Core:true)
	append sourceRootPaths (RsConfigGetArtDir core:false)
		
	-- Check DLC texture-source path too, if a DLC project is active:
	if (RsIsDLCProj()) do 
	(
		append sourceRootPaths (RsConfigGetPedArtDir Core:false)
	)	

	if not (RsCheckTexturePath texmap sourcePaths:sourceRootPaths) do 
	(

		ss = stringstream "texture \""
		format "%" texmap to:ss
		format "\" not placed under correct texture root(s): " to:ss
		for tsps in sourceRootPaths do ( format "\"%\"," tsps to:ss )
		format "\nIf they need remapping, please use the texture remapping tool: Rs Utils->Rs Material->Texture Path Remap.  You can use Check RS Utils->RS Info->Texture Stats to find objects that use the texture." to:ss

		msg = ss as string;

		gRsUlog.LogError (msg) context:texmap
	)
	
	if matchpattern texmap pattern:"*\* *.tga" do 
	(
		gRsULog.LogError ("Export Failed: Texture name contains a space: \n " + texfile) context:texfile
	)
)

--
-- name: RsPedGetSharedTXDTextures
-- desc: Gets the shared txd hierarchy for this ped then gets the textures
--		 by reading in the xml file for each txd
--
fn RsPedGetSharedTXDTextures pedName = (

	sharedTextureList = #()


	-- hardcoded path check for metafile
	local pedMetaFile = ""

	if 	(gRsCoreBranch.name == "dev_ng") or
		(gRsCoreBranch.name == "dev_temp") or
		(gRsCoreBranch.name == "dev_gen9") or
		(gRsCoreBranch.name == "Japanese_ng") then (
		pedMetaFile = (RsConfigGetExportDir core:true) + "data/peds.pso.meta"
	)else if (gRsCoreBranch.name == "dev") then (
		pedMetaFile = (RsConfigGetCommonDir core:true) + "data/peds.meta"
	)

	txdXMLFileDir = RsConfigGetMetadataDir() + "textures/shared_textures/"
	
	templateDefault = ""
	
	if not RsPedTxdListInitialised then
	(
		-- Default global templates xml file used if none specified
		if ( not doesFileExist pedMetaFile ) then
		(
			gRsPerforce.sync pedMetaFile silent:true 
		)

		gRsPerforce.ShouldGetHeadRevision pedMetaFile

		gRsPerforce.sync (txdXMLFileDir + "...") silent:true
		
		local xmlDoc = XMLDocument()
		xmlDoc.init()

		-- Check the meta file and just add the parent and child links.  Since exporting one ped at a time
		-- just going to get the ped name and find its parent, then check the child array to see if that parent
		-- is parented and so on.
		if ( doesFileExist pedMetaFile ) then
		(
			try
			(
				xmlDoc.loadElement pedMetaFile "txdRelationships"
				local txdNode = xmlDoc.document.DocumentElement
				if txdNode == undefined then
				(
					gRsULog.LogWarning( "Unable to find txdRelationships node in " + pedMetaFile + "." )
				)
				else
				(
					local items = txdNode.childnodes
					if (items != undefined) do
					(
						for i = 0 to ( items.Count - 1 ) do 
						(
							item = items.itemof(i)
							parentNode = RsGetXmlElement item "parent"
							childNode = RsGetXmlElement item "child"	

							append RsPedTxdParents (toLower parentNode.innerText)
							append RsPedTxdChildren (toLower childNode.innerText)
						)
					)
				)
				
				xmlDoc.loadElement pedMetaFile "multiTxdRelationships"
				local multiTxdNode = xmlDoc.document.DocumentElement
				if multiTxdNode == undefined then
				(
					gRsULog.LogWarning( "Unable to find multiTxdRelationships node in " + pedMetaFile + "." )
				)
				else
				(
					local items = multiTxdNode.childnodes
					if ( items != undefined ) do
					(
						for i = 0 to ( items.Count - 1 ) do 
						(
							item = items.itemof(i)
							parentNode = RsGetXmlElement item "parent"
							childNode = RsGetXmlElement item "children"	

							parentName = (toLower parentNode.innerText)						
							local children = childNode.childnodes
							for j = 0 to (children.count - 1) do
							(
								local child = children.itemof(j)
								append RsPedTxdParents parentName
								append RsPedTxdChildren (toLower child.innerText)
							)
						)
					)
				)
				
				-- Get the residentTxd (shared TXD across ALL peds - at very top of peds.meta)
				xmlDoc.loadElement pedMetaFile "residentTxd"
				residentTxdNode = xmlDoc.document.DocumentElement
				residentTxd = (toLower residentTxdNode.innerText)
				if ( residentTxd != "" ) do 
				(
					append RsPedTxdList residentTxd
				)
			)
			catch
			(
				local ex = getCurrentException() as string
				gRsULog.LogError( "Unable to acquire txd relationships in " + pedMetaFile + ".\n" + ex )
				xmlDoc.Release()
				return false
			)
		) 
		else
		(
			gRsULog.LogError (pedMetaFile + " not found even after trying to sync!")
			xmlDoc.Release()
			return false
		)	
	
		if(xmlDoc != undefined) then xmlDoc.Release()
		RsPedTxdListInitialised = true
		
	) -- end if RsPedTxdListInitialised
	
	if ( RsPedTxdParents.count != RsPedTxdChildren.count ) do
	(
		gRsULog.LogError ("Uneven number of parent and children txdRelationships in peds.meta!")
		return false
	)
	
	noMoreTxds = false
	searchName = toLower(pedName)
	idx = 0
	
	if ( (idx = findItem RsPedTxdChildren searchName) == 0 ) then
	(
		-- Log a warning but still continue if a residentTxd was found previously
		-- gRsULog.LogWarning (searchName + " does not appear in txdRelationships in peds.meta!")
		if ( RsPedTxdList.count == 0 ) do return sharedTextureList
	)
	else
	(
		searchName = RsPedTxdParents[idx]
		append RsPedTxdList searchName
	)
	
	-- Loop through to find the ped initially, then search for its parent and again on 
	-- their parent if any, until at top level
	while noMoreTxds == false do
	(		
		if ( (idx = findItem RsPedTxdChildren searchName) != 0 ) then
		(			
			searchName = RsPedTxdParents[idx]
			appendIfUnique RsPedTxdList searchName
		)
		else
		(		
			noMoreTxds = true
		)
	)
	
	artDir = RsConfigGetArtDir()
	
	-- Get the textures from each shared txd
	for txd in RsPedTxdList do
	(
		textureList = ::sharedTextureListXML()
		txdFilename = (txdXMLFileDir + txd + ".xml")

		if ( doesFileExist txdFilename ) then
		(		
			textureList.load txdFilename
			sharedTex = for texNode in textureList.textures collect (substituteString (RsMakeSafeSlashes(toLower texNode.file)) artDir "")
			
			join sharedTextureList sharedTex
		)
		else
		(
			gRsUlog.LogWarning ("Shared txd mentioned in hierarchy but not found: " + txdFilename)
		)
	)	
	sharedTextureList
)


--
-- name: RsPedRemoveSharedTextures
-- desc: Removes shared textures from a texture list so they don't get exported into the ped's txd.
-- 
fn RsPedRemoveSharedTextures &sharedTextureList &texmaplist &maxsizelist &isbumplist &texmapobjlist &maptypelist &texturetemplatelist = (

	textureList = #()
	artDir = RsConfigGetArtDir()
	-- Shared texture list is put into lowercase in RsPedGetSharedTXDTextures, so make a list in lowercase too
	for i = 1 to texmaplist.count do
	(
		textureList[i] = substituteString (RsMakeSafeSlashes(toLower texmaplist[i])) artDir ""
	)
	
	-- Remove from extra textures global list too in here, again make sure slashes
	-- and casing is lower case in a new array but use the index to delete from the 
	-- global array if needed
	extraTextureList = #()
	for j = 1 to RsTextureList.count do
	(
		extraTextureList[j] = substituteString (RsMakeSafeSlashes(toLower RsTextureList[j])) artDir ""	
	)
	
	-- Use index if found to remove from all of the lists
	for k = sharedTextureList.count to 1 by -1 do
	(		
		idx = 0
		if ( ( idx = findItem textureList sharedTextureList[k]) != 0 ) then
		(
			--print ("Found in shared and texture lists: " + sharedTextureList[k])
			
			-- AJM: Delete from textureList too as it's a formatted copy of texmaplist, so as
			-- not to crash when finding other indices in future (bugstar:522610)
			deleteitem textureList idx
			deleteitem texmaplist idx
			deleteitem maxsizelist idx
			deleteitem isbumplist idx
			deleteitem texmapobjlist idx
			deleteitem maptypelist idx			
			deleteitem texturetemplatelist idx			
		)
		
		idx = 0
		if ( ( idx = findItem extraTextureList sharedTextureList[k]) != 0 ) then
		(
			--print ("Found in shared and extra textures lists: " + sharedTextureList[k])
			
			-- AJM:Delete from extraTextureList too as it's a formatted copy of texmaplist, so as
			-- not to crash when finding other indices in future (bugstar:522610)
			deleteitem extraTextureList idx
			deleteitem RsTextureList idx
		)
	)	
)

--
-- name: RsBuildSharedPedTexturesAP3
-- desc: Builds out the shared textures using the AP3 pipeline
--
fn RsBuildSharedPedTexturesAP3 texture_list outputZipFile streamed:false preview:false = (
	
	gRsULog.LogMessage ("RsBuildSharedPedTexturesAP3")
	local assetFile = AP3AssetFile()
	
	assetFile.Initialize()
	local textureArchive = assetFile.AddZipArchive outputZipFile
	for tex in texture_list do assetFile.AddFile textureArchive tex
	
	gRsULog.LogMessage ("before texture BuildAssetFiles")
	local buildResult = assetFile.BuildAssetFiles()
	
	if (buildResult and preview) then
	(
		buildResult = ( 0 == ( AP3Invoke.Convert #(outputZipFile) args:#("--preview") debug:true) )
	)
	
	buildResult
)

--
-- name: RsPedExportSharedTextures
-- desc: Export shared texture dictionary
--
fn RsPedExportSharedTextures outname texmaplist overwriteTCS:false changelistNum:"default" streamed:false preview:false = (

	local assetDir = RsConfigGetAssetsDir core:true
	local tcsDir = assetDir + "metadata/textures/pedshared/"
	local tempBuildDir = (sysInfo.tempdir + "pedshared")
	local outputTextureDir = assetDir + "/characters/textures/shared/"
	
	--B* 1758780
	local artTextureSource = (RsConfigGetArtDir core:true) + "/peds/Ped_Shared_Textures/..."
	gRsPerforce.sync artTextureSource
	
	if streamed then 
	( 
		tcsDir += "streamed/" 
		tempBuildDir += "streamed/"
		outputTextureDir += "streamed/"
	) 
	else 
	( 
		tcsDir += "component/" 
		tempBuildDir += "component/"
		outputTextureDir += "component/"
	)

	-- TCS' go into a subfolder for the shared TXD
	tcsDir += outname + "/"
	tempBuildDir += outname + "/"
	outputTextureDir += outname + "/"
	
	-- Nuke local files if this folder exists already to make sure old stuff isn't picked up
	RsDeleteDirectory tempBuildDir	

	-- This tcs file list is generated from the list of all textures on the vehicle
	tcsFileListFromTexMaps = #()
	-- This list is all the tcs files actually generated, so we don't try and add empty tcs files
	-- if the person doesn't have source textures later
	tcsFilesGenerated = #()

	if ( RsGeneratePedTCSFiles == true ) then
	(
		-- Create list of tcs files for perforce use
		for texMapItem = 1 to texmaplist.count do 
		(
			append tcsFileListFromTexMaps (tcsDir + ( RsStripTexturePath(toLower texmaplist[texMapItem].file) ) + ".tcs")
		)
		if ( tcsFileListFromTexMaps.count > 0 ) do
		(
			RsP4SyncWithForceIfRequired tcsFileListFromTexMaps silent:true		
			-- Mark for edit the tcs files
			if ( true == overwriteTCS ) do
			(
				gRsPerforce.run "edit" tcsFileListFromTexMaps silent:true
			)

			-- Check if any tcs files exist already which haven't been submitted to perforce before
			tcsInP4 = #()
			tcsInP4 = gRsPerforce.exists &tcsFileListFromTexMaps				
			for tcsIdx = 1 to tcsFileListFromTexMaps.count do
			(
				if ( tcsInP4[tcsIdx] == false and ( doesFileExist tcsFileListFromTexMaps[tcsIdx]) ) do 
				(
					-- Hijack the tcsFilesGenerated array to include any to mark for add which
					-- haven't been previously, which later will include any newly generated ones
					-- or edited ones
					appendIfUnique tcsFilesGenerated tcsFileListFromTexMaps[tcsIdx]
				)
			)
		)
	)

	local script_dir = RsConfigGetScriptDir() + "pedsharedtextures/"
	
	filelist = #()
	local streamedArchiveList = #()
	local ddsFileList = #()
	for texnode in texmaplist do (
		texmapname = texnode.file
		typename = texnode.tcs

		texmapname = toLower (RsMakeSafeSlashes texmapname)
		if ( not RsFileExists texmapname ) do	--if it doesnt exist locally, the user needs to check this file as we have already synced to p4
		(
			gRsULog.LogError ("Source texture doesn't exist: " + texmapname +", after a p4 sync. Check your local workstation as this file reference will not export properly.") context:texmapname
			continue
		)

		--valid texture name?
		RsPedCheckTexture texmapname

		--set output paths for dds and tcl
		local pureTexmapname = RsRemovePathAndExtension(texmapname)
		local optionalStreamPath = ""
		if streamed then
		(
			optionalStreamPath = pureTexmapname + "/"
		)
		
		local outputddsname = outputTextureDir + optionalStreamPath + pureTexmapname + ".dds"
		local tcloutputname = tempBuildDir + optionalStreamPath + pureTexmapname + ".tcl"
		RsMakeSurePathExists outputddsname
		append ddsFileList outputddsname

		stripName = RsStripTexturePath(texmapname)		--why do we need to do this if we got just the filename before?
		tcsFile = (tcsDir + stripName + ".tcs")

		if typename == "" then 
		(
			RsResolveTexMapTypeName texmapname
			if ( undefined == typename ) then typename = "Default"
			format "No texture template set, so assigning template %\n" typename
		)
		pedXML = if streamed then "texture/streamedpedtemplates.xml" else "texture/componentpedtemplates.xml"
		tcstemplate = RsResolveTypeNameToTemplate typename templatesXmlFilename:( RsConfigGetEtcDir() + pedXML ) 

		-- If checkbox is ticked then generate as the file will be checked out if it
		-- exists in perforce already, to allow manual overriding of tcs files.
		if ( true == overwriteTCS and RsGeneratePedTCSFiles == true ) then
		(
			RsGenerateTemplateReferenceFile tcsFile tcstemplate changelistNum:changelistNum sourceTextures:#(texmapname)
			appendIfUnique tcsFilesGenerated tcsFile
		)
		else
		(
			if ( false == doesFileExist tcsFile and RsGeneratePedTCSFiles == true ) then
			(
				RsGenerateTemplateReferenceFile tcsFile tcstemplate changelistNum:changelistNum sourceTextures:#(texmapname)
				appendIfUnique tcsFilesGenerated tcsFile
			)
		)

		tcsreference = RsResolvePath (RsMakeSafeSlashes (RsRemoveExtension tcsFile))
		RsGenerateTemplateReferenceFile tcloutputname tcsreference
		
		rexExportTexture texmapname outputddsname raw:true uniLogFile:(gRsUlog.Filename())

		texmaptclname = tempBuildDir + pureTexmapname + ".tcl"
		append filelist texmaptclname

		if not RsFileExists outputddsname then
		(
			gRsULog.LogWarning (outputddsname+" texture not created") context:outputddsname
		)
		else
		(
			gRsPerforce.add_or_edit outputddsname silent:true
			gRsPerforce.addToChangelist changelistNum #(outputddsname) silent:true
		)
		
		--build an archive per texture if streamed == true
		if streamed then
		(
			gRsulog.quietMode = True
			local outputZipFile = (tempBuildDir + pureTexmapname + ".itd.zip")
			if (RsBuildSharedPedTexturesAP3 #(outputddsname, tcloutputname) outputZipFile validateLog:False) then	--add the zip path if it built ok
			(
				append streamedArchiveList outputZipFile
			)
		)
		
	)

	if not gRsulog.ValidateJustErrors() then
		return false

	gRsulog.quietMode = False
	if ( RsGeneratePedTCSFiles == true ) then

	(
		if ( tcsFilesGenerated.count > 0 ) do 
		(
			-- See if any new tcs files were created
			gRsPerforce.add tcsFilesGenerated silent:true

			gRsPerforce.addToChangelist changelistNum tcsFilesGenerated silent:true
		)

		-- Revert unchanged tcs files
		gRsPerforce.run "revert" #("-a", "-c", (changeListNum as string), ( tcsDir + "....tcs" ) ) silent:true
	)
	
	local pedTypeDir = if streamed then "streamedpeds/" else "componentpeds/"
	local outputZipFile = (RsConfigGetExportDir() + "/models/cdimages/" + pedTypeDir + outname + ".itd.zip")
	
	--modify the filelist to be built if we're building streamed archives
	if streamed then
	(
		filelist = streamedArchiveList
		outputZipFile = (RsConfigGetExportDir() + "/models/cdimages/" + outname + ".zip")
	)
	
	-- Check out the .itd.zip file
	gRsPerforce.run "edit" outputZipFile silent:true
	
	-- Build out the AP3 file and resource it
	join filelist ddsFileList
	if (not RsBuildSharedPedTexturesAP3 filelist outputZipFile streamed:streamed preview:preview) then
	(
		local ss = stringStream ""
		format "Failed to build shared texture dictionary" to:ss
		messagebox (ss as string) title:"Ped Exporter Error"
		return false
	)
	
	true	
)

fn BuildAP3PedResource streamedExport pedExport pedName ExportName metaFileName zipFile:"" zipFileDest:"" assetDir:"" patchExport:false cutscenePed:false = 
(
	local buildResult = false	
	local pedAssetFile = AP3AssetFile()
	pedAssetFile.Initialize()	
				
	-- Add the metadata file to the list of files we want to preview
	local pedMetadataFile = RsConfigGetStreamDir()
	if cutscenePed then 
	( 
		pedMetadataFile += "cutspeds/" + metaFileName 
	)
	else if streamedExport then 
	(
		pedMetadataFile += "streamedpeds/" + metaFileName
	)
	else	
	(
		pedMetadataFile += "componentpeds/" + metaFileName
	)
	
	if pedExport then
	(
		pedZip = pedAssetFile.AddZipArchive zipFile

		-- Filter out the prop resources
		local pedResources = for pedResource in RsPedResourceQueue where not (matchPattern (RsRemovePathAndExtension pedResource) pattern:"p_*") collect pedResource
		local buildArguments = #()
		
		if streamedExport then
		(
			-- Because we could be building a per-component export, we need to find our files manually instead of using the RsPedResourceQueue because it will only be a couple asset zips.
			local iftAsset = assetDir + "/assets/" + ExportName + ".ift.zip"
			local zipAssetDir = assetDir + "/assets/" + ExportName + "/"
			
			-- Could be doing a DLC outfit export, which has no fragment
			if ( RsFileExists iftAsset ) do
			(
				pedAssetFile.AddFile pedZip iftAsset
			)
			pedAssetFile.AddDirectory pedZip zipAssetDir destination:zipFileDest
			
			-- Make sure to "rebuild" streamed peds, the dependencies might not work correctly if we are exporting per-component
			append buildArguments "--rebuild"
		)
		else
		(
			-- Filter out the prop resources
			local pedResources = for pedResource in RsPedResourceQueue where not matchPattern pedResource pattern:"*_p.*" collect pedResource

			for pedResource in pedResources do
			(
				if ( RsFileExists pedResource ) do
				(
					pedAssetFile.AddFile pedZip pedResource
				)
			)
		)
			
		-- Make sure to "rebuild" the asset files because of 
		buildResult = pedAssetFile.BuildAssetFiles arguments:buildArguments
		
		if buildResult and patchExport then
		(
			local files = #()
			append files pedMetadataFile
			append files zipFile
			
			buildResult = ( 0 == ( AP3Invoke.Convert files args:#("--preview") debug:true) )
			
			if not buildResult then
				gRsULog.LogError "Failed to build ped resources"
		)
	)
	else
	(
		propZip = pedAssetFile.AddZipArchive zipFile
		
		if streamedExport then
		(
			local filesToAdd = getFiles ( assetDir + "/*.i*" )
			for propResource in filesToAdd do
				pedAssetFile.AddFile propZip propResource destination:zipFileDest
		)
		else
		(
			local propResources = for propResource in RsPedResourceQueue where matchPattern propResource pattern:"*_p.*" collect propResource
			
			for propResource in propResources do
				pedAssetFile.AddFile propZip propResource
		)
		
		buildResult = pedAssetFile.BuildAssetFiles()
		
		if buildResult and patchExport then
		(
			local files = #()
			append files pedMetadataFile
			append files zipFile
			
			buildResult = ( 0 == ( AP3Invoke.Convert files args:#("--preview") debug:true) )
			
			if not buildResult then
				gRsULog.LogError "Failed to build prop resources"
		)
	)

	buildResult
)
--------------------------------------------------------------
--
--------------------------------------------------------------			
fn getTexFromDirectory dir texlist recursive:true searchString:undefined = (

	filenames = getfiles (dir + "*.tga")
	
	for filename in filenames do 
	(
		if(undefined==searchString or (undefined != findstring filename searchString)) then
			append texlist filename
	)
	
	dirs = getDirectories (dir + "*")
	
	if recursive then
	(
		for dir in dirs do 
		(
			getTexFromDirectory dir RsTextureList recursive:recursive searchString:searchString
		)
	)
)

--------------------------------------------------------------
-- 
--------------------------------------------------------------
fn CountFragBones objnode = (

	numBones = 0

	if objnode == undefined then (
		return 0
	)

	if classof objnode != Col_Capsule then (
		if objnode.name != "Char Footsteps" then (
			numBones += 1
		)
	)

	for childobj in objnode.children do (
		numBones += CountFragBones childobj
	)
	return numBones
)

--@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
-- Resourcing
--@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

--
-- name: RsPedCreateCustomRagebuilderScripts
-- desc: Create our custom Ragebuilder scripts to be included in our streamedpeds 
--       IDD files for conversion.
--
fn RsPedCreateCustomRagebuilderScripts outputDir useHeadBlends:false reducedSkels:false useBlendWriteBuffer:false useMicroMorphs:false = (

	--format "Writing out custom Ragebuilder scripts...\n"
	RsMakeSurePathExists outputDir

	-- Create Ragebuilder scripts to be included into our independent image.
	luaFileName = RsMakeBackSlashes( outputDir + "custom.rbs" )
	--format "\t%\n" luaFileName
	luaFile = openfile luaFileName mode:"w+"
	if reducedSkels then
		format "enable_frag_matrixset( 0 )\n" to:luaFile
	else
	(
		format "set_auto_texdict( true )\n" to:luaFile
		if useHeadBlends then (
			format "head_blend_geometry( 1 )\n" to:luaFile
		)
		if useBlendWriteBuffer then (
			format "head_blend_write_buffer( 1 )\n" to:luaFile
		)
		if useMicroMorphs then (
			format "micro_morph_mesh( 1 )\n" to:luaFile
		)
	)

	close luaFile

	luaFileName = RsMakeBackSlashes( outputDir + "custom_finish.rbs" )
	--format "\t%\n" luaFileName
	luaFile = openfile luaFileName mode:"w+"
	if reducedSkels then
		format "enable_frag_matrixset( 1 )\n" to:luaFile
	else
	(
		format "set_auto_texdict( false )\n" to:luaFile
		if useHeadBlends then (
			format "head_blend_geometry( 0 )\n" to:luaFile
		)
		if useBlendWriteBuffer then (
			format "head_blend_write_buffer( 0 )\n" to:luaFile
		)
		if useMicroMorphs then (
			format "micro_morph_mesh( 0 )\n" to:luaFile
		)
	)

	close luaFile
	true
)

--
-- name: RsWeaponExtractZIP
-- desc: Extract the ped component, the ped prop, and the ped streamed ZIP into the stream.
--
fn RsPedExtractAllZIPs =
(
	local rbFileName = RsConfigGetScriptDir() + "peds/ped_zip_extract.rb"
	RsMakeSurePathExists rbFileName
	
	if querybox "Do you wish to get latest before extracting?" then
	(
		if ( 0 != ( RsPedScriptGenerator.ExtractAllPedZIP rbFileName true) ) then
		(
			messageBox "Failed to extract the ped props ZIP." 
			return false
		)	
	)
	else
	(
		if ( 0 != ( RsPedScriptGenerator.ExtractAllPedZIP rbFileName false) ) then
		(
			messageBox "Failed to extract the ped props ZIP." 
			return false
		)	
	)
	
	true
)

--
-- name: RsWeaponExtractRPF
-- desc: Extract the ped component RPF into the stream.
--
fn RsPedExtractComponentZIPs =
(
	local rbFileName = RsConfigGetScriptDir() + "componentpeds/ped_zip_extract.rb"
	RsMakeSurePathExists rbFileName
	
	if querybox "Do you wish to get latest before extracting?" then
	(
		if ( 0 != ( RsPedScriptGenerator.ExtractComponentZIP rbFileName true) ) then
		(
			messageBox "Failed to extract the componentpeds ZIP." 
			return false
		)	
	)
	else
	(
		if ( 0 != ( RsPedScriptGenerator.ExtractComponentZIP rbFileName false) ) then
		(
			messageBox "Failed to extract the componentpeds ZIP." 
			return false
		)	
	)
	
	true
)

--
-- name: RsWeaponExtractRPF
-- desc: Extract the ped prop RPF into the stream.
--
fn RsPedExtractPropZIPs =
(
	local rbFileName = RsConfigGetScriptDir() + "pedprops/ped_zip_extract.rb"
	RsMakeSurePathExists rbFileName
	
	if querybox "Do you wish to get latest before extracting?" then
	(
		if ( 0 != ( RsPedScriptGenerator.ExtractPropZIP rbFileName true) ) then
		(
			messageBox "Failed to extract the ped props ZIP." 
			return false
		)	
	)
	else
	(
		if ( 0 != ( RsPedScriptGenerator.ExtractPropZIP rbFileName false) ) then
		(
			messageBox "Failed to extract the ped props ZIP." 
			return false
		)	
	)
	true
)

--
-- name: RsPedExtractStreamedZIPs
-- desc: Extract the ped streamed ZIP into the stream.
--
fn RsPedExtractStreamedZIPs =
(
	local rbFileName = RsConfigGetScriptDir() + "streamedpeds/ped_zip_extract.rb"
	RsMakeSurePathExists rbFileName
	
	if querybox "Do you wish to get latest before extracting?" then
	(
		if ( 0 != ( RsPedScriptGenerator.ExtractStreamedZIP rbFileName true) ) then
		(
			messageBox "Failed to extract the streamedpeds ZIP." 
			return false
		)	
	)
	else
	(
		if ( 0 != ( RsPedScriptGenerator.ExtractStreamedZIP rbFileName false) ) then
		(
			messageBox "Failed to extract the streamedpeds ZIP." 
			return false
		)	
	)
	
	true
)

--
-- name: RsPedExtractExpressionRPF
-- desc: Extract the expressions RPF into the stream.
--
fn RsPedExtractExpressionRPF =
(
	local rbFileName = RsConfigGetScriptDir() + "expressions/expressions_extract.rb"
	RsMakeSurePathExists rbFileName

	RsDeleteFiles (RsConfigGetCacheDir() + "expressions/*.*")
	
	if querybox "Do you wish to get latest before extracting?" then
	(
		if ( 0 != ( RsPedScriptGenerator.ExtractExpressionsRPF rbFileName true) ) then
		(
			messageBox "Failed to extract the ped expression RPF." 
			return false
		)	
	)
	else
	(
		if ( 0 != ( RsPedScriptGenerator.ExtractExpressionsRPF rbFileName false) ) then
		(
			messageBox "Failed to extract the ped expression RPF." 
			return false
		)	
	)
	
	true
)

--
--fn	RsPedSceneXmlExport
--desc	Exports scene xml for a character and checks out for edit/marks for add
--
fn RsPedSceneXmlExport objectName playerExport cutsceneExport changelistNum: = (
	
	local sceneXmlFilename = RsConfigGetAssetsDir() + "characters/" 
	if ( true == cutsceneExport ) then
	(
		sceneXmlFilename += "cutspeds/"
	)
	else if ( true == playerExport ) then
	(
		sceneXmlFilename += "streamedpeds/"
	)
	else
	(
		sceneXmlFilename += "componentpeds/"
	)
	sceneXmlFilename += objectName + ".xml"
	
	format "Character SceneXml: %\n" sceneXmlFilename
	RsMakeSurePathExists sceneXmlFilename
	
	gRsPerforce.readOnlyP4Check #(sceneXmlFilename) exclusive:true
	
	SceneXmlReloadCfg()
	

	local switches = #()
	if (changelistNum != unsupplied and changelistNum != undefined) then
	(
		switches = #("-c", changelistNum as string)
	)

	gRsPerforce.sync sceneXmlFilename silent:true
	gRsPerforce.add_or_edit sceneXmlFilename switches:switches queueAdd:true
	
	SceneXmlExport sceneXmlFilename (gRsUlog.filename())
	format "Character SceneXml Exported to %\n" sceneXmlFilename
)
--
--fn	RsVerifyMaterialsOn
--desc	This ensures that texturemaps are in the correct texture slot prior to export.  It fixes an issue casued by a texmap being
--		inserted between other texmaps in exported data.
--
fn RsVerifyMaterialsOn mat = (
	if classof mat == Rage_Shader then (
		RstVerifyShaderVars mat
	)
	else if classof mat == MultiMaterial then (
		for submat in mat.materialList do (
			RsVerifyMaterialsOn submat
		)
	)
)

	
fn GetTypeListFile xmlFilePath = 
(
	local depotFile = gRsPerforce.local2depot xmlFilePath
	if not doesFileExist xmlFilePath then
	(
		RsPedTypeDontAskAgain = false
		gRsPerforce.sync #("-f", (depotFile + "@" + (RsProjectGetLabelName RsToolsCurrentLabelName)))
	)
		
	if (not RsPedTypeDontAskAgain and RsProjectGetPerforceIntegration()) do 
	(
		local checkboxStates = #{}
		
		local choice = 3 --Default 
		if (getQuietMode() == false) do 
		(
			choice = RsQueryBoxMultiBtn "Do you want to sync the ped type list file?" title:"Sync?" \
				timeout:10 width:360 labels:#("Latest", "Labelled", "No Sync") defaultBtn:3 \
				checkLabels:#("Don't ask again for sync") checkStates:checkboxStates
		)

		local syncArray
		case choice of 
		(
			1:
			(
				syncArray = #(xmlFilePath)
			)
			2:
			(
				syncArray = #((xmlFilePath + "@" + (RsProjectGetLabelName RsToolsCurrentLabelName)))
			)
		)	
		if (syncArray != undefined) do
		(
			gRsPerforce.sync syncArray
		)
		-- check don't sync flag
		if checkboxStates[1] do 
		(
			RsPedTypeDontAskAgain = true
		)
	)
	
	if ( not doesFileExist xmlFilePath ) then 
	(
		gRsUlog.LogError ( "The ped type list file doesn't exist!: " + xmlFilePath )
		RsPedTypeDontAskAgain = false
		return false
	)
	return true
)

--
--fn	RsLoadPedTypesXML
--desc	Loads up the tools/etc/config/characters/ped_type_list.xml file and
--		populates the global array with RsPedInfo structs
--
fn RsPedLoadTypesXML = (

	RsPedInfoList = #()
	
	local xmlFilePath = (RsConfigGetProjBinConfigDir() + "characters/ped_type_list.xml")
	
	if (GetTypeListFile xmlFilePath) then
	(
		-- Load the XML file
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load xmlFilePath

		-- <PedTypes />
		rootelement = xmlDoc.document.DocumentElement
		rootchildren = rootelement.childnodes

		-- Find the project node
		for i = 0 to ( rootchildren.Count - 1 ) do (

			-- e.g <streamedpeds />
			pedType = rootchildren.itemof(i)
			-- Only get file nodes
			pedTypeFileList = pedType.GetElementsByTagName "file"
			
			-- There's a multiplayerpeds tag in the file now for MP_Head packing.
			if (pedType.name == "multiplayerpeds") do continue
			
			-- Individual <file /> nodes
			for j = 0 to ( pedTypeFileList.count - 1 ) do (

				pedFile = pedTypeFileList.itemof(j)
				
				newPedInfo = RsPedInfo()
				newPedInfo.name = pedFile.GetAttribute "asset_name"
				newPedInfo.type = pedType.name
				local splitSkelAttr = pedFile.GetAttribute "splitSkel"
				newPedInfo.splitSkel = (undefined!=splitSkelAttr and "true"==splitSkelAttr)
				local useBlendWriteBufferAttr = pedFile.GetAttribute "useBlendWriteBuffer"
				newPedInfo.useBlendWriteBuffer = (undefined!=useBlendWriteBufferAttr and "true"==useBlendWriteBufferAttr)
				newPedInfo.file = RsConfigGetArtDir() + "peds/" + RsLowercase(pedFile.innertext)
				if undefined==newPedInfo.name then
					newPedInfo.name = getFilenameFile (filenameFromPath newPedInfo.file)
				newPedInfo.name = tolower newPedInfo.name
				
				streamedProps = (pedFile.Attributes.ItemOf("streamedProps"))
				newPedInfo.streamedProps = if (streamedProps != undefined) then (streamedProps.value as BooleanClass) else false
					
				append RsPedInfoList newPedInfo
			)
		)
		
		xmlDoc.Release()
	)
	else
	(
		Messagebox ( xmlFilePath + " does not exist, ped overrides file not loaded!" )
	)
)


fn RsTagUpUnusedSkinBones obj = 
(
	local mySkin = obj.modifiers[#skin]
	if undefined==mySkin then
		return false
	
	local usedSystemBoneIds = #()
	setCommandPanelTaskMode #modify
	modPanel.setCurrentObject mySkin ui:true
	for k=1 to (skinOps.GetNumberVertices mySkin) do
	(
		for i=1 to (skinOps.GetVertexWeightCount mySkin k) do
		(
			local systemBoneIndex = skinOps.GetVertexWeightBoneID mySkin k i
			local myWeight = (skinOps.GetVertexWeight mySkin k i)
			if myWeight> 0 then
			(
				appendIfUnique usedSystemBoneIds systemBoneIndex
				isused = true
			)
		)
	)
	for m=(skinOps.GetNumberBones mySkin) to 1 by -1 
	where
		0!=findItem usedSystemBoneIds m 
	do
	(
		local theBone = getNodeByName (skinOps.GetBoneName mySkin m 0)
		print ("theBone:"+theBone as string)
		setuserprop theBone "excludeFromSkel" false
	)
)

fn GetOutfitName forceReload:true =
(
	local maxFile = (maxFilePath + maxFileName)		 

	if (RsContentTree.DoesDLCProjectExist maxFile) then
	(
		-- Load the content now so we can use it to sort out the output paths later
		RsContentTree.SetupProjectAndBranchGlobals dlcMaxFile:maxFile
		RsContentTree.LoadContentTree forceReload:forceReload
		
		local contentNode = RsContentTree.GetContentNode maxFile
		if undefined==contentNode do
		(
			gRsUlog.LogError "No content node found for this max file, check the content tree!"
			return undefined
		)
		
		-- Find out if it's a DLC outfit we're meant to be exporting, if it has the outfit_name parameter in the content tree
		if contentNode.Parameters.ContainsKey "outfit_name" then
		(
			local outfitName = contentNode.Parameters.item "outfit_name"
			gRsUlog.LogMessage ("Parameter 'outfit_name' found in content node for this max file, exporting DLC outfit"+outfitName as string)
			return outfitName
		)
	)
	
	undefined
)


fn GetPedDlcName forceReload:true =
(
	--- We ALWAYS want the metadata dlcName to be defined, although not changing the old ones, so an outfit export always uses the outfitname
	local outfitName = GetOutfitName forceReload:forceReload
	if undefined!=outfitName do
		return outfitName
	
	local maxFile = (maxFilePath + maxFileName)		 
	if (RsContentTree.DoesDLCProjectExist maxFile) then
	(
		-- Load the content now so we can use it to sort out the output paths later
		RsContentTree.SetupProjectAndBranchGlobals dlcMaxFile:maxFile
		RsContentTree.LoadContentTree forceReload:forceReload
		
		local contentNode = RsContentTree.GetContentNode maxFile
		if undefined==contentNode do
		(
			gRsUlog.LogError "No content node found for this max file, check the content tree!"
			return undefined
		)
		
		-- Find out if it's a DLC outfit we're meant to be exporting, if it has the outfit_name parameter in the content tree
		if contentNode.Parameters.ContainsKey "dlc_name" then
		(
			local dlcName = contentNode.Parameters.item "dlc_name"
			gRsUlog.LogMessage ("Parameter 'dlc_name' found in content node for this max file:"+dlcName as string)
			return dlcName
		)
		else if (RsIsDLCProj()) then
		(
			local dlcName = ( (gRsProject.Name)+"_"+(getFilenameFile maxFile) )
			gRsUlog.LogMessage ("Parameter 'dlc_name' not found on content node for this max file. Using:"+dlcName as string)
			return dlcName
		)
	)
	
	undefined
)

-- pipeline/export/peds/utils.ms
