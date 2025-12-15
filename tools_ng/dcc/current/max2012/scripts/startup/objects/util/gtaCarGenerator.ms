
-- Rockstar CarGen Object
-- 	Helper-object for placing vehicle-generators

global idxCarGenModel = getAttrIndex "Gta CarGen" "Model"
global idxCarGenModelSet = getAttrIndex "Gta CarGen" "Model Set"

global gRsCarGenBounds = undefined
global gRsCarGenData = undefined

--------------------------------------------------------
-- Provides list of vehicle bounding-boxes
--------------------------------------------------------
struct RsCarGenBounds 
(
	names, bounds,
	
	-- Default-vehicle bounding-box: (about the size of a van)
	DefaultBox = (dataPair min:[-1.0,-2.5,0.0] max:[1.0,2.5,2.0]),
	
	-- Extra space ato be added to loaded bounds for cargens:
	WiggleRoom = [1,1,0],
	
	-- [Width, Depth, Height]
	DefaultBoxSize = (DefaultBox.Max - DefaultBox.Min) + WiggleRoom,
	
	-- Data-path information:
	sceneXmlPath = (RsConfigGetAssetsDir core:True) + "vehicles/*.xml",
	dlcSceneXmlPath = (RsConfigGetAssetsDir core:False) + "vehicles/*.xml",
	cacheFilename = (RsConfigGetStreamDir core:True) + "CarGen/boundsCache.txt",
	dlcCacheFilename = (RsConfigGetStreamDir core:False) + "CarGen/boundsCache.txt",
	cacheFileVer = 1,
	
	---------------------------------------------------------------
	-- Returns hash-value for sceneXml-folder's state:
	--	(invalidated by changes to cacheFileVersion)
	---------------------------------------------------------------
	fn getXmlFolderHash = 
	(
		-- Get hash of sceneXml-folder's file-details:
		local vehicleXmls = getFiles sceneXmlPath
		local folderHashArray = for filename in vehicleXmls collect #(filename, getFileModDate filename)
		local folderHash = getHashValue folderHashArray cacheFileVer
		
		return (folderHash as string)
	),
	
	------------------------------------------------------------------
	-- Load vehicle bounding-boxes from sceneXml files:
	------------------------------------------------------------------
	fn loadXmlBounds = 
	(
		local xmlFiles = (getFiles sceneXmlPath)
		local dlcXmlFiles = (getFiles dlcSceneXmlPath)
		names = #()
		bounds = #()
		
		if (xmlFiles.count == 0) do return OK
		
		progressStart "Loading vehicle bounds..."
		
		for fileNum = 1 to xmlFiles.count while (progressUpdate (100.0 * fileNum / xmlFiles.count)) do 
		(
			local filename = xmlFiles[fileNum]
			local vehicleName = toLower (getFilenameFile filename)

			local sceneXml = undefined
			local skinElem = undefined
			
			-- Load vehicle's scenexml metadata:
			try 
			(
				gRsUlog.LogMessage ("Opening XML file: " + filename)
				
				local loadOptions = (dotNetClass "RSG.SceneXml.LoadOptions")
				local objects_only = loadOptions.Objects
				sceneXml = dotnetobject "RSG.SceneXml.Scene" filename objects_only true
			)
			catch 
			(
				gRsUlog.LogError ("Exception while loading XML file: " + filename)
			)
			
			if(sceneXml.Objects.Count == 0) then (
				ss = stringstream ""
				format "Unable to cache vehicle bounds for '%', SceneXml object count is ZERO." vehicleName to:ss
				gRsUlog.LogError (ss as string)
			)

			if (sceneXml != undefined) do 
			(
				-- Find node for skinned mesh:
				local skinName = (vehicleName + "_skin")
				
				local readElems = sceneXml.objects
				local skinElem = undefined

				for elem in readElems while (skinElem == undefined) do 
				(
					if (matchPattern elem.name pattern:skinName) do 
					(
						skinElem = elem
					)
				)
			)
			
			-- If main mesh-node was found, find its bounds:
			if (skinElem != undefined) then 
			(
				local getBox = skinElem.worldBoundingBox
				local thisBoxMin = getBox.min
				local thisBoxMax = getBox.max
				thisBoxMin = [thisBoxMin.x,thisBoxMin.y,thisBoxMin.z]
				thisBoxMax = [thisBoxMax.x,thisBoxMax.y,thisBoxMax.z]
				
				-- Set minimum to ground-level, otherwise placed box will be floating
				if (thisBoxMin.z > 0) do 
				(
					thisBoxMin.z = 0
				)
				
				-- Add name/bounds to lists:
				append names (vehicleName)
				append bounds (dataPair min:thisBoxMin max:thisBoxMax)
			)else(
				ss = stringstream ""
				format "Unable to cache vehicle bounds for '%', Cannot find skin in SceneXml. (skinElem is undefined)" vehicleName to:ss
				gRsUlog.LogError (ss as string)

			)
		)
		
		for fileNum = 1 to dlcXmlFiles.count while (progressUpdate (100.0 * fileNum / dlcXmlFiles.count)) do 
		(
			local filename = dlcXmlFiles[fileNum]
			local vehicleName = toLower (getFilenameFile filename)

			local sceneXml = undefined
			local skinElem = undefined
			
			-- Load vehicle's scenexml metadata:
			try 
			(
				gRsUlog.LogMessage ("Opening XML file: " + filename)
				
				local loadOptions = (dotNetClass "RSG.SceneXml.LoadOptions")
				local objects_only = loadOptions.Objects
				sceneXml = dotnetobject "RSG.SceneXml.Scene" filename objects_only true
			)
			catch 
			(
				gRsUlog.LogError ("Exception while loading XML file: " + filename)
			)
			
			if(sceneXml.Objects.Count == 0) then (
				ss = stringstream ""
				format "Unable to cache vehicle bounds for '%', SceneXml object count is ZERO." vehicleName to:ss
				gRsUlog.LogError (ss as string)
			)

			if (sceneXml != undefined) do 
			(
				-- Find node for skinned mesh:
				local skinName = (vehicleName + "_skin")
				
				local readElems = sceneXml.objects
				local skinElem = undefined

				for elem in readElems while (skinElem == undefined) do 
				(
					if (matchPattern elem.name pattern:skinName) do 
					(
						skinElem = elem
					)
				)
			)
			
			-- If main mesh-node was found, find its bounds:
			if (skinElem != undefined) then 
			(
				local getBox = skinElem.worldBoundingBox
				local thisBoxMin = getBox.min
				local thisBoxMax = getBox.max
				thisBoxMin = [thisBoxMin.x,thisBoxMin.y,thisBoxMin.z]
				thisBoxMax = [thisBoxMax.x,thisBoxMax.y,thisBoxMax.z]
				
				-- Set minimum to ground-level, otherwise placed box will be floating
				if (thisBoxMin.z > 0) do 
				(
					thisBoxMin.z = 0
				)
				
				-- Add name/bounds to lists:
				append names (vehicleName)
				append bounds (dataPair min:thisBoxMin max:thisBoxMax)
			)else(
				ss = stringstream ""
				format "Unable to cache vehicle bounds for '%', Cannot find skin in SceneXml. (skinElem is undefined)" vehicleName to:ss
				gRsUlog.LogError (ss as string)

			)
		)
		
		progressEnd()
		
		-- Cache loaded data:
		(
			RsMakeSurePathExists cacheFilename
			local cacheFileStream = createFile cacheFilename
			
			local folderHash = getXmlFolderHash()
			format "%\n" folderHash to:cacheFileStream
			
			for n = 1 to bounds.count do 
			(
				local itemBounds = bounds[n]
				format "%|%|%\n" names[n] itemBounds.min itemBounds.max to:cacheFileStream
			)
			
			close cacheFileStream
		)
		
		return OK
	),
	
	--------------------------------------------------------------------
	-- Load vehicle bounding-boxes from their sceneXmls, 
	--	or from cache-file, if it's up-to-date
	--------------------------------------------------------------------
	fn loadBoundsData reload:False = 
	(
		-- Don't reload data if we don't need to:
		if (not reload) and (bounds != undefined) do return OK
		
		names = undefined
		bounds = undefined
		
		-- Load data from cache-file if its hash matches the current folder-state:
		local cacheFileStream = openFile cacheFilename mode:"rtS"
		if (cacheFileStream != undefined) do 
		(
			local loadedHash = readLine cacheFileStream
			
			-- Load cached list, if folder-hash matches:
			if (loadedHash == getXmlFolderHash()) do 
			(
				names = #()
				bounds = #()
				
				while (not eof cacheFileStream) do 
				(
					local boundsString = readLine cacheFileStream
					local boundsTokens = filterString boundsString "|"
					
					if (boundsTokens.count == 3) do 
					(
						local vehicleName = boundsTokens[1]
						local boxMin = execute boundsTokens[2]
						local boxMax = execute boundsTokens[3]
						
						append names (toLower vehicleName)
						append bounds (dataPair min:boxMin max:boxMax)
					)
				)
			)
			
			close cacheFileStream
		)
		
		-- Load data from sceneXmls if cache-data is invalid:
		if (bounds == undefined) do 
		(
			loadXmlBounds()
		)
		
		return OK
	)
)
gRsCarGenBounds = RsCarGenBounds()

---------------------------------------
-- Struct provides Vehicle data:
---------------------------------------
struct RsCarGenData 
(
	-- Vehicle-data list-file paths:
	modelsXmlFilename = (RsConfigGetCommonDir core:True) + "data/levels/" + (RsConfigGetProjectName core:True) + "/vehicles.meta",
	dlcModelsXmlFilename = (RsConfigGetCommonDir core:False) + "data/levels/" + (RsConfigGetProjectName core:True) + "/vehicles.meta",
	modelSetsXmlFilename = (RsConfigGetCommonDir core:True) + "data/ai/vehicleModelSets.meta",
	thumbsPath = (RsConfigGetAssetsDir core:True) + "vehicles/renders/*.jpg",
	
	-- Datapairs, containing item-names and item-lists:
	vehicles, modelSets, 
	types, swanknesses, vehicleClasses,
	
	-- Hash to tell if datafiles have changed:
	filesHash,
	
	-- Lowercase name-lists, for searching:
	vehicleNames, modelSetNames,
	
	-- Generate hash of data-files:
	fn getFilesHash = 
	(
		local dataHashArray = for filename in #(modelsXmlFilename, modelSetsXmlFilename, dlcModelsXmlFilename) collect 
		(
			if (doesFileExist filename) then #(filename, getFileModDate filename) else dontCollect
		)
		append dataHashArray (gRsCarGenBounds.getXmlFolderHash())

		local newHash = getHashValue dataHashArray 1
		return newHash
	),
	
	-- Sorts names/items datapair
	fn sortListByName thisList = 
	(
		fn sortItems v1 v2 = (striCmp v1.name v2.name)
		qsort thisList.Items sortItems
		thisList.Names = for item in thisList.Items collect item.Name
		return thisList
	),
	
	fn doSync syncBounds:False syncThumbs:False = 
	(
		local getPaths = #(modelsXmlFilename,modelSetsXmlFilename,dlcModelsXmlFilename)
		
		if syncBounds do 
		(
			append getPaths gRsCarGenBounds.sceneXmlPath
			append getPaths gRsCarGenBounds.dlcSceneXmlPath
		)
		if syncThumbs do 
		(
			append getPaths thumbsPath
		)
		
		gRsPerforce.syncChanged getPaths progressTitle:"Syncing vehicle files..." silent:False
	),
	
	----------------------------------------------
	-- Load vehicles data from xml-files: 
	----------------------------------------------
	fn loadData loadBounds:False Reload:False Sync:False = 
	(
		local doLoad = reload
		
		-- Should data-load happen?
		(
			-- Load data if list is undefined:
			if not doLoad do 
			(
				doLoad = (vehicles == undefined)
			)
			
			-- Load data if sourcefiles have changed:
			if not doLoad do 
			(
				
				local newHash = getFilesHash()
				doLoad = (filesHash != newHash)
			)
			
			-- Reload data if we want vehicle-bounds, but previous load didn't request them:
			if not doLoad do 
			(
				doLoad = (loadBounds and (gRsCarGenBounds.Bounds == undefined))
			)
		)
		
		-- Skip out if we've decided that we don't need to reload:
		if (not doLoad) do return True
		
		-- Update data-files:
		if sync do 
		(
			doSync syncBounds:loadBounds
		)
		
		-- Update files-hash:
		filesHash = getFilesHash()
		
		-------------------------------------------------------------------
		-- Struct used to store data for individual vehicles:
		-------------------------------------------------------------------
		struct RsCarGenData_Vehicle 
		(
			name="", bounds=(copy gRsCarGenBounds.defaultBox),
			thumbPath,
			
			-- We'll use these values for filtering vehicles:
			type="",
			swankness="",
			vehicleClass="",
			
			-- Vehicle can have multiple ModelSets:
			--  (lists just the names, not the list-data)
			modelSets=#()
		)
		
		-------------------------------------------------------------------
		-- Struct used to store data for model-sets:
		-------------------------------------------------------------------
		struct RsCarGenData_ModelSet 
		(
			name="", vehicles=#(), bounds=(copy gRsCarGenBounds.defaultBox)
		)
		
		-------------------------------------------------------------------
		-- Initialise lists, with default empty-named items:
		-------------------------------------------------------------------
		vehicles = dataPair names:#("") items:#(RsCarGenData_Vehicle())
		modelSets = dataPair Names:#("") Items:#(RsCarGenData_ModelSet())
		vehicleNames = #("")
		modelSetNames = #("")
		
		-- Abort further loading if vehicle-list metafile doesn't exist!
		if (not doesFileExist modelsXmlFilename) do 
		(
			format "FILE NOT FOUND: Vehicle Models list\n\t%\n" modelsXmlFilename
			return false
		)
		
		-----------------------------------------------------------
		-- Load available vehicle bounding-boxes:
		-----------------------------------------------------------
		if loadBounds do 
		(
			gRsCarGenBounds.loadBoundsData reload:reload
		)
		
		-----------------------------------
		-- Load initial Vehicles list:
		-----------------------------------
		pushPrompt ("Loading " + (filenameFromPath modelsXmlFilename) + "...")
--		try
		(
			-- Load metadata:
			local modelsXmlDoc = dotNetObject "System.Xml.XmlDocument"
			local dlcModelsXmlDoc = dotNetObject "System.Xml.XmlDocument"
			modelsXmlDoc.Load modelsXmlFilename
			dlcModelsXmlDoc.Load dlcModelsXmlFilename
			
			-- Get list of thumbnails found:
			local thumbPaths = getFiles gRsCarGenData.thumbsPath
			local thumbNames = for thisPath in thumbPaths collect (toLower (getFilenameFile thisPath))
			
			-- Iterate through vehicle-nodes list:
			local setIter = (modelsXmlDoc.selectnodes "//CVehicleModelInfo__InitDataList/InitDatas/Item").GetEnumerator()
			while setIter.MoveNext() do
			(
				local newVehicleItem = RsCarGenData_Vehicle()
				
				local childNodes = setIter.Current.ChildNodes
				for childNum = 0 to (childNodes.Count - 1) do 
				(			
					local childNode = childNodes.Item[childNum]
					
					case childNode.Name of 
					(
						"modelName":(newVehicleItem.name = childNode.innerText)
						"type":(newVehicleItem.type = childNode.innerText)
						"swankness":(newVehicleItem.swankness = childNode.innerText)
						"vehicleClass":(newVehicleItem.vehicleClass = childNode.innerText)
					)
				)
				
				-- Add vehicle to 'vehicles' list, if it's new:
				if (appendIfUnique vehicles.names newVehicleItem.name) do 
				(
					append vehicles.items newVehicleItem

					local nameLower = (toLower newVehicleItem.name)

					-- Attach thumb-filename, if found:
					local thumbNum = findItem thumbNames nameLower
					if (thumbNum != 0) do 
					(
						newVehicleItem.thumbPath = thumbPaths[thumbNum]
					)

					-- Apply bounding-box data, if loaded:
					if (gRsCarGenBounds.Bounds != undefined) do 
					(
						local boundsNum = findItem gRsCarGenBounds.names nameLower
						if (boundsNum != 0) do 
						(
							local vehBounds = gRsCarGenBounds.bounds[boundsNum]
							newVehicleItem.bounds = vehBounds
						)
					)
				)
			)
			
			-- DLC vehicles
			local setIter = (dlcModelsXmlDoc.selectnodes "//CVehicleModelInfo__InitDataList/InitDatas/Item").GetEnumerator()
			while setIter.MoveNext() do
			(
				local newVehicleItem = RsCarGenData_Vehicle()
				
				local childNodes = setIter.Current.ChildNodes
				for childNum = 0 to (childNodes.Count - 1) do 
				(			
					local childNode = childNodes.Item[childNum]
					
					case childNode.Name of 
					(
						"modelName":(newVehicleItem.name = childNode.innerText)
						"type":(newVehicleItem.type = childNode.innerText)
						"swankness":(newVehicleItem.swankness = childNode.innerText)
						"vehicleClass":(newVehicleItem.vehicleClass = childNode.innerText)
					)
				)
				
				-- Add vehicle to 'vehicles' list, if it's new:
				if (appendIfUnique vehicles.names newVehicleItem.name) do 
				(
					append vehicles.items newVehicleItem

					local nameLower = (toLower newVehicleItem.name)

					-- Attach thumb-filename, if found:
					local thumbNum = findItem thumbNames nameLower
					if (thumbNum != 0) do 
					(
						newVehicleItem.thumbPath = thumbPaths[thumbNum]
					)

					-- Apply bounding-box data, if loaded:
					if (gRsCarGenBounds.Bounds != undefined) do 
					(
						local boundsNum = findItem gRsCarGenBounds.names nameLower
						if (boundsNum != 0) do 
						(
							local vehBounds = gRsCarGenBounds.bounds[boundsNum]
							newVehicleItem.bounds = vehBounds
						)
					)
				)
			)
			
			-- Sort Vehicles list:
			sortListByName vehicles
			vehicleNames = for item in vehicles.Names collect (toLower item)
		)
--		catch
		(
--			print (getCurrentException())
		)
		popPrompt()
		
		---------------------------------------------------
		-- Generate attribute-based vehicle-lists:
		---------------------------------------------------
		(
			types = 			(dataPair Names:#() Items:#())
			swanknesses = 	(dataPair Names:#() Items:#())
			vehicleClasses =	(dataPair Names:#() Items:#())
			
			-- Ignore that first blank item:
			for vehNum = 2 to vehicles.Items.count do 
			(
				local vehItem = vehicles.Items[vehNum]
				
				local findNum = findItem types.Names vehItem.type
				if (findNum == 0) do 
				(
					append types.Names vehItem.type
					append types.Items #()
					findNum = types.Names.count
				)
				append types.Items[findNum] vehItem
				
				local findNum = findItem swanknesses.Names vehItem.swankness
				if (findNum == 0) do 
				(
					append swanknesses.Names vehItem.swankness
					append swanknesses.Items #()
					findNum = swanknesses.Names.count
				)
				append swanknesses.Items[findNum] vehItem
			
				local findNum = findItem vehicleClasses.Names vehItem.vehicleClass
				if (findNum == 0) do 
				(
					append vehicleClasses.Names vehItem.type
					append vehicleClasses.Items #()
					findNum = vehicleClasses.Names.count
				)
				append vehicleClasses.Items[findNum] vehItem	
			)
			
			-- Sort name/list-of-lists datapairs, based on property of first item in each listed list:
			fn sortListByProperty thisList thisProp = 
			(
				fn sortItems v1 v2 thisProp: = (striCmp (getProperty v1[1] thisProp) (getProperty v2[1] thisProp))
				qsort thisList.Items sortItems thisProp:thisProp
				thisList.Names = for item in thisList.Items collect (getProperty item[1] thisProp)
				return thisList
			)
			
			sortListByProperty types #type
			sortListByProperty swanknesses #swankness
			sortListByProperty vehicleClasses #vehicleClass
		)
		
		-- Don't continue if modelSets list isn't found:
		if (not doesFileExist modelSetsXmlFilename) do 
		(
			format "FILE NOT FOUND: Vehicle ModelSets list\n\t%\n" modelSetsXmlFilename
			return false
		)
		
		-------------------------
		-- Load ModelSets:
		-------------------------
		pushPrompt ("Loading " + (filenameFromPath modelSetsXmlFilename) + "...")
		try
		(
			local modelSetsXmlDoc = dotNetObject "System.Xml.XmlDocument"
			modelSetsXmlDoc.Load modelSetsXmlFilename
			
			-- Iterate through model-set list:
			local setIter = (modelSetsXmlDoc.selectnodes "//CAmbientModelSets/ModelSets/Item").GetEnumerator()
			while setIter.MoveNext() do
			(
				local newModelSetItem = RsCarGenData_ModelSet()
				
				-- Iterate through Model Set's child-nodes:
				local modelSetNodes = setIter.Current.ChildNodes
				for setNodeNum = 0 to (modelSetNodes.Count - 1) do
				(			
					local setChildNode = modelSetNodes.Item[setNodeNum]
					
					case (setChildNode.Name) of 
					(
						"Name":
						(
							newModelSetItem.Name = setChildNode.InnerText
						)							
						"Models":
						(
							local modelNodes = setChildNode.ChildNodes
							
							for modelNum = 0 to (modelNodes.count - 1) do
							(
								local modelNode = modelNodes.Item[modelNum]
								local modelChildNodes = modelNode.ChildNodes
								
								-- Find model's name-node:
								local modelName = undefined
								for nodeNum = 0 to (modelChildNodes.Count - 1) while (modelName == undefined) do
								(
									local modelChildNode = modelChildNodes.Item[nodeNum]
									
									if(modelChildNode.Name == "Name") do
									(
										-- Get name from name-node:
										modelName = modelChildNode.InnerText
									)
								)
								
								if (modelName != undefined) do 
								(
									local vehicleNum = findItem vehicleNames (toLower modelName)
									
									-- Add vehicle to ModelSet's list, if found (and it's not the default blank vehicle)
									if (vehicleNum > 1) do 
									(
										local vehItem = vehicles.Items[vehicleNum]
										append newModelSetItem.vehicles vehItem
										appendIfUnique vehItem.modelSets newModelSetItem.Name
									)
								)
							)
						)
					)
				)
				
				if (appendIfUnique modelSets.Names newModelSetItem.name) do 
				(
					append modelSets.Items newModelSetItem
				)
			)
			
			-- Sort ModelSets list:
			sortListByName modelSets
			modelSetNames = for item in modelSets.Names collect (toLower item)
			
			-- Generate bounding-boxes for each ModelSet:
			for modelSet in modelSets.items where (modelSet.vehicles.count != 0) do 
			(
				if (modelSet.vehicles.count == 1) then 
				(
					modelSet.bounds = modelSet.vehicles[1].bounds
				)
				else 
				(
					-- Find bounding-box surrounding all vehicles in modelSet:
					local boundsMin, boundsMax
					local minMaxList = #()
					for item in modelSet.vehicles do 
					(
						append minMaxList item.bounds.min
						append minMaxList item.bounds.max
					)
					RsGetBBox minMaxList &boundsMin &boundsMax
					
					modelSet.bounds = (dataPair min:boundsMin max:boundsMax)
				)
			)
		)
		catch
		(
			print (getCurrentException())
		)
		popPrompt()
		
		return True
	)
)
gRsCarGenData = RsCarGenData()

-------------------------------------------------------------------------------------------
-- UI functions shared by CarGen rollout and its matching Attribute Editor tab
-------------------------------------------------------------------------------------------
struct RsCarGenUIFuncs 
(
	fn showModelSetItems ThisRoll: = 
	(
		local lstModelSets = ThisRoll.lstModelSets
		local lstModelsInSet = ThisRoll.lstModelsInSet
		
		local selIdx = lstModelSets.SelectedIndex
		
		case of 
		(
			(gRsCarGenData.Vehicles.Items.Count == 1):
			(
				lstModelsInSet.Items =  #("FILE NOT FOUND:", (filenameFromPath gRsCarGenData.modelsXmlFilename), "", "Unable to list Models!")
			)
			(gRsCarGenData.ModelSets.Items.Count == 1):
			(
				lstModelsInSet.Items =  #("FILE NOT FOUND:", (filenameFromPath gRsCarGenData.modelSetsXmlFilename), "", "Unable to list Model Sets!")
			)
			(lstModelSets.Text == "<various>"):
			(
				lstModelsInSet.Items =  #("<various>")
			)
			(selIdx < 0):
			(
				lstModelsInSet.Items =  #("MODELSET NOT LISTED")
			)
			Default: 
			(
				-- Show Model Set vehicle-names:
				local selModelSet = gRsCarGenData.ModelSets.Items[selIdx + 1]
				lstModelsInSet.Items = for item in selModelSet.Vehicles collect item.name
			)
		)
		
		lstModelsInSet.Enabled = (lstModelsInSet.Items.Count != 0)
		
		return OK
	),
	
	fn UpdateCtrls Reload:False = 
	(
		-- Get list of open cargen-rollouts - from Attribute Editor and from Modify panel:
		local Rollouts = #(::RsAttrEdit_CarGen_modelsRoll)
		local ThisModPanel = (modPanel.getCurrentObject())
		if (isKindOf (ThisModPanel) ::GtaCarGen) do 
		(
			append Rollouts ThisModPanel.ParamsRoll
		)
		Rollouts = for ThisRoll in Rollouts where (ThisRoll != undefined) and (ThisRoll.Open) collect ThisRoll
		
		-- Abort if no rolouts are available:
		if (Rollouts.Count == 0) do return False
		
		-- Reset paths now that DLC is loaded.
		gRsCarGenBounds.sceneXmlPath = (RsConfigGetAssetsDir core:True) + "vehicles/*.xml"
		gRsCarGenBounds.dlcSceneXmlPath = (RsConfigGetAssetsDir core:False) + "vehicles/*.xml"
		gRsCarGenBounds.cacheFilename = (RsConfigGetStreamDir core:True) + "CarGen/boundsCache.txt"
		gRsCarGenBounds.dlcCacheFilename = (RsConfigGetStreamDir core:False) + "CarGen/boundsCache.txt"
		
		gRsCarGenData.modelsXmlFilename = (RsConfigGetCommonDir core:True) + "data/levels/" + (RsConfigGetProjectName core:True) + "/vehicles.meta"
		gRsCarGenData.dlcModelsXmlFilename = (RsConfigGetCommonDir core:False) + "data/levels/" + (RsConfigGetProjectName core:True) + "/vehicles.meta"
		gRsCarGenData.modelSetsXmlFilename = (RsConfigGetCommonDir core:True) + "data/ai/vehicleModelSets.meta"
		gRsCarGenData.thumbsPath = (RsConfigGetAssetsDir core:True) + "vehicles/renders/*.jpg"
		
		-- Make sure vehicle-list data is loaded:
		gRsCarGenData.loadData reload:reload sync:reload loadBounds:True
		
		local modelList = deepCopy (gRsCarGenData.vehicles.Names)
		local modelSetList = deepCopy (gRsCarGenData.modelSets.Names)
		modelSetList[1] = modelList[1] = "<unspecified>"
		
		-- Get list of selected CarGens:
		local SelObjs = for obj in GetCurrentSelection() where (getAttrClass obj == "Gta CarGen") collect obj
		
		for ThisRoll in Rollouts do 
		(		
			local lstModels = ThisRoll.lstModels
			local lstModelSets = ThisRoll.lstModelSets
			local lstModelsInSet = ThisRoll.lstModelsInSet
			local BtnUpdate = ThisRoll.BtnUpdate
			
			-- Get dimensions for selection:
			(
				local DimCtrls = #(ThisRoll.SpnWidth, ThisRoll.SpnDepth, ThisRoll.SpnHeight)
				local DimNames = #(#Width, #Depth, #Height)
				
				for DimIdx = 1 to 3 do 
				(
					local DimName = DimNames[DimIdx]
					local DimVals = MakeUniqueArray (for ThisObj in SelObjs collect (GetProperty ThisObj.Delegate DimName))
					local DimCtrl = DimCtrls[DimIdx]
					
					if (DimVals.Count == 1) then 
					(
						DimCtrl.Value = DimVals[1]
					)
					else 
					(
						DimCtrl.Indeterminate = True
					)
				)
			)
			
			-- Update 'Model' list:
			(
				-- Fill list-control with names:
				lstModels.Items.Clear()
				lstModels.Items.AddRange modelList
				
				local modelNames = for obj in selObjs collect (getattr obj idxCarGenModel)
				modelNames = makeUniqueArray modelNames
				modelNum = 0
				
				local modelName = case modelNames.count of 
				(
					0:
					(
						lstModels.SelectedIndex = 0
					)
					1:
					(
						local modelNum = findItem gRsCarGenData.vehicleNames (toLower modelNames[1])
						if (modelNum == 0) then 
						(
							-- If name was not found on list, set it as combobox text:
							lstModels.Text = modelNames[1]
						)
						else 
						(
							-- Select matching item from list:
							lstModels.SelectedIndex = (modelNum - 1)
						)
					)
					Default:
					(
						lstModelSets.Text = "<various>"
					)
				)
			)
			
			-- Update 'Model Set' controls:
			(
				-- Fill list-control with names:
				lstModelSets.Items.Clear()
				lstModelSets.Items.AddRange modelSetList
				
				local modelSetNames = for obj in selObjs collect (getattr obj idxCarGenModelSet)
				modelSetNames = makeUniqueArray modelSetNames
				modelSetNum = 0
				
				case modelSetNames.count of 
				(
					0:
					(
						lstModelSets.SelectedIndex = 0
					)
					1:
					(
						local modelSetNum = findItem gRsCarGenData.modelSetNames (toLower modelSetNames[1])
						if (modelSetNum == 0) then 
						(
							-- If name was not found on list, set it as combobox text:
							lstModelSets.Text = modelSetNames[1]
						)
						else 
						(
							-- Select matching item from list:
							lstModelSets.SelectedIndex = (modelSetNum - 1)
						)
					)
					Default:
					(
						lstModelSets.Text = "<various>"
					)
				)
				
				-- Update 'Vehicles in set" list:
				RsCarGenUIFuncs.showModelSetItems ThisRoll:ThisRoll
			)
		)
			
		return OK
	),
	
	----------------------------------------------------
	-- Don't allow text-edits on comboboxes: 
	--	Only allow scrolling-related keypresses
	----------------------------------------------------
	fn listKeyDown Sender Args = 
	(
		local KeyCode = Args.KeyCode
		if (findItem #(KeyCode.Up, KeyCode.Down, KeyCode.PageUp, KeyCode.PageDown, KeyCode.Scroll) KeyCode == 0) do 
		(
			Args.SuppressKeyPress = True
		)
		
		return OK
	),
	
	-- Converts Max/Min boundingbox-values to Width/Depth/Height point3, for describing symmetrical box-size:
	fn GetDimsFromBounds BoundBox = 
	(
		local MinPos = BoundBox.Min
		local MaxPos = BoundBox.Max
		
		-- If box is larger on one side of pivot than the other, pick the larger size:
		local NewDims = [0,0,0]
		for n = 1 to 3 do 
		(
			NewDims[n] = Amax #(abs MinPos[n], abs MaxPos[n])
		)
		
		-- Double x/y: (we'll ignore any z that's below groundplane)
		NewDims *= [2,2,1]
		
		return NewDims
	),
	
	-- Give a cargen specific dimensions:
	fn SetNewObjDims Objs NewDims = 
	(
		for Obj in Objs do 
		(
			local CurrentDims = [Obj.Width, Obj.Depth, Obj.Height]
			
			-- Change parameters if dimensions are going to be different - this triggers mesh-updates:
			if ((distance NewDims CurrentDims) > 0.0001) do 
			(
				Obj.Width = NewDims.X
				Obj.Depth = NewDims.Y
				Obj.Height = NewDims.Z
			)
		)
		
		-- Clear currently-shown boxes, triggering a redraw:
		Objs.ObjMesh = undefined
	),
	
	-- Returns list of selected CarGens:
	fn GetSelCarGens = 
	(
		for Obj in (GetCurrentSelection()) where (getAttrClass Obj == "Gta CarGen") collect Obj
	),
	
	-- Give selected CarGens the default bounding-box size:
	fn DefaultObjBounds Objs:(RsCarGenUIFuncs.GetSelCarGens()) = 
	(
		RsCarGenUIFuncs.SetNewObjDims Objs gRsCarGenBounds.DefaultBoxSize
		
		RsCarGenUIFuncs.UpdateCtrls()
		SetNeedsRedraw Complete:True
	),
	
	-- Give selected CarGen objects a bounding-box based on their model/set, if set:
	fn UpdateObjBounds Objs:(RsCarGenUIFuncs.GetSelCarGens()) = 
	(
		-- Collect selected objects by Model/Model Set:
		local ModelAttrs = (DataPair Names:#() Objs:#())
		local ModelSetAttrs = (DataPair Names:#() Objs:#())
		
		-- Process selected CarGens, finding models/modelSets:
		--	(modelName has priority over modelSet, if node has both attribs)
		for Obj in Objs do 
		(
			local ModelName = ToLower (GetAttr Obj idxCarGenModel)
			
			if (ModelName != "") then 
			(
				local FindNum = FindItem ModelAttrs.Names ModelName
				if (FindNum == 0) do 
				(
					append ModelAttrs.Names ModelName
					append ModelAttrs.Objs #()
					FindNum = ModelAttrs.Names.Count
				)
				append ModelAttrs.Objs[FindNum] Obj
			)
			else 
			(			
				local ModelSetName = ToLower (GetAttr Obj idxCarGenModelSet)
				
				if (ModelSetName != "") do 
				(
					local FindNum = FindItem ModelSetAttrs.Names ModelSetName
					if (FindNum == 0) do 
					(
						append ModelSetAttrs.Names ModelSetName
						append ModelSetAttrs.Objs #()
						FindNum = ModelSetAttrs.Names.Count
					)
					append ModelSetAttrs.Objs[FindNum] Obj
				)
			)
		)
		
		-- Abort if no selected cargens have a 'Model' or 'Model' Set attribute set:
		if (ModelAttrs.Names.Count == 0) and (ModelSetAttrs.Names.Count == 0) do return OK
		
		-- Make sure vehicle bounding-box data has been loaded:
		gRsCarGenData.loadData loadBounds:True
		
		----------------------------------------------------------------------------------
		-- Update bounding-boxes for each model/modelSet:
		--	(modelName has priority over modelSet, if node has both attribs)
		----------------------------------------------------------------------------------
		local UpdateItems = #()
		
		for n = 1 to ModelAttrs.Names.Count do 
		(
			local ModelName = ModelAttrs.Names[n]
			local idx = FindItem gRsCarGenData.VehicleNames ModelName
			
			if (idx != 0) do 
			(
				local Bounds = (gRsCarGenData.vehicles.items[idx]).Bounds
				local Objs = ModelAttrs.Objs[n]
				
				append UpdateItems (DataPair Bounds:Bounds Objs:Objs)
			)
		)
		for n = 1 to ModelSetAttrs.Names.Count do 
		(
			local ModelName = ModelSetAttrs.Names[n]
			local idx = FindItem gRsCarGenData.ModelSetNames ModelName
			
			if (idx != 0) do 
			(
				local Bounds = (gRsCarGenData.ModelSets.items[idx]).Bounds
				local Objs = ModelSetAttrs.Objs[n]
				
				append UpdateItems (DataPair Bounds:Bounds Objs:Objs)
			)
		)
		
		-- Update objects per Model/ModelSet:
		for Item in UpdateItems do 
		(
			-- Convert bounding-box to symmetrical dimensions, and add extra wiggle-room:
			local NewDims = (RsCarGenUIFuncs.GetDimsFromBounds Item.Bounds) + gRsCarGenBounds.WiggleRoom
			
			-- Give objects these loaded dimensions:
			RsCarGenUIFuncs.SetNewObjDims Item.Objs NewDims
		)
		
		-- Update visible rollouts:
		RsCarGenUIFuncs.UpdateCtrls()
		SetNeedsRedraw Complete:True
	),
	
	-----------------------------------------------------------------------------
	-- Handle selection-changes to either Model or ModelSet list:
	-----------------------------------------------------------------------------
	fn listSelected Sender Args = 
	(
		-- List-control will be tagged with its parent rollout:
		local ThisRoll = Sender.Tag.Value
		
		-- Get controls from ThisRoll:
		local lstModels = ThisRoll.lstModels
		local lstModelSets = ThisRoll.lstModelSets
		local lstModelsInSet = ThisRoll.lstModelsInSet
		
		-- Set list-control to default value, and clear manual-text value if set:
		Sender.Text = ""
		if (Sender.SelectedIndex < 0) do 
		(
			Sender.SelectedIndex = 0
		)
		
		-- Assign values appropriate to the calling control:
		local otherListCtrl, nameList, thisAttrIdx, otherAttrIdx
		case Sender of 
		(
			lstModels:
			(
				otherListCtrl = lstModelSets
				nameList = gRsCarGenData.vehicles.Names
				thisAttrIdx = idxCarGenModel
				otherAttrIdx = idxCarGenModelSet
			)
			lstModelSets:
			(
				otherListCtrl = lstModels
				nameList = gRsCarGenData.modelSets.Names
				thisAttrIdx = idxCarGenModelSet
				otherAttrIdx = idxCarGenModel
			)
		)
		
		local nonDefault = (Sender.SelectedIndex != 0)
		
		-- Set default list-index for the other list-control:
		if nonDefault do 
		(
			otherListCtrl.SelectedIndex = 0
		)
		
		-- Set appropriate ModelSet-contents for current ModelSet:
		RsCarGenUIFuncs.showModelSetItems ThisRoll:ThisRoll
		
		-- Set attributes on selected CarGens to match new values:
		local selObjs = for obj in GetCurrentSelection() where (getAttrClass obj == "Gta CarGen") collect obj
		
		for thisNode in selObjs do 
		(
			local newName = nameList[Sender.SelectedIndex + 1]
			
			--format "Setting attribute: %\n" newName
			setattr thisNode thisAttrIdx newName
			
			-- Clear other attribute-name if setting non-default value:
			if nonDefault do 
			(
				setattr thisNode otherAttrIdx ""
			)
			
			thisNode.updateMesh()
		)
		
		-- Update selected-object's params rollout too, if function was originally called from Attribute Editor:
		if (selObjs.count == 1) do 
		(
			local ObjParamsRoll = selObjs[1].ParamsRoll
			if (ThisRoll != ObjParamsRoll) and (ObjParamsRoll.Open) do 
			(
				RsCarGenUIFuncs.UpdateCtrls()
			)
		)
		
		-- Update selected-objects' bounding-boxes, if a specific model/modelset has been selected:
		if nonDefault do 
		(
			RsCarGenUIFuncs.UpdateObjBounds()
		)
		
		return OK
	),
	
	-----------------------------------------------------------------------------
	-- Handle spinner-changes (for Attribute Editor)
	-----------------------------------------------------------------------------
	fn SpinnerChanged PropName NewVal = 
	(
		for Obj in GetCurrentSelection() where (getAttrClass obj == "Gta CarGen") do 
		(
			Obj.SetDimVal PropName NewVal FromEditor:True
		)
	),
	
	-----------------------------------------------------------------------------
	-- Handle command-button presses:
	-----------------------------------------------------------------------------
	fn ReloadMetafiles ThisRoll: = 
	(
		-- Force a data-reload:
		RsCarGenUIFuncs.UpdateCtrls Reload:True
	),
	
	----------------------------------------------------
	-- Initialise ThisRoll's dotnet controls:
	----------------------------------------------------
	fn initCtrls ThisRoll: = 
	(
		local lstModels = ThisRoll.lstModels
		local lstModelSets = ThisRoll.lstModelSets
		
		local DNknownColour = dotNetClass "system.Drawing.KnownColor"
		local DNcolour = dotNetClass "System.Drawing.Color"
		local selColour = DNcolour.fromKnownColor DNknownColour.MenuHighlight
		
		local textClr = (colorMan.getColor #windowText) * 255
		local backClr = (colorMan.getColor #window) * 255
		
		textClr = DNcolour.FromArgb textClr[1] textClr[2] textClr[3]
		backClr = DNcolour.FromArgb backClr[1] backClr[2] backClr[3]
		
		-- Set combobox control-colours:
		lstModels.ForeColor = textClr
		lstModels.BackColor = backClr
		lstModelSets.ForeColor = textClr
		lstModelSets.BackColor = backClr
		
		-- Tag comboboxes with reference to rollout:
		lstModels.Tag = dotNetMXSValue ThisRoll
		lstModelSets.Tag = dotNetMXSValue ThisRoll
	)
)

-------------------------
-- CARGEN HELPER
-------------------------
plugin helper GtaCarGen
	name:"Gta CarGen"
	classID:#(0x7048564e, 0x220216c)
	category:"RS Helpers"
	extends:Delegate
	autoPromoteDelegateProps:True
	replaceUI:True
	version:6
(
	local objMesh = undefined
	local doLoadBox = False
	
	-- Trigger mesh-change whenever params are changed:
	fn SetDimVal DimName Val FromEditor:False = 
	(
		-- Change delegate-value:
		SetProperty This.Delegate DimName Val
		
		-- Update Modify Panel rollout's spinners if change came from Attribute Editor:
		if FromEditor and This.ParamsRoll.Open do 
		(
			case DimName of 
			(
				#Width:(This.ParamsRoll.SpnWidth.Value = Val)
				#Depth:(This.ParamsRoll.SpnDepth.Value = Val)
				#Height:(This.ParamsRoll.SpnHeight.Value = Val)
			)
		)
		
		-- Trigger object-redraw:
		objMesh = undefined
		SetNeedsRedraw Complete:True
	)
	
	------------------
	-- ROLLOUT
	------------------
	rollout ParamsRoll "Vehicle Generator:"
	(
		group "Dimensions:"
		(
			spinner SpnWidth "Width:" range:[0.1,500,0.1]
			spinner SpnDepth "Depth:" range:[0.1,500,0.1]
			spinner SpnHeight "Height:" range:[0.1,500,0.1]
			button BtnDefaults "Use Default" tooltip:"Use default Car-Generator dimensions" width:130
			button BtnUpdate "Load for Model/Set" tooltip:"Get dimensions for current Model/Model Set" width:130
		)
		
		group "Model:"
		(
			dotNetControl lstModels "ComboBox" height:21 offset:[0,-2]
		)
		
		group "Model Set:"
		(
			dotNetControl lstModelSets "ComboBox" height:21
			listbox lstModelsInSet "Vehicles in set:" height:10 readonly:true
		)
		
		button btnReloadMetaFiles "Reload metafiles" Tooltip:"Reload model/set-lists and update bounding-boxes" width:120
		
		on SpnWidth changed Val do (SetDimVal #Width Val)
		on SpnDepth changed Val do (SetDimVal #Depth Val)
		on SpnHeight changed Val do (SetDimVal #Height Val)
		
		-----------------------------------------------------------------------------
		-- Don't allow non-navigation keypresses for Comboboxes:
		-----------------------------------------------------------------------------
		on lstModels KeyDown Sender Args do
		(
			RsCarGenUIFuncs.listKeyDown Sender Args
		)
		on lstModelSets KeyDown Sender Args do
		(
			RsCarGenUIFuncs.listKeyDown Sender Args
		)

		-----------------------------------------------------------------------------
		-- Handle selection-changes to lists:
		-----------------------------------------------------------------------------
		on lstModels SelectionChangeCommitted Sender Args do
		(
			RsCarGenUIFuncs.listSelected Sender Args
		)
		on lstModelSets SelectionChangeCommitted Sender Args do
		(
			RsCarGenUIFuncs.listSelected Sender Args
		)
		
		on BtnDefaults pressed do 
		(
			RsCarGenUIFuncs.DefaultObjBounds()
		)
		on BtnUpdate pressed do 
		(
			RsCarGenUIFuncs.UpdateObjBounds()
		)
		on btnReloadMetaFiles pressed do
		(
			RsCarGenUIFuncs.ReloadMetafiles ThisRoll:ParamsRoll
		)
		
		on ParamsRoll open do
		(
			RsCarGenUIFuncs.initCtrls ThisRoll:ParamsRoll
			
			-- Disable controls on Create:
			if (isCreatingObject ::GtaCarGen) then 
			(
				#(SpnWidth,SpnDepth,SpnHeight).Indeterminate = True
				ParamsRoll.Controls.Enabled = False
			)
			else
			(
				RsCarGenUIFuncs.UpdateCtrls()
			)
		)
	)
	
	fn updateMesh = 
	(
		objMesh = undefined
		
		local thisNode = (refs.dependentNodes This)[1]
		if (thisNode == undefined) do return undefined
		
		local vertList = for n = 1 to 11 collect [0,0,0]
		local faceVertLists = #(#(1,2,3,4),#(8,7,6,5),#(1,5,6,2), #(4,3,7,8), #(1,4,8,5), #(2,6,7,3), #(9,10,11))
		
		-- Convert symmetrical dimensions to max/min positions:
		local BoxDims = [Delegate.Width, Delegate.Depth, Delegate.Height]
		local BoxMax = (BoxDims / 2)
		local BoxMin = (-BoxMax)
		
		-- Move box-verts:
		for axis = 1 to 3 do 
		(
			local maxFaceId = (axis * 2)
			
			for vertNum in faceVertLists[maxFaceId] do 
			(
				vertList[vertNum][axis] = boxMax[axis]
			)
			for vertNum in faceVertLists[maxFaceId - 1] do 
			(
				vertList[vertNum][axis] = boxMin[axis]
			)
		)
		
		-- Set up direction-arrow verts:
		vertList[9] = [boxMin.x, boxMin.y, boxMin.z]
		vertList[10] = [boxMax.x, boxMin.y, boxMin.z]
		vertList[11] = [boxMin.x + (0.5 * (boxMax.x - boxMin.x)), boxMax.y, boxMin.z]
		
		local triList = #()
		for faceVerts in faceVertLists do 
		(
			append triList [faceVerts[1], faceVerts[2], faceVerts[3]]
			if (faceVerts.count == 4) do 
			(
				append triList [faceVerts[3], faceVerts[4], faceVerts[1]]
			)
		)
		
		objMesh = (createInstance Plane).mesh
		setMesh objMesh vertices:vertList faces:triList
		
		-- Set edge-visibility:
		for faceNum = 1 to 12 do 
		(
			setEdgeVis objMesh faceNum 3 false
		)
		
		return objMesh
	)
	
	-- Loads box-data for cargens that have just been upgraded.
 	--	Called on first post-load viewport-redraw, in order to allow R* attributes to be attached first.
	fn DeferredBoxLoader = 
	(
		unRegisterRedrawViewsCallback DeferredBoxLoader
		
		local Objs = for Obj in helpers where (GetAttrClass Obj == "Gta CarGen") and Obj.doLoadBox collect Obj
		
		if (Objs.Count != 0) do 
		(
			Objs.doLoadBox = False
			
			-- Auto-apply sizes for upgraded objects with Model/Model Set attribute specified:
			RsCarGenUIFuncs.UpdateObjBounds Objs:Objs
		)
	)
	
	-- Run when script is re-run, or older version of object is loaded:
	on update do 
	(
		objMesh = undefined
		
		-- Convert old Dummy-based cargens to new Delegate-based ones:
		if (This.Version < 5) do 
		(
			local ExtendsClass = ((ClassOf This.Delegate) as String)
			if (ExtendsClass != "Delegate") do 
			(
				-- Replace instances with fresh cargen:
				local TempNode = GtaCarGen Name:"Temp CarGen"
				TempNode.doLoadBox = True
				
				-- Do replace:
				instanceReplace (Refs.Dependents This) TempNode
				delete TempNode
				
				-- Set up callback to load model/set-boxes after redraw - 
				--	R* Attributes aren't available at this point on file-load.
				RegisterRedrawViewsCallback DeferredBoxLoader
			)
		)
	)
	
	on getDisplayMesh do 
	(
		if (objMesh == undefined) do 
		(
			updateMesh()
		)
		
		return objMesh
	)
	
	on attachedToNode thisNode do 
	(
		-- Apply options from any open placement-tools when creating object:
		if (isCreatingObject GtaCarGen) do 
		(
			case of 
			(
				-- If parameters-rollout is open and edited on node-create, apply these values to attributes:
				(paramsRoll.open):
				(
					local modelNum = (paramsRoll.lstModels.SelectedIndex + 1)
					local modelSetNum = (paramsRoll.lstModelSets.SelectedIndex + 1)
					
					case of 
					(
						(modelNum > 1):
						(
							local vehName = gRsCarGenData.vehicles.Names[modelNum]
							setattr thisNode idxCarGenModel vehName
						)
						(modelSetNum > 1):
						(
							local setName = gRsCarGenData.modelSets.Names[modelSetNum]
							setattr thisNode idxCarGenModelSet setName
						)
					)
				)
			)
		)
	)
	
	on create do 
	(
		-- Give object's delegate default dimension-values on Create:
		local DefaultDims = gRsCarGenBounds.DefaultBoxSize
		This.Delegate.Width = DefaultDims.X
		This.Delegate.Depth = DefaultDims.Y
		This.Delegate.Height = DefaultDims.Z
		RsCarGenUIFuncs.UpdateCtrls()
	)
	
	tool create
	(
		on mousePoint click do 
		(
			nodeTM.translation = gridPoint
			
			-- Apply values and jittering from Browser:
			--	Does nothing if tool is closed, or isn't in matching object-mode.
			local ThisNode = (refs.dependentNodes This)[1]
			::RSrefBrowserRoll.SetupNewObj ThisNode nodeXform:nodeTM
			
			#stop
		)
	)
)
