--|----------------------------------------------------------------------------------------------------------
--|	File:		RSL_PES_SceneEditor
--|	Author:	Gavin Skinner @ Rockstar London
--|	Purpose:	Tags objects for the Payne Event System
--|----------------------------------------------------------------------------------------------------------
try (destroyDialog PES) catch()
global PES
------------------------------------------------------------------------------------------------------------
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\design\\RSL_PES_Enums.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\design\\RSL_PES_Attributes.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\design\\RSL_PES_Utils.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\design\\RSL_PES_SceneExporter.ms")
------------------------------------------------------------------------------------------------------------
-- Moved startup scripts to here to keep main RS DCC startup script folder clean
filein (RsConfigGetWildWestDir() + "script\\max\\rockstar_london\\startup\\pedattribs.ms")
---------------------------------------------------------------------------------------------


rollout PES " PES Scene Editor V2" width:600 height:704
(
	-- Paths
	local mapsPath = "X:\\payne\\payne_art\\Maps\\"
	local npcModelsPath = (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\design\\RSL_PES_NPC_MODEL_NAMES.txt")
	local doorModelsPath = (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\design\\RSL_PES_DOOR_MODEL_NAMES.txt")
	local vehicleModelsPath = (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\design\\RSL_PES_VEHICLE_MODEL_NAMES.txt")
	local exportPath_CO = "X:\\payne\\script\\dev\\coop\\"
	local exportPath_DM = "X:\\payne\\script\\dev\\code\\"
	local p4Path_CO = "//projects/payne/script/dev/coop/"
	local p4Path_DM = "//projects/payne/script/dev/code/"
	local exportPath
	local p4Path
	local scDefFile = "pes_declarations.sch"
	local scDataFile = "pes_imported_data.sch"
	local scConstFile = "pes_constants.sch"
	local scDataFile_SEV = "sev_imported_data.sch"
	local scConstFile_SEV = "sev_constants.sch"	
	-- Globals
	local rolloutMode = "Not Visible"
	local currentRollout = undefined
	local outDef = undefined
	local outData = undefined
	local outConst = undefined
	local levelInfo = undefined
	local intersect = undefined
	local intersectMin = undefined
	local painterCursor = undefined
	local checkpointOrder = undefined
	local xRef = undefined
	local stubViewerForm = undefined
	local stubViewerText = undefined
	local sceneValidated = false
	local validScanObjects = #()
	local selectionArray = #()
	local exportFailed = false
------------------------------------------------------------------------------------------------------------
	function dispatch_stubViewerForm_FormClosing s e = (
		print "test close"
		if stubViewerForm != undefined then (
			stubViewerForm = undefined
			stubViewerText = undefined
		)
	)
	function pes_ShowStubViewer = (
		if stubViewerForm == undefined then (
			stubViewerForm = dotNetObject "MaxCustomControls.MaxForm"
			dotnet.addEventHandler stubViewerForm "FormClosing" dispatch_stubViewerForm_FormClosing
			stubViewerForm.Size = dotNetObject "System.Drawing.Size" 800 1000
			stubViewerForm.MinimumSize = dotNetObject "System.Drawing.Size" 100 100
			stubViewerForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
			stubViewerForm.FormBorderStyle = (dotNetClass "System.Windows.Forms.FormBorderStyle").SizableToolWindow
			stubViewerForm.Name = "StubViewer"
			stubViewerForm.Text = "Stub Viewer"
			stubViewerText = dotNetObject "RichTextBox"
			stubViewerText.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
			stubViewerText.MultiLine = true
			stubViewerForm.Controls.Add stubViewerText
			stubViewerForm.ShowModeless()
		)
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_Trigger "Trigger Properties" width:568 height:249
	(
		function pesRollout_Trigger_UpdateEditBoxes leadObj = (
			pesRollout_Trigger.edt_LookSpline.text = leadObj.trigger_LookSpline
		)
		dropdownList ddl_Types "" pos:[40,8] width:112 height:21
		checkbox cbx_StartDisabled "Start Disabled" pos:[320,55] width:120 height:16
		checkbox cbx_LogShootEvents "Log Shoot Events" pos:[320,79] width:120 height:16
		spinner spn_Rotation "" pos:[227,16] width:70 height:16 range:[-180,180,0] scale:1
		label lbl3 "Type" pos:[8,11] width:32 height:16
		GroupBox grp1 "Flags" pos:[312,39] width:136 height:64
		label lbl_Rotation "Box Rotation" pos:[160,16] width:64 height:16
		edittext edt_ScriptResource "" pos:[136,40] width:160 height:16
		label lbl9 "Autorun Script (minus '.sc')" pos:[8,41] width:129 height:16
		label lbl5 "Associated Checkpoint" pos:[24,91] width:112 height:16
		label lbl_dep "# of Dependents:" pos:[8,120] width:88 height:16
		label lbl_num_dep "00000" pos:[102,120] width:40 height:16
		button btn_SelectDependents "Select" pos:[143,120] width:48 height:16
		dropdownList ddl_AttachedCP "" pos:[140,88] width:152 height:21
		label lbl7 "'Look Trigger' spline object" pos:[6,66] width:126 height:16
		edittext edt_LookSpline "" pos:[136,64] width:120 height:16
		pickbutton btn_PickLookSpline "Pick" pos:[264,64] width:40 height:16
		checkbox cbx_SEVplyEntered "On Player(s) Entered" pos:[376,127] width:128 height:16
		checkbox cbx_SEVplyLeft "On Player(s) Left" pos:[376,151] width:128 height:16
		checkbox cbx_SEVplyLookStart "On Player(s) Look Start" pos:[376,175] width:128 height:16
		checkbox cbx_SEVplyLookEnd "On Player(s) Look End" pos:[376,199] width:128 height:16
		GroupBox grp12 "SEV Bindings" pos:[312,111] width:208 height:112
		button btn_ProcPlyEntered "PROC" pos:[320,127] width:48 height:16
		button btn_ProcPlyLeft "PROC" pos:[320,151] width:48 height:16
		button btn_ProcPlyLookStart "PROC" pos:[320,175] width:48 height:16
		button btn_ProcPlyLookEnd "PROC" pos:[320,199] width:48 height:16
		pickbutton btn_AddToTrigGroup "Add Selection to Trigger Group" pos:[312,8] width:208 height:24
		on pesRollout_Trigger open do
		(
				--ddl_Types.items = pes_TRIGGER_TYPES
				ddl_Types.items = pes_HELPER_BOX_TYPE
				local StartDisabled_AllTheSame = true
				local LogShootEvents_AllTheSame = true
				local SEVplyEntered_AllTheSame = true
				local SEVplyLeft_AllTheSame = true
				local SEVplyLookStart_AllTheSame = true
				local SEVplyLookEnd_AllTheSame = true
				local leadObj = selection[1]
				for obj in selection do (
					if obj.trigger_StartDisabled != leadObj.trigger_StartDisabled then StartDisabled_AllTheSame = false
					if obj.trigger_LogShootEvents != leadObj.trigger_LogShootEvents then LogShootEvents_AllTheSame = false
					if obj.trigger_SEV_PlyEntered != leadObj.trigger_SEV_PlyEntered then SEVplyEntered_AllTheSame = false
					if obj.trigger_SEV_PlyLeft != leadObj.trigger_SEV_PlyLeft then SEVplyLeft_AllTheSame = false
					if obj.trigger_SEV_PlyLookStart != leadObj.trigger_SEV_PlyLookStart then SEVplyLookStart_AllTheSame = false
					if obj.trigger_SEV_PlyLookEnd != leadObj.trigger_SEV_PlyLookEnd then SEVplyLookEnd_AllTheSame = false
				)
				local cpBuff = #("")
				for i = 1 to checkpointOrder.count do (
					append cpBuff checkpointOrder[i]
				)
				ddl_AttachedCP.items = cpBuff
				pes_DDL_SetSelected ddl_AttachedCP leadObj.associatedCheckpoint ddl_AttachedCP.items
				pesRollout_Trigger_UpdateEditBoxes(leadObj)
				--pes_DDL_SetSelected ddl_Types leadObj.trigger_Type pes_TRIGGER_TYPES
				pes_DDL_SetSelected ddl_Types leadObj.trigger_HelperType pes_HELPER_BOX_TYPE
				edt_ScriptResource.text = leadObj.scriptResource
				if StartDisabled_AllTheSame then cbx_StartDisabled.state = leadObj.trigger_StartDisabled else cbx_StartDisabled.triState = 2
				if LogShootEvents_AllTheSame then cbx_LogShootEvents.state = leadObj.trigger_LogShootEvents else cbx_LogShootEvents.triState = 2
				if SEVplyEntered_AllTheSame then cbx_SEVplyEntered.state = leadObj.trigger_SEV_PlyEntered else cbx_SEVplyEntered.triState = 2
				if SEVplyLeft_AllTheSame then cbx_SEVplyLeft.state = leadObj.trigger_SEV_PlyLeft else cbx_SEVplyLeft.triState = 2
				if SEVplyLookStart_AllTheSame then cbx_SEVplyLookStart.state = leadObj.trigger_SEV_PlyLookStart else cbx_SEVplyLookStart.triState = 2
				if SEVplyLookEnd_AllTheSame then cbx_SEVplyLookEnd.state = leadObj.trigger_SEV_PlyLookEnd else cbx_SEVplyLookEnd.triState = 2
				if selection.count == 1 then (
					spn_Rotation.enabled = true
					--spn_Radius.enabled = true
					--lbl_Radius.enabled = true
					lbl_Rotation.enabled = true
					if leadObj.trigger_Type == "BOX" then (
						spn_Rotation.value = leadObj.rotation.z_rotation
						--spn_Radius.value = 0
						--spn_Radius.enabled = false
						--lbl_Radius.enabled = false
					) else (
						--spn_Radius.value = leadObj.radius
						spn_Rotation.value = 0
						spn_Rotation.enabled = false
						lbl_Rotation.enabled = false
					)
					lbl_dep.enabled = true
					lbl_num_dep.enabled = true
					lbl_num_dep.text = (selectionArray.count as string)
					btn_SelectDependents.enabled = true
				) else (
					spn_Rotation.enabled = false
					--spn_Radius.enabled = false
					--lbl_Radius.enabled = false
					lbl_Rotation.enabled = false
					lbl_dep.enabled = false
					lbl_num_dep.enabled = false
					lbl_num_dep.text = "0"
					btn_SelectDependents.enabled = false
				)
			)
		on ddl_Types selected sel do
		(
				for obj in selection do (
					--pes_ConvertTrigger obj pes_TRIGGER_TYPES[sel]
					obj.trigger_HelperType = pes_HELPER_BOX_TYPE[sel]
					pes_SetStandardColour obj
				)
			)
		on cbx_StartDisabled changed state do
		(
				for obj in selection do (
					obj.trigger_StartDisabled = state
				)
			)
		on cbx_LogShootEvents changed state do
		(
				for obj in selection do (
					obj.trigger_LogShootEvents = state
				)
			)
		on spn_Rotation changed val do
		(
					for obj in selection do (
						obj.rotation.z_rotation = spn_Rotation.value
					)
			)
		on edt_ScriptResource entered text do
		(
				for obj in selection do (
					obj.scriptResource = text
					)
			)
		on btn_SelectDependents pressed do
		(
				selectmore selectionArray
			)
		on ddl_AttachedCP selected sel do
		(
				for obj in selection do obj.associatedCheckpoint = ddl_AttachedCP.selected
			)
		on edt_LookSpline entered text do
		(
				for obj in selection do obj.trigger_LookSpline = text
			)
		on btn_PickLookSpline picked obj do
		(
				for objsel in selection do (
					objsel.trigger_LookSpline = obj.name
					pesRollout_Trigger_UpdateEditBoxes(selection[1])
				)
			)
		on cbx_SEVplyEntered changed state do
		(
					for obj in selection do (
						obj.trigger_SEV_PlyEntered = state
					)
				)
		on cbx_SEVplyLeft changed state do
		(
					for obj in selection do (
						obj.trigger_SEV_PlyLeft = state
					)
				)
		on cbx_SEVplyLookStart changed state do
		(
					for obj in selection do (
						obj.trigger_SEV_PlyLookStart = state
					)
				)
		on cbx_SEVplyLookEnd changed state do
		(
					for obj in selection do (
						obj.trigger_SEV_PlyLookEnd = state
					)
				)
		on btn_ProcPlyEntered pressed do
		(
					pes_ShowStubViewer()
					stubViewerText.Text = ""
					for obj in selection do (
						stubViewerText.Text = stubViewerText.Text + "\nPROC OnPlayerEntered_"
						stubViewerText.Text = stubViewerText.Text + obj.name
						stubViewerText.Text = stubViewerText.Text + "(SEV_BIND_DATA binding)\n"
						stubViewerText.Text = stubViewerText.Text + "\tSEV_EVENT_PED_INT ev = SEV_GET_EVENT_PED_INT()\n"
						stubViewerText.Text = stubViewerText.Text + "\tPUTS(\"** TRIGGER: OnPlayerEntered_" + obj.name + "\")\n"
						stubViewerText.Text = stubViewerText.Text + "ENDPROC\n"
					)
				)
		on btn_ProcPlyLeft pressed do
		(
					pes_ShowStubViewer()
					stubViewerText.Text = ""
					for obj in selection do (
						stubViewerText.Text = stubViewerText.Text + "\nPROC OnPlayerLeft_"
						stubViewerText.Text = stubViewerText.Text + obj.name
						stubViewerText.Text = stubViewerText.Text + "(SEV_BIND_DATA binding)\n"
						stubViewerText.Text = stubViewerText.Text + "\tSEV_EVENT_PED_INT ev = SEV_GET_EVENT_PED_INT()\n"
						stubViewerText.Text = stubViewerText.Text + "\tPUTS(\"** TRIGGER: OnPlayerLeft_" + obj.name + "\")\n"
						stubViewerText.Text = stubViewerText.Text + "ENDPROC\n"
					)
				)
		on btn_ProcPlyLookStart pressed do
		(
					pes_ShowStubViewer()
					stubViewerText.Text = ""
					for obj in selection do (
						stubViewerText.Text = stubViewerText.Text + "\nPROC OnPlayerLookStart_"
						stubViewerText.Text = stubViewerText.Text + obj.name
						stubViewerText.Text = stubViewerText.Text + "(SEV_BIND_DATA binding)\n"
						stubViewerText.Text = stubViewerText.Text + "\tSEV_EVENT_PED_INT ev = SEV_GET_EVENT_PED_INT()\n"
						stubViewerText.Text = stubViewerText.Text + "\tPUTS(\"** TRIGGER: OnPlayerLookStart_" + obj.name + "\")\n"
						stubViewerText.Text = stubViewerText.Text + "ENDPROC\n"
					)
				)
		on btn_ProcPlyLookEnd pressed do
		(
					pes_ShowStubViewer()
					stubViewerText.Text = ""
					for obj in selection do (
						stubViewerText.Text = stubViewerText.Text + "\nPROC OnPlayerLookEnd_"
						stubViewerText.Text = stubViewerText.Text + obj.name
						stubViewerText.Text = stubViewerText.Text + "(SEV_BIND_DATA binding)\n"
						stubViewerText.Text = stubViewerText.Text + "\tSEV_EVENT_PED_INT ev = SEV_GET_EVENT_PED_INT()\n"
						stubViewerText.Text = stubViewerText.Text + "\tPUTS(\"** TRIGGER: OnPlayerLookEnd_" + obj.name + "\")\n"
						stubViewerText.Text = stubViewerText.Text + "ENDPROC\n"
					)
				)
		on btn_AddToTrigGroup picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Trigger Group" then (
					local arr = pes_MakeArrayFromString obj.trigGroup_Members
					for sel in selection do appendifunique arr sel.name
					obj.trigGroup_Members = pes_MakeStringFromArray arr
				)
			)
		)
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_Pickup "Pickup Properties" width:344 height:112
	(
		function pesRollout_Trigger_UpdateEditBoxes leadObj = (
			pesRollout_Trigger.edt_AttachedCP.text = leadObj.associatedCheckpoint
		)
		dropdownList ddl_PickupType "" pos:[72,8] width:256 height:21
		label lbl22 "Pickup Type" pos:[7,11] width:64 height:16
		checkbox cbx_Fixed "Fixed" pos:[16,56] width:112 height:16
		checkbox cbx_Regenerates "Regenerates" pos:[16,80] width:120 height:16
		groupBox grp18 "Flags" pos:[8,40] width:160 height:64
		
		on pesRollout_Pickup open do
		(
			ddl_PickupType.items = pes_PICKUP_TYPE
			local leadObj = selection[1]
			pes_DDL_SetSelected ddl_PickupType leadObj.pickup_Type pes_PICKUP_TYPE
			local Fixed_AllTheSame = true
			local Regenerates_AllTheSame = true		
			for obj in selection do (
				if obj.pickup_Fixed != leadObj.pickup_Fixed then Fixed_AllTheSame = false
				if obj.pickup_Regenerates != leadObj.pickup_Regenerates then Regenerates_AllTheSame = false
			)
			if Fixed_AllTheSame then cbx_Fixed.state = leadObj.pickup_Fixed else cbx_Fixed.triState = 2
			if Regenerates_AllTheSame then cbx_Regenerates.state = leadObj.pickup_Regenerates else cbx_Regenerates.triState = 2
		)
		on ddl_PickupType selected sel do
		(
				for obj in selection do obj.pickup_Type = ddl_PickupType.selected
			)
		on cbx_Fixed changed state do
	(
				for obj in selection do (
				obj.pickup_Fixed = state
			)
		)
		on cbx_Regenerates changed state do
	(
				for obj in selection do (
				obj.pickup_Regenerates = state
			)
		)
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_NPC "NPC Properties" width:528 height:487
	(
		function pesRollout_NPC_UpdateEditBoxes leadObj = (
			pesRollout_NPC.edt_SpawnTrigger.text = leadObj.NPC_AttachedTrigger
			pesRollout_NPC.edt_AttachedMILO.text = leadObj.NPC_AttachedMILO
			pesRollout_NPC.edt_SpawnDestination.text = leadObj.NPC_SpawnDestination
			pesRollout_NPC.edt_DefensiveArea.text = leadObj.NPC_InitialTether
			pesRollout_NPC.edt_Reinforcement.text = leadObj.NPC_Reinforcement
		)
		dropdownList ddl_ModelName "" pos:[136,200] width:192 height:21
		dropdownList ddl_CombatRange "" pos:[136,72] width:192 height:21
		dropdownList ddl_CombatAbility "" pos:[136,40] width:192 height:21
		dropdownList ddl_CombatMovement "" pos:[136,104] width:192 height:21
		dropdownList ddl_WeaponType "" pos:[136,136] width:192 height:21
		dropdownList ddl_RelationshipGroup "" pos:[136,8] width:192 height:21
		checkbox cbx_BlockTempEvents "Block Temp Events" pos:[352,126] width:129 height:16
		checkbox cbx_AttachBulletCam "Attach BulletCam" pos:[352,280] width:112 height:16
		pickbutton btn_PickAttachedMILO "Pick" pos:[288,264] width:42 height:16
		pickbutton btn_PickSpawnTrigger "Pick" pos:[288,288] width:42 height:16
		pickbutton btn_PickDefensiveArea "Pick" pos:[288,336] width:42 height:16
		pickbutton btn_PickSpawnDest "Pick" pos:[288,312] width:42 height:16
		edittext edt_SpawnTrigger "" pos:[131,288] width:149 height:16
		edittext edt_AttachedMILO "" pos:[131,264] width:149 height:16
		edittext edt_SpawnDestination "" pos:[131,312] width:149 height:16
		edittext edt_DefensiveArea "" pos:[131,336] width:149 height:16
		label lbl55 "Model Name" pos:[68,202] width:64 height:16
		label lbl58 "Associated Checkpoint" pos:[19,235] width:112 height:16
		label lbl59 "Associated MILO" pos:[46,264] width:88 height:16
		label lbl60 "Spawned by Trigger" pos:[32,288] width:96 height:16
		label lbl61 "Post-spawn Destination" pos:[16,312] width:112 height:16
		label lbl62 "Initial Tether" pos:[68,336] width:64 height:16
		label lbl19 " Weapon Type" pos:[60,138] width:72 height:16
		label lbl20 " Combat Movement" pos:[39,106] width:93 height:16
		label lbl21 "  Combat Range" pos:[52,74] width:80 height:16
		label lbl22 "Combat Ability" pos:[60,42] width:72 height:16
		label lbl23 "Relationship Group" pos:[36,9] width:96 height:16
		label lbl12 "Spawn Delay" pos:[360,328] width:64 height:16
		label lbl13 "Starting Health" pos:[352,352] width:72 height:16
		GroupBox grp1 "Attributes" pos:[344,208] width:176 height:173
		GroupBox grp2 "Initial Move Task Flags" pos:[344,104] width:176 height:96
		checkbox cbx_StormPlayer "Ignore Navmesh" pos:[352,143] width:136 height:16
		checkbox cbx_SpawnSP "Spawn in Single Player" pos:[352,232] width:136 height:16
		checkbox cbx_SpawnMP "Spawn in Multiplayer" pos:[352,256] width:136 height:16
		spinner spn_SpawnDelay "" pos:[432,328] width:80 height:16 range:[0,90000,0] type:#integer scale:500
		spinner spn_StartingHealth "" pos:[432,352] width:80 height:16 range:[-1,200,-1] type:#integer scale:1
		dropdownList ddl_WeaponAddon "" pos:[136,168] width:192 height:21
		label lbl14 "Weapon Attachment" pos:[32,170] width:100 height:16
		pickbutton btn_PickReinforcement "Pick" pos:[288,360] width:42 height:16
		edittext edt_Reinforcement "" pos:[131,360] width:149 height:16
		label lbl15 "Reinforcement" pos:[56,360] width:75 height:16
		dropdownList ddl_AttachedCP "" pos:[136,232] width:192 height:21
		pickbutton btn_AddToGroup "Add Selection to Group" pos:[352,8] width:160 height:24
		GroupBox grp3 "Halt spawn while..." pos:[344,40] width:176 height:56
		label lblhalstdis "the player is under" pos:[350,56] width:96 height:16
		spinner spn_HaltSpawnDis "" pos:[440,56] width:42 height:16 range:[0,999,0] type:#integer scale:1
		label lbl35 "away and I would spawn on-screen" pos:[349,72] width:167 height:16
		label lbl36 "metres" pos:[486,56] width:32 height:16
		checkbox cbx_WalkMove "Walk, don't run" pos:[352,160] width:136 height:16
		checkbox cbx_SafetyTeleport "Safety Teleport" pos:[352,176] width:136 height:16
		checkbox cbx_RespawnAfterDeath "Respawn after death" pos:[352,304] width:150 height:12
		label lbl24 "New delay time (milliseconds) (-1 = never)" pos:[351,425] width:72 height:39
		spinner spn_DeleteCorpseDelay "" pos:[432,437] width:80 height:16 enabled:false range:[-1,90000,25000] type:#integer scale:500
		GroupBox grp19 "Corpse Deletion" pos:[344,388] width:176 height:86
		checkbox cbx_OverrideDeleteCorpse "Override default delay" pos:[352,404] width:150 height:12
		on pesRollout_NPC open do
		(
				ddl_ModelName.items = pes_MODEL_TYPE
				ddl_RelationshipGroup.items = pes_RELGROUP
				ddl_CombatMovement.items = pes_COMBAT_MOVEMENT
				ddl_CombatAbility.items = pes_COMBAT_ABILITY_LEVEL
				ddl_CombatRange.items = pes_COMBAT_RANGE
				ddl_WeaponType.items = pes_WEAPONTYPE
				ddl_WeaponAddon.items = pes_ATTACHMENT_TYPES
				local leadObj = selection[1]
				pes_DDL_SetSelected ddl_ModelName leadObj.NPC_ModelName pes_MODEL_TYPE
				pes_DDL_SetSelected ddl_RelationshipGroup leadObj.NPC_RelationshipGroup pes_RELGROUP
				pes_DDL_SetSelected ddl_CombatMovement leadObj.NPC_CombatMovement pes_COMBAT_MOVEMENT
				pes_DDL_SetSelected ddl_CombatAbility leadObj.NPC_CombatAbility pes_COMBAT_ABILITY_LEVEL
				pes_DDL_SetSelected ddl_CombatRange leadObj.NPC_CombatRange pes_COMBAT_RANGE
				pes_DDL_SetSelected ddl_WeaponType leadObj.NPC_WeaponType pes_WEAPONTYPE
				pes_DDL_SetSelected ddl_WeaponAddon leadObj.NPC_WeaponAddon pes_ATTACHMENT_TYPES
				local cpBuff = #("")
				for i = 1 to checkpointOrder.count do (
					append cpBuff checkpointOrder[i]
				)
				ddl_AttachedCP.items = cpBuff
				pes_DDL_SetSelected ddl_AttachedCP leadObj.associatedCheckpoint ddl_AttachedCP.items
				cbx_SpawnSP.state = leadObj.NPC_SpawnInSP
				cbx_SpawnMP.state = leadObj.NPC_SpawnInMP
				spn_SpawnDelay.value = leadObj.NPC_SpawnDelay
				spn_StartingHealth.value = leadObj.NPC_StartingHealth
				spn_HaltSpawnDis.value = leadObj.NPC_MinSpawnDistance
				spn_DeleteCorpseDelay.value = leadObj.NPC_DeleteCorpseDelay
				pesRollout_NPC_UpdateEditBoxes(leadObj)
				local SpawnSP_AllTheSame = true
				local SpawnMP_AllTheSame = true
				local AttachBullCam_AllTheSame = true
				local RespawnAfterDeath_AllTheSame = true
				local OverrideDeleteCorpse_AllTheSame = true
				local BlockTempEvents_AllTheSame = true
				local StormPlayer_AllTheSame = true
				local Walk_AllTheSame = true
				local SafetyTeleport_AllTheSame = true
				for obj in selection do (
					if obj.NPC_SpawnInSP != leadObj.NPC_SpawnInSP then SpawnSP_AllTheSame = false
					if obj.NPC_SpawnInMP != leadObj.NPC_SpawnInMP then SpawnMP_AllTheSame = false
					if obj.NPC_AttachBulletCam != leadObj.NPC_AttachBulletCam then AttachBullCam_AllTheSame = false
					if obj.NPC_RespawnAfterDeath != leadObj.NPC_RespawnAfterDeath then RespawnAfterDeath_AllTheSame = false
					if obj.NPC_OverrideDeleteCorpse != leadObj.NPC_OverrideDeleteCorpse then OverrideDeleteCorpse_AllTheSame = false
					if obj.NPC_BlockTempEvents != leadObj.NPC_BlockTempEvents then BlockTempEvents_AllTheSame = false
					if obj.NPC_StormPlayer != leadObj.NPC_StormPlayer then StormPlayer_AllTheSame = false
					if obj.NPC_WalkMove != leadObj.NPC_WalkMove then Walk_AllTheSame = false
					if obj.NPC_SafetyTeleport != leadObj.NPC_SafetyTeleport then SafetyTeleport_AllTheSame = false
				)
				if SpawnSP_AllTheSame then cbx_SpawnSP.state = leadObj.NPC_SpawnInSP else cbx_SpawnSP.triState = 2
				if SpawnMP_AllTheSame then cbx_SpawnMP.state = leadObj.NPC_SpawnInMP else cbx_SpawnMP.triState = 2
				if AttachBullCam_AllTheSame then cbx_AttachBulletCam.state = leadObj.NPC_AttachBulletCam else cbx_AttachBulletCam.triState = 2
				if RespawnAfterDeath_AllTheSame then cbx_RespawnAfterDeath.state = leadObj.NPC_RespawnAfterDeath else cbx_RespawnAfterDeath.triState = 2
				if OverrideDeleteCorpse_AllTheSame then
				(
					cbx_OverrideDeleteCorpse.state = leadObj.NPC_OverrideDeleteCorpse 
					spn_DeleteCorpseDelay.enabled = cbx_OverrideDeleteCorpse.state
				)
				else 
				(
					cbx_OverrideDeleteCorpse.triState = 2
					spn_DeleteCorpseDelay.enabled = false
				)
				if BlockTempEvents_AllTheSame then cbx_BlockTempEvents.state = leadObj.NPC_BlockTempEvents else cbx_BlockTempEvents.triState = 2
				if StormPlayer_AllTheSame then cbx_StormPlayer.state = leadObj.NPC_StormPlayer else cbx_StormPlayer.triState = 2
				if Walk_AllTheSame then cbx_WalkMove.state = leadObj.NPC_WalkMove else cbx_WalkMove.triState = 2
				if SafetyTeleport_AllTheSame then cbx_SafetyTeleport.state = leadObj.NPC_SafetyTeleport else cbx_SafetyTeleport.triState = 2
			)
		on ddl_ModelName selected sel do
		(
				for obj in selection do obj.NPC_ModelName = ddl_ModelName.selected
			)
		on ddl_CombatRange selected sel do
		(
				for obj in selection do obj.NPC_CombatRange = ddl_CombatRange.selected
			)
		on ddl_CombatAbility selected sel do
		(
				for obj in selection do obj.NPC_CombatAbility = ddl_CombatAbility.selected
			)
		on ddl_CombatMovement selected sel do
		(
				for obj in selection do obj.NPC_CombatMovement = ddl_CombatMovement.selected
			)
		on ddl_WeaponType selected sel do
		(
				for obj in selection do obj.NPC_WeaponType = ddl_WeaponType.selected
			)
		on ddl_RelationshipGroup selected sel do
		(
			for obj in selection do (
				obj.NPC_RelationshipGroup = ddl_RelationshipGroup.selected
				pes_SetStandardColour obj
			)
		)
		on cbx_BlockTempEvents changed state do
		(
				for obj in selection do obj.NPC_BlockTempEvents = state
			)
		on cbx_AttachBulletCam changed state do
		(
				for obj in selection do obj.NPC_AttachBulletCam = state
			)
		on btn_PickAttachedMILO picked obj do
		(
				for objsel in selection do (
					objsel.NPC_AttachedMILO = obj.name
					pesRollout_NPC_UpdateEditBoxes(selection[1])
				)
			)
		on btn_PickSpawnTrigger picked obj do
		(
				for objsel in selection do (
					objsel.NPC_AttachedTrigger = obj.name
					pesRollout_NPC_UpdateEditBoxes(selection[1])
				)
			)
		on btn_PickDefensiveArea picked obj do
		(
				for objsel in selection do (
					objsel.NPC_InitialTether = obj.name
					pesRollout_NPC_UpdateEditBoxes(selection[1])
				)
			)
		on btn_PickSpawnDest picked obj do
		(
				for objsel in selection do (
					objsel.NPC_SpawnDestination = obj.name
					pesRollout_NPC_UpdateEditBoxes(selection[1])
				)
			)
		on edt_SpawnTrigger entered text do
		(
				for objsel in selection do objsel.NPC_AttachedTrigger = text
			)
		on edt_AttachedMILO entered text do
		(
				for objsel in selection do objsel.NPC_AttachedMILO = text
			)
		on edt_SpawnDestination entered text do
		(
				for objsel in selection do objsel.NPC_SpawnDestination = text
			)
		on edt_DefensiveArea entered text do
		(
				for objsel in selection do objsel.NPC_InitialTether = text
			)
		on cbx_StormPlayer changed state do
		(
			for obj in selection do obj.NPC_StormPlayer = state
		)
		on cbx_SpawnSP changed state do
		(
				for obj in selection do obj.NPC_SpawnInSP = state
		)
		on cbx_SpawnMP changed state do
		(
				for obj in selection do obj.NPC_SpawnInMP = state
			)
		on spn_SpawnDelay changed val do
		(
			for obj in selection do obj.NPC_SpawnDelay = val
			)
		on spn_StartingHealth changed val do
		(
			for obj in selection do obj.NPC_StartingHealth = val
			)
		on ddl_WeaponAddon selected sel do
		(
				for obj in selection do obj.NPC_WeaponAddon = ddl_WeaponAddon.selected
			)
		on btn_PickReinforcement picked obj do
		(
				for objsel in selection do (
					objsel.NPC_Reinforcement = obj.name
					pesRollout_NPC_UpdateEditBoxes(selection[1])
				)
			)
		on edt_Reinforcement entered text do
		(
				for objsel in selection do objsel.NPC_Reinforcement = text
			)
		on ddl_AttachedCP selected sel do
		(
			for obj in selection do obj.associatedCheckpoint = ddl_AttachedCP.selected
			)
		on btn_AddToGroup picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Group" then (
					local arr = pes_MakeArrayFromString obj.group_Members
					for sel in selection do appendifunique arr sel.name
					obj.group_Members = pes_MakeStringFromArray arr
				)
			)
		)
		on spn_HaltSpawnDis changed val do
		(
			for objsel in selection do objsel.NPC_MinSpawnDistance = val
			)
		on cbx_WalkMove changed state do
		(
			for obj in selection do obj.NPC_WalkMove = state
		)
		on cbx_SafetyTeleport changed state do
		(
			for obj in selection do obj.NPC_SafetyTeleport = state
		)
		on cbx_RespawnAfterDeath changed state do
		(
				for obj in selection do obj.NPC_RespawnAfterDeath = state
			)
		on spn_DeleteCorpseDelay changed val do
		(
			for obj in selection do obj.NPC_DeleteCorpseDelay = val
			)
		on cbx_OverrideDeleteCorpse changed state do
		(
				spn_DeleteCorpseDelay.enabled = state
				for obj in selection do obj.NPC_OverrideDeleteCorpse = state
			)
	)
	------------------------------------------------------------------------------------------------------------
	rollout pesRollout_PlayerSpawnPoint "Player Spawn Point Properties" width:525 height:72
	(
		function pesRollout_PSP_UpdateEditBoxes leadObj = (
			pesRollout_PlayerSpawnPoint.edt_AttachedMILO.text = leadObj.CP_SpawnMILO1
		)
		edittext edt_AttachedMILO "" pos:[104,48] width:173 height:16
		pickbutton btn_PickAttachedMILO "Pick" pos:[285,48] width:42 height:16
		label lbl62 "Associated MILO" pos:[18,49] width:86 height:16
		label lbl2 "IMPORTANT NOTE:  This data is used only Mulitplayer mode.  Single player mode uses the attached checkpoint data." pos:[8,8] width:304 height:32
		
		pickbutton btn_AddToSpGroup "Add Selection to Spawn Group" pos:[356,9] width:160 height:24
		on pesRollout_PlayerSpawnPoint open do
		(
			local leadObj = selection[1]
			pesRollout_PSP_UpdateEditBoxes(leadObj)
		)
		on edt_AttachedMILO entered text do
		(
			for objsel in selection do objsel.CP_SpawnMILO1 = text
		)
		on btn_PickAttachedMILO picked obj do
		(
			for objsel in selection do (
				objsel.CP_SpawnMILO1 = obj.name
				pesRollout_PSP_UpdateEditBoxes(selection[1])
			)
		)
		on btn_AddToSpGroup picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Spawn Group" then (
					local arr = pes_MakeArrayFromString obj.spGroup_Members
					for sel in selection do appendifunique arr sel.name
					obj.spGroup_Members = pes_MakeStringFromArray arr
				)
			)
		)
	)
	------------------------------------------------------------------------------------------------------------
	rollout pesRollout_Territory "Territory Properties" width:525 height:107
	(
		function pesRollout_Territory_UpdateEditBoxes leadObj = (
			pesRollout_Territory.edt_TriggerGroup.text = leadObj.territory_TriggerGroup
			pesRollout_Territory.edt_Name.text = leadObj.territory_Name
			pesRollout_Territory.edt_BlipSprite.text = leadObj.territory_BlipSprite
			pesRollout_Territory.edt_Location.text = leadObj.GW_associatedLocation
		)
		edittext edt_TriggerGroup "" pos:[197,9] width:173 height:16
		pickbutton btn_PickTriggerGroup "Pick" pos:[378,9] width:42 height:16
		label lbl7 "Trigger Group" pos:[124,10] width:70 height:16
		
		edittext edt_Name "" pos:[197,32] width:173 height:16
		label lbl8 "In-game name (SHORT)" pos:[76,33] width:120 height:16
		
		edittext edt_BlipSprite "" pos:[197,55] width:173 height:16
		label lbl10 "Blip sprite (Use default for now)" pos:[44,56] width:153 height:17
		
		edittext edt_Location "" pos:[197,79] width:173 height:16
		label lbl18 "Associated Location" pos:[93,80] width:105 height:17
		
		pickbutton btn_PickLocation "Pick" pos:[377,79] width:42 height:16
		on pesRollout_Territory open do
		(
			local leadObj = selection[1]
			pesRollout_Territory_UpdateEditBoxes(leadObj)
		)
		on edt_TriggerGroup entered text do
		(
				for objsel in selection do objsel.territory_TriggerGroup = text
			)
		on btn_PickTriggerGroup picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Trigger Group" then (
					for objsel in selection do (
						objsel.territory_TriggerGroup = obj.name
						pesRollout_Territory_UpdateEditBoxes(selection[1])
					)
				)
			)
		)
		on btn_PickLocation picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Location" then (
					for objsel in selection do (
						objsel.GW_associatedLocation = obj.name
						pesRollout_Territory_UpdateEditBoxes(selection[1])
					)
				)
			)
		)
		on edt_Name entered text do
		(
				for objsel in selection do objsel.territory_Name = text
			)
		on edt_BlipSprite entered text do
		(
				for objsel in selection do objsel.territory_BlipSprite = text
			)
		on edt_Location entered text do
		(
				for objsel in selection do objsel.GW_associatedLocation = text
			)
	)
	------------------------------------------------------------------------------------------------------------
	rollout pesRollout_GWBomb "Bomb (Gang Wars) Properties" width:525 height:82
	(
		function pesRollout_GWBomb_UpdateEditBoxes leadObj = (
			pesRollout_GWBomb.edt_Name.text = leadObj.GW_Name
			pesRollout_GWBomb.edt_Location.text = leadObj.GW_associatedLocation
			pesRollout_GWBomb.edt_AssociatedMILO.text = leadObj.associatedMILO
		)
		edittext edt_Name "" pos:[197,8] width:173 height:16
		label lbl8 "In-game name (SHORT)" pos:[76,9] width:120 height:16
		edittext edt_AssociatedMILO "" pos:[196,54] width:174 height:16
		label lbl3 "Associated MILO" pos:[109,54] width:88 height:16
		edittext edt_Location "" pos:[197,31] width:173 height:16
		label lbl18 "Associated Location" pos:[93,32] width:105 height:17
		
		pickbutton btn_PickLocation "Pick" pos:[377,31] width:42 height:16
		
		on pesRollout_GWBomb open do
		(
			local leadObj = selection[1]
			pesRollout_GWBomb_UpdateEditBoxes(leadObj)
		)
		on edt_Name entered text do
		(
				for objsel in selection do objsel.GW_Name = text
			)
		on edt_AssociatedMILO entered text do
		(
			for obj in selection do obj.associatedMILO = text
			pesRollout_GWBomb_UpdateEditBoxes selection[1]
		)
		on edt_Location entered text do
		(
				for objsel in selection do objsel.GW_associatedLocation = text
			)
		on btn_PickLocation picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Location" then (
					for objsel in selection do (
						objsel.GW_associatedLocation = obj.name
						pesRollout_GWBomb_UpdateEditBoxes(selection[1])
					)
				)
			)
		)
	)
	------------------------------------------------------------------------------------------------------------
	rollout pesRollout_GWEscape "Escape Point (Gang Wars) Properties" width:525 height:56
	(
		function pesRollout_GWEscape_UpdateEditBoxes leadObj = (
			pesRollout_GWEscape.edt_Location.text = leadObj.GW_associatedLocation
			pesRollout_GWEscape.edt_AssociatedMILO.text = leadObj.associatedMILO
		)
		
		edittext edt_Location "" pos:[197,9] width:173 height:16
		label lbl18 "Associated Location" pos:[93,10] width:105 height:17
		edittext edt_AssociatedMILO "" pos:[196,29] width:174 height:16
		label lbl3 "Associated MILO" pos:[109,29] width:88 height:16
		
		pickbutton btn_PickLocation "Pick" pos:[377,9] width:42 height:16
		
		on pesRollout_GWEscape open do
		(
			local leadObj = selection[1]
			pesRollout_GWEscape_UpdateEditBoxes(leadObj)
		)
		on edt_Location entered text do
		(
			for objsel in selection do objsel.GW_associatedLocation = text
		)
		on edt_AssociatedMILO entered text do
		(
			for obj in selection do obj.associatedMILO = text
			pesRollout_GWEscape_UpdateEditBoxes selection[1]
		)
		on btn_PickLocation picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Location" then (
					for objsel in selection do (
						objsel.GW_associatedLocation = obj.name
						pesRollout_GWEscape_UpdateEditBoxes(selection[1])
					)
				)
			)
		)
	)
	------------------------------------------------------------------------------------------------------------
	rollout pesRollout_GWPickup "Pickup (Gang Wars) Properties" width:525 height:37
	(
		function pesRollout_GWPickup_UpdateEditBoxes leadObj = (
			pesRollout_GWPickup.edt_Location.text = leadObj.GW_associatedLocation
			pesRollout_GWPickup.edt_AssociatedMILO.text = leadObj.associatedMILO
		)
		
		edittext edt_Location "" pos:[197,9] width:173 height:16
		label lbl18 "Associated Location" pos:[93,10] width:105 height:17
		edittext edt_AssociatedMILO "" pos:[196,29] width:174 height:16
		label lbl3 "Associated MILO" pos:[109,29] width:88 height:16
		
		pickbutton btn_PickLocation "Pick" pos:[377,9] width:42 height:16
		
		on pesRollout_GWPickup open do
		(
			local leadObj = selection[1]
			pesRollout_GWPickup_UpdateEditBoxes(leadObj)
		)
		on edt_Location entered text do
		(
			for objsel in selection do objsel.GW_associatedLocation = text
		)
		on edt_AssociatedMILO entered text do
		(
			for obj in selection do obj.associatedMILO = text
			pesRollout_GWPickup_UpdateEditBoxes selection[1]
		)
		on btn_PickLocation picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Location" then (
					for objsel in selection do (
						objsel.GW_associatedLocation = obj.name
						pesRollout_GWPickup_UpdateEditBoxes(selection[1])
					)
				)
			)
		)
	)
	------------------------------------------------------------------------------------------------------------
	rollout pesRollout_Location "Location Properties" width:525 height:81
	(
		label lbl10 "Locations don't have any properties of their own" pos:[8,7] width:231 height:17
	)
	------------------------------------------------------------------------------------------------------------
	rollout pesRollout_MoveDestination "Move Destination Properties" width:344 height:32
	(
		function pesRollout_MoveDest_UpdateEditBoxes leadObj = (
			pesRollout_MoveDestination.edt_NextDest.text = leadObj.NPC_SpawnDestination
		)
		edittext edt_NextDest "" pos:[104,8] width:173 height:16
		pickbutton btn_PickNextDest "Pick" pos:[285,8] width:42 height:16
		label lbl62 "Next Destination" pos:[18,9] width:78 height:16
		
		on pesRollout_MoveDestination open do
		(
			local leadObj = selection[1]
			pesRollout_MoveDest_UpdateEditBoxes(leadObj)
		)
		on edt_NextDest entered text do
		(
				for objsel in selection do objsel.NPC_SpawnDestination = text
			)
		on btn_PickNextDest picked obj do
		(
				for objsel in selection do (
					objsel.NPC_SpawnDestination = obj.name
					pesRollout_MoveDest_UpdateEditBoxes(selection[1])
				)
			)
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_Vehicle "Vehicle Properties" width:448 height:152
	(
		function pesRollout_Vehicle_UpdateEditBoxes leadObj = (
			pesRollout_Vehicle.edt_Passenger1.text = leadObj.vehicle_Passenger1
			pesRollout_Vehicle.edt_Passenger2.text = leadObj.vehicle_Passenger2
			pesRollout_Vehicle.edt_Passenger3.text = leadObj.vehicle_Passenger3
			pesRollout_Vehicle.edt_Passenger4.text = leadObj.vehicle_Passenger4
		)
		dropdownList ddl_VehicleType "Vehicle Type" pos:[8,8] width:144 height:40
		label lbl3 "Passenger list (1st slot is driver)" pos:[189,8] width:152 height:16
		edittext edt_Passenger1 "" pos:[184,32] width:136 height:16
		edittext edt_Passenger2 "" pos:[184,56] width:136 height:16
		edittext edt_Passenger3 "" pos:[184,80] width:136 height:16
		edittext edt_Passenger4 "" pos:[184,104] width:136 height:16
		pickbutton btn_PickPassenger1 "Pick" pos:[328,32] width:40 height:16
		pickbutton btn_PickPassenger2 "Pick" pos:[328,56] width:40 height:16
		pickbutton btn_PickPassenger3 "Pick" pos:[328,80] width:40 height:16
		pickbutton btn_PickPassenger4 "Pick" pos:[328,104] width:40 height:16
		dropdownList ddl_AttachedCP "Associated Checkpoint" pos:[8,56] width:144 height:40
		on pesRollout_Vehicle open do
		(
			ddl_VehicleType.items = pes_VEHICLE_TYPE
			local leadObj = selection[1]
			pesRollout_Vehicle_UpdateEditBoxes(selection[1])
			pes_DDL_SetSelected ddl_VehicleType leadObj.vehicle_Type pes_VEHICLE_TYPE
			local cpBuff = #("")
			for i = 1 to checkpointOrder.count do (
				append cpBuff checkpointOrder[i]
			)
			ddl_AttachedCP.items = cpBuff
			pes_DDL_SetSelected ddl_AttachedCP leadObj.associatedCheckpoint ddl_AttachedCP.items
			
			if selection.count > 1 then (
				ddl_VehicleType.enabled = false
				edt_Passenger1.enabled = false
				edt_Passenger2.enabled = false
				edt_Passenger3.enabled = false
				edt_Passenger4.enabled = false
				btn_PickPassenger1.enabled = false
				btn_PickPassenger2.enabled = false
				btn_PickPassenger3.enabled = false
				btn_PickPassenger4.enabled = false
			) else (
				ddl_VehicleType.enabled = true
				edt_Passenger1.enabled = true
				edt_Passenger2.enabled = true
				edt_Passenger3.enabled = true
				edt_Passenger4.enabled = true
				btn_PickPassenger1.enabled = true
				btn_PickPassenger2.enabled = true
				btn_PickPassenger3.enabled = true
				btn_PickPassenger4.enabled = true
			)
		)
		on ddl_VehicleType selected sel do
		(
			for obj in selection do obj.vehicle_Type = ddl_VehicleType.selected
			)
		on edt_Passenger1 entered text do
		(
			for objsel in selection do objsel.vehicle_Passenger1 = text
			)
		on edt_Passenger2 entered text do
		(
			for objsel in selection do objsel.vehicle_Passenger2 = text
			)
		on edt_Passenger3 entered text do
		(
			for objsel in selection do objsel.vehicle_Passenger3 = text
			)
		on edt_Passenger4 entered text do
		(
			for objsel in selection do objsel.vehicle_Passenger4 = text
			)
		on btn_PickPassenger1 picked obj do
		(
				for objsel in selection do (
				objsel.vehicle_Passenger1 = obj.name
				pesRollout_Vehicle_UpdateEditBoxes(selection[1])
			)
			)
		on btn_PickPassenger2 picked obj do
		(
				for objsel in selection do (
				objsel.vehicle_Passenger2 = obj.name
				pesRollout_Vehicle_UpdateEditBoxes(selection[1])
			)
			)
		on btn_PickPassenger3 picked obj do
		(
				for objsel in selection do (
				objsel.vehicle_Passenger3 = obj.name
				pesRollout_Vehicle_UpdateEditBoxes(selection[1])
			)
			)
		on btn_PickPassenger4 picked obj do
		(
				for objsel in selection do (
				objsel.vehicle_Passenger4 = obj.name
				pesRollout_Vehicle_UpdateEditBoxes(selection[1])
			)
			)
		on ddl_AttachedCP selected sel do
		(
			for obj in selection do obj.associatedCheckpoint = ddl_AttachedCP.selected
			)
	)
------------------------------------------------------------------------------------------------------------
	function pes_NudgeCPsOrder lbx moveUp = (
		local index = lbx.selection
		local maxcount = lbx.items.count
		local list = lbx.items
		if moveUp then (
			if index <= 1 then return 0
			else (
				local destSlot = list[index-1]
				list[index-1] = list[index]
				list[index] = destSlot
				lbx.items = list
				lbx.selection = index-1
			)
		) else (
			if index >= maxcount then return 0
			local destSlot = list[index+1]
			list[index+1] = list[index]
			list[index] = destSlot
			lbx.items = list
			lbx.selection = index+1
		)
		checkpointOrder = lbx.items
		pes_StoreCheckpointOrder()
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_Checkpoint "Checkpoint Properties" width:680 height:296
	(
		function pesRollout_Checkpoint_UpdateEditBoxes leadObj = (
			pesRollout_Checkpoint.edt_XMLName.text = leadObj.CP_Name
			pesRollout_Checkpoint.edt_TriggeredBy.text = leadObj.associatedTrigger
			pesRollout_Checkpoint.edt_P1spawn.text = leadObj.CP_SpawnPlayer1
			pesRollout_Checkpoint.edt_P2spawn.text = leadObj.CP_SpawnPlayer2
			pesRollout_Checkpoint.edt_P1milo.text = leadObj.CP_SpawnMILO1
			pesRollout_Checkpoint.edt_P2milo.text = leadObj.CP_SpawnMILO2
			pesRollout_Checkpoint.edt_ObjectiveString.text = leadObj.CP_ObjectiveString
		)
		label lbl11 "Activation Trigger" pos:[24,64] width:88 height:16
		pickbutton btn_PickTriggeredBy "Pick" pos:[296,64] width:40 height:16
		edittext edt_TriggeredBy "" pos:[112,64] width:176 height:16
		label lbl2 "P1 Associated MILO" pos:[12,120] width:100 height:16
		pickbutton btn_PickP1milo "Pick" pos:[296,120] width:40 height:16
		edittext edt_P1milo "" pos:[112,120] width:176 height:16
		label lbl3 "P1 Spawn Point" pos:[32,96] width:80 height:16
		pickbutton btn_PickP1spawn "Pick" pos:[296,96] width:40 height:16
		edittext edt_P1spawn "" pos:[112,96] width:176 height:16
		label lbl4 "P2 Spawn Point" pos:[32,152] width:80 height:16
		pickbutton btn_PickP2spawn "Pick" pos:[296,152] width:40 height:16
		edittext edt_P2spawn "" pos:[112,152] width:176 height:16
		label lbl9 "P2 Associated MILO" pos:[11,176] width:103 height:16
		pickbutton btn_PickP2milo "Pick" pos:[296,176] width:40 height:16
		edittext edt_P2milo "" pos:[112,176] width:176 height:16
		label lbl6 "XML Entry Name" pos:[30,8] width:80 height:16
		edittext edt_XMLName "" pos:[112,8] width:176 height:16
		edittext edt_ObjectiveString "" pos:[112,32] width:176 height:16
		label lbl20 "Objective String" pos:[33,32] width:80 height:16
		on pesRollout_Checkpoint open do
		(
				local leadObj = selection[1]
				pesRollout_Checkpoint_UpdateEditBoxes(leadObj)
			)
		on btn_PickTriggeredBy picked obj do
		(
				for objsel in selection do (
				objsel.associatedTrigger = obj.name
				pesRollout_Checkpoint_UpdateEditBoxes(selection[1])
				)
			)
		on edt_TriggeredBy entered text do
			( for objsel in selection do objsel.associatedTrigger = text )
		on btn_PickP1milo picked obj do
		(
				for objsel in selection do (
				objsel.CP_SpawnMILO1 = obj.name
				pesRollout_Checkpoint_UpdateEditBoxes(selection[1])
				)
			)
		on edt_P1milo entered text do
			( for objsel in selection do objsel.CP_SpawnMILO1 = text )
		on btn_PickP1spawn picked obj do
		(
				for objsel in selection do (
				objsel.CP_SpawnPlayer1 = obj.name
				pesRollout_Checkpoint_UpdateEditBoxes(selection[1])
				)
			)
		on edt_P1spawn entered text do
			( for objsel in selection do objsel.CP_SpawnPlayer1 = text )
		on btn_PickP2spawn picked obj do
		(
				for objsel in selection do (
				objsel.CP_SpawnPlayer2 = obj.name
				pesRollout_Checkpoint_UpdateEditBoxes(selection[1])
				)
			)
		on edt_P2spawn entered text do
			( for objsel in selection do objsel.CP_SpawnPlayer2 = text )
		on btn_PickP2milo picked obj do
		(
				for objsel in selection do (
				objsel.CP_SpawnMILO2 = obj.name
				pesRollout_Checkpoint_UpdateEditBoxes(selection[1])
				)
			)
		on edt_P2milo entered text do
			( for objsel in selection do objsel.CP_SpawnMILO2 = text )
		on edt_XMLName entered text do
			( for objsel in selection do objsel.CP_Name = text )
		on edt_ObjectiveString entered text do
			( for objsel in selection do objsel.CP_ObjectiveString = text )
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_EmptySelection "Level Properties" width:344 height:272
	(
		listbox lbx_CPs "" pos:[8,64] width:168 height:13
		button btn_MoveUp "Move Up" pos:[8,240] width:80 height:24
		button btn_MoveDown "Move Down" pos:[96,240] width:80 height:24
		button btn_RefreshCPList "Refresh List" pos:[8,32] width:80 height:24 enabled:true
		label lbl1 "Checkpoint Order:" pos:[8,8] width:88 height:16
		button btn_ExportXML "Export XML" pos:[96,32] width:80 height:24
		
		on pesRollout_EmptySelection open do
		(
			if checkpointOrder != undefined then lbx_CPs.items = checkpointOrder
		)
		on lbx_CPs doubleClicked sel do (
			clearSelection()
			obj = pes_GetObject(lbx_CPs.items[sel])
			if obj != undefined then select obj
		)
		on btn_MoveUp pressed do
		(
				pes_NudgeCPsOrder lbx_CPs true
			)
		on btn_MoveDown pressed do
		(
				pes_NudgeCPsOrder lbx_CPs false
			)
		on btn_RefreshCPList pressed do
		(
				lbx_CPs.items = #()
				checkpointOrder = #()
				levelInfo.levelInfo_CPsOrder = ""
				pes_ParseCheckpointOrder()
				lbx_CPs.items = checkpointOrder
				lbx_CPs.selection = 1
			)
		on btn_ExportXML pressed do
		(
				local filename = "X:\\payne\\build\\dev\\common\\data\\levels\\"
				filename = append filename (append levelInfo.levelInfo_Name "\\checkpoints.xml")
				local P4_filename = "//projects/payne/build/dev/common/data/levels/"
				P4_filename = append P4_filename (append levelInfo.levelInfo_Name "/checkpoints.xml")
				DOSCommand("p4 edit " + P4_filename)
				local out = undefined
				if not doesFileExist filename then
					out = createFile filename
				else (
					out = openFile filename mode:"r+"
					if out == undefined then messageBox "File does not exist or not checked out."
				)
				if out != undefined then (
					close out
					out = openFile filename mode:"w+"
					format "<checkpoints>\n" to:out
					local arr_Checkpoint = #()
					for objc in rootnode.children do (
						if pes_IsTaggedAsPES objc then (
							if objc.pesType == "Checkpoint" then (
								if objc.CP_Name.count > 0 then append arr_Checkpoint objc
							)
						)
					)
					local sortedCPs = #()
					for str in checkpointOrder do (
						for obj in arr_Checkpoint do (
							if obj.name == str then append sortedCPs obj
						)
					)
					for i = 1 to sortedCPs.count do (
						local obj = sortedCPs[i]
						format "\t<checkpoint id=\"%\" name=\"%\" />\n" (i-1) obj.CP_Name to:out
					)
					format "</checkpoints>\n" to:out
					close out
				)
			)
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_Group "Group Properties" width:492 height:264
	(
		function pesRollout_Group_UpdateEditBoxes leadObj = (
			pesRollout_Group.edt_SpawnTrigger.text = leadObj.associatedTrigger
			pesRollout_Group.edt_TriggerNoSpawn.text = leadObj.group_TriggerNoSpawn
			pesRollout_Group.edt_TriggerGpNoSpawn.text = leadObj.group_TriggerGpNoSpawn
		)
		listbox lbx_Members "" pos:[8,32] width:136 height:14
		button btn_RemoveMembers "Remove Selected" pos:[8,232] width:136 height:24
		checkbox cbx_BulletCam "Bullet Cam on Last Death" pos:[152,101] width:144 height:16
		label lbl18 "Members:" pos:[8,8] width:56 height:16
		label lbl_MemberCount "0000" pos:[64,8] width:32 height:16
		button btn_SelectMembers "Select" pos:[96,8] width:48 height:16
		edittext edt_SpawnTrigger "" pos:[293,32] width:134 height:16
		label lbl22 "Spawned by Trigger" pos:[152,32] width:96 height:16
		pickbutton btn_PickSpawnTrigger "Pick" pos:[435,32] width:48 height:16
		label lbl4 "Deny-Spawn Trigger (DMW)" pos:[152,55] width:142 height:16
		edittext edt_TriggerNoSpawn "" pos:[293,55] width:134 height:16
		edittext edt_TriggerGpNoSpawn "" pos:[293,77] width:134 height:16
		pickbutton btn_PickTriggerNoSpawn "Pick" pos:[435,55] width:48 height:16
		pickbutton btn_PickTriggerGpNoSpawn "Pick" pos:[435,77] width:48 height:16
		label lbl5 "---------- Trigger Group (DMW)" pos:[152,77] width:142 height:16
		on pesRollout_Group open do
		(
			lbx_Members.items = pes_MakeArrayFromString selection[1].group_Members
			lbl_MemberCount.text = (lbx_Members.items.count as string)
			pesRollout_Group_UpdateEditBoxes(selection[1])
			cbx_BulletCam.state = selection[1].group_BulletCam
		)
		on btn_RemoveMembers pressed do
		(
					if lbx_Members.selection > 0 do (
						local arr = pes_MakeArrayFromString selection[1].group_Members
						deleteitem arr lbx_Members.selection
						selection[1].group_Members = pes_MakeStringFromArray arr
						lbx_Members.items = arr
					)
				)
		on cbx_BulletCam changed state do
		(
					if state == true then
						selection[1].group_BulletCam = true
					else
						selection[1].group_BulletCam = false
				)
		on btn_SelectMembers pressed do
		(
					local obj = selection[1]
					clearSelection()
					if lbx_Members.selection > 0 do (
						local arr = pes_MakeArrayFromString obj.group_Members
						local selarr = #()
						for str in arr do (
							for selobj in rootnode.children do (
								if str == selobj.name then append selarr selobj
							)
						)
						select selarr
					)
				)
		on edt_SpawnTrigger entered text do
		(
					for objsel in selection do objsel.associatedTrigger = text	
				)
		on btn_PickSpawnTrigger picked obj do
		(
					for objsel in selection do (
					objsel.associatedTrigger = obj.name
					pesRollout_Group_UpdateEditBoxes(selection[1])
					)
				)
		on edt_TriggerNoSpawn entered text do
		(
					for objsel in selection do objsel.group_TriggerNoSpawn = text	
				)
		on edt_TriggerGpNoSpawn entered text do
		(
					for objsel in selection do objsel.group_TriggerGpNoSpawn = text	
				)
		on btn_PickTriggerNoSpawn picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Trigger" then (
					for objsel in selection do (
					objsel.group_TriggerNoSpawn = obj.name
					pesRollout_Group_UpdateEditBoxes(selection[1])
					)
				)
			)
		)
		on btn_PickTriggerGpNoSpawn picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Trigger Group" then (
					for objsel in selection do (
					objsel.group_TriggerGpNoSpawn = obj.name
					pesRollout_Group_UpdateEditBoxes(selection[1])
					)
				)
			)
		)
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_spGroup "Spawn Group Properties" width:456 height:264
	(
		function pesRollout_spGroup_UpdateEditBoxes leadObj = (
			pesRollout_spGroup.edt_Location.text = leadObj.GW_associatedLocation
		)
		
		listbox lbx_Members "" pos:[8,32] width:136 height:14
		button btn_RemoveMembers "Remove Selected" pos:[8,232] width:136 height:24
		label lbl18 "Members:" pos:[8,8] width:56 height:16
		label lbl_MemberCount "0000" pos:[64,8] width:32 height:16
		button btn_SelectMembers "Select" pos:[96,8] width:48 height:16
				
		edittext edt_Location "" pos:[197,30] width:173 height:16
		label lbl19 "Associated Location" pos:[203,13] width:105 height:17
		
		pickbutton btn_PickLocation "Pick" pos:[377,30] width:42 height:16
		
		on pesRollout_spGroup open do
		(
			lbx_Members.items = pes_MakeArrayFromString selection[1].spGroup_Members
			lbl_MemberCount.text = (lbx_Members.items.count as string)
			local leadObj = selection[1]
			pesRollout_spGroup_UpdateEditBoxes(leadObj)
		)
		on btn_RemoveMembers pressed do
		(
					if lbx_Members.selection > 0 do (
						local arr = pes_MakeArrayFromString selection[1].spGroup_Members
						deleteitem arr lbx_Members.selection
						selection[1].spGroup_Members = pes_MakeStringFromArray arr
						lbx_Members.items = arr
					)
				)
		on btn_SelectMembers pressed do
		(
					local obj = selection[1]
					clearSelection()
					if lbx_Members.selection > 0 do (
						local arr = pes_MakeArrayFromString obj.spGroup_Members
						local selarr = #()
						for str in arr do (
							for selobj in rootnode.children do (
								if str == selobj.name then append selarr selobj
							)
						)
						select selarr
					)
				)
		on edt_Location entered text do
		(
				for objsel in selection do objsel.GW_associatedLocation = text
			)
		on btn_PickLocation picked obj do
		(
			if pes_IsTaggedAsPES obj then (
				if obj.pesType == "Location" then (
					for objsel in selection do (
						objsel.GW_associatedLocation = obj.name
						pesRollout_spGroup_UpdateEditBoxes(selection[1])
					)
				)
			)
		)
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_trigGroup "Trigger Group Properties" width:456 height:264
	(
		listbox lbx_Members "" pos:[8,32] width:136 height:14
		button btn_RemoveMembers "Remove Selected" pos:[8,232] width:136 height:24
		label lbl18 "Members:" pos:[8,8] width:56 height:16
		label lbl_MemberCount "0000" pos:[64,8] width:32 height:16
		button btn_SelectMembers "Select" pos:[96,8] width:48 height:16
		on pesRollout_trigGroup open do
		(
			lbx_Members.items = pes_MakeArrayFromString selection[1].trigGroup_Members
			lbl_MemberCount.text = (lbx_Members.items.count as string)
		)
		on btn_RemoveMembers pressed do
		(
					if lbx_Members.selection > 0 do (
						local arr = pes_MakeArrayFromString selection[1].trigGroup_Members
						deleteitem arr lbx_Members.selection
						selection[1].trigGroup_Members = pes_MakeStringFromArray arr
						lbx_Members.items = arr
					)
				)
		on btn_SelectMembers pressed do
		(
					local obj = selection[1]
					clearSelection()
					if lbx_Members.selection > 0 do (
						local arr = pes_MakeArrayFromString obj.trigGroup_Members
						local selarr = #()
						for str in arr do (
							for selobj in rootnode.children do (
								if str == selobj.name then append selarr selobj
							)
						)
						select selarr
					)
				)
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_StandardDoor "Door Properties" width:376 height:144
	(
		function pesRollout_StandardDoor_UpdateEditBoxes leadObj = (
			pesRollout_StandardDoor.edt_AssociatedMILO.text = leadObj.associatedMILO
		)
		dropdownList ddl_DoorModel "" pos:[95,48] width:136 height:21
		spinner spn_MinAngle "" pos:[95,104] width:64 height:16 range:[-81,0,-81] scale:1
		spinner spn_MaxAngle "" pos:[167,104] width:64 height:16 range:[0,81,81] scale:1
		checkbox cbx_StartOpen "Start Open" pos:[256,48] width:112 height:16
		checkbox cbx_AutoClose "Auto Close" pos:[256,72] width:112 height:16
		checkbox cbx_Locked "Locked" pos:[256,96] width:112 height:16
		label lbl4 "Model Name" pos:[20,52] width:64 height:13
		label lbl5 "Limit (Min/Max)" pos:[8,104] width:80 height:16
		edittext edt_AssociatedMILO "" pos:[92,80] width:136 height:16
		label lbl3 "Associated MILO" pos:[8,80] width:88 height:16
		radiobuttons rdo_NewDoor "" pos:[8,8] width:156 height:32 labels:#("Create New Door Object", "Hijack Existing Art-side Door") default:2 columns:1
		checkbutton btn_PickFromScene "Pick From Xref Scene" pos:[168,24] width:120 height:16
		on pesRollout_StandardDoor open do
		(
			local leadObj = selection[1]
			ddl_DoorModel.items = pes_DOOR_MODELS
			pes_DDL_SetSelected ddl_DoorModel leadObj.modelName ddl_DoorModel.items
			local StartOpen_AllTheSame = true
			local AutoClose_AllTheSame = true
			local Locked_AllTheSame = true
			for obj in selection do (
				if obj.door_StartOpen != leadObj.door_StartOpen then StartOpen_AllTheSame = false
				if obj.door_AutoClose != leadObj.door_AutoClose then AutoClose_AllTheSame = false
				if obj.door_Locked != leadObj.door_Locked then Locked_AllTheSame = false
			)
			if StartOpen_AllTheSame then cbx_StartOpen.state = leadObj.door_StartOpen else cbx_StartOpen.triState = 2
			if AutoClose_AllTheSame then cbx_AutoClose.state = leadObj.door_AutoClose else cbx_AutoClose.triState = 2
			if Locked_AllTheSame then cbx_Locked.state = leadObj.door_Locked else cbx_Locked.triState = 2
			spn_MinAngle.value = leadobj.door_MinAngle
			spn_MaxAngle.value = leadobj.door_MaxAngle
			pesRollout_StandardDoor_UpdateEditBoxes leadObj
			if leadObj.door_IsArtSide == true then  rdo_NewDoor.state = 2 else rdo_NewDoor.state = 1
		)
		on ddl_DoorModel selected sel do
		(
			for obj in selection do obj.modelName = ddl_DoorModel.selected
		)
		on spn_MinAngle changed val do
		(
			for obj in selection do obj.door_MinAngle = val
		)
		on spn_MaxAngle changed val do
		(
			for obj in selection do obj.door_MaxAngle = val
		)
		on cbx_StartOpen changed state do
		(
			for obj in selection do obj.door_StartOpen = state
		)
		on cbx_AutoClose changed state do
		(
			for obj in selection do obj.door_AutoClose = state
		)
		on cbx_Locked changed state do
		(
			for obj in selection do obj.door_Locked = state
		)
		on edt_AssociatedMILO entered text do
		(
			for obj in selection do obj.associatedMILO = text
			pesRollout_StandardDoor_UpdateEditBoxes selection[1]
		)
		on rdo_NewDoor changed stat do
		(
			if stat == 1 then (
				for obj in selection do obj.door_IsArtSide = false
			) else (
				for obj in selection do obj.door_IsArtSide = true
			)
		)
		on btn_PickFromScene changed state do
		(
			if state == true then (
				local prescan = #()
				validScanObjects = #()
				for i = 1 to xrefs.getXRefFileCount() do (
					aXref = xrefs.getXRefFile i
					join prescan aXref.tree.children
				)
				for obj in prescan do (
					if not pes_IsTaggedAsPES obj and not obj.isHidden and (classof obj == editable_mesh) then
						append validScanObjects obj
				)
				mouseTrack snap:#3D trackCallBack:pesCallback_XrefDoorPicker
			)
			else
			(
				if xRef != undefined then xRef.wirecolor = white
				mouseTrack trackCallBack:pesCallback_MouseTrackCancel
			)
		)
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_NoData "There is no data associated with this PES type."
	(
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_Invalid "Selection is mixed type, ot not PES enabled."
	(
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_ModalSelection "Only one selection of this type is allowed."
	(
	)
------------------------------------------------------------------------------------------------------------
	rollout pesRollout_NoType "Choose PES Type for Selection" width:344 height:40
	(
		dropdownList ddl_PESTypes "" pos:[8,8] width:184 height:21
		button btn_ApplyPESType "Apply type to selection" pos:[208,8] width:128 height:24
		on pesRollout_NoType open do (
			ddl_PESTypes.items = pes_Types
		)
		on btn_ApplyPESType pressed do (
			if queryBox "This will set the PES type for all currently selected objects.\nAre you sure you want to do this?" beep:false then (
				for o = 1 to selection.count do (
					thisObj = selection[o]
					if (pes_IsTaggedAsPES thisObj) then (
						thisObj.pesType = ddl_PESTypes.selected
						pes_SetObjectProperties thisObj
					)
				)
				pesCallback_SelectionChanged()
			)
		)
	)
------------------------------------------------------------------------------------------------------------
	GroupBox grp2 "Level to Export" pos:[8,8] width:288 height:80
	dropdownList ddl_LevelNames "" pos:[16,32] width:136 height:21
	button btn_ExportScene "Export Scene" pos:[16,56] width:136 height:24
	GroupBox grp1 "Perform on Selection" pos:[168,96] width:128 height:120
	button btn_AddTags "Add PES tags" pos:[176,120] width:112 height:24
	button btn_RemoveTags "Remove PES tags" pos:[176,152] width:112 height:24
	GroupBox grp5 "PES Object Types" pos:[8,96] width:152 height:147
	dropdownList ddl_ObjectList "" pos:[16,113] width:136 height:21
	checkbutton btn_CreateObject "Enter Creation Mode" pos:[16,137] width:136 height:24
	checkbutton btn_XrefHider "Hide Mode" pos:[175,236] width:72 height:24
	subRollout sub_PesOps "" pos:[8,273] width:584 height:423
	button btn_UnhideXrefs "Unhide All" pos:[251,236] width:72 height:24
	GroupBox grp10 "XRef Object Hider" pos:[168,219] width:165 height:48
	edittext edt_CreationPrefix "" pos:[16,181] width:136 height:16
	edittext edt_CreationPostfix "" pos:[16,221] width:136 height:16
	label lbl6 "Add prefix to new objects:" pos:[24,165] width:128 height:16
	GroupBox grp11 "Filter Options" pos:[304,8] width:235 height:208
	checkbox cbx_ShowCheckpoints "Checkpoints" pos:[312,24] width:88 height:16
	checkbox cbx_ShowSpawnpoints "Spawnpoints" pos:[409,24] width:88 height:16
	checkbox cbx_ShowVectors "Vectors" pos:[312,90] width:88 height:16
	checkbox cbx_ShowNPCs "NPCs" pos:[312,40] width:88 height:16
	checkbox cbx_ShowTriggers "Triggers" pos:[409,139] width:88 height:16
	checkbox cbx_ShowPickups "Pickups" pos:[312,74] width:88 height:16
	checkbox cbx_ShowDoors "Doors" pos:[312,106] width:88 height:16
	checkbox cbx_ShowGroups "Groups" pos:[312,122] width:88 height:16
	checkbox cbx_ShowSPGroups "Spawn groups" pos:[409,40] width:88 height:16
	checkbox cbx_ShowTrigGroups "Trigger groups" pos:[409,156] width:88 height:16
	checkbox cbx_ShowTerritories "Territories" pos:[409,74] width:88 height:16
	checkbox cbx_ShowLocations "Locations" pos:[409,57] width:88 height:16
	checkbox cbx_ShowGWBomb "Bombs (GW)" pos:[409,106] width:88 height:16
	checkbox cbx_ShowGWPickup "Pickups (GW)" pos:[409,90] width:88 height:16
	checkbox cbx_ShowGWEscape "Escape points (GW)" pos:[409,123] width:120 height:16
	checkbox cbx_ShowVehicles "Vehicles" pos:[312,57] width:88 height:16
	checkbox cbx_ShowSpawnBeacons "Spawn Beacons (DM)" pos:[409,173] width:126 height:16
	checkbox cbx_UseTransparency "See-through" pos:[312,156] width:88 height:16
	button btn_PrintNames "Print Names" pos:[176,184] width:112 height:24
	dropdownList ddl_LevelTypes "" pos:[160,32] width:128 height:21
	label lbl4 " Level Type" pos:[160,8] width:62 height:16
------------------------------------------------------------------------------------------------------------
-- Functions to fix the spawnPoint names and spawnGroup members. Paul Truss 06/10/2010
	local spawnGroupArray
	local oldNewArray = #()

	fn getNewName oldName =
	(
		local result
		
		for entry in oldNewArray do 
		(
			if entry.old == oldName then
			(
				result = entry.new
			)
		)
		
		result
	)
	
	fn renameInSpawnGroups =
	(
		for entry in spawnGroupArray do 
		(
			local oldMembers = filterString entry.spGroup_Members ";"
			local newMembers = ""
			
			for oldName in oldMembers do 
			(
				newMembers += (getNewName oldName) + ";"
			)
			
			entry.spGroup_Members = newMembers
		)
	)

	fn fixSpawnPointNames =
	(
		oldNewArray = #()
		
		spawnGroupArray = for object in objects where (isProperty object #PES) and object.pesType == "Spawn Group" collect object
		local spawnPointArray = for object in objects where (isProperty object #PES) and object.pesType == "Player Spawn" collect object
		local count = 0
		
		for entry in spawnPointArray do
		(
			local newName = "playerSpawn_"
			
			if count < 10 then
			(
				newName += "0" + count as String
			)
			else
			(
				newName += count as String
			)
			
			append oldNewArray (DataPair old:entry.name new:newName)
			
			entry.name = newName
			
			count += 1
		)
		
		renameInSpawnGroups()
		
		format "Finished renaming spawnpoints and spawnGroup members.\n"
	)

------------------------------------------------------------------------------------------------------------
	function pes_ChangeExportPath = (
		if levelInfo.levelInfo_LevelType == "DeathMatch" then (
			exportPath = exportPath_DM
			p4Path = p4Path_DM
		) else (
			exportPath = exportPath_CO
			p4Path = p4Path_CO
		)
		print exportPath
		print p4Path
	)
------------------------------------------------------------------------------------------------------------
	function pes_LoadArray filepath = (
		local arr = #()
		local ext_file = openFile filepath mode:"r"
		if ext_file == undefined then (
			messageBox ("External data load failed:\n" + filepath + "\nSync to tools and rerun PES editor.")
			try (destroyDialog PES) catch()
		) else ( while not (eof ext_file) do append arr (readLine ext_file) )
		return arr
	)
------------------------------------------------------------------------------------------------------------
	function pes_RunTool = (
		pes_MODEL_TYPE = #()
		pes_VEHICLE_TYPE = #()
		pes_DOOR_MODELS = #()
		pes_MODEL_TYPE = pes_LoadArray npcModelsPath
		pes_VEHICLE_TYPE = pes_LoadArray vehicleModelsPath
		pes_DOOR_MODELS = pes_LoadArray doorModelsPath
		append pes_MODEL_TYPE ""
		append pes_VEHICLE_TYPE ""
		append pes_DOOR_MODELS ""
		callbacks.removeScripts #nodeNameSet id:#pesCallbacks
		callbacks.addScript #nodeNameSet "pesCallback_RenamedNode()" id:#pesCallbacks
		callbacks.removeScripts #selectionSetChanged id:#pesCallbacks
		callbacks.addScript #selectionSetChanged "pesCallback_SelectionChanged()" id:#pesCallbacks
		callbacks.removeScripts #systemPreReset id:#pesCallbacks
		callbacks.addScript #systemPreReset "pesCallback_SceneReset()" id:#pesCallbacks
		callbacks.removeScripts #filePreOpen id:#pesCallbacks
		callbacks.addScript #filePreOpen "pesCallback_SceneReset()" id:#pesCallbacks
		pes_CheckLevelInfo()
		pes_ValidateScene()
		pes_ParseCheckpointOrder()
		-- Get level names
		local levels = getDirectories (mapsPath + "*")
		local levelNames = #()
		for i = 1 to levels.count do (
			local start = mapsPath.count + 1
			local end = levels[i].count - start
			local toAdd = (substring levels[i] start end)
			if toAdd.count > 0 then append levelNames toAdd
		)
		ddl_LevelNames.items = levelNames
		pes_ChangeExportPath()
		ddl_LevelTypes.items = pes_LevelTypes
		ddl_ObjectList.items = pes_Types
		pes_DDL_SetSelected ddl_ObjectList levelInfo.levelInfo_CreationType pes_Types
		pes_DDL_SetSelected ddl_LevelNames levelInfo.levelInfo_Name ddl_LevelNames.items
		pes_DDL_SetSelected ddl_LevelTypes levelInfo.levelInfo_LevelType ddl_LevelTypes.items
		edt_CreationPrefix.text = levelInfo.levelInfo_ObjPrefix
		edt_CreationPostfix.text = levelInfo.levelInfo_ObjPostfix
		cbx_ShowCheckpoints.state = true
		cbx_ShowSpawnpoints.state = true
		cbx_ShowVectors.state = true
		cbx_ShowNPCs.state = true
		cbx_ShowTriggers.state = true
		cbx_ShowPickups.state = true
		cbx_ShowDoors.state = true
		cbx_ShowGroups.state = true
		cbx_ShowSPGroups.state = true
		cbx_ShowTrigGroups.state = true
		cbx_ShowTerritories.state = true
		cbx_ShowLocations.state = true
		cbx_ShowGWBomb.state = true
		cbx_ShowGWPickup.state = true
		cbx_ShowGWEscape.state = true
		cbx_ShowVehicles.state = true
		cbx_ShowSpawnBeacons.state = true
		cbx_UseTransparency.state = false
	)

	label lbl66 "Add postfix to new objects:" pos:[24,205] width:128 height:16

	button btn_ShowAll "Show All" pos:[309,173] width:93 height:17
	button btn_HideAll "Hide All" pos:[309,192] width:93 height:17
	on PES close do
	(
			try (
				stubViewerForm.Close()
				stubViewerForm = undefined
				stubViewerText = undefined
				) catch()
				callbacks.removeScripts #nodeNameSet id:#pesCallbacks
				callbacks.removeScripts #selectionSetChanged id:#pesCallbacks
				callbacks.removeScripts #systemPreReset id:#pesCallbacks
				callbacks.removeScripts #filePreOpen id:#pesCallbacks
			)
	on ddl_LevelNames selected sel do
	(
		if levelInfo != undefined then levelInfo.levelInfo_Name = ddl_LevelNames.selected
	)
	on btn_ExportScene pressed do
	(
		fixSpawnPointNames() -- Paul Truss 06/10/2010
		pes_DoExport()
	)
	on btn_AddTags pressed do
	(
		if queryBox "This will add PES tags to all currently selected non-PES objects.\nAre you sure you want to do this?" beep:false then (
			for o = 1 to selection.count do (
				thisObj = selection[o]
				if not (pes_IsTaggedAsPES thisObj) then
					pes_TagAsPES thisObj
			)
			pesCallback_SelectionChanged()s
		)
	)
	on btn_RemoveTags pressed do
	(
		if queryBox "This will remove PES tags from all currently selected PES objects.\nAre you sure you want to do this?" beep:false then (
			for o = 1 to selection.count do (
				thisObj = selection[o]
				if (pes_IsTaggedAsPES thisObj) then
					pes_RemoveAllAttributes thisObj
			)
			pesCallback_SelectionChanged()
		)
	)
	on ddl_ObjectList selected sel do
	(
		if levelInfo != undefined then levelInfo.levelInfo_CreationType = ddl_ObjectList.selected
	)
	on btn_CreateObject changed state do
	(
		if state then
		(
			pes_ClearPainterCursor()
			validScanObjects = #()
			
			local prescan = #()
			join prescan rootnode.children
			
			for i = 1 to xrefs.getXRefFileCount() do
			(
				aXref = xrefs.getXRefFile i
				join prescan aXref.tree.children
			)
			for obj in prescan do
			(
				if not pes_IsTaggedAsPES obj and not obj.isHidden and (classof obj == editable_mesh) then
					append validScanObjects obj
			)
			
			mouseTrack snap:#2D trackCallBack:pesCallback_CreatePESObject
		)
		else
		(
			mouseTrack trackCallBack:pesCallback_MouseTrackCancel
			pes_ClearPainterCursor()
		)
	)
	on btn_XrefHider changed state do
	(
		if state == true then (
			local prescan = #()
			validScanObjects = #()
			for i = 1 to xrefs.getXRefFileCount() do (
				aXref = xrefs.getXRefFile i
				join prescan aXref.tree.children
			)
			for obj in prescan do (
				if not pes_IsTaggedAsPES obj and not obj.isHidden and (classof obj == editable_mesh) then
					append validScanObjects obj
			)
			mouseTrack snap:#3D trackCallBack:pesCallback_XrefHider
		)
		else
		(
			if xRef != undefined then xRef.wirecolor = white
			mouseTrack trackCallBack:pesCallback_MouseTrackCancel
		)
	)
	on btn_UnhideXrefs pressed do
	(
			local prescan = #()
			for i = 1 to xrefs.getXRefFileCount() do (
				aXref = xrefs.getXRefFile i
				join prescan aXref.tree.children
			)
			for obj in prescan do unhide obj
		)
	on edt_CreationPrefix entered text do
	(
			levelInfo.levelInfo_ObjPrefix = text
		)
	on edt_CreationPostfix entered text do
	(
			levelInfo.levelInfo_ObjPostfix = text
		)
	on cbx_ShowCheckpoints changed state do
		(pes_CheckFilters())
	on cbx_ShowSpawnpoints changed state do
		(pes_CheckFilters())
	on cbx_ShowVectors changed state do
		(pes_CheckFilters())
	on cbx_ShowNPCs changed state do
		(pes_CheckFilters())
	on cbx_ShowTriggers changed state do
		(pes_CheckFilters())
	on cbx_ShowPickups changed state do
		(pes_CheckFilters())
	on cbx_ShowDoors changed state do
		(pes_CheckFilters())
	on cbx_ShowGroups changed state do
		(pes_CheckFilters())
	on cbx_ShowSPGroups changed state do
		(pes_CheckFilters())
	on cbx_ShowTrigGroups changed state do
		(pes_CheckFilters())
	on cbx_ShowTerritories changed state do
		(pes_CheckFilters())
	on cbx_ShowLocations changed state do
		(pes_CheckFilters())
	on cbx_ShowGWBomb changed state do
		(pes_CheckFilters())
	on cbx_ShowGWPickup changed state do
		(pes_CheckFilters())
	on cbx_ShowGWEscape changed state do
		(pes_CheckFilters())
	on cbx_ShowVehicles changed state do
		(pes_CheckFilters())
	on cbx_ShowSpawnBeacons changed state do
		(pes_CheckFilters())
	on cbx_UseTransparency changed state do
	(
		for obj in rootnode.children do (
			if (pes_IsTaggedAsPES obj) then (
				pes_SetStandardColour obj
			)
		)
		pesCallback_SelectionChanged()
	)
	on btn_PrintNames pressed do
	(
		clearListener()
		for obj in selection do (
			format "%\n" obj.name
		)
		messageBox "Printed to Listener Window (press 'OK' then 'F11')"
	)
	on ddl_LevelTypes selected sel do
	(
		if levelInfo != undefined then levelInfo.levelInfo_LevelType = ddl_LevelTypes.selected
		pes_ChangeExportPath()
	)
	on btn_ShowAll pressed do
	(
		PES.cbx_ShowSpawnpoints.state = true
		PES.cbx_ShowCheckpoints.state = true
		PES.cbx_ShowNPCs.state = true
		PES.cbx_ShowPickups.state = true
		PES.cbx_ShowDoors.state = true
		PES.cbx_ShowGroups.state = true
		PES.cbx_ShowSPGroups.state = true
		PES.cbx_ShowTrigGroups.state = true
		PES.cbx_ShowTerritories.state = true
		PES.cbx_ShowGWBomb.state = true
		PES.cbx_ShowGWPickup.state = true
		PES.cbx_ShowGWEscape.state = true
		PES.cbx_ShowSpawnBeacons.state = true
		PES.cbx_ShowLocations.state = true
		PES.cbx_ShowVectors.state = true
		PES.cbx_ShowVehicles.state = true
		PES.cbx_ShowTriggers.state = true
		pes_CheckFilters()
	)
	on btn_HideAll pressed do
	(
		PES.cbx_ShowSpawnpoints.state = false
		PES.cbx_ShowCheckpoints.state = false
		PES.cbx_ShowNPCs.state = false
		PES.cbx_ShowPickups.state = false
		PES.cbx_ShowDoors.state = false
		PES.cbx_ShowGroups.state = false
		PES.cbx_ShowSPGroups.state = false
		PES.cbx_ShowTrigGroups.state = false
		PES.cbx_ShowTerritories.state = false
		PES.cbx_ShowGWBomb.state = false
		PES.cbx_ShowGWPickup.state = false
		PES.cbx_ShowGWEscape.state = false
		PES.cbx_ShowSpawnBeacons.state =false
		PES.cbx_ShowLocations.state = false
		PES.cbx_ShowVectors.state = false
		PES.cbx_ShowVehicles.state = false
		PES.cbx_ShowTriggers.state = false
		pes_CheckFilters()
	)
)
------------------------------------------------------------------------------------------------------------
--clearListener()
clearSelection()
------------------------------------------------------------------------------------------------------------
createDialog PES style:#(#style_titlebar,#style_border,#style_sysmenu,#style_minimizebox)
print PES
PES.pes_RunTool()
manipulateMode = true