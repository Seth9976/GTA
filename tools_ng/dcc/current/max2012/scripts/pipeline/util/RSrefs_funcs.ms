--
-- RSref functions
-- Main functions used by the RSref system
--
-- Neal D Corbett
-- Rockstar Leeds
-- 08/06/2011
--

-----------------------------------------------------------------------------
-- GENERAL FUNCTIONS:
-----------------------------------------------------------------------------

----------------------------------------------------------------------------------------------------------------------------
-- RsSetBigArrayVal:
--	Stores items to sub-arrays, chopping arrays up into smaller chunks
--		This means that if the array only contains items with very high item-numbers, 
--		the vast swathes of undefined items won't take up memory.
----------------------------------------------------------------------------------------------------------------------------
fn RSsetBigArrayVal mainArray arrayNum val = 
(
	local subArrayNum = ((arrayNum as double) / 1000.0) + 1
	
	if (mainArray[subArrayNum] == undefined) do 
	(
		mainArray[subArrayNum] = #()
	)
	
	mainArray[subArrayNum][((mod subArrayNum 1) * 1000) + 1] = val
)

----------------------------------------------------------------------------------------------------------------------------
-- RsGetBigArrayVal:
--	Retrieves items from arrays set up by the above function:
----------------------------------------------------------------------------------------------------------------------------
fn RSgetBigArrayVal mainArray arrayNum = 
(
	local subArrayNum = ((arrayNum as double) / 1000.0) + 1.0

	if (mainArray[subArrayNum] == undefined) then undefined else 
	(
		mainArray[subArrayNum][((mod subArrayNum 1) * 1000) + 1]
	)
)

----------------------------------------------------------------------------------------------------------------------------
-- RsIrefSourceChanged:
--	Called by Iref-source change-handlers:
----------------------------------------------------------------------------------------------------------------------------
fn RsIrefSourceChanged obj deleted:false = 
(
	if RSrefFunctionDebug do 
	(
		format "Iref source-callback triggered: %" (obj as string)
		if deleted do (format " (deleted)")
		format "\n"
	)
	
	if deleted do 
	(
		local srcNum = findItem RsRefData.handledIrefSources obj
		
		-- Remove handlers if source-object is deleted:
		if (srcNum != 0) do 
		(
			for handler in RsRefData.irefSourceHandlers[srcNum] do 
			(
				deleteChangeHandler handler
			)
			
			deleteItem RsRefData.handledIrefSources srcNum
			deleteItem RsRefData.irefSourceHandlers srcNum
		)
	)
	
	local objDeps = refs.dependentNodes obj
	if (objDeps != undefined) do 
	(
		local irefDeps = for ref in objDeps where (isRsInternalRef ref) collect ref
		irefDeps = RsGetInstGroupLeaders (makeUniqueArray irefDeps)
		
		irefDeps.irefChanged = true
	)
	
	OK
)

-------------------------------------------------------------------------------------------------
-- RsRefFuncs:
--	Functions dealing with RSref stuff
-------------------------------------------------------------------------------------------------
struct RSrefFuncs
(
	-------------------------------------------------------------------------------------------------
	-- Reset:
	--	Called when resetting/opening scene:
	-------------------------------------------------------------------------------------------------
	fn reset resetChangeTimes:true debugFuncSrc:"[undefined]" = 
	(
		if RSrefFunctionDebug do (format "[%] => RSrefFuncs.reset()\n" debugFuncSrc)
		
		-- RSmaxfilingNow stops object buildMesh functions from getting too inquisitive
		local MaxfilingWas = RSmaxfilingNow
		RSmaxfilingNow = True 
		
		-- Get rid of the reference-chooser floater, if it exists
		try (destroyDialog ::RSrefBrowserRoll) catch ()
		try (destroyDialog ::RSrefDisplayRoll) catch ()
		try (destroyDialog ::RsRefLodDrawRoll) catch ()

		-- Make sure that no objects are linked to an existing version of RSrefData
		-- (won't be triggered on Maxfile load)
		local refObjs = for obj in (RSrefFuncs.getRefObjs()) where (obj.refDef != undefined) collect obj
		refObjs = RsGetInstGroupLeaders refObjs
		refObjs.refDef = undefined
		
		-- Clean away existing datastruct:
		RSrefData = undefined
		gc()
		(dotnetclass "system.gc").collect()

		-- Initialise RSrefData instance:
		RSrefData = RSrefDataStruct()
		RSrefData.init()

		-- Initialise object-change-tracker arrays
		if resetChangeTimes do 
		(
			RSNodeMeshChangeTimes = #()
			RSNodeMatChangeTimes = #()
		)
		
		RSmaxfilingNow = MaxfilingWas
	),
	
	-------------------------------------------------------------------------------------------------
	-- GetRefObjs:
	--	Get list of RSref objects in scene
	-------------------------------------------------------------------------------------------------
	fn getRefObjs = 
	(
		local MaxfilingWas = RSmaxfilingNow
		RSmaxfilingNow = True	-- Stop class-querying from triggering RSref-objects' buildMesh functions
		
		local refObjs = for obj in geometry where (isRSref obj includeDelegates:true) collect obj

		-- Get objects from inside Xref Scenes
		for sceneNum = 1 to xrefs.getXRefFileCount() do 
		(
			join refObjs (for obj in (xrefs.getXRefFile sceneNum).tree.children where (isRSref obj) collect obj)
		)

		-- Get objects from inside closed containers
		local containerNodes
		for cont in helpers where (isKindOf cont Container) and (not cont.unloaded) and (not cont.IsOpen()) do 
		(
			cont.GetContentNodes true &containerNodes
			
			local containerObjs = for obj in containerNodes where (isRSref obj includeDelegates:true) collect obj
			join refObjs containerObjs
		)
		
		RSmaxfilingNow = MaxfilingWas

		refObjs
	),
	
	-------------------------------------------------------------------------------------------------
	-- GetRefDefByName:
	--	Returns the refDef with name 'refName' (or 'Undefined' if not found)
	-------------------------------------------------------------------------------------------------
	fn getRefDefByName refName = 
	(
		local RefDef= undefined
		
		if (refName != undefined) do 
		(
			local RefNum = (findItem RSrefData.refNames (toLower refName))
			
			-- If refname wasn't found, trigger a full-database load (if database is active, and full load hasn't been done already)
			if (RefNum == 0) and (not RSrefData.notLoaded) and ((-RsRefData.LoadedMetaIdxs).Count != 0) do 
			(
				RsRefFuncs.LoadMetadataIdxs debugFuncSrc:"RsrefFuncs.GetRefDefByName()"
				
				-- Try searching again...
				RefNum = findItem RSrefData.refNames (toLower refName)
			)
			
			if (RefNum != 0) do 
			(
				RefDef = RSrefData.refs[RefNum]
			)
		)
		
		return RefDef
	),
	
	-------------------------------------------------------------------------------------------------
	-- InstantiateRefs:
	--	Turns all I/RSrefs into Max instances, instancing per objectname
	--	Fixes incorrect instancing.
	-------------------------------------------------------------------------------------------------
	fn instantiateRefs showProgress:false debugFuncSrc:"[undefined]" = 
	(
		if showProgress do 
		(
			progressStart "Instantiating RSrefs"
		)
		
		pushPrompt "Instantiating RSrefs..."
		
		if RSrefFunctionDebug do 
			(format "[%] => RSrefFuncs.instantiateRefs()\n" debugFuncSrc)
		local timestart = TimeStamp()
		
		-- Collect lists of non-instanced objectnames:
		RSrefFuncs.setUsedLists onlyEditable:true debugFuncSrc:"[RsRefFuncs.instantiateRefs]"
		
		-- These attrib-indexes are checked:
		local attribs = #("Tint")
		local attribIdxs = for attrib in attribs collect (GetAttrIndex "Gta Object" attrib)
		
		fn hasSameAttribs objA objB attribIdxs:#() = 
		(
			local retVal = true
			
			for idx in attribIdxs while retVal do 
			(
				retVal = ((getAttr objA idx) == (getAttr objB idx))
			)
			
			--format "Attrib: %, %: % (%)\n" objA.name objB.name retVal (attribIdxs as string)
			
			return retVal
		)

		fn hasSameDetails objA objB = 
		(
			(objA.parent == objB.parent) and 
			(
				(objA.irefSourceObj == objB.irefSourceObj) and 
				(objA.showLights == objB.showLights) and 
				(objA.showLights == objB.showSpawns) and 
				(objA.showAltMesh == objB.showAltMesh) 
			)
		)
		
		-- Collect I/RsRef object-lists for each ref-type in scene:
		local objLists = for objList in RSrefData.refsUsedObjs where (objList.count > 1) collect objList
		for objList in RSrefData.irefObjLists do (append objLists objList)
		
		local toInstanceList = #()
		local needsDeInstancing = #()
		
		local srcItem
		for objList in objLists do 
		(
			-- Lists of objects that will be instanced together:
			local ObjInstLists = #()

			-- Split the object-lists up to only instance objects with different per-object details:
			for obj in objList do 
			(
				local NotMatched = True
				
				for ThisInstList in ObjInstLists while NotMatched do 
				(
					local FirstObj = ThisInstList[1]
					
					case of 
					(
						(areNodesInstances FirstObj Obj):
						(
							if (hasSameAttribs FirstObj Obj attribIdxs:attribIdxs) then 
							(
								-- Don't bother instancing objects that are already instanced and have the same attributes:
								--format "%, %?\n" FirstObj.name obj.name
								notMatched = false
							)
							else 
							(
								-- Deinstance instanced objects with different attribs to the rest:
								--format "%, %!!!\n" FirstObj.name obj.name
								append needsDeInstancing obj
							)
						)
						
						-- Add matching non-instanced objects to 'ObjInstLists':
						((hasSameDetails Obj FirstObj) and (hasSameAttribs FirstObj Obj attribIdxs:attribIdxs)):
						(
							append ThisInstList Obj
							NotMatched = False
						)
					)
					
					--format "%, %: %\n" FirstObj.name obj.name (not NotMatched)
				)
				
				-- If this is first instance found of this object, add new ObjInstList:
				if NotMatched do 
				(
					append ObjInstLists #(obj)
				)
			)
			
			join toInstanceList ObjInstLists
		)
		
		-- These objects are singleton instances, so will be returned as part of Exemplars list:
		local ExemplarObjs = for ThisList in toInstanceList where (ThisList.Count == 1) collect ThisList[1]
		
		-- Filter 'ToInstanceList', removing those singleton instances:
		ToInstanceList = for ThisList in ToInstanceList where (ThisList.Count > 1) collect ThisList
		
		local instancingCount = toInstanceList.Count
		
		if (instancingCount != 0) or (needsDeInstancing.count != 0) do 
		(
			-- Stops nodes from spazzing out when instanceMgr does its thing:
			RSrefData.allowAttachToNode = false
			
			-- Set all viewports to Wireframe mode, so it doesn't slow down while it's working:
			suspendEditing()
			local dontLoadWas = RSrefData.dontLoadData
			RSrefData.dontLoadData = true
			local viewSave = RSrefFuncs.viewportsToWire()
			
			--format "DE-INSTANCING: %\n" (needsDeInstancing as string)
			instanceMgr.MakeObjectsUnique needsDeInstancing #individual
			
			local itemNum = 0
			for ThisList in toInstanceList while (not showProgress) or (progressupdate ((100.0 * (itemNum += 1)) / instancingCount)) do 
			(
				-- Find suitable exemplar to replace instances with:
				local ExemplarObj = undefined
				for ThisObj in ThisList while (ExemplarObj == undefined) do 
				(
					-- Reference-cloned refs will have 'Modified_Object' subanim, so avoid these if possible:
					if (ThisObj[#Modified_Object] == undefined) do 
					(
						ExemplarObj = ThisObj
					)
				)
				-- If all instances are wonky in some way, then just replace with the first object in the list :(
				if (ExemplarObj == undefined) do 
				(
					ExemplarObj = ThisList[1]
				)
				
				append ExemplarObjs ExemplarObj
				
				--format "INSTANCING: Exemplar:% Objs:%\n" (ExemplarObj.Name) (ThisList as string)
				instanceReplace ThisList ExemplarObj
			)
			
			-- Restore viewport renderstyles:
			RSrefData.dontLoadData = dontLoadWas
			RSrefFuncs.restoreViewports viewSave
			resumeEditing()
			
			RSrefData.allowAttachToNode = true
		)
		
		popPrompt()
		
		if RSrefFunctionDebug do 
			(format "RSref Instantiate: % objects, took % seconds\n" toInstanceList.count ((timestamp() - timestart) / 1000.0))
		
		if showProgress do 
		(
			progressEnd()
		)
		
		-- Return the prime instances for instance-groups:
		return ExemplarObjs
	),
	
	-------------------------------------------------------------------------------------------------
	-- SetObjFilenames:
	--	Ensures that ref-objects have the right filename saved to their paramblock:
	-------------------------------------------------------------------------------------------------
	fn setObjFilenames objs preFiltered:false debugFuncSrc:"[undefined]" debugTabs:"" = 
	(
		if RSrefNodeCallbackDebugPrint do 
		(
			debugTabs += "\t"
			format "%[%] => RSrefFuncs.setObjFilenames preFiltered:% (% objects)\n" debugTabs debugFuncSrc preFiltered (objs.count as string)
		)
		
		local instObjs = for obj in objs where preFiltered or (isRsRef obj includeDelegates:true) collect obj
		instObjs = RsGetInstGroupLeaders instObjs
		
		for obj in instObjs do 
		(
			if (obj.refDef != undefined) do 
			(
				local SetFilename = Obj.RefDef.GetMaxFilename()
				
				if (SetFilename != undefined) and (Obj.Filename != SetFilename) do 
				(				
					Obj.Filename = SetFilename
				)
			)
		)
		
		OK
	),
	
	---------------------------------------------------------------------------------------------------------
	-- SetObjNames:
	--	Ensures that ref-objects all have appropriate names, and haven't been manually renamed
	---------------------------------------------------------------------------------------------------------
	fn setObjNames items preFiltered:false debugFuncSrc:"[undefined]" debugTabs:"" = 
	(
		if RSrefNodeCallbackDebugPrint do 
		(
			debugTabs += "\t"
			format "%[%] => RSrefFuncs.setObjNames preFiltered:% (% refs)\n" debugTabs debugFuncSrc preFiltered (items.count as string)
		)
		
		local changed = false
		
		if (items.count != 0) do 
		(
			local rememberNames = RSrefData.rememberNames
			
			local objNodes, nodeHandles

			if (isKindOf items[1] integer) then 
			(
				objNodes = for handle in items collect (getAnimByHandle handle)	
				nodeHandles = items
			)
			else 
			(
				objNodes = items
				nodeHandles = for obj in objNodes collect (getHandleByAnim obj)
			)
			
			local setObjNames = #()

			for n = 1 to items.count do 
			(
				local obj = objNodes[n]

				if preFiltered or (isRSrefSuperClass obj) do 
				(
					nodeHandle = nodeHandles[n]
					rememberName = RSgetBigArrayVal rememberNames nodeHandle
					
					-- If no remembername has been set for this object:
					if (rememberName == undefined) then 
					(
						local namePattern = if (isRsInternalRef obj) then (obj.objectname + "_iRef") else (obj.objectname + "_RSref")
						
						-- Remember the name from the object if it matches the pattern:
						if (matchPattern obj.name pattern:(namePattern + "*")) then 
						(
							namePattern = obj.name
							RSsetBigArrayVal rememberNames nodeHandle namePattern
						)
						else 
						-- otherwise change the objectname, and remember the new name:
						(
 							namePattern = uniqueName namePattern
				
							RSsetBigArrayVal rememberNames nodeHandle namePattern
							
							append setObjNames (dataPair obj:obj name:namePattern)
						)
					)				
					else if (rememberName != obj.name) do 
					(
						-- Set object-name back to remembered name:
						append setObjNames (dataPair obj:obj name:rememberName)
					)
				)

				if (setObjNames.count != 0) do 
				(
					pushPrompt "Changing RsRef object names"

					if RSrefNodeCallbackDebugPrint do 
					(
						debugTabs += "\t"
						format "%Changing object names:\n" debugTabs
					)
					
					for item in setObjNames do 
					(
						if RSrefNodeCallbackDebugPrint do 
						(
							format "%% -> %\n" debugTabs item.obj.name item.name
						)
						
						item.obj.name = item.name
					)
					
					popPrompt()
					
					changed = true
				)
			)
		)
		
		return changed
	),
	
	---------------------------------------------------------------------------------------------------------
	-- ClearObjRememberNames:
	--	Sets an object's 'RememberName' to 'Undefined',
	--	so 'setObjNames' won't attempt to fix it when 'objectname' changes
	---------------------------------------------------------------------------------------------------------
	fn clearObjRememberNames objs = 
	(
		local rememberNames = RSrefData.rememberNames
		
		for obj in objs do 
		(
			RSsetBigArrayVal rememberNames (getHandleByAnim obj) undefined
		)
	),
	
	---------------------------------------------------------------------------------------------------------
	-- SetObjsToUseName:
	--	Sets objects 'objs' to use the refDef with name 'objName'
	---------------------------------------------------------------------------------------------------------
	fn setObjsToUseName objs objName includeDelegates:false finalise:true = 
	(
		local refObjs = for obj in objs where (isRSref obj includeDelegates:includeDelegates) collect obj
		
		if (refObjs.count != 0) do 
		(
			-- Stops nodes from spazzing out when instanceMgr does its thing:
			local allowAttachWas = RSrefData.allowAttachToNode
			RSrefData.allowAttachToNode = false
			
			local refDef = RSrefFuncs.getRefDefByName objName
			RSrefFuncs.loadModels #(refDef) debugFuncSrc:"[RSrefFuncs.setObjsToUseName]"
			
			-- Put refObjs into their own instance-group:
			instanceMgr.MakeObjectsUnique refObjs #group
			
			local instLeaders = RsGetInstGroupLeaders refObjs
			instLeaders.refDef = refDef
			instLeaders.objectName = objName
			
			RSrefFuncs.clearObjRememberNames refObjs
			
			if finalise do 
			(
				-- Put instances into main instance-groups:
				RSrefFuncs.instantiateRefs debugFuncSrc:"[RSrefFuncs.setObjsToUseName]"

				RSrefFuncs.setObjNames refObjs prefiltered:true debugFuncSrc:"[RSrefFuncs.setObjsToUseName]"
				
				local instLeaders = RsGetInstGroupLeaders refObjs
				instLeaders.slavesNeedUpdate = true
				instLeaders.rebuildMesh = true
				
				--::RsRefSlaveTypeStruct.updateSlaves refObjs prefiltered:true debugFuncSrc:"[RSrefFuncs.setObjsToUseName]"
				
				-- If an object's parameters-rollout is visible, refresh it
				if (refObjs.count == 1) do 
				(
					local objRoll = refObjs[1].params
					if objRoll.isDisplayed do 
					(
						objRoll.open = false
						objRoll.open = true
					)
				)
			)
			
			RSrefData.allowAttachToNode = allowAttachWas
		)
	),
	
	---------------------------------------------------------------------------------------------------------
	-- ConvertSceneXmlMatrix:
	--	Used to convert sceneXML light-transforms to Max matrix format:
	---------------------------------------------------------------------------------------------------------
	fn convertSceneXmlMatrix dnMatrix = 
	(
		local getMatrix = matrix3 1
		
		local rows = for row in #(dnMatrix.a, dnMatrix.b, dnMatrix.c, dnMatrix.d) collect row
		for n = 1 to 4 do 
		(
			getMatrix[n] = [rows[n].x, rows[n].y, rows[n].z]
		)

		-- Invert rotation to correct quaternion-handedness:
		local outVal = (scaleMatrix getMatrix.scalePart) * ((inverse getMatrix.rotationPart) as matrix3) * (transMatrix getMatrix.translationpart)
		
		return outVal
	),
	
	---------------------------------------------------------------------------------------------------------
	-- GetRefElems:
	--	Get the SceneXml elements for the requested refDefs:
	---------------------------------------------------------------------------------------------------------
	fn getRefElems refDefs = 
	(
		local outElems = #()
		outElems.count == refDefs.count
		
		local fileNums = #()
		local fileRefs = #()
		local fileRefIdxs = #()

		-- Collect refdefs by sourcefile, 
		--	(plus their indices in 'refDefs' array, so output array has matching order)
		for refIdx = 1 to refDefs.count do 
		(
			local ref = refDefs[refIdx]
			
			if (ref != undefined) and (not ref.isPrefab) do 
			(
				local findNum = findItem fileNums ref.maxFileNum

				if (findNum == 0) do 
				(
					append fileNums ref.maxFileNum
					append fileRefs #()
					append fileRefIdxs #()
					findNum = fileNums.count
				)
				
				append fileRefs[findNum] ref
				append fileRefIdxs[findNum] refIdx
			)
		)
		-- Process refdefs per source-metafile:
		for fileIdx = 1 to fileNums.count do 
		(
			local fileNum = fileNums[fileIdx]
			local readFilePath = RsRefData.metafiles[fileNum]
			local mapType = RsRefData.mapTypes[fileNum]
			local isContainer = (isKindOf mapType Name) and (matchPattern mapType pattern:"*container*")
		
			-- List of requested refdefs from this metafile:
			local loadRefs = fileRefs[fileIdx]
			
			-- Indices of those refdefs in original passed-in 'refDefs' array:
			local refIdxs = fileRefIdxs[fileIdx]
			
			-- Build list of object-names to be loaded:
			local FileRefNames = for item in loadRefs collect 
			(
				-- Strip _milo_ suffix from milo-object names, to get the non-proxy object:
				if (item.objType == #milo) then 
				(
					substring item.name 1 (item.name.count - 6)
				)
				else item.name
			)
			
			-- Load scenexml data:
			local SceneXml = RsRefFuncs.LoadSceneXml (RsMakeSafeSlashes readFilePath)
			if (sceneXml == false) do (return false)
			
			local SceneElems = SceneXml.Objects
			
			if (SceneElems == undefined) then 
			(
				format "RSref data-read failed: sceneXml.objects undefined for %!\nI recommend restarting Max\n" readFilePath
			)
			else 
			(
				if (SceneElems.Count != 0) do 
				(
					local FindMethod = SceneXml.FindObject
					
					-- Container-file objects are all children of the container-helper:
					if isContainer and (SceneXml.Objects[1] != undefined) do 
					(
						FindMethod = SceneXml.FindObjectSlow
					)
					
					-- Search for requested elements in turn:
					for FileRefIdx = 1 to FileRefNames.Count do 
					(
						local RefName = FileRefNames[FileRefIdx]
						OutElems[RefIdxs[FileRefIdx]] = (FindMethod RefName)
					)
				)
			)
			
			sceneXml = undefined
		)
		
		return outElems
	),
	
	---------------------------------------------------------------------------------------------------------
	-- GetNodeMatchData:
	--	Load in all xml-stored attributes for specified refDefs
	--	(used by 'Refs Toolkit' command 'Replace Refs with Sources')
	---------------------------------------------------------------------------------------------------------
	fn getNodeMatchData refDefs = 
	(
		-- Don't load node-lists for refs that have already been processed:
		refDefs = for ref in refDefs where (ref != undefined) and (ref.nodeMatchData == undefined) collect ref
		
		if (refDefs.count == 0) do return true
		
		pushPrompt "RsRefs: Loading node-names"
		
		refDefs = makeUniqueArray refDefs
		
		-- Get sceneXml elements for these refs:
		local refElems = RsRefFuncs.getRefElems refDefs
		
		for n = 1 to refDefs.count do 
		(
			local refDef = refDefs[n]
			local refElem = refElems[n]
			
			local objName = refDef.name
			if refDef.isFragment do 
			(
				objName += "_frag_"
			)
			
			allRefElems = #(refElem)
			refNodesNames = #()
			refNodesGuids = #()
			refNodesClasses = #()
			
			local skelRoot = refElem.SkeletonRoot
			if (skelRoot != undefined) do 
			(
				append allRefElems skelRoot
			)
			
			local elemNum = 0
			while (elemNum < allRefElems.count) do 
			(
				elemNum += 1

				local thisElem = allRefElems[elemNum]
				local elemName = if (elemNum == 1) then objName else thisElem.name
				append refNodesNames elemName
				
				local attrGuid = thisElem.AttributeGuid.ToString()
				attrGuid = if attrGuid == "00000000-0000-0000-0000-000000000000" then "undefined" else ("{" + attrGuid + "}")
				append refNodesGuids attrGuid
				
				local attrClass = thisElem.AttributeClass
				if (attrClass == "_INVALID") do (attrClass ="undefined")
				append refNodesClasses attrClass
				
				--format "% (%): %, %\n" elemName thisElem.name attrGuid attrClass
				
				for childElem in thisElem.children do 
				(
					append allRefElems childElem
				)
			)
			
			-- Generate search-data for each node:
			local nodeMatchData = for n = 1 to refNodesNames.count collect 
			(
				toLower (refNodesNames[n] + "_" + refNodesClasses[n] + "_" + refNodesGuids[n])
			)
			
			refDef.nodeMatchData = dataPair names:refNodesNames matchData:nodeMatchData
		)
		
		popPrompt()
		
		return True
	),
	
	---------------------------------------------------------------------------------------------------------
	-- LoadTxds:
	--	Load in txd-names for specified refDefs:
	---------------------------------------------------------------------------------------------------------
	fn loadTxds refDefs = 
	(
		local txdDefValue = (getAttrDefault "Gta Object" (GetAttrindex "Gta Object" "TXD"))
		
		refDefs = for ref in refDefs where (ref != undefined) and (ref.txd == undefined) collect ref

		if (refDefs.count == 0) do return true
		
		pushPrompt "RsRefs: Loading TXD names"

		local refElems = RsRefFuncs.getRefElems refDefs

		if (refElems == false) do return false

		for refIdx = 1 to refDefs.count where (refElems[refIdx] != undefined) do 
		(
			local refDef = refDefs[refIdx]
			local objElem = refElems[refIdx]
			
			refDef.txd = objElem.getAttribute "txd" txdDefValue
			
			if (refDef.txd == undefined) do 
			(
				refDef.txd = "null"
			)
		)
		
		refElems = undefined
		
		popPrompt()
		
		return true
	),
	
	---------------------------------------------------------------------------------------------------------
	-- LoadIplGroups:
	--	Load in IPL-group names for specified refDefs
	---------------------------------------------------------------------------------------------------------
	fn loadIplGroups refDefs = 
	(
		local iplDefValue = (getAttrDefault "Gta Object" (GetAttrindex "Gta Object" "IPL Group"))

		refDefs = for ref in refDefs where (ref != undefined) and (ref.iplGroup == undefined) collect ref

		if (refDefs.count == 0) do return true
		
		pushPrompt "RsRefs: Loading IPL groups"

		local refElems = RsRefFuncs.getRefElems refDefs

		if (refElems == false) do return false

		for refIdx = 1 to refDefs.count where (refElems[refIdx] != undefined) do 
		(
			local refDef = refDefs[refIdx]
			local objElem = refElems[refIdx]
			
			refDef.iplGroup = objElem.getAttribute "ipl group" iplDefValue
			
			if (refDef.iplGroup == undefined) or (refDef.iplGroup == "") do 
			(
				refDef.iplGroup = "undefined"
			)
		)
		
		refElems = undefined
		
		popPrompt()
		
		return true
	),
	
	---------------------------------------------------------------------------------------------------------
	-- LoadLodDistances:
	--	Load in lod-distances for specified refDefs
	---------------------------------------------------------------------------------------------------------
	fn loadLodDistances refDefs = 
	(
		refDefs = for ref in refDefs where (ref != undefined) and (ref.lodDistance == undefined) collect ref
		
		if (refDefs.count == 0) do return true
		
		pushPrompt "RsRefs: Loading LOD Distances"

		local refElems = RsRefFuncs.getRefElems refDefs

		if (refElems == false) do return false
		
		-- Find default lod-distance...
		local idxLodDistance = getattrindex "Gta Object" "LOD distance"
		local defLodDistance = getAttrDefault "Gta Object" idxLodDistance

		-- Get lod-distance for each ref:
		for refIdx = 1 to refDefs.count do 
		(
			local refDef = refDefs[refIdx]
			local objElem = refElems[refIdx]
			
			if (refDef != undefined) and (objElem != undefined) do 
			(
				-- Gets distance for this particular model:
				refDef.lodDistance = (objElem.getAttribute "LOD distance" defLodDistance) as integer
			)
		)
		
		refElems = undefined
		
		popPrompt()
		
		return true
	),
	
	---------------------------------------------------------------------------------------------------------
	-- LoadBoundingBoxes:
	--	Load bounding-boxes for specified refDefs
	---------------------------------------------------------------------------------------------------------
	fn loadBoundingBoxes refDefs:RsRefData.refs = 
	(
		-- Filter out loaded/invalid refdefs:
		refDefs = for ref in refDefs where (ref != undefined) and (ref.volume == undefined) collect ref

		if (refDefs.count == 0) do return true
		
		pushPrompt "RsRefs: Loading Bounding-Boxes"

		-- Get the SceneXml-elements corresponding with refDefs:
		local refElems = (RsRefFuncs.getRefElems refDefs)
		if (refElems == false) do return false
		
		-- Get bounding-box and volume for each refDef:
		for refIdx = 1 to refDefs.count do 
		(
			local refDef = refDefs[refIdx]

			if (refDef != undefined) do 
			(
				local refElem = refElems[refIdx]
				local boxMin, boxMax
				
				-- Calculate frag-prop bounding-boxes from all their sub-meshes:
				if refDef.isFragment then 
				(
					local minXList = #()
					local minYList = #()
					local minZList = #()
					local maxXList = #()
					local maxYList = #()
					local maxZList = #()
					
					local objXformPos = refElem.NodeTransform.D
					local objPos = [objXformPos.X, objXformPos.Y, objXformPos.Z]

					-- Collect max/min values for all models by working through children:
					local readElems = #(refElem)
					local elemNum = 0
					while (elemNum < readElems.count) do 
					(
						elemNum += 1
						local thisElem = readElems[elemNum]
						
						if (elemNum == 1) or (thisElem.AttributeClass == "gta object") do 
						(
							local getBox = thisElem.worldBoundingBox
							if (getBox != undefined) do 
							(
								boxMin = getBox.min
								boxMax = getBox.max
								append minXList boxMin.X
								append minYList boxMin.Y
								append minZList boxMin.Z
								append maxXList boxMax.X
								append maxYList boxMax.Y
								append maxZList boxMax.Z
							)
							
							join readElems thisElem.children
						)
					)
					
					-- Find overall min/max from values:
					if (minXList.count != 0) do 
					(
						boxMin = [aMin minXList, aMin minYList, aMin minZList] - objPos
						boxMax = [aMax maxXList, aMax maxYList, aMax maxZList] - objPos
					)
				)
				else 
				(
					local getBox = refElem.localBoundingBox
					if (getBox != undefined) do 
					(
						boxMin = getBox.min
						boxMax = getBox.max
					)
				)
				
				if (boxMin != undefined) then 
				(
					refDef.boundingBox = #(boxMin.x, boxMin.y, boxMin.z, boxMax.x, boxMax.y, boxMax.z)
				)
				else 
				(
					-- If bounding-box data wasn't loaded, use defaults for volume-calculation:
					boxMin = [refDef.boundingBox[1], refDef.boundingBox[2], refDef.boundingBox[3]]
					boxMax = [refDef.boundingBox[4], refDef.boundingBox[5], refDef.boundingBox[6]]
				)
				
				refDef.volume = (boxMax.x - boxMin.x) * (boxMax.y - boxMin.y) * (boxMax.z - boxMin.z)
			)
		)
		
		popPrompt()
		
		return True
	),
	
	---------------------------------------------------------------------------------------------------------
	-- GetRefRageMats:
	--	Get all Rage materials from RSref database
	---------------------------------------------------------------------------------------------------------
	fn getRefRageMats refDefs:RSrefData.refs = 
	(
		local matList = #()
		
		for ref in refDefs do 
		(
			for mat in (::RSgetMatClassSubMats ref.material Rage_Shader) do 
			(
				appendIfUnique matList mat
			)
		)
		
		return matList
	),
	
	---------------------------------------------------------------------------------------------------------
	-- SetRageMats:
	--	Set Rage_material lighting/scaling for all RSrefs
	---------------------------------------------------------------------------------------------------------
	fn setRageMats lighting:false scaling:RSrefData.textureMult refDefs:RSrefData.refs debugFuncSrc:"[undefined]" debugTabs:"" = 
	(
		if RSrefFunctionDebug do (format "%[%] => RSrefFuncs.setRageMats % (% refs)\n" debugTabs debugFuncSrc (state as string) (refDefs.count as string))

		-- Get RSref materials:
		local matList = RSrefFuncs.getRefRageMats refDefs:refDefs

		if RSrefFunctionDebug do (format "%\t(Setting % materials)\n" debugTabs (matList.count as string))		

		pushPrompt ("Turning " + (if lighting then "on" else "off") + " lighting on RSref materials")
		::RsSetDxLightingOnMaterials matList lighting quiet:true
		popPrompt()
		pushPrompt ("Setting RSref-material texture-scaling to " + (scaling as string))
		::RsScaleTexturesOnMaterials matlist scaling quiet:true
		popPrompt()

		true
	),
	
	---------------------------------------------------------------------------------------------------------
	-- CreateBrowser:
	--	Creates an RSref Browser window
	---------------------------------------------------------------------------------------------------------
	fn createBrowser = 
	(
		RSrefCreateBrowser()
	),
	
	---------------------------------------------------------------------------------------------------------
	-- FixDupedObjNames:
	--	Hunts for RSrefs with repeated names, and makes them re-choose their names
	---------------------------------------------------------------------------------------------------------
	fn fixDupedObjNames refObjs = 
	(
		local repeatNameObjs = #()
		
		if refObjs.count != 0 do 
		(
			pushPrompt "RSrefs: name-duplicate check"
			
			if RSrefFunctionDebug do 
				(format "Checking for repeated RSrefObject names\n")
		
			local uniqueObjNames = #()
			local countWas = 0

			for obj in refObjs do 
			(
				appendIfUnique uniqueObjNames (toLower obj.name)
				
				if (uniqueObjNames.count == countWas) do 
				(
					append repeatNameObjs obj
					
					RSsetBigArrayVal RSrefData.rememberNames (getHandleByAnim obj) undefined
				)
				
				countWas = uniqueObjNames.count
			)

			-- This will make the name-checker rename the objects:
			repeatNameObjs.name = "RSrefRenameTemp"
			RSrefFuncs.setObjNames repeatNameObjs preFiltered:true debugFuncSrc:"[RSrefFuncs.fixDupedObjNames]"
			
			popPrompt()
		)
		
		(repeatNameObjs.count != 0)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- SetUsedLists:
	--	Get RSref objects used in scene (and their references) and put them into global lists
	--------------------------------------------------------------------------------------------------------------------
	fn setUsedLists onlyEditable:false debugFuncSrc:"[undefined]" debugTabs:"" = 
	(
		if RSrefFunctionDebug do (format "%[%] => RSrefFuncs.setUsedLists()\n" debugTabs debugFuncSrc)
		
		-- defining local references to global-struct arrays, for slightly faster lookup
		local MaxfilingWas = RSmaxfilingNow
		RSmaxfilingNow = True	-- Stop class-querying from triggering RSref-objects' buildMesh functions
		
		local refObjs = RSrefData.refObjs = if onlyEditable then 
		(
			for obj in objects where (not isKindOf obj.parent MAXRootNode) and (isRSref obj) collect obj
		)
		else 
		(
			RSrefFuncs.getRefObjs()
		)

		local contLodObjs = RSrefData.contLodObjs = for obj in refObjs where (isKindOf obj RsContainerLodRef) collect obj
		
		local irefObjs = RSrefData.irefObjs = 
		(
			for obj in objects where (not isKindOf obj.parent MAXRootNode) and (isRsInternalRef obj) collect obj
		)
		RSmaxfilingNow = MaxfilingWas
		
		local refsUsedNames = RSrefData.refsUsedNames = #()
		local refsUsedObjs = RSrefData.refsUsedObjs = #()
		local refDefsUsed = RSrefData.refDefsUsed = #()
		local refsUsedNums = RSrefData.refsUsedNums = #{}
		
		local refNames = RSrefData.refNames
		local refList = RSrefData.refs

		local refsUsedIndex = RSrefData.refsUsedIndex = #()

		local refDef, searchName, usedObjNum, findNum, findDef
		for obj in refObjs do 
		(
			searchName = toLower obj.objectName
			usedObjNum = findItem refsUsedNames searchName
			if (usedObjNum == 0) do 
			(
				findNum = findItem refNames searchName
				if (findNum == 0) then 
				(
					findDef = undefined 
				) else 
				(
					findDef = refList[findNum]
					refsUsedNums[findNum] = True
				)
				append refDefsUsed findDef
				append refsUsedNames searchName
				append refsUsedObjs #()
				append refsUsedIndex findNum
				usedObjNum = refsUsedNames.count
			)
			append refsUsedObjs[usedObjNum] obj
		)
		
		local irefSources = RSrefData.irefSources = #()
		local irefObjLists = RSrefData.irefObjLists = #()
		
		-- Collect iref-object lists
		for obj in irefObjs do 
		(
			local srcObj = obj.irefSourceObj
			local srcNum = findItem irefSources srcObj
			
			if (srcNum == 0) do 
			(
				append irefSources srcObj
				append irefObjLists #()
				srcNum = irefSources.count
			)
			append irefObjLists[srcNum] obj
		)

		if RSrefFunctionDebug do (format "%[%] => RSrefFuncs.setUsedLists() [COMPLETED]\n\n" debugTabs debugFuncSrc)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- ResetUsedLists:
	--	Clear used-objects lists, no need to keep 'em in memory as they're likely to change
	--------------------------------------------------------------------------------------------------------------------
	fn resetUsedLists = 
	(
		RSrefData.refObjs = undefined
		RSrefData.refDefsUsed = undefined
		RSrefData.refsUsedNames = undefined
		RSrefData.refsUsedObjs = undefined
		RSrefData.refsUsedNums = undefined
		
		RSrefData.irefObjs = undefined
		RSrefData.irefSources =undefined
		RSrefData.irefObjLists = undefined
		
		RSrefData.contLodObjs = undefined
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- GetThisRefObjs:
	--	Supplies list of RSrefObjects in scene that have the requested objectname/refdef
	--------------------------------------------------------------------------------------------------------------------
	fn getThisRefObjs ref = 
	(
		local refName = case (classOf ref) of 
		(
			RSrefDef:ref.name
			string:ref
			default:undefined
		)
		
		if (refName != undefined) then 
		(
			for obj in objects where (isRSref obj includeDelegates:true) and (matchPattern obj.objectName pattern:refName) collect obj
		)
		else #()
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- isRefMapType:
	--	True if a given maptype name is allowed to have references
	--------------------------------------------------------------------------------------------------------------------
	fn isRefMapType mapType = 
	(
		--format "mapType: %\n" (mapType as string)
		if (mapType == undefined) do return False
		
		local typeNum = findItem #(#props, #interior, #lod_container) (mapType as name)
		
		return (typeNum != 0)
	),
		
	--------------------------------------------------------------------------------------------------------------------
	-- isPrefabFile:
	--	Returns True if Filename matches the Prefabs list
	--------------------------------------------------------------------------------------------------------------------
	fn isPrefabFile filename = 
	(
		local outVal = false
		local checkFilename = toLower (RsMakeSafeSlashes filename)
		
		if (doesFileExist RsRefData.PrefabCfgFile) do 
		(
			local readFile = (replace_CRLF_with_LF ((dotNetClass "System.IO.File").ReadAllText RsRefData.PrefabCfgFile)) as stringStream
	
			local startReading = false
			local keepReading = true
			while keepReading and not eof readFile do 
			(
				thisLine = readLine readFile
				
				case of 
				(
					(thisLine == ""):()		-- Ignore empty lines
					(thisLine[1] == "#"):()	-- Ignore hashed lines
					(thisLine == "[files]"):	-- Start files-list
					(
						startReading = true
					)
					(startReading and (thisLine[1] == "[")):	-- Stop reading after files
					(
						keepReading = false
					)
					startReading: -- Filenames
					(
						thisLine = toLower (RsMakeSafeSlashes thisLine)
						
						-- Returns True if filename matches this line:
						if (matchpattern checkFilename pattern:(thisLine + "*")) do 
						(
							keepReading = false
							outVal = true
						)
					)
				)
			)
		)
		
		outVal
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- GetPrefabFiles:
	--	Gets list of files defined by Prefabs.txt
	--------------------------------------------------------------------------------------------------------------------
	fn getPrefabFiles = 
	(
		local outArray = #()
		
		if (doesFileExist RsRefData.PrefabCfgFile) do 
		(
			local readFile = (replace_CRLF_with_LF ((dotNetClass "System.IO.File").ReadAllText RsRefData.PrefabCfgFile)) as stringStream
	
			local startReading = false
			local keepReading = true
			local thisLine, lastChar
			while keepReading and not eof readFile do 
			(
				thisLine = readLine readFile
				
				case of 
				(
					(thisLine == ""):()		-- Ignore empty lines
					(thisLine[1] == "#"):()	-- Ignore hashed lines
					(thisLine == "[files]"):	-- Start files-list
					(
						startReading = true
					)
					(startReading and (thisLine[1] == "[")):	-- Stop reading after files
					(
						keepReading = false
					)
					startReading: -- Filenames
					(
						lastChar = thisLine[thisLine.count]
						if (lastChar == "/") or (lastChar == "\\") then 
						(
							-- Add folder-contents to list
							join outArray (RsFindFilesRecursive thisLine "*.max")
						)
						else 
						(
							-- Add file to list:
							append outArray thisLine
						)
					)
				)
			)
			
			outArray = for filename in outArray collect (RsMakeSafeSlashes filename)
		)
		
		outArray
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- GetCacheFileName:
	--	Supplies cache-file path suitable for given source-file path
	--------------------------------------------------------------------------------------------------------------------
	fn getCacheFileName sourceFilePath = 
	(
		-- Strips drive-letter & file-extension
		local shorterPath = (substring sourceFilePath 4 (sourceFilePath.count - 7))

		RSrefData.dataCacheDir + (RsFileSafeString shorterPath) + ".txt"
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- GetFileObjList:
	--	Supplies object-list for a maxfile, obtained from merging object-list node
	--	(or cache-file where possible)
	--------------------------------------------------------------------------------------------------------------------
	fn getFileObjList filename meshChangeTimes: matChangeTimes: onlyGetFromNode:false debugFuncSrc:"[undefined]" debugTabs:"" = 
	(
		-- Load data from cache-file, if it exists; reading data from maxfiles is slower than reading from textfiles
		local updateCacheFile = True
		
		local noNodeFound = true
		
		-- Create blank data-store node ready to load data from cache if needed
		local HideState = hideByCategory.helpers -- Creating new helper will turn this option off, if it's currently turned on
		loadDataStoreNode = ::gRsRefStore.CreateStoreNode (RSrefData.objDataStoreNodeName + "cacheLoad_")
		hideByCategory.helpers = HideState
		
		-- Keep track of layers currently in scene, so that merged-in extras can be deleted later:
		local layersBefore = for n = 1 to (layerManager.count - 1) collect (layerManager.getLayer n).name
		
		-- Create hash-value for function's options:
		local optionsHash = GetHashValue #(onlyGetFromNode as String) 1
		
		-- Get object-list from cached list
		--	If this fails, get list from maxfile instead
		local getFromMaxfileInstead = not (loadDataStoreNode.LoadCacheFile filename optionsHash:optionsHash)
		
		-- Name-cache files with no parameter-names saved are from files without a valid cache-node object:
		if not getFromMaxfileInstead and ((loadDataStoreNode.paramNames).count != 0) do 
		(
			noNodeFound = false
		)
		
		-- Load info from maxfile if cache-file wasn't found
		if getFromMaxfileInstead do 
		(
			if RSrefFunctionDebug do 
				(format "%\tMerging in data-store obj: %\n" debugTabs filename)
			local mergeSuccess = false

			-- Merge in data-store object from maxfile, containing object-list and last-changed lists for meshes and materials
			maxFilingWas = RSmaxfilingNow; RSnonUserMergeWas = RSnonUserMerge; RSnonUserMerge = RSmaxfilingNow = True

			try 
			(
				mergeSuccess = mergeMAXFile filename #(RSrefData.objDataStoreNodeName) #mergeDups #renameMtlDups #noRedraw quiet:True missingExtFilesAction:#logmsg missingDLLsAction:#logmsg
			)
			catch
			(
				gRsUlog.LogError ("Failed to merge object-list data from file: recommend getting earlier version, and restarting Max: " + filename)
				mergeSuccess = false
			)
			RSnonUserMerge = RSnonUserMergeWas; RSmaxfilingNow = maxFilingWas

			-- If a store-node was merged in, use that; otherwise, load file's object-list
			local newDataStoreNode = getNodeByName RSrefData.objDataStoreNodeName
			if (::gRsRefStore.isStoreNode newDataStoreNode) do 
			(
				if RSrefFunctionDebug do (format "%\t\t[Attrib-store nodeobject found..." debugTabs)
				
				-- Don't use merged-in data-node if its version-number doesn't match this script's version
				if (newDataStoreNode.saveVersion == RSrefUpdateCacheVersion) then 
				(
					if RSrefFunctionDebug do (format " Version-number okay! (%)]\n" RSrefUpdateCacheVersion)
					
					delete loadDataStoreNode
					loadDataStoreNode = newDataStoreNode
					getFromMaxfileInstead = false
					noNodeFound = false
				)
				else
				(
					if RSrefFunctionDebug do (format " Version-number mismatch: (% instead of %)]\n" newDataStoreNode.saveVersion RSrefUpdateCacheVersion)
					delete newDataStoreNode
				)
			)
			
			if getFromMaxfileInstead and not onlyGetFromNode do 
			(
				if RSrefFunctionDebug do (format "%\t\t[Valid attrib-store nodeobject not found, reading maxfile's object-list instead]\n" debugTabs)

				maxFilingWas = RSmaxfilingNow; RSnonUserMergeWas = RSnonUserMerge; RSnonUserMerge = RSmaxfilingNow = True
				try 
				(
					loadDataStoreNode.itemNames = getMAXFileObjectNames filename quiet:True missingDLLsAction:#logmsg
				)
				catch 
				(
					mergeSuccess = false
				)

				RSnonUserMerge = RSnonUserMergeWas; RSmaxfilingNow = maxFilingWas

				-- Use maxfile's time-hash as last-changed time for file's objects
				local mapTimeHash = getHashValue (getFileModDate filename) 1
				local timesList = for n = 1 to 2 collect (for n = 1 to loadDataStoreNode.itemNames.count collect mapTimeHash)
				
				loadDataStoreNode.storeData #("ObjMeshChanged","ObjMatChanged") timesList
			)

			if (not mergeSuccess) do 
			(
				if RSrefFunctionDebug do 
					(format "%\tFailed to load store-node from file: %\n" debugTabs filename)
			)
			
			-- Generate a cache-file for newly-loaded data (or empty list to show that load failed)
			loadDataStoreNode.saveCacheFile filename
		)

		if RSrefFunctionDebug do (format "%\t[%]: " debugTabs filename)

		-- Add the filename to the store-node's name, just in case it falls over mid-job
		loadDataStoreNode.name += (filenameFromPath filename)

		if RSrefFunctionDebug do (format "[Reading obj-change list-node]\n")

		local objNames = loadDataStoreNode.itemNames as array
		
		if meshChangeTimes != unsupplied do 
		(
			join meshChangeTimes (loadDataStoreNode.GetParamValues "ObjMeshChanged" Type:Integer)
		)
		if matChangeTimes != unsupplied do 
		(
			join matChangeTimes (loadDataStoreNode.GetParamValues "ObjMatChanged" Type:Integer)
		)

		-- Clean away the store-node
		if (isValidNode loadDataStoreNode) do (delete loadDataStoreNode)
		
		-- Remove any layers brought in with last merge:
		local layersNow = for n = 1 to (layerManager.count - 1) collect (layerManager.getLayer n).name
		for layerName in layersNow where ((findItem layersBefore layerName) == 0) do (layerManager.deleteLayerByName layerName)

		-- Return the file's object-list, or undefined:
		if (onlyGetFromNode and noNodeFound) then 
		(
			return undefined 
		)
		else 
		(
			return objNames
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- CheckForUpdates:
	--	Gets model last-updated times from merged-in data-store node,
	--	or cache-file (if available and up-to-date)
	--------------------------------------------------------------------------------------------------------------------
	fn checkForUpdates maxFileNum fullReload:False debugFuncSrc:"[undefined]" debugTabs:"" = 
	(
		local checkFilename = RSrefData.maxfiles[maxFileNum]
		
		-- 'checkFilename' will be undefined for Prefab files:
		if (checkFilename == undefined) do return OK

		if RSrefFunctionDebug do (format "%[%] => RSrefFuncs.checkForUpdates % fullReload:%\n" debugTabs debugFuncSrc maxFileNum (fullReload as string))
			
		local currentMaxFileTime = getFileModDate checkFilename
		if (RSrefData.maxfileTimes[maxFileNum] == currentMaxFileTime) do 
		(
			if RSrefFunctionDebug do (format "%\t File hasn't changed since last check, skipping\n" debugTabs)
			return OK
		)

		-- List objects that are meant to be sourced from this Maxfile
		-- (based on the metafile they were mentioned in)
		local refDefsFromMetafile = RSrefData.maxfileRefDefs[maxFileNum]
		local refNamesFromMetafile = for ref in refDefsFromMetafile collect (toLower ref.name)

		local meshChangeTimes = #()
		local matChangeTimes = #()
		local refNamesFromFile = RSrefFuncs.getFileObjList checkFilename meshChangeTimes:meshChangeTimes matChangeTimes:matChangeTimes debugFuncSrc:"[checkForUpdates]" debugTabs:(debugTabs + "\t")

		local refsUpdated = #{}
		refsUpdated.count = refDefsFromMetafile.count
		
		local refNamesFromFileLower = for refName in refNamesFromFile collect (toLower refName)

		local refDefName, refDefNum, refDef, emptyMesh
		local refDefMetafileNum = 0

		for refDef in refDefsFromMetafile do 
		(
			refDefMetafileNum += 1
			
			-- Search for this object's name in the database loaded from the metafiles/data-cache:
			refDefMaxNum = findItem refNamesFromFileLower (toLower refDef.name)
			
			if (refDefMaxNum != 0) do 
			(
				-- Lets the badRef check know that this object does exist
				refsUpdated[refDefMetafileNum] = True
				
				-- Use the capitalisations used in the Maxfile, to allow for correct object-merging
				refDef.name = refNamesFromFile[refDefMaxNum]

				-- Check through the object change-times, if found:
				if (meshChangeTimes != undefined) do 
				(
					-- Tag out-of-date refDefs as such
					refDef.meshOutOfDate = 
					(
						(refDef.meshObj == undefined) or 
						(refDef.meshTime == 0) or 
						(refDef.meshTime != meshChangeTimes[refDefMaxNum])
					)
					if refDef.meshOutOfDate do 
					(
						--if RSrefFunctionDebug and (not fullReload) do (format "%\t\tMesh out-of-date: %\n" debugTabs (refDef.name as string))
							
						refDef.meshTime = if RSrefAllowUpdate then meshChangeTimes[refDefMaxNum] else 0
					)
					
					refDef.matOutOfDate = 
					(
						-- (refDef.material == undefined) or 
						(refDef.matTime == 0) or 
						(refDef.matTime != matChangeTimes[refDefMaxNum])
					)
					if refDef.matOutOfDate do 
					(
						--if RSrefFunctionDebug and (not fullReload) do (format "%\t\tMat out-of-date: %\n" debugTabs (refDef.name as string))
						refDef.matTime = if RSrefAllowUpdate then matChangeTimes[refDefMaxNum] else 0
					)
				)
			)
		)

		-- Mark off references that were missing from their Maxfiles' object-lists:
		for refDefNum = -refsUpdated do  
		(
			refDef = refDefsFromMetafile[refDefNum]

			refDef.meshTime = refDef.matTime = 0
			refDef.meshOutOfDate = refDef.matOutOfDate =True
			refDef.meshObj = refDef.material = refDef.altMeshObj = refDef.tintMeshObjs = undefined 
			refDef.badRef = refDef.notFoundInMaxfile = True
			
			if RSrefFunctionDebug do 
				(format "%\t\t[METAFILE-DEFINED MODEL NOT FOUND IN MAXFILE] %\n%\t\t\t%\n" debugTabs (refDef as string) debugTabs RSrefData.maxfiles[refDef.maxfileNum])
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- SetObsoleteRefs:
	-- Sets all refDefs found in 'propSwap.txt' as obsolete:
	--------------------------------------------------------------------------------------------------------------------
	fn setObsoleteRefs = 
	(
		RSrefSettingFuncs.readPropSwapsList()
		
		RSrefData.refs.obsolete = false
		RSrefData.refs.swapData = undefined
		
		local getRefDefByName = RSrefFuncs.getRefDefByName
		
		local ref
		for swapData in RSrefData.swapToData do 
		(
			ref = getRefDefByName swapData.oldName
			
			if (ref != undefined) do 
			(
				ref.swapData = swapData
				ref.obsolete = true
			)
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- SetPaletteNames:
	--	Sets palette-filenames for refDefs (doesn't check files though)
	--------------------------------------------------------------------------------------------------------------------
	fn setPaletteNames refDefs:RSrefData.refs userPalObjNames:#() tintPalObjNames:#() userPalFilenames:#() tintPalFilenames:#() = 
	(
		local refsToSet = for refDef in refDefs where (refDef != undefined) and (refDef.paletteFile == undefined) collect refDef
		
		if (refsToSet.count != 0) do 
		(
			-- Get list of existing tint-filenames, plus searchable object-name lists:
			if (TintPalObjNames.Count == 0) and (userPalObjNames.Count == 0) do 
			(
				join UserPalFilenames (gRsMeshTintFuncs.getPaletteFilenames objNames:userPalObjNames userPals:true)
				join TintPalFilenames (gRsMeshTintFuncs.getPaletteFilenames objNames:tintPalObjNames userPals:false)
			)
			
			for refDef in refsToSet do 
			(
				local userPalFile = refDef.userPalFile
				
				-- Palette-folder depends on whether "User Defined Palette" is ticked or not:
				local palObjNames = if userPalFile then userPalObjNames else tintPalObjNames
				
				local findNum = findItem palObjNames (toLower refDef.name)
				
				if (findNum == 0) then 
				(
					-- File not found in relevant folder:
					refDef.paletteFile = 0
				)
				else 
				(
					local palFilenames = if userPalFile then userPalFilenames else tintPalFilenames
					refDef.paletteFile = palFilenames[findNum]
				)
			)
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- GetPaletteCounts:
	--	Get & set palette-counts for all refdefs, 
	--	based on the number of non-null rows in their palette-file (if found)
	--	(Palette-list arguments are used to allow recursions to reuse filename-lists)
	--------------------------------------------------------------------------------------------------------------------
	fn getPaletteCounts refDefs:RSrefData.refs userPalObjNames:#() tintPalObjNames:#() userPalFilenames:#() tintPalFilenames:#() = 
	(
		-- Set palette-filenames for refdefs:
		RsRefFuncs.setPaletteNames refDefs:refDefs userPalObjNames:userPalObjNames tintPalObjNames:tintPalObjNames userPalFilenames:userPalFilenames tintPalFilenames:tintPalFilenames
		
		-- Ignore refdefs whose palette-names have been set to non-strings:
		for refDef in refDefs where (isKindOf refDef.paletteFile String) collect 
		(
			local paletteCount = 0
			
			if not refDef.userPalFile then 
			(
				-- Non user-defined palette-files only ever contain one unique palette:
				paletteCount = 1
			)
			else 
			(
				-- Read user-defined palette-file:
				local bmpFromFile = openBitMap refDef.paletteFile
				
				if (bmpFromFile != undefined) do 
				(
					local nullColour = RsTintPaletteNullColour as point3
					local newPalCount = 1
					
					local bmpWidth = bmpFromFile.width
					local defaultPal = (getPixels bmpFromFile [0,0] bmpWidth)
					defaultPal = for clr in defaultPal collect (clr as point3)

					-- Find number of colours in palette:
					local palWidth
					
					-- Set palWidth to index of last found non-null colour:
					for clrNum = 1 to bmpWidth while (palWidth == undefined) do 
					(
						if (distance defaultPal[clrNum] nullColour < 0.001) do 
						(
							palWidth = clrNum
							defaultPal.count = bmpWidth
						)
					)
					if (palWidth == undefined) do 
					(
						palWidth = bmpWidth
					)
					
					local paletteFound = True
					local nonDefaultPalFound = False
					for rowNum = 2 to bmpFromFile.height while paletteFound do 
					(
						-- Only need to check first pixel if we know there's multiple non-default palettes:
						local getWidth = if nonDefaultPalFound then 1 else palWidth
						
						local rowPixels = (getPixels bmpFromFile [0,rowNum - 1] getWidth)
						rowPixels = for clr in rowPixels collect (clr as point3)
						local firstPixel = rowPixels[1]

						-- Stop loop if first colour in palette is null-coloured:
						if (distance firstPixel nullColour < 0.001) then 
						(
							paletteFound = False
						)
						else 
						(
							newPalCount = rowNum
							
							-- We want to know if this bitmap contains any different palettes:
							if (not nonDefaultPalFound) do 
							(
								for clrNum = 1 to palWidth while (not nonDefaultPalFound) do 
								(
									if (rowPixels[clrNum] != defaultPal[clrNum]) do 
									(
										nonDefaultPalFound = True
									)
								)
							)
						)
					)
					
					-- Set palette-count as 1 if no non-default palettes were found:
					if nonDefaultPalFound then 
					(
						paletteCount = newPalCount
					)
					else 
					(
						paletteCount = 1
					)
					
					close bmpFromFile
				)
			)
			
			-- Set refdef's palette-count:
			refDef.paletteCount = paletteCount
			
			-- Get palette-counts for ref's drawablelod refs too:
			RsRefFuncs.getPaletteCounts refDefs:refDef.drawableLodRefs userPalObjNames:userPalObjNames tintPalObjNames:tintPalObjNames userPalFilenames:userPalFilenames tintPalFilenames:tintPalFilenames
		)
		
		-- Collect and return palette-counts:
		return paletteCount
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- SetTintMeshes:
	--	Generate tinted meshes for refDefs, used to show tinted instances in Max
	--------------------------------------------------------------------------------------------------------------------
	fn setTintMeshes refDefs:RSrefData.refs clearAll:false debugFuncSrc:"[undefined]" = 
	(
		if RSrefFunctionDebug do 
			(format "[%] => RSrefFuncs.setTintMeshes refDefs:% clearAll:%\n" debugFuncSrc refDefs.count clearAll)
		
		if clearAll do 
		(
			refDefs.tintMeshObjs = undefined
			return true
		)
		
		RsRefFuncs.setPaletteNames refDefs:refDefs

		-- Filter to suitable refs:
		refDefs = for refDef in refDefs where (refDef != undefined) and (refDef.meshObj != undefined) and (isKindOf refDef.paletteFile string) collect refDef

		if (refDefs.count == 0) do return False
	
		pushPrompt "RSrefs: Generating tinted meshes"
		
		local nullColour = RsTintPaletteNullColour as point3
		local tintChannel = gRsMeshTintFuncs.tintChannel

		for refDef in refDefs do 
		(
			local paletteFile = refDef.paletteFile
			local loadedPalettes = #()
			local hasTintChan = (meshop.getmapsupport refDef.meshObj.mesh tintChannel)
			
			if RSrefFunctionDebug do 
				(format "  setTintMeshes: % [tint-channel: %]\n" refDef.name hasTintChan)
			
			-- Load palettes from file:
			if hasTintChan and (doesFileExist paletteFile) do 
			(
				loadedPalettes = gRsMeshTintFuncs.loadPalettesFromFile paletteFile justFirst:(not refDef.userPalFile)
			)

			-- Skip tint-mesh generation if mesh has no tintChannel, or palette-file doesn't exist:
			if (loadedPalettes.count != 0) do 
			(
				local refMesh = refDef.meshObj.mesh
				refDef.tintMeshObjs = #()
				
				-- Get palette-index list from refmesh, and convert from zero-based indexes:
				local tempPalFilename = gRsMeshTintFuncs.getPaletteFilename objName:refDef.name temp:true checkPath:false
				
				-- Remove temp-palette if it exists from earlier!
				if (doesFileExist tempPalFilename) do 
				(
					setFileAttribute tempPalFilename #readOnly false						
					deletefile tempPalFilename
				)
				
				local palIndexes = rexGenerateColourPalette #(refMesh) gRsMeshTintFuncs.paletteWidth gRsMeshTintFuncs.paletteMinWidth tempPalFilename
				palIndexes = for idx in palIndexes collect (idx + 1)
				
				-- Load regenerated palette:
				local currentPalette = (gRsMeshTintFuncs.loadPalettesFromFile tempPalFilename justFirst:True)
				deletefile tempPalFilename
				
				-- Convert all palettes to Point3 instead of Colour:
				for palList in #(loadedPalettes, currentPalette) do 
				(
					for pal in palList do 
					(
						for n = 1 to pal.count do 
						(
							pal[n] = (pal[n] as point3) / 255.0
						)
					)
				)
				
				local oldPalette = loadedPalettes[1]
				local newPalette = currentPalette[1]
				
				-- If palettes don't match, reorder the vert-index list to match the object's current MeshTint data:
				if (getHashValue oldPalette 1) != (getHashValue newPalette 1) do 
				(
					-- Find old-palette colours that are closest matches to new-palette colours:
					local clrMoveList = for newClr in newPalette collect 
					(
						local dists = for oldClr in oldPalette collect (distance oldClr newClr)
						local findNum = (findItem dists (amin dists))
						findNum
					)

					-- Update palIndexes, pointing new-palette indexes to old-palette ones:
					palIndexes = for oldIdx in palIndexes collect 
					(
						local newIdx = (clrMoveList[oldIdx])
						if (newIdx == 0) or (newIdx == undefined) then oldIdx else newIdx
					)
				)

				local idxUsed = #{}
				for idx in palIndexes do (idxUsed[idx] = true)
				
				-- Collect tri-vert-to-map-vert list, which corresponds with palIndexes:
				local meshVertIdxList = #()
				local mapTriVerts = for triNum = 1 to refMesh.numFaces collect (RsMeshGetMapFace refMesh tintChannel triNum)
				for item in mapTriVerts do (join meshVertIdxList item)
				
				local numMapVerts = meshOp.getNumMapVerts refMesh tintChannel
				
				-- Create new TintMeshObjs, and apply palette-data to each:
				for palNum = 1 to refDef.paletteCount do 
				(
					-- Create mesh-copy to be edited:
					local tintMeshObj = createInstance Editable_Mesh
					tintMeshObj.mesh = copy refDef.meshObj.mesh
					append refDef.tintMeshObjs tintMeshObj
					
					local tintMesh = tintMeshObj.mesh						
					
					-- Don't set colour for individual verts more than once:
					local vertsSet = #{}
					vertsSet.count = numMapVerts
					
					local setPalette = loadedPalettes[palNum]
					
					-- Apply palette-colours per vertex:
					for mapVertIdx = 1 to meshVertIdxList.count do
					(
						local mapVertNum = meshVertIdxList[mapVertIdx]
						
						if not vertsSet[mapVertNum] do 
						(
							local palIdx = palIndexes[mapVertIdx]
							local tintClr = setPalette[palIdx]

							meshOp.setMapVert tintMesh tintChannel mapVertNum tintClr
							vertsSet[mapVertNum] = true
						)
					)
				)
			)
		)
		
		popPrompt()
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- GetFilenameData:
	--	Make a list of all RSref-source maxfiles and metafiles:
	--------------------------------------------------------------------------------------------------------------------
	fn getFilenameData includeMissing:false = 
	(
		-- Abort if content-tree failed to load for some reason:
		if (RsContentTree.contentTreeHelper == undefined) do 
		(
			format "Warning: Project's content-tree is undefined!\n"
			return #()
		)
		
		struct mapFileItem (Name, MetafilePath, MaxPath, MapType, IsDLC)

		-- Get content-tree nodes for all scenes in current project:
		local mapFileNodes = RsContentTree.ContentTreeHelper.GetAllMapExportNodes()
		
		local mapPathInfo = for mapMaxNode in mapFileNodes collect 
		(
			local mapItem = dontCollect
			
			local maptype, mapMaxfile, mapName, metafilepath
			
			case of 
			(
				-- Only read certain maptypes:
				(	
					mapType = (RsContentTree.GetMapType mapMaxNode) as name
					
					not (RsRefFuncs.isRefMapType mapType)
				):
				(
					/*
					if RSrefFunctionDebug do 
						(format "\tInvalid maptype: % (%)\n" maptype mapMaxNode.Name)
					*/
				)
				-- Don't include maps that have no existing maxfile (unless includeMissing is active)
				(	
					mapName = mapMaxNode.Name
					mapMaxfile = mapMaxNode.AbsolutePath
					
					(not includeMissing) and (not doesFileExist mapMaxfile)
				):
				(
					--if RSrefFunctionDebug do 
						(format "\tMaxfile not found: %\n" mapMaxfile)
				)
				-- Don't use maps with no metafile (unless includeMissing is active)
				(
					local zipNode = RsContentTree.GetMapExportZipNode mapMaxNode
					local xmlNode = RsContentTree.GetMapExportSceneXMLNode zipNode
					metafilepath = xmlNode.AbsolutePath
					
					(not includeMissing) and (not doesFileExist metafilepath)
				):
				(
					--if RSrefFunctionDebug do 
						(format "\tXML not found: %\n" metafilepath)
				)
				default: 
				(
					-- That map-node passed muster, so let's collect it:
					
					-- Is this a DLC file?
					local DlcProj = (RsContentTree.GetDLCProject mapMaxfile)
					local IsDLC = (DlcProj != undefined) and (DlcProj.IsDLC)
					
					mapItem = mapFileItem name:(toLower mapName) MetafilePath:metafilepath MaxPath:mapMaxfile MapType:mapType IsDLC:IsDLC
				)
			)
			
			mapItem
		)
		
		-- Sort metafiles alphabetically
		fn mapInfoSort v1 v2 = 
		(
			stricmp v1.name v2.name
		)
		qsort mapPathInfo mapInfoSort
		
		return mapPathInfo
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- GetSourceFiles:
	--	Make a list of all RSref sourcefiles
	--------------------------------------------------------------------------------------------------------------------
	fn getSourceFiles fromConfig:false = 
	(
		local sourceFiles = #()
		
		if fromConfig or RSrefData.notLoaded then 
		(
			-- If RSref database hasn't been loaded, work out what the map sourcefiles are:
			for mapData in (RSrefFuncs.getFilenameData includeMissing:true) do 
			(
				append sourceFiles mapData.maxPath
				append sourceFiles mapData.metafilePath
			)
		)
		else 
		(
			-- If RSref database has been loaded, get the existing sourcefile-lists:
			for n = 1 to RSrefData.maxfiles.count do 
			(
				append sourceFiles RSrefData.maxfiles[n]
				append sourceFiles RSrefData.metafiles[n]
			)
		)

		-- Add the non-level sourcefiles:
		join sourceFiles RsRefData.NonMapFiles
		
		return sourceFiles
	),
	
	fn loadSceneXml filename = 
	(
		-- Do garbage-collect before opening xml-file (to avoid scenexml-load issue seen in bug 1908077)
		(
			gc light:true
			(dotnetclass "system.gc").collect()
		)
		
		try 
		(
			gRsUlog.LogMessage ("Opening XML file: " + filename)
			
			local LoadOptions = (dotnetclass "RSG.SceneXml.LoadOptions").Objects
			local ct = RsContentTree.ContentTreeHelper.ContentTree
			local cth = RsContentTree.ContentTreeHelper		
			return (dotnetobject "RSG.SceneXml.Scene" ct cth Filename LoadOptions True)
		)
		catch 
		(
			gRsUlog.LogError ("Exception while loading XML file: " + filename)
			return false
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- ReadObjDefMetafile:
	--	Read object-definitions from xml metafiles:
	--------------------------------------------------------------------------------------------------------------------
	fn ReadObjDefMetafile MapNum = 
	(
		local ReadFilePath = RSrefData.Metafiles[MapNum]
		local MapType = RSrefData.MapTypes[mapNum]
		
		if RSrefFunctionDebug do 
			(format "\t\t%, %\n" readFilePath mapType)

		local sceneXml = RsRefFuncs.loadSceneXml readFilePath
		if (sceneXml == false) do (return false)

		local newRefList = #()
		
		local readElems = sceneXml.objects

		if (readElems == undefined) then 
		(
			format "RSref prop-list read failed: sceneXml.objects undefined for %!\nI recommend restarting Max\n" readFilePath
		)
		else 
		(
			local idxAllowNonUniScale = getattrindex "Gta Object" "Allow Non-Uniform Scaled Instances"
			local defAllowNonUniScale = getAttrDefault "Gta Object" idxAllowNonUniScale
			
			local idxChildLodDistance = getattrindex "Gta Object" "Child LOD distance"
			local defChildLodDistance = getAttrDefault "Gta Object" idxChildLodDistance
			
			local idxTags = GetAttrindex "Gta Object" "Tags"
			local tagDefValue = getAttrDefault "Gta Object" idxTags
			
			local isBuildingXrefsFile = matchPattern readFilePath pattern:"*building_xrefs.*"
			
			local isInterior = (mapType == #interior)
			local isContainerLod = (mapType == #lod_container)
			local isContainer = isContainerLod
			
			-- Container-file objects are all children of the container-helper:
			if isContainer and (readElems[1] != undefined) do 
			(
				readElems = readElems[1].children
			)
			
			-- Is this a ComboLodder source-mesh?
			--	'val' allows this to re-use result from previous function-run
			fn isSlodMeshFunc objElem val = 
			(
				if (val != undefined) then val else
				(
					(objElem.SceneLinks.ContainsKey (RsObjLinkFuncs.GetChannelEnumByName "CombinerMesh")) --and ((objElem.SceneLinks.Item "CombinerMesh").Children.Count != 0)
				)
			)
			
			struct tempLodData (drawableChildGuid = 0, combinerParentGuid = 0, combinerChildGuids = #())
			
			for objElem in readElems do 
			(
				local isAnimProxy = false
				local isSlodMesh
				
				if 
				(
					-- Ignore DontExport objects, unless they're ComboLodder source-props:
					((not objElem.DontExport()) or (isSlodMesh = isSlodMeshFunc objElem undefined)) and 
					(
						case of 
						(
							isInterior:(objElem.IsMilo())
							isContainerLod:((objElem.IsObject()) and (not objElem.hasLodChildren()))
							default:
							(
								-- Ignore refs and shadow-meshes:
								(not objElem.IsRefObject()) and (not objElem.IsInternalRef()) and (not objElem.IsXRef()) and (not objElem.HasShadowMeshLink()) and 
								(
									-- Ignore stated-anim objects, but allow stated-anim proxies:
									(
										(objElem.IsObject()) and (not objElem.IsStatedAnim())
									) or 
									(isAnimProxy = objElem.IsAnimProxy())
								)
							)
						)
					)
				) 
				do 
				(
					-- Create new reference-definition:
					local guid = objElem.guid.toString()
					local newRefDef = RSrefDef name:objElem.name guid:guid
					
					-- Temporarily use this value to store lod-guids:
					newRefDef.comboLod = tempLodData()
		
					-- Milo mesh will be loaded from the MiloTri object instead:
					if isInterior do newRefDef.name += "_milo_"
					
					-- ContainerLod refs store their original source-file positions, and aren't shown in browser.
					-- Child-lod distance is loaded for these objects, for use with ComboLodder.
					if isContainerLod do 
					(
						newRefDef.childLodDistance = objElem.getAttribute "Child LOD distance" defChildLodDistance
						newRefDef.sourceXform = RSrefFuncs.convertSceneXmlMatrix objElem.nodeTransform
						newRefDef.isBrowsable = false
					)
					
					-- Get various other object-properties:
					newRefDef.isDynamic = objElem.isDynObject()
					
					if newRefDef.isDynamic then 
					(
						newRefDef.isFragment = objElem.isFragment()
					)
					else 
					(
						-- Non-dynamics can have non-uniform scale:
						newRefDef.allowNonUniScale = objElem.getAttribute "Allow Non-Uniform Scaled Instances" defAllowNonUniScale
					)
					
					-- Get object tags:
					local getTags = objElem.getAttribute "tags" tagDefValue
					if (getTags != undefined) do 
					(
						newRefDef.tags = filterstring (toLower getTags) ", "
					)
					
					-- These steps aren't required if object has no child-objects:
					if (objElem.children.count != 0 or undefined!=objElem.SkeletonRoot) do 
					(
						local hasScenario = false
						for childObj in objElem.children while not hasScenario do 
						(
							hasScenario = childObj.Is2dfxSpawnPoint()
						)
						newRefDef.hasScenario = hasScenario
						
						newRefDef.hasLights = objElem.hasLights()
					)
					
					-- LOD-refs are collected and can be created, but are only browsable if sourced from the Building Xrefs file:
					local lodDrawable = objElem.HasDrawableLODChildren()
					if lodDrawable or objElem.HasLODChildren() do 
					(
						newRefDef.isLOD = true
						newRefDef.isBrowsable = isBuildingXrefsFile
						
						-- Get data for drawable-lod chain:
						if lodDrawable do 
						(
							local lodElem = objElem.SceneLinks.Item (RsObjLinkFuncs.GetChannelEnumByName "Drawable_LOD")
							local lodChildren = for lodChild in lodElem.Children where (lodChild != undefined) collect lodChild
							
							if (lodChildren.count != 0) do 
							(
								newRefDef.comboLod.drawableChildGuid = lodChildren[1].guid.toString()
							)
						)
					)
					
					-- Does this object have ComboLodder link-data?
					-- (isSlodMeshFunc function re-uses earlier test's result, if used earlier)
					if (isSlodMeshFunc objElem isSlodMesh) do 
					(
						local lodElem = objElem.SceneLinks.Item (RsObjLinkFuncs.GetChannelEnumByName "CombinerMesh")
						
						-- Get first link-parent's guid, if object has one:
						local lodParent = lodElem.parent
						if (lodParent != undefined) do 
						(
							newRefDef.comboLod.combinerParentGuid = lodParent.guid.toString()
						)
						
						for lodChild in lodElem.children where (lodChild != undefined) do 
						(	
							append newRefDef.comboLod.combinerChildGuids (lodChild.guid.toString())

							-- Set these values if newRefDef has any ComboLod link-children:
							newRefDef.isLOD = true
							newRefDef.isBrowsable = false
						)
					)
					
					-- Only check this for prime browsable refs:
					if newRefDef.isBrowsable do 
					(
						newRefDef.userPalFile = objElem.getAttribute "User Defined Palette" False
					)						
					
					case of 
					(
						isAnimProxy:(newRefDef.objType = #anim)
						isInterior:(newRefDef.objType = #milo)
						isContainerLod:(newRefDef.objType = #containerLod)
					)
					
					append newRefList newRefDef
				)
			)
			
			readElems = undefined
		)
		
		-- Clear XML-value before garbage-collect
		sceneXml = undefined
		
		-- Set maxfile-nums:
		newRefList.maxfileNum = mapNum
		
		-- Process tag-string data:
		local tagsList = RsRefData.tags
		local tagsRefsList = RsRefData.tagRefs
		for ref in newRefList do 
		(
			for tag in ref.tags do 
			(
				local tagNum = findItem tagsList tag
				
				if (tagNum == 0) do 
				(
					append tagsList tag
					append tagsRefsList #()
					tagNum = tagsList.count
				)
				
				append tagsRefsList[tagNum] newRefDef
			)
		)

		-- Add lod-refs to refs:
		local refGuids = for ref in newRefList collect ref.guid
		
		for ref in newRefList do 
		(
			-- Combo-Lod source-mesh:
			if (ref.comboLod.combinerChildGuids.count != 0) do 
			(
				ref.isBrowsable = undefined -- Don't add this ref to main ref-list
		
				-- A slod-source model can have two CombinerMesh parents,
				-- The higher-def model, and a non-billboard alternative model for use with rotated instances
				for guid in ref.comboLod.combinerChildGuids do 
				(
					local childNum = findItem refGuids guid
					
					if (childNum != 0) do 
					(
						local hiDefRef = newRefList[childNum]
						
						-- SlodRef 1 is first parent, so has matching Parent Guid
						-- SlodRef 2 is the second one (the Tiltable Alternative mesh)
						local slodIdx = if (hiDefRef.comboLod.combinerParentGuid == ref.guid) then 1 else 2
						
						if (hiDefRef.slodRefs.count == 0) do 
						(
							hiDefRef.slodRefs = #(#())
						)
						
						hiDefRef.slodRefs[1][slodIdx] = ref
					)
				)
			)
			
			-- Drawable-Lod parent:
			if (ref.comboLod.drawableChildGuid != 0) do 
			(
				ref.isBrowsable = undefined -- Don't add this ref to main ref-list
				
				local childNum = findItem refGuids ref.comboLod.drawableChildGuid
				
				if (childNum != 0) do 
				(
					newRefList[childNum].drawableLodRefs = #(ref)
				)
			)
		)
		
		-- Flatten lod-ref hierarchies to lists:
		for ref in newRefList where not ref.isLOD do 
		(
			-- ComboLod sources:
			local refSlods = ref.slodRefs

			if (refSlods.count != 0) do 
			(
				local nextRef = refSlods[1][1]
				
				while (nextRef != undefined) do 
				(
					if (nextRef.slodRefs.count == 0) then 
					(
						nextRef = undefined
					)
					else 
					(
						-- Filter out undefined slodrefs (although that probably won't happen)
						local addSlods = for slodRef in nextRef.slodRefs[1] where (slodRef != undefined) collect slodRef
						append refSlods addSlods
						nextRef = addSlods[1]
					)
				)
			)
			
			-- Drawable-Lod:
			if (ref.drawableLodRefs.count != 0) do 
			(
				local nextRef = ref.drawableLodRefs[1]
				
				while (nextRef != undefined) do 
				(
					nextRef = nextRef.drawableLodRefs[1]
					
					if (nextRef != undefined) do 
					(
						append ref.drawableLodRefs nextRef
					)
				)
			)
		)
		
		-- Clear temp data, to allow value to be used by ComboLodder for its own purposes:
		newRefList.comboLod = undefined
		
		-- Set drawable-lod refs to not have drawable-lod children (we only need to keep the hd-ref's flat list)
		-- Apply HD-object's flags to lod-refs
		-- Set hdRef value for drawable-lod refs, and drawRef value for hdRefs
		for ref in newRefList where (ref.drawableLodRefs.count != 0) do 
		(
			for subRef in ref.drawableLodRefs do 
			(
				subRef.drawableLodRefs.count = 0
			)
			
			ref.drawableLodRefs.userPalFile = ref.userPalFile
			ref.drawableLodRefs.hdRef = ref
		)
		
		-- Set up maxfile-ref lists:
		RSrefData.maxfileRefDefs[mapNum] = newRefList
		
		-- Don't include lod-sources/drawables in main list (marked by setting ref.isBrowsable to undefined)
		newRefList = for ref in newRefList where (ref.isBrowsable != undefined) collect ref
		
		if (newRefList.Count != 0) do 
		(
			local NewRefNum = RSrefData.Refs.Count
			
			-- Add new objects to main refs-list:
			join RSrefData.refs newRefList
			join RSrefData.refNames (for ref in newRefList collect (toLower ref.name))
			
			-- Set index-numbers for those new refs:
			for ThisRef in NewRefList do 
			(
				ThisRef.Num = (NewRefNum += 1)
			)
		)
		
		-- Mark metafile as loaded:
		RsRefData.LoadedMetaIdxs[mapNum] = True
		
		OK
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- GetSceneMaxfiles:
	--	Returns list of Maxfiles used in scene.
	--	If 'LoadCheck' is true, this function returns 'undefined' if no filenames are used, 
	--	or if any objects have blank filenames - a full sync will be required!
	--------------------------------------------------------------------------------------------------------------------
	fn GetSceneMaxfiles UpdateLists:True LoadCheck:False NewFilesUsed:#() = 
	(
		-- Return-value:
		local FilesUsedInScene = for Filename in NewFilesUsed collect (ToLower (GetFilenameFile Filename))
		
		-- Get list of RSref-objects in scene, collected per objectname:
		RSrefFuncs.setUsedLists debugFuncSrc:"RSrefFuncs.getSceneMaxfiles()" debugTabs:""
		
		-- Get filenames from object params, and find out if any objectname has no known source-filename:
		local HasBlankFilename = False
		
		for ObjList in RSrefData.RefsUsedObjs while (not LoadCheck) or (not HasBlankFilename) do 
		(
			-- Skip objects with unset objectnames, setting 'HasBlankFilename' will be irrelevant for those:
			if (ObjList[1].ObjectName != "") do 
			(
				HasBlankFilename = True
				
				-- If ThisObj has blank filename, check the rest of that objectname's objects:
				for ThisObj in ObjList while (HasBlankFilename) do 
				(
					
					if (ThisObj.Filename == "") then 
					(
						format "Object found with blank filename: %\n" ThisObj.Name
					)
					else 
					(
						-- This object has a valid filename, hooray:
						HasBlankFilename = False
						append FilesUsedInScene (ToLower (GetFilenameFile ThisObj.Filename))
					)
				)
			)
		)
		
		if (HasBlankFilename or (FilesUsedInScene.Count == 0)) then 
		(
			-- Indicate that we ought to do a full database load:
			return undefined
		) 
		else 
		(
			-- Remove duplicates from filename-list:
			return (MakeUniqueArray FilesUsedInScene)
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- doP4Check:
	--	Shows Rsref Perforce-update dialog:
	--------------------------------------------------------------------------------------------------------------------
	fn doP4Check debugFuncSrc:"[undefined]" NewFilesUsed:#() SkipIfNone:False JustMetafiles:False = 
	(
		if RSrefFunctionDebug do 
			(format "[%] => RsRefFuncs.doP4Check JustMetafiles:% (%) [%, %, %]\n" debugFuncSrc JustMetafiles RSrefAllowP4Check RSmaxfilingNow RSnonUserMerge RSrefMidFileEvent)
		
		if (not RSrefAllowP4Check) do return True
		
		-- Get list of all RSref-sourcefiles that have newer versions on server:
		local P4ChangedFiles = RSrefFuncs.P4check()
		if (P4ChangedFiles.Count == 0) do return True
		
		sort P4ChangedFiles
		
		-- Get list of scene's maxfile-paths saved in rsref paramblocks:
		local FilesUsedInScene = RsRefFuncs.GetSceneMaxfiles UpdateLists:True LoadCheck:True NewFilesUsed:NewFilesUsed
		
		-- Sync full database if no defined props are currently in scene, or if any objectname has no filename set on its objects:
		local DoFullSync = (FilesUsedInScene == undefined)
		
		-- Set 'JustMetafiles' if models don't need to be checked:
		JustMetafiles = JustMetafiles or ((NewFilesUsed.Count == 0) and (RsrefData.RefObjs.Count == 0))
		
		local getFilenums = #{}
		getFilenums.count = P4ChangedFiles.count
		
		-- Collect sync-status list, and set ticked:
		local fileStatusList = for fileNum = 1 to P4ChangedFiles.Count collect 
		(
			local filename = P4ChangedFiles[fileNum]
			
			-- Run maxfile-filter first, if used:
			local ThisIsMaxfile = (MatchPattern Filename pattern:"*.max*")
			local TickThisFile = (not JustMetafiles) or (not ThisIsMaxfile)
			
			-- Set filename to sync if it's used by an object in the scene, and isn't on ignore-list:
			if (not DoFullSync) and TickThisFile do 
			(
				-- Don't tick file if it's on ignore-array, which lists filenames that the user has already been asked to sync:
				TickThisFile = (findItem RsRefData.DontAskSyncFilenames filename == 0)
				
				-- Only tick file if it's used in scene
				if TickThisFile do 
				(
					TickThisFile = (findItem filesUsedInScene (toLower (getFilenameFile filename)) != 0)
				)
			)
			
			-- Set ticked-value:
			getFilenums[fileNum] = TickThisFile
			
			local status = if (RsFileExist filename) then
			(
				if (getFileAttribute filename #readOnly) then "out of date" else "writable"
			)
			else
			(
				"not got"
			)
			
			#(filename, status)
		)
		
		-- Skip the dialog if 'SkipIfNone' is active, and no changed files have been auto-ticked:
		if (SkipIfNone) and (GetFilenums.NumberSet == 0) do 
		(
			return RSrefAllowUpdate
		)
		
		-- Get list of maxfile-paths that are initially offered to user:
		local InitialTickedMaxfiles = for n = GetFilenums collect P4ChangedFiles[n]
		InitialTickedMaxfiles = for Filename in InitialTickedMaxfiles where (matchPattern Filename pattern:"*.max*") collect Filename
		
		-- By default, sort filenames so that ticked ones are at start:
		fileStatusList = join (for n = getFilenums collect fileStatusList[n]) (for n = -getFilenums collect fileStatusList[n])
		getFilenums = if (getFilenums.numberSet == 0) then #{} else #{1..getFilenums.numberSet}
		
		local queryText = stringstream ""
		local singular = (P4ChangedFiles.count == 1)
		format "% changed on Perforce since you last synced.\n\nWould you like to download % now?\n\n(rightclick list for more options)" (if singular then "This file has" else "These files have") (if singular then "this file" else "these files") to:queryText

		local checkStates = #{1}
		
		local queryVal = RsQueryBoxMultiBtn (queryText as string) title:"Updated RSref-files found on Perforce:" timeout:15 width:540 \ 
			labels:#("Yes", "No", "No (for rest of session)", "Cancel RsRef Load") defaultBtn:2 cancelBtn:4 \ 
			tooltips:#("Update RSref sourcefiles from Perforce", "Don't update RSref sourcefiles from Perforce", "Don't update RSref sourcefiles from Perforce,\nand don't ask again for this Max session", "Cancel loading Rsrefs") \ 
			listCheckStates:getFileNums listItems:fileStatusList listTitles:#("Sync", "Filename", "Status") \ 
			checkLabels:#("Sync tint-palettes (all)") checkStates:checkStates
		
		case queryVal of 
		(
			1: -- Yes:
			(
				local getFilenames = for fileNum = getFilenums collect fileStatusList[fileNum][1]
				
				-- Add tint-palettes and lod-tints to sync-list:
				if checkStates[1] do 
				(
					append getFilenames (gRsMeshTintFuncs.tintPalsPath + "...")
					append getFilenames ((RsConfigGetTextureSourceDir core:True) + "Props/Prop_Lods/lod_textures/Prop_Lod*.*")
				)
				
				if (getFilenames.count != 0) do 
				(
					-- Stop Rsrefs-load if sync is cancelled:
					RSrefAllowUpdate = gRsPerforce.syncChanged getFilenames clobberAsk:true silent:true progressTitle:"Syncing RsRef files..."
				)
				
				RSrefAllowP4Check = true
			)
			2:() -- No
			3: -- No, for session:
			(
				RSrefAllowP4Check = false
			)
			4: -- Cancel:
			(
				-- Stop Rsrefs-load:
				RSrefAllowUpdate = false
			)
		)
		
		if (RSrefAllowUpdate) do 
		(
			-- Add offered maxfiles to array, to stop them being offered for sync again for this scene:
			join RsRefData.DontAskSyncFilenames InitialTickedMaxfiles
		)
		
		return RSrefAllowUpdate
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- LoadMetadataIdxs:
	--	If we want to access the full Rsref database, but have only loaded minimal files so far, 
	--	this will fill in the blanks.  Returns 'False' if load is cancelled.
	--------------------------------------------------------------------------------------------------------------------
	fn LoadMetadataIdxs IdxsToLoad:(-RsRefData.LoadedMetaIdxs) DoSync:True debugFuncSrc:"[undefined]" = 
	(
		if RSrefFunctionDebug do 
			(format "[%] => RSrefFuncs.LoadMetadataIdxs IdxsToLoad:%\n" debugFuncSrc (IdxsToLoad as string))
		
		-- Get metafile indexes that haven't been loaded
		local ToLoadCount = IdxsToLoad.NumberSet
		
		-- Skip processing if all metafiles have already been loaded:
		if (ToLoadCount == 0) do return True
		
		-- Sync these metafiles, if required:
		if DoSync do 
		(
			local SyncMaxFileNames = for MaxFileNum in IdxsToLoad collect RsRefData.AllMaxFiles[MaxFileNum]
			local SyncSuccess = RsRefFuncs.doP4Check debugFuncSrc:"RSrefFuncs.LoadMetadataIdxs()" NewFilesUsed:SyncMaxFileNames JustMetafiles:True SkipIfNone:True
			
			-- Don't check these files again the next time LoadModels asks for them:
			if SyncSuccess do 
			(
				RsRefData.DontAskSyncMetaIdxs += (IdxsToLoad as BitArray)
			)
		)
		
		local LogMsg = (StringStream "")
		format "Reading % RSref Xml%" ToLoadCount (if (ToLoadCount == 1) then "" else "s") To:LogMsg
		LogMsg = (LogMsg as string)
		gRsUlog.LogMessage LogMsg
		format "* %\n" LogMsg
		
		progressStart "RSrefs: Reading object data"		
		
		local LoadNum = 1
		local MemWas = 0
		local NotCancelled = True
		
		undo off 
		(			
			for MapNum in IdxsToLoad while (NotCancelled = progressUpdate (100.0 * LoadNum / ToLoadCount)) do 
			(
				LoadNum += 1
				
				-- Load metafile-data into Rsref database:
				RSrefFuncs.ReadObjDefMetafile MapNum
			)
		)
		
		ProgressEnd()
		
		format "  (%/% RSref Xmls are currently loaded)\n" (RsRefData.LoadedMetaIdxs.NumberSet) (RsRefData.LoadedMetaIdxs.Count)
		
		return NotCancelled
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- LoadRefDefData:
	--	Generate reference definitions from metafiles:
	--		Will load data from RSrefStore object if it exists, for files that haven't changed.
	--		Works out which models need updating.
	--------------------------------------------------------------------------------------------------------------------
	fn loadRefDefData doP4Update:true LoadAllRefs: debugFuncSrc:"[undefined]" = 
	(
		-- Kill the notify-popup if it's currently asking if the RsRef system should be turned on:
		if (RsNotifyPopUp_func as string == "activateSystem()") do 
		(
			RsNotifyPopUp_cleanup()
		)
		
		local fullLoadStart = timestamp()
		
		gRsUlog.init "RSrefs" appendToFile:false
		
		local NotCancelled = true
		
		if RSrefFunctionDebug do 
			(format "[%] => RSrefFuncs.loadRefDefData()\n" debugFuncSrc)
		
		-- Don't continue if database has already been activated:
		if (not RSrefData.notLoaded) do return true

		if RSrefFunctionDebug do 
			(format "doP4Update??? doP4Update:% notLoaded:% RSrefAllowP4Check:%\n" doP4Update RSrefData.notLoaded RSrefAllowP4Check)
		
		-- See if any local sourcefiles are out-of-date (only do this if none have been loaded yet)
		if (doP4Update) and (RSrefAllowP4Check) and (RSrefData.LoadedMetaIdxs.NumberSet == 0) do 
		(
			NotCancelled = RsRefFuncs.doP4Check debugFuncSrc:"RSrefFuncs.loadRefDefData()"
		)
		
		-- Quit out if Cancel was pressed during doP4Check:
		if (not NotCancelled) do return false
		
		pushPrompt "RsRefs: Loading object definitions"
		
		undo off 
		(
			-- Build list of RSref objects currently in scene
			RSrefFuncs.setUsedLists debugFuncSrc:"RSrefFuncs.loadRefDefData() [A]" debugTabs:"\t"
			if RSrefFunctionDebug do (format "\t[Loading reference-definition data]\n")

			local mapNames = #()
			
			-- Clear arrays:
			RSrefData.metafiles = #()
			RSrefData.maxfiles = #()
			RSrefData.maxfileRefDefs = #()
			RSrefData.mapTypes= #()
			
			RsProjectContentReload()
			local MapPathInfo = RSrefFuncs.getFilenameData()
			local MapsCount = MapPathInfo.Count
			
			-- Clear bitarrays, then set lengths:
			RSrefData.LoadedMetaIdxs.Count = 0
			RSrefData.LoadedMetaIdxs.Count = MapsCount
			RSrefData.FileIsDLC.Count = 0
			RSrefData.FileIsDLC.Count = MapsCount

			-- Now build the rest of the filename arrays
			for n = 1 to MapsCount do 
			(
				local item = mapPathInfo[n]
				append mapNames item.name
				
				local metafilePath = item.metafilePath
				local maxPath = item.maxPath
				local maxfileTime = getFileModDate maxPath
				
				append RSrefData.metafiles metafilePath
				append RSrefData.maxfiles maxPath
				append RSrefData.allMaxfiles maxPath
				append RSrefData.maxfileTimes undefined
				append RSrefData.maxfileRefDefs #()
				append RSrefData.mapTypes item.mapType
				
				RSrefData.FileIsDLC[n] = item.IsDLC
			)
			
			local reuseMaxfileData = #{}
			reuseMaxfileData.count = MapsCount
			
			-- Retrieve stored RSref data; unchanged data will be re-used
			-- Ignore nodes that don't have loadedOnOpen set, they'll be merged-in nodes or somesuch
			local storeNodeName = RSrefData.refDataStoreNodeName
			local refDefStoreNode = (for obj in helpers where (matchPattern obj.name pattern:storeNodeName) and obj.loadedOnOpen collect obj)[1]
			
			-- STORED OBJECT-DATA WILL BE TRANSFERRED TO THESE VALUES: --
			local storeMaxfileRefs = for item in RSrefData.maxfiles collect #()
			local storeMaxfileRefNames = for item in RSrefData.maxfiles collect #()
			
			case of 
			(
				-- Store not found:
				(refDefStoreNode == undefined):()
				-- Store's data-version has been invalidated:
				(refDefStoreNode.saveVersion != RSrefVersion):
				(
					if RSrefFunctionDebug do (format "\tData-store %'s version-number (%) is invalid (latest is %)\n" RSrefData.refDataStoreNodeName refDefStoreNode.saveVersion RSrefVersion)
				)
				-- Valid store found, hooray:
				default:
				(
					if RSrefFunctionDebug do (format "\t[Retrieving reference-data from %]\n" RSrefData.refDataStoreNodeName)

					---------------------------------------------
					-- RETRIEVE THE PER-SCENE DATA --
					---------------------------------------------
					local maxFilesIdx = findItem refDefStoreNode.sceneParamNames "maxfiles"
					local maxFileTimesIdx = findItem refDefStoreNode.sceneParamNames "maxFileTimes"
					
					getvalueIdX = findItem refDefStoreNode.sceneParamNames "showAsBoxes"
					if (getvalueIdX != 0) do (RSrefData.showAsBoxes = execute refDefStoreNode.sceneParamStrings[getvalueIdX])
					
					getvalueIdX = findItem refDefStoreNode.sceneParamNames "showMaterials"
					if (getvalueIdX != 0) do (RSrefData.showMaterials = execute refDefStoreNode.sceneParamStrings[getvalueIdX])
					
					------------------------------------------
					-- RETRIEVE THE OBJECT DATA --
					------------------------------------------
					if (maxFilesIdx != 0) and (maxFileTimesIdx != 0) do 
					(
						local storedMaxfilenames = execute refDefStoreNode.sceneParamStrings[maxFilesIdx]
						local storedMaxfileTimes = execute refDefStoreNode.sceneParamStrings[maxFileTimesIdx]

						-- Collects the positions of these maxfile-names on the current file-list (not the stored version)
						local currentMaxFileNums = for mapname in storedMaxfilenames collect (findItem mapNames mapname)
						
						-- Work out which maxfile data is up-to-date and can be reused
						for n = 1 to storedMaxfilenames.count do 
						(
							local mapNum = currentMaxFileNums[n]
							if (mapNum != 0) do 
							(
								reuseMaxfileData[mapNum] = (RSrefData.maxfileTimes[mapNum] == storedMaxfileTimes[n])
							)
						)

						if RSrefFunctionDebug and (((-reuseMaxfileData).numberSet) != 0) do 
						(
							format "\t\tFiles changed since store-node was saved:\n"
							for n = -reuseMaxfileData do (format "\t\t\t%\n" RSrefData.maxfiles[n])
						)

						-- Create new reference-definitions from the stored data
						-- Values return as Unsupplied if they weren't saved to this file
						storeRefNames = refDefStoreNode.itemNames
						
						struct storedParam (name, type, list)
						
						-- Get stored data for the following param-names:
						local storeParamsArray = 
						#(
							storedParam "badXform" bitArray,
							storedParam "offsetXform" matrix3
						)

						for item in storeParamsArray do 
						(
							item.list = refDefStoreNode.getParamValues item.name Type:item.type
						)
						
						local storeMaxFileNums = refDefStoreNode.getParamValues "maxfileNum" Type:integer
						local storeRefMeshTimes = refDefStoreNode.getParamValues "meshTime" Type:integer
						local storeRefMatTimes = refDefStoreNode.getParamValues "matTime" Type:integer
						
						local storeDataIndex = refDefStoreNode.dataIndex
						local storeDataUsed = (refDefStoreNode.dataIndex as array) as bitarray
						local storeRefMeshObjs = refDefStoreNode.meshObjs
						local storeRefMaterials = refDefStoreNode.materials

						-- Index for alt-models:
						local storeDataCount = storeDataUsed.numberSet
						local storeExtraDataIndex = for n = (storeDataCount + 1) to storeDataIndex.count collect storeDataIndex[n]

						-- If the store was saved with a different texture-size multiplier, update the materials inside to use the new multiplier:
						local storedTextureMult
						local getvalueIdX = findItem refDefStoreNode.sceneParamNames "textureMult"
						if (getvalueIdX != 0) do (storedTextureMult = execute refDefStoreNode.sceneParamStrings[getvalueIdX])
						
						if RSrefFunctionDebug do (format "Saved texture-size multiplier: %\n" storedTextureMult)
						if (storedTextureMult != RSrefData.textureMult) do 
						(
							local matList = #()
							for mat in storeRefMaterials do 
							(
								for submat in (::RSgetMatClassSubMats mat Rage_Shader) do (appendIfUnique matList submat)
							)

							if RSrefFunctionDebug do (format "Texture-size multiplier is now different (was %, now %,) updating % cached materials.\n" refDefStoreNode.textureMult RSrefData.textureMult matList.count)
							
							::RsScaleTexturesOnMaterials matlist RSrefData.textureMult quiet:true
						)

						-- Generate temporary refDef structs for objects with stored data:
						for n = 1 to storeRefNames.count do 
						(
							-- Convert stored maxfile-num to the current list's index:
							local objMaxfileNum = currentMaxFileNums[storeMaxFileNums[n]]

							-- Re-use data if updating is turned off
							if (objMaxfileNum != 0) and (objMaxfileNum != undefined) do 
							(
								local meshTime = storeRefMeshTimes[n]
								local matTime = storeRefMatTimes[n]
								
								local newRefDef = RSrefDef name:storeRefNames[n] maxfileNum:objMaxfileNum meshTime: meshTime matTime: matTime 
								
								for item in storeParamsArray where (item.list != undefined) do 
								(
									setProperty newRefDef item.name item.list[n]
								)
								
								if storeDataUsed[n] do 
								(
									-- This object's maxfile's change-times/models will need to be reloaded if it has zeroed change-times:
									if (meshTime == 0) or (matTime == 0) do 
									(
										reuseMaxfileData[objMaxfileNum] = false
									)
									
									local dataIndex = findItem storeDataIndex n
									if (dataIndex != 0) do 
									(
										newRefDef.meshObj	= storeRefMeshObjs[dataIndex]
										newRefDef.material	= storeRefMaterials[dataIndex]
										
										-- Retrieve the alternative meshObj (i.e. the damaged-state) from the end of the list:
										if (newRefDef.objType == #anim) do 
										(
											dataIndex = findItem storeExtraDataIndex n

											if (dataIndex != 0) do 
											(
												newRefDef.altMeshObj = storeRefMeshObjs[storeDataCount + dataIndex]
											)
										)
										
										local reloadModel = 
										(
											(not reuseMaxfileData[objMaxfileNum]) or 
											(newRefDef.meshObj == undefined) or 
											(meshTime == 0) or 
											(matTime == 0) or 
											(newRefDef.meshObj.mesh.numverts == 0)
										)
										
										newRefDef.meshOutOfDate = newRefDef.matOutOfDate = reloadModel
									)
								)

								append storeMaxfileRefs[objMaxfileNum] newRefDef
								append storeMaxfileRefNames[objMaxfileNum] (toLower newRefDef.name)
							)
						)
						
						if RSrefDelStoresOnLoad do 
						(
							delete refDefStoreNode
						)
						
						if RSrefFunctionDebug do 
							(format "\t[StoreNode data-retrieval complete]\n")
					)
				)
			)
			
			-------------------------------------------------------------------------------------------------------
			-- Now the stored data has been retrieved, get the current object-list from the metafiles --
			-------------------------------------------------------------------------------------------------------
			local loadStart = timestamp()
			local MetafilesCount = RSrefData.metafiles.count
			
			-- Get list of source-Maxfile paths saved in rsref paramblocks:
			local UsedSources = RsRefFuncs.GetSceneMaxfiles UpdateLists:False LoadCheck:True
			
			local LoadMetafileIdxs = #{}
			
			-- Only load -all- xmls only if requested, or if scene contained blank filenames:
			if (LoadAllRefs == True) or ((LoadAllRefs != False) and ((UsedSources == undefined) and (MetafilesCount != 0))) then 
			(
				-- Mark all xmls for load:
				LoadMetafileIdxs = #{1..MetafilesCount}
			)
			else 
			(
				if (UsedSources != undefined) do 
				(
					-- Load xmls for sourcefiles known to be used in scene:
					for MetaIdx = 1 to MetafilesCount do 
					(
						local MetaName = ToLower (GetFilenameFile RSrefData.Metafiles[MetaIdx])
						
						LoadMetafileIdxs[MetaIdx] = (findItem UsedSources MetaName != 0)
					)
				)
			)
			
			-- Load relevant data from metafiles:
			local NotCancelled = RsRefFuncs.LoadMetadataIdxs IdxsToLoad:LoadMetafileIdxs debugFuncSrc:"RsrefFuncs.LoadRefDefData()"
			
			-- Apply stored object-data to newly-loaded ref-definitions:
			if NotCancelled do 
			(
				for mapNum in LoadMetafileIdxs where (storeMaxfileRefs[mapNum].count != 0) do 
				(
					local storeRefs = storeMaxfileRefs[mapNum]
					local storeRefNames = storeMaxfileRefNames[mapNum]
					
					for refDef in RSrefData.maxfileRefDefs[mapNum] do 
					(
						local storeRefNum = findItem storeRefNames (toLower refDef.name)
						
						if (storeRefNum != 0) do 
						(
							local storeRef = storeRefs[storeRefNum]
							refDef.badXform = storeRef.badXform
							refDef.offsetXform = storeRef.offsetXform

							refDef.meshTime = storeRef.meshTime
							refDef.matTime = storeRef.matTime
							refDef.meshOutOfDate = storeRef.meshOutOfDate
							refDef.matOutOfDate = storeRef.matOutOfDate

							if not refDef.meshOutOfDate do 
							(
								refDef.meshObj = storeRef.meshObj
								refDef.altMeshObj = storeRef.altMeshObj
							)
							
							if not refDef.matOutOfDate do 
							(
								refDef.material = storeRef.material
							)
						)
					)
					
					free storeMaxfileRefs[mapNum]
					free storeMaxfileRefNames[mapNum]
				)
			)
			
			-- Clear cache-arrays:
			free storeMaxfileRefs
			free storeMaxfileRefNames
			
			gc light:true
			(dotnetclass "system.gc").collect()

			if RSrefFunctionDebug do 
			(
				format "Metafile load took %s\n" ((timestamp() - loadStart) / 1000.0)
				format "Metafile fullLoad took %s\n" ((timestamp() - fullLoadStart) / 1000.0)
			)
			
			-- Work out which models need to be updated:
			local maxfileNumsToCheck = -reuseMaxfileData
			local maxFileCheckCount = maxfileNumsToCheck.numberSet
			
			if RSrefFunctionDebug do (format "\tGetting model-update times for % maxfiles:\n" maxFileCheckCount)
			
			if notCancelled and (maxFileCheckCount != 0) do 
			(
				-- Tells checker to not display object-out-of-date debug-messages during a full reload
				local fullDataReload = (maxFileCheckCount == reuseMaxfileData.count)
				
				-- The initial reading of model-update data will take a while, and won't take so long later, 
				-- so let the user know that it's a first-time thing:
				local cacheFiles = getFiles (RSrefData.dataCacheDir + "*.txt")
				local firstRun = (cacheFiles.count == 0)
				local rebuild = false
				
				if not firstRun do 
				(
					pushPrompt "Checking for obsolete object-list cache-files"
					for filename in cacheFiles do 
					(
						local deleteMe = true
						
						local readStream = (replace_CRLF_with_LF ((dotNetClass "System.IO.File").ReadAllText filename)) as stringstream
												
						if (((readLine readStream) as integer) != RSrefUpdateCacheFileVersion) then 
						(
							rebuild = true
						)
						else 
						(
							-- Check to see if stored filename still exists:
							skipToNextLine readStream
							local sourceFilename = readLine readStream
							
							if doesFileExist sourceFilename then 
							(
								deleteMe = false
							)
							else 
							(
								format "Removing cache-file with no matching maxfile: %\n" filename
							)
						)
						
						if deleteMe do 
						(
							deletefile filename
						)
					)
					popPrompt()
				)
				
				if not RSrefFunctionDebug do 
				(
					case of 
					(
						firstRun: (progressStart "RSrefs: Building update-cache")
						rebuild:	(progressStart "RSrefs: Rebuild update-cache")
						default:	(progressStart "RSrefs: Find model updates")
					)
				)

				RSrefFuncs.setUsedLists debugFuncSrc:"RSrefFuncs.loadRefDefData() [B]" debugTabs:"\t"
				
				if not RSrefFunctionDebug do (progressEnd())

				-- Blank out the progress-text before waiting for redraw:
				progressStart ""
				progressUpdate 100.0
				progressEnd()
			)
			
			if notCancelled then 
			(
				-- Set obsolete objects, based on propSwap.txt:
				RSrefFuncs.setObsoleteRefs()
				
				-- Get palette-counts:
				RSrefFuncs.getPaletteCounts()
				
				RSrefData.notLoaded = False
				
				-- Remove non-defaults warning-dialog if system is now using defaults:
				if not (RSrefSettingFuncs.usingNonDefaults()) do 
				(
					try (destroyDialog RSrefDisplayRoll) catch ()
				)
					
				if RSrefFunctionDebug do (format "\t[loadRefDefData completed]\n\n")
			)
			else 
			(
				RSrefSettingFuncs.systemActive false				
				if RSrefFunctionDebug do 
					(format "\t[loadRefDefData CANCELLED]\n")
			)
		)
		
		popPrompt()
		
		gRsUlog.Validate()
		
		return notCancelled
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- LoadModels:
	--	Set up meshes for ref-definition/string array "refDefs"
	--------------------------------------------------------------------------------------------------------------------
	fn loadModels refsList filterDupes:true promptText:"RSrefs: Loading models" debugFuncSrc:"[undefined]" debugTabs:"" = 
	(
		-- Sort objects to load into per-maxfile lists, after filtering out ones that won't be loaded
		local refsToLoad = #()
		
		if RSrefFunctionDebug do 
			(format "%[%] => RSrefFuncs.loadModels (% refs)\n" debugTabs debugFuncSrc refsList.count)
		
		if (refsList.Count == 0) do return #()
		
		PushPrompt "Loading models..."
		
		undo off 
		(
			local meshUpdateObjs = #() -- Objects that'll need to be updated at the end of load process
			
			if RSrefAllowUpdate do 
			(
				-- Initialise the RSref database, if that's not already been done
				RSrefFuncs.loadRefDefData debugFuncSrc:"RSrefFuncs.loadModels()"
				
				-- Get rid of duplicates, if this hasn't been done by the calling function:
				if filterDupes then 
				(
					refsToLoad = makeUniqueArray refsList
				)
				else 
				(
					refsToLoad = for item in refsList collect item
				)
				
				-- Replace name-strings in input-array with refdefs:
				for n = 1 to refsToLoad.count where (isKindOf refsToLoad[n] string) do 
				(
					refsToLoad[n] = RSrefFuncs.getRefDefByName refsToLoad[n]
				)
				
				-- Get list of Maxfiles to be loaded:
				local maxFileNums = #{}
				for refDef in refsToLoad where (refDef != undefined) do 
				(
					maxFileNums[refDef.maxfileNum] = true
				)
				
				-- Check maxfiles for Perforce-updates:
				local SyncMaxfileNums = (for n in MaxFileNums where (not RsRefData.DontAskSyncMaxIdxs[n]) collect n)
				
				if (SyncMaxfileNums.Count != 0) do 
				(
					local SyncMaxFileNames = for MaxFileNum in SyncMaxfileNums collect RsRefData.AllMaxFiles[MaxFileNum]
					
					local SyncSuccess = RsRefFuncs.doP4Check debugFuncSrc:"RSrefFuncs.loadModels()" NewFilesUsed:SyncMaxFileNames SkipIfNone:True
					
					-- Don't check these files again the next time LoadModels asks for them:
					if SyncSuccess do 
					(
						RsRefData.DontAskSyncMaxIdxs += (SyncMaxfileNums as BitArray)
					)					
				)
				
				-- Get this maxfile's update timestamps:
				for maxFileNum in maxFileNums do 
				(
					RsRefFuncs.checkForUpdates maxFileNum debugFuncSrc:"[RsRefFuncs.loadModels]" debugTabs:(debugTabs + "\t")
				)
				
				-- Load all drawable-lod models if drawLodLevel isn't set to default:
				if (RsRefData.drawLodLevel != 0) do 
				(
					local allRefsToLoad = #()
					for refDef in refsToLoad where (refDef != undefined) do 
					(
						append allRefsToLoad refDef
						
						if (refDef.drawRef != refDef) do 
						(
							join allRefsToLoad refDef.drawableLodRefs
						)
					)
					refsToLoad = allRefsToLoad
				)
				
				-- Don't use refs where model is up-to-date, or have already been marked as Bad:
				refsToLoad = for ref in refsToLoad where (ref != undefined) and (not ref.BadRef) and (ref.meshOutOfDate or ref.matOutOfDate) collect ref
			)

			if (refsToLoad.count == 0) then 
			(
				if RSrefFunctionDebug do (format "%\t[models are up to date, not reloading]\n" debugTabs)
			) else 
			(
				pushPrompt promptText
				
				if RSrefFunctionDebug do 
				(
					format "%\tI'll load these % models:\n" debugTabs refsToLoad.count
					for refDef in refsToLoad do (format "%\t\t% (meshOutOfDate:% matOutOfDate:%)\n" debugTabs refDef.name refDef.meshOutOfDate refDef.matOutOfDate)
				)
				
				-- Progress-bars will be turned off for single-object loads, as seen when clicking in browser
				local multiFileLoad = (refsToLoad.count > 1)
				
				local maxfileRefsToLoad = for n = 1 to RSrefData.allMaxfiles.count collect #()
				local maxfileLoadOrder = for n = 1 to RSrefData.allMaxfiles.count collect n
				for refDef in refsToLoad do
				(
					append maxfileRefsToLoad[refDef.maxfileNum] refDef
				)
				
				-- Sort maxfile load-order to put files with biggest object-count last
				-- Max Merge does a material cleanup after merges, so it's better to merge the smaller numbers of materials first, so there's less to clean up
				fn loadOrderSorter v1 v2 objArrays: = 
				(
					case of 
					(
						(objArrays[v1].count < objArrays[v2].count): -1
						(objArrays[v1].count > objArrays[v2].count): 1
						default: 0
					)
				)
				qsort maxfileLoadOrder loadOrderSorter objArrays:maxfileRefsToLoad
				
				RSmaxFilingWas = RSmaxfilingNow
				RSnonUserMergeWas = RSnonUserMerge
				RSnonUserMerge = RSmaxfilingNow = True

				if multiFileLoad do (progressStart promptText)
				local objsLoaded = 0
				local fileObjs, refDef
				
				-- Keep track of layers currently in scene, so that merged-in extras can be deleted later:
				local layersBefore = for n = 1 to (layerManager.count - 1) collect (layerManager.getLayer n).name
				
				local NotCancelled = True
				
				for fileNum in maxfileLoadOrder where (maxfileRefsToLoad[fileNum].count != 0) 
					while (not multiFileLoad or (notCancelled = (progressUpdate (100.0 * objsLoaded / refsToLoad.count)))) do 
				(
					local mergeFilename = RSrefData.allMaxfiles[fileNum]
					local updateRefs = maxfileRefsToLoad[fileNum]
					local loadRefNames = for refDef in updateRefs collect refDef.name

					-- Don't need to merge if objs are in the currently-open maxfile
					local useSceneModels = matchPattern (filenameFromPath mergeFilename) pattern:MaxFilename
					local mergedObjs = #()
					if UseSceneModels then 
					(
						if RSrefFunctionDebug do (format "%\t[RSref models loaded from current Maxfile]\n" debugTabs)
					)
					else 
					(
						local beforeObjs = objects as array

						if RSrefFunctionDebug do 
						(
							format "%\tMerging % objects:\n" debugTabs loadRefNames.count
							format "%\t\tmergeMAXFile \"%\" % #mergeDups #renameMtlDups #noRedraw quiet:True missingExtFilesAction:#logmsg missingDLLsAction:#logmsg\n"debugTabs MergeFilename (loadRefNames as string)
						)

						try 
						(
							mergeMAXFile mergeFilename loadRefNames #mergeDups #renameMtlDups #noRedraw quiet:True missingExtFilesAction:#logmsg missingDLLsAction:#logmsg
							
							mergedObjs = for obj in objects where ((findItem beforeObjs obj) == 0) collect obj
							
							if RSrefFunctionDebug do 
							(
								format "%\t\tMerged objs: %\n" debugTabs (mergedObjs as string)
							)
							
							-- Set texture-scales to use RSref setting:
							::RsScaleTexturesOnSelectedObjs RSrefData.textureMult mergedObjs quiet:true
							
							if RSrefFunctionDebug do 
								(format "%\tObjs successfully merged: %\n%\t%\n" debugTabs mergedObjs.count debugTabs (mergedObjs as string))
						)
						catch
						(
							gRsUlog.LogError ("Failed to merge objects from file: recommend getting earlier version, and restarting Max: " + mergeFilename + ", " + (loadRefNames as string)) 
						)
					)

					-- Update meshes and materials
					RSrefFuncs.setUsedLists debugFuncSrc:"RSrefFuncs.loadModels" debugTabs:(debugTabs + "\t")

					for refDef in updateRefs do 
					(
						-- Get this refDef's merged-in model-source from scene (gets first mesh/poly-object in scene with that name)
						local sourceObj = undefined
						for obj in (getNodeByName refDef.name all:true) while (sourceObj == undefined)
						  where (not isRefObj obj) and ((findItem mergedObjs obj) != 0) and (isProperty obj "mesh") do (sourceObj = obj)

						-- Get proper HD-object objectName when loading drawable-lod meshes:
						local objRefName = toLower (if (refDef.hdRef == undefined) then refDef.name else refDef.hdRef.name)
						
						local usedObjsNum = findItem RSrefData.refsUsedNames objRefName

						local objsUsed = if (usedObjsNum == 0) then #() else (RSrefData.refsUsedObjs[usedObjsNum])

						if (sourceObj == undefined) then 
						(
							if RSrefFunctionDebug do 
								(format "%\t\t%: ERROR, no model found for refDef\n" debugTabs refDef.name)
							
							refDef.badRef = true
							join meshUpdateObjs objsUsed
						) else 
						(
							refDef.badRef = false

							local changedModel = false
							if UseSceneModels or refDef.meshOutOfDate do 
							(
								if RSrefFunctionDebug do (format "%\t\t%: Setting refDef to use model: %\n" debugTabs refDef.name (sourceObj as string))
								changedModel = true
								
								-- Check pivot-xform offsets:
								local badXform = #{}
								::RsObjHasXformedPivot sourceObj badXforms:badXform
								refDef.badXform = badXform

								-- Reset xforms on incoming models that need it:
								if (badXform.numberSet == 0) then (refDef.offsetXform = matrix3 1) else 
								(
									addModifier sourceObj (Mesh_Select())
									resetXForm sourceObj
									
									refDef.offsetXform = sourceObj.xform.gizmo.transform
								)
								
								refDef.meshObj = createInstance Editable_Mesh()
								
								case (classOf sourceObj) of 
								(
									statedAnimProxy:
									(
										-- Set statedAnimProxy objects to have undefined material:
										sourceObj.material = undefined
										
										local startNode = sourceObj.nodeTab[1]
										local endNode = sourceObj.nodeTab[sourceObj.nodeTab.count]
										
										if (isProperty startNode "mesh") do 
										(
											refDef.meshObj.mesh = startNode.mesh
										)
										
										if (isProperty endNode "mesh") do 
										(
											refDef.altMeshObj = createInstance Editable_Mesh()
											refDef.altMeshObj.mesh = endNode.mesh 
										)
									)
									Default:
									(
										convertToMesh sourceObj
										
										refDef.meshObj.mesh = sourceObj.mesh
									)
								)
								refDef.meshOutOfDate = False

								join meshUpdateObjs objsUsed
							)
							if changedModel or UseSceneModels or refDef.matOutOfDate do 
							(
								if RSrefFunctionDebug do (format "%\t\t%: Setting refDef to use material: %\n" debugTabs refDef.name (if sourceObj.material == undefined then "undefined" else sourceObj.material.name))
									
								if (refDef.material != sourceObj.material) do (refDef.material = sourceObj.material)
								refDef.matOutOfDate = False
							)
						)
					)
					delete mergedObjs
					
					-- Turn off Rage lighting and dial down texture-scaling for new models:
					RSrefFuncs.setRageMats refDefs:updateRefs debugFuncSrc:"RSrefFuncs.loadModels()" debugTabs:debugTabs
					
					-- Generate tint-meshes:
					RSrefFuncs.setTintMeshes refDefs:updateRefs debugFuncSrc:"RSrefFuncs.loadModels()"
					
					objsLoaded += loadRefNames.count
				)
				if multiFileLoad do 
				(
					if notCancelled do (progressUpdate 100.0)
					progressEnd()
					
					-- Blank out the progress-text before waiting for redraw:
					progressStart ""
					progressUpdate 100.0
					progressEnd()
				)
				
				-- Remove any newly-merged layers:
				local layersNow = for n = 1 to (layerManager.count - 1) collect (layerManager.getLayer n).name
				for layerName in layersNow where ((findItem layersBefore layerName) == 0) do (layerManager.deleteLayerByName layerName)
				
				RSnonUserMerge = RSnonUserMergeWas
				RSmaxfilingNow = RSmaxFilingWas

				if not notCancelled do 
				(
					RSrefSettingFuncs.systemActive false				
					if RSrefFunctionDebug do (format "\t[loadModels CANCELLED]\n")
				)
				
				meshUpdateObjs = RsGetInstGroupLeaders meshUpdateObjs
				meshUpdateObjs.rebuildMesh = True
				
				popPrompt()
			)
			
			if RSrefFunctionDebug do 
				(format "%[%] => RSrefFuncs.loadModels [COMPLETED] %\n" debugTabs debugFuncSrc (refDefs as string))
		)
		
		-- Show error-log if required:
		gRsULog.Validate()
		
		PopPrompt()
		
		return refsToLoad -- Output list of objects that have been updated
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- LoadRSrefData:
	--	Loads required RSref data and models.
	--	Called by RSrefFileCallbacks.filePostOpenProc() on Maxfile load
	--------------------------------------------------------------------------------------------------------------------
	fn loadRSrefData doP4Update:False LoadAllRefs: debugFuncSrc:"[undefined]" = 
	(
		if RSrefFunctionDebug do 
			(format "[%] => RSrefFuncs.loadRSrefData()\n" debugFuncSrc)
		
		if (not RSrefAllowUpdate) do return False

		SetWaitCursor()
		
		-- RSrefFuncs.reset() should have been run previously, to initialise the variables for this...
		RSrefFuncs.setUsedLists debugFuncSrc:"RSrefFuncs.loadRSrefData() [1]" debugTabs:"\t"
		
		-- Load reference definitions from metafiles, and get update-data:
		local LoadSuccess = RSrefFuncs.LoadRefDefData doP4Update:doP4Update LoadAllRefs:LoadAllRefs debugFuncSrc:"RSrefFuncs.loadRSrefData()"
		
		-- Only bother continuing to process objects if any RSref objects are present, or if there's a data-store node present:
		local doRsRefLoad = LoadSuccess and
		(
			(not RSrefData.notLoaded) or 
			(RSrefData.refObjs.count != 0) or 
			((getNodeByName RSrefData.refDataStoreNodeName) != undefined)
		)
		
		if doRsRefLoad do 
		(
			-- Set refDef variable up for objects
			RSrefFuncs.setUsedLists debugFuncSrc:"RSrefFuncs.loadRSrefData() [2]" debugTabs:"\t"

			pushPrompt "Setting up RSrefObjects"
			local refDefsUsedCount = RSrefData.refDefsUsed.count
			
			for n = 1 to refDefsUsedCount do 
			(
				local usedRef = RSrefData.refDefsUsed[n]
				local refObjs = RSrefData.refsUsedObjs[n]
				
				local instLeaders = RsGetInstGroupLeaders refObjs

				-- Set filename params, if not correct:
				--	(don't change if no filename was found - we don't want to clear this parameter if that's due to a local syncing-related glitch)
				local setFilename = if (usedRef == undefined) then undefined else (UsedRef.GetMaxFilename())
				if (setFilename != undefined) do 
				(
					for obj in instLeaders do 
					(
						if (obj.filename != setFilename) do (obj.filename = setFilename)
					)
				)
				
				if (usedRef != undefined) do 
				(
					local refDefMeshObj = usedRef.meshObj
					local refDefAltMeshObj = usedRef.altMeshObj

					-- Update meshObj and its change-data for objects where they're different:
					instLeaders.refDef = usedRef
					local meshSet = for obj in instLeaders where (not obj.showAltMesh) and (obj.meshObj != refDefMeshObj) collect obj
					local altMeshSet = for obj in instLeaders where obj.showAltMesh and (obj.meshObj != refDefAltMeshObj) collect obj
					
					meshSet.meshObj = refDefMeshObj
					altMeshSet.meshObj = refDefAltMeshObj
				)
			)
			popPrompt()
			
			-- Load missing or out-of-date models
			RSrefFuncs.loadModels RSrefData.refDefsUsed debugFuncSrc:"RSrefFuncs.loadRSrefData()"
			
			-- Generate remaining tint-meshes:
			RSrefFuncs.setTintMeshes refDefs:RSrefData.refDefsUsed debugFuncSrc:"RSrefFuncs.loadRSrefData()"

			-- Turn off Rage lighting and dial down texture-scaling for loaded RSrefs:
			RSrefFuncs.setRageMats debugFuncSrc:"RSrefFuncs.loadRSrefData()" debugTabs:debugTabs

			-- Remove any data-store nodes that remain for whatever reason
			if RSrefDelStoresOnLoad do 
			(
				delete (::gRsRefStore.GetStoreNodes())
			)
			
			RSrefFuncs.setUsedLists debugFuncSrc:"RSrefFuncs.loadRSrefData() [3]" debugTabs:"\t"

			pushPrompt "RsRefs: Building Meshes"
			local instLeaders = RsGetInstGroupLeaders RSrefData.refObjs
			instLeaders.rebuildMesh = true
			popPrompt()
			
			-- Make sure that all RSrefObjects have the right names:
			RSrefFuncs.setObjNames RSrefData.refObjs prefiltered:true debugFuncSrc:"[RSrefFuncs.loadRSrefData]"

			-- Set up RSref slave-objects:
			::RsRefSlaveTypeStruct.updateSlaves RSrefData.refObjs prefiltered:true
			
			format "RSref database loaded.\n"
		)
		
		-- Clear used-objects lists, they're no longer required
		RSrefFuncs.resetUsedLists()

		if RSrefFunctionDebug do 
			(format "[%] => RSrefFuncs.loadRSrefData() [COMPLETED] doRsRefLoad:%\n\n" debugFuncSrc doRsRefLoad)
		
		SetArrowCursor()
		
		return doRsRefLoad
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- ActivateSystem:
	--	Function used to turn on the RsRef system, if deactivated:
	--------------------------------------------------------------------------------------------------------------------
	fn activateSystem = 
	(
		RSrefSettingFuncs.systemActive true
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- UpdateRefObjs:
	--	Clean-up function called by 'StartLoadRSrefData'
	--------------------------------------------------------------------------------------------------------------------
	fn updateRefObjs debugFuncSrc:"[undefined]" = 
	(
		if RSrefFunctionDebug do 
			(format "[%] => RSrefFuncs.updateRefObjs()\n" debugFuncSrc)
		
		local allRefObjs = RsRefFuncs.getRefObjs()
		join allRefObjs (for obj in geometry where isRsInternalRef obj collect obj)
		
		-- Remove modifiers from ref-objects:
		for obj in allRefObjs where (obj.modifiers.count != 0) do 
		(
			for n = obj.modifiers.count to 1 by -1 do 
			(
				deletemodifier obj n
			)
		)
		
		local refDefs = for obj in allRefObjs where (obj.refDef != undefined) collect obj.refDef
		RsRefFuncs.loadModels refDefs debugFuncSrc:"[RSrefFuncs.updateRefObjs]"

		-- Put matching RsRefObjects into instance-groups:
		RSrefFuncs.instantiateRefs debugFuncSrc:"[RSrefFuncs.updateRefObjs]"
		
		local updateObjs = RsGetInstGroupLeaders allRefObjs
		
		for obj in updateObjs do 
		(
			obj.updateAllInstances debugFuncSrc:"[RsRefFuncs.updateRefObjs]"
		)

		-- Check for and fix repeated RSrefObject names:
		RSrefFuncs.fixDupedObjNames allRefObjs
		
		RSrefData.dontLoadData = false
		
		updateObjs.rebuildMesh = true
		
		if RSrefFunctionDebug do 
			(format "[%] => RSrefFuncs.updateRefObjs() [COMPLETED]\n\n" debugFuncSrc)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- StartLoadRSrefData, LoadRSrefDataOnRedraw:
	--	These functions load the RSref data after the next viewport-redraw callback, 
	--	so it's triggered after all containers, etc, have loaded
	--------------------------------------------------------------------------------------------------------------------
	fn startLoadRSrefData forceStart:False doP4Update:True LoadAllRefs: = 
	(
		unregisterRedrawViewsCallback RSrefFuncs.startLoadRSrefData
		RsRefsWaitingForRedrawLoad = false
		
		if RSrefFunctionDebug do 
			(format "[RedrawViewsCallback] => RSrefFuncs.startLoadRSrefData() ForceStart:% LoadAllRefs:% doP4Update:%\n" ForceStart LoadAllRefs doP4Update)
		
		-- Don't allow slave-object parameter-change handlers to trigger:
		RsRefSlavesAllowParamHandler = false
		
		-- Cancel if database is already active, but trigger tidying:
		if not RsRefData.notLoaded do 
		(
			RSrefFuncs.updateRefObjs debugFuncSrc:"RSrefFuncs.startLoadRSrefData"
			RsRefSlavesAllowParamHandler = true
			return false
		)
		
		-- We'll only suggest activating the RsRef system if any RsRefObjects are accessible (ie they're not all in closed containers)
		local noEditableRsrefs = true
		local onlyContainerLodRefs = true
		
		if not forceStart do 
		(
			for obj in geometry where (isRSref obj includeDelegates:true) while onlyContainerLodRefs do 
			(
				noEditableRsrefs = false
				
				if not (isKindOf obj RsContainerLodRef) do 
				(
					onlyContainerLodRefs = false
				)
			)
		)
		
		-- RsRef system is inactive by default, and will only be activated if user choses to allow it:
		if forceStart then --or ((not noEditableRsrefs) and (not onlyContainerLodRefs)) then 
		(
			RSrefFuncs.loadRSrefData doP4Update:doP4Update LoadAllRefs:LoadAllRefs debugFuncSrc:"RSrefFuncs.startLoadRSrefData"
			
			-- Don't continue if previous step was cancelled:
			if RSrefAllowUpdate do 
			(
				RSrefFuncs.updateRefObjs debugFuncSrc:"RSrefFuncs.startLoadRSrefData"
			)
		)
		else 
		(
			case of 
			(
				noEditableRsrefs:
				(
					-- If RsRefs are present in closed containers, show a popup offering to active the system instead:
					if ((RsRefFuncs.getRefObjs()).count != 0) do 
					(
						RsNotifyPopUp_create text:"Scene contains RsRefObjects in closed Containers.\n\nDo you want to activate the RsRef database?" title:"Activate RsRef system?" func:RsRefFuncs.activateSystem
					)
				)
				onlyContainerLodRefs:
				(
					RsNotifyPopUp_create text:"Scene contains ContainerLod models.\n\nDo you want to activate the RsRef database, to keep them up-to-date?\n\nYou can activate later by accessing the RsRef browser." title:"Activate RsRef system?" func:RsRefFuncs.activateSystem
				)
				Default:
				(
					if ((RsRefFuncs.getRefObjs()).count != 0) do 
					(
						-- 10s timeout:
						RsNotifyPopUp_create text:"Scene contains RSref objects.\nDo you want to activate the RSref database?\n\nYou can work without activating, but meshes won't be updated to show latest changes.\n\nOpen the RSref browser to activate RSrefs." title:"Activate RsRef system?" func:RsRefFuncs.activateSystem timeOut:10000
					)
				)
			)
		)
		
		RsRefSlavesAllowParamHandler = true
		RSrefData.dontLoadData = False
		
		if RSrefFunctionDebug do (format "[RedrawViewsCallback] [COMPLETED]\n\n")
	),
	fn loadRSrefDataOnRedraw debugFuncSrc:"[undefined]" = 
	(
		if RSrefFunctionDebug do 
			(format "[%] => RSrefFuncs.loadRSrefDataOnRedraw()\n" debugFuncSrc)
		
		if RSrefAllowUpdate and (not RSrefData.dontLoadData) then 
		(
			if RSrefFunctionDebug do 
				(format "\tYES\n")
			RsRefsWaitingForRedrawLoad = true

			RSrefData.dontLoadData = True
			unregisterRedrawViewsCallback RSrefFuncs.startLoadRSrefData
			registerRedrawViewsCallback RSrefFuncs.startLoadRSrefData
		)
		else 
		(
			if RSrefFunctionDebug do 
			(
				format "\NO: RSrefAllowUpdate:% dontLoadData:%\n" RSrefAllowUpdate RSrefData.dontLoadData
			)
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- RefreshRSrefData:
	--	Used to reload RSref data from changed files.  Simulates a file save/load.
	--------------------------------------------------------------------------------------------------------------------
	fn refreshRSrefData reloadAll:false = 
	(
		local timeStart = timeStamp()
		local browserWasOpen = RSrefBrowserRoll.open
		
		if not reloadAll do 
		(
			-- Create temporary store-object, like during a maxfile save:
			local storeObj = ::gRsRefStore.createRSrefStoreObj()
			if (storeObj != undefined) do 
			(
				storeObj.loadedOnOpen = true -- Stops loader from ignoring this store
			)
		)

		local allowUpdateWas = RSrefAllowUpdate
		RSrefAllowUpdate = true
			
		RSrefFuncs.reset resetChangeTimes:false debugFuncSrc:"[RSrefFuncs.refreshRSrefData]"

		-- Reloads data from temp store, updating data for files that have changed:
		RSrefFuncs.loadRSrefData debugFuncSrc:"RSrefFuncs.refreshRSrefData()"

		format "RSref data refresh took % seconds\n" ((timeStamp() - timeStart) / 1000.0)
		
		if browserWasOpen do RSrefCreateBrowser()
		
		RSrefAllowUpdate = allowUpdateWas
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- ReloadAllRSrefData:
	--	Used to reload all RSref data, clearing all memory-caches and starting from scratch
	--------------------------------------------------------------------------------------------------------------------
	fn reloadAllRSrefData = 
	(
		RSrefFuncs.refreshRSrefData reloadAll:true
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- ReplaceXrefs:
	--	Script replaces all Xref objects in scene with RSref objects
	--------------------------------------------------------------------------------------------------------------------
	fn replaceXrefs = 
	(		
		filein "pipeline/util/RSrefs_converter.ms"
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- AddSelRefsToContainer:
	--	Adds selected RSref objects to selected editable container
	--------------------------------------------------------------------------------------------------------------------
	fn addSelRefsToContainer = 
	(
		local editableContainers = for obj in selection where 
		(
			(isKindOf obj Container) and 
			not obj.unloaded and 
			(obj.IsOpen()) and 
			((obj.sourceDefinitionFilename == "") or (obj.sourceDefinitionFilename == undefined)) -- "" for Edit In Placed inherited containers, undefined for non-inherited
		) collect obj

		local selRefs = for obj in selection where isRSref obj and (obj.parent == undefined) collect obj

		case editableContainers.count of 
		(
			0:(messageBox "Error: No editable containers selected!" title:"Add-to-container fail")
			1:
			(
				editableContainers[1].AddNodesToContent selRefs
				select editableContainers
			)
			Default:(messageBox "Error: More than one editable container selected!" title:"Add-to-container fail")
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- GetThumbDir:
	--	Provides thumbnail directory for 'RSrefData.allMaxFiles[filenum]', if found
	--------------------------------------------------------------------------------------------------------------------
	fn getThumbDir FileNum IsDLC:False = 
	(
		local thumbDir = RsRefData.mapThumbDirs[FileNum]

		if (thumbDir == undefined) do 
		(
			-- Default value: Non-undefined non-string marks this file as not being thumbable
			thumbDir = 0
			
			-- Get relevant models-dir for maxfile's project:
			local sourcefilePath = RsRefData.maxFiles[FileNum]
			
			if (isKindOf sourcefilePath String) do 
			(
				local IsDLC = RSrefData.FileIsDLC[FileNum]
				local modelsDir = RsConfigGetModelSourceDir core:(not IsDLC)
				
				-- Find relative path from modelsDir to sourcefilePath:
				local modelRelPath = (pathConfig.convertPathToRelativeTo sourcefilePath modelsDir)
				
				-- If relative path is under modelsDir, build a thumbnail-path:
				if (matchPattern modelRelPath pattern:".\\*") do 
				(
					-- 'thumbDir' takes this form:
					--	"[thumbs folder]/[relative path from models-folder to maxfile]/[maxfilename]/"
					
					local subDir = (subString (getFilenamePath modelRelPath) 2 -1)
					thumbDir = (RsRefData.thumbsDir + subDir + (getFilenameFile modelRelPath) + "/")
					thumbDir = (RsMakeSafeSlashes thumbDir)
				)
			)
			
			-- Store thumb-dir for later use:
			RsRefData.mapThumbDirs[FileNum] = thumbDir
		)
		
		if (isKindOf thumbDir String) then (return thumbDir) else (return undefined)
	),
	--------------------------------------------------------------------------------------------------------------------
	-- GetThumbFile:
	--	Provides thumbnail path for a specific object, if found
	--------------------------------------------------------------------------------------------------------------------
	fn getThumbFile objRef showScaleObj:false = 
	(
		local thumbFile, maxfileNum
		
		if (objRef != undefined) do 
		(
			thumbFile = if showScaleObj then objRef.scaleThumbFile else objRef.thumbFile
			
			-- Clear thumbFile path if file doesn't exist
			if (thumbFile != undefined) and (not doesFileExist thumbFile) do (thumbFile = undefined)
			
			if (thumbFile == undefined) do 
			(
				-- Get this object's sourcefile's thumbnail-directory:
				local thumbDir = RSrefFuncs.getThumbDir objRef.maxfileNum
				
				if (thumbDir != undefined) do 
				(
					-- Find thumb-files in map's thumb-directory (of any file-type)
					local findFile
					if showScaleObj do 
					(
						findFile = getFiles (thumbDir + objRef.name + "_jaxx" + ".*")
						if (findFile.count != 0) then  
						(
							thumbFile = findFile[1]
							objRef.scaleThumbFile = thumbFile
						)
						else
						(
							thumbFile = objRef.thumbFile
						)
					)
					
					if (thumbFile == undefined) do 
					(
						findFile = getFiles (thumbDir + objRef.name + ".*")
						
						if (findFile.count != 0) do 
						(
							thumbFile = findFile[1]
							objRef.thumbFile = thumbFile
						)
					)
				)
			)
		)

		return thumbFile
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- P4update:
	--	Gets latest versions of all RSref sourcefiles:
	--------------------------------------------------------------------------------------------------------------------
	fn P4update forceGet:false clobber:false showProgress:true silent:true = 
	(
		-- Skip if Perforce integration is disabled:
		if (not RsProjectGetPerforceIntegration()) do return RSrefAllowUpdate
		
		local allowUpdateWas = RSrefAllowUpdate
		
		pushPrompt "RSrefs: Getting latest sourcefiles from Perforce"
		
		local StartTime = TimeStamp()

		-- Initially get latest maps/output.xml files, as they may list new source-files:
		--local configFiles = for filename in RsRefData.RsRefData.NonMapFiles where (matchPattern filename pattern:"*maps.xml") or (matchPattern filename pattern:"*output.xml") collect filename
		--gRsPerforce.sync configFiles force:forceGet silent:silent

		-- Get sourcefile-list, based on latest config-files:
		RsProjectContentReload()
		local sourceFiles = RSrefFuncs.getSourceFiles fromConfig:true
		
		-- Now update those sourcefiles:
		gRsPerforce.syncChanged sourceFiles force:forceGet clobber:clobber clobberAsk:false silent:silent

		if not silent do 
		(
			format "RSrefs: Perforce sync took % seconds\n" ((TimeStamp() - StartTime) / 1000.0)
		)
		
		popPrompt()
		
		RSrefAllowUpdate = allowUpdateWas
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- P4check:
	--	Returns array of RSref sourcefiles that have newer versions in Perforce:
	--------------------------------------------------------------------------------------------------------------------
	fn P4check silent:true = 
	(
		-- Skip if Perforce integration is disabled:
		if (not RsProjectGetPerforceIntegration()) do return #()
		
		pushPrompt "RSrefs: Checking Perforce for updated sourcefiles"
		
		RsProjectContentReload()
		local sourceFiles = RSrefFuncs.getSourceFiles fromConfig:true
		local result = gRsPerforce.changedFiles sourceFiles
		
		popPrompt()
		
		if (result == undefined) then #() else (for item in result collect RsMakeSafeSlashes item)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- GetFiltersList:
	--	Returns list of named refDef filter-functions, for use by tools like the Browser:
	--------------------------------------------------------------------------------------------------------------------
	fn getFiltersList = 
	(
		#(
			dataPair filter:(fn run refDef = (refDef.objType == #milo))	name:"MILO",
			dataPair filter:(fn run refDef = (refDef.objType == #anim)) name:"StatedAnim",
			dataPair filter:(fn run refDef = (refDef.isLOD)) name:"LOD",
			dataPair filter:(fn run refDef = (refDef.isDynamic)) name:"Dynamic",
			dataPair filter:(fn run refDef = (refDef.isFragment)) name:"Fragment",
			dataPair filter:(fn run refDef = (refDef.hasLights)) name:("Has lights"),
			dataPair filter:(fn run refDef = (refDef.hasScenario)) name:"Has scenarios",
			dataPair filter:(fn run refDef = (refDef.paletteCount > 0)) name:"Tinted",
			dataPair filter:(fn run refDef = (refDef.userPalFile and (refDef.paletteCount > 0))) name:"User-Defined Tint",
			dataPair filter:(fn run refDef = (refDef.slodRefs.count > 0)) name:"Can ComboLod",
			dataPair filter:(fn run refDef = (refDef.drawableLodRefs.count > 0)) name:"Drawable LODs"
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- RefDetailsString:
	--	Generates string showing any interesting values a reference has.
	--------------------------------------------------------------------------------------------------------------------
	fn refDetailsString refDef = 
	(
		local outval = stringStream ""
		
		local filtersList = RsRefFuncs.getFiltersList()
		local labels = for item in filtersList where (item.filter refDef) collect item.name
		
		local findNum = (findItem labels "User-Defined Tint")
		if (findNum != 0) do (append labels[findNum] (" (" + refDef.paletteCount as string + " pal" + (if refDef.paletteCount == 1 then "" else "s") + ")"))
		
		local findNum = (findItem labels "Can ComboLod")
		if (findNum != 0) do 
		(
			local itemCount = refDef.slodRefs.count
			append labels[findNum] (" (" + itemCount as string + " lod" + (if itemCount == 1 then "" else "s") + ")")
		)
			
		local findNum = (findItem labels "Drawable LODs")
		if (findNum != 0) do 
		(
			local itemCount = refDef.drawableLodRefs.count
			append labels[findNum] (" (" + itemCount as string + " lod" + (if itemCount == 1 then "" else "s") + ")")
		)
		
		local arrayString = RsStringArray labels token:", "
		local firstItem = True
		if (arrayString != "") do 
		(
			if (not firstItem) do 
			(
				format "\n" arrayString to:outVal
				firstItem = False
			)
			
			format "%" arrayString to:outVal
		)
		
		if (refDef.tags.count != 0) do 
		(
			local arrayString = RsStringArray refDef.tags token:", "
			format "\nTags: %" arrayString to:outVal
		)
		
		outval as string
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- ViewportsToWire:
	--	Set all viewports to Wireframe mode.
	--	Helps stop slowdown when loading in materials, etc:
	--------------------------------------------------------------------------------------------------------------------
	fn viewportsToWire = 
	(
		struct viewSaveStruct (viewportNum, viewRenderLevels = #())
		local viewSave = viewSaveStruct()
		
		viewSave.viewportNum = viewport.activeViewport
		
		for n = 1 to viewport.numViews do 
		(
			viewport.activeViewport = n
			append viewSave.viewRenderLevels (viewport.GetRenderLevel())
			viewport.SetRenderLevel #wireFrame
		)
		if (viewSave.viewportNum != 0) do (viewport.activeViewport = viewSave.viewportNum)
		
		return viewSave
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- RestoreViewports:
	--	Retrieves previous viewport-settings after running 'ViewportsToWire'
	--------------------------------------------------------------------------------------------------------------------
	fn restoreViewports viewSave = 
	(
		-- Restore viewport renderstyles:
		for n = 1 to viewport.numViews while (viewSave.viewRenderLevels[n] != undefined) do 
		(
			viewport.activeViewport = n
			viewport.SetRenderLevel viewSave.viewRenderLevels[n]
		)
		if (viewSave.viewportNum != 0) do (viewport.activeViewport = viewSave.viewportNum)

		completeRedraw()
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- FindObsoleteObjects:
	--	Returns list of lists of objects with objectNames found on list 'swapFromNames'
	--------------------------------------------------------------------------------------------------------------------
	fn findObsoleteObjects = 
	(
		local swapFromNames = RSrefSettingFuncs.readPropSwapsList()
		local swapToObjs = for item in swapFromNames collect #()
		
		local findNum
		local oldObjs = for obj in geometry where (isRSref obj) do 
		(
			findNum = findItem swapFromNames (toLower obj.objectname)
			
			if (findNum != 0) do 
			(
				append swapToObjs[findNum] obj
			)
		)
		
		return swapToObjs
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- SelectObsoleteObjects:
	--	Select all objects in scene that have objectNames on list 'swapFromNames'
	--------------------------------------------------------------------------------------------------------------------
	fn selectObsoleteObjects = 
	(
		clearSelection()
		
		local selObjs = #()
		local oldObjLists = RSrefFuncs.findObsoleteObjects()
		for oldObjs in oldObjLists do (join selObjs oldObjs)
		
		if (selObjs.count != 0) do 
		(
			select selObjs
		)
	),
	
	--------------------------------------------------------------------------------------------------------------------
	-- SwapObsoleteObjects:
	--	Swaps all objects with names listed in 'RsRefData.SwapsCfgFile' for new objectnames.
	-- 	If swap-to name is blank, the obsolete object is just deleted.
	--------------------------------------------------------------------------------------------------------------------
	fn swapObsoleteObjects = 
	(
		clearSelection()
		
		local selObjs = #()
		local oldObjLists = RSrefFuncs.findObsoleteObjects()
		local swapToDataList = RSrefData.swapToData
		
		local oldObjs, swapData
		for n = 1 to oldObjLists.count where (oldObjLists[n].count != 0) do 
		(
			oldObjs = oldObjLists[n]
			swapData = swapToDataList[n]
			
			if (swapData.deleteMe) then 
			(			
				delete oldObjs
			)
			else 
			(
				join selObjs oldObjs
				RSrefFuncs.setObjsToUseName oldObjs swapData.newName finalise:false
				
				if (swapData.scaleMult != undefined) do 
				(
					oldObjs.scale *= swapData.scaleMult
				)
				
				for obj in oldObjs do 
				(
					for attribChange in swapData.attribChanges do 
					(
						setAttr obj attribChange[1] attribChange[2]
					)
				)
			)
		)
		
		if (selObjs.count != 0) do 
		(
			RSrefFuncs.instantiateRefs debugFuncSrc:"[RSrefFuncs.processObsoleteObjects]"
			RSrefFuncs.setObjNames selObjs prefiltered:true debugFuncSrc:"[RSrefFuncs.processObsoleteObjects]"
			::RsRefSlaveTypeStruct.updateSlaves selObjs prefiltered:true debugFuncSrc:"[RSrefFuncs.processObsoleteObjects]"
			
			local instLeaders = RsGetInstGroupLeaders selObjs
			instLeaders.rebuildMesh = true
			
			select selObjs
		)
	),
	
	----------------------------------------------------------------------------------------------------------------------------
	-- ConvertByObjName:
	--	If any non-ref objects has RSref naming-convention (if they're accidentally collapsed, etc)
	--	this function can  convert them back to being RsRefObjects.
	----------------------------------------------------------------------------------------------------------------------------
	fn convertByObjName convertAll:true silent:false = 
	(
		local toConvert = for obj in geometry where (convertAll or obj.isSelected) and (isEditPolyMesh obj) and (matchPattern obj.name pattern:"*_RSref*") collect obj
		
		case of 
		(
			silent:()
			((not convertAll) and (selection.count == 0)):
			(
				messageBox "No objects selected, nothing to convert" title:"No objects to convert"
			)
			(toConvert.count == 0):
			(
				messageBox "No poly/mesh objects were found named \"*_RSref*\", nothing to convert" title:"No objects to convert"
			)
			default:
			(
				if not (queryBox ((toConvert.count as string) + " poly/mesh objects were found named \"*_RSref*\", do you want to convert them to RSrefObjects?") title:"Convert objects?") do 
				(
					return false
				)
			)
		)
		
		undo "convert objects to RSrefs" on 
		(
			-- Find out if any Milo portals in the scene use these objects:
			local miloPortals = for obj in helpers where (isKindOf obj GtaMloPortal) collect obj
			local objPortals = for obj in toConvert collect #()
			for portalObj in miloPortals do 
			(
				for obj in portalObj.portalObjects where ((findItem toConvert obj) != 0) do 
				(
					local findNum = findItem toConvert obj
					if (findNum != 0) do 
					(
						append objPortals[findNum] portalObj
					)
				)
			)
			
			local objNames = for obj in toConvert collect 
			(
				local objNameLength = (findString obj.name "_RSref") - 1
				
				subString obj.name 1 objNameLength
			)
			
			local namesUsed = #()
			for objName in objNames do 
			(
				appendIfUnique namesUsed objName
			)
			
			-- Load RSref models if required:
			RSrefFuncs.loadModels namesUsed filterDupes:false debugFuncSrc:"RSconvertRefsRollout.RSconvertXrefsToRSrefs_do()"
			
			local objRefDefs = for objName in namesUsed collect (RSrefFuncs.getRefDefByName objName)

			progressStart "Converting objects to RSrefs"
			local objCount = toConvert.count
			
			for objNum = 1 to objCount while (progressUpdate (100.0 * objNum / objCount)) do 
			(
				local oldObj = toConvert[objNum]
				local objName = objNames[objNum]
				local objRefDef = objRefDefs[findItem objNames objName]
				
				local newObj = RSRefObject objectName:objName transform:oldObj.transform refDef:objRefDef
				if (objRefDef != undefined) do (newObj.meshObj = objRefDef.meshObj)
				
				copyAttrs oldObj
				pasteAttrs newObj
				
				local objCont = RsGetObjContainer oldObj
				if (objCont != undefined) do 
				(
					objCont.AddNodesToContent newObj
				)
				
				newObj.parent = oldObj.parent
				setGroupMember newObj (isGroupMember oldObj)
				for child in oldObj.children do (child.parent = newObj)
				oldObj.layer.addnode newObj
				
				-- Re-point portal object-lists:
				for portalObj in objPortals[objNum] do 
				(
					for n = 1 to portalObj.portalObjects.count where (portalObj.portalObjects[n] == oldObj) do 
					(
						portalObj.portalObjects[n] = newObj
					)
				)
				
				delete oldObj
			)
			
			progressEnd()
		)
	),
	
	----------------------------------------------------------------------------------------------------------------------------
	-- DatabaseActive:
	--	Function used to determine if the Rsref system is active, for tools that need it to be active.
	--	System is activated if required (with query if it's been specifically deactivated)
	----------------------------------------------------------------------------------------------------------------------------
	fn databaseActive toolName: LoadAllRefs: doP4Update:True ask:True debugFuncSrc:"[undefined]" = 
	(
		if RSrefFunctionDebug do 
			(format "[%] => RSrefFuncs.databaseActive()\n" debugFuncSrc)
		
		local Success = True
		
		case of 
		(
			(not RSrefData.notLoaded):
			(
				if RSrefFunctionDebug do 
					(format "  (Rsref database is already active)\n")
				
				-- Load the rest of the metafiles, if any haven't been loaded yet:
				if (LoadAllRefs == True) do 
				(
					-- Run p4-sync if system is active, but no metafiles have been loaded:
					--	(this can happen if Prefabs have been activated in a scene with no rsrefs)
					if (doP4Update) and (RSrefAllowP4Check) and (RSrefData.LoadedMetaIdxs.NumberSet == 0) do 
					(
						Success = RsRefFuncs.doP4Check debugFuncSrc:"RSrefFuncs.DatabaseActive()" JustMetafiles:True
						
						-- Don't show sync-window twice in a row:
						doP4Update = False
					)
					
					if (Success) do 
					(
						Success = RsRefFuncs.LoadMetadataIdxs DoSync:doP4Update debugFuncSrc:"[RsRefFuncs.databaseActive()]"
					)
				)
			)
			gRsIsOutSource:
			(
				if RSrefFunctionDebug do 
					(format "  (not loading RsRefs: gRsIsOutSource)\n")
				
				messageBox "This tool is not available in outsource-tools" tooltip:"RsRef system unavailable"
				Success = False
			)
			Default:
			(
				if (not RSrefAllowUpdate) do (ask = True)
				
				local hasToolName = (toolName != unsupplied)
				
				local msg = stringStream ""
				local title = stringStream ""
				format "% needs RsRefs to be active in order to work.\n\nActivate RsRef system?" (if hasToolName then toolName else "This tool") to:msg
				format "%Activate RsRef System?" (if hasToolName then (toolName + ": ") else "") to:title
				
				if (not ask) or (queryBox (msg as string) title:(title as string)) then 
				(
					RSrefAllowUpdate = True
					
					RSrefFuncs.startLoadRSrefData forceStart:true LoadAllRefs:LoadAllRefs doP4Update:doP4Update debugFuncSrc:"[RsRefFuncs.databaseActive()]"

					-- This is false if update was cancelled:
					Success = RSrefAllowUpdate
				)
				else 
				(
					Success = False
				)
			)
		)
		
		return Success
	),
	
	----------------------------------------------------------------------------------------------------------------------------
	-- SetDrawRefs:
	--	Set DrawRefs based on current RsRefData.drawLodLevel: 
	----------------------------------------------------------------------------------------------------------------------------
	fn setDrawRefs refDefs = 
	(
		local drawLodLevel = RsRefData.drawLodLevel
		
		local changedRefs = for ref in refDefs where (ref != undefined) and (ref.isBrowsable) collect 
		(
			local drawRefWas = ref.drawRef
			local drawRef = ref
			
			if (drawLodLevel != 0) do 
			(
				local drawableLodRefs = ref.drawableLodRefs
				local lodCount = drawableLodRefs.count

				if (isKindOf drawLodLevel integer) then 
				(
					case of 
					(
						(drawLodLevel == 0):()
						(drawLodLevel > drawableLodRefs.count):(drawRef = RsRefData.blankLodRef)
						Default:(drawRef = drawableLodRefs[drawLodLevel])
					)
				)
				else 
				(
					RSrefFuncs.loadLodDistances #(ref)
					
					-- Only need to check drawable-lod refs if requested lod-distance is higher than HD-model's distance:
					if (drawLodLevel > ref.lodDistance) do 
					(
						RSrefFuncs.loadLodDistances ref.drawableLodRefs
						
						local keepGoing = True
						drawRef = undefined
						
						-- Increase detail until max distance has been found:
						for n = lodCount to 1 by -1 while keepGoing do 
						(
							local lodRef = drawableLodRefs[n]
							
							if (lodRef.lodDistance > drawLodLevel) then 
							(
								drawRef = lodRef
							)
							else 
							(
								keepGoing = False
							)
						)
						
						if (drawRef == undefined) do 
						(
							drawRef = RsRefData.blankLodRef
						)
					)
				)
			)
			
			-- Collect ref if changed:
			if (drawRef != drawRefWas) then 
			(
				ref.drawRef = drawRef
				ref
			)
			else dontCollect
		)
		
		return changedRefs
	),
	
	----------------------------------------------------------------------------------------------------------------------------
	-- SetDrawLodLevel:
	--	Set objects in scene to show a given lod-level (or closest available)
	----------------------------------------------------------------------------------------------------------------------------
	fn setDrawLodLevel lodLevel = 
	(
		local lodLevelWas = RsRefData.drawLodLevel
		
		-- Set new lod-levels on scene's refs:
		RsRefData.drawLodLevel = lodLevel		
		
		if (not RsRefFuncs.databaseActive()) do 
		(
			RsRefData.drawLodLevel = lodLevelWas
			return False
		)
		
		-- Set lists for used refs in scene:
		RsRefFuncs.setUsedLists()
		local refsUsedObjs = RSrefData.refsUsedObjs
		local refDefsUsed = RSrefData.refDefsUsed
			
		-- Load lod-distances/models for these objects:
		local drawableRefs = #()
		for ref in refDefsUsed where (ref != undefined) do 
		(
			append drawableRefs ref
			join drawableRefs ref.drawableLodRefs
		)

		pushPrompt "RsRefs: Loading LOD data..."
		RSrefFuncs.loadLodDistances drawableRefs
		RSrefFuncs.loadModels (for ref in drawableRefs where (ref.meshObj == undefined) collect ref) promptText:"RSrefs: Loading LOD models" filterDupes:False
		popPrompt()

		local changedRefNums = #{}
		changedRefNums.count = RsRefData.refs.count

		local changedRefs = (RsRefFuncs.setDrawRefs refDefsUsed)
		for ref in changedRefs do (changedRefNums[ref.num] = True)
		changedRefs.count = 0

		if (changedRefNums.numberSet == 0) do return False

		-- Get scene's RsRef-objects:
		local refreshObjs = #()
		for usedRefIdx = 1 to refDefsUsed.count do 
		(
			local objRef = refDefsUsed[usedRefIdx]
			
			if (objRef != undefined) do 
			(
				if changedRefNums[objRef.num] do 
				(
					join refreshObjs refsUsedObjs[usedRefIdx]
				)
			)
		)
		
		-- Reset temp global lists:
		RsRefFuncs.resetUsedLists()
		
		if (refreshObjs == 0) do return False
		
		refreshObjs = RsGetInstGroupLeaders refreshObjs
		
		-- Redraw RsRefs:
		setWaitCursor()
		pushPrompt "RsRefs: Redrawing LODs"
		refreshObjs.rebuildMesh = True
		completeRedraw()
		popPrompt()
		setArrowCursor() 

		return True
	),
	
	----------------------------------------------------------------------------------------------------------------------------
	-- GetDrawablesText:
	--	Returns string describing a ref's drawables:
	----------------------------------------------------------------------------------------------------------------------------
	fn getDrawablesText refDef names:False = 
	(
		local outText = stringStream ""
		local drawableRefs = #(refDef)
		join drawableRefs refDef.drawableLodRefs
		RSrefFuncs.loadLodDistances drawableRefs
		
		for n = 1 to drawableRefs.count do 
		(
			local lodRef = drawableRefs[n]
			local nameText = if names then ("\t" + lodRef.name) else ""
			format "* L%: %m%\n" (n - 1) (lodRef.lodDistance) (nameText) to:outText
		)
		
		return (outText as string)
	)
) -- END: RSrefFuncs

-----------------------------------------------------------------------------
-- "RsRef LOD Draw" rollout:
-----------------------------------------------------------------------------
try (destroyDialog RsRefLodDrawRoll) catch ()
callbacks.removeScripts id:#RSrefLodTool
rollout RsRefLodDrawRoll "RSref Drawable LODs" width:260
(
	label lblLodLevels "L0                      L1                      L2                      L3" offset:[-5,0] align:#left
	slider sldLodLevel range:[0,3,0] type:#integer ticks:0 offset:[-7,-4] width:(RsRefLodDrawRoll.width)
	slider sldLodDist "LOD Distance: xxxxxxxx" range:[0,300,0] type:#integer ticks:0 offset:[-7,-6] width:(RsRefLodDrawRoll.width)
	
	group "Selected RSref:"
	(
		label lblSelLods "xxxxxxxxxxxxxxxxxxxxxxxxxxxxx\nx\nx\nx" height:54 align:#left offset:[-1,-4]
	)
	
	fn updateText = 
	(
		(
			local newText = "LOD Distance: "
			append newText ((sldLodDist.value as string) + "m")
			
			sldLodDist.text = newText
		)
		
		(
			local newText = ""
			local selRefs = for obj in selection where (isRsRef obj) collect obj
			local selRef = selRefs[1]
			
			local newText = case of 
			(
				(RSrefData.notLoaded):("RSref system is inactive")
				(selRefs.count == 0):("No RSref selected")
				(selRefs.count > 1):("Multiple RSrefs selected:\nPlease select just one")
				(selRefs.count > 1):("Multiple RSrefs selected:\nPlease select just one")
				(selRef.refDef == undefined):("Selected prop is undefined!")
				(Default):(RsRefFuncs.getDrawablesText selRef.refDef names:True)
			)
			
			lblSelLods.text = newText
		)
		
		return OK
	)
	
	-- Change drawn lod-level for rsrefs:
	on sldLodLevel changed val do 
	(
		sldLodDist.value = 0
		
		if (not RSrefData.notLoaded) do 
		(
			RsRefFuncs.setDrawLodLevel val
			sldLodLevel.value = RsRefData.drawLodLevel
		)
		
		updateText()
	)
	on sldLodLevel buttonup do 
	(
		if (RSrefData.notLoaded) do 
		(
			RsRefFuncs.setDrawLodLevel sldLodLevel.value
			sldLodLevel.value = RsRefData.drawLodLevel
			updateText()
		)
	)
	
	-- Change drawn lod-level for rsrefs:
	on sldLodDist changed val do 
	(
		sldLodLevel.value = 0
		
		if (not RSrefData.notLoaded) do 
		(
			RsRefFuncs.setDrawLodLevel (val as float)
			sldLodDist.value = RsRefData.drawLodLevel
		)
		
		updateText()
	)
	on sldLodDist buttonup do 
	(
		if (RSrefData.notLoaded) do 
		(
			RsRefFuncs.setDrawLodLevel (sldLodDist.value as float)
			sldLodDist.value = RsRefData.drawLodLevel
			updateText()
		)
	)
	
	on RsRefLodDrawRoll open do 
	(
		case (classOf RsRefData.drawLodLevel) of 
		(
			integer:(sldLodLevel.value = RsRefData.drawLodLevel)
			float:(sldLodDist.value = RsRefData.drawLodLevel)
		)
		
		updateText()
		callbacks.addScript #selectionSetChanged "RsRefLodDrawRoll.updateText()" id:#RSrefLodTool
	)
	
	on RsRefLodDrawRoll close do 
	(
		callbacks.removeScripts id:#RSrefLodTool
	)
)

-- TEST --
if RSrefdata != undefined do 
(
	OK
)
