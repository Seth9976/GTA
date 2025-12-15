------------------------------------------------------------------------------------
-- Functions/structures used by Procedural Painter system
------------------------------------------------------------------------------------

RSTA_LoadCommonFunction #("fn_RSTA_vertexColours.ms")

------------------------------------------------------------------------------------
-- Structures for storing procedural-object data loaded from procedural.dat:
------------------------------------------------------------------------------------
global RsProceduralTypeData
struct RsProcObjMeshStruct (meshEdges = #(), boxEdges = #(), screenSizeMult, centreOffset)
struct RsProcObjDef 
(
	procName, modelName,
	density = 1.0, 
	minRot = (eulerAngles 0 0 0), maxRot = (eulerAngles 0 0 360), 
	scaleMin = [1,1], scaleMax = [1,1], -- XY scale is represented by first value, it's converted to a point3 after randomisation
	minZOff = 0.0, maxZOff = 0.0, -- Z-position offset
	align = true, useGrid = false,
	
	-- Bits for plants:
	isPlant = false,
	slotID = 0, modelID = 0, textureID = 0, 
	gndScaleXYRange = 0.0, 
	gndScaleZRange = 0.0, 
	gndDensityRange = 0.0,
	
	-- Set to default ground-colour:
	colour, 

	plantMeshes, objMeshNames, objMeshes, -- These are referenced between lists of RsProcObjDefs
	
	modelEdges, boxEdges, centreOffset = [0,0,0], screenSizeMult = 0.0, seed = (random 0 1000000),
	
		
	------------------------------------------------------------------------------------
	-- Function extracts procedural-object meshes from their zipfiles , and 
	-- converts them to text-format.  Needs to be called at least once.
	------------------------------------------------------------------------------------
	fn updateProcObjMeshes = 
	(
		-- Get plants-zipfile path:
		local plantsZipPath = RsConfigGetAssetsDir() + "export/models/plantsmgr.idd.zip"
		local plantsZipPath
		local plantsFilename = "plantsmgr"
		local plantsFileInfo = RsProjectContentFind plantsFilename
		if (plantsFileInfo != undefined) do 
		(
			plantsZipPath = (RsMakeSafeSlashes (plantsFileInfo.path + "/")) + plantsFilename + ".idd.zip"
		)
		
		-- Get procobjs-zipfile path:
		local procObjZipPath
		local procObjFilename = "procobj"
		local procObjFileInfo = RsProjectContentFind procObjFilename type:"mapzip"
		if (procObjFileInfo != undefined) do 
		(
			procObjZipPath = (RsMakeSafeSlashes (procObjFileInfo.path + "/")) + procObjFilename + ".zip"
		)
		
		-- Sync to latest proc-model files:
		pushPrompt "Updating procedural-object model-files..."
		gRsPerforce.syncChanged #(plantsZipPath, procObjZipPath) silent:false clobberAsk:true
		popPrompt()
		
		-- Sub-function updates either procObj or plantsMgr mesh-directories:
		fn updateProcMeshFiles zipFilename plants:false forced:false = 
		(
			local notCancelled = true
			
			local zipName = (filterString (getFilenameFile zipFilename) ".")[1]
			local zipChangeTime = getFileModDate zipFilename
			local changeFilename = RsProcObjMeshDir + zipName + ".txt"
			
			local meshDir = RsProcObjMeshDir + zipName + "/"
			local extractDir = meshDir + "extract/"

			local fileChanged = true
			
			local readChangeFile = openFile changeFilename		
			if not forced and (readChangeFile != undefined) and (doesFileExist meshDir) do 
			(
				skipToNextLine readChangeFile
				local zipLastExtracted = readLine readChangeFile
				close readChangeFile
				
				if (zipChangeTime == zipLastExtracted) do 
				(
					fileChanged = false
				)
			)
			
			if fileChanged do 
			(
				progressStart ("Extract Meshes: " + zipName)
				
				-- Remove existing files:
				hiddenDosCommand ("rmDir /S/Q " + (RsMakeBackSlashes meshDir))
				
				if doesFileExist changeFilename do 
				(
					setFileAttribute changeFilename #readonly false
					deleteFile changeFilename
				)

				RsMakeSurePathExists extractDir
				
				local zipFile = (dotNetClass "Ionic.Zip.ZipFile").Read zipFilename
				zipFile.ExtractAll extractDir
				zipFile.dispose()
				
				-- Sub-function converts mesh to text format:
				fn convertMesh fromFilename toFilename meshDir = 
				(
					local meshConverter = RsMakeBackSlashes (RsConfigGetToolsBinDir() + "/demesh/mesh_to_txtmesh.exe")
					
					hiddenDosCommand (meshConverter + " " + (RsMakeBackSlashes fromFilename) + " " + (RsMakeBackSlashes (meshDir + toFilename)))
				)
				
				if plants then 
				(
					local dirs = getDirectories (extractDir + "*")
					
					for n = 1 to dirs.count while notCancelled = progressUpdate (100.0 * n / dirs.count) do 
					(
						local dir = dirs[n]
						local subDirName = (filterString (pathConfig.stripPathToLeaf dir) "\\")[1]
						
						-- New mesh-objects are renamed after their directory:
						local filename = (getFiles (dir + "*.mesh"))[1]
							
						convertMesh filename subDirName meshDir
					)
				)
				else 
				(
					-- Extract mesh-files from sub-zips
					for filename in getFiles (extractDir + "*.zip") do 
					(
						local zipFile = (dotNetClass "Ionic.Zip.ZipFile").Read filename
						
						for entryNum = 0 to zipfile.count - 1 do
						(
							if matchPattern zipFile.item[entryNum].filename pattern:"*.mesh" do 
							(
								zipFile.item[entryNum].extract extractDir
							)
						)

						zipFile.dispose()
					)
					
					-- Convert meshes to text:
					local filenames = getFiles (extractDir + "*.mesh")
					for n = 1 to filenames.count while notCancelled = progressUpdate (100.0 * n / filenames.count) do 
					(
						local filename = filenames[n]
						convertMesh filename (getFilenameFile filename) meshDir
					)
				)
				
				-- Remove temporary extraction-folder:
				hiddendoscommand ("rmDir /S/Q " + (RsMakeBackSlashes extractDir))

				if notCancelled do 
				(
					-- Store extracted zipfile's change-time:
					local saveChangeFile = createFile changeFilename
					format "%\n%\n" zipFilename zipChangeTime to:saveChangeFile
					close saveChangeFile
				)
					
				progressEnd()
			)
			
			return notCancelled
		)

		local notCancelled = true
		
		local procMeshNames = #()
		local procMeshes = #()
		
		if (procObjZipPath != undefined) and (doesFileExist procObjZipPath) do 
		(
			notCancelled = updateProcMeshFiles procObjZipPath meshNames:procMeshNames meshes:procMeshes
		)
			
		if notCancelled and (doesFileExist plantsZipPath) do 
		(
			notCancelled = updateProcMeshFiles plantsZipPath plants:true meshNames:procMeshNames meshes:procMeshes
		)
		
		return notCancelled
	),
	
	------------------------------------------------------------------------------------
	-- Generate edge-list for drawing a bounding-box:
	------------------------------------------------------------------------------------
	fn genBoxEdges bboxMin bboxMax = 
	(
		#(
			#(
				[bboxMax.x, bboxMax.y, bboxMin.z], [bboxMin.x, bboxMax.y, bboxMin.z], [bboxMin.x, bboxMin.y, bboxMin.z], [bboxMax.x, bboxMin.y, bboxMin.z], [bboxMax.x, bboxMax.y, bboxMin.z], 
				[bboxMax.x, bboxMax.y, bboxMax.z], [bboxMin.x, bboxMax.y, bboxMax.z], [bboxMin.x, bboxMin.y, bboxMax.z], [bboxMax.x, bboxMin.y, bboxMax.z], [bboxMax.x, bboxMax.y, bboxMax.z]
			),
			#([bboxMin.x, bboxMax.y, bboxMin.z], [bboxMin.x, bboxMax.y, bboxMax.z]),
			#([bboxMin.x, bboxMin.y, bboxMin.z], [bboxMin.x, bboxMin.y, bboxMax.z]),
			#([bboxMax.x, bboxMin.y, bboxMin.z], [bboxMax.x, bboxMin.y, bboxMax.z])
		)
	),
	
	------------------------------------------------------------------------------------
	-- Build array of procedural-plant mesh edge-lists:
	------------------------------------------------------------------------------------
	fn loadProcPlantEdges = 
	(
		RsProcObjDef.updateProcObjMeshes()
		
		local plantMeshPath = stringStream = RsProcObjMeshDir + "plantsMgr/"
		
		local plantMeshes = #()
		
		for filename in (getFiles (plantMeshPath + "*.mesh")) do 
		(
			-- Filename is of format "grass02_lod2" or "grass01"
			local plantName = getFilenameFile filename
			
			-- AJM: Just getting this working quickly for the meta file change as this was broken 
			-- with the latest plantsmgr.idd because the slot IDs got removed, so leaving this as them
			-- all being the same slot.
			local slotNum = 1
			if (plantMeshes.count < slotNum) do 
			(
				plantMeshes[slotNum] = #()
			)
			
			local modelNum = (((substring plantName 6 2) as integer) + 1)
			if (plantMeshes[slotNum][modelNum] == undefined) do 
			(
				plantMeshes[slotNum][modelNum] = RsProcObjMeshStruct()
			)
			local plantMeshStruct = plantMeshes[slotNum][modelNum]
			
			local lodNum = plantName[12]
			lodNum = if (lodNum == undefined) then 1 else 
			(
				(lodNum as integer) + 1
			)
			
			local procMesh = RsImportMeshFile filename
			
			if (lodNum == 1) do 
			(
				local vertPosList = for vertNum = 1 to procMesh.numVerts collect (meshop.getVert procMesh vertNum)	
				local bboxMin, bboxMax
				RsGetBBox vertPosList &bboxMin &bboxMax

				-- Use boundingbox size to generate value for deciding when object should be drawn as marker or a model:			
				plantMeshStruct.screenSizeMult = 2 * (distance bboxMin bboxMax)
				plantMeshStruct.centreOffset = bboxMin + (0.5 * (bboxMax - bboxMin))
				plantMeshStruct.boxEdges = genBoxEdges bboxMin bboxMax
			)
				
			plantMeshStruct.meshEdges[lodNum] = (RsMeshToEdgeList procMesh)
		)
		
		return plantMeshes
	),
	
	------------------------------------------------------------------------------------
	-- Build array of procedural-object model-meshes, creating LODs:
	------------------------------------------------------------------------------------
	fn loadProcObjModel modelName lodThresh:200 = 
	(
		local outVal
		
		-- Load the specified proc-obj mesh:
		local meshPath = RsProcObjMeshDir + "procObj/" + modelName + ".mesh"
		local procMesh = RsImportMeshFile meshPath
		
		if (procMesh == undefined) then return undefined else 
		(
			outVal = RsProcObjMeshStruct()
			
			-- Add mesh-edges to struct:
			append outVal.meshEdges (RsMeshToEdgeList procMesh)
			
			local vertPosList = for vertNum = 1 to procMesh.numVerts collect (meshop.getVert procMesh vertNum)	
			local bboxMin, bboxMax
			RsGetBBox vertPosList &bboxMin &bboxMax

			-- Use boundingbox size to generate value for deciding when object should be drawn as marker or a model:			
			outVal.screenSizeMult = 2 * (distance bboxMin bboxMax)
			outVal.centreOffset = bboxMin + (0.5 * (bboxMax - bboxMin))
			outVal.boxEdges = genBoxEdges bboxMin bboxMax
			--format "%: %\n" modelName procMesh.numFaces

			if (procMesh.numFaces > lodThresh) do 
			(
				suspendEditing()
				undo off 
				(
					local tempObj = editable_mesh()
					local optMod = proOptimizer()
					local selMod = turn_to_mesh()
					
					tempObj.mesh = procMesh
					addmodifier tempObj optMod
					addmodifier tempObj selMod

					-- Generate LOD-meshes:
					for optVal in #(30, 5) do 
					(
						optMod.VertexPercent = optVal
						optMod.Calculate = true

						append outVal.meshEdges (RsMeshToEdgeList tempObj.mesh)
					)
					
					delete tempObj
				)
				resumeEditing()
			)
		)
		
		return outVal
	),
	
	------------------------------------------------------------------------------------
	-- Function to read an xml attribute as a certain type.  ValueFound is used so later
	-- when reading values we know whether a value was missing and so it skips adding
	-- the struct
	------------------------------------------------------------------------------------
	fn getXmlValueAttribute xmlNode elemName returnType valueFound = (

		valueToReturn = undefined
		theAttribute = undefined
		theElement = RsGetXmlElement xmlNode elemName					
		if (undefined == theElement) do
		(
			gRsUlog.LogError ("Couldn't find xml element: " + elemName + " in procedural.meta") context:"procedural.meta"
			valueFound = false
			return undefined
		)

		theAttribute = theElement.Attributes.ItemOf("value")
		if (undefined == theAttribute) do
		(
			gRsUlog.LogError ("Couldn't find value attribute for: " + elemName + " in procedural.meta") context:"procedural.meta"
			valueFound = false
			return undefined
		)					
		valueToReturn = (theAttribute.value as returnType)
		if (valueToReturn == undefined or valueToReturn == "") do ( valueFound = false )
		
		valueToReturn
	),
	------------------------------------------------------------------------------------
	-- Load procedural-objects data from procedural.dat
	------------------------------------------------------------------------------------
	fn loadProceduralEntries = 
	(
		struct procObjGrpsDef 
		(
			names = #(), 
			nameHashes = #(), 
			objLists = #(), 
			hasGndDensity = #{},
			hasGndScaleXY = #{}, 
			hasGndScaleZ = #{}, 
			hasGndTint = #{}, 
			plantMeshes = #(), 
			objMeshNames = #(), 
			objMeshes = #(),
			numProcObjs = 0,
			numPlantObjs = 0
		)
			
		local outVal = procObjGrpsDef()
		
		if not doesFileExist RsProceduralMatListFilename do return outVal
		pushPrompt "Reading definitions-list from procedural.dat..."
		
		local procTypeModels = #()
		
		-- ProcObj types with ProcGrass field are recorded here:
		local procObjGrassNames = #()
		local plantProcNames = #()
		
		(
			local logWarning = false 
			
			local xmlDoc = XMLDocument()
			xmlDoc.init()
			xmlDoc.load RsProceduralMatListFilename
			local xmlRoot = xmlDoc.document.DocumentElement
			
			gRsUlog.init "procedural.meta" appendToFile:false
					
			if xmlRoot != undefined then 
			(
				procObjInfosNode = RsGetXmlElement xmlRoot "procObjInfos"
				plantInfosNode = RsGetXmlElement xmlRoot "plantInfos"
			)
			else
			(
				gRsUlog.LogWarning "procedural.meta could not be read!" context:"procedural.meta"
				popPrompt()
				return outVal
			)			
			
			-- Load non-plant procedurals:
			for idx = 0 to (procObjInfosNode.childNodes.count - 1) do
			(
				local item = procObjInfosNode.childNodes.itemof(idx)
				local tagNode = RsGetXmlElement item "Tag"
				local tagText = tagNode.innerText
			
				local procTypeNum = findItem outVal.names tagText
				if (procTypeNum == 0) do 
				(
					append outVal.names tagText
					append outVal.nameHashes (getHashValue (toUpper tagText) 1)
					append outVal.objLists #()
					append procTypeModels #()
					procTypeNum = outVal.names.count
				)

				-- If "PROCGRASS NAME" is set, remember for later:
				if (procObjGrassNames[procTypeNum] == undefined) do 
				(
					local procGrassNameNode = RsGetXmlElement item "PlantTag"
					local procGrassName = if ( procGrassNameNode != undefined ) then procGrassNameNode.innerText else ""

					if procGrassName != undefined and procGrassName != "" do 
					(
						procObjGrassNames[procTypeNum] = (toUpper procGrassName)
					)
				)				
				
				local addStruct = true
				local spacingVal 		= RsProcObjDef.getXmlValueAttribute item "Spacing" float &addStruct
				local minXRotVal 		= RsProcObjDef.getXmlValueAttribute item "MinXRotation" float &addStruct
				local maxXRotVal 	= RsProcObjDef.getXmlValueAttribute item "MaxXRotation" float &addStruct
				local minYRotVal 		= RsProcObjDef.getXmlValueAttribute item "MinYRotation" float &addStruct
				local maxYRotVal 	= RsProcObjDef.getXmlValueAttribute item "MaxYRotation" float &addStruct
				local minZRotVal 		= RsProcObjDef.getXmlValueAttribute item "MinZRotation" float &addStruct
				local maxZRotVal 	= RsProcObjDef.getXmlValueAttribute item "MaxZRotation" float &addStruct	
				local minScaleVal		= RsProcObjDef.getXmlValueAttribute item "MinScale" float &addStruct
				local maxScaleVal 	= RsProcObjDef.getXmlValueAttribute item "MaxScale" float &addStruct		
				local minZOffsetVal 	= RsProcObjDef.getXmlValueAttribute item "MinZOffset" float &addStruct
				local maxZOffsetVal = RsProcObjDef.getXmlValueAttribute item "MaxZOffset" float &addStruct		
				local uniformScale 	= ((RsProcObjDef.getXmlValueAttribute item "MinScaleZ" float &addStruct) == -1.0)
				local scaleMinZVal 	= if uniformScale then 1.0 else (RsProcObjDef.getXmlValueAttribute item "MinScaleZ" float &addStruct)
				local scaleMaxZVal 	= if uniformScale then 1.0 else (RsProcObjDef.getXmlValueAttribute item "MaxScaleZ" float &addStruct)	
				
				local modelName 	= 	if ((thisVal = RsGetXmlElement item "ModelName") != undefined) then (thisVal.innerText)
				local flags 				= 	if ((thisVal = RsGetXmlElement item "Flags") != undefined) then (thisVal.innerText)
				
				if (modelName == "" or modelName == undefined) do addStruct = false
				
				if (addStruct) do
				(
					local procDataDef = RsProcObjDef procName:tagText modelName:modelName \
						objMeshNames:outVal.objMeshNames objMeshes:outVal.objMeshes \ 
						density:(1.0 / spacingVal) \
						minRot:(eulerAngles minXRotVal maxXRotVal minYRotVal) \
						maxRot:(eulerAngles maxYRotVal minZRotVal maxZRotVal) \
						scaleMin:[minScaleVal,scaleMinZVal] scaleMax:[maxScaleVal,scaleMaxZVal] \
						minZOff:minZOffsetVal maxZOff:maxZOffsetVal \
						align:(matchpattern flags pattern:"*PROCOBJ_ALIGN_OBJ*") \
						useGrid:(matchpattern flags pattern:"*PROCOBJ_USE_GRID*")

					append procTypeModels[procTypeNum] tagText
					append outVal.objLists[procTypeNum] procDataDef
				)
			) -- end of procObjInfos loop
			outVal.numProcObjs = outVal.names.count
			
			-- Load plant procedurals:
			for idx = 0 to (plantInfosNode.childNodes.count - 1) do
			(
				local item = plantInfosNode.childNodes.itemof(idx)
				local tagNode = RsGetXmlElement item "Tag"
				local tagText = tagNode.innerText
			
				local procTypeNum = findItem outVal.names tagText
				if (procTypeNum == 0) do 
				(
					append outVal.names tagText
					append outVal.nameHashes (getHashValue (toUpper tagText) 1)
					append outVal.objLists #()
					append procTypeModels #()
					procTypeNum = outVal.names.count
				)
				
				local addStruct = true				
				-- This is an ARGB hex value
				local gndColourHex = RsProcObjDef.getXmlValueAttribute item "GroundColor" string &addStruct
				local defaultGndColour = RsHexARGBToColor gndColourHex
				
				-- Slot ID doesn't exist anymore
				local slotIDVal 		= 0
				local modelIDVal 		= RsProcObjDef.getXmlValueAttribute item "ModelId" integer &addStruct
				local textureIDVal	= RsProcObjDef.getXmlValueAttribute item "TextureId" integer &addStruct

				local scaleXYZ		= RsProcObjDef.getXmlValueAttribute item "ScaleXY" float &addStruct
				local scaleZ 			= RsProcObjDef.getXmlValueAttribute item "ScaleZ" float &addStruct
				local scaleVarXY 	= RsProcObjDef.getXmlValueAttribute item "ScaleVariationXY" float &addStruct
				local scaleVarZ 		= RsProcObjDef.getXmlValueAttribute item "ScaleVariationZ" float &addStruct				
				local scaleVal 		= [scaleXYZ, scaleZ]
				local scaleVar 		= [scaleVarXY, scaleVarZ]
				
				local density 				=	RsProcObjDef.getXmlValueAttribute item "Density" float &addStruct
				local gndScaleXYRange	=	RsProcObjDef.getXmlValueAttribute item "ScaleRangeXYZ" float &addStruct
				local gndScaleZRange 	=	RsProcObjDef.getXmlValueAttribute item "ScaleRangeZ" float &addStruct
				local gndDensityRange 	=	RsProcObjDef.getXmlValueAttribute item "DensityRange" float &addStruct

				if (addStruct) do
				(
					outVal.hasGndTint[procTypeNum] = true
					
					if (gndDensityRange != 0) do 
					(
						outVal.hasGndDensity[procTypeNum] = true
						
						if (gndDensityRange > density) do 
						(
							gndDensityRange = density
							
							logWarning = true
							local msg = stringstream ""
							format "%'s DensityRange (%) is greater than its Density value (%)" tagText gndDensityRange density to:msg
							gRsUlog.LogWarning (msg as string) context:"procedural.meta"
						)
					)
					if (gndScaleXYRange != 0) and (gndScaleXYRange != undefined) do 
					(
						outVal.hasGndScaleXY[procTypeNum] = true
						
						if (gndScaleXYRange > scaleXYZ) do 
						(
							logWarning = true
							local msg = stringstream ""
							format "%'s ScaleRangeXYZ (%) is greater than its ScaleXY value (%)" tagText gndScaleXYRange scaleXYZ to:msg
							gRsUlog.LogWarning (msg as string) context:"procedural.meta"
						)
					)
					if (gndScaleZRange != 0) and (gndScaleZRange != undefined) do 
					(
						outVal.hasGndScaleZ[procTypeNum] = true
						
						if (gndScaleZRange > scaleZ) do 
						(
							logWarning = true
							local msg = stringstream ""
							format "%'s ScaleRangeZ (%) is greater than its ScaleZ value (%)" tagText gndScaleZRange scaleZ to:msg
							gRsUlog.LogWarning (msg as string) context:"procedural.meta"
						)
					)
					
					local procDataDef = RsProcObjDef procName:tagText \
						isPlant:true plantMeshes:outVal.plantMeshes \
						slotID:slotIDVal modelID:modelIDVal textureID:textureIDVal \
						scaleMin:(scaleVal) scaleMax:(scaleVal + scaleVar) \ 
						density:density colour:defaultGndColour \
						gndScaleXYRange:gndScaleXYRange gndScaleZRange:gndScaleZRange gndDensityRange:gndDensityRange

					plantProcNames[procTypeNum] = toUpper tagText
					append outVal.objLists[procTypeNum] procDataDef
				)
			)
			outVal.numPlantObjs = outVal.names.count - outVal.numProcObjs
			
			-- Throw up any warnings/errors:
			gRsUlog.Validate()
		)

		-- Add requested grass-procobjs to non-grass proc-types that have "PROCGRASS NAME" set:
		if (procObjGrassNames.count != 0) do 
		(
			for procNum = 1 to procObjGrassNames.count where (procObjGrassNames[procNum] != undefined) do 
			(
				local plantNum = findItem plantProcNames procObjGrassNames[procNum] 
				
				if (plantNum != 0) do 
				(
					outVal.hasGndTint[procNum] = true
					if outVal.hasGndDensity[plantNum] do (outVal.hasGndDensity[procNum] = true)
					if outVal.hasGndScaleXY[plantNum] do (outVal.hasGndScaleXY[procNum] = true)
					if outVal.hasGndScaleZ[plantNum] do (outVal.hasGndScaleZ[procNum] = true)
					
					join outVal.objLists[procNum] outVal.objLists[plantNum]
				)
			)
		)
		
		popPrompt()
		
		return outVal
	),
	
	-- Loads model-data for this struct-instance's procedural object:
	fn init = 
	(
		local procMesh, modelStruct
		
		if isPlant then 
		(
			-- Build the referenced plant-mesh array if empty:
			if (plantMeshes.count == 0) do 
			(
				pushPrompt "Loading procedural grass meshes"
				
				join plantMeshes (loadProcPlantEdges())
				
				popPrompt()
			)
			
			-- Get edge-data from plant-meshes array:
			local slotArray = plantMeshes[slotID + 1]
			if (slotArray != undefined) do 
			(
				modelStruct = slotArray[modelID + 1]
			)
		)
		else 
		(
			local findMeshNum = findItem objMeshNames modelName
			
			if findMeshNum == 0 do 
			(
				pushPrompt ("Loading mesh: " + modelName)
				append objMeshes (loadProcObjModel modelName)
				append objMeshNames modelName
				popPrompt()
				
				findMeshNum = objMeshNames.count
			)
			
			modelStruct = objMeshes[findMeshNum]
		)
		
		if (modelStruct != undefined) do 
		(
			modelEdges = modelStruct.meshEdges
			boxEdges = modelStruct.boxEdges
			screenSizeMult = modelStruct.screenSizeMult 
			centreOffset = modelStruct.centreOffset 
		)

		OK
	)
)

-- Syncs/loads procedural data:
fn RsProcDataLoad reload:False = 
(
	local shortFilename = (filenameFromPath RsProceduralMatListFilename)
	local fileTime = if (doesFileExist RsProceduralMatListFilename) then (getFileModDate RsProceduralMatListFilename) else ""
	
	-- Sync to latest procedural.meta:
	pushPrompt ("Checking P4 for updates to " + shortFilename + "...")
	gRsPerforce.sync #(RsProceduralMatListFilename) silent:True clobberAsk:True
	popPrompt()
	
	local doUpdateRexList = (doesFileExist RsProceduralMatListFilename) and ((getFileModDate RsProceduralMatListFilename) != fileTime)
	local doUpdateData = doUpdateRexList or reload or (RsProceduralTypeData == undefined)
	
	if doUpdateData do 
	(
		-- Regenerate proc-data global struct, clearing loaded models:
		RsProceduralTypeData = RsProcObjDef.loadProceduralEntries()
	)
	
	if doUpdateRexList do 
	(
		-- Update RexBoundMtl's procedurals-list if list has changed since last load:
		RsSetRexProceduralList names:RsProceduralTypeData.names
	)
)

------------------------------------------------------------------------------------
-- Structure used to copy procedural data between two objects
-- To use, call function: 
--		RsColDataXferStruct.xferData fromObj toObj
------------------------------------------------------------------------------------
struct RsColDataXferStruct 
(
	obj,
	
	faces = #(), 
	verts = #(),
	
	colMats, colMatFaces,
	scaleDensityVals, gndTintVals, 
	objHasGndTint = false,
	procTypeNames, procTypeNums, procTypeFaces,
	
	scaleXYZfaces = #{},
	scaleZfaces = #{},
	densityfaces = #{},
	scaleDensityFaces = #{},
	tintedfaces = #{},
	
	useProcTintIdx = (getAttrIndex "Gta Collision" "Use Procedural Tint"),
	
	-- Get/set an object's procedural data:
	fn copyData asClass: copyFrom: cacheData: progressVal: progressTotal: = 
	(
		local success = True
		
		if (asClass == unsupplied) do 
		(
			asClass = case classOf obj of 
			(
				Editable_Poly:Editable_Poly
				PolyMeshObject:Editable_Poly
				default:Editable_Mesh
			)
		)
		
		local isSourceObj = (copyFrom == unsupplied)
		local copyFromData
		
		-- Create another instance of this struct to get the source-object's face/vertex data:
		if not isSourceObj do 
		(
			copyFromData = RsColDataXferStruct obj:copyFrom
			success = copyFromData.copyData asClass:asClass cacheData:cacheData
		)
		
		if not success do return False
		
		local isColMesh = isKindOf obj col_mesh

		local meshObj = obj
		
		if not isKindOf meshObj asClass do 
		(
			-- Don't edit the source-object, make a temporary copy:
			if isSourceObj do 
			(
				meshObj = copy obj
			)
			
			if isColMesh do 
			(
				col2Mesh meshObj
				
				-- Copying col_meshes removes their materials, so replace now:
				meshObj.material = obj.material
			)
			
			case asClass of 
			(
				editable_mesh:(convertToMesh meshObj)
				editable_poly:(convertToPoly meshObj)
			)
		)
		
		local objOp = RsMeshPolyOp meshObj
		local objGetFace = RsGetFaceFunc meshObj
		
		faces = for faceNum = 1 to (getNumFaces meshObj) collect (objOp.getFaceCenter meshObj faceNum node:meshObj)
		verts = for vertNum = 1 to (getNumVerts meshObj) collect (objOp.getVert meshObj vertNum node:meshObj)

		-- UV-channels used to store collision-data:
		local nameHashChan = 23
		local scaleDensityChan = if isColMesh then 12 else 24
		local gndTintChan = if isColMesh then 11 else 25
		local secSurfChan = if isColMesh then 10 else 23
		local secSurfSubChan = 3	-- This is stored in the z subchannel on geometry
		
		-- Default scaleXYZ value is 0.53:
		local defaultScaleDensityVal = [1, 0.53, 1]
		
		-- Get the master procedural-types list, if undefined:
		if (RsProceduralTypeData == undefined) do 
		(
			RsProceduralTypeData = RsProcObjDef.loadProceduralEntries()
		)
		
		local procNames = RsProceduralTypeData.names
		local procHashes = RsProceduralTypeData.nameHashes
		
		-- Collect collision-materials used on each face (used for either copy-to and copy-from objects)
		if isColMesh do 
		(
			local getMatFaces = #()
			local getMats = RsGetMaterialsOnObjFaces meshObj faceLists:getMatFaces
			
			-- Remove non-collision materials, and combine matching ones:
			colMats = #()
			colMatFaces = #()
			
			for matNum = 1 to getMats.count do 
			(
				local newMat = getMats[matNum]
				
				local keepLooking = true
				for findMatNum = 1 to colMats.count while keepLooking do 
				(
					if (rexAreMatsEqual newMat colMats[findMatNum]) do 
					(
						keepLooking = false
						colMatFaces[findMatNum] += getMatFaces[matNum]
					)
				)
				
				if keepLooking do 
				(
					append colMats newMat
					append colMatFaces getMatFaces[matNum]
				)
			)
		)
		
		-- If object is a data-source, get the data that's going to be transferred:
		if isSourceObj then 
		(			
			local validProcsFound = false
			
			-- Get procedural-faces data:
			if isColMesh then 
			(
				-- Does collisionmesh have "Use Procedural Tint" attribute set?
				objHasGndTint = getAttr obj useProcTintIdx
				
				local getProcNames = #()
				local getProcNums = #()
				local getProcFaces = #()
				
				for matNum = 1 to colMats.count where (isKindOf colMats[matNum] RexBoundMtl) do 
				(
					local procName = RexGetProceduralName colMats[matNum]

					if (procName != "") do 
					(
						local procHash = getHashValue (toUpper procName) 1
						local procNum = findItem procHashes procHash
						
						if (procNum != 0) do 
						(
							local foundAlreadyNum = findItem getProcNums procNum
							
							if (foundAlreadyNum == 0) then 
							(
								append getProcNums procNum
								append getProcNames procNames[procNum]
								append getProcFaces colMatFaces[matNum]
							)
							else 
							(
								getProcFaces[foundAlreadyNum] += colMatFaces[matNum]
							)
						)
					)
				)
				
				if (getProcNums.count != 0) do 
				(
					validProcsFound = true
					procTypeNames = getProcNames
					procTypeNums = getProcNums
					procTypeFaces = getProcFaces
				)
			) -- End: (isColMesh:true)
			else 
			(
				-- GroundTint channel is deactivated if Default:
				objHasGndTint = objOp.getMapSupport meshObj gndTintChan

				if objOp.getMapSupport meshObj nameHashChan do 
				(
					local getProcTypeHashes = #()
					local getProcTypeFaces = #()
					
					for faceNum = 1 to faces.count do 
					(
						local faceVerts = objOp.getMapFace meshObj nameHashChan faceNum
						local nameHashData = objOp.getMapVert meshObj nameHashChan faceVerts[1]

						-- Ignore face if hash-UV is [1,1,*], as that's the default no-procedural hash:
						if not ((nameHashData[1] == 1) and (nameHashData[2] == 1)) do 
						(
							local getNameHash = RsGetPointAsHash nameHashData
							
							local findNum = findItem getProcTypeHashes getNameHash
							
							if (findNum == 0) do 
							(									
								append getProcTypeHashes getNameHash
								append getProcTypeFaces #{}
								findNum = getProcTypeHashes.count
							)
							
							getProcTypeFaces[findNum][faceNum] = true
						)
					)

					local getProcTypeNums = for item in getProcTypeHashes collect
					(
						local findNum = findItem procHashes item
						if (findNum != 0) do (validProcsFound = true)

						findNum
					)
					
					-- Only build procedural-type lists if valid proc-name hashes were found:
					if validProcsFound do 
					(
						procTypeNames = #()
						procTypeNums = #()
						procTypeFaces = #()
						
						for procIdx = 1 to getProcTypeNums.count where (getProcTypeNums[procIdx] != 0) do 
						(
							local procNum = getProcTypeNums[procIdx]
							append procTypeNums procNum
							append procTypeNames procNames[procNum]
							append procTypeFaces getProcTypeFaces[procIdx]
						)
					)
				)
			) -- End: (isColMesh:false)

			-- If procedural-faces were found, get the rest of the procedural-data:
			if validProcsFound do 
			(
				-- Set up bitarrays of faces with each stored property, in order to ignore faces that don't need data:
				for procIdx = 1 to procTypeNums.count do 
				(
					local procNum = procTypeNums[procIdx]
					
					if RsProceduralTypeData.hasGndScaleZ[procNum] do 
					(
						scaleZfaces += procTypeFaces[procIdx]
						scaleDensityFaces += procTypeFaces[procIdx]
					)
					if RsProceduralTypeData.hasGndScaleXY[procNum] do 
					(
						scaleXYZfaces += procTypeFaces[procIdx]
						scaleDensityFaces += procTypeFaces[procIdx]
					)
					if RsProceduralTypeData.hasGndDensity[procNum] do 
					(
						densityFaces += procTypeFaces[procIdx]
						scaleDensityFaces += procTypeFaces[procIdx]
					)
					if RsProceduralTypeData.hasGndTint[procNum] do 
					(
						tintedfaces += procTypeFaces[procIdx]
					)
				)
				
				local procFaces = #{}
				for faceList in procTypeFaces do 
				(
					procFaces += faceList
				)

				-- Get Scale/Density data, if available:
				if objOp.getMapSupport meshObj scaleDensityChan do 
				(
					local defaultVals = true
					
					local getVals = for faceNum = 1 to faces.count collect 
					(
						-- Only get procedural faces, set the rest to default:
						if procFaces[faceNum] and scaleDensityFaces[faceNum] then 
						(
							local faceVerts = objOp.getMapFace meshObj scaleDensityChan faceNum
							local val = objOp.getMapVert meshObj scaleDensityChan faceVerts[1]
							
							-- Set unused subchannels to default values:
							local chansUsed = #(scaleZfaces[faceNum], scaleXYZfaces[faceNum], densityFaces[faceNum])
							for subChanNum = 1 to 3 where not chansUsed[subChanNum] do 
							(
								val[subChanNum] = defaultScaleDensityVal[subChanNum]
							)
							
							if (val != defaultScaleDensityVal) do (defaultVals = false)
							
							val
						) else defaultScaleDensityVal
					)

					-- Only store values if any are non-default:
					if not defaultVals do 
					(
						scaleDensityVals = getVals
					)
				)

				-- Get GroundTint data, if available:
				if objHasGndTint do 
				(
					local chanActive = objOp.getMapSupport meshObj gndTintChan
					
					local getVals = for faceNum = 1 to faces.count collect 
					(
						-- Only get procedural faces, set the rest to default:
						if chanActive and procFaces[faceNum] and tintedfaces[faceNum] then 
						(
							local faceVerts = objOp.getMapFace meshObj gndTintChan faceNum
							local val = objOp.getMapVert meshObj gndTintChan faceVerts[1]
							
							if (val != [1,1,1]) do (defaultVals = false)
							
							val
						) else [1,1,1]
					)
					
					gndTintVals = getVals
				)
			)
		) -- End: (isSourceObj:true)
		else 
		(
			-- This count will be changed if object is poly:
			local faceVertCount = 3
			local isPoly = (asClass == Editable_Poly)
			
			local chanCount = (objOp.getNumMaps meshObj) - 1
			
			-- Turn off collision-data channels, ready for reactivation if still required after:
			for channelNum in #(secSurfChan, scaleDensityChan, gndTintChan) where (channelNum <= chanCount) do 
			(
				objOp.setMapSupport meshObj channelNum false
			)
			
			local hasProc = (copyFromData.procTypeFaces != undefined)

			-- Transfer the procedural data, if proc-data was found:
			if hasProc do 
			(
				local faceMatches = False
				
				local fromPoints = copyFromData.faces
				local toPoints = faces
				
				local fromObj = copyFromData.obj
				local toObj = obj
				local matchHash
				
				-- Reuse cached data, if we have any
				-- cacheData should initially be: (dataPair fromObjs:#() data:#())
				if cacheData != unsupplied do 
				(
					matchHash = (getHashValue fromPoints 1) + (getHashValue toPoints 1)
					
					local findFromNum = findItem cacheData.fromObjs fromObj
					
					if (findFromNum != 0) do 
					(
						local fromObjCache = cacheData.data[findFromNum]
						local findToNum = findItem fromObjCache.toObjs toObj
						
						if (findToNum != 0) do 
						(
							local toObjCache = fromObjCache.data[findToNum]
							
							-- Compare current data's hash with cache's hash:
							if (matchHash == toObjCache.hash) then 
							(
								-- Reuse data, if hashes match:
								faceMatches = toObjCache.matches
							) 
							else 
							(
								-- Otherwise, remove obsolete data:
								deleteItem fromObjCache.toObjs findToNum
								deleteItem fromObjCache.data findToNum
							)
						)
					)
				)

				if (faceMatches == False) do 
				(
					faceMatches = RsMatchPositions fromPoints toPoints progressVal:progressVal progressTotal:progressTotal findNearest:True
					
					-- Store faceMatches to cache:
					if (faceMatches != False) and (cacheData != unsupplied) do 
					(
						local findFromNum = findItem cacheData.fromObjs fromObj
						
						if (findFromNum == 0) do 
						(
							append cacheData.fromObjs fromObj
							append cacheData.data (dataPair toObjs:#() data:#())
							findFromNum = cacheData.fromObjs.count
						)
						
						append cacheData.data[findFromNum].toObjs toObj
						append cacheData.data[findFromNum].data (dataPair hash:matchHash matches:faceMatches)
					)
				)
				
				success = (faceMatches != False)
				
				-- Don't transfer data if face-matching was cancelled:
				if success do 
				(				
					-- Assign procTypes to this object:
					procTypeNames =  copyFromData.procTypeNames
					procTypeNums =  copyFromData.procTypeNums
					local fromProcTypeFaces = copyFromData.procTypeFaces
					
					-- Convert procname facenums:
					procTypeFaces = for item in procTypeNames collect #{}
					for faceNum = 1 to faces.count do 
					(
						local fromFace = faceMatches[faceNum]
						
						local searching = true
						for procListNum = 1 to fromProcTypeFaces.count where fromProcTypeFaces[procListNum][fromFace] while searching do 
						(
							procTypeFaces[procListNum][faceNum] = true
							searching = false
						)
					)
					
					-- Change the materials/ids (for collision-mesh) or inject procedural-name hashes into uvs (for geometry)
					if isColMesh then 
					(
						local newColMats = #()
						local newColMatFaces = #()
						
						for matNum = 1 to colMats.count do 
						(
							local colMat = colMats[matNum]
							if not isKindOf colMat RexBoundMtl do 
							(
								colMat = RexBoundMtl()
								RexSetCollisionName colMat "DEFAULT"
							)
							
							RexSetProceduralName colMat ""
							colMat.name = RexGetCollisionName colMat
							
							local matFaces = colMatFaces[matNum]
							
							-- Make an altered copy of this collision-material for every set of faces that has a different procedural-type:
							for procNum = 1 to procTypeFaces.count do 
							(
								local procMatFaces = matFaces * procTypeFaces[procNum]
								
								if (procMatFaces.numberSet != 0) do 
								(
									local newColMat = copy colMat
									newColMat.name = colMat.name + "+" + procTypeNames[procNum]
									RexSetProceduralName newColMat procTypeNames[procNum]
									
									append newColMats newColMat
									append newColMatFaces procMatFaces
									matFaces -= procMatFaces
								)
							)
							
							if (matFaces.numberSet != 0) do 
							(
								append newColMats colMat
								append newColMatFaces matFaces
							)							
						)
						
						meshObj.material = multiMaterial materialList:newColMats
						meshObj.material.materialIdList = for n = 1 to newColMats.count collect n
						
						for n = 1 to newColMatFaces.count do 
						(
							if isPoly then 
							(
								polyOp.SetFaceMatID meshObj newColMatFaces[n] n
							)
							else 
							(
								for faceNum in newColMatFaces[n] do 
								(
									SetFaceMatID meshObj faceNum n
								)
							)
						)
					)
					else 
					(
						-- Reset all name-hash faces to white:
						objOp.setFaceColor meshObj nameHashChan #all white
						
						for procNum = 1 to procTypeFaces.count do 
						(
							-- Seperate face-selection off into its own unconnected UV-face element:
							objOp.setFaceColor meshObj nameHashChan procTypeFaces[procNum] white
						)
						
						for procIdx = 1 to procTypeFaces.count do 
						(
							local procNum = procTypeNums[procIdx]
							local setVal = RsGetHashAsPoint procHashes[procNum]
							local vertsSet = #{}
							
							for faceNum = procTypeFaces[procIdx] do 
							(
								local faceVerts = (objOp.getMapFace meshObj nameHashChan faceNum)
								if isPoly do (faceVertCount = faceVerts.count)

								for vertId = 1 to faceVertCount do 
								(
									local vertNum = faceVerts[vertId]
									
									-- Avoid doing this multiple times:
									if not vertsSet[vertNum] do 
									(
										objOp.setMapVert meshObj nameHashChan vertNum setVal
										vertsSet[vertNum] = true
									)
								)
							)
						)
					)

					-- Convert face-use arrays to destination-mesh:
					scaleDensityFaces.count = scaleZFaces.count = scaleXYZFaces.count = densityFaces.count = tintedFaces.count = faces.count
					
					for faceNum = 1 to faces.count do 
					(
						local faceMatch = faceMatches[faceNum]
						
						scaleZFaces[faceNum] = copyFromData.scaleZFaces[faceMatch]
						scaleXYZFaces[faceNum] = copyFromData.scaleXYZFaces[faceMatch]
						densityFaces[faceNum] = copyFromData.densityFaces[faceMatch]
						scaleDensityFaces[faceNum] = copyFromData.scaleDensityFaces[faceMatch]
						tintedFaces[faceNum] = copyFromData.tintedFaces[faceMatch]
					)
					
					local saveChannels = #(scaleDensityChan, gndTintChan)
					local saveValLists = #(copyFromData.scaleDensityVals, copyFromData.gndTintVals)
					
					local usedFacesPerChan = #(scaleDensityFaces, tintedFaces)
					local vertValuesPerChan = for item in usedFacesPerChan collect 
					(
						local newArray = #()
						newArray.count = verts.count
						newArray
					)

					for chanNum = 1 to saveChannels.count where (saveValLists[chanNum] != undefined) do 
					(
						local saveChannel = saveChannels[chanNum]
						local isTintChan = (saveChannel == gndTintChan)
						
						local defaultClr = if isTintChan then White else Black
						
						-- Don't bother generating tint-channel if no tint-data is used:
						if isTintChan and not copyFromData.objHasGndTint do continue
						
						local chanUsedFaces = usedFacesPerChan[chanNum]
						local vertValues = vertValuesPerChan[chanNum]
						
						local copyValList = saveValLists[chanNum]
						local saveVals = #()
						local saveFaces = #()
						
						for faceNum = 1 to faces.count do 
						(
							local fromFace = faceMatches[faceNum]
							local faceVal = copyValList[fromFace]
							local findNum = findItem saveVals faceVal
							
							if (findNum == 0) do 
							(
								append saveVals faceVal
								append saveFaces #{}
								findNum = saveVals.count
							)
							
							saveFaces[findNum][faceNum] = true
						)

						-- Set whole channel to default colour, welded:
						objOp.setFaceColor meshObj saveChannel #all defaultClr
						
						local chanUsedIdxs = #{}
						
						-- Set colour-values, with bleeding:
						for itemNum = 1 to saveVals.count do 
						(
							local setVal = saveVals[itemNum]
							local setValFaces = saveFaces[itemNum]
							
							setValFaces *= chanUsedFaces
							
							-- Don't bother setting for non-value faces:
							if (setValFaces.numberSet != 0) do 
							(
								chanUsedIdxs[itemNum] = true
								local vertsSet = #{}
								
								for faceNum = setValFaces do 
								(
									local faceVerts = (objOp.getMapFace meshObj saveChannel faceNum)
									if isPoly do (faceVertCount = faceVerts.count)

									for vertId = 1 to faceVertCount do 
									(
										local vertNum = faceVerts[vertId]
										
										-- Avoid doing this multiple times:
										if not vertsSet[vertNum] do 
										(
											objOp.setMapVert meshObj saveChannel vertNum setVal
											vertsSet[vertNum] = true
											
											vertValues[vertNum] = setVal
										)
									)
								)
							)
						)
						
						-- Bleed out tints onto non-tinty faces:
						(
							local faceVertCount = 3
							
							struct faceColourDataStruct (faceNum, valuesEdge = false, vertNums, vertColours, defaultVerts)
							
							-- Collect colour-data for non-value faces:
							local facesData = for faceNum = 1 to faces.count where not chanUsedFaces[faceNum] collect 
							(
								local faceValueData = faceColourDataStruct faceNum:faceNum
								
								local faceVerts = objOp.getMapFace meshObj saveChannel faceNum
								if isPoly do (faceVertCount = faceVerts.count)
								
								local defaultVerts = #{}
								defaultVerts.count = faceVertCount
								
								local vertColours = for faceVertIdx = 1 to faceVertCount collect 
								(
									local vertNum = faceVerts[faceVertIdx]
									local vertColour = vertValues[vertNum]
									
									if vertColour == undefined do 
									(
										vertColour = [1,1,1]
										defaultVerts[faceVertIdx] = true
									)
									
									vertColour
								)
							
								faceValueData.vertNums = faceVerts
								faceValueData.vertColours = vertColours
								faceValueData.defaultVerts = defaultVerts
								faceValueData.valuesEdge = (defaultVerts.numberSet != faceVertCount)

								faceValueData
							)

							-- Bleed out colour to non-default verts on edge-faces:
							local vertsSet = #{}
							vertsSet.count = verts.count
							
							for faceValueData in facesData where faceValueData.valuesEdge do 
							(
								local nondefaultVerts = -faceValueData.defaultVerts
								local summedColour = [0,0,0]
								
								for vertIdx = nondefaultVerts do 
								(
									summedColour += faceValueData.vertColours[vertIdx]
								)
								
								local avgColour = (summedColour / nondefaultVerts.numberSet)

								for vertIdx = faceValueData.defaultVerts do 
								(
									local vertNum = faceValueData.vertNums[vertIdx]
									
									if not vertsSet[vertNum] do 
									(
										objOp.setMapVert meshObj saveChannel vertNum avgColour
										vertsSet[vertNum] = true
									)
								)							
							)
							
							-- Set actual-tint-faces to use non-blurred face-colours, now we've sorted out the edges:
							for itemNum = chanUsedIdxs do 
							(
								local setVal = saveVals[itemNum]
								local setValFaces = saveFaces[itemNum] * chanUsedFaces
								
								--objOp.setFaceColor meshObj saveChannel setValFaces (255 - (255 * setVal))
								objOp.setFaceColor meshObj saveChannel setValFaces (255 * setVal)
							)
						) -- end bleed
					)
				)
			)
		) -- End: (isSourceObj:false)
		
		-- Delete temp object:
		if (obj != meshObj) then 
		(
			delete meshObj
		)
		else 
		(
			if isColMesh do 
			(
				mesh2col obj
				
				-- Set value that lets game know if this object has tinting or not:
				setAttr meshObj useProcTintIdx copyFromData.objHasGndTint
			)
		)
		
		return success
	),
	
	-- Transfer procedural data from one object to another:
	fn xferData fromObj toObj cacheData: progressVal: progressTotal: = 
	(
		local copyTo = RsColDataXferStruct obj:toObj
		local success = copyTo.copyData copyFrom:fromObj cacheData:cacheData progressVal:progressVal progressTotal:progressTotal
		
		return success
	),
	
	fn test fromObj: toObj: makeDupe:False showChan:11 = 
	(
		if (fromObj == unsupplied) do 
		(
			fromObj = $
			
			if (isKindOf fromObj ColMesh) do (fromObj = fromObj.parent)
		)
		if (toObj == unsupplied) do 
		(
			toObj = $
			
			if (not isKindOf toObj ColMesh) do (toObj = toObj.children[1])
		)
		
		format "Face-matching from % to %\n" fromObj.name toObj.name
		
		local retVal = RsColDataXferStruct.xferData fromObj toObj
		
		if makeDupe do 
		(
			undo on 
			(
				delete $tempytempy*
				local copyObj = copy toObj
				copyObj.name = "tempytempy"
				
				col2Mesh copyObj
				copyObj.isHidden = false
				
				move copyObj [0,0,-20]
				copyObj.material = toObj.material

				copyObj.vertexColorMapChannel = showChan
				copyObj.showvertexcolors = true
				copyObj.vertexColorsShaded = false
				copyObj.vertexColorType = #map_channel
			)
		)
		
		return retVal
	)
)

-- Stuct used to store data for a Procedural Painter material:
struct RsCollPaintProcMatData 
(
	name = "NONE", procNum = 0, scaleXYidx = 0, scaleZidx = 0, densityIdx = 0, tint = #NA, 
	
	matNameIdx, matNameCount,
	
	isLocked = false,
	
	faces = #{},	-- Faces that this material is applied to
	
	-- Material-matching hash:
	dataHash, 
	
	nameClass = (classOf #x), -- case (classOf getVal) doesn't work directly with class Name: for some reason
	fn setDataHash = 
	(
		-- Make hash of this face's procedural-settings:
		local dataArray = for propName in #(#procNum, #scaleXYidx, #scaleZidx, #densityIdx, #tint) collect 
		(
			local getVal = getProperty this propName
			
			case (classOf getVal) of 
			(
				BooleanClass:(if true then 1 else 0)
				UndefinedClass:-1
				nameClass:(getVal as string)
				UnsuppliedClass:-2
				Default:getVal
			)
		)

		dataHash = getHashValue dataArray 1

		return dataHash
	),
	
	-- Replace this instance's data with values from another one:
	fn replaceWith mat = 
	(
		for propName in getPropNames this where (propName != #faces) and (propName != #editing) do 
		(
			local getVal = getProperty mat propName
			
			if not (isKindOf getVal MAXScriptFunction) do 
			(
				setProperty this propName getVal
			)
		)
	)
)

-- Struct used to store preview-render data for a particular procedural-object definition:
struct RsCollPaintPreviewProcObjData 
(
	objIdx,					-- Object-index of this obj in its material's object-list
	procObjDef,			-- A RsProcObjDef struct, containing description of proc-object
	objPositions = #(), objDirs = #(),	-- Generated positions/rotations of preview-objects
	objFaceNums = #(), -- The face-number each object is sitting on
	
	scaleMin, scaleMax, density, colour,
	
	faces = #(), 			-- Faces used by this proc-object's procedural-material (at the time this struct was instanced)
	dataHash,				-- Data-hash of proc-object's source-material
	
	fn copyVarData fromData = 
	(
		scaleMin = copy fromData.scaleMin
		scaleMax = copy fromData.scaleMax
		density = copy fromData.density
		colour = copy fromData.colour
	)
)

global gRsCollPaintTool
struct RsCollPaintTool 
(
	debugPrint = false,
	procSaveDir = RsConfigGetAssetsDir() + "maps/procPaint/",
	
	-- Used to remember prior face-matches:
	matchCache = (dataPair fromObjs:#() data:#()),
	fn clearCache = 
	(
		matchCache.fromObjs.count = 0
		matchCache.data.count = 0
	),
	
	-- Used to track tool's current state:
	toolIsOpen = false,
	editIsActive = false,
	hasPendingChanges = false,
	liveLinkActive = false,
	
	-- Renders/exports with default tint-channel:
	defaultTint = false,
	
	workingChannels = #(20, 21, 22),
	collGeomStoreChannels = #(23, 24, 25),
	tempDisplayChannel = 26,	
	collProcChannels = #(11, 12),
	
	-- Viewport-preview settings:
	renderProcObjs = true,
	procObjsViewportDrawActive = false,
	procPreviewData = #(),
	showModels = True,
	showAsBoxes = False,
	showAsSquares = False,
	showAsMarkers = False,
	
	paintOutlineFaces = #(), paintOutlineMat,
	
	-- Stores currently-selected object info:
	matDefList = #(),
	dataHashes = #(),
	selFaces = #{},
	currentObj, currentObjOp, isPoly, triToPolyList,
	getFaceFunc, getVertFunc,
		
	-- Used to store the selection-change callback:
	updateCallback,
	
	-- Stored object-info from before tool makes changes:
	originalVertColActive, originalVertColShaded, originalVertColType, originalVertColChan, originalObjMat,
	viewMat = standardMaterial name:"TEMP",
	vertColViewState = 0,
	
	-- Reset these values to defaults:
	fn resetToolFlags = 
	(
		toolIsOpen = False
		editIsActive = False
		hasPendingChanges = False
		liveLinkActive = false
		
		showModels = True
		showAsSquares = False
		showAsMarkers = False
	),
	
	------------------------------------------------------------------------------------
	-- Converts 0->1 UV-values to bit-integer values:
	------------------------------------------------------------------------------------
	step4bit = 1.0 / 15.0,
	step2bit = 1.0 / 3.0,
	fn valToBitInt maxInt val stepSize: = 
	(
		if (stepSize == unsupplied) do  (stepSize = (1.0 / maxInt))
		
		local stepRemainder = mod val stepSize 

		case of 
		(
			(stepRemainder > 0.001):
			(
				(ceil (val / stepSize)) as integer
			)
			default:
			(
				(val / stepSize) as integer
			)
		)
	),
	
	-- Called by RedrawViewsCallback, highlights the current Procedural Paint session's selected faces:
	fn procPaintViewPortDraw = 
	(
		-- Only continue drawing if editor-tool is still open:
		if not toolIsOpen or (paintOutlineFaces.count == 0) do 
		(
			unregisterRedrawViewsCallback procPaintViewPortDraw
			paintOutlineMat = undefined
			return OK
		)
		
		gw.setTransform (Matrix3 1)
		
		-- Draw paint-face outlines:
		gw.setColor #line green
		local xformedVerts
		for faceVerts in paintOutlineFaces do 
		(
			xformedVerts = for vertPos in faceVerts collect (gw.wtransPoint vertPos)
			gw.wPolyline xformedVerts true

			xformedVerts = for vertPos in xformedVerts collect (vertPos + [1,1,0])
			gw.wPolyline xformedVerts true
		)
	),

	fn addMatFacesToOutlines matDef = 
	(
		for faceNum in matDef.faces do 
		(
			local faceVerts = getFaceFunc currentObj faceNum
			local vertPosList = for vertNum in faceVerts collect (getVertFunc currentObj vertNum)
			append paintOutlineFaces vertPosList
		)
	),
	
	-- Called by RedrawViewsCallback, draws Procedural Object Preview to viewport:
	fn procObjsViewportDraw = 
	(
		procObjsViewportDrawActive = true
		local timeStart = timeStamp()
		
		-- Only continue drawing if editor-tool is still open:
		if not 
		(
			toolIsOpen and 
			renderProcObjs and 
			editIsActive
		) do 
		(
			unregisterRedrawViewsCallback procObjsViewportDraw
			return OK
		)
		
		local screenSize = getViewSize()
		local isPersp = viewport.IsPerspView()
		gw.setTransform (Matrix3 1)
		
		local coordSysTM = Inverse(getViewTM())
		local viewDir = -coordSysTM.row3
		--local plantRotate = (atan (viewDir.y / viewDir.x)) --+ 90.0
		
		-- Draw procedural objects:
		local drawBox = #([-1,-1,0], [1,-1,0], [1,1,0], [-1,1,0])
			
		local viewDragging = mouse.buttonStates[2]
		
		for item in procPreviewData do 
		(
			-- ProcObjDef contains object-description data:
			local objDef = item.procObjDef
			local minScale = item.scaleMin
			local maxScale = item.scaleMax
			local drawColour = item.colour
			
			local edgeLists = objDef.modelEdges
			local boxEdges = objDef.boxEdges
			local screenSizeMult = objDef.screenSizeMult

			local minRot = objDef.minRot
			local maxRot = objDef.maxRot
			
			local minZOff = objDef.minZOff
			local maxZOff = objDef.maxZOff
			local centreOffset = objDef.centreOffset
			local isPlant = objDef.isPlant
			
			local hasOffset = (minZOff != maxZOff)
			
			-- Set random seed, to ensure that randomised values are always the same for this data:
			local saveSeed = objDef.seed
			seed saveSeed
			
			local objPositions = item.objPositions
			local objDirs = item.objDirs
			
			for itemNum = 1 to item.objPositions.count do 
			(
				local objPos = objPositions[itemNum]
				
				-- "RsIsPointInFrustrum" messes up our consistent random seed, so we'll generate our own before it arrives:
				seed saveSeed
				saveSeed = copy (random 0 99999999)
				
				if (RsIsPointInFrustrum objPos screenSize:screenSize isPersp:isPersp) do 
				(
					local screenScaleFac = getScreenScaleFactor objPos 

					local scaleFac = screenScaleFac / screenSizeMult
					local objRot = random minRot maxRot
					
					-- Rotate matrix by face-normal's angle:
					local rotMatrix = objRot as matrix3
					rotate rotMatrix objDirs[itemNum]
					
					objRot = rotMatrix.rotationPart
					
					local drawObjPos = if hasOffset then objPos else (objPos + [0,0, random minZOff maxZOff])
					
					local drawPoint = gw.wtransPoint (drawObjPos + (rotate (transMatrix centreOffset) objRot).translation)

					case of 
					(
						-- Draw missing model as a red X:
						(edgeLists == undefined):
						(
							gw.wMarker drawPoint #xMarker color:red
						)
						(showAsMarkers or (scaleFac > 80)):
						(
							gw.wMarker drawPoint #plusSign color:drawColour
						)
						(scaleFac > 50):
						(
							gw.wMarker drawPoint #smallHollowBox color:drawColour
						)
						(scaleFac > 40):
						(
							gw.wMarker drawPoint #hollowBox color:drawColour
						)
						(showAsSquares or (scaleFac > 20)):
						(
							gw.setColor #line drawColour
							gw.wPolyline (for item in drawBox collect (drawPoint + (screenSize.x * item / (scaleFac * 10)))) true
						)
						default:
						(
							local objScale = random minScale maxScale
							objScale = [objScale.x, objScale.x, objScale.y]
							
							local edgesList = case of 
							(
								(viewDragging or (not showModels) or (scaleFac > 5)):(boxEdges)
								((edgeLists.count > 2) and (scaleFac > 3)):
								(
									--if isPlant do (objRot.z = plantRotate) -- Rotate lowest-detail plant-lod to camera:
									edgeLists[3]
								)
								((edgeLists.count > 1) and (scaleFac > 1.2)):(edgeLists[2])
								default:(edgeLists[1])
							)
													
							gw.setColor #line drawColour
							
							for edgeVerts in edgesList do 
							(
								local pointMatrixList = for pointPos in edgeVerts collect (transMatrix pointPos)
								scale pointMatrixList objScale true
								rotate pointMatrixList objRot
								translate pointMatrixList drawObjPos
								
								gw.wPolyline (for item in pointMatrixList collect (gw.wtransPoint item.translation)) false
							)
						)
					)
				)
			)
		)
		
		--format "Draw-Time: % ms\n" (timestamp() - timeStart)
	),
	
	-- Get procedural-material data for face on object:
	fn getProcObjFaceData obj faceNum objOp: hasChannels: = 
	(
		if (objOp == unsupplied) do 
		(
			objOp = case of 
			(
				(isKindOf obj Editable_Poly):polyOp
				(isKindOf obj Editable_Mesh):meshOp
				default:(return undefined)
			)
		)
		
		local outVal = RsCollPaintProcMatData()
		
		if (hasChannels == unsupplied) do 
		(
			hasChannels = #{}
			for n = 1 to 3 do 
			(
				hasChannels[n] = objOp.getMapSupport obj workingChannels[n]
			)
		)
		
		-- DefaultTint is set when object has no tint-channel:
		defaultTint = not hasChannels[3]
		
		local defaultChanB = [1,0.53,1]
		
		if hasChannels[1] do 
		(
			local faceVerts = objOp.getMapFace obj workingChannels[1] faceNum
			local chanAData = objOp.getMapVert obj workingChannels[1] faceVerts[1]
			
			-- Face hash-UV is [1,1] if it has no procedural-type, that's the default no-procedural hash:
			local faceHasProc = not ((chanAData[1] == 1) and (chanAData[2] == 1))
			
			-- Find this face's procObjGrp:
			-- (Face hash-UV is [1,1] if it has no procedural-type)
			local procNum = if ((chanAData[1] == 1) and (chanAData[2] == 1)) then 0 else 
			(
				local getNameHash = RsGetPointAsHash chanAData
				
				findItem RsProceduralTypeData.nameHashes getNameHash
			)
			
			outVal.procNum = procNum
			
			if (procNum != 0) do 
			(
				outVal.name = RsProceduralTypeData.names[procNum]

				fn invalidToDefault &val default:[1,1,1] roundOff:false = 
				(
					for n = 1 to 3 do 
					(
						case of 
						(
							((val[n] < 0.0) or (val[n] > 1.0)):(val[n] = default[n])
							roundOff:(val[n] = (floor (255.0 * val[n])) / 255)
						)
					)
				)
				
				local hasScaleZ = RsProceduralTypeData.hasGndScaleZ[procNum]
				local hasScaleXY = RsProceduralTypeData.hasGndScaleXY[procNum]
				local hasDensity = RsProceduralTypeData.hasGndDensity[procNum]

				if (hasScaleXY or hasScaleZ or hasDensity) do 
				(
					local chanBData
					
					if hasChannels[2] then 
					(
						local faceVerts = objOp.getMapFace obj workingChannels[2] faceNum
						chanBData = objOp.getMapVert obj workingChannels[2] faceVerts[1]
						invalidToDefault &chanBData default:defaultChanB
					)
					else 
					(
						-- Default values if channel isn't active:
						chanBData = defaultChanB
					)
					
					if hasScaleZ do 
					(
						local scaleZval = chanBData[1]
						outVal.scaleZidx = (valToBitInt 3 scaleZval stepSize:step2bit) + 1
					)
					
					if hasScaleXY do 
					(
						local scaleXYval = chanBData[2]
						outVal.scaleXYidx = (valToBitInt 15 scaleXYval stepSize:step4bit) + 1
					)
					
					if hasDensity do 
					(
						local densityVal = chanBData[3]
						outVal.densityIdx = (valToBitInt 3 densityVal stepSize:step2bit) + 1
					)
				)
				
				-- Returns #NA if procedural-type doesn't support ground-tinting
				-- Returns Undefined if a selected proc-type supports tinting
				-- Returns Unsupplied if multiple tint-states are set
				outVal.tint = if RsProceduralTypeData.hasGndTint[procNum] then 
				(
					local chanCData = [1,1,1]
					
					if hasChannels[3] do 
					(
						local faceVerts = objOp.getMapFace obj workingChannels[3] faceNum
						chanCData = objOp.getMapVert obj workingChannels[3] faceVerts[1]
						invalidToDefault &chanCData roundOff:true
					)
					
					(chanCData * white) as point3
				)
				else #NA -- Returns #NA if procedural-type doesn't support ground-tinting
			)
		)
		
		outVal.setDataHash()

		return outVal
	),
	
	-- Get list of selected faces on currentObj (or none if not in face-select mode)
	fn getFaceSel = 
	(
		local faceSel = #{}
		
		if (subobjectLevel != undefined) do 
		(
			case of 
			(
				(isPoly and (subobjectLevel > 3)):(faceSel = polyOp.getFaceSelection currentObj)
				((currentObjOp == meshOp) and (subobjectLevel > 2)):(faceSel = getFaceSelection currentObj.mesh)
			)
		)
		
		return faceSel
	),
	
	fn hasFaceSel = 
	(
		(getFaceSel()).numberSet != 0
	),
	
	------------------------------------------------------------------------------------
	-- Get material-list obj's material-list (can work stand-alone)
	------------------------------------------------------------------------------------
	fn getObjProcMatList obj: objOp: debugFuncSrc:"[undefined]" = 
	(
		if debugPrint do 
			(format "[%] => RsCollPaintTool.getObjProcMatList\n" debugFuncSrc)
		
		if (objOp == unsupplied) do 
		(
			objOp = case of 
			(
				(isKindOf obj Editable_Poly):polyOp
				(isKindOf obj Editable_Mesh):meshOp
				default:(return undefined)
			)
		)
		
		local hasChannels = #{}
		for n = 1 to 3 do 
		(
			hasChannels[n] = objOp.getMapSupport obj workingChannels[n]
		)
		
		selFaces = getFaceSel()
		
		local newHashes = #()
		local newMatsList = #()

		-- Get material-data from each of obj's faces, and collect unique ones:
		for faceNum = 1 to (objOp.getNumFaces obj) do 
		(
			local faceData = getProcObjFaceData obj faceNum objOp:objOp hasChannels:hasChannels
			
			if (isKindOf faceData.procNum integer) do --and (faceData.procNum != 0) do 
			(
				-- Make hash of this face's procedural-settings:
				local dataHash = faceData.dataHash
				local findNum = findItem newHashes dataHash
				
				--format "% - %\n" dataHash (dataArray as string)
				
				if (findNum == 0) then 
				(
					append newHashes dataHash
					append newMatsList faceData					
				)
				else faceData = newMatsList[findNum]
				
				faceData.faces[faceNum] = true
			)
			
			OK
		)
		
		return newMatsList
	),
	
	------------------------------------------------------------------------------------
	-- Qsort matDefs by name, then by the rest of the values.
	-- MatDefs with procNum 0 are sorted to the top of the list.
	------------------------------------------------------------------------------------
	fn sortMatDefs v1 v2 = 
	(
		local v1isNone = (v1.procNum == 0)
		local v2isNone = (v2.procNum == 0)
		
		local sortVal = case of 
		(
			(v1isNone and v2isNone):0
			v1isNone:(-1)
			v2isNone:(1)
			default:undefined
		)
			
		if (sortVal == undefined) do 
		(
			sortVal = striCmp v1.name v2.name
			
			if (sortVal == 0) do 
			(
				sortVal = striCmp (v1.dataHash as string) (v2.dataHash as string)
			)
		)
		
		if (sortVal == 0) do 
		(
			sortVal = (v2.faces.numberSet - v1.faces.numberSet)
		)
		
		return sortVal
	),
	
	------------------------------------------------------------------------------------
	-- Update this struct's matDefList values:
	------------------------------------------------------------------------------------
	fn updateMatDefList debugFuncSrc:"[undefined]" = 
	(
		if debugPrint do 
			(format "[%] => RsCollPaintTool.updateMatDefList\n" debugFuncSrc)
		
		dataHashes = for matDef in matDefList collect matDef.dataHash
		
		-- Make sure that at least one "NONE" material is on matDefList list:
		local blankMat = RsCollPaintProcMatData()
		blankMat.setDataHash()
		
		if (findItem dataHashes blankMat.dataHash) == 0 do 
		(
			append matDefList blankMat
			append dataHashes blankMat.dataHash
		)
		
		-- Reset face-data on existing listed materials:
		for matDef in matDefList do 
		(
			matDef.faces = #{}
		)

		-- See what materials are used on object:
		local objMatDefs = getObjProcMatList obj:currentObj objOp:currentObjOp debugFuncSrc:"[RsCollPaintTool.updateMatDefList]"

		-- Update/add found materials:
		for matDef in objMatDefs do 
		(
			local findNum = findItem dataHashes matDef.dataHash

			if (findNum == 0) then 
			(
				append dataHashes matDef.dataHash
				append matDefList matDef
			)
			else 
			(
				local existingMatDef = matDefList[findNum]
				existingMatDef.faces = matDef.faces
			)
		)
		
		qsort matDefList sortMatDefs
		
		dataHashes = for matDef in matDefList collect matDef.dataHash

		-- Set values: matNameIdx, matNameCount, for use with cell-rendering:
		local matNames = #()
		local namedMatLists = #()

		for item in matDefList do 
		(
			local findNum = findItem matNames item.name

			if findNum == 0 do 
			(
				append matNames item.name
				append namedMatLists #()
				findNum = matNames.count
			)
			
			append namedMatLists[findNum] item
		)

		for namedMatList in namedMatLists do 
		(
			namedMatList.matNameCount = namedMatList.count
			
			for n = 1 to namedMatList.count do 
			(
				namedMatList[n].matNameIdx = n
			)
		)
		
		return matDefList
	),
	
	------------------------------------------------------------------------------------
	-- Add a clone of a material to the matdef-list:
	------------------------------------------------------------------------------------
	fn cloneMat matDef addToList:true = 
	(
		local copyMat = RsCollPaintProcMatData()
		copyMat.replaceWith matDef
		
		if addToList do 
		(
			append gRsCollPaintTool.matDefList copyMat
		)
		
		return copyMat
	),
	
	------------------------------------------------------------------------------------
	-- Generate procedural-object positions for selected object, 
	-- and start drawing proc-objs:
	------------------------------------------------------------------------------------
	fn genProcPreviewData updateData:false getMatList:true registerCallback:true debugFuncSrc:"[undefined]" triToPolyList: = 
	(
		if debugPrint do 
			(format "[%] => RsCollPaintTool.genProcPreviewData updateData:%\n" debugFuncSrc updateData)
		
		unregisterRedrawViewsCallback procObjsViewportDraw
		procObjsViewportDrawActive = false
		
		-- Don't generate data if render is deactivated:
		if not renderProcObjs do 
		(
			return false
		)
		
		if (procPreviewData == undefined) do 
		(
			updateData = false
		)
		
		local oldData = procPreviewData

		procPreviewData = #()
		
		local obj = currentObj

		if (isValidNode obj) and (isProperty obj "mesh") do 
		(
			if getMatList do 
			(
				-- Update the current object's material-list:
				updateMatDefList debugFuncSrc:"[RsCollPaintTool.genProcPreviewData]"
			)
			
			local usedMatDefs = for matDef in matDefList where (matDef.faces.numberSet != 0) and (matDef.procNum != 0) collect matDef
			
			if (usedMatDefs.count != 0) do 
			(
				local oldDataDataHashes = for item in oldData collect item.dataHash
				
				local objMesh = copy obj.baseObject.mesh
				local procObjLists = RsProceduralTypeData.objLists
				
				local subObjWas = subobjectLevel
				
				local procObjDefNum = 0
				local procObjDefCount = 0
				for matDef in usedMatDefs do 
				(
					procObjDefCount += procObjLists[matDef.procNum].count
				)
				
				-- Used for comparing against default values
				local defaultMat = RsCollPaintProcMatData()
				local defaultScaleXYidx = defaultMat.scaleXYidx
				local defaultScaleZidx = defaultMat.scaleZidx
				local defaultDensityIdx = defaultMat.densityIdx
				
				for matDef in usedMatDefs do 
				(
					local matFaces = copy matDef.faces
					
					local oldMatData
					local keptFaces = #{}
					local updateFaces = #{}
					
					if updateData do 
					(
						-- Collect existing data for this material:
						oldMatData = for n = 1 to oldDataDataHashes.count where (oldDataDataHashes[n] == matDef.dataHash) collect oldData[n]
						
						-- Find faces that are the same as they were previously, and those that now need to have object-positions generated:
						if (oldMatData.count != 0) do 
						(
							local oldMatFaces = oldMatData[1].faces
							
							keptFaces = oldMatFaces * matFaces
							updateFaces = matFaces - keptFaces
						)
					)
					
					local objIdx = 0
					
					pushPrompt "Generating Procedural Preview Data"
					
					-- Suspend to stop flickering when models are loaded:
					suspendEditing()
					
					for procObjDef in procObjLists[matDef.procNum] do 
					(
						objIdx += 1
						
						local procObjData = RsCollPaintPreviewProcObjData faces:matFaces objIdx:objIdx dataHash:matDef.dataHash
						
						if updateData and (oldMatData.count != 0) then 
						(
							-- Re-use existing procedural-object data, regenerating its object-positions:
							local oldProcObjData = oldMatData[objIdx]
							
							-- Copy reused data from old struct:
							procObjData.procObjDef = oldProcObjData.procObjDef
							procObjData.copyVarData oldProcObjData
							
							-- Get data for updated faces:
							if (updateFaces.numberSet != 0) do 
							(
								if debugPrint do 
									(format "\tRegenerating positions: %\n" (updateFaces as string))

								procObjData.objPositions = RsGenerateRandomPointsOnSurface obj procObjData.density faceNums:updateFaces faceDirs:procObjData.objDirs localCoords:true objFaceNums:procObjData.objFaceNums triToPolyList:triToPolyList rndSeed:undefined
							)
							
							-- Add back data for unchanged faces:
							local oldObjFaceNums = oldProcObjData.objFaceNums
							
							local objPositions = procObjData.objPositions
							local objDirs = procObjData.objDirs
							local objFaceNums = procObjData.objFaceNums
							
							for objNum = 1 to oldObjFaceNums.count do 
							(
								local faceNum = oldObjFaceNums[objNum]

								if keptFaces[faceNum] do 
								(
									append objPositions oldProcObjData.objPositions[objNum]
									append objDirs oldProcObjData.objDirs[objNum]
									append objFaceNums faceNum
								)
							)
						)
						else 
						(						
							-- Copy default scale/density/colour data from procObjDef:
							procObjData.procObjDef = procObjDef
							procObjData.copyVarData procObjDef

							if (matDef.scaleZidx != defaultScaleZidx) and (procObjDef.gndScaleZRange != 0.0) do 
							(
								-- Convert bit-integer to 0->1 value:
								local scaleZval = step2bit * (matDef.scaleZidx - 1)
								local scaleZdiff = (1.0 - scaleZval) * procObjDef.gndScaleZRange

								procObjData.scaleMin.y -= scaleZdiff
								procObjData.scaleMax.y -= scaleZdiff
							)
							
							if (matDef.scaleXYidx != defaultScaleXYidx) and (procObjDef.gndScaleXYRange != 0.0) do 
							(
								-- Convert bit-integer to 0->1 value:
								local scaleXYval = step4bit * (matDef.scaleXYidx - 1)
								local scaleXYdiff = ((2 * scaleXYval) - 1) * procObjDef.gndScaleXYRange

								-- Add to XY scale:
								procObjData.scaleMin.x += scaleXYdiff
								procObjData.scaleMin.y += scaleXYdiff
								procObjData.scaleMax.x += scaleXYdiff
								procObjData.scaleMax.y += scaleXYdiff
							)
							
							if (matDef.densityIdx != defaultDensityIdx) and (procObjDef.gndDensityRange != 0.0) do 
							(
								-- Convert bit-integer to 0->1 value:
								local densityVal = step2bit * (matDef.densityIdx - 1)
								
								local densityDiff = (1.0 - densityVal) * procObjDef.gndDensityRange
								if (densityDiff > procObjData.density) do (densityDiff = procObjData.density)
								
								procObjData.density -= densityDiff
							)
							
							case of 
							(
								-- Draw non-groundcolour objects with this colour:
								(procObjDef.colour == undefined):(procObjData.colour = white * 0.8)
								-- Draw groundcolour objects with groundcolour if found:
								(not defaultTint):(procObjData.colour = matDef.tint)
								-- Otherwise draw with the default groundcolour
							)
							
							--pushPrompt ("Initialising procedural objects (" + ((procObjDefNum += 1) as string) + " of " + (procObjDefCount as string) + ")")
							procObjDef.init()
							--popPrompt()
							
							if debugPrint do 
								(format "\tGenerating positions: %\n" (matFaces as string))
							
							procObjData.objPositions = RsGenerateRandomPointsOnSurface obj procObjData.density faceNums:matFaces faceDirs:procObjData.objDirs localCoords:true objFaceNums:procObjData.objFaceNums triToPolyList:triToPolyList rndSeed:objIdx
						)
						
						append procPreviewData procObjData
					)
					
					resumeEditing()
					
					popPrompt()
				)

				if (subObjWas != undefined) do 
				(
					subobjectLevel = subObjWas
				)
				
				if registerCallback do 
				(
					procObjsViewportDrawActive = true
					registerRedrawViewsCallback procObjsViewportDraw
					setNeedsRedraw()
				)
			)
		)
		
		OK
	),
	
	-- Sets default values for specified proctype:
	fn getDefaultProc procName = 
	(
		local outVal = RsCollPaintProcMatData()
		
		local procNum = findItem RsProceduralTypeData.names procName
		outVal.procNum = procNum
		
		if (procNum != 0) do 
		(
			outVal.name = procName

			local defaultChanB = [1,0.53,1]
			local hasScaleXY = RsProceduralTypeData.hasGndScaleXY[procNum]
			local hasScaleZ = RsProceduralTypeData.hasGndScaleZ[procNum]
			local hasDensity = RsProceduralTypeData.hasGndDensity[procNum]
			local hasTint = RsProceduralTypeData.hasGndTint[procNum]
			
			if hasScaleZ do 
			(
				outVal.scaleZidx = (valToBitInt 3 defaultChanB[1] stepSize:step2bit) + 1
			)
			if hasScaleXY do 
			(
				outVal.scaleXYidx = (valToBitInt 15 defaultChanB[2] stepSize:step4bit) + 1
			)
			if hasDensity do 
			(
				outVal.densityidx = (valToBitInt 3 defaultChanB[3] stepSize:step2bit) + 1
			)
			
			outVal.tint = if hasTint then (white as point3) else #NA
		)
		
		outVal.setDataHash()
		
		return outVal
	),
	
	fn setCurrentObj obj = 
	(
		currentObj = obj
		currentObjOp = case of 
		(
			(isKindOf currentObj Editable_Poly):polyOp
			(isKindOf currentObj Editable_Mesh):meshOp
			default:(return false)
		)
		
		isPoly = (currentObjOp == polyOp)
		
		getFaceFunc = if isPoly then polyop.getFaceVerts else RsMeshGetFace
		getVertFunc = if isPoly then polyOp.getVert else getVert
		
		return currentObjOp
	),
	
	-- Called by modelStructured event (such as mesh-conversion)
	fn modelStructureChangedEvent ev nodes = 
	(
		local currentObj = gRsCollPaintTool.currentObj
--print "STRUCTURE EVENT"
		if (not isValidNode currentObj) then 
		(
			format "DEACTIVATING PAINTER: currentObj is invalid\n"
			
			if gRsCollPaintTool.toolIsOpen do 
			(
				::RsCollisionMaterialPaintRoll.deactivateEdit()
			)
		)
		else 
		(
			-- Was the current object changed?
			if ((findItem nodes (getHandleByAnim currentObj)) != 0) do 
			(
				local newOp = case of 
				(
					(isKindOf currentObj Editable_Poly):polyOp
					(isKindOf currentObj Editable_Mesh):meshOp
					default:undefined
				)
				
				if (gRsCollPaintTool.currentObjOp != newOp) do 
				(
					gRsCollPaintTool.setCurrentObj currentObj
					
					gRsCollPaintTool.updateMatDefList debugFuncSrc:"[modelStructureChangedEvent]"
				)
				
				-- Deactivate painter if object now has invalid class:
				if gRsCollPaintTool.toolIsOpen and (gRsCollPaintTool.currentObjOp == undefined) do 
				(
					::RsCollisionMaterialPaintRoll.deactivateEdit()
				)
			)
		)
	),
	
	-- Called by geometry-change event:
	fn geometryChangedEvent ev nodes = 
	(
--print "CHANGE EVENT"
		if (not isValidNode gRsCollPaintTool.currentObj) then 
		(
			format "DEACTIVATING PAINTER: currentObj is invalid\n"
			if gRsCollPaintTool.toolIsOpen do 
			(
				::RsCollisionMaterialPaintRoll.deactivateEdit()
			)
		)
		else 
		(
			if ((findItem nodes (getHandleByAnim gRsCollPaintTool.currentObj)) != 0) do 
			(
				gRsCollPaintTool.genProcPreviewData debugFuncSrc:"[geometryChangedEvent]"
			)
		)
	),
	
	-- Called by selection-change event:
	fn selectionChangedEvent ev nodes = 
	(
--print "SELECT EVENT"
		if gRsCollPaintTool.toolIsOpen do 
		(
			::RsCollisionMaterialPaintRoll.setCtrlsToMats()
		)
	),
	
	-- Called by node-deletion event:
	fn deletionEvent ev nodes = 
	(
		if gRsCollPaintTool.toolIsOpen and (not isValidNode gRsCollPaintTool.currentObj) do 
		(
			::RsCollisionMaterialPaintRoll.deactivateEdit()
		)
	),
	
	fn storeObjState obj = 
	(
		setCurrentObj obj
		
		if isPoly do 
		(
			triToPolyList = RsMakeTriToPolyList currentObj
		)
		
		originalObjMat = obj.material
		originalVertColActive = obj.showVertexColors
		originalVertColShaded = obj.vertexColorsShaded
		originalVertColType = obj.vertexColorType
		originalVertColChan = obj.vertexColorMapChannel
	),
	
	fn restoreObjState = 
	(
		vertColViewState = 0
		
		if isValidNode currentObj do 
		(
			if (currentObj.material != originalObjMat) do 
			(
				local levelWas = subObjectLevel
				subObjectLevel = 0
				currentObj.material = originalObjMat
				if (levelWas != undefined) do (subObjectLevel = levelWas)
			)
			
			currentObj.showvertexcolors = originalVertColActive
			currentObj.vertexColorsShaded = originalVertColShaded
			currentObj.vertexColorType = originalVertColType
			currentObj.vertexColorMapChannel = originalVertColChan
			
			-- Deactivate temp display-channel:
			if (currentObjOp.getMapSupport currentObj tempDisplayChannel) do 
			(
				currentObjOp.setMapSupport currentObj tempDisplayChannel false
			)
		)
	),
	
	fn clearLists keepLocked:true = 
	(
		matDefList = if keepLocked then 
		(
			for matDef in matDefList where matDef.isLocked collect 
			(
				matDef.faces = #{}
				matDef
			)
		)
		else #()
		
		dataHashes = for matDef in matDefList collect matDef.dataHash
		
		OK
	),
	
	fn clearCallbacks clearPreview:false = 
	(
		callbacks.removeScripts id:#rsProcObjSelect
		callbacks.removeScripts id:#rsProcObjFileChange
		
		updateCallback = undefined
		gc light:true

		if clearPreview do 
		(
			procPreviewData = #()
		)
		
		if procObjsViewportDrawActive do 
		(
			unregisterRedrawViewsCallback procObjsViewportDraw
			setNeedsRedraw()
		)
	),
	
	fn setupProcCallbacks = 
	(
		if gRsCollPaintTool.toolIsOpen and (updateCallback == undefined) do 
		(
			-- Update controls whenever subobject selection changes:
			updateCallback = NodeEventCallback modelStructured:modelStructureChangedEvent geometryChanged:geometryChangedEvent \
				subobjectSelectionChanged:selectionChangedEvent deleted:deletionEvent mouseUp:true
			
			-- Throw up warning whenever object selection changes:
			callbacks.addscript #selectionSetChanged "::RsCollisionMaterialPaintRoll.objSelectionEvent()" id:#rsProcObjSelect
			callbacks.addscript #filePreSaveProcess "::RsCollisionMaterialPaintRoll.fileSaveEvent (callbacks.notificationParam())" id:#rsProcObjFileChange
			callbacks.addscript #filePreOpen "::RsCollisionMaterialPaintRoll.fileChangeEvent()" id:#rsProcObjFileChange
			callbacks.addscript #systemPreNew "::RsCollisionMaterialPaintRoll.fileChangeEvent()" id:#rsProcObjFileChange
		)
	),
	
	fn startProcDisplay = 
	(
--print "startprocdisplay"
		genProcPreviewData registerCallback:false getMatList:false debugFuncSrc:"[startProcDisplay]"
		procObjsViewportDrawActive = true
		registerRedrawViewsCallback procObjsViewportDraw
		setupProcCallbacks()
		setNeedsRedraw()
	),
	
	fn clearWorkChans = 
	(
		if (currentObj != undefined) do 
		(
			local chanCount = (currentObjOp.getNumMaps currentObj) - 2

			for chan in workingChannels where (chan <= chanCount) do 
			(
				currentObjOp.setMapSupport currentObj chan false
			)
		)
	),
	
	fn copyChannels fromChans toChans dontCopy:#() greyFrom:#() = 
	(
		if debugPrint do 
			(format "copyChannels: % -> % dontCopy:% greyFrom:%\n" (fromChans as string) (toChans as string) (dontCopy as string) (greyFrom as string))
		
		local subObjLevWas = subObjectLevel
		suspendEditing()
		clearCallbacks()
		
		local obj = currentObj
		local baseObj = currentObj.baseObject
		local objOp = currentObjOp
		
		local activeChannels = for fromChan in fromChans collect (objOp.getMapSupport baseObj fromChan)
		
		for chanIdx = 1 to fromChans.count do 
		(
			local copyFrom = fromChans[chanIdx]
			local copyTo = toChans[chanIdx]
			
			local chanActive = activeChannels[chanIdx]
			
			if chanActive then 
			(
				local newMapModifiers = #()
				local masked = (dontCopy[chanIdx] != undefined) and (dontCopy[chanIdx].numberSet != 0)
				local greyChan = greyFrom[chanIdx]
				
				case of 
				(
					masked:
					(
						-- Copy active subchannels:
						for subChan = 1 to 3 where not dontCopy[chanIdx][subChan] do 
						(
							channelInfo.CopySubChannel obj 3 copyFrom subChan
							channelInfo.PasteSubChannel obj 3 copyTo subChan
						)
						
						collapseStack obj
					)
					(greyChan != undefined):
					(
						-- Copy specified subchannel to all three subchannels:
						channelInfo.CopyChannel obj 3 copyFrom
						
						objOp.setFaceColor obj copyTo #all white
						channelInfo.PasteChannel obj 3 copyTo
						
						collapseStack obj
						
						local otherChans = #{1..3} - #{greyChan}
						
						local vertCount = objOp.getNumMapVerts obj copyTo
						
						for vertNum = 1 to vertCount do
						(
							local vertCol = objOp.getMapVert obj copyTo vertNum
							local greyVal = vertCol[greyChan]
						
							for subChan = otherChans do 
							(
								vertCol[subChan] = greyVal
							)
							
							objOp.setMapVert obj copyTo vertNum vertCol
						)
					)
					default:
					(
						-- Copy active channels:
						channelInfo.CopyChannel obj 3 copyFrom
						channelInfo.PasteChannel obj 3 copyTo
						
						collapseStack obj
					)
				)
			)
			else 
			(
				-- Deactivate inactive channels:
				local chanCount = (objOp.getNumMaps baseObj) - 1
				if copyTo <= chanCount do 
				(
					objOp.setMapSupport obj copyTo false
				)
			)
		)

		resumeEditing()
		
		if (subObjLevWas != undefined) and (subObjectLevel != undefined) and (subObjectLevel != subObjLevWas) do 
		(
			subObjectLevel = subObjLevWas
		)

		setupProcCallbacks()

		return True
	),
	
	fn copyProcStoreToWorkChans = 
	(
		copyChannels collGeomStoreChannels workingChannels
	),
	
	fn copyProcWorkToStoreChans = 
	(
		copyChannels workingChannels collGeomStoreChannels
	),
	
	-- Copy relevant working-data over to temp display-channel:
	fn updateViewChannel = 
	(
		if debugPrint do 
			(format "updateViewChannel: %\n" vertColViewState)
		
		-- vertColViewState:4 is vertex-colour, so can be shown directly
		
		if (vertColViewState > 0) and (vertColViewState < 4) do 
		(
			-- Copy the selected sub-channel as greyscale to view-channel:
			copyChannels #(workingChannels[2]) #(tempDisplayChannel) greyFrom:#(vertColViewState)
		)
	),
	
	-- Sets temp display-channel to show colours for a particular data-channel (or reverts object back to normal)
	fn setVertColView num state = 
	(
		if not isValidNode currentObj do return false
			
		if not state or (num > 4) then 
		(
			restoreObjState()
		)
		else 
		(
			vertColViewState = num
			
			-- Set view-channel to tint-colour channel, or to temp display channel if the subchannels need to be separated:
			currentObj.vertexColorMapChannel = case num of 
			(
				(4):workingChannels[3]
				default:tempDisplayChannel
			)
			
			-- Update view-channel, if this is one of the relevant channels:
			updateViewChannel()
			
			currentObj.showvertexcolors = true
			currentObj.vertexColorsShaded = false
			currentObj.vertexColorType = #map_channel
			
			local levelWas = subObjectLevel
			subObjectLevel = 0
			currentObj.material = viewMat
			if (levelWas != undefined) do (subObjectLevel = levelWas)
		)
	),
	
	-- Sets the selected faces to a specified value on one of their UVW-channels
	fn saveToChan chan setVal faces: dontSet:#{} updatePreview:true callbacks:true allowSuspend:true = 
	(
		if debugPrint do 
			(format "saveToChan % % faces:% dontSet:% updatePreview:% callbacks:%\n" chan setVal (faces as string) (dontSet as string) updatePreview callbacks)
		
		local obj = currentObj
		local objOp = currentObjOp
		
		local didSuspend = false

		-- Don't make changes if no faces are selected, or face subobject-level isn't currently active:
		if ((faces != unsupplied) and (faces.numberSet == 0)) do (return false)

		-- Don't bother doing anything if all subchannels are masked:
		if (dontSet.numberSet == 3) do 
		(
			return true
		)
		
		if callbacks do 
		(
			clearCallbacks()
		)

		-- Initialise data-channel to white [1,1,1] if new, so we can tell which values are non-default:
		if not objOp.getMapSupport obj chan do 
		(
			objOp.setFaceColor obj chan #all white
		)

		-- If faces: isn't supplied, apply data to the current face-selection:
		local faceSel = if (faces != unsupplied) then faces else (if isPoly then (polyOp.getFaceSelection obj) else (getFaceSelection obj.mesh))
		
		if (faceSel.numberSet == 0) do return false
		faceSel = faceSel as array
		
		local masked = (dontSet.numberSet != 0)
		
		local getMapFace = objOp.getMapFace
		local getMapVert = objOp.getMapVert
		local setMapVert = objOp.setMapVert
			
		-- Get current face-colours:
		local oldVals
		if masked do 
		(
			local oldVals = for faceNum in faceSel collect 
			(
				local faceVerts = getMapFace obj chan faceNum
				getMapVert obj chan faceVerts[1]
			)
		)
		
		-- setFaceColor doesn't work properly if value is outside 0->1 range
		local canSetFaceColour = not masked
		for n = 1 to 3 while canSetFaceColour do 
		(
			canSetFaceColour = ((setVal[n] >= 0) and (setVal[n] <= 1))
		)
		
		-- Seperate face-selection off into its own unconnected UV-face element:
		-- (values must set as 0-255 range) 
		objOp.setFaceColor obj chan faceSel (setVal * 255)

		if not canSetFaceColour do 
		(
			-- Changes if poly, stays as 3 if trimesh:
			local faceVertCount = 3

			if allowSuspend do 
			(
				suspendEditing()
				didSuspend = true
			)

			for faceSelNum = 1 to faceSel.count do 
			(
				local faceNum = faceSel[faceSelNum]
				local faceVerts = getMapFace obj chan faceNum
				
				if isPoly do (faceVertCount = faceVerts.count)

				if masked do 
				(
					-- Get old values if certain subchannels aren't being overwritten:
					local oldVal = oldVals[faceSelNum]
					
					for subChan in dontSet do 
					(
						setVal[subChan] = oldVal[subChan]
					)
					--format "% -> %\n" oldVal setVal
				)

				for vertNum = 1 to faceVertCount do 
				(
					setMapVert obj chan faceVerts[vertNum] setVal
				)
			)
		)
		
		-- Update onscreen colours:
		if isPoly then 
		(
			polyOp.CollapseDeadStructs obj
		)
		else 
		(
			update obj.mesh
		)
		
		if updatePreview and toolIsOpen do 
		(
			if ( disableUI == false ) do ::RsCollisionMaterialPaintRoll.updateMatListCtrl debugFuncSrc:"[saveToChan]"
			genProcPreviewData updateData:true getMatList:false debugFuncSrc:"[saveToChan]"
		)
		
		if callbacks do 
		(
			setupProcCallbacks()
		)
		
		if didSuspend do 
		(
			resumeEditing()
			popPrompt() -- Requires an extra prompt-pop after suspendEditing, for some reason
		)
	),
	
	-- Saves Proc-object name-hash values to workingChannels[1]:
	fn saveToChanA faces: toChannel: updatePreview:true callbacks:true matDef: allowSuspend:true = 
	(
		local setVal = [1,1,1] -- Default value
		
		if (toChannel == unsupplied) do 
		(
			toChannel = workingChannels[1]
		)

		if (matDef != undefined and matDef != unsupplied and matDef.procNum != 0) do 
		(
			local procNameHash = RsProceduralTypeData.nameHashes[matDef.procNum]
			local hashPos = RsGetHashAsPoint procNameHash
			setVal[1] = hashPos[1]
			setVal[2] = hashPos[2]
		)

		pushPrompt ("Saving Procedural namehash data to channel: " + (toChannel as string))
		saveToChan toChannel setVal faces:faces updatePreview:updatePreview callbacks:callbacks allowSuspend:allowSuspend
		popPrompt()
		
		OK
	),
	
	-- Saves Proc-object Scale and Density multiplier-values to workingChannels[2]:
	fn saveToChanB faces: toChannel: updatePreview:true callbacks:true subChans:#{1..3} dontSet:#{1..3} matDef: allowSuspend:true = 
	(
		local setVal = [1, 0.53, 1] -- Default value
		
		if (toChannel == unsupplied) do 
		(
			toChannel = workingChannels[2]
		)
		
		if (matDef.procNum != 0) do 
		(
			-- Convert values to ([0,0,0]->[1,1,1]) range, and retain old values for indeterminate values:
			if (matDef.scaleZidx != 0) and subChans[1] do 
			(
				dontSet[1] = false
				setVal[1] = step2bit * (matDef.scaleZidx - 1)
			)
			if (matDef.scaleXYidx != 0) and subChans[2] do 
			(
				dontSet[2] = false
				setVal[2] = step4bit * (matDef.scaleXYidx - 1)
			)
			if (matDef.densityIdx != 0) and subChans[3] do 
			(
				dontSet[3] = false
				setVal[3] = step2bit * (matDef.densityIdx - 1)
			)
		)
		
		pushPrompt ("Saving Procedural scale/density data to channel: " + (toChannel as string))
		saveToChan toChannel setVal dontSet:dontSet faces:faces updatePreview:updatePreview callbacks:callbacks allowSuspend:allowSuspend
		popPrompt()
	),
	
	-- Saves Proc-object ground-colour values to workingChannels[3]:
	fn saveToChanC faces: toChannel: updatePreview:true callbacks:true matDef: allowSuspend:true = 
	(
		if (isKindOf matDef.tint point3) or (isKindOf matDef.tint color) do 
		(
			local setVal = matDef.tint / 255.0
			
			if (toChannel == unsupplied) do 
			(
				toChannel = workingChannels[3]
			)
			
			pushPrompt ("Saving Procedural tint data to channel: " + (toChannel as string))
			saveToChan toChannel setVal faces:faces updatePreview:updatePreview callbacks:callbacks allowSuspend:allowSuspend
			popPrompt()
		)
	),
	
	-- Saves Proc-object name, scaling-multipliers and ground-colours:
	fn saveToChanABC faces: updatePreview:true matDef: allowSuspend:true = 
	(
		-- Don't make changes if no faces are selected, or face subobject-level isn't currently active:
		if (faces == unsupplied) or (faces.numberSet == 0) do (return false)
		clearCallbacks()
		
		if allowSuspend do 
		(
			suspendEditing()
		)

		saveToChanA faces:faces updatePreview:false callbacks:false matDef:matDef allowSuspend:false
		saveToChanB faces:faces updatePreview:false callbacks:false matDef:matDef allowSuspend:false
		saveToChanC faces:faces updatePreview:false callbacks:false matDef:matDef allowSuspend:false

		if updatePreview and gRsCollPaintTool.toolIsOpen do 
		(
			::RsCollisionMaterialPaintRoll.updateMatListCtrl debugFuncSrc:"[saveToChanABC]"
			genProcPreviewData getMatList:false updateData:true debugFuncSrc:"[saveToChanABC]"
		)

		if allowSuspend do 
		(
			resumeEditing()
		)
		
		setupProcCallbacks()
	),
	
	-- Apply matDef to faces:
	fn applyMat matDef faces = 
	(
		if debugPrint do 
			(format "RsCollPaintTool.applyMat %\n" faces)
		
		undo off
		
		editMat = undefined
		clearCallbacks()
		
		saveToChanABC faces:faces matDef:matDef updatePreview:false

		local isNewMat = true
		
		-- Update face-lists for all relevant materials:
		for listMatDef in matDefList do 
		(
			if (listMatDef.dataHash == matDef.dataHash) then 
			(
				listMatDef.faces += faces
				isNewMat = false
			)
			else 
			(
				listMatDef.faces -= faces
			)
		)

		genProcPreviewData getMatList:isNewMat updateData:true debugFuncSrc:"[RsCollPaintTool.applyMat]" triToPolyList:triToPolyList
		setupProcCallbacks()
		updateViewChannel()
		
		clearUndoBuffer()
	),
	
	-- Apply pending changes to object:
	fn applyChanges = 
	(
		clearCallbacks()
		copyProcWorkToStoreChans()
		genProcPreviewData getMatList:false debugFuncSrc:"[applyChanges]"
		setupProcCallbacks()
		
		hasPendingChanges = False
	),
	
	-- Discard pending changes:
	fn discardChanges = 
	(
		copyProcStoreToWorkChans()
		genProcPreviewData debugFuncSrc:"[discardChanges]"
		::RsCollisionMaterialPaintRoll.setCtrlsToMats()
		completeRedraw()

		hasPendingChanges = False
	),
	
	-- Removes existing procedurals from a colmesh's materials
	-- (Tweaked materials are make unique to avoid buggering up other instances)
	fn clearProcs obj = 
	(
		local hasProc = False
			
		local matList = #()
		local isMultiMat = (isKindOf obj.material multiMaterial)
		
		if isMultiMat then 
		(
			join matList obj.material.materialList
		)
		else 
		(
			matList = #(obj.material)
		)
		
		for matNum = 1 to matList.count do 
		(
			local mat = matList[matNum]
			
			if (isKindOf mat RexBoundMtl) and (RexGetProceduralName mat != "") do 
			(
				hasProc = True
				matList[matNum] = copy mat
				RexSetProceduralName matList[matNum] ""
			)
		)
		
		-- Replace material with edited copy, if procedurals were found:
		if hasProc do 
		(
			format "Removing procedurals from object's collision-materials (% doesn't have Weapons flag set)\n" obj.name
			
			-- Convert to mesh, because colmesh materials can't be reassigned otherwise:
			col2Mesh obj
			
			if isMultiMat then 
			(
				obj.material = multiMaterial name:(obj.material.name + "_") materialIdList:obj.material.materialIdList materialList:matList
			)
			else 
			(
				obj.material = matList[1]
			)
			
			mesh2Col obj
		)
		
		return hasProc
	),
	
	-- Transfer Procedural Paint data from geometry to collision:
	fn applyGeometryToCollision objs = 
	(
		local fromObjs = #()
		
		for obj in objs do 
		(
			case of 
			(
				(isKindOf obj col_mesh):
				(
					if (obj.parent != undefined) do 
					(
						appendIfUnique fromObjs obj.parent
					)
				)
				(isEditPolyMesh obj):
				(
					appendIfUnique fromObjs obj
				)
			)
		)
		
		-- Only transfer to collision-meshes with Weapon type-flag set:
		local nonWeaponColMeshes = #()
		local toObjs = for item in fromObjs collect 
		(
			for childObj in item.children where (isKindOf childObj col_mesh) collect 
			(
				if (gRsCollTypes.hasWeaponsFlag childObj) then childObj else 
				(
					append nonWeaponColMeshes childObj					
					dontCollect
				)
			)
		)
		
		-- Remove existing procedurals from non-weapon-flag colmeshes:
		for obj in nonWeaponColMeshes do 
		(
			clearProcs obj
		)	
		
		local validObjNums = #{}
		for n = 1 to toObjs.count where (toObjs[n].count != 0) do (validObjNums[n] = true)
		
		if (validObjNums.numberSet == 0) then 
		(
			messageBox "Aborting, no editable mesh/polys objects with collision-mesh children or col-meshes with geometry parents are selected." title:"Warning: Invalid selection"
		)
		else 
		(
			if editIsActive do 
			(
				if hasPendingChanges and (isValidNode currentObj) and (queryBox "Do you want to apply changes before transferring to collision?\n\n(if not, changes will be discarded)" title:"Query: Apply changes?") do 
				(
					applyChanges()
				)
				
				clearCallbacks()
			)
			
			-- Get flattened colMesh list:
			local allColMeshes = #()
			for list in toObjs do 
			(
				join allColMeshes list
			)
			
			-- Get vert-counts beforehand, to show overall progress-bar:
			local vertCountTotal = 0
			local vertCounts = #()
			for obj in allColMeshes do 
			(
				append vertCounts vertCountTotal
				vertCountTotal += getNumVerts (getColMesh obj)
			)
			
			progressStart "ProcPaint data -> Collision"
			
			local doLiveLinkNow = liveLinkActive and (::gRsCollPaintToolLive.isConnected == true)
			
			local success = True
			local progressIdx = 0
			for objNum = validObjNums while success do 
			(
				for toObj in toObjs[objNum] while success do 
				(
					progressIdx += 1
					local progressVal = vertCounts[progressIdx]
					
					success = progressUpdate (100.0 * progressVal / vertCountTotal)
					
					if success do 
					(
						success = RsColDataXferStruct.xferData fromObjs[objNum] toObj cacheData:matchCache progressVal:progressVal progressTotal:vertCountTotal
					)
					
					-- If live-link is enabled, send updated collision-data to game:
					if success and doLiveLinkNow do 
					(
						::gRsCollPaintToolLive.UpdateLiveData toObj
					)
				)
			)
			
			progressEnd()
			
			if editIsActive do 
			(
				startProcDisplay()
			)
			
			if success then 
			(
				displayTempPrompt "ProcPaint data-transfer completed" 5000
			)
			else 
			(
				displayTempPrompt "ProcPaint data-transfer failed" 5000
			)
		)
	),
	
	-- Transfer Procedural Paint data from collision to geometry:
	fn applyCollisionToGeometry objs = 
	(
		local toObjs = #()
		
		for obj in objs do 
		(
			case of 
			(
				(isKindOf obj col_mesh):
				(
					if (obj.parent != undefined) do 
					(
						appendIfUnique toObjs obj.parent
					)
				)
				(isEditPolyMesh obj):
				(
					appendIfUnique toObjs obj
				)
			)
		)
		
		-- Only get data from collision-meshes with Weapon type-flag set:
		local fromObjs = for item in toObjs collect 
		(
			for childObj in item.children where (isKindOf childObj col_mesh) and (gRsCollTypes.hasWeaponsFlag childObj) collect childObj
		)
		
		local validObjNums = #{}
		for n = 1 to fromObjs.count where (fromObjs[n].count != 0) do (validObjNums[n] = true)
		
		case of 
		(
			(validObjNums.numberSet == 0):
			(
				messageBox "Aborting, no collision-meshes with editable mesh/poly parents or geometry objects with coll-mesh children are selected." title:"Warning: Invalid selection"
			)
			default: 
			(
				if editIsActive do 
				(
					if hasPendingChanges and (queryBox "Are you sure?\n\nThis will discard recent changes!" title:"Query: Discard changes?") then 
					(
						::RsCollisionMaterialPaintRoll.deactivateEdit()
					)
					
					clearCallbacks()
				)
				
				progressStart "Collision -> ProcPaint data"
				
				-- Get vert-counts beforehand, to show overall progress-bar:
				local vertCountTotal = 0
				local vertCounts = #()
				for obj in toObjs do 
				(
					append vertCounts vertCountTotal
					vertCountTotal += getNumVerts obj.mesh
				)
				
				local success = True
				local progressIdx = 0
				for objNum = validObjNums while success do 
				(
					progressIdx += 1
					progressVal = vertCounts[progressIdx]
					
					success = progressUpdate (100.0 * progressVal / vertCountTotal)
					
					if success do 
					(
						local sourceObj
						local useComboSource = False
						
						if (fromObjs[objNum].count == 1) then 
						(
							sourceObj = fromObjs[objNum][1]
						)
						else 
						(
							-- If more than one source-object, combine them together into one big temp-colmesh:
							useComboSource = True
							
							sourceObj = editable_mesh material:(multiMaterial()) name:"TEMP_DataXfer"
								
							-- Add initial tri to mesh, so that attaching works properly on UVs:
							setMesh sourceObj verts:#([0,0,0], [1,0,0], [1,1,0]) faces:#([1,2,3])
							
							-- Activate proc-channels:
							for chan in collProcChannels do 
							(
								meshOp.setFaceColor sourceObj chan #all White
							)
							
							-- Attach copies of colmeshes together:
							for fromObj in fromObjs[objNum] do 
							(
								local addObj = copy fromObj
								col2Mesh addObj
								addObj.material = fromObj.material
								
								for chan in collProcChannels where not (meshOp.getMapSupport addObj chan) do 
								(
									meshOp.setFaceColor addObj chan #all White
								)								
								
								meshop.attach sourceObj addObj attachMat:#MatToID deleteSourceNode:true
							)
							
							-- Remove initial safety-face from combined mesh:
							meshop.deleteFaces sourceObj #{1} delIsoVerts:true
							
							mesh2Col sourceObj
						)
						
						-- Transfer data from collision to geometry:
						success = RsColDataXferStruct.xferData sourceObj toObjs[objNum] cacheData:matchCache progressVal:progressVal progressTotal:vertCountTotal
						
						-- Remove temp combined sourceObj:
						if useComboSource do 
						(
							delete sourceObj
						)
					)
				)
				
				progressEnd()
				
				if success then 
				(
					displayTempPrompt "ProcPaint data-transfer completed" 5000
				)
				else 
				(
					displayTempPrompt "ProcPaint data-transfer failed" 5000
				)
				
				if editIsActive do 
				(
					discardChanges()
				)
			)
		)
	),	
	
	fn saveMatsToFile filename: = 
	(
		if (filename == unsupplied) then 
		(
			RsMakeSurePathExists procSaveDir
			
			local defaultFilename = procSaveDir + (getFilenameFile maxFilename) + ".txt"
			
			filename = getSaveFileName caption:"Export Locked Materials" filename:defaultFilename types:"Textfile (*.txt)|*.txt"
			
			if (filename == undefined) do 
			(
				return false
			)
		)
		else 
		(
			RsMakeSurePathExists filename
		)
		
		gRsPerforce.addQueue = #()
		if not (gRsPerforce.add_or_edit #(filename) queueAdd:true) do return false
		
		deleteFile filename
		
		local lockedMats = for matDef in matDefList where (matDef.procNum != 0) and matDef.isLocked collect matDef
		
		-- Don't bother continuing if no materials are to be exported:
		if (lockedMats.count == 0) do return true
		
		local matNames = #()
		local matLists = #()
		
		-- Output materials:
		for matDef in lockedMats do 
		(
			local matName = toLower matDef.name

			-- Collect lists by name, to get numbers for section-titles:
			local matNameNum = findItem matNames matName
			if (matNameNum == 0) do 
			(
				append matNames matName
				append matLists #()
				matNameNum = matNames.count
			)
			append matLists[matNameNum] matDef
			
			local matSectionTitle = matName + ":" + (matLists[matNameNum].count as string)
			
			setINISetting filename matSectionTitle "name" matName
			
			if (matDef.scaleXYidx != 0) do 
			(
				setINISetting filename matSectionTitle "scaleXYZidx" (matDef.scaleXYidx as string)
			)
			if (matDef.scaleZidx != 0) do 
			(
				setINISetting filename matSectionTitle "scaleZidx" (matDef.scaleZidx as string)
			)
			if (matDef.densityIdx != 0) do 
			(
				setINISetting filename matSectionTitle "densityIdx" (matDef.densityIdx as string)
			)
			if (matDef.tint != #NA) do 
			(
				setINISetting filename matSectionTitle "tint" (matDef.tint as string)
			)
		)
		
		gRsPerforce.postExportAdd()
	),
	
	fn loadMatsFromFile filename: = 
	(
		if (filename == unsupplied) do 
		(
			--if (queryBox ("Update directory from Perforce before opening?\n\n" + procSaveDir) title:"Update P4?") do 
			(
				gRsPerforce.sync #(procSaveDir + "...") silent:true
			)
			
			filename = getOpenFileName caption:"Import Materials List" filename:procSaveDir types:"Textfile (*.txt)|*.txt"
			
			if (filename == undefined) do 
			(
				return false
			)
		)
		
		local matSectionTitles = getINISetting filename
		
		local procNames = RsProceduralTypeData.names
		
		for matSectionTitle in matSectionTitles do 
		(
			local matName = getINISetting filename matSectionTitle "name"
			local procNum = 0
			
			-- Case-insensitive search:
			for n = 1 to procNames.count where (matchPattern procNames[n] pattern:matName) while (procNum == 0) do 
			(
				procNum = n
			)
			
			if (procNum != 0) do 
			(
				-- Create matDef-struct:
				local newMat = getDefaultProc procNames[procNum]
				
				local scaleXYidx = getINISetting filename matSectionTitle "scaleXYZidx"
				if (newMat.scaleXYidx != 0) and (scaleXYidx != "") do 
				(
					newMat.scaleXYidx = scaleXYidx as integer
				)
				
				local scaleZidx = getINISetting filename matSectionTitle "scaleZidx"
				if (newMat.scaleZidx != 0) and (scaleZidx != "") do 
				(
					newMat.scaleZidx = scaleZidx as integer
				)
				
				local densityIdx = getINISetting filename matSectionTitle "densityIdx"
				if (newMat.densityIdx != 0) and (densityIdx != "") do 
				(
					newMat.densityIdx = densityIdx as integer
				)
				
				local tint = getINISetting filename matSectionTitle "tint"
				if (newMat.tint != #NA) and (tint != "") do 
				(
					newMat.tint = execute tint
				)

				-- See if matdef already exists in current list:
				newMat.setDataHash()
				local listNum = findItem dataHashes newMat.dataHash
				
				if (listNum == 0) then 
				(
					append matDefList newMat
					append dataHashes newMat.dataHash
				)
				else 
				(
					newMat = matDefList[listNum]
				)
				
				newMat.isLocked = true
			)
			
			qsort matDefList sortMatDefs
			dataHashes = for matDef in matDefList collect matDef.dataHash
		)
	),
	
	-- Fades/expands/contracts material-edges:
	fn expandContract matDef = 
	(
		local checkStates = #{}
		local checkboxLabels = #("Expand over adjacent materials")
		local faderMask = #{1}
		
		local msgText = "Expand/Contract material faces?"
		
		-- Only allow fading on non-minimum values:
		local ctrlNumHasDensity = if (matDef.densityIdx > 1) then 
		(
			append checkboxLabels "Fade Density"
			checkboxLabels.count
		) else 0
		local ctrlNumScaleXY = if (matDef.scaleXYidx > 1) then 
		(
			append checkboxLabels "Fade ScaleXY"
			checkboxLabels.count
		) else 0
		local ctrlNumScaleZ = if (matDef.scaleZidx > 1) then 
		(
			append checkboxLabels "Fade ScaleZ"
			checkboxLabels.count
		) else 0
		
		-- Set checkboxes as ticked:
		if (checkboxLabels.count == 1) then 
		(
			msgText += "\n\n(Material has no valid values for fading out)"
		)
		else 
		(
			msgText += "\n\n(Fading will create a new material for the edge-faces)"
		)
		
		-- Show querybox:
		local queryVal = RsQueryBoxMultiBtn msgText title:"Fade/Expand/Contract Edges" timeout:-1 \ 
			labels:#("Expand", "Contract", "Cancel") tooltips:#("Expand material out onto adjacent unused faces", "Contract material-faces inwards") \
			checkLabels:checkboxLabels checkStates:checkStates
		
		if (queryVal == 3) do return false
		
		local allowOverwrite = checkStates[1]
		local hasFading = ((checkStates - faderMask).numberSet != 0)
		
		local edgeMat = matDef

		-- If creating faded material, halve the selected indexes:
		if hasFading do 
		(
			edgeMat = gRsCollPaintTool.cloneMat matDef addToList:false
			
			if (ctrlNumHasDensity != 0) and checkStates[ctrlNumHasDensity] do 
			(
				edgeMat.densityIdx /= 2
			)
			if (ctrlNumScaleXY != 0) and checkStates[ctrlNumScaleXY] do 
			(
				edgeMat.scaleXYidx /= 2
			)
			if (ctrlNumScaleZ != 0) and checkStates[ctrlNumScaleZ] do 
			(
				edgeMat.scaleZidx /= 2
			)
			
			edgeMat.setDataHash()
		)
		
		local edgeFaces = #{}
		
		case queryVal of 
		(
			--Expand:
			1:
			(
				local currFaceVerts = currentObjOp.getVertsUsingFace currentObj matDef.faces
				local vertFaces = currentObjOp.getFacesUsingVert currentObj currFaceVerts
				
				-- If Editable Mesh, make sure we're picking up whole polys:
				if (currentObjOp == meshOp) do (vertFaces = meshop.getPolysUsingFace currentObj vertFaces threshhold:90)
				
				-- Get edge-faces:
				edgeFaces = vertFaces - matDef.faces
				
				-- Filter to unused faces, if not overwriting neighbours:
				if not allowOverwrite do (edgeFaces *= matDefList[1].faces)
			)
			-- Contract:
			2:
			(
				-- Apply NONE material to edge-faces if not fading:
				if not hasFading do (edgeMat = matDefList[1])
				
				local otherFaces = #{1..getNumFaces currentObj} - matDef.faces
				local otherFaceVerts = currentObjOp.getVertsUsingFace currentObj otherFaces
				
				-- Add border-verts:
				local openEdgeList = currentObjOp.getOpenEdges currentObj
				for edgeNum in openEdgeList do 
				(
					otherFaceVerts += ((currentObjOp.getEdgeVerts currentObj edgeNum) as bitArray)
				)

				local outerFaces = currentObjOp.getFacesUsingVert currentObj otherFaceVerts
				if (currentObjOp == meshOp) do (outerFaces = meshop.getPolysUsingFace currentObj outerFaces threshhold:90)

				edgeFaces = outerFaces * matDef.faces
			)
		)
		
		if (edgeFaces.numberSet != 0) do 
		(
			applyMat edgeMat edgeFaces
		)
	)
)

-- Don't renew this global if the Procedural Paint tool is currently open (and so currently using an earlier version of it)
if (gRsCollPaintTool == undefined) or (not gRsCollPaintTool.toolIsOpen) do 
(
	gRsCollPaintTool = RsCollPaintTool()
)
--gRsCollPaintTool.applyCollisionToGeometry $
--RsColDataXferStruct.test makeDupe:True showChan:13 -- Transfer test-function
--RsProceduralTypeData = RsProcObjDef.loadProceduralEntries()
