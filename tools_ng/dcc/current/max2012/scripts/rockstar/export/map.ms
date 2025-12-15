--
-- Rockstar Map Export
-- Rockstar North
-- 1/3/2005
-- by Greg Smith
--
-- Export a map section into the game
--

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------
filein "pipeline/export/maps/globals.ms"

filein "pipeline/util/p4_utils.ms"
filein "pipeline/util/config.ms"

filein "rockstar/util/rexreport.ms"
filein "rockstar/util/collutil.ms"

filein "rockstar/export/settings.ms"
filein "rockstar/export/maputil.ms"
filein "pipeline/export/maps/maptest.ms"
filein "pipeline/export/maps/mapsetup.ms"
filein "pipeline/export/maps/collision.ms"
filein "pipeline/export/utils.ms"
filein "pipeline/export/maps/mapnetworkexport.ms"

-- Additional export logic
filein "pipeline/export/maps/maptxd.ms"
filein "pipeline/export/maps/mapgeom.ms"
filein "rockstar/export/mapanim.ms"
filein "pipeline/export/maps/objects.ms"
filein "pipeline/export/maps/occlusion.ms"
filein "pipeline/export/maps/preview.ms"

-- Additional UI rollouts
filein "pipeline/export/ui/exporter_dependency_dialog.ms"
filein "pipeline/export/ui/map_geometry_ui.ms"
filein "pipeline/export/ui/RexTestsUI.ms"
filein "pipeline/export/ui/map_namespace_ui.ms"
filein "pipeline/export/ui/map_preview_ui.ms"
filein "pipeline/export/ui/map_scenexml_ui.ms"
filein "pipeline/export/ui/map_txd_ui.ms"
filein "pipeline/export/ui/ExportReport.ms"
filein "pipeline/export/ui/RsContainerAttributeEditor.ms"
filein "pipeline/ui/SaveDecisionRoll.ms"
filein "pipeline/ui/FragmentTools.ms"

--Additional utilities
filein "pipeline/util/scripttimer.ms"

-- Map Metadata System
filein "rockstar/export/mapconfig.ms"
filein "rockstar/export/projectconfig.ms"
if undefined!=RsProjectMapConfig then
	RsProjectMapConfig.Load()  --Reload the map configuration data.
RsProjectEnableContainerAttributesWindow = RsProjectConfig.GetBoolParameter "Enable Container Attributes Window" 
RsProjectEnableGameRunningPrompt = RsProjectConfig.GetBoolParameter "Enable Map Exporter Game Running Prompt" 
RsProjectSubstanceMaterialsEnabled = RsProjectConfig.GetBoolParameter "Enable Substance Materials"

-- Loads Substance related functions if required by project.
if RsProjectSubstanceMaterialsEnabled then filein "pipeline/util/substanceFns.ms"


-----------------------------------------------------------------------------
-- Global Initialisation
-----------------------------------------------------------------------------
RsMapExportTexturePathCheck = true
RsParentFileList = #() -- DHM FIX 2010/02/10.

-----------------------------------------------------------------------------
-- Script Globals
-----------------------------------------------------------------------------
-- None - see "pipeline/export/maps/globals.ms"

-----------------------------------------------------------------------------
-- Rollout
-----------------------------------------------------------------------------
rollout RsMapRoll "Map Export"
(
	---------------------------------------------------------------------------
	-- UI Widgets
	---------------------------------------------------------------------------
	
	-- Build-status outline for export-buttons
	-- Moved into place by btnExportStatusClr function
	bitmap btnOutlineClr	""		visible:false width:106 height:27 pos:([0,-40])
	local workingStatus
	
	hyperlink lnkHelp					"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Map_Export" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	button btnExportAll 			"Export Everything" width:100 tooltip:"Export all map sections and prop groups within this file."
	button btnExportSel 			"Export Selected" width:100 tooltip:"Export all selected objects into correct section and prop groups."
	button btnExportContainer	"Export Containers" width:100 tooltip:"Export map-sections for selected Containers or containerised objects."
	button btnBuild 					"Build Image(s)" width:100 tooltip:"Build all map section and prop group RPF files within this file."
	button btnRebuild 				"Rebuild Image(s)" width:100 tooltip:"Rebuild all map section and prop group RPF files within this file."
	button btnTestObjs 				"Test Objects" width:100 tooltip:"Run export-tests on objects in scene."
	checkButton btnTestObjsPivots "" width:18 pos:(btnTestObjs.pos + [104,0]) tooltip:"Always test pivot-transforms\nBy default, this is only done for Prop maps"
	button btnTestMap 				"Test Maps" width:100 tooltip:"Run map tests for all map sections and prop groups within this file."
	button btnTestForDupeObjs	"Find Dupe Objects"
	button btnDeleteStream 		"Delete Stream(s)" width:100 tooltip:"Clean out all map section and prop group stream files."
	checkbox ckResource 			"Resource Data" align:#center checked:true tooltip:"Resource the data to game platform data."
	checkbox ckLatestDependencies "Use latest dependencies" align:#center checked:false tooltip:"Sync all dependencies to latest rather than labelled.  This is useful when there is a problem with the labelled data for a region you are working on."
	checkbox ckAdaptiveErrorChecking "Adaptive Error Checking" align:#center checked:false tooltip:"Check errors first from the previous export"	

	group "Map Network Export"
	(
		hyperlink lnkHelpNetwork	"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Map_Network_Export" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
		dropdownlist ddlNetworkServer "Server:"
		button btnMapNetworkExport 	"Queue for network export" tooltip:"Export this map on a network machine."
		button btnOpenAutomationMonitor	"Open automation monitor" tooltip:"Opens the automation monitor."
	)

	---------------------------------------------------------------------------
	-- Functions
	---------------------------------------------------------------------------
	
	--
	-- func: AreLookupDependenciesRequired
	-- desc: Checks a collection if maps to see if dependencies need to be looked up
	--
	fn AreLookupDependenciesRequired maps =
	(
		gRsUlog.ProfileStart "Check for required dependecies"
		result = true

		local have_lod_container = false
		for map in maps do
		(
			local mapNameLower = tolower map.name
			local mapNode = ( RsProjectContentFind mapNameLower type:"map" )
			if( mapNode != undefined and mapNode.maptype == #container_lod ) do
			(
				have_lod_container = true
			)
		)
		
		gRsUlog.ProfileEnd context:"Check for required dependecies"

		if( have_lod_container ) do
		(
			result = RsQueryBoxTimeOut "You are exporting a lod container.\n\nDo you want to rebuild all dependent containers?\n\nThis is only required if you have made structural changes to the container.  These include removing objects, renaming objects and changing the child LOD distance of an SLOD2 object.\n\nIt is not required if you have only made texture and/or geometry changes.\n\nAnswering yes will add around an hour to the duration of the export." timeout:30
		)
		

		result
	)

	--
	-- name: btnExportStatusClr
	-- desc: Change pressedCtrl's outline-colour to match requested status
	--
	local pressedCtrl
	fn btnExportStatusClr status = 
	(
		local pressedCtrl = RSmapRoll.pressedCtrl
		
		if pressedCtrl != undefined do 
		(
			btnOutlineClr.pos = pressedCtrl.pos - [3,3]
			RSmapRoll.workingStatus = status

			case status of 
			(
				#working:
				(
					btnOutlineClr.visible = true
					btnOutlineClr.bitmap = bitmap btnOutlineClr.width btnOutlineClr.height color:yellow
					RsMapRoll.controls.enabled = true
				)
				#success:
				(
					btnOutlineClr.visible = true
					btnOutlineClr.bitmap = bitmap btnOutlineClr.width btnOutlineClr.height color:green
					RsMapRoll.controls.enabled = true
				)
				#fail:
				(
					btnOutlineClr.visible = true
					btnOutlineClr.bitmap = bitmap btnOutlineClr.width btnOutlineClr.height color:red
					RsMapRoll.controls.enabled = true
				)
				Default:
				(
					RSmapRoll.workingStatus = undefined
					btnOutlineClr.visible = false
					RsMapRoll.controls.enabled = true
				)
			)

			-- Ensure that pressedCtrl is drawn over outline-box
			pressedCtrl.visible = false
			pressedCtrl.visible = true
		)
	)
	
	--
	-- name: runExportFunc
	-- desc: Runs export-function "func", plus common housekeeping bits
	--
	fn runExportFunc func ctrl = 
	(
		local expfnDelegateScopeMsg = "Run export function delegate scope"
		gRsUlog.ProfileStart expfnDelegateScopeMsg 
		-- Set button-outline to "working" state
		pressedCtrl = ctrl
		btnExportStatusClr #working

		local maxFile = (maxfilepath + maxfilename)
		
		-- Optionally sync content tree.
		RsContentTree.SyncContentTree()


		if (maxFile != "") then
		(
			-- Load the content tree before we do anything. Also force it so that we reload otherwise we could have the
			-- content tree loaded from a previous export.
			if (RsContentTree.DoesDLCProjectExist maxFile) then
			(
				format "Loading DLC Content Tree: (%)\n" maxFile
				RsContentTree.SetupProjectAndBranchGlobals dlcMaxFile:maxFile
				RsContentTree.LoadContentTree forceReload:true
			)
			else
			(
				format "Loading default content tree\n"
				RsContentTree.LoadContentTree forceReload:true
			)
		)
		else
		(
			format "No max file loaded, checking containers\n"
			RsContentTree.SetupGlobalsFromMapsAndLoadContentTree (RsMapGetMapContainers()) forceReload:true			
		)
		
		RsSetMaxTitle()
		
		local matpresetsmsg = "Reloading Material Presets..."
		gRsUlog.ProfileStart matpresetsmsg
		
		pushPrompt matpresetsmsg
		-- Reload the material preset templates before a file open happens in case there have been changes.
		RstReloadMaterialPresets()
		popPrompt()
		
		gRsUlog.ProfileEnd context:matpresetsmsg
		
		-- Reset dialog-box's global values:
		global RsMapExportCancelled = false
		global RsDialogYesToAll = false
		
		-- Delete existing export-logs:
		RsMapDeleteExportReports()
		RsP4LogUserLabelStatus()
		
		-- Only the first dialog will have a timer on its "Yes to all" button
		global RsDialogFirstYesToAll = true
	
		-- If it is currently auto saving, wait until it finishes so all the correct states are set:
 		while ( autosave.isactive() == true ) do ()
		local autosaveWas = autosave.Enable		
		autosave.Enable = false
	
		local buildSuccess = true
		if RsDontStopForErrors then
		(
			try(
				buildSuccess = func()
			)
			catch(
				gRsUlog.LogError ("Maxscript exception: "+getCurrentException() as string)
				gRsUlog.LogError ("Exception thrown while exporting with \"RsDontStopForErrors\" set!")
			)
			gRsUlog.Validate noProgressControls:true
		)
		else
			buildSuccess = func()
		
		-- Set build-end button-outline state:
		case of 
		(
			RsMapExportCancelled:
			(
				btnExportStatusClr #cancel
				displayTempPrompt "Cancelled" 2000
			)
			buildSuccess:(btnExportStatusClr #success)
			default:(btnExportStatusClr #fail)
		)
		RsMapExportCancelled = false

		autosave.Enable = autosaveWas
		autosave.resettimer()

		-- Garbage-collect and clear Undo after export:
		gc()
		(dotnetclass "system.gc").collect()
		gRsUlog.LogDebug ("RsGetTexMapsFromObjNoStrip call count = " + (gRsCallCountRsGetTexMapsFromObjNoStrip as string))
		gRsCallCountRsGetTexMapsFromObjNoStrip = 0
		gRsUlog.ProfileEnd context:expfnDelegateScopeMsg
	)
	
	--------------------------------------------------------------
	-- Exports a single map section
	--------------------------------------------------------------
 	fn DoExportMapSection map &exportStatService:undefined doCheck:false exportAll:true = 
	(
		RsAssert (RsMapContainer == classof map) message:"Invalid RsMapContainer object supplied."
		
		local buildSuccess = true
		local sectionExportSubTask = dotnetclass "RSG.Statistics.Common.SectionExportSubTask"
		
		-- AJM: Hacky shit.  bugstar:2171892 - In-situ interior file has an object flagged as New DLC.  The map.exportObjects list contains the Milo helper
		-- But doesn't contain the children with New DLC ticked and so the object isn't being exported.  We don't need to update the entire in-sity interior
		-- so here we're just going to check the children only if it's this specific container we're exporting (rather than the RsMapGetMapContainers() function as
		-- that could easily explode many things).
		if(RsIsDLCProj() and (map.name == "SM_20" or map.name == "CS6_08" or map.name == "DT1_RD1")) do
		(
			local idxNewDLC = getattrindex "Gta Object" "New DLC"	
			local MILOObject = undefined
			local flaggedDLCObjects = #()
		
			for obj in map.objects do
			(		
				if (getattrclass obj == "Gta MILO") do
				(
					for childObj in obj.children do
					(
						if (getattrclass childObj == "Gta Object") do
						(
							if (getattr childObj idxNewDLC) do
							(
								-- Only add to exportObjects list - the objects list is a NodeChildrenArray so adding to that
								-- will link the child directly to the container.
								appendIfUnique map.exportObjects childObj
							)
						)
					)
				)		
			)
		)
		-- AJM: END of hacky shit.		

		local mapObjs = if exportAll then map.exportObjects	else map.selObjects

		-- If running "Export Selected", maps with no selected objects will be ignored
		if exportAll or (mapObjs.count != 0) do 
		(
			local isPropGrp = map.is_propgroup()
			
			-- Preexport pass; don't test map as its all done up front.
			if buildSuccess and not RsMapExportCancelled do 
			(
				gRsUlog.ProfileStart "Pre-export map section"
				if (exportStatService != undefined) then
				(
					try
					(
						exportStatService.SectionExportSubTaskStarted(sectionExportSubTask.PreExport)
					)
					catch
					(
						gRsULog.LogWarning (getCurrentException())				
						exportStatService.Dispose()
						exportStatService = undefined
					)
				)
				buildSuccess = RsPreExport map doCheck:doCheck
				if (exportStatService != undefined) then
				(
					try
					(
						exportStatService.SectionExportSubTaskCompleted(buildSuccess)
					)
					catch
					(
						gRsULog.LogWarning (getCurrentException())				
						exportStatService.Dispose()
						exportStatService = undefined
					)
				)
				gRsUlog.ProfileEnd context:"Pre-export map section"
			)
			
			--RsCheckMapContents is now called just before it's needed in RsPreExport

			-- Static Bounds pass
			-- All static collision has to be exported even if we're just exporting for one
			-- object, so always pass map.exportObjects
			if buildSuccess and not RsMapExportCancelled and 
			 (exportAll or RsQueryBoxTimeOut "Collision export?" timeout:10 yesToAll:true cancel:true) do 
			(
				local expBoundsMsg = "Export bounds"
				gRsUlog.ProfileStart expBoundsMsg

				if (exportStatService != undefined) then
				(
					try
					(
						exportStatService.SectionExportSubTaskStarted(sectionExportSubTask.CollisionExport)
					)
					catch
					(
						gRsULog.LogWarning (getCurrentException())				
						exportStatService.Dispose()
						exportStatService = undefined
					)
				)
				local selModelsIn = if exportAll then unSupplied else mapObjs
				buildSuccess = RsBoundsRoll.ExportBounds map.exportObjects exportAll:exportAll selModelsIn:selModelsIn
				if (exportStatService != undefined) then
				(
					try
					(
						exportStatService.SectionExportSubTaskCompleted(buildSuccess)
					)
					catch
					(
						gRsULog.LogWarning (getCurrentException())				
						exportStatService.Dispose()
						exportStatService = undefined
					)
				)
				gRsUlog.ProfileEnd context:expBoundsMsg
			)
			
			if buildSuccess and not RsMapExportCancelled do 
			(
				if ( not isPropGrp ) then
				(
					-- Animation pass
					if buildSuccess and not RsMapExportCancelled and 
					 (exportAll or RsQueryBoxTimeOut "Anim export?" timeout:10 yesToAll:true cancel:true) do 
					(
						gRsUlog.ProfileStart "Export animations"
						if (exportStatService != undefined) then
						(
							try
							(
								exportStatService.SectionExportSubTaskStarted(sectionExportSubTask.AnimationExport)
							)
							catch
							(
								gRsULog.LogWarning (getCurrentException())				
								exportStatService.Dispose()
								exportStatService = undefined
							)
						)
						buildSuccess = RsMapAnimation.ExportAnims mapObjs deleteCache:exportAll changelistNum:map.changelist
						if (exportStatService != undefined) then
						(
							try
							(
								exportStatService.SectionExportSubTaskCompleted(buildSuccess)
							)
							catch
							(
								gRsULog.LogWarning (getCurrentException())				
								exportStatService.Dispose()
								exportStatService = undefined
							)
						)
						gRsUlog.ProfileEnd context:"Export animations"
					)
					
					-- Geometry pass
					if buildSuccess and not RsMapExportCancelled and 
					 (exportAll or RsQueryBoxTimeOut "Geometry export?" timeout:10 yesToAll:true cancel:true) do 
					(
						gRsUlog.ProfileStart "Export Geometry"
						if (exportStatService != undefined) then
						(
							try
							(
								exportStatService.SectionExportSubTaskStarted(sectionExportSubTask.GeometryExport)
							)
							catch
							(
								gRsULog.LogWarning (getCurrentException())				
								exportStatService.Dispose()
								exportStatService = undefined
							)
						)
						local mapGeometry = RsMapGeometry()
						buildSuccess = mapGeometry.ExportMap map mapObjs map.exportObjects
						if (exportStatService != undefined) then
						(
							try
							(
								exportStatService.SectionExportSubTaskCompleted(buildSuccess)
							)
							catch
							(
								gRsULog.LogWarning (getCurrentException())				
								exportStatService.Dispose()
								exportStatService = undefined
							)
						)
						gRsUlog.ProfileEnd context:"Export Geometry"
					)

					-- TXD pass
					if buildSuccess and not RsMapExportCancelled and 
					 (exportAll or RsQueryBoxTimeOut "TXD export?" timeout:10 yesToAll:true cancel:true) do 
					(
						gRsUlog.ProfileStart "Export TXDs"
						if (exportStatService != undefined) then
						(
							try
							(
								exportStatService.SectionExportSubTaskStarted(sectionExportSubTask.TextureExport)
							)
							catch
							(
								gRsULog.LogWarning (getCurrentException())				
								exportStatService.Dispose()
								exportStatService = undefined
							)
						)
						local mapTXD = RsMapTXD()
						-- We always want to pass the entire object list for TXDs so we make sure
						-- texture/TXD usage is correctly determined
				
						buildSuccess = mapTXD.ExportAllTxds map map.exportObjects (not exportAll)
		
						if (exportStatService != undefined) then
						(
							try
							(
								exportStatService.SectionExportSubTaskCompleted(buildSuccess)
							)
							catch
							(
								gRsULog.LogWarning (getCurrentException())				
								exportStatService.Dispose()
								exportStatService = undefined
							)
						)
						gRsUlog.ProfileEnd context:"Export TXDs"
					)
					
					-- Occlusion pass
					if buildSuccess and not RsMapExportCancelled and
						(exportAll or RsQueryBoxTimeOut "Occlusion export?" timeout:10 yesToAll:true cancel:true) do
					(
						gRsUlog.ProfileStart "Export occlusion"
						if (exportStatService != undefined) then
						(
							try
							(
								exportStatService.SectionExportSubTaskStarted(sectionExportSubTask.OcclusionExport)
							)
							catch
							(
								gRsULog.LogWarning (getCurrentException())				
								exportStatService.Dispose()
								exportStatService = undefined
							)
						)						
						RsMapOcclusion.ExportAll map
						RsMapOcclusion.CreateAssetPack map
						if (exportStatService != undefined) then
						(
							try
							(
								exportStatService.SectionExportSubTaskCompleted(buildSuccess)
							)
							catch
							(
								gRsULog.LogWarning (getCurrentException())				
								exportStatService.Dispose()
								exportStatService = undefined
							)
						)
						gRsUlog.ProfileEnd context:"Export occlusion"
					)
				)
				else 
				(
					-- Nothing special for prop groups (yet).
				)
			)
			
			-- Post pass
			if buildSuccess and not RsMapExportCancelled then 
			(
				gRsUlog.ProfileStart "Post-export processing"
				buildSuccess = RsPostExport map
				gRsUlog.ProfileEnd context:"Post-export processing"
			)
			else 
			(
				gRsUlog.ProfileStart "Post-export rename"
				-- Make sure frag/proxy objects have their non-export-time names:
				gRsMapExportFragments.postExportRename()
				gRsUlog.ProfileEnd context:"Post-export rename"
			)
		)
		
		buildSuccess
	)

	--
	-- func: DoMapBuildImages
	-- desc: Resource and build all map images.
	--
	fn DoMapBuildImages maps rebuild:false patchExport:false selectedExport:false lookupDependencies:true resource:true = 
	(
		local build_success = RsMapBuildImages maps rebuild:rebuild patchExport:patchExport selectedExport:selectedExport lookupDependencies:lookupDependencies resource:resource
		format "DoMapBuildImages: %\n" build_success
		
		build_success
	)

	--------------------------------------------------------------
	-- Used when doing export selected, to make sure the cache is 
	-- filled with the map zip contents so that a full export is
	-- not needed first
	--------------------------------------------------------------
	fn RsMapExtractToCache maps = (
		
		if ( maps != undefined ) do
		(
			RsMapAsset.ExtractMapZipsToCache maps
		)
	)
	
	/*
	--------------------------------------------------------------
	-- Run a given export check
	--------------------------------------------------------------
	fn RsRunExportCheck checkType map objList = 
	(
		local mapArray = #(map)
		local returnVal = false
		
		case checkType of
		(
			"Rex" :
			(
				RsModelSetOutputDirectory (GetDir #temp)
				RsBoundCheckErrors = true
				if RsModelExportGroup objList asciiMesh:false simulate:true then
					returnVal = true
				RsBoundCheckErrors = false
			)
			default :
			(
				returnVal = true
			)
		)
		
		if (returnVal == true) then
			print "EXPORT CHECKS ARE GOOD TO GO!"
		
		returnVal
	)
	
	--------------------------------------------------------------
	-- Check to see if the previous export had errors by checking the cached log file.
	--------------------------------------------------------------
	fn RsCheckPreviousErrorLog maps =
	(
		if (maps == undefined) then
			return false
		
		for map in maps do
		(
			local cacheLog = RsConfigGetMapStreamDir() + "maps/" + map.name + "/" + map.name + ".ulog"
			gRsULog.setCacheLogFile cacheLog
			
			if (RsFileExists cacheLog) then
			(
				local errorCacheObjectList = gRsULog.getPreviousCacheErrors()
				
				print errorCacheObjectList
				
				if (errorCacheObjectList != undefined) then
				(
					for i = 1 to errorCacheObjectList.count do
					(
						local checkType = errorCacheObjectList[i].type
						local objList = errorCacheObjectList[i].objs
						
						if (RsRunExportCheck checkType map objList == false) then
							return false
					)
				)
				
				-- Kill the old cache file now that it's been checked.
				RsDeleteFiles cacheLog
			)
		)
		
		return true
	)
	*/
	
	--------------------------------------------------------------
	-- Exports all containers, passing across options
	--------------------------------------------------------------
	fn doExport exportAll:true = 
	(
		-- Early out if the user has a problem with their config.
		if not RsCheckConfigForExport() then
		(
			gRsULog.LogError ("Export Aborted")
			return false
		)
		-- Force the selection lock off.
		RsUnlockSelection()
		
		local buildSuccess = true
		RsMapExportCancelled = false
		local stopwatch = dotNetObject "System.Diagnostics.Stopwatch"
		stopwatch.Start()
		
		-- Try to close the mesh tint tool if it's open. Will eventually use a callback mechanism but this'll have to do for now.
		try (gRsMeshTintTool.RsMeshTintingForm.close()) catch ()
		
		gRsUlog.ProfileStart "Content reload"
		local maps = for map in RsMapGetMapContainers doingExport:true where map.is_exportable() and (exportAll or (map.selCount() != 0)) collect map
		RsAddMapReferences maps
		gRsUlog.ProfileEnd context:"Content reload"
		
		if ( maps.count <= 0 ) do
		(
			gRsULog.LogError ("There are no map sections to export!  Are they unique/opened for edit?")
			stopwatch.Stop()
			return false
		)
		
		local expStatSvcMsg = "exportStatsService"
		gRsUlog.ProfileStart expStatSvcMsg
		
		-- Track the export time via the stats server.
		local exportStatService = dotnetobject "RSG.RESTServices.Statistics.MapExportStatService"
		local mapNames = for map in maps collect map.Name
		
		try
		(
			exportType = if exportAll == true then "Everything" else "Selected"
			exportStatService.MapExportStarted exportType mapNames
		)
		catch
		(
			gRsULog.LogWarning (getCurrentException())
			exportStatService.Dispose()
			exportStatService = undefined
		)
		
		gRsUlog.ProfileEnd context:expStatSvcMsg
		/*
		-- Check to see if we had previous export errors and check if we want to re-check them before the next export.
		if (ckAdaptiveErrorChecking.checked == true) then
		(
			if (RsCheckPreviousErrorLog maps == false) then
				buildSuccess = false
		)
		*/
		
		-- Make sure the user is happy to lookup depenedencies (if we are exporting a lod container)
		
		local runningCheck = "gameRunningCheck"
		gRsUlog.ProfileStart runningCheck
		
		local lookupDependencies = AreLookupDependenciesRequired maps

		if( ckResource.checked == true ) then
		(
			--If game is running, cancel export
			if ( RsProjectEnableGameRunningPrompt == true and RSRemConIsGameRunning queryRestart:true == true ) do
			(
				buildSuccess = false
				gRsULog.LogError ("The game is running, export stopped")
				gRsULog.Validate()
			)
		)
		gRsUlog.ProfileEnd context:runningCheck

		local readOnlyChkMsg = "Read Only Build Check"
		gRsUlog.ProfileStart readOnlyChkMsg
		-- ExportFiles array will be list of files that will be overwritten:
		local exportFiles = #()
		if buildSuccess do (buildSuccess = RsMapReadOnlyBuildCheck maps exportFiles:exportFiles)
		gRsUlog.ProfileEnd context:readOnlyChkMsg
		
		-- ExportFiles will be ignored by dependency-getter, even if they're not checked out:
		local dependencyDialogMsg = "Dependency Dialog"
		gRsUlog.ProfileStart dependencyDialogMsg
		if buildSuccess do (buildSuccess = RsShowExportDependencyDialogForMap maps:maps forceToHead:true exportFiles:exportFiles)
		gRsUlog.ProfileEnd context:dependencyDialogMsg

		local delStreamMsg = "Deleting stream"
		gRsUlog.ProfileStart delStreamMsg
		-- flush the stream dir only for export all
		if buildSuccess and exportAll do
		(
			-- clear the streams of the containers we're exporting
			local deletingStreams = true
			for map in maps while buildSuccess and deletingStreams do
			(
				buildSuccess = RsMapSetupGlobals map

				if buildSuccess do (buildSuccess = RsMapDeleteStream())
				
				if not buildSuccess do 
				(
					buildSuccess = queryBox ("Failed delete stream for map:\n" + map.name + "\n\nDo you wish to continue export?") title:"Delete Stream failure"
					
					-- Break delete-stream loop:
					if buildSuccess do (deletingStreams = false)
				)
			)
		)
		gRsUlog.ProfileEnd context:delStreamMsg 
		
		-- If doing an export selected, check if the map containers that contain the objects, are in the cache
		-- otherwise get latest and extract them to the cache
		if ( not exportAll ) do
		(
			local extractToCacheMsg = "Extract map into cache"
			gRsUlog.ProfileStart extractToCacheMsg
			RsMapExtractToCache maps
			gRsUlog.ProfileEnd context:extractToCacheMsg
		)
		
		gRsULog.ValidateJustErrors()
		local checkMapMsg = "Check map (RsCheckMap)"
		gRsUlog.ProfileStart checkMapMsg
		if (exportStatService != undefined) then
		(
			try
			(
				exportStatService.MapCheckStarted()
			)
			catch
			(
				gRsULog.LogWarning (getCurrentException())				
				exportStatService.Dispose()
				exportStatService = undefined
			)
		)
		
		if buildSuccess do (buildSuccess = RsCheckMap maps:maps modalDialog:true)
		
		if (exportStatService != undefined) then
		(
			try
			(
				exportStatService.MapCheckCompleted(buildSuccess)
			)
			catch
			(
				gRsULog.LogWarning (getCurrentException())
				exportStatService.Dispose()
				exportStatService = undefined
			)
		)
		gRsUlog.ProfileEnd context:checkMapMsg

		gRsUlog.ProfileStart "Check for related scene geometry"
		-- See if any non-selected objects need to be exported, and offer to do so
		if not exportAll and buildSuccess and not RsMapExportCancelled do 
		(
			local exportsel = selection as array
			RsMapGeometry.checkMissing exportsel
			select exportsel
		)
		gRsUlog.ProfileEnd context:"Check for related scene geometry"

		gRsUlog.ProfileStart "Reset globals"
		-- Reset cross-map globals.
		RsMapResetCrossMapGlobals()
		gRsUlog.ProfileEnd context:"Reset globals"

		gRsUlog.ProfileStart ("Export all map containers")
		-- Loop through all RsMapContainers for the scene.		
		for map in maps while buildSuccess and not RsMapExportCancelled do
		(
			if (exportStatService != undefined) then
			(
				try
				(
					exportStatService.SectionExportStarted(map.Name)
				)
				catch
				(
					gRsULog.LogWarning (getCurrentException())
					exportStatService.Dispose()
					exportStatService = undefined
				)
			)
			
			-- Stop map-loop if any section fails to export
			local persectionmsg = ("Exporting map container: " + (map.name as string))
			gRsUlog.ProfileStart persectionmsg
			buildSuccess = DoExportMapSection map exportStatService:&exportStatService exportAll:exportAll
			gRsUlog.ProfileEnd context:persectionmsg
			
			if (exportStatService != undefined) then
			(
				try
				(
					exportStatService.SectionExportCompleted(buildSuccess)
				)
				catch
				(
					gRsULog.LogWarning (getCurrentException())
					exportStatService.Dispose()
					exportStatService = undefined
				)
			)
		)
		gRsUlog.ProfileEnd context:("Export all map containers")

		gRsUlog.ProfileStart "Build images"
		-- Resource and build all maps in a single pass.
		if ( buildSuccess and not RsMapExportCancelled ) do
		(
			if (exportStatService != undefined) then
			(
				try
				(
					local mapNames = #()
					for map in maps do
					(
						append mapNames map.Name
					)
					
					exportStatService.ImageBuildStarted(mapNames)
				)
				catch
				(
					gRsULog.LogWarning (getCurrentException())
					exportStatService.Dispose()
					exportStatService = undefined
				)
			)

			buildSuccess = ( DoMapBuildImages maps rebuild:exportAll patchExport:false selectedExport:(not exportAll) lookupDependencies:lookupDependencies resource:ckResource.checked )
						
			if (exportStatService != undefined) then
			(
				try
				(
					exportStatService.ImageBuildCompleted(buildSuccess)
				)
				catch
				(
					gRsULog.LogWarning (getCurrentException())
					exportStatService.Dispose()
					exportStatService = undefined
				)
			)
		)
		gRsUlog.ProfileEnd context:"Build images"

		gRsUlog.ProfileStart "Stats generation"
		-- genstats pass moved here so it happens before the map build stage
		if buildSuccess and not RsMapExportCancelled do 
		(
			for map in maps while buildSuccess and not RsMapExportCancelled do
			(
				RsMapSetupGlobals map
				-- create export report for this map section...
				buildSuccess = RsSceneXmlExportStats()
			)
		)
		gRsUlog.ProfileEnd context:"Stats generation"
		
		gRsUlog.ProfileStart "Post build processing"
		if buildSuccess and not RsMapExportCancelled do
		(
			format "RsPostBuild call from doExport\n"
			RsPostBuild maps:maps
		)
		gRsUlog.ProfileEnd context:"Post build processing"
		
		gRsUlog.ProfileStart "Perforce post export add"
		gRsPerforce.postExportAdd cancel:(not buildSuccess or RsMapExportCancelled) exclusive:true
		gRsUlog.ProfileEnd context:"Perforce post export add"
		
		if (exportStatService != undefined) then
		(
			try
			(
				exportStatService.MapExportCompleted(buildSuccess)
			)
			catch
			(
				gRsULog.LogWarning (getCurrentException())
				exportStatService.Dispose()
				exportStatService = undefined
			)
		)
		
		stopwatch.Stop()
		local reportGenerator = dotnetobject "RSG.RESTServices.Statistics.MapExportReportGenerator"
		if (exportStatService != undefined and exportStatService.Timings != undefined) then
		(
			reportGenerator.GenerateExportSummary(exportStatService.Timings)
			exportStatService.Dispose()
			exportStatService = undefined
		)
		else
		(
			reportGenerator.GenerateExportSummary(stopwatch.ElapsedMilliseconds)
		)
		
		gRsULog.Validate()
		if ( buildSuccess ) do RsMapShowExportReports maps
		
		return buildSuccess
			
		)
	
	--------------------------------------------------------------
	-- Exports all map sections
	--------------------------------------------------------------
	fn doExportAll = 
	(
		doExport exportAll:true
	)
	
	--------------------------------------------------------------
	-- Exports selected objects
	--------------------------------------------------------------
	fn doExportSelected = 
	(
		doExport exportAll:false
	)
	
	--------------------------------------------------------------
	-- Exports map containers for selected objects
	--------------------------------------------------------------
	fn doExportContainer = 
	(
		-- Early out if the user has a problem with their config.
		if not RsCheckConfigForExport() then
		(
			gRsULog.LogError ("Export Aborted")
			return false
		)
		
		local buildSuccess = true
		local stopwatch = dotNetObject "System.Diagnostics.Stopwatch"
		stopwatch.Start()
		
		gRsUlog.ProfileStart "Content reload"
		RsProjectContentReload()

		local allMaps = RsMapGetMapContainers doingExport:true
		local exportMaps = #()

		local lookupDependencies = true

		for obj in selection do 
		(
			local contMap = RsMapObjectGetMapContainerFor obj maps:allMaps
			if (undefined!=contMap and contMap.is_exportable()) and (contMap.is_container()) and (contMap.cont.IsOpen()) do 
			(
				appendIfUnique exportMaps contMap
			)
		)
		gRsUlog.ProfileEnd context:"Content reload"
		
		-- Track the export time via the stats server.
		local exportStatService = dotnetobject "RSG.RESTServices.Statistics.MapExportStatService"
		local mapNames = for map in exportMaps collect map.Name
		try
		(
			exportStatService.MapExportStarted "Container" mapNames
		)
		catch
		(
			gRsULog.LogWarning (getCurrentException())
			exportStatService.Dispose()
			exportStatService = undefined
		)
		
		if (exportMaps.count == 0) then 
		(
			RsMapExportCancelled = true
			messageBox "No suitable objects selected.\nPlease select open containers or containerised objects." title:"Invalid selection"
		)
		else 
		(
			-- Make sure the user is happy to lookup depenedencies (if we are exporting a lod container)
			lookupDependencies = AreLookupDependenciesRequired exportMaps

			if( RsProjectEnableGameRunningPrompt == true and ckResource.checked == true ) then
			(
				--If game is running, cancel export
				if ( RSRemConIsGameRunning queryRestart:true == true ) do
				(
					buildSuccess = false
					gRsULog.LogError ("The game is running, export stopped")
					gRsULog.Validate()
				)
			)

			gRsUlog.ProfileStart "Read Only Build Check"
			-- ExportFiles array will be list of files that will be overwritten:
			local exportFiles = #()
			if buildSuccess do (buildSuccess = RsMapReadOnlyBuildCheck exportMaps exportFiles:exportFiles)
			gRsUlog.ProfileEnd context:"Read Only Build Check"
		
			gRsUlog.ProfileStart "Dependency Dialog"
			-- ExportFiles will be ignored by dependency-getter, even if they're not checked out:
			if buildSuccess do (buildSuccess = RsShowExportDependencyDialogForMap maps:exportMaps forceToHead:true exportFiles:exportFiles)
			gRsUlog.ProfileEnd context:"Dependency Dialog"
			
			if buildSuccess do 
			(
				gRsUlog.ProfileStart "Deleting stream"
				-- clear the streams of the containers we're exporting
				local deletingStreams = true
				for map in exportMaps while buildSuccess and deletingStreams do
				(
					buildSuccess = RsMapSetupGlobals map

					if buildSuccess do (buildSuccess = RsMapDeleteStream())
					
					if not buildSuccess do 
					(
						buildSuccess = queryBox ("Failed delete stream for map:\n" + map.name + "\n\nDo you wish to continue export?") title:"Delete Stream failure"
						
						-- Break delete-stream loop:
						if buildSuccess do (deletingStreams = false)
					)
				)
				gRsUlog.ProfileEnd context:"Deleting stream"
			)
			
			if buildSuccess do 
			(
				gRsUlog.ProfileStart "Check map"
				if (exportStatService != undefined) then
				(
					try
					(
						exportStatService.MapCheckStarted()
					)
					catch
					(
						gRsULog.LogWarning (getCurrentException())				
						exportStatService.Dispose()
						exportStatService = undefined
					)
				)
		
				buildSuccess = RsCheckMap maps:exportMaps modalDialog:true
				
				if (exportStatService != undefined) then
				(
					try
					(
						exportStatService.MapCheckCompleted(buildSuccess)
					)
					catch
					(
						gRsULog.LogWarning (getCurrentException())
						exportStatService.Dispose()
						exportStatService = undefined
					)
				)
				gRsUlog.ProfileEnd context:"Check map"
			)

			gRsUlog.ProfileStart "Export all map sections"
			for map in exportMaps while (buildSuccess and not RsMapExportCancelled) do 
			(
				if (exportStatService != undefined) then
				(
					try
					(
						exportStatService.SectionExportStarted(map.Name)
					)
					catch
					(
						gRsULog.LogWarning (getCurrentException())
						exportStatService.Dispose()
						exportStatService = undefined
					)
				)
				
				buildSuccess = DoExportMapSection map exportStatService:&exportStatService doCheck:false
				
				if (exportStatService != undefined) then
				(
					try
					(
						exportStatService.SectionExportCompleted(buildSuccess)
					)
					catch
					(
						gRsULog.LogWarning (getCurrentException())
						exportStatService.Dispose()
						exportStatService = undefined
					)
				)
			)
			gRsUlog.ProfileEnd context:"Export all map sections"
		)

		gRsUlog.ProfileStart "Build images"
		-- Resource and build all maps in a single pass.
		if ( buildSuccess and not RsMapExportCancelled ) do
		(
			if (exportStatService != undefined) then
			(
				try
				(
					local mapNames = #()
					for map in exportMaps do
					(
						append mapNames map.Name
					)
					
					exportStatService.ImageBuildStarted(mapNames)
				)
				catch
				(
					gRsULog.LogWarning (getCurrentException())
					exportStatService.Dispose()
					exportStatService = undefined
				)
			)
						
			buildSuccess = ( DoMapBuildImages exportMaps rebuild:false patchExport:false lookupDependencies:lookupDependencies resource:ckResource.checked )
			
			if (exportStatService != undefined) then
			(
				try
				(
					exportStatService.ImageBuildCompleted(buildSuccess)
				)
				catch
				(
					gRsULog.LogWarning (getCurrentException())
					exportStatService.Dispose()
					exportStatService = undefined
				)
			)
		)
		gRsUlog.ProfileEnd context:"Build images"
		
		gRsUlog.ProfileStart "Stats generation"
		-- genstats pass moved here so it happens before the map build stage
		if buildSuccess and not RsMapExportCancelled do 
		(
			for map in exportMaps while buildSuccess and not RsMapExportCancelled do
			(
				RsMapSetupGlobals map
				-- create export report for this map section...
				buildSuccess = RsSceneXmlExportStats()
			)
		)
		gRsUlog.ProfileEnd context:"Stats generation"
		
		gRsUlog.ProfileStart "Post build processing"
		if buildSuccess do
		(
			format "RsPostBuild\n"
			RsPostBuild maps:exportMaps
		)
		gRsUlog.ProfileEnd context:"Post build processing"
		
		gRsUlog.ProfileStart "Perforce post export add"
		gRsPerforce.postExportAdd cancel:(not buildSuccess) exclusive:true
		gRsUlog.ProfileEnd context:"Perforce post export add"
		
		if (exportStatService != undefined) then
		(
			try
			(
				exportStatService.MapExportCompleted(buildSuccess)
			)
			catch
			(
				gRsULog.LogWarning (getCurrentException())
			)
		)
		
		stopwatch.Stop()
		local reportGenerator = dotnetobject "RSG.RESTServices.Statistics.MapExportReportGenerator"
		if (exportStatService != undefined and exportStatService.Timings != undefined) then
		(
			reportGenerator.GenerateExportSummary(exportStatService.Timings)
			exportStatService.Dispose()
			exportStatService = undefined
		)
		else
		(
			reportGenerator.GenerateExportSummary(stopwatch.ElapsedMilliseconds)
		)
		RsMapShowExportReports exportMaps
		
		buildSuccess
	)
		
	--
	-- name: doExportPerMap
	-- desc:
	--
	fn doExportPerMap func: maps: = 
	(
		RsMapDeleteExportReports()
		buildSuccess = true
		
		gRsUlog.ProfileStart "Get map containers"
		if (maps == unsupplied) do 
		(
			maps = for map in RsMapGetMapContainers doingExport:true where map.is_exportable() collect map
		)
		gRsUlog.ProfileEnd context:"Get map containers"
		local multipleMaps = (maps.count > 1)

		if( ckResource.checked == true ) then
		(
			--If game is running, cancel export
			if ( RSRemConIsGameRunning queryRestart:true == true ) do
			(
				buildSuccess = false
				gRsULog.LogError ("The game is running, export stopped")
				gRsULog.Validate()
			)
		)

		if buildSuccess do 
		( 
			gRsUlog.ProfileStart "Read Only Build Check"
			buildSuccess = RsMapReadOnlyBuildCheck maps
			gRsUlog.ProfileEnd context:"Read Only Build Check"
		)
		
		if buildSuccess do 
		(
			gRsUlog.ProfileStart "Check map"
			buildSuccess = RsCheckMap maps:maps modalDialog:true
			gRsUlog.ProfileEnd context:"Check map"
		)
		
		for map in maps while buildSuccess and not RsMapExportCancelled do
		(
			gRsUlog.ProfileStart "Pre-export maps"
			buildSuccess = RsPreExport map doCheck:false
			gRsUlog.ProfileEnd context:"Pre-export maps"
			
			if (buildSuccess and not RsMapExportCancelled) do 
			(
				gRsUlog.ProfileStart "Check maps"
				buildSuccess = func map
				gRsUlog.ProfileEnd context:"Check maps"
			)

			if (buildSuccess and not RsMapExportCancelled) do 
			(
				gRsUlog.ProfileStart "Post-export maps"
				buildSuccess = RsPostExport map
				gRsUlog.ProfileEnd context:"Post-export maps"
			)
		)
		
		if not buildSuccess do 
		(
			-- Make sure frag/proxy objects have their non-export-time names:
			-- (normally done as part of postExport)
			gRsUlog.ProfileStart "Post-export rename"
			gRsMapExportFragments.postExportRename()
			gRsUlog.ProfileEnd context:"Post-export rename"
		)

		gRsUlog.ProfileStart "Post build processing"
		if buildSuccess and not RsMapExportCancelled do
			RsPostBuild maps:maps
		gRsUlog.ProfileEnd context:"Post build processing"
		
		gRsUlog.ProfileStart "Perforce post-export add"
		gRsPerforce.postExportAdd cancel:(not buildSuccess or RsMapExportCancelled) exclusive:true
		gRsUlog.ProfileEnd context:"Perforce post-export add"
		
		RsMapShowExportReports maps
		
		buildSuccess
	)
	
	fn doBuild rebuild:false = 
	(
		local buildSuccess = true
		
		RsMapDeleteExportReports()
		local maps = for map in RsMapGetMapContainers doingExport:true where map.is_exportable() collect map
		
		--If game is running, cancel export
		if ( RSRemConIsGameRunning queryRestart:true == true ) do
		(
			buildSuccess = false
			gRsULog.LogError ("The game is running, export stopped")
			gRsULog.Validate()
		)
		
		if buildSuccess do
		(
			gRsUlog.ProfileStart "Read Only Build Check"
			buildSuccess = RsMapReadOnlyBuildCheck maps
			gRsUlog.ProfileEnd context:"Read Only Build Check"
		)
		
		for map in maps while buildSuccess do
		(
			gRsUlog.ProfileStart "Pre-export maps"
			buildSuccess = RsPreExport map doCheck:false
			gRsUlog.ProfileEnd context:"Pre-export maps"
			
			if buildSuccess do 
			(
				gRsUlog.ProfileStart "Post-export maps"
				buildSuccess = RsPostExport map
				gRsUlog.ProfileEnd context:"Post-export maps"
			)
		)
		
		if not buildSuccess do 
		(
			-- Make sure frag/proxy objects have their non-export-time names:
			-- (normally done as part of postExport)
			gRsUlog.ProfileStart "Post-export rename"
			gRsMapExportFragments.postExportRename()
			gRsUlog.ProfileEnd context:"Post-export rename"
		)
		
		-- Resource and build all maps in a single pass.
		if ( buildSuccess and not RsMapExportCancelled ) do
		(
			gRsUlog.ProfileStart "Map build images"
			buildSuccess = ( DoMapBuildImages maps rebuild:rebuild patchExport:false lookupDependencies:true resource:true )
			gRsUlog.ProfileEnd context:"Map build images"
		)
		
		if ( buildSuccess and not RsMapExportCancelled ) do
		(
			gRsUlog.ProfileStart "Post-build processing"
			RsPostBuild maps:maps
			gRsUlog.ProfileEnd context:"Post-build processing"
		)
		
		gRsUlog.ProfileStart "Perforce post-export add"
		gRsPerforce.postExportAdd cancel:(not buildSuccess or RsMapExportCancelled) exclusive:true
		gRsUlog.ProfileEnd context:"Perforce post-export add"

		RsMapShowExportReports maps
		
		buildSuccess
	)
	
	fn doRebuild = 
	(
		doBuild rebuild:true
	)
	
	fn doTestMap previewMask:RsMapPreviewBits_All = 
	(
		local success = true
		
		local maps = for map in RsMapGetMapContainers doingExport:true where map.is_exportable() collect map
		
		gRsUlog.ProfileStart "RsCheckMap(All Maps)"
		success = RsCheckMap maps:maps modalDialog:false
		gRsUlog.ProfileEnd context:"RsCheckMap(All Maps)"
		
		success = RsMapReadOnlyBuildCheck maps
		
		gRsUlog.ProfileStart "Pre-export maps (docheck:false batchValidation:true)"
		for map in maps while success do
		(
			--batchValidation allows to skip individual SceneXmlValidate() and call that after that on all maps at once
			success = ( RsPreExport map docheck:false batchValidation:true ) 
		)
		gRsUlog.ProfileEnd context:"Pre-export maps (docheck:false batchValidation:true)"
	
		-- batchValidation happens after all preexport took place
		-- so skipXmlExport since it happened in PreExport
		gRsUlog.ProfileStart "Batch Scene Xml Validation"
		if ( success ) do
		(
			success = RsBatchSceneXmlValidate loadedMaps:maps skipXmlExport:true
		)
		gRsUlog.ProfileEnd context:"Batch Scene Xml Validation"
	
		-- Update status-colour before showing messageBox
		if success do   
		(
			btnExportStatusClr #success
			messageBox "No problems found" title:"Map-test passed"
		)
		
		success
	)
	
	--
	-- func: doDeleteStream
	-- desc: Delete currently selected map section's stream
	--
	fn doDeleteStream = 
	(
		local maps = for map in RsMapGetMapContainers() where map.is_exportable() collect map
		
		local success = true
		
		for map in maps do
		(
			RsMapSetupGlobals map

			local msg = stringStream ""
			format "Are you sure you want to delete the % map's stream?\n\nYou will need to do an Export Container/PropGroup or Export Everything afterwards." RsMapName to:msg

			if ( querybox (msg as string) ) do 
			(
				success = RsMapDeleteStream()
				
				-- Update status-colour as it goes
				if success then (btnExportStatusClr #success) else (btnExportStatusClr #fail)
			)
		)
		
		success
	)
	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////

	--
	-- event: btnExportAll pressed
	-- desc: Export all available map sections in this file (containers, prop groups etc).
	--
	on btnExportAll pressed do 
	(
		gRsULog.ClearLogDirectory()

		gRsULog.Init "Map Export All" appendToFile:false
		
		local exportAllMsg = "Export All"
		gRsUlog.ProfileStart exportAllMsg
		local timer = ScriptTimer()
		timer.start()
		
		if ( RsProjectEnableContainerAttributesWindow == true ) then
			RsRsContainerAttributesEditorRoll useSelection:false
	
		RsMapResetCrossMapGlobals()
		runExportFunc DoExportAll btnExportAll
		
		timer.end()
		format "[Map Export All] Total Time Elapsed: %s\n" ( timer.interval() / 1000.0 )
		
		gRsUlog.ProfileEnd context:exportAllMsg
		
		if (gRsUlog.ValidateProfileContext()) then
			gRsUlog.LogError ("Profiling scopes are out of sync. Not all scopes have been closed:"+gRsUlog.ProfileContext() as string)
		gRsUlog.Validate()
	)

	--
	-- event: btnExportSel pressed
	-- desc: Export Selected objects to map sections in this file (container, prop groups etc).
	--
	on btnExportSel pressed do 
	(
		gRsULog.ClearLogDirectory()

		gRsULog.Init "Map Export Selected" appendToFile:false
		gRsUlog.ProfileStart "Export selected"
		local timer = ScriptTimer()
		timer.start()
		RsMapResetCrossMapGlobals()
		runExportFunc DoExportSelected btnExportSel
		timer.end()
		format "[Map Export Selection] Total Time Elapsed: %s\n" ( timer.interval() / 1000.0 )
		gRsUlog.ProfileEnd context:"Export selected"
		
		if (gRsUlog.ValidateProfileContext()) then
			gRsUlog.LogError ("Profiling scopes are out of sync. Not all scopes have been closed:"+gRsUlog.ProfileContext() as string)
		gRsUlog.Validate()
	)

	--
	-- event: btnExportContainer pressed 
	-- desc: Export currently selected map section (container).
	--
	on btnExportContainer pressed do 
	(
		gRsULog.ClearLogDirectory()

		gRsULog.Init "Map Export Container" appendToFile:false
		gRsUlog.ProfileStart "Export Container"
		local timer = ScriptTimer()
		timer.start()
		
		if ( RsProjectEnableContainerAttributesWindow == true ) then
			RsRsContainerAttributesEditorRoll useSelection:true
		
		RsMapResetCrossMapGlobals()
		runExportFunc doExportContainer btnExportContainer
		
		timer.end()
		format "[Map Export Container] Total Time Elapsed: %s\n" ( timer.interval() / 1000.0 )
		gRsUlog.ProfileEnd context:"Export Container"
		
		if (gRsUlog.ValidateProfileContext()) then
			gRsUlog.LogError ("Profiling scopes are out of sync. Not all scopes have been closed:"+gRsUlog.ProfileContext() as string)
		gRsUlog.Validate()
	)

	on ddlNetworkServer selected idx do
	(
		RsMapNetworkExportServerIdx = idx
	)
	
	--
	-- event: btnOpenAutomationMonitor pressed
	-- desc: Opens the automation monitor inside the workbench
	--
	on btnOpenAutomationMonitor pressed do
	(
		local AUTOMATIONMONITOREXE = ( RsConfigGetToolsBinDir() + "/AutomationMonitor/AutomationMonitor.exe" )		
		shellLaunch AUTOMATIONMONITOREXE ""
	)
	
	--
	-- event: btnMapNetworkExport pressed
	-- desc: Export this max file via a network machine.
	--
	on btnMapNetworkExport pressed do
	(
		gRsULog.ClearLogDirectory()

		if (not QueryBox "Are you sure you want to set up a map network export job?") do return false
		
		gRsULog.Init "Map Network Export" appendToFile:false	
		
		local success = RsMapNetworkExport()
		if (success and gRsULog.ValidateJustErrors()) then
		(
			Messagebox "Network export queued, check the workbench automation monitor."
		)
		else
		(	
			gRsULog.ValidateJustErrors()
			Messagebox "Network export queue failed."			
		)
	)

	--------------------------------------------------------------
	-- Build Image button pressed
	--------------------------------------------------------------
	on btnBuild pressed do 
	(
		gRsULog.ClearLogDirectory()

		gRsULog.Init "Build image(s)" appendToFile:false
		gRsUlog.ProfileStart "Build image(s)"
		runExportFunc doBuild btnBuild
		gRsUlog.ProfileEnd context:"Build image(s)"
		
		if (gRsUlog.ValidateProfileContext()) then
			gRsUlog.LogError ("Profiling scopes are out of sync. Not all scopes have been closed:"+gRsUlog.ProfileContext() as string)
		gRsUlog.Validate()
	)
	
	--------------------------------------------------------------
	-- Rebuild Image button pressed
	--------------------------------------------------------------	
	on btnRebuild pressed do 
	(
		gRsULog.ClearLogDirectory()

		gRsULog.Init "REbuild image(s)" appendToFile:false
		gRsUlog.ProfileStart "REbuild image(s)"
		runExportFunc doRebuild btnRebuild
		gRsUlog.ProfileEnd context:"REbuild image(s)"
		
		if (gRsUlog.ValidateProfileContext()) then
			gRsUlog.LogError ("Profiling scopes are out of sync. Not all scopes have been closed:"+gRsUlog.ProfileContext() as string)
		gRsUlog.Validate()
	)
	
	--------------------------------------------------------------
	-- Test Objects button pressed
	--------------------------------------------------------------
	on btnTestObjs pressed do 
	(
		gRsULog.ClearLogDirectory()

		gRsULog.Init "Test Objects" appendToFile:false
		gRsUlog.ProfileStart "Test Objects"
		runExportFunc RsCheckMap btnTestObjs
		gRsUlog.ProfileEnd context:"Test Objects"
		
		if (gRsUlog.ValidateProfileContext()) then
			gRsUlog.LogError ("Profiling scopes are out of sync. Not all scopes have been closed:"+gRsUlog.ProfileContext() as string)
		gRsUlog.Validate()
	)

	--------------------------------------------------------------
	-- Test Map button pressed
	--------------------------------------------------------------
	on btnTestMap pressed do 
	(
		gRsULog.ClearLogDirectory()

		gRsULog.Init "Test Map" appendToFile:false
		gRsUlog.ProfileStart "Test Map"
		runExportFunc doTestMap btnTestMap
		gRsUlog.ProfileEnd context:"Test Map"
		
		if (gRsUlog.ValidateProfileContext()) then
			gRsUlog.LogError ("Profiling scopes are out of sync. Not all scopes have been closed:"+gRsUlog.ProfileContext() as string)
		gRsUlog.Validate()
	)
	
	--------------------------------------------------------------
	-- Test for dupe objects button pressed
	--------------------------------------------------------------
	on btnTestForDupeObjs pressed do
	(
		gRsULog.ClearLogDirectory()

		gRsULog.Init "Geom repeats" appendToFile:false
		RsMapExportCancelled = false
		RsMapCheckGeometryRepeats $objects
		gRsULog.ValidateJustErrors()	
	)
	
	--
	-- Delete Stream button pressed
	--
	on btnDeleteStream pressed do 
	(
		runExportFunc doDeleteStream btnDeleteStream
	)

	--------------------------------------------------------------
	-- opening rollout
	--------------------------------------------------------------
	on RsMapRoll open do 
	(
		-- Start the Listener Log:
		RsMakeSurePathExists( RsConfigGetLogDir() )
		openLog (RsConfigGetLogDir() + "ListenerLog_MapExporter.txt")
		
		-- Populate the dropdownlist with possible network export servers.  If the person's studio
		-- has an entry, it'll default to that.
		try 
		(
			if (RsMapNetworkExportParameters.count == 0) do
			(
				configFactory = dotnetclass "RSG.Base.Configuration.ConfigFactory"				
				autoConfig = configFactory.CreateAutomationServicesConfig(gRsProject)
				networkExportParams = autoConfig.GetAllServices("MapNetworkExport")				

				-- Default selection
				RsMapNetworkExportServerIdx = 1
				
				if ( networkExportParams != undefined ) do
				(
					iter = networkExportParams.GetEnumerator()
					while ( iter.MoveNext() ) do
					(
						append RsMapNetworkExportParameters iter.Current
					)

					ddlNameItems = for server in RsMapNetworkExportParameters collect
					(
						server.Studio.FriendlyName
					)
					ddlNetworkServer.Items = ddlNameItems	
					
					config = configFactory.CreateConfig() -- For Studios
					thisStudioName = config.Studios.ThisStudio.FriendlyName
					thisStudioIdx = finditem ddlNameItems thisStudioName
					if ( thisStudioIdx != 0 ) do 
					(
						ddlNetworkServer.Selection = thisStudioIdx
						RsMapNetworkExportServerIdx = thisStudioIdx
					)
				)
			)
		)
		catch 
		(
			print ("Exception while trying to get studio list: " + getCurrentException())
			gRsULog.LogWarning ("Exception while trying to get studio list: " + getCurrentException())
		)
	)

	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	on RsMapRoll close do 
	(		
		-- Close the Listener Log:
		closeLog()
	)
	
	on RsMapRoll rolledUp down do 
	(
		RsSettingWrite "rsmap" "rollup" (not down)
	)
)

rollout RsOcclusionRoll "Map Occlusion"
(
	button btnExport "Export Occlusion" width:100
	
	on btnExport pressed do (
		
		-- AJM: This was true for some reason when starting this
		RsMapExportCancelled = false
		gRsULog.ClearLogDirectory()
		RsMapResetCrossMapGlobals()
		
		gRsULog.Init "Export Occlusion" appendToFile:false
		local maps = RsMapGetMapContainers() 
		local exportMaps = #()
		for obj in selection do 
		(
			local contMap = RsMapObjectGetMapContainerFor obj maps:maps
			if (undefined != contMap and contMap.is_exportable()) and (contMap.is_container()) and (contMap.cont.IsOpen()) do 
			(
				appendIfUnique exportMaps contMap
			)
		)
		
		if (exportMaps.count == 0) then 
		(
			RsMapExportCancelled = true
			gRsUlog.LogError "No suitable objects selected.\nPlease select open containers or containerised objects." title:"Invalid selection"
			return gRsUlog.validate()
		)
		else 
		(	
			local buildSuccess = true
			
			-- If game is running, cancel export
			if ( RSRemConIsGameRunning queryRestart:true == true ) do
			(
				buildSuccess = false
				gRsULog.LogError ("The game is running, export stopped")
				return gRsULog.Validate()
			)
			
			if ( buildSuccess ) then
			(			
				for map in exportMaps while (buildSuccess and not RsMapExportCancelled) do 
				(
					buildSuccess = RsMapOcclusion.ExportAll map
					if ( buildSuccess ) do
					(						
						buildSuccess = RsMapOcclusion.CreateAssetPack map
					)
					
				)
			)
			
			if ( buildSuccess ) then
			(
				RsMapRoll.DoMapBuildImages exportMaps
			)
			
			if ( not buildSuccess ) then
			(
				MessageBox "Occlusion export failed."
			)
		)
	)

	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	on RsOcclusionRoll rolledUp down do 
	(
		RsSettingWrite "rsmapocclusion" "rollup" (not down)
	)
)


fn RsTransplantTextureTemplate fnameFrom fnameTo = (

	currentTemplateFilename = ""

	if ( RsFileExists fnameFrom) and ( RsFileExists fnameTo ) then (
	
		try(
			
			xmlFrom = XmlDocument()
			xmlFrom.load fnameFrom
			pElemsFrom = xmlFrom.document.SelectNodes( "/rage__CTextureConversionSpecification/parent" )
	
			pElemFrom = pElemsFrom.ItemOf(0)
			currentTemplateFilename = pElemFrom.InnerText        
	
			newTemplateFilename = substituteString currentTemplateFilename "${RS_ASSETS}" "$(core_assets)"
	
			xmlTo = XmlDocument()
			xmlTo.load fnameTo
			pElemsTo = xmlTo.document.SelectNodes( "/rage__CTextureConversionSpecification/parent" )
			
			if (pElemsTo != undefined) then 
			(
				for i = 0 to (pElemsTo.Count-1) do
				(
					local pElemTo = pElemsTo.ItemOf(i)
					if (pElemTo == undefined) do continue
					
					pElemTo.InnerText = newTemplateFilename
				)
			)
	
			xmlTo.Save fnameTo
	
			xmlFrom.Release()
			xmlTo.Release()
		)catch(
			--catch 
			format "Exception: %\n" (getCurrentException())
		)
	)
)


fn getAllChildrenRecurse miloChildObj &arrayToAppend firstRun:false = 
(
	if (not firstRun) do ( appendIfUnique arrayToAppend miloChildObj )
	for childObj in miloChildObj.children do
	(
		getAllChildrenRecurse childObj arrayToAppend
	)
)


rollout RsMapTexTemplates "TCS Templates"
(
	button btnEditTemplates "Edit Texture TCS Templates" width:150
	group "DLC ONLY"(
		button btnCopyMainGameTemplates "All TCS files "  width:150
		button btnCopyMainGameTemplatesForSelectedObjects "Selected TCS Only"  width:150
	)

	group "Liberty Only"(
		button btnCopyAllTCSFilesEntriesToLiberty "All TCS files" width:150
		button btnCopySelectedTCSFilesEntriesToLiberty "Selected TCS Only" width:150
	)
	
	fn copyTCSTemplatesFromMainGame useSelectedObjects:false =
	(
		maps = RsMapGetMapContainers()
		RsContentTree.SetupGlobalsFromMapsAndLoadContentTree maps forceReload:true
		
		if (RsIsDLCProj()) then 
		( 
			gRsULog.ClearLogDirectory()
			newDLCIndex = getattrindex "Gta Object" "New DLC"
			TXDDLCIndex = getattrindex "Gta Object" "TXD DLC"
			
			for map in RsMapGetMapContainers() do
			(		
				-- Get selected objects that are in this container
				objList = if (useSelectedObjects) then
				(
					for selObj in selection where ( (RsMapObjectGetMapContainerFor selObj).name == map.name ) collect selObj
				)
				-- Or use the objects in this container
				else map.objects
				
				miloObjects = #()
				for o in objList where getattrclass o == "Gta MILO" do
				(
					::getAllChildrenRecurse o miloObjects firstRun:true
				)					
				join objList miloObjects
				
				dlcObjectList = for o in objList where 
				( 
					(getattrclass o == "Gta Object") and ((getattr o newDLCIndex) or (getattr o TXDDLCIndex))
				) collect o	
				
				if (dlcObjectList.count == 0) do continue
				
				tcsDir = RsConfigGetTCSMapsRoot()
				
				tcsFileList = #()
				mainGameList = #()
				
				mapName = if (map.name != undefined) then (toLower map.name) else ""
				
				for dlcObj in dlcObjectList do 
				(
					objtexmaplist = #()
					objmaxsizelist = #()
					objisbumplist = #()
					objexemptionlist = #()
					objtexmaptypelist = #()
					
					RsGetTexMapsFromObjNoStrip dlcObj objtexmaplist objmaxsizelist objisbumplist exemptionlist:objexemptionlist maptypelist:objtexmaptypelist
					
					for i = 1 to objtexmaplist.count do
					(					
						tcsFile = ""			
						local outputnamestrip = RsStripTexturePath objtexmaplist[i]
						outputnamestrip = (filterstring outputnamestrip ".")[1]
						
						if (not objexemptionlist[i]) then
						(			
							-- DLC project unique TCS path. 
							local mapPathFile = tcsDir + (RsGetRelativeMapDir MapName:mapName) + outputnamestrip + ".tcs"
							-- Main Game's unique TCS path
							local mapPathFileMainGame = (substituteString mapPathFile (RsConfigGetAssetsDir()) (RsConfigGetAssetsDir core:true))

							-- If the TCS is in a unique path in the main game TCS folder, we're using that
							if (RsFileExists mapPathFileMainGame or ((gRsPerforce.exists #(mapPathFileMainGame))[1] ) ) then
							(
								-- Use the DLC project unique TCS folder location
								tcsFile = mapPathFile
							)
							else
							(
								-- Use the DLC project main TCS folder
								tcsFile = (tcsDir + outputnamestrip + ".tcs")
							)	
						)
						else
						(
							tcsFile = RsConfigGetAssetsDir() + "metadata/textures/maps_other/"
							
							case of
							(
								-- The CableMap is done using matchPattern as to find
								-- out if it is a CableMap requires the material which we don't have at this stage.
								(matchPattern objtexmaptypelist[i] pattern:"*Cable*"):
								(
									tcsFile += "cable_map/"
								)
								(RsIsDistanceMap objtexmaptypelist[i]):
								(
									tcsFile += "distance_map/"
								)
								(RsIsTintPalette objtexmaptypelist[i]):
								(
									tcsFile += "tint_pal/"
								)
								default:
								(
									gRsUlog.LogWarning ("Texture is marked as resize-exempt but its type cannot be determined: " + (outputnamestrip as string) + ".  Skipping")
								)
							)
							-- DLC project unique TCS path.  
							local mapPathFile = tcsDir + (RsGetRelativeMapDir MapName:mapName) + outputnamestrip + ".tcs"
							-- Main Game's unique TCS path
							local mapPathFileMainGame = (substituteString mapPathFile (RsConfigGetAssetsDir()) (RsConfigGetAssetsDir core:true))
							
							-- If the TCS is in a unique path in the main game TCS folder, we're using that
							if (RsFileExists mapPathFileMainGame or ((gRsPerforce.exists #(mapPathFileMainGame))[1] ) ) then
							(
								-- Use the DLC project unique TCS folder location
								tcsFile = mapPathFile
							)
							else
							(
								-- Use the DLC project main TCS folder
								tcsFile += outputnamestrip + ".tcs"
							)
						)
						appendIfUnique tcsFileList tcsFile
						appendIfUnique mainGameList (substituteString tcsFile (RsConfigGetAssetsDir()) (RsConfigGetAssetsDir core:true))
					)
				)
				
				RsP4SyncWithForceIfRequired (tcsFileList + mainGameList)		

				for i = 1 to mainGameList.count do
				(
					if (doesFileExist mainGameList[i]) do
					(
					RsMakeSurePathExists tcsFileList[i]
					if (doesFileExist tcsFileList[i]) do 
					( 
						setFileAttribute tcsFileList[i] #readOnly false 
						deleteFile tcsFileList[i]
					)
						
						
						
					copyfile mainGameList[i] tcsFileList[i]
					format "Copying:	%\n		To:		%\n" mainGameList[i] tcsFileList[i]
					
					-- Update the paths so they aren't hardcoded.		
					RsUpdateTCSFilePathsWithReverseSubst tcsFileList[i] forceResourceTexturesToAssets:true forceSourceTexturesToArt:true
				)		
				)		
				
				-- Just do this as using add_or_edit would fall on its arse if a TCS file didn't exist at the location and then skip marking new ones for add, etc.
				gRsPerforce.add tcsFileList silent:true
				gRsPerforce.edit tcsFileList silent:true
				
				changelistNum = gRsPerforce.createChangelist ("Map TCS file copy to DLC project: " + gRsProject.name)
				gRsPerforce.addToChangelist changelistNum tcsFileList
				
				gRsPerforce.p4.run "revert" #("-a", "-c", (changelistNum as string)) silent:true
				gRsPerforce.deleteChangelistIfItHasNoChanges changelistNum
				
				gRsULog.ValidateJustErrors()
				Messagebox ((mainGameList.count as string) + " TCS files copied to DLC folder and updated - check changelist " + (changelistNum as string) + " in p4.")
			)
		)
		else
		(
			Messagebox "This isn't a DLC project - aborting!" 
		)	
	)
	

	fn LibertyCopyTCS useSelectedObjects:false =
	(

		if( "gta5_liberty" != gRsProject.Name ) then (
			messagebox "This button is for Liberty only!!" title:"Error!"
		)

		maps = RsMapGetMapContainers()

		RsContentTree.SetupGlobalsFromMapsAndLoadContentTree maps forceReload:true
		
		gRsULog.ClearLogDirectory()
			


		local shouldLoop = true
		for map in maps while shouldLoop do
		(       
			useObjects = if (useSelectedObjects) then selection else objects
			objectList = for o in useObjects where ( getattrclass o == "Gta Object") collect o  
				
				
			if (objectList.count == 0) do continue
				
			tcsDir = RsConfigGetTCSMapsRoot()

			tcsCopyFrom = #()
			tcsCopyTo = #()
			tcsNotFound = #()

			mapName = if (map.name != undefined) then (toLower map.name) else ""
			format "\n\n>>>>>>>>>>>>>>>>>>>>>> mapName: %\n\n" (mapName as string)

			fiveNGArtDir = (RsConfigGetArtDir() + "textures/")
			fiveNGAssetsDir = (RsConfigGetAssetsDir())

				
			for obj in objectList do 
			(

				format "\n\n >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> %\n\n" obj.name

				objtexmaplist = #()
				objmaxsizelist = #()
				objisbumplist = #()
				objexemptionlist = #()
				objtexmaptypelist = #()
				
				RsGetTexMapsFromObjNoStrip obj objtexmaplist objmaxsizelist objisbumplist exemptionlist:objexemptionlist maptypelist:objtexmaptypelist
					
				for i = 1 to objtexmaplist.count do
				(                   
					tcsFile = ""
					texPath = objtexmaplist[i]
					outputnamestrip = RsStripTexturePath texPath
					outputnamestrip = (filterstring outputnamestrip ".")[1]
					
					mapPathFileMainGame = ""
				
					if (not objexemptionlist[i]) then
					(           
						-- get Liberty tcs path
						libTcsFilePath = tcsDir + outputnamestrip + ".tcs"
						fiveTcsBasePath = (substituteString tcsDir (RsConfigGetAssetsDir()) fiveNGAssetsDir)


						p4 = grsperforce.p4

						p4subPath = @"//depot/gta5/assets_ng/metadata/textures/.../"

						recordSet = p4.run "files" #(p4subPath + outputnamestrip + ".tcs")

						simpleRecords = #()


						for i = 0 to (recordSet.Records.Count - 1) do(
							rc = recordSet.Item[i]
							depotName = rc.Fields.Item["depotFile"]
							cTime = rc.Fields.Item["time"] as integer
							append simpleRecords #(cTime,depotName)
						)

						local theFileWeWant = ""
						local highest = 0

						if simpleRecords.count > 0 then (
							for sr in simpleRecords do(
								if highest < sr[1] then (
									highest = sr[1]
									theFileWeWant = sr[2]
								)
							)
						)

						if(highest != 0) then (

							grsPerforce.sync #(theFileWeWant) force:true

							localFName = gRsPerforce.depot2local theFileWeWant

							appendIfUnique tcsCopyFrom localFName
							appendIfUnique tcsCopyTo libTcsFilePath


						)else(

							appendIfUnique tcsNotFound (#(texPath,localFName,theFileWeWant))
						)
					)
					else
					(
						libTcsPath = RsConfigGetAssetsDir() + "metadata/textures/maps_other/"
							
						case of
						(
							-- The CableMap is done using matchPattern as to find
							-- out if it is a CableMap requires the material which we don't have at this stage.
							(matchPattern objtexmaptypelist[i] pattern:"*Cable*"):
							(
								libTcsPath += "cable_map/"
							)
							(RsIsDistanceMap objtexmaptypelist[i]):
							(
								libTcsPath += "distance_map/"
							)
							(RsIsTintPalette objtexmaptypelist[i]):
							(
								libTcsPath += "tint_pal/"
							)
							default:
							(
								gRsUlog.LogWarning ("Texture is marked as resize-exempt but its type cannot be determined: " + (outputnamestrip as string) + ".  Skipping")
							)
						)

						libTcsFilePath = libTcsPath + outputnamestrip + ".tcs"

						fiveTcsBasePath = (substituteString tcsDir (RsConfigGetAssetsDir()) fiveNGAssetsDir)

						p4 = grsperforce.p4

						p4subPath = @"//depot/gta5/assets_ng/metadata/textures/.../"

						recordSet = p4.run "files" #(p4subPath + outputnamestrip + ".tcs")

						simpleRecords = #()


						for i = 0 to (recordSet.Records.Count - 1) do(
							rc = recordSet.Item[i]
							depotName = rc.Fields.Item["depotFile"]
							cTime = rc.Fields.Item["time"] as integer
							append simpleRecords #(cTime,depotName)
						)

						local theFileWeWant = ""
						local highest = 0

						if simpleRecords.count > 0 then (
							for sr in simpleRecords do(
								if highest < sr[1] then (
									highest = sr[1]
									theFileWeWant = sr[2]
								)
							)
						)

						if(highest != 0) then (

							grsPerforce.sync #(theFileWeWant) force:true

							localFName = gRsPerforce.depot2local theFileWeWant

							appendIfUnique tcsCopyFrom localFName
							appendIfUnique tcsCopyTo libTcsFilePath


						)else(

							appendIfUnique tcsNotFound (#(texPath,localFName,theFileWeWant))
						)
						
					)
				)
			)
				
			RsP4SyncWithForceIfRequired (tcsCopyFrom + tcsCopyTo)       

			for i = 1 to tcsCopyFrom.count do
			(
				RsMakeSurePathExists tcsCopyTo[i]
				if (doesFileExist tcsCopyTo[i]) do 
				( 
					setFileAttribute tcsCopyTo[i] #readOnly false 
					-- Dont delete
					deleteFile tcsCopyTo[i]
				)
				copyFile tcsCopyFrom[i] tcsCopyTo[i]
				/*
				--replace texture template with 5Ng one
				RsTransplantTextureTemplate tcsCopyFrom[i] tcsCopyTo[i]
				tcsFilename = @"X:\gta5_liberty\assets\dev\metadata\textures\maps\prop_wood_fine_01.tcs"
				*/
				format "tcsCopyFrom: %\ntcsCopyTo  : %\n\n" (tcsCopyFrom[i] as string) (tcsCopyTo[i] as string)
				-- Update the paths so they aren't hardcoded.       
				RsUpdateTCSFilePathsWithReverseSubstCrossProjectHack (tcsCopyTo[i]) (fiveNGAssetsDir) (RsConfigGetAssetsDir()) forceResourceTexturesToAssets:true forceSourceTexturesToArt:true
				
			)       

			-- Just do this as using add_or_edit would fall on its arse if a TCS file didn't exist at the location and then skip marking new ones for add, etc.
			gRsPerforce.add tcsCopyTo silent:true
			gRsPerforce.edit tcsCopyTo silent:true
			
			changelistNum = gRsPerforce.createChangelist ("Map TCS templates copied to Liberty")
			gRsPerforce.addToChangelist changelistNum tcsCopyTo
			
			gRsPerforce.p4.run "revert" #("-a", "-c", (changelistNum as string)) silent:true
			gRsPerforce.deleteChangelistIfItHasNoChanges changelistNum
			
			gRsULog.ValidateJustErrors()
			Messagebox ((tcsCopyFrom.count as string) + " TCS template/directories fixed. Changelist: " + (changelistNum as string) + " in p4.")

			gRsUlog.Validate()

			
			shouldLoop = not useSelectedObjects
		)

	)


	on btnEditTemplates pressed do 
	(			
		filein "pipeline/helpers/materials/texturemetatag.ms"
		mapsFolderName = RsConfigGetTCMapsRootFolderName()
		::RsCreateTextureTagTool xmlTemplateFile:(RsConfigGetEtcDir() + "texture/maptemplates.xml") tcsEdit:true textureFolder:mapsFolderName
	)
	
	on btnCopyMainGameTemplates pressed do 
	(
		copyTCSTemplatesFromMainGame()
	)
	
	on btnCopyMainGameTemplatesForSelectedObjects pressed do
	(
		if (selection.count == 0) then ( Messagebox "Nothing selected!  Aborting" )
		else ( copyTCSTemplatesFromMainGame useSelectedObjects:true	 )
	)

	on btnCopyAllTCSFilesEntriesToLiberty pressed do (
		LibertyCopyTCS useSelectedObjects:false
	)

	on btnCopySelectedTCSFilesEntriesToLiberty pressed do(
		if (selection.count == 0) then ( Messagebox "Nothing selected!  Aborting" )
		else ( LibertyCopyTCS useSelectedObjects:true )
		
	)
	--------------------------------------------------------------
	-- shutdown of rollout
	--------------------------------------------------------------
	on RsMapTexTemplates rolledUp down do 
	(
		RsSettingWrite "rsmaptextemplates" "rollup" (not down)
	)
	

)

--------------------------------------------------------------
-- beginning of execution
--------------------------------------------------------------

try CloseRolloutFloater RsMapUtil catch()
RsMapUtil = newRolloutFloater "Rockstar Map Exporter" 200 635 50 126
addRollout RsSettingsRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rssettings" "rollup" false)
addRollout RsMapRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsmap" "rollup" false)
addRollout RsDecisionControlRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsdecision" "rollup" false)
addRollout RsRexTestsRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsrextests" "rollup" false)
addRollout RsMapPreviewRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsmappreview" "rollup" false)
addRollout RsMapTexTemplates RsMapUtil rolledup:(RsSettingsReadBoolean "rsmaptextemplates" "rollup" false)
addRollout RsSceneXmlRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsscenexml" "rollup" false)
addRollout RsGeomRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsmapgeom" "rollup" false)
addRollout RsMapTxdRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsmaptxd" "rollup" false)
addRollout RsBoundsRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsmapbounds" "rollup" false)
addRollout RsMapAnimation RsMapUtil rolledup:(RsSettingsReadBoolean "rsmapanimation" "rollup" false)
addRollout RsOcclusionRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsmapocclusion" "rollup" false)
addRollout RsMapNamespaceRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsmapnamespace" "rollup" false)
addRollout ::RsFragToolsRoll RsMapUtil rolledup:(RsSettingsReadBoolean "rsFragTools" "rollup" false)
-- map.ms

-- evaludate after dialog had been opened
gRsUlog.Validate()
