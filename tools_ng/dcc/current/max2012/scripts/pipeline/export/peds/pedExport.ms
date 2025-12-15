-- loaded globally from startup.ms: filein "pipeline/export/AP3Content.ms"
filein "pipeline/helpers/arrays.ms"

global gRsPedBuildImage, gRsPedExport
global RsPedMeshAsAscii = false
global RsToolsCurrentLabelName = "tools_current"
global RsComponentSelection = #()

-- Flag to see if we should be generating TCS files. RDR3 doesn't require .tcs files to be generated if they are using a material preset template.
global RsGeneratePedTCSFiles = (RsProjectConfig.GetBoolParameter "Enable Max Ped TCS Generation")
if ( RsGeneratePedTCSFiles == undefined ) then RsGeneratePedTCSFiles = true

-- Struct for storing and collecting arguments and info for a ped export:
struct RsPedExportData 
(
	-- Export settings:
	compExport = true, 
	propExport = true,
	overwriteTcs = false,
	previewExport = false, 
	preservePreview = false,
	overwriteMeta = false,
	extractZips = true,
	buildZips = true,
	splitBlends = false,
	microMorphs = false,
	useBlendWriteBuffer = false,
	ignoredComponents = #(),
	
	obj, pedName, pedType,
	lodObj, lod2Obj,
	compOutputDir, propOutputDir, imageDir,
	changelistNum,
	
	isStreamedExport = false,
	isStreamedPropExport = false,
	isCutscenePed = false,
	reduceComponentSkel = false,
	exportFragment = false,
	
	isDLCPed = false,
	isDLCOutfit = false,
	DLCOutfitName = undefined,			-- Used for outfit name e.g. just 'clown' for player_zero_clown
	DLCIdentifier = undefined,
	ExportName = undefined,   		-- Used for scene xml, metadata name e.g. player_zero_clown
	
	metaFileName = undefined,
	metaFilePath = undefined,
	
	objRevertData = #(),
	
	-- Store object-data for later revert:
	fn storeRevertData objs = 
	(
		for obj in objs do 
		(
			append objRevertData (dataPair obj:obj data:(dataPair name:obj.name material:obj.material))
		)
	),
	
	-- Revert fiddled object-names and materials:
	fn revertObjs = 
	(
		for item in objRevertData do 
		(
			if (item.obj.name != item.data.name) do 
			(
				item.obj.name = item.data.name
			)
			
			if (item.obj.material != item.data.material) do 
			(
				item.obj.material = item.data.material
			)
		)
	),
	
	fn setPedLodObj = 
	(
		-- Set up Lod objects:
		local lodObjName = pedName + "-L"
		local lod2ObjName = pedName + "-L2"
		lodObj = getnodebyname lodObjName exact:true ignorecase:true
		lod2Obj = getnodebyname lod2ObjName exact:true ignorecase:true
		
		if (lodObj != undefined) do 
		(
			storeRevertData lodObj.children
		)
		
		if (lod2Obj != undefined) do 
		(
			storeRevertData lod2Obj.children
		)
	),
	
	-- Compile ped-data for a given object-node:
	fn init objIn = 
	(
		obj = objIn
		pedName = tolower obj.name
		
		storeRevertData obj.children
		
		local maxFile = (maxFilePath + maxFileName)		 
		ExportName = pedName
		
		DLCOutfitName = GetOutfitName forceReload:true
		DLCIdentifier = GetPedDlcName forceReload:false
		if (RsIsDLCProj()) do
		(
			if undefined==DLCIdentifier do
				gRsUlog.LogError("Please provide either an \"outfit_name\" or \"dlc_name\" max-file content node key!")
		)
		-- Find out if it's a DLC outfit we're meant to be exporting, if it has the outfit_name parameter in the content tree
		if undefined!=DLCOutfitName then
		(
			format "DLC Outfit: %\n" DLCOutfitName
			-- Add outfit name to the ped name
			ExportName += "_" + DLCOutfitName	
			isDLCOutfit = true
		)
		else if undefined != DLCIdentifier then 
		(
			-- Exporting a DLC ped instead
			format "DLC Ped: %\n" ExportName
			isDLCPed = true
		)
		
		metaFilename = ExportName + ".pso.meta"		
		metaFilePath = RsConfigGetAssetsDir() + "metadata/characters/" + metaFilename
		
		-- See if this ped is in the override xml file
		-- NOTE: Player characters can't be made to be exported as component or cutspeds
		-- 		since their dummy name is different from the filename (which is how overrides are
		--		identified, but this shouldn't be a problem as players should always be streamedpeds 
		--
		-- AJM: I've moved this to be done for comp and prop exports seeing as props can be overridden to 
		-- be streamedpedprops from the xml file too.
		RsPedLoadTypesXML()
		
		local pedInfo = undefined
		for info in RsPedInfoList where pedName==info.name do (pedInfo = info; exit)
		if (undefined != pedInfo) then
		(
			pedType = pedInfo.type as name
			isStreamedPropExport = pedInfo.streamedProps
		)

		case of 
		(
			-- Check if it has its type over-ridden first
			(pedType == #streamedpeds):
			(
				gRsULog.LogMessage "Exporting a streamed ped...\n" context:$ quiet:false
				isStreamedExport = true
				-- AJM: bugstar:388892 - Streamed peds to get props exported as streamed automatically
				isStreamedPropExport = true
				if (pedInfo != undefined and pedInfo.splitSkel) then
				(
					gRsULog.LogMessage "Exporting with reduced skeleton...\n" context:$ quiet:false
					reduceComponentSkel = true
				)
				if (pedInfo != undefined and pedInfo.useBlendWriteBuffer) then
				(
					useBlendWriteBuffer = true
				)
			)	
			(pedType == #cutspeds):
			(
				gRsULog.LogMessage "Exporting cutscene character...\n" quiet:false
				isCutscenePed = true
				-- AJM: bugstar:168593 Cutscene characters are to be exported as streamed peds now
				isStreamedExport = true
				-- AJM: bugstar:388892 - Streamed peds to get props exported as streamed automatically
				isStreamedPropExport = true
				if (pedInfo != undefined and pedInfo.splitSkel) then
				(
					gRsULog.LogMessage "Exporting with reduced skeleton...\n" context:$ quiet:false
					reduceComponentSkel = true
				)
			)
			(pedType == #componentpeds):
			(
				gRsULog.LogMessage "Exporting a component ped...\n"
			)	
			-- If ped isn't in the xml file, use the naming convention checks
			(matchPattern pedName pattern:PlayerNamePrefix ignoreCase:true):
			(
				pedType = #streamedpeds
				gRsULog.LogMessage "Exporting a streamed ped...\n" context:$ quiet:false
				isStreamedExport = true
				-- AJM: bugstar:388892 - Streamed peds to get props exported as streamed automatically
				isStreamedPropExport = true
			)
			-- export a CS character				
			(matchPattern pedName pattern:CSName):
			(
				pedType = #cutspeds
				gRsULog.LogMessage "Exporting cutscene character...\n"
				isCutscenePed = true
				-- AJM: bugstar:168593 Cutscene characters are to be exported as streamed peds now
				isStreamedExport = true
				-- AJM: bugstar:388892 - Streamed peds to get props exported as streamed automatically
				isStreamedPropExport = true
			)
			-- do a regular export
			default:
			(
				pedType = #componentpeds
				gRsULog.LogMessage "Exporting a component ped...\n"
			)
		)

		-- Always set this up as it's needed if doing a component or props export.
		compOutputDir = RsPedImageFilename streamedExport:isStreamedExport cutsceneExport:isCutscenePed

		if compExport do 
		(
			if isStreamedExport then 
			(
				imageDir = compOutputDir + ("/" + ExportName)
			)
			else 
			(
				compOutputDir = "componentpeds"
				imageDir = compOutputDir
			)
			
			setPedLodObj()
		)
		
		propOutputDir = RsPedImageFilename propExport:(not isStreamedPropExport) streamedPropExport:isStreamedPropExport
	)
)

struct RsPedBuildImage 
(
	fn buildPedImage streamedExport:false cutsceneExport:false rebuild:false skipFileCheck:false zipFilename: = 
	(
		local retval = false
		
		-- DLC peds just have the 1 zip file that needs converting (at least that's how i've set it up for now). Not sure how DLC will be mounted on the game side for DLC peds.
		if (zipFilename != unsupplied and zipFilename != undefined) then
		(
			retval = ( 0 == ( AP3Invoke.Convert #(zipFilename) debug:true) )
			
			if retval == false do
				Messagebox "The ped image had errors during build!"
		)
		else
		(
			local subDir = case of 
			(
				cutsceneExport:"cutspeds"
				streamedExport:"streamedpeds"		
				default:"componentpeds"
			)
			
			local pedDirectory = RsConfigGetExportDir() + "models/cdimages/" + subDir
			
			if cutsceneExport then
				pedDirectory = RsConfigGetExportDir() + "levels/" + RsConfigGetProjectName() + "/generic/" + subDir
			
			retval = ( 0 == ( AP3Invoke.Convert #(pedDirectory) debug:true ) )
			
			if retval == false do
				Messagebox "The ped image had errors during build!"
		)
		
		return retval
	),
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn buildPropImage streamedPropExport:false zipFilename: pedZipFilename:undefined = 
	(
		local retval = false
		
		if (zipFilename != unsupplied and zipFilename != undefined) then
		(
			retval = ( 0 == ( AP3Invoke.Convert #(zipFilename) debug:true) )
			
			if not retval then
				Messagebox "The DLC ped prop image had errors during build!"
		)
		else
		(
			local propsType = if streamedPropExport then "streamedpedprops" else "pedprops"
			local propZipFolder = RsConfigGetExportDir() + "models/cdimages/" + propsType
			
			local files = #()
			append files propZipFolder
			
			if ( pedZipFilename != undefined ) do
				append files pedZipFilename
		
			retval = ( 0 == ( AP3Invoke.Convert files debug:true ) )
			
			if not retval then
				Messagebox "The ped prop image had errors during build!"
		)
		
		return retval
	),
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------
	fn ReBuildAllImages  = 
	(	
		--If game is running, cancel export
		if ( RSRemConIsGameRunning queryRestart:true == true ) then
		(
				gRsULog.LogError ("The game is running, rebuilding images skipped")
		)
		else
		(						
			local success = buildPedImage rebuild:true skipFileCheck:true
			if success do (success = buildPedImage streamedExport:true rebuild:true skipFileCheck:true)
			if success do (success = buildPedImage cutsceneExport:true rebuild:true skipFileCheck:true)
		)
	)
)
gRsPedBuildImage = RsPedBuildImage()

struct RsPedExport 
(
	lFacialRootNodes = #(),
	lHeadRoot = undefined,
	firstFaceSkelOrder = #(),

	--------------------------------------------------------------
	-- Prop export
	--------------------------------------------------------------
	fn ExportProps pedExportInfo = 
	(
		local streamedPedProps = pedExportInfo.isStreamedPropExport
		local pedObj = pedExportInfo.obj
		local pedName = pedExportInfo.pedName
		local overwriteTcs = pedExportInfo.overwriteTcs
		
		local propMeshObjs = #()
		
		for obj in pedObj.children do
		(
			if (ObjIsProp obj and (findItem pedExportInfo.ignoredComponents obj.name == 0)) do
			(
				append propMeshObjs obj 
			)
		)

		local outputObjectName =  if ( pedExportInfo.isDLCOutfit and pedExportInfo.DLCOutfitName != undefined ) then
		( 				
			pedExportInfo.pedName + "_p_" + pedExportInfo.DLCOutfitName 
		) 
		else 
		( 				
			pedExportInfo.pedName + "_p"
		)
			
		-- export files
		local pedPropDir
		local pedPropExportDir
		if ( streamedPedProps ) then
		(
			--Instead of nuking the entire dir, keep dirs we aren't exporting for per-component exports
			pedPropDir = RsConfigGetStreamDir() + "streamedpedprops/" + outputObjectName	
			pedPropExportDir = RsConfigGetExportDir() + "models/cdimages/streamedpedprops/"
			dirsToDelete = GetDirectories (pedPropDir + "/*")
			for dir in dirsToDelete do
			( 
				local doDelete = true;
				for propName in pedExportInfo.ignoredComponents while doDelete do
				(
					patternToMatch = "*"+propName+"*"
					if matchPattern dir pattern:patternToMatch then
					(
						doDelete = false;
					)
				)
				if doDelete do 
				(
					RsDeleteDirectory dir
					RsDeleteFiles (pedPropDir + "/" + dir + ".*")
				)
			)
		)
		else
		(
			pedPropDir = RsConfigGetStreamDir() + "pedprops/" + outputObjectName
			pedPropExportDir = RsConfigGetExportDir() + "models/cdimages/pedprops/"
			RsDeleteFiles (pedPropDir + ".i*")
			RsDeleteDirectory pedPropDir
		)
		
		rexReset()
		
		tcsDir = GetTCSDir outputObjectName propExport:(not streamedPedProps) streamedPropExport:streamedPedProps

		if (RsGeneratePedTCSFiles == true) then
		(
			gRsPerforce.run "sync" #( ( tcsDir + "..." ) ) silent:true
		)

		-- Find the shared txd hierarchy for this ped
		sharedTextures = RsPedGetSharedTXDTextures outputObjectName
		if ( sharedTextures == false ) then 
		(
			gRsUlog.ValidateJustErrors()
			return false
		)

		texmaplist = #()
		maxsizelist = #()
		isbumplist = #()
		
		idxRemoveDegen = GetAttrIndex "Gta Object" "Remove Degenerate Polys"	
		idxWeldWithoutQuant = GetAttrIndex "Gta Object" "Weld Without Quantise"
		idxWeld = GetAttrIndex "Gta Object" "Weld Mesh"
		
		for i = 1 to propMeshObjs.count do 
		(			
			obj = propMeshObjs[i]
			RsVerifyMaterialsOn obj.mat
			
			objDir = pedPropDir + "/" + (PropGetActualName obj.name)

			graphRoot = rexGetRoot()

			entity = rexAddChild graphRoot ("entity") "Entity"
			rexSetPropertyValue entity "OutputPath" objDir
			
			mesh = rexAddChild entity ("mesh" + obj.name) "Mesh"
			rexSetPropertyValue mesh "OutputPath" objDir
			rexSetPropertyValue mesh "ExportTextures" "false"
			rexSetPropertyValue mesh "TextureOutputPath" pedPropDir
			rexSetPropertyValue mesh "MeshForSkeleton" "false"
			rexSetPropertyValue mesh "MeshAsAscii" (RsPedMeshAsAscii as String)
			rexSetPropertyValue mesh "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"
			rexSetPropertyValue mesh "MeshRemoveDegenerates" ((GetAttr obj idxRemoveDegen) as string)
			rexSetPropertyValue mesh "MeshWeldWithoutQuantize" ((GetAttr obj idxWeldWithoutQuant) as string)

			rexSetNodes mesh exportnodes:(RsGetAnimHandleString #(obj))

			RsGetTexMapsFromObj obj texmaplist maxsizelist isbumplist
			
			objtexmaplist = #()
			objmaxsizelist = #()
			objisbumplist = #()
			objtexmapobjlist = #()
			objmaptypelist = #()
			objtexturetemplatelist = #()
			
			RsSetMapsFlags true diff:true spec:true normal:true palette:true
			
			RsGetTexMapsFromObjNoStrip obj objtexmaplist objmaxsizelist objisbumplist texmapobjlist:objtexmapobjlist maptypelist:objmaptypelist texturetemplatelist:objtexturetemplatelist
			
			RsPedRemoveSharedTextures sharedTextures objtexmaplist objmaxsizelist objisbumplist objtexmapobjlist objmaptypelist objtexturetemplatelist
			
			if (RsPedExportTextures objtexmaplist objisbumplist (pedPropDir + "/") outputObjectName texmapobjlist:objtexmapobjlist \
				maptypelist:objmaptypelist texturetemplatelist:objtexturetemplatelist  propExport:(not streamedPedProps) streamedPropExport:streamedPedProps \ 
				overwriteTCS:overwriteTCS objDir:objDir) == false then return false
		)
		-- Export prop variations
		RsPedExportExtraTextures (pedPropDir + "/") (pedPropDir + "/") outputObjectName texmaplist:texmaplist overwriteTCS:overwriteTcs pedPropsExport:(not streamedPedProps) streamedPropExport:streamedPedProps streamedExport:streamedPedProps

		if ( streamedPedProps ) do
		(
			-- Write out custom RBS scripts.
			RsPedCreateCustomRagebuilderScripts (pedPropDir + "/")
		)
		
		if ( not RsRexExportWithReport() ) do 
			return false

		local resourceResult = false
		
		select pedObj
		if ( streamedPedProps ) then
			resourceResult = SetupAndResourcePedXml outputObjectName "streamedpedprops/" true texmaplist propMeshObjs isStreamedExport:true
		else
			resourceResult = SetupAndResourcePedXml outputObjectName "pedprops/" true texmaplist propMeshObjs
		
		return resourceResult
	),
	
	fn UnparentFacialRootBones bone = 
	(
		local tag = getUserProp bone "tag"
		if tag != undefined and (matchPattern tag pattern:"facialroot") do 
		(
			lHeadRoot = bone.parent
			bone.parent = undefined
			append lFacialRootNodes bone
		)
		
		for child in bone.children do 
		(
			UnparentFacialRootBones child
		)
		return true
	),
	
	-- When copying an element from one XmlDoc to another, you need to create the node in the new document context
	fn CopyPedXmlElement element newDocument =
	(
		local elementName = element.name
		
		newElement = newDocument.createelement(elementName)
		
		for i = 0 to element.attributes.count - 1 do
		(
			if (element.attributes.itemof(i) != undefined) then
			(
				local attribute = element.attributes.itemof(i)
				local attrName = attribute.name
				local attrValue = attribute.value
			
				newAttr = newDocument.createAttribute(attrName)
				newAttr.value = attrValue
			
				newElement.Attributes.Append newAttr
			)
		)
		
		return newElement
	),

	-- Update the XML file with the last ped exported.
	fn UpdateDebugXMLFile lastPedExported = 
	(
		local debugPedXMLFile = (RsConfigGetCommonDir() + "data/script/xml/debug/dbg_peds.xml")
		
		if (lastPedExported == undefined) then
			return false
		
		-- Make sure the XML file exists
		if not (RsFileExists debugPedXMLFile) then
		(
			gRsUlog.LogWarning ("Could not find " + debugPedXMLFile + " to update last exported ped. Going to create new file.")
			--autogeneate the debugPedXML
			RsMakeSurePathExists debugPedXMLFile
			FILE = createFile debugPedXMLFile
			format "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<root/>" to:FILE
			close FILE
		)
		
		-- If file is read only, kill the readonly flags. This file is to be updated locally and not checked out from Perforce
		if (RsIsFileReadOnly debugPedXMLFile) then
		(
			setFileAttribute debugPedXMLFile #readOnly false
		)
		
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load debugPedXMLFile
		
		newXmlDoc = XmlDocument()
		newXmlDoc.init()
		
		newPedXMLRoot = newXmlDoc.createelement("Peds")
		newXmlDoc.document.AppendChild newPedXMLRoot

		rootelement = xmlDoc.document.DocumentElement
		rootchild = rootelement.childnodes
		
		-- Find the project node
		for i = 0 to ( rootchild.Count - 1 ) do
		(
			menuElement = rootchild.itemof(i)
			
			-- Ignore comment sections, they don't seem to copy back properly.
			if (matchPattern menuElement.name pattern:"#*" == true) then
				continue
			
			if (menuElement.name == "menuItem") then
			(
				infoAttribute = menuElement.attributes.itemof("info")
				
				if (infoAttribute != undefined) then
				(
					local infoAttributeName = infoAttribute.value
					
					-- Update the "Last Exported Ped" with the ped we just exported.
					if (matchPattern infoAttributeName pattern:"Last Exported Ped" == true) then
					(
						newMenuElement = newXmlDoc.createelement("menuItem")
						newPedNameAttribute = newXmlDoc.createAttribute("name")
						newPedInfoAttribute = newXmlDoc.createAttribute("info")
			
						newPedNameAttribute.value = lastPedExported
						newPedInfoAttribute.value = "Last Exported Ped"
					
						newMenuElement.attributes.append newPedNameAttribute
						newMenuElement.attributes.append newPedInfoAttribute
						
						newPedXMLRoot.AppendChild newMenuElement
					)
					else
					(
						newElement = CopyPedXmlElement menuElement newXmlDoc
						newPedXMLRoot.AppendChild newElement
					)
				)
				else
				(
					newElement = CopyPedXmlElement menuElement newXmlDoc
					newPedXMLRoot.AppendChild newElement
				)
			)
			else
			(
				newElement = CopyPedXmlElement menuElement newXmlDoc
				newPedXMLRoot.AppendChild newElement
			)
		)
		
		-- Save over top of the previous XML file.
		newXmlDoc.save debugPedXMLFile
		xmlDoc.Release()
		newXmlDoc.Release()
	),
	
	fn preCompExport pedExportInfo rootbone isStreamedExport = 
	(
		lFacialRootNodes = #()
		lHeadRoot = undefined
		
		gRsULog.init "Ped Pre Export" forceLogFile:(RsConfigGetStreamDir() + "/ped_export.ulog")
		
		local success = true

		if (rootBone != undefined) do 
		(
			local success =  UnparentFacialRootBones rootbone
			if not success do 
				return false
			
			-- Incredibly Evil hardcoding
			if (gRsBranch.name == "dev_ng") or (gRsBranch.name == "dev_gen9") then (
				local metaFolderToCatch = ((RsConfigGetAssetsDir core:true) + "/anim/ragdoll/...")
				if not (gRsPerforce.sync metaFolderToCatch) then
				(
					gRsUlog.LogError ("Getting latest ragdoll metadata has failed. Tried to sync " + metaFolderToCatch + " . Does it exist in p4?")
				)
			)
            else if (gRsCoreBranch.name == "dev") then (
                local buildCommonDir = ((RsConfigGetCommonDir core:true) + "/data/ragdoll/...")
    			if not (gRsPerforce.sync buildCommonDir force:true) then
    			(
    				gRsUlog.LogError ("Getting latest ragdoll assets has failed. Tried to sync " + buildCommonDir + " . Does it exist in p4?")
    			)
            )
		)
		return (gRsULog.ValidateJustErrors())
	),
	
	fn postCompExport rootbone = 
	(
		for facialroot in lFacialRootNodes do 
		(
			facialroot.parent = lHeadRoot
		)

		return true
	),
	
	fn IsHeadMesh meshname = 
	(
		matchpattern meshname pattern:"head_*"
	),
	
	fn IsTeefMesh meshname = 
	(
		matchpattern meshname pattern:"teef_*"
	),
	
	fn IsHairMesh meshname = 
	(
		matchpattern meshname pattern:"hair_*"
	),
	
	fn IsBeardMesh meshname = 
	(
		matchpattern meshname pattern:"berd_*"
	),
	
	fn isAClothPart obj = 
	(
		(RsLodDrawable_HasSimulationModel obj) or (RsCloth.IsCloth obj)
	),
	
	fn NeedsDiffSkeleton obj = 
	(
		(IsHeadMesh obj.name) or
		(isAClothPart obj)
	),
	
	fn DistributeMeshSplit meshname exportdir = 
	(
		local mesh_splits_path = exportdir + "/" + meshname + "/head_splits/"
		print "mesh_splits_path"
		print mesh_splits_path
		local mesh_split_files = getFiles ( mesh_splits_path + "*.*" )
		
		for mesh_split_file in mesh_split_files do (
			real_name = ( filterstring ( RsRemovePathAndExtension mesh_split_file ) " " )[1]
			real_name = substring real_name 6 10
			
			dst_dir = exportdir + "/" + real_name + "/"
			dst_file = dst_dir + real_name + ".mesh"
			
			deleteFile dst_file
			copyFile mesh_split_file dst_file
		)
		RsDeleteDirectory mesh_splits_path
	),

	--------------------------------------------------------------
	-- get the common dummy parent of all the selected nodes
	--------------------------------------------------------------	
	fn GetRootDummyFromSelection = (
		if selection.count >= 1 then (
			parent = selection[1].parent

			-- if we have the root dummy selected then it will have no parent so return it
			if parent != undefined then (
				if classof parent == Dummy then (
					for i = 1 to selection.count do
					(
						if selection[i].parent != parent then
						(
							return undefined
						)
					)
					
					return parent
				)
			)
			else (
				if classof selection[1] == Dummy then (
					return selection[1] 
				)
			)
		)

		return undefined
	),

	--------------------------------------------------------------
	-- create an exclusion list by taking the children of the dummy root and cross referencing the selected export objects
	--------------------------------------------------------------	
	fn CreateExclusionList dummynode = (
		exclusionList = #()

		-- if our selection is the root and not a selective export, otherwise we would have the export componetns selected
		if selection[1] != dummynode then (
			for child in dummynode.children do (
			
				foundchild=false
				for obj in selection do (
					if child == obj then (
						foundchild=true
						exit
					)
				)

				if foundchild == false then (
					append exclusionList (filterstring child.name " ")[1]
				)
			)
		)

		exclusionList
	),

	--------------------------------------------------------------
	-- pre process the export, create the ignored component list and pass through export as normal
	--------------------------------------------------------------	
	fn PreProcess pedExportInfo = 
	(
		dummynode = GetRootDummyFromSelection()
		if dummynode != undefined then (
			pedExportInfo.ignoredComponents = CreateExclusionList dummynode
			select dummynode
			return true
		)
		else (
			messagebox "Selected meshes do not have a common export parent. Please select child meshes to export." 
		)

		return false
	),
	
	---------------------------------------------------------------------------------------------------------------------
	-- facial skeleton linking and hierarchy sorting
	---------------------------------------------------------------------------------------------------------------------
	
	fn CollectFaceBoneOrder root currRootArray = 
	(
		for c in root.children do
		(
			local shortName = (substring c.name 1 (c.name.count-3))
			if c.children.count>0 then
			(
				local childArray = #()
				append childArray shortName
				CollectFaceBoneOrder c childArray
				append currRootArray childArray
			)
			else
				append currRootArray shortName
		)
	),

	fn FlattenHierarchyToArray hier = 
	(
		local ret = #()
		for c in hier.children do
		(
			append ret c
			join ret (FlattenHierarchyToArray c)
		)
		return ret
	),
	
	fn FindNodeInArray namepart arr = 
	(
		for n in arr where matchPattern n.name pattern:(namepart as string+"*") do
		(
			return n
		)
		return undefined
	),
	
	fn MtlNeedsCopying oldMtl newMtl = 
	(
		if ("ped_default"!=(RstGetShaderName oldMtl)) then
		(
			gRsUlog.LogMessage "Copying material as old one is not set to \"ped_default\" yet."
			true
		)
		else
		(
			for oldIndex = 1 to (RstGetVariableCount oldMtl) do
			(
				local oldVarName = RstGetVariableName oldMtl oldIndex
				local oldVarValue = RstGetVariable oldMtl oldIndex
				for newIndex = 1 to (RstGetVariableCount newMtl) do
				(
					local newVarName = RstGetVariableName newMtl newIndex
					local newVarValue = RstGetVariable newMtl newIndex
					if 	(	("Diffuse Texture" == oldVarName and "Diffuse Texture" == newVarName) or
							("detail Inten Bump Scale" == oldVarName and "detail Inten Bump Scale" == newVarName)) and 
						oldVarValue == newVarValue then
					(
						-- Either of the ones above is not the same so copy over new mtl
						gRsUlog.LogMessage "Copying material as either the diffuse texture or the detail inten Bump varies."
						return true
					)
				)
			)
		)
		false
	),
	
	fn ExpandArrayToHierarchy nodeArray nameHierarchy rootTo: = 
	(
		local skippedFirst = false
		local nodeToRootTo = rootTo
		if unsupplied==rootTo then
			nodeToRootTo = FindNodeInArray nameHierarchy[1] nodeArray
		if undefined==nodeToRootTo then
		(
			gRsUlog.LogError ("couldn't find node to root to: "+nameHierarchy[1] as string)
			return false
		)
		for nameindex = 2 to nameHierarchy.count do
		(
			local aName = nameHierarchy[nameindex]
			local actualName = aName
			if isKindOf aName Array then 
			(
				actualName = aName[1]
				if not ExpandArrayToHierarchy nodeArray aName isRoot:false then 
					return false
			)
			local childToRoot = FindNodeInArray actualName nodeArray
			if undefined==childToRoot then
			(
				gRsUlog.LogError ("couldn't find node to root: "+actualName as string)
				return false
			)
			childToRoot.parent = undefined
			childToRoot.parent = nodeToRootTo
		)
		return true
	),
	---------------------------------------------------------------------------------------------------------------------
	-- facial skeleton linking and hierarchy sorting END
	---------------------------------------------------------------------------------------------------------------------
	
	--------------------------------------------------------------
	-- exports the ped model
	--------------------------------------------------------------	
	fn ExportPedModel pedExportInfo = 
	(
		local streamedExport = pedExportInfo.isStreamedExport
		local cutsceneExport = pedExportInfo.isCutscenePed
		local imageDir = pedExportInfo.imageDir
		local exportName = pedExportInfo.ExportName
		
		local lodGroupCount = 0
		local morphNode = undefined

		local idxLockPresets = GetAttrIndex "Gta Object" "Lock Presets"
		
		gRsUlog.ProfileStart "Ped export preparation/SceneXML export"
		
		RsPedSceneXmlExport pedExportInfo.ExportName streamedExport cutsceneExport changelistNum:pedExportInfo.changelistNum
		
		gRsULog.init "Ped Export"
		
		selobj = selection[1]
		texmaplist = #()
		texmapobjlist = #()
		maptypelist = #()
		maxsizelist = #()
		isbumplist = #()
		texturetemplatelist = #()
		firstFaceSkelOrder = #()
		
		fullPedExport = (pedExportInfo.ignoredComponents.count == 0)

		dummyName = selobj.name		
		dummyHighLodName = "HiDefGeo"
		dummyLodName = dummyName + "-L"
		dummyLod2Name = dummyName + "-L2"
		
		selHighLodObj = getnodebyname dummyHighLodName exact:true ignorecase:true
		selLodObj = getnodebyname dummyLodName exact:true ignorecase:true
		selLod2Obj = getnodebyname dummyLod2Name exact:true ignorecase:true
		
		local pedFile = RsConfigGetStreamDir() + imageDir + "/" + pedExportInfo.ExportName
		local pedDir = pedFile + "/"
		local processedCDImagesDir = (RsConfigGetProcessedDir() + "models/cdimages/")
		local processedGenericDir = (RsConfigGetProcessedDir() + "levels/" + RsConfigGetProjectName() + "/generic/" )
		
		-- As peds are converted as a directory now, old stuff lying about in the resourcing folder still gets
		-- picked up, so nuke it here.		
		local pedResourcingDir = RsConfigGetProjRootDir() + "cache/convert/dev/resourcing/"						
		
		if cutsceneExport then
		(
			pedResourcingDir += "levels/" + RsConfigGetProjectName() + "/generic/cutspeds/"
			
			if (fullPedExport) then
			(
				RsDeleteFiles (RsConfigGetStreamDir() + imageDir + "*.ift*")
				RsDeleteDirectory (RsConfigGetStreamDir() + imageDir)
			)
			else
			(
				-- Want to keep the zip files already extracted to cache but nuke everything else
				-- to prevent it getting packed later.
				dirsToDelete = GetDirectories (RsConfigGetStreamDir() + imageDir + "/*")
				for dir in dirsToDelete do
				(
					-- Don't delete the "assets" directory, this is where the zip files are extracted now.
					if not matchPattern dir pattern:"*assets*" then
						RsDeleteDirectory dir
				)
			)
			
			RsDeleteFiles (processedGenericDir + imageDir + ".*")
			RsDeleteDirectory (processedGenericDir + imageDir)
		)
		else if streamedExport then 
		(
			pedResourcingDir += "models/cdimages/streamedpeds/"
			
			if (fullPedExport) then
			(
				RsDeleteFiles (RsConfigGetStreamDir() + imageDir + "*.ift*")
				RsDeleteDirectory (RsConfigGetStreamDir() + imageDir)
			)
			else
			(
				-- Want to keep the zip files already extracted to cache but nuke everything else
				-- to prevent it getting packed later.
				dirsToDelete = GetDirectories (RsConfigGetStreamDir() + imageDir + "/*")
				for dir in dirsToDelete do
				(
					-- Don't delete the "assets" directory, this is where the zip files are extracted now.
					if not matchPattern dir pattern:"*assets*" then
						RsDeleteDirectory dir
				)
			)
			
			RsDeleteFiles (processedCDImagesDir + imageDir + ".*")
			
			RsDeleteDirectory (processedCDImagesDir + imageDir)
		) 
		else 
		(		
			pedResourcingDir += "models/cdimages/componentpeds/"
			
			if (fullPedExport) do
			(
				RsDeleteFiles (pedFile + ".i*")
				RsDeleteDirectory pedFile
			)
			RsDeleteFiles (processedCDImagesDir + imageDir + "/" + exportName + ".*")
		)
		
		if (fullPedExport) do
		(
			resourcingFilesToDelete = RsFindFilesRecursive pedResourcingDir (exportName + ".*")
			for fi in resourcingFilesToDelete do ( RsDeleteFiles fi ) 
			resourcingDirsToDelete = RsFindDirsRecursive pedResourcingDir ("*" + exportName + "*")
			for dir in resourcingDirsToDelete do ( RsDeleteDirectory dir )
		)
		
		local specfilename = sysInfo.tempdir + "spec.xml"
		
		gRsUlog.ProfileEnd()
		gRsUlog.ProfileStart "Preparing export arrays"
		
		-- If a DLC ped outfit - don't export fragment
		format "pedExportInfo.isDLCOutfit: %\n" (pedExportInfo.isDLCOutfit as string)
		if ( pedExportInfo.isDLCOutfit == false ) then
		(
			-- Check and see if a head mesh will be exported
			format "fullPedExport: %\n" (fullPedExport as string)
			format "classof selobj: %\n" (classof selobj as string)
			if (fullPedExport and (classof selobj == Dummy)) then
			(
				for o in selobj.children while not pedExportInfo.exportFragment do
				(

					if (matchPattern o.name pattern:"head*" == true) do
					(
						pedExportInfo.exportFragment = true
					)
				)
			)
			else
			(
				for o in selection while not pedExportInfo.exportFragment do
				(
					if (matchPattern o.name pattern:"head*" == true) do
					(
						pedExportInfo.exportFragment = true
					)			
				)
			)
		)
		else
		(
			-- This is false by default but setting here to make it obvious
			pedExportInfo.exportFragment = false
		)
		
		select selobj	
		
		local DoneOne = false
				
		-- Reorder array so head is always the first piece of mesh
		-- prevent double namings
		fn headSort value1 value2 = 
		(
			if (matchPattern value1.name pattern:"head*") then -1 else 1
		)
		local sortArr = for o in selobj.children collect o
		qsort sortArr headSort
		if undefined != selHighLodObj then
		(
			for o in selHighLodObj.children do
			(
				if not matchPattern o.name pattern:"*_hi" then
				(
					local nameParts = filterString o.name " "
					local newName = (nameParts[1] + "_hi")
					gRsUlog.LogMessage ("Renaming "+o.name+" to "+newName) context:o
					o.name = newName
				)
				append sortArr o
			)
		)

		if streamedExport do (
			-- Remove any ignored components
			for entry in pedExportInfo.ignoredComponents do (
				i = 1
				for entryCompare in sortArr do (
					if entry == entryCompare.name then 
					(
						format "Ignoring Component: %\n" entryCompare.name
						deleteItem sortArr i
					)
					i += 1
				)
			)
			for entry in sortArr do (
				local clothPartner = RsLodDrawable_GetSimulationModel entry
				if undefined==clothPartner then
					clothPartner = RsLodDrawable_GetRenderModel entry
				if undefined!=clothPartner then
				(
					if (appendIfUnique sortArr clothPartner) then
						gRsUlog.LogMessage ("Adding cloth link "+clothPartner as string+" from obj "+entry as string) context:entry
				)
			)
		)
		
		if RsComponentSelection.count>0 then
		(
			for objI=sortArr.count to 1 by -1 where
				0==findItem RsComponentSelection sortArr[objI] do
			deleteItem sortArr objI
		)

		tcsDir = GetTCSDir exportName streamedExport:streamedExport cutsceneExport:cutsceneExport

		if (RsGeneratePedTCSFiles == true) then
		(
			gRsPerforce.run "sync" #( ( tcsDir + "..." ) ) silent:true 	
		)

		-- Find the shared txd hierarchy for this ped
		sharedTextures = RsPedGetSharedTXDTextures dummyName
		if ( sharedTextures == false ) then 
		(
			gRsUlog.ValidateJustErrors()
			return false
		)
		
		gRsUlog.ProfileEnd()
		
		local progressIndex = 0
		for obj in sortArr where not ObjIsProp obj do 
		(		
			gRsUlog.ProfileStart ("Exporting obj : " + obj.name)
			
			specfilename = sysInfo.tempdir + "spec.xml"
			
			RsVerifyMaterialsOn obj.mat	
			local found = false
			
			local facialchildlist = #()
			local currentfacialroot = undefined
			
			local meshshortname = substring obj.name 1 8
			-- Hack of the week.  We can only find the right head rig by matching the had name.
			if IsTeefMesh obj.name or IsBeardMesh obj.name then (
				meshshortname = replace meshshortname 1 4 "head"
			)
			local skelAssocOverride = getUserProp obj "skelAssoc"
			if undefined!=skelAssocOverride then
				meshshortname = skelAssocOverride
			
			local isHighLodObject = obj.parent.name == dummyHighLodName
			
			for facialroot in lFacialRootNodes do 
			(
				--bugstar:263018 - this wasn't working for stuff with names on the end e.g " bla" so
				--it wouldn't match the pattern correctly, so split it first 
				facialrootSplitName = (filterString facialroot.name " ")[1]
				local facialrootshortname = substring facialrootSplitName (facialrootSplitName.count - 9) 8
				if matchPattern facialrootshortname pattern:meshshortname do 
				(
					currentfacialroot = facialroot
				)
			)
			if lFacialRootNodes.count>0 and undefined==currentfacialroot then 
			(
				gRsUlog.LogWarning ("Couldn't find a face for " + obj.name + ".  If you are expecting one, check it is of the form 'FaceRoot_head_000_r' and is tagged 'tag = facialroot'.") context:obj
				if lFacialRootNodes.count>0 then
				(
					gRsUlog.LogWarning "Taking first facial root as dummy for equal bone counts."
					currentfacialroot = lFacialRootNodes[1]
				)
			)
			else if lFacialRootNodes.count == 0 do
			(
				gRsULog.LogWarning ("Couldn't find a face for " + obj.name + ".  If you are expecting one, check the facial root user property is 'tag = facialroot'.") context:obj
			)
			-- always do this now to avoid different bone counts in components
			if undefined!=currentfacialroot then
			(
				if firstFaceSkelOrder.count==0 then
				(
					firstFaceSkelOrder = #()
					CollectFaceBoneOrder currentfacialroot firstFaceSkelOrder
				)
				else
				(
					-- lookup order of firs skeleton created and try to attach in same order
					local flatChildrenArray = FlattenHierarchyToArray currentfacialroot
					for n in flatChildrenArray do n.parent = currentfacialroot
					flatChildrenArray = #(currentfacialroot) + flatChildrenArray
					ExpandArrayToHierarchy flatChildrenArray firstFaceSkelOrder rootTo:currentfacialroot
				)

				for child in currentfacialroot.children do 
				(
					child.parent = lHeadRoot
					append facialchildlist child
				)
			)
			
			-- Pick up morph modifier
			for mods in obj.modifiers do (
				if classof mods == Morpher and mods.enabled == true then (
					morphNode = obj
				)
			)

			local boneroot = $'SKEL_ROOT'
			FixUpBoneUserPropBufferRec boneroot
			
			local renderMeshName = RsCloth.GetRenderModelName obj
			local isSimulationMesh = (renderMeshName != "")
			
			-- fragmentBeingExported is true if the search above finds a mesh piece with *head* which will get 
			-- hit with both a full export and a filtered export.
			if not isSimulationMesh and not isHighLodObject and not DoneOne and pedExportInfo.exportFragment do 
			(
				rexReset()
				local graphRoot = rexGetRoot()
				
				DoneOne = true

				local entity = rexAddChild graphRoot "entity" "Entity"
				rexSetPropertyValue entity "OutputPath" pedDir
				rexSetPropertyValue entity "SkipBoundSectionOfTypeFile" "true"
				rexSetPropertyValue entity "EntityWriteBoundSituations" "true"
				rexSetPropertyValue entity "EntityFragmentWriteMeshes" "true"
				rexSetPropertyValue entity "EntityAllowEmptyFragSection" "true"
							
				local numBones = RsSetupFragBounds boneroot entity pedDir compulsoryAttributes:#(#("Is Cloth Collision", false))
				
				local savesel = #()
				RsGetBoneList boneroot savesel
				
				local numBones = savesel.count
				local numRot = numBones * 3												
				local numTrans = 0
				
				-- If the skel has 80 bones then add trans to spine
				if numBones == 80 do 
				(
					spineObj = getNodeByName "Char Spine" exact:true
					if spineObj != undefined do 
					(
						setuserprop spineObj "exportTrans" true
					)
				)
				
				for boneobj in savesel do 
				(
					 transVal = getuserprop boneobj "exportTrans"
					 
					 if transVal == true or classof boneobj.parent == Dummy then numTrans = numTrans + 1
				)
				
				numTrans *= 3
				
				gRsUlog.LogMessage ("specfilename:"+specfilename) context:boneroot
				
				if RsCreateSpecFileFromArray boneroot specfilename savesel == false do
				(
					gRsUlog.LogError ("Unable to create spec file " + specfilename + ".") context:boneroot
					return false
				)
				
				local outSkeleton = rexAddChild entity "skeleton" "Skeleton"
				rexSetPropertyValue outSkeleton "OutputPath" pedDir
				rexSetPropertyValue outSkeleton "ExportCtrlFile" specfilename
				rexSetPropertyValue outSkeleton "SkeletonWriteLimitAndLockInfo" "true"
				rexSetPropertyValue outSkeleton "SkeletonUseBoneIDs" "true"
				rexSetPropertyValue outSkeleton "SkeletonAuthoredOrient" "true"
				rexSetPropertyValue outSkeleton "SkeletonFlipConstraints" "true"
				gRsULog.LogMessage ("FIRST OBJ SKEL SELECTION "+(boneroot as string))
				rexSetNodes outSkeleton exportnodes:(RsGetAnimHandleString #(boneroot)) 
				
				idxRemoveDegen = GetAttrIndex "Gta Object" "Remove Degenerate Polys"	
				idxWeldWithoutQuant = GetAttrIndex "Gta Object" "Weld Without Quantise"
				idxWeld = GetAttrIndex "Gta Object" "Weld Mesh"
				
				local currentMeshDummyForFrag = plane name:"MeshDummyForFrag" 
				convertToMesh currentMeshDummyForFrag
				local dummyBone = point name:"MeshDummyBoneForFrag"
				local dummySkin = skin()
				local dontupdateSystem = 0 -- doesn't update
				addmodifier currentMeshDummyForFrag dummySkin
				select currentMeshDummyForFrag
				setCommandPanelTaskMode #modify
				modPanel.setCurrentObject dummySkin
				skinOps.addbone dummySkin dummyBone dontupdateSystem
				local outMesh = rexAddChild entity "mesh" "Mesh"
				rexSetPropertyValue outMesh "OutputPath" pedDir
				rexSetPropertyValue outMesh "MeshAsAscii" (RsPedMeshAsAscii as String)
				gRsULog.LogMessage ("FIRST OBJ MESH SELECTION "+(currentMeshDummyForFrag as string))
				rexSetNodes outMesh exportnodes:(RsGetAnimHandleString #(currentMeshDummyForFrag))
				
				--RsGetTexMapsFromObjNoStrip obj texmaplist maxsizelist isbumplist
				
				local outFrag = rexAddChild entity "fragment" "Fragment"
				rexSetPropertyValue outFrag "OutputPath" pedDir
				rexSetNodes outFrag exportnodes:(RsGetAnimHandleString #(obj))
				
				gRsULog.Flush()
				RexExport false (gRsULog.Filename())
				rexReset()
			
				if isvalidNode currentMeshDummyForFrag then
					delete currentMeshDummyForFrag
				if isvalidNode dummySkin then
					delete dummySkin
				if isvalidNode dummyBone then
					delete dummyBone

				if streamedExport and pedExportInfo.reduceComponentSkel then
				(
					local pedFragDir = RsConfigGetStreamDir() + imageDir + "/" + exportName + "/"
					RsPedCreateCustomRagebuilderScripts pedFragDir reducedSkels:true
				) 
			) -- not done one
			
			pedObjDir = ""

			if streamedExport then 
			(
				local pedDictDir = RsConfigGetStreamDir() + imageDir + "/"
				pedObjDir = copy pedDictDir
				if ""!=renderMeshName then
					 append pedObjDir (renderMeshName + "/")
				append pedObjDir obj.name
				append pedObjDir "/"

				-- Write out custom RBS scripts.
				RsPedCreateCustomRagebuilderScripts pedDictDir useHeadBlends:( undefined != morphNode and pedExportInfo.splitBlends ) \
					useBlendWriteBuffer:( pedExportInfo.useBlendWriteBuffer ) useMicroMorphs:(undefined != morphNode and pedExportInfo.microMorphs)
			) 
			else 
			(
				pedObjDir = pedDir + renderMeshName + "/" + obj.name + "/"
			)		
		
			rexReset()
			graphRoot = rexGetRoot()						
		
			local entity = rexAddChild graphRoot "entity" "Entity"
			rexSetPropertyValue entity "OutputPath" pedObjDir
			rexSetPropertyValue entity "EntityWriteBoundSituations" "true"
			rexSetPropertyValue entity "EntityFragmentWriteMeshes" "true"
			rexSetPropertyValue entity "EntityWriteShadingGroup" "true"
			rexSetPropertyValue entity "EntityAllowEmptyFragSection" "true"
			if isSimulationMesh then
			(
				rexSetPropertyValue entity "SkipBoundSectionOfTypeFile" "false"
				rexSetPropertyValue entity "EntityBoundListName" "collisionbounds"
				rexSetPropertyValue entity "EntityGroupBoundsByBone" "true"
			)
			else
			(
				rexSetPropertyValue entity "SkipBoundSectionOfTypeFile" "true"
			)
				
			local selectSet = #()
			local highLodselectSet = #()
			append selectSet obj 

			if not isSimulationMesh then
			(
				if streamedExport then 
				(
					objtexmaplist = #()
					objmaxsizelist = #()
					objisbumplist = #()
					objtexmapobjlist = #()
					objmaptypelist = #()
					objtexturetemplatelist = #()

					RsSetMapsFlags true diff:false spec:true normal:true palette:true
					RsGetTexMapsFromObjNoStrip obj objtexmaplist objmaxsizelist objisbumplist texmapobjlist:objtexmapobjlist \
						maptypelist:objmaptypelist texturetemplatelist:objtexturetemplatelist
					RsSetMapsFlags true diff:true spec:true normal:true palette:false

					RsPedRemoveSharedTextures &sharedTextures objtexmaplist objmaxsizelist objisbumplist objtexmapobjlist objmaptypelist objtexturetemplatelist
					
					if (RsPedExportTextures objtexmaplist objisbumplist pedObjDir pedExportInfo.ExportName texmapobjlist:objtexmapobjlist \
						maptypelist:objmaptypelist texturetemplatelist:objtexturetemplatelist streamedExport:true \
						cutsceneExport:cutsceneExport overwriteTCS:pedExportInfo.overwriteTCS objDir:pedObjDir) == false then 
						(
							return false
						)

					RsSetMapsFlags false diff:true spec:false normal:false palette:false
					RsGetTexMapsFromObjNoStrip obj texmaplist maxsizelist isbumplist texmapobjlist:texmapobjlist \
						maptypelist:maptypelist texturetemplatelist:texturetemplatelist
					RsSetMapsFlags true diff:true spec:true normal:true palette:false
					
					format "Object: %\n" obj.name
					--format "\tMaps: %\n\n" texmaplist
				) 
				else 
				(
					RsSetMapsFlags true diff:true spec:true normal:true palette:false
					RsGetTexMapsFromObjNoStrip obj texmaplist maxsizelist isbumplist texmapobjlist:texmapobjlist \
						maptypelist:maptypelist texturetemplatelist:texturetemplatelist
				)
			) -- not isSimulationMesh
			gRsULog.LogMessage ("After texture export")
			
			local replaceShaderWithLODVersion = true
			if true==(getUserProp obj "noLodShaderReplace") then
				replaceShaderWithLODVersion = false
				
			-- lod UDP resetting for highest level.
			RsUserProp_Clear obj "lod"
			RsUserProp_Clear obj "exclusiveTypeGroups"
			if not isHighLodObject then
			(
				if selLodObj != undefined then 
				(
					local found = false
					for childobj in selLodObj.children while not found do 
					(	
						if (matchPattern childobj.name pattern:(obj.name) ignoreCase:true) then 
						(
							gRsUlog.LogMessage ("found child object for "+selLodObj as string+": "+childobj as string) context:childobj
							childobj.name = childobj.name + "_l"
							if replaceShaderWithLODVersion then
							(
								childobj.material = copy childobj.material
								if (getattr childobj idxLockPresets == false) then
								(
									local matsOnObj = #()
									RsGetMaterialsOnObjFaces childobj materials:matsOnObj
									RsSetMaterialToAllDefault matsOnObj isPed:true
								)
							)

							RsGetTexMapsFromObjNoStrip childobj texmaplist maxsizelist isbumplist texmapobjlist:texmapobjlist \
								maptypelist:maptypelist texturetemplatelist:texturetemplatelist
							append selectSet childobj
														
							-- Add "lod=1" property, or remove excessive existing versions, if there's more than one present:
							RsUserProp_Clear childobj "lod"
							RsUserProp_Clear childobj "exclusiveTypeGroups"
							setuserprop childobj "lod" "1"
							setuserprop childobj "exclusiveTypeGroups" "lodgroup"
							found = true
						)
					)
					if not found then
						gRsUlog.LogWarning ("LOD level 1 object for "+selLodObj as string+" not found for name pattern "+obj.name+"!") context:obj
				)
				
				if selLod2Obj != undefined then 
				(
					local found = false
					for childobj in selLod2Obj.children while not found do 
					(	
						if (matchPattern childobj.name pattern:(obj.name) ignoreCase:true) do 
						(
							gRsUlog.LogMessage ("found child object for "+selLodObj as string+": "+childobj as string) context:childobj
							childobj.name = childobj.name + "_l2"
							if replaceShaderWithLODVersion then
							(
								childobj.material = copy childobj.material
							
								if (getattr childobj idxLockPresets == false) then
								(
									local matsOnObj = #()
									RsGetMaterialsOnObjFaces childobj materials:matsOnObj
									RsSetMaterialToAllDefault matsOnObj isPed:true
								)
							)
							
							RsGetTexMapsFromObjNoStrip childobj texmaplist maxsizelist isbumplist texmapobjlist:texmapobjlist \
								maptypelist:maptypelist texturetemplatelist:texturetemplatelist
							append selectSet childobj

							-- Add "lod=1" property, or remove excessive existing versions, if there's more than one present:
							RsUserProp_Clear childobj "lod"
							RsUserProp_Clear childobj "exclusiveTypeGroups"
							setuserprop childobj "lod" "2"
							setuserprop childobj "exclusiveTypeGroups" "lodgroup"
							found = true
						)
					)
					if not found then
						gRsUlog.LogWarning ("LOD level 2 object for "+selLod2Obj as string+" not found for name pattern "+obj.name+"!") context:obj
				)
			)
			idxRemoveDegen = GetAttrIndex "Gta Object" "Remove Degenerate Polys"
			idxWeldWithoutQuant = GetAttrIndex "Gta Object" "Weld Without Quantise"
			idxWeld = GetAttrIndex "Gta Object" "Weld Mesh"
			
			-- APPENDS render mesh to seelction
			if (RsCloth.IsCloth obj) then
			(
				RsCloth.SetupClothMeshesForExport obj
			)
			
			setuserprop obj "optimize" true
			-- cloth logic used to set all optimize to false! rectifying, now only overrides if actually a cloth link member...
			local nodeArray = #()
			RsCloth.SetupCharClothNodeArray obj nodeArray
			if (pedExportInfo.splitBlends or pedExportInfo.microMorphs) and IsHeadMesh obj.name then
				setuserprop obj "optimize" false

			join nodeArray selectSet
			
			local outMesh = rexAddChild entity "mesh" "Mesh"
			rexSetPropertyValue outMesh "OutputPath" pedObjDir
			rexSetPropertyValue outMesh "ExportTextures" "false"
			rexSetPropertyValue outMesh "TextureOutputPath" pedDir 
			rexSetPropertyValue outMesh "MeshForSkeleton" "true"
			rexSetPropertyValue outMesh "MeshAsAscii" (RsPedMeshAsAscii as String)
			rexSetPropertyValue outMesh "ClothMesh" "ThoseFuckinFoxes"
			rexSetPropertyValue outMesh "MeshCustomVertexColour" "illum.y>colour.y?shadvar[#all]=EmissiveMultiplier"
			if (GetAttr obj idxRemoveDegen) == false then rexSetPropertyValue outMesh "MeshRemoveDegenerates" "false"
			if (GetAttr obj idxWeldWithoutQuant) == true then rexSetPropertyValue outMesh "MeshWeldWithoutQuantize" "true"
			rexSetPropertyValue outMesh "MeshWeld" ((GetAttr obj idxWeld) as string)
			rexSetPropertyValue outMesh "MeshSplitBlendsIntoUniqueMeshes" (pedExportInfo.splitBlends as string)
			rexSetPropertyValue outMesh "MeshMicroMorphs" (pedExportInfo.microMorphs as string)

			gRsULog.LogMessage ("MESH SELECTION: "+(nodeArray as string))
			rexSetNodes outMesh exportnodes:(RsGetAnimHandleString nodeArray)

			-- Setup cloth fragment and CharCloth nodes
			if (RsCloth.IsCloth obj) then
			(
				try
				(
					RsCloth.IsValidCloth obj
					
					RsCloth.SetupClothExpectedVertCount outMesh meshes:#(obj)
			
					gRsULog.LogMessage ("Exporting ped cloth object: "+obj.name) context:obj
					RsCloth.SetupCharClothForExportWithoutSelect obj boneroot pedObjDir entity outMesh nodeArray
				)catch
				(
					gRsULog.LogError (getCurrentException()) context:obj
					gRsULog.ValidateJustErrors()
					return false
				)
			)
			else 
			(
				-- special case for adding the char cloth to the rendermesh entity type
				if RsLodDrawable_HasSimulationModel obj then
				(
					gRsULog.LogMessage ("Exporting ped RENDER cloth object:"+obj.name) context:obj
					RsCloth.SetupCharClothForExportWithoutSelect obj boneroot pedObjDir entity outMesh nodeArray
					local simModel = RsLodDrawable_GetSimulationModel obj
					if undefined!=simModel then
						RsCloth.SetupClothExpectedVertCount outMesh meshes:#(simModel)
					else
						gRsUlog.LogWarning ("Couldn't resolve simulationmodel for "+obj.name) context:obj
				)
			)
			
			if (boneroot == undefined) do 
			(
				grsulog.LogError "boneroot is not defined. Skim modifier empty?" context:obj
			)
			
			-- export of bounds into ild
			if isSimulationMesh then
			(
				local savesel = #()
				local LinkType_ClochColl = 3
				RsSceneLink.getChildren LinkType_ClochColl obj &savesel
				
				if (savesel.count > 0) do 
				(
					RsSetupPreSelectedBounds entity pedObjDir savesel
					--print ("extra cloth colllision:"+savesel as string)
				)
			)

			local savesel = #(boneroot)
			
			gRsULog.LogMessage ("After cloth setup")
			
			local useWildcard = true
			local needsDiffSkel = NeedsDiffSkeleton obj
			local needsSpecFile = true
-- Everything that is -not- a head or reduced skeleton won't have a skeleton.
			if (	needsDiffSkel or 
					pedExportInfo.reduceComponentSkel	or
					(isAClothPart obj) )
			then
			(
				local skeletonLimitToSkinBones = false
				
				if pedExportInfo.reduceComponentSkel then
				(
					gRsUlog.LogMessage ("Not using shared skeleton file, but per skin skeleton.") context:obj
					local componentBoneList = GetBoneListFromSkin obj
					savesel = componentBoneList
					--skeletonLimitToSkinBones = true
					-- to limit to bones of component bone set
					rexSetPropertyValue outMesh "LimitToSkelSpecFileBones" "true"
					useWildcard = false
				)
				else
				(
					savesel = #()
					RsGetBoneList boneroot savesel
				)
				gRsUlog.LogMessage ("selected bones for split skel spec file generation on object "+obj.name+":"+(RsArrayJoin (savesel) token:"\n")) context:boneroot
				if (RsCreateSpecFileFromArray boneroot specfilename savesel useWildcard:useWildcard) == false then
				(
					gRsUlog.LogError ("Unable to create spec file " + specfilename + ".") context:boneroot
					return false
				)

				local outSkeleton = rexAddChild entity "skeleton" "Skeleton"
				rexSetPropertyValue outSkeleton "OutputPath" pedObjDir
				rexSetPropertyValue outSkeleton "ExportCtrlFile" specfilename
				rexSetPropertyValue outSkeleton "SkeletonUseBoneIDs" "true"
				rexSetPropertyValue outSkeleton "SkeletonAuthoredOrient" "true"
				rexSetPropertyValue outSkeleton "SkeletonFlipConstraints" "true"
				rexSetPropertyValue outSkeleton "SkeletonOmitMissingTracks" "true"
				rexSetPropertyValue outSkeleton "SkeletonWriteLimitAndLockInfo" "true"
				rexSetPropertyValue outSkeleton "SkeletonLimitToSkinBones" (skeletonLimitToSkinBones as string)
				
				gRsULog.LogMessage ("SKEL SELECTION: "+(boneroot as string))
				rexSetNodes outSkeleton exportnodes:(RsGetAnimHandleString #(boneroot)) 
			) -- head or teef
			gRsULog.LogMessage ("After split skel stuff")
			
			gRsULog.Flush()
			RexExport false (gRsULog.Filename())
				
			gRsULog.LogMessage ("After rex conmponent export")

			-- Re-parent facial bones
			if facialchildlist.count==0 then
				print "nothing to unlink"
			for child in facialchildlist do (
				child.parent = currentfacialroot
			)
			
			gRsUlog.ProfileEnd()
		)
		
		if undefined != morphNode and pedExportInfo.splitBlends then (
			DistributeMeshSplit morphNode.name ( RsConfigGetStreamDir() + imageDir )
		)
		
		if not gRsULog.ValidateJustErrors() then return false
				
		select selobj
		
		-- Find out the shared textures from the txd hierarchy for this ped, then remove them
		-- from the texmaplist for this ped export.
		RsPedRemoveSharedTextures &sharedTextures texmaplist maxsizelist isbumplist texmapobjlist maptypelist texturetemplatelist

		if (RsPedExportTextures texmaplist isbumplist pedDir pedExportInfo.ExportName texmapobjlist:texmapobjlist maptypelist:maptypelist texturetemplatelist:texturetemplatelist \
			streamedExport:streamedExport cutsceneExport:cutsceneExport overwriteTCS:pedExportInfo.overwriteTcs objDir:pedDir) == false then return false
		
		gRsULog.LogMessage ("After export textures")
		
		deletefile specfilename
		
		local pedTCSDir
		
		-- If a player export make sure to use the right tcs folder location to avoid streamed peds tcs
		-- coming out to  x:/gta5/cache/raw/streamedpeds/Player_Zero/Player_Zero/ for example
		-- bugstar:165742
		if ( cutsceneExport ) then
		(
			pedTCSDir = RsConfigGetStreamDir() + "cutspeds/" + pedExportInfo.ExportName + "/"
		)
		else if ( streamedExport ) then
		(
			pedTCSDir = RsConfigGetStreamDir() + "streamedpeds/" + pedExportInfo.ExportName + "/"
		)
		else
		(
			pedTCSDir = pedDir
		)		
		
		if (RsPedExportExtraTextures pedDir pedTCSDir pedExportInfo.ExportName overwriteTCS:pedExportInfo.overwriteTcs streamedExport:streamedExport cutsceneExport:cutsceneExport) == false then return false
		gRsULog.LogMessage ("After export extra textures")
		
		true
	),
	
	--------------------------------------------------------------
	-- export component and prop variation data
	--------------------------------------------------------------	
	fn ExportVariationMetaData pedExportInfo exportSubDir = 
	(
		try
		(
			pushPrompt ("Exporting metadata for " + pedExportInfo.obj.name)
			local metaPedPscDir = RsConfigGetMetadataDefinitionDir core:true + "game/peds/rendering/"
			local metaPedPscFile = metaPedPscDir + "pedvariations.psc"
			local metaPedPscFileLabelRevision = (metaPedPscFile + "@" + (RsProjectGetLabelName RsToolsCurrentLabelName))
			if ((getfiles metaPedPscFile).count == 0) do
			(
				-- PedVar isn't local to Perforce workspace. Pulling it down.
				gRsPerforce.sync metaPedPscFileLabelRevision
				if((getfiles metaPedPscFile).count == 0) do
				(		 
					gRsUlog.LogError ("Getting metadata definitions failed. Need to sync " + metaPedPscFile)
					return false
				)
			)	
			
			-- Check the tools labelled version of the psc file			
			local fstatRecords = gRsPerforce.run "fstat" #(metaPedPscFileLabelRevision) silent:true returnResult:true
			local checkForOverride = false
			local haveRev
			local labelRev			
			if(fstatRecords != undefined and fstatRecords.Records.Count > 0) do
			(
				-- The head revision is the labelled revision, when you fstat with the label name
				haveRev = fstatRecords.Item[0].Item["haveRev"] as integer
				labelRev = fstatRecords.Item[0].Item["headRev"] as integer

				if (haveRev > labelRev) do
				(
					checkForOverride = true
				)
			)
			
			-- See if the person is wanting to override the labelled version of psc
			local characterParams = RsPipelineParameters()
			local characterProcessorParamFile =  RsConfigGetToolsDir() + "etc/processors/RSG.Pipeline.Processor.Common.CharacterProcessor.xml"
			local paramName = "Variation Schema Revision"
			if ( checkForOverride ) do
			(
				if true == characterParams.Load characterProcessorParamFile do 
				(
					if true == characterParams.params.containskey[paramName] do 
					(
						local wantedRevision = characterParams.params.item[paramName] as integer
						if (haveRev != wantedRevision) do
						(
							gRsUlog.LogWarning ("Ped variations schema is version ("+ (haveRev as string) +"), not the labelled version (" \
								+ (labelRev as string) + ") and it's not the version overridden in: " + characterProcessorParamFile + " (" \
								+ (wantedRevision as string) +") - the labelled version is being force sync'd.")
							gRsPerforce.sync #(metaPedPscFileLabelRevision) force:true silent:true 
						)						
					)	
				)	
			)
			
			if pedExportInfo.overwriteMeta and doesFileExist pedExportInfo.metaFilePath do 
			(
				deleteFile pedExportInfo.metaFilePath
			)
			
			local metaUtils = RsPedMetaUtilSuite()
			metaUtils.InitWith pedExportInfo.metaFilePath
			
			local success = true 
			if ( not pedExportInfo.isDLCOutfit ) then
			(
				success = metaUtils.SyncComponentMeta pedExportInfo.obj
			)
			else
			(
				if (pedExportInfo.DLCOutfitName != undefined) then
				(
					success = metaUtils.SyncComponentMeta pedExportInfo.obj dlcName:pedExportInfo.DLCIdentifier
				)
				else 
				(
					gRsUlog.LogError "DLCOutfit was being exported, but no name for it was specified for metadata export!" 
					success = false
				)
			)
			
			if not success do 
			(
				popPrompt()
				return false
			)
			
			local outputDir = (RsConfigGetStreamDir() + exportSubDir + "/")
			local outputfile = outputDir + pedExportInfo.metaFileName
			
			if doesFileExist outputfile then 
			(
				setFileAttribute outputfile #readOnly false
				deleteFile outputfile
			) else if not isDirectoryWriteable(outputDir) do
			(
				makedir outputDir
			)
			success = copyFile pedExportInfo.metaFilePath outputfile
			if not success do 
			(
				popPrompt()
				gRsUlog.LogError ("Error in metadata export - pso.meta file could not be copied (From " + pedExportInfo.metaFilePath + " to " + outputfile + ")")
				return (gRsUlog.Validate())
			)
			
			popPrompt()
			
			return true
		)
		catch
		(
			popPrompt()
			
			gRsUlog.LogError ("Error in metadata export: "+(getCurrentException()))
			return (gRsUlog.Validate())
		)
	),

	--------------------------------------------------------------
	-- clone children from a node array
	--------------------------------------------------------------	
	fn CloneChildNodes src = (
		objList = #()

		for node in src do (
			append objList node
		)

		objList
	),
	
	--------------------------------------------------------------
	-- resourcify the model data
	--------------------------------------------------------------	
	fn ExportMetaData pedExportInfo = 
	(
		local streamedExport = pedExportInfo.isStreamedExport 
		local cutsceneExport = pedExportInfo.isCutscenePed 
		local imageDir = pedExportInfo.compOutputDir 		
		local ignoredComponents = pedExportInfo.ignoredComponents
		local createFragment = pedExportInfo.exportFragment
		local microMorphs = pedExportInfo.microMorphs
		local patchDir = RsConfigGetPatchDir()
		
		-- override the mipmap value for ped txd's
		if cutsceneExport do 
		(			
			local infoFileName = RsConfigGetBinDir() + "info.rbs"
			local infoFile = openfile infoFileName mode:"w+"
			format "set_mipmapcount_max(1)\n" to:infoFile 
			format "set_mipmap_interleaving(0)\n" to:infoFile 
			close infoFile
		)

		objList = CloneChildNodes pedExportInfo.obj.children
		if isValidNode $HiDefGeo then
			join objList $HiDefGeo.children

		-- Remove any ignored components
		if streamedExport do (
			if ignoredComponents != undefined then (
				for entry in ignoredComponents do (
					i = 1
					for obj in objList do (
						if entry == (filterstring obj.name " ")[1] then 
						(
							deleteItem objList i
						)
						i += 1
					)
				)
			)
		)
		
		local morphobjs = #()
		
		-- Set the morph target object 
		
		for i = 1 to objList.count do 
		(
			obj = objList[i]

			isMorph = false

			for mods in obj.modifiers where (isKindOf mods Morpher) and mods.enabled do 
			(
				append morphobjs obj
			)
		)

		pedFile = imageDir + "/" + pedExportInfo.ExportName
		playerFile = imageDir + "/" + pedExportInfo.ExportName

		texmaplist = #()
		maxsizelist = #()
		isbumplist = #()

		for obj in objList where not ObjIsProp obj do 
		(
			if streamedExport then 
			(
				RsSetMapsFlags false diff:true spec:false normal:false palette:false
				RsGetTexMapsFromObj obj texmaplist maxsizelist isbumplist
				RsSetMapsFlags true diff:true spec:true normal:true palette:true
			) 
			else 
			(
				RsSetMapsFlags true diff:true spec:true normal:true palette:true
				RsGetTexMapsFromObj obj texmaplist maxsizelist isbumplist
			)
		)
		
		if ignoredComponents.count == 0 then		
		(
			if not streamedExport or not RsTextureList.count > 0 then
			(
				--full component or full streamed textures
	 			texmaplist = join texmaplist RsTextureList
 			)
 			else
 			(
 				--streamed and component textures. RsTexture's has been pruned earlier	  
				texmaplist = RsTextureList
			)
		)
		else
		(
			for exportObj in objList do
			(
				meshTexPattern = ""
				tokens = filterstring exportObj.name "_"
				if (objIsProp exportObj) then
				(
					-- e.g. p_head_000 mesh part will look for "p_head_*_000*"
					meshTexPattern = "*" + tokens[1] + "_" + tokens[2] + "_*_" + tokens[3] + "*"
				)
				else
				(
					-- e.g. LOWR_001_U mesh part will look for "LOWR_*_001*"
					meshTexPattern = "*" + tokens[1] + "_*_" + tokens[2] + "*"
				)

				for tex in RsTextureList do
				(
					if (matchpattern tex pattern:meshTexPattern) do
					(
						appendIfUnique texmaplist tex
					)
				)
			)			
		)
		
		-- Might be dupes if we just added on the whole RsTextureList so take out here.
		texmaplist = makeUniqueArray texmaplist
		
		format "About to hit 'SetupAndResourcePedXml' :::: createFragment: %\n" (createFragment as string)
		SetupAndResourcePedXml pedExportInfo.ExportName imageDir false texmaplist objList morphobjs:morphobjs isStreamedExport:(streamedExport or cutsceneExport) createFragment:createFragment microMorphs:microMorphs
	),
	
	-- Function run by Ped Export's "Export" button:
	-- (takes settings in form of pre-prepared RsPedExportData struct)
	fn pedExport pedExportInfo createChangelist:true = 
	(
		local buildSuccess = true
		txdListInitialised = false
		
		gRsUlog.ProfileStart "Ped Export Function"
		gRsUlog.ProfileStart "pre-process and validations"
		
		PreProcess pedExportInfo
		
		-- Run pre-export scene validation:
		if not (RsPedExportValidate (selection as array) pedExportInfo exporting:true) do
		(		
			gRsULog.LogError "Character validation failed.  See previous errors."
			return false
		)

		-- Now that all the data has been validated, create a changelist with the name of the ped
		
		exportType = ""
		if (pedExportInfo.isCutscenePed) then
			exportType = "Cutscene Ped Export - "
		else if (pedExportInfo.isStreamedExport) then 
			exportType = "Streamed Ped Export - "
		else
			exportType = "Component Ped Export - "
		
		changelistDesc = exportType + pedExportInfo.pedName
		
		local clNum = undefined
		
		local existingChangelistNum = gRsPerforce.findChangelistByName changelistDesc
		if (existingChangelistNum != undefined) then
		(
			clNum = existingChangelistNum
		)
		else
		(
			clNum = if ( createChangelist ) then ( gRsPerforce.createChangelist changelistDesc ) else ( undefined )
		)
		
		-- Store the changelist number for later use
		pedExportInfo.changelistNum = clNum

		if (gPedTextureExportOps != undefined) do (gPedTextureExportOps.changelistNum = clNum)
		
		local autosaveStateSave = autosave.Enable

		if (gPedTextureExportOps != undefined) do
		(
			gPedTextureExportOps.changelistNum = clNum
			format "Adding ped files to changelist #%" clNum
		)
		
		-- These were initialised by RsPedExportValidate:
		local pedObj = pedExportInfo.obj
		local pedName = pedExportInfo.pedName
		
		local isPreview = pedExportInfo.previewExport
		local buildZips = pedExportInfo.buildZips
		local extractZips = pedExportInfo.extractZips
		
		-- Save pre-export backup:
		local backupFilepath
		if (maxfilename != "") do 
		(
			backupFilepath = maxfilePath + (getFilenameFile maxfilename) + "_preExportBackup.max"
			
			if (doesFileExist backupFilepath) do 
			(
				setFileAttribute backupFilepath #readOnly false
				deleteFile backupFilepath
			)
			
			saveMaxFile backupFilepath useNewFile:false clearNeedSaveFlag:false
		)
		
		if buildSuccess and isPreview do 
		(			
			local patchDir = RsConfigGetPatchDir()
			
			-- Create the preview folder if it doesn't already exist
			makedir patchDir
			if(RsDirectoryWriteable patchDir == false) do 
			(
				messagebox ("The preview folder cannot be written to - export cancelled (check if systrayrfs is using it)\n\n" + patchDir)
				buildSuccess = false
			)
			
			if buildSuccess and not pedExportInfo.preservePreview do 
			(
				buildSuccess = RsClearPatchFolder()
			)
		)
		
		-- Clear the ped resourcing queue:
		RsPedResourceQueue = #()
		local wildcardHeadMeshes = for child in pedObj where (matchPattern child.name pattern:"head_*") collect child
		local headMesh = if wildcardHeadMeshes.count > 0 then wildcardHeadMeshes[1] else pedObj.children[1]

		pedCDImageExportDir = RsConfigGetExportDir() + "models/cdimages/"
		propCDImageExportDir = pedCDImageExportDir
		
		-- cutspeds go to a different location to the rest
		if (pedExportInfo.isCutscenePed) then
		(
			pedCDImageExportDir = RsConfigGetExportDir() + "levels/" + RsConfigGetProjectName() + "/generic/cutspeds/"
			propCDImageExportDir += "streamedpedprops/"
		)
		else if (pedExportInfo.isStreamedExport) then 
		(
			pedCDImageExportDir += "streamedpeds/"
			propCDImageExportDir += "streamedpedprops/"
		)
		else
		(
			pedCDImageExportDir += "componentpeds/"
			propCDImageExportDir += "pedprops/"
		)
		
		-- Get the .ped.zip and .prop.zip filename
		local pedZipFilename = undefined
		local propZipFilename = undefined
		
		if undefined!=pedCDImageExportDir then
		(			
			local maxFile = (maxFilePath + maxFilename)
			-- Currently we only need to load the content tree for DLC to find out where we should be exporting the DLC data.
			local outputFiles = RsContentTree.FindOutputFiles maxFile
			local exportOutfitTheOldWay = false

			if (pedExportInfo.isDLCOutfit) do
			(
					for outputFile in outputFiles do
					(
						if (matchPattern outputFile pattern:"*.outfit_prop.zip") then
							propZipFilename = outputFile
						else if (matchPattern outputFile pattern:"*.outfit.zip") then
							pedZipFilename = outputFile
					)
					
					if (propZipFilename == undefined or pedZipFilename == undefined) do
					(
						exportOutfitTheOldWay = true
						gRsULog.LogWarning "No outfit output files found in content tree, exporting outfit the old way."
					)
			)
			
			-- If it's a DLC outfit for old ped then the above outfit stuff isn't relevant (and pedZipFilename and propZipFilename will be undefined) so go the old way.
			if ((pedExportInfo.isDLCPed and not pedExportInfo.isDLCOutfit) or exportOutfitTheOldWay) then
			(				
				-- Check to make sure there is an entry for this maxfile otherwise we don't know where the resulting zip file should end up.
				if (outputFiles.Count < 2) then
				(
					local dlcError = stringStream ""
					format "Invalid output files listed in dlc content.xml file. Peds should have ped AND prop data setup.  (Is the right branch selected?  Currently set to: %)." gRsBranch.name to:dlcError
					gRsULog.LogError dlcError
					if autosaveStateSave then
						autosave.Enable = true
					gRsUlog.ValidateJustErrors()
					return false
				)
				else
				(
					for outputFile in outputFiles do
					(
						if (matchPattern outputFile pattern:"*.prop.zip") then
							propZipFilename = outputFile
						else if (matchPattern outputFile pattern:"*.ped.zip") then
							pedZipFilename = outputFile
					)
				)
				
				if (pedZipFilename == undefined or propZipFilename == undefined) then
				(
					local dlcError = stringStream ""
					format "Invalid output files listed in dlc content.xml file. Peds should have ped AND prop data setup." to:dlcError
					gRsULog.LogError dlcError
					if autosaveStateSave then
						autosave.Enable = true
					return false
				)
			)
			else if (not pedExportInfo.isDLCPed and not pedExportInfo.isDLCOutfit) do
			(
				-- Non-DLC items, standard ped zip file.
				pedZipFilename = (pedCDImageExportDir + pedExportInfo.pedName + ".ped.zip")
				propZipFilename = (propCDImageExportDir + pedExportInfo.pedName + "_p.prop.zip")
			)
		)		
		
		local bundleZipsToCheck = #()
		-- Sync the .ped.zip files
		if ( pedExportInfo.compExport ) do
		(
			if ( pedCDImageExportDir != undefined ) do
				gRsPerforce.syncChanged (pedCDImageExportDir + "...")
				
			appendIfUnique bundleZipsToCheck pedZipFilename
		)
		
		-- Sync the .prop.zip files
		if ( pedExportInfo.propExport ) do
		(
			if ( propCDImageExportDir != undefined ) do
				gRsPerforce.syncChanged (propCDImageExportDir + "...")
			
			appendIfUnique bundleZipsToCheck propZipFilename
		)
		
		RsMakeSurePathExists pedExportInfo.metaFilePath
		gRsPerforce.sync #(pedExportInfo.metaFilePath) silent:true
		append bundleZipsToCheck pedExportInfo.metaFilePath
		
		local sceneXmlFilename = RsConfigGetAssetsDir() + "characters/" 
		if ( true == pedExportInfo.isCutscenePed ) then
			sceneXmlFilename += "cutspeds/"
		else if ( true == pedExportInfo.isStreamedExport ) then
			sceneXmlFilename += "streamedpeds/"
		else
			sceneXmlFilename += "componentpeds/"
		sceneXmlFilename += pedExportInfo.ExportName + ".xml"
		RsMakeSurePathExists sceneXmlFilename
		gRsPerforce.sync #(sceneXmlFilename) silent:true
		append bundleZipsToCheck sceneXmlFilename
		
		gRsUlog.LogMessage("Files to checkout: "+bundleZipsToCheck as string)
		
		RSpedIsWriteable bundleZipsToCheck changelistNum:pedExportInfo.changelistNum

		-- Check writability of buildfiles:
		if buildSuccess and pedExportInfo.propExport and extractZips do
		(
			local extractDir = pedExportInfo.propOutputDir
			-- Sync/extract zipfiles:
			buildSuccess = gRsPedZipExtract.preExportExtract askToGet:true \
									pedType:pedExportInfo.pedType pedName:pedName pedZipExtract:(pedExportInfo.IgnoredComponents.count > 0) \
									pedZipExtractDir:extractDir pedZipFilename:propZipFilename
		)
		if buildSuccess and pedExportInfo.compExport and extractZips do
		(
			local extractDir = pedExportInfo.compOutputDir
			
			-- Stream peds need to package the data up a bit differently so make sure to extract to the appropriate folder structure.
			if pedExportInfo.isStreamedExport then
				extractDir += ("/" + pedExportInfo.ExportName + "/assets/")
			
			-- Sync/extract zipfiles:
			buildSuccess = gRsPedZipExtract.preExportExtract askToGet:true \
									pedType:pedExportInfo.pedType pedName:pedName pedZipExtract:(pedExportInfo.IgnoredComponents.count > 0) \
									pedZipExtractDir:extractDir pedZipFilename:pedZipFilename
		)
		
		gRsUlog.ProfileEnd()
		gRsUlog.ProfileStart "Synching and extracting"
		
		-- Sync export textures
		pushprompt "Sync'ing export textures"
		exportTexturesPath = (RsConfigGetAssetsDir() + "characters/textures/" + pedName)
		gRsPerforce.syncChanged (exportTexturesPath + "/...")
		popprompt()
		
		gRsUlog.ProfileEnd()
		--try
		(
			gRsUlog.ProfileStart "Metadata export"
			-- Strip tags from object-names:
			local renameObjs = #()
			join renameObjs pedExportInfo.obj.children
			if (pedExportInfo.lodObj != undefined) do 
			(
				join renameObjs pedExportInfo.lodObj.children
			)
			if (pedExportInfo.lod2Obj != undefined) do 
			(
				join renameObjs pedExportInfo.lod2Obj.children
			)
			for obj in renameObjs do 
			(
				local newName = (filterString obj.name " ")[1]
				
				if obj.name != newName do 
				(
					obj.name = newName
				)
			)
			
			
			-- Do metadata export
			-- Don't pass ped props dir in as that's all scooped up for ped prop zips.
			metadataOutputDir = if (pedExportInfo.compExport) then (pedExportInfo.compOutputDir) else "componentpeds"			
			buildSuccess = ExportVariationMetaData pedExportInfo metadataOutputDir
			
			gRsUlog.ProfileEnd()
		
			gRsUlog.ProfileStart "Component exports"
			-- Do ped-component export:
			if buildSuccess and pedExportInfo.compExport do 
			(			
				local globalrootbone = rexGetSkinRootBone headMesh

				preCompExport pedExportInfo globalrootbone pedExportInfo.isStreamedExport

				-- Export ped:
				if buildSuccess do (buildSuccess = ExportPedModel pedExportInfo)
				
				if not buildSuccess do (pedExportInfo.revertObjs())
				
				if buildSuccess do (buildSuccess = gRsULog.ValidateJustErrors())
				
				if buildSuccess do (ExportMetaData pedExportInfo)
			)
			gRsUlog.ProfileEnd()
			
			gRsUlog.ProfileStart "Prop exports"
			-- Do props export:
			if buildSuccess and pedExportInfo.propExport do 
			(
				-- pedExportInfo.propExport is set to False if no props are found:				
				buildSuccess = (ExportProps pedExportInfo)
			)
			gRsUlog.ProfileEnd()
			
			UpdateDebugXMLFile pedExportInfo.pedName
			
			if buildSuccess do (buildSuccess = gRsULog.ValidateJustErrors())
		)		
--  		catch -- Safety catch since we're renaming objects
--  		(
--  			local ex = getCurrentException() as string
--  			if undefined==ex then
--  				ex = "No error description available"
--  			
--  			format "pedExport error: %\n" ex

--  			-- Revert object-names/materials:
--  			pedExportInfo.revertObjs()
--  			
--  			gRsULog.LogError ("*** "+ ex +" ***\n" )
--  			gRsULog.Validate()

--  			buildSuccess = false
--  		)
--  		
		gRsUlog.ProfileStart "Post process and asset packing"
		if pedExportInfo.compExport do 
		(		
			if (globalrootbone != undefined) do 
				postCompExport globalrootbone
		)

		-- DHM 29/08/2013; set folder to <pedname>_<outfitname> so it doesn't
		-- clash with main game assets for DLC. (Not sure if 'else' is required)
		
		if buildSuccess and pedExportInfo.compExport do 
		(
			local assetDir = RsConfigGetStreamDir() + pedExportInfo.compOutputDir + "/" + pedExportInfo.ExportName
			buildSuccess = BuildAP3PedResource pedExportInfo.isStreamedExport true pedExportInfo.pedName pedExportInfo.ExportName pedExportInfo.metaFileName zipFile:pedZipFilename zipFileDest:pedExportInfo.ExportName assetDir:assetDir patchExport:isPreview cutscenePed:pedExportInfo.isCutscenePed
		)
		
		if buildSuccess and pedExportInfo.propExport do 
		(
			local assetDir = RsConfigGetStreamDir() + pedExportInfo.propOutputDir + "/" + pedExportInfo.pedName + "_p"
			local propsExportOutputName =  if ( pedExportInfo.isDLCOutfit and pedExportInfo.DLCOutfitName != undefined ) then
			( 				
				assetDir += "_" + pedExportInfo.DLCOutfitName
				pedExportInfo.pedName + "_p_" + pedExportInfo.DLCOutfitName 
			) 
			else 
			( 				
				pedExportInfo.pedName + "_p"
			)
			buildSuccess = BuildAP3PedResource pedExportInfo.isStreamedExport false pedExportInfo.pedName pedExportInfo.ExportName pedExportInfo.metaFileName zipFile:propZipFilename zipFileDest:propsExportOutputName assetDir:assetDir patchExport:isPreview cutscenePed:pedExportInfo.isCutscenePed
		)
		
		-- Revert object-names/materials:
		pedExportInfo.revertObjs()
		
		-- Delete pre-export backup-save:
		if buildSuccess and (backupFilepath != undefined) and (doesFileExist backupFilepath) do 
		(
			deleteFile backupFilepath
		)
		
		-- Moved this to before the platform conversion so new ped.zips/meta files are added before, just incase
		-- a convert fails.
		gRsPerforce.postExportAdd cancel:(not buildSuccess) changelistNum:pedExportInfo.changelistNum exclusive:true
		
		gRsUlog.ProfileEnd()
		gRsUlog.ProfileStart "Platform conversion"
		
		if buildSuccess and buildZips and not isPreview do 
		(			
			if pedExportInfo.compExport do 
			(
				gRsPedBuildImage.buildPedImage streamedExport:pedExportInfo.isStreamedExport cutsceneExport:pedExportInfo.isCutscenePed pedname:pedExportInfo.pedName zipFilename:pedZipFilename
			)
			if pedExportInfo.propExport do 
			(
				if pedExportInfo.isDLCPed or pedExportInfo.isDLCOutfit then
					gRsPedBuildImage.buildPropImage streamedPropExport:pedExportInfo.isStreamedPropExport zipFilename:propZipFilename
				else
				(
					-- AJM: If not doing a component export then add the .ped.zip filename to the build command for the props so
					-- that the metadata gets taken into the RPF.
					if ( not pedExportInfo.compExport ) then
					(
						gRsPedBuildImage.buildPropImage streamedPropExport:pedExportInfo.isStreamedPropExport pedZipFilename:pedZipFilename
					)
					else
					(
						gRsPedBuildImage.buildPropImage streamedPropExport:pedExportInfo.isStreamedPropExport
					)
				)
			)
		)		
		
		gRsUlog.ProfileEnd()
		
		-- Adds/Marks for edit the dds and tcs files created during export, adds them to the changelist if one
		-- was created, and submits (true passed)
		gPedTextureExportOps.doPerforceCommands revertUnchanged:true
		-- Get rid of texture ops struct after export.
		gPedTextureExportOps = undefined

		if autosaveStateSave then
			autosave.Enable = true
		
		gRsUlog.ProfileEnd()
		gRsULog.Validate()
	)
)
gRsPedExport = RsPedExport()
