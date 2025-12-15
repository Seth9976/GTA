--
-- RSref Browser
-- Rockstar Leeds
-- 04/10/2010
-- by Neal D Corbett
--
-- Tool to browse and place RSrefObjects
--

-----------------------------------------------------------------------------
-- OBJECT-BROWSER ROLLOUT:
-- Rollout to browse and choose object-references
-----------------------------------------------------------------------------

try (destroyDialog RSrefBrowserRoll) catch ()
try (destroyDialog RSrefShowImageRoll) catch ()

global idxCarGenModel = GetAttrIndex "Gta CarGen" "Model"
global idxCarGenModelSet = GetAttrIndex "Gta CarGen" "Model Set"
global idxVfxName = GetAttrIndex "RAGE Particle" "Name"
global idxTint = GetAttrIndex "Gta Object" "Tint"

---------------------------------------------------------------------------------
-- Class-descriptor
--	Contains class-specific values/functions
---------------------------------------------------------------------------------
struct RsBrowse_ClassItem
(
	Class, ClassIdx = 0, 
	ClassDisplayName = "Asset", ClassObjName = "Object", 
	ColumnTitles, ClassTopNode, DefaultFirstNode, 
	FilterList = #(), FilterNames = #(),
	
	ClassActive = False, DoUpdate = True,
	
	-- These will be references to values/structs in tool-rollout, allowing them to be used in this struct's context:
	TheTool, FilesListCtrl, ObjListerCtrl, StatusLabel,
	RsBrowse_FileItem, RsBrowse_Item, -- These structs are defined later
	
	fn dummyFunc = (),
	
	---------------------------------------------------------------------------
	-- GetThumbPath:
	--	Returns path to item's thumbnail, 
	--	or 'undefined' if class doesn't have specific function for this.
	---------------------------------------------------------------------------
	GetThumbPath,
	---------------------------------------------------------------------------
	fn GetThumbPath_RSrefs Item ShowScaleObj:False = 
	(
		local thumbPath = RSrefFuncs.getThumbFile Item ShowScaleObj:ShowScaleObj
		return thumbPath
	),
	fn GetThumbPath_Default Item = 
	(
		return undefined
	),
	---------------------------------------------------------------------------
	fn Init_GetThumbPath = 
	(
		GetThumbPath = case This.Class of 
		(
			#rsrefs:(GetThumbPath_RSrefs)
			Default:(GetThumbPath_Default)
		)
	),
	---------------------------------------------------------------------------
	
	
	---------------------------------------------------------------------------
	-- ColumnTitles/GetColumnData:
	--	Returns row-data to be shown for an item in list-view mode:
	---------------------------------------------------------------------------
	GetColumnData,
	---------------------------------------------------------------------------
	fn Init_Columns = 
	(
		case This.Class of 
		(
			#rsrefs:
			(
				ColumnTitles = #(dataPair name:"Type" width:58, dataPair name:"Dynamic" width:56, dataPair name:"Fragment" width:58, dataPair name:"Scenarios" width:62, dataPair name:"Lights" width:50, dataPair name:"Tints" width:50, dataPair name:"ComboLods" width:72, dataPair name:"Tags" width:200)
				GetColumnData = fn GetColumnData_RSrefs Item = 
				(
					local Data = Item.Data
					if Data.isPlaceable then 
					(
						#(Data.objType, Data.isDynamic, Data.isFragment, Data.hasScenario, Data.hasLights, Data.paletteCount, Data.slodRefs.count, Data.Tags)
					)
					else #()
				)
			)
			#prefabs:
			(
				ColumnTitles = #(dataPair name:"Source Path" width:600)
				GetColumnData = fn GetColumnData_Prefabs Item titles:False = 
				(
					#(Item.getFilePath())
				)
			)
			#vehicles:
			(
				ColumnTitles = #(dataPair name:"Type" width:140, dataPair name:"Swankness" width:100, dataPair name:"VehicleClass" width:120, dataPair name:"ModelSets" width:400, dataPair name:"Vehicles" width:400)
				GetColumnData = fn GetColumnData_vehicles Item = 
				(
					local Data = Item.Data
					
					if (Item.SubClass == #models) then 
					(
						#(Data.Type, Data.Swankness, Data.VehicleClass, Data.ModelSets, "")
					)
					else 
					(
						#("", "", "", "", Data.Vehicles)
					)
				)
			)
			#vfx:
			(
				ColumnTitles = #(dataPair name:"Type" width:80, dataPair name:"AssetName" width:140)
				GetColumnData = fn GetColumnData_vfx Item = 
				(
					local Data = Item.Data
					#(Data.Type, Data.AssetName)
				)
			)
			Default:
			(
				ColumnTitles = #()
				GetColumnData = fn GetColumnData_Default Item = 
				(
					#()
				)
			)
		)
	),
	---------------------------------------------------------------------------
	
	
	---------------------------------------------------------------------------------------
	-- ObjIsThisClass:
	--	Responds True if 'obj' is matching class for current class-descriptor:
	---------------------------------------------------------------------------------------
	ObjIsThisClass,
	---------------------------------------------------------------------------------------
	-- (RSrefs just use function 'isRsRef')
	fn ObjIsThisClass_Prefabs Obj midCreate:False = (if midCreate then (isRsRef Obj) else (False)),
	fn ObjIsThisClass_Vehicles Obj = (getAttrClass obj == "Gta CarGen"),
	fn ObjIsThisClass_Vfx Obj = (getAttrClass obj == "RAGE Particle"),
	fn ObjIsThisClass_Spawns Obj = (getAttrClass obj == "Gta SpawnPoint"),
	fn ObjIsThisClass_Default Obj = (False),
	---------------------------------------------------------------------------------------
	fn Init_ObjIsThisClass = 
	(
		ObjIsThisClass = case This.Class of 
		(
			#rsrefs:(isRsRef)
			#prefabs:(ObjIsThisClass_Prefabs)
			#vehicles:(ObjIsThisClass_Vehicles)
			#vfx:(ObjIsThisClass_Vfx)
			#spawns:(ObjIsThisClass_Spawns)
			Default:(ObjIsThisClass_Default)
		)
	),
	---------------------------------------------------------------------------------------
	
	
	---------------------------------------------------------------------------------------------------------------
	-- GetObjItemName:
	--	Returns the name of a given scene-object, corresponsiding to browse-item names
	--	(assumes that 'ObjIsThisClass' has already filtered them for correct class)
	---------------------------------------------------------------------------------------------------------------
	GetObjItemName,
	---------------------------------------------------------------------------------------
	fn GetObjItemName_RsRefs obj = 
	(
		return Obj.objectName
	),
	fn GetObjItemName_Vehicles obj &SubClass: = 
	(
		-- By default, this function will return a CarGen's 'model' attribute, or its 'modelSet' attribute if 'model' is blank.
		--	If #models or #modelNames is supplied to 'SubClass' argument, the function will return -only- that attribute.
		--	Otherwise, the SubClass argument can be used to pass the object's most-suitable SubClass back by reference.
		local retVal = ""
		local scSupplied = (SubClass != unsupplied)
		local scSpecified = (scSupplied and (isKindOf SubClass Name))
		local scReturnRef = (scSupplied and (not scSpecified))
		
		if (not scSpecified) or (SubClass == #models) do 
		(
			retVal = GetAttr Obj idxCarGenModel
			
			if (scReturnRef) do 
			(
				SubClass = #models
			)
		)
		if (retVal == "") and ((not scSpecified) or (SubClass == #modelSets)) do 
		(
			retVal = GetAttr Obj idxCarGenModelSet
			
			if (scReturnRef) and (retVal != "") do 
			(
				SubClass = #modelsets
			)
		)
		
		return retVal
	),
	fn GetObjItemName_Vfx Obj = 
	(
		return (getAttr Obj idxVfxName)
	),
	fn GetObjItemName_Spawns Obj = 
	(
		return Obj.SpawnType
	),
	fn GetObjItemName_Default Obj = 
	(
		return undefined
	),
	---------------------------------------------------------------------------------------
	fn Init_GetObjItemName = 
	(
		GetObjItemName = case This.Class of 
		(
			#rsrefs:GetObjItemName_RsRefs
			#vehicles:GetObjItemName_Vehicles
			#vfx:GetObjItemName_Vfx
			#spawns:GetObjItemName_Spawns
			Default:GetObjItemName_Default
		)
	),
	---------------------------------------------------------------------------------------
	
	
	---------------------------------------------------------------------------------------
	-- StartCreateObj:
	--	Function top create an instance of the object described
	---------------------------------------------------------------------------------------
	StartCreateObj_Run,
	---------------------------------------------------------------------------------------
	-- Creation-method for Rsref-based objects:
	fn StartCreateObj_RSrefs Item = 
	(
		local refDef = Item.Data
		
		if (refDef.isPlaceable) do 
		(
			-- Load RsRef model, if required:
			SetWaitCursor()
			RSrefFuncs.loadModels #(refDef) debugFuncSrc:("[Browser StartCreateObj]")
			SetArrowCursor()
			
			startObjectCreation RSrefObject
		)
	),
	-- Creation-method for CarGens:
	fn StartCreateObj_Vehicles Item = 
	(
		startObjectCreation ::GtaCarGen
	),
	-- Creation-method for Particles:
	fn StartCreateObj_VFX Item = 
	(
		startObjectCreation ::RsRageParticleHelper
	),
	-- Creation-method for SpawnPoints:
	fn StartCreateObj_Spawns Item = 
	(
		startObjectCreation ::GtaSpawnPoint
	),
	-- Dummy creation-method for non-defined classes:
	fn StartCreateObj_Default Item = (),
	---------------------------------------------------------------------------------------
	fn Init_StartCreateObj = 
	(
		StartCreateObj_Run = case This.Class of 
		(
			#rsrefs:(StartCreateObj_RSrefs)
			#prefabs:(StartCreateObj_RSrefs)
			#vehicles:(StartCreateObj_Vehicles)
			#vfx:(StartCreateObj_VFX)
			#spawns:(StartCreateObj_Spawns)
			Default:(StartCreateObj_Default)
		)
	),
	---------------------------------------------------------------------------------------
	fn StartCreateObj Item = 
	(
		-- Make sure that browser's 'selObjItem' is set, so that StartCreateObj's creation-tools can read it:
		TheTool.SelObjItem = Item
		StartCreateObj_Run Item
	),
	---------------------------------------------------------------------------------------
	
	
	---------------------------------------------------------------------------------------
	-- ApplyToObj:
	--	Applies a given browse-item's attributes to a given object:
	--	(with no rebuild-triggers, as these are called by objects on create
	---------------------------------------------------------------------------------------
	fn ApplyToObj_RSrefs Obj Item TintIdx:0 = 
	(
		local refDef = Item.Data
		Obj.RefDef = refDef
		Obj.ObjectName = refDef.name
		
		-- Set/randomise Tint palette-index attribute:
		(
			local setTintIdx = if (TintIdx == -1) then 
			(
				random 0 (refDef.paletteCount - 1)
			)					
			else 
			(
				TintIdx
			)
			
			if (setTintIdx != 0) do 
			(
				setAttr Obj idxTint setTintIdx
				Obj.RebuildMesh = True
			)
		)
		
		Obj.Filename = RefDef.GetMaxFilename()
		
		-- Updates modifier-tab controls, if visible:
		Obj.Params.UpdateCtrls()
	),
	fn ApplyToObj_Prefabs Obj Item = 
	(
		local refDef = Item.Data
		Obj.RefDef = refDef
		Obj.ObjectName = refDef.name
	),
	fn ApplyToObj_Vehicles_Models Obj Item = 
	(
		SetAttr Obj idxCarGenModel Item.Name
		SetAttr Obj idxCarGenModelSet ""
		::RsCarGenUIFuncs.UpdateObjBounds()
		::RsCarGenUIFuncs.UpdateCtrls()
	),
	fn ApplyToObj_Vehicles_ModelSets Obj Item = 
	(
		SetAttr Obj idxCarGenModel ""
		SetAttr Obj idxCarGenModelSet Item.Name
		::RsCarGenUIFuncs.UpdateObjBounds()
		::RsCarGenUIFuncs.UpdateCtrls()
	),
	fn ApplyToObj_VFX Obj Item = 
	(
		SetAttr Obj idxVfxName Item.Name			
	),
	fn ApplyToObj_Spawns Obj Item = 
	(
		Obj.SpawnType = Item.Name
	),
	fn ApplyToObj_Default Obj Item = (),
	----------------------------------------------------------------------
	-- Returns function for use with a given object-item:
	----------------------------------------------------------------------
	fn GetApplyToObj Item = 
	(
		case Item.Class of 
		(
			#rsrefs:(ApplyToObj_RSrefs)
			#prefabs:(ApplyToObj_Prefabs)
			#vehicles:
			(
				case Item.SubClass of 
				(
					#models:ApplyToObj_Vehicles_Models
					#modelsets:ApplyToObj_Vehicles_ModelSets
				)
			)				
			#vfx:(ApplyToObj_VFX)
			#spawns:(ApplyToObj_Spawns)
			Default:(ApplyToObj_Default)
		)
	),
	----------------------------------------------------------------------		
	
	
	----------------------------------------------------------------------
	-- ReplaceObjs:
	--	Function to change selected objects to the item described
	----------------------------------------------------------------------
	ReplaceObjs,
	----------------------------------------------------------------------
	fn ReplaceObjs_RSrefs Objs Item = 
	(
		local refDef = Item.Data
		
		if (refDef.isPlaceable) and (Objs.Count != 0) do 
		(
			suspendEditing()
			RSrefFuncs.setObjsToUseName Objs refDef.name
			resumeEditing()
		)
		
		return OK
	),
	fn ReplaceObjs_Vehicles Objs Item = 
	(
		local ApplyToObj = Item.GetApplyToObj()
		
		for obj in Objs do 
		(
			ApplyToObj Obj Item
			obj.updateMesh()
		)
		
		return OK
	),
	fn ReplaceObjs_VFX Objs Item = 
	(
		local ApplyToObj = Item.GetApplyToObj()
		
		for obj in Objs do 
		(
			ApplyToObj Obj Item
		)
		Objs.meshObj = undefined
		completeRedraw()
		
		return OK
	),
	fn ReplaceObjs_Spawns Objs Item = 
	(
		local ApplyToObj = Item.GetApplyToObj()
		
		for obj in Objs do 
		(
			ApplyToObj Obj Item
		)
		
		return OK
	),
	fn ReplaceObjs_Default Objs Item = 
	(
		-- No replace-function is available for prefabs or other classes:
		return OK
	),
	----------------------------------------------------------------------
	fn Init_ReplaceObjs = 
	(
		ReplaceObjs = case This.Class of 
		(
			#rsrefs:(ReplaceObjs_RSrefs)
			#vehicles:(ReplaceObjs_Vehicles)
			#vfx:(ReplaceObjs_VFX)
			#spawns:(ReplaceObjs_Spawns)
			Default:(ReplaceObjs_Default)
		)
	),
	----------------------------------------------------------------------
	
	
	----------------------------------------------------------------------
	-- Command to open class-specific helper-toolkit, if available
	----------------------------------------------------------------------
	OpenToolKit,
	----------------------------------------------------------------------
	fn Init_OpenToolKit = 
	(
		OpenToolKit = case This.Class of 
		(
			#rsrefs:
			(
				fn OpenToolkit_Rsrefs = 
				(
					filein "pipeline/helpers/maps/xref_toolkit.ms"
				)
			)
			#vehicles:
			(
				fn OpenToolkit_Vehicles = 
				(
					filein "pipeline/helpers/vehicles/vehicle.ms"
				)
			)
			#vfx:
			(
				fn OpenToolkit_VFX = 
				(
					filein "pipeline/util/vfx.ms"
				)
			)
			Default:(Undefined)
		)
	),
	----------------------------------------------------------------------	
	
	
	---------------------------------------------------------------------------
	-- Filters:
	--	Initialise object-filters for 'Item Attribs' dropdown:
	---------------------------------------------------------------------------
	fn ClearFiltersList FilterListCtrl = 
	(
		FilterListCtrl.Items.Clear()
		FilterListCtrl.Items.Add "All"
		FilterListCtrl.Tag = (dotNetMXSValue #())
	),
	fn SetupFiltersList FilterListCtrl = 
	(
		local FilterItemsList = FilterListCtrl.Tag.Value
		struct FilterDataStruct (Filter, Args, SubClass)
		
		case This.Class of 
		(
			#rsrefs:
			(
				local FilterItems = RsRefFuncs.getFiltersList()
				
				for Item in FilterItems do 
				(
					append FilterItemsList (FilterDataStruct Filter:Item.Filter Args:undefined SubClass:#files)
					FilterListCtrl.Items.Add Item.Name
				)
			)
			#vehicles:
			(
				--'ModelSet' filters:
				(
					local ModelSetNames = for ThisName in ::gRsCarGenData.modelSets.Names where ThisName != "" collect ThisName
					sort ModelSetNames
					
					-- Returns vehicle-nodes with matching ModelSet:
					fn VehModelSetFilter Item Args: = 
					(
						(isProperty Item #ModelSets) and ((findItem Item.ModelSets Args) != 0)
					)
					
					-- Add 'ModelSet' filters:
					for ThisItem in ModelSetNames do 
					(
						append FilterItemsList (FilterDataStruct Filter:VehModelSetFilter Args:ThisItem SubClass:#models)
						FilterListCtrl.Items.Add ("ModelSet: " + ThisItem)
					)
				)
			)
			#vfx:
			(
				-- VFX filters-list is generated from vfx data:
				local VfxItems = ::CollParts
				
				--'Type' filters:
				(
					local VfxTypes = (for Item in VfxItems collect Item.Type)
					VfxTypes = (makeUniqueArray VfxTypes)
					sort VfxTypes
					
					fn VfxTypeFilter Item Args: = 
					(
						Item.Type == Args
					)
					
					for ThisItem in VfxTypes do 
					(
						append FilterItemsList (FilterDataStruct Filter:VfxTypeFilter Args:ThisItem)
						FilterListCtrl.Items.Add ("Type: " + ThisItem)
					)
				)
				
				--'AssetName' filters:
				(
					local VfxAssets = (for Item in VfxItems collect Item.AssetName)
					VfxAssets = (makeUniqueArray VfxAssets)
					sort VfxAssets

					fn VfxAssetFilter Item Args: = 
					(
						Item.AssetName == Args
					)
					
					for ThisItem in VfxAssets do 
					(
						append FilterItemsList (FilterDataStruct Filter:VfxAssetFilter Args:ThisItem)
						FilterListCtrl.Items.Add ("Asset: " + ThisItem)
					)
				)
			)
			Default:()
		)

		FilterListCtrl.SelectedIndex = 0
		
		return OK
	),
	---------------------------------------------------------------------------
	
	
	------------------------------------------------------------------------------
	-- UpdateBrowseData:
	--	Syncs files for relevant class, if active (once per tool-session)
	------------------------------------------------------------------------------
	UpdateBrowseData, 
	--------------------------------------------------------------------------------
	fn UpdateBrowseData_rsrefs = 
	(
		if (ClassActive) and (DoUpdate) and (not RSrefData.notLoaded) do 
		(
			DoUpdate = False
			
			-- Sync thumbnails:
			StatusLabel.Text = "Syncing prop thumbnails..."
			gRsPerforce.syncChanged (RSrefData.thumbsDir + "...") silent:true progressTitle:"P4: Getting prop thumbnails" minForProgress:50
			
			-- Update palette-counts:
			StatusLabel.Text = "Getting tint-palette counts..."
			RsRefFuncs.getPaletteCounts()
			
			StatusLabel.Text = ""
		)
	),
	fn UpdateBrowseData_prefabs = 
	(
		-- Load prefab-data if required:
		if (ClassActive) and (DoUpdate) do 
		(
			DoUpdate = False
			
			-- Sync prefab-files list:
			StatusLabel.Text = "Syncing Prefabs data..."
			gRsPerforce.sync RsRefData.PrefabCfgFile silent:true progressTitle:"P4: Getting Prefabs file-list"
			
			StatusLabel.Text = ""
		)
	),
	fn UpdateBrowseData_vehicles = 
	(
		-- Load vehicles-data if required:
		if (ClassActive) and (DoUpdate) do 
		(
			DoUpdate = False
			
			StatusLabel.Text = "Syncing Vehicles data..."
			::gRsCarGenData.doSync syncThumbs:True
			
			StatusLabel.Text = "Loading Vehicles data..."
			::gRsCarGenData.loadData reload:True sync:False
			
			StatusLabel.Text = ""
		)
	),
	fn UpdateBrowseData_vfx = 
	(
		if (ClassActive) and (DoUpdate) do 
		(
			DoUpdate = False
			StatusLabel.Text = "Loading VFX data..."
			(createInstance ::RsRageParticleHelper).LoadEntries()
			
			StatusLabel.Text = ""
		)
	),
	fn UpdateBrowseData_spawns = 
	(
		if (ClassActive) and (DoUpdate) do 
		(
			DoUpdate = False
			StatusLabel.Text = "Loading spawnpoint data..."
			::RsSpawnPointLoadTypesFromMeta()
			
			StatusLabel.Text = ""
		)
	),
	--------------------------------------------------------------------------------
	fn Init_UpdateBrowseData = 
	(
		UpdateBrowseData = case This.Class of 
		(
			#rsrefs:(This.UpdateBrowseData_rsrefs)
			#prefabs:(This.UpdateBrowseData_prefabs)
			#vehicles:(This.UpdateBrowseData_vehicles)
			#vfx:(This.UpdateBrowseData_vfx)
			#spawns:(This.UpdateBrowseData_spawns)
			Default:(This.DummyFunc)
		)
	),
	--------------------------------------------------------------------------------
	
	
	--------------------------------------------------------------------------------
	-- LoadFileData:
	--	Load data for specific file-nodes
	--------------------------------------------------------------------------------
	fn LoadFileData FileNodes = 
	(
		case This.Class of 
		(
			#Prefabs:
			(
				-- Get number of refs/prefabs that are currently defined:
				local allRefsCount = RsRefData.Refs.Count
				
				-- Collect any Prefab file-nodes that need to have their object-lists loaded:
				local LoadDataList = for FileNode in FileNodes collect 
				(
					local fileData = fileNode.Tag.Value
					if (fileData.FilePath != undefined) and (fileData.Class == #prefabs) and (fileData.validPrefab == undefined) then fileData else dontCollect
				)
				
				-- Load object-lists for Prefab files, if required:
				if (LoadDataList.Count != 0) do 
				(
					local ShowProgress = (LoadDataList.Count > 1)
					
					if (ShowProgress) then 
					(
						progressStart "Reading Prefab object-lists..."
					)
					else 
					(
						TheTool.StatusLabel.Text = "Reading Prefab object..."
					)
					
					local allMaxFilePaths = RSrefData.allMaxfiles
					
					for fileNum = 1 to LoadDataList.count while (progressUpdate (100.0 * fileNum / LoadDataList.count)) do 
					(
						local fileData = LoadDataList[fileNum]
						local filename = fileData.filePath
						local fileNum = fileData.fileNum
						
						-- Function returns undefined if sourcefile doesn't contain an up-to-date name-list node:
						local nameList = RSrefFuncs.getFileObjList filename onlyGetFromNode:true
						
						-- If objectlist is undefined, this file will show warning about out-of-date name-list node:
						fileData.ValidPrefab = (nameList != undefined)
						
						-- Generate prefab-object items for this filenode:
						if (fileData.ValidPrefab) do 
						(
							-- Collect list of prefab-object descriptors:
							fileData.Items = for objName in nameList collect 
							(
								-- Create new unlisted refdef-struct for prefab object:
								local newObjDef = RSrefDef name:objName maxFileNum:fileNum isPrefab:true num:(AllRefsCount += 1)
								
								-- Generate new prefab-object descriptor:
								-- 	('CurrentClassData' will be prefabs struct)
								RsBrowse_Item Data:newObjDef Class:#prefabs ClassData:This Name:ObjName ItemIdx:(TheTool.ObjItemCount += 1) FilePath:(dataPair paths:AllMaxFilePaths idx:FileNum) AllowScaleJitter:True
							)
						)
					)
					
					if (ShowProgress) then 
					(
						progressEnd()
					)
					else 
					(
						TheTool.StatusLabel.Text = ""
					)
				)
				
				return OK
			)
		)
		
		return OK
	),
	--------------------------------------------------------------------------------
	
	
	--------------------------------------------------------------------------------
	-- ActivateClicked:
	--	This function is run when 'Click To Activate' node is clicked,
	--	or if class is activated
	--------------------------------------------------------------------------------
	ActivateClicked, SelThisNode,
	--------------------------------------------------------------------------------
	fn activateClicked_RsRefs ClickedNode = 
	(
		if (RsRefFuncs.databaseActive toolName:"Asset Browser" LoadAllRefs:True debugFuncSrc:"activateRsRefsClicked") do 
		(
			-- Rebuild file-tree:
			ClassActive = True
			ClassTopNode = undefined
			TheTool.FilesListCtrl_Funcs.BuildFileTree()
		)
	),
	fn activateClicked_Prefabs ClickedNode = 
	(
		-- Prefabs require Rsref system to be activated first:
		if (RsRefFuncs.databaseActive toolName:"Asset Browser" LoadAllRefs:False doP4Update:False debugFuncSrc:"activatePrefabsClicked") do 
		(
			-- Rebuild file-tree with Prefabs:
			ClassActive = True
			ClassTopNode = undefined
			TheTool.FilesListCtrl_Funcs.BuildFileTree()
			
			-- Expand nodes and scroll new ClassTopNode to top:
			SelThisNode ClassTopNode
		)
	),
	fn activateClicked_Default ClickedNode = 
	(
		ClassActive = True
		ClassTopNode = undefined
		
		-- Clear objects-list/selection:
		TheTool.SelectObjNode undefined
		TheTool.ObjListerCtrl.Items.Clear()
		
		-- Rebuild file-tree with this class now active:
		TheTool.FilesListCtrl_Funcs.BuildFileTree()
		
		-- Find and select new top file-node: (or other 'DefaultNode if found)
		SelThisNode DefaultFirstNode
		
		-- Show browse-items:
		TheTool.ObjLister_Funcs.ShowBrowseObjs()
	),
	--------------------------------------------------------------------------------
	fn Init_ActivateClicked = 
	(
		-- Set up functions to be run when this class's 'Activate' file-node is clicked:
		ActivateClicked = case This.Class of 
		(
			#rsrefs:(This.activateClicked_RsRefs)
			#prefabs:(This.activateClicked_Prefabs)
			Default:(This.activateClicked_Default)
		)
		SelThisNode = TheTool.FilesListCtrl_Funcs.SelThisNode
	),
	--------------------------------------------------------------------------------
	
	
	
	--------------------------------------------------------------------------------
	-- SetClassTopNode:
	--	Provides top file-tree node for this Class descriptor
	--------------------------------------------------------------------------------
	fn SetClassTopNode = 
	(
		if (ClassActive) and (ClassTopNode != undefined) do 
		(
			filesListCtrl.Nodes.Add ClassTopNode
			return ClassTopNode
		)
		
		local nodeData = (RsBrowse_FileItem displayName:(copy ClassDisplayName) class:This.Class classData:This)
		
		if (not ClassActive) do 
		(
			nodeData.DisplayName += " (click to activate)"
		)
		
		ClassTopNode = filesListCtrl.Nodes.Add ((ClassIdx as string) + ":" + nodeData.displayName) -- Index-prefix makes this sort in specific order
		ClassTopNode.tag = (dotNetMXSValue nodeData)
		
		-- This node is selected when class is first activated:
		DefaultFirstNode = ClassTopNode
		
		return ClassTopNode
	),
	
	
	
	--------------------------------------------------------------------------------
	-- BuildFileTree_RSrefs_PropSets:
	--	Parses PropLists file, and adds to RSrefs file-tree:
	--	(called by 'BuildFileTree_RsRefs')
	--------------------------------------------------------------------------------
	fn BuildFileTree_RSrefs_PropSets ObjItems = 
	(
		if (ObjItems.Count == 0) do return False
		
		local readFile = openFile RsRefData.PropSetsFile
		
		-- Don't generate prop-set nodes if file can't be opened:
		if (readFile == undefined) do 
		(
			format "Error reading file: %\n" RsRefData.PropSetsFile
			return False
		)
		
		StatusLabel.Text = "Loading PropSets data..."
		
		local propSetNames = #()
		local propSetObjItems = #()
		
		-- Parse data from 'readFile':
		(
			local ObjNames = for Item in ObjItems collect (toLower Item.name)
			local nestedSets = #()

			local setNum = 1
			
			while not eof readFile do 
			(
				local thisLine = readLine readFile
				
				case of 
				(
					(thisLine == ""):()		-- Ignore empty lines
					(thisLine[1] == "#"):()	-- Ignore hashed lines
					(thisLine[1] == "["):		-- Start new prop-set name
					(
						append propSetNames (filterString thisLine "[]")[1]
						append propSetObjItems #()
						append nestedSets #()
						setNum = propSetNames.count
					)
					(thisLine[1] == ":"):		-- Add nested set name to current set
					(
						append nestedSets[setNum] (toLower (substring thisLine 2 -1))
					)
					Default:						-- Add named objects to set-lists
					(
						local objNum = findItem ObjNames (toLower thisLine)
						
						if (objNum != 0) do 
						(
							append propSetObjItems[setNum] ObjItems[objNum]
						)
					)
				)
			)
			close readFile
			
			-- Make array of nested-set indexes:
			local searchSetNames = for item in propSetNames collect (toLower item)
			local nestedSetNums = for n = 1 to propSetNames.count collect #{n}
			
			for n = 1 to propSetNames.count do 
			(
				for setName in nestedSets[n] do 
				(
					setNum = findItem searchSetNames setName
					if (setNum > 1) do 
					(
						nestedSetNums[n][setNum] = true
					)
				)
			)
			
			-- Flatten out nested-sets index:
			local loopSetsAgain = true
			local subSetCount
			while loopSetsAgain do 
			(
				loopSetsAgain = false 
				
				for n = 2 to nestedSetNums.count do 
				(
					subSetCount = nestedSetNums[n].numberSet
					
					-- Add subset-bitarrays of subsets to this bitarray:
					for subSetNum = nestedSetNums[n] where (subSetNum != n) do 
					(
						nestedSetNums[n] += nestedSetNums[subSetNum]
					)
					
					-- Run loop again if changes were detected this time around:
					if (nestedSetNums[n].numberSet != subSetCount) do (loopSetsAgain = true)
				)
			)
			
			-- Combine object-lists for all nested PropSets:
			local flattenedSetObjItems = for n = 1 to nestedSetNums.count collect 
			(
				local ObjItemsList = for Item in propSetObjItems[n] collect Item
				
				for subSetNum = nestedSetNums[n] where (subSetNum != n) do 
				(
					join ObjItemsList propSetObjItems[subSetNum]
				)
				
				-- Collect uniqued combined array:
				(makeUniqueArray ObjItemsList)
			)
			propSetObjItems = flattenedSetObjItems
		)
		
		-- Generate PropSets tree:
		if (propSetNames.Count != 0) do 
		(
			local nodeData = (RsBrowse_FileItem displayName:"PropSets" class:#rsrefs subClass:#propSets classData:This)
			local topNode = ClassTopNode.nodes.add ("2:" + nodeData.displayName)
			topNode.tag = (dotNetMXSValue nodeData)
			
			for n = 1 to propSetNames.Count do 
			(
				local PropSetName = propSetNames[n]
				local objItems = propSetObjItems[n]
				
				-- Add filenode for PropSet:
				local nodeData = (RsBrowse_FileItem DisplayName:PropSetName Items:objItems class:#rsrefs subClass:#propSets classData:This)
				local fileNode = topNode.nodes.add PropSetName
				fileNode.tag = (dotNetMXSValue nodeData)
				fileNode.name = nodeData.DisplayName
			)
		)
		
		StatusLabel.Text = ""
		
		OK
	),
	
	
	--------------------------------------------------------------------------------
	-- BuildFileTree:
	--	Function for adding file-nodes for this Class
	--------------------------------------------------------------------------------
	BuildFileTree, 
	--------------------------------------------------------------------------------
	fn BuildFileTree_RsRefs = 
	(
		-- Are we currently running with a DLC project?
		local isDLCproj = gRsProject.isDLC
		
		-- Folders with these names will be auto-expanded - everything else will be collapsed:
		local expandDirs = #("props")
		local expandDirNodes = #()
		
		local doLoadData = (ClassActive) and (ClassTopNode == undefined)
		
		-- Generate 'RSrefs' node:
		SetClassTopNode()
		
		if (doLoadData) do 
		(
			-- Add RsRef file-nodes:
			-- Create top file-node for all ref-files:
			local nodeData = (RsBrowse_FileItem displayName:"Files" class:#rsrefs subClass:#files classData:This)
			local topFilesNode = ClassTopNode.nodes.add ("1:" + nodeData.displayName)
			topFilesNode.tag = (dotNetMXSValue nodeData)
			
			-- A node with this name (under the core project) will 
			--	be auto-focused if no object is currently selected:
			local defaultDir = "props"
			
			-- Create top file-node for core-project ref-files: 
			local coreProjName = "Core: " + (toUpper (RsConfigGetProjectName core:True))
			local nodeData = (RsBrowse_FileItem displayName:coreProjName class:#rsrefs subClass:#files classData:This)
			local coreRefsNode = topFilesNode.nodes.add ("2:" + nodeData.displayName) -- Prefix '2:' makes it sort behind DLC node, if present
			coreRefsNode.tag = (dotNetMXSValue nodeData)
			
			-- Get main filepath:
			local coreModelsDir = toLower (RsMakeSafeSlashes (RsConfigGetModelSourceDir core:True))
			local coreModelsDirPatt = RsMakeSafeSlashes (coreModelsDir + "/*")
			
			-- If this is a DLC project, get relevant data, and add node for its files:
			local dlcRefsNode, dlcModelsDir, dlcModelsDirPatt
			if isDLCproj do 
			(
				dlcModelsDir = toLower (RsMakeSafeSlashes (RsConfigGetModelSourceDir core:False))
				dlcModelsDirPatt = RsMakeSafeSlashes (dlcModelsDir + "/*")
				
				local dlcProjName = "DLC: " + (toUpper (RsConfigGetProjectName core:False))
				local nodeData = (RsBrowse_FileItem displayName:dlcProjName class:#rsrefs subClass:#files classData:This)
				dlcRefsNode = topFilesNode.nodes.add ("1:" + dlcProjName) -- Prefix '1:' makes this sort before Core-project ref-files node
				dlcRefsNode.tag = (dotNetMXSValue nodeData)
			)
			
			-- Collect all object-browse items:
			local allRefItems = #()
			
			-- Run through each rsref-source filename, and add them to tree as we go:
			for fileNum = 1 to RSrefData.maxfiles.count do 
			(
				-- Get list list of valid object-refs sourced from this file:
				local fileRefDefs = for refDef in RSrefData.maxfileRefDefs[fileNum] where (refDef.num != undefined) collect refDef
				
				-- Only add node for source-file if it has valid objects:
				local showFile = (fileRefDefs.count != 0)
				
				local fullFilePath, nodePath, fileRootPath, filePathNode
				local isDLCfile = False
				
				-- Strip start of filePath, and assign correct root-node.
				--	Abort if folder doesn't match model-paths!
				if showFile do 
				(
					fullFilePath = toLower (RsMakeSafeSlashes RSrefData.maxfiles[fileNum])
					
					case of 
					(
						(isDLCproj and (matchPattern fullFilePath pattern:dlcModelsDirPatt)):
						(
							nodePath = substring fullFilePath dlcModelsDirPatt.count -1
							fileRootPath = dlcModelsDir
							filePathNode = dlcRefsNode
							isDLCfile = True
						)
						(matchPattern fullFilePath pattern:coreModelsDirPatt):
						(
							nodePath = substring fullFilePath coreModelsDirPatt.count -1
							fileRootPath = coreModelsDir
							filePathNode = coreRefsNode
						)
						Default:
						(
							showFile = False
						)
					)
				)
				
				if showFile do 
				(
					-- Separate remaining path-string up into tokens:
					local pathTokens = (filterString nodePath "\//")
					
					-- Tokens are added to this string in order to name nodes (shown in tooltips)
					local dirPathString = (copy fileRootPath)
					
					for tokenNum = 1 to (pathTokens.count - 1) do 
					(
						local pathToken = pathTokens[tokenNum]
						append dirPathString (pathToken + "/")
						
						-- Get node with matching text:
						subPathNode = filePathNode.nodes.item pathToken
						
						-- Add new node if one doesn't exist here yet:
						if (subPathNode == undefined) then 
						(
							local nodeData = (RsBrowse_FileItem DisplayName:pathToken DisplayBold:False class:#rsrefs subClass:#files classData:This)
							subPathNode = filePathNode.nodes.add dirPathString
							subPathNode.tag = (dotNetMXSValue nodeData)
							subPathNode.name = nodeData.DisplayName
						)
						
						-- If this is first folder off model-root folder:
						if (tokenNum == 1) do 
						(
							-- Queue some nodes for auto-expansion later:
							if ((findItem expandDirs pathToken) != 0) do 
							(
								appendIfUnique expandDirNodes subPathNode
							)
							
							-- Make a note of the non-DLC 'props' path-node:
							if (not isDLCfile) and (pathToken == defaultDir) and (CurrentClass == #rsrefs) do 
							(
								DefaultFirstNode = subPathNode
							)
						)
						
						-- Move down to next node-level:
						filePathNode = subPathNode
					)
					
					-- We've traversed down to file's folder-node - let's add the file-node, and object-item data:
					(
						-- Add filenode for maxfile:
						local nodeData = (RsBrowse_FileItem DisplayName:(filenameFromPath fullFilePath) FilePath:fullFilePath FileNum:fileNum class:#rsrefs subClass:#files classData:This)
						local fileNode = filePathNode.nodes.add fullFilePath
						fileNode.tag = (dotNetMXSValue nodeData)
						fileNode.name = nodeData.DisplayName
						
						-- Collect a browser-data item for each refdef:
						local maxFilePaths = RSrefData.maxfiles
						local refItems = for refDef in fileRefDefs collect 
						(
							local allowScaleJitter = (not refDef.isDynamic)
							local allowTintCtrls = (refDef.PaletteCount > 1)
							RsBrowse_Item Data:refDef Class:#rsrefs ClassData:This Name:(refDef.Name) \
								ItemIdx:(TheTool.ObjItemCount += 1) FilePath:(dataPair Paths:maxFilePaths Idx:fileNum) \
								AllowScaleJitter:(allowScaleJitter) AllowTintCtrls:(allowTintCtrls)
						)
						nodeData.Items = refItems

						-- Add to object list that we'll pass to the PropSets-processor:
						join allRefItems refItems
					)
				)
			)
			
			-- Generate PropSets node:
			BuildFileTree_RSrefs_PropSets allRefItems
		)
		
		if (filesListCtrl.nodes.count == 0) then 
		(
			local errorText = stringstream ""
			format "No suitable prop-files are defined in content-tree\n" to:errorText
			format "Browser can show Prop, Interior, and ContainerLod files (or Handy Objects)\n" to:errorText
			format "Files with no suitable objects will not be listed."  to:errorText
			
			local nodeData = (RsBrowse_FileItem DisplayName:"NO FILES DEFINED" class:undefined)
			local nullFileNode = filesListCtrl.nodes.add (errorText as string)
			nullFileNode.tag = (dotNetMXSValue nodeData)

			InfoTextBox.text = replace_LF_with_CRLF (errorText as string)
		)
		else 		
		(
			-- Collapse top-level node:
			for n = 0 to (filesListCtrl.Nodes.Count - 1) do 
			(
				filesListCtrl.Nodes.Item[n].collapse()
			)
			
			-- Expand expandy-nodes:
			for node in expandDirNodes do 
			(
				node.ExpandAll()
				node.EnsureVisible()
			)
		)
		
		-- Show core-project's 'Props' node (set to 'DefaultFirstNode') at top of treeview, if found:
		TheTool.FilesListCtrl_Funcs.ScrollToNode DefaultFirstNode
		
		return ClassTopNode
	),
	fn BuildFileTree_Prefabs = 
	(
		-- Reset list of all maxfiles used by Rsrefs system - 
		--	prefabs-filenames are added after the proper-ref filenames:
		RSrefData.allMaxfiles = deepCopy RSrefData.maxfiles
		
		local doLoadData = (ClassActive) and (ClassTopNode == undefined)
		
		-- Generate 'Prefabs' node:
		SetClassTopNode()
		
		if (doLoadData) do 
		(
			-- Collect list of prefab-files:
			local prefabFiles = RSrefFuncs.getPrefabFiles()
			prefabFiles = for filename in prefabFiles collect (toLower (RsMakeSafeSlashes filename))
			
			if (prefabFiles.count != 0) do 
			(
				-- Name of folder to cut prefab-paths off at:
				local topFolder = "handy objects"
				
				for fullFilePath in prefabFiles do 
				(
					local filePathNode = ClassTopNode
					
					local dirPathString, shorterFilePath
					local findIdx = findString (toLower fullFilePath) topFolder
					
					-- Process paths to feed into tokeniser:
					if (findIdx != 0) then 
					(
						-- Strip away the models-root path:
						local startPathLength = (findIdx + topFolder.count)
						shorterFilePath = subString fullFilePath startPathLength -1
						dirPathString = subString fullFilePath 1 startPathLength
					)
					else 
					(
						-- If file wasn't under model-path, strip the whole path:
						shorterFilePath = filenameFromPath fullFilePath
						dirPathString = toLower (RsMakeSafeSlashes (getFilenamePath fullFilePath))
					)
					
					-- Separate filename up into tokens:
					local pathTokens = (filterString shorterFilePath "\//")
					
					for tokenNum = 1 to (pathTokens.count - 1) do 
					(
						local pathToken = pathTokens[tokenNum]
						append dirPathString (pathToken + "/")
						
						-- Get node with matching text:
						subPathNode = filePathNode.nodes.item pathToken
						
						-- Add new node if one doesn't exist here yet:
						if (subPathNode == undefined) do 
						(
							local nodeData = (RsBrowse_FileItem DisplayName:pathToken DisplayBold:False class:#prefabs classData:This)
							subPathNode = filePathNode.nodes.add dirPathString
							subPathNode.tag = (dotNetMXSValue nodeData)
							subPathNode.name = nodeData.DisplayName
						)
						
						filePathNode = subPathNode
					)
					
					append RSrefData.allMaxfiles fullFilePath
					local fileNum = RSrefData.allMaxfiles.count
					
					-- Create prefabs-file node, in its non-loaded state:
					local nodeData = (RsBrowse_FileItem DisplayName:(filenameFromPath fullFilePath) class:#prefabs classData:This fileNum:fileNum filePath:fullFilePath)
					local fileNode = filePathNode.nodes.add fullFilePath
					fileNode.tag = (dotNetMXSValue nodeData)
					fileNode.name = nodeData.DisplayName
				)
			)
		)
		
		return ClassTopNode
	),
	fn BuildFileTree_Vehicles = 
	(
		local doLoadData = (ClassActive) and (ClassTopNode == undefined)
		
		-- Generate 'Vehicles' node:
		SetClassTopNode()
		
		if (doLoadData) do 
		(
			StatusLabel.Text = "Processing Vehicles data..."
			
			-- Get list of vehicle-descriptors:
			-- Add node for Models:
			local vehiclesData = ::gRsCarGenData.vehicles
			if (vehiclesData != undefined) do 
			(
				local nodeData = (RsBrowse_FileItem displayName:"Models" class:#vehicles subClass:#models classData:This)
				local TopNode = ClassTopNode.nodes.add ("1:" + nodeData.displayName)
				TopNode.tag = (dotNetMXSValue nodeData)
				
				-- Collect a browser-data item for each vehicle:
				local newItems = for Item in vehiclesData.Items where (Item.Name != "") collect 
				(
					RsBrowse_Item Data:Item Class:#vehicles SubClass:#models ClassData:This Name:(Item.Name) ItemIdx:(TheTool.ObjItemCount += 1) FilePath:undefined ThumbPath:(Item.thumbPath)
				)
				TopNode.Tag.Value.Items = newItems
				
				-- Select 'Models' node by default:
				DefaultFirstNode = TopNode
			)
			
			local ModelSetsData = ::gRsCarGenData.modelSets
			if (ModelSetsData != undefined) do 
			(
				local nodeData = (RsBrowse_FileItem displayName:"ModelSets" class:#vehicles subClass:#modelsets classData:This)
				local TopNode = ClassTopNode.nodes.add ("2:" + nodeData.displayName)
				TopNode.tag = (dotNetMXSValue nodeData)
				
				-- Collect a browser-data item for each modelSet:
				local newItems = for Item in ModelSetsData.Items where (Item.Name != "") collect 
				(
					RsBrowse_Item Data:Item Class:#vehicles SubClass:#modelsets ClassData:This Name:(Item.Name) ItemIdx:(TheTool.ObjItemCount += 1) FilePath:undefined ThumbPath:undefined
				)
				TopNode.Tag.Value.Items = newItems
			)
			
			StatusLabel.Text = ""
		)
		
		return ClassTopNode
	),
	fn BuildFileTree_VFX = 
	(
		local doLoadData = (ClassActive) and (ClassTopNode == undefined)
		
		-- Generate 'VFX' node:
		SetClassTopNode()
		
		if (doLoadData) do 
		(
			StatusLabel.Text = "Processing VFX data..."
			
			-- Get list of VFX-descriptors:
			local vfxList = ::CollParts
			if (vfxList != undefined) do 
			(
				-- Collect a browser-data item for each VFX item:
				local newItems = for Item in vfxList collect 
				(
					RsBrowse_Item Data:Item Class:#vfx classData:This Name:(Item.name) ItemIdx:(TheTool.ObjItemCount += 1)
				)
				ClassTopNode.Tag.Value.Items = newItems
			)
			
			StatusLabel.Text = ""
		)
		
		return ClassTopNode
	),
	fn BuildFileTree_Spawns = 
	(
		local doLoadData = (ClassActive) and (ClassTopNode == undefined)
		
		-- Generate 'Spawns' node:
		SetClassTopNode()
		
		if (doLoadData) do 
		(
			StatusLabel.Text = "Processing SpawnPoint data..."
			
			-- Get list of descriptors:
			local spawnsList = ::RsSpawnTypesList
			if (spawnsList != undefined) do 
			(
				-- Collect a browser-data item for each VFX item:
				local newItems = for Item in spawnsList collect 
				(
					RsBrowse_Item Data:(Item) Class:#spawns classData:This Name:(Item) ItemIdx:(TheTool.ObjItemCount += 1)
				)
				ClassTopNode.Tag.Value.Items = newItems
			)
			
			StatusLabel.Text = ""
		)
		
		return ClassTopNode
	),
	fn BuildFileTree_Default = 
	(
		local doLoadData = (ClassActive) and (ClassTopNode == undefined)
		
		-- Generate top-node for undefined class...
		SetClassTopNode()
		
		if (doLoadData) do 
		(
			StatusLabel.Text = ("Processing " + ClassDisplayName + " data...")
			--
			StatusLabel.Text = ""
		)
		
		return ClassTopNode
	),
	--------------------------------------------------------------------------------
	fn Init_BuildFileTree = 
	(
		-- Set up functions used to build this class's filenodes:
		BuildFileTree = case This.Class of 
		(
			#rsrefs:(This.BuildFileTree_RsRefs)
			#prefabs:(This.BuildFileTree_Prefabs)
			#vehicles:(This.BuildFileTree_Vehicles)
			#vfx:(This.BuildFileTree_Vfx)
			#spawns:(This.BuildFileTree_Spawns)
			Default:(This.BuildFileTree_Default)
		)
	),
	--------------------------------------------------------------------------------
	
	
	---------------------------------------------------------------------------------------
	-- ItemGetDisplayName:
	--	Returns the name of an object to be shown under icons
	---------------------------------------------------------------------------------------
	ItemGetDisplayName,
	---------------------------------------------------------------------------------------
	fn ItemGetDisplayName_RsRefs Item = 
	(
		local retVal = (copy Item.Name)
		
		case of 
		(
			(Item.Data.BadRef):(retVal += " [BAD REF]")
			(Item.Data.Obsolete):(retVal += " [OBSOLETE]")
		)
		
		return retVal
	),
	fn ItemGetDisplayName_Default Item = 
	(
		return (copy Item.Name)
	),
	---------------------------------------------------------------------------------------
	fn Init_ItemGetDisplayName = 
	(
		ItemGetDisplayName = case This.Class of 
		(
			#rsrefs:ItemGetDisplayName_RsRefs
			#prefabs:ItemGetDisplayName_RsRefs
			Default:ItemGetDisplayName_Default
		)
	),
	---------------------------------------------------------------------------------------
	
	
	---------------------------------------------------------------------------------------
	-- ItemGetIconText:
	--	Returns text to be shown under object-item icons:
	---------------------------------------------------------------------------------------
	ItemGetIconText,
	---------------------------------------------------------------------------------------
	fn ItemGetIconText_RsRefs Item = 
	(
		RSrefFuncs.refDetailsString Item.Data
	),
	fn ItemGetIconText_Vehicles Item = 
	(
		local ItemData = Item.Data
		local vals = #()

		if (Item.SubClass == #models) then 
		(
			(
				local val = ItemData.Type
				local prefix = "VEHICLE_TYPE_*"
				if (matchPattern val pattern:prefix) do 
				(
					val = subString val prefix.count -1
				)
				append vals ("Type:'" + val + "'")
			)
			
			(
				local val = ItemData.Swankness
				
				-- Show swankeness as a line of characters:
				local swanks = (val[val.count] as number)
				if (swanks != undefined) do 
				(
					val = ""
					for n = 1 to swanks do 
					(
						val += "#"
					)
				)

				append vals ("Swank:" + val)
			)
			
			(
				local val = ItemData.VehicleClass
				local prefix = "VC_*"
				if (matchPattern val pattern:prefix) do 
				(
					val = subString val prefix.count -1
				)
				append vals ("Class:'" + val + "'")
			)
			
			local setCount = ItemData.ModelSets.Count
			if (setCount != 0) do 
			(
				append vals ("ModelSets:" + (setCount as string))
			)
		)
		else 
		(
			-- Icon-text for ModelSets:
			append vals ("Vehicles:" + (ItemData.Vehicles.Count as string))
		)
		
		-- Convert 'vals' to string:
		(RsStringArray vals token:"  ")
	),
	fn ItemGetIconText_Vfx Item = 
	(
		local vals = #()
		append vals ("Type:'" + Item.Data.Type + "'")
		append vals ("AssetName:'" + Item.Data.AssetName + "'")		
		return (RsStringArray vals token:"  ")
	),
	fn ItemGetIconText_Default Item = 
	(
		return ""
	),
	---------------------------------------------------------------------------------------
	fn Init_ItemGetIconText = 
	(
		ItemGetIconText = case This.Class of 
		(
			#rsrefs:ItemGetIconText_RsRefs
			#vehicles:ItemGetIconText_Vehicles
			#vfx:ItemGetIconText_Vfx
			Default:ItemGetIconText_Default
		)
	),
	---------------------------------------------------------------------------------------
	
	
	-------------------------------------------------------------------------------------------------------------
	-- AddExtraText:
	--	Adds extra text to stringstream that fills the 'InfoTextBox' when an object-item is clicked:
	-------------------------------------------------------------------------------------------------------------
	AddExtraText,
	-------------------------------------------------------------------------------------------------------------
	fn AddExtraText_RSrefs TextStream Item = 
	(
		local Data = Item.Data
		if (Data.PaletteCount != 0) do 
		(
			format "Palettes:     %" Data.PaletteCount to:TextStream
		)
		return OK
	),
	fn AddExtraText_Vehicles TextStream Item = 
	(
		case Item.SubClass of 
		(
			#models:
			(
				local ThisList = Item.Data.ModelSets
				if (ThisList.Count != 0) do 
				(
					format "ModelSets:   %" (RsStringArray ThisList token:", ") to:TextStream
				)
			)
			#modelSets:
			(
				local ThisList = for SubItem in Item.Data.Vehicles collect SubItem.Name
				if (ThisList.Count != 0) do 
				(
					format "Vehicles:   %" (RsStringArray ThisList token:", ") to:TextStream
				)
			)
		)
		return OK
	),
	fn AddExtraText_Default TextStream Item = 
	(
		return OK
	),
	-------------------------------------------------------------------------------------------------------------
	fn Init_AddExtraText = 
	(
		AddExtraText = case This.Class of 
		(
			#rsrefs:(AddExtraText_rsrefs)
			#vehicles:(AddExtraText_vehicles)
			Default:(AddExtraText_Default)
		)
	),
	-------------------------------------------------------------------------------------------------------------
	
	
	-----------------------------------------------------------------------------------------------
	-- Init:
	--	Initialise this class-descriptor, using class set by 'CreateClass'
	-----------------------------------------------------------------------------------------------
	fn Init = 
	(
		-- Set up local references to values/controls in tool rollout:
		TheTool = ::RSrefBrowserRoll
		
		FilesListCtrl = TheTool.FilesListCtrl
		ObjListerCtrl = TheTool.ObjListerCtrl
		StatusLabel = TheTool.StatusLabel
		
		-- Links to structs that haven't been defined yet:
		RsBrowse_FileItem = ::RsBrowse_FileItem
		RsBrowse_Item = ::RsBrowse_Item
		
		-- Set printable name for this class:
		ClassDisplayName = case This.Class of 
		(
			#rsrefs:"RSrefs"
			#prefabs:"Prefabs"
			#vehicles:"Vehicles"
			#vfx:"VFX"
			#spawns:"Spawns"
			Default:"[Assets]"
		)
		
		-- Sets printable string to show a class's object-type name:
		ClassObjName = case This.Class of 
		(
			#rsrefs:"RSref"
			#prefabs:"prefab mesh"
			#vehicles:"CarGen"
			#vfx:"Particle"
			#spawns:"Spawn"
			Default:"Object"
		)
		
		--------------------------------------------------------------------------------
		-- Initialise/choose class-specific functions:
		--------------------------------------------------------------------------------
		Init_GetThumbPath()
		Init_Columns()
		
		Init_ItemGetDisplayName()
		Init_ItemGetIconText()
		Init_AddExtraText()
		
		Init_ObjIsThisClass()
		Init_GetObjItemName()
		
		Init_StartCreateObj()
		Init_ReplaceObjs()
		
		Init_OpenToolKit()
		
		Init_UpdateBrowseData()
		Init_ActivateClicked()
		Init_BuildFileTree()
		
		return OK
	),
	
	-----------------------------------------------------------------------------------------------
	-- CreateClass:
	--	Create a new class-descriptor stuct instance, for a given object-class:
	-----------------------------------------------------------------------------------------------
	fn CreateClass NewClass NewClassIdx = 
	(
		-- Create new class-descriptor that'll be returned by function:
		local newClassData = RsBrowse_ClassItem Class:NewClass ClassIdx:NewClassIdx
		newClassData.Init()
		
		return newClassData
	)
)
---------------------------------------------------------------------------------
-- File/folder-descriptor
--	All file-tree nodes are tagged with this
---------------------------------------------------------------------------------
struct RsBrowse_FileItem
(
	Class, SubClass, DisplayName, DisplayBold = True,
	ClassData, 	-- Link to object-item's class-specific stuff
	
	filePath, fileNum = 0, validPrefab = undefined,
	items = #()
)
---------------------------------------------------------------------------------
-- Descriptor for object-items:
---------------------------------------------------------------------------------
struct RsBrowse_Item
(
	Class, SubClass, Name, DisplayName, 
	ClassData, 	-- Link to object-item's class-specific stuff
	FilePath, 
	ThumbPath = -1, -- Default non-loaded value for browse-item's thumbnail path
	
	ItemIdx,		-- Index of item in browser - Corresponds with 'thumbsList_imagesLoaded/imagesToLoad'
	ThumbIdx,	-- Index corresponds with 'thumbsList'
	Data, 		-- Used to hold class-specific data-references
	
	IconText,	-- Printed under icon, and as part of FullInfoText
	FullInfoText,	-- Printed as 'Extra Info' in info-pane
	
	AllowScaleJitter = False,	-- Should Scale Jitter option be available for this object item?
	AllowTintCtrls = False, 		-- Should Tint Palette Index controls be available for this item?

	---------------------------------------------------------------------------
	-- Returns ApplyToObj function for this struct's Class/Subclass:
	---------------------------------------------------------------------------		
	fn GetApplyToObj = 
	(
		return (ClassData.GetApplyToObj This)
	),
	fn ApplyToObj Obj TintIdx:0 = 
	(
		local ApplyToObjFunc = GetApplyToObj()
		ApplyToObjFunc Obj This TintIdx:TintIdx
	),
	
	---------------------------------------------------------------------------
	-- Returns path to item's thumbnail, or 'undefined' if none is set:
	---------------------------------------------------------------------------
	fn GetThumbPath ShowScaleObj:False = 
	(
		-- Find thumbnail-path for item-data, if path is currently set to default '-1':
		if (ThumbPath == -1) do 
		(
			ThumbPath = ClassData.GetThumbPath Data ShowScaleObj:ShowScaleObj
		)
		
		return thumbPath
	),
	
	-------------------------------------------------------------------
	-- Returns path to sourcefile, dereferencing filePath value:
	-------------------------------------------------------------------
	fn getFilePath = 
	(
		local retVal = filePath
		
		-- Dereference path datapairs:
		if (isKindOf filepath DataPair) do 
		(
			retVal = filepath.paths[filepath.idx]
		)
		
		return retVal
	),
	
	-------------------------------------------------------------------
	-- Returns name of object for use in object-browse pane:
	-------------------------------------------------------------------
	fn GetDisplayName = 
	(
		if (DisplayName != undefined) do return DisplayName
		
		DisplayName = (ClassData.ItemGetDisplayName This)
		return DisplayName
	),
	
	------------------------------------------------------------------------------------
	-- This text is printed under icons, and as 'Extra Info' in InfoTextBox
	------------------------------------------------------------------------------------
	fn GetIconText = 
	(
		-- Return string if it's already defined:
		if (IconText != undefined) do return IconText
		
		IconText = (ClassData.ItemGetIconText This)
		return IconText
	),
	
	--------------------------------------------------------------------------
	-- This text is printed in 'InfoTextBox' when an item is clicked:
	--------------------------------------------------------------------------
	fn getFullInfo = 
	(
		-- Return string if it's already defined:
		if (FullInfoText != undefined) do return FullInfoText
		
		local textStream = stringStream ""			
		format "Name:          %\n" Name to:textStream
		
		-- Add source-path to info-string, if valid:
		local sourcePath = getFilePath()
		if (isKindOf sourcePath String) do 
		(
			format "Sourcefile:   %\n" (RsMakeBackSlashes sourcePath) to:textStream
		)
		
		-- Generate and add IconText as 'Extra Info':
		if (GetIconText() != "") do 
		(
			-- Use 'trimRight' to remove extra linebreaks:
			format "Extra Info:   %\n" (trimRight IconText) to:textStream
		)
		
		-- Add class-specific bits of info:
		ClassData.AddExtraText TextStream This
		
		FullInfoText = (textStream as string)
		
		return FullInfoText
	),
	
	-------------------------------------------------------------------------
	-- Returns row-data to be shown for this item in list-view mode:
	-------------------------------------------------------------------------
	fn GetColumnData = 
	(
		if (ClassData == undefined) do return #() 
		
		local ColumnList = (ClassData.GetColumnData This)
		
		-- Convert various datatypes to display nicely in columns:
		ColumnList = for Item in ColumnList collect 
		(
			case of 
			(
				(Item == true):("Yes")
				(Item == false):("No")
				(isKindOf Item Number):
				(
					-- Add spaces to numbers, to allow them to sort alphabetically:
					local spaces = ""
					local numText = (Item as String)
					for n = 1 to (3 - numText.Count) do 
					(
						spaces += " "
					)
					spaces + numText
				)
				(isKindOf Item Array):
				(
					-- Collect names if array is list of structs/objects:
					if (isProperty Item[1] #name) do 
					(
						Item = for SubItem in Item collect SubItem.Name
					)
					
					RsStringArray Item
				)
				Default:(Item as String)
			)
		)
		
		return ColumnList
	),
	
	--------------------------------------------------------------------
	-- Creates an instance of the object described
	--------------------------------------------------------------------
	fn StartCreateObj = 
	(
		ClassData.StartCreateObj This
	),
	
	--------------------------------------------------------------------
	-- Set selected objects to the object described
	--------------------------------------------------------------------
	fn ReplaceSelObjs = 
	(
		local ObjIsThisClass = ClassData.ObjIsThisClass
		local SelObjs = for obj in getCurrentSelection() where (ObjIsThisClass obj) collect obj
		
		ClassData.ReplaceObjs SelObjs This
	),
	
	--------------------------------------------------------------------
	-- Select scene-objects using this described object
	--------------------------------------------------------------------
	fn selectObjs = 
	(
		undo "select objects using item" on 
		(
			local ObjIsThisClass = ClassData.ObjIsThisClass
			local GetObjItemName = ClassData.GetObjItemName
			
			local selObjs = for Obj in Objects where (ObjIsThisClass Obj) collect obj
			local selObjs = for Obj in selObjs where (matchPattern (GetObjItemName Obj SubClass:This.SubClass) pattern:This.Name) collect Obj
			
			clearSelection()
			select selObjs
		)
	)
)
-----------------------------------------------------------------------------


-----------------------------------------------------------------------------
-- Main RsRef Browser rollout
-----------------------------------------------------------------------------
rollout RSrefBrowserRoll "Asset Browser" width:935
(
	-- Browser's current object-class name and descriptor:
	local CurrentClass = undefined
	local CurrentClassData = undefined
	
	-- Browse-Class names:
	local classNames = #(#rsrefs, #prefabs, #vehicles, #vfx, #spawns)
	local ClassDataList = #() -- This will be a list of class-descriptors corresponding with 'classNames'
	
	---------------------------------------------------------------------------------------------
	-- Returns ClassData appropriate for supplied object's class:
	---------------------------------------------------------------------------------------------
	fn GetObjClassData Obj = 
	(
		local retVal = undefined
		
		for ThisClassData in ClassDataList while (retVal == undefined) do 
		(
			if (ThisClassData.ObjIsThisClass Obj) do 
			(
				retVal = ThisClassData
			)
		)
		
		return retVal
	)
	---------------------------------------------------------------------------------------------
	-- Returns True if object is browser-compatible:
	---------------------------------------------------------------------------------------------
	fn ObjHasClass obj = ((GetObjClassData obj) != undefined)
	
	-- This is the object-data for the currently-selected item:
	local selObjItem
	
	-- Used to set ItemIdx values:
	local objItemCount = 0
	
	-- Default/current thumbs/list mode:
	local viewThumbGrid = true
	
	-- Values used by placement-jitter options:
	local scaleJitterAmt = 0.1
	
	-- Minimum rollout-size - Y value is set automatically by 'initCtrlPositions'
	local minRollSize = [492, 0]
	
	-- Do initial control-positioning:
	local doCtrlPosInit = true
	
	-- Dimensions of thumbnail shown when reference-name is clicked on:
	local viewThumbnailSize = [640,480] * 0.3
	local thumbnail_blank
	local btnHeight = 19

	-- Show *_jaxx thumbnails (showing scale-objects) when found?
	local useScaleThumbs = false
	
	-- Are we showing bad refs, etc?
	local showBadItems = False

	-- DotNet values: --
	local textFont, textFontMini, textFontBold, dingFont
	
	local DNknownColour = dotNetClass "system.Drawing.KnownColor"
	local DNcolour = dotNetClass "System.Drawing.Color"
	
	local selColour = DNcolour.fromKnownColor DNknownColour.MenuHighlight
	
	local textCol = (colorMan.getColor #windowText) * 255
	local windowCol = (colorMan.getColor #window) * 255
	local notLoadedCol = if (windowCol[1] < 128) then (windowCol * 1.5) else (windowCol * 0.85)
	local formCol = (colorMan.getColor #background) * 255
	
	local formColour = DNcolour.FromArgb formCol[1] formCol[2] formCol[3]
	local textColour = DNcolour.FromArgb textCol[1] textCol[2] textCol[3]
	local iconBackColour = DNcolour.FromArgb windowCol[1] windowCol[2] windowCol[3]
	local notLoadedColour =DNcolour.FromArgb notLoadedCol[1] notLoadedCol[2] notLoadedCol[3]

	local listBackColour = iconBackColour -- DNcolour.white
	
	local textBrush = dotNetObject "System.Drawing.SolidBrush" textColour
	local whiteBrush = dotNetObject "System.Drawing.SolidBrush" DNcolour.white
	local disabledBrush = dotNetObject "System.Drawing.SolidBrush" DNcolour.gray
	local selectBrush = dotNetObject "System.Drawing.SolidBrush" selColour
	local notLoadedBrush = dotNetObject "System.Drawing.SolidBrush" notLoadedColour
	
	local gridPen = dotNetObject "System.Drawing.Pen" DNcolour.Whitesmoke 1
	-- End of DotNet values: --
	
	local fileSelectNodes = #()
	
	-----------------------------------
	-- CONTROLS START HERE --
	-----------------------------------
	
	----------------
	-- BANNER
	----------------
	dotNetControl RsBannerPanel "Panel" pos:[0,0] height:32 width:RSrefBrowserRoll.width
	local bannerStruct = makeRsBanner dn_Panel:RsBannerPanel versionNum:3.13 versionName:"Furtive Attention" wiki:"RSref#RSref_Browser" filename:(getThisScriptFilename())
	
	-------------------------------------------
	-- FILE/OBJECT BROWSE-PANES
	-------------------------------------------
	dotNetControl MainPanelCtrl "Panel" align:#left pos:[4,RsBannerPanel.height + 4] visible:True
	local FilesListCtrl = dotNetObject "TreeView"
	local ObjListerCtrl = dotNetObject "ListView"
	local StatusLabel = dotNetObject "Label"
	local InfoTextBox = dotNetObject "MaxCustomControls.MaxTextBox"
	local ListStyleBtnPanel = dotNetObject "Panel"
	local SplitTableVertCtrl = dotNetObject "SplitContainer"
	local SplitTableHorizCtrl = dotNetObject "SplitContainer"
	local ObjListerTable = dotNetObject "TableLayoutPanel"
	
	----------------------------------------
	-- Object thumbnail/controls box:
	----------------------------------------
	local halfThumbWidth = viewThumbnailSize.x / 2
	local iconFilename = colorMan.getIconFolder() + "/Maintoolbar_16i.bmp"
	local iconBmp = openbitmap iconFilename
	local iconCount = iconBmp.width / 16
	
	groupbox objBox "Selected:" width:(viewThumbnailSize.x + 10) pos:[8,-5] visible:false
	button showThumbBmp "" width:viewThumbnailSize.x height:viewThumbnailSize.y offset:[0,-20] align:#left visible:false
		tooltip:"Click to show full-size image"
	checkBox showScaleChk "Show scale-object thumbs" offset:[0,-2] checked:useScaleThumbs visible:false
		tooltip:"Show thumbnails that include scale-objects, where available"
	
	local createBtnWidth = viewThumbnailSize.x - (2 * btnHeight)
	button createObjBtn "Place Object" width:createBtnWidth height:btnHeight align:#left offset:[0,-1] enabled:false visible:false
		tooltip:"Create instance of currently-selected item"

	checkButton jitterRotBtn "R" pos:(createObjBtn.pos + [createBtnWidth, 0]) width:btnHeight height:btnHeight visible:false
		images:#(iconFilename, undefined, iconCount, 23, 23, 24, 24, true)
		tooltip:"Randomly rotate placed\nobjects around Z-axis"
	checkButton jitterScaleBtn "S" pos:(createObjBtn.pos + [createBtnWidth + btnHeight, 0]) width:btnHeight height:btnHeight visible:false
		images:#(iconFilename, undefined, iconCount, 25, 25, 26, 26, true)
		tooltip:"Randomly scale placed objects\n(right-click to change scale-jitter amount)"
	
	spinner tintSpn "Tint Palette Num:" range:[0,31,0] type:#integer width:50 offset:[39,-4] align:#left across:2 tooltip:"Set Tint palette-index" visible:false enabled:False
	checkButton rndTintBtn "RND" width:30 height:16 tooltip:"Create with random Tint palette-index" pos:(tintSpn.pos + [14,0]) visible:false enabled:False
		
	button setObjRefsBtn "Apply item to selected objects" width:viewThumbnailSize.x  height:btnHeight align:#left enabled:false offset:[0,-1] visible:false
		tooltip:"Set the selected objects to use the selected Object Item"

	-- These controls are enabled/disabled if a ref is selected/deselected:
	local createCtrls = #(createObjBtn, jitterRotBtn, jitterScaleBtn, setObjRefsBtn)
	
	pickButton refPicker "Pick from scene" width:viewThumbnailSize.x height:btnHeight offset:[0,-5] align:#left visible:false enabled:False filter:ObjHasClass
		tooltip:"Pick an RSref object from the scene, then show it in object-list"
		
	button openToolkitBtn "Open Toolkit" width:viewThumbnailSize.x height:btnHeight align:#left offset:[0,-1] visible:false enabled:False
		tooltip:"Open Toolkit"
	
	-- These controls are all in the top-right object-placer group:
	local ObjCtrls = join #(objBox, showThumbBmp, showScaleChk, tintSpn, rndTintBtn, refPicker, openToolkitBtn) createCtrls
	
	-- These controls are only enabled when a CurrentClassData is not undefined:
	local ClassCtrls = #(refPicker, openToolkitBtn)

	------------------------------------
	-- 'Object Filters' controls:
	------------------------------------
	groupbox filterBox "Object Filters:" width:objBox.width pos:[6,0] visible:false
	editText nameFilterTxt "Name:" text:"*" width:(viewThumbnailSize.x - 4) offset:[0,-17] visible:false Enabled:False
		tooltip:"Show only objects with this string in their names.\nAccepts wildcards: *,?"
	editText tagsFilterTxt "Tags:" text:"" width:(viewThumbnailSize.x - 8) offset:[4,-2] visible:false Enabled:False
		tooltip:"Show objects with these comma-seperated tags"
	
	radiobuttons searchFilesBtns "Search for files:" align:#left labels:#("All", "Selected") default:2 offset:[0,0] visible:false Enabled:False
		tooltip:"Run these filters on all or selected files"
	checkbox showBadRefsBtn "[Show bad/hidden refs]" visible:false offset:[0,2] checked:showBadItems Enabled:False
		tooltip:"Show RSrefs that have been defined in IDE-files, but can't be found in the relevant Maxfiles"
	label propTypeLbl "Item Attribs:" align:#left visible:false Enabled:False
	dotnetcontrol FilterListCtrl "Combobox" width:(viewThumbnailSize.x - 64) height:20 pos:(propTypeLbl.pos + [62,-2])
	button selectFilteredObjsBtn "Select listed objects" visible:false width:viewThumbnailSize.x height:btnHeight align:#left offset:[-2,0] Enabled:False
		tooltip:"Select all objects in scene that use the listed refs"
	
	-- Array used to position filter-box controls:
	local filterCtrls = #(filterBox, nameFilterTxt, tagsFilterTxt, searchFilesBtns, showBadRefsBtn, propTypeLbl, FilterListCtrl, selectFilteredObjsBtn)
	
	-- Management-functions/values for FilesList and ObjLister controls:
	local FilesListCtrl_Funcs, ObjLister_Funcs
	
	-- Turns off all text-filters
	fn ResetFilters = 
	(
		NameFilterTxt.text = "*"
		TagsFilterTxt.text = ""
	)
	
	-- Find the furthest-down control in array 'ctrls'
	fn lowestCtrl ctrls = 
	(
		local lowCtrl
		local lowY = 0
		
		for ctrl in ctrls where lowY < ctrl.pos.y do 
		(
			lowCtrl = ctrl
			lowY = ctrl.pos.y
		)
		
		lowCtrl
	)
	
	-- Set up initial control/rollout bits:
	fn initCtrlPositions = 
	(
		objBox.height = (lowestCtrl ObjCtrls).pos.y - objBox.pos.y + btnHeight + 6
		filterBox.height = (lowestCtrl filterCtrls).pos.y - filterBox.pos.y + btnHeight + 6
		
		-- Set minimum y-size based on size of controls:
		minRollSize.y = objBox.height + filterBox.height + RsBannerPanel.height + 4
		
		-- Set rollout-height to minimum:
		RSrefBrowserRoll.height = minRollSize.y
	)
	
	----------------------------------------------------------
	-- Move and scale controls to fit the main rollout:--
	----------------------------------------------------------
	fn arrangeControls = 
	(
		if doCtrlPosInit do 
		(
			doCtrlPosInit = false
			initCtrlPositions()
		)
		
		rollSize = [RSrefBrowserRoll.width, RSrefBrowserRoll.height]
		
		RsBannerPanel.width = rollSize.X
		
		local objBoxPosChange = [rollSize.x - objBox.width - 4, MainPanelCtrl.Pos.Y - 4] - objBox.pos
		for ctrl in ObjCtrls do 
		(
			ctrl.pos += objBoxPosChange
		)
		
		local filterBoxPosChange = [objBox.pos.x, rollSize.y - filterBox.height - 4] - filterBox.pos
		for ctrl in filterCtrls do 
		(
			ctrl.pos += filterBoxPosChange
		)
		
		MainPanelCtrl.Width = rollSize.X - filterBox.width - 12
		MainPanelCtrl.Height = rollSize.Y - MainPanelCtrl.Pos.Y - 4
			
		RSrefBrowserRoll.controls.visible = true
	)
	
	on RSrefBrowserRoll resized newSize do
	(
		-- Don't allow window to be smaller than minRollSize
		if (newSize.x < minRollSize.x) do (RSrefBrowserRoll.width = minRollSize.x)
		if (newSize.y < minRollSize.y) do (RSrefBrowserRoll.height = minRollSize.y)
	
		-- Rearrange the controls to fit the new window-size
		arrangeControls()
	)
	
	----------------------------------------------------------------
	-- Return thumbnail-path for currently-selected item
	--	(returns undefined if none)
	----------------------------------------------------------------
	fn getSelItemThumbPath = 
	(
		local thumbPath = undefined
		
		if (selObjItem != undefined) do 
		(
			thumbPath = SelObjItem.GetThumbPath ShowScaleObj:ShowScaleChk.Checked
		)
		
		return thumbPath
	)
	
	----------------------------------------------------------------
	-- Show full-size thumbnail-image in a separate window:
	----------------------------------------------------------------
	fn zoomSelThumb = 
	(
		local thumbPath = getSelItemThumbPath()
		
		if (thumbPath != undefined) do 
		(
			if not ::RSrefShowImageRoll.open do  
			(
				createDialog ::RSrefShowImageRoll
			)
		)
		
		::RSrefShowImageRoll.loadImage thumbPath
	)

	--------------------------------------------------------------------
	-- Show appropriate thumbnail-image in 'Selected:' box:
	--------------------------------------------------------------------
	fn showThumb = 
	(
		local setBitmap = thumbnail_blank
		
		if (selObjItem != undefined) do 
		(			
			local thumbPath = getSelItemThumbPath()

			if (thumbPath != undefined) and (doesFileExist thumbPath) do 
			(
				local thumbBmp = openBitmap thumbPath

				if (thumbBmp != undefined) do 
				(
					local thumbTex = bitmapTexture bitmap:thumbBmp
					setBitmap = renderMap thumbTex size:viewThumbnailSize filter:true
				)
			)
		)
		
		showThumbBmp.images = #(setBitmap,undefined,1,1,1,1,1)
		
		-- Update zoomed-thumb window:
		if ::RSrefShowImageRoll.open do zoomSelThumb()
		
		return OK
	)

	----------------------------------------------------------------------------------
	-- Update controls to show info for selected object-item 
	----------------------------------------------------------------------------------
	local jitterScaleBtnWas = jitterScaleBtn.checked
	fn UpdateCtrlsForObjItem = 
	(
		local setLblText = "[No Item Selected]"
		local setInfoText = ""
		
		if (ObjListerCtrl.selectedItems.count != 0) then 
		(
			local SelObjNode = ObjListerCtrl.SelectedItems.item[0]
			
			-- Set create-controls as active if there is an object-item selection:
			RSrefBrowserRoll.createCtrls.enabled = true
			
			-- Don't enable these controls for Prefabs:
			if (CurrentClass == #prefabs) do 
			(
				setObjRefsBtn.Enabled = False
				refPicker.Enabled = False
			)
			
			-- Set tool's 'selObjItem' value:
			selObjItem = selObjNode.Tag.Value
			
			-- Set text above thumbnail-box to active object's name:
			setLblText = (selObjItem.Name + ":")
			
			-- Set object's info-text bits:
			setInfoText = selObjItem.getFullInfo()
			
			-- Set up tint-palette controls:
			(
				rndTintBtn.enabled = selObjItem.AllowTintCtrls
				tintSpn.enabled = selObjItem.AllowTintCtrls and (not rndTintBtn.checked)
				tintSpn.value = 0
			)
			
			-- Only allow scale-jittering for items with 'AllowScaleJitter' flag:
			--	(remembers earlier value when re-enabling)
			if jitterScaleBtn.enabled do (jitterScaleBtnWas = jitterScaleBtn.checked)
			local allowJitterScale = selObjItem.AllowScaleJitter
			local jitterScaleEnable = allowJitterScale and not jitterScaleBtn.enabled

			jitterScaleBtn.enabled = allowJitterScale
			
			case of 
			(
				(jitterScaleEnable):
				(
					jitterScaleBtn.checked = jitterScaleBtnWas
					jitterScaleBtn.enabled = true
				)
				(not allowJitterScale):
				(
					jitterScaleBtn.checked = false
				)
			)
		)
		else 
		(
			-- Disable creation-controls if no object-item is selected:
			createCtrls.enabled = false
		)
		
		-- Update controls to show collected data:
		InfoTextBox.Text = (replace_LF_with_CRLF setInfoText)
		objBox.text = setLblText
		showThumb()
		
		return OK
	)
	
	
	-- Selects objects in scene that appear on the object-list:
	fn selectFilteredObjs = 
	(
		clearSelection()
		
		-- Collect list of RsRef-descriptors shown in object-pane:
		local rolloutRefList = for n = 0 to (ObjListerCtrl.Items.Count - 1) collect (ObjListerCtrl.Items.Item[n].Tag.Value)
		rolloutRefList = for item in rolloutRefList where (isKindOf item RSrefDef) collect item
		
		local selObjs = for obj in objects where isRSref obj and ((findItem rolloutRefList obj.refDef) != 0) collect obj
		select selObjs
	)
	
	----------------------------------------------------------------
	-- Run tasks associated with selecting an object-node:
	----------------------------------------------------------------
	fn SelectObjNode thisNode = 
	(
		local objItem = undefined
		
		if (thisNode == undefined) then 
		(
			ObjListerCtrl.selectedItems.Clear()
		)
		else 
		(
			if not thisNode.Selected do thisNode.Selected = true
			objItem = thisNode.Tag.Value
			thisNode.ensureVisible()
		)
		
		-- Set 'SelObjItem' to selected node's data:
		RSrefBrowserRoll.SelObjItem = objItem
		
		-- Show data for selObjItem:
		RSrefBrowserRoll.UpdateCtrlsForObjItem()
	)
	
	---------------------------------------------------------------------------------------------
	-- Set tool's 'CurrentClass' values, and set appropriate control names/enableds:
	--	Returns 'True' if process activates new class
	---------------------------------------------------------------------------------------------
	fn SetCurrentClass NewClass = 
	(
		-- Return-value lets calling function know that this function caused classdata to be activated:
		local ClassWasActivated = False
		
		if (NewClass != CurrentClass) do 
		(
			format "Browsing Object Class: %\n" NewClass
			
			CurrentClass = undefined
			CurrentClassData = undefined
			classDisplayName = "Asset"
			
			-- Clear filters-list
			--	(Otherwise existing selection will be applied to incompatible data on class-activation)
			RsBrowse_ClassItem.ClearFiltersList FilterListCtrl
			
			-- Get class-descriptor for selected class-name:
			local classIdx = (findItem ClassNames NewClass)
			if (classIdx != 0) do 
			(
				CurrentClass = NewClass
				CurrentClassData = ClassDataList[classIdx]
				
				-- Activate class:
				if (not CurrentClassData.ClassActive) do 
				(
					CurrentClassData.ActivateClicked undefined
					ClassWasActivated = CurrentClassData.ClassActive
				)
				
				if CurrentClassData.ClassActive then 
				(
					ClassDisplayName = CurrentClassData.ClassDisplayName
				)
				else 
				(
					-- If class-activation failed, put the browser into its default no-class mode:
					CurrentClass = undefined
					CurrentClassData = undefined
					FileSelectNodes = #()
				)
			)
			
			RSrefBrowserRoll.Title = (classDisplayName + " Browser")
			searchFilesBtns.text = ("Search " + classDisplayName + " files:")
			
			local isRefClass = (NewClass == #rsrefs)
			local isPrefabClass = (NewClass == #prefabs)
			local isRefBasedClass = (isRefClass or isPrefabClass)
			searchFilesBtns.Enabled = (isRefBasedClass)
			showBadRefsBtn.Enabled = (isRefClass)
			
			-- These controls are disabled if no object-class is currently active:
			local classIsActive = (currentClassData != undefined)
			nameFilterTxt.Enabled = classIsActive
			tagsFilterTxt.Enabled = classIsActive
			ClassCtrls.Enabled = classIsActive
			
			-- Don't allow picker/replacer controls for Prefabs mode:
			if (isPrefabClass) do 
			(
				setObjRefsBtn.Enabled = False
				refPicker.Enabled = False
			)
			
			-- Update 'Item Attribs' dropdown:
			if (classIsActive) do 
			(
				CurrentClassData.SetupFiltersList FilterListCtrl
			)
			PropTypeLbl.Enabled = FilterListCtrl.Enabled = (FilterListCtrl.Items.Count > 1)
			
			-- Set up 'Open Toolkit' button:
			(
				local HasToolkitFunc = ((currentClassData != undefined) and (currentClassData.OpenToolkit != undefined))
				openToolkitBtn.Enabled = HasToolkitFunc
				local ToolkitText = if HasToolkitFunc then (currentClassData.ClassDisplayName + " ") else ""
				openToolkitBtn.Text = ("Open " + ToolkitText + "Toolkit")
			)
		)
		
		return ClassWasActivated
	)
	
	---------------------------------------------------------------------------------------------
	-- Selects browser-item with a given name, for a given Class
	---------------------------------------------------------------------------------------------
	fn PickNamedItem ObjName Class:CurrentClass SubClass: = 
	(
		if (ObjName == undefined) do return False
		
		local dontMatchSubClass = (not isKindOf SubClass Name)
		
		-- Change browser's CurrentClass, if different:
		SetCurrentClass Class
		
		-- Abort if class-change failed: 
		--	(can happen if rsrefobject was selected, but use decided not to activate database)
		if (CurrentClass == undefined) do return False
		
		-- Reset text-filters:
		ResetFilters()
		
		-- Clear file-selection:
		FileSelectNodes = #()
		
		-- Get list of all filenodes for this class:
		local FileNodeList = FilesListCtrl_Funcs.GetFileNodeList node:CurrentClassData.ClassTopNode
		
		-- We'll fall back to viewing this node's items if no fully-matching object was found:
		local DefaultFileNode = undefined
		
		-- Search all filenodes for item with matching name:
		local SelFileNode = undefined
		for ThisNode in FileNodeList while (SelFileNode == undefined) do 
		(
			local fileNodeTag = ThisNode.Tag.Value
			
			-- Only check filenodes with matching SubClass, if SubClass is specified:
			if (dontMatchSubClass) or (fileNodeTag.SubClass == SubClass) do 
			(
				if (DefaultFileNode == undefined) do 
				(
					DefaultFileNode = ThisNode
				)
				
				for ObjItem in fileNodeTag.Items while (SelFileNode == undefined) do 
				(
					if (matchPattern ObjItem.Name pattern:ObjName) do 
					(
						SelFileNode = ThisNode
					)
				)
			)
		)
		
		-- Scroll to and select 'SelFileNode' (or 'DefaultFileNode', or class's top node)
		if (SelFileNode == undefined) do (SelFileNode = DefaultFileNode)
		if (SelFileNode == undefined) do (SelFileNode = CurrentClassData.ClassTopNode)
		FileSelectNodes = #(SelFileNode)
		SelFileNode.EnsureVisible()
		FilesListCtrl_Funcs.ScrollFileTreeLeft()
		
		-- List object-nodes for selected file, with current filter-settings:
		ObjLister_Funcs.ShowBrowseObjs()
		
		local SelObjNode = undefined
		
		-- Search listed nodes for requested item:
		if (SelFileNode != undefined) do 
		(
			local ObjItemNodes = ObjListerCtrl.Items
			
			for n = 0 to (ObjItemNodes.Count  - 1) while (SelObjNode == undefined) do 
			(
				local ThisObjNode = ObjItemNodes.Item[n]
				local ThisObjData = ThisObjNode.Tag.Value

				if (matchPattern ThisObjData.Name pattern:ObjName) do 
				(
					SelObjNode = ThisObjNode
				)
			)
		)

		-- Select node (or unselect, if it is undefined)
		SelectObjNode SelObjNode
		
		-- Redraw list-controls:
		MainPanelCtrl.Refresh()
		
		return True
	)
	
	---------------------------------------------------------------------------------------------
	-- Selects browser-item for a given object 'Obj':
	--	('Obj' can also be in form 'DataPair Class: ObjName:')
	---------------------------------------------------------------------------------------------
	fn PickItemFromObj Obj = 
	(
		-- Find appropriate class-data for given object:
		local ObjClassData = GetObjClassData Obj
		
		if (ObjClassData == undefined) do return False
		
		-- Get item-name from object:
		local ObjSubClass = undefined
		local ObjName = ObjClassData.GetObjItemName Obj SubClass:&ObjSubClass
		
		PickNamedItem ObjName Class:ObjClassData.Class SubClass:ObjSubClass
	)
	
	-- If the scene's object-selection contains only one flavour of object, select that in the browser
	fn PickItemFromSelected = 
	(
		local SelObjs = getCurrentSelection()
		
		if (SelObjs.count == 0) do return False
		
		local ObjClasses = #()
		local ObjNames = #()
		local ObjSubClasses = #()
		local SingleSel = True
		
		for Obj in SelObjs while SingleSel do 
		(
			-- Find appropriate class-data for given object:
			local ObjClassData = (GetObjClassData Obj)
			local ObjName = undefined
			local ObjSubClass = undefined
			
			if (ObjClassData == undefined) then 
			(
				-- Don't do browser-pick if object has unknown class:
				SingleSel = False
			)
			else 
			(
				-- Get item-name from object:
				ObjName = ObjClassData.GetObjItemName Obj SubClass:&ObjSubClass
				
				appendIfUnique ObjClasses ObjClassData
				appendIfUnique ObjNames ObjName
				appendIfUnique ObjSubClasses ObjSubClass
				
				SingleSel = (ObjClasses.Count == 1) and (ObjNames.Count == 1)
			)
		)
		
		-- Only do selection if only one flavour of object is selected:
		--	(this include multiple-selection of, say, the same prop)
		if (SingleSel) then 
		(
			local ObjClassData = ObjClasses[1]
			local ObjName = ObjNames[1]
			local ObjSubClass = ObjSubClasses[1]
			
			-- Tick the Show Bad Refs button if selected RSref object has a bad ref
			if (ObjClassData.Class == #rsrefs) do 
			(
				local RefDef = SelObjs[1].RefDef
				
				if (RefDef != undefined) and (RefDef.badRef or RefDef.obsolete) do 
				(
					showBadItems = True
					showBadRefsBtn.checked  = showBadItems
				)
			)
			
			local RetVal = PickNamedItem ObjName Class:ObjClassData.Class SubClass:ObjSubClass
			
			return RetVal
		)
		else 
		(
			return False
		)
	)
	
	--------------------------------------------------------------------------------
	-- Set the tags-filter control's text:
	--------------------------------------------------------------------------------
	fn setTagsFilter tags = 
	(		
		tagsFilterTxt.text = RsStringArray tags token:", "
		ObjLister_Funcs.ShowBrowseObjs()
	)
	
	
	-- Applies scale/rotation jittering to a given transform matrix:
	--	(called by objects when they're being created)
	fn jitterTransform ThisXform = 
	(
		if (not RSrefBrowserRoll.open) do return ThisXform
		
		-- Randomise Z-rotation:
		if (jitterRotBtn.checked) do 
		(
			preRotate ThisXform (eulerangles 0 0 (random 0.0 360.0))
		)
		
		-- Apply scale-jitter:
		if (jitterScaleBtn.checked) do 
		(
			local rndScale = random (1 - scaleJitterAmt) (1 + scaleJitterAmt)
			preScale ThisXform [rndScale, rndScale, rndScale]
		)
		
		return ThisXform
	)
	
	---------------------------------------------------------------------------------------------
	-- Start creation-tool for selected object-item:
	---------------------------------------------------------------------------------------------
	fn StartCreateObj = 
	(
		if (SelObjItem != undefined) do 
		(
			SelObjItem.StartCreateObj()
		)
	)
	---------------------------------------------------------------------------------------------
	-- Function called by objects once they've been created by 'StartCreateObj'
	---------------------------------------------------------------------------------------------
	fn SetupNewObj Obj nodeXform: = 
	(
		if (SelObjItem != undefined) and (isValidNode Obj) and (SelObjItem.ClassData.ObjIsThisClass Obj midCreate:True) then 
		(
			-- Jitter transform:
			if (nodeXform == unsupplied) do 
			(
				nodeXform = Obj.Transform
			)
			jitterTransform nodeXform
			
			-- Edit new object's values:
			local TintIdx = if (RndTintBtn.Checked) then -1 else TintSpn.Value
			SelObjItem.ApplyToObj Obj TintIdx:TintIdx
			
			return True
		)
		else 
		(
			return False 
		)
	)
	---------------------------------------------------------------------------------------------
	-- Sets selected compatible scene-objects to use the browsed item:
	---------------------------------------------------------------------------------------------
	fn ReplaceSelObjs = 
	(
		if (selObjItem != undefined) do 
		(
			selObjItem.ReplaceSelObjs()
		)
	)
	---------------------------------------------------------------------------------------------
	-- Shows given filename in explorer:
	---------------------------------------------------------------------------------------------
	fn showInExplorer filename = 
	(
		local filePath = RsMakeBackSlashes filename
		if (filePath[filePath.count] != "\\") then  
		(
			filePath = "/select," + filePath
		)
		print filePath
		
		shellLaunch "explorer.exe" filePath
	)
	fn openMaxfile filename = 
	(
		if checkForSave() do (loadMaxFile filename)
	)
	
	----------------------------------------------------------------------------------
	-- Functions for managing the file-tree pane
	--	(Struct is instanced to 'FilesListCtrl_Funcs')
	----------------------------------------------------------------------------------
	struct FilesListCtrl_Funcs_Def
	(
		------------------------------------------------------------------
		-- Returns flat list of filenodes:
		------------------------------------------------------------------	
		fn GetFileNodeList node: _outList:#() = 
		(
			if (node == unsupplied) then 
			(
				node = FilesListCtrl
			)
			else 
			(
				append _outList node
			)
			
			for n = 0 to (node.Nodes.Count - 1) do 
			(
				local childNode = node.Nodes.Item[n]
				GetFileNodeList node:childNode _outList:_outList
			)
			
			return _outList
		),
		
		------------------------------------------------------------------
		-- Clears data from filenode tags:
		------------------------------------------------------------------
		fn ClearFileNodes = 
		(
			-- Clear node-data:
			FileSelectNodes.count = 0
			FilesListCtrl.nodes.clear()
			
			-- Reset object-nodes count:
			ObjItemCount = 0
			
			return OK
		),
		
		--------------------------------------------------
		-- Sends command to scroll treeview to left:
		--------------------------------------------------
		fn ScrollFileTreeLeft = 
		(
			local WM_HSCROLL = 0x114
			local SB_LEFT = 6
			Windows.SendMessage filesListCtrl.Handle WM_HSCROLL SB_LEFT 0
		),
		
		---------------------------------------------------------
		-- Find bottommost non-contracted file-node:
		---------------------------------------------------------
		fn FindBottomFileNode = 
		(
			local bottomNode = FilesListCtrl
			local keepLooking = True
			while keepLooking do 
			(
				keepLooking = False
				local nodeChildCount = bottomNode.nodes.count 
				
				if (nodeChildCount != 0) and ((bottomNode == filesListCtrl) or bottomNode.IsExpanded) do 
				(
					bottomNode = bottomNode.Nodes.Item[nodeChildCount - 1]
					keepLooking = True
				)
			)
			
			return bottomNode
		),
		
		-------------------------------------------------------------------
		-- Scroll file-tree so that 'thisNode' is at top of view:
		-------------------------------------------------------------------
		fn ScrollToNode thisNode = 
		(
			if (thisNode != undefined) and (thisNode != thisNode.TreeView.TopNode) do 
			(
				-- Expand out the node's children:
				thisNode.EnsureVisible()
				
				-- Find the bottommost visible node in list:
				local bottomNode = FindBottomFileNode()
				
				-- Scroll down to bottommost node then scroll back up, to put specified node at top:
				bottomNode.EnsureVisible()
				thisNode.EnsureVisible()
			)
			
			-- Scroll file-tree window over to left, as 'EnsureVisible' may have moved it to the right:
			ScrollFileTreeLeft()
			
			return OK
		),
		
		--------------------------------------------------------------------------------
		-- Selects and scrolls to a given file-node;
		--------------------------------------------------------------------------------
		fn SelThisNode ThisNode = 
		(
			if (ThisNode != undefined) do 
			(
				-- Make note of current top visible node:
				local currTopNode = FilesListCtrl.TopNode
				
				FileSelectNodes = #(ThisNode)
				ThisNode.ExpandAll()
				
				-- Revert scroll-position:
				ScrollToNode currTopNode
				
				-- Scroll to selected node if it's now off-screen:
				if (not ThisNode.IsVisible) do 
				(
					ScrollToNode ThisNode
				)
			)
			
			return OK
		),
		
		--------------------------------------------------------------------------------------------------------------
		-- Fills out the Files pane, building a node-tree
		-- 	files with no valid object-references are not displayed
		--------------------------------------------------------------------------------------------------------------
		fn BuildFileTree = 
		(
			SetWaitCursor()
			
			-- Clear file-nodes and associated data:
			ObjLister_Funcs.ReloadThumbs()
			ClearFileNodes()
			gc light:true
			(dotnetClass "System.GC").Collect()
			
			-- Update prop thumbnails etc for active systems, if it's not been done for them this session:
			for ThisClass in ClassDataList do 
			(
				ThisClass.updateBrowseData()
			)
			
			-- Add filenodes for all browse-classes:
			for thisClass in ClassDataList do 
			(
				ThisClass.BuildFileTree()
			)
			
			MainPanelCtrl.Refresh()
			
			SetArrowCursor()
			
			return OK
		),
		
		-------------------------------------
		-- Files-pane post-select event: 
		-------------------------------------
		fn ev_FilesListCtrl_afterSelect Sender Args = 
		(
			-- Clear tree-selection, we're using a seperate system for this:
			local selRect = Sender.SelectedNode.bounds
			Sender.SelectedNode = undefined
			Sender.Invalidate selRect
		),
		-------------------------------
		-- Files-pane click-event: 
		-------------------------------
		ExpandCollapseHappened = False,
		StopPlusMinusClick = False,
		fn ev_FilesListCtrl_mouseDown Sender Args = 
		(
			-- Reset these flags:
			FilesListCtrl_Funcs.ExpandCollapseHappened = False
			FilesListCtrl_Funcs.StopPlusMinusClick = False
			
			-- Find clicked node:
			local clickItem = Sender.HitTest Args.X Args.Y
			local clickNode = clickItem.Node
			
			-- Make note of current top visible node, so that we can revert scroll later:
			local currTopNode = Sender.TopNode
			
			-- Abort if nothing was clicked:
			if (clickNode == undefined) do 
			(
				return False
			)
			
			local clickNodeData = clickNode.Tag.Value
			
			-- Set currentClass to match click node's class, if class is different:
			if (clickNodeData.Class != CurrentClass) do 
			(
				-- Collapse all file-tree branches:
				for ThisClass in ClassDataList where (ThisClass.ClassTopNode != undefined) do 
				(
					ThisClass.ClassTopNode.Collapse()
				)
				
				-- Activates class if needed:
				local activatedClass = SetCurrentClass clickNodeData.Class
				
				-- Don't process any further if click activated new class:
				if (activatedClass) do return False
				
				-- Clear any existing file/object-selection...
				fileSelectNodes = #()
				Sender.invalidate()
				ObjLister_Funcs.ShowBrowseObjs()
				SelectObjNode undefined
			)
			
			-- Was this a rightclick?
			local rightClick = Args.Button.Equals Args.Button.Right

			if rightClick then 
			(
				if ((findItem fileSelectNodes clickNode) == 0) do 
				(
					fileSelectNodes = #(clickNode)
					Sender.Invalidate()
				)
				
				rcmenu RSmenu_browserFileList
				(
					fn maxfileSelected = ((fileSelectNodes.count == 1) and (fileSelectNodes[1].Tag.Value.FilePath != undefined))
					fn filesAreSelected = (fileSelectNodes.count != 0)
					
					menuItem openMaxfileItm "Open Selected Maxfile" filter:maxfileSelected
					menuItem showInExplorerItm "Show in Explorer" filter:maxfileSelected
					separator onefileSelectedSep filter:maxfileSelected
					menuItem selectFileObjsItm "Select instance-objects using selected files" filter:filesAreSelected
					separator filesSelectedSep filter:filesAreSelected
					menuItem getLatestItm "Get updated RSref files from Perforce"
					subMenu "Force-get all RSref files"
					(
						menuItem forceGetLatestItm "Get"
					)
					
					on showInExplorerItm picked do 
					(
						local FileNode = fileSelectNodes[1]
						showInExplorer FileNode.Tag.Value.FilePath
					)
					
					on openMaxfileItm picked do 
					(
						local FileNode = fileSelectNodes[1]
						openMaxfile FileNode.Tag.Value.FilePath
					)
					
					on selectFileObjsItm picked do 
					(
						local undoText = "select objects using sourcefile"
						
						-- Expand out directory-nodes if selected - add all children to list:
						local nodeNum = 0
						while (nodeNum < fileSelectNodes.count) do 
						(
							nodeNum += 1
							
							local thisNode = fileSelectNodes[nodeNum]
							for n = 1 to thisNode.Nodes.Count do 
							(
								append fileSelectNodes thisNode.Nodes.Item[n - 1]
							)
						)
						
						-- Filter out non-RsRef-file nodes:
						local selFileDataList = for item in fileSelectNodes collect item.Tag.Value
						selFileDataList = for item in selFileDataList where (item.fileNum != 0) and (item.class == #rsrefs) collect item
						
						if (selFileDataList.count != 1) do (append undoText "s")
						
						undo undoText on 
						(
							-- Make bitarray of RsRef-sourcefile ids that are to be selected for:
							local selFileNums = (for item in selFileDataList collect item.fileNum) as bitarray
							
							-- Make list of RsRef objects from matching files:
							local matchingObjs = for obj in objects where (isRSref obj) and (obj.refDef != undefined) and selFileNums[obj.refDef.maxfileNum] collect obj
							
							clearSelection()
							select matchingObjs
						)
					)
					
					on getLatestItm picked do 
					(
						RSrefFuncs.P4update()
					)
					
					on forceGetLatestItm picked do 
					(
						RSrefFuncs.P4update forceGet:true
					)
				)
				popUpMenu RSmenu_browserFileList
			)
			else 
			(
				local ctrlPressed = ((dotNetClass "control").modifierKeys.equals (dotNetClass "keys").control)
				
				-- Don't clear node-selection if ctrl is clicked:
				if not ctrlPressed do 
				(
					fileSelectNodes = #()
				)

				if (clickNode != undefined) do 
				(
					if (clickNode.Nodes.Count == 0) then 
					(
						local clickNodeData = clickNode.Tag.Value
						
						-- Only allow selection of leaf file-nodes with filepaths, or containing sub-items:
						if (clickNodeData.FilePath != undefined) or (clickNodeData.Items.Count != 0) do 
						(
							local findNum = findItem fileSelectNodes clickNode

							if (findNum == 0) then 
							(
								append fileSelectNodes clickNode
							)
							else 
							(
								if ctrlPressed do 
								(
									-- If Ctrl is pressed, and item is already selected, then unselect it:
									deleteItem fileSelectNodes findNum
								)
							)
						)
					)
					else
					(
						-- Toggle expansion of nodes when they're clicked:
						if clickNode.IsExpanded then 
						(
							clickNode.collapse()
						)
						else 
						(
							clickNode.expandAll()
						)
					)
				)
				
				Sender.Invalidate()
				
				ObjLister_Funcs.ShowBrowseObjs()
				local newText = "" as stringstream
				for item in fileSelectNodes do 
				(
					format "%\n" (RsMakeBackSlashes item.text) to:newText
					
					-- Warn about invalid prefab-files:
					if (item.Tag.Value.ValidPrefab == False) do 
					(
						format " * Maxfile has no/out-of-date object-list node.  Resave file to fix this.\n" to:newText
					)
				)
				InfoTextBox.text = replace_LF_with_CRLF (newText as string)
			)
			
			-- Revert scroll-position:
			FilesListCtrl_Funcs.ScrollToNode currTopNode
			
			-- If a PlusMinus was clicked, flag the next collapse/expand event - we've already handled that:
			if (clickItem.Location.Equals clickItem.Location.PlusMinus) do 
			(
				FilesListCtrl_Funcs.StopPlusMinusClick = True
			)
			
			return OK
		),
		----------------------------------------------------------------------------------------------------------------------
		-- This event makes sure that all 'ev_FilesListCtrl_mouseDown' overrides clicking on PlusMinus boxes:
		----------------------------------------------------------------------------------------------------------------------
		fn ev_FilesListCtrl_BeforeExpColl Sender Args = 
		(
			if FilesListCtrl_Funcs.StopPlusMinusClick then 
			(
				-- Cancel action if 'stopPlusMinusClick' has been set
				Args.Cancel = True
				FilesListCtrl_Funcs.StopPlusMinusClick = False
			)
			else 
			(
				-- Set flag to show that an expand/collapse has happened:
				FilesListCtrl_Funcs.ExpandCollapseHappened = True
			)
		),
		-----------------------------------
		-- Files-pane node-draw event: 
		-----------------------------------
		fn ev_FilesListCtrl_drawNode Sender Args = 
		(
			local drawNode = Args.Node
			
			-- Don't draw if node-bounds haven't been defined yet:
			if (drawNode.bounds.width != 0) and (drawNode.Tag != undefined) do 
			(
				local nodeData = drawNode.Tag.Value
				
				local drawBrush = if (nodeData.ValidPrefab != False) then textBrush else disabledBrush
				local useText = nodeData.DisplayName
				local useFont = if nodeData.DisplayBold then textFontBold else textFont
				
				-- Draw selection-box for leaf-nodes:
				if (Args.Node.Nodes.Count == 0) do 
				(
					local findNum = findItem fileSelectNodes drawNode
					
					if ((findNum) != 0) do 
					(
						local stringSize = Args.Graphics.MeasureString useText useFont
						local selectRect = dotNetObject "System.Drawing.Rectangle" drawNode.bounds.x drawNode.bounds.y (stringSize.width + 2) (stringSize.height + 2)

						Args.Graphics.FillRectangle selectBrush selectRect
					)
				)
				
				Args.Graphics.DrawString useText useFont drawBrush drawNode.bounds.x drawNode.bounds.y
			)
		),
		
		-----------------------------------------------------------------------------------------------------------------
		-- Initialise this struct and the 'FileTreeCtrl' file-lister pane
		-----------------------------------------------------------------------------------------------------------------
		fn InitFileTree = 
		(
			FilesListCtrl.sorted = True
			FilesListCtrl.backColor = iconBackColour
			FilesListCtrl.DrawMode = FilesListCtrl.DrawMode.OwnerDrawText
			
			dotNet.setLifetimeControl FilesListCtrl #dotnet
			dotNet.addEventHandler FilesListCtrl "afterSelect" ev_FilesListCtrl_afterSelect
			dotNet.addEventHandler FilesListCtrl "mouseDown" ev_FilesListCtrl_mouseDown
			dotNet.addEventHandler FilesListCtrl "drawNode" ev_FilesListCtrl_drawNode
			dotNet.addEventHandler FilesListCtrl "BeforeExpand" ev_FilesListCtrl_BeforeExpColl
			dotNet.addEventHandler FilesListCtrl "BeforeCollapse" ev_FilesListCtrl_BeforeExpColl
			
			return OK
		)
	)
	
	----------------------------------------------------------------------------------
	-- Functions for managing the object-browser pane
	--	(Struct is instanced to 'ObjLister_Funcs')
	----------------------------------------------------------------------------------
	struct ObjLister_Funcs_Def
	(
		-- Stores pointer to running thumbnail-loading thread:
		ImageLoaderThread,
		
		-- Values used by the thumbGrid rollout
		ThumbGrid_ThumbSize = [640,480] * 0.3,					-- Size of thumbnails on thumbnail-grid

		-- This is used to define the size of the invisible image that sets the area of the listView icons:
		ThumbGrid_ItemSize = ThumbGrid_ThumbSize + [-24,12],
		
		-- Size of selection-rectangle:
		ThumbGrid_SelSize = ThumbGrid_ThumbSize + [20,55],
		
		ThumbsList,									-- Initialised later as a dotNet 'ImageList'
		ThumbsList_ImagesLoaded = #{},	-- Bitarray of itemIdxes with loaded thumbs
		ThumbsList_ImagesToLoad = #{},	-- itemIdxes that have been queued for thumb-loading
		ThumbsList_ItemsToDraw = #(),		-- Listview items requiring redraw, indexed by their 'itemIdx'
		
		ThumbDrawOffset,
		
		------------------------------------------------------------------------
		-- Swap ObjListerCtrl between list/thumbnails modes:
		------------------------------------------------------------------------
		fn SetThumbsMode NewThumbsMode = 
		(
			viewThumbGrid = NewThumbsMode
			
			ObjListerCtrl.beginUpdate()
			
			if viewThumbGrid then 
			(
				ObjListerCtrl.ownerDraw = true
				ObjListerCtrl.backColor = iconBackColour
				ObjListerCtrl.view = (dotNetClass "System.Windows.Forms.View").LargeIcon
			)
			else 
			(
				ObjListerCtrl.ownerDraw = true
				ObjListerCtrl.backColor = listBackColour
				ObjListerCtrl.view = (dotNetClass "System.Windows.Forms.View").Details
			)
			
			local listItem
			for n = 0 to (ObjListerCtrl.Items.Count - 1) do 
			(
				listItem = ObjListerCtrl.Items.Item[n]
				listItem.backColor = ObjListerCtrl.backColor
				
				-- Scroll object-view window to show selected item:
				if listItem.selected do 
				(
					listItem.EnsureVisible()
				)
			)
			
			ObjListerCtrl.endUpdate()
		),

		------------------------------------------------------------------------
		-- Function run by image-loader thread when active:
		------------------------------------------------------------------------
		fn ImageLoaderFunc Sender Args = 
		(
			--format ">>> STARTING IMAGE-LOADER\n"
			
			-- Keep references to this specific rollout, just in case it gets redefined during process:
			local TheTool = RSrefBrowserRoll
			local ObjListerCtrl = TheTool.ObjListerCtrl
			local StatusLabel = TheTool.StatusLabel
			local isCurrentRoll = True

			local ObjLister_Funcs = TheTool.ObjLister_Funcs
			local ThumbsList = ObjLister_Funcs.ThumbsList
			local ThumbsList_ImagesLoaded = ObjLister_Funcs.ThumbsList_ImagesLoaded
			local ThumbsList_ImagesToLoad = ObjLister_Funcs.ThumbsList_ImagesToLoad
			local ThumbsList_ItemsToDraw = ObjLister_Funcs.ThumbsList_ItemsToDraw
			
			-- dotNet-function aliases:
			local ioFileOpen = (dotnetclass "System.IO.File").open
			local ioFileOpenMode = (dotNetClass "System.IO.FileMode").open
			local ioFileAccessRead = (dotNetClass "System.IO.FileAccess").read
			
			-- Loop until no images are waiting to be served.
			--	This will notice if further images were added during a previous loop.
			while (isCurrentRoll) and (not Sender.CancellationPending) and (thumbsList_imagesToLoad.numberSet != 0) do 
			(
				--format ":::IMAGE-LOADER LOOP:::\n"
				
				-- Loop through requested-indexes list until all have been served:
				for imgNum = 1 to thumbsList_imagesToLoad.count where thumbsList_imagesToLoad[imgNum] while isCurrentRoll do 
				(
					StatusLabel.Text = "Loading thumbnails: " + (thumbsList_imagesToLoad as string)
					
					-- Only bother loading for items that are currently visible:
					local iconItem = ThumbsList_ItemsToDraw[imgNum]
					ThumbsList_ItemsToDraw[imgNum] = undefined
					
					-- Is this thread still running from the currently-defined version of 'RSrefBrowserRoll'?
					isCurrentRoll = ((TheTool == RSrefBrowserRoll) and TheTool.Open)
					
					if (isCurrentRoll) and (not Sender.CancellationPending) and (iconItem != undefined) and (iconItem.index != -1) do 
					(
						-- Protect process from causing exceptions while running when view is changed or window is closed:
						try 
						(
							local isVisible = iconItem.bounds.intersectsWith ObjListerCtrl.bounds
							
							-- Only process item if icon is on-screen:
							if isVisible do 
							(
								local ObjItem = IconItem.Tag.Value
								local BmpPath = ObjItem.GetThumbPath ShowScaleObj:ShowScaleChk.Checked
								
								if (not Sender.CancellationPending) and (BmpPath != undefined) then 
								(
									-- Load bitmap and add to ImageList 'thumbsList'
									--	(This automatically resizes them to thumbGrid_thumbSize)
									local BmpStream = ioFileOpen BmpPath IoFileOpenMode IoFileAccessRead
									ThumbsList.Images.Add (dotNetObject "System.Drawing.Bitmap" BmpStream)
									BmpStream.Close()
									
									objItem.ThumbIdx = thumbsList.Images.Count - 1
								)
								else 
								(
									objItem.ThumbIdx = 0
								)

								ThumbsList_imagesLoaded[imgNum] = True
								
								-- Redraw the icon, if it's still visible:
								if (iconItem.index < ObjListerCtrl.items.count) and (iconItem.index != -1) do 
								(
									ObjListerCtrl.invalidate iconItem.bounds
								)
							)
						)
						catch 
						(
							isCurrentRoll = False
							
							-- Print out exception:
							Format "\n"
							--Stack()
							Format "%\n\n" (GetCurrentException())
						)
					)
					
					-- Scratch this index off the to-load list:
					ThumbsList_ImagesToLoad[imgNum] = False
				)
			)
			
			ThumbsList_ImagesToLoad.Count = 0
			StatusLabel.text = ""
			
			--format "<<< ENDING IMAGE-LOADER\n"
		),
		------------------------------------------------------------------------
		-- Starts up and run a file-loading thread, if required:
		------------------------------------------------------------------------
		fn DoImageLoad = 
		(
			if (ThumbsList_ImagesToLoad.numberSet != 0) do 
			(
				-- Initialise an image-loader thread:
				if (imageLoaderThread == undefined) do 
				(
					ImageLoaderThread = dotnetobject "CSharpUtilities.SynchronizingBackgroundWorker"
					ImageLoaderThread.workerSupportsCancellation = true
					dotNet.addEventHandler ImageLoaderThread "DoWork" ImageLoaderFunc
				)
				
				-- Start up the image-loader thread:
				if not ImageLoaderThread.isBusy do 
				(
					ImageLoaderThread.RunWorkerAsync()
				)
			)
		),
		------------------------------------------------------------------------
		-- Stops image-loader thread if it's running:
		------------------------------------------------------------------------
		fn StopImageLoader = 
		(
			if (ImageLoaderThread != undefined) and (ImageLoaderThread.IsBusy) do 
			(
				ImageLoaderThread.CancelAsync()
			)
			ImageLoaderThread = undefined
		),
		
		------------------------------------------------------------------------
		-- Clear thumbnail data:
		------------------------------------------------------------------------
		fn ClearThumbsList = 
		(
			-- Clear 'thumbsList' and garbage-collect to be sure it's all gone:
			if (ThumbsList != undefined) do 
			(
				ThumbsList.Images.Clear()
			)
			
			-- Clear thumb-indexes from file-tree's object-items:
			fn ClearNodeThumbIdxs ThisFunc ThisNode = 
			(
				for n = 0 to (ThisNode.Nodes.Count - 1) do 
				(
					local ChildNode = ThisNode.Nodes.Item[n]
					
					if (ChildNode.Tag != undefined) do 
					(
						local ObjItems = ChildNode.Tag.Value.Items
						ObjItems.ThumbIdx = undefined
						ObjItems.ThumbPath = -1
					)
					
					-- Pass function to itself to allow for recursion in this context:
					ThisFunc ThisFunc ChildNode
				)
			)
			ClearNodeThumbIdxs ClearNodeThumbIdxs FilesListCtrl
			
			-- Reset loaded-thumbnails bitarrays:
			ThumbsList_ImagesLoaded.Count = 0
			ThumbsList_ImagesToLoad.Count = 0
			ThumbsList_ItemsToDraw.Count = 0
			
			return OK
		),
		
		------------------------------------------------------------------
		-- Causes all thumbnails to be re-loaded
		--	(called whenever a different thumbnail-type is chosen)
		------------------------------------------------------------------
		fn ReloadThumbs = 
		(
			-- Clear thumbs-list, leaving just the missing-image thumb:
			local missingImgThumb = ThumbsList.Images.Item[0]
			ClearThumbsList()
			ThumbsList.Images.Add missingImgThumb

			MainPanelCtrl.Refresh()
			showThumb()
		),
		
		----------------------------------------------------------------------------------
		-- Set up object-list columns for the currently-shown object-class:
		----------------------------------------------------------------------------------
		fn SetObjListColumns usedColNums:#{} = 
		(
			ObjListerCtrl.Columns.Clear()
			
			if (ObjListerCtrl.Items.Count != 0) do 
			(
				ObjListerCtrl.Columns.Add "Name" 200
				
				local firstNode = ObjListerCtrl.Items.Item[0]
				local colTitles = firstNode.Tag.Value.ClassData.ColumnTitles
				
				for ColNum = 1 to ColTitles.Count do 
				(
					-- Give unused columns zero width:
					local ColItem = ColTitles[ColNum]
					local ColWidth = if usedColNums[ColNum] then ColItem.Width else 0
					
					ObjListerCtrl.Columns.Add ColItem.Name ColWidth
				)
			)
		),
		
		---------------------------------------------------------------------------
		-- Function for filling out the Object References list-pane, 
		--	based on the file-selection and selected filters:
		---------------------------------------------------------------------------
		fn ShowBrowseObjs = 
		(
			MainPanelCtrl.Refresh()
			
			-- Reset thumbnail to-load lists:
			ThumbsList_ImagesToLoad.Count = 0
			ThumbsList_ItemsToDraw.Count = 0
			
			-- Clear item-selection, and remove old items from ListView:
			ObjListerCtrl.selectedItems.clear()
			ObjListerCtrl.Items.clear()
			
			-- Clean up 'fileSelectNodes' array - don't include nodes that don't/can't contain object-items:
			FileSelectNodes = for ThisNode in FileSelectNodes collect 
			(
				local NodeData = ThisNode.Tag.Value
				if (NodeData.FilePath != undefined) or (NodeData.Items.Count != 0) then ThisNode else DontCollect
			)
			
			-- If any filenodes are now selected, turn off option to list for All Files (if it's currently active)
			if (SearchFilesBtns.State == 1) and (FileSelectNodes.Count != 0) do 
			(
				(SearchFilesBtns.State = 2)
			)
			
			-- Stop here if no object-class is currently active:
			if (CurrentClassData == undefined) do return OK
			
			-- Show objects from all file-nodes if 'All ' file-search option is chosen:
			local considerAllFiles = (searchFilesBtns.State == 1)
			
			StatusLabel.Text = "Generating Object List..."
			
			-- List of filters that will be applied to objects:
			local ObjFiltersList = #()
			
			-- Attributes-filter can lock search to a specific subclass:
			local FilterSubclass = undefined
			local doAttribsFilter = False
			
			local UserFilterActive = False
			
			----------------------------------------------------------
			-- Add Bad/Obsolete Refs filter:
			----------------------------------------------------------
			if (not ShowBadItems) and (CurrentClass == #rsrefs) do 
			(
				fn BadItemsFilter ItemsList Args = 
				(
					return (for Item in ItemsList where (Item.Data.isBrowsable and not (Item.Data.badRef or Item.Data.obsolete)) collect Item)
				)
				
				-- Collect bad-items filter:
				append ObjFiltersList (dataPair Filter:BadItemsFilter Args:undefined)
			)
			----------------------------------------------------------
			-- Add attribute-filter:
			----------------------------------------------------------
			(
				local AttribFilterNum = FilterListCtrl.SelectedIndex -- (index-0 is always 'All")
				
				if (AttribFilterNum > 0) do 
				(
					doAttribsFilter = True
					UserFilterActive = True
					
					-- Get attribute-filters list from dropdown-control's tag-value:
					local AttribFiltersList = FilterListCtrl.Tag.Value
					local ThisFilterData = AttribFiltersList[AttribFilterNum]
					
					-- Get filter's subclass, if specified:
					FilterSubclass = ThisFilterData.SubClass
					
					fn ObjAttribFilter ItemsList Args = 
					(
						local ThisFilter = Args.Filter
						local ThisFilterArgs = Args.Args
						return (for Item in ItemsList where (ThisFilter Item.Data Args:ThisFilterArgs) collect Item)
					)
					
					-- Collect attribute-filter:
					append ObjFiltersList (dataPair Filter:ObjAttribFilter Args:ThisFilterData)
				)
			)
			----------------------------------------------------------
			-- Add text-filter:
			----------------------------------------------------------
			(
				local NameFilterText = (trimLeft (trimRight NameFilterTxt.text))
				
				if ((NameFilterText != "*") and (NameFilterText != "")) do 
				(
					UserFilterActive = True
					
					fn ObjNameFilter ItemsList NameFilterText = 
					(
						local SearchPattern = "*" + NameFilterText + "*"
						return (for Item in ItemsList where (matchPattern Item.Name pattern:SearchPattern) collect Item)
					)
					
					-- Collect name-filter:
					append ObjFiltersList (dataPair Filter:ObjNameFilter Args:NameFilterText)
				)
			)
			----------------------------------------------------------
			-- Add tags-filter: 
			--	(currently only available for rsrefs)
			----------------------------------------------------------
			if (CurrentClass == #rsrefs) do 
			(
				local TagFilterTokens = for Token in (filterString TagsFilterTxt.text ", ") collect (toLower (trimLeft (trimRight Token)))
				
				if (TagFilterTokens.Count != 0) do 
				(
					UserFilterActive = True
					
					fn ObjTagsFilter ItemsList TagFilterTokens = 
					(
						-- Get list of items using these tags:
						local TagRefs = #()			
						for Tag in TagFilterTokens do 
						(
							local TagNum = findItem RsRefData.Tags Tag
							
							if (tagNum != 0) do 
							(
								join TagRefs RsRefData.TagRefs[tagNum]
							)
						)
						
						return (for Item in ItemsList where (findItem TagRefs Item.Data != 0) collect Item)
					)
					
					-- Collect tag-filter:
					append ObjFiltersList (dataPair Filter:ObjTagsFilter Args:TagFilterTokens)
				)
			)
			
			-- List of filenodes that'll be considered for showing objects:
			local filesNodesToUse = #()
			
			-- Show objects from all files if no file is selected, but a filter has been set:
			if (ObjFiltersList.Count != 0) and ((UserFilterActive) and (fileSelectNodes.count == 0)) do 
			(
				considerAllFiles = True
			)
			
			if (considerAllFiles) then 
			(
				-- Collect all file-nodes under the top-node for current object-class:
				local topNode = undefined
				
				if (CurrentClassData != undefined) do 
				(
					topNode = CurrentClassData.ClassTopNode
				)
				
				-- Don't bother processing files if matching node wasn't found:
				if (topNode != undefined) do 
				(
					local searchNodes = if (topNode.Nodes.Count == 0) then #() else 
					(
						for n = 0 to (topNode.nodes.count - 1) collect 
						(
							local ThisNode = topNode.nodes.item[n]
							local NodeSubClass = ThisNode.Tag.Value.SubClass
							
							if (doAttribsFilter and (NodeSubClass == FilterSubclass)) or (NodeSubClass == undefined) or (NodeSubClass == #files) then ThisNode else DontCollect
						)						
					)
					
					-- Traverse through topNode's subnodes, collecting objects from nodes that have them:
					local nodeNum = 0
					local checkNode
					while (nodeNum < searchNodes.count) do 
					(
						nodeNum += 1
						checkNode = searchNodes[nodeNum]
						
						if (checkNode.nodes.count == 0) then 
						(
							append filesNodesToUse checkNode
						)
						else 
						(
							for subNodeNum = 0 to (checkNode.nodes.count - 1) do 
							(
								append searchNodes checkNode.nodes.item[subNodeNum]
							)
						)
					)
				)
			)
			else 
			(
				-- List selected file-nodes:
				FilesNodesToUse = FileSelectNodes
			)
			
			-- Load required data for requested filenodes, if they haven't been processed yet:
			CurrentClassData.LoadFileData FilesNodesToUse
			
			-- Build object-items list from selected filenames' items-list:
			--	(this list will be whittled down by filters)
			local showItemsList = #()
			for fileNode in filesNodesToUse do 
			(
				-- Add file's objects to list of objects to be shown:
				local fileData = fileNode.Tag.Value
				join showItemsList fileData.Items
			)
			
			-- Apply collected filters to object-items list:
			for Item in ObjFiltersList do 
			(
				ShowItemsList = (Item.Filter ShowItemsList Item.Args)
			)
			
			-- Dont show non-placeable info-refdefs if showing objects from all source-files:
			if (considerAllFiles) and ((CurrentClass == #rsrefs) or (CurrentClass == #prefabs)) do 
			(
				showItemsList = for item in showItemsList where (item.Data.isPlaceable) collect item
			)
			
			-- Prepare list for update:
			ObjListerCtrl.beginUpdate()

			-- Temporarily remove listsorter from ObjListerCtrl:
			local sortCol = 0
			if (ObjListerCtrl.listViewItemSorter != undefined) do 
			(
				sortCol = ObjListerCtrl.listViewItemSorter.column
				ObjListerCtrl.listViewItemSorter = undefined
			)
			
			-- We'll make columns zero-width if they don't contain any text:
			local usedColNums = #{}
			
			-- Add filtered items to ListView:
			for n = 1 to showItemsList.count do 
			(
				local objItem = showItemsList[n]
				local objData = showItemsList[n].Data
				
				-------------------------------------------------------------------
				-- Add a new ListViewItem to object-lister control:
				-------------------------------------------------------------------
				local newListItem = ObjListerCtrl.Items.Add (objItem.GetDisplayName())
				newListItem.name = objItem.Name
				newListItem.tag = dotNetMXSValue objItem
				
				-- Add tooltip to ListViewItem: (also used as part of text in 'InfoTextBox' control)
				newListItem.tooltipText = objItem.getFullInfo()
				
				-- Add list-view column-data for this object:
				local refColumnData = objItem.GetColumnData()
				for ColNum = 1 to refColumnData.count do 
				(
					local ColText = refColumnData[ColNum]
					newListItem.SubItems.Add ColText
					
					if (not usedColNums[ColNum]) do 
					(
						usedColNums[ColNum] = (ColText != "")
					)
				)
			)
			
			-- Set up columns based on objects shown:
			SetObjListColumns usedColNums:usedColNums
			
			ObjListerCtrl.listViewItemSorter = RS_ListViewItemComparer()
			ObjListerCtrl.listViewItemSorter.column = sortCol
			ObjListerCtrl.sort()
			
			ObjListerCtrl.endUpdate()
			MainPanelCtrl.Refresh()
			
			StatusLabel.Text = ""
		),
		
		---------------------------------------------------------------------------
		-- Called when user right-clicks an object reference:
		---------------------------------------------------------------------------
		fn ObjNodeRightclicked = 
		(
			if (SelObjItem != undefined) do 
			(
				rcmenu RSmenu_browserObjList
				(
					fn notPrefabs = (selObjItem.Class != #prefabs)
					fn showThumbItem = ((not ::RSrefShowImageRoll.open) and (getSelItemThumbPath() != undefined))
					fn showTagsItem = (selObjItem.Class == #rsrefs) and (selObjItem.Data.tags.count != 0)
					fn hasSourceFile = (selObjItem.filePath != undefined)
					
					menuItem CreateObjsItm "Create object"
					menuItem ReplaceObjsItm "Set selected objects to this" filter:notPrefabs
					
					separator sepA filter:showTagsItem
					menuItem showSameTagsItm "Show items with same tags" filter:showTagsItem
					
					separator sepB filter:hasSourceFile
					menuItem openMaxfileItm "Open source Maxfile" filter:hasSourceFile
					menuItem showInExplorerItm "Show Maxfile in Explorer" filter:hasSourceFile
					
					separator sepC filter:showThumbItem filter:showThumbItem
					menuItem showBigThumbItm "View full-size thumbnail" filter:showThumbItem
					
					separator sepD filter:notPrefabs
					menuItem selectObjsItm "Select objects using this" filter:notPrefabs

					on CreateObjsItm picked do 
					(
						StartCreateObj()
					)
					on ReplaceObjsItm picked do 
					(
						ReplaceSelObjs()
					)
					on showSameTagsItm picked do 
					(
						setTagsFilter selObjItem.Data.Tags
					)
					on openMaxfileItm picked do 
					(
						local refDef = selObjItem.Data
						local objName = refDef.Name
						
						if refDef.isFragment do 
						(
							objName = (objName + "_frag_")
						)
						
						openMaxfile (RefDef.GetMaxFilename())
						
						local objNode = getNodeByName objName
						
						if (objNode != undefined) do 
						(
							objNode.isHidden = False
							objNode.isFrozen = False
							select objNode
							max tool zoomextents
						)
					)
					on showInExplorerItm picked do 
					(
						showInExplorer (selObjItem.Data.GetMaxFilename())
					)
					on showBigThumbItm picked do 
					(
						zoomSelThumb()
					)
					on selectObjsItm picked do 
					(
						if (selObjItem != undefined) do 
						(
							selObjItem.selectObjs()
						)
					)
					
					------------------------------------------------------------------------------
					-- Set-up menu-item names to match currently-selected item:
					------------------------------------------------------------------------------
					on RSmenu_browserObjList open do 
					(
						if (selObjItem == undefined) do return False
						
						local itemName = selObjItem.Name
						local classObjName = (selObjItem.ClassData.ClassObjName)
						
						CreateObjsItm.text = ("Create " + classObjName + " object '" + itemName + "'")
						ReplaceObjsItm.text = ("Set selected " + classObjName + "s to '" + itemName + "'" )
						selectObjsItm.text = ("Select '" + itemName + "' " + classObjName + "s")
					)
				)
				
				popUpMenu RSmenu_browserObjList
			)
		),
		
		------------------------------------------
		-- Object browse-pane click-events: 
		------------------------------------------
		fn ev_ObjListerCtrl_columnClick Sender Args = 
		(
			local sorter = Sender.ListViewItemSorter
			
			local currCol = sorter.Column
			local newCol = Args.Column
			
			if (currCol != newCol) then
			(
				-- Change sorting-column:
				sorter.Column = newCol
				sorter.Reversed = false
			)
			else
			(
				-- Toggle Reverse sort:
				sorter.Reversed = (not sorter.Reversed)
			)

			Sender.Invalidate true
			Sender.Sort()
		),
		fn ev_ObjListerCtrl_mouseDown Sender Args = 
		(
			local clickedItem = (Sender.HitTest (dotNetObject "System.Drawing.Point" Args.X Args.Y)).Item

			local rightClick = Args.Button.Equals Args.Button.Right
				
			if (clickedItem != undefined) then 
			(
				local ItemData = clickedItem.tag.value
				
				if (ItemData != undefined) do 
				(
					-- on rightclick:
					if rightClick then 
					(
						RSrefBrowserRoll.SelectObjNode clickedItem
						RSrefBrowserRoll.ObjLister_Funcs.ObjNodeRightclicked()
					)
					else 
					-- on leftclick:
					(
						RSrefBrowserRoll.SelectObjNode clickedItem
					)
				)
			)
			else 
			(
				-- Show list-sorting menu (generated from the column-names) if blank space is rightclicked:
				if rightClick do 
				(
					fn genSortMenu = 
					(
						local Sender = ObjListerCtrl
						local columns = Sender.Columns
						local sortCol = Sender.ListViewItemSorter.Column
						
						local menuString = stringStream ""
						format "rcmenu RSmenu_browserObjList_sort (" to:menuString
						format "menuItem titleItm \"Sort by:\" enabled:false; " to:menuString
						
						for n = 0 to (columns.count - 1) do 
						(
							local numString = n as string
							local checked = if (n == sortCol) then " checked:true" else ""
							
							format "menuItem itm% \"  %\"%; " numString columns.item[n].text checked to:menuString
							
							if (n != sortCol) do 
							(
								format "on itm% picked do (" numString to:menuString
								format "local listCtrl = RSrefBrowserRoll.ObjListerCtrl;" to:menuString
								format "listCtrl.ListViewItemSorter.Column = %; " numString numString to:menuString
								format "listCtrl.invalidate true; " to:menuString
								format "RSrefBrowserRoll.ObjListerCtrl.sort();" to:menuString
								format ");" to:menuString
							)
						)
						
						format ")" to:menuString
						
						execute (menuString as string)
					)
					
					popUpMenu (genSortMenu())
				)
			)
		),
		fn ev_ObjListerCtrl_doubleClick Sender Args = 
		(
			zoomSelThumb()
		),
		fn ev_ObjListerCtrl_itemSelectionChanged Sender Args = 
		(
			if viewThumbGrid then 
			(
				local ObjLister_Funcs = RSrefBrowserRoll.ObjLister_Funcs
				local ThumbDrawOffset = ObjLister_Funcs.ThumbDrawOffset
				
				-- Invalidate this item's region:
				if (ThumbDrawOffset != undefined) do 
				(
					local itemLocation = Args.Item.Bounds.Location
					local drawImagePos = [itemLocation.x, itemLocation.y] + ThumbDrawOffset
					
					local ThumbGrid_SelSize = ObjLister_Funcs.ThumbGrid_SelSize

					local InvalidRect = dotNetObject "System.Drawing.Rectangle" (drawImagePos.x - 10) (drawImagePos.y - 10) ThumbGrid_SelSize.x ThumbGrid_SelSize.y

					Sender.Invalidate InvalidRect
				)
			)
			else 
			(

			)
			
			-- Run select-item process if newly-selected item isn't the currently-selected item:
			if Args.Item.Selected and (RSrefBrowserRoll.SelObjItem != Args.Item.Tag.Value) do 
			(
				RSrefBrowserRoll.SelectObjNode Args.Item
			)
		),
		
		------------------------------------------
		-- Object browse-pane draw-events: 
		------------------------------------------
		fn ev_ObjListerCtrl_drawitem Sender Args = 
		(
			if viewThumbGrid then 
			(
				-- Draw thumbnails view:
				local itemLocation = Args.Item.Bounds.Location
				
				local ObjLister_Funcs = RSrefBrowserRoll.ObjLister_Funcs
				local ThumbGrid_ThumbSize = ObjLister_Funcs.ThumbGrid_ThumbSize
				local ThumbGrid_SelSize = ObjLister_Funcs.ThumbGrid_SelSize
				local ThumbDrawOffset = &RSrefBrowserRoll.ObjLister_Funcs.ThumbDrawOffset
				
				-- If this is the first item to be added, we can now generate these values:
				if (*ThumbDrawOffset == undefined) do 
				(
					local offsetVal = (Args.Item.Bounds.Width - ThumbGrid_ThumbSize.x) / 2
					*ThumbDrawOffset = [offsetVal, offsetVal]
				)
				
				local drawImagePos = [itemLocation.x, itemLocation.y] + *ThumbDrawOffset
				local drawNamePos = drawImagePos + [0, ThumbGrid_ThumbSize.y]
				local drawImagePoint = dotNetObject "System.Drawing.Point" drawImagePos.x drawImagePos.y
				local drawNamePoint = dotNetObject "System.Drawing.Point" drawNamePos.x drawNamePos.y
				
				-- Draw selection-rectangle:
				if Args.Item.Selected do 
				(
					Args.Graphics.FillRectangle selectBrush (drawImagePos.x - 10) (drawImagePos.y - 10)  ThumbGrid_SelSize.x ThumbGrid_SelSize.y
				)
				
				local detailText = ""
				
				if (Args.Item.Tag != undefined) do 
				(
					local objItem = Args.Item.Tag.Value
					local ItemIdx = objItem.ItemIdx
					
					if ObjLister_Funcs.ThumbsList_ImagesLoaded[ItemIdx] and (objItem.ThumbIdx != undefined) then 
					(
						-- Draw the thumbnail: 
						try -- Using Try to protect against exceptions if window is closed during a draw
						(
							Args.Graphics.DrawImage ObjLister_Funcs.ThumbsList.Images.Item[objItem.ThumbIdx] drawImagePoint
						) catch (format "ev_ObjListerCtrl_drawitem: %\n" (getCurrentException()))
					)
					else 
					(
						-- Use blank-image thumbnail if the image hasn't been loaded yet:
						Args.Graphics.FillRectangle notLoadedBrush drawImagePos.x drawImagePos.y thumbGrid_thumbSize.x thumbGrid_thumbSize.y
						
						-- Add this ListViewItem to thumbnail-loader list, and flag it for attention:
						ObjLister_Funcs.ThumbsList_ItemsToDraw[ItemIdx] = Args.Item
						ObjLister_Funcs.ThumbsList_ImagesToLoad[ItemIdx] = True
						
						Args.Graphics.DrawString "[loading image]" textFont textBrush drawImagePos.x drawImagePos.y
					)
					
					local detailText = objItem.GetIconText()
					detailText = RsWordWrap detailText Args.Item.Bounds.Width
				)
					
				-- Draw the text:
				Args.Graphics.DrawString Args.Item.Text textFontBold textBrush drawNamePos.x drawNamePos.y
				
				if (detailText != "") do 
				(
					Args.Graphics.DrawString detailText textFontMini textBrush drawNamePos.x (drawNamePos.y + textFontBold.getHeight() + 2)
				)
				
				-- Start up and run a file-loading thread, if it isn't running already:
				ObjLister_Funcs.DoImageLoad()
			)
			else
			(
				-- Draw Details view:
				Args.DrawBackground()
				
				-- Draw selection-rectangle:
				if Args.Item.Selected do 
				(
					Args.Graphics.FillRectangle selectBrush Args.Bounds
				)
				
				-- Redraw grid:
				local subItem, itemRect
				for n = 0 to (Args.Item.Subitems.Count - 1) do 
				(
					subItem = Args.Item.Subitems.Item[n]
					itemRect = subItem.bounds
					itemRect.y -= 1
					
					Args.Graphics.DrawRectangle gridPen itemRect
					
					Args.Graphics.DrawString subItem.text textFont textBrush (subItem.bounds.x + 2) (subItem.bounds.y + 2)
				)
			)
		),
		fn ev_ObjListerCtrl_drawColumnHeader Sender Args = 
		(
			local itemRect = Args.bounds
			itemRect.height -= 1
			
			Args.Graphics.FillRectangle notLoadedBrush itemRect
			Args.Graphics.DrawRectangle gridPen itemRect
			
			Args.Graphics.DrawString Args.Header.Text textFont textBrush (Args.Bounds.X + 2) (Args.Bounds.Y + 4)
			
			-- Draw sort-direction arrow, if this is a sorted column:
			local sorter = Sender.ListViewItemSorter
			if (sorter.column == Args.ColumnIndex) do 
			(
				local dirChar = if sorter.Reversed then "5" else "6"			
				Args.Graphics.DrawString dirChar dingFont textBrush (Args.Bounds.Right - 20) (Args.Bounds.Y)
			)
		),
		
		-----------------------------------------------------------------------------------------------------------------
		-- Initialise this struct and the 'ObjListerCtrl' control:
		-----------------------------------------------------------------------------------------------------------------
		fn InitObjLister = 
		(
			local colSizer = (dotNetClass "System.Windows.Forms.ColumnHeaderAutoResizeStyle").HeaderSize
			
			for n = 1 to (ObjListerCtrl.columns.count - 1) do 
			(
				local column = ObjListerCtrl.columns.item[n]
				column.AutoResize colSizer
			)
			
			-- Generate and add a item-sorter that can sort by column:
			ObjListerCtrl.listViewItemSorter = RS_ListViewItemComparer()
			
			-- Set list-mode based on current state of viewThumbGrid boolean
			SetThumbsMode viewThumbGrid
			
			ObjListerCtrl.gridLines = true
			ObjListerCtrl.showitemtooltips = true
			ObjListerCtrl.fullRowSelect = true
			ObjListerCtrl.multiSelect = false
			
			ObjListerCtrl.largeImageList = (dotNetObject  "System.Windows.Forms.ImageList")
			ObjListerCtrl.largeImageList.imageSize = dotNetObject "System.Drawing.Size" ThumbGrid_ItemSize.x ThumbGrid_ItemSize.y
			
			-- Initialise loaded-thumbnail list:
			thumbsList = dotNetObject "System.Windows.Forms.ImageList"
			thumbsList.ColorDepth = thumbsList.ColorDepth.Depth24Bit
			thumbsList.ImageSize = dotNetObject "System.Drawing.Size" thumbGrid_thumbSize.x ThumbGrid_ThumbSize.y
			thumbsList.images.add (RS_bitmapToImage (::RSrefShowImageRoll.genMissingBitmap ThumbGrid_ThumbSize))
			
			textFont = ObjListerCtrl.font
			textFontMini = dotnetobject "system.drawing.font" textFont.name (textFont.size - 1) textFont.unit
			dingFont = dotNetObject "System.Drawing.Font" "Webdings" textFont.size
			textFontBold = dotnetobject "system.drawing.font" textFont (dotnetclass "system.drawing.fontstyle").bold
			
			dotNet.setLifetimeControl ObjListerCtrl #dotnet
			dotNet.addEventHandler ObjListerCtrl "columnClick" ev_ObjListerCtrl_columnClick
			dotNet.addEventHandler ObjListerCtrl "mouseDown" ev_ObjListerCtrl_mouseDown
			dotNet.addEventHandler ObjListerCtrl "doubleClick" ev_ObjListerCtrl_doubleClick
			dotNet.addEventHandler ObjListerCtrl "itemSelectionChanged" ev_ObjListerCtrl_itemSelectionChanged
			dotNet.addEventHandler ObjListerCtrl "drawitem" ev_ObjListerCtrl_drawitem
			dotNet.addEventHandler ObjListerCtrl "drawColumnHeader" ev_ObjListerCtrl_drawColumnHeader
		)
	)

	
	on showThumbBmp pressed do 
	(
		zoomSelThumb()
	)
	on showThumbBmp rightclick do 
	(
		RSrefBrowserRoll.ObjLister_Funcs.ObjNodeRightclicked()
	)
	on showScaleChk changed state do 
	(
		useScaleThumbs = state
		ObjLister_Funcs.ReloadThumbs()
	)
	-- Update object-list when name-filter is changed
	-- Timer-control allows filter to be delayed while user is typing
	timer filterChangeDelay "" tick:1000 active:false
	fn runFilter = 
	(
		filterChangeDelay.active = false
		ObjLister_Funcs.ShowBrowseObjs()
		
		UpdateCtrlsForObjItem()
	)
	on filterChangeDelay tick do 
	(
		runFilter()
	)
	on nameFilterTxt changed newText do 
	(
		filterChangeDelay.active = true
	)
	on nameFilterTxt entered newText do 
	(
		runFilter()
	)
	on tagsFilterTxt changed newText do 
	(
		filterChangeDelay.active = true
	)
	on tagsFilterTxt entered newText do 
	(
		runFilter()
	)
	on searchFilesBtns changed state do 
	(
		local searchAll = (state == 1)
		
		if (searchAll) do 
		(
			FileSelectNodes.Count = 0
		)
		
		runFilter()
	)
	on FilterListCtrl SelectionChangeCommitted Sender Args do
	(
		runFilter()
	)
	-- Enable/disable showing of bad RSrefs
	on showBadRefsBtn changed Val do 
	(
		showBadItems = Val
		
		local selNames = for item in fileSelectNodes collect item.name

		FilesListCtrl_Funcs.BuildFileTree()
		
		-- Recreate file-selection:
		fileSelectNodes = #()
		for nodeName in selNames do 
		(
			join fileSelectNodes (filesListCtrl.nodes.find nodeName true)
		)
		for item in fileSelectNodes do 
		(
			item.EnsureVisible()
		)
		
		-- Scroll file-tree view to left:
		FilesListCtrl_Funcs.ScrollFileTreeLeft()

		ObjLister_Funcs.ShowBrowseObjs()
		
		UpdateCtrlsForObjItem()
	)
	-- Select objects in scene that use the listed objectnames:
	on selectFilteredObjsBtn pressed do 
	(
		selectFilteredObjs()
	)
	-- Pick reference from scene:
	on refPicker picked obj do 
	(
		PickItemFromObj Obj
	)
	-- Set selected objects to match the currently-selected item:
	on setObjRefsBtn pressed do 
	(
		ReplaceSelObjs()
	)
	-- Open the Toolkit for current class:
	on openToolkitBtn pressed do 
	(
		if (currentClassData != undefined) and (currentClassData.OpenToolkit != undefined) do 
		(
			currentClassData.OpenToolkit()
		)
	)
	-- Starts object-create tool
	on createObjBtn pressed do 
	(
		StartCreateObj()
	)
	
	rollout RSrefScaleJitterRoll "Change Scale Jitter" width:187 height:43
	(
		spinner setJitterCtrl "Scale Jitter %:" range:[0,100, (RSrefBrowserRoll.scaleJitterAmt * 100)] type:#integer width:80 pos:[50,16]
		button okBtn "OK" across:2 width:40 height:20 pos:[146,1]
		button cancelBtn "Cancel" width:40 height:20 pos:(okBtn.pos + [0, 21])
		
		on okBtn pressed do 
		(
			RSrefBrowserRoll.scaleJitterAmt = setJitterCtrl.value * 0.01
			destroyDialog RSrefScaleJitterRoll
		)
		
		on cancelBtn pressed do 
		(
			destroyDialog RSrefScaleJitterRoll
		)
	)
	
	-- Shows scale-jitter value-change dialog:
	on jitterScaleBtn rightclick do 
	(
		try (destroyDialog RSrefScaleJitterRoll) catch ()
		
		createDialog RSrefScaleJitterRoll pos:(mouse.screenpos + [18 - RSrefScaleJitterRoll.width, -14 - (0.5 * RSrefScaleJitterRoll.height)]) style:#(#style_border) modal:true
	)
	
	-- Don't allow palette-index greater than the palette-count (0-based)
	on tintSpn changed val do 
	(
		if (selObjItem == undefined) or (selObjItem.Class != #rsrefs) then 
		(
			tintSpn.value = 0
		)
		else 
		(
			local refDef = selObjItem.Data
			local palCount = refDef.paletteCount
			
			if (val >= palCount) do 
			(
				tintSpn.value = (palCount - 1)
			)
		)
	)
	
	on rndTintBtn changed state do 
	(
		tintSpn.enabled = not state
	)
	
	-- Called by List/Thumbnails radio-buttons:
	fn ev_ListStyleBtn_CheckedChanged Sender Args = 
	(
		if (Sender.Checked) do 
		(
			ObjLister_Funcs.SetThumbsMode (Sender.TabIndex == 1)
		)
	)
	
	-- Resize StatusText control every time its parent-panel is resized:
	fn ev_ListStyleBtnPanel_SizeChanged Sender Args = 
	(
		local textCtrl = Sender.Controls.Item[Sender.Controls.Count - 1]
		local newWidth = (Sender.Width - textCtrl.Bounds.Left)
		if (newWidth < 0) do (newWidth = 0)
		textCtrl.Width = newWidth
	)
	
	-- Immediately refresh StatusLabel control whenever its contents change:
	fn ev_StatusLabel_TextChanged Sender Args = 
	(
		Sender.Refresh()
	)
	
	fn InitDotnetCtrls = 
	(
		-- Set up 'Item Attribs' dropdown:
		(
			FilterListCtrl.DropDownWidth = 260
			FilterListCtrl.DropDownStyle = FilterListCtrl.DropDownStyle.DropDownList
			FilterListCtrl.Enabled = False
		)
		
		-- Set up 'InfoTextBox'
		(
			InfoTextBox.ReadOnly = True
			InfoTextBox.Multiline = True
			InfoTextBox.WordWrap = True
			InfoTextBox.BackColor = listBackColour
			InfoTextBox.ForeColor = textColour
		)
		
		ObjListerTable.RowCount = 2
		ObjListerTable.RowStyles.Add (dotNetObject "RowStyle" (dotNetClass "SizeType").Absolute 18)
		ObjListerTable.CellBorderStyle = ObjListerTable.CellBorderStyle.None
		ObjListerCtrl.Margin = (dotNetObject "System.Windows.Forms.Padding" 0)
		
		-- Add list-style radiobuttons and status-label to 'ListStyleBtnPanel':
		(
			local newMargin = (dotNetObject "System.Windows.Forms.Padding" 0 0 3 0)
			
			local ListStyleNames = #("List", "Thumbnails")
			local DefaultStyleNum = if viewThumbGrid then 2 else 1
			
			local NewBtns = for n = 1 to ListStyleNames.Count collect 
			(
				local NewCtrl = dotNetObject "RadioButton"
				NewCtrl.Text = ListStyleNames[n]
				NewCtrl.Checked = (n == DefaultStyleNum)
				NewCtrl.AutoSize = True
				NewCtrl.ForeColor = textColour
				NewCtrl.Margin = newMargin
				
				dotNet.addEventHandler NewCtrl "CheckedChanged" ev_ListStyleBtn_CheckedChanged
				dotNet.setLifetimeControl NewCtrl #dotnet
				ListStyleBtnPanel.Controls.Add NewCtrl
				NewCtrl.Top -= 4
				
				NewCtrl
			)
			NewBtns[2].Left = (NewBtns[1].Right + 3)
			
			-- Add StatusLabel next to checkbuttons:
			StatusLabel.ForeColor = textColour
			ListStyleBtnPanel.Controls.Add StatusLabel
			StatusLabel.Left = (NewBtns[2].Right + 5)
			StatusLabel.Top -= 2
			StatusLabel.Height = 16
			--StatusLabel.Text = "TEST TEST TEST"
			dotNet.addEventHandler StatusLabel "TextChanged"  ev_StatusLabel_TextChanged
			dotNet.addEventHandler ListStyleBtnPanel "SizeChanged"  ev_ListStyleBtnPanel_SizeChanged
		)
		
		ObjListerTable.Controls.Add ListStyleBtnPanel 0 0
		ObjListerTable.Controls.Add ObjListerCtrl 0 1
		
		-- Set up docking-styles for layout-controls:
		for ThisCtrl in #(SplitTableVertCtrl, SplitTableHorizCtrl, ListStyleBtnPanel, FilesListCtrl, ObjListerCtrl, ObjListerTable, InfoTextBox) do 
		(
			ThisCtrl.Dock = ThisCtrl.Dock.Fill
			ThisCtrl.BorderStyle = ThisCtrl.BorderStyle.None
		)
		
		local panelCtrls = #(FilesListCtrl, ObjListerCtrl, InfoTextBox)
		panelCtrls.BorderStyle = FilesListCtrl.BorderStyle.FixedSingle
		
		local splitterCtrls = #(SplitTableHorizCtrl, SplitTableVertCtrl)
		splitterCtrls.SplitterWidth = 4
		splitterCtrls.BackColor = formColour
		SplitTableHorizCtrl.Orientation = SplitTableHorizCtrl.Orientation.Horizontal
		
		SplitTableVertCtrl.SplitterDistance = 50
		SplitTableHorizCtrl.Panel2MinSize = 10
		SplitTableHorizCtrl.SplitterDistance = 85
		
		-- Add controls to split-table controls, which are added to main layout-panel:
		MainPanelCtrl.Controls.Add SplitTableHorizCtrl
		SplitTableHorizCtrl.Panel1.Controls.Add SplitTableVertCtrl
		SplitTableHorizCtrl.Panel2.Controls.Add InfoTextBox		
		SplitTableVertCtrl.Panel1.Controls.Add FilesListCtrl
		SplitTableVertCtrl.Panel2.Controls.Add ObjListerTable
		
		return OK
	)
	
	on RSrefBrowserRoll open do 
	(
		-- Initialise tech-art banner:
		bannerStruct.setup()
		
		-- Initialise File/Object-lister control-functions:
		FilesListCtrl_Funcs = FilesListCtrl_Funcs_Def()
		ObjLister_Funcs = ObjLister_Funcs_Def()
		
		-- Initialise class-descriptors list:
		ClassDataList = for n = 1 to ClassNames.Count collect (RsBrowse_ClassItem.CreateClass ClassNames[n] n)
		
		-- Generate blank thumbnail, and set 'Selected:' box to show this:
		thumbnail_blank = ::RSrefShowImageRoll.genMissingBitmap viewThumbnailSize
		showThumb()
		
		InitDotnetCtrls()
		FilesListCtrl_Funcs.InitFileTree()
		ObjLister_Funcs.InitObjLister()
		ArrangeControls()
		
		-- If an object is selected, show it in browser:
		local picked = PickItemFromSelected()
		
		-- If pick didn't happen, set up controls with default values:
		if not picked do (FilesListCtrl_Funcs.BuildFileTree())
		
		return OK
	)
	
	on RSrefBrowserRoll close do 
	(
		-- Turn off the image-loader thread:
		ObjLister_Funcs.StopImageLoader()
		
		-- Remove references to old top-nodes from classes:
		for item in ClassDataList do 
		(
			item.ClassTopNode = undefined
		)

		FilesListCtrl_Funcs.ClearFileNodes()

		-- close the big thumbnail-viewer:
		destroyDialog ::RSrefShowImageRoll
		
		CurrentClass = undefined
		CurrentClassData = undefined
		ClassDataList.count = 0
		
		SelObjItem = undefined

		-- Clear thumbnails and run garbage-collect:
		ObjLister_Funcs.ClearThumbsList()
		gc light:true
		(dotnetClass "System.GC").Collect()
	)
) -- END: RSrefBrowserRoll


-----------------------------------------------------------------------------
-- Rollout used to display full-size version of a thumbnail 
-----------------------------------------------------------------------------
rollout RSrefShowImageRoll ""
(
	local thumbBlank
	
	bitmap bitmapCtrl pos:[0,0]
	
	-- Creates a bitmap to be used when a thumbnail is missing
	fn genMissingBitmap size = 
	(
		local missingTexture = checker color1:(white * 0.65) color2:(white * 0.6)
		missingTexture.coords.U_Tiling = 4
		missingTexture.coords.U_Offset = 0.5
		missingTexture.coords.V_Tiling = 3
		
		renderMap missingTexture size:size
	)
	
	fn loadImage filename = 
	(
		if (filename != undefined) and (doesFileExist filename) then 
		(
			RSrefShowImageRoll.title = "Prop thumbnail: " + filename
			
			local showBmp = openbitmap filename
			RSrefShowImageRoll.width = bitmapCtrl.width = showBmp.width
			RSrefShowImageRoll.height = bitmapCtrl.height = showBmp.height
			bitmapCtrl.bitmap = showBmp
		)
		else 
		(
			RSrefShowImageRoll.title = "Prop thumbnail: undefined"
			
			if (thumbBlank == undefined) do 
			(
				thumbBlank = genMissingBitmap [640,480]
			)
			
			bitmapCtrl.bitmap = thumbBlank
		)
	)
	
	on RSrefShowImageRoll close do 
	(
		if (bitmapCtrl.bitmap != undefined) do 
		(
			close bitmapCtrl.bitmap
		)
	)
)


-- Creates an RSref Browser window:
fn RSrefCreateBrowser = 
(
	try (destroyDialog ::RSrefBrowserRoll) catch ()	
	createDialog RSrefBrowserRoll style:#(#style_titlebar, #style_resizing, #style_sysmenu, #style_minimizebox, #style_maximizebox)
)

--------------TESTYBITS------------------
if RSrefFuncs != undefined do 
(
	--RSrefCreateBrowser()
)
----------------------------------------------
