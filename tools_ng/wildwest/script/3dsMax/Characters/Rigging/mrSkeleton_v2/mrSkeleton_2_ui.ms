-- filein "X:/wildwest/script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_ui.ms"

--MrSkeleton version 2.3
--Matt Rennie
--August 2013
--Tool to build skeletonns via marker nodes.
--Will also have functionality for creating expressions

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()

theProjectConfig = RsConfigGetProjBinConfigDir()

toolsRoot = RsConfigGetToolsRootDir()

-- filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_North\\character\\Includes\\FN_Rigging.ms")	
filein (theWildWest + "script/3dsMax/_config_files/Wildwest_header.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_Perforce.ms")

configSuccess = #() --used to tell us if we can continue with running the script - we dont want to if the prefs file isnt present
--NEED TO ADD A P4 FETCH FOR THIS FILE
--***************************************************************************
mrSkelConfigFile = (theWildWest + "etc/config/rigging/mrSkeletonConfig.ms")

doesConfigExist = doesFileExist mrSkelConfigFile

if doesConfigExist == true then
(
	local versionNumber = undefined
	--now check what revision it is
	toolData = RSTA_getToolRevision mrSkelConfigFile versionNumber
	
	format ("toolData: "+(toolData as string)+"\n")
	
	if toolData[1] != toolData[2] then
	(
		--ok we're not on latest so we need to ask if we want to sync to latest
		syncthis = queryBox (mrSkelConfigFile+" is not Latest.\nGet latest?") title:"err...force" beep:true
		
		if syncThis == true do
		(
			format ("Trying to sync "+mrSkelConfigFile+"\n")
			gRsPerforce.sync mrSkelConfigFile silent:true force:true
		)
	)
	
)
else
(
	--ok we need to fetch it
	gRsPerforce.sync mrSkelConfigFile silent:true force:true
	format ("Synched "+mrSkelConfigFile)
	
	doesConfigExist = doesFileExist mrSkelConfigFile
	
	if doesConfigExist != true then
	(
		messagebox ("Please contact TechArt. Your Project Specific mr Skeleton Config File is missing.\n") beep:True
		format (("Please contact TechArt. Your Project Specific mr Skeleton Config File is missing.\n"))
		
		append configSuccess ("Please contact TechArt. Your Project Specific mr Skeleton Config File is missing.\n")
	)
)

filein mrSkelConfigFile
--***************************************************************************

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_Rigging.ms")

filein (theWildWest+"/script/3dsMax/Characters/Rigging/rsta_bindpose.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_UI.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrMuscle/mrMuscle.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_functions.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_weaponRigging_functions.ms")
	filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_weaponRigging_functions.ms") --HORRIBLE HACK. HAVE TO FILEIN TWICE TO TRY AND HACK AROUND A SCOPE ISSUE WITH FUNCTION ORDERS.

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_propRigging_functions.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_propRigging_subRollouts.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_SpringHack.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_CutPasteController.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_Export.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_Import.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/exprssionMetrics.ms")

-- global boneTagMappingXmlFile = undefined

-- markerPresetPath = undefined 
-- if theProject == "gta5" then
-- (
-- 	markerPresetPath = rsMakeSafeSlashes(theProjectRoot+"art/peds/Resources/Markers/")
-- 	boneTagMappingXmlFile = rsMakeSafeSlashes(toolsRoot + "/etc/content/animconfig/bone_tags.xml")
-- )

-- if theProject == "rdr3" then
-- (
-- 	markerPresetPath = rsMakeSafeSlashes(theProjectRoot+"art/peds/Resources/Markers/")
-- 	boneTagMappingXmlFile = rsMakeSafeSlashes(toolsRoot + "/etc/config/anim/animconfig/bone_tags.xml")	
-- )

foundBTagFile = doesFileExist boneTagMappingXmlFile

if foundBTagFile == false then
(
	messagebox ("Couldn't find bone tag xml\n"+boneTagMappingXmlFile)
	break()
)
else
(
	format ("Using "+boneTagMappingXmlFile+" for bone tags.\n")
)
-- global masterMarkerArray = #()

mrSKeleton2_UIWidth = 210
mrSKeleton2_UIHeight = 620

global tmpMarkerArray = undefined --used to reparent markers during stretchy mode
global initialSelectionMode = undefined --used for tracking sleection mode in strechy mode
global skinnedObjects = #()
global weapon_melee_grip_mesh = (theProjectRoot+"art/Models/Props/Weapons/Weapon_Rigging/Weapon_Melee_Grip_Meshes.max") --for some reason this wasnt ever getting picked up during the rollout dec with the other weapon meshes.
-- weaponPartXmlFile = (theProjectRoot+"art/Models/Props/Weapons/Weapon_Rigging/weaponParts.xml")

initChkHeight = 85 --used to make it easier to place the checkboxes vertically. This can go negative
initChkWidth = 0

global generateRigAsPropVal = false

global boneDebugTextBoxRollout = undefined

global boneDebugTextBoxRollout_UI = undefined

global stretchEnabled = false

global loadAsThreeLateral = undefined

global textNameInputUI = undefined

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

fn RSTA_getUiPosFile = 
(
	--THIS HAS TO BE DECLARED FROM  WITHIN THIS SCRIPT 
	
	uiPosFile = ((getThisScriptFilename()))
-- 	format (uiPosFile+"\n")

	filePath = filterString uiPosFile "."
		
	uiPosFile = (filePath[1]+"_UIPOSFILE.TXT")
		
-- 	format ("final "+uiPosFile+"\n")
		
	return uiPosFile
)


------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

--//////////////////////////////////////////////////////////////////////////////////////////////
--			UI
--//////////////////////////////////////////////////////////////////////////////////////////////
if mrSKeleton2_UI != undefined then destroyDialog mrSKeleton2_UI
	
rollout mrSKeleton2_UI "Mr Skeleton v2.3" --this is the main rollout that contains all the tabs and sub rollouts.
(
	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////

-- 	local tabRollouts = #(::markerManagementUI, ::skelGenerationUI, ::weaponsUI, ::skelEditUI, ::expressionsUI, ::propsUI)
	local tabRollouts = #(::markerManagementUI_Header, ::skelGenerationUI, ::weaponsUI, ::skelEditUI, ::expressionsUI, ::propsUI)
-- 	local weaponSubRolls = #(::subRollParts, ::subRollAAP, ::subRollRigging)
	local weaponSubRolls = #(::subRollAAP, ::subrollAttachmentAlign, ::subRollRigging, ::subRollWeaponDebug)
	local markerSubRolls = #(::subRollMarkerCheckboxes, ::subRollMarkerRepair)
	local expressionSubRolls = #(::subRollExpressionsCopyPaste)
	local propSubRolls = #(::subRollMarkerCheckboxes, ::subRollPropBoneConstraints, ::subRollPropBoneXml, ::subRollPropBoneFragConvert, ::subRollPropTransferSkinPropRoll, ::subRollPropBoneDebugRoll)
	--//////////////////////////////////////////////////////////////////////////////
	-- 	CONTROLS
	--//////////////////////////////////////////////////////////////////////////////
	dotNetControl rsBannerPanel "Panel" pos:[0,0] height:32 width:mrSKeleton2_UI.width
	local banner = makeRsBanner dn_Panel:rsBannerPanel wiki:"MrSkeletonv2" filename:(getThisScriptFilename())
		
-- 	dotNetControl dnTabs "system.windows.forms.tabControl" width:mrSKeleton2_UI.width height:25 offset:[-12, 0]
	dotNetControl dnTabs "system.windows.forms.tabControl" width:mrSKeleton2_UI.width height:40 offset:[-12, 0]
	
	subRollout theSubRollout width:(mrSKeleton2_UI.width - 2) height:(mrSKeleton2_UI.Height - (dnTabs.height + rsBannerPanel.height))offset:[-12, 0]--pos:[-1, dnTabs.pos.y + 50]
		
	--//////////////////////////////////////////////////////////////////////////////
	-- 	FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////
	fn SetPage index = 
	(
		if index > tabRollouts.count do messageBox "invalid tab"
		
		for roll in theSubRollout.rollouts do
		(
			removeRollout roll
		)

		AddSubRollout theSubRollout tabRollouts[index] rolledup:false border:true
		
		if index == 1 do --ie markers
		(
-- 			AddSubRollout theSubRollout markerSubRolls[1] rolledup:true border:false
-- 			AddSubRollout theSubRollout markerSubRolls[2] rolledup:true border:false
		)
		if index == 3 do --ie if we're the weapons tab
		(
			AddSubRollout theSubRollout weaponSubRolls[1] rolledup:true border:false
			AddSubRollout theSubRollout weaponSubRolls[2] rolledup:true border:false
			AddSubRollout theSubRollout weaponSubRolls[3] rolledup:true border:false
			AddSubRollout theSubRollout weaponSubRolls[4] rolledup:true border:false
		)
		if index == 5 do --ie we're expressions
		(
			AddSubRollout theSubRollout expressionSubRolls[1] rolledup:true border:false
		)
		if index == 6 do --ie props
		(
-- 			AddSubRollout theSubRollout propSubRolls[1] rolledup:true border:true 
			AddSubRollout theSubRollout propSubRolls[2] rolledup:true border:true 
			AddSubRollout theSubRollout propSubRolls[3] rolledup:true border:true
			AddSubRollout theSubRollout propSubRolls[4] rolledup:true border:true
			AddSubRollout theSubRollout propSubRolls[5] rolledup:true border:true
			AddSubRollout theSubRollout propSubRolls[6] rolledup:true border:true
		)
	)
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	EVENTS
	--//////////////////////////////////////////////////////////////////////////////
	on dnTabs Click do
	(
		if stretchEnabled == false then
		(
			local tabNum = dnTabs.SelectedIndex + 1
			local tabName = tabRollouts[tabNum].name
			
			SetPage tabNum
		)
		else
		(
			messagebox "Please deactivate Stretchy Mode before switching tabs" beep:true
		)
	)
	
	on mrSKeleton2_UI open do
	(
		banner.setup()
		
		dnTabs.multiline = true --this lets us have multiple lines of tabs
		
		for tab in tabRollouts do dnTabs.tabPages.Add tab.title
		SetPage 1
		
		--now we need to find a previous saved position and apply that if found
		uiPosFile = RSTA_getUiPosFile() --get the dialogPos file
		dialogPos = RSTA_DialogPosLoad uiPosFile --get the position form the dialog pos file
		format ("Attempting to set dialog pos to "+(dialogPos as string)+"\n")
		if dialogPos != undefined do
		(
			SetDialogPos mrSkeleton2_UI dialogPos
		)
	)
	
	on mrSKeleton2_UI close do 
	(
		gc light:true		
		if boneDebugTextBoxRollout_UI != undefined then destroyDialog boneDebugTextBoxRollout_UI
	)	
	
	on mrSkeleton2_UI moved position do 
	(
		uiPosFile = RSTA_getUiPosFile() --get the dialogPos file
		RSTA_DialogPosRec mrSkeleton2_UI uiPosFile
		
		if boneDebugTextBoxRollout_UI != undefined do 
		(
			boneDebugPositioner mrSkeleton2_UI boneDebugTextBoxRollout_UI
		)
	)
)

rollout subRollMarkerRepair "Repair"
(
	local imagePath = (theWildWest+"script/3dsMax/Characters/Rigging/mrSkeleton_v2/images/")
	local seppBtn_Img = #(
		(imagePath+"seppBtn_Img.bmp")
		)	
		
	button btn_RepairMarker "Repair Markers" width:180 height:30 tooltip:"Try to repair corrupted marker transformations"
		
	button btn_AddMarkerAttributes "Add Marker Attrs" width:180 height:30 tooltip:"Try to add attributes to selected markers"
	spinner spn_mkrSize "Marker Size" scale:0.01
	
	on subRollMarkerRepair open do
	(
		markerRoot = RSTA_getNodeByNameWildcard "Marker_Dummy"
		
		if markerRoot != undefined do 
		(
			spn_mkrSize.value = markerRoot.size
		)
	)
		
	on btn_RepairMarker pressed do 
	(
-- 		rootObj = getNodeByName "Marker_Dummy01"
-- 		rootObj = getNodeByName "Marker_Dummy*"
		
		rootObj = RSTA_findRootObj "Marker_Dummy"
		
		if rootObj != undefined then
		(
			RSTA_repairMarkers rootObj
		)
		else
		(
			format ("No Marker_Dummy01 found. Cannot repair\n")
		)
	)
	
	on btn_AddMarkerAttributes pressed do 
	(
		thisSelection = selection as array
		
		for obj in thisSelection do 
		(
			if substring obj.name 1 6 == "Marker" do
			(
				if obj.modifiers[#MrSkelAttrs] == undefined do
				(
					RSTA_buildMarkerAttributes obj
				)
			)
		)
	)
	
	on spn_MkrSize changed val do
	(
		for obj in objects do
		(
			if classof obj == Point do
			(
				if (findString obj.name "Marker_") != undefined do
				(
					obj.size = spn_MkrSize.value
				)
			)
		)
		
	)
)

rollout subRollExpressionsCopyPaste "Copy / Paste Expressions"
(
	local imagePath = (theWildWest+"script/3dsMax/Characters/Rigging/mrSkeleton_v2/images/")
	local seppBtn_Img = #(
		(imagePath+"seppBtn_Img.bmp")
		)	
		
	checkbox chkPreserveCont "Preserve source controller" checked:false tooltip:"Don't remove the source controller."
-- 	checkbox chkAddNewController "Add destination controller" checked:true tooltip:"Tick to paste to a new controller."
	
	/**
	AUTO ADDING A NEW CONTROLLER ISNT GOING TO BE EASY.
	WE DONT KNOW WHERE WE WANT TO ADD IT. WE ALSO CANT USE 
	THE TRACKVIEW INTERFACE IF WE AUTO ADD SO ALL THE PARSING
	OF DATA WONT WORK. COME BACK TO THIS IF ASKED FOR A LOT!
	**/
	
	button btnCutAndPaste "Cut and Paste Controller" width:180 height:30 
	
	local presCont = undefined
	local addNewCont = undefined
	
	on RSTA_CopyControllerRoll open do
	(
		presCont = chkPreserveCont.state
-- 		addNewCont = chkAddNewController.state
		
		uiPosFile = RSTA_getUiPosFile() --get the dialogPos file
		dialogPos = RSTA_DialogPosLoad uiPosFile --get the position form the dialog pos file
		format ("Attempting to set dialog pos to "+(dialogPos as string)+"\n")
		if dialogPos != undefined do
		(
			SetDialogPos RSTA_CopyControllerRoll dialogPos		
		)
	)	
	
	on chkPreserveCont changed theState do 
	(
		if chkPreserveCont.state == false then
		(
			presCont = false
			format ("presCont = "+(presCont as string)+"\n")
		)
		else
		(
			presCont = true
			format ("presCont = "+(presCont as string)+"\n")
		)
	)
	
	on btnCutAndPaste pressed do 
	(		
		undo on
		(
			RSTA_CopyController presCont addNewCont undefined undefined
		)
	)
)

fn press_btn_GenMarkerFromSkel =
(
	mode = mrSKeletonMode
	undo on "Gen Marker From Skel"
	(	
		start = timestamp()
		
		rootObj = undefined
		if selection.count == 1 then
		(
			if (substring $.name 1 5) == "Dummy" then
			(
				rootObj = $
			)
			else
			(
				tn = $.parent
				if (substring tn.name 1 5) == "Dummy" then
				(
					rootObj = tn
				)					
			)
			format ("Deriving root from "+$.name+"\n")
		)
		
		if rootObj == undefined do
		(
-- 			if generateRigAsPropVal == false then
-- 			if dd_mode.selection == 1 then
			if mode == 1 then
			(
				rootObj = RSTA_findRootObj "Dummy"
			)
			else
			(
				if selection.count == 1 then
				(
					rootObj = rsta_derivePropRigBoneRoot $
				)
				else
				(
					format ("Please pick your prop\n")
					messagebox ("Please pick only your prop") beep:true title:"WARNING!"
				)
			)
		)
		
		if rootObj != undefined then
		(
			if (classof rootObj == Dummy) OR (classof rootObj == Point)then 
			(
				--need to see if there are already markers in the scene and if so ask if we want to go ahead and delete old and make new
				--markerDummy = RSTA_getNodeByNameWildcard "Marker_Dummy"
				markerDummy = getNodeByName ("Marker_"+rootObj.name)
				
				if markerDummy == undefined then
				(
					RSTA_buildMarkersFromSkeleton rootObj
				)
				else
				(
					if queryBox "Existing Markers found.\r\nDo you want to delete these and\nregenerate?" beep:false title:"Existing markers" do
					(
						--t_rootObjName = "Marker_Dummy01"
						--t_rootObj = RSTA_findRootObj "Marker_Dummy"
						
						t_rootObj = getNodeByName ("Marker_"+rootObj.name)
						if t_rootObj != undefined do 
						(
							RSTA_removeExistingHierarchy t_rootObj
							format ("Markers removed.\n")
						)								
						RSTA_buildMarkersFromSkeleton rootObj
					)
				)
				
				
			)
			else
			(
				format ("WARNING! "+"\n"+rootObj.name+" is not a Dummy object."+"\n"+"Aborting.")
				messagebox ("WARNING! "+rootObj.name+" is not a Dummy object. Aborting.") beep:true
			)

			end = timeStamp()
			format "Processing btnBuildMarkersFromSkeleton took % seconds\n" ((end - start) / 1000.0)			
		)
		else
		(
			format ("Could not find "+"Dummy01"+". Aborting."+"\n")
			messagebox ("Could not find "+"Dummy01"+". Aborting."+"\n") beep:true
		)
	)	
)

fn press_btn_GenMarkerFromSpline = 
(
	undo on "Gen Markers From Spline"
	(
		if selection.count == 1 and (classof selection[1] == SplineShape or classof selection[1] == Line)  and selection[1].modifiers.count == 0 then
		(
			rsta_BuildBoneChainFromSpline $
		)
		else
		(
			if selection.count > 1 then
			(
				format ("Please pick only ONE spline object.\n")
				messagebox ("Please pick only ONE spline object.\n") title:"WARNING" beep:true
			)
			else
			(
				if (classof selection[1] != SplineShape or classof selection[1] != Line) then
				(
					format ("Selection incorrect. Please pick a SPLINE object.\n")
					messagebox ("Selection incorrect. Please pick a SPLINE object.\n") title:"WARNING" beep:true
				)
			)
		)
	)
)

fn press_btn_GenMarkerFromSelection = 
(
-- 	undo on "Gen Marker From Selection"
-- 	(
		gc()
		
		boneNameString = undefined
		alignToNormal = false 
		if ((textNameInputUI != undefined) and (textNameInputUI.isDisplayed)) do
			(destroyDialog textNameInputUI)

		-------------------------------------------------------------------------------------------------------------------------	

		rollout textNameInputUI "Enter Bone Name" 
		(
			label lbl "Bone Name:" pos:[10,10]
			edittext boneNameTxt "" fieldWidth:150 labelOnTop:true pos:[70,10] 
			
			checkBox chk_alignToNormal "Align To Normal" checked:false pos:[10,30] 
			spinner spn_markerSize "Size" range:[0,100,1] default:1 pos:[135,30] width:70
			
			checkBox chk_buildIndividualBones "Build 1 Marker" tooltip:"Build one Marker averaged across the selection" pos:[10,50]
			checkBox chk_buildAsBone "Build as Bone" checked:false pos:[130,50] 
			checkBox chk_buildBonePerElem "Bone Per Elem" pos:[10,70] tooltip:"Build a bone node per element"
			checkbox chk_skinElements "Auto Skin Elem" pos:[130,70] tolltip:"Automatically skin to element bones"
			
			button btn_cancel "Cancel" width:95 pos:[10,90] 
			button btn_OK "OK" width:95 pos:[125,90] 
			
			
			--If the user entered a new name...
			on boneNameTxt entered txt do
			(
				--And the name is not the empty string,
				if txt != "" do
				(
					format ("Text: "+txt+"\n")								
					::boneNameString = txt
				)
			)	
			
			on chk_alignToNormal changed theState do 
			(
				::alignToNormal = theState
				format ("alignToNormal: "+(theState as string)+"\n")
			)

			on chk_buildBonePerElem changed state do 
			(
				format ("chk_buildBonePerElem: "+(chk_buildBonePerElem.state as string)+"\n")
				
				if chk_buildBonePerElem.state == true then 
				(
					chk_skinElements.state = true
					format "Setting auto skin to true\n"
				)
				else
				(
					chk_skinElements.state = false
					format "Setting auto skin to false\n"
				)
			)
			
			
			on btn_OK pressed do
			(
				if boneNameTxt.text != "" then
				(
					format ("boneNameTxt.text: "+(boneNameTxt.text as string)+"\n")
					format ("chk_alignToNormal.state: "+(chk_alignToNormal.state as string)+"\n")
					
					local cont = false
					
					if selection.count == 1 then
					(
						if (classof $.baseObject == Editable_Poly ) or (classof $.baseObject == Editable_Mesh ) do
						(
							if (classof $.baseObject == Editable_Poly ) then
							(
								if chk_buildBonePerElem.state == true then
								(
									cont = true 
									format "EPoly chk_buildBonePerElem set true\n"
								)
								else
								(
									if subObjectLevel == 1 then
									(
										cont = true
										format "EPoly subObject lvl 1 setting cont true\n"
									)
									else
									(
										if subObjectLevel == 4 then
										(
											cont = true
											format "Epoly subObjectLvl 4 setting cont true\n"
										)
										else
										(
											cont = false
											format "Epoly setting cont false\n"
										)
									)
								)
							)
							else
							(
								if classof thisLclObj.baseObject == Editable_Mesh then
								(
									if chk_buildBonePerElem.state == true then
									(
										cont = true
										format "EMesh chk_buildBonePerElem st true\n"
									)
									else
									(
										if subObjectLevel == 3 then
										(
											cont = true
											format "EMesh subObject lvl 3 setting cont true\n"
										)
										else
										(
											if subObjectLevel == 4 then
											(
												cont = true
												format "EMesh subObjectLvl 4 setting cont true\n"
											)			
											else
											(
												cont = false
												format "EMesh setting cont false\n"
											)
										)
									)
								)
							)
						)		
					)
					else
					(
						messagebox "Please select a mesh." title:"WARNING" beep:true
					)
										
					
					if cont == true then
					(
						destroyDialog textNameInputUI
						
						RSTA_prepDataForCreateMarkerAtFaceCentre boneNameTxt.text chk_alignToNormal.state chk_buildAsBone.state chk_buildIndividualBones.state mrSKeletonMode spn_markerSize.value chk_buildBonePerElem.state chk_skinElements.state
						
						--once this is done we can reload the ui
						
	-- 						filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_ui.ms")
					)
					else
					(
						messagebox "Please make a sub object selection and try again!"
					)
				)
				else
				(
					format ("Bone name not entered. Cannot OK.\n")
				)
			)
			
			on btn_Cancel pressed do
			(
				destroyDialog textNameInputUI
			)						
		)
			
			
		CreateDialog textNameInputUI width:230		
-- 	)
)

fn press_btn_GenOppositeMarkers =
(
	undo on "Generate Opposite"
	(
		local sela = selection as array
		
		if sela.count > 0 then
		(
			local badMarkers = #()
			for obj in sela do 
			(
				if substring obj.name 1 6 != "Marker" do 
				(
					append badMarkers obj
				)
			)
			
			if badMarkers.count == 0 then
			(
				local existingMarkers = #()
				
				for obj in sela do 
				(
					append existingMarkers obj.name

					if (findString obj.name "Muscle_MS") != undefined do 
					(
						meName = substituteString obj.name "Muscle_MS" "Muscle_ME"
						meNode = getNodeByName meName
						if meNode != undefined then
						(
							appendIfUnique existingMarkers meNode.name
						)
						else
						(
							format ("WARNING! We could not find an ME node for "+obj.name+" resultant markers will crash skeleton generation."+"\n")
							messagebox ("WARNING! We could not find an ME node for "+obj.name+" resultant markers will crash skeleton generation."+"\n") beep:true title:"WARNING!"
						)
					)		

					if (findString obj.name "Muscle_ME") != undefined do 
					(
						meName = substituteString obj.name "Muscle_ME" "Muscle_MS"
						meNode = getNodeByName meName
						if meNode != undefined then
						(
							appendIfUnique existingMarkers meNode.name
						)
						else
						(
							format ("WARNING! We could not find an MS node for "+obj.name+" resultant markers will crash skeleton generation."+"\n")
							messagebox ("WARNING! We could not find an MS node for "+obj.name+" resultant markers will crash skeleton generation."+"\n") beep:true title:"WARNING!"
						)
					)						
				)
				
				RSTA_buildMirroredMarkers existingMarkers
			)
			else
			(
				messagebox ("Please check you selection. You have none Marker objects selected.") beep:true title:"WARNING!"
				format ("We cannot duplicate the following objects:\n")
				for obj in badMarkers do 
				(
					format (obj.name+"\n")
				)
				format ("Please unselect these and try again.\n")
			)
		)
		else
		(
			messagebox ("Please select the Markers you want opposing duplicates of.") beep:true title:"WARNING!"
			format ("No markers were selected so we cannot continue.\n")
		)
	)
)

fn press_btn_DeleteMarkers = 
(
	undo on "Delete Markers"
	(	
		rootObj = RSTA_findRootObj "Marker_Dummy"
		
		if rootObj != undefined then 
		(
			RSTA_removeExistingHierarchy rootObj
			format ("Markers removed.\n")
		)
		else
		(
			format ("Could not derive Marker Root so we cannot delete automatically.\n")
			messagebox ("Could not derive Marker Root so we cannot delete automatically.") beep:true title:"Deletion Failed"
		)
	)
)

fn press_btn_HideMarkers = 
(
	undo on "Hide Markers"
	(
		for obj in objects do 
		(
			if substring obj.name 1 7 == "Marker_" do 
			(
				hide obj
			)
		)
	)
)

fn press_btn_UnHideMarkers = 
(
	undo on "Unhide Markers" 
	(
		for obj in objects do 
		(
			if substring obj.name 1 7 == "Marker_" do 
			(
				unhide obj
			)
		)
	)
)

rollout sub_markerManagementUI_Standard "Standard"
(
	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////	
			
		
	button btn_GenMarkerFromSkel "Generate Markers from Skel" width:180 height:30 tooltip:"Generate markers from an existing skeleton"

	button btn_DefaultMarkers "Create Base Markers" width:180 height:30 tooltip:"Create a base set of starter markers."		
	
	button btn_GenMarkerFromSpline "Generate Markers From Spline" width:180 height:30 tooltip:"Create Marker from the currently selected vertex or face"		

	button btn_GenMarkerFromSelection "Create Marker from SubObject" width:180 height:30 tooltip:"Create Marker from the currently selected vertex or face"		
	
	button btn_GenMuscleMarkers "Create Muscle Marker" width:180 height:30 tooltip:"Create Muscle Marker from the currently selected Marker"		

	button btn_GenOppositeMarkers "Create Opposite Markers" width:180 height:30 tooltip:"Create opposite set of markers from current selection."		
	
-- 	button btn_MirrorMarkerAttrsL "Mirror L Marker Attributes" width:180 height:30 tooltip:"Copy attributes from Left Markers to those on Right."
-- 	
-- 	button btn_MirrorMarkerAttrsR "Mirror R Marker Attributes" width:180 height:30 tooltip:"Copy attributes from Right Markers to those on Left."
	button btn_MirrorRtoL "Mirror L to R" width:85 height:30 tooltip:"Make markers on Left match those on Right" pos:[8,(btn_GenOppositeMarkers.pos[2] + 35)]

	button btn_MirrorLtoR "Mirror R to L" width:85 height:30 tooltip:"Make markers on Right match those on Left" pos:[100,(btn_GenOppositeMarkers.pos[2] + 35)]
	
	button btn_MirrorMarkerAttrsL "Mirror L Attrs" width:85 height:30 tooltip:"Copy attributes from Left Markers to those on Right." pos:[8,(btn_MirrorLtoR.pos[2] + 35)]
	
	button btn_MirrorMarkerAttrsR "Mirror R Attrs" width:85 height:30 tooltip:"Copy attributes from Right Markers to those on Left." pos:[100,(btn_MirrorLtoR.pos[2] + 35)]

	button btn_DeleteMarkers "Delete Existing Markers" width:180 height:30 tooltip:"Delete any markers in the scene"	
		
	button btn_HideMarkers "Hide Markers" width:85 height:30 tooltip:"Hide any markers in the scene" pos:[8, (btn_DeleteMarkers.pos[2] + 35)] 
		
	button btn_UnHideMarkers "Unhide Markers" width:85 height:30 tooltip:"Unhide any markers in the scene"	pos:[100, (btn_DeleteMarkers.pos[2] + 35)] 

	--//////////////////////////////////////////////////////////////////////////////
	-- 	FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////
	
	fn enableButtons enableState = 
	(
		if enableState == 1 then
		(
		)
		else
		(	
		)		
	)
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	EVENTS
	--//////////////////////////////////////////////////////////////////////////////	
	
	
	on markerManagementUI_Standard open do
	(
		format ("generateRigAsPropVal: "+(generateRigAsPropVal as string)+"\n")

	)

	on btn_GenMarkerFromSkel pressed do 
	(
-- 		mode = 
		press_btn_GenMarkerFromSkel()
	)

	on btn_DefaultMarkers pressed do 
	(
		--format ("dd_mode.selection: "+(dd_mode.selection as string)+"\n")
-- 		if chk_GenerateAsProp == false then
		if dd_mode.selection == 1 then
		(
			RSTA_BuildBaseMarkers()
		)
		else
		( --do i even need this bit?
			--format "Prepping root as prop...\n"
			if selection.count == 1 then
			(	
				format "Is GeoClass\n"
				initSel = selection as array
				
				RSTA_buildPropRoot $ true true
				select initSel
			)
			else
			(
				messagebox ("Please select ONE prop to build a rig for.\n") beep:true title:"WARNING!" 
				format ("Please select ONE prop to build a rig for.\n")
			)			
		)
	)

	on btn_GenMarkerFromSpline pressed do 
	(
		press_btn_GenMarkerFromSpline()
	)
	
	on btn_GenMarkerFromSelection pressed do 
	(
		press_btn_GenMarkerFromSelection()
	)
	
	on btn_GenMuscleMarkers pressed do 
	(
		if selection.count == 1 then
		(
			if (substring $.name 1 7) == "Marker_" then
			(
				madeMkrs = rsta_createMuscleMarkers $
				
				select madeMkrs[2]
				
				format ("Please remember to parent "+madeMkrs[2].name+"\n")
				messagebox ("Please remember to parent "+madeMkrs[2].name+"\n") beep:true title:"Linking"
			)
			else
			(
				format ($.name+" is not a Marker_ obj")
				messagebox ($.name+" is not a Marker_ obj") beep:true title:"Warning!"
			)
		)
		else
		(
			format ("Please pick ONE Marker to use as the parent for you muscle.\n")
			messagebox ("Please pick ONE Marker to use as the parent for you muscle.\n") beep:true title:"Warning!"
		)
	)
	
	on btn_GenOppositeMarkers pressed do 
	(
		press_btn_GenOppositeMarkers()

	)
	
	on btn_MirrorRtoL pressed do 
	(
		undo on
		(
			start = timeStamp()
			mrFrom = "_R_"
			mrTo = "_L_"
			
		rootObj = RSTA_findRootObj "Marker_Dummy"
			
			if classof rootObj == Point then 
			(
				selectedMarkers = #()
				if selection.count > 0 then
				(					
					selectedArray = selection as array 
					
					for obj in selectedArray do 
					(
						fnd = findstring obj.name mrFrom
						
						if fnd != undefined do 
						(
							appendIfUnique selectedMarkers obj
						)
					)
					format ("Attempting to mirror a selection of "+(selectedMarkers.count as string)+" markers.\n")
				)
				else
				(
					format ("Attempting to mirror all markers.\n")
					selectedArray = objects as array
					
					for obj in selectedArray do 
					(
						if (substring obj.name 1 7 ) == "Marker_" do 
						(
							fnd = findstring obj.name mrFrom
						
							if fnd != undefined do 
							(
								appendIfUnique selectedMarkers obj
							)
						)
					)
				)
				
				RSTA_mirrorMarker mrFrom mrTo rootObj selectedMarkers
				
				mirrorMarkerAttribute mrFrom
			)
			else
			(
				format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
				messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
			)

			end = timeStamp()
			format "Processing btnMirrorLeftToRight took % seconds\n" ((end - start) / 1000.0)			
		)		
	)
	
	on btn_MirrorLtoR pressed do 
	(
		undo on
		(
			start = timestamp()
			mrFrom = "_L_"
			mrTo = "_R_"
			
			rootObj = RSTA_findRootObj "Marker_Dummy"
			
			if classof rootObj == Point then 
			(
				selectedMarkers = #()
				if selection.count > 0 then
				(
					selectedArray = selection as array 
					
					for obj in selectedArray do 
					(
						fnd = findstring obj.name mrFrom
						
						if fnd != undefined do 
						(
							appendIfUnique selectedMarkers obj
						)
					)
					format ("Attempting to mirror a selection of "+(selectedMarkers.count as string)+" markers.\n")
				)
				else
				(
					format ("Attempting to mirror all markers.\n")
					selectedArray = objects as array
					
					for obj in selectedArray do 
					(
						if (substring obj.name 1 7 ) == "Marker_" do 
						(
							fnd = findstring obj.name mrFrom
						
							if fnd != undefined do 
							(
								appendIfUnique selectedMarkers obj
							)
						)
					)
				)
				
				RSTA_mirrorMarker mrFrom mrTo rootObj selectedMarkers
				
				mirrorMarkerAttribute mrFrom
			)
			else
			(
				format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
				messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
			)

			end = timeStamp()
			format "Processing btnMirrorLeftToRight took % seconds\n" ((end - start) / 1000.0)			
		)		
	)
	
	on btn_MirrorMarkerAttrsL pressed do 
	(
		mirrorMarkerAttribute "L"
	)

	on btn_MirrorMarkerAttrsR pressed do 
	(
		mirrorMarkerAttribute "R"
	)
	
	on btn_DeleteMarkers pressed do 
	(
		press_btn_DeleteMarkers()

	)	
	
	on chk_PreserveSkinning changed theState do 
	(
		if chk_PreserveSkinning.state == false then
		(
			preserveSkin = false
			format ("preserveSkin = "+(preserveSkin as string)+"\n")
		)
		else
		(
			preserveSkin = true
			format ("preserveSkin = "+(preserveSkin as string)+"\n")
		)
	)	
	
	on btn_HideMarkers pressed do 
	(
		press_btn_HideMarkers()
	)

	on btn_UnHideMarkers pressed do 
	(
		press_btn_UnHideMarkers()
	)
)

rollout sub_markerManagementUI_Props "Props"
(
	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////	
	
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	CONTROLS
	--//////////////////////////////////////////////////////////////////////////////	
				
	button btn_GenMarkerFromSkel "Generate Markers from Skel" width:180 height:30 tooltip:"Generate markers from an existing skeleton"
	
	button btn_BuildPropRoot "Build Prop Root" width:180 height:30 tooltip:"Build Prop Root Markers at object." 

	button btn_AddNewMarker "Add New Marker" width:180 height:30 tooltip:"Add new marker as child of Main bone." --pos:[btn_BuildMarkersFromVerts.pos[1],(btn_BuildMarkersFromVerts.pos[2] + 35)]

	button btn_GenMarkerFromSpline "Generate Markers From Spline" width:180 height:30 tooltip:"Create Marker from the currently selected vertex or face"		

	button btn_GenMarkerFromSelection "Create Marker from SubObject" width:180 height:30 tooltip:"Create Marker from the currently selected vertex or face"		

	button btn_GenOppositeMarkers "Create Opposite Markers" width:180 height:30 tooltip:"Create opposite set of markers from current selection."		
	
-- 	button btn_MirrorMarkerAttrsL "Mirror L Marker Attributes" width:180 height:30 tooltip:"Copy attributes from Left Markers to those on Right."
-- 	
-- 	button btn_MirrorMarkerAttrsR "Mirror R Marker Attributes" width:180 height:30 tooltip:"Copy attributes from Right Markers to those on Left."
	
	button btn_MirrorRtoL "Mirror L to R" width:85 height:30 tooltip:"Make markers on Left match those on Right" pos:[8,(btn_GenOppositeMarkers.pos[2] + 35)]

	button btn_MirrorLtoR "Mirror R to L" width:85 height:30 tooltip:"Make markers on Right match those on Left" pos:[100,(btn_GenOppositeMarkers.pos[2] + 35)]

	button btn_MirrorMarkerAttrsL "Mirror L Attrs" width:85 height:30 tooltip:"Copy attributes from Left Markers to those on Right." pos:[8,(btn_MirrorLtoR.pos[2] + 35)]
	
	button btn_MirrorMarkerAttrsR "Mirror R Attrs" width:85 height:30 tooltip:"Copy attributes from Right Markers to those on Left." pos:[100,(btn_MirrorLtoR.pos[2] + 35)]
	
	button btn_DeleteMarkers "Delete Existing Markers" width:180 height:30 tooltip:"Delete any markers in the scene"	
		
	button btn_HideMarkers "Hide Markers" width:85 height:30 tooltip:"Hide any markers in the scene" pos:[8, (btn_DeleteMarkers.pos[2] + 35)] 
		
	button btn_UnHideMarkers "Unhide Markers" width:85 height:30 tooltip:"Unhide any markers in the scene"	pos:[100, (btn_DeleteMarkers.pos[2] + 35)] 

	--//////////////////////////////////////////////////////////////////////////////
	-- 	FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////
	
	fn enableButtons enableState = 
	(
		if enableState == 1 then
		(
	
		)
		else
		(
			
		)		
	)
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	EVENTS
	--//////////////////////////////////////////////////////////////////////////////	
	
	
	on markerManagementUI_Standard open do
	(
		
	)

	on btn_GenMarkerFromSkel pressed do 
	(
		press_btn_GenMarkerFromSkel()
	)

	on btn_BuildPropRoot pressed do 
	(
		undoText = (btn_BuildPropRoot.text as string)
		undo undoText on
		(
			if selection.count == 1 then
			(	
				if (superclassof $) == GeometryClass then
				(
					format "Is GeoClass\n"
					initSel = $
										
					if initSel.Position.controller.X_Position == 0.0 then
					(
						RSTA_buildPropRoot $ true true
						select initSel
					)
					else
					(
						format ("Please ensure the X Position of "+initSel.name+" is zeroed in WORLD space."+"\n"+"It is currently "+(initSel.Position.controller.X_Position as string)+"\n")
						messagebox ("Please ensure the X Position of "+initSel.name+" is zeroed in WORLD space."+"\n"+"It is currently "+(initSel.Position.controller.X_Position as string)) beep:true title:"WARNING!"
					)
				)
				else
				(
					messagebox ("Please select prop GEOMETRY to build a rig for.\n") beep:true title:"WARNING!" 
					format ("Please select prop GEOMETRY to build a rig for.\n")					
				)
			)
			else
			(
				messagebox ("Please select ONE prop to build a rig for.\n") beep:true title:"WARNING!" 
				format ("Please select ONE prop to build a rig for.\n")
			)
		)
	)

	on btn_AddNewMarker pressed do
	(
		undoText = (btn_AddNewMarker.text as string)
		undo undoText on 
		(
			if selection.count == 1 then
			(	
				obj = selection[1]		

	-- 			mainNode = getNodeByName ("Marker_"+"P_"+obj.name+"_S_Main")
				mainName = ("Marker_"+"Main_"+obj.name+"_P_S")
				mainNode = getNodeByName mainName
				
				if mainNode != undefined then
				(
					markerName = ("Marker_SKEL_"+obj.name+"_P_S") 
					markerName = RSTA_incrementObjectName markerName
					marker = RSTA_buildMarkerObj markerName mainNode.position
					RSTA_buildMarkerAttributes marker
					marker.parent = mainNode
					
					marker.modifiers[#MrSkelAttrs].AlignWithMarker = false
					marker.modifiers[#MrSkelAttrs].CreateAsPoint = true
				)
				else
				(
					format ("Cannot generate marker as we could not find a Main bone named: "+("P_"+obj.name+"_S_Main")+"\n")
					messagebox ("Cannot generate marker as we could not find a Main bone named: "+("P_"+obj.name+"_S_Main")+"\n") beep:true title:"WARNING!"
				)
				
				select obj
			)
			else
			(
				messagebox ("Please select ONE prop to build a rig for.\n") beep:true title:"WARNING!" 
				format ("Please select ONE prop to build a rig for.\n")
			)		
		)
	)	
	
	on btn_GenMarkerFromSpline pressed do 
	(
		btn_GenMarkerFromSpline()
	)
	
	on btn_GenMarkerFromSelection pressed do 
	(
		press_btn_GenMarkerFromSelection()		
	)
	
	on btn_GenOppositeMarkers pressed do 
	(
		press_btn_GenOppositeMarkers()
	)
		
	on btn_MirrorRtoL pressed do 
	(
		undo on
		(
			start = timeStamp()
			mrFrom = "_R_"
			mrTo = "_L_"
			
			rootObj = RSTA_findRootObj "Marker_Dummy"
			
			if classof rootObj == Point then 
			(
				selectedMarkers = #()
				if selection.count > 0 then
				(
					format ("Attempting to mirror a selection of markers.\n")
					selectedArray = selection as array 
					
					for obj in selectedArray do 
					(
						fnd = findstring obj.name mrFrom
						
						if fnd != undefined do 
						(
							appendIfUnique selectedMarkers obj
						)
					)
				)
				else
				(
					format ("Attempting to mirror all markers.\n")
					selectedArray = objects as array
					
					for obj in selectedArray do 
					(
						if (substring obj.name 1 7 ) == "Marker_" do 
						(
							fnd = findstring obj.name mrFrom
						
							if fnd != undefined do 
							(
								appendIfUnique selectedMarkers obj
							)
						)
					)
				)
				
				RSTA_mirrorMarker mrFrom mrTo rootObj selectedMarkers
				
				mirrorMarkerAttribute mrFrom
			)
			else
			(
				format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
				messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
			)

			end = timeStamp()
			format "Processing btnMirrorLeftToRight took % seconds\n" ((end - start) / 1000.0)			
		)		
	)
	
	on btn_MirrorLtoR pressed do 
	(
		undo on
		(
			start = timestamp()
			mrFrom = "_L_"
			mrTo = "_R_"
			
			rootObj = RSTA_findRootObj "Marker_Dummy"
			
			if classof rootObj == Point then 
			(
				selectedMarkers = #()
				if selection.count > 0 then
				(
					format ("Attempting to mirror a selection of markers.\n")
					selectedArray = selection as array 
					
					for obj in selectedArray do 
					(
						fnd = findstring obj.name mrFrom
						
						if fnd != undefined do 
						(
							appendIfUnique selectedMarkers obj
						)
					)
				)
				else
				(
					format ("Attempting to mirror all markers.\n")
					selectedArray = objects as array
					
					for obj in selectedArray do 
					(
						if (substring obj.name 1 7 ) == "Marker_" do 
						(
							fnd = findstring obj.name mrFrom
						
							if fnd != undefined do 
							(
								appendIfUnique selectedMarkers obj
							)
						)
					)
				)
				
				RSTA_mirrorMarker mrFrom mrTo rootObj selectedMarkers
				
				mirrorMarkerAttribute mrFrom
			)
			else
			(
				format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
				messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
			)

			end = timeStamp()
			format "Processing btnMirrorLeftToRight took % seconds\n" ((end - start) / 1000.0)			
		)		
	)	
	
	on btn_MirrorMarkerAttrsL pressed do 
	(
		mirrorMarkerAttribute "L"
	)

	on btn_MirrorMarkerAttrsR pressed do 
	(
		mirrorMarkerAttribute "R"
	)
	
	on btn_DeleteMarkers pressed do 
	(
		press_btn_DeleteMarkers()
	)	
	
	on btn_HideMarkers pressed do 
	(
		press_btn_HideMarkers()
	)

	on btn_UnHideMarkers pressed do 
	(
		press_btn_UnHideMarkers()
	)		
)

rollout markerManagementUI_Header "Marker"
(
	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////	
	
	local imagePath = (theWildWest+"script/3dsMax/Characters/Rigging/mrSkeleton_v2/images/")
	local seppBtn_Img = #(
		(imagePath+"seppBtn_Img.bmp")
		)
		
	local rolloutArray = #(
		::sub_markerManagementUI_Standard,
		::sub_markerManagementUI_Props
		)
		
	local markerSubRolls = #(::subRollMarkerCheckboxes, ::subRollMarkerRepair)
		
	--//////////////////////////////////////////////////////////////////////////////
	-- 	CONTROLS
	--//////////////////////////////////////////////////////////////////////////////	
		
	label lbl_Type "Type:" pos:[16,8]
	dropdownlist dd_mode items:#("Standard", "Props") width:120 pos:[60,5]
		
	button btn_LoadMarkerPreset "Load Preset" width:85 height:30 tooltip:"Load a predefined set of markers" pos:[8,(dd_mode.pos[2] + 35)]
	button btn_SaveMarkerPreset "Save Preset" width:85 height:30 tooltip:"Save a predefined set of markers"	pos:[100,(dd_mode.pos[2] + 35)]

	button btn_Sepp1 "" width:190 height:6 images:#(seppBtn_Img[1], undefined, 1, 1, 2, 1, 1, false)	
	
	button btn_LoadMarkerSubset "Load Subset" width:85 height:30 tooltip:"Load a subset of markers" pos:[8,(btn_Sepp1.pos[2] + 10)]
	button btn_SaveMarkerSubset "Save Subset" width:85 height:30 tooltip:"Save a subset of markers" pos:[100,(btn_Sepp1.pos[2] + 10)]
	
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	SUB ROLLOUT SHIT
	--//////////////////////////////////////////////////////////////////////////////
		
	subRollout thisSubRollout width:(mrSKeleton2_UI.width - 2) height:800 offset:[-18, 0]--pos:[-1, dnTabs.pos.y + 50]

		
	--//////////////////////////////////////////////////////////////////////////////
	-- 	FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////
	
	fn SetRollout index = 
	(
		--if index > tabRollouts.count do messageBox "invalid tab"
		
		for roll in thisSubRollout.rollouts do
		(
			removeRollout roll
		)

		AddSubRollout thisSubRollout rolloutArray[index] rolledup:false border:true
		
		AddSubRollout thisSubRollout markerSubRolls[1] rolledup:true border:false
		AddSubRollout thisSubRollout markerSubRolls[2] rolledup:true border:false				
	)	
	
	fn enableButtons enableState = 
	(
		if enableState == 1 then
		(
		)
		else
		(	
		)		
	)
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	EVENTS
	--//////////////////////////////////////////////////////////////////////////////	
	
	
	on markerManagementUI_Header open do
	(
		format ("generateRigAsPropVal: "+(generateRigAsPropVal as string)+"\n")
				
		if mrSKeletonMode != undefined then
		(
			format ("Attempting to set dropdown type to "+(mrSKeletonMode as string)+" as mr skeleton has been run previously this session."+"\n")
			dd_mode.selection = mrSKeletonMode
			
			enableButtons mrSKeletonMode
			
			if mrSkeletonMode == 1 then
			(
				generateRigAsPropVal = false
				format ("mrSkeletonMode set to "+"Standard"+" as mr skeleton has been run previously this session."+"\n")
				
				SetRollout 1
			)
			else
			(
				generateRigAsPropVal = true
				format ("mrSkeletonMode set to "+"Props"+" as mr skeleton has been run previously this session."+"\n")
				SetRollout 2
			)
		)
		else
		(
			if generateRigAsPropVal != true then
			(
				dd_mode.selection = 1
				
				global mrSKeletonMode = 1
				
				enableButtons mrSKeletonMode
				
				format ("mrSkeletonMode set to "+"Standard"+"\n")
				
				enableButtons 1
				SetRollout 1
			)
			else
			(
	-- 			generateRigAsPropVal = chk_GenerateAsProp.checked
				dd_mode.selection = 2
				
				global mrSKeletonMode = 2
				
				enableButtons 2
				enableButtons mrSKeletonMode
				format ("mrSkeletonMode set to "+"Props"+"\n")
				--messagebox"Balls"
				SetRollout 2
			)
		)
	)

	on dd_mode selected mode do
	(
		format "You selected '%'!\n" dd_mode.items[mode]
		
		if mode == 1 then
		(
			enableButtons mode
			generateRigAsPropVal = false
			
			global mrSKeletonMode = 1
			format ("mrSKeletonMode set to "+(mrSKeletonMode as string)+"\n")
		)
		else
		(
			enableButtons mode
			generateRigAsPropVal = true
			
			global mrSKeletonMode = 2
			format ("mrSKeletonMode set to "+(mrSKeletonMode as string)+"\n")
			
			if mrSkeletonMode == 1 then
			(
				AddSubRollout thisSubRollout markerSubRolls[1] rolledup:true border:false
				AddSubRollout thisSubRollout markerSubRolls[2] rolledup:true border:false		
			)
		)
		
		SetRollout mode
	)

	on chk_GenerateAsProp changed state do
	(
		generateRigAsPropVal = chk_GenerateAsProp.state
		format ("generateRigAsPropVal: "+(generateRigAsPropVal as string)+"\n")
	)

	on btn_LoadMarkerPreset pressed do 
	(
		markerFileName = getOpenFileName filename:markerPresetPath caption:"mkr File" types:"Marker Data (*.mkr)|*.mkr|All Files (*.*)|*.*|"
		
		if markerFileName != undefined then
		(		
			--format ("After filein count "+(masterMarkerArray.count as string)+"\n")
			RSTA_buildMarkerFromMarkerFile markerFileName false
			
			format ("Markers loaded.\n")
		)
		else
		(
			format ("Cannot Load as no valid file name was picked."+"\n")
			messagebox ("Cannot Load as no valid file name was picked."+"\n") beep:true
		)
	)

	on btn_SaveMarkerPreset pressed do 
	(
		--format ("Save Marker preset saving not yet integrated"+"\n")
		
-- 		rootObj = getNodeByName "Marker_Dummy01"
		rootObj = RSTA_findRootObj "Marker_Dummy"
		
		if rootObj != undefined then 
		(
			local markerArray = #() --array of all chidlren of root Obj
			
			append markerArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren		
			
			markerArray = RSTA_getAllChildren rootObj arr:markerArray#()

			markerFileName = getSaveFileName caption:"mkr File" types:"Marker Data (*.mkr)|*.mkr|All Files (*.*)|*.*|"
			
			format ("markerArray.count:"+(markerArray.count as string)+"\n")
			
			if markerFileName != undefined then
			(
				format ("markerFileName: "+(markerFileName  as string)+"\n")
				RSTA_saveMarkerFile rootObj markerFileName markerArray
			)
			else
			(
				messagebox ("WARNING! Save name was undefined.") beep:true
			)			
		)
		else
		(
			messagebox ("WARNING! Couldn't find Marker_Dummy01 so we cannot continue.") beep:true
		)
	)
	
	on btn_LoadMarkerSubset	pressed do 
	(
		/*
		MARKER SUBSET FILES WILL TAKE A USER SLEECTION OF MARKERS THEN SAVE ALL OF THE NODES FROM MTHAT
		*/
		markerFileName = getOpenFileName filename:markerPresetPath caption:"mkr subset File" types:"Marker Data (*.mkrSub)|*.mkrSub|All Files (*.*)|*.*|"
		
		if markerFileName != undefined then
		(		
			--format ("After filein count "+(masterMarkerArray.count as string)+"\n")
			RSTA_buildMarkerFromMarkerFile markerFileName true
			
			format ("Markers loaded.\n")
		)
		else
		(
			format ("Cannot Load as no valid file name was picked."+"\n")
			messagebox ("Cannot Load as no valid file name was picked."+"\n") beep:true
		)		
	)
	
	on btn_SaveMarkerSubset pressed do
	(		
		if selection.count > 0 then
		(
			local sela= selection as array
			
			rootObj = RSTA_findRootObj "Marker_Dummy"
			
			markerFileName = getSaveFileName caption:"mkr subset File" types:"Marker Data (*.mkrSub)|*.mkrSub|All Files (*.*)|*.*|"
						
			if markerFileName != undefined then
			(
				format ("markerFileName: "+(markerFileName  as string)+"\n")
				rsta_saveMarkerSubset sela rootObj markerFileName
			)
			else
			(
				messagebox ("WARNING! Save name was undefined.") beep:true
			)						
		)
		else
		(
			format "Please select markers to save!\n"
			messagebox ("Please select the markers to save!\n")
		)
	)
	
)

rollout skelGenerationUI "Skeleton"
(
	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////	

-- 	seppBtn_Img = (bitmap 2 2 color:[186,186,186])
	
	local imagePath = (theWildWest+"script/3dsMax/Characters/Rigging/mrSkeleton_v2/images/")
	local seppBtn_Img = #(
		(imagePath+"seppBtn_Img.bmp")
		)
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	CONTROLS
	--//////////////////////////////////////////////////////////////////////////////	
	
	button btn_GenSkelFromMarker "Generate Skel from Markers" width:180 height:30 tooltip:"generate a skeleton from markers"
	
	button btn_GenPresetSkel "Generate Skel from Preset" width:180 height:30 tooltip:"Generate a preset Skeleton and Expressions"	
		
	button btn_GenSkelFromSkelFile "Generate Skel from Skel file" width:180 height:30 tooltip:"Generate a preset Skeleton and Expressions"	

	button btn_Sepp2 "" width:190 height:6 images:#(seppBtn_Img[1], undefined, 1, 1, 2, 1, 1, false)
	
	button btn_GenSelectedMuscle "Generate Muscle Bone" width:180 height:30 tooltip:"Generate Muscle for the currently selected muscle start marker"
		
	button btn_GenIKNodes "Create IK nodes" width:180 height:30 tooltip:"Create IK nodes"
	
	button btn_SaveBindPose "Save Bind Pose" width:180 height:30 tooltip:"Save bind pose file"	
	
	button btn_SaveSkelFile "Save Skel File" width:180 height:30 tooltip:"Save FAT Skel data."	

	button btn_ExtractSkelFile "Extract Skel File" width:180 height:30 tooltip:"Extract Skel file from exported zip."	
	
	button btn_SaveSpecFile "Save Spec File" width:180 height:30 tooltip:"Save Spec File."	
	
	button btn_GenNinetyRot "Add 90 degree anim" width:180 height:30 tooltip:"Apply test animation."
	
	button btn_DeleteSkeleton "Delete Existing Skeleton" width:180 height:30 tooltip:"Delete any skeletons in the scene"
	
	button btn_debugSkel "Debug Window" width:180 height:30 tooltip:"Activate Bone Debug Window"
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////

	
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	EVENTS
	--//////////////////////////////////////////////////////////////////////////////	
	
	on skelGenerationUI open do
	(
-- 		skelGen.UIHandle = skelGenerationUI

	)
		
	on btn_GenSkelFromMarker pressed do 
	(
		format ("generateRigAsPropVal: "+(generateRigAsPropVal as string)+"\n")
		if generateRigAsPropVal == false then
		(		
			--we're not a prop rig
			undoText = "Generate Skel form Markers:Standard"
			undo undoText on 
			(
				start = timestamp()
				--clearListener()
-- 				rootObj = getNodeByName "Marker_Dummy01"
				rootObj = RSTA_findRootObj "Marker_Dummy"
				
				if rootObj != undefined then
				(
					if classof rootObj == Point then 
					(
						RSTA_generateSkelFromMarkers rootObj
						
						--now we will ask if user wants to generate a bindpose file...
						
						addBindPoseFile  = queryBox "Would you like to generate a bind pose file?" title:"Bind Pose" beep:true
						
						if addBindPoseFile == true do
						(
							rootObj = RSTA_findRootObj "Dummy"
							if rootObj.name == "Dummy01" then
							(
-- 								local boneArray = #() --array of all chidlren of root Obj
-- 								
-- 								append boneArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren		
								
-- 								boneArray = RSTA_getAllChildren rootObj arr:boneArray#()
								
								RSTA_recordBindPose rootObj
								
							)						
						)						
					)
					else
					(
						format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
						messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
					)

					end = timeStamp()
					format "Processing btn_GenSkelFromMarker took % seconds\n" ((end - start) / 1000.0)		
				)
				else
				(
					format ("Could not find "+"Marker_Dummy01"+". Aborting."+"\n")
					messagebox ("Could not find "+"Marker_Dummy01"+". Aborting."+"\n")
				)
			)
		)
		else
		(
			--we're a prop rig
			undoText = "Generate Skel form Markers:Props"
			undo undoText on 
			(
				if selection.count == 1 then
				(	
					if (substring $.name 1 12) == "Marker_Dummy" then
					(
						obj = selection[1]					

						start = timestamp()

	-- 					rootObj = getNodeByName ("Marker_"+"P_"+obj.name+"_S_Dummy")
-- 						rootObj = RSTA_findRootObj "Marker_Dummy"
						
						rootObj = $

						isValidArray = true
						markerArray = #()
						append markerArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren		
		
						markerArray = RSTA_getAllChildren rootObj arr:markerArray#()
						
						local moverMarker = rootObj.children[1]
						local markerRoot = moverMarker.children[1]
						local markerMain = markerRoot.children[1]						
						
						if markerArray.count > 4 do 
						(		
							
							mainNodeChildren = #()
							mainNodeChildren = RSTA_getAllChildren markerMain arr:mainNodeChildren#()
							
							shouldBe = markerArray.count - 4
							if mainNodeChildren.count != shouldBe do 
							(
								isValidArray = false
							)
						)
							

						if isValidArray == true then
						(
							rigData = rsta_buildPropRoot_v2 rootObj
							
	-- 	local builtBones = #(rootObj, mainObj)
	-- 	local builtHelpers = #(dummyObj, moverObj)						
							
							mainObj = undefined
	-- 						dummyObj = getNodeByName (substring rootObj.name 8 -1)
							dummyObj = rigData[2][1]
							if dummyObj != undefined then 
							(
								format ("Found "+dummyObj.name+"\n")
								dummyObj.position = rootObj.position
								
								moverMarker = rootObj.children[1]
								if moverMarker != undefined then
								(	format ("Found "+moverMarker.name+"\n")						
									moverObj = dummyObj.children[1]
									if moverObj != undefined then
									(	format ("Found "+moverObj.name+"\n")
										moverObj.position = moverMarker.position
										markerRoot = moverMarker.children[1]
										if markerRoot != undefined then
										(	format ("Found "+markerRoot.name+"\n")
											objRoot = moverObj.children[1]
											if objRoot != undefined then
											(	format ("Found "+objRoot.name+"\n")			
												objRoot.position = markerRoot.position
																		
												markerMain = markerRoot.children[1]
												if markerMain != undefined then
												(	format ("Found "+markerMain.name+"\n")					
													mainObj = objRoot.children[1]
													if mainObj != undefined then
													(	format ("Found "+mainObj.name+"\n")
														mainObj.position = markerMain.position
													)
													else
													(
														format ("Couldnt find Main node as child of "+objRoot.name+"\n")
														break()
													)
												)
												else
												(
													format ("Couldnt find Main node as child of "+markerRoot.name+"\n")
												)
											)
											else
											(
												format ("Couldn't find Root node as child of "+moverObj.name+"\n")
											)
										)
										else
										(
											format ("Couldn't find Root node as child of "+markerRoot.name+"\n")
										)
									)
									else
									(
										format ("Couldn't find mover node as child of "+dummyObj.name+"\n")
									)
								)
								else
								(
									format ("Couldn't find mover node as child of "+rootObj.name+"\n")
								)
							)
							else
							(
								format ("Couldn't find Dummy obj "+(substring rootObj.name 8 -1)+"\n")
							)
							
							format ("\n\n\n\ndummyObj: "+(dummyObj as string)+"\n")
							format ("moverMarker: "+(moverMarker as string)+"\n")
							format ("moverObj: "+(moverObj as string)+"\n")
							format ("markerRoot: "+(markerRoot as string)+"\n")
							format ("objRoot: "+(objRoot as string)+"\n")
							format ("markerMain: "+(markerMain as string)+"\n")
							format ("mainObj: "+(mainObj as string)+"\n\n\n====================================\n")

							
							isValidArray = true
							
							format ("rootObj:"+(rootObj as string)+"\n")
							
							if classof rootObj == Point then 
							(
		-- 						RSTA_generateSkelFromMarkers rootObj
								--now we need to ensure these markers dont get straightened
								local markerArray = #()
								
								append markerArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren		
				
								markerArray = RSTA_getAllChildren rootObj arr:markerArray#()
								
-- 								if markerArray.count > 4 do 
-- 								(
-- 									mainNodeChildren = #()
-- 									mainNodeChildren= RSTA_getAllChildren rootObj arr:mainNodeChildren#()
-- 									
-- 									shouldBe = markerArray.count - 4
-- 									if mainNodeChildren.count != shouldBe do 
-- 									(
-- 										isValidArray = false
-- 									)
-- 								)
								
-- 								if isValidArray == true then
-- 								(
									for obj in markerArray do 
									(
										if classof obj.modifiers[1] == EmptyModifier do 
										(
		-- 									obj.modifiers[#MrSkelAttrs].Custom_Attributes.DontStraighten = true
											obj.modifiers[1].Custom_Attributes.DontStraighten = true
										)
									)
									format ("Firing RSTA_generateSkelFromMarkers off "+markerMain.name+"\n")
									RSTA_generateSkelFromMarkers markerMain
-- 								)
-- 								else
-- 								(
-- 									msgStr = ("WARNING! You have nodes linked to either "+dummyObj.name+", "+moverMarker.name+" or "+markerRoot.name+". These should be linked under "+markerMain.name+"\n")
-- 									format msgStr
-- 									messagebox msgStr beep:true title:"WARNING!"
-- 								)
							)
							else
							(
								format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
								messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
							)

							end = timeStamp()
							format "Processing btn_GenSkelFromMarker took % seconds\n" ((end - start) / 1000.0)			
						)
						else
						(
							msgStr = ("WARNING! You have nodes linked to either "+rootObj.name+", "+moverMarker.name+" or "+markerRoot.name+".\nThese should be linked under "+markerMain.name+"\n")
							format msgStr
							messagebox msgStr beep:true title:"WARNING!"							
						)
					)
					else
					(
						format ("Please pick your Marker_Dummy object and try again.\n")
						messagebox ("Please pick your Marker_Dummy object and try again.\n") beep:true title:"WARNING!"
					)
				)
				else
				(
					messagebox ("Please select ONE prop Dummy a rig for.\n") beep:true title:"WARNING!" 
					format ("Please select ONE prop Dummy to build a rig for.\n")				
				)
			)								
		)
	)
	
	on btn_GenPresetSkel pressed do 
	(
		format ("Preset skeleton functionality not yet implemented."+"\n")
	)	
	
	on btn_GenSkelFromSkelFile pressed do 
	(
		fatXmlFile = getOpenFileName caption:"SKEL File" types:"SKEL File (*.SKEL)|*.skel|All Files (*.*)|*.*|"
		
		if fatXmlFile != undefined do 
		(
			format (fatXmlFile +"\n")
			local fatSkelData = RSTA_parseFatSkeletonXML fatXmlFile 
			
			--now we have this data we can now construct the bones and parent them
			
			--format "Remember to turn back on RSTA_buildRigViaFatArray in mrSkeleton2_ui.ms\n"
			RSTA_buildRigViaFatArray fatSkelData
		)
	)
	
	on btn_GenSelectedMuscle pressed do 
	(
		if selection.count == 1 then
		(
			if (substring $.name 1 15) == "Marker_Muscle_M" then
			(
				markerStart = undefined
				markerEnd = undefined
				if (substring $.name 1 16) == "Marker_Muscle_MS" then
				(
					markerStart = $
					markerEndName = substituteString markerStart.name "Muscle_MS" "Muscle_ME"
					markerEnd = getNodeByName markerEndName					
				)
				if (substring $.name 1 16) == "Marker_Muscle_ME" then
				(
					markerEnd = $
					
					markerStartName = substituteString markerEnd.name "Muscle_ME" "Muscle_MS"
					markerStart = getNodeByName markerStartName
				)
							
				muscleData  = #(markerStart, markerEnd)
								
				rsta_buildMuscleSystem muscleData
			)
			else
			(
				messagebox ($.name+" not a valid muscle start node. It must begin with "+"Marker_Muscle_M") beep:true
			)
		)
		else
		(
			messagebox ("Please select only ONE muscle marker.") beep:true
		)
	)
	
	on btn_GenIKNodes pressed do 
	(
		--format ("Create IK Nodes fucntionality not yet added."+"\n")
		RSTA_addPhNodes()
	)
	
	on btn_GenBoneFromSelection pressed do 
	(
		boneNameString = undefined
		alignToNormal = false 
		if ((textNameInputUI != undefined) and (textNameInputUI.isDisplayed)) do
			(destroyDialog textNameInputUI)

		-------------------------------------------------------------------------------------------------------------------------	

		rollout textNameInputUI "Enter Bone Name" 
		(
			label lbl "Bone Name:" --pos:[10,10]
			edittext boneNameTxt "" fieldWidth:150 labelOnTop:true --pos:[70,10] 
			checkBox chk_buildIndividualBones "Build 1 bone" tooltip:"Build one bone averaged across the selection"
			checkBox chk_alignToNormal "Align To Normal" checked:false --pos:[10,30] 
			checkBox chk_buildAsBone "Build as Bone" checked:false --pos:[125,30] 
			
			button btn_cancel "Cancel" width:95 --pos:[10,50] 
			button btn_OK "OK" width:95 --pos:[125,50] 
			
			
			--If the user entered a new name...
			on boneNameTxt entered txt do
			(
				--And the name is not the empty string,
				if txt != "" do
				(
					format ("Text: "+txt+"\n")								
					::boneNameString = txt
				)
			)	
			
			on chk_alignToNormal changed theState do 
			(
				::alignToNormal = theState
				format ("alignToNormal: "+(theState as string)+"\n")
			)

			on btn_OK pressed do
			(
				if boneNameTxt.text != "" then
				(
					destroyDialog textNameInputUI
					
					format ("boneNameTxt.text: "+(boneNameTxt.text as string)+"\n")
					format ("chk_alignToNormal.state: "+(chk_alignToNormal.state as string)+"\n")
					
					RSTA_prepDataForCreateBoneAtFaceCentre boneNameTxt.text chk_alignToNormal.state chk_buildAsBone.state chk_buildIndividualBones.state
				)
				else
				(
					format ("Bone name not entered. Cannot OK.\n")
				)
			)
			
			on btn_Cancel pressed do
			(
				destroyDialog textNameInputUI
			)						
		)
			
			
		CreateDialog textNameInputUI width:230		
	)
		
	on btn_SaveBindPose pressed do 
	(
		rootObj = selection
		
		if selection.count == 1 then
		(
-- 			rootObj = selection[1]
			
			rootObj = RSTA_findRootObj "Dummy"
			if rootObj.name == "Dummy01" then
			(
-- 				local boneArray = #() --array of all chidlren of root Obj
-- 				
-- 				append boneArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren		
				
-- 				boneArray = RSTA_getAllChildren rootObj arr:boneArray#()
				
-- 				RSTA_recordBindPose boneArray
				RSTA_recordBindPose rootObj
			)
			else
			(
				messagebox ("Please select the Dummy01 for the character you want to save.") beep:true
			)
		)
		else
		(
			messagebox ("Please select the Dummy01 for the character you want to save.") beep:true
		)
	)
	
	on btn_SaveSkelFile pressed do 
	(
		xmlFileName = getSaveFileName caption:"Skel File" types:"Skel File (*.Skel)|*.skel|All Files (*.*)|*.*|"

		
		if xmlFileName != undefined do 
		(
			aliasFileName = (xmlFileName+".fatAlias")
			fatPropFileName = (xmlFileName+".fatProperty")
			
-- 			rootObj = getNodeByName "Dummy01"
			rootObj = RSTA_findRootObj "Dummy"
			skelRootObj = getNodeByName "SKEL_Root" --should we do this by getting child of mover instead?
			local boneObjectArray = #()
			
			append boneObjectArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren		
			
			boneObjectArray = RSTA_getAllChildren rootObj arr:boneObjectArray#()


			
-- 			mjr_RSTA_exportRigToFatXML boneObjectArray xmlFileName --used by mjr style
				
			structArray = RSTA_populateFatDataStruct boneObjectArray --used with wilsons tool
				
-- 			RSTA_exportRigToFatXML boneObjectArray xmlFileName structArray skelFileArray --used with wilsons tool
				
			RSTA_exportRigToFatXML skelRootObj xmlFileName structArray 1 --used with wilsons tool
								
-- 			RSTA_exportRigToFatXML boneObjectArray aliasFileName structArray aliasFileArray --used with wilsons tool
				
			RSTA_exportRigToFatXML skelRootObj aliasFileName structArray 2 --used with wilsons tool
				
			RSTA_exportRigToFatXML boneObjectArray fatPropFileName structArray 3--used with wilsons tool
		)
	)
	
	on btn_ExtractSkelFile pressed do 
	(
		RSTA_extractSkelFileFromZip()
	)
	
	on btn_SaveSpecFile pressed do 
	(
		RSTA_genSpecFile()
	)
	
	on btn_GenNinetyRot pressed do 
	(
		RSTA_ninetyRotAnim()
-- 		filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/generateNinetyDegreeRotations.ms")
	)
	
-- 	on btn_DeleteMarkers pressed do 
-- 	(
-- 		rootObjName = "Marker_Dummy01"
-- 		rootObj = getNodeByName rootObjName
-- 		RSTA_removeExistingHierarchy rootObj
-- 	)

	on btn_DeleteSkeleton pressed do 
	(
		rootObjName = "Dummy01"
		rootObj = getNodeByName rootObjName
		if rootObj != undefined do
		(
			RSTA_removeExistingHierarchy rootObj
		)
	)	
	
	on btn_debugSkel pressed do
	(
-- 		callbacks.addScript #selectionSetChanged "boneDebugPositionCallbackAdd mrSkeleton2_UI" id:#RSTA_BoneDebugTextPos
		
		
		pos = getDialogPos mrSkeleton2_UI
		pos = [(pos[1]+mrSkeleton2_UI.width+15),pos[2]]
		widthHeight = [260,mrSkeleton2_UI.height]
		boneDebugTextBoxRollout_UI = RSTA_generateBoneDebugWindow pos widthHeight
		
-- 		boneDebugPositionCallbackAdd mrSkeleton2_UI
-- 		boneDebugPositioner masterUi childUi
	)
)

rollout skelEditUI "Edit Mode" 
(
	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////	

	imgTag roll_BackGround width:(skelEditUI.width - 1) height:(skelEditUI.height - 1) bitmap:(bitmap 2 2 color:[186,186,186]) enabled:off pos:[0,0] --used for background colouring
	local stretchMode = false
	local preserveSkin = false

	local imagePath = (theWildWest+"script/3dsMax/Characters/Rigging/mrSkeleton_v2/images/")
	local stretchButtons = #(
		(imagePath+"stretchyModeOff.bmp"),
		(imagePath+"stretchyModeOn.bmp")
		)
		
	local stretchButtonImg = stretchButtons[1]

	local seppBtn_Img = #(
		(imagePath+"seppBtn_Img.bmp")
		)		
	--//////////////////////////////////////////////////////////////////////////////
	-- 	CONTROLS
	--//////////////////////////////////////////////////////////////////////////////
	
	checkBox chk_PreserveSkinning "Preserve Skinning" pos:[8,4] checked:false tooltip:"Preserve existing skinning during Stretchy Mode. WARNING - This is SLOW!"
		
	button btn_StretchyMode "StretchyMode" pos:[8,22] width:180 height:30 images:#(stretchButtonImg, undefined, 1, 1, 2, 1, 1, false) tooltip:("Enter Stretch mode"+"\n"+"This allows you to move markers / parenting"+"\n"+"and have the Skeleton update in realtime.")
	
	button btn_Sepp1 "" width:190 height:6 images:#(seppBtn_Img[1], undefined, 1, 1, 2, 1, 1, false)
				
	button btn_MirrorLtoR "Mirror Right to Left" width:180 height:30 tooltip:"Make markers on Right match those on Left"
	
	button btn_MirrorRtoL "Mirror Left to Right" width:180 height:30 tooltip:"Make markers on Left match those on Right"
	
	button btn_AlignMarkersToBones "Align Markers to Bones" width:180 height:30 tooltip:"Align Markers to an existing Skeleton"
	
	button btn_AlignBonesToMarkers "Align Bones to Markers" width:180 height:30 tooltip:"Align Skeleton to Markers"
		
	button btn_Sepp2 "" width:190 height:6 images:#(seppBtn_Img[1], undefined, 1, 1, 2, 1, 1, false)		
		
	button btn_RegenSkel "Regenerate Skeleton" width:180 height:30 tooltip:("Regenerate the Skeleton Manually."+"\n"+"This is for if you have moved nodes outside of"+"\n"+"Stretch Mode.")
	
	button btn_FixBonesForIK "Fix Bones for IK" width:180 height:30 tooltip:"Not exactly sure what this does!"
	
	button btn_Sepp3 "" width:190 height:6 images:#(seppBtn_Img[1], undefined, 1, 1, 2, 1, 1, false)	
	
	button btn_SaveMarkerPreset "Save Marker Preset" width:180 height:30 tooltip:"Save a predefined set of markers"	--same as in skeletonGenerationUI

		
	--//////////////////////////////////////////////////////////////////////////////
	-- 	FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////



		
	--//////////////////////////////////////////////////////////////////////////////
	-- 	EVENTS
	--//////////////////////////////////////////////////////////////////////////////
		
	on skelEditUI open do
	(
		stretchMode = false
		preserveSkin = false
	)
	
	on chk_PreserveSkinning changed theState do 
	(
		if chk_PreserveSkinning.state == false then
		(
			preserveSkin = false
			format ("preserveSkin = "+(preserveSkin as string)+"\n")
		)
		else
		(
			preserveSkin = true
			format ("preserveSkin = "+(preserveSkin as string)+"\n")
		)
	)

	
	on btn_StretchyMode pressed do 
	(
		markerNode = getNodeByName "Marker_Dummy01"
		
		if markerNode != undefined then 
		(
			global boneLengthCallback = undefined
			global markerAffectChildrenCallback = undefined
			global resetBoneLength = undefined
			global rigReparented = undefined	

		--******* when in stretchy mode do we need to prevent the user from exiting the tab? YES		
			if stretchMode == false then
			(
				skelRootObj = getNodeByName "Dummy01"
				skelRootObj = RSTA_findRootObj "Dummy"
				
				if skelRootObj != undefined then
				(				
					--first we need to see if the user wants the skinning preserving
					
					if preserveSkin == true do 
					(
						--so we need to find all the objects in the scene that have a skin modifier present
						
						for obj in objects do 
						(
							modCount = obj.modifiers.count
							
							for mo = 1 to modCount do 
							(
								if classof obj.modifiers[mo] == Skin do 
								(
									append skinnedObjects obj
									--now we need to save the skinning and bone lists out								
									RSTA_outputSkinWeightData obj
								)
							)
						)
					)				
					
					
					--now we need to disable access to the other tabs until stretchy mode is exited
					stretchEnabled = true
					
-- 					mrSKeleton2_UI.tabRollouts[1].enabled = false
-- 					mrSKeleton2_UI.tabRollouts[2].enabled = false
-- 					mrSKeleton2_UI.tabRollouts[3].enabled = false
-- 					mrSKeleton2_UI.tabRollouts[5].enabled = false
-- 					mrSKeleton2_UI.tabRollouts[6].enabled = false
					
					
					initialSelectionMode = getSelectFilter()
					setSelectFilter 6
					stretchMode = true
					stretchButtonImg = stretchButtons[2]
					btn_StretchyMode.images = #(stretchButtonImg, undefined, 1, 1, 2, 1, 1, false)
					roll_BackGround.bitmap = (bitmap 2 2 color:red)
					
					--now we need to disable the enabled state of some buttons
					btn_AlignMarkersToBones.enabled = false
					btn_AlignBonesToMarkers.enabled = false
					btn_RegenSkel.enabled = false
					btn_FixBonesForIK.enabled = false
					btn_SaveMarkerPreset.enabled = false
					--now actually do the stretchy shit!
			
					--clearListener()
					stretchEnabled = false
					
					local markerHierarchyArray = #() --array of all chidlren of root Obj
					
-- 					rootObj = getNodeByName "Marker_Dummy01"
					rootObj = RSTA_findRootObj "Marker_Dummy"
			
					append markerHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren ***THIS HAS OT BE THE FIRST ITEM IN THE ARRAY
			
					markerHierarchyArray = RSTA_getAllChildren rootObj arr:#(rootObj) --this will build a list of all the children of rootObj

					local markerHierarchy = #()
					
					markerHierarchy = RSTA_prepBoneStructobj markerHierarchyArray markerHierarchy				
					
					--we do a copy of the marker array as we cant do dont affect children in stretchy skeleton mode
	-- 				tmpMarkerArray = deepcopy markerHierarchy

					--now we have the total markers we test the total bones
					
					local boneHierarchyArray = #()
					

					append boneHierarchyArray skelRootObj
					
					boneHierarchyArray = RSTA_getAllChildren skelRootObj arr:#(skelRootObj) --this will build a list of all the children of rootObj
					
					local boneHierarchy = #()
					
					boneHierarchy = RSTA_prepBoneStructobj boneHierarchyArray boneHierarchy
					
					--now we compoare the arrays
					testAgainstArray = #()
					for bon in boneHierarchyArray do 
					(
						for mark in markerHierarchyArray do 
						(
							if bon.name == (substring mark.name 8 -1) do 
							(
								append testAgainstArray bone
							)
						)
					)
					
-- 					if markerHierarchyArray.count == boneHierarchyArray.count then
					if markerHierarchyArray.count == testAgainstArray.count then
					(
						--ok they match so we can enable stretch mode
						stretchEnabled = true
						
						deleteMe = #()
						for obj in objects do 
						(
							if toLower (substring obj.name 1 12) == "lookatmenode" do 
							(
								append deleteMe obj
							)
						)
						
						delete deleteMe
	-- 					
						--now we'll make a record of transforms of markers so we can track which ones need to have alignme turned on
						
						global initialMarkerTransforms = #(
							#(), --obj
							#(), --pos
							#(), --rot
							#() --scale
							)
						for mark in markerHierarchyArray do
						(
							append initialMarkerTransforms[1] mark
-- 							append initialMarkerTransforms[2] mark.transform
							mPOs = (formattedPrint (in coordsys world mark.position) format:".5f")
							mRot = (formattedPrint (in coordsys world mark.rotation) format:".5f")
							mSca = (formattedPrint (in coordsys world mark.scale) format:".5f")
							append initialMarkerTransforms[2] mPos
							append initialMarkerTransforms[3] mRot
							append initialMarkerTransforms[4] mSca
						)
						
						RSTA_createStretchyRig boneHierarchy markerHierarchyArray
						
-- 						markToAdjust = #()
-- 						for mark = 1 to initialMarkerTransforms[1].count do 
-- 						(
-- 							marker = initialMarkerTransforms[1][mark]
-- 							if marker.transform != initialMarkerTransforms[2][mark] do
-- 							(
-- 								marker.modifiers[#Custom_Attributes].AlignWithMarker = false
-- 								marker.modifiers[#Custom_Attributes].LookAtMe = true
-- 								
-- 								markerParent = marker.parent
-- 								markerParent.modifiers[#Custom_Attributes].AlignWithMarker = false
-- 							)
-- 						)
					)
					else
					(
	-- 					chkStretchMode.checked = false
						format ("Cannot enable stretch mode as markerHierarchyArray.count("+(markerHierarchyArray.count as string)+") != boneHierarchyArray.count ("+(boneHierarchyArray.count  as string)+")"+"\n")
						messagebox ("Cannot enable stretch mode as markerHierarchyArray.count("+(markerHierarchyArray.count as string)+") != boneHierarchyArray.count ("+(boneHierarchyArray.count  as string)+")"+"\n")

/**
NEED TO FORCE US OUT OF STRETCHY MODE HERE						
**/						
								
						stretchMode = false
						stretchButtonImg = stretchButtons[1]
						btn_StretchyMode.images = #(stretchButtonImg, undefined, 1, 1, 2, 1, 1, false)
						roll_BackGround.bitmap = (bitmap 2 2 color:[186,186,186])	

						--now we need to enable the enabled state of some buttons
						btn_AlignMarkersToBones.enabled = true
						btn_AlignBonesToMarkers.enabled = true
						btn_RegenSkel.enabled = true
						btn_FixBonesForIK.enabled = true
						btn_SaveMarkerPreset.enabled = true			
						
-- 						mrSKeleton2_UI.tabRollouts[1].enabled = true
-- 						mrSKeleton2_UI.tabRollouts[2].enabled = true
-- 						mrSKeleton2_UI.tabRollouts[3].enabled = true
-- 						mrSKeleton2_UI.tabRollouts[5].enabled = true
-- 						mrSKeleton2_UI.tabRollouts[6].enabled = true
						
						SetSelectFilter 1	

						deleteMe = #()
						for obj in objects do 
						(
							if toLower (substring obj.name 1 12) == "lookatmenode" do 
							(
								append deleteMe obj
							)
						)
						
						delete deleteMe
-- 						break()
						stretchEnabled = false
					)			
				)
				else
				(
					messagebox ("Cannot enable Stretchy mode as no skeleton found.") beep:true
				)
			)
			else
			(
				stretchMode = false
				stretchButtonImg = stretchButtons[1]
				btn_StretchyMode.images = #(stretchButtonImg, undefined, 1, 1, 2, 1, 1, false)
				roll_BackGround.bitmap = (bitmap 2 2 color:[186,186,186])	

				--now we need to enable the enabled state of some buttons
				btn_AlignMarkersToBones.enabled = true
				btn_AlignBonesToMarkers.enabled = true
				btn_RegenSkel.enabled = true
				btn_FixBonesForIK.enabled = true
				btn_SaveMarkerPreset.enabled = true			
				
				SetSelectFilter 1
				
				format ("Deactivating stretch mode."+"\n")
				boneLengthCallback = undefined --this will remove the callback
				gc light:true					
			
				--now we need to delete the stretchy setup and regenerate the bones.
				local markerHierarchyArray = #() --array of all chidlren of root Obj
				
				rootObj = RSTA_findRootObj "Marker_Dummy"
		
				append markerHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren ***THIS HAS OT BE THE FIRST ITEM IN THE ARRAY
		
				markerHierarchyArray = RSTA_getAllChildren rootObj arr:#(rootObj) --this will build a list of all the children of rootObj

				local markerHierarchy = #()
				
				markerHierarchy = RSTA_prepBoneStructobj markerHierarchyArray markerHierarchy							
			
				for obj in markerHierarchyArray do 
				(
					obj.showLinks = false
					maxops.affectchildren = true
				)

				--now rebuild the rig

				rootObj = RSTA_findRootObj "Marker_Dummy"
				
				if classof rootObj == Point then 
				(
					for mark = 1 to initialMarkerTransforms[1].count do 
					(
						marker = initialMarkerTransforms[1][mark]
						
						transDiff = false
-- 						
						mPos = (formattedPrint (in coordsys world marker.position) format:".5f")
						mRot = (formattedPrint (in coordsys world marker.rotation) format:".5f")
						mSca = (formattedPrint (in coordsys world marker.scale) format:".5f")
						
						if mPos != initialMarkerTransforms[2][mark] do
						(
							transDiff = true
							format (marker.name+" transdiff true due to position "+(mPos as string)+" != "+(initialMarkerTransforms[2][mark] as string)+"\n")
						)

						if mRot != initialMarkerTransforms[3][mark] do
						(
							transDiff = true
							format (marker.name+" transdiff true due to rotation "+(mRot as string)+" != "+(initialMarkerTransforms[3][mark] as string)+"\n")
						)
						
						if mSca != initialMarkerTransforms[4][mark] do
						(
							transDiff = true
							format (marker.name+" transdiff true due to scale "+(mSca as string)+" != "+(initialMarkerTransforms[4][mark] as string)+"\n")
						)						
						
						if transDiff == true do 
						(
							if marker.modifiers[#MrSkelAttrs] != undefined do 
							(
								--format ("Adjusting MARKER properties for "+marker.name+"\n")								
								if marker.modifiers[#MrSkelAttrs].AlignWithMarker != false do 
								(
									marker.modifiers[#MrSkelAttrs].AlignWithMarker = false
								)
								if marker.modifiers[#MrSkelAttrs].LookAtMe != true do 
								(
									marker.modifiers[#MrSkelAttrs].LookAtMe = true
								)
							)
							
							markerParent = marker.parent
							
							if markerParent != undefined do 
							(
								--format ("Adjusting MARKERPARENT properties for "+markerParent.name+"\n")
								if markerParent.modifiers[#MrSkelAttrs] != undefined do 
								(
									if markerParent.modifiers[#MrSkelAttrs].AlignWithMarker != false do
									(
										markerParent.modifiers[#MrSkelAttrs].AlignWithMarker = false
									)
								)
							)
							
							markerKids = marker.children
							
							if markerKids.count != 0 do
							(
								for kid in markerKids do
								(
									if kid.modifiers[#MrSkelAttrs] != undefined do 
									(
										--format ("Adjusting MARKERCHILD properties for "+kid.name+"\n")								
										if kid.modifiers[#MrSkelAttrs].LookAtMe != true do 
										(
-- 											kid.modifiers[#MrSkelAttrs].AlignWithMarker = false
											kid.modifiers[#MrSkelAttrs].LookAtMe = true
										)									
									)
								)
							)
						)
					)					
					
					RSTA_generateSkelFromMarkers rootObj
				)	

				setSelectFilter initialSelectionMode			
				initialSelectionMode = undefined --now empty
				
				--now we need to reload skinning if required
				if preserveSkin == true do 
				(
					--so we need to find all the objects in the scene that have a skin modifier present
					
					for obj in skinnedObjects do 
					(
						select obj
						RSTA_inputSkinData obj
					)
					
					format ("Skinning restored.\n")
					skinnedObjects = #() -- empty now we're finished with it
				)					
				
-- 				delete nodesToDelete
				stretchEnabled = false
			)
		)
		else
		(
			format ("Cannot find Marker_Dummy01 so aborting Stretchy mode.\n")
			messagebox ("Cannot find Marker_Dummy01 so aborting Stretchy mode.\n") beep:true
		)
	)
	
	on btn_MirrorRtoL pressed do 
	(
		undo on
		(
			start = timeStamp()
			mrFrom = "_R_"
			mrTo = "_L_"
			
-- 			rootObj = getNodeByName "Marker_Dummy01"
			rootObj = RSTA_findRootObj "Marker_Dummy01"
			
			if classof rootObj == Point then 
			(
				RSTA_mirrorMarker mrFrom mrTo rootObj
			)
			else
			(
				format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
				messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
			)

			end = timeStamp()
			format "Processing btnMirrorRightToLeft took % seconds\n" ((end - start) / 1000.0)			
		)		
	)
	
	on btn_MirrorLtoR pressed do 
	(
		undo on
		(
			start = timestamp()
			mrFrom = "_L_"
			mrTo = "_R_"
			
-- 			rootObj = getNodeByName "Marker_Dummy01"
			rootObj = RSTA_findRootObj "Marker_Dummy"
			
			if classof rootObj == Point then 
			(
				RSTA_mirrorMarker mrFrom mrTo rootObj
			)
			else
			(
				format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
				messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
			)

			end = timeStamp()
			format "Processing btnMirrorLeftToRight took % seconds\n" ((end - start) / 1000.0)			
		)		
	)
	
	on btn_AlignMarkersToBones pressed do 
	(
		undo on
		(
			start = timestamp()					
			--clearListener()

-- 			rootObj = GetNodeByName "Marker_Dummy01"
			rootObj = RSTA_findRootObj "Marker_Dummy"

			if classof rootObj == Point then 
			(
				--now we need to see if there are actually skeletons in the scene!
				
				skelDummy = getNodeByName "Dummy01"
				if skelDummy != undefined then
				(
					RSTA_moveMarkersToBones rootObj
				)
				else
				(
					messagebox ("No skeleton found in scene with a Dummy01 root."+"\n"+"Cannot continue") beep:true
				)
			)
			else
			(
				format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
				messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
			)

			end = timeStamp()
			format "Processing btnMarkersToBones took % seconds\n" ((end - start) / 1000.0)			
		)		
	)
	
	on btn_AlignBonesToMarkers pressed do 
	(
		undo on
		(
			start = timeStamp()
			--clearListener()
			
-- 			rootObj = getNodeByName "Dummy01"
			rootObj = RSTA_findRootObj "Dummy"

			if classof rootObj == Dummy then 
			(
				RSTA_moveBonesToMarkers rootObj
			)
			else
			(
				format ("WARNING! "+"\n"+rootObj.name+" is not a Dummy object."+"\n"+"Aborting.")
				messagebox ("WARNING! "+rootObj.name+" is not a Dummy object. Aborting.") beep:true
			)
			end = timeStamp()
			format "Processing btnBonesToMarkers took % seconds\n" ((end - start) / 1000.0)			
		)		
	)
	
	on btn_RegenSkel pressed do 
	(
		undo on 
		(
-- 			local skelRoot = getNodeByName "Dummy01"
			local skelRoot = RSTA_findRootObj "Dummy"
			
			if skelRoot != undefined then
			(
				RSTA_removeExistingHierarchy skelRoot
			)
			
			start = timestamp()
			--clearListener()
-- 			rootObj = getNodeByName "Marker_Dummy01"
			rootObj = RSTA_findRootObj "Marker_Dummy"
			
			if classof rootObj == Point then 
			(
				RSTA_generateSkelFromMarkers rootObj
			)
			else
			(
				format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
				messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
			)

			end = timeStamp()
			format "Processing btn_GenSkelFromMarker took % seconds\n" ((end - start) / 1000.0)			
		)			
	)
	
	on btn_FixBonesForIK pressed do 
	(
		format ("Functionality for Fix Bones for IK not yet present."+"\n")
	)
	
	on btn_SaveMarkerPreset pressed do 
	(
-- 		rootObj = getNodeByName "Marker_Dummy01"
		rootObj = RSTA_findRootObj "Marker_Dummy"
		
		if rootObj != undefined then 
		(
			local markerArray = #() --array of all chidlren of root Obj
			
			append markerArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren		
			
			markerArray = RSTA_getAllChildren rootObj arr:markerArray#()

			markerFileName = getSaveFileName caption:"mkr File" types:"Marker Data (*.mkr)|*.mkr|All Files (*.*)|*.*|"
			
			format ("markerArray.count:"+(markerArray.count as string)+"\n")
			
			if markerFileName != undefined then
			(
				format ("markerFileName: "+(markerFileName  as string)+"\n")
				RSTA_saveMarkerFile markerFileName markerArray
			)
			else
			(
				messagebox ("WARNING! Save name was undefined.") beep:true
			)			
		)
		else
		(
			messagebox ("WARNING! Couldn't find Marker_Dummy01 so we cannot continue.") beep:true
		)
	)
)

rollout expressionsUI "Expressions"
(
	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////	
	
	local preserveExistingExpressionsVal = true
	local preserveExistingBonesVal = true
	local loadAsThreeLateral = false
	local exportAsMaxVal = false
	
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	CONTROLS
	--//////////////////////////////////////////////////////////////////////////////	
	
	checkbox chkPreserveCont "Preserve existing expressions" checked:preserveExistingExpressionsVal tooltip:"Don't remove existing expressions." default:true
	
	checkbox chkLoadAsThreeLateral "Load as 3Lateral expression" checked:false tooltip:"This will force generation of the skeletal xml files as these are not supplied by the vendor." default:false
	
	--**********************************
	--commenting out the presrve existing bones functionality as this is causing more problems than it solves!
	--**************************************
	
-- 	checkbox chkPreserveBones "Preserve existing bones" checked:preserveExistingBonesVal tooltip:"Tick to use bones already present in scene" default:true
	
	--checkbox chkExportAsMax "Export Missing as Max" checked:exportAsMaxVal 
	
	button btn_LoadPresetExpressions "Load Preset Expressions" width:180 height:30 tooltip:"Load a predefined set of expressions" -- this will simply load a series of 'custom' expressions. I.e. clicking the load custom expressions button multiple times automatically
	
	button btn_LoadCustomExpressions "Load Custom Expressions" width:180 height:30 tooltip:"Load a custom Expression"	
	
	button btn_SaveCustomExpressions "Save Custom Expressions" width:180 height:30 tooltip:"Save selected Expressions"	

	button btn_SaveAllExpressions "Save all Expressions" width:180 height:30  tooltip:"Save data for all expression nodes in the scene."
	
	button btn_ExpressionCreator "Expression Creator" width:180 height:30  tooltip:"Open Expression Create UI"

	--//////////////////////////////////////////////////////////////////////////////
	-- 	FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////	
	
	local forceDeleteSprings = false
	
	fn springSafeCheck = 
	(
		--used to test if user wants to force removal of springs due to them crashing the script
		forceDeleteSprings = queryBox "Run Springs in Safe Mode (tm)?" title:"Spring Safe" beep:true
		return forceDeleteSprings 
	)
	

	--//////////////////////////////////////////////////////////////////////////////
	-- 	EVENTS
	--//////////////////////////////////////////////////////////////////////////////
	
	on expressionsUI open do
	(
-- 		expressions.UIHandle = expressionsUI
		preserveExistingExpressionsVal = true
		preserveExistingBonesVal = true
		exportAsMaxVal = false
	)
	
	on chkPreserveCont changed theState do 
	(
		preserveExistingExpressionsVal = theState
		
		format ("preserveExistingExpressionsVal set to "+(preserveExistingExpressionsVal  as string)+"\n")
	)
	
	on chkLoadAsThreeLateral changed theState do
	(
		loadAsThreeLateral = theState
		
		format ("loadAsThreeLateral  set to "+(loadAsThreeLateral as string)+"\n")
	)

	on chkPreserveBones changed theState do 
	(
		preserveExistingBonesVal = theState
		
		format ("preserveExistingBonesVal set to "+(preserveExistingBonesVal as string)+"\n")
	)

-- 	on chkExportAsMax changed theState do 
-- 	(
-- 		exportAsMaxVal = theState
-- 		
-- 		format ("exportAsMaxVal set to "+(exportAsMaxVal as string)+"\n")
-- 	)
	
	on btn_LoadPresetExpressions pressed do 
	(
-- 		filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_Export.ms")
		global missingDriverObjects = #() --used to store missing objects required in the expressions
		global exprXmlFile = undefined -- used to store the name of the file the expressions will be saved to
		global expressionObjects = #() --used to store which objects are epression driven
		global ancilliaryLookAtNodes = #() --used to store look at targets / up vector nodes
		global caDriverObjects = #()
		global final_expressionData = #()--used to store all expression data
		global final_springData = #()--used to store all spring data
		global final_lookAtData = #() --used to store all lookAtData
		global final_customAttrData = #() --used to store all custom attribute info
		global controllersToZero = #() --used to store all expression controllers. We use this to zero their weights on export and then set back to 100%		
-- 		format ("Loading preset expressions funcitonality not yet present."+"\n")
-- 		commenting out springSafeCheck- doesnt seem to cause crash anymore		
-- 		forceDeleteSprings = springSafeCheck()
		forceDeleteSprings = false
-- 		usePresetPath = (theProjectRoot +"art/peds/Skeletons/mrExpressionLibrary")
		
		RSTA_LoadExpressions expressionsUsePresetPath forceDeleteSprings preserveExistingExpressionsVal preserveExistingBonesVal loadAsThreeLateral
-- 		RSTA_LoadExpressions expressionsUsePresetPath forceDeleteSprings preserveExistingExpressionsVal preserveExistingBonesVal exportAsMaxVal
	)
	
	on btn_LoadCustomExpressions pressed do 
	(
-- 		filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_Export.ms")
		global missingDriverObjects = #() --used to store missing objects required in the expressions
		global exprXmlFile = undefined -- used to store the name of the file the expressions will be saved to
		global expressionObjects = #() --used to store which objects are epression driven
		global ancilliaryLookAtNodes = #() --used to store look at targets / up vector nodes
		global caDriverObjects = #()
		global final_expressionData = #()--used to store all expression data
		global final_springData = #()--used to store all spring data
		global final_lookAtData = #() --used to store all lookAtData
		global final_customAttrData = #() --used to store all custom attribute info
		global controllersToZero = #() --used to store all expression controllers. We use this to zero their weights on export and then set back to 100%
-- 		commenting out springSafeCheck- doesnt seem to cause crash anymore
		--forceDeleteSprings = springSafeCheck()
		forceDeleteSprings = false
		
		RSTA_LoadExpressions undefined forceDeleteSprings preserveExistingExpressionsVal preserveExistingBonesVal loadAsThreeLateral
-- 		RSTA_LoadExpressions undefined forceDeleteSprings preserveExistingExpressionsVal preserveExistingBonesVal exportAsMaxVal
-- 		format ("Loading custom expressions funcitonality not yet present."+"\n")
	)

	on btn_SaveCustomExpressions pressed do 
	(
-- 		format ("Saving custom expressions funcitonality not yet present."+"\n")
		
-- 		filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_Export.ms")
		
		global missingDriverObjects = #() --used to store missing objects required in the expressions
		global exprXmlFile = undefined -- used to store the name of the file the expressions will be saved to
		global expressionObjects = #() --used to store which objects are epression driven
		global ancilliaryLookAtNodes = #() --used to store look at targets / up vector nodes
		global caDriverObjects = #()
		global final_expressionData = #()--used to store all expression data
		global final_springData = #()--used to store all spring data
		global final_lookAtData = #() --used to store all lookAtData
		global final_customAttrData = #() --used to store all custom attribute info
		global controllersToZero = #() --used to store all expression controllers. We use this to zero their weights on export and then set back to 100%
		
		RSTA_SaveExpressions undefined undefined undefined
-- 		RSTA_SaveExpressions exportAsMaxVal
	)	
	
	on btn_SaveAllExpressions pressed do 
	(
-- 		format ("Saving all expressions funcitonality not yet present."+"\n")
-- 		max select all
		sela = #()
		
		for obj in objects do
		(
			append sela obj
		)
		
		select sela
		
-- 		filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_Export.ms")
		
		global missingDriverObjects = #() --used to store missing objects required in the expressions
		global exprXmlFile = undefined -- used to store the name of the file the expressions will be saved to
		global expressionObjects = #() --used to store which objects are epression driven
		global ancilliaryLookAtNodes = #() --used to store look at targets / up vector nodes
		global caDriverObjects = #()
		global final_expressionData = #()--used to store all expression data
		global final_springData = #()--used to store all spring data
		global final_lookAtData = #() --used to store all lookAtData
		global final_customAttrData = #() --used to store all custom attribute info
		global controllersToZero = #() --used to store all expression controllers. We use this to zero their weights on export and then set back to 100%
		
		RSTA_SaveExpressions undefined undefined undefined
-- 		RSTA_SaveExpressions exportAsMaxVal
	)
	
	on btn_ExpressionCreator  pressed do 
	(
		filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/expressionCreate_UI.ms")		
	)
)

rollout subRollParts "Parts"
(	
	checkBox chk_Ammo "Ammo" pos:[(initChkWidth+13),(10)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Bolt "Bolt" pos:[(initChkWidth+90),(10)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Breach "Breach" pos:[(initChkWidth+13),(30)]checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Butt "Butt" pos:[(initChkWidth+90),(30)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Cock "Cock" pos:[(initChkWidth+13),(50)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Feed "Feed" pos:[(initChkWidth+90),(50)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Hammer "Hammer" pos:[(initChkWidth+13),(70)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Handle "Handle" pos:[(initChkWidth+90),(70)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Muzzle "Muzzle" pos:[(initChkWidth+13),(90)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Projectile "Projectile" pos:[(initChkWidth+90),(90)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Safety "Safety" pos:[(initChkWidth+13),(110)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Sights "Sights" pos:[(initChkWidth+90),(110)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_Trigger "Trigger" pos:[(initChkWidth+13),(130)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."
	checkBox chk_VFXEject "VFXEject" pos:[(initChkWidth+90),(130)] checked:false tooltip:"Build this weapon part. Will create a duplicate if one already exists."		
	
	button btn_BuildParts  "Build Selected Parts" width:180 height:30 tooltip:"Built parts selected above" 

	on	btn_BuildParts pressed do 
	(
		clearSelection()
		gripNo = weaponsUI.rad_WeaponType.state
		if subRollParts.chk_Ammo.state == true do 
		(
-- 			RSTA_buildWeaponPart "Marker_SKEL_Ammo" gripNo
			marker = RSTA_buildWeaponMarkerPart "Marker_SKEL_Ammo" gripNo
			selectMore marker
		)
		if subRollParts.chk_Bolt.state == true do 
		(
-- 			RSTA_buildWeaponPart "Marker_SKEL_Bolt" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Bolt" gripNo
			selectMore marker
		)
		if subRollParts.chk_Breach.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Breach" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Breach" gripNo
			selectMore marker
		)	
		if subRollParts.chk_Butt.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Butt" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Butt" gripNo
			selectMore marker
		)
		if subRollParts.chk_Cock.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Cock" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Cock" gripNo
			selectMore marker
		)	
		if subRollParts.chk_Feed.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Feed" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Feed" gripNo
			selectMore marker
		)
	
		if subRollParts.chk_Hammer.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Hammer" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Hammer" gripNo
			selectMore marker
		)	
		if subRollParts.chk_Handle.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Handle" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Handle" gripNo
			selectMore marker
		)	
		if subRollParts.chk_Muzzle.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Muzzle" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Muzzle" gripNo
			selectMore marker
		)	
		if subRollParts.chk_Projectile.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Projectile" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Projectile" gripNo
			selectMore marker
		)	
		if subRollParts.chk_Safety.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Safety" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Safety" gripNo
			selectMore marker
		)	
		if subRollParts.chk_Sights.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Sights" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Sights" gripNo
			selectMore marker
		)	
		if subRollParts.chk_Trigger.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_Trigger" gripNo
			
			format ("Trying to build trigger. Gripno: "+(gripNo as string)+"\n")
			RSTA_buildWeaponMarkerPart "Marker_SKEL_Trigger" gripNo
			selectMore marker
		)	
		if subRollParts.chk_VFXEject.state == true do 
		(
-- 			marker = RSTA_buildWeaponMarkerPart  "Marker_SKEL_VFXEject" gripNo
			RSTA_buildWeaponMarkerPart "Marker_SKEL_VFXEject" gripNo
			selectMore marker
		)	

-- 		weaponsUI.btn_BuildWeaponRig.enabled = true		
	)
	
)

rollout subRollMarkerCheckboxes "Marker Attribute Adjustment"
(	
	
	checkBox chk_AlignWithMarker "Align With Marker" checked:false tooltip:"Allow orientation of joint to match marker. This overrides all other settings."
	checkBox chk_LookAtMe "Look At Me" checked:false tooltip:"Force parent to look at this node"
	checkBox chk_AlignToOpposite "Align To Opposite" checked:false tooltip:"Force node to straighten to opposite side (useful for legs)"
	checkBox chk_FlipMe "Flip Me" checked:false tooltip:"Flip the joint 180 degrees around its length"
	checkBox chk_ForceYForward "Force Y Forward" checked:false tooltip:"Force the Y axis to point forwards"
	checkBox chk_DontStraighten "Dont Straighten" checked:false tooltip:"Stops the markers from being straightened. (Useful for trees)"
	checkBox chk_CreateAsPoint "CreateAsPoint" checked:false tooltip:"Create as point helper using this markers size, instead of as a bone"
	checkBox chk_CreateAsDummy "CreateAsDummy" checked:false tooltip:"Create as Dummy helper using this markers size, instead of as a bone"
	
	checkBox chk_EnableTrans "EnableTrans" checked:false tooltip:"Enable Translation on resultant Node"
	checkBox chk_EnableRot "EnableRot" checked:true tooltip:"Enable Rotation on resultant Node"
	checkBox chk_EnableScale "EnableScale" checked:false tooltip:"Enable Scale on resultant Node"
	
	button btn_ApplyCheckboxes "Apply Attribute Settings" width:180 height:30 tooltip:"Apply checkbox settings to selected Marker objects"	
	
	on btn_ApplyCheckboxes pressed do 
	(
		chk_AlignWithMarkerVal = chk_AlignWithMarker.state
		chk_LookAtMeVal = chk_LookAtMe.state
		chk_AlignToOppositeVal = chk_AlignToOpposite.state
		chk_FlipMeVal = chk_FlipMe.state
		chk_ForceYForwardVal = chk_ForceYForward.state
		chk_DontStraightenVal = chk_DontStraighten.state
		chk_CreateAsPointVal = chk_CreateAsPoint.state
		chk_EnableTransVal = chk_EnableTrans.state
		chk_EnableRotVal = chk_EnableRot.state
		chk_EnableScaleVal = chk_EnableScale.state
		chk_CreateAsDummyVal = chk_CreateAsDummy.state
		selectedObjs = selection as array
		
		if selectedObjs.count > 0 then
		(		
			RSTA_AdjustMarkerAttrs selectedObjs chk_AlignWithMarkerVal chk_LookAtMeVal chk_AlignToOppositeVal chk_FlipMeVal chk_ForceYForwardVal chk_DontStraightenVal chk_CreateAsPointVal chk_CreateAsDummyVal chk_EnableTransVal chk_EnableRotVal chk_EnableScaleVal
		)
		else
		(
			messagebox ("No objects selected.") beep:true
		)
	)	
	
)

rollout subrollAttachmentAlign "Alignment"
(
	button btnAlignSelected "Align Selected" width:180 height:30 tooltip:"Align selected part to its corresponding WAP/AAP"
	
	on btnAlignSelected pressed do 
	(
		if selection.count == 1 then
		(
			rsta_AlignAttachment $
		)
		else
		(
			format "Please select only one object.\n"
			messagebox "Please select only one object.\n" beep:true title:"WARNING!"
		)
	)
)

fn rsta_generateDynamicAttachmentRollout rolloutName =
(
	markerPresetFolder = (theWildWest+"data/Rigging/WeaponParts/")
	
	local mkrFiles = getFiles (markerPresetFolder+"*.mkr")
		
	local rolloutString = ("rollout "+rolloutName+"\""+"Attachments"+"\""+"\n"+"("+"\n")
	
	local chkBoxString = ""
	
	local buttonString = ("\n\tbutton btn_BuildAttachMents "+"\""+"Build Selected Attachments"+"\""+" width:180 height:30 tooltip:"+"\""+"Build Attachments selected above"+"\""+"\n")
	local execString = ""
		
	local xPos = 90
	local yPos = 10
	for fCount = 1 to mkrFiles.count do 
	(
		f = mkrFiles[fCount]
		local safeMarkerFile = ("\""+(rsMakeSafeSlashes f)+"\"")
		local mkrName = (filterString (fileNameFromPath f) ".")
		--format (mkrName[1]+"\n")
		
		if xPos == 90 then
		(
			xPos = 7
		)
		else
		(
			xPos = 90
		)
		
		local mkr = mkrName[1]
		chkBoxString = (chkBoxString+("\tcheckBox chk_AAP"+mkr+" "+"\""+mkr+"\""+" pos:["+(xPos as string)+","+(yPos as string)+"]"+" checked:false tooltip:"+"\""+"Build this weapon part. Will create a duplicate if one already exists."+"\""+"\n"))
			
		execString = (execString+"\n\t\t\tif "+rolloutName+".chk_AAP"+mkr+".state == true do\n\t\t\t(\n\t\t\t\t"+"rsta_LoadWeaponPart "+safeMarkerFile+"\n\t\t\t)\n")	
		
		if  xPos == 90 do
		(
			yPos = yPos+20
		)
	)
	
	local pbs1 = ("\n\ton "+"btn_BuildAttachMents pressed do\n\t(\n"+"\t\tmainBone = getNodeByName "+"\""+"Marker_GUN_Main_Bone"+"\""+"\n\n")
	local pbs2 = ("\t\tif mainBone == undefined then"+"\n\t\t(\n")
	local pbs3 = ("\t\t\tmessagebox ("+"\""+"Cannot build AAP node as no Marker_GUN_Main_Bone found."+"\""+") Beep:True\n")
	local pbs4 = ("\t\t\tformat ("+"\""+"Cannot build AAP node as no Marker_GUN_Main_Bone found."+"\""+")\n"+"\t\t)\n")
	local pbs5 = ("\t\t"+"else\n"+"\t\t(\n\t\t\t"+"clearSelection()\n")
	
	local endString = ("\t\t)\n\t)\n)\n")
	
	local finalRolloutString = rolloutString+chkBoxString+buttonString+pbs1+pbs2+pbs3+pbs4+pbs5+execString+endString
	--clearListener()
	--format ("------------------------------\n")
	
	--format finalRolloutString
	
	return finalRolloutString
)

subRollAAPStr = rsta_generateDynamicAttachmentRollout "subRollAAP"
execute subRollAAPStr

rollout subRollRigging "Rigging"
(	

	button btn_SkinMesh "Skin Selected Mesh" width:180 height:30 tooltip:"Skin Selected Mesh"
	button btn_BuildWeaponRig "Build Weapon Rig" width:180 height:30 tooltip:"Build Rig from Markers"
	
	on btn_SkinMesh pressed do
	(
		if selection.count == 1 do
		(
			meshToSkin = $
		
			if superclassof meshToSkin == GeometryClass then
			(
				RSTA_addSkinToMesh meshToSkin
			)
			else
			(
				format ("Cannot skin "+meshtoskin.name+" it appears to not be a valid mesh or poly object"+"\n")
				messagebox ("Cannot skin "+meshtoskin.name+" it appears to not be a valid mesh or poly object") beep:true
			)
		)
	)

-- 	on btn_BuildWeaponRig pressed do 
-- 	(
-- 		rootObj = getNodeByName "Marker_Dummy01"
-- 		
-- 		if rootObj != undefined then
-- 		(
-- 			gripNo = weaponsUI.rad_WeaponType.state
-- 			buildWeaponRig rootObj gripNo			
-- 		)
-- 		else
-- 		(
-- 			messagebox ("Cannot continue. Marker_Dummy01 not found.") beep:true
-- 			format ("Cannot continue. Marker_Dummy01 not found."+"\n")
-- 		)
-- 	)
	
	on btn_BuildWeaponRig pressed do 
	(
		format ("2 weapon_melee_grip_mesh:"+(weapon_melee_grip_mesh as string)+"\n")
		
		rootObj = getNodeByName "Marker_Dummy01"
-- 		rootObj = RSTA_findRootObj "Marker_Dummy"
		
		if rootObj != undefined then
		(
			gripNo = weaponsUI.rad_WeaponType.state
				format ("gripNo set to "+(gripNo as string)+"\n")
			RSTA_buildWeaponRig rootObj gripNo			
		)
		else
		(
			messagebox ("Cannot continue. Marker_Dummy01 not found.") beep:true
			format ("Cannot continue. Marker_Dummy01 not found."+"\n")
		)
	)		
)

rollout subRollWeaponDebug "Presets"
(	
	button btn_SaveWeaponPart "Save Part as Preset" width:180 height:30 tooltip:"Save the currently selected piece as a preset part for use in future."
	
	on btn_SaveWeaponPart pressed do 
	(
		if selection.count == 1 then
		(
			obj = $
			if classof obj == Point do 
			(
				if substring obj.name 1 7 == "Marker_" then
				(
					rsta_SaveWeaponPart obj
				)
				else
				(
					format ("You picked a none marker node. Trying to find the marker version so we can save from that...\n")
					tryObj = getNodeByName ("Marker_"+obj.name)
					
					if tryObj != undefined then
					(
						rsta_SaveWeaponPart tryObj
					)
					else
					(
						format ("Parts must be saved from their corresponding Markers.\n No Markers found for "+obj.name+"\n")
						messageBox ("Parts must be saved from their corresponding Markers.\n No Markers found for "+obj.name+"\n") beep:true title:"Part saving failed."
					)
					
				)
			)
		)
	)		
)

rollout weaponsUI "Weapons"  
(
	fn getFileFromP4 fileName = 
	(
		local exists = doesFileExist fileName
		format ("Does "+filename+" exist locally: "+(exists as string)+"\n")
		if exists != true do 
		(
			format "Attempting to sync it from p4...\n"
			gRsPerforce.sync fileName force:true silent:true
			
			exists = doesFileExist fileName
			
			if exists != true do 
			(
				format ("WARNING! Syncing of "+filename+" failed. Is this asset present in p4?\n")
				messagebox ("Syncing of "+filename+" failed. Is this asset present in p4?\n") beep:true title:"WARNING!"
			)
		)
		return fileName
	)
	
	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////	
	
	local imagePath = (theWildWest+"script/3dsMax/Characters/Rigging/mrSkeleton_v2/images/")
	local seppBtn_Img = #(
		(imagePath+"seppBtn_Img.bmp")
		)	
	
-- 	local weapon_rifle_grip_mesh =	(theProjectRoot+"art/Models/Props/Weapons/Weapon_Rigging/Preset_Rifle.max")
-- 	
-- 	local weapon_pistol_grip_mesh = (theProjectRoot+"art/Models/Props/weapons/Weapon_Rigging/Preset_Pistol.max")
-- 	local weapon_marker_file = (theWildwest+"/data/Rigging/WeaponParts/GripParts/Preset_Pistol.mkr")
-- 	
-- 	local weapon_bow_grip_mesh = (theProjectRoot+"art/Models/Props/Weapons/Weapon_Rigging/Weapon_Bow_Grip_Meshes.max")		
-- 		
-- 	local weapon_crossbow_grip_mesh = (theProjectRoot+"art/Models/Props/Weapons/Weapon_Rigging/Weapon_CrossBow_Grip_Meshes.max")		
			
	local gripNo = undefined --used to track if we're 1h or 2h weapon
		
	--//////////////////////////////////////////////////////////////////////////////
	-- 	CONTROLS
	--//////////////////////////////////////////////////////////////////////////////	
	
	radiobuttons rad_WeaponType "Weapon Grip Type:" labels:#("None","Pistol", "Rifle", "Melee", "Bow", "Crossbow") default:1 columns:2
			
	button btn_MergeGrip "Merge Grip" width:180 height:30 tooltip:"Merge Grip Bones." -- this will simply load a series of 'custom' expressions. I.e. clicking the load custom expressions button multiple times automatically		
		
	
		
-- 	button btn_loadWeaponPart "TMP Part load"
-- 	button btn_BuildWeaponBase "Build weapon base" width:180 height:30 tooltip:"Build Minimum required nodes for a weapon." -- this will simply load a series of 'custom' expressions. I.e. clicking the load custom expressions button multiple times automatically
		
-- 	button btnAutoMarker "Auto Marker" width:180 height:30 tooltip:"Auto build base markers for selection." -- this will simply load a series of 'custom' expressions. I.e. clicking the load custom expressions button multiple times automatically		

	--//////////////////////////////////////////////////////////////////////////////
	-- 	FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////	

	fn disableUI = 
	( --this isnt working on first open now these are subrollouts.
-- 		btnAutoMarker.enabled = false
		btn_MergeGrip.enabled = false
-- 		btn_BuildWeaponBase.enabled = false
-- 		btn_BuildWeaponRig.enabled = false
		
-- 		subRollParts.btn_BuildParts.enabled = false	
-- 		subRollParts.chk_Ammo.enabled = false
-- 		subRollParts.chk_Bolt.enabled = false
-- 		subRollParts.chk_Breach.enabled = false
-- 		subRollParts.chk_Butt.enabled = false
-- 		subRollParts.chk_Cock.enabled = false
-- 		subRollParts.chk_Feed.enabled = false
-- 		subRollParts.chk_Hammer.enabled = false
-- 		subRollParts.chk_Handle.enabled = false
-- 		subRollParts.chk_Muzzle.enabled = false
-- 		subRollParts.chk_Projectile.enabled = false
-- 		subRollParts.chk_Safety.enabled = false
-- 		subRollParts.chk_Sights.enabled = false
-- 		subRollParts.chk_Trigger.enabled = false
-- 		subRollParts.chk_VFXEject.enabled = false		
-- 	
-- 		subRollAAP.btn_BuildAttachMents.enabled = false		
-- 		
-- 		subRollAAP.chk_AAPClip.enabled = false
-- 		subRollAAP.chk_AAPFlsh.enabled = false
-- 		subRollAAP.chk_AAPGrip.enabled = false
-- 		subRollAAP.chk_AAPLasr.enabled = false
-- 		subRollAAP.chk_AAPScop.enabled = false
-- 		subRollAAP.chk_AAPSeWp.enabled = false
-- 		subRollAAP.chk_AAPStck.enabled = false
-- 		subRollAAP.chk_AAPSupp.enabled = false
-- 		
-- 		subRollAAP.chk_AP_Bullet.enabled = false
-- 		subRollAAP.chk_AP_FLMuzzle.enabled = false
-- 		subRollAAP.chk_AP_Laser.enabled = false
-- 		subRollAAP.chk_AP_LsMuzzle.enabled = false
-- 		subRollAAP.chk_AP_Projectile.enabled = false
-- 		subRollAAP.chk_AP_SeCock.enabled = false
-- 		subRollAAP.chk_AP_SeMuzzle.enabled = false
-- 		subRollAAP.chk_AP_SeTrigger.enabled = false
-- 		subRollAAP.chk_AP_Stock.enabled = false
-- 		subRollAAP.chk_AP_SuMuzzle.enabled = false
-- 		subRollAAP.chk_AP_VFX_SeEject.enabled = false
-- 		subRollAAP.chk_AP_VFX_SuEject.enabled = false
	)
	
	fn enableUI = 
	(
		--this isnt working on first open now these are subrollouts.
-- 		btnAutoMarker.enabled = true
		btn_MergeGrip.enabled = true
-- 		btn_BuildWeaponBase.enabled = true
-- 		btn_BuildWeaponRig.enabled = true
		
-- 		subRollParts.btn_BuildParts.enabled = true	
-- 		subRollParts.chk_Ammo.enabled = true
-- 		subRollParts.chk_Bolt.enabled = true
-- 		subRollParts.chk_Breach.enabled = true
-- 		subRollParts.chk_Butt.enabled = true
-- 		subRollParts.chk_Cock.enabled = true
-- 		subRollParts.chk_Feed.enabled = true
-- 		subRollParts.chk_Hammer.enabled = true
-- 		subRollParts.chk_Handle.enabled = true
-- 		subRollParts.chk_Muzzle.enabled = true
-- 		subRollParts.chk_Projectile.enabled = true
-- 		subRollParts.chk_Safety.enabled = true
-- 		subRollParts.chk_Sights.enabled = true
-- 		subRollParts.chk_Trigger.enabled = true
-- 		subRollParts.chk_VFXEject.enabled = true		
-- 	
-- 		subRollAAP.btn_BuildAttachMents.enabled = true		
-- 		
-- 		subRollAAP.chk_AAPClip.enabled = true
-- 		subRollAAP.chk_AAPFlsh.enabled = true
-- 		subRollAAP.chk_AAPGrip.enabled = true
-- 		subRollAAP.chk_AAPLasr.enabled = true
-- 		subRollAAP.chk_AAPScop.enabled = true
-- 		subRollAAP.chk_AAPSeWp.enabled = true
-- 		subRollAAP.chk_AAPStck.enabled = true
-- 		subRollAAP.chk_AAPSupp.enabled = true
-- 		
-- 		subRollAAP.chk_AP_Bullet.enabled = true
-- 		subRollAAP.chk_AP_FLMuzzle.enabled = true
-- 		subRollAAP.chk_AP_Laser.enabled = true
-- 		subRollAAP.chk_AP_LsMuzzle.enabled = true
-- 		subRollAAP.chk_AP_Projectile.enabled = true
-- 		subRollAAP.chk_AP_SeCock.enabled = true
-- 		subRollAAP.chk_AP_SeMuzzle.enabled = true
-- 		subRollAAP.chk_AP_SeTrigger.enabled = true
-- 		subRollAAP.chk_AP_Stock.enabled = true
-- 		subRollAAP.chk_AP_SuMuzzle.enabled = true
-- 		subRollAAP.chk_AP_VFX_SeEject.enabled = true
-- 		subRollAAP.chk_AP_VFX_SuEject.enabled = true
		
	)


	--//////////////////////////////////////////////////////////////////////////////
	-- 	EVENTS
	--//////////////////////////////////////////////////////////////////////////////
	
	on weaponsUI open do
	(
		mrSKeleton2_UI.height = 620
		disableUI()
-- 		weaponsUI.rad_WeaponType.state = 2
		
		if weaponsUI.rad_WeaponType.state == 1 then
		(
			disableUI()
			gripNo = undefined					
		)
		else
		(
			enableUI()
			gripNo = weaponsUI.rad_WeaponType.state
		)		
	)
	
	on rad_WeaponType changed state do 
	(
		case (weaponsUI.rad_WeaponType.state) of
		(
			1:
				(
					disableUI()		
					gripNo = undefined			
					format ("gripNo set to "+(gripNo as string)+"\n")
				)
			2:
				(
					enableUI()
					gripNo = 2
					format ("gripNo set to "+(gripNo as string)+"\n")
				)
			3:
				(
					enableUI()
					gripNo = 3
					format ("gripNo set to "+(gripNo as string)+"\n")
				)
			4:
				(
					enableUI()
					gripNo = 4
					format ("gripNo set to "+(gripNo as string)+"\n")
				)
			5:				
				(
					enableUI()
					gripNo = 5
					format ("gripNo set to "+(gripNo as string)+"\n")
				)
			6:
				(
					enableUI()
					gripNo = 6
					format ("gripNo set to "+(gripNo as string)+"\n")
				)				
		)		
	)
	
	on btn_MergeGrip pressed do 
	(
		case (weaponsUI.rad_WeaponType.state) of
		(
			1:
				print "No Weapon Grip Mesh Merged"
			2:
				(
					format ("Attempting to merge "+(weapon_pistol_grip_mesh as string)+"\n")
					getFileFromP4 weapon_pistol_grip_mesh
-- 					--mergemaxfile weapon_pistol_grip_mesh #select
-- 					
-- 					gripData = #(
-- 						weapon_pistol_grip_mesh,
-- 						weapon_marker_file,
-- 						#(
-- 							#("Marker_SKEL_GripR", "PH_R_Hand")
-- 							)
-- 						)
										
					rsta_InitialiseWeaponGrip PistolData
				)
			3:
				(
					format ("Attempting to merge "+(weapon_rifle_grip_mesh as string)+"\n")
					getFileFromP4 weapon_rifle_grip_mesh
-- 					mergemaxfile weapon_rifle_grip_mesh #select
					rsta_InitialiseWeaponGrip RifleData
				)
			4:
				(
					format ("Attempting to merge "+(weapon_melee_grip_mesh as string)+"\n")
					getFileFromP4 weapon_melee_grip_mesh
-- 					mergemaxfile weapon_melee_grip_mesh #select
				)
			5:
				(
					format ("Attempting to merge "+(weapon_bow_grip_mesh as string)+"\n")
					getFileFromP4 weapon_bow_grip_mesh
-- 					mergemaxfile weapon_bow_grip_mesh #select
				)
			6:
				(
					format ("Attempting to merge "+(weapon_crossbow_grip_mesh as string)+"\n")
					getFileFromP4 weapon_crossbow_grip_mesh
-- 					mergemaxfile weapon_crossbow_grip_mesh #select
				)
		)				
	)
		
	on btnAutoMarker pressed do 
	(
		if gripNo == 4 then
		(
			--have to handle melee weapons differently as they only have 1 piece
			RSTA_buildWeaponBase gripNo
			
			weaponsUI.btn_BuildWeaponRig.enabled = true			
		)
		else
		(
			if selection.count != 0 then
			(
				obArray = selection as array

				RSTA_buildWeaponBase gripNo			
				
				for obj in obArray do 
				(
					if superclassof obj == GeometryClass then
					(
						--format ("Trying to rig "+obj.name+"\n")
						
						local componentName = undefined
						local findMeIndex = undefined
						for wcn in mrs_weaponComponentNames do 
						(
							findMe = findString obj.name wcn
							
							if findMe != undefined do 
							(
								componentName = wcn
								findMeIndex = findMe
							)
						)
						
						if componentName != undefined then
						(
							for weapData in mrs_weaponComponents do 
							(
								if weapData.componentName == componentName do
								(
									--ok we found the settings for this componentType
									for aap in weapData.WAPNodes do
									(
										--we need to derive the number form the current mesh if present
										--we should be able to do this by taking findMeIndex and counting from there to the end of obj.name
										local numeric = (substring obj.name (findMeIndex + componentName.count) -1)
										
										local aapNode = RTSA_buildWeaponAAP ("Marker_SKEL_"+aap) numeric
										
										local wapName = ("Marker_SKEL_"+"W"+(substring aap 2 -1))
										local wapNode = RTSA_buildWeaponAAP wapName numeric
											
										--now we need to transform the wapNode & aapNode
										
										local aapNodeDummy = getNodeByName ("Marker_Dummy_"+(substring aapNode.name 13 -1))
										aapNodeDummy.transform = obj.transform
										wapNode.transform = obj.transform
									)
								)
							)
						)						
					)
					else
					(
						format (obj.name+" not a valid type of object\n")
					)
				)
				
-- 				weaponsUI.btn_BuildWeaponRig.enabled = true
			)
			else
			(
				messagebox ("Please pick the weapon parts you want to rig."+"\n")
			)
		)
	)
	
	
	on btn_BuildWeaponBase pressed do 
	(
		RSTA_buildWeaponBase gripNo
	)
	

	
-- 	on btn_loadWeaponPart pressed do 
-- 	(
-- 		markerType = "Clip"
-- 		markerFileName = "X:/rdr3/tools/wildwest/data/Rigging/WeaponParts/WAPAAP_NodeMaster_Clip_1.mkr"
-- 		
-- 		rsta_LoadWeaponPart markerFileName 
-- 		
-- 	)
)

rollout propsUI "Props"  
(

	--//////////////////////////////////////////////////////////////////////////////
	-- 	VARIABLES
	--//////////////////////////////////////////////////////////////////////////////	
	
	local imagePath = (theWildWest+"script/3dsMax/Characters/Rigging/mrSkeleton_v2/images/")
	local seppBtn_Img = #(
		(imagePath+"seppBtn_Img.bmp")
		)	
	
		
	--//////////////////////////////////////////////////////////////////////////////
	-- 	CONTROLS
	--//////////////////////////////////////////////////////////////////////////////	
		
-- 	button btn_BuildPropRoot "Build Prop Root" width:180 height:30 tooltip:"Build Prop Root Markers at object."
		
-- 	button btn_BuildMarkersFromVerts "Build Markers from verts" width:180 height:30 tooltip:"Build Markers from selected verts."
		
-- 	button btn_AddNewMarker "Add New Marker" width:180 height:30 tooltip:"Add new marker as child of Main bone."
		
-- 	button btn_Sepp2 "" width:190 height:6 images:#(seppBtn_Img[1], undefined, 1, 1, 2, 1, 1, false)
		
-- 	button btn_GenPropSkelFromMarker "Generate Prop rig from Markers" width:180 height:30 tooltip:"Generate Rig from Markers."

-- 	button btn_Sepp3 "" width:190 height:6 images:#(seppBtn_Img[1], undefined, 1, 1, 2, 1, 1, false)	
		
	button btn_AutoSkin "AutoSkin" width:180 height:30 tooltip:"Automatically skin the selected mesh to the selected rig."
	
	button btn_SkinBrush "Skin Brush Tool" width:180 height:30 tooltip:"Open SkinBrush gui"

	button btn_OpenSchematicView "Open Schematic View" width:180 height:30 tooltip:"Open Schematic view"
	--//////////////////////////////////////////////////////////////////////////////
	-- 	FUNCTIONS
	--//////////////////////////////////////////////////////////////////////////////	

	--//////////////////////////////////////////////////////////////////////////////
	-- 	EVENTS
	--//////////////////////////////////////////////////////////////////////////////
	
	on propsUI open do
	(
		mrSKeleton2_UI.height = 620
	)
	
-- 	on btn_BuildPropRoot pressed do 
-- 	(
-- 		undoText = (btn_BuildPropRoot.text as string)
-- 		undo undoText on
-- 		(
-- 			if selection.count == 1 then
-- 			(	
-- 				initSel = selection as array
-- 				RSTA_buildPropRoot $ true true
-- 				select initSel
-- 			)
-- 			else
-- 			(
-- 				messagebox ("Please select ONE prop to build a rig for.\n") beep:true title:"WARNING!" 
-- 				format ("Please select ONE prop to build a rig for.\n")
-- 			)
-- 		)
-- 	)
-- 	
-- 	on btn_BuildMarkersFromVerts pressed do 
-- 	(
-- 		undoText = (btn_BuildMarkersFromVerts.text as string)
-- 		undo undoText on
-- 		(
-- 			parentNode = getNodeByName "*Main*"
-- 			if parentNode != undefined then
-- 			(
-- 				format ("Using "+(parentNode as string)+"\n")
-- 				RSTA_createDeformerAtVert parentNode
-- 			)
-- 			else
-- 			(
-- 				format ("Couldn't derive Main Bone.\n")
-- 			)
-- 		)
-- 	)
-- 	
-- 	
-- 	on btn_AddNewMarker pressed do
-- 	(
-- 		undoText = (btn_AddNewMarker.text as string)
-- 		undo undoText on 
-- 		(
-- 			if selection.count == 1 then
-- 			(	
-- 				obj = selection[1]		

-- 	-- 			mainNode = getNodeByName ("Marker_"+"P_"+obj.name+"_S_Main")
-- 				mainName = ("Marker_"+"Main_"+obj.name+"_P_S")
-- 				mainNode = getNodeByName mainName
-- 				
-- 				if mainNode != undefined then
-- 				(
-- 					markerName = ("Marker_SKEL_"+obj.name+"_P_S") 
-- 					markerName = RSTA_incrementObjectName markerName
-- 					marker = RSTA_buildMarkerObj markerName mainNode.position
-- 					RSTA_buildMarkerAttributes marker
-- 					marker.parent = mainNode
-- 					
-- 					marker.modifiers[#MrSkelAttrs].AlignWithMarker = false
-- 					marker.modifiers[#MrSkelAttrs].CreateAsPoint = true
-- 				)
-- 				else
-- 				(
-- 					format ("Cannot generate marker as we could not find a Main bone named: "+("P_"+obj.name+"_S_Main")+"\n")
-- 					messagebox ("Cannot generate marker as we could not find a Main bone named: "+("P_"+obj.name+"_S_Main")+"\n") beep:true title:"WARNING!"
-- 				)
-- 				
-- 				select obj
-- 			)
-- 			else
-- 			(
-- 				messagebox ("Please select ONE prop to build a rig for.\n") beep:true title:"WARNING!" 
-- 				format ("Please select ONE prop to build a rig for.\n")
-- 			)		
-- 		)
-- 	)
-- 		
-- 	on btn_GenPropSkelFromMarker pressed do 
-- 	(
-- 		undoText = (btn_GenPropSkelFromMarker.text as string)
-- 		undo undoText on 
-- 		(
-- 			if selection.count == 1 then
-- 			(	
-- 				obj = selection[1]					

-- 				start = timestamp()

-- 				rootName = ("Marker_Dummy_"+obj.name+"_P_S")
-- 				--rootObj = getNodeByName ("Marker_"+"P_"+obj.name+"_S_Dummy")
-- 				rootObj = getNodeByName rootName
-- 				
-- 				if rootObj != undefined then
-- 				(
-- 					RSTA_buildPropRoot $ false true --this will build the root of the rig so the gen skel from markers skips creation of these initial nodes
-- 				--clearListener()
-- 					if classof rootObj == Point then 
-- 					(
-- 						RSTA_generateSkelFromMarkers rootObj
-- 					)
-- 					else
-- 					(
-- 						format ("WARNING! "+"\n"+rootObj.name+" is not a Point object."+"\n"+"Aborting.")
-- 						messagebox ("WARNING! "+rootObj.name+" is not a Point object. Aborting.") beep:true
-- 					)

-- 					end = timeStamp()
-- 					format "Processing btn_GenSkelFromMarker took % seconds\n" ((end - start) / 1000.0)			
-- 				)
-- 				else
-- 				(
-- 					format ("Could not find "+rootName+". Aborting."+"\n")
-- 					messagebox ("Could not find "+rootName+". Aborting."+"\n")
-- 				)
-- 			)
-- 			else
-- 			(
-- 				messagebox ("Please select ONE prop to build a rig for.\n") beep:true title:"WARNING!" 
-- 				format ("Please select ONE prop to build a rig for.\n")				
-- 			)
-- 		)		
-- 	)	
	
	on btn_AutoSkin pressed do 
	(
		undoText = (btn_AutoSkin.text as string)
		undo undoText on 		
		(
			sela = selection as array
			if sela.count == 2 then
			(
				dummyObj = undefined
				meshObj = undefined
				for obj in sela do 
				(
					if (substring obj.name 1 5) == "Dummy" then
					(
						dummyObj = obj
					)
				)
				
				if dummyObj != undefined then
				(
					for obj in sela do 
					(
						if obj != dummyObj do
						(
							meshObj = obj
						)
					)
					
					format ("dummyObj: "+(dummyObj.name)+"\n")
					format ("meshObj: "+(meshObj.name)+"\n")
					
					RSTA_autoSkin meshObj dummyObj
				)
				else
				(
					format ("We cannot continue as we cannot find the Dummy."+"Have you generated the rig?"+"\n")
					messagebox ("We cannot continue as we cannot find the Dummy.\n"+"Have you generated the rig?") beep:true title:"WARNING!"
				)
			)
			else
			(
				format ("Please select ONLY your Mesh and the Rig Dummy.\n")
				messagebox ("Please select ONLY your Mesh and the Rig Dummy.\n") beep:true title:"WARNING!"
			)
		)
	)
	
	on btn_SkinBrush pressed do 
	(
		filein ped_skinbrush_script
	)
	
	on btn_OpenSchematicView pressed do 
	(
		schematicView.Open "Schematic View 1"
		actionMan.executeAction 5 "950"  -- Schematic View: Pan to Selected
	)	
)
--//////////////////////////////////////////////////////////////////////////////////////////////
--		MAIN
--//////////////////////////////////////////////////////////////////////////////////////////////

if configSuccess.count != 0 then
(
	format (configSuccess[1]+"\n")
)
else
(

	createDialog mrSKeleton2_UI width:mrSKeleton2_UIWidth height:mrSKeleton2_UIHeight style:#(#style_titlebar, #style_border, #style_sysmenu)
)
