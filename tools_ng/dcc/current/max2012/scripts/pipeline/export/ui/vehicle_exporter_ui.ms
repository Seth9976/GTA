--
-- File:: pipeline/export/ui/vehicle_exporter_ui.ms
-- Description:: Vehicle exporter UI rollout.
--
-- Author:: David Muir <david.muir@rockstarnorth.com>
-- 
-- Based off of the original by Greg Smith.
-----------------------------------------------------------------------------

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------
-- Vehicle-specific includes
filein "pipeline/export/vehicle.ms"
filein "pipeline/export/vehicles/globals.ms"
filein "pipeline/export/vehicles/textures.ms"
filein "pipeline/export/vehicles/utils.ms"
filein "pipeline/export/peds/utils.ms"
filein "pipeline/export/vehicles/validation.ms"
filein "pipeline/export/vehicles/anim.ms"
filein "pipeline/export/ui/vehicle_settings_ui.ms"

-- Additional includes
filein "pipeline/export/ui/shared_texture_list_ui.ms"
filein "pipeline/export/rb_image.ms"
filein "pipeline/export/validation.ms"
filein "pipeline/helpers/materials/texturemetatag.ms"
filein "pipeline/util/p4_utils.ms"
filein "pipeline/util/ruby.ms"
filein "rockstar/util/material.ms"

filein "pipeline/export/vehicles/vehicleGeom.ms"

-----------------------------------------------------------------------------
-- globals
-----------------------------------------------------------------------------
global animsList = #()
global animNames = #()
global gOnlyExportSelection = false
global gPackagedFiles
global gFlatLods = true

gRsUlog.init "Vehicle export initialisation" appendToFile:false

-----------------------------------------------------------------------------
-- Rollout Definition
-----------------------------------------------------------------------------
rollout RsVehicleRoll "Vehicle Export"
(
	-------------------------------------------------------------------------
	-- UI
	-------------------------------------------------------------------------
	local btnWidth = 140
	hyperlink lnkHelp		"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Vehicle_Export" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)

	group "Export settings"
	(
		checkbox 	chkOverwriteTCS "Overwrite TCS files"
		checkbox	chckFlat "NG export" checked:gFlatLods
		--checkbox	chkLodSkel 		"Export LOD skeletons" checked:true
	)
	group "Organisational"
	(
		button btnTextureTemplates "Texture Templates" width:btnWidth
		button btnAddLimit 		"Add Limits" width:btnWidth
		button btnSetupLinks 		"Link Wheel nodes" width:btnWidth
		button btnDeleteLimit 	"Delete Limits" width:btnWidth
	)
	
	group "Export"
	(
	--	button btnCreateSkin 	"Create Skinned" width:btnWidth --- retiring eventually??!!
		button btnExportSkinned "Export Skinned" width:btnWidth
		button btnPatchExportSkinned "Preview Skinned" width:btnWidth
		button btnExportMods "Export Mods" width:btnWidth
	)

	group "Build"
	(
		button btnBuildImage 		"Build Image" width:btnWidth
		button btnRebuildImage 	"Rebuild Image" width:btnWidth
	)	
	-------------------------------------------------------------------------
	-- Functions
	-------------------------------------------------------------------------
	--
	-- func: ExportSkinned pressed
	-- desc: Move export body to function so it can be called from by patch export button
	--
	fn ExportSkinned isPatch overwriteTCS:false = (
		
		RsOverrideTcs = overwriteTCS
		

		if RsVehicleUtil.TagBones() == false then (
			ss = stringStream ""
			format "Failed to load bone ID XML file.  Make sure you have latest on % and try exporting again." ( RsConfigGetContentDir() ) to:ss
			messagebox ( ss as string )
			return false
		)

		-- Strip off the _skin part of the name for the created packfiles
		local vehName = copy selection[1].name
		
		if matchPattern vehName pattern:"*_l*" then
		(
			local occurance = findString vehName "_l"
			vehName = replace vehName occurance 3 ""
			local actualCar = getnodebyName vehName
			if undefined!=actualCar then
			(
				select actualCar
				vehName = copy selection[1].name
			)
			else
			(
				messagebox "Either a lod is selected or at least not _skin object. Aborting."
				return false
			)
		)
		if not matchPattern vehName pattern:"*_skin*"  then
		(
			messagebox "Not _skin object. Aborting."
			return false
		)
		
		if matchPattern vehName pattern:"*_skin*" then
			vehName = substring vehName 1 (vehName.count - 5)

		RsVehicleName = vehName
		
		try (
			RsVehicleIsValidSkin()
			RsCheckMaterials selection[1]
			
			local slotlist = #()
			local objnamelist = #()
			local texmapnamelist = #()			
			RsGetEmptyTexMaps selection[1] selection[1].material slotlist objnamelist texmapnamelist
			
			if slotlist.count > 0 then 
			(
				for i = 1 to slotlist.count do 
				(
					if RsIsTintPalette texmapnamelist[i] == false do 
					(
						gRsULog.LogError (selection[1].name + " has empty texture in slot " + (slotlist[i] as string) + " (" + texmapnamelist[i] + ")") context:selection[i]
						retVal = false
					)
				)
			)
			if not gRsUlog.Validate() then
				return false
			
		)catch
		(
			messagebox (getCurrentException()) title:"Error in vehicle mesh valildation"
			return false
		)

		local safeSelection = selection[1]
		
		retval = false
		
		gRsPerforce.sync #( RsConfigGetAssetsDir() + "/vehicles/..." )
		gRsPerforce.sync #( (RsConfigGetMetadataDir core:true) + "/textures/shared_textures/..." )
		gRsPerforce.sync #( (RsConfigGetMetadataDir core:true) + "/textures/templates/...")
		gRsPerforce.sync #( RsVehicleDir + "..." )
		
		-- Clear the stream files for this vehicle
		RsDeleteFiles ( RsVehicleDir + RsVehicleName + ".*" )
		
		-- Save the SceneXml file.
		local scenexmlFilename = RsVehicleSettings.GetVehicleSceneXmlDir() + RsVehicleName + ".xml"
		RSVehicleUtil.ExportSceneXml sceneXmlFilename

		vehicleSkel = getnodebyname (RsVehicleName + "_skel")	
		vehicleSkin = getnodebyname (RsVehicleName + "_skin")

		-- preponing this check to not export lodded skeletons
		local animList = #()
		RsGetVehicleAnimationList maxfilename animList
		local hasAnyExpressionsOnSkeleton = undefined!=vehicleSkel and RsVehicleUtil.CheckSkelForExpressionsRec vehicleSkel
		local exportLodSkel = false --(animList.count==0 and not hasAnyExpressionsOnSkeleton and chkLodSkel.checked)
		
		if true == gFlatLods then (
			retval = RsVehicleExportModelSkinnedFlat overwriteTCS:overwriteTCS exportLodSkels:exportLodSkel
		)
		else (
			retval = RsVehicleExportModelSkinned overwriteTCS:overwriteTCS exportLodSkels:exportLodSkel
			if true == retval do (
				retval = RsVehicleExportModelSkinned ExportLowerModels:true overwriteTCS:overwriteTCS exportLodSkels:exportLodSkel
			)

			if true == retval and true == RsIsLodScene do (
				retval = RsVehicleExportModelSkinned ExportLowerModels:true ExportMPModels:true overwriteTCS:overwriteTCS exportLodSkels:exportLodSkel
			)

			if true == retval do (
				retval = RsVehicleExportModelSkinned ExportLowerModels:false ExportMPModels:true overwriteTCS:overwriteTCS exportLodSkels:exportLodSkel
			)
		)
		
		if true != retval then
		(
			return false
		)
		select vehicleSkel
		if(vehicleSkel.children.count<=0) then
		(
			grsUlog.LogError("Auto selected vehicle skeleton root has no children aparently. more than one node with that name in the scene?") context:vehicleSkel
			if not gRsUlog.Validate() then
				return false
		)
		
		if (retval != false) do (
		
			local animPath	= ( RsConfigGetAssetsDir() +"vehicles/anims/" + RsVehicleName + "/" )
			local p4Path = animPath+"..."
			gRsPerforce.sync p4Path
			gRsPerforce.edit p4Path
			local clNum = gRsPerforce.createChangelist "animation export"
			if undefined!=clNum then
				gRsPerforce.addToChangelist clNum animPath
			
			if (animList.count > 0) do 
			(	
				for anim in animList do 
				(
					print ("loading anim "+anim as string)
				
					if not RsVehicleAnimLoad anim vehicleSkel isExport:true then
						return false
					if not RsVehicleAnimExport anim vehicleSkel fromUI:false cl:clNum then
						return false
				)
				if not gFlatLods then (
					RsVehicleAnimExportResource vehicleSkel
				)
			)
			
			gRsPerforce.deleteChangelistIfItHasNoChanges clNum
		)

		if retval then 
		(
			retval = RsVehicleResourceModelSkinned isPatch == true
		)

		select safeSelection
				
		retval
	)
	
	fn ExportMods = 
	(
		RsOverrideTcs = chkOverwriteTCS.checked
		
		gRsUlog.init "Vehicle mod export"
		-- resolve vehicle name
		local vehName = (filterstring maxFileName ".")[1]
		if matchPattern vehName pattern:"*_skinned" then
		(
			vehName = (substring vehName 1 ((findString vehName "_skinned")-1))
		)
		if matchPattern vehName pattern:"*_mods" then
		(
			vehName = (substring vehName 1 ((findString vehName "_mods")-1))
		)
		RsVehicleName = vehName
		
		-- Get high LOD model skin and textures
		local hiModel = getNodeByName (vehName)
		if undefined==hiModel then hiModel = (getNodeByName (vehName + "_skin"))
		
		if(undefined != hiModel) then select hiModel
		
		-- find mods
		local vehModsNode = getNodeByName (vehName+"_mods_ng")
		if undefined==vehModsNode then
		(
			vehModsNode = getNodeByName (vehName+"_mods")
		)
		if undefined==vehModsNode then
		(
			messagebox ("No *_mods node found for this filename")
			return false
		)

		--Check for existing cl
		local clDesc = ("Mod Export CL (" + RsVehicleName + "_mods)")
		local foundNum = (gRsPerforce.findChangelistByName clDesc)
		local modCLNum = if foundNum != undefined then foundNum else gRsPerforce.createChangelist clDesc
		
		-- mods textures ({[MUST]}) be packed.
		idxPackTex = getAttrIndex "Gta Object" "Pack Textures"
		for ch in vehModsNode.children where getAttrClass ch == "Gta Object" do 
		(
			setAttr ch idxPackTex true
			gRsULog.LogMessage ("Setting \"Pack Textures\" to true for mod: " + (substring ch.name 1 (ch.name.count - 3)))
		)

		local zipName = 
			if matchpattern vehModsNode.name pattern:"*_ng" then
				substring vehModsNode.name 1 (vehModsNode.name.count-3)
			else
				vehModsNode.name
		
		RsVehicleModsImagePath = RsConfigGetExportLevelsDir() + RsConfigGetProjectName() + "/vehiclemods/" + zipName + ".zip"
		gRsPerforce.sync RsVehicleModsImagePath
		if (not doesFileExist RsVehicleModsImagePath) or (getFileAttribute RsVehicleModsImagePath #readOnly) then
		(
			gRsPerforce.add_or_edit RsVehicleModsImagePath queueAdd:true
			gRsPerforce.addToChangelist modCLNum RsVehicleModsImagePath
		)
		if (doesFileExist RsVehicleModsImagePath) and (getFileAttribute RsVehicleModsImagePath #readOnly) then
		(
			gRsUlog.LogError ("Couldn't check out:\""+RsVehicleModsImagePath as string+"\"") context:vehModsNode
			return false
		)

		-- check out existing dds textures -- DON'T FORGET THE NEW ONES!!!!!!!!!
		local ddsFPath = RsConfigGetAssetsDir() + "vehicles/textures/" + RsVehicleName + "/"						
		local ddsFnames = getFiles (ddsFPath + "*.dds") 
		gRsPerforce.add_or_edit ddsFnames 
		gRsPerforce.addToChangelist modCLNum ddsFnames

		local vehGeom = ::RsVehicleGeometry()
		-- prepare texture arrays
		local vehSkinTextures = ::RsVehicleTextureStruct()
		if undefined!=hiModel then
		(
			RsGetTexMapsFromObjNoStrip hiModel \
				vehSkinTextures.texmaplist \
				vehSkinTextures.maxsizelist \
				vehSkinTextures.isbumplist \
				texmapobjlist:vehSkinTextures.texmapobjlist \
				maptypelist:vehSkinTextures.maptypelist \
				texturetemplatelist:vehSkinTextures.texturetemplatelist
		)
		-- Add main vehicle textures to global list.
		gAllCurrentVehicleTextures = vehSkinTextures.texmaplist
		
		for sharedTXDStruct in RsVehicleSharedTXDStructs do
		(
			sharedTXDStruct.texListXML.reload()
			for textureNode in sharedTXDStruct.texListXML.textures do
			(
				-- also add shared to global list.
				appendIfUnique gAllCurrentVehicleTextures (RsMakeSafeSlashes textureNode.file)
			)
		)
		
		-- export
		local rootfolder = RsVehicleSettings.GetStreamDir() + zipName + "/"
		if (doesFileExist rootfolder) then
		(
			str = "rmDir \""+rootfolder+"\" /S /Q"
			print str
			hiddendoscommand str exitCode:&exitcode
			local fileNotFoundCode = 2
			if exitcode!=0 and exitcode!=fileNotFoundCode then
				gRsUlog.LogError ("Error deleting cache folder for vehicle mods: "+rootfolder+". exitcode:"+exitcode as string) context:vehModsNode
		) 

		-- mad dash for veh mods.
		-- get seats
		global gRsVehSeats = for o in objects where (classof o == dummy) and (matchPattern o.name pattern:"*seat*") collect o
		format "seats: %\n" (gRsVehSeats as string)
		
		-- NG mods (exhausts for example!) need to have the dummy nodes from the base mod object
		-- included as children when they are exported, otherwise they wont show in game
		local isNGMods = false
		local nonNGEquivalent = getNodeByName (DeleteLODSuffixes vehModsNode.name)
		if(HasLODSuffix vehModsNode.name) and (nonNGEquivalent != undefined) do
		(
			isNGMods = true
			RsVehicleUtil.MoveVehicleMods nonNGEquivalent
		)

		local outFileList = #()

		vehGeom.ExportModels vehModsNode.children rootfolder isMods:true storeOutFiles:outFileList 
		
		-- clear dupes from the list.
		outFileList = MakeUniqueArray outFileList

		-- re add new and edit the existing files on our CL.
		gRsPerforce.add_or_edit outFileList switches:#("-c",(modCLNum as string))

		-- Revert the mods back onto the base object.
		if(isNGMods) do (RsVehicleUtil.MoveVehicleMods vehModsNode)

		if not gRsUlog.Validate() then
			return false

		if undefined!=hiModel then
			select hiModel

		-- get a full list and clear dupes
		join ddsFnames outFileList
		ddsFnames = MakeUniqueArray ddsFnames
		-- revert unchanged dds
		gRsPerforce.revert (ddsFnames) unchangedOrUnsubmitted:true

		--package
		local ispatch = false
		RsVehicleResourceModelSkinned ispatch mods:true
		if not gRsUlog.Validate() then
			return false
		
		local success = BuildVehicleImage rebuild:true mods:true
		
		if not success then
		(
			gRsUlog.LogError("Failed to build vehicle mods image for file "+maxFileName as string)
		)
		
		gRsUlog.Validate()
	)
	
	-------------------------------------------------------------------------
	-- Events
	-------------------------------------------------------------------------

	
	on btnSetupLinks pressed do
	(
		if selection.count != 1 then (
		
			messagebox "Select the skin object."
			return false
		)	
		LinkWheelNodes selection[1]
	)
	
	--
	-- event: btnAddLimit pressed
	-- desc: Add constraint helpers with default angles to the vehicle model.
	--
	on btnAddLimit pressed do (
	
		if selection.count != 1 then (
		
			messagebox "Select the root of the vehicle"
			return 0		
		)	
		vehNode = selection[1]
		RsVehicleUtil.RecAddConstraints vehNode vehNode
	)
	
	--
	-- event: btnDeleteLimits pressed
	-- desc: Remove all of the constraint helpers from the vehicle model.
	--
	on btnDeleteLimit pressed do (
		
		vehNode = selection[1]
		RsVehicleUtil.RecRemoveLimits vehNode
	)
	
	--
	-- event: btnTextureTemplates pressed
	-- desc: Start the texture tagger tool for vehicles
	--
	on btnTextureTemplates pressed do (
	
		RsCreateTextureTagTool xmlTemplateFile:(RsConfigGetEtcDir() + "texture/vehicletemplates.xml") textureFolder:"vehicles"
	)

	--
	-- event: btnExportSkinned pressed
	-- desc: skinned version of export
	--
	on btnExportSkinned pressed do 
	(
		local curSel = selection as array
		
		if ("Gta Object" != getattrclass curSel[1]) do (
		
			messagebox "Select the skin" title:"Invalid selection"
			return false
		)

		gRsULog.ClearLogDirectory()
		gRsULog.init "Vehicle Export skinned begin" appendToFile:false

		RsP4LogUserLabelStatus()

		if ( RsVehicleBuildImage ) then (
		
			--If game is running, cancel export
			if ( RSRemConIsGameRunning queryRestart:true == true ) do
			(
				gRsULog.LogError ("The game is running, export stopped")
				gRsULog.validate()
				return false
			)	
		)
		
		local success = ExportSkinned false overwriteTCS:chkOverwriteTCS.checked

		select curSel
	
		if success and RsvehicleBuildImage then
		(
			success = BuildVehicleImage()
		)
			
		return success
	)
	
	on btnExportMods pressed do 
	(
		exportmods()
	)
	
	--
	-- event: btnExportSkinned pressed
	-- desc: skinned version of export
	--
	on btnPatchExportSkinned pressed do (
		gPackagedFiles = #()
		gRsULog.ClearLogDirectory()
		gRsUlog.init "Vehicle Preview (Patch) Export" appendToFile:false
		RsP4LogUserLabelStatus()
		RsClearPatchDir()
		if not (ExportSkinned true overwriteTCS:chkOverwriteTCS.checked) then 
			return false
		local vehName = copy selection[1].name
		vehName = substring vehName 1 (vehName.count - 5)
		local vehiclePath = RsVehicleDir + "/" + vehName + ".veh.zip"

		PreviewVehicle vehiclePath
	)	
	
	--
	-- event: btnBuildImage pressed
	-- desc: Build the vehicles Image.
	--
	on btnBuildImage pressed do (
	
		gRsULog.ClearLogDirectory()
		gRsUlog.init "Build vehicle build image" appendToFile:false	
		RsP4LogUserLabelStatus()
		--If game is running, cancel
		if ( RSRemConIsGameRunning queryRestart:true == true ) do
		(
			gRsULog.LogError ("The game is running, build image stopped")
			return false
		)
		
		local result = BuildVehicleImage()
		
		if ( result != 0 ) then
		(
			messageBox "Failed to build vehicles image."
		)
	)

	--
	-- event: btnReBuildImage pressed
	-- desc: Rebuild the vehicles Image.
	--
	on btnReBuildImage pressed do (
	
		gRsULog.ClearLogDirectory()
		gRsUlog.init "Rebuild vehicle image" appendToFile:false
		RsP4LogUserLabelStatus()
		--If game is running, cancel
		if ( RSRemConIsGameRunning queryRestart:true == true ) do
		(
			gRsULog.LogError ("The game is running, rebuild image stopped")
			return false
		)
		
		local rubyFilename = ( RsVehicleSettings.GetScriptDir() + "rebuild_image.rb" )
		local result = BuildVehicleImage rebuild:true
		if ( result != 0 ) then
		(
			messageBox "Failed to rebuild vehicles image."
		)
	)
	
	on RsVehicleRoll rolledUp down do 
	(
		RsSettingWrite "rsVehicle" "rollup" (not down)
	)
	
	on RsVehicleRoll open do 
	(
		-- Start the Listener Log:
		RsMakeSurePathExists( RsConfigGetLogDir() )
		openLog (RsConfigGetLogDir() + "ListenerLog_VehicleExporter.txt")
		
		RsVehicle = true
	)
	
	on RsVehicleRoll close do 
	(
		-- Stop the Listener Log:
		closeLog()
		
		RsVehicle = false
	)
	
	on chckFlat changed val do
	(
		gFlatLods = val
	)
)

--
-- name: RsVehicleBatchRoll
-- desc: Additional vehicle exporter rollout for batch conversions.
--
rollout RsVehicleBatchRoll "Vehicle Batch Conversion"
(
	-------------------------------------------------------------------------
	-- UI
	-------------------------------------------------------------------------
	button btnBatchExportSkinned "Batch Export" width:150

	--
	-- event: btnBatchExportSkinned pressed
	-- desc: Batch skinned export
	--
	on btnBatchExportSkinned pressed do (
		
		if ( false != RsVehicleSkinnedBatchExport() ) then 
		(
			return false
		)
		true
	)	

	on RsVehicleBatchRoll rolledUp down do 
	(
		RsSettingWrite "rsVehicleBatch" "rollup" (not down)
	)
)
--
-- name: RsVehicleSkinRoll
-- desc: Additional vehicle exporter rollout for help with custom skinning.
--
rollout RsVehicleSkinRoll "Vehicle Skinning"
(
	-------------------------------------------------------------------------
	-- UI
	-------------------------------------------------------------------------
	hyperlink lnkHelp	"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Vehicle_Export#Vehicle_Skinning" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	button btnCreateSkin "Skin (auto detect bones)" width:170
--	button btnWeldSkin "Skin from animated bones" width:170
	button btnSaveEnv "Save Envelopes" width:170
	button btnLoadEnv "Load Envelopes" width:170
	button btnFixWireframe "Fix wireframe view" width:170
	button btnVertNomalisation "Set verts to normalise weight" width:150 across:2 offset:[35,0]
	checkbox chckNormalEnable "" offset:[70,5] checked:true
	button btnCheckValidSkin "Check tree for invalid skin objects" width:170
	
	-------------------------------------------------------------------------
	-- Functions
	-------------------------------------------------------------------------	
	
	--
	-- name: RsVehicleSkinSelectionChange
	-- desc:
	--
	fn RsVehicleSkinSelectionChange = (
		if ( 1 == selection.count and undefined != selection[1] ) then
		(		
			local topModifier = selection[1].modifiers[#Skin]
			btnSaveEnv.enabled = ( Skin == classof topModifier )
			btnLoadEnv.enabled = ( Skin == classof topModifier )
		)
		else
		(
			btnSaveEnv.enabled = false
			btnLoadEnv.enabled = false
		)
	)
	
	-------------------------------------------------------------------------
	-- Event Handlers
	-------------------------------------------------------------------------	
	
	on btnVertNomalisation pressed do 
	(
		local srcobj = selection[1]
		if undefined==srcobj or not isproperty srcobj "modifiers" then
		(
			messagebox "Select the skin object."
			return false
		)
		local theSKin = srcobj.modifiers[#skin]
		RsVehicleUtil.SetAllSkinVertsNormalised theSKin onOff:chckNormalEnable.state
	)
	
	on btnCheckValidSkin pressed do 
	(
		local srcobj = selection[1]
		local formerSelection = srcobj
		if undefined==srcobj then
		(
			messagebox "Select an object of the hierarchy."
			return false
		)
		gRsUlog.init "Validate vehicle skin" appendToFile:false
		RsP4LogUserLabelStatus()
		while undefined!=srcobj.parent do srcobj = srcobj.parent
		
		CheckSkinnedMeshesRec srcobj
		select formerSelection
	)

	--
	-- event: btnCreateSkin pressed
	-- desc: set a mesh hierarchy up for exporting
	--
	on btnCreateSkin pressed do 
	(
		local dotnettime = dotnetclass "System.DateTime"
		local thenow = dotnettime.now
		srcobj = selection[1]
		if undefined==srcobj then
		(
			messagebox "Select an object of the hierarchy."
			return false
		)
		while undefined!=srcobj.parent do srcobj = srcobj.parent
		
		gRsUlog.init "Vehicle Skinning" appendToFile:false
		RsP4LogUserLabelStatus()

		local hasSkinObjects =  RsVehicleUtil.SkinOnAnyChildren srcobj
		gRsUlog.LogMessage("Vehicle has custom skinning: " + hasSkinObjects as string )
	
		RsVehicleCreateSkinned srcobj haveToBakeAnimations:(not hasSkinObjects)
		local othernow = dotnettime.now
		diff = othernow.subtract thenow
		gRsUlog.LogMessage ("The entire skinning took "+ (diff.tostring()) +".")
	)
	
	--
	-- event: btnSaveEnv button pressed
	-- desc:
	--
	on btnSaveEnv pressed do
	(
		try
		(
			local filename = getSaveFilename caption:"Save Skin Envelopes As..." types:"Envelope ASCII File (*.envASCII)|*.envASCII"
			if ( undefined == filename ) then
				return
			
			format "Selection: %\n" selection[1]
			format "Modifier: %\n" selection[1].modifiers[#Skin]
			local topModifier = selection[1].modifiers[#Skin]
			if ( classof topModifier == Skin ) then
			(
				format "Skin: %\n" topModifier
				skinOps.saveEnvelopeAsASCII topModifier filename
			)
			else
			(
				MessageBox "Error: selected mesh does not have Skin modifier at top of stack."
			)
		)
		catch
		(
			MessageBox "Error: must have mesh selected with Skin modifier on top of stack."
			format "%\n" ( getCurrentException() )
		)
	)
	
	--
	-- event: btnLoadEnv button pressed
	-- desc:
	--
	on btnLoadEnv pressed do
	(
		try
		(
			local filename = getOpenFilename caption:"Load Skin Envelopes from..." types:"Envelope ASCII File (*.envASCII)|*.envASCII|All Files (*.*)|*.*"
			if ( undefined == filename ) then
				return
			
			format "Selection: %\n" selection[1]
			format "Modifier: %\n" selection[1].modifiers[#Skin]
			local topModifier = selection[1].modifiers[#Skin]
			if ( classof topModifier == Skin ) then
			(
				format "Skin: %\n" topModifier
				skinOps.loadEnvelopeAsASCII topModifier filename
			)
			else
			(
				MessageBox "Error: selected mesh does not have Skin modifier at top of stack."
			)
		)
		catch
		(
			MessageBox "Error: must have mesh selected with Skin modifier on top of stack."
			format "%\n" ( getCurrentException() )
		)
	)
	
	on btnFixWireframe pressed do 
	(
		local obj = selection[1]
		if undefined==obj or Editable_Mesh!=(classof obj) then return false
		local mods = #()
		for m in obj.modifiers do
		(
			append mods m
			deletemodifier obj m
		)
		
		for f=1 to obj.numfaces do
		(
			setEdgeVis obj f 1 true
			setEdgeVis obj f 2 true
			setEdgeVis obj f 3 true
		)

		for mi = mods.count to 1 by -1 do addmodifier obj mods[mi]
	)
	
	--
	-- event: Rollout opened event
	-- desc:
	--
	on RsVehicleSkinRoll open do
	(
		callbacks.addScript #selectionSetChanged "RsVehicleSkinRoll.RsVehicleSkinSelectionChange()" id:#RsVehicleSkinSelectionChange
		RsVehicleSkinSelectionChange()
	)
	
	--
	-- event: Rollout closed event
	-- desc:
	--
	on RsVehicleSkinRoll close do
	(
		callbacks.removeScripts #selectionSetChanged id:#RsVehicleSkinSelectionChange
	)
	
	on RsVehicleSkinRoll rolledUp down do 
	(
		RsSettingWrite "rsVehicleSkin" "rollup" (not down)
	)
)

rollout RsVehicleAnimRoll "Vehicle Animation"
(
	hyperlink lnkHelp	"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Vehicle_Export#Vehicle_Animation" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	button btnSaveAnimation "Save Animation" width:100
	button btnLoadAnimation	"Load Animation" width:100
	button btnExportAnimation "Export Animation" width:100
	group "Delete tracks on selected"
	(
		button btnDeleteScale "Scale" width:100
	)
-----------------------------------------------------------------------------------
-- rollout defintions	
-----------------------------------------------------------------------------------
	rollout saveAnimName "Animation name" (
		edittext edtAnimName "" fieldWidth:150 across:2
		button btnSaveAnim "Save" width:100
		checkbox chckOnkySel "Only save bone selection"

		on chckOnkySel changed val do
		(
			gOnlyExportSelection = val
		)
		
		on btnSaveAnim pressed do (

			if (edtAnimName.text != "") then (

				local animDir = maxFilePath + "anim"
				RsMakeSurePathExists animDir
				local fileName = (filterstring maxFileName ".")[1]
				if matchPattern fileName pattern:"*_skinned" then
				(
					fileName = (substring fileName 1 ((findString fileName "_skinned")-1))
				)
				local saveFilename = animDir + "\\" + fileName + "_" + edtAnimName.text + ".xaf"
				local obj = selection[1]
				while undefined!=obj.parent do obj = obj.parent
				RsVehicleAnimSave saveFilename obj
			) 
			else (
				messagebox "No name given - animation not saved"
			)
			destroyDialog saveAnimName
		)
	)
	rollout loadAnimName "Select Animation to load:" (

		listbox lstAnims "Animations" items:animNames
		button btnLoadAnim "Load Animation" width:100 across:2
		checkbox chckAnimDisregard "Disregard animation"

		fn exportIt =
		(
			destroyDialog loadAnimName
			RsVehicleAnimLoad animsList[lstAnims.selection] selection[1] disregardAnim:(chckAnimDisregard.state)
		)
		on btnLoadAnim pressed do exportIt()
		on lstAnims doubleClicked arg do exportIt()
	)
	-- Rather than use a global to monitor last loaded anim,
	-- just force it to load the animation again
	rollout exportAnimName "Select Animation to export:" (

		listbox lstAnims "Animations" items:animNames
		button btnExportAnim "Export Animation" across:2 offset:[-30,0]
		checkbox chckAnimDisregard "Disregard applied animation(s)" offset:[-30,0]

		fn exportIt =
		(
			grsulog.init "Vehicle anim export" appendToFile:false
			RsP4LogUserLabelStatus()
			
			obj = selection[1]
			if undefined==obj then
			(
				messagebox "You have to select an object of the bone hierarchy."
				return false
			)
			while undefined!=obj.parent do obj = obj.parent

			-- Strip off the _skin part of the name for the created packfiles
			local vehName = copy selection[1].name
			RsVehicleName = vehName
			animFilename = animsList[lstAnims.selection]
			destroyDialog exportAnimName						
		
			if not RsVehicleAnimLoad animFilename obj disregardAnim:(chckAnimDisregard.state) then
				return false
			
			local animPath	= ( RsConfigGetAssetsDir() + "vehicles/anims/" + RsVehicleName + "/" )
			local p4Path = animPath+"..."
			gRsPerforce.sync p4Path
			gRsPerforce.add_or_edit p4Path
			local clNum = gRsPerforce.createChangelist "animation export"
			if undefined!=clNum then
				gRsPerforce.addToChangelist clNum p4Path

			if not RsVehicleAnimExport animFilename obj cl:clNum then
				return false
			
			if ( RsQueryBoxTimeOut "Resource clip dictionary?" ) do	(
			
				--If game is running, cancel resourcing
				if ( RSRemConIsGameRunning queryRestart:true == true ) do
				(
					gRsULog.LogError ("The game is running, export stopped")
					return false
				)	
				RsVehicleAnimExportResource obj
			)
			
			gRsPerforce.revert p4Path unchangedOrUnsubmitted:true silent:false cl:clNum
		)
		on btnExportAnim pressed do exportIt()
		on lstAnims doubleClicked arg do exportIt()
	)

-----------------------------------------------------------------------------------
-- Handlers
-----------------------------------------------------------------------------------
	on btnSaveAnimation pressed do (
		if selection.count<1 then 
		(
			messagebox "Select at least one object of the bone hierarchy."
			return false
		)
		createDialog saveAnimName 300 50
	)
	
	on btnLoadAnimation pressed do (
		
		obj = selection[1]
		if undefined==obj then
		(
			messagebox "Couldn't get root node. Select at least one object of the bone hierarchy."
			return false
		) 
		while undefined!=obj.parent do obj = obj.parent
			
		select obj
		animNames = #()
		animsList = #()

		RsGetVehicleAnimationList maxfilename animsList
		
		if (animsList.count != 0) then (
		
			--Filter the filename to find the animation name which is
			--between the last underscore and .xaf, as added by this script
			--when the animation is saved.
			for anim in animsList do (
		
				tokens = filterstring anim "_."
				append animNames tokens[tokens.count-1]
			)				
					
			createDialog loadAnimName 300 200			
		)
		else (
		
			messagebox ("No animations found for " + obj.name)
		)
	)
	
	on btnExportAnimation pressed do 
	(
		-- new animations don't have prefix of vehicle anymore, so delete clip and anim files before each vehicle export.
		local anims = getFiles (maxfilepath + "anim/*.anim")
		for a in anims do
		(
			if not deleteFile a then
				gRsUlog.LogError ("File could not be deleted: "+a as string)
		)
		local clips = getFiles (maxfilepath + "anim/*.clip")
		for c in clips do
		(
			if not deleteFile c then
				gRsUlog.LogError ("File could not be deleted: "+c as string)
		)

		animNames = #()
		animsList = #()
		RsGetVehicleAnimationList maxfilename animsList

		if (animsList.count != 0) then (

			for anim in animsList do (

				tokens = filterstring anim "_."
				append animNames tokens[tokens.count-1]
			)				
			
			createDialog exportAnimName 320 200			
		)
		else (

			messagebox ("No animations found for " + selection[1].name)
		)
	)
	
	on btnDeleteScale pressed do
	(
		for o in objects do 
		(
			deleteKeys o.scale.controller
		)
	)
	
	on RsVehicleAnimRoll rolledUp down do 
	(
		RsSettingWrite "rsVehicleAnim" "rollup" (not down)
	)
)

rollout RsVehicleExpressionRoll "Vehicle Expression Export"
(
	label lblMoved1 "Vehicle Expression Export has moved"
	label lblMoved2 "to RS Export/Expressions Export"
	button btnTakeMeThere "Take me there"

	on btnTakeMeThere pressed do
	(
		filein "pipeline/export/ui/expressions_exporter_ui.ms"
	)
)

rollout RsVehicleVariationsRoll "Vehicle Variation Textures"
(
	local btnWidth = 140
	button btnEditVariations	"Edit Variation Textures" width:btnWidth offset:[-1,0] tooltip:"Edit Variation Textures list for this Maxfile"
	
	--
	-- Show Variation Textures editor
	--
	on btnEditVariations pressed do 
	(
		RsCreateSharedTexListRoll vehVariations:true
	)
	
	on RsVehicleVariationsRoll rolledUp down do 
	(
		RsSettingWrite "rsVehicleVariations" "rollup" (not down)
	)
)

rollout RsVehicleSharedTexRoll "Vehicle Shared Textures"
(
	local btnWidth = 140
	checkbox chkOverwriteTCS "Overwrite TCS files" align:#center
	button btnEditShared 		"Edit Shared Textures" width:btnWidth offset:[-1,0] tooltip:"Edit Shared Texture Dictionary lists for Vehicles"
	button btnExportShared 	"Export Shared Textures" width:btnWidth offset:[-1,-5] tooltip:"Export Shared Texture Dictionary lists for Vehicles"
	
		--
	-- Show the Shared Texture Dictionary editor
	--
	on btnEditShared pressed do 
	(
		RsCreateSharedTexListRoll prefix:"vehicles"
	)
	
	--
	-- event: btnExportShared pressed
	-- desc: Export shared texture dictionary
	--
	on btnExportShared pressed do 
	(
		gRsUlog.init "Vehicle Export Shared Textures" appendToFile:false
		RsP4LogUserLabelStatus()
		local sharedCache = (RsVehicleSettings.GetStreamDir()) +"/vehiclesshared/"
		
		RsDeleteFiles (sharedCache + "*.*")
		--If game is running, cancel export
		if ( RSRemConIsGameRunning queryRestart:true == true ) do
		(
			gRsULog.LogError ("The game is running, export stopped")
			return false
		)

		local sharedTxdDir = (RsConfigGetMetadataDir core:true) + "textures/shared_textures/"
		local vehicleSharedXmls = getfiles (sharedTxdDir + "vehicles*.xml")
		
		vehtcsclno = gRsPerforce.createChangelist "vehicle shared tcs data"
		
		local goOn = true
		for filename in vehicleSharedXmls while goOn do 
		(
			local textureList = sharedTextureListXML()
			textureList.load filename
			
			-- Get txd-name from xml filename if it wasn't specified in the file itself:
			local txdName = textureList.txd
			if (txdName == undefined) do 
			(
				txdName = (getFilenameFile filename)
			)
			local texmapsShared = ::RsVehicleTextureStruct texmaplist:textureList.textures
			goOn = texmapsShared.ExportShared txdName sharedCache overwriteTCS:chkOverwriteTCS.checked changelistNum:vehtcsclno
		)
		
		local txdList = getFiles (sharedCache + "/*.itd.zip")
		RBGenVehicleBundleTxds txdlist "vehiclesshared"
		
		configExportView = dotnetobject "RSG.Base.ConfigParser.ConfigExportView"
		if( configExportView.GetMaxAutoSubmitsEnabled() ) then
		(
			gRsPerforce.submitOrDeleteChangelist vehtcsclno
		)
		else
		(
			gRsPerforce.deleteChangelistIfItHasNoChanges vehtcsclno
		)

		return goOn
	)
	
	on RsVehicleSharedTexRoll rolledUp down do 
	(
		RsSettingWrite "rsVehicleSharedTex" "rollup" (not down)
	)
)


rollout RsVehicleScenarioExportRoll "Vehicle Scenario Point Export"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	
	hyperlink lnkHelp		"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Vehicle_Scenario_Layouts" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	dropdownlist lstLayouts "Layouts"
	checkbox createNewLayoutCheckbox "Create New Layout"
	label	lblVehicleScenarioLayoutName "New Layout Name:" align:#left
	edittext editScenarioLayoutName ""
	button btnLoadScenarioPoints "Import Scenario Layout"
	button btnExportScenarioPoints "Export Scenario Layout"
	
	local ScenarioLayoutInfosClassName = "VehicleScenarioLayoutInfos"
	local ItemTypeName = "CVehicleScenarioLayoutInfo"
	local SpawnPointTypeName = "CExtensionDefSpawnPoint"
		
	local vehicleLayoutsMetaFile = undefined
	local exportLayoutName = undefined
	local MetaDataManager = undefined

	--////////////////////////////////////////////////////////////
	-- helpers
	--////////////////////////////////////////////////////////////
	
	fn GetLayoutsList = 
	(
		local layoutList = #( )	
		vehicleLayoutsMetaFile = ((RsConfigGetCommonDir core:true)  + "data/ai/vehiclelayouts.meta")
		
		local choice = RsQueryBoxMultiBtn "Do you want to sync the vehicleslayouts meta file and psc directory?" title:"Sync?" \
			timeout:30 width:360 labels:#("Latest", "Labelled", "No Sync") defaultBtn:3
		local syncArray
		local projMetaDefDir = RsConfigGetMetadataDefinitionDir() + "game/vehicles/metadata/"
		case choice of 
		(
			1:
			(
				syncArray = #(vehicleLayoutsMetaFile, \
							(projMetaDefDir+"..."))
			)
			2:
			(
				local projectLabel  = "@" + (RsProjectGetLabelName "current")
				syncArray = #((vehicleLayoutsMetaFile + projectLabel  + "," + projectLabel), \
							  (projMetaDefDir+"..."   + projectLabel  + "," + projectLabel ))
			)
		)	
		if (syncArray != undefined) do
		(
			gRsPerforce.sync syncArray --silent:true
		)
		
		if ( doesFileExist vehicleLayoutsMetaFile == false ) then 
		(
				gRsUlog.LogError ( "The vehicles layouts meta file doesn't exist!: " + vehicleLayoutsMetaFile )
				gRsUlog.Validate()
				return #()
		)
		
		MetaDataManager = RsGetMetaDataManager syncDefinitions:false

		MetaDataManager.LoadWithMetaFile vehicleLayoutsMetaFile
		if not gRsUlog.Validate() then
			return layoutList
		
		metaLayoutsList = MetaDataManager.FindFirstStructureNamed ScenarioLayoutInfosClassName

		if undefined==metaLayoutsList then
		(
			messagebox ("Error while loading layout list for "+ScenarioLayoutInfosClassName as string+"!")
		)
		else if ( metaLayoutsList.length != 0 ) do
		(
			for i = 1 to metaLayoutsList.length do 
			(	
				scenarioItem = metaLayoutsList.Item(i-1)			
				try ( 
				
					if (scenarioItem.Value.Name == ItemTypeName ) do
					(
						local scenarioName = scenarioItem.Value.Item["Name"].Value
						append layoutList scenarioName
					)			
				)	catch ( format "Error with load of scenario name from meta file\n" )

			)	
		)
		
		layoutList
	)
	
	fn ImportScenarioLayout = 
	(
		metaLayoutsList = MetaDataManager.FindFirstStructureNamed ScenarioLayoutInfosClassName
		currentLayout = undefined
		if ( metaLayoutsList.length != 0 ) do
		(
			for i = 1 to metaLayoutsList.length do 
			(	
				scenarioItem = metaLayoutsList.Item(i-1)			
				try ( 
				
					if (scenarioItem.Value.Name == ItemTypeName ) do
					(
						local scenarioName = scenarioItem.Value.Item["Name"].Value
						if ( scenarioName == exportLayoutName ) then
						(
							currentLayout = scenarioItem.Value
						)
					)			
				)	catch ( format "Error with load of scenario name from meta file\n" )

			)	
		)
		
		if ( currentLayout == undefined ) then
		(
			print ("Unable to find any scenario points associated with the selected scenario layout.")
			return false
		)
		
		local currentPointsArray = currentLayout.Item["ScenarioPoints"]
		if ( currentPointsArray.Length == 0 ) then
		(
			print ("Unable to find any scenario points associated with the selected scenario layout.")
			return false
		)
		
		for itemIndex=0 to currentPointsArray.Length-1 do
		(
			local currentPoint = currentPointsArray.Items.Get(itemIndex)
			
			local scenarioPointName = (currentPoint.Item "name").value
			
			local positionTunable = (currentPoint.Item "offsetPosition")
			local offsetPosition = point3 positionTunable.X positionTunable.Y positionTunable.Z
			
			local rotationTunable = (currentPoint.Item "offsetRotation")
			local offsetRotation = quat rotationTunable.X rotationTunable.Y rotationTunable.Z rotationTunable.W
			
			local spawnType = (currentPoint.Item "spawnType").value
			local pedType = (currentPoint.Item "pedType").value
			local start = (currentPoint.Item "start").value
			local end = (currentPoint.Item "end").value
			
			pointPosition = offsetPosition + selection[1].pos
			pointRotation = offsetRotation + selection[1].rotation
						
			print ("Creating Scenario Point \"" + scenarioPointName + "\"...")
			newScenarioPoint = RsScenarioPoint name:scenarioPointName pos:pointPosition rotation:pointRotation spawnType:spawnType
			
			newScenarioPoint.spawnType = spawnType
			newScenarioPoint.pedType = pedType
			newScenarioPoint.startTime = start
			newScenarioPoint.endTime = end
			newScenarioPoint.UpdateUI()
		)
	)
	
	fn ExportScenarioLayout =
	(		
		scenarioPoints = #()
		for child in rootnode.children do
		(
			local childClass = classof child
			if childClass == RsScenarioPoint then
			(
				append scenarioPoints child
			)
		)
		
		if scenarioPoints.count == 0 then
		(
			messageBox "No spawn points attached to this vehicle were found."
			return false
		)

		local isP4Active = RsProjectGetPerforceIntegration()
		
		if ( isP4Active == true ) then
		(
			gRsPerforce.run "sync" #( vehicleLayoutsMetaFile ) silent:false
			gRsPerforce.edit #( vehicleLayoutsMetaFile ) silent:false
		)
		
		metaLayoutsList = MetaDataManager.FindFirstStructureNamed ScenarioLayoutInfosClassName
		currentLayout = undefined
		if ( metaLayoutsList.length != 0 ) do
		(
			for i = 1 to metaLayoutsList.length do 
			(	
				scenarioItem = metaLayoutsList.Item(i-1)			

				if (scenarioItem.Value.Name == ItemTypeName ) do
				(
					local scenarioName = (scenarioItem.Value.Item "Name").Value
					if ( scenarioName == exportLayoutName ) then
					(
						currentLayout = scenarioItem.Value
					)
				)			
			)	
		)
			
		if ( currentLayout == undefined ) then
		(
			currentLayout = MetaDataManager.CreateNewPointerTunableFor(ItemTypeName)
			metaLayoutsList.Add currentLayout
			
			currentLayout = currentLayout.Value
			(currentLayout.Item "Name").Value = exportLayoutName
		)
		
		currentLayout.Item["ScenarioPoints"].Clear()
		
		for scenarioPoint in scenarioPoints do
		(
			newScenarioPoint = MetaDataManager.CreateNewStructTunableFor(SpawnPointTypeName)
			
			local nameTunable = newScenarioPoint.Item "name"
			nameTunable.Value = scenarioPoint.name
			
			local positionTunable = newScenarioPoint.Item "offsetPosition"
			local offsetPosition = scenarioPoint.pos - selection[1].pos

			positionTunable.X = offsetPosition.x
			positionTunable.Y = offsetPosition.z
			positionTunable.Z = offsetPosition.z
			
			local rotationTunable = newScenarioPoint.Item "offsetRotation"
			local offsetRotation = scenarioPoint.rotation - selection[1].rotation
			rotationTunable.X = offsetRotation.x
			rotationTunable.Y = offsetRotation.y
			rotationTunable.Z = offsetRotation.z
			rotationTunable.W = offsetRotation.w
			
			local spawnTypeTunable = newScenarioPoint.Item "spawnType"
			spawnTypeTunable.Value = scenarioPoint.spawnType
			
			local pedTypeTunable = newScenarioPoint.Item "pedType"
			pedTypeTunable.Value = scenarioPoint.pedType
			
			local startTunable = newScenarioPoint.Item "start"
			startTunable.Value = scenarioPoint.startTime
			
			local endTunable = newScenarioPoint.Item "end"
			endTunable.Value = scenarioPoint.endTime
			
			(currentLayout).Item["ScenarioPoints"].Add newScenarioPoint
		)
		
		print ("Saving " + vehicleLayoutsMetaFile + "...")
		MetaDataManager.SaveMetaData vehicleLayoutsMetaFile
		
		true
	)
	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////
	
	on btnLoadScenarioPoints pressed do 
	(
		skeleton_node = undefined
		for child in rootnode.children do
		(
			if matchPattern child.name pattern:"*_skel" then 
			(
				skeleton_node = child
			)
		)
		
		if skeleton_node == undefined then
		(
			messageBox "Unable to find skeleton node marked with the \"_skel\" suffix."
			return false
		)
		
		select skeleton_node
		
		case ( yesNoCancelBox "Do you want to delete any existing scenario points before loading this scenario layout?" ) of
		(
			#yes:
				for child in rootnode.children do
				(
					local childClass = classof child
					if childClass == RsScenarioPoint then
					(
						delete child
					)
				)			
			#no:
				true
			#cancel:
				false
		)		 
		
		exportLayoutName = lstLayouts.selected
		
		ImportScenarioLayout()
		redrawViews()
	)
	
	on btnExportScenarioPoints pressed do 
	(
		skeleton_node = undefined
		for child in rootnode.children do
		(
			if matchPattern child.name pattern:"*_skel" then
			(
				skeleton_node = child
			)
		)
		
		if skeleton_node == undefined then
		(
			messageBox "Unable to find skeleton node marked with the \"_skel\" suffix."
			return false
		)
		
		select skeleton_node
		
		addToList = false
		if ( createNewLayoutCheckbox.checked == true ) then
		(
			if ( editScenarioLayoutName.text == "" ) then
			(
				messageBox "Please specify a name for the new layout or select a pre-existing layout."
				return false
			)
			
			exportLayoutName = editScenarioLayoutName.text
			addToList = true
		)
		else
		(
			exportLayoutName = lstLayouts.selected
		)
		
		if ExportScenarioLayout() == true then
		(
			if ( addToList == true ) then
			(
				newList = lstLayouts.items
				append newList exportLayoutName
				lstLayouts.selection = lstLayouts.items.count
				lstLayouts.items = newList
			)
			
			messageBox ("Scenario Point Layout \"" + exportLayoutName + "\" has been successfully exported.") title:"Success"
		)
		else
		(
			--messageBox ("Scenario Point Layout \"" + exportLayoutName + "\" has failed to export.") title:"Error"
		)
	)
	on RsVehicleScenarioExportRoll open do
	(
		vehicleLayoutsMetaFile = (systemTools.getEnvVariable "RS_BUILDBRANCH")  + "common\\data\ai\\vehiclelayouts.meta"			
		
		--Populate the list of existing layouts.
		lstLayouts.items = GetLayoutsList()
	)
	
	on RsVehicleScenarioExportRoll rolledUp down do 
	(
		RsSettingWrite "rsVehicleScenarioExport" "rollup" (not down)
	)
	
	 on createNewLayoutCheckbox changed state do
	 (
		editScenarioLayoutName.readonly = (not state)
	 )
)


rollout RsVehicleLadderExportRoll "Vehicle Ladder Export"
(
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	
	hyperlink lnkHelp		"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Vehicle_Ladder_Layouts" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
	dropdownlist lstLayouts "Layouts"
	checkbox createNewLayoutCheckbox "Create New Layout"
	label	lblVehicleLadderLayoutName "New Layout Name:" align:#left
	edittext editLadderLayoutName ""
	button btnLoadLadders "Import Ladder Layout"
	button btnExportLadders "Export Ladder Layout"
	
	local LadderLayoutInfosClassName = "VehicleLadderLayoutInfos"
	local ItemTypeName = "CVehicleLadderLayoutInfo"
	local LadderTypeName = "CExtensionDefLadder"
		
	local vehicleLayoutsMetaFile = undefined
	local exportLayoutName = undefined
	local MetaDataManager = undefined

	--////////////////////////////////////////////////////////////
	-- helpers
	--////////////////////////////////////////////////////////////
	
	fn GetLayoutsList = 
	(
		local vehicleLayoutsMetaFile = ((RsConfigGetCommonDir core:true)  + "data/ai/vehiclelayouts.meta")
	
		if ( doesFileExist vehicleLayoutsMetaFile == false ) then 
		(
				Messagebox ( "The vehicles layouts meta file doesn't exist!: " + vehicleLayoutsMetaFile )
				return #()
		)
		
		MetaDataManager = RsGetMetaDataManager syncDefinitions:false

		MetaDataManager.LoadWithMetaFile vehicleLayoutsMetaFile
		
		metaLayoutsList = MetaDataManager.FindFirstStructureNamed LadderLayoutInfosClassName

		layoutList = #( )	
		if ( undefined!=metaLayoutsList and metaLayoutsList.length != 0 ) do
		(
			for i = 1 to metaLayoutsList.length do 
			(	
				ladderItem = metaLayoutsList.Item(i-1)			
				try ( 
				
					if (ladderItem.Value.Name == ItemTypeName ) do
					(
						local ladderName = ladderItem.Value.Item["Name"].Value
						append layoutList ladderName
					)			
				)	catch ( format "Error with load of ladder name from meta file\n" )

			)	
		)
		layoutList
	)
	
	fn ImportLadderLayout = 
	(
		metaLayoutsList = MetaDataManager.FindFirstStructureNamed LadderLayoutInfosClassName
		currentLayout = undefined
		if ( metaLayoutsList.length != 0 ) do
		(
			for i = 1 to metaLayoutsList.length do 
			(	
				ladderItem = metaLayoutsList.Item(i-1)			
				try ( 
				
					if (ladderItem.Value.Name == ItemTypeName ) do
					(
						local ladderName = ladderItem.Value.Item["Name"].Value
						if ( ladderName == exportLayoutName ) then
						(
							currentLayout = ladderItem.Value
						)
					)			
				)	catch ( format "Error with load of ladder name from meta file\n" )

			)	
		)
		
		if ( currentLayout == undefined ) then
		(
			print ("Unable to find any ladders associated with the selected ladder layout.")
			return false
		)
		
		local currentLaddersArray = currentLayout.Item["Ladders"]
		if ( currentLaddersArray.Length == 0 ) then
		(
			print ("Unable to find any ladders associated with the selected ladder layout.")
			return false
		)
		
		for itemIndex=0 to currentLaddersArray.Length-1 do
		(
			local currentLadder = currentLaddersArray.Items.Get(itemIndex)
			
			local ladderName = (currentLadder.Item "name").value
			
			local topItem = (currentLadder.Item "top")
			local top = point3 topItem.X topItem.Y topItem.Z
			
			local bottomItem = (currentLadder.Item "bottom")
			local bottom = point3 bottomItem.X bottomItem.Y bottomItem.Z

			local normalItem = (currentLadder.Item "normal")
			local normal = point3 normalItem.X normalItem.Y normalItem.Z
			
			local template = (currentLadder.Item "template").value

			-- Compute world position of ladder
			ladderPosition = top + selection[1].pos
			
			-- Compute world rotation based on normal. Just compute the rotation matrix where -normal is forward
			local matrixX=(cross -normal [0,0,1])
			local matrixY=-normal
			local matrixZ=[0,0,1]
			local rotationMatrix=(matrix3 matrixX matrixY matrixZ [0,0,0])
			ladderRotation = (rotationMatrix as quat) + selection[1].rotation
						
			-- Set up the rest of the parameters
			print ("Creating Ladder \"" + ladderPosition.X as string + "\"...")
			newLadder = RsLadder name:ladderName rotation:ladderRotation pos:ladderPosition
			newLadder.template = template
			newLadder.ladderHeight = top.z - bottom.z + 0.25
			newLadder.bottomNodePosZ = - (newLadder.ladderHeight - 0.25)
			newLadder.parent = selection[1]
		)
	)
	
	fn ExportLadderLayout =
	(		
		ladders = #()
		for child in selection[1].children do
		(
			local childClass = classof child
			if childClass == RsLadder then
			(
				append ladders child
			)
		)
		
		if ladders.count == 0 then
		(
			messageBox "No ladders attached to this vehicle were found."
			return false
		)

		for ladder in ladders do 
		(
			print ("<Item>")
			
			print ("<name>" + ladder.name + "</name>")
			
			-- Position of the ladder is the top property
			local top = ladder.pos - selection[1].pos
			print ("<top x=\"" + top.x as string + "\" y=\"" + top.y as string + "\" z=\"" + top.z as string +"\" />" )
			
			-- Compute the normal based on the offset rotation. 
			-- Forward vector in 0 rotation is positive Y axis. Because we want the opposite, rotat the -Y axis vector.
			local offsetRotation = ladder.rotation - selection[1].rotation
			local normal = [0,-1,0] * offsetRotation
			print ("<normal x=\"" + normal.x as string + "\" y=\"" + normal.y as string + "\" z=\"" + normal.z as string +"\" />" )
			1
			-- Bottom is just the top less the Z node pos property
			local bottom = top
			bottom.Z = top.Z - (ladder.ladderHeight - 0.25)
			print ("<bottom x=\"" + bottom.x as string + "\" y=\"" + bottom.y as string + "\" z=\"" + bottom.z as string +"\" />" )
			
			print ("<template>" + ladder.template + "</template>")
			print ("<canGetOffAtTop value=\"true\"/>")
			print ("<canGetOffAtBottom value=\"true\"/>")
			 
			print ("</Item>")
		)
		
		true
		/*
		local isP4Active = RsProjectGetPerforceIntegration()
		
		if ( isP4Active == true ) then
		(
			gRsPerforce.run "sync" #( vehicleLayoutsMetaFile ) silent:false
			gRsPerforce.edit #( vehicleLayoutsMetaFile ) silent:false
		)
		
		metaLayoutsList = MetaDataManager.FindFirstStructureNamed LadderLayoutInfosClassName
		currentLayout = undefined
		if ( metaLayoutsList.length != 0 ) do
		(
			for i = 1 to metaLayoutsList.length do 
			(	
				ladderItem = metaLayoutsList.Item(i-1)			

				if (ladderItem.Value.Name == ItemTypeName ) do
				(
					local ladderName = (ladderItem.Value.Item "Name").Value
					if ( ladderName == exportLayoutName ) then
					(
						currentLayout = ladderItem.Value
					)
				)			
			)	
		)
			
		if ( currentLayout == undefined ) then
		(
			currentLayout = MetaDataManager.CreateNewPointerTunableFor(ItemTypeName)
			metaLayoutsList.Add currentLayout
			
			currentLayout = currentLayout.Value
			(currentLayout.Item "Name").Value = exportLayoutName
		)
		
		currentLayout.Item["Ladders"].Clear()
		
		for ladder in ladders do
		(
			newLadder = MetaDataManager.CreateNewStructTunableFor(LadderTypeName)
			
			local nameTunable = newLadder.Item "name"
			nameTunable.Value = ladder.name
			
			-- Position of the ladder is the top property
			local top = newLadder.Item "top"
			local offsetPosition = ladder.pos - selection[1].pos
			top.X = offsetPosition.x
			top.Y = offsetPosition.y
			top.Z = offsetPosition.z
			
			-- Compute the normal based on the offset rotation. 
			-- Forward vector in 0 rotation is positive Y axis. Because we want the opposite, rotat the -Y axis vector.
			local normal = newLadder.Item "normal"
			local offsetRotation = ladder.rotation - selection[1].rotation
			normal = [0,-1,0] * offsetRotation
			
			-- Bottom is just the top less the Z node pos property
			local bottom = newLadder.Item "bottom"
			bottom.X = top.X
			bottom.Y = top.Y
			bottom.Z = top.Z - ladder.bottomNodePosZ
			
			local template = newLadder.Item "template"
			template.Value = ladder.template
			
			local canGetOffAtTop = newLadder.Item "canGetOffAtTop"
			canGetOffAtTop.Value = true
			
			local canGetOffAtBottom = newLadder.Item "canGetOffAtBottom"
			canGetOffAtBottom.Value = true
			
			(currentLayout).Item["Ladders"].Add newLadder
		)
		
		print ("Saving " + vehicleLayoutsMetaFile + "...")
		MetaDataManager.SaveMetaData vehicleLayoutsMetaFile
		
		true
		*/
	)
	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////
	
	on btnLoadLadders pressed do 
	(
		skeleton_node = undefined
		for child in rootnode.children do
		(
			if matchPattern child.name pattern:"*_skel" then 
			(
				skeleton_node = child
			)
		)
		
		if skeleton_node == undefined then
		(
			messageBox "Unable to find skeleton node marked with the \"_skel\" suffix."
			return false
		)
		
		select skeleton_node
		
		case ( yesNoCancelBox "Do you want to delete any existing ladders before loading this ladder layout?" ) of
		(
			#yes:
				for child in selection[1].children do
				(
					local childClass = classof child
					if childClass == RsLadder then
					(
						delete child
					)
				)			
			#no:
				true
			#cancel:
				false
		)		 
		
		exportLayoutName = lstLayouts.selected
		
		ImportLadderLayout()
		redrawViews()
	)
	
	on btnExportLadders pressed do 
	(
		skeleton_node = undefined
		for child in rootnode.children do
		(
			if matchPattern child.name pattern:"*_skel" then
			(
				skeleton_node = child
			)
		)
		
		if skeleton_node == undefined then
		(
			messageBox "Unable to find skeleton node marked with the \"_skel\" suffix."
			return false
		)
		
		select skeleton_node
		
		addToList = false
		if ( createNewLayoutCheckbox.checked == true ) then
		(
			if ( editLadderLayoutName.text == "" ) then
			(
				messageBox "Please specify a name for the new layout or select a pre-existing layout."
				return false
			)
			
			exportLayoutName = editLadderLayoutName.text
			addToList = true
		)
		else
		(
			exportLayoutName = lstLayouts.selected
		)
		
		if ExportLadderLayout() == true then
		(
			if ( addToList == true ) then
			(
				newList = lstLayouts.items
				append newList exportLayoutName
				lstLayouts.selection = lstLayouts.items.count
				lstLayouts.items = newList
			)
			
			messageBox ("Ladder Layout \"" + exportLayoutName + "\" has been successfully exported.") title:"Success"
		)
		else
		(
			--messageBox ("Ladder Layout \"" + exportLayoutName + "\" has failed to export.") title:"Error"
		)
	)
	on RsVehicleLadderExportRoll open do
	(
		vehicleLayoutsMetaFile = (systemTools.getEnvVariable "RS_BUILDBRANCH")  + "common\\data\ai\\vehiclelayouts.meta"			
		
		--Populate the list of existing layouts.
		lstLayouts.items = GetLayoutsList()
	)
	
	on RsVehicleLadderExportRoll rolledUp down do 
	(
		RsSettingWrite "rsVehicleLadderExport" "rollup" (not down)
	)
	
	 on createNewLayoutCheckbox changed state do
	 (
		editLadderLayoutName.readonly = (not state)
	 )
)


-----------------------------------------------------------------------------
-- Entry-Point
-----------------------------------------------------------------------------

RsVehicleSetupGlobals()

try CloseRolloutFloater RsVehicleUtility catch()
global RsVehicleUtility = newRolloutFloater "RS Vehicle Exporter" 200 550 50 126
addRollout RsSettingsRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsSettings" "rollup" false)
addRollout RsVehicleSettingsRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsVehicleSettings" "rollup" false)
addRollout RsVehicleRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsVehicle" "rollup" false)
addRollout RsVehicleBatchRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsvehiclebatch" "rollup" false)
addRollout RsVehicleSkinRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsVehicleSkin" "rollup" false)
addRollout RsVehicleAnimRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsVehicleAnim" "rollup" true)
addRollout RsVehicleSharedTexRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsVehicleSharedTex" "rollup" true)
addRollout RsVehicleVariationsRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsVehicleVariations" "rollup" true)
addRollout RsVehicleExpressionRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsVehicleExpressions" "rollup" true)
addRollout RsVehicleScenarioExportRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsVehicleScenarioExport" "rollup" true)
addRollout RsVehicleLadderExportRoll RsVehicleUtility rolledup:(RsSettingsReadBoolean "rsVehicleLadderExport" "rollup" true)

-- VehicleExporter.ms
