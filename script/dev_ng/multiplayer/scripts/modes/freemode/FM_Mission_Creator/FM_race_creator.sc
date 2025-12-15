USING "rage_builtins.sch"
USING "globals.sch"
USING "script_player.sch"
USING "commands_pad.sch"
USING "commands_camera.sch"
USING "FMMC_header.sch"
USING "FMMC_keyboard.sch"
USING "rc_helper_functions.sch"
USING "net_race_common_functions.sch"
USING "FM_Tutorials.sch"
USING "PM_MissionCreator_Public.sch"
USING "net_car_boost.sch"
USING "net_car_rockets.sch"
USING "net_process_events.sch"
USING "freemode_events_header.sch"
#IF IS_DEBUG_BUILD
USING "profiler.sch"
#ENDIF

// Bit Fields
INT iLocalBitSet
INT iHelpBitSetOld 									= -11
INT iHelpBitSet										= 0


INT iIPLLoadBitSet
CONST_INT ciIPLBS_IslandLoaded	0

// iHelpBitSet Valuesson
CONST_INT biCheckPointInCorona						3
CONST_INT biEditingCheckPoint						6
CONST_INT bFirstLap									9
CONST_INT bUpdateTimers								10
CONST_INT biInsertedCheckPoint						11
CONST_INT bForceRespawnActive						12
CONST_INT bCanInsertCheck							13
CONST_INT biTutorialRunning							14
CONST_INT biSwitchCheckActive						18
CONST_INT biPlacementFail							21
CONST_INT biDistanceFail							22
CONST_INT biPedWasInVehicle							24
CONST_INT biWarpPedIntoVehicle						25
CONST_INT biInvinsibleVehicle						26

// iLocalBitSet Values. There are others somewhere so be careful
CONST_INT biMenuSetUpAfterStartPlaced				4
CONST_INT bSetCheckPointHeight						25
CONST_INT bMakeNewGridNeeded						30
CONST_INT biSlipstreamActive						31

BLIMP_SIGN sBlimpSign

#IF IS_DEBUG_BUILD
//VECTOR vAngledAreaDebug_1
//VECTOR vAngledAreaDebug_2
//FLOAT fAngledAreaDebug_Width = 100.0
#ENDIF


CONST_INT ciRaceRecordNodePoolSize				960
CONST_INT ciRaceRecord_CutoffBitsets			(ciRaceRecordNodePoolSize / 32) + 1
CONST_FLOAT fDistanceLimitForLine 				20.0
BOOL bShowingMaxedPathAlert

CONST_INT PREC_STATE_NONE			0
CONST_INT PREC_STATE_FIND			1
CONST_INT PREC_STATE_FADEOUT		2
CONST_INT PREC_STATE_LOADING_AREA	3
CONST_INT PREC_STATE_TELEPORTING	4
CONST_INT PREC_STATE_FADEIN			5

CONST_INT PREC_RSTATE_NONE			0
CONST_INT PREC_RSTATE_FINDING_START	1
CONST_INT PREC_RSTATE_REMOVING		2
CONST_INT PREC_RSTATE_FINISHUP		3

CONST_FLOAT cfPitStopMarkerRange 100.0

STRUCT RECORDING_PATH_NODE
	VECTOR vNodePosition
	INT iNodeSpeed
	INT iNode_MyPathIndex = -1
ENDSTRUCT

STRUCT RACE_CREATOR_RECORDINGS_STRUCT
	RECORDING_PATH_NODE rpAllNodes[ciRaceRecordNodePoolSize]
	INT iPathCutoffsBS[ciRaceRecord_CutoffBitsets]
	INT iPathSecondaryNodesBS[ciRaceRecord_CutoffBitsets]
	
	INT iCycleItemsState
	VECTOR vCycleTeleportPos
	
	INT iStaggeredRemovalIndex
	INT iStaggeredRemoval_State
ENDSTRUCT

//Path recording for Race Creator
INT iCurNumberOfRecordingNodes = 0
RACE_CREATOR_RECORDINGS_STRUCT sRaceCreatorRecordingInfo
	
INT iZoneWaterCalmingQuadID[FMMC_MAX_NUM_ZONES]
INT iWaterCalmingQuad[FMMC_MAX_WATER_CALMING_QUADS]
INT iWaveDampingZoneBitset
INT iLocalZoneBitset[2]
INT iLocalZoneCheckBitset[2]
INT iZoneStaggeredLoop
INT iDispatchBlockZone[FMMC_MAX_NUM_ZONES]
INT iPopMultiArea[FMMC_MAX_NUM_ZONES]
SCENARIO_BLOCKING_INDEX sbiPopScenarioArea[FMMC_MAX_NUM_ZONES]
INT iBitsetVehicleGeneratorsActiveArea
INT iBitsetSetRoadsArea

SCRIPT_TIMER tdPitStopHealTimer
BOOL bRepaired
BOOL bInPits

INT iOnFootTimer = -1
INT iMapEscapeTimer = -1

INT iHelpTextEditing
INT iHelpTextBitset									= 0

CONST_INT iHBS_CHECKPOINT_HELP_TEXT_PLAYED			0

INT iLocalTestBitset
INT iPropModelTimers[FMMC_MAX_NUM_PROPS]
INT iVehicleExtrasBS

CONST_INT ciBS_RACE_TEST_RETRACTABLE_WHEELS			0
CONST_INT ciBS_RACE_TEST_BOOST_DELAY_FINISHED		1
CONST_INT ciBS_RACE_TEST_BOOST_BLOCKED				2
CONST_INT ciBS_OW_KERS_HELP_SHOWN					3
CONST_INT ciBS_RACE_MIX_SET							4

CONST_INT AUDIO_ACTION 							0
CONST_INT AUDIO_CHASE							1
CONST_INT AUDIO_OFF								2

SCRIPT_TIMER tdVehicleBoostDelayTimer

CONST_FLOAT AIR_CHECKPOINT_SPEED			40.0

BOOL bCachedCheckpointCircular

CONST_FLOAT cfRequiredDistanceFromAirBoost  20.0
CONST_FLOAT cfRequiredDistanceFromAirBoost_Tube  30.0
CONST_FLOAT cfRequiredDistanceFromAirBoost_Tube_2x  35.0
CONST_FLOAT cfRequiredDistanceFromAirBoost_Tube_4x  45.0

VEHICLE_SWAP_DATA sVehicleSwap
VEHICLE_WARP_DATA sVehicleWarp

MODEL_NAMES mnTransformBudgetModels[20]
INT iAddTransformModels
INT iRemoveTransformModels

// sFMMCdata.iBitSet value
CONST_INT bMakeCar 									0
CONST_INT bOverrideCar 								1

BOOL bKersEnabed = FALSE

//Open Wheel
SCRIPT_TIMER tdKERSHelpText
CONST_INT ciOW_KERS_HELP_TIMER 		1000
CONST_INT ciOW_KERS_HELP_DISPLAY	6000
OPEN_WHEEL_UI_INFO sOpenWheelUI
INT iOWLightsOffTimerLength = -1
CONST_INT ciOWCountdown 5500
SCRIPT_TIMER tdOWDummyBoostTimer
SCRIPT_TIMER tdOWCountdown
SCRIPT_TIMER tdOWCountdownCleanup
BOOL bOWTimerStarted

PURSUIT_RACE_VARS sPursuitRace

FMMC_UNIT_RUNTIME_VARS sUnitRuntime

INT iAudioTrack = -1
INT iAudioMood
SCRIPT_TIMER tdSpeedTimeMaintainedJustChanged
SCRIPT_TIMER tdSpeedTimeMaintainedSlow
SCRIPT_TIMER tdSpeedTimeMaintainedMedium
SCRIPT_TIMER tdSpeedTimeMaintainedFast

// Trigger Stuff
INT iTriggerCreationStage = CREATION_STAGE_WAIT

// Photo and Lobby Cameras
SCALEFORM_INDEX SF_Movie_Gallery_Shutter_Index
INT iIntroCamPlacementStage
BOOL bInitialIntroCamSetup = FALSE
BOOL bInitialIntroCamWarp = FALSE
PREVIEW_PHOTO_STRUCT PPS
INT iCamPanState
VECTOR vInitialPreviewPos
BLIP_INDEX								bCameraPanBlip		// Lobby Camera
BLIP_INDEX 								bCameraTriggerBlip 	// The red circle that shows the max distance between trigger and Lobby Camera
BLIP_INDEX								bPhotoBlip			// Details photo position

FLOAT fFarPoint = 40.0

// Selecting Stuff
HUDFLASHING flashColourCP							// The HUD_FLASHING colour when placing checkpoints. Ususally none, unless too many are placed.

// Saving/Publishing
BOOL bContentReadyForUGC = FALSE					// Before a save or publish can happen some stuff needs to be set up.

// Controls
FLOAT fZMin								= cfCameraMinHeight
TWEAK_FLOAT cfZ_HEIGHT_INCREASE			0.5
TWEAK_FLOAT cfZ_HEIGHT_INCREASE_SMALL	0.5

//VECTOR vPropPosPreSnap

// Camera Switching Stuff
FLOAT fSwitchHeading
VECTOR vSwitchVec
VECTOR vCoronaTemp
BOOL	bSwitchingCam					=	FALSE
BOOL	bKeepCamAngle					= 	FALSE
BOOL	bDriveCam_GivenHelpText			= 	FALSE
VECTOR vIPLSelected

//Used for updating checkpoints and starting grid. Alows us to cancel from editing and put them back in teh right place.
INT 	iCheckPointToUpdate
INT 	iTempWrongWayTime
INT		iTempPassState
VECTOR 	vTempStoreVec
FLOAT  	vTempHeight
FLOAT  	fTempHed
FLOAT  	fTempScale
FLOAT  	fTempScaleSecondary
FLOAT  	fTempVisualScale
BOOL	bNeedToFinishStartGrid
INT		iEditedGridPlayers
INT		iEditedGridClass
INT		iEditedGridSize
FLOAT	fEditedGridWidth
VECTOR	vTempCheckpointArrowDirectionOverride
VECTOR 	vTempCheckpointArrowDirectionOverrideSecondary
INT		iTempTransform
BOOL	bCanGrabSecondary
INT		iTempCheckpointBitset
INT		iTempCheckpointBitsetTwo
INT		iTempCPHelpText
INT		iTempCPHelpTextTriggerRadius
INT		iTempCPHelpTextLap
INT		iTempDeluxoOption
INT		iTempStrombergOption
INT		iTempDeluxoOption_Secondary
INT		iTempStrombergOption_Secondary
FLOAT 	fTempSuperTallRange
FLOAT 	fTempSuperTallRange_Secondary

INT iSetupStuntInitialStuntGrid = 0

GET_UGC_CONTENT_STRUCT 	sGetUGC_content
FMMC_UP_DOWN_STRUCT		menuScrollController

//Tutorial stuff
STRING sTutorialDescription
INT iTutorialCheckpoints = 0

//Starting grid
FLOAT fRotationVeloc						=	0.0 
INT iNumButtonCarsPassed					=	0
INT iNumWarpPasses							=	0
INT iNumberOfLoadedVehicleModels					// The number of different starting grid cars available
CORONA_SHAPE_TEST_DATA			sButtonShapeTest[30]	
MODEL_NAMES mnRaceCars[6]							// The starting grid is populated by 6 different models
CONST_INT ci_START_VEHICLE_SHAPETEST			0
CONST_INT ci_PERFORM_VEHICLE_SHAPETEST			1

VEHICLE_STATS_FOR_CLASS_TEMP sVehStats

CONST_INT ciGRID_CHECK_WAITING_START 	0
CONST_INT ciGRID_CHECKING				1
CONST_INT ciGRID_CHECK_PASS				2
CONST_INT ciGRID_CHECK_FAIL				3

// Checkpoint Stuff
VEHICLE_INDEX checkpointVehicles[3]
VEHICLE_INDEX warpVehicles[3]
PED_INDEX checkpointPeds[3]
INT iWarpVehTime
INT iCheckpointCreationStage = CREATION_STAGE_WAIT
BOOL bPassedTheCPRespawnTest[3]
BOOL bFinishedTheCPRespawnTest[3]
//LOS checks for the respawn vehicles. Checks if there is a clear path to the checkpoint
SHAPETEST_INDEX losCPProbe[3]
VECTOR vStartLOSPos[3]
VECTOR vTargetLOSPos[3]
FLOAT fWarpFailDist[3]
VECTOR vTempCheckpointPos
FLOAT fCheckpointHeightOffset = 0.0
//Used to draw numbers ontop of checkpoints
SCALEFORM_INDEX smCheckpointNumber[6]
INT iClosestCheckpoint
INT iLastClosestCheckpoint
TWEAK_FLOAT tfLineWidth 0.2

INTERIOR_INSTANCE_INDEX interiorArena_VIPLounge
INT iWarpState, iWarpStateTimeoutStart
BOOL bInteriorWarp
VECTOR vArenaCamCoords

MODEL_NAMES mnCachedRespawnModel

// Test Stuff
BOOL bOnGroundBeforeTest = FALSE
BOOL bTestStatBeenIncreased = FALSE
BOOL bRestartingRaceTest = FALSE
INT iRespawnState
INT iFailSafeTimer

// Checkpoint Hit Orientations
INT iSlowTime
INT iHitOrientation
CONST_INT ciORIENTATION_SUCCESS  1
CONST_INT ciORIENTATION_FAILED 	 2

OBJECT_INDEX oiRepawnAnchor
BOOL bNoRespawnWarning

VEHICLE_INDEX viPlayerCar
MODEL_NAMES mnRaceCar = NINEF 						// Players Car
MODEL_NAMES mnLastTransform = DUMMY_MODEL_FOR_SCRIPT
// Countdown timers
COUNTDOWN_UI 							uiCountdown
INT iCountdownFrameCount
INT iRaceTestStartTime
INT iCountDownTimer
// Variables for the start boost
BOOL bAllowBoost = TRUE
BOOL bBlockBoost = FALSE
SCRIPT_TIMER tdBoostBlockTimer
INT iBoostTimer = -1
BOOL bAllowRollingStart = FALSE
INT iRollingStartTimer = -1
// Laps and checkpoints
INT iCurrentCheckPoint
INT iCurrentLap
INT iLastLap
INT iMaxCheckpoints
INT iMaxNumLaps
BLIP_INDEX bi_CurrentCheckPoint
BLIP_INDEX bi_NextCheckPoint
BLIP_INDEX bi_ZoneBlip[FMMC_MAX_NUM_ZONES]
CHECKPOINT_INDEX ci_CurrentCheckPoint
CHECKPOINT_INDEX ciPreviousCheckPoint
CHECKPOINT_INDEX ci_NextCheckPoint
INT iPrevAlpha
//Times for laps
INT iBestTime
INT iCurrentTime
//Timers for respawn
INT iGetTime
INT ms
INT iWaitTime
INT iInvinceGetTime
INT iInvinceWaitTime
//For SpeedZone
INT iSpeedZoneIndexGrid
INT iPropSpeedZones[FMMC_MAX_NUM_PROPS]
INT iPropsWithFlarePFTXbs[FMMC_MAX_PROP_BITSET]
INT iStuntAlarmLinkedPropIDs[ciMAX_NUM_ALARM_PROPS]
INT iStuntAlarmSoundIDs[ciMAX_NUM_ALARM_PROPS]

//Menu
INT iTopItem
INT iClassSelection							=		0
BOOL bShowMenu = TRUE
BOOL bShowMenuHighlight = FALSE
BOOL bCreatorLimitedCloudDown = FALSE
BOOL bSignedOut = FALSE

BOOL bWarningScreenResult
BOOL bDisableTransformModelBudget
BOOL bClearedTransformModelBudget

BOOL ButtonPressed
BOOL bDelayAFrame = TRUE
BOOL bIsGroundRace
BOOL bHasStuntAudioBeenLoaded
BOOL bHasAirAudioBeenLoaded
BOOL bHasTransformEffectsLoaded
BOOL bSwappedOnFoot
INT iSprintSoundID = -1
INT iTransSpecBS
INT iVehicleMode_Deluxo = -1
INT iVehicleMode_Stromberg = -1
BOOL bInstantTransform
INT iSeamineBS

FMMC_ARENA_TRAPS_HOST_INFO sTrapInfo_Host
FMMC_ARENA_TRAPS_LOCAL_INFO sTrapInfo_Local

CONST_INT ci_SESSION_ERROR_TIMEOUT 4000
SCRIPT_TIMER tdSessionErrorTimeout

INT iCheckpointCachePlace = -1
INT iCPWarpDestInvalidationPointIterator = 1
INT iCPWarpDestInvalidationVehIterator
BOOL bApplyHealthForPickup = FALSE
SHAPETEST_INDEX shapeTestIndex_CPWarpDest
SHAPETEST_STATUS shapeTestResults_CPWarpDest

BOOL bSecondaryShapeTest

#IF IS_DEBUG_BUILD
	BOOL bDebugShowCPModels
	BOOL bDebugShowCPModelsSecondary
	BOOL bDebugShowCheckpointInfo
	BOOL bForceEndTest
	BOOL bForcedPublicCreator
#ENDIF

//Stats box for vehicles
CORONA_VEHICLE_STATS_BOX_VARS 			sVehStatBox

SCRIPT_TIMER stFailsafe

// Stunt Jump Stuff
FLOAT fStuntCamZ = 0.0
INT iPropPTFXCreated = 0
PTFX_ID ptfx_LocalRaceCreatorTest[ciMAX_NUM_PLACEABLE_PTFX]
VECTOR vCachePos
//Recorded path stuff
FLOAT fRecording_NodeIndex = 0
INT iRaceRecordingIntervalLength = 2500
SCRIPT_TIMER stRecordTimer

INT iTestModeRadioStation = 255

FMMC_COMMON_MENUS_VARS 					sFMMCendStage
FMMC_LOCAL_STRUCT 						sFMMCdata
FMMC_CAM_DATA 							sCamData
PED_CREATION_STRUCT 					sPedStruct
TEAM_SPAWN_CREATION_STRUCT				sTeamSpawnStruct[FMMC_MAX_TEAMS]
STUNT_JUMP_CREATION_STRUCT				sStuntJump
VEHICLE_CREATION_STRUCT					sVehStruct
WEAPON_CREATION_STRUCT					sWepStruct
OBJECT_CREATION_STRUCT					sObjStruct
PROP_CREATION_STRUCT					sPropStruct
DYNOPROP_CREATION_STRUCT				sDynoPropStruct
INVISIBLE_OBJECT_STRUCT					sInvisibleObjects
LOCATION_CREATION_STRUCT				sLocStruct // [William.kennedy@rockstarnorth.com] - mission creator needs this to be an argument in shared command FMMC_DO_MENU_ACTIONS. Does nothing in this script, added so it compiles. 
structFMMC_MENU_ITEMS 					sFMMCmenu
CREATION_VARS_STRUCT 					sCurrentVarsStruct
HUD_COLOURS_STRUCT 						sHCS
START_END_BLIPS							sStartEndBlips
JOB_INTRO_CUT_DATA 						raceIntroData
CHECKPOINT_CREATION_STRUCT				sCheckpointStruct
TRAIN_CREATION_STRUCT					sTrainCreationStruct
UNIT_CREATION_STRUCT					sUnitStruct

ENUM RESET_STATE 
	RESET_STATE_FADE,
	RESET_STATE_CLEAR,
	RESET_STATE_WEAPONS,
	RESET_STATE_UNLOAD_WEAPONS,
	RESET_STATE_VEHICLES,
	RESET_STATE_UNLOAD_VEHICLES,
	RESET_STATE_PROPS,
	RESET_STATE_DYNOPROPS,
	RESET_STATE_UNITS,
	RESET_STATE_UNLOAD_PROPS,
	RESET_STATE_SPAWNS,
	RESET_STATE_OTHER,
	RESET_STATE_FINISH
ENDENUM
RESET_STATE iResetState = RESET_STATE_FADE

// Conors door locking stuff
INT iDoorSetupStage
INT iDoorSlowLoop

structRaceCreatorTutorial tutRaceCreator
BOOL bLastUseMouseKeyboard = FALSE
BOOL bPCScriptedControlLoaded = FALSE

INT iTestModeBitsetParticleOverride

BOOL bSafeToRevert = FALSE

CONST_INT PARTICLE_FX_OVERRIDE_BOX_PILE 0

BOOL bIsMaleSPTC
BOOL bIsCreatorModelSetSPTC

INT iWorldPropIterator
LEGACY_RUNTIME_WORLD_PROP_DATA sRunTimeWorldPropData

//CONST_INT ciMAX_ACTIVE_PTFX 25
//INT iCurrentActivePTFX

HEIST_ISLAND_TRAVEL_STRUCT sHeistIslandTravel
FM_RANDOM_EVENT_LOCAL_SCRIPT_EVENT sFMREScriptEventdata
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////              DEBUG FUNCTIONS	                //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////


#IF IS_DEBUG_BUILD
//STRUCT_DATA_FILE dataStruct
	WIDGET_GROUP_ID wgGroup
	TEXT_WIDGET_ID twID 

	BOOL bGetUGC_byIDWithString, bLoadFromOtherUaer
	BOOL bRaceRespawnFail = FALSE
	BOOL bSave
	BOOL bLoad
	BOOL bClean
	BOOL bLoadXML
	BOOL bUseRoadNodes
	BOOL bShowPreviewPhoto
	FLOAT fAdditionalDist
	BOOL bOnFootRace
	BOOL bMakeJetRace
	BOOL bLoadOldData
	BOOL bUseAITest
	BOOL bBikeRaceOnly
	BOOL bShowPropNumbers
	USING "select_mission_stage.sch"
	INT iXmlToLoad, iForceRaceType    , iXmlToSave                           								 // mission stage to jump to
	BOOL bIndiRespawnFails[FMMC_MAX_NUM_CHECKPOINTS]
	BOOL bFreeRotationActive
	
	PROC CREATE_WIDGETS( )
		IF wgGroup= wgGroup
		ENDIF	
		INT icountDB
		TEXT_LABEL_23 tl15
		wgGroup= START_WIDGET_GROUP( " FMMC Race Creator") 
		ADD_WIDGET_BOOL("Force End Test", bForceEndTest)
		ADD_WIDGET_BOOL(" Allow Mouse Input", sFMMCmenu.bAllowMouseInput)
		ADD_WIDGET_BOOL(" Allow Mouse Entity Selection", sFMMCmenu.bAllowMouseSelection)
		ADD_WIDGET_INT_READ_ONLY("iCheckpointCreationStage", iCheckpointCreationStage)
		ADD_WIDGET_INT_READ_ONLY("sFMMCMenu.iCheckpointNum", sFMMCMenu.iCheckpointNum)
		ADD_WIDGET_FLOAT_READ_ONLY("sFMMCmenu.fCreationHeightIncrease", sFMMCmenu.fCreationHeightIncrease)
		ADD_WIDGET_BOOL(" Add RockStar Blips", sFMMCendStage.sRocStarCreatedVars.bDisplayRockstarUGC)
		ADD_WIDGET_BOOL(" bShowPreviewPhoto", bShowPreviewPhoto)
		ADD_WIDGET_BOOL("Disable Transforms Model Budget", bDisableTransformModelBudget)
		ADD_WIDGET_FLOAT_SLIDER(" b fAdditionalDist", fAdditionalDist, -0.5, 0.5, 0.001)
		ADD_WIDGET_BOOL("Push Bikes Only", bBikeRaceOnly)
		ADD_WIDGET_BOOL("Show Prop Numbers", bShowPropNumbers)
		
		ADD_WIDGET_FLOAT_SLIDER("WARP OFFSET",fFarPoint,1,100,1)
		
		START_WIDGET_GROUP( "     !Old UGC") 
			twID = ADD_TEXT_WIDGET("")
			ADD_WIDGET_BOOL("LoadOldData", bLoadOldData)
			
		STOP_WIDGET_GROUP()
		
		START_WIDGET_GROUP("Alarm Stunt Prop")
			ADD_WIDGET_BOOL("bStuntAlarmPreview", sFMMCmenu.bStuntAlarmPreview)
			ADD_WIDGET_INT_READ_ONLY("iCurrentSelection", sFMMCmenu.iCurrentSelection)
			ADD_WIDGET_INT_READ_ONLY("iPreviewSoundPos", sFMMCmenu.iPreviewSoundPos)
			ADD_WIDGET_INT_READ_ONLY("iAlarmTypePos", sFMMCmenu.iAlarmTypePos)
			ADD_WIDGET_INT_READ_ONLY("iAlarmSound", sFMMCmenu.iAlarmSound)
		STOP_WIDGET_GROUP()
		
		START_WIDGET_GROUP("ORIENTATION CHECKPOINTS")
			ADD_WIDGET_FLOAT_SLIDER("Orientation Tollerance",ORIENTATION_TOLERANCE,0.0,1.0,0.1)
			ADD_WIDGET_INT_SLIDER("Air Resistance Length",ORIENTATION_AIR_RES_LENGTH,0,10000,500)
			ADD_WIDGET_FLOAT_SLIDER("Orientation Tollerance",ORIENTATION_SPEED_CUT,1,10,1)
		STOP_WIDGET_GROUP()
		
		START_WIDGET_GROUP("Vehicle Grid Placement Area Tweaking")
			ADD_WIDGET_FLOAT_SLIDER("X Rotation",VEH_ROT_X,-20.0,20.0,0.1)
			ADD_WIDGET_FLOAT_SLIDER("Y Rotation",VEH_ROT_Y,-20.0,20.0,0.1)
		STOP_WIDGET_GROUP()
		
//		START_WIDGET_GROUP("Camerah")
//			ADD_WIDGET_VECTOR_SLIDER("Camera Offset", g_FMMC_Struct.vcampoint, -100,100,0.1)
//			ADD_WIDGET_FLOAT_READ_ONLY("Cam Limit", g_FMMC_Struct.iLimitCam)
//		STOP_WIDGET_GROUP()
		
		START_WIDGET_GROUP("Speed/Slow Pads")
			ADD_WIDGET_INT_SLIDER("i_SPEED_Small", i_SPEED_Small, 0, 100, 5)
			ADD_WIDGET_FLOAT_SLIDER("f_TIME_Small", f_TIME_Small, 0, 2.0, 0.1)
			
			ADD_WIDGET_INT_SLIDER("i_SPEED_Medium", i_SPEED_Medium, 0, 100, 5)
			ADD_WIDGET_FLOAT_SLIDER("f_TIME_Medium", f_TIME_Medium, 0, 2.0, 0.1)
			
			ADD_WIDGET_INT_SLIDER("i_SPEED_Large", i_SPEED_Large, 0, 100, 5)
			ADD_WIDGET_FLOAT_SLIDER("f_TIME_Large", f_TIME_Large, 0, 2.0, 0.1)
			
			ADD_WIDGET_INT_SLIDER("i_SPEED_Extra", i_SPEED_Extra, 0, 100, 5)
			ADD_WIDGET_FLOAT_SLIDER("f_TIME_Extra", f_TIME_Extra, 0, 2.0, 0.1)
			
			ADD_WIDGET_INT_SLIDER("i_SPEED_Ultra", i_SPEED_Ultra, 0, 100, 5)
			ADD_WIDGET_FLOAT_SLIDER("f_TIME_Ultra", f_TIME_Ultra, 0, 2.0, 0.1)
			
			ADD_WIDGET_INT_SLIDER("i_SLOW_Small", i_SLOW_Small, 0, 100, 5)
			ADD_WIDGET_INT_SLIDER("i_SLOW_Medium", i_SLOW_Medium, 0, 100, 5)
			ADD_WIDGET_INT_SLIDER("i_SLOW_Large", i_SLOW_Large, 0, 100, 5)
			
			ADD_WIDGET_INT_SLIDER("i_SPEED_OverrideAll", i_SPEED_OverrideAll, 0, 100, 5)
			ADD_WIDGET_FLOAT_SLIDER("f_TIME_OverrideAll", f_TIME_OverrideAll, 0, 2.0, 0.1)
			
			ADD_WIDGET_INT_SLIDER("i_SLOW_OverrideAll", i_SLOW_OverrideAll, 0, 100, 5)
			
			ADD_WIDGET_BOOL("bApplyPadChanges", bApplyPadChanges)
		STOP_WIDGET_GROUP()
		
		ADD_WIDGET_INT_READ_ONLY("iEntityCreation", sFMMCMenu.iEntityCreation)
		
		ADD_WIDGET_BOOL("Draw Snap Manager Debug", sFMMCMenu.bDrawSnapManagerDebug)
		ADD_WIDGET_BOOL("Draw Snap Manager Process", sFMMCMenu.bDrawSnapManagerCurrentProcess)
		
		START_WIDGET_GROUP("Prop selection")
			ADD_WIDGET_INT_SLIDER("Prop Library", sFMMCmenu.iPropLibrary, 0, 10000, 0)
			ADD_WIDGET_INT_SLIDER("Prop Type", sFMMCmenu.iPropType, 0, 10000, 0)
		STOP_WIDGET_GROUP()
		
		START_WIDGET_GROUP("Race Respawn Fails") 
			ADD_WIDGET_BOOL(" Fail!", bRaceRespawnFail)
			FOR icountDB = 0 TO (GET_FMMC_MAX_NUM_CHECKPOINTS() - 1)
				tl15 = "Respawn CP "
				tl15 += icountDB
				ADD_WIDGET_BOOL(tl15, bIndiRespawnFails[icountDB])
			ENDFOR	
		STOP_WIDGET_GROUP()
		
		START_WIDGET_GROUP( "RACE CLASS Bit Set") 
			ADD_BIT_FIELD_WIDGET("Available times", g_FMMC_STRUCT.iRaceClassBitSet)
		STOP_WIDGET_GROUP()
		
		START_WIDGET_GROUP( " UGC_GET_GET_BY_CONTENT_ID") 
			twID = ADD_TEXT_WIDGET("")
			ADD_WIDGET_BOOL("Get it", bGetUGC_byIDWithString )
			ADD_WIDGET_BOOL("From another user", bLoadFromOtherUaer )
		STOP_WIDGET_GROUP()
		
		START_WIDGET_GROUP("Checkpoint indexes")
			INT i
			REPEAT FMMC_MAX_NUM_CHECKPOINT_INDICES i
				tl15 = "Marker struct "
				tl15 += i
				START_WIDGET_GROUP(tl15)					
					ADD_WIDGET_INT_READ_ONLY("checkpoint" , sCheckpointStruct.sCheckpointIndexStruct[i].iCheckpoint)
					ADD_WIDGET_BOOL("checkpoint" , sCheckpointStruct.sCheckpointIndexStruct[i].bSecondary)
				STOP_WIDGET_GROUP()
			ENDREPEAT
		STOP_WIDGET_GROUP()
		
		ADD_WIDGET_FLOAT_SLIDER("Checkpoint Line Width", tfLineWidth, 0, 10, 0.1)
			
		START_WIDGET_GROUP("Base Jump Editor")
			START_WIDGET_GROUP("Checkpoints")
				ADD_WIDGET_INT_READ_ONLY("g_FMMC_STRUCT.iNumberOfCheckPoints", g_FMMC_STRUCT.iNumberOfCheckPoints)
				ADD_WIDGET_VECTOR_SLIDER("vCheckPoint 0 (grid)", g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("vCheckPoint 1", g_FMMC_STRUCT.sPlacedCheckpoint[1].vCheckPoint, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("vCheckPoint 2", g_FMMC_STRUCT.sPlacedCheckpoint[2].vCheckPoint, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("vCheckPoint 3", g_FMMC_STRUCT.sPlacedCheckpoint[3].vCheckPoint, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("vCheckPoint 4", g_FMMC_STRUCT.sPlacedCheckpoint[4].vCheckPoint, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("vCheckPoint 5", g_FMMC_STRUCT.sPlacedCheckpoint[5].vCheckPoint, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("vCheckPoint 6", g_FMMC_STRUCT.sPlacedCheckpoint[6].vCheckPoint, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("vCheckPoint 7", g_FMMC_STRUCT.sPlacedCheckpoint[7].vCheckPoint, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("vCheckPoint 8", g_FMMC_STRUCT.sPlacedCheckpoint[8].vCheckPoint, -100000.0, 100000.0, 0.1)
			STOP_WIDGET_GROUP()
			START_WIDGET_GROUP("Jump Points")
				ADD_WIDGET_VECTOR_SLIDER("g_FMMC_STRUCT_ENTITIES.sPlacedPed 0", g_FMMC_STRUCT_ENTITIES.sPlacedPed[0].vPos, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("g_FMMC_STRUCT_ENTITIES.sPlacedPed 1", g_FMMC_STRUCT_ENTITIES.sPlacedPed[1].vPos, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("g_FMMC_STRUCT_ENTITIES.sPlacedPed 2", g_FMMC_STRUCT_ENTITIES.sPlacedPed[2].vPos, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("g_FMMC_STRUCT_ENTITIES.sPlacedPed 3", g_FMMC_STRUCT_ENTITIES.sPlacedPed[3].vPos, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("g_FMMC_STRUCT_ENTITIES.sPlacedPed 4", g_FMMC_STRUCT_ENTITIES.sPlacedPed[4].vPos, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("g_FMMC_STRUCT_ENTITIES.sPlacedPed 5", g_FMMC_STRUCT_ENTITIES.sPlacedPed[5].vPos, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("g_FMMC_STRUCT_ENTITIES.sPlacedPed 6", g_FMMC_STRUCT_ENTITIES.sPlacedPed[6].vPos, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("g_FMMC_STRUCT_ENTITIES.sPlacedPed 7", g_FMMC_STRUCT_ENTITIES.sPlacedPed[7].vPos, -100000.0, 100000.0, 0.1)
				ADD_WIDGET_VECTOR_SLIDER("g_FMMC_STRUCT_ENTITIES.sPlacedPed 8", g_FMMC_STRUCT_ENTITIES.sPlacedPed[8].vPos, -100000.0, 100000.0, 0.1)
			STOP_WIDGET_GROUP()
		STOP_WIDGET_GROUP()
		
		START_WIDGET_GROUP("STATS AND STUFF")
			ADD_WIDGET_BOOL("Made a change", sCurrentVarsStruct.creationStats.bMadeAChange)
			ADD_WIDGET_INT_SLIDER("Times tested", sCurrentVarsStruct.creationStats.iTimesTestedLoc, 0, 50, 1)
		STOP_WIDGET_GROUP()
		
		START_WIDGET_GROUP("Free Prop Rotation")
			ADD_WIDGET_BOOL("Free Rotation Active", bFreeRotationActive)
			ADD_WIDGET_INT_SLIDER("Current Rotation Axis",  sFMMCmenu.iCurrentAxis, -1, 3, 0)
			ADD_WIDGET_FLOAT_SLIDER("Current Axis Rotation", sFMMCmenu.fCurrentAxisRotation, -180, 180, 0.0)
		STOP_WIDGET_GROUP()
		
		ADD_WIDGET_BOOL("Force On Foot Races Type", bOnFootRace)
		ADD_WIDGET_BOOL("Force JET only race", bMakeJetRace)
		ADD_WIDGET_INT_READ_ONLY("g_FMMC_STRUCT_ENTITIES.iNumberOfPeds", g_FMMC_STRUCT_ENTITIES.iNumberOfPeds)
		ADD_WIDGET_INT_READ_ONLY("sFMMCmenu.iCurrentSelection", sFMMCmenu.iCurrentSelection)
		
		ADD_WIDGET_INT_READ_ONLY("sFMMCMenu.iSelectedEntity", sFMMCMenu.iSelectedEntity)
		ADD_WIDGET_VECTOR_SLIDER("sCurrentVarsStruct.vCoronaPos", sCurrentVarsStruct.vCoronaPos, -100000.0, 100000.0, 0.1)
		
		ADD_WIDGET_INT_SLIDER("Cloud Load Version", g_FMMC_STRUCT.iVersion, -1, 99, 1)
		ADD_WIDGET_INT_SLIDER("Cloud Load Folder", g_FMMC_STRUCT.iFolder, 0, 99, 1)
		START_WIDGET_GROUP( "XML")
			ADD_WIDGET_BOOL("Save Xml",sCurrentVarsStruct.bSaveXml)
			ADD_WIDGET_BOOL("Load XML",bLoadXML)
			ADD_WIDGET_INT_SLIDER("Xml To Load", iXmlToLoad, 0, 31, 1)
			ADD_WIDGET_INT_SLIDER("Xml To Save", iXmlToSave, 0, 31, 1)
			ADD_WIDGET_INT_SLIDER("Force The Race Type", iForceRaceType, 0, FMMC_RACE_TYPE_AIR_P2P, 1)
		STOP_WIDGET_GROUP()
		START_WIDGET_GROUP( "Checkpoints")
			ADD_WIDGET_INT_SLIDER		("iNumberOfCheckPoints", g_FMMC_STRUCT.iNumberOfCheckPoints, 0, 99, 1)
			FOR icountDB = 0 TO (GET_FMMC_MAX_NUM_CHECKPOINTS() - 1)
				tl15 = "Checkpoint "
				tl15 += icountDB
				START_WIDGET_GROUP(tl15)
					START_WIDGET_GROUP("Primary")
						ADD_WIDGET_VECTOR_SLIDER("pos", g_FMMC_STRUCT.sPlacedCheckpoint[icountDB].vCheckPoint, -9999.0, 9999.0, 0.01)
						ADD_WIDGET_FLOAT_READ_ONLY("heading", g_FMMC_STRUCT.sPlacedCheckpoint[iCountDB].fCheckPointRespawn)
						ADD_WIDGET_FLOAT_READ_ONLY("scale", g_FMMC_STRUCT.sPlacedCheckpoint[iCountDB].fCheckPointScale)
						ADD_WIDGET_FLOAT_READ_ONLY("scale", g_FMMC_STRUCT.sPlacedCheckpoint[iCountDB].fCheckPointVisualScale)
						START_WIDGET_GROUP("Respawns")
							ADD_WIDGET_VECTOR_SLIDER("Respawn 1", g_FMMC_STRUCT.sPlacedCheckpoint[icountDB].sCheckpointRespawn.vRespawnPos[0], -10000, 10000, 0.0)
							ADD_WIDGET_VECTOR_SLIDER("Respawn 2", g_FMMC_STRUCT.sPlacedCheckpoint[icountDB].sCheckpointRespawn.vRespawnPos[1], -10000, 10000, 0.0)
							ADD_WIDGET_VECTOR_SLIDER("Respawn 3", g_FMMC_STRUCT.sPlacedCheckpoint[icountDB].sCheckpointRespawn.vRespawnPos[2], -10000, 10000, 0.0)
						STOP_WIDGET_GROUP()
					STOP_WIDGET_GROUP()
					START_WIDGET_GROUP("Secondary")
						ADD_WIDGET_VECTOR_SLIDER("pos", g_FMMC_STRUCT.sPlacedCheckpoint[icountDB].vCheckPointSecondary, -9999.0, 9999.0, 0.01)
						ADD_WIDGET_FLOAT_READ_ONLY("scale secondary", g_FMMC_STRUCT.sPlacedCheckpoint[iCountDB].fCheckPointScaleSecondary)
						ADD_WIDGET_FLOAT_READ_ONLY("heading", g_FMMC_STRUCT.sPlacedCheckpoint[iCountDB].fCheckPointRespawnSecondary)
						START_WIDGET_GROUP("Respawns")
							ADD_WIDGET_VECTOR_SLIDER("Respawn 1", g_FMMC_STRUCT.sPlacedCheckpoint[icountDB].sCheckpointRespawnSecondary.vRespawnPos[0], -10000, 10000, 0.0)
							ADD_WIDGET_VECTOR_SLIDER("Respawn 2", g_FMMC_STRUCT.sPlacedCheckpoint[icountDB].sCheckpointRespawnSecondary.vRespawnPos[1], -10000, 10000, 0.0)
							ADD_WIDGET_VECTOR_SLIDER("Respawn 3", g_FMMC_STRUCT.sPlacedCheckpoint[icountDB].sCheckpointRespawnSecondary.vRespawnPos[2], -10000, 10000, 0.0)
						STOP_WIDGET_GROUP()
					STOP_WIDGET_GROUP()
				STOP_WIDGET_GROUP()
			ENDFOR
		STOP_WIDGET_GROUP()
		ADD_WIDGET_BOOL("bSave",bSave)
		ADD_WIDGET_BOOL("bLoad",bLoad)
		ADD_WIDGET_BOOL("bClean",bClean)
		ADD_WIDGET_BOOL("bUseAiForTestRace",bUseAITest)
		ADD_WIDGET_BOOL("bAiUseRoadNodes",bUseRoadNodes)
		ADD_WIDGET_INT_READ_ONLY("iRaceType", g_FMMC_STRUCT.iRaceType)
		ADD_WIDGET_FLOAT_SLIDER("sFMMCmenu.fCreationHeightIncrease", sFMMCmenu.fCreationHeightIncrease, 0.0, 10000.0, 0.01)
		ADD_WIDGET_FLOAT_SLIDER("cfZ_HEIGHT_INCREASE", cfZ_HEIGHT_INCREASE, 0.0, 100.0, 0.01)
		ADD_WIDGET_FLOAT_SLIDER("cfZ_HEIGHT_INCREASE_SMALL", cfZ_HEIGHT_INCREASE_SMALL, 0.0, 100.0, 0.01)
		ADD_WIDGET_FLOAT_SLIDER("SingleArrowAngle", fChev1, 0.0, 360.0, 0.01)
		ADD_WIDGET_FLOAT_SLIDER("DoubleArrowAngle", fChev2, 0.0, 360.0, 0.01)
		ADD_WIDGET_FLOAT_SLIDER("TrippleArrowAngle", fChev3, 0.0, 360.0, 0.01)
		ADD_WIDGET_FLOAT_SLIDER("CurrentAngle", fReturnAngel,0.0,360,0.01)
		ADD_WIDGET_FLOAT_READ_ONLY("fGridLength", g_FMMC_STRUCT.fGridLength)
		ADD_WIDGET_FLOAT_READ_ONLY("fGridWidth", g_FMMC_STRUCT.fGridWidth)
		ADD_WIDGET_FLOAT_READ_ONLY("fUD_GridSpacing", g_FMMC_STRUCT.fUD_GridSpacing)
		ADD_WIDGET_FLOAT_READ_ONLY("fLR_GridSpacing", g_FMMC_STRUCT.fLR_GridSpacing)
		SET_UP_FMMC_GLOBAL_WIDGETS()
		
		#IF SCRIPT_PROFILER_ACTIVE
		CREATE_SCRIPT_PROFILER_WIDGET()
		#ENDIF
			
		STOP_WIDGET_GROUP()
		
		CREATE_RACE_TUTORIAL_WIDGET(wgGroup, tutRaceCreator)
	ENDPROC	
	
	PROC UPDATE_WIDGETS()
		UPDATE_RACE_TUTORIAL_WIDGET(tutRaceCreator)
		bBikeRaceOnly = IS_BIT_SET(g_FMMC_STRUCT.iMissionTypeBitSet, ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY)
		bFreeRotationActive = IS_BIT_SET(sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_FREE_ROTATION)
	ENDPROC
	
	/// PURPOSE:
	///    DEBUG ONLY. Used when re creating the XML
	PROC PLACE_STARTING_CARS()
		
		REQUEST_MODEL(mnRaceCar)
		
		IF HAS_MODEL_LOADED(mnRaceCar)
			INT i
			
			FOR i = 0 To g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1
				IF NOT DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
					IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos)
						sVehStruct.viRaceCar[i] = CREATE_VEHICLE(mnRaceCar, g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos, g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].fHead)
						PRINTLN("[RACE CREATOR] Creating viRaceCar[",i,"] (2)")
						SET_VEHICLE_COLOURS(sVehStruct.viRaceCar[i], 111, 111)
						SET_VEHICLE_EXTRA_COLOURS(sVehStruct.viRaceCar[i], 111, 111)
						SET_ENTITY_PROOFS(sVehStruct.viRaceCar[i], TRUE, TRUE, TRUE, TRUE, TRUE)
						SET_VEHICLE_DOORS_LOCKED(sVehStruct.viRaceCar[i], VEHICLELOCK_LOCKED)
						SET_VEHICLE_IS_STOLEN(sVehStruct.viRaceCar[i],FALSE)
						FREEZE_ENTITY_POSITION(sVehStruct.viRaceCar[i], TRUE)
					ELSE
						PRINTLN("g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos is <<0.0, 0.0, 0.0>>!")
					ENDIF
				ELSE
					FREEZE_ENTITY_POSITION(sVehStruct.viRaceCar[i], TRUE)
					SET_ENTITY_COORDS(sVehStruct.viRaceCar[i],g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos)
					SET_ENTITY_HEADING(sVehStruct.viRaceCar[i],g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].fHead)
				ENDIF
			ENDFOR
		ENDIF
	ENDPROC
#ENDIF

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////        	    Stat Tracking       	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

PROC TRACK_TIME_IN_CREATOR_MODE()
	IF NETWORK_CLAN_SERVICE_IS_VALID()  
		INCREMENT_BY_MP_INT_PLAYER_STAT(MPPLY_TOTAL_TIME_MISSION_CREATO, TIMERA())
		SETTIMERA(0)
	ENDIF		
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////        	  	Creator Types			       	//////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

FUNC BOOL IS_GROUND_RACE_CREATOR()
	IF g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_STANDARD			
	OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_P2P
	OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_BIKE_AND_CYCLE
	OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_BIKE_AND_CYCLE_P2P
	OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_STUNT
	OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_STUNT_P2P
	OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_TARGET
	OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_TARGET_P2P
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_ARCADE_RACE
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_ARCADE_RACE_P2P
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_DESTRUCTION_DERBY
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_DESTRUCTION_DERBY_P2P
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_OPEN_WHEEL
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_OPEN_WHEEL_P2P
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_PURSUIT
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_STREET
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_HSW
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_HSW_P2P
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_BOAT_RACE_CREATOR()
	IF g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_BOAT			
	OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_BOAT_P2P
	OR IS_CURRENT_CHECKPOINT_WATER(sFMMCmenu)
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_AIR_RACE_CREATOR()
	IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_AIR_P2P
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_AIR
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

/// PURPOSE:waits for screen to fade out
PROC DO_SAFE_FADE_OUT()
	IF NOT IS_SCREEN_FADED_OUT()
	AND NOT IS_SCREEN_FADING_OUT()
		DO_SCREEN_FADE_OUT(500)
	ENDIF
ENDPROC

/// PURPOSE:
/// Waits for screen to fade in
PROC DO_SAFE_FADE_IN()
	IF NOT IS_SCREEN_FADED_IN()
	AND NOT IS_SCREEN_FADING_IN()
		DO_SCREEN_FADE_IN(500)
	ENDIF
ENDPROC

FUNC BOOL IS_SECONDARY_START_GRID_CREATION()
	IF IS_SECONDARY_START_CHECKPOINT_ALLOWED()
	AND sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_SECONDARY_START_CHECKPOINT_PLACEMENT()
	RETURN IS_SECONDARY_START_CHECKPOINT_ALLOWED()
	AND sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
	AND sFMMCMenu.iSelectedEntity = 0
ENDFUNC

FUNC BOOL IS_START_GRID_WITH_PIT(MODEL_NAMES mn)
	RETURN (mn = INT_TO_ENUM(MODEL_NAMES, HASH("sum_prop_ac_Track_Pit_Stop_16L"))
	OR mn = INT_TO_ENUM(MODEL_NAMES, HASH("sum_prop_ac_Track_Pit_Stop_16R"))
	OR mn = INT_TO_ENUM(MODEL_NAMES, HASH("sum_prop_ac_Track_Pit_Stop_30L"))
	OR mn = INT_TO_ENUM(MODEL_NAMES, HASH("ch_prop_track_pit_stop_01"))
	OR mn = INT_TO_ENUM(MODEL_NAMES, HASH("sum_prop_ac_Track_Pit_Stop_30R")))
ENDFUNC

FUNC BOOL IS_VECTOR_WITHIN_PIT_PROP_AREA(VECTOR vPosToCheck, INT iProp)
	IF DOES_ENTITY_EXIST(sPropStruct.oiObject[iProp])
		VECTOR vMin, vMax, vModelMin, vModelMax
		MODEL_NAMES mn = g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].mn
		GET_MODEL_DIMENSIONS(mn, vModelMin, vModelMax)
		vMin = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(sPropStruct.oiObject[iProp], <<vModelMin.x, 0.0, vModelMin.z>>)
		vMax = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(sPropStruct.oiObject[iProp], <<vModelMax.x, 0.0, 1.0>>)
		
	//	DRAW_BOX_MARKER_FROM_ANGLED_AREA(vMin, vMax, ABSF(vModelMin.y) + vModelMax.y, HUD_COLOUR_BLUE)
		IF IS_POINT_IN_ANGLED_AREA(vPosToCheck, vMin, vMax, ABSF(vModelMin.y) + vModelMax.y)
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC CLEAR_SECONDARY_START_CHECKPOINT_REQUIREMENT_DATA()
	CLEAR_LONG_BIT(sFMMCMenu.iBitActive, SSCP_MENU_ITEM_RACE)
	SECONDARY_START_CHECKPOINT_PLACEMENT sEmpty
	sCurrentVarsStruct.sSecStartCheckpoint = sEmpty
	g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary = <<0.0, 0.0, 0.0>>
ENDPROC

FUNC BOOL IS_SECONDARY_START_CHECKPOINT_REQUIRED()
	
	IF IS_LONG_BIT_SET(sFMMCMenu.iBitActive, SSCP_MENU_ITEM_RACE)
		IF IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
		AND sFMMCMenu.iSelectedEntity != sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp
			CLEAR_SECONDARY_START_CHECKPOINT_REQUIREMENT_DATA()
				PRINTLN("IS_SECONDARY_START_CHECKPOINT_REQUIRED - FALSE 1")
			RETURN FALSE
		ENDIF
		
		IF sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp != -1
			IF sFMMCMenu.iSelectedEntity != sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp
			AND NOT ARE_VECTORS_EQUAL(g_FMMC_STRUCT_ENTITIES.sPlacedProp[sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp].vPos, sCurrentVarsStruct.sSecStartCheckpoint.vStartGridPropPos)
				IF IS_START_GRID_WITH_PIT(g_FMMC_STRUCT_ENTITIES.sPlacedProp[sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp].mn)
				AND IS_VECTOR_WITHIN_PIT_PROP_AREA(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp)
					sCurrentVarsStruct.sSecStartCheckpoint.vStartGridPropPos = g_FMMC_STRUCT_ENTITIES.sPlacedProp[sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp].vPos
					RETURN TRUE
				ELSE
					PRINTLN("IS_SECONDARY_START_CHECKPOINT_REQUIRED - FALSE 2")
					CLEAR_SECONDARY_START_CHECKPOINT_REQUIREMENT_DATA()
					RETURN FALSE
				ENDIF
			ENDIF
			
			IF NOT ARE_VECTORS_ALMOST_EQUAL(sCurrentVarsStruct.sSecStartCheckpoint.vStartGridPos, g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
				IF IS_START_GRID_WITH_PIT(g_FMMC_STRUCT_ENTITIES.sPlacedProp[sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp].mn)
				AND IS_VECTOR_WITHIN_PIT_PROP_AREA(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp)
					sCurrentVarsStruct.sSecStartCheckpoint.vStartGridPos = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
					RETURN TRUE
				ELSE
					CLEAR_SECONDARY_START_CHECKPOINT_REQUIREMENT_DATA()
					RETURN FALSE
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	IF IS_LONG_BIT_SET(sFMMCMenu.iBitActive, SSCP_MENU_ITEM_RACE)
		RETURN TRUE
	ENDIF
		
	IF sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp = -1
		INT iProp
		FOR iProp = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfProps - 1
			IF IS_START_GRID_WITH_PIT(g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].mn)
			AND IS_VECTOR_WITHIN_PIT_PROP_AREA(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, iProp)
				SET_LONG_BIT(sFMMCMenu.iBitActive, SSCP_MENU_ITEM_RACE)
				sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp = iProp
				sCurrentVarsStruct.sSecStartCheckpoint.vStartGridPropPos = g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].vPos
				sCurrentVarsStruct.sSecStartCheckpoint.vStartGridPos = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
				PRINTLN("IS_SECONDARY_START_CHECKPOINT_REQUIRED - Checkpoint is required, setting data!")
				RETURN TRUE
			ENDIF
		ENDFOR
	ELSE
		
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL CAN_SECONDARY_START_CHECKPOINT_CREATION_BE_DONE()
	RETURN IS_SECONDARY_START_CHECKPOINT_ALLOWED()
	AND IS_SECONDARY_START_CHECKPOINT_REQUIRED()
ENDFUNC

PROC SET_PIT_STOP_MARKER_CHECKPOINT(INT iCheckpoint)
	IF sFMMCMenu.iPitStopMarkerCheckpoint != iCheckpoint
		sFMMCMenu.iPitStopMarkerCheckpoint = iCheckpoint
		PRINTLN("SET_PIT_STOP_MARKER_CHECKPOINT - sFMMCMenu.iPitStopMarkerCheckpoint set to ", sFMMCMenu.iPitStopMarkerCheckpoint)
	ENDIF
ENDPROC

PROC PROCESS_PIT_STOP_MARKER_CHECKPOINT()
	
	IF NOT IS_OPEN_WHEEL_RACE()
		EXIT
	ENDIF
	
	IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
		EXIT
	ENDIF
	
	IF sFMMCMenu.iPitStopMarkerCheckpoint != -1
		IF !sFMMCMenu.bPitStopMarkerSecondary
			
			IF NOT FMMC_IS_ROCKSTAR_DEV()
			AND VDIST2_2D(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iPitStopMarkerCheckpoint].vCheckPoint, g_FMMC_STRUCT_ENTITIES.sPlacedZones[0].sPublicZoneData.vZone_Centre) > POW(cfPitStopMarkerRange, 2)
				CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iPitStopMarkerCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarker)
			ENDIF
			
			IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iPitStopMarkerCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarker)
				SET_PIT_STOP_MARKER_CHECKPOINT(-1)
				sFMMCMenu.bPitStopMarkerSecondary = FALSE
				PRINTLN("PROCESS_PIT_STOP_MARKER_CHECKPOINT - Clearing Primary checkpoint pit stop marker")
				REFRESH_MENU_ASAP(sFMMCmenu)
			ENDIF
		ELSE
		
			IF NOT FMMC_IS_ROCKSTAR_DEV()
			AND VDIST2_2D(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iPitStopMarkerCheckpoint].vCheckPointSecondary, g_FMMC_STRUCT_ENTITIES.sPlacedZones[0].sPublicZoneData.vZone_Centre) > POW(cfPitStopMarkerRange, 2)
				CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iPitStopMarkerCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarkerSecondary)
			ENDIF
			
			IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iPitStopMarkerCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarkerSecondary)
				SET_PIT_STOP_MARKER_CHECKPOINT(-1)
				sFMMCMenu.bPitStopMarkerSecondary = FALSE
				PRINTLN("PROCESS_PIT_STOP_MARKER_CHECKPOINT - Clearing Secondary checkpoint pit stop marker")
				REFRESH_MENU_ASAP(sFMMCmenu)
			ENDIF	
		ENDIF
		
		IF sFMMCMenu.iSelectedEntity != sFMMCMenu.iPitStopMarkerCheckpoint
			IF IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarker)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarker)
				REFRESH_MENU_ASAP(sFMMCmenu)
			ENDIF
			IF IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarkerSecondary)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarkerSecondary)
				REFRESH_MENU_ASAP(sFMMCmenu)
			ENDIF
		ENDIF
		
		EXIT
	ENDIF
	
	INT iCheckpointLoop
	FOR iCheckpointLoop = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints-1
		IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointLoop].iCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarker)
			SET_PIT_STOP_MARKER_CHECKPOINT(iCheckpointLoop)
			sFMMCMenu.bPitStopMarkerSecondary = FALSE
			PRINTLN("PROCESS_PIT_STOP_MARKER_CHECKPOINT - Setting Primary checkpoint pit stop marker to ", sFMMCMenu.iPitStopMarkerCheckpoint)
			BREAKLOOP
		ELIF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointLoop].iCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarkerSecondary)
			SET_PIT_STOP_MARKER_CHECKPOINT(iCheckpointLoop)
			sFMMCMenu.bPitStopMarkerSecondary = TRUE
			PRINTLN("PROCESS_PIT_STOP_MARKER_CHECKPOINT - Setting Secondary checkpoint pit stop marker to ", sFMMCMenu.iPitStopMarkerCheckpoint)
			BREAKLOOP
		ENDIF
	ENDFOR

ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////        	  	Change Menu Bits		       	//////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

PROC CLEAR_ALL_MAIN_MENU_BITS(structFMMC_MENU_ITEMS &menu)

	CLEAR_LONG_BIT(menu.iBitActive, CHP_MENU_ITEM_RACE)
	CLEAR_LONG_BIT(menu.iBitActive, TRIG_MENU_ITEM_RACE)
	CLEAR_LONG_BIT(menu.iBitActive, PPU_MENU_ITEM_RACE)
	CLEAR_LONG_BIT(menu.iBitActive, PRO_MENU_ITEM_RACE)
	CLEAR_LONG_BIT(menu.iBitActive, MAP_MENU_ITEM_RACE)
	CLEAR_LONG_BIT(menu.iBitActive, RES_MENU_ITEM_RACE)
	CLEAR_LONG_BIT(menu.iBitActive, STU_MENU_ITEM_RACE)
	CLEAR_LONG_BIT(menu.iBitActive, HID_MENU_ITEM_RACE)
	CLEAR_LONG_BIT(menu.iBitActive, PAN_MENU_ITEM_RACE)
	CLEAR_LONG_BIT(menu.iBitActive, FIN_MENU_ITEM_RACE)
	CLEAR_LONG_BIT(menu.iBitActive, ZNE_MENU_ITEM_RACE)
	
ENDPROC

/// PURPOSE:
///    Turns on the menu options once a trigger has been placed.
PROC SET_MENU_BITS_TRIGGER_PLACED()

	SET_LONG_BIT(sFMMCMenu.iBitActive, CHP_MENU_ITEM_RACE)	//~s~Drop a check point.
	SET_LONG_BIT(sFMMCMenu.iBitActive, PRO_MENU_ITEM_RACE)	//~s~Drop a Prop.
	SET_LONG_BIT(sFMMCMenu.iBitActive, ARENA_PRO_MENU_ITEM_RACE)	//~s~Drop a Prop.
	SET_LONG_BIT(sFMMCMenu.iBitActive, HID_MENU_ITEM_RACE)	//Hidden Prop
	SET_LONG_BIT(sFMMCMenu.iBitActive, RES_MENU_ITEM_RACE) 	// Delete all
	SET_LONG_BIT(sFMMCMenu.iBitActive, PAN_MENU_ITEM_RACE)
	SET_LONG_BIT(sFMMCMenu.iBitActive, ZNE_MENU_ITEM_RACE)
	
ENDPROC

/// PURPOSE:
///    Turns on the menu options once a starting grid has been placed.
PROC SET_MENU_BITS_GRID_PLACED()

	IF NOT IS_AIR_RACE_CREATOR()
		SET_LONG_BIT(sFMMCMenu.iBitActive, PPU_MENU_ITEM_RACE)	//~s~Drop a weapon.	
		SET_LONG_BIT(sFMMCMenu.iBitActive, STU_MENU_ITEM_RACE)	//~s~Stunt Jump
	ENDIF	
	SET_LONG_BIT(sFMMCMenu.iBitActive, PRO_MENU_ITEM_RACE)	//~s~Drop a Prop.	
	SET_LONG_BIT(sFMMCMenu.iBitActive, ARENA_PRO_MENU_ITEM_RACE)	//~s~Drop a Prop.
	SET_LONG_BIT(sFMMCMenu.iBitActive, FIN_MENU_ITEM_RACE)
	
ENDPROC

PROC CHECK_FOR_ILLEGAL_SECONDARY_CHECKPOINTS()

	IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0

		IF IS_RACE_P2P()
		AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[g_FMMC_STRUCT.iNumberOfCheckpoints-1].vCheckPointSecondary)
		
			PRINTLN("[LH][P2PCheckpoints] Found a secondary checkpoint at the end of the P2P race! Removing it!")
		
			g_FMMC_STRUCT.sPlacedCheckpoint[g_FMMC_STRUCT.iNumberOfCheckpoints-1].vCheckPointSecondary			= <<0,0,0>>
			g_FMMC_STRUCT.sPlacedCheckpoint[g_FMMC_STRUCT.iNumberOfCheckpoints-1].fCheckPointRespawnSecondary 	= 0.0
			CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[g_FMMC_STRUCT.iNumberOfCheckpoints-1].iCheckpointBitset, ciCHECKPOINT_ROUND_SECONDARY)
			CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[g_FMMC_STRUCT.iNumberOfCheckpoints-1].iCheckpointBitset, ciCHECKPOINT_WATER_SECONDARY)
			CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[g_FMMC_STRUCT.iNumberOfCheckpoints-1].iCheckpointBitset, ciCHECKPOINT_AIR_SECONDARY)
			CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[g_FMMC_STRUCT.iNumberOfCheckpoints-1].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
		ENDIF
		
	ENDIF

ENDPROC

/// PURPOSE:
///    Updates the race type and alters the laps option.
PROC MAINTAIN_POINT_TO_POINT_OPTION()
	IF g_FMMC_STRUCT.iPointToPoint = 1
		IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_STANDARD
			SET_RACE_TYPE(FMMC_RACE_TYPE_P2P)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BOAT
			SET_RACE_TYPE(FMMC_RACE_TYPE_BOAT_P2P)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_AIR
			SET_RACE_TYPE(FMMC_RACE_TYPE_AIR_P2P)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_STUNT
			SET_RACE_TYPE(FMMC_RACE_TYPE_STUNT_P2P)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_TARGET
			SET_RACE_TYPE(FMMC_RACE_TYPE_TARGET_P2P)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_DESTRUCTION_DERBY
			SET_RACE_TYPE(FMMC_RACE_TYPE_DESTRUCTION_DERBY_P2P)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_ARCADE_RACE
			SET_RACE_TYPE(FMMC_RACE_TYPE_ARCADE_RACE_P2P)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_OPEN_WHEEL
			SET_RACE_TYPE(FMMC_RACE_TYPE_OPEN_WHEEL_P2P)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_HSW
			SET_RACE_TYPE(FMMC_RACE_TYPE_HSW_P2P)
		ENDIF
		
		IF IS_BIT_SET(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_NO_LAPS)
			IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
				IF DOES_BLIP_EXIST(sCheckpointStruct.bi[g_FMMC_STRUCT.iNumberOfCheckPoints-1])
					REMOVE_BLIP(sCheckpointStruct.bi[g_FMMC_STRUCT.iNumberOfCheckPoints-1])
				ENDIF
			ENDIF
			
			CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_NO_LAPS)
		ENDIF
	ELSE
		IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_P2P
			SET_RACE_TYPE(FMMC_RACE_TYPE_STANDARD)
			PRINTLN("PD RACE TYPE: Setting Race type to FMMC_RACE_TYPE_STANDARD 1")
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BOAT_P2P
			SET_RACE_TYPE(FMMC_RACE_TYPE_BOAT)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_AIR_P2P
			SET_RACE_TYPE(FMMC_RACE_TYPE_AIR)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_STUNT_P2P
			SET_RACE_TYPE(FMMC_RACE_TYPE_STUNT)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_TARGET_P2P
			SET_RACE_TYPE(FMMC_RACE_TYPE_TARGET)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_DESTRUCTION_DERBY_P2P
			SET_RACE_TYPE(FMMC_RACE_TYPE_DESTRUCTION_DERBY)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_ARCADE_RACE_P2P
			SET_RACE_TYPE(FMMC_RACE_TYPE_ARCADE_RACE)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_OPEN_WHEEL_P2P
			SET_RACE_TYPE(FMMC_RACE_TYPE_OPEN_WHEEL)
		ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_HSW_P2P
			SET_RACE_TYPE(FMMC_RACE_TYPE_HSW)
		ENDIF
		
		IF NOT IS_BIT_SET(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_NO_LAPS)
			IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
				IF DOES_BLIP_EXIST(sCheckpointStruct.bi[g_FMMC_STRUCT.iNumberOfCheckPoints-1])
					REMOVE_BLIP(sCheckpointStruct.bi[g_FMMC_STRUCT.iNumberOfCheckPoints-1])
				ENDIF
			ENDIF
			
			SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_NO_LAPS)
		ENDIF
	ENDIF
	
	CHECK_FOR_ILLEGAL_SECONDARY_CHECKPOINTS()
	
ENDPROC

//Set up the menu
PROC MENU_INITILISATION()
	
	sFMMCmenu.sSubTypeName[CREATION_TYPE_PROPS]                 = GET_CREATOR_NAME_FOR_PROP_MODEL(GET_CREATOR_PROP_MODEL(sFMMCmenu.iPropLibrary, sFMMCmenu.iPropType))
	sFMMCmenu.sSubTypeName[CREATION_TYPE_DYNOPROPS]             = GET_CREATOR_NAME_FOR_PROP_MODEL(GET_CREATOR_PROP_MODEL(sFMMCmenu.iPropLibrary, sFMMCmenu.iPropType))
	
	MAINTAIN_POINT_TO_POINT_OPTION()
	
	IF HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator)
		if NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartPos)
			SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_CREATOR)
			SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_OPTIONS)
			SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_SAVE)
			SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_EXIT)
			
			SET_LONG_BIT(sFMMCMenu.iBitActive, TRIG_MENU_ITEM_RACE)
			SET_LONG_BIT(sFMMCMenu.iBitActive, PAN_MENU_ITEM_RACE)
			SET_LONG_BIT(sFMMCMenu.iBitActive, CHP_MENU_ITEM_RACE)
			SET_LONG_BIT(sFMMCMenu.iBitActive, RES_MENU_ITEM_RACE)
			
			SET_LONG_BIT(sFMMCMenu.iBitActive, FIN_MENU_ITEM_RACE)
			
			IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
				SET_LONG_BIT(sFMMCMenu.iBitActive, PPU_MENU_ITEM_RACE)
				SET_LONG_BIT(sFMMCMenu.iBitActive, PRO_MENU_ITEM_RACE)
				SET_LONG_BIT(sFMMCMenu.iBitActive, ARENA_PRO_MENU_ITEM_RACE)
				SET_LONG_BIT(sFMMCMenu.iBitActive, HID_MENU_ITEM_RACE)
				SET_LONG_BIT(sFMMCMenu.iBitActive, STU_MENU_ITEM_RACE)
				SET_LONG_BIT(sFMMCMenu.iBitActive, FIN_MENU_ITEM_RACE)
				SET_LONG_BIT(sFMMCMenu.iBitActive, ZNE_MENU_ITEM_RACE)
				
				IF g_FMMC_STRUCT.iNumberOfCheckPoints > 1
				AND NOT IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_DEFAULT_VEHICLE_SECTION)
					SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	IF g_FMMC_STRUCT.iVehicleModel = 99
		/*CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_VEHICLE_CLASS)
		CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_DEFAULT_VEHICLE)
		CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_CLASS_CHOOSE)*/
	ENDIF
	
	REFRESH_MENU(sFMMCMenu)
	
ENDPROC

PROC SET_GRID_WIDTH(FLOAT fNewValue)
	IF g_FMMC_STRUCT.fGridWidth = fNewValue
		EXIT
	ENDIF
	DEBUG_PRINTCALLSTACK()
	PRINTLN("SET_GRID_WIDTH - g_FMMC_STRUCT.fGridWidth Set to ", fNewValue)
	g_FMMC_STRUCT.fGridWidth = fNewValue
ENDPROC
PROC SET_GRID_LENGTH(FLOAT fNewValue)
	IF g_FMMC_STRUCT.fGridLength = fNewValue
		EXIT
	ENDIF
	DEBUG_PRINTCALLSTACK()
	PRINTLN("SET_GRID_LENGTH - g_FMMC_STRUCT.fGridLength Set to ", fNewValue)
	g_FMMC_STRUCT.fGridLength = fNewValue
ENDPROC
PROC SET_GRID_UD_SPACE(FLOAT fNewValue)
	IF g_FMMC_STRUCT.fUD_GridSpacing = fNewValue
		EXIT
	ENDIF
	DEBUG_PRINTCALLSTACK()
	PRINTLN("SET_GRID_UD_SPACE - g_FMMC_STRUCT.fUD_GridSpacing Set to ", fNewValue)
	g_FMMC_STRUCT.fUD_GridSpacing = fNewValue
ENDPROC
PROC SET_GRID_LR_SPACE(FLOAT fNewValue)
	IF g_FMMC_STRUCT.fLR_GridSpacing = fNewValue
		EXIT
	ENDIF
	DEBUG_PRINTCALLSTACK()
	PRINTLN("SET_GRID_LR_SPACE - g_FMMC_STRUCT.fLR_GridSpacing Set to ", fNewValue)
	g_FMMC_STRUCT.fLR_GridSpacing = fNewValue
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////        	AVAILABLE VEHICLES CHECKS  	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
///    
/// PURPOSE:
///    Checks to see if any car classes have been selected
/// RETURNS:
///    TRUE - If a car class if active, false otherwise
FUNC BOOL ARE_ANY_CAR_BITS_SET(INT iIgnoreBitSet = 0)

	IF IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_COMPACTS) 	AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_COMPACTS) 	AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_COMPACTS)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_SEDANS) 		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_SEDANS) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_SEDANS)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_SUV) 		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_SUV) 			AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_SUV)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_COUPES) 		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_COUPES) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_COUPES)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_MUSCLE)		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_MUSCLE) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_MUSCLE)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_CLASSICS) 	AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_CLASSICS) 	AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_CLASSICS)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_SPORTS) 		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_SPORTS) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_SPORTS)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_SUPER) 		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_SUPER) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_SUPER)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_OFF_ROAD) 	AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_OFF_ROAD) 	AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_OFF_ROAD)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_INDUSTRIAL) 	AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_INDUSTRIAL) 	AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_INDUSTRIAL)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_UTILITY) 	AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_UTILITY)		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_UTILITY)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_VANS)		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_VANS) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_VANS)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_SPECIAL)		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_SPECIAL) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_SPECIAL)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_WEAPONISED)	AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_WEAPONISED) 	AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_WEAPONISED)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_CONTENDER)	AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_CONTENDER) 	AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_CONTENDER)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_OPEN_WHEEL)	AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_OPEN_WHEEL) 	AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_OPEN_WHEEL)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_GOKART)		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_GOKART) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_GOKART)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_TUNER)		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_TUNER) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_TUNER)
	#IF FEATURE_GEN9_EXCLUSIVE
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_HSW)			AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_HSW) 			AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_HSW)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_HSW_T1)		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_HSW_T1) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_HSW_T1)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_HSW_T2)		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_HSW_T2) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_HSW_T2)
	OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_HSW_T3)		AND IS_BIT_SET(sFMMCmenu.iClassActive, FMMC_VEHICLE_CLASS_HSW_T3) 		AND NOT IS_BIT_SET(iIgnoreBitSet, FMMC_VEHICLE_CLASS_HSW_T3)
	#ENDIF
		RETURN TRUE
	ENDIF

	RETURN FALSE

ENDFUNC

/// PURPOSE:
///    Checks to see if this is a cycle race only
/// RETURNS:
///    TRUE - If it is a cycle race only
FUNC BOOL IS_THIS_A_CYCLE_ONLY()

	IF IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_CYCLES)
	AND NOT ARE_ANY_CAR_BITS_SET()
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

/// PURPOSE:
///    Checks to see if this is a bike race only.
/// RETURNS:
///    TRUE - If i is a cycle race only
FUNC BOOL IS_THIS_A_BIKE_ONLY()

	IF IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_BIKES)
	AND NOT ARE_ANY_CAR_BITS_SET()
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_THIS_RACE_THIS_VEHICLE_CLASS_ONLY(INT iVehicleClass)
	INT iIgnoreBitSet 
	
	SET_BIT(iIgnoreBitSet, iVehicleClass)
	
	IF IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet, iVehicleClass)
	AND NOT ARE_ANY_CAR_BITS_SET(iIgnoreBitSet)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_THIS_RC_CAR_RACE()
	RETURN mnRaceCar = RCBANDITO
ENDFUNC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////				IPLS				//////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

PROC HANDLE_REQUESTED_IPL(BOOL bIsSet, STRING sIPLRequested)
	IF bIsSet
	AND NOT IS_IPL_ACTIVE(sIPLRequested)
		REQUEST_IPL(sIPLRequested)
	ELIF NOT bIsSet
	AND IS_IPL_ACTIVE(sIPLRequested)
		REMOVE_IPL(sIPLRequested)
	ENDIF
ENDPROC	

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////              Script Clean UP	                //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////


/// PURPOSE:
/// Used to delete a checkpoints blip. Useful when editing a checkpoint
PROC DELETE_CHECKPOINT_BLIP(INT iCheckpoint)
	//Delete the one we are editing so the arrows inside update
	IF DOES_BLIP_EXIST(sCheckpointStruct.bi[iCheckpoint])
		REMOVE_BLIP(sCheckpointStruct.bi[iCheckpoint])
	ENDIF
ENDPROC

PROC DELETE_CHECKPOINT_SECONDARY_BLIP(INT iCheckpoint)
	//Delete the one we are editing so the arrows inside update
	IF DOES_BLIP_EXIST(sCheckpointStruct.biSecondary[iCheckpoint])
		REMOVE_BLIP(sCheckpointStruct.biSecondary[iCheckpoint])
	ENDIF
ENDPROC

/// PURPOSE:
///    Deletes checkpoints and blips, but does not clear their data
PROC DELETE_BLIPS_AND_CHECKPOINTS()
	INT i
	REPEAT GET_FMMC_MAX_NUM_CHECKPOINTS() i
		IF g_FMMC_STRUCT.iNumberOfCheckPoints < GET_FMMC_MAX_NUM_CHECKPOINTS()
			DELETE_CHECKPOINT_BLIP(i)
			DELETE_CHECKPOINT_SECONDARY_BLIP(i)
		ENDIF
	ENDREPEAT
	REPEAT FMMC_MAX_NUM_CHECKPOINT_INDICES i
		CLEAR_CHECKPOINT_MARKER_STRUCT(sCheckpointStruct.sCheckpointIndexStruct[i])
	ENDREPEAT
	REPEAT FMMC_MAX_NUM_ZONES i
		IF DOES_BLIP_EXIST(bi_ZoneBlip[i])
			REMOVE_BLIP(bi_ZoneBlip[i])
		ENDIF
	ENDREPEAT
ENDPROC

/// PURPOSE:
///  Deletes the vehicles that are make up the starting grid. Also removes the players vehicle if the player is not in it.
PROC DELETE_STARTING_GRID_VEHICLES()

	INT i

	FOR i = 0 To g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1
		IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
			DELETE_VEHICLE(sVehStruct.viRaceCar[i])
		ENDIF
	ENDFOR
	
	IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
		IF DOES_ENTITY_EXIST(viPlayerCar)
			DELETE_VEHICLE(viPlayerCar)
		ENDIF
	ENDIF
		
ENDPROC

PROC CLEANUP_HIDE_PROPS()

	LEGACY_CLEANUP_WORLD_PROPS(sRunTimeWorldPropData)
	REMOVE_ALL_COVER_BLOCKING_AREAS()
ENDPROC

PROC RELEASE_ALL_RACE_AUDIO_BANKS()
	RELEASE_NAMED_SCRIPT_AUDIO_BANK("DLC_STUNT/STUNT_RACE_01")
	RELEASE_NAMED_SCRIPT_AUDIO_BANK("DLC_STUNT/STUNT_RACE_02")
	RELEASE_NAMED_SCRIPT_AUDIO_BANK("DLC_STUNT/STUNT_RACE_03")
	RELEASE_NAMED_SCRIPT_AUDIO_BANK("HUD_321_GO")
	RELEASE_NAMED_SCRIPT_AUDIO_BANK("MP_RACES_SLIPSTREAM")
	RELEASE_NAMED_SCRIPT_AUDIO_BANK("DLC_AIRRACES/AIR_RACE_01")
	RELEASE_NAMED_SCRIPT_AUDIO_BANK("DLC_AIRRACES/AIR_RACE_02")
	
	PRINTLN("[NET_RACES] [RACE_AUDIO] RELEASE_ALL_RACE_AUDIO_BANKS ")
ENDPROC

//Cleanup Mission Data
PROC SCRIPT_CLEANUP(BOOL bSetWorldActive)//FMMC_LOCAL_STRUCT &sFMMCdata, FMMC_CAM_DATA &sCamData2 )
	
	//IF GET_NUMBER_OF_THREADS_RUNNING_THIS_SCRIPT("FM_Main_Menu") = 0
	IF GET_NUMBER_OF_THREADS_RUNNING_THE_SCRIPT_WITH_THIS_HASH(HASH("FM_Main_Menu")) = 0
		SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
	ENDIF
	
	SET_SCALEFORM_MOVIE_AS_NO_LONGER_NEEDED(SF_Movie_Gallery_Shutter_Index)	
	
	IF DOES_BLIP_EXIST(GET_MAIN_PLAYER_BLIP_ID())
		SET_BLIP_SCALE(GET_MAIN_PLAYER_BLIP_ID(), BLIP_SIZE_NETWORK_PED)
	ENDIF
	IF DOES_CAM_EXIST(sCamData.cam)
		DESTROY_CAM(sCamData.cam)
	ENDIF
	IF DOES_BLIP_EXIST(bCameraPanBlip)
		REMOVE_BLIP(bCameraPanBlip)
	ENDIF
	IF DOES_BLIP_EXIST(bPhotoBlip)
		REMOVE_BLIP(bPhotoBlip)
	ENDIF
	
	DO_BLIMP_SIGNS(sBlimpSign, TRUE)
	//DO_BLIMP_TEXT(TRUE)
	
	INT i
	
	RELEASE_ALL_RACE_AUDIO_BANKS()
	
	FOR i = 0 TO (FMMC_MAX_NUM_STUNTJUMPS-1)
		IF IS_BIT_SET(sCurrentVarsStruct.iStuntJumpBitSet, i)
			CLEAR_BIT(sCurrentVarsStruct.iStuntJumpBitSet, i)
			DELETE_STUNT_JUMP(sCurrentVarsStruct.sjsID[i])
			g_FMMC_STRUCT.sStuntJumps[i].vStartPos = <<0,0,0>>
			g_FMMC_STRUCT.sStuntJumps[i].vEndPos = <<0,0,0>>
			g_FMMC_STRUCT.sStuntJumps[i].vCameraPos = <<0,0,0>>
		ENDIF
	ENDFOR
	IF DOES_ENTITY_EXIST(PLAYER_PED_ID())
	AND NOT IS_PED_DEAD_OR_DYING(PLAYER_PED_ID())
		SET_PED_CONFIG_FLAG(PLAYER_PED_ID(),PCF_WillFlyThroughWindscreen,FALSE)
		SET_PED_CAN_BE_KNOCKED_OFF_VEHICLE(PLAYER_PED_ID(), KNOCKOFFVEHICLE_DEFAULT)
	ENDIF
	DISABLE_STUNT_JUMP_SET(ciUGC_PLAYER_SJS_GROUP)
	ENABLE_STUNT_JUMP_SET(0)
	ENABLE_STUNT_JUMP_SET(1)
	
	g_FMMC_STRUCT.iNumberOfSj = 0 
	g_FMMC_STRUCT_ENTITIES.iNumberOfWeapons = 0
	
	SET_LOCAL_PLAYER_AS_GHOST(FALSE, TRUE)
	
	IF iSprintSoundID >= 0
		IF NOT HAS_SOUND_FINISHED(iSprintSoundID)
			STOP_SOUND(iSprintSoundID)
		ENDIF
	ENDIF
	
	CLEANUP_RACE_BEAST_MODE()
	REMOVE_PARTICLE_FX_FROM_ENTITY(PLAYER_PED_ID())
	//Reset start
	g_FMMC_STRUCT.vStartPos = <<0.0, 0.0, 0.0>>
	
	//Reset Camera
	g_FMMC_STRUCT.vCameraPanPos = <<0.0, 0.0, 0.0>>
	
	COMMON_FMMC_SCRIPT_CLEAN_UP(sPedStruct,	sVehStruct,	sWepStruct,	sObjStruct,sPropStruct, sDynoPropStruct, sInvisibleObjects, sCurrentVarsStruct, sFMMCmenu, TRUE, bSetWorldActive) 
	iDoorSetupStage = 0
	//iCurrentActivePTFX = 0
	
	SET_CREATOR_AUDIO(FALSE, FALSE)
	
	SET_ACTIVE_MENU(sFMMCMenu, eFmmc_TOP_MENU)
	
	IF DOES_ENTITY_EXIST(oiRepawnAnchor)
		DELETE_OBJECT(oiRepawnAnchor)
	ENDIF
	
	FOR i = 0 TO 2
		IF DOES_ENTITY_EXIST(checkpointPeds[i])
			DELETE_PED(checkpointPeds[i])
		ENDIF
	ENDFOR
	FOR i = 0 TO FMMC_MAX_VEHICLES-1
		IF DOES_ENTITY_EXIST(sPedStruct.piPed[i])
			DELETE_PED(sPedStruct.piPed[i])
		ENDIF
	ENDFOR
	CLEAR_CACHED_AVAILABLE_VEHICLE_COUNTS()
	
	DELETE_BLIPS_AND_CHECKPOINTS()
	CLEANUP_MENU_ASSETS()
	CLEANUP_HIDE_PROPS()
	
	//Reset mission type
	g_FMMC_STRUCT.iMissionType = 0
	SET_RACE_TYPE(0)
	
	CLEANUP_ALL_INTERIORS(g_ArenaInterior)
	
	//Clears custom weather such as the weather effects from Transform - Inferno (Bug 3846991)
	CLEAR_OVERRIDE_WEATHER()
	
	RESET_SCRIPT_GFX_ALIGN()
	
	CLEAR_HELP()
	#IF IS_DEBUG_BUILD
		SET_DEBUG_LINES_AND_SPHERES_DRAWING_ACTIVE(FALSE)
	#ENDIF

	PRINTLN("TERMINATE THE RACE CREATOR. WORLD ACTIVE = ", bSetWorldActive)
	SET_IN_ARENA_MODE(FALSE)
	SET_VEHICLE_COMBAT_MODE(FALSE)
	ARENA_CLEANUP(TRUE, DEFAULT, TRUE, TRUE)
	
	g_bFMMC_EnteredRaceCreatorAsOpenWheel = FALSE
	g_bFMMC_EnteredRaceCreatorAsPursuit = FALSE
	g_bFMMC_EnteredRaceCreatorAsStreet = FALSE
	#IF FEATURE_GEN9_EXCLUSIVE
	g_bFMMC_EnteredRaceCreatorAsHSW = FALSE
	#ENDIF
	g_iMyRaceTyresSelection = 0
	
	HEIST_ISLAND_LOADING__UNLOAD_ISLAND_IPLS()
	UNLOAD_MISSION_ISLAND_CUSTOMISATION()
	
	IF IS_BIT_SET(g_FMMC_STRUCT.iInteriorBS, INTERIOR_UNION_DEPOSITORY)
		SET_BUILDING_STATE(BUILDINGNAME_ES_BANK_CAR_PARK_SHUTTERS, BUILDINGSTATE_NORMAL) 
		SET_BUILDING_STATE(BUILDINGNAME_IPL_BIG_SCORE_BANK, BUILDINGSTATE_NORMAL)
		CLEAN_UP_INTERIOR(INTERIOR_DT1_03_CARPARK)
	ENDIF
	
	TERMINATE_THIS_THREAD()
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////        	    DRAW Menu		       	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

/// PURPOSE:
///    Finds out if the selected menu item will do an action, eg Capture a photo
/// RETURNS:
///    True if the menu item will perform an action when accept is pressed
FUNC BOOL IS_THIS_OPTION_A_MENU_ACTION()	
	
	IF sFMMCmenu.sMenuAction[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] != eFmmc_Action_Null
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

//// PURPOSE:
 ///    Finds out if the selected menu item will lead to another item eg Vehicle Menu
 /// RETURNS:
 ///    The menu item is a doorway to another menu when accept is pressed
FUNC BOOL IS_THIS_OPTION_A_MENU_GOTO()	
	INT iMenuSelection = GET_CREATOR_MENU_SELECTION(sFMMCmenu)
	
	IF iMenuSelection >= 0
	AND iMenuSelection < MAX_MENU_ITEMS
		IF sFMMCmenu.sMenuGoto[iMenuSelection] != eFmmc_Null_item
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

/// PURPOSE:
///    Decides if the menu item can be toggled by pressing left/right
/// RETURNS:
///    True if the menu item can scroll through various options
FUNC BOOL IS_THIS_OPTION_TOGGLEABLE()
	IF g_sMenuData.bItemToggleable[1] = FALSE
		RETURN FALSE
	ENDIF
	IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE
		IF IS_THIS_OPTION_A_MENU_ACTION()
			RETURN FALSE
		ELSE
			IF (GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_VEHICLE_CLASS AND GET_NUMBER_OF_ACTIVE_VEHICLE_CLASSES(sFMMCmenu) = 1)
			OR (GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_DEFAULT_VEHICLE AND (GET_NUMBER_OF_ACTIVE_VEHICLES_IN_DEFAULT_CLASS() = 1))
				RETURN FALSE
			ENDIF
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN TRUE
ENDFUNC

/// PURPOSE:
///    Checks to see if the menu item has its Bit set and therefore can be scrolled left/right or selected.
/// RETURNS:
///    True if you can use the item.
FUNC BOOL IS_THIS_OPTION_SELECTABLE()
	
	IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
		IF NOT IS_LONG_BIT_SET(sFMMCMenu.iBitActive, GET_CREATOR_MENU_SELECTION(sFMMCmenu))
			RETURN FALSE
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU
		IF NOT IS_BIT_SET(sFMMCmenu.iTopMenuActive, GET_CREATOR_MENU_SELECTION(sFMMCmenu))
			RETURN FALSE
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) > 31
			RETURN TRUE
		ENDIF
		IF NOT IS_BIT_SET(sFMMCmenu.iOptionsMenuBitSet, GET_CREATOR_MENU_SELECTION(sFMMCmenu))
			RETURN FALSE
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_RACE_DELETE_BASE
		IF sFMMCmenu.sMenuAction[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] = eFmmc_Reset_Checkpoints
		AND g_FMMC_STRUCT.iNumberOfCheckPoints = 0
			RETURN FALSE
		ELIF sFMMCmenu.sMenuAction[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] = eFmmc_Reset_Weapons
		AND g_FMMC_STRUCT_ENTITIES.iNumberOfWeapons = 0
			RETURN FALSE
		ELIF sFMMCmenu.sMenuAction[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] = eFmmc_Reset_Props
		AND g_FMMC_STRUCT_ENTITIES.iNumberOfProps = 0
			RETURN FALSE
		ELIF sFMMCmenu.sMenuAction[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] = eFmmc_Reset_DynamicProps
		AND g_FMMC_STRUCT_ENTITIES.iNumberOfDynoProps = 0
			RETURN FALSE
		ELIF sFMMCmenu.sMenuAction[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] = eFmmc_Reset_Removed_Fixtures
		AND g_FMMC_STRUCT_ENTITIES.iNumberOfWorldProps = 0
			RETURN FALSE
		ELIF sFMMCmenu.sMenuAction[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] = eFmmc_Reset_StuntJumps
		AND g_FMMC_STRUCT.iNumberOfSj = 0
			RETURN FALSE
		ELIF sFMMCmenu.sMenuAction[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] = eFmmc_Reset_Units
		AND g_FMMC_STRUCT_ENTITIES.iNumberOfUnitsPlaced = 0
			RETURN FALSE
		ENDIF
	ENDIF
	RETURN TRUE
ENDFUNC

/// PURPOSE:
///  Deals with buttons icons etc inside menus.
PROC RESET_UP_BUTTON_HELP()
	
	PRINTLN("RESET_UP_BUTTON_HELP - REMOVE_MENU_HELP_KEYS")
	REMOVE_MENU_HELP_KEYS()
	
	INT iBitSet
	
	IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
		
		IF (sCurrentVarsStruct.bitsetOkToPlace = BS_CAN_PLACE
		OR IS_AIR_RACE_CREATOR()) AND (sFMMCmenu.sActiveMenu != eFmmc_RADIO_MENU)
			IF NOT IS_BIT_SET(iHelpBitSet, biEditingCheckPoint )
				IF ((IS_BIT_SET(iHelpBitSet, biTutorialRunning) AND tutRaceCreator.tutorialStage > RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH_HELP)
				OR NOT IS_BIT_SET(iHelpBitSet, biTutorialRunning))
					IF sFMMCmenu.sActiveMenu != eFmmc_MAIN_OPTIONS_BASE
					AND NOT IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
						SET_BIT(iBitSet, FMMC_HELP_BUTTON_SWITCH_CAM)
					ENDIF
				ENDIF
			ENDIF
		ENDIF
		
		if NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_ZOOM)	
		ENDIF
		
		IF IS_THIS_OPTION_SELECTABLE()
			AND IS_THIS_OPTION_TOGGLEABLE()
			AND NOT IS_THIS_OPTION_A_MENU_GOTO()
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_CYCLE_OPTIONS)
		ENDIF
			
		IF sFMMCmenu.sActiveMenu = eFmmc_RADIO_MENU
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_CYCLE_OPTIONS)
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_BACK)
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_STUNT_JUMP_BASE
			IF g_FMMC_STRUCT.iNumberOfSj < FMMC_MAX_NUM_STUNTJUMPS
				IF IS_VECTOR_ZERO(g_FMMC_STRUCT.sStuntJumps[g_FMMC_STRUCT.iNumberOfSj].vCameraPos)
				AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sStuntJumps[g_FMMC_STRUCT.iNumberOfSj].vStartPos)	
					SET_BIT(iBitSet, FMMC_HELP_BUTTON_HEIGHT)
				ENDIF
			ENDIF
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
			IF IS_AIR_RACE_CREATOR()
			AND NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_HEIGHT)
			ENDIF
			IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)	
			OR NOT IS_AIR_RACE_CREATOR()
				IF g_FMMC_STRUCT.iNumberOfCheckPoints < GET_FMMC_MAX_NUM_CHECKPOINTS()-1
					SET_BIT(iBitSet, FMMC_HELP_BUTTON_ROTATE)
				ENDIF
			ENDIF
			
		ELSE
			IF sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE
			OR sFMMCmenu.sActiveMenu = eFmmc_DYNOPROP_BASE
			OR sFMMCmenu.sActiveMenu = eFmmc_PUBLIC_ZONES
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_ROTATE)
			ENDIF
		ENDIF
		
		IF CAN_PROP_ROTATION_BE_RESET(sFMMCmenu, sCurrentVarsStruct)
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_CLEAR_ROTATION)
		ENDIF
		
		IF IS_BIT_SET(iHelpBitSet, bCanInsertCheck)
		AND sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			IF g_FMMC_STRUCT.iNumberOfCheckPoints > 1
				IF g_FMMC_STRUCT.iNumberOfCheckPoints < GET_FMMC_MAX_NUM_CHECKPOINTS()-1
					SET_BIT(iBitSet, FMMC_HELP_BUTTON_INSERT) //INSERT
				ENDIF
			ENDIF
		ELSE
			IF IS_BIT_SET(iLocalBitSet, biCanEditEntityInCorona)
			AND sFMMCMenu.iSelectedEntity = -1
				IF sFMMCmenu.iEntityCreation != CREATION_TYPE_STUNT_JUMPS
					SET_BIT(iBitSet, FMMC_HELP_BUTTON_EDIT)
					IF bCanGrabSecondary
						SET_BIT(iBitSet, FMMC_HELP_BUTTON_REMOVE_OBJECTS)
					ENDIF
				ENDIF
			ELSE
				IF sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE
				OR sFMMCmenu.sActiveMenu = eFmmc_PROP_ADVANCED_OPTIONS
				OR sFMMCmenu.sActiveMenu = eFmmc_DYNOPROP_BASE
				OR sFMMCmenu.sActiveMenu = eFMMC_GENERIC_OVERRIDE_POSITION
				OR sFMMCmenu.sActiveMenu = eFmmc_GENERIC_OVERRIDE_ROTATION
				OR sFMMCmenu.sActiveMenu = eFmmc_SNAPPING_OPTIONS
					IF IS_THIS_OPTION_SELECTABLE()
						IF IS_THIS_OPTION_A_MENU_GOTO()
						OR IS_THIS_OPTION_A_MENU_ACTION()
							SET_BIT(iBitSet, FMMC_HELP_BUTTON_SELECT)
						ENDIF
					ENDIF
					IF NOT IS_LONG_BIT_SET(sCurrentVarsStruct.iTooManyEntities, ciDRAW_CORONA)
					OR sFMMCMenu.iSelectedEntity != -1
						IF sCurrentVarsStruct.bitsetOkToPlace = BS_CAN_PLACE
						AND sCurrentVarsStruct.bAreaIsGoodForPlacement
							SET_BIT(iBitSet, FMMC_HELP_BUTTON_PLACE)
						ENDIF
					ENDIF
				ELIF (sFMMCmenu.sActiveMenu = eFmmc_PICKUP_BASE
				OR sFMMCmenu.sActiveMenu = eFmmc_SELECT_START_END)
				AND sCurrentVarsStruct.bFirstShapeTestCheckDone = FALSE
					SET_BIT(iBitSet, FMMC_HELP_BUTTON_SELECT)
				ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
				OR sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU
				OR sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE
				OR sFMMCmenu.sActiveMenu = eFMMC_OPEN_WHEEL_TEST
					IF IS_THIS_OPTION_SELECTABLE()
						IF IS_THIS_OPTION_A_MENU_GOTO()
						OR IS_THIS_OPTION_A_MENU_ACTION()
							SET_BIT(iBitSet, FMMC_HELP_BUTTON_SELECT)
						ENDIF
					ENDIF
				ELIF sFMMCmenu.sActiveMenu = eFmmc_RACE_DELETE_BASE
				OR IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
					SET_BIT(iBitSet, FMMC_HELP_BUTTON_SELECT)
				ELIF NOT IS_LONG_BIT_SET(sCurrentVarsStruct.iTooManyEntities, ciDRAW_CORONA)
				OR sFMMCMenu.iSelectedEntity != -1
					IF sFMMCmenu.sActiveMenu != eFmmc_RADIO_MENU
					AND sFMMCmenu.sActiveMenu != eFmmc_ON_GROUND_RACE_OPTIONS
					AND sCurrentVarsStruct.bitsetOkToPlace = BS_CAN_PLACE
					AND sCurrentVarsStruct.bAreaIsGoodForPlacement
						SET_BIT(iBitSet, FMMC_HELP_BUTTON_PLACE)
						CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_SELECT)
					ENDIF
				ENDIF				
			ENDIF
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_ON_GROUND_RACE_OPTIONS
		OR sFMMCmenu.sActiveMenu = eFmmc_RACE_CREATOR_RECORDINGS
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) != PATH_MENU_CYCLE
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_SELECT)
				CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_PLACE)
			ELSE
				CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_PLACE)
			ENDIF
		ENDIF
		
		IF sFMMCmenu.sMenuBack != eFmmc_Null_item
		OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
			IF sFMMCMenu.iSelectedEntity = -1
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_BACK)
			ELSE
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_CANCEL)
			ENDIF
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_RC_SELECT_CLASSES
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_CLASS_TOGGLE)
		ELIF (IS_BIT_SET(iLocalBitSet, biEntityInCorona)
		AND sFMMCMenu.iSelectedEntity = -1)
		OR (sFMMCmenu.sActiveMenu = efMMC_WORLD_PROPS
		AND GET_HIGHLIGHTED_WORLD_PROP_INDEX(sCurrentVarsStruct.vCoronaHitEntity, sCurrentVarsStruct.vCoronaPos) != -1)
			IF CAN_DELETE_FROM_CURRENT_MENU(sFMMCmenu, sCurrentVarsStruct)
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_DELETE)
				INT i 
				FOR i = 0 TO GET_FMMC_MAX_NUM_PROPS() - 1
					IF (DOES_ENTITY_EXIST(sCurrentVarsStruct.vCoronaHitEntity) AND IS_ENTITY_AN_OBJECT(sCurrentVarsStruct.vCoronaHitEntity))
					AND GET_OBJECT_INDEX_FROM_ENTITY_INDEX(sCurrentVarsStruct.vCoronaHitEntity) = sPropStruct.oiObject[i]
						IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].iPropBitset, ciFMMC_PROP_Lock_Delete)
							CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_DELETE)	
							BREAKLOOP
						ENDIF
					ENDIF
				ENDFOR
			ENDIF
		ELSE
		ENDIF
		
		
		
		IF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_BASE
			IF NOT IS_MENU_ITEM_SELECTED("FMMC_RDT_CUS")
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_EDIT)
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_DELETE)
			ELSE
				CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_EDIT)
				CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_DELETE)
			ENDIF
		ELIF sFMMCmenu.sActiveMenu = eFmmc_PUBLIC_ZONES
			IF sFMMCmenu.iCurrentHighlightedPublicZone != -1
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_EDIT)
			ELSE
				CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_EDIT)
			ENDIF
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_CUSTOM
			CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_PLACE)
		ENDIF 
		
		IF sFMMCmenu.sActiveMenu = eFmmc_PICKUP_BASE
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 2
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_DELETE) //hacky
			ENDIF
		ENDIF

		IF sFMMCmenu.iCurrentMenuLength > 1
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_SCROLL)
		ENDIF
		
		IF CAN_HEIGHT_BE_SET_FOR_ENTITY(sFMMCmenu, sFMMCmenu.iEntityCreation, FALSE)
		AND NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_HEIGHT)
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_PAN_CAM_BASE
		OR sFMMCmenu.sActiveMenu = eFmmc_PHOTO_CAM_BASE
		OR sFMMCmenu.sActiveMenu = eFmmc_FINISH_CAM_BASE
			iBitSet = 0
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_CAMERA_HEIGHT)
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_SCROLL)
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_BACK)
			CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_HEIGHT)
			
			IF sFMMCmenu.sActiveMenu = eFmmc_PAN_CAM_BASE
			OR sFMMCmenu.sActiveMenu = eFmmc_FINISH_CAM_BASE
				IF NOT DOES_BLIP_EXIST(bCameraTriggerBlip)
					IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 0
						SET_BIT(iBitSet, FMMC_HELP_BUTTON_PLACE)
					ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 1
						SET_BIT(iBitSet, FMMC_HELP_BUTTON_SELECT)
					ENDIF	
				ENDIF
			ELSE
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 0
					SET_BIT(iBitSet, FMMC_HELP_BUTTON_SELECT)
				ENDIF	
				IF DOES_CAM_EXIST(sCamData.cam)
				AND GET_CAM_FOV(sCamData.cam) != 40
					SET_BIT(iBitSet, FMMC_HELP_BUTTON_RESET_FOV)		
				ENDIF
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_CAMERA_FOV)
			ENDIF
		ENDIF
		
		IF IS_THIS_OPTION_SELECTABLE()
		AND IS_THIS_OPTION_TOGGLEABLE()
		AND NOT IS_THIS_OPTION_A_MENU_GOTO()
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_CYCLE_OPTIONS)
		ENDIF
		
		IF NOT FMMC_IS_CIRCLE_MENU_A_CAMERA_MENU(sFMMCmenu.sActiveMenu) 
			IF NOT IS_GAMEPLAY_CAM_RENDERING()
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_ROTATE_CAM_HOLD)		
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_MOVE_CAMERA)
			ENDIF
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU
			CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_BACK)
		ENDIF
		
		SET_UP_PROP_HELP_BUTTONS(sFMMCmenu, iBitSet, sCurrentVarsStruct)
		
		IF sFMMCmenu.iCurrentAxis >= 0
			IF IS_BIT_SET(sFMMCMenu.iPropBitset, ciFMMC_PROP_Position_Override)
			OR IS_BIT_SET(sFMMCMenu.iPropBitset, ciFMMC_PROP_Rotation_Override)
				SET_BIT(iBitSet, FMMC_HELP_BUTTON_ADJUST)
			ELSE
				CLEAR_BIT(iBitSet, FMMC_HELP_BUTTON_ADJUST)
			ENDIF
		ENDIF
		
		INT iBitSet2
		IF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
			SET_BIT(iBitSet2, FMMC_HELP2_RC_TOGGLE_CHECKPOINT_TRIGGER_DISPLAY)
		ELSE
			CLEAR_BIT(iBitSet2, FMMC_HELP2_RC_TOGGLE_CHECKPOINT_TRIGGER_DISPLAY)
		ENDIF
		
		PRINTLN("RESET_UP_BUTTON_HELP - CREATE_FMMC_INSTRUCTIONAL_BUTTONS")
		CREATE_FMMC_INSTRUCTIONAL_BUTTONS(sFMMCmenu, iBitSet, GET_ACCEPT_BUTTON(sFMMCdata), iBitSet2)
		
	ELSE
	
		IF sFMMCmenu.sMenuBack != eFmmc_Null_item
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_SELECT)
			SET_BIT(iBitSet, FMMC_HELP_BUTTON_BACK)
			CREATE_FMMC_INSTRUCTIONAL_BUTTONS(sFMMCmenu, iBitSet)
		ENDIF
		
	ENDIF
ENDPROC


/// PURPOSE:
///    Checks the string shown in the description and decides wether it should show a warning icon beside it
/// PARAMS:
///    description - The menu description
/// RETURNS:
///    MENU_ICON_ALERT if it requires and alert , otherwise it is MENU_ICON_DUMMY
FUNC MENU_ICON_TYPE DOES_THIS_DESCRIPTION_NEED_A_WARNING(STRING description)

	IF IS_STRING_NULL_OR_EMPTY(description)
		PRINTLN("DOES_THIS_DESCRIPTION_NEED_A_WARNING - String passed in is null or empty!")
		RETURN MENU_ICON_DUMMY
	ENDIF
	
	IF ARE_STRINGS_EQUAL(description, "RMC_H_31")
	OR (ARE_STRINGS_EQUAL(description, "RMC_H_39") AND IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TITLE))	
	OR (ARE_STRINGS_EQUAL(description, "RMC_H_40") AND IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_DESC))	
	OR (ARE_STRINGS_EQUAL(description, "DMC_H_40") AND (IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_PHOTO) OR IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_LAST_GEN_PHOTO)))
	OR ARE_STRINGS_EQUAL(description, "RMC_H_00A")
	OR ARE_STRINGS_EQUAL(description, "FMMC_ER_006")
	OR ARE_STRINGS_EQUAL(description, "RMC_H_01A")
	OR ARE_STRINGS_EQUAL(description, "RMC_H_01B")
	OR ARE_STRINGS_EQUAL(description, "FMMC_N_1RF")
	OR ARE_STRINGS_EQUAL(description, "RMC_H_28") AND IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INTROCAM)
	OR ARE_STRINGS_EQUAL(description, "FMMCNO_CLOUD")	
	OR ARE_STRINGS_EQUAL(description, GET_DISCONNECT_HELP_MESSAGE())	
	OR ARE_STRINGS_EQUAL(description, "FMMCNO_SCLUB")	
	OR ARE_STRINGS_EQUAL(description, "RMC_H_36C")		
	OR ARE_STRINGS_EQUAL(description, "RMC_H_102")		
	OR ARE_STRINGS_EQUAL(description, "RMC_H_104")
	OR ARE_STRINGS_EQUAL(description, "RMC_H_10A2")		
	OR ARE_STRINGS_EQUAL(description, "RMC_H_28C")		
	OR ARE_STRINGS_EQUAL(description, "RMC_H_13A")		
	OR ARE_STRINGS_EQUAL(description, "RMC_H_13C")
	OR ARE_STRINGS_EQUAL(description, "RMC_H_29A")		
	OR ARE_STRINGS_EQUAL(description, "RMC_H_44")		
	OR ARE_STRINGS_EQUAL(description, "RMC_H_36B")		
	OR ARE_STRINGS_EQUAL(description, "RMC_H_36D")		
	OR ARE_STRINGS_EQUAL(description, "RMC_H_46F")		
	OR ARE_STRINGS_EQUAL(description, "RC_FAIL_SPN")		
	OR ARE_STRINGS_EQUAL(description, "FMMC_ER_028")
	OR ARE_STRINGS_EQUAL(description, "FMMC_ER_029")
	OR ARE_STRINGS_EQUAL(description, "FMMC_ER_029b")
	OR ARE_STRINGS_EQUAL(description, "FMMC_ER_029c")
	OR ARE_STRINGS_EQUAL(description, "ALERT_RC_UPD") AND IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_BLOCKED)
	OR ARE_STRINGS_EQUAL(description, "ALERT_RC_PUB") AND IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_BLOCKED)
	OR ARE_STRINGS_EQUAL(description, "RCC_H_SPRP")
	OR ARE_STRINGS_EQUAL(description, "FMMC_ER_029d")
	OR ARE_STRINGS_EQUAL(description, "FMMC_ER_029e")
	OR ARE_STRINGS_EQUAL(description, "FMMC_CHK_NORA")
	OR ARE_STRINGS_EQUAL(description, "FMMC_CHK_NORW")
	OR ARE_STRINGS_EQUAL(description, "FMMC_CHK_NORL")
	OR ARE_STRINGS_EQUAL(description, "FMMC_CHK_NRTA")
	OR ARE_STRINGS_EQUAL(description, "FMMC_CHK_NRTW")
	OR ARE_STRINGS_EQUAL(description, "FMMC_CHK_NRTL")
	OR ARE_STRINGS_EQUAL(description, "FMMC_RC_PSR")
	OR sFMMCmenu.sActiveMenu = eFMMC_OPEN_WHEEL_TEST AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPEN_WHEEL_TEST_TRACK AND IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_UNTESTED)
	OR sFMMCmenu.sActiveMenu = eFMMC_OPEN_WHEEL_TEST AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPEN_WHEEL_TEST_SECON AND IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_SECONDARY_UNTESTED)
	OR ARE_STRINGS_EQUAL(description, "MC_H_RC_PSCR")
	OR ARE_STRINGS_EQUAL(description, "RMC_H_16B")
	OR ARE_STRINGS_EQUAL(description, "RMC_H_44S")
	OR ARE_STRINGS_EQUAL(description, "RMC_H_44SP")
	OR ARE_STRINGS_EQUAL(description, "RMC_H_44P")
	OR ARE_STRINGS_EQUAL(description, "MC_H_RC_SCPP")
	OR ARE_STRINGS_EQUAL(description, "MC_H_RDC_TRG_NA")
	OR ARE_STRINGS_EQUAL(description, "MC_H_RSD_PSEC1")
	OR ARE_STRINGS_EQUAL(description, "MC_H_RSD_PSEC2")
	OR ARE_STRINGS_EQUAL(description, "MC_H_RSD_PSEC3")
	OR ARE_STRINGS_EQUAL(description, "RMC_H_CHS2")
		RETURN MENU_ICON_ALERT
	ENDIF
	
	RETURN MENU_ICON_DUMMY
ENDFUNC

FUNC BOOL DOES_RACE_HAVE_ANY_STUNT_PROPS()
	
	INT i, iLib
	
	FOR i = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfProps-1
		iLib = GET_PROP_LIBRARY_FROM_MODEL(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn)
		IF IS_STUNT_LIBRARY(iLib)
		AND NOT SHOULD_STUNT_PROP_LIB_FORCE_STUNT_MODE(iLib)
			RETURN TRUE
			
		ELIF IS_THIS_PROP_LIBRARY_DYNAMIC(iLib)
			IF g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_bowling_pin"))
			OR g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_bowling_ball"))	
			OR g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_soccer_lball"))	
			OR g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_soccer_sball"))	
			OR g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_soccer_ball"))
				RETURN TRUE
			ENDIF
		ENDIF
	ENDFOR
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL DOES_RACE_HAVE_ANY_TARGET_PROPS()
	INT i
	
	REPEAT g_FMMC_STRUCT_ENTITIES.iNumberOfProps i
		IF IS_MODEL_AN_ASSAULT_COURSE_TARGET(i)
			RETURN TRUE
		ENDIF
	ENDREPEAT
	
	RETURN FALSE
ENDFUNC

PROC DELETE_ALL_STUNT_PROPS()
	
	INT i, iLib
	
	FOR i = g_FMMC_STRUCT_ENTITIES.iNumberOfProps-1 TO 0 STEP -1
		iLib = GET_PROP_LIBRARY_FROM_MODEL(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn)
		IF IS_STUNT_LIBRARY(iLib)
		OR (IS_THIS_PROP_LIBRARY_DYNAMIC(iLib) 
			AND (g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_bowling_pin"))
			OR g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_bowling_ball"))	
			OR g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_soccer_lball"))	
			OR g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_soccer_sball"))	
			OR g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_soccer_ball"))))
			REMOVE_MODEL_FROM_CREATOR_BUDGET(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn)
			DELETE_LAST_PROP_PLACED(sPropStruct, i, sFMMCmenu.iEntityCreation)
		ENDIF
	ENDFOR
	
ENDPROC

PROC DELETE_ALL_TARGET_PROPS()
	INT i,j,k
	INT iMaxPropSaved
	
	REPEAT g_FMMC_STRUCT.iNumberOfPropTemplates i
		iMaxPropSaved = GET_NUMBER_OF_PROPS_IN_SAVED_TEMPLATE(i) - 1
		FOR j = iMaxPropSaved TO 0 STEP -1
			IF IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT.sSavedPropTemplates[i].mn[j], PROP_LIBRARY_TARGET_ASSAULT)
				CLEAR_PROP_TEMPLATE_MODEL(g_FMMC_STRUCT.sSavedPropTemplates[i],j)
				FOR k = j TO iMaxPropSaved
					IF k < iMaxPropSaved
						MOVE_PROP_TEMPLATE_MODEL(g_FMMC_STRUCT.sSavedPropTemplates[i],k+1,k)
					ENDIF
				ENDFOR
			ENDIF
		ENDFOR
	ENDREPEAT
	
	FOR i = g_FMMC_STRUCT_ENTITIES.iNumberOfProps-1 TO 0 STEP -1
		IF IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn, PROP_LIBRARY_TARGET_ASSAULT)
			REMOVE_MODEL_FROM_CREATOR_BUDGET(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn)
			DELETE_LAST_PROP_PLACED(sPropStruct, i, sFMMCmenu.iEntityCreation)
		ENDIF
	ENDFOR
ENDPROC

PROC DELETE_ALL_OPEN_WHEEL_FEATURES()
	
	CLEAR_SECONDARY_START_CHECKPOINT_REQUIREMENT_DATA()
	
	IF sFMMCMenu.iPitStopMarkerCheckpoint != -1
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iPitStopMarkerCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarker)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iPitStopMarkerCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarkerSecondary)
		SET_PIT_STOP_MARKER_CHECKPOINT(-1)
		PRINTLN("DELETE_ALL_OPEN_WHEEL_FEATURES - Clearing Pit stop entry marker")
	ENDIF
	
ENDPROC

PROC DELETE_ALL_PUBLIC_PLACED_ZONES()
	INT i
	FOR i = 0 TO FMMC_MAX_NUM_ZONES_PUBLIC-1
		DELETE_THIS_ZONE(i, sFMMCmenu)
		REMOVE_BLIP(bi_ZoneBlip[i])
	ENDFOR
ENDPROC

/// PURPOSE:
///    Finds out which piece of menu help is needed for the current menu and selected item.
/// RETURNS:
///    The description string is returned
FUNC STRING GET_MENU_ITEM_DESCRIPTION()

	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) != -1
	AND NOT IS_STRING_NULL_OR_EMPTY(sFMMCmenu.sOptionDescription[GET_CREATOR_MENU_SELECTION(sFMMCmenu)])
		RETURN sFMMCmenu.sOptionDescription[GET_CREATOR_MENU_SELECTION(sFMMCmenu)]
	ENDIF

	MODEL_NAMES mnProp = GET_CREATOR_PROP_MODEL(sFMMCMenu.iPropLibrary, sFMMCMenu.iPropType)
	IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TRIG_MENU_ITEM_RACE
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
				RETURN "RMC_H_00A"
			ELSE
				IF CONTENT_IS_USING_ARENA()
					RETURN "RMC_H_00ARNA"
				ELSE
					RETURN "RMC_H_00"
				ENDIF
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PAN_MENU_ITEM_RACE
			if IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
				RETURN "FMMC_ER_006"
			ELSE
				IF CONTENT_IS_USING_ARENA()
					RETURN "RMC_H_28ARNA"
				ELSE
					RETURN "RMC_H_28"
				ENDIF
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHP_MENU_ITEM_RACE
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
				RETURN "FMMC_ER_006"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_GRID_DISTANCE)
				RETURN "FMMC_ER_028"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_DEFAULT_VEHICLE_SECTION)
				RETURN "FMMC_ER_DEFSEC"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_GRID)
				RETURN "FMMC_ER_029"
			ELIF IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_NON_WATER_VEHICLE)
				RETURN "FMMC_ER_029b"
			ELIF IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_NON_AIR_VEHICLE)
				RETURN "FMMC_ER_029c"
			ELIF IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_WARPS_TOO_FAR_AWAY)
				RETURN "FMMC_ER_029d"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
				RETURN "FMMC_ER_029i"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXITS)
				RETURN "FMMC_ER_029f"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXIT_GRID)
				RETURN "FMMC_ER_029g"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXIT_NO_RESPAWN)
				RETURN "FMMC_ER_029h"
			ELIF IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_WARPS_CONSECUTIVE)
				RETURN "FMMC_ER_029e"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_CHECKPOINT)
				IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
					RETURN "RMC_H_01A"
				ELSE
					RETURN "RMC_H_01B"
				ENDIF
			ELSE
				RETURN "RMC_H_01"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SSCP_MENU_ITEM_RACE
			IF IS_RACE_P2P()
				RETURN "MC_H_RC_SCPP"
			ELIF IS_LONG_BIT_SET(sFMMCMenu.iBitActive, SSCP_MENU_ITEM_RACE)
				IF IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary)
					RETURN "MC_H_RC_PSC"
				ELSE
					RETURN "MC_H_RC_PSCE"
				ENDIF
			ELSE
				IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
					RETURN "FMMC_ER_006"
				ELSE
					RETURN "MC_H_RC_PSCR"
				ENDIF
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PPU_MENU_ITEM_RACE
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
				RETURN "FMMC_ER_006"
			ELSE
				RETURN "RMC_H_47"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PRO_MENU_ITEM_RACE
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
				RETURN "FMMC_ER_006"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_NO_TARGET_PROPS)
				RETURN "FMMC_ER_039"
			ELSE
				RETURN "RMC_H_03"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ARENA_PRO_MENU_ITEM_RACE
			RETURN "MC_H_LOC_ARPRP"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = STU_MENU_ITEM_RACE
			if IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
				RETURN "FMMC_ER_006"
			ELSE
				RETURN "RMC_H_04"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = MAP_MENU_ITEM_RACE
			IF CONTENT_IS_USING_ARENA()
				RETURN "MC_H_MAPA"
			ELSE
				RETURN "MC_H_MAP"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = RES_MENU_ITEM_RACE
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
				RETURN "FMMC_ER_006"
			ELSE
				RETURN "DMC_H_18"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = FIN_MENU_ITEM_RACE
		AND FMMC_IS_ROCKSTAR_DEV()
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
				RETURN "FMMC_ER_006"
			ELSE
				RETURN "RMC_H_51"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = HID_MENU_ITEM_RACE
		OR (GET_CREATOR_MENU_SELECTION(sFMMCmenu) = HID_MENU_ITEM_RACE - 1 AND NOT FMMC_IS_ROCKSTAR_DEV())
			RETURN "FMMC_H_LMPR"	
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ZNE_MENU_ITEM_RACE
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
				RETURN "FMMC_ER_006"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_NOT_ENOUGH_ZONES)
				RETURN "FMMC_RC_PSR"
			ELSE
				RETURN "MC_H_PTSTP"
			ENDIF
			
		ENDIF
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_SELECT_START_END
		IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
			RETURN "RMC_H_00A"
		ELSE
			IF CONTENT_IS_USING_ARENA()
				RETURN "RMC_H_00ARNA"
			ELSE
				RETURN "RMC_H_00"
			ENDIF
		ENDIF
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PAN_CAM_BASE
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 0
			IF DOES_BLIP_EXIST(bCameraTriggerBlip)
				VECTOR vPlayer
				FLOAT fGround
				vPlayer = GET_ENTITY_COORDS(PLAYER_PED_ID())
				GET_GROUND_Z_FOR_3D_COORD(vPlayer, fGround)
				IF (vPlayer.z - fGround) > 90
					RETURN "RMC_H_28D"
				ELSE
					RETURN "RMC_H_28C"
				ENDIF
			ELSE
				IF CONTENT_IS_USING_ARENA()
					RETURN "RMC_H_28ARNA"
				ELSE
					RETURN "RMC_H_28"
				ENDIF
			ENDIF
		ELSE
			RETURN "DMC_H_35"
		ENDIF
	
	ELIF sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_TOP
		OR sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_LVL1
		OR sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_LVL2
		OR sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_LVL3
		OR sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_LVL4
		OR sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_MISC
		OR sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_EXTRAS
		OR sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_SETTINGS
			RETURN GET_ARENA_HELPTEXT(sFMMCmenu)
			
	ELIF sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_SETTINGS
		RETURN EDIT_ARENA_OPTIONS_MENU_HELPTEXT(sFMMCmenu)
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_ROAMING_SPECTATOR_OPTIONS
		RETURN GET_ROAMING_SPECTATOR_DESCRIPTIONS(sFMMCmenu)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_DEV_AMBIENT_OPTIONS
		RETURN GET_DEV_AMBIENT_DESCRIPTIONS(sFMMCmenu)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_DESTRUCTION_DERBY_RACE
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = DESTRUCTION_DERBY_RACE_MODE
			RETURN "MC_H_DDR_EM"
		ElIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = DESTRUCTION_DERBY_HEALTH_BARS
			RETURN "MC_H_DDR_HB"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = DESTRUCTION_DERBY_EXPLODE_AT_ZERO
			RETURN "MC_H_DDR_EAZ"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = DESTRUCTION_DERBY_RETAIN_HEALTH_MR
			RETURN "MC_H_DDR_RHMR"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFMMC_RACE_WEAPON_OPTIONS
	 	RETURN GET_RACE_WEAPON_OPTION_DESCRIPTIONS(GET_CREATOR_MENU_SELECTION(sFMMCmenu))
	ELIF sFMMCmenu.sActiveMenu = eFmmc_FINISH_CAM_BASE
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ciFINISH_CAM_CAPTURE
			IF DOES_BLIP_EXIST(bCameraTriggerBlip)
				RETURN "RMC_H_51C"
			ELSE
				RETURN "RMC_H_51"
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
		IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
		OR (sFMMCMenu.iSelectedEntity = 0 AND IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY))
			// Maximum Players
			IF IS_MENU_ITEM_SELECTED("FMMC_TR_M1")
				IF IS_AIR_RACE_CREATOR()
					RETURN "RMC_H_13B"
				ELSE
					RETURN "RMC_H_13"
				ENDIF
				
			// Grid Dimensions
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MC21")
				RETURN "RMC_H_43"
				
			// Starting Grid Size
			ELIF IS_MENU_ITEM_SELECTED("FMMC_T2_M18")
				RETURN "RMC_H_29"
				
			// Stunt Grid Layout
			ELIF IS_MENU_ITEM_SELECTED("FMMC_T2_SSG")
				RETURN "RMC_H_SGG"
				
			// Starting Vehicle
			ELIF IS_MENU_ITEM_SELECTED("FMMCSTG_TM")
				IF IS_DELUXO_RACE_CREATOR(sFMMCmenu)
					RETURN GET_DELUXO_OPTION_HELPTEXT_FROM_SELECTION(sFMMCMenu.iCurrentCheckpoint_DeluxoOption)
				ELIF IS_STROMBERG_RACE_CREATOR(sFMMCmenu)
					RETURN GET_STROMBERG_OPTION_HELPTEXT_FROM_SELECTION(sFMMCmenu.iCurrentCheckpoint_StrombergOption)
				ELSE
					IF sFMMCmenu.iCurrentCheckpointTransform > 0
					AND g_FMMC_STRUCT.mnTransformModel[sFMMCmenu.iCurrentCheckpointTransform] = DUMMY_MODEL_FOR_SCRIPT
						RETURN "RMC_H_12c"
					ELSE
						RETURN "RMC_H_12"
					ENDIF
				ENDIF
				
			// Swap Seats on Lap
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHSW")
				RETURN "MC_H_MENU_CHSW"
			// Starting Deluxo State
			ELIF IS_DELUXO_RACE_CREATOR(sFMMCmenu) 
			 AND IS_MENU_ITEM_SELECTED("FMMC_MENU_STDO")
				RETURN "MC_MENU_STDO"
			//Deluxo States
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHDO")
				IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
					RETURN GET_DELUXO_OPTION_HELPTEXT_FROM_SELECTION(sFMMCMenu.iCurrentCheckpoint_DeluxoOption_Secondary)
				ELSE
					RETURN GET_DELUXO_OPTION_HELPTEXT_FROM_SELECTION(sFMMCMenu.iCurrentCheckpoint_DeluxoOption)
				ENDIF
				
			//Stromberg States
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHSO")
				IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
					RETURN GET_STROMBERG_OPTION_HELPTEXT_FROM_SELECTION(sFMMCMenu.iCurrentCheckpoint_StrombergOption_Secondary)
				ELSE
					RETURN GET_STROMBERG_OPTION_HELPTEXT_FROM_SELECTION(sFMMCMenu.iCurrentCheckpoint_StrombergOption)
				ENDIF
				
			//Under Sea Placement
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_ENUW")
				RETURN "MC_H_MENU_ENUW"
				
			//VTOL
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_RVTOL")
				RETURN "MC_H_MENU_RVTOL"
				
			ENDIF
		ELSE
			IF WAS_LAST_CHECKPOINT_A_WARP(sFMMCmenu)
				RETURN "MC_H_CHK_WRPO"
			ENDIF
			
			MODEL_NAMES mnSwap = DUMMY_MODEL_FOR_SCRIPT
			IF sFMMCMenu.iCurrentCheckpointTransform > -1
				mnSwap = g_FMMC_STRUCT.mnTransformModel[sFMMCMenu.iCurrentCheckpointTransform]
			ENDIF
			
			IF bNoRespawnWarning
				IF IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
					IF g_sMPTunables.bENABLE_SM_NEW_IGNORE_RESPAWNS	
						RETURN "FMMC_CHK_NORA"
					ELSE
						RETURN "FMMC_CHK_NRTA"
					ENDIF
				ELIF IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu)
					IF g_sMPTunables.bENABLE_SM_NEW_IGNORE_RESPAWNS	
						RETURN "FMMC_CHK_NORW"
					ELSE
						RETURN "FMMC_CHK_NRTW"
					ENDIF
				ELSE
					IF g_sMPTunables.bENABLE_SM_NEW_IGNORE_RESPAWNS	
						RETURN "FMMC_CHK_NORL"
					ELSE
						RETURN "FMMC_CHK_NRTL"
					ENDIF
				ENDIF
			ENDIF
			
			//Place Checkpoint
			IF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHK")
			OR IS_MENU_ITEM_SELECTED("FMMC_MENU_CHK2")
				IF IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
					IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_CHECKPOINT)
						IF IS_AIR_RACE_CREATOR()
							RETURN "RMC_H_104"
						ELSE
							RETURN "RMC_H_102"
						ENDIF
					ELSE
						IF IS_AIR_RACE_CREATOR()
							RETURN "RMC_H_103"
						ELSE
							RETURN "RMC_H_10"
						ENDIF
					ENDIF
				ELSE
					RETURN "RMC_H_SECCH"
				ENDIF
				
			//Checkpoint Type
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHKTP")
				IF NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_BLOCK_TYPE_CHANGE)
					RETURN "RMC_H_CHT1"
				ELSE
					RETURN "RMC_H_CHT_I"
				ENDIF
				
			//Checkpoint Functionality
			ELIF IS_MENU_ITEM_SELECTED("FMMC_CHP_FUNC")
				IF g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
					RETURN "MC_H_CHP_REG"
				ELIF g_FMMC_Struct.iCheckpointFunctionality = ciTRANSFORM_CHECKPOINT
					RETURN "MC_H_CHP_TFM"
				ELIF g_FMMC_Struct.iCheckpointFunctionality = ciWARP_CHECKPOINT
					RETURN "MC_H_CHP_WRP"
				ELIF g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
					RETURN "MC_H_CHP_ORI"
				ENDIF
				
			//Checkpoint Style
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHKST")
				IF NOT SHOULD_BE_ABLE_TO_CHANGE_CHECKPOINT_STYLE(sFMMCmenu)
					RETURN "RMC_H_CHS2"
				ENDIF
				
				RETURN "RMC_H_CHS1"
			ELIF IS_MENU_ITEM_SELECTED("FMMC_RSD_PSEC")
				IF NOT FMMC_IS_ROCKSTAR_DEV()
					IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_NOT_ENOUGH_ZONES)
						RETURN "MC_H_RSD_PSEC1"
					ELIF NOT IS_BIT_SET(sFMMCMenu.iFMMCMenuBitset, ciFMMCMenuBS_CoronaCloseToPitStop)
						RETURN "MC_H_RSD_PSEC2"
					ELIF NOT SHOULD_BE_ABLE_TO_SET_PIT_LANE_ENTRY_CHECKPOINT(sFMMCmenu)
						RETURN "MC_H_RSD_PSEC3"
					ENDIF
				ENDIF
				RETURN "MC_H_RSD_PSEC"
				
			//Transform Vehicle
			ELIF IS_MENU_ITEM_SELECTED("FMMCCMENU_TM")
				IF sFMMCmenu.iCurrentCheckpointTransform = 0
					RETURN "MC_H_RDT_CTF"
				ELIF sFMMCmenu.iCurrentCheckpointTransform > 0
				AND g_FMMC_STRUCT.mnTransformModel[sFMMCmenu.iCurrentCheckpointTransform] = DUMMY_MODEL_FOR_SCRIPT
					RETURN "MC_H_RDT_CUST"
				ELSE
					RETURN "MC_H_RDT_SDS"
				ENDIF
				
			//Transform Option 1
			ELIF IS_MENU_ITEM_SELECTED(GET_TRANSFORM_OPTION_FOR_BIT_1(sFMMCMenu, mnSwap))
				RETURN GET_TRANSFORM_DESCRIPTION_FOR_BIT_1(mnSwap)
				
			//Transform Option 2
			ELIF IS_MENU_ITEM_SELECTED(GET_TRANSFORM_OPTION_FOR_BIT_2(mnSwap))
				RETURN GET_TRANSFORM_DESCRIPTION_FOR_BIT_2(mnSwap)
			
			//Warp to Next Checkpoint
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MEN_WTNC")
				RETURN "MC_H_MEN_WTNC"
				
			//Smooth Pass Orientation
			ELIF IS_MENU_ITEM_SELECTED("FMMC_RSD_CHKS")
				RETURN "FMMC_RSD_CHKH"
				
			//Lock Checkpoint Angle
			ELIF IS_MENU_ITEM_SELECTED("FMMC_CST_NB")
				RETURN "MC_H_CST_NB"
				
			//Checkpoint Rotation
			ELIF IS_MENU_ITEM_SELECTED("FMMC_PRP_ROT")
				RETURN "MC_H_CHK_ROT"
				
			//Checkpoint Scale
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHKS")
				RETURN "MC_H_MENU_CHKS"
				
			//Deluxo States
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHDO")
				IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT 
					RETURN GET_DELUXO_OPTION_HELPTEXT_FROM_SELECTION(sFMMCMenu.iCurrentCheckpoint_DeluxoOption_Secondary)
				ELSE
					RETURN GET_DELUXO_OPTION_HELPTEXT_FROM_SELECTION(sFMMCMenu.iCurrentCheckpoint_DeluxoOption)
				ENDIF
			//Stromberg States
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHSO")
				IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
					RETURN GET_STROMBERG_OPTION_HELPTEXT_FROM_SELECTION(sFMMCMenu.iCurrentCheckpoint_StrombergOption_Secondary)
				ELSE
					RETURN GET_STROMBERG_OPTION_HELPTEXT_FROM_SELECTION(sFMMCMenu.iCurrentCheckpoint_StrombergOption)
				ENDIF
				
			//Cycle Between Checkpoints
			ELIF IS_MENU_ITEM_SELECTED("FMMCCMENU_CYC_C")
				IF IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
					RETURN "RMC_H_11"
				ELSE	
					RETURN "RMC_H_11S"
				ENDIF
				
			//Respawn Offset
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHO")
				RETURN "MC_H_MENU_CHO"
				
			//Respawn Offset Height
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MEN_CHOH")
				RETURN "MC_H_MENU_CHOH"
				
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_HELP_TEXT_ID
				IF sFMMCmenu.iCheckpointHelpTextToUse > -1
					TEXT_LABEL_23 ret = g_FMMC_STRUCT.tl23CheckPointHelpText[sFMMCmenu.iCheckpointHelpTextToUse]
					INT len = GET_LENGTH_OF_LITERAL_STRING( ret )
					IF len = 0
						RETURN "RMC_H_CHHTE" // This help text index is undefined!
					ENDIF
					RETURN GET_FIRST_N_CHARACTERS_OF_LITERAL_STRING( ret, len ) 
				ENDIF
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_HELP_TEXT_LAP
				RETURN "MC_H_MENU_CHTL"
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_HELP_TEXT_TRIGGER_DISTANCE
				RETURN "RMC_H_CHTR"
				
			//Under Sea Placement
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_ENUW")
				RETURN "MC_H_MENU_ENUW"
				
			ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_RVTOL")
				RETURN "MC_H_MENU_RVTOL"
				
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = efmmc_CHECKPOINT_DEV_OPTIONS
		RETURN GET_DEV_CHECKPOINT_OPTION_DESCRIPTIONS(sFMMCMenu)
	ELIF sFMMCmenu.sActiveMenu =eFmmc_PICKUP_BASE
		RETURN "RMC_H_47"
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_TEST_BASE
		IF IS_BIT_SET(sFMMCdata.iBitSet, bResetMenu)
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 0
				RETURN "RMC_H_45"
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 2
				RETURN "FMMC_MENU_REC_D"
			ELSE
				IF bTestStatBeenIncreased
					RETURN "RMC_H_46P"
				ELSE
					RETURN "RMC_H_46F"
				ENDIF
			ENDIF
		ENDIF
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE
		IF IS_STUNT_PROP_SELECTED_FOR_PLACEMENT(sFMMCmenu, sFMMCmenu.iPropLibrary)
		AND (g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_STANDARD OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_P2P)  
		AND NOT g_bFMMC_EnteredRaceCreatorViaStuntMenu
			RETURN "RCC_H_SPRP"
		ENDIF
		IF IS_SWITCH_PROP_OPTION_SELECTED(sFMMCmenu)
			RETURN "DMC_H_16_3"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_LIBRARY
			RETURN "DMC_H_16_2a"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_CREATE
			IF sFMMCMenu.iPropLibrary = PROP_LIBRARY_TEMPLATES AND g_FMMC_STRUCT.iNumberOfPropTemplates = 0
				RETURN "MC_H_PTMP_BASE"
			ELSE
				RETURN "DMC_H_16_1"
			ENDIF
		ENDIF
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SIGN_TRIGGER_OPTIONS 
		AND (GET_CREATOR_PROP_MODEL(sFMMCMenu.iPropLibrary, sFMMCMenu.iPropType) = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_speakerstack_01a")))
			RETURN "FMMC_H_PRP_STM"
		ENDIF
		IF IS_STUNT_LIBRARY(sFMMCMenu.iPropLibrary)
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_COLOUR
				RETURN "MC_H_PRP_CLR"
			ElIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ROTATION_TYPE
				RETURN GET_PROP_ROTATION_STRING(sFMMCmenu, mnProp)
			ElIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_STACKING
				RETURN "MC_H_PRP_STK"	
			ENDIF
			IF IS_STUNT_TRACK_LIBRARY(sFMMCMenu.iPropLibrary)
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_SNAPPING
					RETURN "MC_H_PRP_SNP"
				ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ADVANCED_OPTIONS
					RETURN "MC_H_PRP_ADV"
				ENDIF
			ELIF sFMMCmenu.iPropLibrary = PROP_LIBRARY_STUNT_SPECIAL
				IF mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("PROP_FLARE_01"))
				OR mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("ind_prop_firework_01"))
				OR mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("ind_prop_firework_03"))
					IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_ST_FLARE_PLAYERS
						RETURN "MC_H_PRP_PTF"
					ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_ST_FLARE_LAPS
						RETURN "MC_H_PRP_LTF"
					ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ADVANCED_OPTIONS
						RETURN "MC_H_PRP_ADV"
					ENDIF
				ELSE
					IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ADVANCED_OPTIONS
						RETURN "MC_H_PRP_ADV"
					ENDIF
				ENDIF	
			ELSE
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ADVANCED_OPTIONS
					RETURN "MC_H_PRP_ADV"
				ENDIF
			ENDIF
			
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iMenuLengthForPressurePad
				RETURN "MC_H_WP_PSSR"
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iMenuLengthForPressurePadDelay
				RETURN "MC_H_WP_PPDL"
			ENDIF
		ELIF sFMMCmenu.iPropLibrary = PROP_LIBRARY_TEMPLATES
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ROTATION_TYPE
				RETURN GET_PROP_ROTATION_STRING(sFMMCmenu, mnProp)
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_STACKING
				RETURN "MC_H_PRP_STK"
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ADVANCED_OPTIONS
				RETURN "MC_H_PTMP_BASE"
			ENDIF
		ELSE
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ROTATION_TYPE
				RETURN GET_PROP_ROTATION_STRING(sFMMCmenu, mnProp)
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_STACKING
				RETURN "MC_H_PRP_STK"
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ADVANCED_OPTIONS
			AND ARE_STUNT_PROPS_AND_FEATURES_ALLOWED()
				RETURN "MC_H_PRP_ADV"
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iMenuLengthForPressurePad
				RETURN "MC_H_WP_PSSR"
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iMenuLengthForPressurePadDelay
				RETURN "MC_H_WP_PPDL"
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PROP_SIGN_TRIGGER_OPTIONS
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = STM_PROP_OPT_TRIG_SPEED
			RETURN "MC_H_PRP_TSP"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = STM_PROP_OPT_TRIG_DISTANCE
			RETURN "MC_H_PRP_TDS"
		ENDIF	
	ELIF sFMMCmenu.sActiveMenu = eFmmc_SOUND_TRIGGER_OPTIONS
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_SND_ID
			RETURN "FMMC_H_SNDT_ID"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_SND_PREVIEW
			RETURN "FMMC_H_SNDT_PV"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_RADIUS
			RETURN "FMMC_H_SNDT_STR"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_LIMIT
			RETURN "FMMC_H_SNDT_APL"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_ONCE_PER_LAP
			RETURN "FMMC_H_SNDT_OPL"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_IS_INVISIBLE
			RETURN "FMMC_H_SNDT_STI"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_IS_CYLINDER
			RETURN "FMMC_H_SNDT_CYL"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_CYLINDER_HEIGHT
			RETURN "FMMC_H_SND_CYLH"
		ENDIF			
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PROP_ADVANCED_OPTIONS
		STRING sActiveHelp[5]	//Equal to number of MAX Advanced Menu Options
		INT iIndex = 0

		//Position Override
		IF FMMC_IS_ROCKSTAR_DEV()
		OR NOT g_sMPTunables.bDisable_Override_Position
			IF sFMMCmenu.sMenuGoto[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] != eFmmc_Null_item
				sActiveHelp[iIndex] = "MC_H_PRP_PSO"
			ELSE
				sActiveHelp[iIndex] = "MC_H_PRP_ONAP"
			ENDIF
			iIndex++
		ENDIF
		
		//Rotation Override
		IF FMMC_IS_ROCKSTAR_DEV()
		OR NOT g_sMPTunables.bDisable_Override_Rotation
			IF sFMMCmenu.sMenuGoto[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] != eFmmc_Null_item
				sActiveHelp[iIndex] = "MC_H_PRP_RSO"
			ELSE
				sActiveHelp[iIndex] = "MC_H_PRP_ONAR"
			ENDIF
			iIndex++
		ENDIF
		
		//Prop Snapping
		IF IS_STUNT_TRACK_LIBRARY(sFMMCMenu.iPropLibrary)
			sActiveHelp[iIndex] = "MC_H_PRP_SNPO"
			iIndex++
		ENDIF
		
		//Lock Delete
		sActiveHelp[iIndex] = "MC_H_PRP_LKDL"
		iIndex++
		
		//LOD Dist
		sActiveHelp[iIndex] = "MC_H_PRP_LODD"
		iIndex++
		
		RETURN sActiveHelp[CLAMP_INT(GET_CREATOR_MENU_SELECTION(sFMMCmenu), 0, 4)]	// 0 to MAX Advanced Menu Options - 1
		
	ELIF sFMMCmenu.sActiveMenu = eFMMC_GENERIC_OVERRIDE_POSITION
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_USE_OVERRIDE
			RETURN "MC_H_ORPU"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_ALIGNMENT
			RETURN "MC_H_ORPL"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_X_VALUE
			RETURN "MC_H_ORPX"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_Y_VALUE
			RETURN "MC_H_ORPY"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_Z_VALUE
			RETURN "MC_H_ORPZ"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_RESET
			RETURN "MC_H_ORPR"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_WORLD_COORD
			RETURN "MC_H_WDPS"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_CLAMP_X
			RETURN "MC_H_OVR_CLMPX"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_CLAMP_Y
			RETURN "MC_H_OVR_CLMPY"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_CLAMP_Z
			RETURN "MC_H_OVR_CLMPZ"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_GENERIC_OVERRIDE_ROTATION
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ROT_OVERRIDE_USE_OVERRIDE
			RETURN "MC_H_ORRU"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ROT_OVERRIDE_X_VALUE
			RETURN "MC_H_ORRX"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ROT_OVERRIDE_Y_VALUE
			RETURN "MC_H_ORRY"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ROT_OVERRIDE_Z_VALUE
			RETURN "MC_H_ORRZ"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ROT_OVERRIDE_RESET
			RETURN "MC_H_ORRR"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_SNAPPING_OPTIONS
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SNAPPING_PROXIMITY
			RETURN "MC_H_PRP_DPX"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SNAPPING_TRIGGERED
			RETURN "MC_H_PRP_DTR"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SNAPPING_CHAIN
			RETURN "MC_H_PRP_DCH"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SNAPPING_OVERRIDE
			RETURN "MC_H_PRP_ORS"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SNAPPING_ANGLE
			RETURN "MC_H_PRP_SNPANG"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFMMC_OFFSET_POSITION
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_USE_OFFSET
			RETURN "MC_H_PRP_UPO"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_FREE_CAMERA
			RETURN "MC_H_PRP_PTF"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_LOCK_POSITION
			RETURN "MC_H_PRP_UFC"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFMMC_OFFSET_ROTATION
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_USE_OFFSET
			RETURN "MC_H_PRP_URO"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_FREE_CAMERA
			RETURN "MC_H_PRP_UFC"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_LOCK_POSITION
			RETURN "MC_H_PRP_LRO"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_DYNOPROP_BASE
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_LIBRARY
			RETURN "DMC_H_16_2a"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_CREATE
			IF (IS_STUNT_PROP_SELECTED_FOR_PLACEMENT(sFMMCmenu, sFMMCmenu.iPropLibrary)
			AND NOT DOES_RACE_HAVE_ANY_STUNT_PROPS())
			AND NOT g_bFMMC_EnteredRaceCreatorViaStuntMenu
			AND NOT IS_AIR_RACE_CREATOR()
			AND NOT IS_BOAT_RACE_CREATOR()
				RETURN "RCC_H_SPRP"
			ELSE
				RETURN "RMC_H_03B"
			ENDIF
		ELIF IS_MENU_ITEM_SELECTED("FMMC_OVR_POS")
			RETURN "MC_OVR_POS_H"
		ELIF IS_MENU_ITEM_SELECTED("FMMC_OVR_ROT")
			RETURN "MC_OVR_ROT_H"
		ELIF IS_MENU_ITEM_SELECTED("FMMC_TPST")
			RETURN "MC_H_TPST"
		ELIF IS_MENU_ITEM_SELECTED("FMMC_PRP_ROT")
			RETURN GET_PROP_ROTATION_STRING(sFMMCmenu, mnProp)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_COLOUR
			IF DOES_PROP_HAVE_EXTRA_COLOURS(GET_CREATOR_PROP_MODEL(sFMMCMenu.iPropLibrary, sFMMCMenu.iPropType)) AND !g_sMPTunables.bDisable_Prop_Colour
				RETURN "MC_H_PRP_CLR"
			ENDIF
		ELIF IS_SWITCH_PROP_OPTION_SELECTED(sFMMCmenu)
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) != PROP_MENU_ST_FLARE_LAPS
				RETURN "DMC_H_16_3"
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_STUNT_JUMP_BASE					
		IF g_FMMC_STRUCT.iNumberOfSj >= FMMC_MAX_NUM_STUNTJUMPS
		OR IS_VECTOR_ZERO(g_FMMC_STRUCT.sStuntJumps[g_FMMC_STRUCT.iNumberOfSj].vStartPos)
			RETURN "RMC_H_12D"
		ELSE
			RETURN "RMC_H_12F"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_RACE_DELETE_BASE
		RETURN "DMC_H_18"
						
	ELIF sFMMCmenu.sActiveMenu = eFmmc_RADIO_MENU
		RETURN "RMC_H_08"
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_STUNT_RACE_TEST					
		IF NOT IS_BIT_SET(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_DEFAULT_VEHICLE_SECTION)
				RETURN "FMMC_ER_DEFSEC"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NON_WATER_VEHICLE)
				RETURN "FMMC_ER_029b"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NON_AIR_VEHICLE)
				RETURN "FMMC_ER_029c"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_WARPS_TOO_FAR_AWAY)
				RETURN "FMMC_ER_029d"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
				RETURN "FMMC_ER_029i"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXITS)
				RETURN "FMMC_ER_029f"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXIT_GRID)
				RETURN "FMMC_ER_029g"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXIT_NO_RESPAWN)
				RETURN "FMMC_ER_029h"
			ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_WARPS_CONSECUTIVE)
				RETURN "FMMC_ER_029e"
			ELSE
				RETURN "RMC_H_31"
			ENDIF
		ELSE
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 0 //PRIMARY
				IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_UNTESTED)
					IF g_FMMC_STRUCT.bMissionIsPublished
						RETURN "RMC_H_53_1P"
					ELSE
						RETURN "RMC_H_53_1"
					ENDIF
				ELSE
					RETURN "RMC_H_53_1T"
				ENDIF
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 1 //SECONDARY
				IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_SECONDARY_UNTESTED)
					IF g_FMMC_STRUCT.bMissionIsPublished
						RETURN "RMC_H_53_2P"
					ELSE
						RETURN "RMC_H_53_2"
					ENDIF
				ELSE
					RETURN "RMC_H_53_2T"
				ENDIF
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFMMC_OPEN_WHEEL_TEST
		RETURN GET_OPEN_WHEEL_TEST_DESCRIPTION(sFMMCmenu)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TOP_MENU_OPTIONS
			RETURN "RMC_H_32"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TOP_MENU_CREATOR
			IF IS_AIR_RACE_CREATOR()
				RETURN "RMC_H_33B"
			ELSE
				RETURN "RMC_H_33"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TOP_MENU_RADIO
			RETURN "RMC_H_08"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TOP_MENU_EXIT
			RETURN "RMC_H_34"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TOP_MENU_TEST
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
				IF bSignedOut
					RETURN GET_DISCONNECT_HELP_MESSAGE()
				ELSE
					RETURN "FMMCNO_CLOUD"
				ENDIF
			ELSE
				IF NOT IS_BIT_SET(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
					IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NON_WATER_VEHICLE)
						RETURN "FMMC_ER_029b"
					ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NON_AIR_VEHICLE)
						RETURN "FMMC_ER_029c"
					ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_WARPS_TOO_FAR_AWAY)
						RETURN "FMMC_ER_029d"
					ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
						RETURN "FMMC_ER_029i"
					ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_WARPS_CONSECUTIVE)
						RETURN "FMMC_ER_029e"
					ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXITS)
						RETURN "FMMC_ER_029f"
					ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXIT_GRID)
						RETURN "FMMC_ER_029g"
					ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXIT_NO_RESPAWN)
						RETURN "FMMC_ER_029h"
					ELIF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_DEFAULT_VEHICLE_SECTION)
						RETURN "FMMC_ER_DEFSEC"
					ELSE
						RETURN "RMC_H_31"
					ENDIF
				ELSE
					IF NOT DOES_RACE_HAVE_SECONDARY_CHECKPOINTS()
						IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_UNTESTED)
							IF g_FMMC_STRUCT.bMissionIsPublished = TRUE
								RETURN "RMC_H_44P"
							ELSE
								RETURN "RMC_H_44"
							ENDIF
						ELSE
							RETURN "RMC_H_38"
						ENDIF
					ELSE
						IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_UNTESTED)
						OR IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_SECONDARY_UNTESTED)
							IF g_FMMC_STRUCT.bMissionIsPublished = TRUE
								RETURN "RMC_H_44SP"
							ELSE
								RETURN "RMC_H_44S"
							ENDIF
						ELSE
							RETURN "RMC_H_38"
						ENDIF
					ENDIF
				ENDIF	
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TOP_MENU_SAVE
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
				IF bSignedOut
					RETURN GET_DISCONNECT_HELP_MESSAGE()
				ELSE
					RETURN "FMMCNO_CLOUD"
				ENDIF
			ELSE
				IF g_FMMC_STRUCT.bMissionIsPublished = FALSE
					IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TITLE)
						RETURN "RMC_H_36B"
					ELSE
						IF IS_BIT_SET(g_FMMC_STRUCT.iMissionTypeBitSet, ciMISSION_OPTION_BS_MISSION_IS_NOT_PLAYABLE)
							RETURN "RMC_H_36D"
						ELSE
							RETURN "RMC_H_36"
						ENDIF	
					ENDIF
				ELSE
					RETURN "RMC_H_36E"
				ENDIF
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TOP_MENU_PUBLISH
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_RESPAWNS)
				RETURN "RC_FAIL_SPN"
			ENDIF
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
				IF bSignedOut
					RETURN GET_DISCONNECT_HELP_MESSAGE()
				ELSE
					RETURN "FMMCNO_CLOUD"
				ENDIF
			ELSE
				IF NOT IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_BLOCKED)
					IF NOT IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_CHEATER)
						IF NOT IS_BIT_SET(sFMMCmenu.iTopMenuActive, TOP_MENU_PUBLISH)
							IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CHANGE)
								RETURN "FMMC_N_1RF"
							ELSE
								RETURN "RMC_H_36C"
							ENDIF
						ELSE
							IF g_FMMC_STRUCT.bMissionIsPublished
								RETURN "RMC_H_37B"
							ELSE						
								RETURN "RMC_H_37"
							ENDIF
						ENDIF
					ELSE
						RETURN "RMC_H_31A"
					ENDIF
				ELSE
					STRING sRet
					IF g_FMMC_STRUCT.bMissionIsPublished
						sRet = "ALERT_RC_UPD"
					ELSE
						sRet = "ALERT_RC_PUB"
					ENDIF
					RETURN sRet
				ENDIF
			ENDIF
		ENDIF	
					
	ELIF sFMMCmenu.sActiveMenu = eFmmc_RC_SELECT_CLASSES
		RETURN "RMC_H_17"
		
	ELIF IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
		RETURN "RMC_H_17C"
	
	ELIF sFMMCmenu.sActiveMenu = efmmc_PROP_TEMPLATE_BASE
			RETURN "MC_H_PTMP_BASE"
			
	ELIF sFMMCmenu.sActiveMenu = efmmc_PROP_TEMPLATE_GRAB_PROPS
		IF sFMMCmenu.iCurrentSelection = 0
			RETURN "MC_H_PTMP_NEW"
		ELIF sFMMCmenu.iCurrentSelection = 1
			RETURN "MC_H_PTMP_SAVE"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_ON_GROUND_RACE_OPTIONS
		IF sFMMCmenu.iCurrentSelection = RACE_GROUND_MENU_GOTO_CREATOR_OPTIONS
			RETURN "FMMC_GTCROPT_H"
		ELIF sFMMCmenu.iCurrentSelection = RACE_GROUND_MENU_GOTO_RECORDING_OPTIONS
			RETURN "FMMC_GTPATH_H"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = efMMC_WORLD_PROPS
		IF sFMMCmenu.iCurrentSelection = FIXTURE_REMOVAL__SELECT_FIXTURE
			RETURN "FMMC_H_LMPR"
		ELIF sFMMCmenu.iCurrentSelection = FIXTURE_REMOVAL__PREVIEW
			RETURN "MC_H_WP_PRE"
		ELIF sFMMCmenu.iCurrentSelection = FIXTURE_REMOVAL__CYCLE
			RETURN "FMMC_H_LMPR_C"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_RACE_CREATOR_RECORDINGS
		IF sFMMCmenu.iCurrentSelection = PATH_MENU_RECORDING_ENABLED
			IF IS_ENTITY_VISIBLE(PLAYER_PED_ID())
				IF NOT IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetSeventeen, ciRACE_CREATOR_RECORDING_ENABLED)
					RETURN "FMMC_REC_EB_H"
				ELSE
					RETURN "FMMC_REC_DB_H"
				ENDIF
			ELSE
				RETURN "FMMC_REC_S_H"
			ENDIF
		ENDIF
		IF sFMMCmenu.iCurrentSelection = PATH_MENU_CLEAR_CERTAIN_PATH
			RETURN "FMMC_REC_CLRP_H"
		ENDIF
		IF sFMMCmenu.iCurrentSelection = PATH_MENU_CLEAR
			RETURN "FMMC_REC_CLR_H"
		ENDIF
		IF sFMMCmenu.iCurrentSelection = PATH_MENU_CYCLE
			RETURN "MC_REC_CYCLE_H"
		ENDIF
		IF sFMMCmenu.iCurrentSelection = PATH_MENU_HIDE_PATH
			RETURN "MC_REC_HIDE_H"
		ELIF sFMMCmenu.iCurrentSelection = PATH_MENU_TYPE
			RETURN "MC_REC_TYPE_H"
		ENDIF
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE
	
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_NO_PLAYERS
			IF IS_BIT_SET(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_NO_PLAYERS)			
				IF IS_AIR_RACE_CREATOR()
					RETURN "RMC_H_13B"
				ELSE
					RETURN "RMC_H_13"
				ENDIF
			ELSE			
				IF IS_AIR_RACE_CREATOR()
					RETURN "RMC_H_13C"
				ELSE
					RETURN "RMC_H_13A"
				ENDIF
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_ROUTE_TYPE
			IF g_FMMC_STRUCT.iPointToPoint = 1
				RETURN "RMC_H_15B"
			ELSE
				RETURN "RMC_H_15A"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_TYPE
			IF CONTENT_IS_USING_ARENA()
				RETURN "RMC_H_14ARENA"
			ENDIF
			
			IF IS_TRANSFORM_RACE()
				RETURN "RMC_H_14TRANS"
			ELIF g_FMMC_STRUCT.iRaceMode = 0
				RETURN "RMC_H_14A"
			ELIF g_FMMC_STRUCT.iRaceMode = ciRACE_SUB_TYPE_GTA
				IF CONTENT_IS_USING_ARENA()
					RETURN "RMC_H_14B_AR"
				ELSE
					RETURN "RMC_H_14B"
				ENDIF
			ELIF g_FMMC_STRUCT.iRaceMode = 2
				RETURN "RMC_H_14C"
			ELIF g_FMMC_STRUCT.iRaceMode = 3
				RETURN "RMC_H_14D"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_NO_LAPS
			IF g_FMMC_STRUCT.iPointToPoint = 1
				RETURN "RMC_H_16B"
			ELSE
				RETURN "RMC_H_16A"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_NAME
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
				IF bSignedOut
					RETURN GET_DISCONNECT_HELP_MESSAGE()
				ELSE
					RETURN "FMMCNO_CLOUD"
				ENDIF
			ELIF sFMMCendStage.bHasValidROS = FALSE
				RETURN "FMMCNO_SCLUB"
			ELSE
				RETURN "RMC_H_39"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_DESCRIPTION
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
				IF bSignedOut
					RETURN GET_DISCONNECT_HELP_MESSAGE()
				ELSE
					RETURN "FMMCNO_CLOUD"
				ENDIF
			ELIF sFMMCendStage.bHasValidROS = FALSE
					RETURN "FMMCNO_SCLUB"
			ELSE
				RETURN "RMC_H_40"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_DM_PHOTO
			RETURN "DMC_H_40"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_DM_TAGS
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
				IF bSignedOut
					RETURN GET_DISCONNECT_HELP_MESSAGE()
				ELSE
					RETURN "FMMCNO_CLOUD"
				ENDIF
			ELIF sFMMCendStage.bHasValidROS = FALSE
				RETURN "FMMCNO_SCLUB"
			ELSE
				RETURN "DMC_H_42"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_BG_MUSIC
			RETURN "FMMC_RBGM_H"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_AUDIO_MUSIC
			RETURN "H_BCRE_NEW_MUS"	
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_GRID_TYPE
			IF IS_BIT_SET(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_GRID_TYPE)
				RETURN "RMC_H_29"
			ELSE
				RETURN "RMC_H_29A"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_CLASS_CHOOSE
			RETURN "RMC_H_17"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_VEHICLE_CLASS
			IF IS_THIS_A_HSW_RACE()
				RETURN "RMC_H_17B_H"
			ELSE
				RETURN "RMC_H_17B"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_DEFAULT_VEHICLE
			IF IS_SPECIAL_VEHICLE_RACE() OR IS_TARGET_ASSAULT_RACE()
				RETURN "RMC_H_18DC"
			ELSE
				RETURN "RMC_H_18"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_ARENA_VARIATIONS
			RETURN "MC_H_LOC_ARENA"
		
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_RESTRICT_CUSTOM
			RETURN "RMC_H_19"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_RANK
			RETURN "RMC_H_42"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_FORCE_CAMERA
			RETURN "FMMC_FRCAM_H"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_AMBIENT_OPTIONS
			RETURN "DM_H_AMB"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_POLICE
			RETURN "RMC_H_26"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_RADIO
			RETURN "FMMC_HELP_RAD"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_PHONE_CONTACT
			RETURN "FMMC_MH_D14"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_VOTING
			RETURN "FMMC_MH_D32"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_ALLOW_LECTRO_BOOST
			RETURN "RMC_H_48"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_STUNT_RP_BONUS
			RETURN "RMC_H_49"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_SPECIFIC_TOD
			RETURN "RMC_H_50"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_SPECIFIC_HOUR
			RETURN "RMC_H_50"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_SET_UP_HELP_TEXT_MENU
			RETURN "RMC_H_RSD_RHT"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_ALLOW_GTA_RACE_TYPE_STUNT_SPR
			RETURN "RMC_H_RSD_RTO"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_ALLOW_PLANE_SMOKE_TRAILS
			RETURN "RMC_H_PST_RTO"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_RACE_TUNED_SUBMERSIBLE
			RETURN "RMC_H_RTS"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_BLOCK_SPECIAL_VEHICLE_TEXT
			RETURN "RMC_H_SVT"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_LOCK_TIME_OF_DAY
			RETURN "RMC_H_LTOD"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_DELETE_ENTITES_ABOVE_REMOVED_PROPS
			RETURN "RMC_H_DEARP"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_TARGET_RACE_OPTIONS
			RETURN "MC_H_RDC_STRO"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_BULLETPROOF_TYRES
			RETURN "MC_H_RC_BLPT"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_NEVER_FORCE_STUNT_GRID
			RETURN "RMC_H_NFSG"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_TIMED_EXPLOSION_RACE_OPTIONS
			RETURN "RC_H_EXPR"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_SET_GROUND_EFFECT_REDUCES_DRAG
			RETURN "RMC_RSD_LASB_D"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_CAM_TRIGGER
		AND NOT g_sMPtunables.bDISABLE_STUNT_CAMERA_TRIGGER
			RETURN "RMC_H_52"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_PREMIUM_RACE
			RETURN "RMC_H_53"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_DISABLE_LARGE_PVS
			RETURN "FMMC_DESC_DPV"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_AGGREGATE_POS
			RETURN "FMMC_DESC_ARP"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_AGGREGATE_POS_DEFAULT
			IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetNine, ciDISABLE_AGGREGATE_POSITION_RACE)
				RETURN "FMMC_DESC_ARPDD"
			ELSE
				RETURN "FMMC_DESC_ARPD"
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_GHOST_AT_START_OF_RACE
			RETURN "FMMC_DESC_GRS"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_ANTI_GRIEF_GHOSTING
			RETURN "FMMC_DESC_AGG"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_DISABLE_CATCHUP
		AND NOT g_sMPtunables.bDISABLE_CATCH_UP
			RETURN "FMMC_DESC_DCU"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_AI_DENISTY
			RETURN "LOB_CAT_P1D"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_CUSTOM_VEHICLES
			RETURN "H_CVR_OPT"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_TRANSFORM_VEHICLES
			RETURN "MC_H_RD_TCM"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_SWITCH_TYPE
			RETURN "MC_H_RDC_SRT"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_PATH_RECORDING
			RETURN "FMMC_MENU_REC_D"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_LOBBY_OPTIONS
			RETURN "MC_H_MENU_LBYO"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_CUSTOM
		RETURN "MC_H_TVCUS"
	ELIF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_BASE
		RETURN "MC_H_TVBAS"
	ELIF sFMMCmenu.sActiveMenu = eFmmc_TARGET_RACE_OPTIONS
		RETURN "MC_H_RDC_STRO"
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_RC_VEHICLE_BOOSTS
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_ALLOW_VEHICLE_SPEED_BOOSTS_ENABLE
			RETURN "RMC_H_48"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_ALLOW_VEHICLE_SPEED_BOOSTS_TYPE
			RETURN "MC_H_ACT_DEL"
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_ALLOW_VEHICLE_SPEED_BOOSTS_LAP
			RETURN "MC_H_ACT_LAP"
		ENDIF

	ELIF sFMMCmenu.sActiveMenu = eFmmc_SWITCH_RACE_TYPE
		IF IS_MENU_ITEM_SELECTED("FMMC_RDC_PSR")
			RETURN "MC_H_RDC_PSR"
		ELIF IS_MENU_ITEM_SELECTED("FMMC_RDC_TFR")
			RETURN "MC_H_RDC_TFR"
		ELIF IS_MENU_ITEM_SELECTED("FMMC_RDC_SVR")
			RETURN "MC_H_RDC_SVR"
		ELIF IS_MENU_ITEM_SELECTED("FMMC_RDC_LND")
			RETURN "MC_H_RDC_LND"
		ELIF IS_MENU_ITEM_SELECTED("FMMC_RDC_TRG")
			IF g_FMMC_STRUCT.iNumParticipants >= 2
				RETURN "MC_H_RDC_TRG"
			ELSE
				RETURN "MC_H_RDC_TRG_NA"
			ENDIF
		ELIF IS_MENU_ITEM_SELECTED("FMMC_RDC_OWR")
			RETURN "MC_H_RDC_OWR"
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_DEV_ONLY_OPTIONS
		RETURN GET_RACE_DEV_ONLY_DESCRIPTION(sFMMCmenu)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_DEV_LAP_OPTIONS
		RETURN GET_DEV_LAP_OPTIONS_DESCRIPTION(sFMMCmenu)
	ELIF sFMMCmenu.sActiveMenu = eFMMC_OPEN_WHEEL_TIRES
		RETURN GET_OPEN_WHEEL_TIRE_OPTIONS_DESCRIPTION(sFMMCmenu)
	ELIF sFMMCmenu.sActiveMenu = eFMMC_Race_Public_Lobby_Options
		RETURN GET_PUBLIC_LOBBY_RACE_OPTIONS_DESCRIPTION(sFMMCmenu)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_ZONES_BASE
		RETURN GET_ZONE_BASE_MENU_DESCRIPTION(sFMMCmenu)
	ELIF sFMMCmenu.sActiveMenu = eFMMC_ZONE_TYPE_SPECIFIC_OPTIONS
		RETURN GET_ZONE_TYPE_SPECIFIC_MENU_DESCRIPTIONS(sFMMCmenu)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PUBLIC_ZONES
		RETURN GET_PUBLIC_ZONE_PLACEMENT_OPTIONS_DESCRIPTION(sFMMCmenu)
	ENDIF
	
	RETURN ""
	
ENDFUNC

FUNC BOOL DOES_VEHICLE_HAVE_STATS_BOX(MODEL_NAMES mnVeh)
	IF mnVeh = THRUSTER
		RETURN FALSE
	ELSE
		RETURN TRUE
	ENDIF 
ENDFUNC

FUNC BOOL SHOULD_FAIL_DESCRIPTION_HAVE_ALERT()
	
	IF ARE_STRINGS_EQUAL(sCurrentVarsStruct.sFailReason, "FMMC_PTMP_TSC")
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
ENDFUNC

/// PURPOSE:
///    This PROC will draw the menu.
PROC DRAW_MENU_SELECTION(INT iSelected)

		IF IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
			CLEAR_BIT(iHelpBitSet, biCheckPointInCorona)
		ENDIF
		BOOL bRefresh
		IF iHelpBitSetOld != iHelpBitSet
			iHelpBitSetOld = iHelpBitSet
			bRefresh = TRUE
			bRefresh = bRefresh
		ENDIF
		
		// Set the current item and draw menu each frame
		
		INT iLines
		
		IF sFMMCmenu.sActiveMenu != eFmmc_MAIN_OPTIONS_BASE
		AND sFMMCmenu.sMenuBack != eFmmc_MAIN_OPTIONS_BASE 
		AND NOT IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
			IF GET_SAFE_ZONE_SIZE() > 0.97
				iLines = 10
			ELIF GET_SAFE_ZONE_SIZE() > 0.93
				iLines = 9
			ELIF GET_SAFE_ZONE_SIZE() > 0.89
				iLines = 8
			ELSE
				iLines = 7
			ENDIF
		ELSE
			iLines = 10
		ENDIF
		
		IF IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
			INT hiddenLines = 0
			IF NOT IS_AIR_RACE_CREATOR()
			AND NOT IS_BOAT_RACE_CREATOR()
				IF sFMMCmenu.sActiveMenu = eFmmc_RC_SELECT_CLASSES
					IF g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_SMALL
						hiddenLines = 11
					ELIF g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_MEDIUM
						hiddenLines = 2
					ELIF  g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_LARGE
						hiddenLines = 1
					ENDIF
				ENDIF
			ENDIF
			
			IF sFMMCmenu.iCurrentMenuLength - hiddenLines <= iLines
				iTopItem = 0
				PRINTLN("sFMMCmenu.iCurrentMenuLength < iLines")
			ELSE
				IF iLines + iTopItem >= (sFMMCmenu.iCurrentMenuLength - hiddenLines)
					PRINTLN("iLines + iTopItem > sFMMCmenu.iCurrentMenuLength")
					iTopItem = (sFMMCmenu.iCurrentMenuLength - hiddenLines) - iLines
				ENDIF
			ENDIF		
		ENDIF
				
		IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
     	OR sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE
		OR IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
            SET_TOP_MENU_ITEM(iTopItem)
      	ENDIF
		
		SET_MAX_MENU_ROWS_TO_DISPLAY(iLines)
		
		SET_CURRENT_MENU_ITEM(iSelected)
		
		IF sCurrentVarsStruct.bDisplayFailReason
			IF sCurrentVarsStruct.iFailDescriptionTimer > GET_GAME_TIMER() - 5000
				IF SHOULD_FAIL_DESCRIPTION_HAVE_ALERT()
					SET_CURRENT_MENU_ITEM_DESCRIPTION(sCurrentVarsStruct.sFailReason, 0, MENU_ICON_ALERT)
				ELSE
					SET_CURRENT_MENU_ITEM_DESCRIPTION(sCurrentVarsStruct.sFailReason, 0)
				ENDIF
			ELSE
				sCurrentVarsStruct.bDisplayFailReason = FALSE
			ENDIF
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_PHOTO_CAM_BASE
		OR sFMMCmenu.sActiveMenu = eFmmc_PAN_CAM_BASE
		OR sFMMCmenu.sActiveMenu = eFmmc_FINISH_CAM_BASE
		OR sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SSCP_MENU_ITEM_RACE
			sCurrentVarsStruct.bDisplaySelected = FALSE
		ENDIF
		
		IF sCurrentVarsStruct.bDisplayFailReason = FALSE		
			IF IS_BIT_SET(sFMMCmenu.iPropBitset, ciFMMC_PROP_Position_Override)
			AND IS_BIT_SET(sFMMCmenu.iPropBitset, ciFMMC_PROP_Rotation_Override)
			AND (sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE OR sFMMCmenu.sActiveMenu = eFmmc_PROP_ADVANCED_OPTIONS)
				SET_CURRENT_MENU_ITEM_DESCRIPTION("MC_H_OVRRPW", 0, MENU_ICON_ALERT)
			ELIF IS_BIT_SET(sFMMCmenu.iPropBitset, ciFMMC_PROP_Position_Override)
			AND (sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE OR sFMMCmenu.sActiveMenu = eFmmc_PROP_ADVANCED_OPTIONS)
				SET_CURRENT_MENU_ITEM_DESCRIPTION("MC_H_OVRPW", 0, MENU_ICON_ALERT)
			ELIF IS_BIT_SET(sFMMCmenu.iPropBitset, ciFMMC_PROP_Rotation_Override)
			AND (sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE OR sFMMCmenu.sActiveMenu = eFmmc_PROP_ADVANCED_OPTIONS)
				SET_CURRENT_MENU_ITEM_DESCRIPTION("MC_H_OVRRW", 0, MENU_ICON_ALERT)
				
			ELIF CURRENTLY_USING_FMMC_OVERRIDE_POSITION(sFMMCmenu)
			AND CURRENTLY_USING_FMMC_OVERRIDE_ROTATION(sFMMCmenu)
			AND sFMMCmenu.sActiveMenu = eFmmc_DYNOPROP_BASE
				SET_CURRENT_MENU_ITEM_DESCRIPTION("MC_H_OVRRDPW", 0, MENU_ICON_ALERT)
			ELIF CURRENTLY_USING_FMMC_OVERRIDE_POSITION(sFMMCmenu)
			AND sFMMCmenu.sActiveMenu = eFmmc_DYNOPROP_BASE
				SET_CURRENT_MENU_ITEM_DESCRIPTION("MC_H_OVRDPW", 0, MENU_ICON_ALERT)
			ELIF CURRENTLY_USING_FMMC_OVERRIDE_ROTATION(sFMMCmenu)
			AND sFMMCmenu.sActiveMenu = eFmmc_DYNOPROP_BASE
				SET_CURRENT_MENU_ITEM_DESCRIPTION("MC_H_OVRDRW", 0, MENU_ICON_ALERT)
			
			ELIF sCurrentVarsStruct.bDisplaySelected
			AND sFMMCmenu.iEntityCreation != CREATION_TYPE_NONE
				PROCESS_SHOWING_HIGHLIGHTED_ENTITY(sCurrentVarsStruct)
			ELSE
				STRING descStr 
				descStr = GET_MENU_ITEM_DESCRIPTION()
				SET_CURRENT_MENU_ITEM_DESCRIPTION(descStr, 0, DOES_THIS_DESCRIPTION_NEED_A_WARNING(descStr)) // Pass in "" to clear
				IF ARE_STRINGS_EQUAL("RMC_H_102", descStr)
				OR ARE_STRINGS_EQUAL("RMC_H_104", descStr)
					SET_CURRENT_MENU_ITEM_DESCRIPTION(descStr, 1, DOES_THIS_DESCRIPTION_NEED_A_WARNING(descStr)) // Pass in "" to clear
					IF SHOULD_USE_METRIC_MEASUREMENTS()
						IF IS_THIS_A_CYCLE_ONLY()
						AND NOT IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_BIKES)
							ADD_CURRENT_MENU_ITEM_DESCRIPTION_FLOAT(0.5, 2)
						ELSE
							ADD_CURRENT_MENU_ITEM_DESCRIPTION_FLOAT(1.0, 2)
						ENDIF
					ELSE
						IF IS_THIS_A_CYCLE_ONLY()
						AND NOT IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_BIKES)
							ADD_CURRENT_MENU_ITEM_DESCRIPTION_FLOAT(0.31, 2)
						ELSE
							ADD_CURRENT_MENU_ITEM_DESCRIPTION_FLOAT(0.62, 2)
						ENDIF	
					ENDIF
				ELIF sFMMCmenu.sActiveMenu = efmmc_PROP_TEMPLATE_GRAB_PROPS
				AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 1
					SET_CURRENT_MENU_ITEM_DESCRIPTION(descStr, 1, DOES_THIS_DESCRIPTION_NEED_A_WARNING(descStr)) // Pass in "" to clear
					ADD_CURRENT_MENU_ITEM_DESCRIPTION_STRING("FM_NXT_RAC")
				ENDIF
			ENDIF
		ENDIF
		
		DRAW_MENU()
		
		INT iNGVeh = 0
		
		IF NOT IS_SCREEN_FADING_OUT()
		AND NOT IS_SCREEN_FADING_IN()
			IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE
			OR IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_DEFAULT_VEHICLE
				OR GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_VEHICLE_CLASS
				
					MODEL_NAMES mnVeh = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
				
					IF IS_MODEL_VALID(mnVeh) AND NOT IS_ON_FOOT_TRANSFORM_MODEL(mnVeh) AND DOES_VEHICLE_HAVE_STATS_BOX(mnVeh)
						DO_CORONA_RACE_VEHICLE_STATS_BOX(sVehStatBox, g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iRaceClass, mnVeh)
					ENDIF
				ELIF IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
					IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) >= 12 AND GET_RACE_CLASS_FROM_MENU(sFMMCmenu.sActiveMenu, sFMMCmenu) = FMMC_VEHICLE_CLASS_MUSCLE
						iNGVeh = 2
					ENDIF
					
					MODEL_NAMES mnVeh = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu)+iNGVeh, GET_RACE_CLASS_FROM_MENU(sFMMCmenu.sActiveMenu, sFMMCmenu))
					
					IF IS_MODEL_VALID(mnVeh) AND NOT IS_ON_FOOT_TRANSFORM_MODEL(mnVeh) AND DOES_VEHICLE_HAVE_STATS_BOX(mnVeh)
						DO_CORONA_RACE_VEHICLE_STATS_BOX(sVehStatBox, g_FMMC_STRUCT.iRaceType, GET_RACE_CLASS_FROM_MENU(sFMMCmenu.sActiveMenu, sFMMCmenu), mnVeh)
					ENDIF
				ENDIF
			ENDIF
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
     	OR sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE
		OR IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
			iTopItem = GET_TOP_MENU_ITEM()
		ENDIF
		
		IF bRefresh
			RESET_UP_BUTTON_HELP()
		ENDIF
	
ENDPROC
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////        	    FAIL CONDITIONS	    	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

/// PURPOSE:
///   Calculates and adds up length of race.
/// RETURNS:
///   The total length of the race.
FUNC FLOAT CALCULATE_RACE_LENGTH()
	
	FLOAT fRaceLength
	FLOAT fFinalLength
	INT i
	
	FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints - 1
		IF i+1 <= g_FMMC_STRUCT.iNumberOfCheckPoints - 1
			IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint)
			AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_WARP)
				fRaceLength = GET_DISTANCE_BETWEEN_COORDS(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, g_FMMC_STRUCT.sPlacedCheckpoint[i+1].vCheckPoint)
				fFinalLength += fRaceLength
			ENDIF
		ELSE
			IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
				//Add distance back to start grid if it is not P2P race.
				IF g_FMMC_STRUCT.iRaceType != FMMC_RACE_TYPE_P2P
				AND g_FMMC_STRUCT.iRaceType != FMMC_RACE_TYPE_BOAT_P2P
				AND g_FMMC_STRUCT.iRaceType != FMMC_RACE_TYPE_AIR_P2P
				AND g_FMMC_STRUCT.iRaceType != FMMC_RACE_TYPE_STUNT_P2P
				AND g_FMMC_STRUCT.iRaceType != FMMC_RACE_TYPE_TARGET_P2P
				AND g_FMMC_STRUCT.iRaceType != FMMC_RACE_TYPE_BIKE_AND_CYCLE_P2P 
					fRaceLength = GET_DISTANCE_BETWEEN_COORDS(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
					fFinalLength += fRaceLength
				ENDIF
			ENDIF
		ENDIF
	ENDFOR
	g_FMMC_STRUCT.fRaceTotalLength = fFinalLength
	RETURN fFinalLength
	
ENDFUNC

/// PURPOSE:
///    The starting grid must be close to the Trigger to be able to save. Air races can have their grid further than the other types
/// PARAMS:
///    vPos - Starting Grid Pos
/// RETURNS:
///    True if they are close enough.
FUNC BOOL GRID_IS_CLOSE_ENOUGH_TO_TRIGGER(Vector vPos)
	
	IF IS_BIT_SET(g_FMMC_STRUCT.iInteriorBS2, INTERIOR2_ARENA)
	OR IS_BIT_SET(g_FMMC_STRUCT.iIPLOptions, IPL_ISLAND)
		RETURN TRUE
	ENDIF
	
	FLOAT fDistanceToTrigger
	IF IS_AIR_RACE_CREATOR()
		fDistanceToTrigger = 300
	ELSE
		IF FMMC_IS_ROCKSTAR_DEV()
			fDistanceToTrigger = 200
		ELSE
			fDistanceToTrigger = 130
		ENDIF
	ENDIF
	
	IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
	AND (g_FMMC_STRUCT.iNumberOfCheckPoints = 0
	OR sFMMCmenu.iSelectedEntity = 0)
		INT iR, iG, iB, iA
		GET_HUD_COLOUR(HUD_COLOUR_GREENLIGHT,iR, iG, iB, iA)
		DRAW_MARKER(MARKER_CYLINDER, g_FMMC_STRUCT.vStartPos, <<0,0,0>>, <<0,0,sCurrentVarsStruct.fCreationHeading>>, <<fDistanceToTrigger*2,fDistanceToTrigger*2,1000>>, iR, iG, iB, 80, FALSE, FALSE)
	ENDIF
	
	
	IF GET_DISTANCE_BETWEEN_COORDS(vPos, g_FMMC_STRUCT.vStartPos) < fDistanceToTrigger
		RETURN TRUE
	ELSE
		FLOAT f2dDist = VDIST_2D(vPos, g_FMMC_STRUCT.vStartPos)
		IF f2dDist < fDistanceToTrigger
			SET_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetSeven, ciFORCE_RACE_LOAD)
			RETURN TRUE
		ENDIF
	ENDIF
	
	
	RETURN FALSE
	
ENDFUNC

/// PURPOSE:
///    Determines wether the race is too short to be Published. Bicycle only races can be half the distance.
/// PARAMS:
///    fCurrentDistance - The distance of the race. Found using CALCULATE_RACE_LENGTH()
/// RETURNS:
///    True if it isnt long enough to be saved.
FUNC BOOL RACE_TOO_SHORT(FLOAT fCurrentDistance)
	
	INT iDivisionMultiplier
	FLOAT fRequiredDistance
	iDivisionMultiplier = 1
	IF IS_THIS_A_CYCLE_ONLY()
	AND NOT IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet,		FMMC_VEHICLE_CLASS_BIKES)
		iDivisionMultiplier = 2
	ENDIF
	
	IF SHOULD_USE_METRIC_MEASUREMENTS()
		fCurrentDistance = fCurrentDistance/1000
		fRequiredDistance = 1.0/iDivisionMultiplier
		fRequiredDistance -= 0.005
	ELSE
		fCurrentDistance = CONVERT_METRES_TO_MILES(fCurrentDistance)
		fRequiredDistance = 0.62/iDivisionMultiplier
		fRequiredDistance -= 0.005
	ENDIF
	
	IF fCurrentDistance < fRequiredDistance
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

/// PURPOSE:
///    Check that only valid water vehicles are used if there are any water checkpoints
FUNC BOOL CHECK_FOR_INVALID_VEHICLES_WITH_WATER_CHECKPOINTS()
	BOOL bWaterCheckpoint = FALSE
	
	INT i
	
	IF FMMC_IS_ROCKSTAR_DEV()
	OR IS_TRANSFORM_RACE()
		RETURN FALSE
	ENDIF
	
	FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints - 1
		IF IS_CHECKPOINT_WATER(i, FALSE)
		OR IS_CHECKPOINT_WATER(i, TRUE)
		AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
			bWaterCheckpoint = TRUE
			
			BREAKLOOP
		ENDIF
	ENDFOR
	
	IF bWaterCheckpoint = TRUE
		BOOL bNonWaterVehicle = FALSE
		
		INT iClass
		
		MODEL_NAMES mnVeh
		
		REPEAT FMMC_VEHICLE_CLASS_MAX+ciVEHICLE_CLASS_MAX_OFFSET iClass
			IF IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet, iClass)
			AND IS_BIT_SET(sFMMCMenu.iClassActive, iClass) 
				FOR i = 0 TO GET_SELECTION_MAX_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, iClass) - 1
					mnVeh = GET_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(iClass, i)
					
					IF mnVeh != DUMMY_MODEL_FOR_SCRIPT
					AND IS_MODEL_A_VEHICLE(mnVeh)
						IF IS_BIT_SET(g_FMMC_STRUCT.iAvailableVehicleBitSet[iClass], i)
							IF NOT (mnVeh = TECHNICAL2 OR mnVeh = BLAZER5)
								bNonWaterVehicle = TRUE
								PRINTLN("INVALID WATER VEHICLE = ", GET_MODEL_NAME_FOR_DEBUG(mnVeh))
								BREAKLOOP
							ENDIF
						ENDIF
					ENDIF
				ENDFOR
				
				
				REPEAT GET_SELECTION_MAX_DLC_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, iClass) i
					mnVeh = GET_VALID_DLC_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(iClass, i)		
					
					IF mnVeh != DUMMY_MODEL_FOR_SCRIPT
					AND IS_MODEL_A_VEHICLE(mnVeh)
						IF IS_BIT_SET(g_FMMC_STRUCT.iAvailDLCVehicleBS[iClass][GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
							IF NOT (mnVeh = TECHNICAL2 OR mnVeh = BLAZER5 OR mnVeh = STROMBERG OR mnVeh = DELUXO OR mnVeh = THRUSTER)
								bNonWaterVehicle = TRUE
								PRINTLN("INVALID WATER DLC VEHICLE = ", GET_MODEL_NAME_FOR_DEBUG(mnVeh))
								BREAKLOOP
							ENDIF
						ENDIF
					ENDIF
				ENDREPEAT
				
				IF bNonWaterVehicle = TRUE
					RETURN TRUE
				ENDIF
			ENDIF
		ENDREPEAT
	ENDIF
	
	RETURN FALSE
ENDFUNC



/// PURPOSE:
///    Check that only valid air vehicles are used if there are any air checkpoints
FUNC BOOL CHECK_FOR_INVALID_VEHICLES_WITH_AIR_CHECKPOINTS()
	BOOL bAirCheckpoint = FALSE
	
	INT i
	
	IF FMMC_IS_ROCKSTAR_DEV()
	OR IS_TRANSFORM_RACE()
		RETURN FALSE
	ENDIF
	
	FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints - 1
		IF IS_CHECKPOINT_AIR(i, FALSE)
		OR IS_CHECKPOINT_AIR(i, TRUE)
			bAirCheckpoint = TRUE
			
			BREAKLOOP
		ENDIF
	ENDFOR
	
	IF bAirCheckpoint = TRUE
		BOOL bNonAirVehicle = FALSE
		
		INT iClass
		
		MODEL_NAMES mnVeh
		
		REPEAT FMMC_VEHICLE_CLASS_MAX+ciVEHICLE_CLASS_MAX_OFFSET iClass
			IF IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet, iClass)
			AND IS_BIT_SET(sFMMCMenu.iClassActive, iClass) 
				FOR i = 0 TO GET_SELECTION_MAX_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, iClass) - 1
					mnVeh = GET_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(iClass, i)
					
					IF mnVeh != DUMMY_MODEL_FOR_SCRIPT
					AND IS_MODEL_A_VEHICLE(mnVeh)
						IF IS_BIT_SET(g_FMMC_STRUCT.iAvailableVehicleBitSet[iClass], i)
							IF NOT (mnVeh = RUINER2)
								bNonAirVehicle = TRUE
								PRINTLN("INVALID AIR VEHICLE = ", GET_MODEL_NAME_FOR_DEBUG(mnVeh))
								BREAKLOOP
							ENDIF
						ENDIF
					ENDIF
				ENDFOR
				
				REPEAT GET_SELECTION_MAX_DLC_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, iClass) i
					mnVeh = GET_VALID_DLC_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(iClass, i)		
					
					IF mnVeh != DUMMY_MODEL_FOR_SCRIPT
					AND IS_MODEL_A_VEHICLE(mnVeh)
						IF IS_BIT_SET(g_FMMC_STRUCT.iAvailDLCVehicleBS[iClass][GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
							IF NOT IS_VEHICLE_MODEL_AIR_BASED(mnVeh)
								bNonAirVehicle = TRUE
								PRINTLN("INVALID AIR DLC VEHICLE = ", GET_MODEL_NAME_FOR_DEBUG(mnVeh))
								BREAKLOOP
							ENDIF
						ENDIF
					ENDIF
				ENDREPEAT
				
				IF bNonAirVehicle = TRUE
					RETURN TRUE
				ENDIF
			ENDIF
		ENDREPEAT
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_WARP_CONSECUTIVE(INT iCP, BOOL bSecondary)
	
	INT iLastCP = iCP-1
	INT iNextCP = iCP+1
	IF iNextCP = g_FMMC_STRUCT.iNumberOfCheckPoints
		iNextCP = 0
	ENDIF
	
	IF iLastCP <= 0
		PRINTLN("IS_WARP_CONSECUTIVE - checkpoint ", iLastCP, " is either the start grid or invalid. Not considered a warp")
		RETURN FALSE
	ENDIF
	
	IF !bSecondary
		IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitset, ciCHECKPOINT_WARP)
			IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iNextCP].iCheckpointBitset, ciCHECKPOINT_WARP)
			OR (iLastCP > 0 AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP))
				PRINTLN("[WARP_CONSECUTIVE] Failure A iCP - ", iCP, " iNextCP - ", iNextCP, " iLastCP - ", iLastCP)
				RETURN TRUE
			ENDIF
		ENDIF
	ELSE
		IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
			IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iNextCP].vCheckPointSecondary)
				IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iNextCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
				OR (iLastCP > 0 AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY))
					PRINTLN("[WARP_CONSECUTIVE] Failure B iCP - ", iCP, " iNextCP - ", iNextCP, " iLastCP - ", iLastCP)
					RETURN TRUE
				ENDIF
			ELSE
				IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iNextCP].iCheckpointBitset, ciCHECKPOINT_WARP)
				OR (iLastCP > 0 AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP))
					PRINTLN("[WARP_CONSECUTIVE] Failure C iCP - ", iCP, " iNextCP - ", iNextCP, " iLastCP - ", iLastCP)
					RETURN TRUE
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL DOES_CHECKPOINT_HAVE_NO_RESPAWNS(INT iCP, BOOL bSecondary)
	IF (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY))
	OR (!bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS))
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_WARP_EXIT_INVALID(INT iCP, BOOL bSecondary, MODEL_NAMES mnModelToCheck = DUMMY_MODEL_FOR_SCRIPT)
	
	INT iLastCP = iCP-1	
	
	IF IS_MODEL_VALID(mnModelToCheck)
		PRINTLN("IS_WARP_EXIT_INVALID - CP: ", iCP, " || Secondary: ", bSecondary, " || mnModelToCheck: ", GET_MODEL_NAME_FOR_DEBUG(mnModelToCheck))
	ENDIF
	
	IF iLastCP > -1
		IF !bSecondary
			IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP)
			OR (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
			AND IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPointSecondary))
				IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT)
					PRINTLN("[WARP_EXIT] Failure A iLastCP - ", iLastCP, " iCP - ", iCP)
					RETURN TRUE
				ENDIF
				
				IF mnModelToCheck != DUMMY_MODEL_FOR_SCRIPT
					IF NOT CAN_VEHICLE_EASILY_RESPAWN_UNDERWATER(mnModelToCheck)
						IF IS_CHECKPOINT_UNDERWATER(iCP, FALSE)
							PRINTLN("[WARP_EXIT] Failure U iLastCP - ", iLastCP, " iCP - ", iCP)
							SET_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED)
							SET_BIT(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
							RETURN TRUE
						ENDIF
					ENDIF
					IF NOT IS_VEHICLE_MODEL_WATER_BASED(mnModelToCheck)
						IF IS_CHECKPOINT_WATER(iCP, FALSE)
							PRINTLN("[WARP_EXIT] Failure U2 iLastCP - ", iLastCP, " iCP - ", iCP)
							SET_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED)
							SET_BIT(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
							RETURN TRUE
						ENDIF
					ENDIF
				ENDIF
			ENDIF

			IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
			AND IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPointSecondary)
				IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT_SECONDARY)
				AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT)
					PRINTLN("[WARP_EXIT] Failure C iLastCP - ", iLastCP, " iCP - ", iCP)
					RETURN TRUE
				ENDIF
				
				IF mnModelToCheck != DUMMY_MODEL_FOR_SCRIPT
					IF NOT CAN_VEHICLE_EASILY_RESPAWN_UNDERWATER(mnModelToCheck)
						IF IS_CHECKPOINT_UNDERWATER(iCP, FALSE)
							PRINTLN("[WARP_EXIT] Failure T iLastCP - ", iLastCP, " iCP - ", iCP)
							SET_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED)
							SET_BIT(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
							RETURN TRUE
						ENDIF
					ENDIF
					IF NOT IS_VEHICLE_MODEL_WATER_BASED(mnModelToCheck)
						IF IS_CHECKPOINT_WATER(iCP, FALSE)
							PRINTLN("[WARP_EXIT] Failure T2 iLastCP - ", iLastCP, " iCP - ", iCP)
							SET_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED)
							SET_BIT(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
							RETURN TRUE
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ELSE
			IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
				IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT_SECONDARY)
				AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT)
					PRINTLN("[WARP_EXIT] Failure B iLastCP - ", iLastCP, " iCP - ", iCP)
					RETURN TRUE
				ENDIF
				
				IF mnModelToCheck != DUMMY_MODEL_FOR_SCRIPT
					IF NOT CAN_VEHICLE_EASILY_RESPAWN_UNDERWATER(mnModelToCheck)
						IF IS_CHECKPOINT_UNDERWATER(iCP, TRUE)
							PRINTLN("[WARP_EXIT] Failure W iLastCP - ", iLastCP, " iCP - ", iCP)
							SET_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED_SECONDARY)
							SET_BIT(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
							RETURN TRUE
						ENDIF
					ENDIF
					IF NOT IS_VEHICLE_MODEL_WATER_BASED(mnModelToCheck)
						IF IS_CHECKPOINT_WATER(iCP, TRUE)
							PRINTLN("[WARP_EXIT] Failure W2 iLastCP - ", iLastCP, " iCP - ", iCP)
							SET_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED_SECONDARY)
							SET_BIT(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
							RETURN TRUE
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	RETURN FALSE
	
ENDFUNC
FUNC BOOL IS_WARP_EXIT_GRID(INT iCP, BOOL bSecondary)
	INT iNextCP = iCP+1
	IF iNextCP = g_FMMC_STRUCT.iNumberOfCheckPoints
		iNextCP = 0
	ENDIF
	
	IF !bSecondary
		IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitset, ciCHECKPOINT_WARP)
		AND iNextCP = 0
			RETURN TRUE
		ENDIF
	ELSE
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPointSecondary)
		AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
		AND iNextCP = 0
			RETURN TRUE
		ENDIF
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_CHECKPOINT_TOO_FAR_FOR_WARP(VECTOR vCurrentCP, INT iCheckpoint, BOOL bSecondary, BOOL bDrawRange = FALSE)
	VECTOR vOtherCP
	IF bSecondary
		vOtherCP = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary
		IF IS_VECTOR_ZERO(vOtherCP)
			vOtherCP = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPoint
		ENDIF
	ELSE
		vOtherCP = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPoint
	ENDIF
	
	IF bDrawRange
		INT iR, iG, iB, iA
		GET_HUD_COLOUR(HUD_COLOUR_BLUELIGHT,iR, iG, iB, iA)
		DRAW_MARKER(MARKER_SPHERE, vOtherCP, <<0,0,0>>, <<0,0,0>>, <<GET_WARP_DISTANCE_ALLOWED_FOR_CHECKPOINT(vCurrentCP), GET_WARP_DISTANCE_ALLOWED_FOR_CHECKPOINT(vCurrentCP), GET_WARP_DISTANCE_ALLOWED_FOR_CHECKPOINT(vCurrentCP)>>, iR, iG, iB, 80, FALSE, FALSE)
	ENDIF
	
	#IF IS_DEBUG_BUILD
	IF IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD5)
		TEXT_LABEL_63 tlDebugText = "Distance Allowed: "
		tlDebugText += FLOAT_TO_STRING(GET_WARP_DISTANCE_ALLOWED_FOR_CHECKPOINT(vCurrentCP))
		DRAW_DEBUG_TEXT_2D(tlDebugText, <<0.5, 0.5, 0.5>>)
	ENDIF
	#ENDIF
	
	FLOAT fDist = VDIST2(vCurrentCP, vOtherCP)
	PRINTLN("[JS] IS_CHECKPOINT_TOO_FAR_FOR_WARP - Checking distance from checkpoint ", iCheckpoint, " || vCurrentCP - ", vCurrentCP, " vOtherCP - ", vOtherCP, " || Distance: ", fDist, " / ", POW(GET_WARP_DISTANCE_ALLOWED_FOR_CHECKPOINT(vCurrentCP), 2.0))
	IF fDist > POW(GET_WARP_DISTANCE_ALLOWED_FOR_CHECKPOINT(vCurrentCP), 2.0)
		PRINTLN("[JS] IS_CHECKPOINT_TOO_FAR_FOR_WARP - Checkpoints are too far apart for warp!")
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_WARP_TOO_FAR(INT iCP, BOOL bSecondary)
	
	INT iLastCP = iCP-1
	INT iNextCP = iCP+1
	IF iNextCP = g_FMMC_STRUCT.iNumberOfCheckPoints
		iNextCP = 0
	ENDIF
	
	IF !bSecondary
		IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitset, ciCHECKPOINT_WARP)
			IF IS_CHECKPOINT_TOO_FAR_FOR_WARP(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPoint, iNextCP, FALSE)
			OR IS_CHECKPOINT_TOO_FAR_FOR_WARP(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPoint, iNextCP, TRUE)
				PRINTLN("[WARP_TOO_FAR][1] The primary OR secondary checkpoint ahead of this warp here is too far away. Failure A iCP - ", iCP, " iNextCP - ", iNextCP)
				RETURN TRUE
			ELSE
				PRINTLN("[WARP_TOO_FAR][1] The checkpoint (primary and secondary) ahead of this one isn't too far. Checkpoint " ,iCP, " is fine")
			ENDIF
		ENDIF
		
		IF iLastCP >= 0
		AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP)
			IF IS_CHECKPOINT_TOO_FAR_FOR_WARP(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPoint, iLastCP, FALSE)
				PRINTLN("[WARP_TOO_FAR][2] The primary warp before this is too far away! Failure B iCP - ", iCP, " iLastCP - ", iLastCP)
				RETURN TRUE
			ELSE
				PRINTLN("[WARP_TOO_FAR][2] The primary warp before this isn't too far away. Checkpoint " , iCP, " is fine checking with checkpoint ", iLastCP)
			ENDIF
		ENDIF
		
		IF iLastCP >= 0
		AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
		AND IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPointSecondary)
			IF IS_CHECKPOINT_TOO_FAR_FOR_WARP(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPoint, iLastCP, TRUE)
				PRINTLN("[WARP_TOO_FAR][3] The secondary warp before this checkpoint was too far away! Failure C iCP - ", iCP, " iLastCP - ", iLastCP)
				RETURN TRUE
			ELSE
				PRINTLN("[WARP_TOO_FAR][3] The secondary warp before this checkpoint isn't too far away. Checkpoint " , iCP, " is fine checking with checkpoint ", iLastCP)
			ENDIF
		ENDIF
	ELSE
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPointSecondary)
			IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
				IF IS_CHECKPOINT_TOO_FAR_FOR_WARP(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPointSecondary, iNextCP, TRUE)
				OR (IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iNextCP].vCheckPointSecondary) AND IS_CHECKPOINT_TOO_FAR_FOR_WARP(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPointSecondary, iNextCP, FALSE))
					PRINTLN("[WARP_TOO_FAR][4] The primary or secondary checkpoint ahead of this secondary warp checkpoint is too far! Failure D iCP - ", iCP, " iNextCP - ", iNextCP)
					RETURN TRUE
				ELSE
					PRINTLN("[WARP_TOO_FAR][4] Checkpoint " , iCP, " is fine")
				ENDIF
			ENDIF
			
			IF iLastCP >= 0
			AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
				IF IS_CHECKPOINT_TOO_FAR_FOR_WARP(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].vCheckPointSecondary, iLastCP, TRUE)
					PRINTLN("[WARP_TOO_FAR] The secondary warp checkpoint before this secondary checkpoint is too far! Failure E iCP - ", iCP, " iNextCP - ", iLastCP)
					RETURN TRUE
				ELSE
					PRINTLN("[WARP_TOO_FAR][5] The secondary warp checkpoint before this secondary checkpoint isn't too far away. Checkpoint " , iCP, " is fine checking with checkpoint ", iLastCP)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL IS_THIS_WATER_CHECKPOINT_IN_INVALID_TARGET_ASSAULT_RACE(INT iCP, BOOL bSecondary)
	IF IS_TARGET_ASSAULT_RACE()
		IF IS_CHECKPOINT_WATER(iCP, bSecondary)
			IF g_FMMC_STRUCT.iAvailDLCVehicleBS[FMMC_VEHICLE_CLASS_WEAPONISED][0] != 1
				PRINTLN("IS_THIS_WATER_CHECKPOINT_IN_INVALID_TARGET_ASSAULT_RACE returning TRUE for checkpoint ", iCP)
				RETURN TRUE
			ENDIF
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_WATER_CHECKPOINT_IN_INVALID_TARGET_ASSAULT_RACE()
	INT i
	
	FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints - 1
		IF IS_THIS_WATER_CHECKPOINT_IN_INVALID_TARGET_ASSAULT_RACE(i, FALSE)
			RETURN TRUE
		ENDIF
		IF IS_THIS_WATER_CHECKPOINT_IN_INVALID_TARGET_ASSAULT_RACE(i, TRUE)
			RETURN TRUE
		ENDIF
	ENDFOR
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_INVALID_CHECKPOINT(INT iCP, BOOL bSecondary)

	IF IS_WARP_TOO_FAR(iCP, bSecondary)
	OR IS_WARP_CONSECUTIVE(iCP, bSecondary)
	OR IS_WARP_EXIT_INVALID(iCP, bSecondary)
	OR IS_WARP_EXIT_GRID(iCP,bSecondary)
	OR IS_THIS_WATER_CHECKPOINT_IN_INVALID_TARGET_ASSAULT_RACE(iCP,bSecondary)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL ARE_ANY_WARP_CHECKPOINTS_TOO_FAR_APART()
	
	INT i
	
	PRINTLN("--- Starting ARE_ANY_WARP_CHECKPOINTS_TOO_FAR_APART ---")
	FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints - 1
		IF IS_WARP_TOO_FAR(i, FALSE)
			RETURN TRUE
		ENDIF
		IF IS_WARP_TOO_FAR(i, TRUE)
			RETURN TRUE
		ENDIF
	ENDFOR
	PRINTLN("--- Ending ARE_ANY_WARP_CHECKPOINTS_TOO_FAR_APART ---")
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL ARE_THERE_ANY_CONSECUTIVE_WARPS()
	
	INT i
	
	FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints - 1
		IF IS_WARP_CONSECUTIVE(i, FALSE)
		OR IS_WARP_CONSECUTIVE(i, TRUE)
			RETURN TRUE
		ENDIF
	ENDFOR
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL ARE_THERE_ANY_WARPS_WITHOUT_RESPAWNS()
	INT iCP
	
	FOR iCP = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints - 1
		
		INT iLastCP = iCP - 1
		
		IF iLastCP > 0
			IF (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP) AND DOES_CHECKPOINT_HAVE_NO_RESPAWNS(iCP, FALSE))
			OR (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iLastCP].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY) AND DOES_CHECKPOINT_HAVE_NO_RESPAWNS(iCP, TRUE))
				PRINTLN("[WARP_EXIT_NO_RESPAWN] No respawns on warp destination!! Checkpoint: ", iCP)
				RETURN TRUE
			ELSE
				PRINTLN("[WARP_EXIT_NO_RESPAWN] Checkpoint: ", iCP, " is fine!")
			ENDIF
		ENDIF
	ENDFOR
	
	RETURN FALSE
ENDFUNC


FUNC BOOL ARE_THERE_ANY_WARP_TO_GRID()
	IF g_FMMC_STRUCT.iNumberOfCheckPoints <=  0
		RETURN FALSE
	ENDIF
	
	IF IS_WARP_EXIT_GRID(g_FMMC_STRUCT.iNumberOfCheckPoints - 1, FALSE)
	OR IS_WARP_EXIT_GRID(g_FMMC_STRUCT.iNumberOfCheckPoints - 1, TRUE)
		RETURN TRUE
	ENDIF
		
	RETURN FALSE
ENDFUNC

FUNC BOOL DO_ANY_WARPS_HAVE_INVALID_EXITS()
	
	INT i
	MODEL_NAMES mnCurVeh = DUMMY_MODEL_FOR_SCRIPT
	MODEL_NAMES mnCurVeh_Secondary = DUMMY_MODEL_FOR_SCRIPT
	
	FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints - 1
		
		IF GET_TRANSFORM_MODEL_INDEX_FROM_CHECKPOINT(i, FALSE) > -1
			mnCurVeh = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(i, FALSE)
		ENDIF
		IF GET_TRANSFORM_MODEL_INDEX_FROM_CHECKPOINT(i, TRUE) > -1
			mnCurVeh_Secondary = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(i, TRUE)
		ENDIF
		
		IF IS_WARP_EXIT_INVALID(i, FALSE, mnCurVeh)
		OR IS_WARP_EXIT_INVALID(i, TRUE, mnCurVeh_Secondary)
			RETURN TRUE
		ENDIF
	ENDFOR
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL IS_MODEL_IN_TRANSFORM_BUDEGET(MODEL_NAMES mnVeh)
	//Check if the model is already in the transform budget pool
	INT i
	FOR i = 0 TO 19
		IF mnVeh = mnTransformBudgetModels[i]
			RETURN TRUE
		ENDIF
	ENDFOR
	RETURN FALSE
ENDFUNC

PROC ADD_MODEL_TO_TRANSFORM_MODEL_BUDGET(MODEL_NAMES mnVeh)
	//Add the model to the transform budget pool
	INT i
	FOR i = 0 TO 19
		//Loop through and find a blank slot to use
		IF mnTransformBudgetModels[i] = DUMMY_MODEL_FOR_SCRIPT
			mnTransformBudgetModels[i] = mnVeh
			SET_BIT(iAddTransformModels, i)
			PRINTLN("ADD_MODEL_TO_TRANSFORM_MODEL_BUDGET - Adding to slot ",i)
			BREAKLOOP
		ENDIF
	ENDFOR
ENDPROC

PROC ADD_ALL_TRANSFORM_MODELS_TO_CREATOR_BUDGET()
	//Add all transform models to the transform budget pool
	INT i
	FOR i = ciTRANSFORM_CORONA_VEHICLE+1 TO FMMC_MAX_TRANSFORM_MODELS-1
		IF g_FMMC_STRUCT.mnTransformModel[i] != DUMMY_MODEL_FOR_SCRIPT
			ADD_MODEL_TO_TRANSFORM_MODEL_BUDGET(g_FMMC_STRUCT.mnTransformModel[i])
		ENDIF
	ENDFOR
ENDPROC

PROC CLEAR_TRANSFORM_MODEL_BUDGET()
	INT i
	FOR i = 0 TO 19
		SET_BIT(iRemoveTransformModels, i)
	ENDFOR
ENDPROC

PROC REMOVE_ALL_TRANSFORM_MODELS()
	INT i
	FOR i = ciTRANSFORM_CORONA_VEHICLE+1 TO FMMC_MAX_TRANSFORM_MODELS-1
		IF g_FMMC_STRUCT.mnTransformModel[i] != DUMMY_MODEL_FOR_SCRIPT
			g_FMMC_STRUCT.mnTransformModel[i] = DUMMY_MODEL_FOR_SCRIPT
		ENDIF
	ENDFOR
ENDPROC

/// PURPOSE:
///    This handles opening and closing the save/publish options, as well as setting sFMMCmenu.iBitMenuItemAlert which will be used to show warning icons in the menu.
PROC CHECK_FOR_END_CONDITIONS_MET(BOOL bCalledFromRaceTestFinish = FALSE)
	
	CLEAR_BIT_ALERT(sFMMCmenu)
	
	IF bCalledFromRaceTestFinish
		IF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION
			PRINTLN("CHECK_FOR_END_CONDITIONS_MET - MENU_STATE_TEST_MISSION")
			SET_BIT(g_FMMC_STRUCT.biTeamTestComplete, 0)
			sFMMCmenu.bRaceTestPrimaryCompleted = TRUE
		ELIF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY
			PRINTLN("CHECK_FOR_END_CONDITIONS_MET - MENU_STATE_TEST_MISSION_SECONDARY")
			SET_BIT(g_FMMC_STRUCT.biTeamTestComplete, 1)
			sFMMCmenu.bRaceTestSecondaryCompleted = TRUE
		ENDIF
	ENDIF
	
	IF NOT sFMMCmenu.bRaceTestPrimaryCompleted
	#IF IS_DEBUG_BUILD
	AND NOT FMMC_IS_ROCKSTAR_DEV()
	#ENDIF
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_UNTESTED)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_UNTESTED")
	ENDIF
	
	IF NOT sFMMCmenu.bRaceTestSecondaryCompleted
	AND DOES_RACE_HAVE_SECONDARY_CHECKPOINTS()
	#IF IS_DEBUG_BUILD
	AND NOT FMMC_IS_ROCKSTAR_DEV()
	#ENDIF
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_SECONDARY_UNTESTED)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_SECONDARY_UNTESTED")
	ENDIF
	
	
	IF IS_STRING_NULL_OR_EMPTY(g_FMMC_STRUCT.tl63MissionName)
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TITLE)
			PRINTLN("[ALERTBITS] ciMENU_ALERT_TITLE")
	ENDIF
	IF IS_MISSION_DESCIPTION_EMPTY()
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_DESC)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_DESC")
	ENDIF
	
	IF IS_TARGET_ASSAULT_RACE()
	AND NOT DOES_RACE_HAVE_ANY_TARGET_PROPS()
		SET_BIT(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_NO_TARGET_PROPS)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_2_NO_TARGET_PROPS")
	ELSE
		CLEAR_BIT(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_NO_TARGET_PROPS)
	ENDIF
	
	IF RACE_TOO_SHORT(CALCULATE_RACE_LENGTH())
	AND NOT FMMC_IS_ROCKSTAR_DEV()
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_CHECKPOINT)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_CHECKPOINT b")
	ENDIF
	IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartPos)
		IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
			IF IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
				SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_GRID)
				PRINTLN("[ALERTBITS] ciMENU_ALERT_NO_GRID")
				CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
			ELSE
				IF NOT GRID_IS_CLOSE_ENOUGH_TO_TRIGGER(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
					SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_GRID_DISTANCE)
					PRINTLN("[ALERTBITS] ciMENU_ALERT_GRID_DISTANCE")
					CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
				ELIF IS_SPECIAL_VEHICLE_RACE()	//Check for Water Checkpoints and Non Water Vehicles
					IF CHECK_FOR_INVALID_VEHICLES_WITH_WATER_CHECKPOINTS()
						SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NON_WATER_VEHICLE)
						PRINTLN("[ALERTBITS] ciMENU_ALERT_NON_WATER_VEHICLE")
						CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
					ENDIF
					IF CHECK_FOR_INVALID_VEHICLES_WITH_AIR_CHECKPOINTS()
						SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NON_AIR_VEHICLE)
						PRINTLN("[ALERTBITS] ciMENU_ALERT_NON_AIR_VEHICLE")
						CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
					ENDIF
				ELIF IS_TRANSFORM_RACE()
					IF NOT FMMC_IS_ROCKSTAR_DEV()
						IF ARE_ANY_WARP_CHECKPOINTS_TOO_FAR_APART()
							SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_WARPS_TOO_FAR_AWAY)
							PRINTLN("[ALERTBITS] ciMENU_ALERT_WARPS_TOO_FAR_AWAY")
							CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
						ELIF DO_ANY_WARPS_HAVE_INVALID_EXITS()
							IF NOT IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
								SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXITS)
								PRINTLN("[ALERTBITS] ciMENU_ALERT_INVALID_WARP_EXITS")
							ELSE
								PRINTLN("[ALERTBITS] ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE")
							ENDIF
							
							CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
						ENDIF
						IF ARE_THERE_ANY_WARPS_WITHOUT_RESPAWNS()
							SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXIT_NO_RESPAWN)
							PRINTLN("[ALERTBITS] ARE_THERE_ANY_WARPS_WITHOUT_RESPAWNS")
							CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
						ENDIF
					ENDIF
					IF ARE_THERE_ANY_CONSECUTIVE_WARPS()
						SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_WARPS_CONSECUTIVE)
						PRINTLN("[ALERTBITS] ciMENU_ALERT_WARPS_CONSECUTIVE")
						CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
					ENDIF
					IF ARE_THERE_ANY_WARP_TO_GRID()
						SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXIT_GRID)
						PRINTLN("[ALERTBITS] ARE_THERE_ANY_WARP_TO_GRID")
						CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
					ENDIF
				ELIF IS_TARGET_ASSAULT_RACE()
					IF IS_WATER_CHECKPOINT_IN_INVALID_TARGET_ASSAULT_RACE()
						SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NON_WATER_VEHICLE)
						PRINTLN("[ALERTBITS] ciMENU_ALERT_NON_WATER_VEHICLE due to IS_WATER_CHECKPOINT_IN_INVALID_TARGET_ASSAULT_RACE")
						CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
					ENDIF
				ENDIF
			
			ENDIF
		ENDIF
	ENDIF
	
	IF g_FMMC_STRUCT.iNumberOfCheckPoints < 2
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_CHECKPOINT)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_CHECKPOINT a")
	ENDIF
	
	IF IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartPos)
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TRIGGER)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_TRIGGER")
	ENDIF
	IF IS_VECTOR_ZERO(g_FMMC_STRUCT.vCameraPanPos)
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_INTROCAM)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_INTROCAM")
	ENDIF
	
	IF NOT IS_BIT_SET(g_FMMC_STRUCT.iPhoto, FMMC_PHOTO_TAKEN)
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_PHOTO)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_PHOTO")
	ENDIF
	
	IF IS_BIT_SET(g_FMMC_STRUCT.iPhoto, FMMC_PHOTO_TAKEN)
	AND g_FMMC_STRUCT.iPhotoPath != UGC_PATH_PHOTO_NG
	AND !bNextGenPhotoTaken 
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_LAST_GEN_PHOTO)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_LAST_GEN_PHOTO")
	ENDIF
	
	IF NOT SCRIPT_IS_CLOUD_AVAILABLE()
		IF bCreatorLimitedCloudDown = FALSE
			sCurrentVarsStruct.iEntityCreationStatus = STAGE_CLOUD_FAILURE
		ENDIF
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_NO_CLOUD")
		CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_NAME)
		CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_DESCRIPTION)
		CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_TAGS)
	ELSE
		IF bCreatorLimitedCloudDown = TRUE
			sCurrentVarsStruct.iEntityCreationStatus = STAGE_CLOUD_FAILURE
		ENDIF
		CLEAR_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
		SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_NAME)
		SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_DESCRIPTION)
		SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_TAGS)	
	ENDIF
	
	IF HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator)
		IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_GRID)
		OR IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_GRID_DISTANCE)
		OR g_FMMC_STRUCT.iNumberOfCheckPoints < 2
		OR IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
		OR IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_NON_WATER_VEHICLE)
		OR IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert2, ciMENU_ALERT_2_WARP_EXIT_UNSUITABLE)
		OR IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_NON_AIR_VEHICLE)
		OR IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_WARPS_CONSECUTIVE)
		OR IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_WARPS_TOO_FAR_AWAY)
		OR IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXITS)
		OR IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXIT_GRID)
		OR IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert, ciMENU_ALERT_INVALID_WARP_EXIT_NO_RESPAWN) 
		OR IS_BIT_SET(sFMMCMenu.iBitMenuItemAlert2, ciMENU_ALERT_2_NO_TARGET_PROPS)
			CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
		ELSE
			SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
		ENDIF
	ENDIF
	
	//3856317
	IF NOT DOES_RACE_HAVE_A_DEFAULT_VEHICLE_SECTION()
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_DEFAULT_VEHICLE_SECTION)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_NO_DEFAULT_VEHICLE_SECTION")
		CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
	ELSE
		CLEAR_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_DEFAULT_VEHICLE_SECTION)
	ENDIF
	
	IF NETWORK_PLAYER_IS_CHEATER()
		SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_CHEATER)
		PRINTLN("[ALERTBITS] ciMENU_ALERT_CHEATER")
	ENDIF
	
	IF SCRIPT_IS_CLOUD_AVAILABLE()
		IF NOT CAN_I_PUBLISH_WITH_CURRENT_PRIVILEGES()
			SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_BLOCKED)
			PRINTLN("[ALERTBITS] ciMENU_ALERT_BLOCKED set")
		ENDIF
	ENDIF
	
	IF IS_OPEN_WHEEL_RACE()
		IF g_FMMC_STRUCT_ENTITIES.iNumberOfZones < 1
		AND NOT FMMC_IS_ROCKSTAR_DEV()
			SET_BIT(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_NOT_ENOUGH_ZONES)
		ELSE
			CLEAR_BIT(sFMMCmenu.iBitMenuItemAlert2, ciMENU_ALERT_2_NOT_ENOUGH_ZONES)
		ENDIF
	ENDIF
	
	IF HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator)
	AND NOT IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
		IF g_FMMC_STRUCT.bMissionIsPublished
			CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_SAVE)
		ELSE
			IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TITLE)
			OR IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_CLOUD)
				CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_SAVE)
			ELSE
				SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_SAVE)
			ENDIF
		ENDIF
		
		#if IS_DEBUG_BUILD
			IF bRaceRespawnFail
				SET_BIT(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_NO_RESPAWNS)
				PRINTLN("[ALERTBITS] ciMENU_ALERT_NO_RESPAWNS debug")
			ENDIF
		#ENDIF
		
		IF NOT IS_BIT_SET_ALERT(sFMMCmenu)
			SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_PUBLISH)
			SET_BIT(g_FMMC_STRUCT.iOptionsMenuBitSet, ciCanBePublished)
		ELSE
			CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_PUBLISH)
			CLEAR_BIT(g_FMMC_STRUCT.iOptionsMenuBitSet, ciCanBePublished)
		ENDIF
	ELSE
		CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_SAVE)
		CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_PUBLISH)
	ENDIF
	
	IF NOT IS_BIT_SET_ALERT(sFMMCmenu)
		CLEAR_BIT(g_FMMC_STRUCT.iMissionTypeBitSet, ciMISSION_OPTION_BS_MISSION_IS_NOT_PLAYABLE)
		PRINTLN("[ALERTBITS] Content IS PLAYABLE - Clearing ciMISSION_OPTION_BS_MISSION_IS_NOT_PLAYABLE")
	ELSE
		SET_BIT(g_FMMC_STRUCT.iMissionTypeBitSet, ciMISSION_OPTION_BS_MISSION_IS_NOT_PLAYABLE)
		PRINTLN("[ALERTBITS] Not playable - Setting ciMISSION_OPTION_BS_MISSION_IS_NOT_PLAYABLE")
		PRINTLN("[ALERTBITS] sFMMCmenu.iBitMenuItemAlert = ", sFMMCmenu.iBitMenuItemAlert)
	ENDIF
	
ENDPROC

PROC POPULATE_VEHICLE_MODEL_CHECKPOINTS_FOR_CREATOR()
	MODEL_NAMES mnRaceCarTemp, mnRaceCarTempSec
	INT iCurrentTransform
	INT iLoop
	
	mnRaceCarTemp = GET_DEFAULT_VEHICLE_MODEL(sFMMCmenu)
	mnRaceCarTempSec = GET_DEFAULT_VEHICLE_MODEL(sFMMCmenu)
	
	FOR iLoop = 0 TO GET_FMMC_MAX_NUM_CHECKPOINTS()-1		
		
		// Primary
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iLoop].vCheckPoint)
			iCurrentTransform = g_FMMC_STRUCT.sPlacedCheckpoint[iLoop].iCheckpointTransformIndex
			IF iCurrentTransform > -1
				IF iCurrentTransform > 0
				AND g_FMMC_STRUCT.mnTransformModel[iCurrentTransform] != DUMMY_MODEL_FOR_SCRIPT
					IF IS_ON_FOOT_TRANSFORM_MODEL(g_FMMC_STRUCT.mnTransformModel[iCurrentTransform])
						mnRaceCarTemp = FIXTER
					ELSE
						mnRaceCarTemp = g_FMMC_STRUCT.mnTransformModel[iCurrentTransform]
					ENDIF
				ELIF iCurrentTransform = 0
				AND iLoop > 0
					// Lobby Vehicle. We'll make an assumption it's a car.
					mnRaceCarTemp = EMPEROR
				ENDIF
			ENDIF
			sCheckpointStruct.mnDrivingNew[iLoop] = mnRaceCarTemp
			PRINTLN("[LM-MM][POPULATE_VEHICLE_MODEL_CHECKPOINTS_FOR_CREATOR] - (Primary) Assigning mnRaceCar: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar), " on iCheckpoint: ", iLoop)
		ENDIF
				
		// Secondary		
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iLoop].vCheckPointSecondary)			
			iCurrentTransform = g_FMMC_STRUCT.sPlacedCheckpoint[iLoop].iCheckpointTransformIndexSecondary			
			IF iCurrentTransform > -1
				IF iCurrentTransform > 0
				AND g_FMMC_STRUCT.mnTransformModel[iCurrentTransform] != DUMMY_MODEL_FOR_SCRIPT
					IF IS_ON_FOOT_TRANSFORM_MODEL(g_FMMC_STRUCT.mnTransformModel[iCurrentTransform])
						mnRaceCarTempSec = FIXTER
					ELSE
						mnRaceCarTempSec = g_FMMC_STRUCT.mnTransformModel[iCurrentTransform]
					ENDIF
				ELIF iCurrentTransform = 0
				AND iLoop > 0
					// Lobby Vehicle. We'll make an assumption it's a car.
					mnRaceCarTempSec = EMPEROR
				ENDIF
			ENDIF
			sCheckpointStruct.mnDrivingNewSec[iLoop] = mnRaceCarTempSec
			PRINTLN("[LM-MM][POPULATE_VEHICLE_MODEL_CHECKPOINTS_FOR_CREATOR] - (Secondary) Assigning mnRaceCar: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar), " on iCheckpoint: ", iLoop)
		ENDIF		
	ENDFOR
ENDPROC
//// PURPOSE:
 ///    The fade and Warning Screen when the player is trying to use Delete All. Checks for a button release before continuing.
PROC DO_CONFIRMATION_MENU_RACE()
	
	IF NOT IS_SCREEN_FADING_OUT()
		IF NOT IS_SCREEN_FADED_OUT()
			DO_SCREEN_FADE_OUT(500)	
			ButtonPressed = true
		ELIF ButtonPressed = FALSE
			IF DISPLAY_DELETE_ALL_WARNING_SCREEN(sCurrentVarsStruct.iEntityCreationStatus)
			
				IF IS_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL) OR IS_MENU_CURSOR_CANCEL_PRESSED()
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP		
					sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT	
					sCurrentVarsStruct.iSubOptionStatus = FMMC_SUB_DEFAULT
					SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
					DO_SCREEN_FADE_IN(500)	
					sCurrentVarsStruct.bSwitching = FALSE
					sCurrentVarsStruct.stiScreenCentreLOS = NULL
				ENDIF
				
				IF IS_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
				
					SWITCH sCurrentVarsStruct.iEntityCreationStatus
					
						CASE STAGE_DELETE_ALL
							
							IF CONTENT_IS_USING_ARENA()
								g_bFMMC_NeedToEnterArena = TRUE							
							ENDIF
							
							DELETE_STARTING_GRID_VEHICLES()
							FMMC_RESET_EVERY_THING(sPedStruct, sVehStruct, sWepStruct, sObjStruct, sPropStruct, sDynoPropStruct, sCurrentVarsStruct, sLocStruct, sTeamSpawnStruct, sFMMCmenu.iBitActive)
							FMMC_REMOVE_ALL_CHECKPOINTS(sCheckpointStruct)
							FMMC_REMOVE_ALL_FIXTURE_REMOVALS()
							g_FMMC_STRUCT.iTriathlonTransition1 = -1
							g_FMMC_STRUCT.iTriathlonTransition2 = -1
							
							IF sStartEndBlips.ciStartType != NULL
								DELETE_CHECKPOINT(sStartEndBlips.ciStartType)
								sStartEndBlips.ciStartType = NULL
							ENDIF
							
							IF DOES_BLIP_EXIST(sStartEndBlips.biStart)
								REMOVE_BLIP(sStartEndBlips.biStart)
							ENDIF
							
							CLEAR_ALL_MAIN_MENU_BITS(sFMMCmenu)
							SET_LONG_BIT(sFMMCMenu.iBitActive, TRIG_MENU_ITEM_RACE)
							SET_LONG_BIT(sFMMCMenu.iBitActive, MAP_MENU_ITEM_RACE)
							SET_LONG_BIT(sFMMCMenu.iBitActive, FIN_MENU_ITEM_RACE)
							SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_NO_PLAYERS)
							IF IS_GROUND_RACE_CREATOR()
								SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_GRID_TYPE)
							ENDIF
							RESET_INVISIBLE_OBJECT_POSITIONS(sInvisibleObjects)
							
							REMOVE_ALL_TRANSFORM_MODELS()
							
							INIT_CREATOR_BUDGET()
							SET_ACTIVE_MENU(sFMMCMenu, eFmmc_TOP_MENU)
							IF NOT IS_AIR_RACE_CREATOR()	
								SET_BIT(iLocalBitSet, biCheckpointRespawnHeightTestNeeded)
							ENDIF
							
							IF CONTENT_IS_USING_ARENA()
								SET_MENU_BITS_TRIGGER_PLACED()
							ENDIF
						BREAK
						
						CASE STAGE_DELETE_PROPS
							SET_BIT(iLocalBitSet, biDeleteAllProps)
						BREAK
						
						CASE STAGE_DELETE_DYNOPROPS
							FMMC_REMOVE_ALL_DYNOPROPS(sDynoPropStruct, TRUE, sObjStruct)
						BREAK
						
						CASE STAGE_DELETE_UNITS
							FMMC_REMOVE_ALL_UNITS(sUnitStruct, TRUE)
						BREAK
						
						CASE STAGE_DELETE_CHECKPOINTS
							DELETE_STARTING_GRID_VEHICLES()
							FMMC_REMOVE_ALL_CHECKPOINTS(sCheckpointStruct)
							
							g_FMMC_STRUCT.iTriathlonTransition1 = -1
							g_FMMC_STRUCT.iTriathlonTransition2 = -1
							
							CLEAR_ALL_MAIN_MENU_BITS(sFMMCmenu)
							SET_LONG_BIT(sFMMCMenu.iBitActive, TRIG_MENU_ITEM_RACE)
							SET_LONG_BIT(sFMMCMenu.iBitActive, MAP_MENU_ITEM_RACE)
							SET_LONG_BIT(sFMMCMenu.iBitActive, FIN_MENU_ITEM_RACE)
							SET_MENU_BITS_TRIGGER_PLACED()
							SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_NO_PLAYERS)
							IF IS_GROUND_RACE_CREATOR()
								SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_GRID_TYPE)
							ENDIF
							IF g_sMPTunables.bRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_ENABLE
								POPULATE_VEHICLE_MODEL_CHECKPOINTS_FOR_CREATOR()
							ENDIF
						BREAK
						
						CASE STAGE_DELETE_ON_FOOT_JUMPS
							FMMC_REMOVE_ALL_PEDS(sPedStruct)
						BREAK
						
						CASE STAGE_DELETE_WEAPONS
							FMMC_REMOVE_ALL_WEAPONS(sWepStruct)
							RESET_INVISIBLE_OBJECT_POSITIONS(sInvisibleObjects)
						BREAK
						
						CASE STAGE_DELETE_STUNT_JUMPS
							FMMC_REMOVE_ALL_STUNT_JUMPS()
						BREAK
						
						CASE STAGE_DELETE_REMOVED_FIXTURES
							FMMC_REMOVE_ALL_FIXTURE_REMOVALS()
						BREAK
						
						CASE STAGE_DELETE_ZONES
							FMMC_REMOVE_ALL_ZONES()
						BREAK
						
					ENDSWITCH
					
					sCurrentVarsStruct.creationStats.bMadeAChange = TRUE
					
					PRINTLN("[JJT] Made a change. Resetting bRaceTestPrimaryCompleted & bRaceTestSecondaryCompleted (19)")
					RESET_RACE_TEST(sFMMCmenu)
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
					sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
					sCurrentVarsStruct.iSubOptionStatus = FMMC_SUB_DEFAULT
					CHECK_FOR_END_CONDITIONS_MET()
					REFRESH_MENU(sFMMCMenu)
					
					IF NOT IS_BIT_SET(iLocalBitSet, biDeleteAllProps)
						SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
						sCurrentVarsStruct.bSwitching = FALSE
						sCurrentVarsStruct.stiScreenCentreLOS = NULL
						DO_SCREEN_FADE_IN(500)
					ENDIF
					
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	IF ButtonPressed
		IF NOT IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
			ButtonPressed = FALSE
		ENDIF
	ENDIF
	
ENDPROC

//// PURPOSE:
 ///    The fade and Warning Screen when the player is trying to quit. Checks for a button release before continuing.
FUNC BOOL DO_END_MENU()
	
	IF NOT IS_SCREEN_FADING_OUT()
		IF NOT IS_SCREEN_FADED_OUT()
			IF NOT IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL)
			AND NOT IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)	
				DO_SCREEN_FADE_OUT(500)
				SET_CREATOR_AUDIO(FALSE, TRUE)
			ENDIF			
		ELSE
			BOOL bOnTutorial
			IF NOT HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator)
				bOnTutorial =TRUE
			ENDIF
			DRAW_END_MENU(bOnTutorial)
			IF IS_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL)
				sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP		
				sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT		
				sCurrentVarsStruct.iSubOptionStatus = FMMC_SUB_DEFAULT
				SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
				sCurrentVarsStruct.bSwitching = FALSE
				sCurrentVarsStruct.stiScreenCentreLOS = NULL
				DO_SCREEN_FADE_IN(500)
				SET_CREATOR_AUDIO(TRUE, TRUE)
			ENDIF
			
			IF IS_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
				#IF IS_DEBUG_BUILD
					IF bOnFootRace = TRUE
						IF IS_RACE_P2P()
							PRINTSTRING("g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_ON_FOOT_P2P")PRINTNL()
							SET_RACE_TYPE(FMMC_RACE_TYPE_ON_FOOT_P2P)
						ELSE
							PRINTSTRING("g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_ON_FOOT")PRINTNL()
							SET_RACE_TYPE(FMMC_RACE_TYPE_ON_FOOT)
						ENDIF
						g_FMMC_STRUCT.iRaceMode = 1
					ELSE
						PRINTSTRING("BOOL IS NOT SET FOR ONFOOT")PRINTNL()
					ENDIF
					IF bMakeJetRace = TRUE
						CLEAR_BIT(g_FMMC_STRUCT.iRaceClassBitSet,FMMC_VEHICLE_CLASS_HELI)
						SET_BIT(g_FMMC_STRUCT.iOptionsMenuBitSet, ciFORCE_VEHICLE_TYPE)
						g_FMMC_STRUCT.iRaceMode = ciRACE_SUB_TYPE_GTA
						g_FMMC_STRUCT.iVehicleModel = 99
					ENDIF
				#ENDIF
				
				//Check for cycle / bike race only
				IF IS_GROUND_RACE_CREATOR()
				AND NOT IS_STUNT_RACE()
					IF IS_THIS_A_BIKE_ONLY()
					OR IS_THIS_A_CYCLE_ONLY()
						IF IS_RACE_P2P()
							PRINTSTRING("g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BIKE_AND_CYCLE_P2P")PRINTNL()
							SET_RACE_TYPE(FMMC_RACE_TYPE_BIKE_AND_CYCLE_P2P)
						ELSE
							PRINTSTRING("g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BIKE_AND_CYCLE")PRINTNL()
							SET_RACE_TYPE(FMMC_RACE_TYPE_BIKE_AND_CYCLE)
						ENDIF
					ENDIF
				ENDIF
				
				RETURN TRUE
			ENDIF
			
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////           STARTING GRID CREATION		        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

/// PURPOSE:
///    Finds out if a vehicle is a boat or sub.
/// PARAMS:
///    entityId - Entity to check
/// RETURNS:
///    True if it is a boat or sub.
FUNC BOOL IS_ENTITY_A_BOAT_OR_SUBMARINE(ENTITY_INDEX entityId)
	
	MODEL_NAMES eModel = GET_ENTITY_MODEL(entityId)
	
	IF IS_THIS_MODEL_A_BOAT(eModel)
		RETURN TRUE
	ENDIF
	
	IF eModel = SUBMERSIBLE
	OR eModel = SUBMERSIBLE2
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

/// PURPOSE:
///    Stores a model into the mnRaceCars[] array. Each model is from an available vehicle in teh class. They will be used to create the starting grid.
///    iNumberOfLoadedVehicleModels shows the number of different models in the array. So if only one vehicle is available, iNumberOfLoadedVehicleModels = 1.
/// PARAMS:
///    iClass - The Default Vehicle Class
/// RETURNS:
///    True when it has filled the array
FUNC BOOL POPULATE_THE_VEHICLE_MODELS_FOR_STARTING_GRID(INT iClass)
	
	INT i, iCurrentTransform
	iNumberOfLoadedVehicleModels = 0
	
	IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
	AND (sFMMCMenu.iSelectedEntity = 0 OR IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckpoint))
		iCurrentTransform = sFMMCmenu.iCurrentCheckpointTransform
	ELSE
		iCurrentTransform = g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointTransformIndex
	ENDIF
		
	IF iCurrentTransform > -1
		IF iCurrentTransform > 0
		AND g_FMMC_STRUCT.mnTransformModel[iCurrentTransform] != DUMMY_MODEL_FOR_SCRIPT
			IF IS_ON_FOOT_TRANSFORM_MODEL(g_FMMC_STRUCT.mnTransformModel[iCurrentTransform])
				mnRaceCars[iNumberOfLoadedVehicleModels] = FIXTER
			ELSE
				mnRaceCars[iNumberOfLoadedVehicleModels] = g_FMMC_STRUCT.mnTransformModel[iCurrentTransform]
			ENDIF
			iNumberOfLoadedVehicleModels++
		ELSE
			FOR i = 0 TO GET_SELECTION_MAX_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, iClass)-1
				IF NOT IS_BIT_SET(g_FMMC_STRUCT.iAvailableVehicleBitSet[iClass], i)
					IF iNumberOfLoadedVehicleModels < 5
						IF mnRaceCars[iNumberOfLoadedVehicleModels] != DUMMY_MODEL_FOR_SCRIPT
							SET_MODEL_AS_NO_LONGER_NEEDED(mnRaceCars[iNumberOfLoadedVehicleModels])
						ENDIF
						mnRaceCars[iNumberOfLoadedVehicleModels] = GET_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(iClass, i)
						iNumberOfLoadedVehicleModels++
					ENDIF
				ENDIF
			ENDFOR
		ENDIF
	ELSE
		FOR i = 0 TO GET_SELECTION_MAX_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, iClass)-1
			IF NOT IS_BIT_SET(g_FMMC_STRUCT.iAvailableVehicleBitSet[iClass], i)
				IF iNumberOfLoadedVehicleModels < 5
					IF mnRaceCars[iNumberOfLoadedVehicleModels] != DUMMY_MODEL_FOR_SCRIPT
						SET_MODEL_AS_NO_LONGER_NEEDED(mnRaceCars[iNumberOfLoadedVehicleModels])
					ENDIF
					mnRaceCars[iNumberOfLoadedVehicleModels] = GET_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(iClass, i)
					iNumberOfLoadedVehicleModels++
					PRINTLN("LHPOPx - Default MODEL")
				ENDIF
			ENDIF
		ENDFOR
	ENDIF
	
	IF iNumberOfLoadedVehicleModels = 0
		mnRaceCars[iNumberOfLoadedVehicleModels] = mnRaceCar
		iNumberOfLoadedVehicleModels++
	ENDIF
	
	RETURN TRUE
	
ENDFUNC

/// PURPOSE:
///    Requests the models that have been stored in the mnRaceCars[] array, which will be used to populate the race grid.
/// RETURNS:
///    TRUE whn they are loaded.
FUNC BOOL REQUEST_ALL_THE_VEHICLE_MODELS_IN_THE_CLASS()
	INT i
	FOR i = 0 TO iNumberOfLoadedVehicleModels - 1 
		REQUEST_MODEL(mnRaceCars[i])
	ENDFOR
	
	FOR i = 0 TO iNumberOfLoadedVehicleModels - 1 
		IF NOT HAS_MODEL_LOADED(mnRaceCars[i])
			PRINTLN("Not loaded mnRaceCars[", i, "]")
			RETURN FALSE
		ENDIF
	ENDFOR
	
	RETURN TRUE
ENDFUNC

FUNC BOOL DOES_VEHICLE_NEED_LIVERY_IN_TEST(MODEL_NAMES mn)
	SWITCH mn
		CASE	RALLYTRUCK					RETURN TRUE
	ENDSWITCH
	RETURN FALSE
ENDFUNC

/// PURPOSE:
///    Used to turn the collision on or offfor the starting grid vehicles. They should have collision when placed.
/// PARAMS:
///    bOnOff - Should they have collision?
PROC SET_VEHICLES_COLLISION(BOOL bOnOff)

	INT i
	FOR i = 0 To g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1
		IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
			SET_ENTITY_COLLISION(sVehStruct.viRaceCar[i], bOnOff)
		ENDIF
	ENDFOR		
	
ENDPROC

FUNC BOOL SHOULD_BOAT_USE_LAND_VEHICLE_GRID_DIMENSIONS(MODEL_NAMES mnVeh)
	
	SWITCH mnVeh
		CASE BLAZER5
			RETURN TRUE
		BREAK
	ENDSWITCH
	
	RETURN FALSE
	
ENDFUNC

/// PURPOSE:
///  Sets the grid dimensions depending on what kind of race it is.
PROC GET_RACE_CAR_DIMENSIONS(BOOL bStartingGrid = FALSE)
	PRINTLN("START - g_FMMC_STRUCT.fLR_GridSpacing = ", g_FMMC_STRUCT.fLR_GridSpacing, " g_FMMC_STRUCT.fUD_GridSpacing = ", g_FMMC_STRUCT.fUD_GridSpacing)
	BOOL bWaterCheck
	MODEL_NAMES mnVeh = mnRaceCar
	IF bStartingGrid
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
		AND (sFMMCMenu.iSelectedEntity = 0 OR IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckpoint))
			IF sFMMCmenu.iCurrentCheckpointTransform > 0
				PRINTLN("GET_RACE_CAR_DIMENSIONS - Getting model from current transform selection, sFMMCmenu.iCurrentCheckpointTransform: ", sFMMCmenu.iCurrentCheckpointTransform)
				mnVeh = GET_TRANSFORM_MODEL_FROM_INDEX(sFMMCmenu.iCurrentCheckpointTransform)
			ELIF sFMMCmenu.iCurrentCheckpointTransform <= 0
				PRINTLN("GET_RACE_CAR_DIMENSIONS - Getting default race vehicle")
				mnVeh = mnRaceCars[0]
			ENDIF
		ELSE
			IF g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointTransformIndex > 0
				PRINTLN("GET_RACE_CAR_DIMENSIONS - Getting model from checkpoint transform index")
				mnVeh = GET_TRANSFORM_MODEL_FROM_INDEX(g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointTransformIndex)
			ENDIF
		ENDIF
	ENDIF
	
	IF (IS_BOAT_RACE_CREATOR()
	OR IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu)
	OR IS_BOAT_TRANSFORM(sFMMCMenu)
	OR IS_CURRENT_VEHICLE_BOAT(mnVeh))
	AND NOT SHOULD_BOAT_USE_LAND_VEHICLE_GRID_DIMENSIONS(mnVeh)
		PRINTLN("GET_RACE_CAR_DIMENSIONS - Boat")
		bWaterCheck = TRUE
		IF mnVeh != TUG
			SET_GRID_LR_SPACE(9)
			SET_GRID_UD_SPACE(13)
		ELSE
			PRINTLN("GET_RACE_CAR_DIMENSIONS - Tug Boat")
			SET_GRID_LR_SPACE(18)
			SET_GRID_UD_SPACE(20)
		ENDIF
	ELIF IS_AIR_RACE_CREATOR()
		PRINTLN("GET_RACE_CAR_DIMENSIONS AIR RACE = ", g_FMMC_STRUCT.iRaceType)
		SET_GRID_LR_SPACE(28)
		SET_GRID_UD_SPACE(32)
	ELIF IS_PLANE_TRANSFORM(sFMMCMenu)
	OR IS_CURRENT_VEHICLE_PLANE(mnVeh)
		PRINTLN("GET_RACE_CAR_DIMENSIONS - Plane")
		SET_GRID_LR_SPACE(22)
		SET_GRID_UD_SPACE(21)
	ELIF IS_CURRENT_CHECKPOINT_AIR_STYLE(sFMMCMenu)
		PRINTLN("GET_RACE_CAR_DIMENSIONS - Air checkpoint")
		SET_GRID_LR_SPACE(9)
		SET_GRID_UD_SPACE(13)
	ELIF IS_THIS_RC_CAR_RACE()
		SET_GRID_LR_SPACE(1.5)
		SET_GRID_UD_SPACE(3)
	ELSE
		PRINTLN("GET_RACE_CAR_DIMENSIONS g_FMMC_STRUCT.iGridType = ", g_FMMC_STRUCT.iGridType)
		
		IF g_FMMC_STRUCT.bStuntGrid
			IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
			OR sFMMCMenu.iSelectedEntity = 0
			OR IS_OPEN_WHEEL_RACE()
			OR bStartingGrid
				SET_GRID_LR_SPACE(6.6)
				SET_GRID_UD_SPACE(5.9)
			ENDIF
		ELSE
			IF g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_SMALL
				SET_GRID_LR_SPACE(2.2)
				SET_GRID_UD_SPACE(4.5)
			ELIF g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_MEDIUM
				SET_GRID_LR_SPACE(4.5)
				SET_GRID_UD_SPACE(8.05)
			ELIF g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_LARGE
				SET_GRID_LR_SPACE(6.5)
				SET_GRID_UD_SPACE(12)
			ENDIF
		ENDIF
	ENDIF
	
	// Increase the size from the standard if the vehicles are too long or wide
	VECTOR vMaxS, vMinS
	FLOAT fWidth, fLength
	IF IS_MODEL_VALID(mnVeh)
		REQUEST_MODEL(mnVeh)
		IF HAS_MODEL_LOADED(mnVeh)
			GET_MODEL_DIMENSIONS(mnVeh, vMinS, vMaxS)
			PRINTLN("GET_RACE_CAR_DIMENSIONS - Using ", GET_MODEL_NAME_FOR_DEBUG(mnVeh), " model for custom grid scale")
			fWidth = vMaxS.x - vMinS.x
			fLength = vMaxS.y - vMinS.y
			PRINTLN("GET_RACE_CAR_DIMENSIONS - fWidth: ", fWidth, " fLength: ", fLength)
			IF g_FMMC_STRUCT.fLR_GridSpacing < fWidth+2
			AND fWidth > 1.75
				SET_GRID_LR_SPACE(fWidth+2)
				PRINTLN("GET_RACE_CAR_DIMENSIONS - Altered by model g_FMMC_STRUCT.fLR_GridSpacing: ", g_FMMC_STRUCT.fLR_GridSpacing)	
			ENDIF
			IF g_FMMC_STRUCT.fUD_GridSpacing < fLength
				SET_GRID_UD_SPACE(fLength)
				PRINTLN("GET_RACE_CAR_DIMENSIONS - Altered by model g_FMMC_STRUCT.fUD_GridSpacing: ", g_FMMC_STRUCT.fUD_GridSpacing)	
			ENDIF
		ENDIF
	ENDIF
	
	IF mnVeh = THRUSTER
	AND NOT bWaterCheck
		PRINTLN("GET_RACE_CAR_DIMENSIONS - Thruster Grid")
		g_FMMC_STRUCT.fLR_GridSpacing -= 12.0
		g_FMMC_STRUCT.fUD_GridSpacing -= 12.0
	ENDIF
	
	CAP_ITEM_FLOAT(g_FMMC_STRUCT.fGridWidth,  -1, g_FMMC_STRUCT.fLR_GridSpacing)
	CAP_ITEM_FLOAT(g_FMMC_STRUCT.fGridLength, -1, g_FMMC_STRUCT.fUD_GridSpacing)
	
	PRINTLN("GET_RACE_CAR_DIMENSIONS END - g_FMMC_STRUCT.fLR_GridSpacing = ", g_FMMC_STRUCT.fLR_GridSpacing, " g_FMMC_STRUCT.fUD_GridSpacing = ", g_FMMC_STRUCT.fUD_GridSpacing)
ENDPROC

/// PURPOSE:
///    Sorts the grid with the new style, where there each vehicle is seperated by an empty space 
/// PARAMS:
///    vCoord - corona position or g_FMMC_STRUCT.vStartingGrid
PROC SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS(VECTOR vCoord, BOOL bStartingGrid = FALSE)
	DEBUG_PRINTCALLSTACK()
	//If we switch grid size, get new car dimentions for grid
	GET_RACE_CAR_DIMENSIONS(bStartingGrid)
	
	//Set starting grid position
	g_FMMC_STRUCT.vStartingGrid = vCoord
	
	//Total number of vehciles
	IF IS_TARGET_ASSAULT_RACE()
		g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles = CEIL((TO_FLOAT(g_FMMC_STRUCT.iNumParticipants + 2)/2))
	ELSE
		g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles = g_FMMC_STRUCT.iNumParticipants + 2
	ENDIF
	IF g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles > OPTION_RACE_MAX_NO_PLAYERS + 1
		g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles = OPTION_RACE_MAX_NO_PLAYERS + 1
	ENDIF
	
	//Get the number on each row
	INT iNumberOnEachRow = CEIL((g_FMMC_STRUCT.fGridWidth*2)/g_FMMC_STRUCT.fLR_GridSpacing)
	
	IF g_FMMC_STRUCT.bStuntGrid
	AND CAN_GRID_SIZE_BE_CHANGED(sFMMCMenu)
		iNumberOnEachRow = 2
	ENDIF
	
	//Convert the vehicles to a FLOAT
	FLOAT fNumOfVehFloat = TO_FLOAT(g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles)
	//Convert the number on each row to a FLOAT
	FLOAT fNumAsFloat = TO_FLOAT(iNumberOnEachRow)
	//Get the number of rows
	INT iNumberOfRows = CEIL(fNumOfVehFloat/fNumAsFloat)
	//Calculate the grid length
	SET_GRID_LENGTH(iNumberOfRows * g_FMMC_STRUCT.fUD_GridSpacing * 2)
	
	IF g_FMMC_STRUCT.fGridWidth > (g_FMMC_STRUCT.fLR_GridSpacing *0.5*g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles)
		SET_GRID_WIDTH(g_FMMC_STRUCT.fLR_GridSpacing *0.5*g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles)
	ENDIF
	
	INT iColoums = FLOOR((g_FMMC_STRUCT.fGridWidth*2)/g_FMMC_STRUCT.fLR_GridSpacing)
	PRINTLN("SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS - 1 iColumns: ", iColoums)
	IF g_FMMC_STRUCT.bStuntGrid
	AND CAN_GRID_SIZE_BE_CHANGED(sFMMCMenu)
		PRINTLN("SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS - 2 iColumns: ", iColoums)
		iColoums = 2
	ENDIF
	
	//cap the min
	IF iColoums = 0
		PRINTLN("SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS - 3 iColumns: ", iColoums)
		iColoums = 1
	ENDIF
	
	INT iVehilesAdded, iTempRows
	WHILE iVehilesAdded < g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles
		IF iTempRows = 0
		OR iTempRows%2 = 0
			iVehilesAdded += CEIL(TO_FLOAT(iColoums)/2)
		ELSE
			iVehilesAdded += FLOOR(TO_FLOAT(iColoums)/2)
		ENDIF
		iTempRows++
		PRINTLN("[WHILE] SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS - iTempRows: ", iTempRows)
	ENDWHILE
	
	g_FMMC_STRUCT.iNumberOfRows = iColoums
	PRINTLN("SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS - g_FMMC_STRUCT.iNumberOfRows: ", g_FMMC_STRUCT.iNumberOfRows)

	g_FMMC_STRUCT.iNumberOfLanes = iTempRows// +1
	PRINTLN("SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS - g_FMMC_STRUCT.iNumberOfLanes: ", g_FMMC_STRUCT.iNumberOfLanes)
	IF g_FMMC_STRUCT.iNumberOfLanes = 0
		PRINTLN("SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS - Forcing g_FMMC_STRUCT.iNumberOfLanes to 1. g_FMMC_STRUCT.iNumberOfLanes: ", g_FMMC_STRUCT.iNumberOfLanes)
		g_FMMC_STRUCT.iNumberOfLanes = 1
	ENDIF
	
	
	SET_GRID_WIDTH((iColoums * g_FMMC_STRUCT.fLR_GridSpacing)/2)
	
ENDPROC

PROC DEAL_WITH_GRID_SIZE(BOOL bIncrease)
	
	IF NOT g_FMMC_STRUCT.bStuntGrid
		IF bIncrease // UP
			IF g_FMMC_STRUCT.fGridWidth >= (g_FMMC_STRUCT.fLR_GridSpacing *0.5*g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles)
				SET_GRID_WIDTH(g_FMMC_STRUCT.fLR_GridSpacing)// * 0.5)
			ELSE
				SET_GRID_WIDTH(g_FMMC_STRUCT.fGridWidth + (g_FMMC_STRUCT.fLR_GridSpacing *0.5))
			ENDIF
		ELSE // DOWN
			IF g_FMMC_STRUCT.fGridWidth <= g_FMMC_STRUCT.fLR_GridSpacing// * 0.5)
				SET_GRID_WIDTH((g_FMMC_STRUCT.fLR_GridSpacing*g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles))
			ELSE
				SET_GRID_WIDTH(g_FMMC_STRUCT.fGridWidth - (g_FMMC_STRUCT.fLR_GridSpacing * 0.5))
			ENDIF
		ENDIF
	ELSE
		SET_GRID_WIDTH(g_FMMC_STRUCT.fLR_GridSpacing)
	ENDIF
	
ENDPROC

FUNC BOOL IS_ON_FOOT_TRANSFORM()
	INT i
	FOR i = 0 TO 2
		IF (IS_ENTITY_ALIVE(checkpointVehicles[i]) AND GET_ENTITY_MODEL(checkpointVehicles[i]) = FIXTER)
		OR (IS_ENTITY_ALIVE(warpVehicles[i]) AND GET_ENTITY_MODEL(warpVehicles[i]) = FIXTER)
			PRINTLN("On Foot!")
			RETURN TRUE
		ENDIF
	ENDFOR
	RETURN FALSE
ENDFUNC

FUNC BOOL CURRENTLY_RECORDING_PATH()
	RETURN IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetSeventeen, ciRACE_CREATOR_RECORDING_ENABLED)
ENDFUNC

/// PURPOSE:
///    Makes the starting grid vehicles 
/// PARAMS:
///    vCoord - Where it should be placed
///    fVehicleHeading - Heading of the grid
///    bUpdateCars - Should we be updating the cars position or making new ones
/// RETURNS:
///    TRUE - When the grid has been made.
FUNC BOOL MAKE_START_GRID_VEHICLES(VECTOR vCoord, FLOAT fVehicleHeading, BOOL bUpdateCars = TRUE, BOOL bUseSavedPositions = FALSE, BOOL bPlacingStartGrid = FALSE)
	
	IF IS_ON_FOOT_TRANSFORM()
		RETURN FALSE
	ENDIF
	PRINTLN("[LV][MAKE_START_GRID_VEHICLES] g_FMMC_STRUCT.iRaceClass: ",g_FMMC_STRUCT.iRaceClass," sFMMCmenu.iCurrentCheckpointTransform: ",sFMMCmenu.iCurrentCheckpointTransform, " bUseSavedPositions: ", bUseSavedPositions)
	IF (g_FMMC_STRUCT.iRaceClass > -1
	AND g_FMMC_STRUCT.iRaceClass < (FMMC_VEHICLE_CLASS_MAX + ciVEHICLE_CLASS_MAX_OFFSET))
	OR sFMMCmenu.iCurrentCheckpointTransform > -1
		IF POPULATE_THE_VEHICLE_MODELS_FOR_STARTING_GRID(g_FMMC_STRUCT.iRaceClass)
			
			SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS(vCoord, TRUE)
			
			PRINTLN("MAKE_START_GRID_VEHICLES - g_FMMC_STRUCT.fGridWidth: ", g_FMMC_STRUCT.fGridWidth)
			PRINTLN("MAKE_START_GRID_VEHICLES - g_FMMC_STRUCT.fLR_GridSpacing: ", g_FMMC_STRUCT.fLR_GridSpacing)
			PRINTLN("MAKE_START_GRID_VEHICLES - g_FMMC_STRUCT.fGridLength: ", g_FMMC_STRUCT.fGridLength)
			PRINTLN("MAKE_START_GRID_VEHICLES - g_FMMC_STRUCT.fUD_GridSpacing: ", g_FMMC_STRUCT.fUD_GridSpacing)
			
			INT iColoums = FLOOR((g_FMMC_STRUCT.fGridWidth*2)/g_FMMC_STRUCT.fLR_GridSpacing)
			INT iRows	 = FLOOR((g_FMMC_STRUCT.fGridLength)/g_FMMC_STRUCT.fUD_GridSpacing)
			
			//cap the min
			IF iColoums = 0
				iColoums = 1
			ENDIF
			IF iRows = 0
				iRows = 1
			ENDIF
			
			VECTOR vCreate
			FLOAT fCreate, fXOffset
			FLOAT fTemp
			FLOAT fCreateDistance
			INT i, iCurrentColoum, iCurrentRow
			
			FLOAT fAddToheight = 1.0
			IF bIsGroundRace
				fAddToheight = 1.0
			ENDIF
			
			BOOL bNeedToLoadTheModels = FALSE
			FOR i = 0 To g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1
				IF NOT DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
					bNeedToLoadTheModels = TRUE
				ENDIF
			ENDFOR
			
			PRINTLN("[LV][MAKE_START_GRID_VEHICLES] bNeedToLoadTheModels: ",bNeedToLoadTheModels," iColoums: ",iColoums," iRows: ",iRows)
			
			IF bNeedToLoadTheModels
				IF NOT REQUEST_ALL_THE_VEHICLE_MODELS_IN_THE_CLASS()
					PRINTLN("[LV][MAKE_START_GRID_VEHICLES] REQUEST_ALL_THE_VEHICLE_MODELS_IN_THE_CLASS FALSE")
					RETURN FALSE
				ENDIF
			ENDIF
			
			FOR i = 0 To g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1 
				
				// Get model for vehicle
				MODEL_NAMES mnVehModel = DUMMY_MODEL_FOR_SCRIPT
				IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
					mnVehModel = GET_ENTITY_MODEL(sVehStruct.viRaceCar[i])
				ELSE
					IF COUNT_OF(mnRaceCars) < iNumberOfLoadedVehicleModels
						mnVehModel = mnRaceCars[GET_RANDOM_INT_IN_RANGE(0, COUNT_OF(mnRaceCars))]
					ELSE
						mnVehModel = mnRaceCars[GET_RANDOM_INT_IN_RANGE(0, iNumberOfLoadedVehicleModels)]
					ENDIF
				ENDIF
				PRINTLN("[MAKE_START_GRID_VEHICLES] Using model: ", GET_MODEL_NAME_FOR_DEBUG(mnVehModel))
				
				//reset the current coloum if it has reached the max
				IF iCurrentColoum = iColoums
					iCurrentColoum = 0
					//increment the current row
					iCurrentRow++
				ENDIF
				
				IF ((iCurrentColoum % 2) = 0)
					IF ((iCurrentRow % 2) != 0)
						iCurrentColoum++
					ENDIF
				ELSE
					IF ((iCurrentRow % 2) = 0)
						iCurrentColoum++
					ENDIF
				ENDIF
				
				IF iCurrentColoum = iColoums
					iCurrentColoum = 0
					//increment the current row
					iCurrentRow++
					IF ((iCurrentRow % 2) = 0)
					
					ELSE
						iCurrentColoum++
						IF iCurrentColoum = iColoums
							iCurrentColoum = 0
							//increment the current row
							iCurrentRow++
						ENDIF
					ENDIF
				ENDIF
				
				//calculate the x offset
				fXOffset = (-g_FMMC_STRUCT.fLR_GridSpacing*(TO_FLOAT(iColoums)/2.0)) + (g_FMMC_STRUCT.fLR_GridSpacing * TO_FLOAT(iCurrentColoum)) + (g_FMMC_STRUCT.fLR_GridSpacing *0.5)
				
				IF IS_AIR_RACE_CREATOR()
				OR IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
				OR IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu)
					VECTOR vModelDimMin = <<0.0, 0.0, 0.0>>
					VECTOR vModelDimMax = <<0.0, 0.0, 0.0>>
					GET_MODEL_DIMENSIONS(mnVehModel, vModelDimMin, vModelDimMax)
					fCreateDistance = -3.0 - vModelDimMax.y //[JS] url:bugstar:2374961 was -2.0 before
				ELIF g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_SMALL
					fCreateDistance = -2.0
					
				ELIF g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_MEDIUM
					fCreateDistance = -4.5
					
				ELIF g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_LARGE
					fCreateDistance = -8.0
				ENDIF
				
				//get the coordinate
				IF !bUseSavedPositions
					PRINTLN("[MAKE_START_GRID_VEHICLES] fXOffset: ", fXOffset, " fCreateDistance: ", fCreateDistance, " g_FMMC_STRUCT.fUD_GridSpacing: ", g_FMMC_STRUCT.fUD_GridSpacing, " iCurrentRow: ", iCurrentRow)
				ENDIF
				vCreate =  GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(vCoord, fVehicleHeading, <<fXOffset,fCreateDistance -g_FMMC_STRUCT.fUD_GridSpacing*iCurrentRow, fAddToheight>>)
				//increment the current coloum
				
				iCurrentColoum++
				IF bIsGroundRace
				AND NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
				AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu)
					IF NOT GET_WATER_HEIGHT_NO_WAVES(vCreate+ <<0.0,0.0,5.0>> ,fTemp)
						IF GET_GROUND_Z_FOR_3D_COORD(vCreate, fCreate)
							vCreate.z = fCreate
						ELSE
							IF GET_GROUND_Z_FOR_3D_COORD( vCreate+<<0,0,4.0>>, fCreate)
								vCreate.z = fCreate
							ENDIF
						ENDIF
					ENDIF
				ELIF IS_BOAT_RACE_CREATOR()
					IF GET_WATER_HEIGHT_NO_WAVES(vCreate+ <<0.0,0.0,5.0>> ,fTemp)
						vCreate.z = fTemp
					ENDIF
				ENDIF
				
				IF bUseSavedPositions
				AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos)
					vCreate = g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos
					PRINTLN("[MAKE_START_GRID_VEHICLES] Setting vCreate to ", g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos)
				ENDIF
				
				IF NOT DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
					IF NOT IS_VECTOR_ZERO(vCreate)
						IF mnVehModel != DUMMY_MODEL_FOR_SCRIPT
							REQUEST_MODEL(mnVehModel)
							IF HAS_MODEL_LOADED(mnVehModel)
								sVehStruct.viRaceCar[i] = CREATE_VEHICLE(mnVehModel, vCreate, fVehicleHeading)
								PRINTLN("[RACE CREATOR] Creating viRaceCar[",i,"]")
								PRINTLN("[MAKE_START_GRID_VEHICLES] - Setting sPlacedVehicle[", i, "] to ", vCreate)
								g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos 	= vCreate 
								g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].fHead 	= fVehicleHeading
								IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
									IF NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
									AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu)
										SET_VEHICLE_ON_GROUND_PROPERLY(sVehStruct.viRaceCar[i])
									ENDIF
									
									IF IS_ENTITY_A_BOAT_OR_SUBMARINE(sVehStruct.viRaceCar[i])
									AND sCurrentVarsStruct.bCoronaOnWater
									AND CAN_ANCHOR_BOAT_HERE(sVehStruct.viRaceCar[i])
									
										SET_BOAT_ANCHOR(sVehStruct.viRaceCar[i], TRUE)
									ELSE
										FREEZE_ENTITY_POSITION(sVehStruct.viRaceCar[i], TRUE)
									ENDIF
									SET_VEHICLE_IS_STOLEN(sVehStruct.viRaceCar[i],FALSE)
									SET_ENTITY_COLLISION(sVehStruct.viRaceCar[i], FALSE)
									
									SET_ENTITY_PROOFS(sVehStruct.viRaceCar[i], TRUE, TRUE, TRUE, TRUE, TRUE)
									SET_VEHICLE_CAN_BE_VISIBLY_DAMAGED(sVehStruct.viRaceCar[i],FALSE)
									
									IF mnVehModel = FIXTER //If option is an on-foot transform
										SET_ENTITY_VISIBLE(sVehStruct.viRaceCar[i], FALSE)
										PRINTLN("[MAKE_START_GRID_VEHICLES] - Making Fixters invisible because they're just placeholders for the on-foot ped models")
									ENDIF
									
									REFRESH_MENU(sFMMCMenu)
								ENDIF
							ENDIF
						ENDIF
					ELSE
						PRINTLN("MAKE_START_GRID_VEHICLES - CAn not create the vehicle :",i," becuase the position is <<0,0,0>>")
					ENDIF
				ELSE
					IF bUpdateCars
						PRINTLN("[LV][MAKE_START_GRID_VEHICLES] Updating the cars")
						IF IS_VEHICLE_DRIVEABLE(sVehStruct.viRaceCar[i])
						AND IS_VECTOR_IN_WORLD_BOUNDS(vCreate)
							SET_ENTITY_COORDS_NO_OFFSET(sVehStruct.viRaceCar[i],vCreate)
							
							IF i = 0
								PRINTLN("sCurrentVarsStruct.fCreationHeading = ", sCurrentVarsStruct.fCreationHeading)
								PRINTLN("fVehicleHeading = ", fVehicleHeading)
								PRINTLN("GET_ENTITY_HEADING = ", GET_ENTITY_HEADING(sVehStruct.viRaceCar[i]))
							ENDIF
							//update the coordinates of the vehicles
							PRINTLN("MAKE_START_GRID_VEHICLES - (2) Setting sPlacedVehicle[", i, "] to ", vCreate)
							g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos 	= vCreate 
							g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].fHead 	= fVehicleHeading
							
							IF NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
							AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu)
								SET_VEHICLE_ON_GROUND_PROPERLY(sVehStruct.viRaceCar[i])
							ENDIF
							
							SET_ENTITY_COLLISION(sVehStruct.viRaceCar[i], FALSE)
							
							SET_ENTITY_PROOFS(sVehStruct.viRaceCar[i], TRUE, TRUE, TRUE, TRUE, TRUE)
							SET_VEHICLE_CAN_BE_VISIBLY_DAMAGED(sVehStruct.viRaceCar[i],FALSE)
							IF IS_BOAT_RACE_CREATOR()
							AND NOT bPlacingStartGrid OR bPlacingStartGrid 
								IF IS_ENTITY_A_BOAT_OR_SUBMARINE(sVehStruct.viRaceCar[i])
								AND sCurrentVarsStruct.bCoronaOnWater
									SET_BOAT_ANCHOR(sVehStruct.viRaceCar[i], TRUE)
								ENDIF
							ELSE
								FREEZE_ENTITY_POSITION(sVehStruct.viRaceCar[i], TRUE)
							ENDIF
							SET_VEHICLE_DOORS_LOCKED(sVehStruct.viRaceCar[i], VEHICLELOCK_LOCKED)
							SET_ENTITY_HEADING(sVehStruct.viRaceCar[i], fVehicleHeading)
						ELSE
							IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
								DELETE_VEHICLE(sVehStruct.viRaceCar[i])
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			ENDFOR
			
			//delete the old ones
			IF g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles < FMMC_MAX_VEHICLES -1
				FOR i = g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles TO FMMC_MAX_VEHICLES -1
					IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
						DELETE_VEHICLE(sVehStruct.viRaceCar[i])
					ENDIF
					
					PRINTLN("[LV][MAKE_START_GRID_VEHICLES] Setting (3) g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[", i, "].vPos to <<0.0, 0.0, 0.0>>")
					g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos 	= <<0.0, 0.0, 0.0>>
					g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].fHead 	= 0.0
				ENDFOR
			ENDIF
			
			IF bNeedToLoadTheModels
				FOR i = 0 To g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1
					IF NOT DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
						bNeedToLoadTheModels = FALSE
					ENDIF
				ENDFOR
				IF bNeedToLoadTheModels
					FOR i = 0 TO 5 
						IF mnRaceCars[i] != DUMMY_MODEL_FOR_SCRIPT
							SET_MODEL_AS_NO_LONGER_NEEDED(mnRaceCars[i]) 
						ENDIF
					ENDFOR
				ENDIF
			ENDIF
			
			PRINTLN("[LV][MAKE_START_GRID_VEHICLES] Created the vehicles TRUE")
			RETURN TRUE
		ENDIF
	ELSE
		SET_RACE_CLASS(0)
	ENDIF
	
	PRINTLN("[LV][MAKE_START_GRID_VEHICLES] FALSE")
	
	RETURN FALSE
ENDFUNC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////            STARTING GRID PLACEMENT           //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

/// PURPOSE:
///   Sets the cars colour depending on if they can be placed. 
PROC SET_CAR_COLOUR()

	INT i
	
	FOR i = 0 To (g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1)
		IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
			IF sButtonShapeTest[i].bGridPass
				IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
					IF IS_VEHICLE_DRIVEABLE(sVehStruct.viRaceCar[i])
						SET_VEHICLE_COLOURS(sVehStruct.viRaceCar[i], 111, 111)
						SET_VEHICLE_EXTRA_COLOURS(sVehStruct.viRaceCar[i], 111, 111)
						RESET_ENTITY_ALPHA(sVehStruct.viRaceCar[i])
					ENDIF
				ENDIF
			ELSE
				IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[i])
					IF IS_VEHICLE_DRIVEABLE(sVehStruct.viRaceCar[i])
						SET_VEHICLE_COLOURS(sVehStruct.viRaceCar[i], 27, 27)
						SET_VEHICLE_EXTRA_COLOURS(sVehStruct.viRaceCar[i], 27, 27)
						SET_ENTITY_ALPHA(sVehStruct.viRaceCar[i], 150, FALSE)
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDFOR

ENDPROC

/// PURPOSE:
/// Handles displaying the correct fail reasons for starting grid / vehicle placement
PROC DISPLAY_GRID_FAIL_REASON()

	sCurrentVarsStruct.bDisplayFailReason = TRUE
	sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()
	
	PLAY_SOUND_FRONTEND(-1, "ERROR", GET_SOUND_SET_FROM_CREATOR_TYPE())

ENDPROC

/// PURPOSE:
///    Used to check the distance from the checkpoint or starting grid to teh ground. Used in air races so that they cannot be placed too low.
PROC CHECK_DISTANCE_FROM_GROUND(BOOL bStartingGrid)
	FLOAT fGround
	FLOAT fMinHeight
	IF GET_WATER_HEIGHT(sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 1.0>> ,fGround)
		IF bStartingGrid
			fMinHeight = 20.0
		ELSE
			fMinHeight = 10.0
		ENDIF
		IF (sCurrentVarsStruct.vCoronaPos.z - fGround) < fMinHeight
			SET_BIT(iHelpBitSet,biPlacementFail)
			SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bCloseToWaterFail)
			SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
		ENDIF
	ELSE
		IF bStartingGrid
			fMinHeight = 10.0
		ELSE
			fMinHeight = 2.5
		ENDIF
		GET_GROUND_Z_FOR_3D_COORD(sCurrentVarsStruct.vCoronaPos+<<0.0,0.0,1.0>>, fGround)
		IF (sCurrentVarsStruct.vCoronaPos.z - fGround) < fMinHeight
			SET_BIT(iHelpBitSet,biPlacementFail)
			SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bCloseToGroundFail)
			SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL IS_INVALID_VEHICLE_IN_WATER(VEHICLE_INDEX viVehicle)
	IF NOT IS_BOAT_RACE_CREATOR()
	AND NOT CAN_CHECK_POINT_BE_PLACED_UNDERWATER(sFMMCMenu, mnRaceCar)
		IF IS_ENTITY_ALIVE(viVehicle)
			IF(POSITION_IS_ABOVE_WATER_LEVEL(GET_ENTITY_COORDS(viVehicle)) OR IS_ENTITY_IN_WATER(viVehicle))
			AND (NOT IS_VEHICLE_MODEL_WATER_BASED(GET_ENTITY_MODEL(viVehicle)) AND NOT (IS_THIS_MODEL_A_PLANE(GET_ENTITY_MODEL(viVehicle)) OR IS_THIS_MODEL_A_HELI(GET_ENTITY_MODEL(viVehicle))))
				RETURN TRUE
			ENDIF
		ENDIF
	ENDIF
	RETURN FALSE	
ENDFUNC

/// PURPOSE:
///    Used to see if the starting grid is in a clear area
/// RETURNS:
///    Returns TRUE when it has checked all teh vehicles and ready to update sCurrentVarsStruct.bAreaIsGoodForPlacement
FUNC BOOL AREA_IS_CLEAR_FOR_STARTING_GRID()
	
	INT i, iStartPoint
	
	iStartPoint = iNumButtonCarsPassed
	
	INT iMidCar = FLOOR(to_float(g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles)/2)
	IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[iMidCar])		
		IF NOT IS_ENTITY_DEAD(sVehStruct.viRaceCar[iMidCar])
			SET_FORCE_OBJECT_THIS_FRAME(GET_ENTITY_COORDS(sVehStruct.viRaceCar[iMidCar]), 80)
		ENDIF
	ENDIF
	
	FOR i = 0 To (g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1)	
		
		IF sButtonShapeTest[i].bDoStartShapeTest = FALSE			
			IF i < iStartPoint + 8
			AND sButtonShapeTest[i].iGridCheckState = ciGRID_CHECK_WAITING_START
				sButtonShapeTest[i].bDoStartShapeTest = TRUE
				sButtonShapeTest[i].vPos = <<0,0,0>>
				IS_AREA_AROUND_GRID_CLEAR(sButtonShapeTest[i], g_FMMC_STRUCT.fLR_GridSpacing, g_FMMC_STRUCT.fUD_GridSpacing, sVehStruct.viRaceCar[i], viPlayerCar, i)				
				sButtonShapeTest[i].iGridCheckState = ciGRID_CHECKING
			ENDIF
		ELSE 
			IF sButtonShapeTest[i].iGridCheckState = ciGRID_CHECKING
				IF IS_AREA_AROUND_GRID_CLEAR(sButtonShapeTest[i], g_FMMC_STRUCT.fLR_GridSpacing, g_FMMC_STRUCT.fUD_GridSpacing, sVehStruct.viRaceCar[i], viPlayerCar, i)
				AND NOT IS_INVALID_VEHICLE_IN_WATER(sVehStruct.viRaceCar[i])
					iNumButtonCarsPassed++
					sButtonShapeTest[i].bGridPass = TRUE
					sButtonShapeTest[i].iGridCheckState = ciGRID_CHECK_PASS
				ELSE
					IF sButtonShapeTest[i].bDoStartShapeTest = FALSE
						iNumButtonCarsPassed++
						sButtonShapeTest[i].iGridCheckState = ciGRID_CHECK_FAIL
						sButtonShapeTest[i].bGridPass = FALSE
						SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
						SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bShapeTestFail)		
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDFOR

	BOOL bPassed = TRUE
	
	FOR i = 0 To (g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1)			
		IF sButtonShapeTest[i].iGridCheckState <= ciGRID_CHECKING
			RETURN FALSE
		ENDIF
		IF sButtonShapeTest[i].bGridPass = FALSE
			bPassed = FALSE
		ENDIF
	ENDFOR
	
	IF bPassed
		SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, TRUE)
	ELSE
		SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
	ENDIF
	
	iNumButtonCarsPassed = 0
	
	RETURN TRUE
	
ENDFUNC

/// PURPOSE:
///    Checks to see if the starting grid can be placed at its current location
///    If it is not the starting grid this will default to TRUE. 
/// RETURNS:
///    Returns: False if it cannot be places, true if it can. 
FUNC BOOL CAN_START_GRID_BE_PLACE_HERE()
	
	IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
	AND sFMMCMenu.iSelectedEntity != 0
	AND iCheckPointToUpdate != 0
		RETURN TRUE
	ENDIF
	
	IF IS_AIR_RACE_CREATOR()
	OR IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
		RETURN TRUE
	ENDIF
	
	INT i
	Float fTemp
	
	IF NOT IS_BOAT_RACE_CREATOR()
	AND NOT IS_BOAT_TRANSFORM(sFMMCMenu)
		FOR i = 0 To (g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1)
			IF NOT GET_WATER_HEIGHT_NO_WAVES(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos + <<0.0, 0.0, 1.5>>, fTemp)
			AND sCurrentVarsStruct.bCoronaOnWater = FALSE
				IF NOT CAN_MODEL_BE_PLACED_HERE(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos, g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].fHead, mnRaceCar)
					IF sCurrentVarsStruct.bAreaIsGoodForPlacement
						SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bSlopeFail)
					ENDIF
					RETURN FALSE
				ENDIF
			ELSE
				IF NOT IS_VEHICLE_MODEL_WATER_BASED(mnRaceCar)
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bWaterFail)
					RETURN FALSE
				ENDIF
			ENDIF
		ENDFOR
	ELSE
		FOR i = 0 To (g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1)
			IF TEST_VERTICAL_PROBE_AGAINST_ALL_WATER(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos+ <<0.0, 0.0, 1.5>>,SCRIPT_INCLUDE_MOVER,fTemp) != SCRIPT_WATER_TEST_RESULT_WATER
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bLandFail)
				RETURN FALSE
			ENDIF
		ENDFOR
	ENDIF
	
	RETURN TRUE // Everything is fine, place cars
ENDFUNC

/// PURPOSE:
///    Checks to see if the ground is within certain height limits. 
/// PARAMS:
///    vTest1 - First vector to check, all other vectors checked against this one. 
///    vTest2 - Vector to check against
///    vTest3 - Vector to check against
///    vTest4 - Vector to check against
/// RETURNS:
///    FALSE - If any of the other vectors are MORE or LESS then desired height. True if they are within limits. 
FUNC BOOL IS_GROUND_WITHIN_HEIGHT_LIMITS(VECTOR vTest1, VECTOR vTest2, VECTOR vTest3, VECTOR vTest4)
	
	FLOAT FHeightValue = 6.0
	
	IF vTest1.z > vTest2.z+FHeightValue OR vTest1.z < vTest2.z-FHeightValue
	OR vTest1.z > vTest3.z+FHeightValue OR vTest1.z < vTest3.z-FHeightValue
	OR vTest1.z > vTest4.z+FHeightValue OR vTest1.z < vTest4.z-FHeightValue
		if sCurrentVarsStruct.bAreaIsGoodForPlacement
			SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bSlopeFail)
		ENDIF
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
	
ENDFUNC

/// PURPOSE:
///    Draws the rectangle around the starting grid, and sets the colour of the rect and vehicles depending on if it can be placed or not. The height and on water checks are done here.
/// PARAMS:
///    vPassed - Position of the grid - vCoronaPos
///    fPassed - Grid heading - fRaceStartHeading
PROC DRAW_STARTING_GRID(VECTOR vPassed, FLOAT fPassed)
	
	FLOAT fAddToheight = 0.4
	IF bIsGroundRace
	AND NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
		fAddToheight = 5.0
	ENDIF
	
	FLOAT halfWidth = (to_float(g_FMMC_STRUCT.iNumberOfRows) * g_FMMC_STRUCT.fLR_GridSpacing)/2
	FLOAT length = to_float(g_FMMC_STRUCT.iNumberOfLanes) * g_FMMC_STRUCT.fud_GridSpacing
	
	VECTOR	vTopL 		= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(vPassed, fPassed, <<-halfWidth,		0.0, 		fAddToheight >>)
	VECTOR	vBottomL 	= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(vPassed, fPassed, <<-halfWidth,		-length,	fAddToheight >>)
	VECTOR	vTopR 		= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(vPassed, fPassed, <<halfWidth,		0.0, 		fAddToheight >>)
	VECTOR	vBottomR 	= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(vPassed, fPassed, <<halfWidth,		-length, 	fAddToheight >>)
	
	
	FLOAT fTopL, fTopR, fBottomL, fBottomR//, fArrowTip, fArrowL, fArrowR 
	IF bIsGroundRace
	AND NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
		IF GET_GROUND_Z_FOR_3D_COORD(vTopL, fTopL)
			vTopL = <<vTopL.x, vTopL.y, fTopL+0.5>>
		ENDIF
		IF GET_GROUND_Z_FOR_3D_COORD(vTopR, fTopR)
			vTopR = <<vTopR.x, vTopR.y, fTopR+0.5>>
		ENDIF
		IF GET_GROUND_Z_FOR_3D_COORD(vBottomL, fBottomL)
			vBottomL = <<vBottomL.x, vBottomL.y, fBottomL+0.5>>
		ENDIF
		IF GET_GROUND_Z_FOR_3D_COORD(vBottomR, fBottomR)
			vBottomR = <<vBottomR.x, vBottomR.y, fBottomR+0.5>>
		ENDIF
		
	ELIF IS_BOAT_RACE_CREATOR()
	OR IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu)
		IF GET_WATER_HEIGHT_NO_WAVES(vTopL, fTopL)
			vTopL = <<vTopL.x, vTopL.y, fTopL+0.5>>
		ENDIF
		IF GET_WATER_HEIGHT_NO_WAVES(vTopR, fTopR)
			vTopR = <<vTopR.x, vTopR.y, fTopR+0.5>>
		ENDIF
		IF GET_WATER_HEIGHT_NO_WAVES(vBottomL, fBottomL)
			vBottomL = <<vBottomL.x, vBottomL.y, fBottomL+0.5>>
		ENDIF
		IF GET_WATER_HEIGHT_NO_WAVES(vBottomR, fBottomR)
			vBottomR = <<vBottomR.x, vBottomR.y, fBottomR+0.5>>
		ENDIF
			
	ENDIF
	
	IF NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
	AND NOT IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu)
	AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu)
		IF NOT IS_GROUND_WITHIN_HEIGHT_LIMITS(vTopR,vTopL,vBottomL,vBottomR)
		OR NOT CAN_START_GRID_BE_PLACE_HERE()
			SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
		ENDIF
	ENDIF
	
	IF sCurrentVarsStruct.bAreaIsGoodForPlacement
		INT iR, iG, iB, iA
		GET_HUD_COLOUR(HUD_COLOUR_YELLOW, iR, iG, iB, iA)
		DRAW_POLY(vBottomL, vTopR, vTopL,  iR, iG, iB, 80)
		DRAW_POLY(vTopR, vBottomL,vBottomR, iR, iG, iB, 80)	
	ELSE
		DRAW_POLY(vBottomL, vTopR, vTopL,  255, 0, 0, 80) // Draw this in red to show it cannot be places
		DRAW_POLY(vTopR, vBottomL,vBottomR, 255, 0, 0, 80)
	ENDIF
	
	SET_CAR_COLOUR()

ENDPROC

PROC CHECK_TRANSFORM_IS_VALID()
	IF sFMMCmenu.iCurrentCheckpointTransform > 0
		IF g_FMMC_STRUCT.mnTransformModel[sFMMCmenu.iCurrentCheckpointTransform] = DUMMY_MODEL_FOR_SCRIPT
			sFMMCmenu.iCurrentCheckpointTransform = 0
		ENDIF
	ENDIF
ENDPROC

/// PURPOSE:
///    This is called when the starting grid is placed. It sets the g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint and other values.
PROC SET_UP_STARTING_CHECKPOINT(VECTOR vStartingPos, BOOL bSecondary)
	
	BOOL bIncrementNumCheckPoints = TRUE
	
	IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
	OR sFMMCMenu.iSelectedEntity = 0
	//OR (bSecondary AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary))
		bIncrementNumCheckPoints = FALSE
		PRINTSTRING("SET_UP_STARTING_CHECKPOINT - not placing grid for first time, not incrementing num checkpoints.")PRINTNL()
	ENDIF
	
		CHECK_TRANSFORM_IS_VALID()
	
	sCurrentVarsStruct.iSubOptionStatus = FMMC_SUB_DEFAULT
	
	g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointBitset = sFMMCmenu.iCurrentCheckpointBitset
	g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointBitsetTwo = sFMMCmenu.iCurrentCheckpointBitsetTwo
	
	IF bSecondary
		g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary						= vStartingPos
		g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointRespawnSecondary				= sCurrentVarsStruct.fCreationHeading
		g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckpointHeightSecondary 				= sFMMCmenu.fCreationHeightIncrease
		g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointTransformIndexSecondary 		= sFMMCmenu.iCurrentCheckpointTransform
		
		g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointScaleSecondary					= sFMMCmenu.fCurrentCheckpointScale
		g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckpointArrowDirectionOverrideSecondary	= <<0.0,0.0,0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckPoint_DeluxoOption_Secondary			= sFMMCmenu.iCurrentCheckpoint_DeluxoOption_Secondary
		g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckPoint_StrombergOption_Secondary		= sFMMCmenu.iCurrentCheckpoint_StrombergOption_Secondary
		
		g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawnSecondary.vRespawnPos[0]	= <<0.0,0.0,0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawnSecondary.vRespawnPos[1]	= <<0.0,0.0,0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawnSecondary.vRespawnPos[2]	= <<0.0,0.0,0.0>>
		
		g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckpointSuperTallShrinkRangeSecondary = sFMMCmenu.fCurrentCheckpointSuperTallRange
	ELSE
		g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint 								= vStartingPos // SET POSITION
		g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointRespawn 						= sCurrentVarsStruct.fCreationHeading
		g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointHeight 							= sFMMCmenu.fCreationHeightIncrease // SET HEIGHT
		g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointTransformIndex					= sFMMCmenu.iCurrentCheckpointTransform
		
		g_FMMC_STRUCT.iStartingGrid_DeluxoOption 					= sFMMCmenu.iStartingGrid_DeluxoOption
		g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckPoint_DeluxoOption					= sFMMCmenu.iCurrentCheckpoint_DeluxoOption
		g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckPoint_StrombergOption				= sFMMCmenu.iCurrentCheckpoint_StrombergOption
		g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckpointSuperTallShrinkRange	= sFMMCmenu.fCurrentCheckpointSuperTallRange
		
		//Clear other settings that are invalid for the starting grid (just in case)...
		g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawn.vRespawnPos[0]			= <<0.0,0.0,0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawn.vRespawnPos[1]			= <<0.0,0.0,0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawn.vRespawnPos[2]			= <<0.0,0.0,0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointScale							= sFMMCmenu.fCurrentCheckpointScale
		g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointWrongWayTime					= -1
		g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointPassState 						= 0
		g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckpointArrowDirectionOverride			= <<0.0,0.0,0.0>>
		
		IF NOT IS_SECONDARY_START_CHECKPOINT_ALLOWED()
			g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary						= <<0.0,0.0,0.0>>
			g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointRespawnSecondary				= 0.0
			g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointScaleSecondary					= sFMMCmenu.fCurrentCheckpointScale
			g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckpointArrowDirectionOverrideSecondary	= <<0.0,0.0,0.0>>
			g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckPoint_DeluxoOption_Secondary			= sFMMCmenu.iCurrentCheckpoint_DeluxoOption_Secondary
			g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckPoint_StrombergOption_Secondary		= sFMMCmenu.iCurrentCheckpoint_StrombergOption_Secondary
			g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointTransformIndexSecondary			= -1
		ENDIF
	ENDIF
	
	NET_PRINT("SET_UP_STARTING_CHECKPOINT - grid details:")
	NET_PRINT("pos: ")NET_PRINT_VECTOR(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)NET_NL()
	NET_PRINT("heading: ")NET_PRINT_FLOAT(g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointRespawn)NET_NL()
	NET_PRINT("height: ")NET_PRINT_FLOAT(g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointHeight)NET_NL()
	NET_PRINT("starting grid scale: ")NET_PRINT_FLOAT(g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointScale)NET_NL()
	
	DELETE_BLIPS_AND_CHECKPOINTS()
	
	IF bIncrementNumCheckPoints = TRUE
		g_FMMC_STRUCT.iNumberOfCheckPoints++
	ENDIF
	
	IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
		IF NOT IS_BIT_SET(iHelpBitSet, biTutorialRunning)
			SET_LONG_BIT(sFMMCMenu.iBitActive, PAN_MENU_ITEM_RACE)
		ENDIF
	ENDIF
	
	SET_VEHICLES_COLLISION(TRUE)
	
	PLAY_SOUND_FRONTEND(-1, "SELECT_START_GRID_POSITION", GET_CREATOR_SPECIFIC_SOUND_SET())
	PRINTSTRING("SELECT_START_GRID_POSITION SOUND EFFECT")PRINTNL()
	
ENDPROC

PROC CHECK_RESPAWNS_ON_CHECKPOINTS(BOOL bSecondary)
	
	INT i
	BOOL bSetBit
	MODEL_NAMES mnActiveVeh = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
	
	FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckpoints-1
		
		bSetBit = FALSE
		
		IF bSecondary
		AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
			IF g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary > -1
				mnActiveVeh = GET_TRANSFORM_MODEL_FROM_INDEX(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary)
			ENDIF
		ELSE
			IF g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndex > -1
				mnActiveVeh = GET_TRANSFORM_MODEL_FROM_INDEX(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndex)
			ENDIF
		ENDIF
		
		IF IS_CHECKPOINT_WATER(i, bSecondary)
			IF NOT CAN_VEHICLE_EASILY_RESPAWN_IN_WATER(mnActiveVeh, IS_DELUXO_CHECKPOINT_DRIVE_ONLY(mnActiveVeh, i, bSecondary))
				bSetBit = TRUE
			ENDIF
		ELIF IS_CHECKPOINT_AIR(i, bSecondary)
			IF NOT CAN_VEHICLE_EASILY_RESPAWN_IN_AIR(mnActiveVeh, IS_DELUXO_CHECKPOINT_DRIVE_ONLY(mnActiveVeh, i, bSecondary))
				bSetBit = TRUE
			ENDIF
		ELIF IS_CHECKPOINT_UNDERWATER(i, bSecondary)
			IF NOT CAN_VEHICLE_EASILY_RESPAWN_UNDERWATER(mnActiveVeh)
				bSetBit = TRUE
			ENDIF
		ELSE
			IF NOT CAN_VEHICLE_EASILY_RESPAWN_ON_LAND(mnActiveVeh)
				bSetBit = TRUE
			ENDIF
		ENDIF
		
		IF bSecondary
		AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
			IF bSetBit
				SET_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
			ELSE
				CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
			ENDIF
		ELSE
			IF bSetBit
				SET_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS)
			ELSE
				CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS)
			ENDIF
			IF IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
				CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
			ENDIF
		ENDIF
		
		IF bSetBit AND NOT IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetSeventeen, ciDISPLAYED_RESPAWN_WARNING)
			SET_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetSeventeen, ciDISPLAYED_RESPAWN_WARNING)
			sCurrentVarsStruct.iEntityCreationStatus = STAGE_NO_RESPAWN_POINTS_WARNING
		ENDIF
	ENDFOR
	
ENDPROC

PROC CHECK_FOR_POTENTIAL_INVALID_CHECKPOINTS()
	IF IS_TRANSFORM_RACE()
	AND NOT FMMC_IS_ROCKSTAR_DEV()
		CHECK_RESPAWNS_ON_CHECKPOINTS(FALSE)
		CHECK_RESPAWNS_ON_CHECKPOINTS(TRUE)
	ENDIF
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////            DELETE CHECKPOINTS  	       		//////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

/// PURPOSE:
///    This will delete the vehicle models, and set g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint to <<0,0,0>>
PROC DELETE_STARTING_GRID()
	g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint 		= <<0.0,0.0,0.0>>
	DELETE_STARTING_GRID_VEHICLES()
	DELETE_BLIPS_AND_CHECKPOINTS()
	
	PRINTLN("DELETE_STARTING_GRID is being called! Callstack to follow")
ENDPROC

//// PURPOSE:
 ///    
 /// PARAMS:
 ///    iCheckPointPassed - 
PROC DELETE_A_CHECK_POINT(INT iCheckPointPassed = -1)
	IF iCheckPointPassed = -1
		IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
			CLEAR_CHECKPOINT_DATA(g_FMMC_STRUCT.iNumberOfCheckPoints)
		ENDIF
	ELSE
		IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
			MOVE_CHECKPOINT_ARRAY_DOWN_ONE(iCheckPointPassed)
			IF iCheckPointPassed = 0 //Start grid was deleted, remake it fool! 
				MAKE_START_GRID_VEHICLES(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint,g_FMMC_STRUCT.fRaceStartHeading, TRUE)
			ENDIF
		ENDIF
	ENDIF
		
	IF g_sMPTunables.bRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_ENABLE
		POPULATE_VEHICLE_MODEL_CHECKPOINTS_FOR_CREATOR()
	ENDIF
	
	IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
		DELETE_STARTING_GRID_VEHICLES()
		IF CAN_CHECK_POINT_BE_PLACED_IN_THE_AIR(sFMMCMenu)
			SET_BIT(iLocalBitSet, bSetCheckPointHeight)
		ELSE
			CLEAR_BIT(iLocalBitSet, bSetCheckPointHeight)
		ENDIF
		IF IS_BIT_SET(iLocalBitSet, biMenuSetUpAfterStartPlaced)
			CLEAR_BIT(iLocalBitSet, biMenuSetUpAfterStartPlaced)
			REFRESH_MENU(sFMMCMenu)
		ENDIF
	ENDIF
	DELETE_BLIPS_AND_CHECKPOINTS()
ENDPROC

PROC DELETE_SECONDARY_CHECKPOINT(INT i)
	IF i > -1
		g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary = <<0.0,0.0,0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[i].sCheckpointRespawnSecondary.vRespawnPos[0]	= <<0.0,0.0,0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[i].sCheckpointRespawnSecondary.vRespawnPos[1]	= <<0.0,0.0,0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[i].sCheckpointRespawnSecondary.vRespawnPos[2]	= <<0.0,0.0,0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckpointArrowDirectionOverrideSecondary	= <<0.0, 0.0, 0.0>>
		g_FMMC_STRUCT.sPlacedCheckpoint[i].fCheckPointRespawnSecondary = 0.0
		g_FMMC_STRUCT.sPlacedCheckpoint[i].fCheckPointPitchSecondary = 0.0
		g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary	= -1
		g_FMMC_STRUCT.sPlacedCheckpoint[i].sCheckpointRespawn.fRespawnOverride = 0.0
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_ROUND_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_WATER_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_AIR_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_OVERRIDDEN_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_SECONDARY_0)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_SECONDARY_1)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_SECONDARY_2)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_USE_VERTICAL_CAM_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitsetTwo, ciCHECKPOINT_DONT_USE_AIR_SCALE_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitsetTwo, ciCHECKPOINT_UNDERWATER_SECONDARY)
	ENDIF
ENDPROC

PROC DELETE_AIR_CHECKPOINTS()
	
	PRINTLN("Calling DELETE_AIR_CHECKPOINTS! Callstack coming up")
	DEBUG_PRINTCALLSTACK()
	
	INT i
	FOR i = g_FMMC_STRUCT.iNumberofCheckpoints-1 TO 0 STEP -1
		IF sFMMCMenu.iSelectedEntity <> i
			IF IS_CHECKPOINT_AIR(i, FALSE)
			OR IS_CHECKPOINT_AIR(i, TRUE)
				DELETE_A_CHECK_POINT(i)
				IF sFMMCMenu.iSelectedEntity > i
					sFMMCMenu.iSelectedEntity--
				ENDIF
			ENDIF
		ENDIF
	ENDFOR
	
ENDPROC

PROC DELETE_WATER_CHECKPOINTS()
	
	PRINTLN("Calling DELETE_WATER_CHECKPOINTS! Callstack coming up")
	DEBUG_PRINTCALLSTACK()
	
	INT i
	FOR i = g_FMMC_STRUCT.iNumberofCheckpoints-1 TO 0 STEP -1
		IF sFMMCMenu.iSelectedEntity <> i
			IF IS_CHECKPOINT_WATER(i, FALSE)
			OR IS_CHECKPOINT_WATER(i, TRUE)
				DELETE_A_CHECK_POINT(i)
				IF sFMMCMenu.iSelectedEntity > i
					sFMMCMenu.iSelectedEntity--
				ENDIF
			ENDIF
		ENDIF
	ENDFOR
	
ENDPROC

PROC DELETE_UNDERWATER_CHECKPOINTS()
	
	PRINTLN("Calling DELETE_UNDERWATER_CHECKPOINTS! Callstack coming up")
	DEBUG_PRINTCALLSTACK()
	
	INT i
	FOR i = g_FMMC_STRUCT.iNumberofCheckpoints-1 TO 0 STEP -1
		IF sFMMCMenu.iSelectedEntity <> i
			IF IS_CHECKPOINT_UNDERWATER(i, FALSE)
			OR IS_CHECKPOINT_UNDERWATER(i, TRUE)
				DELETE_A_CHECK_POINT(i)
				IF sFMMCMenu.iSelectedEntity > i
					sFMMCMenu.iSelectedEntity--
				ENDIF
			ENDIF
		ENDIF
	ENDFOR
	
ENDPROC

PROC RESET_SEAT_SWAP_CHECKPOINTS()
	INT i
	FOR i = g_FMMC_STRUCT.iNumberofCheckpoints-1 TO 0 STEP -1
		g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitsetTwo, ciCHECKPOINT_SWAP_DRIVER_AND_PASSENGER)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitsetTwo, ciCHECKPOINT_SWAP_DRIVER_AND_PASSENGER_SECONDARY)
	ENDFOR
ENDPROC

PROC RESET_FUNCTIONALITY_CHECKPOINTS()
	
	INT i
	FOR i = g_FMMC_STRUCT.iNumberofCheckpoints-1 TO 0 STEP -1
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_WARP)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD_SECONDARY)
		
		g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary = -1
		g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndex = -1
		g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointPassState = 0
	ENDFOR
	g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
	
ENDPROC

PROC DELETE_CHECKPOINT_RESPAWN_VEHICLES()
	INT i
	FOR i = 0 TO 2
		IF DOES_ENTITY_EXIST(checkpointVehicles[i])
			DELETE_VEHICLE(checkpointVehicles[i])
		ENDIF
		IF DOES_ENTITY_EXIST(warpVehicles[i])
			DELETE_VEHICLE(warpVehicles[i])
		ENDIF
	ENDFOR
	IF DOES_ENTITY_EXIST(sCurrentVarsStruct.viMapEscapeVeh)
		DELETE_VEHICLE(sCurrentVarsStruct.viMapEscapeVeh)
	ENDIF
ENDPROC

FUNC FLOAT GET_WARP_VEHICLE_INTERP_ALPHA()
	
	IF iWarpVehTime = -1
	OR (GET_GAME_TIMER() - iWarpVehTime) > 1000
		iWarpVehTime = GET_GAME_TIMER()
	ENDIF
	
	RETURN TO_FLOAT(GET_GAME_TIMER() - iWarpVehTime)/1000
	
ENDFUNC

FUNC VECTOR GET_OFFSET_POSITION_FOR_WARP_VEHICLE(INT i)
	
	VECTOR vWarpVehPos
	FLOAT fOffset = INTERP_FLOAT(0.0, fFarPoint, GET_WARP_VEHICLE_INTERP_ALPHA(), INTERPTYPE_ACCEL)
	
	IF DOES_ENTITY_EXIST(checkpointVehicles[i])
		vWarpVehPos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(checkpointVehicles[i], <<0.0, fOffset, 0.0>>)
	ELSE
		vWarpVehPos = GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(sCurrentVarsStruct.vCoronaPos, sCurrentVarsStruct.fCreationHeading, <<0.0, fOffset, 0.0>>)
	ENDIF
	
	RETURN vWarpVehPos
	
ENDFUNC

PROC MOVE_ANY_WARP_VEHICLES(INT i)	
	IF WAS_LAST_CHECKPOINT_A_WARP(sFMMCmenu)
	AND sCurrentVarsStruct.bAreaIsGoodForPlacement
		IF NOT DOES_ENTITY_EXIST(warpVehicles[i])
			warpVehicles[i] = CREATE_VEHICLE(mnRaceCar, GET_OFFSET_POSITION_FOR_WARP_VEHICLE(i), sCurrentVarsStruct.fCreationHeading)
			PRINTLN("[RACE CREATOR] Creating warpVehicles[",i,"]")
			IF IS_ENTITY_ALIVE(warpVehicles[i])
				SET_ENTITY_COLLISION(warpVehicles[i], FALSE)
			ENDIF
		ELSE
			SET_ENTITY_COORDS(warpVehicles[i], GET_OFFSET_POSITION_FOR_WARP_VEHICLE(i), FALSE)
			SET_ENTITY_ROTATION(warpVehicles[i], GET_ENTITY_ROTATION(checkpointVehicles[i]))
		ENDIF
	ELSE
		IF DOES_ENTITY_EXIST(warpVehicles[i])
			DELETE_VEHICLE(warpVehicles[i])
		ENDIF
	ENDIF
ENDPROC

PROC SET_CHECKPOINT_VEHICLE_ALPHA_AND_COLOURS(VEHICLE_INDEX viCar, INT iColour, INT iAlpha)
	
	IF iColour > -1
		SET_VEHICLE_COLOURS(viCar, iColour, iColour)
	ENDIF
	
	IF iAlpha = 256
		RESET_ENTITY_ALPHA(viCar)
	ELSE
		SET_ENTITY_ALPHA(viCar, iAlpha, FALSE)
	ENDIF
	
ENDPROC

PROC SET_RESPAWN_VEHICLE_COLOURS(INT i, INT iColour, INT iAlpha)
	
	IF DOES_ENTITY_EXIST(checkpointVehicles[i])
		SET_CHECKPOINT_VEHICLE_ALPHA_AND_COLOURS(checkpointVehicles[i], iColour, iAlpha)
	ENDIF
	
	IF DOES_ENTITY_EXIST(warpVehicles[i])
	AND IS_ENTITY_ALIVE(warpVehicles[i])
		
		INT iProgrssiveAlpha = FLOOR(INTERP_FLOAT(TO_FLOAT(iAlpha), 50.0, GET_WARP_VEHICLE_INTERP_ALPHA(), INTERPTYPE_ACCEL))
		IF fWarpFailDist[i] < fFarPoint
			FLOAT fFailAlpha = (1/fFarPoint)*fWarpFailDist[i]
			IF fFailAlpha < GET_WARP_VEHICLE_INTERP_ALPHA()
				iProgrssiveAlpha = 0
			ENDIF
		ENDIF
		
		IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
			iProgrssiveAlpha = 90 //Don't do the fade out when on the ground due to visual glitches
		ENDIF
		
		SET_CHECKPOINT_VEHICLE_ALPHA_AND_COLOURS(warpVehicles[i], iColour, iProgrssiveAlpha)
	ENDIF
	
ENDPROC

PROC UPDATE_RACE_FOR_SPECIAL_VEHICLE(BOOL bWater)
	
	IF NOT IS_TRANSFORM_RACE()
		TURN_OFF_ALL_VEHICLES()
		SET_BIT(g_FMMC_STRUCT.iRaceClassBitSet,FMMC_VEHICLE_CLASS_SPECIAL)
		IF bWater
			SET_BIT(g_FMMC_STRUCT.iAvailDLCVehicleBS[FMMC_VEHICLE_CLASS_SPECIAL][GET_LONG_BITSET_INDEX(0)], GET_LONG_BITSET_BIT(0))	//turn on the blazer aqua
			IF DOES_RACE_HAVE_AIR_CHECKPOINTS()	
				DELETE_AIR_CHECKPOINTS()
			ENDIF
		ELSE //it's got air checkpoints
			SET_BIT(g_FMMC_STRUCT.iAvailDLCVehicleBS[FMMC_VEHICLE_CLASS_SPECIAL][GET_LONG_BITSET_INDEX(1)], GET_LONG_BITSET_BIT(1))	//turn on the ruiner
			IF DOES_RACE_HAVE_WATER_CHECKPOINTS()	
				DELETE_WATER_CHECKPOINTS()
			ENDIF
		ENDIF
		SET_RACE_CLASS(FMMC_VEHICLE_CLASS_SPECIAL)
		GET_AVAILABLE_DEFAULT_VEHICLE_FROM_AVAILABLE_ONES_IN_CLASS(GET_SELECTION_MAX_DLC_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iRaceClass))
		mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
		PRINTLN(" - 23 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
		DELETE_CHECKPOINT_RESPAWN_VEHICLES()
		IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
		AND sFMMCMenu.iSelectedEntity != 0
			DELETE_STARTING_GRID_VEHICLES()
			SET_BIT(iLocalBitSet,bMakeNewGridNeeded)
		ENDIF
	ENDIF
	
ENDPROC

FUNC BOOL WILL_THIS_CHECKPOINT_CHANGE_RACE_TYPE()
	
	IF NOT FMMC_IS_ROCKSTAR_DEV()
		IF IS_GROUND_RACE_CREATOR()
			IF IS_CURRENT_CHECKPOINT_WATER(sFMMCmenu)
			AND NOT IS_SPECIAL_VEHICLE_SEA_RACE()
			AND NOT IS_TRANSFORM_RACE()
			AND NOT IS_SPECIAL_VEHICLE_STROMBERG_RACE()
			AND NOT IS_SPECIAL_VEHICLE_DELUXO_RACE()
				sFMMCMenu.sWarningMessage = "SR_VWAR_WCP"
				RETURN TRUE
			ELIF IS_CURRENT_CHECKPOINT_AIR(sFMMCmenu)
			AND NOT IS_SPECIAL_VEHICLE_RUINER_RACE()
			AND NOT IS_TRANSFORM_RACE()
			AND NOT IS_SPECIAL_VEHICLE_THRUSTER_RACE()
			AND NOT IS_SPECIAL_VEHICLE_DELUXO_RACE()
			AND NOT IS_SPECIAL_VEHICLE_OPPRESSOR_RACE()
				sFMMCMenu.sWarningMessage = "SR_VWAR_ACP"
				RETURN TRUE
			ENDIF
		ENDIF	
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

PROC SETUP_CURRENT_CHECKPOINT_FOR_LAND()
	IF IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu) != bCachedCheckpointCircular
		SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, bCachedCheckpointCircular)
	ENDIF
	SET_CURRENT_CHECKPOINT_AIR(sFMMCMenu, FALSE)
	SET_CURRENT_CHECKPOINT_WATER(sFMMCMenu, FALSE)
	SET_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu, FALSE)
	IF g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
		sFMMCMenu.iCurrentCheckpointPassState = -1
		g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
	ENDIF
ENDPROC

PROC SETUP_CURRENT_CHECKPOINT_FOR_SEA()
	IF IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu) != bCachedCheckpointCircular
		SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, bCachedCheckpointCircular)
	ENDIF
	SET_CURRENT_CHECKPOINT_WATER(sFMMCMenu, TRUE)
	SET_CURRENT_CHECKPOINT_AIR(sFMMCMenu, FALSE)
	SET_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu, FALSE)
	IF g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
		sFMMCMenu.iCurrentCheckpointPassState = -1
		g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
	ENDIF
ENDPROC

PROC SETUP_CURRENT_CHECKPOINT_FOR_AIR()
	SET_CURRENT_CHECKPOINT_AIR(sFMMCMenu, TRUE)
	SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, TRUE)
	SET_CURRENT_CHECKPOINT_WATER(sFMMCMenu, FALSE)
	SET_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu, FALSE)
ENDPROC

PROC SETUP_CURRENT_CHECKPOINT_FOR_UNDERWATER()
	SET_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu, TRUE)
	SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, TRUE)
	SET_CURRENT_CHECKPOINT_AIR(sFMMCMenu, FALSE)
	SET_CURRENT_CHECKPOINT_WATER(sFMMCMenu, FALSE)
	IF g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
	OR g_FMMC_Struct.iCheckpointFunctionality = ciTRANSFORM_CHECKPOINT
		sFMMCMenu.iCurrentCheckpointPassState = -1
		sFMMCmenu.iCurrentCheckpointTransform = -1
		g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
	ENDIF
	
ENDPROC

PROC SET_CURRENT_CHECKPOINT_CREATION_STAGE(INT iNewState)
	DEBUG_PRINTCALLSTACK()
	iCheckpointCreationStage = iNewState
	PRINTLN("SET_CURRENT_CHECKPOINT_CREATION_STAGE - State now set to ", iCheckpointCreationStage)
ENDPROC

PROC CHANGE_CHECKPOINT_PLACEMENT_TYPE(INT iNewPlacementType, BOOL bStartingGrid = FALSE)
	
	PRINTLN("CHANGE_CHECKPOINT_PLACEMENT_TYPE: ", iNewPlacementType)
	IF IS_AIR_RACE_CREATOR()
		g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_AIR
	ENDIF
	
	IF IS_TRANSFORM_RACE()
	OR IS_SPECIAL_VEHICLE_RACE()
	OR IS_TARGET_ASSAULT_RACE()
		
		IF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_LAND
		OR g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_WATER
			bCachedCheckpointCircular = IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu)
		ENDIF
		
		g_FMMC_STRUCT.iCheckpointPlacementType = iNewPlacementType
		
		IF NOT FMMC_IS_ROCKSTAR_DEV()
			sFMMCMenu.fCheckpointRespawnHeightOffset = 0
			sFMMCMenu.fCheckpointRespawnOffset = 0
		ENDIF
	
		IF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_LAND
			SETUP_CURRENT_CHECKPOINT_FOR_LAND()
			
		ELIF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_WATER
			SETUP_CURRENT_CHECKPOINT_FOR_SEA()
			
		ELIF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_AIR
			SETUP_CURRENT_CHECKPOINT_FOR_AIR()
			
		ELIF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_UNDERWATER
			SETUP_CURRENT_CHECKPOINT_FOR_UNDERWATER()
			
		ENDIF
		
		//Delete the checkpoint vehicles if the checkpoint type has changed so they can be recreated with proper respawn offsets
		IF bStartingGrid
			DELETE_STARTING_GRID_VEHICLES()
			SET_BIT(iLocalBitSet,bMakeNewGridNeeded)
		ELSE
			DELETE_CHECKPOINT_RESPAWN_VEHICLES()
		ENDIF
		
		REFRESH_MENU(sFMMCmenu)
		
		SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
	ENDIF
	
	sFMMCMenu.iCurrentAxis = FREE_ROTATION_NORMAL
	
ENDPROC

PROC MAINTAIN_CHECKPOINT_PLACEMENT_TYPE(BOOL bStartingGrid = FALSE)
	
	INT iDetectedPlacementType
	FLOAT realHeight = 0.0
	
	VECTOR vPlayerPos = GET_ENTITY_COORDS(PLAYER_PED_ID())
	FLOAT fWaterHeight = 0.0
	GET_WATER_HEIGHT(vPlayerPos, fWaterHeight)
	
	GET_GROUND_Z_FOR_3D_COORD(sCurrentVarsStruct.vCoronaPos, realHeight, TRUE)
	realHeight = sCurrentVarsStruct.vCoronaPos.z - realheight
	
	
	IF sFMMCmenu.fCreationHeightIncrease > 0.0
	AND realHeight > 5.0
	OR (IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround) AND GET_ENTITY_HEIGHT_ABOVE_GROUND(PLAYER_PED_ID()) > 5.0 AND vPlayerPos.z > fWaterHeight)
		//TEXT_LABEL_63 tlDebugText = "iDetectedPlacementType: "
		//tlDebugText += " AIR"
		//DRAW_DEBUG_TEXT_2D(tlDebugText, <<0.5, 0.25, 0.5>>)
		
		iDetectedPlacementType = ciCHECKPOINT_PLACEMENT_AIR
	ELIF IS_CORONA_UNDERWATER()
		iDetectedPlacementType = ciCHECKPOINT_PLACEMENT_UNDERWATER
	ELIF IS_CHECK_POINT_ON_WATER(sCurrentVarsStruct)
		//TEXT_LABEL_63 tlDebugText = "iDetectedPlacementType: "
		//tlDebugText += " WATER"
		//DRAW_DEBUG_TEXT_2D(tlDebugText, <<0.5, 0.25, 0.5>>)
		
		iDetectedPlacementType = ciCHECKPOINT_PLACEMENT_WATER
	ELSE
		//TEXT_LABEL_63 tlDebugText = "iDetectedPlacementType: "
		//tlDebugText += " Land"
		//DRAW_DEBUG_TEXT_2D(tlDebugText, <<0.5, 0.25, 0.5>>)
		
		iDetectedPlacementType = ciCHECKPOINT_PLACEMENT_LAND
	ENDIF

	IF g_FMMC_STRUCT.iCheckpointPlacementType != iDetectedPlacementType
		CHANGE_CHECKPOINT_PLACEMENT_TYPE(iDetectedPlacementType, bStartingGrid)
	ENDIF
	
	IF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_LAND
	AND (IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu) OR IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu) OR IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu))
		SETUP_CURRENT_CHECKPOINT_FOR_LAND()
		
	ELIF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_WATER
	AND NOT IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu)
		SETUP_CURRENT_CHECKPOINT_FOR_SEA()
		
	ELIF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_AIR
	AND NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
		SETUP_CURRENT_CHECKPOINT_FOR_AIR()
		
	ELIF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_UNDERWATER
	AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu)
		SETUP_CURRENT_CHECKPOINT_FOR_UNDERWATER()
		
	ENDIF
	
ENDPROC

FUNC BOOL DO_MODELS_HAVE_A_SUBSTANTIAL_SIZE_DIFFERENCE(MODEL_NAMES mnA, MODEL_NAMES mnB)
	
	VECTOR vSizeMinA, vSizeMinB, vSizeMaxA, vSizeMaxB
	VECTOR vSizeA, vSizeB
	
	GET_MODEL_DIMENSIONS(mnA, vSizeMinA, vSizeMaxA)
	GET_MODEL_DIMENSIONS(mnB, vSizeMinB, vSizeMaxB)
	
	vSizeA = (vSizeMaxA - vSizeMinA)
	vSizeB = (vSizeMaxB - vSizeMinB)
	
	PRINTLN("[LM-MM] DO_MODELS_HAVE_A_SUBSTANTIAL_SIZE_DIFFERENCE a: ", ABSF(VDIST2(vSizeA, vSizeB)))
	PRINTLN("[LM-MM] DO_MODELS_HAVE_A_SUBSTANTIAL_SIZE_DIFFERENCE b: ", (g_sMPTunables.fRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_THRESHOLD * g_sMPTunables.fRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_THRESHOLD))
	
	IF ABSF(VDIST2(vSizeA, vSizeB)) > (g_sMPTunables.fRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_THRESHOLD * g_sMPTunables.fRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_THRESHOLD)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED()
	#IF IS_DEBUG_BUILD 
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_DIVIDE)
			DRAW_DEBUG_TEXT_2D("PRESSED / ", <<0.25, 0.25, 0.25>>)
			IF NOT bDebugShowCPModels
				bDebugShowCPModels = TRUE
				SET_DEBUG_LINES_AND_SPHERES_DRAWING_ACTIVE(bDebugShowCPModels)
			ELSE
				IF NOT bDebugShowCPModelsSecondary
					bDebugShowCPModelsSecondary = TRUE
				ELSE
					bDebugShowCPModels = FALSE
					bDebugShowCPModelsSecondary = FALSE
				ENDIF
			ENDIF
		ENDIF
		BOOL bLobbyVeh
		BOOL bLobbyVehSec
	#ENDIF
	
	INT iCheckpoint	
	FOR iCheckpoint = 0 TO GET_FMMC_MAX_NUM_CHECKPOINTS()-1
		PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - iCheckpoint: ", iCheckpoint)
		#IF IS_DEBUG_BUILD 
			IF sCheckpointStruct.mnDrivingCached[iCheckpoint] != DUMMY_MODEL_FOR_SCRIPT
				PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - mnDrivingCached: ", GET_MODEL_NAME_FOR_DEBUG(sCheckpointStruct.mnDrivingCached[iCheckpoint]))
			ENDIF
			IF sCheckpointStruct.mnDrivingNew[iCheckpoint] != DUMMY_MODEL_FOR_SCRIPT
				PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - mnDrivingNew: ", GET_MODEL_NAME_FOR_DEBUG(sCheckpointStruct.mnDrivingNew[iCheckpoint]))
			ENDIF
		#ENDIF
		IF sCheckpointStruct.mnDrivingCached[iCheckpoint] != sCheckpointStruct.mnDrivingNew[iCheckpoint]
			PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - Primary - Model Name Difference...")
			
			IF IS_MODEL_VALID(sCheckpointStruct.mnDrivingCached[iCheckpoint])
			AND IS_MODEL_VALID(sCheckpointStruct.mnDrivingNew[iCheckpoint])
				IF DO_MODELS_HAVE_A_SUBSTANTIAL_SIZE_DIFFERENCE(sCheckpointStruct.mnDrivingCached[iCheckpoint], sCheckpointStruct.mnDrivingNew[iCheckpoint])
					IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT) // this check can be removed if we want players to have to replace all points so that they have valid spawn locations.
						PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - Primary - Model Size difference IS big enough to warrant a replace")
						SET_BIT(sCheckpointStruct.iCheckpointNeedsReplacingBS[GET_LONG_BITSET_INDEX(iCheckpoint)], GET_LONG_BITSET_BIT(iCheckpoint))
						CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT)
						
					ELSE
						PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - Primary - Model Size difference IS big enough to warrant a replace But we won't for now as it's not a warp destination.")
						sCheckpointStruct.mnDrivingCached[iCheckpoint] = sCheckpointStruct.mnDrivingNew[iCheckpoint]
						CLEAR_BIT(sCheckpointStruct.iCheckpointNeedsReplacingBS[GET_LONG_BITSET_INDEX(iCheckpoint)], GET_LONG_BITSET_BIT(iCheckpoint))
					ENDIF
				ELSE
					PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - Primary - Model Size difference is NOT big enough to warrant a replace")
					sCheckpointStruct.mnDrivingCached[iCheckpoint] = sCheckpointStruct.mnDrivingNew[iCheckpoint]
					CLEAR_BIT(sCheckpointStruct.iCheckpointNeedsReplacingBS[GET_LONG_BITSET_INDEX(iCheckpoint)], GET_LONG_BITSET_BIT(iCheckpoint))
				ENDIF
			ENDIF
			
			IF sCheckpointStruct.mnDrivingCached[iCheckpoint] = DUMMY_MODEL_FOR_SCRIPT
				PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - Primary - Cache was not assigned yet. Assigning")
				sCheckpointStruct.mnDrivingCached[iCheckpoint] = sCheckpointStruct.mnDrivingNew[iCheckpoint]
			ENDIF
		ENDIF
		
		IF sCheckpointStruct.mnDrivingCachedSec[iCheckpoint] != sCheckpointStruct.mnDrivingNewSec[iCheckpoint]
			PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - Secondary - Model Name Difference...")
			
			IF IS_MODEL_VALID(sCheckpointStruct.mnDrivingCachedSec[iCheckpoint])
			AND IS_MODEL_VALID(sCheckpointStruct.mnDrivingNewSec[iCheckpoint])
				IF DO_MODELS_HAVE_A_SUBSTANTIAL_SIZE_DIFFERENCE(sCheckpointStruct.mnDrivingCachedSec[iCheckpoint], sCheckpointStruct.mnDrivingNewSec[iCheckpoint])
					IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT_SECONDARY) // this check can be removed if we want players to have to replace all points so that they have valid spawn locations.
						PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - Secondary - Model Size difference IS big enough to warrant a replace")
						SET_BIT(sCheckpointStruct.iCheckpointNeedsReplacingBSSec[GET_LONG_BITSET_INDEX(iCheckpoint)], GET_LONG_BITSET_BIT(iCheckpoint))
					 	CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT_SECONDARY)			
					ELSE
						PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - Secondary - Model Size difference IS big enough to warrant a replace But we won't for now as it's not a warp destination.")
						sCheckpointStruct.mnDrivingCached[iCheckpoint] = sCheckpointStruct.mnDrivingNew[iCheckpoint]
						CLEAR_BIT(sCheckpointStruct.iCheckpointNeedsReplacingBSSec[GET_LONG_BITSET_INDEX(iCheckpoint)], GET_LONG_BITSET_BIT(iCheckpoint))
					ENDIF
				ELSE
					PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - Secondary - Model Size difference is NOT big enough to warrant a replace")
					sCheckpointStruct.mnDrivingCached[iCheckpoint] = sCheckpointStruct.mnDrivingNew[iCheckpoint]
					CLEAR_BIT(sCheckpointStruct.iCheckpointNeedsReplacingBSSec[GET_LONG_BITSET_INDEX(iCheckpoint)], GET_LONG_BITSET_BIT(iCheckpoint))
				ENDIF
			ENDIF
			
			IF sCheckpointStruct.mnDrivingCachedSec[iCheckpoint] = DUMMY_MODEL_FOR_SCRIPT
				PRINTLN("[LM-MM][PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED] - Secondary - Cache was not assigned yet. Assigning")
				sCheckpointStruct.mnDrivingCachedSec[iCheckpoint] = sCheckpointStruct.mnDrivingNewSec[iCheckpoint]
			ENDIF
		ENDIF
		
		#IF IS_DEBUG_BUILD 
			IF g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointTransformIndexSecondary = 0
			AND sCheckpointStruct.mnDrivingNewSec[iCheckpoint] = EMPEROR
				bLobbyVehSec = TRUE
			ELIF sCheckpointStruct.mnDrivingNewSec[iCheckpoint] != EMPEROR
				bLobbyVehSec = FALSE
			ENDIF
			
			IF g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointTransformIndex = 0
			AND sCheckpointStruct.mnDrivingNew[iCheckpoint] = EMPEROR
				bLobbyVeh = TRUE
			ELIF sCheckpointStruct.mnDrivingNew[iCheckpoint] != EMPEROR
				bLobbyVeh = FALSE
			ENDIF
			
			IF bDebugShowCPModelsSecondary
			OR bDebugShowCPModels
				IF iCheckpoint = 0
					DRAW_RECT(0.62, 0.425, 0.005, 0.7, 150,50,0, 150)
				ENDIF
			ENDIF
			
			IF bDebugShowCPModelsSecondary
				FLOAT fInc = (0.012*(iCheckpoint+1))
				FLOAT fIncX = 0.06
				TEXT_LABEL_31 tl31 = "SCP: "
				TEXT_LABEL_63 tl63CacheA = "mnCache: "
				TEXT_LABEL_63 tl63CacheB
				TEXT_LABEL_63 tl63NewA = "mnNew: "
				TEXT_LABEL_63 tl63NewB
				IF NOT bLobbyVehSec
					tl63CacheB = GET_MODEL_NAME_FOR_DEBUG(sCheckpointStruct.mnDrivingCachedSec[iCheckpoint])		
					tl63NewB = GET_MODEL_NAME_FOR_DEBUG(sCheckpointStruct.mnDrivingNewSec[iCheckpoint])
				ELSE
					tl63CacheB = GET_MODEL_NAME_FOR_DEBUG(sCheckpointStruct.mnDrivingCachedSec[iCheckpoint])
					IF sCheckpointStruct.mnDrivingCachedSec[iCheckpoint] = EMPEROR
						tl63CacheB = "LobbyVeh"
					ENDIF
					tl63NewB = GET_MODEL_NAME_FOR_DEBUG(sCheckpointStruct.mnDrivingNewSec[iCheckpoint])
					IF sCheckpointStruct.mnDrivingNewSec[iCheckpoint] = EMPEROR
						tl63NewB = "LobbyVeh"
					ENDIF
				ENDIF
				tl31 += iCheckpoint
				IF iCheckpoint >= 60
					fIncX += 0.33
					fInc -= (0.012*60)
				ENDIF
				
				IF IS_THIS_A_WARPING_CHECKPOINT(iCheckpoint, TRUE)
					DRAW_DEBUG_TEXT_2D("W", <<0.2375+fIncX, 0.07+fInc, 0.07+fInc>>)
				ENDIF
				
				DRAW_DEBUG_TEXT_2D(tl31, <<0.25+fIncX, 0.07+fInc, 0.07+fInc>>)
				
				DRAW_DEBUG_TEXT_2D(tl63CacheA, <<0.30+fIncX, 0.07+fInc, 0.07+fInc>>)
				DRAW_DEBUG_TEXT_2D(tl63CacheB, <<0.35+fIncX, 0.07+fInc, 0.07+fInc>>)
				
				DRAW_DEBUG_TEXT_2D(tl63NewA, <<0.45+fIncX, 0.07+fInc, 0.07+fInc>>, DEFAULT, DEFAULT, DEFAULT, 150)
				DRAW_DEBUG_TEXT_2D(tl63NewB, <<0.50+fIncX, 0.07+fInc, 0.07+fInc>>, DEFAULT, DEFAULT, DEFAULT, 150)
			ELIF bDebugShowCPModels			
				FLOAT fInc = (0.012*(iCheckpoint+1))
				FLOAT fIncX = 0.06
				TEXT_LABEL_31 tl31 = "CP: "
				TEXT_LABEL_63 tl63CacheA = "mnCache: "
				TEXT_LABEL_63 tl63CacheB
				TEXT_LABEL_63 tl63NewA = "mnNew: "
				TEXT_LABEL_63 tl63NewB
				IF NOT bLobbyVeh
					tl63CacheB = GET_MODEL_NAME_FOR_DEBUG(sCheckpointStruct.mnDrivingCached[iCheckpoint])			
					tl63NewB = GET_MODEL_NAME_FOR_DEBUG(sCheckpointStruct.mnDrivingNew[iCheckpoint])
				ELSE
					bLobbyVeh = TRUE
					tl63CacheB = GET_MODEL_NAME_FOR_DEBUG(sCheckpointStruct.mnDrivingCached[iCheckpoint])
					IF sCheckpointStruct.mnDrivingCached[iCheckpoint] = EMPEROR
						tl63CacheB = "LobbyVeh"
					ENDIF
					tl63NewB = GET_MODEL_NAME_FOR_DEBUG(sCheckpointStruct.mnDrivingNew[iCheckpoint])
					IF sCheckpointStruct.mnDrivingNew[iCheckpoint] = EMPEROR
						tl63NewB = "LobbyVeh"
					ENDIF
				ENDIF
				
				tl31 += iCheckpoint
				IF iCheckpoint >= 60
					fIncX += 0.33
					fInc -= (0.012*60)
				ENDIF
				
				IF IS_THIS_A_WARPING_CHECKPOINT(iCheckpoint, FALSE)
					DRAW_DEBUG_TEXT_2D("W", <<0.2375+fIncX, 0.07+fInc, 0.07+fInc>>)
				ENDIF
				
				DRAW_DEBUG_TEXT_2D(tl31, <<0.25+fIncX, 0.07+fInc, 0.07+fInc>>)
				
				DRAW_DEBUG_TEXT_2D(tl63CacheA, <<0.30+fIncX, 0.07+fInc, 0.07+fInc>>)
				DRAW_DEBUG_TEXT_2D(tl63CacheB, <<0.35+fIncX, 0.07+fInc, 0.07+fInc>>)
				
				DRAW_DEBUG_TEXT_2D(tl63NewA, <<0.45+fIncX, 0.07+fInc, 0.07+fInc>>, DEFAULT, DEFAULT, DEFAULT, 150)
				DRAW_DEBUG_TEXT_2D(tl63NewB, <<0.50+fIncX, 0.07+fInc, 0.07+fInc>>, DEFAULT, DEFAULT, DEFAULT, 150)
			ENDIF
		#ENDIF
	ENDFOR
ENDPROC

FUNC FLOAT GET_MULTIPLIER_DISTANCE(INT iCheckpointNum, BOOL bSecondary)
	
	FLOAT fDistance, fScaleMultiplier
	
	IF bSecondary = (sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
		fDistance = 20.0
	ELSE
		fDistance = 10.0
	ENDIF
	
	INT iLastCheckpoint = iCheckpointNum-1
	IF iCheckpointNum >= 0
		IF IS_THIS_A_WARPING_CHECKPOINT(iCheckpointNum, bSecondary)
			fDistance += 11.0
		ENDIF
	ENDIF	
	IF iLastCheckpoint >= 0
		IF IS_THIS_A_WARPING_CHECKPOINT(iLastCheckpoint, bSecondary)
			fDistance += 11.0
		ENDIF
	ENDIF
	
	IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
	AND sFMMCMenu.iSelectedEntity = 0
		fDistance = 9.0
	ENDIF
	
	FLOAT fCheckpointScale = GET_CHECKPOINT_SCALE(iCheckpointNum, bSecondary)
	
	IF IS_CURRENT_CHECKPOINT_AIR(sFMMCmenu)
	OR IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu)
	OR (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_AIR_SECONDARY) AND bSecondary)
	OR (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_AIR) AND !bSecondary)
	OR (fCheckpointScale != 1.0 AND FMMC_IS_ROCKSTAR_DEV())
		IF g_FMMC_STRUCT.iCheckpointPlacementType != ciCHECKPOINT_PLACEMENT_LAND
			fScaleMultiplier = (sFMMCmenu.fCurrentCheckpointScale*2)
			
			IF GET_CHECKPOINT_SCALE(iCheckpointNum, bSecondary) > fScaleMultiplier
				fScaleMultiplier = fCheckpointScale
			ENDIF
			IF fScaleMultiplier > 0
				fDistance *= fScaleMultiplier
			ENDIF
		ENDIF
	ENDIF
	
	RETURN fDistance*fDistance
ENDFUNC

FUNC BOOL FAR_ENOUGH_AWAY_FROM_ANY_CHECKPOINT(INT iCheckpointNum)
	
	INT i
	FLOAT fDistance1, fDistance2
	
	VECTOR vCheckpointPos = sCurrentVarsStruct.vCoronaPos
	
	IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
		vCheckpointPos = GET_ENTITY_COORDS(PLAYER_PED_ID())
	ENDIF
	
	IF IS_AIR_RACE_CREATOR()
		FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints
			IF NOT FMMC_IS_ROCKSTAR_DEV()
				IF GET_DISTANCE_BETWEEN_COORDS(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, vCheckpointPos) < 100.0
					IF i != iCheckpointNum
						PRINTLN("[SET_THE_PLACEMENT_FAIL_AS_THIS_REASON] Distance for real - 5726")
						SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bLocalReasonFail)
						RETURN FALSE
					ENDIF
				ENDIF
			ENDIF
		ENDFOR
	ELSE
		FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints
			
			fDistance1 = GET_MULTIPLIER_DISTANCE(i, FALSE)*2
			fDistance2 = GET_MULTIPLIER_DISTANCE(i, TRUE)*2
			
			IF VDIST2(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, vCheckpointPos) < fDistance1
				IF i != iCheckpointNum
				OR sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
					PRINTLN("[SET_THE_PLACEMENT_FAIL_AS_THIS_REASON] Distance for real (2)- 5742")
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bLocalReasonFail)
					RETURN FALSE
				ENDIF
			ENDIF
			IF VDIST2(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary, vCheckpointPos) < fDistance2
				IF i != iCheckpointNum
				OR sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
					PRINTLN("[SET_THE_PLACEMENT_FAIL_AS_THIS_REASON] Distance for real (3) - 5750")
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bLocalReasonFail)
					RETURN FALSE
				ENDIF
			ENDIF
		ENDFOR
				
		IF IS_TRANSFORM_RACE()
			IF iCheckpointNum > 0
				IF FLAT_VDIST2(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum-1].vCheckPoint, vCheckpointPos) < (GET_MULTIPLIER_DISTANCE(iCheckpointNum-1, FALSE))
					PRINTLN("[SET_THE_PLACEMENT_FAIL_AS_THIS_REASON] Distance for real (4) - 5761")
					RETURN FALSE
				ENDIF
				IF FLAT_VDIST2(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, vCheckpointPos) < (GET_MULTIPLIER_DISTANCE(iCheckpointNum, FALSE))
					PRINTLN("[SET_THE_PLACEMENT_FAIL_AS_THIS_REASON] Distance for real (5) - 5765")
					RETURN FALSE
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	RETURN TRUE
	
ENDFUNC

PROC DO_DISTANCE_FROM_LAST_CHECKPOINT(INT iCheckpointNum)

	CLEAR_BIT(iHelpBitSet,biDistanceFail)
		
	IF NOT FMMC_IS_ROCKSTAR_DEV()
		IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
			IF NOT FAR_ENOUGH_AWAY_FROM_ANY_CHECKPOINT(iCheckpointNum)			
				SET_BIT(iHelpBitSet,biDistanceFail)
				SET_BIT(iHelpBitSet,biPlacementFail)
			ENDIF
		ENDIF
	ENDIF
	
ENDPROC

FUNC BOOL FAR_ENOUGH_FROM_STARTING_CHECKPOINTS()
	
	IF FLAT_VDIST2(g_FMMC_STRUCT.sPlacedCheckpoint[1].vCheckPoint, sCurrentVarsStruct.vCoronaPos) < (GET_MULTIPLIER_DISTANCE(1, FALSE)*1.5)
	OR FLAT_VDIST2(g_FMMC_STRUCT.sPlacedCheckpoint[2].vCheckPoint, sCurrentVarsStruct.vCoronaPos) < (GET_MULTIPLIER_DISTANCE(2, FALSE)*1.5)		
		RETURN FALSE
	ENDIF
	IF FLAT_VDIST2(g_FMMC_STRUCT.sPlacedCheckpoint[1].vCheckPointSecondary, sCurrentVarsStruct.vCoronaPos) < (GET_MULTIPLIER_DISTANCE(1, TRUE)*1.5)
	OR FLAT_VDIST2(g_FMMC_STRUCT.sPlacedCheckpoint[2].vCheckPointSecondary, sCurrentVarsStruct.vCoronaPos) < (GET_MULTIPLIER_DISTANCE(2, TRUE)*1.5)		
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
ENDFUNC

PROC DO_DISTANCE_FROM_FIRST_CHECKPOINT()

	CLEAR_BIT(iHelpBitSet,biDistanceFail)
		
	IF NOT FMMC_IS_ROCKSTAR_DEV()
		IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
			IF NOT FAR_ENOUGH_FROM_STARTING_CHECKPOINTS()
				SET_BIT(iHelpBitSet,biDistanceFail)
				SET_BIT(iHelpBitSet,biPlacementFail)
			ENDIF
		ENDIF
	ENDIF
	
ENDPROC

FUNC BOOL FAR_ENOUGH_FROM_STARTING_GRID()
	
	IF FLAT_VDIST2(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, sCurrentVarsStruct.vCoronaPos) < (GET_MULTIPLIER_DISTANCE(0, FALSE)*1.5)
		RETURN FALSE
	ENDIF
	IF FLAT_VDIST2(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, sCurrentVarsStruct.vCoronaPos) < (GET_MULTIPLIER_DISTANCE(0, TRUE)*1.5)
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
ENDFUNC

PROC DO_DISTANCE_FROM_STARTING_GRID()

	CLEAR_BIT(iHelpBitSet,biDistanceFail)
		
	IF NOT FMMC_IS_ROCKSTAR_DEV()
		IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
			IF NOT FAR_ENOUGH_FROM_STARTING_GRID()
				SET_BIT(iHelpBitSet,biDistanceFail)
				SET_BIT(iHelpBitSet,biPlacementFail)
			ENDIF
		ENDIF
	ENDIF
	
ENDPROC

PROC DO_STARTING_GRID_CREATION()

	IF IS_SPECIAL_VEHICLE_RACE()
	OR IS_TRANSFORM_RACE()
	OR IS_TARGET_ASSAULT_RACE()
		MAINTAIN_CHECKPOINT_PLACEMENT_TYPE()
	ELIF IS_AIR_RACE_CREATOR()
		IF g_FMMC_STRUCT.iCheckpointPlacementType != ciCHECKPOINT_PLACEMENT_AIR
			CHANGE_CHECKPOINT_PLACEMENT_TYPE(ciCHECKPOINT_PLACEMENT_AIR)
		ENDIF
	ENDIF
	
	IF IS_TRANSFORM_RACE()
	AND sFMMCmenu.iCurrentCheckpointTransform = -1
	AND NOT FMMC_IS_ROCKSTAR_DEV()
		sFMMCmenu.iCurrentCheckpointTransform = 0
	ENDIF
	
	IF sFMMCMenu.iSelectedEntity = 0
	AND sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
		IF NOT IS_BIT_SET(iHelpBitSet, biEditingCheckPoint)
			
			vTempStoreVec = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint //Store original vector
			vTempHeight = g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointHeight //Store original float
			fTempHed = g_FMMC_STRUCT.fRaceStartHeading
			iEditedGridPlayers = g_FMMC_STRUCT.iNumParticipants
			iEditedGridClass = g_FMMC_STRUCT.iRaceClass
			iEditedGridSize	= g_FMMC_STRUCT.iGridType
			fEditedGridWidth = g_FMMC_STRUCT.fGridWidth
			sFMMCmenu.fCreationHeightIncrease = g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointHeight
			sFMMCmenu.iStartingGrid_DeluxoOption = g_FMMC_STRUCT.iStartingGrid_DeluxoOption
			sFMMCmenu.iCurrentCheckpoint_DeluxoOption = g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckPoint_DeluxoOption
			sFMMCmenu.iCurrentCheckpoint_StrombergOption = g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckPoint_StrombergOption
			sFMMCmenu.iCurrentCheckpoint_DeluxoOption_Secondary = g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckPoint_DeluxoOption_Secondary
			sFMMCmenu.iCurrentCheckpoint_StrombergOption_Secondary = g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckPoint_StrombergOption_Secondary
			sFMMCmenu.iCurrentCheckpointTransform = g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointTransformIndex
			sFMMCmenu.iCurrentCheckpointBitset = g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointBitset
			sFMMCmenu.iCurrentCheckpointBitsetTwo = g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointBitsetTwo
			PRINTLN("DO_STARTING_GRID_CREATION - sFMMCmenu.iCurrentCheckpointBitset: ", sFMMCmenu.iCurrentCheckpointBitset, " sFMMCmenu.iCurrentCheckpointBitsetTwo: ", sFMMCmenu.iCurrentCheckpointBitsetTwo)
			
			sFMMCmenu.fCurrentCheckpointSuperTallRange = g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckpointSuperTallShrinkRangeSecondary
			
			FLOAT fCheckpointScale = GET_CHECKPOINT_SCALE(0, FALSE)
			PRINTLN("Setting checkpoint scale to ", fCheckpointScale)
			sFMMCmenu.fCurrentCheckpointScale = fCheckpointScale
			
			SET_BIT(iHelpBitSet, biEditingCheckPoint)
			//SET_CURRENT_CHECKPOINT_ROUND(sFMMCmenu, FALSE)
			SET_UP_STARTING_GRID_MENU(sFMMCmenu)
			SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
		ENDIF
	ENDIF
	
	INT i
	
	IF IS_AIR_RACE_CREATOR()
		//FLOAT fHigh = CONVERT_METRES_TO_MILES(sCurrentVarsStruct.vCoronaPos.z) * 5280
		DRAW_GENERIC_SCORE(ROUND(sCurrentVarsStruct.vCoronaPos.z), "FMMC_GHEIGHT", -1, HUD_COLOUR_WHITE, HUDORDER_DONTCARE, FALSE, "FMMC_LENGTHM")
	ENDIF
	
	SWITCH iCheckpointCreationStage
		
		CASE CREATION_STAGE_WAIT
			PRINTLN("CREATION_STAGE_WAIT")
			
			DELETE_CHECKPOINT_RESPAWN_VEHICLES()
			FOR i = 0 TO (g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1)
				sButtonShapeTest[i].bDoStartShapeTest = FALSE
				sButtonShapeTest[i].iGridCheckState = 0
			ENDFOR
			IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				sCurrentVarsStruct.fCreationHeading = GET_ENTITY_HEADING(PLAYER_PED_ID())
				g_FMMC_STRUCT.fRaceStartHeading = sCurrentVarsStruct.fCreationHeading
			ENDIF
			
			IF mnRaceCar != GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
				IF IS_MODEL_VALID(mnRaceCar)
					SET_MODEL_AS_NO_LONGER_NEEDED(mnRaceCar)
				ENDIF
				mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
				PRINTLN(" - 22 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
			ENDIF
			
			g_FMMC_STRUCT.fRaceStartHeading-= ADD_TO_CURRENT_HEADING(fRotationVeloc,TRUE)
			SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_PLACE)
		BREAK
		
		CASE CREATION_STAGE_PLACE
			
			IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
			OR NOT IS_AIR_RACE_CREATOR()
				sCurrentVarsStruct.fCreationHeading -= ADD_TO_CURRENT_HEADING(sCurrentVarsStruct.fRotationVeloc, TRUE)
			ENDIF
			
			IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				IF sCurrentVarsStruct.fRotationVeloc = 0
					IF GET_ENTITY_SPEED(PLAYER_PED_ID()) > 1
					OR IS_AIR_RACE_CREATOR()
						IF sCurrentVarsStruct.fCreationHeading < GET_ENTITY_HEADING(PLAYER_PED_ID())
							IF GET_ENTITY_HEADING(PLAYER_PED_ID()) - sCurrentVarsStruct.fCreationHeading > 180
								sCurrentVarsStruct.fCreationHeading -= 5
							ELSE
								sCurrentVarsStruct.fCreationHeading += 5
							ENDIF
						ELIF sCurrentVarsStruct.fCreationHeading > GET_ENTITY_HEADING(PLAYER_PED_ID())
							IF sCurrentVarsStruct.fCreationHeading - GET_ENTITY_HEADING(PLAYER_PED_ID()) > 180
								sCurrentVarsStruct.fCreationHeading += 5
							ELSE
								sCurrentVarsStruct.fCreationHeading -= 5
							ENDIF
						ENDIF
						IF sCurrentVarsStruct.fCreationHeading > 360
							sCurrentVarsStruct.fCreationHeading -= 360
						ENDIF
						IF sCurrentVarsStruct.fCreationHeading < 0
							sCurrentVarsStruct.fCreationHeading += 360
						ENDIF
						
						IF GET_ENTITY_HEADING(PLAYER_PED_ID()) - sCurrentVarsStruct.fCreationHeading > 0
						AND GET_ENTITY_HEADING(PLAYER_PED_ID()) - sCurrentVarsStruct.fCreationHeading < 10
							sCurrentVarsStruct.fCreationHeading = GET_ENTITY_HEADING(PLAYER_PED_ID())
						ENDIF
						
						IF GET_ENTITY_HEADING(PLAYER_PED_ID()) - sCurrentVarsStruct.fCreationHeading < 0
						AND GET_ENTITY_HEADING(PLAYER_PED_ID()) - sCurrentVarsStruct.fCreationHeading > -10
							sCurrentVarsStruct.fCreationHeading = GET_ENTITY_HEADING(PLAYER_PED_ID())
						ENDIF
					ENDIF
				ENDIF
			ENDIF
			
			g_FMMC_STRUCT.fRaceStartHeading = sCurrentVarsStruct.fCreationHeading
			
			IF AREA_IS_CLEAR_FOR_STARTING_GRID()
				FOR i = 0 To (g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1)	
					sButtonShapeTest[i].bDoStartShapeTest = FALSE
					sButtonShapeTest[i].iGridCheckState = 0
				ENDFOR
			ENDIF
			
			IF NOT GRID_IS_CLOSE_ENOUGH_TO_TRIGGER(sCurrentVarsStruct.vCoronaPos)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				PRINTLN("[SET_THE_PLACEMENT_FAIL_AS_THIS_REASON] setting 5968")
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bLocalReasonFail2)
			ENDIF
			
			IF IS_PUBLIC_ARENA_CREATOR()
			AND NOT IS_VECTOR_IN_INTERIOR_INSTANCE(sCurrentVarsStruct.vCoronaPos, g_ArenaInterior)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bNotInArenaFail)
			ENDIF
			
			DO_DISTANCE_FROM_FIRST_CHECKPOINT()
			PRINTLN("IS_BIT_SET(iHelpBitSet,biDistanceFail)", IS_BIT_SET(iHelpBitSet,biDistanceFail))
			PRINTLN("IS_BIT_SET(iHelpBitSet, biCheckPointInCorona)", IS_BIT_SET(iHelpBitSet, biCheckPointInCorona))
			IF IS_BIT_SET(iHelpBitSet,biDistanceFail)				
				PRINTLN("DO_DISTANCE_FROM_LAST_CHECKPOINT - blocking placement")
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
			ENDIF
			
			IF sCurrentVarsStruct.bitsetOkToPlace != BS_CAN_PLACE
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				IF sCurrentVarsStruct.bitsetOkToPlace = BS_CANT_PLACE__DIST_FAIL
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bDistFail)
				ELSE
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bMapFail)
				ENDIF
			ENDIF
			
			// B* 1508891, don't allow air race checkpoints to be placed intersecting the ground
			IF IS_AIR_RACE_CREATOR()
				CHECK_DISTANCE_FROM_GROUND(TRUE)
			ENDIF
			
			IF IS_PLACEMENT_IN_A_RESTRICTED_AREA(sCurrentVarsStruct.vCoronaPos)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				sCurrentVarsStruct.bFirstShapeTestCheckDone = TRUE
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bRestrictedFail)
			ENDIF
			
			IF NOT FMMC_IS_ROCKSTAR_DEV()
			AND DOES_POINT_APPEAR_TO_BE_UNDER_MAP(sCurrentVarsStruct, sCurrentVarsStruct.vCoronaPos)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bMapFail)
			ENDIF
			
			IF IS_CORONA_UNDERWATER()
			AND NOT CAN_VEHICLE_EASILY_RESPAWN_UNDERWATER(mnRaceCar)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bWaterFail)
			ENDIF
			
			IF NOT IS_COLLISION_MARKED_OUTSIDE(sCurrentVarsStruct.vCoronaPos)
			AND NOT FMMC_IS_ROCKSTAR_DEV()
			AND NOT CONTENT_IS_USING_ARENA()
				PRINTLN("Blocking checkpoint creation due to being inside")
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bRestrictedFail)
			ENDIF
			
			IF sFMMCmenu.iCurrentCheckpointTransform > -1
				IF IS_BOAT_TRANSFORM(sFMMCMenu)
				AND NOT sCurrentVarsStruct.bCoronaOnWater
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bLandFail)
				ENDIF
			ENDIF
			
			IF IS_ENTITY_ALIVE(sVehStruct.viRaceCar[0])
				IF sCurrentVarsStruct.bCoronaOnWater
				AND NOT IS_VEHICLE_MODEL_WATER_BASED(GET_ENTITY_MODEL(sVehStruct.viRaceCar[0]))
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bWaterFail)
				ENDIF
				
				MODEL_NAMES mnVehCheck
				mnVehCheck = GET_ENTITY_MODEL(sVehStruct.viRaceCar[0])
				
				IF sFMMCmenu.fCreationHeightIncrease > 0.0
				AND NOT IS_VEHICLE_MODEL_WATER_BASED(mnVehCheck)
				AND NOT IS_THIS_MODEL_A_FIGHTER_JET(mnVehCheck)
				AND NOT IS_THIS_MODEL_A_PLANE(mnVehCheck)
				AND NOT IS_THIS_MODEL_A_HELI(mnVehCheck)
				AND NOT IS_VEHICLE_MODEL_AIR_BASED(mnVehCheck)
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bWaterFail)
				ENDIF
			ENDIF
			
			IF MAKE_START_GRID_VEHICLES(sCurrentVarsStruct.vCoronaPos, g_FMMC_STRUCT.fRaceStartHeading, TRUE, FALSE, TRUE)
				DRAW_STARTING_GRID(sCurrentVarsStruct.vCoronaPos, g_FMMC_STRUCT.fRaceStartHeading)
			ENDIF
			
			
			IF CAN_PLACE_BUTTON_BE_PRESSED(sFMMCmenu, sCurrentVarsStruct)
				IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, GET_ACCEPT_BUTTON(sFMMCdata)) OR FMMC_IS_MAP_ACCEPT_JUST_PRESSED(sFMMCmenu)
					IF sCurrentVarsStruct.bAreaIsGoodForPlacement
						FOR i = 0 To (g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1)
							sButtonShapeTest[i].bDoStartShapeTest = FALSE
							sButtonShapeTest[i].iGridCheckState = 0
							sButtonShapeTest[i].stiShapeTest  = NULL
						ENDFOR
						iNumButtonCarsPassed = 0
						iNumWarpPasses = 0
						BOOL bResetHeight
						IF IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu)
							IF (sFMMCmenu.iStartingGrid_DeluxoOption !=  STARTGRID_DELUXOOPTION_HOVER
							OR sFMMCmenu.iStartingGrid_DeluxoOption !=  STARTGRID_DELUXOOPTION_FLIGHT)
								 sFMMCmenu.iStartingGrid_DeluxoOption = STARTGRID_DELUXOOPTION_HOVER
							ENDIF
							IF mnRaceCar = DELUXO
								IF sFMMCMenu.fCheckpointRespawnHeightOffset = 0
									sFMMCMenu.fCheckpointRespawnHeightOffset = 3.0
								ENDIF
							ELSE
								bResetHeight = TRUE
							ENDIF
						ELIF IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
							IF sFMMCmenu.iStartingGrid_DeluxoOption !=  STARTGRID_DELUXOOPTION_FLIGHT
								sFMMCmenu.iStartingGrid_DeluxoOption = STARTGRID_DELUXOOPTION_FLIGHT
								bResetHeight = NOT FMMC_IS_ROCKSTAR_DEV()
							ENDIF
						ELSE
							bResetHeight = NOT FMMC_IS_ROCKSTAR_DEV()
						ENDIF
						
						IF bResetHeight = TRUE
							sFMMCMenu.fCheckpointRespawnHeightOffset = 0.0
						ENDIF
						
						IF IS_SPECIAL_VEHICLE_RACE()
						AND WILL_THIS_CHECKPOINT_CHANGE_RACE_TYPE()
							sCurrentVarsStruct.iEntityCreationStatus = STAGE_SWITCH_RACE_TYPES_CHECKPOINT_WARNING
						ELSE
							vCachePos = sCurrentVarsStruct.vCoronaPos
							SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_DONE)
						ENDIF
					ELSE
						PLAY_SOUND_FRONTEND(-1, "ERROR", GET_SOUND_SET_FROM_CREATOR_TYPE())
						sCurrentVarsStruct.bDisplayFailReason = TRUE
						sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()
						IF IS_THIS_FAIL_REASON_SET(sCurrentVarsStruct, bLocalReasonFail)
							sCurrentVarsStruct.sFailReason = "FMMC_ER_007"
						ELIF IS_THIS_FAIL_REASON_SET(sCurrentVarsStruct, bLocalReasonFail2)
						
							sCurrentVarsStruct.sFailReason = "FMMC_ER_023"
						ELSE
							sCurrentVarsStruct.sFailReason = GET_GENERIC_PLACEMENT_FAIL_DESCRIPTION(sCurrentVarsStruct)
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		BREAK
		
		CASE CREATION_STAGE_DONE
			
			IF AREA_IS_CLEAR_FOR_STARTING_GRID()
				IF CAN_START_GRID_BE_PLACE_HERE()
				AND sCurrentVarsStruct.bAreaIsGoodForPlacement
				AND sCurrentVarsStruct.bitsetOkToPlace = BS_CAN_PLACE
					IF g_sMPTunables.bRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_ENABLE
						IF IS_BIT_SET(sCheckpointStruct.iCheckpointNeedsReplacingBS[GET_LONG_BITSET_INDEX(0)], GET_LONG_BITSET_BIT(0))
							PRINTLN("[LM-MM][DO_STARTING_GRID_CREATION] - CREATION_STAGE_DONE - (main) Clearing iCheckpointNeedsReplacingBS for iCheckpoint: ", 0)
							CLEAR_BIT(sCheckpointStruct.iCheckpointNeedsReplacingBS[GET_LONG_BITSET_INDEX(0)], GET_LONG_BITSET_BIT(0))
						ENDIF
						POPULATE_VEHICLE_MODEL_CHECKPOINTS_FOR_CREATOR()
					ENDIF
					
					PRINTLN("PLACED THE GRID")
					DELETE_STARTING_GRID_VEHICLES()
					SET_BIT(iLocalBitSet,bMakeNewGridNeeded)
					SET_UP_STARTING_CHECKPOINT(vCachePos, IS_SECONDARY_START_GRID_CREATION())
					
					sFMMCendStage.bMajorEditOnLoadedMission = TRUE //Check for Bobby
					sCurrentVarsStruct.creationStats.bMadeAChange = TRUE
					
					PRINTLN("[JJT] Made a change. Resetting bRaceTestPrimaryCompleted & bRaceTestSecondaryCompleted (20)")
					RESET_RACE_TEST(sFMMCmenu)
					
					sCurrentVarsStruct.bDisplayFailReason = FALSE
					sFMMCMenu.iSelectedEntity = -1
					INT iNumOnFrontRow, iStartCar, iSecondCar
					iNumOnFrontRow = CEIL(TO_FLOAT(g_FMMC_STRUCT.iNumberOfRows)/2)
					iStartCar = CEIL(TO_FLOAT(iNumOnFrontRow)/2) - 1
					iSecondCar = iStartCar + 1
					
					IF sFMMCmenu.iCurrentCheckpointTransform > 0
						SET_RACE_AS_TRANSFORM_RACE()
					ENDIF
					
					IF IS_TARGET_ASSAULT_RACE()
						SET_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointBitsetTwo, ciCHECKPOINT_SWAP_DRIVER_AND_PASSENGER)
					ENDIF
					
					g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawn.vRespawnPos[0] = g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[iStartCar].vPos
					g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawn.vRespawnPos[1] = g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[iSecondCar].vPos
					g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawn.vRespawnPos[2] = <<0,0,0>>
					
					CLEAR_BIT(iHelpBitSet, biCheckPointInCorona)
					CLEAR_BIT(iHelpBitSet, biEditingCheckPoint)
					CLEAR_BIT(iHelpBitSet, biInsertedCheckPoint)
					CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
					CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_NO_PLAYERS)
					CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_GRID_TYPE)
					
					IF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_CUSTOM
						SET_ACTIVE_MENU(sFMMCMenu, eFmmc_CHECKPOINT_BASE)
					ENDIF
					
					IF HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator)
						SET_MENU_BITS_GRID_PLACED()
					ENDIF
					
					sFMMCmenu.iCurrentCheckpointTransform = -1
					
					REFRESH_MENU(sFMMCMenu)
					
					CHECK_FOR_POTENTIAL_INVALID_CHECKPOINTS()
					
				ELSE
					DISPLAY_GRID_FAIL_REASON()
					IF IS_THIS_FAIL_REASON_SET(sCurrentVarsStruct, bLocalReasonFail)
						sCurrentVarsStruct.sFailReason = "FMMC_ER_007"
					ELIF IS_THIS_FAIL_REASON_SET(sCurrentVarsStruct, bLocalReasonFail2)
						sCurrentVarsStruct.sFailReason = "FMMC_ER_023"
					ELSE
						sCurrentVarsStruct.sFailReason = GET_GENERIC_PLACEMENT_FAIL_DESCRIPTION(sCurrentVarsStruct)
					ENDIF
					PRINTLN("FAILED TO PLACE GRID")
				ENDIF
				SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
			ENDIF
			
		BREAK
		
	ENDSWITCH
	
	UPDATE_THE_CORONA_DISC_VALUES(sCurrentVarsStruct, NULL, TRUE, TRUE, fDEFAULT_PLACEMENT_DISC_HEIGHT)
	
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////            CHECKPOINT BASE CLIPPING 	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

/// PURPOSE:
///    Used for the checkpoint base clipping
FUNC VECTOR CALCULATE_QUAD_NORMAL(VECTOR &verts[])
	
	INT i
	VECTOR u, v
	VECTOR norm
	
	REPEAT COUNT_OF(verts) i
		u = verts[i]
		v = verts[(i + 1) % COUNT_OF(verts)]
		
		norm.x += (u.y - v.y) * (u.z + v.z)
		norm.y += (u.z - v.z) * (u.x + v.x)
		norm.z += (u.x - v.x) * (u.y + v.y)
	ENDREPEAT
		
	RETURN NORMALISE_VECTOR(norm)
	
ENDFUNC

/// PURPOSE:
///    Used for the base clipping to find various positions around the checkpoint base.
FUNC VECTOR GET_CHECKOINT_OFFSET(INT i)
	SWITCH i
		CASE 0 		RETURN <<0,0,1>>
		CASE 1 		RETURN <<FMMC_CHECKPOINT_SIZE/2,0,1>>
		CASE 2 		RETURN <<-FMMC_CHECKPOINT_SIZE/2,0,1>>
		CASE 3 		RETURN <<0,FMMC_CHECKPOINT_SIZE/2,1>>
		CASE 4 		RETURN <<0,-FMMC_CHECKPOINT_SIZE/2,1>>
		CASE 5 		RETURN <<FMMC_CHECKPOINT_SIZE/2,FMMC_CHECKPOINT_SIZE/2,1>>
		CASE 6 		RETURN <<-FMMC_CHECKPOINT_SIZE/2,-FMMC_CHECKPOINT_SIZE/2,1>>
		CASE 7 		RETURN <<FMMC_CHECKPOINT_SIZE/2,-FMMC_CHECKPOINT_SIZE/2,1>>
		CASE 8 		RETURN <<-FMMC_CHECKPOINT_SIZE/2,FMMC_CHECKPOINT_SIZE/2,1>>
	ENDSWITCH
	RETURN <<0,0,0>>
ENDFUNC

/// PURPOSE:
///    These functions will clip the base of the checkpoint to the average gradient of the land below.
/// PARAMS:
///    checkP - Checkpoint index to clip
///    vCheckPointGroundPos - Position
PROC CLIP_THE_CHECKPOINT(CHECKPOINT_INDEX checkP, VECTOR vCheckPointGroundPos)
	int i
	VECTOR vecArray[8]
	FLOAT fGround
	
	IF vCheckPointGroundPos.z <= 0.0
		PRINTLN("CLIP_THE_CHECKPOINT - Exiting early because we don't want to clip underwater checkpoints")
		EXIT
	ENDIF
	
	IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentyThree, ciOptionsBS23_DisableCheckpointClipping)
		EXIT
	ENDIF
	
	FOR i = 0 TO 7
		vecArray[i] = vCheckPointGroundPos + GET_CHECKOINT_OFFSET(i)		
		GET_GROUND_Z_FOR_3D_COORD(vecArray[i],fGround)
		IF fGround < vCheckPointGroundPos.z - 2
		OR fGround > vCheckPointGroundPos.z + 2
			vecArray[i].z = vCheckPointGroundPos.z
		ELSE
			vecArray[i].z = fGround
		ENDIF
	ENDFOR
	
	VECTOR vFinalNormal = CALCULATE_QUAD_NORMAL(vecArray)
	
	SET_CHECKPOINT_CLIPPLANE_WITH_POS_NORM(checkP, vCheckPointGroundPos - <<0,0,0.3>>, vFinalNormal)
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////            CHECKPOINT NUMBERS	   	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

/// PURPOSE:
///    Used to get closest checkpoint to the player to draw numbers on them
/// RETURNS:
///   TRUE when it has checked all the checkpoints 
FUNC INT GET_CLOSEST_CHECKPOINT_VECTOR(VECTOR vPoint)

	FLOAT minDist = 99999999
	FLOAT dist
	INT i, iRet
	
	i = 1
	REPEAT COUNT_OF(g_FMMC_STRUCT.sPlacedCheckpoint) i
		VECTOR vCheckpointPosition = g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint
        dist = VDIST2(vPoint, vCheckpointPosition)
        IF (dist < mindist) AND IS_SPHERE_VISIBLE(vCheckpointPosition, 1)
        	iRet = i
         	mindist = dist
        ENDIF
	ENDREPEAT
	
	RETURN iRet
	
ENDFUNC

/// PURPOSE:
///    Requests the scaleform movies for the checkpoint numbers. MP_FREEMODE_CHECKPOINT_1, MP_FREEMODE_CHECKPOINT_2, etc
/// RETURNS:
///    True when the three movies are loaded
FUNC BOOL HAS_CHECKPOINT_NUMBERS_LOADED()
	
	BOOL bReturn = TRUE
	INT i
	TEXT_LABEL_31 tl31
	
	REPEAT 6 i
		tl31 = "MP_FREEMODE_CHECKPOINT_"
		tl31 += i+1
		IF NOT (HAS_SCALEFORM_MOVIE_LOADED(smCheckpointNumber[i]))
			bReturn = FALSE
			smCheckpointNumber[i] = REQUEST_SCALEFORM_MOVIE(tl31)
		ENDIF
	ENDREPEAT
	
	RETURN bReturn
	
ENDFUNC

/// PURPOSE:
///    We can only draw a limited number of Checkpoint numbers, so must prioritise the ones on screen and close to the player
/// PARAMS:
///    vWorld1 - Checkpoint position
/// RETURNS:
///    True if it is on screen and close to the player.
FUNC BOOL SHOULD_CHECKPOINT_NUMBER_BE_DRAWN(VECTOR vWorld1)
	
	FLOAT f3DLimit, f2DLimit
	FLOAT fxpos, Ypos
	
	IF NOT IS_VECTOR_ZERO(vWorld1)
		IF IS_PED_UNINJURED(PLAYER_PED_ID())
			// Get distance limits to check against.
			IF NOT IS_AIR_RACE(GlobalServerBD_Races.iRaceType)
				f2DLimit = 40.0
				f3DLimit = 300.0
			ELSE
				f2DLimit = 100.0
				f3DLimit = 450.0
			ENDIF
			
			IF GET_SCREEN_COORD_FROM_WORLD_COORD(vWorld1,fXpos,Ypos)
			AND GET_DISTANCE_BETWEEN_COORDS(GET_ENTITY_COORDS(PLAYER_PED_ID()),vWorld1, TRUE) < f3DLimit
			OR GET_DISTANCE_BETWEEN_COORDS(GET_ENTITY_COORDS(PLAYER_PED_ID()),vWorld1, FALSE) < f2DLimit
				RETURN TRUE
			ENDIF
		ENDIF
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

/// PURPOSE:
///    Determines the size to draw the checkpoint numbers. If the checkpoint is in a restricted space, the number should be smaller.
/// PARAMS:
///    bIsRestricted - 
///    vTheScale - 
///    vWorldSize - 
PROC GET_CHECKPOINT_NUMBER_SCALE(BOOL bIsRestricted, VECTOR &vTheScale, VECTOR &vWorldSize)

	IF bIsRestricted
//		vTheScale = << 3.0, 3.0, 3.0>>
//		vWorldSize = << 10.0, 10.0, 2.0 >>
	ELSE
//		vTheScale = << 8.0, 8.0, 8.0>>
//		vWorldSize = << 24.0, 24.0, 8.0 >>
	ENDIF
	
	vTheScale = << 8.0, 8.0, 8.0>>
	vWorldSize = << 24.0, 24.0, 8.0 >>
ENDPROC

PROC DRAW_CHECKPOINT_NUMBERS()

	INT iPoints[3]
	INT iClosestPrimary = GET_CLOSEST_CHECKPOINT_VECTOR(sCurrentVarsStruct.vCoronaPos)
	//INT iClosestSecondary = GET_CLOSEST_VECTOR_IN_ARRAY(sCurrentVarsStruct.vCoronaPos, g_FMMC_STRUCT.vCheckPointSecondary)
	
	iClosestCheckpoint = iClosestPrimary
	
	iPoints[0] = iClosestCheckpoint - 1
	iPoints[1] = iClosestCheckpoint
	iPoints[2] = iClosestCheckpoint + 1
	INT i
	REPEAT COUNT_OF(iPoints) i
		IF iPoints[i] < 0
			iPoints[i] = g_FMMC_STRUCT.iNumberOfCheckPoints-1
		ELIF iPoints[i] >= g_FMMC_STRUCT.iNumberOfCheckPoints
			iPoints[i] = 0
		ENDIF
	ENDREPEAT
	
	IF iClosestCheckpoint != iLastClosestCheckpoint
		PRINTLN("UPDATE CHECKPOINT NUMBERS")
		REPEAT COUNT_OF(iPoints) i
			IF iPoints[i] != 0 
				BEGIN_SCALEFORM_MOVIE_METHOD(smCheckpointNumber[i],"SET_CHECKPOINT_TEXT")
					BEGIN_TEXT_COMMAND_SCALEFORM_STRING("FMMC_NO")
						SET_COLOUR_OF_NEXT_TEXT_COMPONENT(HUD_COLOUR_YELLOW)
						ADD_TEXT_COMPONENT_INTEGER(iPoints[i])
					END_TEXT_COMMAND_SCALEFORM_STRING()
				END_SCALEFORM_MOVIE_METHOD()
				
				BEGIN_SCALEFORM_MOVIE_METHOD(smCheckpointNumber[i+3],"SET_CHECKPOINT_TEXT")
					BEGIN_TEXT_COMMAND_SCALEFORM_STRING("FMMC_NO")
						SET_COLOUR_OF_NEXT_TEXT_COMPONENT(HUD_COLOUR_YELLOW)
						ADD_TEXT_COMPONENT_INTEGER(iPoints[i])
					END_TEXT_COMMAND_SCALEFORM_STRING()
				END_SCALEFORM_MOVIE_METHOD()
			ENDIF
		ENDREPEAT
		iLastClosestCheckpoint = iClosestCheckpoint
	ENDIF
	
	VECTOR theRotation
	VECTOR vtheScale
	VECTOR theWorldSize
	
	REPEAT COUNT_OF(iPoints) i
		IF iPoints[i] != 0 
			//primary
			
			IF SHOULD_CHECKPOINT_NUMBER_BE_DRAWN(g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].vCheckPoint)
			AND !(sFMMCMenu.iEntityCreation = CREATION_TYPE_CHECKPOINT AND iPoints[i] = sFMMCmenu.iSelectedEntity)
				FLOAT fZincrease = 0.0
				IF NOT IS_AIR_RACE_CREATOR()
				AND !IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].iCheckpointBitset, ciCHECKPOINT_RESTRICTED_SPACE)
				AND !IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].iCheckpointBitset, ciCHECKPOINT_ROUND)
					fZincrease = 5.0
				ENDIF
				theRotation = GET_MISSION_LOCATE_ROTATION_VECTOR(g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].vCheckPoint, GET_FINAL_RENDERED_CAM_COORD())
				GET_CHECKPOINT_NUMBER_SCALE(IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].iCheckpointBitset, ciCHECKPOINT_RESTRICTED_SPACE),vtheScale,theWorldSize)
				SET_COLOUR_OF_NEXT_TEXT_COMPONENT(HUD_COLOUR_YELLOW)
				DRAW_SCALEFORM_MOVIE_3D_SOLID(smCheckpointNumber[i], g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].vCheckPoint + <<0,0,fZincrease>>, theRotation, vtheScale, theWorldSize)
			ENDIF
			
			IF SHOULD_CHECKPOINT_NUMBER_BE_DRAWN(g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].vCheckPointSecondary)
			AND !(sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT AND iPoints[i] = sFMMCmenu.iSelectedEntity)
				FLOAT fZincrease = 0.0
				IF NOT IS_AIR_RACE_CREATOR()
				AND !IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].iCheckpointBitset, ciCHECKPOINT_RESTRICTED_SPACE_SECONDARY)
				AND !IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].iCheckpointBitset, ciCHECKPOINT_ROUND_SECONDARY)
					fZincrease = 5.0
				ENDIF
				theRotation = GET_MISSION_LOCATE_ROTATION_VECTOR(g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].vCheckPointSecondary, GET_FINAL_RENDERED_CAM_COORD())
				GET_CHECKPOINT_NUMBER_SCALE(IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].iCheckpointBitsetTwo, ciCHECKPOINT_RESTRICTED_SPACE_SECONDARY),vtheScale,theWorldSize)
				
				SET_COLOUR_OF_NEXT_TEXT_COMPONENT(HUD_COLOUR_YELLOW)
				DRAW_SCALEFORM_MOVIE_3D_SOLID(smCheckpointNumber[i+3], g_FMMC_STRUCT.sPlacedCheckpoint[iPoints[i]].vCheckPointSecondary + <<0,0,fZincrease>>, theRotation, vtheScale, theWorldSize)
			ENDIF
		ENDIF
	ENDREPEAT
	
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////            CHECKPOINT DRAWING	   	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

/// PURPOSE:
///    Create a blip for the checkpoint. Determines the colour, number and sprite depending on race type, etc
/// PARAMS:
///    currentCheckpoint - The position to draw the blip
///    i - The checkpoint number
PROC CREATE_CHECKPOINT_BLIP(INT i)

	IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
		CREATE_FMMC_BLIP(sCheckpointStruct.bi[i], g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, HUD_COLOUR_WHITE, "FMMC_B_6", 1.35, TRUE)
	ELSE
		CREATE_FMMC_BLIP(sCheckpointStruct.bi[i], g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, HUD_COLOUR_WHITE, "FMMC_B_6", 1)
	ENDIF
	
	IF i != 0
		SET_BLIP_COLOUR(sCheckpointStruct.bi[i],BLIP_COLOUR_YELLOW)
	ENDIF
	
	IF i != 0
		IF NOT IS_POINT_TO_POINT_RACE(g_FMMC_STRUCT.iRaceType)
			SHOW_NUMBER_ON_BLIP(sCheckpointStruct.bi[i],i)
		ELSE
			IF i != g_FMMC_STRUCT.iNumberOfCheckPoints - 1
				SHOW_NUMBER_ON_BLIP(sCheckpointStruct.bi[i],i)
			ELSE
				SET_BLIP_SPRITE(sCheckpointStruct.bi[i],RADAR_TRACE_RACEFLAG)
				SET_BLIP_COLOUR(sCheckpointStruct.bi[i],BLIP_COLOUR_WHITE)
			ENDIF
			IF i > 1
				IF DOES_BLIP_EXIST(sCheckpointStruct.bi[i-1])
					IF GET_BLIP_SPRITE(sCheckpointStruct.bi[i-1]) = RADAR_TRACE_RACEFLAG
						VECTOR vOldBlip = GET_BLIP_COORDS(sCheckpointStruct.bi[i-1])
						REMOVE_BLIP(sCheckpointStruct.bi[i-1])
						CREATE_FMMC_BLIP(sCheckpointStruct.bi[i-1], vOldBlip, HUD_COLOUR_WHITE, "FMMC_B_6", 1.35, TRUE)
						SET_BLIP_COLOUR(sCheckpointStruct.bi[i-1],BLIP_COLOUR_YELLOW)
						SHOW_NUMBER_ON_BLIP(sCheckpointStruct.bi[i-1],i-1)
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		SET_BLIP_SPRITE(sCheckpointStruct.bi[i],RADAR_TRACE_RACEFLAG)
		SET_BLIP_NAME_FROM_TEXT_FILE(sCheckpointStruct.bi[i],"FMMC_B_8")	
		SET_BLIP_COLOUR(sCheckpointStruct.bi[i],BLIP_COLOUR_WHITE)
	ENDIF
	
ENDPROC

PROC CREATE_SECONDARY_CHECKPOINT_BLIP(INT i)

	CREATE_FMMC_BLIP(sCheckpointStruct.biSecondary[i], g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary, HUD_COLOUR_WHITE, "FMMC_BLP_SCHK", 1.25)
	SET_BLIP_COLOUR(sCheckpointStruct.biSecondary[i], BLIP_COLOUR_YELLOW)
	SHOW_NUMBER_ON_BLIP(sCheckpointStruct.biSecondary[i], i)
	
ENDPROC

PROC DRAW_POLY_BETWEEN_CHECKPOINTS(VECTOR vCheckpoint1, VECTOR vCheckpoint2, VECTOR vCheckpointPrev, FLOAT fWidth, INT iR, INT iG, INT iB, INT iA = 255)
	
	VECTOR vCornerPrev[2]
	IF vCheckpointPrev.x != 0
	AND vCheckpointPrev.y != 0
	
		VECTOR vecPrev = vCheckpointPrev - vCheckpoint1
		VECTOR vCrossPrev = CROSS_PRODUCT(vecPrev, <<vecPrev.x, vecPrev.y, 0.0>>)
		vCrossPrev /= VMAG(vCrossPrev)
		vCrossPrev *= fWidth * 0.5
		
		vCornerPrev[0] = <<vCheckpoint1.x, vCheckpoint1.y, vCheckpoint1.z>> + vCrossPrev
		vCornerPrev[1] = <<vCheckpoint1.x, vCheckpoint1.y, vCheckpoint1.z>> - vCrossPrev
	ENDIF
	
	VECTOR vec = vCheckpoint1 - vCheckpoint2
	VECTOR vCross = CROSS_PRODUCT(vec, <<vec.x, vec.y, 0.0>>)
	
	vCross /= VMAG(vCross)
	vCross *= fWidth * 0.5
	
	VECTOR vCorner[4]
	
	vCorner[0] = <<vCheckpoint1.x, vCheckpoint1.y, vCheckpoint1.z>> + vCross
	vCorner[1] = <<vCheckpoint1.x, vCheckpoint1.y, vCheckpoint1.z>> - vCross
	vCorner[2] = <<vCheckpoint2.x, vCheckpoint2.y, vCheckpoint2.z>> + vCross
	vCorner[3] = <<vCheckpoint2.x, vCheckpoint2.y, vCheckpoint2.z>> - vCross
	
	IF vCheckpointPrev.x != 0
	AND vCheckpointPrev.y != 0
		DRAW_POLY(vCornerPrev[0], vCornerPrev[1], vCorner[0], iR, iG, iB, iA)
		DRAW_POLY(vCornerPrev[0], vCorner[0], vCorner[1], iR, iG, iB, iA)
		DRAW_POLY(vCornerPrev[1], vCornerPrev[0], vCorner[1], iR, iG, iB, iA)
		DRAW_POLY(vCornerPrev[1], vCorner[1], vCorner[0], iR, iG, iB, iA)
	ENDIF
	DRAW_POLY(vCorner[0], vCorner[1], vCorner[2], iR, iG, iB, iA)
	DRAW_POLY(vCorner[0], vCorner[2], vCorner[3], iR, iG, iB, iA)
	DRAW_POLY(vCorner[2], vCorner[1], vCorner[0], iR, iG, iB, iA)
	DRAW_POLY(vCorner[3], vCorner[2], vCorner[0], iR, iG, iB, iA)
	DRAW_LINE(vCorner[0], vCorner[2], iR, iG, iB, iA)
	
ENDPROC

/// PURPOSE:
/// Draws a line between the checkpoints   
PROC DRAW_LINES_TO_CHECKPOINTS()
	IF NOT IS_PLAYER_SWITCH_IN_PROGRESS()
		INT i, iNext, iR,IG,iB,iA
		VECTOR vStart
		VECTOR vEnd
		VECTOR vPrev, vSecondaryPrev
		IF g_FMMC_STRUCT.iNumberOfCheckPoints > 1
			
			SET_BACKFACECULLING(FALSE)
			SET_DEPTHWRITING(TRUE)
			
			REPEAT g_FMMC_STRUCT.iNumberOfCheckPoints i
				iNext = i+1
				IF iNext >= g_FMMC_STRUCT.iNumberOfCheckPoints 
					iNext = 0
				ENDIF
				IF iNext != 0
				OR NOT IS_RACE_P2P()
					IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint)
					AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iNext].vCheckPoint)
						HUD_COLOURS eColour = HUD_COLOUR_YELLOW
						IF NOT IS_BIT_SET(iHelpBitSet, bCanInsertCheck)
						OR sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
						OR iCheckPointToUpdate != i	
							eColour = HUD_COLOUR_NORTH_BLUE
						ENDIF
						GET_HUD_COLOUR(eColour,iR,iG,iB,iA)
						vStart = g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint
						vEnd = g_FMMC_STRUCT.sPlacedCheckpoint[iNext].vCheckPoint
						IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
							IF sFMMCmenu.iSelectedEntity = i
								vStart = sCurrentVarsStruct.vCoronaPos
							ELIF sFMMCmenu.iSelectedEntity = inext
								vEnd = sCurrentVarsStruct.vCoronaPos
							ENDIF
						ENDIF
						DRAW_POLY_BETWEEN_CHECKPOINTS(vStart + <<0,0,2>>, vEnd + <<0,0,2>>, vPrev + <<0,0,2>>, tfLineWidth, iR, iG, iB)
						vPrev = vStart
					ENDIF
					IF (iNext = sFMMcmenu.iSelectedEntity AND sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
					OR (i = sFMMcmenu.iSelectedEntity AND sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
						RELOOP
					ELSE
						IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
						OR NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iNext].vCheckPointSecondary)
							GET_HUD_COLOUR(HUD_COLOUR_PURPLE,iR,iG,iB,iA)
							IF IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
								IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
								AND sFMMCmenu.iSelectedEntity = i
									vStart = sCurrentVarsStruct.vCoronaPos
								ELSE	
									vStart = g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint
								ENDIF
								vEnd = g_FMMC_STRUCT.sPlacedCheckpoint[iNext].vCheckPointSecondary
							ELIF IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iNext].vCheckPointSecondary)
								vStart = g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary
								IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
								AND sFMMCmenu.iSelectedEntity = iNext
									vEnd = sCurrentVarsStruct.vCoronaPos
								ELSE	
									vEnd = g_FMMC_STRUCT.sPlacedCheckpoint[iNext].vCheckPoint
								ENDIF
							ELSE
								vStart = g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary
								vEnd = g_FMMC_STRUCT.sPlacedCheckpoint[iNext].vCheckPointSecondary
							ENDIF
							DRAW_POLY_BETWEEN_CHECKPOINTS(vStart + <<0,0,2>>, vEnd + <<0,0,2>>, vSecondaryPrev, tfLineWidth, iR, iG, iB)
							
							//draw orange line connecting to primary checkpoint
							IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
							AND (i = sFMMcmenu.iHighlightedCheckpoint)
							AND sFMMCmenu.iSelectedEntity = -1
								GET_HUD_COLOUR(HUD_COLOUR_YELLOWLIGHT,iR,iG,iB,iA)
								DRAW_POLY_BETWEEN_CHECKPOINTS(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary + <<0,0,2>>, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint + <<0,0,2>>, <<0,0,0>>, 0.1, iR, iG, iB)
							ENDIF
							vSecondaryPrev = vStart
						ENDIF
					ENDIF
				ENDIF
			ENDREPEAT
			
			IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			AND sFMMCMenu.iSelectedEntity > 0
			
				INT iCurrent = sFMMCmenu.iSelectedEntity
				
				GET_HUD_COLOUR(HUD_COLOUR_PURPLE,iR,iG,iB,iA)
				
				INT iPrev = iCurrent - 1 
				iNext = iCurrent + 1
				IF iNext >= g_FMMC_STRUCT.iNumberOfCheckPoints
					iNext = 0
				ENDIF
				
				IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iNext].vCheckPointSecondary)
					vEnd = g_FMMC_STRUCT.sPlacedCheckpoint[iNext].vCheckPointSecondary
				ELSE
					vEnd = g_FMMC_STRUCT.sPlacedCheckpoint[iNext].vCheckPoint
				ENDIF
				DRAW_POLY_BETWEEN_CHECKPOINTS(sCurrentVarsStruct.vCoronaPos + <<0,0,2>>, vEnd + <<0,0,2>>, <<0,0,0>>, 0.2, iR, iG, iB, iA)
				
				IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iPrev].vCheckPointSecondary)
					vEnd = g_FMMC_STRUCT.sPlacedCheckpoint[iPrev].vCheckPointSecondary
				ELSE
					vEnd = g_FMMC_STRUCT.sPlacedCheckpoint[iPrev].vCheckPoint
				ENDIF
				DRAW_POLY_BETWEEN_CHECKPOINTS(sCurrentVarsStruct.vCoronaPos + <<0,0,2>>, vEnd + <<0,0,2>>, <<0,0,0>>, 0.2, iR, iG, iB, iA)

				GET_HUD_COLOUR(HUD_COLOUR_YELLOWLIGHT,iR,iG,iB,iA)
				DRAW_POLY_BETWEEN_CHECKPOINTS(sCurrentVarsStruct.vCoronaPos + <<0,0,2>>, g_FMMC_STRUCT.sPlacedCheckpoint[iCurrent].vCheckPoint + <<0,0,2>>, <<0,0,0>>, 0.1, iR, iG, iB)
			
			ELIF (sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			AND sFMMCmenu.iSelectedEntity != -1)
				IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSelectedEntity].vCheckPointSecondary)
					GET_HUD_COLOUR(HUD_COLOUR_YELLOWLIGHT,iR,iG,iB,iA)
					DRAW_POLY_BETWEEN_CHECKPOINTS(sCurrentVarsStruct.vCoronaPos + <<0,0,2>>, g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSelectedEntity].vCheckPointSecondary + <<0,0,2>>, <<0,0,0>>, 0.1, iR, iG, iB)
				ENDIF
			ENDIF
			
			SET_BACKFACECULLING(TRUE)
			SET_DEPTHWRITING(FALSE)
			
		ENDIF
	ENDIF
ENDPROC

PROC INSERT_CHECKPOINT_MARKER_STRUCT(INT iPos, INT iNum, BOOL bSec, FLOAT fDist, CHECKPOINT_MARKER_STRUCT &sArray[])
	
	INT i
	
	REPEAT COUNT_OF(sArray) i
		IF sArray[i].ci != NULL
			DELETE_CHECKPOINT(sArray[i].ci)
			sArray[i].ci = NULL
		ENDIF
	ENDREPEAT
	
	FOR i = COUNT_OF(sArray) - 1 TO iPos + 1 STEP -1
		CLEAR_CHECKPOINT_MARKER_STRUCT(sArray[i])
		sArray[i] = sArray[i-1]
	ENDFOR
	CHECKPOINT_MARKER_STRUCT newClosestCheckpoint
	newClosestCheckpoint.iCheckpoint = iNum
	newClosestCheckpoint.bSecondary = bSec
	newClosestCheckpoint.fDistSquared = fDist
	sArray[iPos] = newClosestCheckpoint
	
ENDPROC

FUNC BOOL IS_CHECKPOINT_ALREADY_IN_INDEXED_ARRAY(INT iNum, BOOL bSecondary, CHECKPOINT_MARKER_STRUCT &sArray[])
	INT i
	REPEAT COUNT_OF(sArray) i
		IF sArray[i].iCheckpoint = iNum
		AND sArray[i].bSecondary = bSecondary
			RETURN TRUE
		ENDIF
	ENDREPEAT
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_CHECKPOINT_POSITION_CLOSEST_CANDIDATE(VECTOR vCamPos, VECTOR vPos, CHECKPOINT_MARKER_STRUCT &sArray[], INT &iPos)
	FLOAT fCurrentDistSquared
	INT i
	fCurrentDistSquared = VDIST2(vCamPos, vPos)
	IF IS_SPHERE_VISIBLE(vPos,8.5)
	AND fCurrentDistSquared < 800*800
		REPEAT COUNT_OF(sArray) i
			IF fCurrentDistSquared < sArray[i].fDistSquared
			OR sArray[i].iCheckpoint = -1
				iPos = i
				RETURN TRUE	
			ENDIF
		ENDREPEAT
	ENDIF
	RETURN FALSE
ENDFUNC

PROC GET_INDEXED_CHECKPOINTS(CHECKPOINT_MARKER_STRUCT &sArray[])
	
	INT i, iPos
	VECTOR vPos = sCurrentVarsStruct.vCoronaPos
	
	IF DOES_CAM_EXIST(GET_RENDERING_CAM())
		vPos = GET_CAM_COORD(GET_RENDERING_CAM())
	ENDIF
	
	IF bOnGroundBeforeTest
		vPos = GET_ENTITY_COORDS(PLAYER_PED_ID())
	ENDIF
	
	REPEAT g_FMMC_STRUCT.iNumberOfCheckPoints i
		IF NOT IS_CHECKPOINT_ALREADY_IN_INDEXED_ARRAY(i, FALSE, sArray)
			IF IS_CHECKPOINT_POSITION_CLOSEST_CANDIDATE(vPos, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, sArray, iPos)
				INSERT_CHECKPOINT_MARKER_STRUCT(iPos, i, FALSE, VDIST2(vPos, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint), sArray)
			ENDIF
		ENDIF
		IF NOT IS_CHECKPOINT_ALREADY_IN_INDEXED_ARRAY(i, TRUE, sArray)
			IF IS_CHECKPOINT_POSITION_CLOSEST_CANDIDATE(vPos, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary, sArray, iPos)
				INSERT_CHECKPOINT_MARKER_STRUCT(iPos, i, TRUE, VDIST2(vPos, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary), sArray)
			ENDIF
		ENDIF
	ENDREPEAT
	
ENDPROC

FUNC VECTOR GET_POSITION_OF_INDEXED_CHECKPOINT(INT i, CHECKPOINT_MARKER_STRUCT &sArray[])
	IF sArray[i].iCheckpoint != -1
		IF sArray[i].bSecondary
			RETURN g_FMMC_STRUCT.sPlacedCheckpoint[sArray[i].iCheckpoint].vCheckPointSecondary
		ELSE
			RETURN g_FMMC_STRUCT.sPlacedCheckpoint[sArray[i].iCheckpoint].vCheckPoint
		ENDIF
	ENDIF
	RETURN EMPTY_VEC()
ENDFUNC

FUNC BOOL DOES_CHECKPOINT_HAVE_VALID_CHECKPOINT_INDEX(INT iCheckpoint, BOOL bsecondary, CHECKPOINT_MARKER_STRUCT &sArray[])
	INT i 
	REPEAT COUNT_OF(sArray) i
		IF sArray[i].iCheckpoint = iCheckPoint
		AND sArray[i].bSecondary = bsecondary
		AND sArray[i].ci != NULL
			RETURN TRUE
		ENDIF
	ENDREPEAT 
	RETURN FALSE
ENDFUNC

FUNC CHECKPOINT_TYPE GET_FINAL_P2P_CHECKPOINT_TYPE(INT i, BOOL bSecondary)
	IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_AIR_P2P
	OR IS_CHECKPOINT_ROUND(i, bSecondary)
		RETURN CHECKPOINT_RACE_AIR_CHEVRON_1
	ENDIF
	RETURN CHECKPOINT_RACE_GROUND_CHEVRON_1
ENDFUNC

FUNC FLOAT GET_CHECKPOINT_VISUAL_SIZE(BOOL bRound, FLOAT fScale, BOOL bAir = FALSE, BOOL bUnderwater = FALSE, INT iCheckpoint = -1, BOOL bRCCar = FALSE)
	FLOAT fCheckpointSize
	IF bAir AND NOT IS_SPECIAL_VEHICLE_RUINER_RACE()
	OR bUnderwater
		fCheckPointSize = (CHECKPOINT_VISUAL_SIZE * AIR_CHECKPOINT_VISUAL_SIZE_MODIFIER) * fScale
	ELIF bRound
		fCheckPointSize = 20
	ELIF bRCCar
		fCheckPointSize = RC_CAR_CHECKPOINT_SIZE * fScale
	ELSE 
		fCheckPointSize = (CHECKPOINT_VISUAL_SIZE * CHECKPOINT_VISUAL_SIZE_MODIFIER)
	ENDIF
	
	IF g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckpointVisualScale != -1
		fCheckPointSize *= g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckpointVisualScale
	ENDIF

	RETURN fCheckPointSize
ENDFUNC

FUNC FLOAT GET_CHECKPOINT_TRIGGER_SIZE(INT iCheckpoint, BOOL bSecondary)
	
	FLOAT fCheckpointScale = GET_CHECKPOINT_SCALE(iCheckpoint, bSecondary)
	
	IF IS_CHECKPOINT_AIR_STYLE(iCheckpoint, bSecondary)
		RETURN AIR_CHECKPOINT_LOCATE_SIZE * fCheckpointScale
	ELSE
		IF IS_CHECKPOINT_ROUND(iCheckpoint, bSecondary)
			IF fCheckpointScale != 1.0
				RETURN 23.0 * fCheckpointScale
			ELSE
				RETURN 23.0
			ENDIF
		ELSE
			IF IS_THIS_RC_CAR_RACE()
				RETURN (RC_CAR_CHECKPOINT_SIZE * 1.5) * fCheckpointScale
			ELIF fCheckpointScale > 0.3
				RETURN CHECKPOINT_LOCATE_SIZE * fCheckpointScale
			ELSE
				RETURN CHECKPOINT_LOCATE_SIZE
			ENDIF
		ENDIF
	ENDIF
ENDFUNC

FUNC CHECKPOINT_TYPE GET_CHECKPOINT_TYPE(BOOL bRound, BOOL bFinal)
	CHECKPOINT_TYPE cpType
	IF IS_AIR_RACE_CREATOR()
		cpType = CHECKPOINT_RACE_AIR_CHEVRON_1
	ELIF bRound
		cpType = CHECKPOINT_RACE_AIR_CHEVRON_1
	ELSE 
		cpType = CHECKPOINT_RACE_GROUND_CHEVRON_1
	ENDIF
	IF bFinal
	AND IS_RACE_P2P()
		IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_AIR_P2P
		OR bRound
			cpType = CHECKPOINT_RACE_AIR_CHEVRON_1
		ELSE
			cpType = CHECKPOINT_RACE_GROUND_CHEVRON_1
		ENDIF
	ENDIF
	RETURN cpType
ENDFUNC

FUNC VECTOR CHECKPOINT_POINT_AT(INT iCheckpoint, VECTOR vCheckpoint, VECTOR vPointAt, BOOL bSecondary)
	IF bSecondary
		IF NOT ARE_VECTORS_EQUAL(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckpointArrowDirectionOverrideSecondary, <<0.0, 0.0, 0.0>>)
		AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT_SECONDARY)
			vPointAt = vCheckpoint + g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckpointArrowDirectionOverrideSecondary
		ENDIF
	ELSE
		IF NOT ARE_VECTORS_EQUAL(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckpointArrowDirectionOverride, <<0.0, 0.0, 0.0>>)
		AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT)
			vPointAt = vCheckpoint + g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckpointArrowDirectionOverride
		ENDIF
	ENDIF
	
	RETURN vPointAt
ENDFUNC

FUNC INT GET_CLOSEST_CHECKPOINT(VECTOR vPos)
	INT i
	FLOAT fClosest = 99999999
	INT iRet = 0
	REPEAT g_FMMC_STRUCT.iNumberOfCheckPoints i
		IF VDIST2(vPos, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint) < fClosest
			fClosest = VDIST2(vPos, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint)
			iRet = i
		ENDIF
	ENDREPEAT
	RETURN iRet
ENDFUNC

FUNC INT GET_CLOSEST_SECONDARY_CHECKPOINT(VECTOR vPos)
	INT i
	FLOAT fClosest = 99999999
	INT iRet = 0
	REPEAT g_FMMC_STRUCT.iNumberOfCheckPoints i
		IF VDIST2(vPos, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary) < fClosest
			fClosest = VDIST2(vPos, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
			iRet = i
		ENDIF
	ENDREPEAT
	RETURN iRet
ENDFUNC

PROC SET_CHECKPOINT_HEIGHT(CHECKPOINT_INDEX ciCheckpoint, INT iCheckpoint, BOOL bSecondary)
	
	FLOAT fMinHeight = 9.5
	FLOAT fMaxHeight = 9.5
	FLOAT fHeightRange = 100.0
	
	IF IS_BOAT_RACE_CREATOR()
	OR IS_CHECKPOINT_WATER(iCheckpoint, bSecondary)
		fMinHeight = 16.0
		fMaxHeight = 16.0
	ENDIF
	
	IF (!bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_SuperTall))
	OR (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_SuperTallSecondary))
		fMaxHeight = 250.0
		IF bSecondary
			fHeightRange = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckpointSuperTallShrinkRangeSecondary
		ELSE
			fHeightRange = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckpointSuperTallShrinkRange
		ENDIF
	ENDIF

	SET_CHECKPOINT_CYLINDER_HEIGHT(ciCheckpoint, fMinHeight, fMaxHeight, fHeightRange)
ENDPROC

FUNC CHECKPOINT_INDEX CREATE_CHECKPOINT_AT_ONSCREEN_POSITION(INT iCheckpoint, VECTOR vCheckpointPos, FLOAT fHeading, FLOAT fPitch, FLOAT fScale, BOOL bRound, BOOL bWater = FALSE, BOOL bAir = FALSE, BOOL bSecondary = FALSE, BOOL bHighlight = FALSE, BOOL bUnderwater = FALSE)
	
	CHECKPOINT_INDEX ciRet
	INT iR, iG, iB, iA
	
	FLOAT fPlacementIncrease
	IF IS_CHECKPOINT_AIR_STYLE(iCheckpoint, bSecondary)
		IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCheckpoint, bSecondary)
			fPlacementIncrease = 6.0
		ELSE
			fPlacementIncrease = 2.0
		ENDIF
	ELIF bRound
		fPlacementIncrease = 11.0
	ELIF IS_THIS_RC_CAR_RACE()
		fPlacementIncrease = RC_CAR_CHECKPOINT_PLACE_INC
	ELSE
		fPlacementIncrease = 4.0
		IF g_FMMC_STRUCT.sPlacedCheckpoint[iCheckPoint].fCheckpointVisualScale != 1.0
			fPlacementIncrease = GET_VISUAL_SCALE_PLACEMENT_MOD(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckPoint].fCheckpointVisualScale)
		ENDIF
	ENDIF
	
	BOOL bForceRed
	
	IF bSecondary
		bForceRed = IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED_SECONDARY)
	ELSE
		bForceRed = IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED)
	ENDIF
	
	BOOL bIsSecondaryTest = FALSE
	VECTOR vNextCheckpointPos = GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(vCheckpointPos, fHeading, <<0,3,0>>)
	CHECKPOINT_TYPE cpType = CHECKPOINT_TYPE_NEEDED(iCheckpoint, g_FMMC_STRUCT.iRaceClass, DEFAULT, DEFAULT, bSecondary)
	
	IF bHighlight
		IF IS_INVALID_CHECKPOINT(iCheckpoint, bSecondary)
		OR bForceRed
			GET_HUD_COLOUR(HUD_COLOUR_REDLIGHT, iR, iG, iB, iA)
		ELIF DOES_CHECKPOINT_HAVE_NO_RESPAWNS(iCheckpoint, bSecondary)
			GET_HUD_COLOUR(HUD_COLOUR_ORANGELIGHT, iR, iG, iB, iA)
		ELSE
			GET_HUD_COLOUR(HUD_COLOUR_YELLOWLIGHT, iR, iG, iB, iA)
		ENDIF
	ELSE
		IF IS_INVALID_CHECKPOINT(iCheckpoint, bSecondary)
		OR bForceRed
			GET_HUD_COLOUR(HUD_COLOUR_RED, iR, iG, iB, iA)
		ELIF DOES_CHECKPOINT_HAVE_NO_RESPAWNS(iCheckpoint, bSecondary)
			GET_HUD_COLOUR(HUD_COLOUR_ORANGE, iR, iG, iB, iA)
		ELSE
			GET_HUD_COLOUR(HUD_COLOUR_YELLOW, iR, iG, iB, iA)
		ENDIF
	ENDIF

	//Reset the bits
	IF bSecondary
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED_SECONDARY)
	ELSE
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED)
	ENDIF
	
	FLOAT fCheckpointSize = GET_CHECKPOINT_VISUAL_SIZE(bRound, fScale, bAir, bUnderWater, iCheckpoint, IS_THIS_RC_CAR_RACE())
	
	IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwenty, ciOptionsBS20_AllCheckpointsFlags)
		fPlacementIncrease = GET_VISUAL_SCALE_PLACEMENT_MOD(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckpointVisualScale)
	ENDIF
	
	ciRet = CREATE_CHECKPOINT(cpType,
							vCheckpointPos + <<0.0, 0.0, fPlacementIncrease>>,
							CHECKPOINT_POINT_AT(iCheckpoint, vCheckpointPos, vNextCheckpointPos + <<0.0, 0.0, fPOINT_AT_INCREASE>>, bIsSecondaryTest),
							fCheckPointSize,
							iR, iG, iB, 150)
	
	IF IS_CHECKPOINT_CUSTOM_RESPAWN_ROTATION(iCheckpoint, bIsSecondaryTest)
	OR IS_CHECKPOINT_NON_BILLBOARD(iCheckpoint, bIsSecondaryTest)
		SET_CHECKPOINT_FORCE_DIRECTION(ciRet)
		
		VECTOR vLookAtOffset = GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<fPitch, 0.0, fHeading>>) // The position that the checkpoint will point at, relative to the checkpoint position
		SET_CHECKPOINT_DIRECTION(ciRet, (vCheckpointPos + <<0.0, 0.0, fPlacementIncrease>>) + vLookAtOffset)
		
		IF IS_THIS_AN_ORIENTATION_CHECKPOINT(iCheckpoint, bSecondary, g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iNumberOfCheckPoints)
			SET_CHECKPOINT_DIRECTION(ciRet, (vCheckpointPos + <<0.0, 0.0, fPlacementIncrease>>) - vLookAtOffset)
		ENDIF
	ENDIF
	
	SET_CHECKPOINT_RGBA2(ciRet,iR, iG, iB, 150)
	IF IS_BOAT_RACE_CREATOR()
	OR bWater
	OR NOT IS_AIR_RACE_CREATOR()
		SET_CHECKPOINT_HEIGHT(ciRet, iCheckpoint, bSecondary)
	ENDIF
	
	IF NOT IS_AIR_RACE_CREATOR()
	AND NOT IS_BOAT_RACE_CREATOR()
	AND !bWater
	AND !bAir
	AND !bUnderwater
		CLIP_THE_CHECKPOINT(ciRet, vCheckpointPos)
	ENDIF
	
	RETURN ciRet
	
ENDFUNC

PROC MAINTAIN_CHECKPOINT_HIGHLIGHTING(CHECKPOINT_MARKER_STRUCT &sArray[])
	
	INT i
	REPEAT FMMC_MAX_NUM_CHECKPOINT_INDICES i
		IF sArray[i].bHighlight = TRUE
			IF (sArray[i].iCheckpoint <> sCurrentVarsStruct.iHightlightCheckpoint
			OR sArray[i].bSecondary != sCurrentVarsStruct.bHighlightSecondary)
				CLEAR_CHECKPOINT_MARKER_STRUCT(sArray[i])
			ENDIF
		ELSE
			IF (sArray[i].iCheckpoint = sCurrentVarsStruct.iHightlightCheckpoint
			OR sArray[i].bSecondary = sCurrentVarsStruct.bHighlightSecondary)
				CLEAR_CHECKPOINT_MARKER_STRUCT(sArray[i])
			ENDIF
		ENDIF
	ENDREPEAT
	
ENDPROC

PROC MAINTAIN_CHECKPOINT_INDICES(CHECKPOINT_MARKER_STRUCT &sArray[])
	
	INT i
	BOOL bRound, bWater, bAir, bUnderwater
	FLOAT fheading, fPitch
	
	MAINTAIN_CHECKPOINT_HIGHLIGHTING(sArray)
	
	GET_INDEXED_CHECKPOINTS(sCheckpointStruct.sCheckpointIndexStruct)
	
	REPEAT FMMC_MAX_NUM_CHECKPOINT_INDICES i
		
		IF sArray[i].ci != NULL
			IF (sArray[i].iCheckpoint = -1)
			OR (sArray[i].iCheckpoint != -1 AND NOT ARE_VECTORS_EQUAL(sArray[i].vCIPos, GET_POSITION_OF_INDEXED_CHECKPOINT(i, sArray)))
			OR IS_VECTOR_ZERO(sArray[i].vCIPos)
			OR (sArray[i].iCheckpoint != -1 AND IS_VECTOR_ZERO(GET_POSITION_OF_INDEXED_CHECKPOINT(i, sArray)))
			OR (sArray[i].iCheckpoint != -1  AND sArray[i].iCheckpoint = sFMMCmenu.iSelectedEntity AND sArray[i].bSecondary AND sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
			OR (sArray[i].iCheckpoint != -1  AND sArray[i].iCheckpoint = sFMMCmenu.iSelectedEntity AND !sArray[i].bSecondary AND sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT)
				PRINTLN("[SEC CHECK3] Removing checkpoint ", sArray[i].iCheckpoint, " from indexed checkpoint array")
				CLEAR_CHECKPOINT_MARKER_STRUCT(sArray[i])
			ENDIF
		ENDIF
		
		IF sArray[i].ci = NULL
		AND sArray[i].iCheckpoint > 0
			
			sArray[i].vCIPos = g_FMMC_STRUCT.sPlacedCheckpoint[sArray[i].iCheckpoint].vCheckPoint
			fheading = g_FMMC_STRUCT.sPlacedCheckpoint[sArray[i].iCheckpoint].fCheckPointRespawn
			fPitch = g_FMMC_STRUCT.sPlacedCheckpoint[sArray[i].iCheckpoint].fCheckPointPitch
			bRound = (IS_CHECKPOINT_ROUND(sArray[i].iCheckpoint, sArray[i].bSecondary) OR IS_THIS_A_WARPING_CHECKPOINT(sArray[i].iCheckpoint, sArray[i].bSecondary) OR IS_THIS_A_TRANSFORM_CHECKPOINT(sArray[i].iCheckpoint, sArray[i].bSecondary))
			bWater = IS_CHECKPOINT_WATER(sArray[i].iCheckpoint, sArray[i].bSecondary)
			bAir = IS_CHECKPOINT_AIR(sArray[i].iCheckpoint, sArray[i].bSecondary)
			bUnderwater = IS_CHECKPOINT_UNDERWATER(sArray[i].iCheckpoint, sArray[i].bSecondary)
			
			IF sArray[i].bSecondary
				sArray[i].vCIPos = g_FMMC_STRUCT.sPlacedCheckpoint[sArray[i].iCheckpoint].vCheckPointSecondary
				fheading = g_FMMC_STRUCT.sPlacedCheckpoint[sArray[i].iCheckpoint].fCheckPointRespawnSecondary
				fPitch = g_FMMC_STRUCT.sPlacedCheckpoint[sArray[i].iCheckpoint].fCheckPointPitchSecondary
			ENDIF
			
			IF NOT IS_VECTOR_ZERO(sArray[i].vCIPos)
				IF !(sArray[i].iCheckpoint = sFMMCmenu.iSelectedEntity AND sArray[i].bSecondary AND sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
				AND !(sArray[i].iCheckpoint = sFMMCmenu.iSelectedEntity AND !sArray[i].bSecondary AND sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT)
					IF IS_BIT_SET(iLocalBitset, biEntityInCorona)
						IF sArray[i].iCheckpoint = sCurrentVarsStruct.iHightlightCheckpoint
						AND sArray[i].bSecondary = sCurrentVarsStruct.bHighlightSecondary
							sArray[i].bHighlight = TRUE
						ENDIF
					ENDIF
					
					sArray[i].ci = CREATE_CHECKPOINT_AT_ONSCREEN_POSITION(sArray[i].iCheckpoint, sArray[i].vCIPos, fheading, fPitch, GET_CHECKPOINT_SCALE(sArray[i].iCheckpoint, sArray[i].bSecondary), bRound, bWater, bAir, sArray[i].bSecondary, sArray[i].bHighlight, bUnderwater)
				ENDIF
			ENDIF
			
		ENDIF
		
		IF sArray[i].ci != NULL
		
		ENDIF
		
	ENDREPEAT
	
ENDPROC

/// PURPOSE:
///    Debug command to check if a respawn position is too far from the checkpoint itself.
/// PARAMS:
///    i - Checkpoint number. needs to be further if it is the starting grid checkpoint
/// RETURNS:
///    The max distance a respawn position can be from teh checkpoint for that race type.
FUNC FLOAT GET_RESPAWN_FAIL_DISTANCE(INT i)
	FLOAT fMultiplyer
	IF i = 0
		fMultiplyer = 1.5
	ELSE
		fMultiplyer = 1.0
	ENDIF
	IF IS_GROUND_RACE_CREATOR()
		IF g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_SMALL
			RETURN 8.0 * fMultiplyer
		ELIF g_FMMC_STRUCT.iGridType = ciRC_GRID_TYPE_MEDIUM
			RETURN 15.0 * fMultiplyer
		ELSE
			RETURN 25.0 * fMultiplyer
		ENDIF
	ELIF IS_BOAT_RACE_CREATOR()
		RETURN 30.0 * fMultiplyer
	ELIF IS_AIR_RACE_CREATOR()
		RETURN 50.0 * fMultiplyer
	ENDIF
	
	RETURN 100.0
ENDFUNC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////            CHECKPOINT INSERTING   	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////


PROC STORE_CHECKPOINT_FOR_EDITING(INT iCheckpointNum, BOOL bSecondary)
	
	PRINTLN("[LH][cpswitch] storing for cp ",iCheckpointNum," - ", bSecondary)
	
	IF !bSecondary
		vTempStoreVec = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckPoint
		fTempHed = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointRespawn
		vTempCheckpointArrowDirectionOverride = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckpointArrowDirectionOverride
		iTempTransform = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointTransformIndex
		fTempScaleSecondary = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointScaleSecondary
	ELSE
		vTempStoreVec = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckPointSecondary
		fTempHed = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointRespawnSecondary
		vTempCheckpointArrowDirectionOverrideSecondary = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary
		iTempTransform = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointTransformIndexSecondary
	ENDIF
	
	fTempScale = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointScale
	fTempScaleSecondary = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointScaleSecondary
	fTempVisualScale = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointVisualScale
	iTempWrongWayTime = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointWrongWayTime
	iTempPassState = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState
	vTempHeight = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointHeight // + vTempStoreVec.z
	iTempCheckpointBitset = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset
	iTempCheckpointBitsetTwo = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitsetTwo
	
	iTempCPHelpText = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextToUse
	iTempCPHelpTextTriggerRadius = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextTriggerRadius
	iTempCPHelpTextLap = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextLap
	
	iTempDeluxoOption = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_DeluxoOption
	iTempStrombergOption = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_StrombergOption
	iTempDeluxoOption_Secondary = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_DeluxoOption_Secondary
	iTempStrombergOption_Secondary = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_StrombergOption_Secondary
	
	fTempSuperTallRange = g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckpointSuperTallShrinkRange
	fTempSuperTallRange_Secondary =	g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckpointSuperTallShrinkRangeSecondary

	bSafeToRevert = TRUE
ENDPROC

PROC REVERT_TO_STORED_CHECKPOINT(INT iCheckpointNum, BOOL bSecondary)
	
	IF bSafeToRevert
		PRINTLN("[LH][cpswitch] REVERTING TO cp ",iCheckpointNum," - ", bSecondary, " Tempvec = ", vTempStoreVec)
		
		IF !bSecondary
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckPoint = vTempStoreVec
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointRespawn = fTempHed
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckpointArrowDirectionOverride = vTempCheckpointArrowDirectionOverride
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointTransformIndex = iTempTransform
			
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointScaleSecondary = fTempScaleSecondary
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_DeluxoOption = iTempDeluxoOption
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_StrombergOption = iTempStrombergOption
			
		ELSE
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointScale = fTempScale
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointVisualScale = fTempVisualScale
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckPointSecondary = vTempStoreVec
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointRespawnSecondary = fTempHed
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary = vTempCheckpointArrowDirectionOverrideSecondary
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointTransformIndexSecondary = iTempTransform
			
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_DeluxoOption_Secondary = iTempDeluxoOption_Secondary
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_StrombergOption_Secondary = iTempStrombergOption_Secondary
			
		ENDIF
		
		
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointWrongWayTime = iTempWrongWayTime
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState = iTempPassState
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointHeight = vTempHeight
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset = iTempCheckpointBitset
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitsetTwo = iTempCheckpointBitsetTwo
		
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextToUse = iTempCPHelpText
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextTriggerRadius = iTempCPHelpTextTriggerRadius
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextLap = 			iTempCPHelpTextLap
		
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckpointSuperTallShrinkRange	= fTempSuperTallRange
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckpointSuperTallShrinkRangeSecondary	= fTempSuperTallRange_Secondary
				
		bSafeToRevert = FALSE
	ELSE
		PRINTLN("[CPSwitch] Not safe to revert!")
	ENDIF
	
ENDPROC

//Move the stored mission array up one
FUNC BOOL INSERT_CHECKPOINT_IN_ARRAY(INT iStart)
	//Only add if you can
	IF g_FMMC_STRUCT.iNumberOfCheckPoints < GET_FMMC_MAX_NUM_CHECKPOINTS()-1
		
		//Only move up to the current max
		
		INT i, loopCount 
		//Move from the start position to the end position
		FOR i = iStart TO (g_FMMC_STRUCT.iNumberOfCheckPoints)
			//Inverse the loop
			INT iReverse = (g_FMMC_STRUCT.iNumberOfCheckPoints - loopCount)
			//make sure we don't array over run
			IF iReverse >= 0
			AND iReverse < (GET_FMMC_MAX_NUM_CHECKPOINTS() - 2)
				//Move it up
				MOVE_CHECKPOINT_DATA(iReverse + 1, iReverse)
			ENDIF
			loopCount++
		ENDFOR 
		
		//increase the number of check points
		g_FMMC_STRUCT.iNumberOfCheckPoints++
		
		CLEAR_CHECKPOINT_DATA(iStart+1)
				
		MPGlobalsScoreHud.iGoalFadeFlashing_GenericScore[0] = 255
		REINIT_NET_TIMER(MPGlobalsScoreHud.iGoalMetFlashing_GenericScore[0], TRUE)
		
		STORE_CHECKPOINT_FOR_EDITING(iStart+1, FALSE)
		g_FMMC_STRUCT.sPlacedCheckpoint[iStart+1].vCheckPoint = sCurrentVarsStruct.vCoronaPos
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iStart+1].iCheckpointBitset, ciCHECKPOINT_RESTRICTED_SPACE)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iStart+1].iCheckpointBitsetTwo, ciCHECKPOINT_RESTRICTED_SPACE_SECONDARY)
		
		IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iStart+1].iCheckpointBitset, ciCHECKPOINT_WARP)
			CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iStart+1].iCheckpointBitset, ciCHECKPOINT_WARP)
		ENDIF
		
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iStart+1].iCheckpointBitsetTwo, ciCHECKPOINT_SWAP_DRIVER_AND_PASSENGER)
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iStart+1].iCheckpointBitsetTwo, ciCHECKPOINT_SWAP_DRIVER_AND_PASSENGER_SECONDARY)
		RETURN TRUE
	ELSE
		RETURN FALSE
	ENDIF
ENDFUNC

/// PURPOSE:
///   	Tells what side of a plane a point is on
/// PARAMS:
///     pNorm - plane normal
///    	pOrg - plane origin
///    	v - point we want to check
///	RETURNS:
///     Returns -1 if behind plane, +1 if in front and 0 if on plane
FUNC BOOL GET_PLANE_SIDE(VECTOR Vchekpoin1, VECTOR Vchekpoin2, VECTOR v)
	
	VECTOR pNorm
	
	pNorm = NORMALISE_VECTOR(Vchekpoin2 - Vchekpoin1)
	
	FLOAT dot = DOT_PRODUCT(v - Vchekpoin1, pNorm)
	
	RETURN dot > 0
	
ENDFUNC

FUNC BOOL CHECK_CORONA_CHECKPOINT_DISTANCE(INT iStartPoint)
	
	VECTOR Vchekpoin1
	VECTOR Vchekpoin2
	VECTOR VCorona
	
	FLOAT fCheckdistance
	FLOAT fCoronadistance
	
	VCorona = sCurrentVarsStruct.vCoronaPos
	Vchekpoin1 = g_FMMC_STRUCT.sPlacedCheckpoint[iStartPoint].vCheckPoint
	Vchekpoin2 = g_FMMC_STRUCT.sPlacedCheckpoint[iStartPoint+1].vCheckPoint
	
	IF iStartPoint+1 > g_FMMC_STRUCT.iNumberOfCheckPoints-1
		Vchekpoin2 = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
	ENDIF
	
	//Distance to first checkpoint
	fCheckdistance = GET_DISTANCE_BETWEEN_COORDS(Vchekpoin2, Vchekpoin1)
	//Corona distance
	fCoronadistance = GET_DISTANCE_BETWEEN_COORDS(VCorona, Vchekpoin1)
	
	IF fCoronadistance > fCheckdistance
	OR NOT GET_PLANE_SIDE(Vchekpoin1,Vchekpoin2,VCorona)
       RETURN FALSE
	ENDIF
	
	RETURN TRUE
	
ENDFUNC

FUNC BOOL CHECK_FOR_CORONA_INSERT(INT iStartPoint)
	
	VECTOR Corona
	VECTOR Vector1
	VECTOR Vector2
	VECTOR VReturnVec
	FLOAT fDistanceFromLine, fDist
	
	Corona = sCurrentVarsStruct.vCoronaPos
	Vector1 = g_FMMC_STRUCT.sPlacedCheckpoint[iStartPoint].vCheckPoint
	Vector2 = g_FMMC_STRUCT.sPlacedCheckpoint[iStartPoint+1].vCheckPoint
	
	IF IS_RACE_P2P()
		IF iStartPoint+1 > g_FMMC_STRUCT.iNumberOfCheckPoints-1
			RETURN FALSE
		ENDIF
	ELSE
		IF iStartPoint+1 > g_FMMC_STRUCT.iNumberOfCheckPoints-1
			Vector2 = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
		ENDIF
	ENDIF
	
	VReturnVec = GET_CLOSEST_POINT_ON_LINE(Corona,Vector1,Vector2)
	
	IF NOT CHECK_CORONA_CHECKPOINT_DISTANCE(iStartPoint)
		RETURN FALSE
	ENDIF
	
	//url:bugstar:4400140
	IF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_CUSTOM
	OR sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 3 AND g_FMMC_Struct.iCheckpointFunctionality = ciTRANSFORM_CHECKPOINT
		RETURN FALSE
	ENDIF
	
	IF IS_AIR_RACE_CREATOR()
		fDistanceFromLine = 10
		IF Corona.z < VReturnVec.z + 15
		OR Corona.z > VReturnVec.z - 15
			Corona.z = VReturnVec.z
		ENDIF
	ELSE
		fDistanceFromLine = 2.5
	ENDIF
	fDist = GET_DISTANCE_BETWEEN_COORDS(VReturnVec, Corona)
	IF fDist < fDistanceFromLine
		// Check if there is something between the corona and the line
		IF IS_GROUND_RACE_CREATOR()
			FLOAT fCoronaZ
			IF GET_GROUND_Z_FOR_3D_COORD(Corona+<<0,0,1>>,fCoronaZ)
				IF fCoronaZ > (VReturnVec.z+1.0)
					RETURN FALSE
				ENDIF
			ENDIF
		ENDIF
		
		IF NOT IS_BIT_SET(iHelpBitSet, bCanInsertCheck)
			SET_BIT(iHelpBitSet, bCanInsertCheck)
		ENDIF
		
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

PROC DEAL_WITH_INSERTING_CHECKPOINT()
	
	IF NOT IS_BIT_SET(iHelpBitSet, bCanInsertCheck)
		INT i
		FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints -1
			IF CHECK_FOR_CORONA_INSERT(i)
			AND NOT IS_ANY_OTHER_CHECK_POINT_IN_CORONA(sCurrentVarsStruct, sFMMCMenu, 3.0)
				iCheckPointToUpdate = i
				PRINTLN("1 - iCheckPointToUpdate = ", iCheckPointToUpdate)
			ENDIF
		ENDFOR
	ELSE
		IF NOT CHECK_FOR_CORONA_INSERT(iCheckPointToUpdate)
		OR IS_ANY_OTHER_CHECK_POINT_IN_CORONA(sCurrentVarsStruct, sFMMCMenu , 3.0)
			CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
		ENDIF
	ENDIF
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////            CHECKPOINT PLACEMENT   	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

/// PURPOSE: Set the alpha of the checkpoint vehicles in the creator
/// PARAMS:
///    iAlpha - Alpha value.
PROC SET_CHECKPOINT_VEHICLE_VISIBILITY(INT iAlpha = 0)
	INT i
	FOR i = 0 TO 2
		IF DOES_ENTITY_EXIST(checkpointVehicles[i])
			SET_ENTITY_ALPHA(checkpointVehicles[i], iAlpha, FALSE)
		ENDIF
	ENDFOR
ENDPROC

/// PURPOSE:
///    Returns the offset off the corona position for the respawn number.
/// PARAMS:
///    i - The respawn position number
/// RETURNS:
///    The offset value from the corona
FUNC VECTOR CHECKPOINT_VEHICLE_OFFSET(INT i)
	SWITCH i
		CASE 0 RETURN <<-0.5 -g_FMMC_STRUCT.fLR_GridSpacing/2,-1 -g_FMMC_STRUCT.fUD_GridSpacing/2,0.5>> BREAK
		CASE 1 RETURN <<0.5 +g_FMMC_STRUCT.fLR_GridSpacing/2,-1 -g_FMMC_STRUCT.fUD_GridSpacing/2,0.5>> BREAK
		CASE 2 RETURN <<0,-g_FMMC_STRUCT.fUD_GridSpacing - (g_FMMC_STRUCT.fUD_GridSpacing/2),0.5>> BREAK
	ENDSWITCH
	
	RETURN <<0,0,0>>
ENDFUNC

PROC SET_ENTITY_ROTATION_FOR_NON_BILLBOARD_RESPAWN(ENTITY_INDEX entity, FLOAT fCurrentCheckPointPitch, FLOAT fCreationHeading)
	FLOAT yRotation
	IF fCurrentCheckPointPitch > 90.0
	OR fCurrentCheckPointPitch < -90.0
		yRotation = 180.0
	ENDIF
	SET_ENTITY_ROTATION(entity, <<fCurrentCheckPointPitch,yRotation,fCreationHeading>>)
ENDPROC

FUNC VECTOR CHECKPOINT_ROTATED_VEHICLE_OFFSET(INT i, FLOAT fCreationHeading, FLOAT fCurrentCheckPointPitch)
	SET_ENTITY_ROTATION_FOR_NON_BILLBOARD_RESPAWN(oiRepawnAnchor, fCurrentCheckPointPitch, fCreationHeading)
	RETURN GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(oiRepawnAnchor, CHECKPOINT_VEHICLE_OFFSET(i))
ENDFUNC

FUNC VECTOR CHECKPOINT_RESPAWN_BASE_OFFSET(VECTOR vBasePos)
	RETURN GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(vBasePos, sCurrentVarsStruct.fCreationHeading, <<0,-sFMMCMenu.fCheckpointRespawnOffset,sFMMCMenu.fCheckpointRespawnHeightOffset>>)
ENDFUNC

/// PURPOSE:
///    Checks to see if the vehicle respawn position is above water in boat races.
/// PARAMS:
///    i - The respawn number
/// RETURNS:
///    TRUE if above water in a Boat race. Otherwise it is false.
FUNC BOOL WATER_VEHICLE_RESPAWN_ABOVE_WATER(INT i)
	IF IS_BOAT_RACE_CREATOR()
		VECTOR vTempReturn
		FLOAT fLowPointOffset = ABSF(sFMMCmenu.fCheckpointRespawnHeightOffset)+2
		IF TEST_PROBE_AGAINST_ALL_WATER(GET_ENTITY_COORDS(checkpointVehicles[i]) + <<0,0,0.5>>,GET_ENTITY_COORDS(checkpointVehicles[i]) - <<0,0,fLowPointOffset>>,SCRIPT_INCLUDE_MOVER,vTempReturn) = SCRIPT_WATER_TEST_RESULT_WATER			
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL HAS_RESPAWN_PASSED_VALIDITY_CHECKS(INT i, BOOL bPlacedOnGround, BOOL bWarpPass)
	
	//Allow devs to force place in some circumstances
	IF FMMC_IS_ROCKSTAR_DEV()
	AND IS_TRANSFORM_RACE()
	AND IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_X)
	AND (sFMMCMenu.fCheckpointRespawnOffset != 0 OR sFMMCMenu.fCheckpointRespawnHeightOffset != 0 OR IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_RESPAWN_OFFSET))
		PRINTLN("RESPAWN PASS CHECKS ", i," - Dev forcing Pass")
		RETURN TRUE
	ENDIF
	
	IF IS_AIR_RACE_CREATOR()
	OR IS_CURRENT_CHECKPOINT_AIR(sFMMCmenu)
		PRINTLN("RESPAWN PASS CHECKS ", i," - Air race creator - passing")
		RETURN TRUE
	ENDIF
	
	//Outright Fail Conditions
	IF IS_BOAT_RACE_CREATOR()
		IF NOT WATER_VEHICLE_RESPAWN_ABOVE_WATER(i)
			PRINTLN("RESPAWN PASS CHECKS ", i," - Respawn not above water in boat race - failing")
			RETURN FALSE
		ENDIF
	ENDIF
	
	IF IS_PUBLIC_ARENA_CREATOR()
		VECTOR vCoords = GET_ENTITY_COORDS(checkpointVehicles[i])
		
		IF vCoords.z > 175.0
		OR NOT IS_VECTOR_IN_INTERIOR_INSTANCE(vCoords, g_ArenaInterior)
			PRINTLN("RESPAWN PASS CHECKS ", i," - Respawn is too high up in the Arena or not in the Arena at all - failing")
			RETURN FALSE
		ENDIF
	ENDIF
	
	IF IS_INVALID_VEHICLE_IN_WATER(checkpointVehicles[i])
		PRINTLN("RESPAWN PASS CHECKS ", i," - Respawn not above water level - failing")
		//TEXT_LABEL_63 tlDebugText = "Respawn not above water level - failing"
		//DRAW_DEBUG_TEXT_2D(tlDebugText, <<0.5, 0.5 + (TO_FLOAT(i) * 0.04), 0.5>>)
		RETURN FALSE
	ENDIF
	
	IF WAS_LAST_CHECKPOINT_A_WARP(sFMMCMenu)
	AND bWarpPass = FALSE
		PRINTLN("RESPAWN PASS CHECKS ", i," - Hasn't passed warp LOS check - failing")
		RETURN FALSE
	ENDIF
	
	//Pass Conditions
	IF IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
		PRINTLN("RESPAWN PASS CHECKS ", i," - In the air - pass")
		RETURN TRUE
	ENDIF
	
	IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
		IF GET_ENTITY_HEIGHT_ABOVE_GROUND(PLAYER_PED_ID()) > 5.0
			PRINTLN("RESPAWN PASS CHECKS ", i," - Player is driving/flying in the air - pass")
			RETURN TRUE
		ENDIF
	ENDIF
	
	IF bPlacedOnGround = TRUE
		
		IF NOT DOES_ENTITY_EXIST(checkpointVehicles[i])
			RETURN FALSE
		ENDIF
		
		FLOAT fZCheck = 0
		VECTOR vPCoords = GET_ENTITY_COORDS(checkpointVehicles[i])
		FLOAT fCurZ = vPCoords.z
		FLOAT fBuffer = 3.5
		
		IF GET_GROUND_Z_FOR_3D_COORD(vPCoords, fZCheck, FALSE, TRUE)
			IF fZCheck > (fCurZ + fBuffer)
				PRINTLN("RESPAWN PASS CHECKS ", i," - on the ground - passing")
				//DRAW_DEBUG_TEXT_2D("Passing", <<0.5, 0.25 + (i * 0.2), 0.5>>)
				//DRAW_DEBUG_LINE(vPCoords, <<vPCoords.x, vPCoords.y, fZCheck>>)
				RETURN TRUE
			ELSE
				PRINTLN("RESPAWN PASS CHECKS ", i," - we appear to be under the ground - Returning true anyway because this appears to be the case even in some valid cases")
				//DRAW_DEBUG_TEXT_2D("Under the ground - TRUE", <<0.5, 0.25 + (i * 0.2), 0.5>>)
				//DRAW_DEBUG_LINE(vPCoords, <<vPCoords.x, vPCoords.y, fZCheck>>)
				RETURN TRUE
			ENDIF
		ELSE
			PRINTLN("RESPAWN PASS CHECKS ", i," - GET_GROUND_Z_FOR_3D_COORD failed")
			//DRAW_DEBUG_TEXT_2D("Get coord failed", <<0.5, 0.25 + (i * 0.2), 0.5>>)
			RETURN FALSE
		ENDIF
	ENDIF
	
	PRINTLN("RESPAWN PASS CHECKS ", i," - failing by default")
	RETURN FALSE
	
ENDFUNC

/// PURPOSE:
///    Cycles through each checkpoint position and determines if the respawn position is valid
/// PARAMS:
///    bSetTheGlobalPositions - Should g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawn.vRespawnPos[i] be set 
///    iCheckpointNum - The checkpoint number
/// RETURNS:
///    TRUE when it has a value for each respawn position, valid or not.
FUNC BOOL CHECKPOINT_CAR_VALID_CHECK(BOOL bSetTheGlobalPositions = FALSE, INT iCheckpointNum = -1, BOOL bSecondary = FALSE)
	
	VECTOR vLoadArea
	vLoadArea = GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(sCurrentVarsStruct.vCoronaPos, sCurrentVarsStruct.fCreationHeading, <<0,-g_FMMC_STRUCT.fUD_GridSpacing,0>>)
	
	SET_FORCE_OBJECT_THIS_FRAME(vLoadArea, 15)
	
	BOOL bPlacedOnGround[3]
	bPlacedOnGround[0] = TRUE
	bPlacedOnGround[1] = TRUE
	bPlacedOnGround[2] = TRUE
	
	INT i
	FOR i = 0 To 2
		
		IF NOT IS_CURRENT_CHECKPOINT_AIR_STYLE(sFMMCMenu)
			IF DOES_ENTITY_EXIST(checkpointVehicles[i])
				IF NOT POSITION_IS_ABOVE_WATER_LEVEL(GET_ENTITY_COORDS(checkpointVehicles[i]))
				AND NOT IS_BOAT_RACE_CREATOR()
					IF SET_VEHICLE_ON_GROUND_PROPERLY(checkpointVehicles[i])
						bPlacedOnGround[i] = TRUE
					ELSE
						bPlacedOnGround[i] = FALSE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
		
		IF bFinishedTheCPRespawnTest[i] = FALSE
			IF sButtonShapeTest[i].bDoStartShapeTest = FALSE
				sButtonShapeTest[i].bDoStartShapeTest = TRUE
				sButtonShapeTest[i].vPos = <<0,0,0>>
				IS_AREA_AROUND_GRID_CLEAR(sButtonShapeTest[i], g_FMMC_STRUCT.fLR_GridSpacing, g_FMMC_STRUCT.fUD_GridSpacing, checkpointVehicles[i], viPlayerCar, i)	
				IF DOES_ENTITY_EXIST(checkpointVehicles[i])
					vStartLOSPos[i] = GET_ENTITY_COORDS(checkpointVehicles[i])
					vTargetLOSPos[i] = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(checkpointVehicles[i], <<0.0, fFarPoint, 0.0>>)
					
					ENTITY_INDEX eiDisc = sCurrentVarsStruct.obCoronaObject
					IF NOT DOES_ENTITY_EXIST(eiDisc)
						eiDisc = NULL
					ENDIF
					//losCPProbe[i] = START_SHAPE_TEST_LOS_PROBE(vStartLOSPos[i],vTargetLOSPos[i],SCRIPT_INCLUDE_MOVER|SCRIPT_INCLUDE_OBJECT, eiDisc)
					losCPProbe[i] = START_SHAPE_TEST_CAPSULE(vStartLOSPos[i], vTargetLOSPos[i], 0.135, SCRIPT_INCLUDE_MOVER|SCRIPT_INCLUDE_OBJECT, eiDisc)
				ENDIF
			ELSE
				INT iCollision
				iCollision = 0
				VECTOR vCollision = <<0,0,0>>
				VECTOR vNormal = <<0,0,0>>
				ENTITY_INDEX hitEntity = NULL
				
				BOOL bWarpPass = TRUE
				BOOL bLosPass = FALSE
				
				IF GET_SHAPE_TEST_RESULT(losCPProbe[i],iCollision,vCollision,vNormal,hitEntity) = SHAPETEST_STATUS_RESULTS_READY
					
					RELEASE_SCRIPT_GUID_FROM_ENTITY(hitEntity)
					
					IF ARE_VECTORS_ALMOST_EQUAL(vCollision, vTargetLOSPos[i])
					OR ARE_VECTORS_ALMOST_EQUAL(vCollision, sCurrentVarsStruct.vCoronaPos)
					OR IS_VECTOR_ZERO(vCollision)
						bLosPass = TRUE
					ENDIF
					
					//Don't let it pass if it's the exit point of a warp checkpoint
					IF NOT IS_VECTOR_ZERO(vCollision)
						bWarpPass = FALSE
						fWarpFailDist[i] = ABSF(VDIST_2D(vStartLOSPos[i],vCollision))
					ELSE
						fWarpFailDist[i] = fFarPoint
					ENDIF
					
				ELIF GET_SHAPE_TEST_RESULT(losCPProbe[i],iCollision,vCollision,vNormal,hitEntity) = SHAPETEST_STATUS_NONEXISTENT
					
					RELEASE_SCRIPT_GUID_FROM_ENTITY(hitEntity)
					bFinishedTheCPRespawnTest[i] = TRUE
					bPassedTheCPRespawnTest[i] = FALSE
					sButtonShapeTest[i].stiShapeTest  = NULL
					
				ENDIF
				
				IF bLosPass = TRUE
				OR bWarpPass = FALSE
					PRINTLN("RESPAWN PASS CHECKS ", i," - passed LOS test")
					IF IS_AREA_AROUND_GRID_CLEAR(sButtonShapeTest[i], g_FMMC_STRUCT.fLR_GridSpacing, g_FMMC_STRUCT.fUD_GridSpacing, checkpointVehicles[i], viPlayerCar, i)	
					OR (FMMC_IS_ROCKSTAR_DEV() AND IS_TRANSFORM_RACE() AND (sFMMCMenu.fCheckpointRespawnOffset != 0 OR sFMMCMenu.fCheckpointRespawnHeightOffset != 0 OR IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_RESPAWN_OFFSET)) AND IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_X))	
						PRINTLN("RESPAWN PASS CHECKS ", i," - checking proper text")
						IF HAS_RESPAWN_PASSED_VALIDITY_CHECKS(i, bPlacedOnGround[i], bWarpPass)
							
							iNumButtonCarsPassed++
							bFinishedTheCPRespawnTest[i] = TRUE
							bPassedTheCPRespawnTest[i] = TRUE
							IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
							AND NOT IS_BIT_SET(iLocalBitset, biEntityInCorona)
								SET_RESPAWN_VEHICLE_COLOURS(i, 111, 256)
							ELSE
								SET_RESPAWN_VEHICLE_COLOURS(i, 111, 90)
							ENDIF
							
							IF bWarpPass
								iNumWarpPasses++
							ENDIF
							
							IF DOES_ENTITY_EXIST(checkpointVehicles[i])
								IF bSetTheGlobalPositions
									IF bSecondary
										g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawnSecondary.vRespawnPos[i] = GET_ENTITY_COORDS(checkpointVehicles[i])
									ELSE
										g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawn.vRespawnPos[i] = GET_ENTITY_COORDS(checkpointVehicles[i])
									ENDIF
								ENDIF
							ENDIF
							
						ELSE
							
							IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
							AND NOT IS_BIT_SET(iLocalBitset, biEntityInCorona)
								SET_RESPAWN_VEHICLE_COLOURS(i, 27, 150)
							ELSE
								SET_RESPAWN_VEHICLE_COLOURS(i, 27, 150)
							ENDIF
							bFinishedTheCPRespawnTest[i] = TRUE
							bPassedTheCPRespawnTest[i] = FALSE
							IF bSetTheGlobalPositions
								IF bSecondary
									g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawnSecondary.vRespawnPos[i] = <<0,0,0>>
								ELSE
									g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawn.vRespawnPos[i] = <<0,0,0>>
								ENDIF
							ENDIF
							
						ENDIF
					ELSE
						IF sButtonShapeTest[i].bDoStartShapeTest = FALSE
							IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
							AND NOT IS_BIT_SET(iLocalBitset, biEntityInCorona)
								SET_RESPAWN_VEHICLE_COLOURS(i, 27, 150)
							ELSE
								SET_RESPAWN_VEHICLE_COLOURS(i, 27, 90)
							ENDIF
							bFinishedTheCPRespawnTest[i] = TRUE
							bPassedTheCPRespawnTest[i] = FALSE
							IF bSetTheGlobalPositions
								IF bSecondary
									g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawnSecondary.vRespawnPos[i] = <<0,0,0>>
								ELSE
									g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawn.vRespawnPos[i] = <<0,0,0>>
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				ENDIF				
			ENDIF
		ENDIF
		
		IF DOES_ENTITY_EXIST(checkpointVehicles[i])
			VECTOR pos = GET_ENTITY_COORDS(checkpointVehicles[i])
			
			//If you are too close to any of these objects then this is not a valid position
			IF (GET_CLOSEST_OBJECT_OF_TYPE(pos, cfRequiredDistanceFromAirBoost, INT_TO_ENUM(MODEL_NAMES, HASH("ar_prop_ar_speed_ring")), FALSE, FALSE, FALSE) != NULL)
			OR (GET_CLOSEST_OBJECT_OF_TYPE(pos, cfRequiredDistanceFromAirBoost_Tube, INT_TO_ENUM(MODEL_NAMES, HASH("ar_Prop_AR_Tube_Speed")), FALSE, FALSE, FALSE) != NULL)
			OR (GET_CLOSEST_OBJECT_OF_TYPE(pos, cfRequiredDistanceFromAirBoost_Tube_2x, INT_TO_ENUM(MODEL_NAMES, HASH("ar_Prop_AR_Tube_2x_Speed")), FALSE, FALSE, FALSE) != NULL)
			OR (GET_CLOSEST_OBJECT_OF_TYPE(pos, cfRequiredDistanceFromAirBoost_Tube_4x, INT_TO_ENUM(MODEL_NAMES, HASH("ar_Prop_AR_Tube_4x_Speed")), FALSE, FALSE, FALSE) != NULL)
				//Fail the test
				IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				AND NOT IS_BIT_SET(iLocalBitset, biEntityInCorona)
					SET_RESPAWN_VEHICLE_COLOURS(i, 27, 90)
				ELSE
					SET_RESPAWN_VEHICLE_COLOURS(i, 27, 90)
				ENDIF
				
				bFinishedTheCPRespawnTest[i] = TRUE
				bPassedTheCPRespawnTest[i] = FALSE
				IF bSetTheGlobalPositions
					IF bSecondary
						g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawnSecondary.vRespawnPos[i] = <<0,0,0>>
					ELSE
						g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawn.vRespawnPos[i] = <<0,0,0>>
					ENDIF
				ENDIF
				
				SET_BIT(sCurrentVarsStruct.iFailPlacementReason[GET_LONG_BITSET_INDEX(bTooCloseToBoostRing)], bTooCloseToBoostRing)
			ELSE
				CLEAR_BIT(sCurrentVarsStruct.iFailPlacementReason[GET_LONG_BITSET_INDEX(bTooCloseToBoostRing)], bTooCloseToBoostRing)
			ENDIF
		ENDIF
	ENDFOR
	
	INT j
	j = 0
	FOR i = 0 To 2
		IF bFinishedTheCPRespawnTest[i] = TRUE
			j++
		ENDIF
	ENDFOR
	
	if j >= 3
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

PROC DEAL_WITH_OVERRIDING_CHECKPOINT_POSITION(VECTOR &vCheckpointPos)
	IF IS_CURRENT_CHECKPOINT_OVERRIDDEN(sFMMCmenu)
		IF IS_VECTOR_ZERO(sFMMCmenu.vOverridePosition)
			SET_OVERRIDE_POSITION_COORDS(sFMMCmenu, vCheckpointPos)
		ENDIF
		IF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_OVERRIDE
			FLOAT fBaseChange = 0.01, fMaxChange = 1.0, fAccel = 0.01

			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_X_VALUE
				EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOverridePosition.x, -10000.0, 10000.0, FALSE, fBaseChange, fMaxChange, fAccel)
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_Y_VALUE																								   
				EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOverridePosition.y, -10000.0, 10000.0, FALSE, fBaseChange, fMaxChange, fAccel)
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_Z_VALUE																								   
				EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOverridePosition.z, GET_MIN_Z_PLACEMENT_CAP(), GET_MAX_Z_PLACEMENT_CAP(), FALSE, fBaseChange, fMaxChange, fAccel)
			ENDIF
			IF sFMMCmenu.iButtonPressTime > 0
				REFRESH_MENU(sFMMCmenu)
			ENDIF
		ENDIF
		vCheckpointPos = sFMMCmenu.vOverridePosition
	ENDIF
ENDPROC

FUNC INT GET_CURRENT_CHECKPOINT_ORIENTATION_STATE(INT iCheckpointNum, BOOL bSecondary = FALSE)
	INT iBitOffset
	IF bSecondary
		iBitOffset = 4
	ENDIF
	IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState, CHECKPOINT_PASS_STATE_UPRIGHT+iBitOffset)
		RETURN CHECKPOINT_PASS_STATE_UPRIGHT
	ELIF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState, CHECKPOINT_PASS_STATE_RIGHT+iBitOffset)
		RETURN CHECKPOINT_PASS_STATE_RIGHT
	ELIF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState, CHECKPOINT_PASS_STATE_UPSIDE_DOWN+iBitOffset)
		RETURN CHECKPOINT_PASS_STATE_UPSIDE_DOWN
	ELIF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState, CHECKPOINT_PASS_STATE_LEFT+iBitOffset)
		RETURN CHECKPOINT_PASS_STATE_LEFT
	ENDIF
	RETURN -1
ENDFUNC

PROC SET_CHECKPOINT_ORIENTATION_STATES(INT iCheckpointNum, INT iPassState, BOOL bSecondary = FALSE)
	INT iBitOffset
	IF bSecondary
		iBitOffset = 4
	ENDIF
	CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState, CHECKPOINT_PASS_STATE_UPRIGHT+iBitOffset)
	CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState, CHECKPOINT_PASS_STATE_RIGHT+iBitOffset)
	CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState, CHECKPOINT_PASS_STATE_UPSIDE_DOWN+iBitOffset)
	CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState, CHECKPOINT_PASS_STATE_LEFT+iBitOffset)
	IF iPassState > -1
		SET_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointPassState, iPassState+iBitOffset)
	ENDIF
ENDPROC

/// PURPOSE:
/// Used to edit/update currently selected checkpoint - While in edit checkpoint selection. 
PROC UPDATE_CURRENT_CHECK_POINT(INT iCheckpointNum, VECTOR newVector, BOOL bSecondary = FALSE)
	#IF IS_DEBUG_BUILD PRINT_TUT_STRING("UPDATE_CURRENT_CHECK_POINT Can be placed here") #ENDIF
	
	g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset		= sFMMCmenu.iCurrentCheckpointBitset
	g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitsetTwo	= sFMMCmenu.iCurrentCheckpointBitsetTwo
	
	IF bSecondary
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckPointSecondary			= newVector
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointRespawnSecondary	= sCurrentVarsStruct.fCreationHeading
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointScaleSecondary		= sFMMCmenu.fCurrentCheckpointScale
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointPitchSecondary		= sFMMCmenu.fCurrentCheckPointPitch
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary	= sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointTransformIndexSecondary			= sFMMCmenu.iCurrentCheckpointTransform
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawnSecondary.fRespawnOverride = sFMMCMenu.fCheckpointRespawnOffset
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckpointSuperTallShrinkRangeSecondary		= sFMMCmenu.fCurrentCheckpointSuperTallRange
		
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_DeluxoOption_Secondary	= sFMMCmenu.iCurrentCheckpoint_DeluxoOption_Secondary
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_StrombergOption_Secondary	= sFMMCmenu.iCurrentCheckpoint_StrombergOption_Secondary
		
		SET_CHECKPOINT_ORIENTATION_STATES(iCheckpointNum, sFMMCmenu.iCurrentCheckpointPassState, TRUE)
		
		IF IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_GIVE_HELPTEXT_TO_SECONDARY_CHECKPOINT)
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextToUse			= sFMMCmenu.iCheckpointHelpTextToUse
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextTriggerRadius	= sFMMCmenu.iCheckpointHelpTextTriggerRadius
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextLap			= sFMMCmenu.iCheckpointHelpTextLap
			PRINTLN("[UPDATE_CURRENT_CHECK_POINT] Dropping 2ndary checkpoint and saving the helptext")
		ENDIF
		
	ELSE
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckPoint					= newVector
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointHeight				= sFMMCmenu.fCreationHeightIncrease
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointScale				= sFMMCmenu.fCurrentCheckpointScale
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointVisualScale		= sFMMCmenu.fCurrentCheckpointVisualScale
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointRespawn			= sCurrentVarsStruct.fCreationHeading
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointWrongWayTime		= sFMMCmenu.iCheckpointWrongWayTime
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckPointPitch				= sFMMCmenu.fCurrentCheckPointPitch
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].vCheckpointArrowDirectionOverride	= sFMMCmenu.vCurrentCheckpointArrowDirectionOverride
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].sCheckpointRespawn.fRespawnOverride = sFMMCMenu.fCheckpointRespawnOffset
		
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_DeluxoOption	= sFMMCmenu.iCurrentCheckpoint_DeluxoOption
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckPoint_StrombergOption	= sFMMCmenu.iCurrentCheckpoint_StrombergOption
		
		IF NOT IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_GIVE_HELPTEXT_TO_SECONDARY_CHECKPOINT)
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextToUse			= sFMMCmenu.iCheckpointHelpTextToUse
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextTriggerRadius	= sFMMCmenu.iCheckpointHelpTextTriggerRadius
			g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointHelpTextLap			= sFMMCmenu.iCheckpointHelpTextLap
		ENDIF
		
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointTransformIndex			= sFMMCmenu.iCurrentCheckpointTransform
		g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].fCheckpointSuperTallShrinkRange		= sFMMCmenu.fCurrentCheckpointSuperTallRange
		SET_CHECKPOINT_ORIENTATION_STATES(iCheckpointNum, sFMMCmenu.iCurrentCheckpointPassState)
	ENDIF
	
	CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarker)
	CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarkerSecondary)
ENDPROC

/// PURPOSE:
/// Deals with dropping / placing checkpoints
PROC DROP_A_CHECK_POINT(VECTOR vPos, BOOL bSecondary = FALSE)

	INT iNumCheckPoints = g_FMMC_STRUCT.iNumberOfCheckPoints
	
	IF iNumCheckPoints < GET_FMMC_MAX_NUM_CHECKPOINTS()-1
		IF NOT IS_VECTOR_ZERO(vPos)
			g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointBitset = sFMMCmenu.iCurrentCheckpointBitset
			g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointBitsetTwo = sFMMCmenu.iCurrentCheckpointBitsetTwo

			IF bSecondary
				PRINTLN("[DROP_A_CHECK_POINT] Sec iNumCheckPoints = ", iNumCheckPoints)
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].vCheckPointSecondary							= vPos
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].fCheckPointPitchSecondary					= sFMMCmenu.fCurrentCheckPointPitch
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].fCheckPointRespawnSecondary					= sCurrentVarsStruct.fCreationHeading
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].vCheckpointArrowDirectionOverrideSecondary 	= sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointTransformIndexSecondary			= sFMMCmenu.iCurrentCheckpointTransform
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].fCheckpointScaleSecondary					= sFMMCmenu.fCurrentCheckpointScale
				SET_CHECKPOINT_ORIENTATION_STATES(iNumCheckPoints, sFMMCmenu.iCurrentCheckpointPassState, TRUE)
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].sCheckpointRespawnSecondary.fRespawnOverride = sFMMCMenu.fCheckpointRespawnOffset
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].fCheckpointSuperTallShrinkRangeSecondary		= sFMMCmenu.fCurrentCheckpointSuperTallRange
				
				IF IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_GIVE_HELPTEXT_TO_SECONDARY_CHECKPOINT)
					g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointHelpTextToUse			= sFMMCmenu.iCheckpointHelpTextToUse
					g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointHelpTextTriggerRadius	= sFMMCmenu.iCheckpointHelpTextTriggerRadius
					g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointHelpTextLap		= sFMMCmenu.iCheckpointHelpTextLap
					PRINTLN("[DROP_A_CHECK_POINT] Dropping 2ndary checkpoint and saving the helptext")
				ENDIF
			ELSE
				PRINTLN("[DROP_A_CHECK_POINT] Pri iNumCheckPoints = ", iNumCheckPoints, " / vPos: ", vPos)
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].vCheckPoint 							= vPos
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].fCheckPointPitch						= sFMMCmenu.fCurrentCheckPointPitch
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].fCheckPointHeight					= sFMMCmenu.fCreationHeightIncrease
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].fCheckPointScale						= sFMMCmenu.fCurrentCheckpointScale
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].fCheckPointVisualScale				= sFMMCmenu.fCurrentCheckpointVisualScale
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].fCheckPointRespawn					= sCurrentVarsStruct.fCreationHeading
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointWrongWayTime				= sFMMCmenu.iCheckpointWrongWayTime
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].vCheckpointArrowDirectionOverride	= sFMMCmenu.vCurrentCheckpointArrowDirectionOverride
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].sCheckpointRespawn.fRespawnOverride = sFMMCMenu.fCheckpointRespawnOffset		
						
				IF NOT IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_GIVE_HELPTEXT_TO_SECONDARY_CHECKPOINT)
					g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointHelpTextToUse				= sFMMCmenu.iCheckpointHelpTextToUse
					g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointHelpTextTriggerRadius		= sFMMCmenu.iCheckpointHelpTextTriggerRadius
					g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointHelpTextLap				= sFMMCmenu.iCheckpointHelpTextLap
				ENDIF
				
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckpointTransformIndex			= sFMMCmenu.iCurrentCheckpointTransform
				SET_CHECKPOINT_ORIENTATION_STATES(iNumCheckPoints, sFMMCmenu.iCurrentCheckpointPassState)
				
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].fCheckpointSuperTallShrinkRange		= sFMMCmenu.fCurrentCheckpointSuperTallRange
				
				// Increment the number of checkpoints
				g_FMMC_STRUCT.iNumberOfCheckPoints++
				
				IF g_FMMC_STRUCT.iNumberOfCheckPoints = GET_FMMC_MAX_NUM_CHECKPOINTS()
					g_FMMC_STRUCT.iNumberOfCheckPoints = GET_FMMC_MAX_NUM_CHECKPOINTS()-1
				ENDIF
			ENDIF
			
			IF DOES_ENTITY_EXIST(checkpointVehicles[0])
			AND GET_ENTITY_MODEL(checkpointVehicles[0]) = DELUXO
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckPoint_DeluxoOption					= sFMMCmenu.iCurrentCheckpoint_DeluxoOption
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckPoint_DeluxoOption_Secondary		= sFMMCmenu.iCurrentCheckpoint_DeluxoOption_Secondary
			ELSE
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckPoint_DeluxoOption					= CHECKPOINT_DELUXOOPTION_DEFAULT
				g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckPoint_DeluxoOption_Secondary		= CHECKPOINT_DELUXOOPTION_DEFAULT
			ENDIF

			g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckPoint_StrombergOption				= sFMMCmenu.iCurrentCheckpoint_StrombergOption
			g_FMMC_STRUCT.sPlacedCheckpoint[iNumCheckPoints].iCheckPoint_StrombergOption_Secondary	= sFMMCmenu.iCurrentCheckpoint_StrombergOption_Secondary
		ENDIF
	ENDIF
	
	CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarker)
	CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarkerSecondary)
ENDPROC

PROC LIMIT_BITS_FOR_CHECKPOINT_FUNCTIONALITY_AND_TYPE()
	IF g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
		sFMMCmenu.iCurrentCheckpointTransform = -1
		sFMMCMenu.iCurrentCheckpointPassState = -1
		SET_CURRENT_CHECKPOINT_WARP(sFMMCMenu, FALSE)
		
	ELIF g_FMMC_Struct.iCheckpointFunctionality = ciTRANSFORM_CHECKPOINT
		sFMMCMenu.iCurrentCheckpointPassState = -1
		SET_CURRENT_CHECKPOINT_WARP(sFMMCMenu, FALSE)
		SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, TRUE)
		
	ELIF g_FMMC_Struct.iCheckpointFunctionality = ciWARP_CHECKPOINT
		sFMMCmenu.iCurrentCheckpointTransform = -1
		sFMMCMenu.iCurrentCheckpointPassState = -1
		SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, TRUE)
		
	ELIF g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
		sFMMCmenu.iCurrentCheckpointTransform = -1
		SET_CURRENT_CHECKPOINT_WARP(sFMMCMenu, FALSE)
		SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, TRUE)
	ENDIF
	
	IF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_LAND
		IF IS_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu)
			IF iCheckpointCreationStage = CREATION_STAGE_PLACE
				SET_CURRENT_CHECKPOINT_AIR(sFMMCMenu, FALSE)
				SET_CURRENT_CHECKPOINT_WATER(sFMMCMenu, FALSE)
				SET_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu, FALSE)
				sFMMCmenu.fCurrentCheckPointPitch = 0.0
				PRINTLN("Setting sFMMCmenu.fCurrentCheckPointPitch to 0.0 because this is a land checkpoint")
			ELSE
				PRINTLN("Not changing sFMMCmenu.fCurrentCheckPointPitch for now because we're in the middle of placing a checkpoint")
			ENDIF
		ENDIF
		
	ELIF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_WATER
		SET_CURRENT_CHECKPOINT_WATER(sFMMCMenu, TRUE)
		SET_CURRENT_CHECKPOINT_AIR(sFMMCMenu, FALSE)
		SET_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu, FALSE)
		IF IS_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu)
			sFMMCmenu.fCurrentCheckPointPitch = 0.0
		ENDIF
		
	ELIF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_AIR
		SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, TRUE)
		SET_CURRENT_CHECKPOINT_AIR(sFMMCMenu, TRUE)
		SET_CURRENT_CHECKPOINT_WATER(sFMMCMenu, FALSE)
		SET_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu, FALSE)
		
	ELIF g_FMMC_STRUCT.iCheckpointPlacementType = ciCHECKPOINT_PLACEMENT_UNDERWATER
		SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, TRUE)
		SET_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu, TRUE)
		SET_CURRENT_CHECKPOINT_AIR(sFMMCMenu, FALSE)
		SET_CURRENT_CHECKPOINT_WATER(sFMMCMenu, FALSE)
		
	ENDIF
	
	IF sFMMCMenu.fCheckpointRespawnOffset != 0
	OR sFMMCMenu.fCheckpointRespawnHeightOffset != 0
		SET_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_RESPAWN_OFFSET)
	ENDIF
ENDPROC

PROC LIMIT_BITS_FOR_PRIMARY_SECONDARY_BITSET(INT iCheckpointNum, BOOL bSecondary)
	IF bSecondary
		ENABLE_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_ROUND, IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_ROUND))
		ENABLE_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER, IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_WATER))
		ENABLE_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_AIR, IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_AIR))
		ENABLE_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD, IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD))
		ENABLE_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UNDERWATER, IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitsetTwo, ciCHECKPOINT_UNDERWATER))
	ELSE
		ENABLE_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_ROUND_SECONDARY, IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_ROUND_SECONDARY))
		ENABLE_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER_SECONDARY, IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_WATER_SECONDARY))
		ENABLE_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_AIR_SECONDARY, IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_AIR_SECONDARY))
		ENABLE_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD_SECONDARY, IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD_SECONDARY))
		ENABLE_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UNDERWATER_SECONDARY, IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpointNum].iCheckpointBitsetTwo, ciCHECKPOINT_UNDERWATER_SECONDARY))
	ENDIF
ENDPROC

PROC CHANGE_CHECKPOINT_FUNCTIONALITY(INT iChangeValue)
	
	IF g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
		bCachedCheckpointCircular = IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu)
	ELIF g_FMMC_Struct.iCheckpointFunctionality = ciWARP_CHECKPOINT
		SET_CURRENT_CHECKPOINT_WARP(sFMMCMenu, FALSE)
	ENDIF
	
	EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, g_FMMC_Struct.iCheckpointFunctionality, iChangeValue, ciCHECKPOINT_FUNCTIONALITY_MAX, 0)
	
	//3875001
	IF g_FMMC_Struct.iCheckpointFunctionality != ciTRANSFORM_CHECKPOINT
		CLEAR_TRANSFORM_OPTIONS(sFMMCMenu)
		sFMMCMenu.iCurrentCheckpointTransform = -1
	ENDIF
	
	IF g_FMMC_Struct.iCheckpointFunctionality != ciWARP_CHECKPOINT
		SET_CURRENT_CHECKPOINT_WARP(sFMMCMenu, FALSE)
	ENDIF
	
	IF g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
		IF IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu) != bCachedCheckpointCircular
			SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, bCachedCheckpointCircular)
		ENDIF
		
	ELIF g_FMMC_Struct.iCheckpointFunctionality = ciTRANSFORM_CHECKPOINT
		IF IS_TRANSFORM_RACE()
		AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu)
			SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, TRUE)
			IF sFMMCMenu.iCurrentCheckpointTransform = -1
				sFMMCMenu.iCurrentCheckpointTransform = 0
			ENDIF
		ELSE
			CHANGE_CHECKPOINT_FUNCTIONALITY(iChangeValue)
		ENDIF
		
	ELIF g_FMMC_Struct.iCheckpointFunctionality = ciWARP_CHECKPOINT
		IF IS_TRANSFORM_RACE()
		AND NOT WAS_LAST_CHECKPOINT_A_WARP(sFMMCMenu)
		AND (g_sMPTunables.bENABLE_SM_WARP_CHECKPOINTS OR FMMC_IS_ROCKSTAR_DEV())
		AND g_FMMC_Struct.iNumberOfCheckpoints != GET_FMMC_MAX_NUM_CHECKPOINTS() - 2
			SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, TRUE)
			SET_CURRENT_CHECKPOINT_WARP(sFMMCMenu, TRUE)
		ELSE
			CHANGE_CHECKPOINT_FUNCTIONALITY(iChangeValue)
		ENDIF
		
	ELIF g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
		IF IS_TRANSFORM_RACE()
		AND (IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu) AND sCurrentVarsStruct.vCoronaPos.z > 0.0)
		AND NOT WAS_LAST_CHECKPOINT_A_WARP(sFMMCMenu)
		AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu)
			SET_CURRENT_CHECKPOINT_ROUND(sFMMCMenu, TRUE)
			IF sFMMCMenu.iCurrentCheckpointPassState = -1
				sFMMCMenu.iCurrentCheckpointPassState = 0
			ENDIF
		ELSE
			CHANGE_CHECKPOINT_FUNCTIONALITY(iChangeValue)
		ENDIF
	ENDIF
	
	//Delete the vehicles to be re-created
	DELETE_CHECKPOINT_RESPAWN_VEHICLES()
	
	REFRESH_MENU(sFMMCmenu)
	SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
	
ENDPROC

FUNC MARKER_TYPE GET_MARKER_TYPE_FOR_CURRENT_CHECKPOINT()
	
	IF g_FMMC_Struct.iCheckpointFunctionality = ciWARP_CHECKPOINT
		RETURN MARKER_WARP
	ELIF g_FMMC_Struct.iCheckpointFunctionality = ciTRANSFORM_CHECKPOINT
		IF sFMMCmenu.iCurrentCheckpointTransform > -1
			RETURN GET_TRANSFORM_MARKER_TYPE(g_FMMC_STRUCT.mnTransformModel[sFMMCmenu.iCurrentCheckpointTransform],g_FMMC_Struct.iRaceClass,sFMMCmenu.iCurrentCheckpointTransform = 0)
		ENDIF
	ELIF g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
		RETURN MARKER_PLANE
	ELIF IS_CURRENT_CHECKPOINT_PIT_ENTRY(sFMMCmenu)
		RETURN MARKER_PIT_LANE
	ENDIF
	
	RETURN MARKER_RING
	
ENDFUNC

PROC DRAW_CURRENT_CHECKPOINT_MARKER(VECTOR vCheckpointPos)
	
	FLOAT fCheckPointSize
	INT iR, iG, iB, iA
	FLOAT fMarkerSizeMultiplier
	VECTOR srcRotation
	VECTOR directionVec
	MARKER_TYPE mtCheckpoint
	
	// Colour
	IF !sCurrentVarsStruct.bAreaIsGoodForPlacement
		GET_HUD_COLOUR(HUD_COLOUR_RED, iR, iG, iB, iA)
	ELIF bNoRespawnWarning
		GET_HUD_COLOUR(HUD_COLOUR_ORANGE, iR, iG, iB, iA)
	ELSE
		GET_HUD_COLOUR(HUD_COLOUR_YELLOW, iR, iG, iB, iA)
	ENDIF
	
	// Marker
	mtCheckpoint = GET_MARKER_TYPE_FOR_CURRENT_CHECKPOINT()
	IF mtCheckpoint = MARKER_WARP
	OR mtCheckpoint = MARKER_PLANE
		fMarkerSizeMultiplier = 0.6
	ELIF mtCheckpoint = MARKER_TRANSFORM_BOAT
		fMarkerSizeMultiplier = 0.65
	ELSE
		fMarkerSizeMultiplier = 0.75
	ENDIF
	
	// Direction
	IF IS_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu)
		directionVec = GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<sFMMCMenu.fCurrentCheckPointPitch, 0.0, sCurrentVarsStruct.fCreationHeading>>)
	ELSE
		directionVec = GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<0.0, 0.0, sCurrentVarsStruct.fCreationHeading>>)
	ENDIF
	
	// Rotation
	IF g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
		FLOAT fRot
		IF sFMMCMenu.iCurrentCheckpointPassState = CHECKPOINT_PASS_STATE_RIGHT
			fRot = 270
		ELIF sFMMCMenu.iCurrentCheckpointPassState = CHECKPOINT_PASS_STATE_UPSIDE_DOWN
			fRot = 180
		ELIF sFMMCMenu.iCurrentCheckpointPassState = CHECKPOINT_PASS_STATE_LEFT
			fRot = 90
		ENDIF
		srcRotation = <<0.0, fRot, 0.0>>
	ENDIF
	
	// Placement Increase
	FLOAT fPlacementIncrease
	IF IS_AIR_RACE_CREATOR()
	OR IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
	OR IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu)
		fPlacementIncrease = 2.0
	ELIF IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu)
	OR IS_CURRENT_CHECKPOINT_PIT_ENTRY(sFMMCmenu)
		fPlacementIncrease = 11.0
	ELIF IS_THIS_RC_CAR_RACE()
		fPlacementIncrease = RC_CAR_CHECKPOINT_PLACE_INC
	ELSE
		fPlacementIncrease = 4.0
	ENDIF
	
	//Checkpoint Size
	IF IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu)
	AND NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
	AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu)
	AND NOT IS_AIR_RACE_CREATOR()
		fCheckPointSize = 18
	ELIF IS_THIS_RC_CAR_RACE()
		fCheckPointSize = RC_CAR_CHECKPOINT_SIZE * sFMMCmenu.fCurrentCheckpointVisualScale
	ELIF IS_CURRENT_CHECKPOINT_PIT_ENTRY(sFMMCmenu)
		fCheckPointSize = 18
	ELSE
		fCheckPointSize = (CHECKPOINT_VISUAL_SIZE * AIR_CHECKPOINT_VISUAL_SIZE_MODIFIER) 
	ENDIF
	
	// Draw Marker
	IF NOT (WAS_LAST_CHECKPOINT_A_WARP(sFMMCmenu) AND NOT IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu)) // Don't draw a ring if this is a regular checkpoint post-warp
		IF mtCheckpoint != MARKER_PIT_LANE
			DRAW_MARKER(MARKER_RING, vCheckpointPos + <<0.0, 0.0, fPlacementIncrease + fCheckpointHeightOffset>>, directionVec, srcRotation, <<fCheckPointSize, fCheckPointSize, fCheckPointSize>>, iR, iG, iB, 150, FALSE, FALSE, EULER_ZXY)
		ENDIF
		IF mtCheckpoint != MARKER_RING
		AND mtCheckpoint != MARKER_WARP
			DRAW_MARKER(mtCheckpoint, vCheckpointPos + <<0.0, 0.0, fPlacementIncrease + fCheckpointHeightOffset>>, directionVec, srcRotation, <<fCheckPointSize*fMarkerSizeMultiplier, fCheckPointSize*fMarkerSizeMultiplier, fCheckPointSize*fMarkerSizeMultiplier>>, iR, iG, iB, 150, FALSE, FALSE, EULER_ZXY)
		ENDIF
	ELSE
		fCheckPointSize = 18 //Make the size small for post-warp regular checkpoints so a small warp icon can be drawn
	ENDIF
	
	// Draw Warp Effect
	IF mtCheckpoint = MARKER_WARP
	OR WAS_LAST_CHECKPOINT_A_WARP(sFMMCmenu)
		INT i
		FLOAT fDist = 4.5
		INT iMulti = 1
		IF IS_CURRENT_CHECKPOINT_AIR(sFMMCmenu)
			fDist = 8.0
		ENDIF
		IF WAS_LAST_CHECKPOINT_A_WARP(sFMMCmenu)
			iMulti = -1
		ELSE
			fDist*=0.6
		ENDIF
		FOR i = 0 TO 2
			DRAW_MARKER(MARKER_WARP, GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(oiRepawnAnchor, <<0.0, (fDist*(i+1))*iMulti, 0.0>>), <<0,0,0>>, GET_ENTITY_ROTATION(oiRepawnAnchor), <<fCheckPointSize*fMarkerSizeMultiplier, fCheckPointSize*fMarkerSizeMultiplier, fCheckPointSize*fMarkerSizeMultiplier>>, iR, iG, iB, 150 - ((i+1)*40), FALSE, FALSE, EULER_ZXY)
		ENDFOR
	ENDIF
	
ENDPROC

PROC DRAW_CHECKPOINT_MARKER(INT iCP, VECTOR vCheckpointPos, BOOL bSecondary)
	
	FLOAT fCheckPointSize, fCheckpointHeight
	INT iR, iG, iB, iA
	FLOAT fMarkerSizeMultiplier, fHeading, fPitch
	VECTOR srcRotation
	VECTOR directionVec
	MARKER_TYPE mtCheckpoint
	BOOL bForceRed
	
	IF bSecondary
		bForceRed = IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED_SECONDARY)
	ELSE
		bForceRed = IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED)
	ENDIF
	
	// Colour
	IF IS_INVALID_CHECKPOINT(iCP, bSecondary)
	OR bForceRed
		GET_HUD_COLOUR(HUD_COLOUR_RED, iR, iG, iB, iA)
	ELIF DOES_CHECKPOINT_HAVE_NO_RESPAWNS(iCP, bSecondary)
		GET_HUD_COLOUR(HUD_COLOUR_ORANGE, iR, iG, iB, iA)
	ELSE
		GET_HUD_COLOUR(HUD_COLOUR_YELLOW, iR, iG, iB, iA)
	ENDIF
	
	//Reset the bits
	IF bSecondary
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED_SECONDARY)
	ELSE
		CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_FORCE_CHECKPOINT_RED)
	ENDIF
	
	// Marker
	CHECKPOINT_TYPE cpType = CHECKPOINT_TYPE_NEEDED(iCP, g_FMMC_STRUCT.iRaceClass, DEFAULT, DEFAULT, bSecondary)
	IF cpType = CHECKPOINT_RACE_GROUND_CHEVRON_1
	OR cpType = CHECKPOINT_RACE_GROUND_CHEVRON_2
	OR cpType = CHECKPOINT_RACE_GROUND_CHEVRON_3
		mtCheckpoint = MARKER_CYLINDER
	ELIF cpType = CHECKPOINT_RACE_GROUND_FLAG
	OR cpType = CHECKPOINT_RACE_GROUND_LAP
		mtCheckpoint = MARKER_FLAG
	ELIF cpType = CHECKPOINT_RACE_AIR_LAP 
	OR cpType = CHECKPOINT_RACE_AIR_FLAG
		mtCheckpoint = MARKER_RING_FLAG
	ELIF cpType = CHECKPOINT_RACE_GROUND_PIT_LANE
		mtCheckpoint = MARKER_PIT_LANE
	ELSE
		mtCheckpoint = MARKER_RING
	ENDIF
	fMarkerSizeMultiplier = 0.75
		
	// Direction
	IF bSecondary
		fHeading = g_FMMC_Struct.sPlacedCheckpoint[iCP].fCheckPointRespawnSecondary
		fPitch = g_FMMC_Struct.sPlacedCheckpoint[iCP].fCheckPointPitchSecondary
	ELSE
		fHeading = g_FMMC_Struct.sPlacedCheckpoint[iCP].fCheckPointRespawn
		fPitch = g_FMMC_Struct.sPlacedCheckpoint[iCP].fCheckPointPitch
	ENDIF
	IF IS_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu)
		directionVec = GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<fPitch, 0.0, fHeading>>)
	ELSE
		directionVec = GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<0.0, 0.0, fHeading>>)
	ENDIF
	
	// Placement Increase
	FLOAT fPlacementIncrease
	IF mtCheckpoint != MARKER_CYLINDER
		IF IS_CHECKPOINT_AIR_STYLE(iCP, bSecondary)
			IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCP, bSecondary)
				fPlacementIncrease = 6.0
			ELSE
				fPlacementIncrease = 2.0
			ENDIF
		ELIF IS_CHECKPOINT_ROUND(iCP, bSecondary)
			fPlacementIncrease = 11.0
		ELIF mtCheckpoint = MARKER_PIT_LANE
			fPlacementIncrease = 6.0
		ELIF IS_THIS_RC_CAR_RACE()
			fPlacementIncrease = RC_CAR_CHECKPOINT_PLACE_INC
		ELSE
			fPlacementIncrease = 4.0
		ENDIF
	ENDIF
	
	//Checkpoint Size
	fCheckPointSize = GET_CHECKPOINT_VISUAL_SIZE(IS_CHECKPOINT_ROUND(iCP, bSecondary), GET_CHECKPOINT_SCALE(iCP, bSecondary), IS_CHECKPOINT_AIR(iCP, bSecondary), IS_CHECKPOINT_UNDERWATER(iCP, bSecondary), iCP, IS_THIS_RC_CAR_RACE())
	
	fCheckpointHeight = fCheckPointSize
	IF (!bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_SuperTall))
	OR (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_SuperTallSecondary))
		fCheckpointHeight = 250
	ENDIF
	
	// Draw It
	IF mtCheckpoint != MARKER_RING
	AND mtCheckpoint != MARKER_FLAG
	AND mtCheckpoint != MARKER_CYLINDER
	AND mtCheckpoint != MARKER_RING_FLAG
		IF mtCheckpoint != MARKER_PIT_LANE
			DRAW_MARKER(MARKER_RING, vCheckpointPos + <<0.0, 0.0, fPlacementIncrease + fCheckpointHeightOffset>>, directionVec, srcRotation, <<fCheckPointSize, fCheckPointSize, fCheckpointHeight>>, iR, iG, iB, 150, FALSE, FALSE, EULER_ZYX)
		ENDIF
		DRAW_MARKER(mtCheckpoint, vCheckpointPos + <<0.0, 0.0, fPlacementIncrease + fCheckpointHeightOffset>>, directionVec, srcRotation, <<fCheckPointSize*fMarkerSizeMultiplier, fCheckPointSize*fMarkerSizeMultiplier, fCheckpointHeight*fMarkerSizeMultiplier>>, iR, iG, iB, 150, FALSE, FALSE, EULER_ZYX)
	ELSE
		DRAW_MARKER(mtCheckpoint, vCheckpointPos + <<0.0, 0.0, fPlacementIncrease + fCheckpointHeightOffset>>, directionVec, srcRotation, <<fCheckPointSize, fCheckPointSize, fCheckpointHeight>>, iR, iG, iB, 150, FALSE, FALSE, EULER_ZYX)
	ENDIF
	
ENDPROC

PROC DRAW_CHECKPOINT_TRIGGER_MARKER(INT iCP, VECTOR vCheckpointPos, BOOL bSecondary)
	
	FLOAT fCheckPointSize, fCheckpointHeight
	INT iR, iG, iB, iA
	
	// Colour
	GET_HUD_COLOUR(HUD_COLOUR_GREEN, iR, iG, iB, iA)
	
	//Checkpoint Size
	fCheckPointSize = GET_CHECKPOINT_TRIGGER_SIZE(iCP, bSecondary)
	
	fCheckpointHeight = fCheckPointSize
	IF (!bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_SuperTall))
	OR (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCP].iCheckpointBitsetTwo, ciCHECKPOINT_SuperTallSecondary))
		fCheckpointHeight = 250
	ENDIF
	
	// Draw It
	DRAW_MARKER(MARKER_SPHERE, vCheckpointPos, <<0,0,0>>, <<0,0,0>>, <<fCheckPointSize, fCheckPointSize, fCheckpointHeight>>, iR, iG, iB, 60, FALSE, FALSE, EULER_ZYX)
	
ENDPROC

PROC SET_FUNCTIONALITY_FROM_CHECKPOINT()
	IF sFMMCMenu.iCurrentCheckpointTransform > -1
		g_FMMC_Struct.iCheckpointFunctionality = ciTRANSFORM_CHECKPOINT
		
	ELIF IS_CURRENT_CHECKPOINT_WARP(sFMMCMenu)
		g_FMMC_Struct.iCheckpointFunctionality = ciWARP_CHECKPOINT
		
	ELIF sFMMCMenu.iCurrentCheckpointPassState > -1
		g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
	ELSE
		g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
	ENDIF
	
ENDPROC

PROC MAINTAIN_RESPAWN_ANCHOR_OBJ(VECTOR vCheckpoint)
	IF NOT DOES_ENTITY_EXIST(oiRepawnAnchor)
		REQUEST_MODEL(PROP_LD_TEST_01)
		IF HAS_MODEL_LOADED(PROP_LD_TEST_01)
			oiRepawnAnchor = CREATE_OBJECT(PROP_LD_TEST_01, vCheckpoint, FALSE)
			SET_ENTITY_VISIBLE(oiRepawnAnchor, FALSE)
			SET_ENTITY_COLLISION(oiRepawnAnchor, FALSE)
			SET_MODEL_AS_NO_LONGER_NEEDED(PROP_LD_TEST_01)
		ENDIF
	ELSE
		IF NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
		AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu)
			SET_ENTITY_COORDS(oiRepawnAnchor, vCheckpoint + <<0.0, 0.0, 11.0>>)
		ELSE
			SET_ENTITY_COORDS(oiRepawnAnchor, vCheckpoint)
		ENDIF
		IF IS_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCmenu)
			SET_ENTITY_ROTATION_FOR_NON_BILLBOARD_RESPAWN(oiRepawnAnchor, sFMMCMenu.fCurrentCheckPointPitch, sCurrentVarsStruct.fCreationHeading)
		ELSE
			SET_ENTITY_ROTATION(oiRepawnAnchor, <<0,0,0>>)
			SET_ENTITY_HEADING(oiRepawnAnchor, sCurrentVarsStruct.fCreationHeading)
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL DOES_ANOTHER_TRANSFORM_HAVE_THIS_MODEL()
	INT i, iCountVehs
	IF sFMMCMenu.iCurrentTransformIndex > -1
		FOR i = ciTRANSFORM_CORONA_VEHICLE+1 TO FMMC_MAX_TRANSFORM_MODELS-1
			IF g_FMMC_STRUCT.mnTransformModel[sFMMCMenu.iCurrentTransformIndex] = g_FMMC_STRUCT.mnTransformModel[i]
				iCountVehs++
			ENDIF
		ENDFOR
	ENDIF
	IF iCountVehs > 1
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_CURRENT_CHECKPOINT_INVALID(MODEL_NAMES mnActiveVeh)
	IF IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu)
		IF NOT CAN_VEHICLE_EASILY_RESPAWN_IN_WATER(mnActiveVeh, IS_CURRENT_DELUXO_CHECKPOINT_DRIVE_ONLY(mnActiveVeh, sFMMCmenu))
			RETURN TRUE
		ENDIF
	ELIF IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
		IF NOT CAN_VEHICLE_EASILY_RESPAWN_IN_AIR(mnActiveVeh, IS_CURRENT_DELUXO_CHECKPOINT_DRIVE_ONLY(mnActiveVeh, sFMMCmenu))
			RETURN TRUE
		ENDIF
	ELIF IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu)
		IF NOT CAN_VEHICLE_EASILY_RESPAWN_UNDERWATER(mnActiveVeh)
			RETURN TRUE
		ENDIF
	ELSE
		IF NOT CAN_VEHICLE_EASILY_RESPAWN_ON_LAND(mnActiveVeh)
			RETURN TRUE
		ENDIF
	ENDIF
	RETURN FALSE
ENDFUNC

PROC CREATE_RACE_PED(PED_INDEX &piPed, VECTOR vPos, FLOAT fHead)
	
	BOOL bBoy
	INT iRandomGender = GET_RANDOM_INT_IN_RANGE(0, 2)
	
	REQUEST_MODEL(MP_M_FREEMODE_01)
	REQUEST_MODEL(MP_F_FREEMODE_01)
	
	MODEL_NAMES mnPed = MP_F_FREEMODE_01
	IF iRandomGender = 0
		bBoy = TRUE
		mnPed = MP_M_FREEMODE_01
	ENDIF
	
	IF HAS_MODEL_LOADED(mnPed)
		piPed = CREATE_PED(PEDTYPE_MISSION, mnPed, vPos, fHead, FALSE)
		SET_BLOCKING_OF_NON_TEMPORARY_EVENTS(piPed, TRUE)
		SET_ENTITY_COLLISION(piPed, FALSE)
		APPLY_RACER_CLOTHES(piPed, bBoy)
		PRINTLN("Creating a ped!")
	ENDIF
	
ENDPROC

PROC MAINTAIN_CHECKPOINT_PLACEMENT_PEDS()
	
	INT i
	BOOL bOnFootTransform = IS_ON_FOOT_TRANSFORM()
	IF bOnFootTransform
		FOR i = 0 TO 2
			IF IS_ENTITY_ALIVE(checkpointVehicles[i])
				SET_ENTITY_VISIBLE(checkpointVehicles[i], FALSE)	

				IF NOT DOES_ENTITY_EXIST(checkpointPeds[i])
					CREATE_RACE_PED(checkpointPeds[i], GET_ENTITY_COORDS(checkpointVehicles[i]), GET_ENTITY_HEADING(checkpointVehicles[i]))
				ELSE
					IF IS_ENTITY_ALIVE(checkpointPeds[i])
						IF IS_BIT_SET(iLocalBitset, biEntityInCorona)
							SET_ENTITY_ALPHA(checkpointPeds[i], 0, FALSE)
						ELIF bPassedTheCPRespawnTest[i] = TRUE
							RESET_ENTITY_ALPHA(checkpointPeds[i])
						ELSE
							SET_ENTITY_ALPHA(checkpointPeds[i], 125, FALSE)
						ENDIF
						SET_ENTITY_COORDS(checkpointPeds[i], GET_ENTITY_COORDS(checkpointVehicles[i]))
						SET_ENTITY_HEADING(checkpointPeds[i], GET_ENTITY_HEADING(checkpointVehicles[i]))
					ENDIF
				ENDIF
			ELSE
				IF DOES_ENTITY_EXIST(checkpointPeds[i])
					DELETE_PED(checkpointPeds[i])
				ENDIF
			ENDIF
			
			IF IS_ENTITY_ALIVE(warpVehicles[i])
				IF IS_ENTITY_ALIVE(checkpointPeds[i])
					SET_ENTITY_VISIBLE(warpVehicles[i], FALSE)	
				ENDIF
			ENDIF
		ENDFOR
	ELSE
		FOR i = 0 TO 2
			IF DOES_ENTITY_EXIST(checkpointPeds[i])
				DELETE_PED(checkpointPeds[i])
			ENDIF
		ENDFOR
	ENDIF
	
ENDPROC

PROC MAINTAIN_STARTING_GRID_PEDS()
	
	INT i
	BOOL bOnFootTransform
	
	IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[0])
		IF GET_ENTITY_MODEL(sVehStruct.viRaceCar[0]) = FIXTER
			bOnFootTransform = TRUE
			PRINTLN("On Foot Start!")
		ENDIF
	ENDIF
	
	IF bOnFootTransform
		FOR i = 0 TO FMMC_MAX_VEHICLES-1
			IF IS_ENTITY_ALIVE(sVehStruct.viRaceCar[i])
				SET_ENTITY_VISIBLE(sVehStruct.viRaceCar[i], FALSE)
				IF NOT DOES_ENTITY_EXIST(sPedStruct.piPed[i])
					CREATE_RACE_PED(sPedStruct.piPed[i], GET_ENTITY_COORDS(sVehStruct.viRaceCar[i]), GET_ENTITY_HEADING(sVehStruct.viRaceCar[i]))
				ELSE
					IF sButtonShapeTest[i].bGridPass = TRUE
						RESET_ENTITY_ALPHA(sPedStruct.piPed[i])
					ELSE
						SET_ENTITY_ALPHA(sPedStruct.piPed[i], 125, FALSE)
					ENDIF
					
					IF IS_ENTITY_ALIVE(sPedStruct.piPed[i])
						SET_ENTITY_COORDS(sPedStruct.piPed[i], GET_ENTITY_COORDS(sVehStruct.viRaceCar[i]))
						SET_ENTITY_HEADING(sPedStruct.piPed[i], GET_ENTITY_HEADING(sVehStruct.viRaceCar[i]))
					ENDIF
				ENDIF
			ELSE
				IF DOES_ENTITY_EXIST(sPedStruct.piPed[i])
					DELETE_PED(sPedStruct.piPed[i])
				ENDIF
			ENDIF
		ENDFOR
	ELSE
		FOR i = 0 TO FMMC_MAX_VEHICLES-1
			IF DOES_ENTITY_EXIST(sPedStruct.piPed[i])
				DELETE_PED(sPedStruct.piPed[i])
			ENDIF
		ENDFOR
	ENDIF
	
ENDPROC

PROC MAINTAIN_CHECKPOINT_PEDS()
	
	MAINTAIN_CHECKPOINT_PLACEMENT_PEDS()
	MAINTAIN_STARTING_GRID_PEDS()
	
ENDPROC

FUNC BOOL IS_TRANSFORM_MODEL(MODEL_NAMES mnVeh)
	//Check if the model is actually one of the transform models being used
	INT i
	FOR i = 0 TO FMMC_MAX_TRANSFORM_MODELS-1
		IF g_FMMC_STRUCT.mnTransformModel[i] != DUMMY_MODEL_FOR_SCRIPT
			IF mnVeh = g_FMMC_STRUCT.mnTransformModel[i]
				RETURN TRUE
			ENDIF
		ENDIF
	ENDFOR
	RETURN FALSE
ENDFUNC

PROC MAINTAIN_TRANSFORM_MODEL_MANAGEMENT()
	
	INT i
	
	IF NOT bDisableTransformModelBudget		//this is a rag widget to block adding to the budget for content
		
		//Loop through the current transform models and add any that are missing to the transform model memory pool
		FOR i = 0 TO FMMC_MAX_TRANSFORM_MODELS-1
			IF g_FMMC_STRUCT.mnTransformModel[i] != DUMMY_MODEL_FOR_SCRIPT
			AND NOT IS_MODEL_IN_TRANSFORM_BUDEGET(g_FMMC_STRUCT.mnTransformModel[i])
				ADD_MODEL_TO_TRANSFORM_MODEL_BUDGET(g_FMMC_STRUCT.mnTransformModel[i])
			ENDIF
		ENDFOR
		
	ELSE
		//Clear the budget if content turn on the rag widget
		IF NOT bClearedTransformModelBudget
			CLEAR_TRANSFORM_MODEL_BUDGET()
			bClearedTransformModelBudget = TRUE
		ENDIF
	ENDIF
		
	FOR i = 0 TO 19
		//Add any models in the memory pool to the actual code budget once they are loaded
		IF IS_BIT_SET(iAddTransformModels, i)
			IF mnTransformBudgetModels[i] != DUMMY_MODEL_FOR_SCRIPT
				REQUEST_MODEL(mnTransformBudgetModels[i])
				IF HAS_MODEL_LOADED(mnTransformBudgetModels[i])
					ADD_MODEL_TO_CREATOR_BUDGET(mnTransformBudgetModels[i])
					SET_MODEL_AS_NO_LONGER_NEEDED(mnTransformBudgetModels[i])
					CLEAR_BIT(iAddTransformModels, i)
					
					IF IS_MODEL_VALID(mnTransformBudgetModels[i])
					AND IS_MODEL_A_VEHICLE(mnTransformBudgetModels[i])
						PRINTLN("MAINTAIN_TRANSFORM_MODEL_MANAGEMENT - Adding Model to Budget - ", GET_DISPLAY_NAME_FROM_VEHICLE_MODEL(mnTransformBudgetModels[i]))
					ELSE
						PRINTLN("MAINTAIN_TRANSFORM_MODEL_MANAGEMENT - Adding Model to Budget - INVALID MODEL")
					ENDIF
				ENDIF
			ELSE
				CLEAR_BIT(iAddTransformModels, i)
			ENDIF
		ELSE
			//Remove any models from the budget if they are no longer actually transform models or if they have been set to be removed
			IF mnTransformBudgetModels[i] != DUMMY_MODEL_FOR_SCRIPT
				IF NOT IS_TRANSFORM_MODEL(mnTransformBudgetModels[i])
				OR IS_BIT_SET(iRemoveTransformModels, i)
					REQUEST_MODEL(mnTransformBudgetModels[i])
					IF HAS_MODEL_LOADED(mnTransformBudgetModels[i])
						REMOVE_MODEL_FROM_CREATOR_BUDGET(mnTransformBudgetModels[i])
						SET_MODEL_AS_NO_LONGER_NEEDED(mnTransformBudgetModels[i])
						mnTransformBudgetModels[i] = DUMMY_MODEL_FOR_SCRIPT
						CLEAR_BIT(iRemoveTransformModels, i)
						
						IF IS_MODEL_VALID(mnTransformBudgetModels[i])
						AND IS_MODEL_A_VEHICLE(mnTransformBudgetModels[i])
							PRINTLN("MAINTAIN_TRANSFORM_MODEL_MANAGEMENT - Removing Model from Budget - ", GET_DISPLAY_NAME_FROM_VEHICLE_MODEL(mnTransformBudgetModels[i]))
						ELSE
							PRINTLN("MAINTAIN_TRANSFORM_MODEL_MANAGEMENT - Removing Model from Budget - INVALID MODEL")
						ENDIF
					ENDIF
				ENDIF
			ELSE
				CLEAR_BIT(iRemoveTransformModels, i)
			ENDIF
		ENDIF
	ENDFOR
	
ENDPROC

PROC MAINTAIN_TRANSFORM_VEHICLES()
	
	//Count the transforms
	INT i, iModelCount
	INT iMaxTransforms = FMMC_MAX_TRANSFORM_MODELS
	IF NOT FMMC_IS_ROCKSTAR_DEV()
		iMaxTransforms = FMMC_MAX_PUBLIC_TRANSFORM_MODELS
	ENDIF
	FOR i = ciTRANSFORM_CORONA_VEHICLE+1 TO iMaxTransforms-1
		IF g_FMMC_STRUCT.mnTransformModel[i] != DUMMY_MODEL_FOR_SCRIPT
			iModelCount++
		ENDIF
	ENDFOR
	
	//Draw the max counter
	DRAW_GENERIC_BIG_DOUBLE_NUMBER(iModelCount, iMaxTransforms-1, "FMMC_AB_06t", -1, HUD_COLOUR_WHITE, HUDORDER_DONTCARE, FALSE, flashColourCP, 0)
	
	HANDLE_MODEL_MEMORY_METER()
	
ENDPROC

#IF IS_DEBUG_BUILD
PROC CURCHECKPOINT_DEBUG(VECTOR vCheckpointPos)
	
	VECTOR vExtraCheckpointDebugPos = vCheckpointPos
	vExtraCheckpointDebugPos.z += 10.0
	TEXT_LABEL_63 tlCPDebug = "Type: "
	
	IF NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
		tlCPDebug += " Secondary "
	ENDIF
	
	IF (IS_BIT_SET(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER) AND IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY))
	OR (IS_BIT_SET(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER_SECONDARY) AND NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY))
		tlCPDebug += "Water"
	ENDIF
	
	IF (IS_BIT_SET(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_AIR) AND IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY))
	OR (IS_BIT_SET(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_AIR_SECONDARY) AND NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY))
		tlCPDebug += "Air"
	ENDIF
	
	IF (IS_BIT_SET(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_UNDERWATER) AND IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY))
	OR (IS_BIT_SET(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_UNDERWATER_SECONDARY) AND NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY))
		tlCPDebug += "Underwater"
	ENDIF
	
	//IF sCurrentVarsStruct.bCoronaOnWater
	//	tlCPDebug += " || On water"
	//ELSE
	//	tlCPDebug += " || Not on water"
	//ENDIF
	
	DRAW_DEBUG_TEXT_ABOVE_COORDS(vExtraCheckpointDebugPos, tlCPDebug, 5.0)
ENDPROC
#ENDIF

PROC DO_CHECKPOINT_CREATION()
	
	IF IS_SPECIAL_VEHICLE_RACE()
	OR IS_TRANSFORM_RACE()
	OR IS_TARGET_ASSAULT_RACE()
		MAINTAIN_CHECKPOINT_PLACEMENT_TYPE()
	ELIF IS_AIR_RACE_CREATOR()
		IF sFMMCMenu.iCurrentCheckpointPassState > -1
			g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
		ELSE
			g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
		ENDIF
		
		IF g_FMMC_STRUCT.iCheckpointPlacementType != ciCHECKPOINT_PLACEMENT_AIR
			CHANGE_CHECKPOINT_PLACEMENT_TYPE(ciCHECKPOINT_PLACEMENT_AIR)
		ENDIF
	ENDIF
	
	FLOAT fHeight = fDEFAULT_PLACEMENT_DISC_HEIGHT
	BOOL bDraw = TRUE
	
	IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
		bDraw = FALSE
	ENDIF
	
	BOOL bSecondary = (sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
	
	IF bSecondary AND IS_BIT_SET(iHelpBitSet, bCanInsertCheck)
		CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
	ENDIF
	
	VECTOR vCheckpointPos
	IF IS_CURRENT_CHECKPOINT_OVERRIDDEN(sFMMCmenu)
	AND NOT IS_VECTOR_ZERO(sFMMCmenu.vOverridePosition)
		vCheckpointPos = sFMMCmenu.vOverridePosition
	ELSE
		vCheckpointPos = sCurrentVarsStruct.vCoronaPos
	ENDIF
	
	IF sFMMCMenu.iSelectedEntity = -1
		
		sFMMCMenu.iCheckpointNum = g_FMMC_STRUCT.iNumberOfCheckPoints
		
	ELSE
		
		sFMMCMenu.iCheckpointNum = sFMMCMenu.iSelectedEntity
		
		IF sFMMCMenu.iCheckpointNum > GET_FMMC_MAX_NUM_CHECKPOINTS() - 2
			sFMMCMenu.iCheckpointNum = GET_FMMC_MAX_NUM_CHECKPOINTS() - 2
			sFMMCMenu.iSelectedEntity = sFMMCMenu.iCheckpointNum
		ENDIF
		
		DELETE_CHECKPOINT_BLIP(sFMMCMenu.iCheckpointNum)
		
		IF NOT IS_BIT_SET(iHelpBitSet, biEditingCheckPoint)
		AND sFMMCmenu.sActiveMenu != eFmmc_TRANSFORM_VEHICLE_CUSTOM
			STORE_CHECKPOINT_FOR_EDITING(sFMMCMenu.iCheckpointNum, bSecondary)
			
			sFMMCmenu.iCurrentCheckpointBitset		= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitset
			sFMMCmenu.iCurrentCheckpointBitsetTwo 	= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitsetTwo
			
			sFMMCmenu.iCurrentCheckpoint_DeluxoOption				= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckPoint_DeluxoOption
			sFMMCmenu.iCurrentCheckpoint_StrombergOption			= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckPoint_StrombergOption
			sFMMCmenu.iCurrentCheckpoint_DeluxoOption_Secondary		= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckPoint_DeluxoOption_Secondary
			sFMMCmenu.iCurrentCheckpoint_StrombergOption_Secondary	= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckPoint_StrombergOption_Secondary	
			
			sFMMCmenu.fCreationHeightIncrease = 0
			
			IF bSecondary
				IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_AIR_SECONDARY)
				OR IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD_SECONDARY)
				OR IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitsetTwo, ciCHECKPOINT_UNDERWATER_SECONDARY)
				OR IS_AIR_RACE_CREATOR()
					sFMMCmenu.fCreationHeightIncrease						= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary.z
				ENDIF
				sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary	= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary
				sFMMCmenu.iCurrentCheckpointTransform 					= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointTransformIndexSecondary
				sFMMCmenu.fCurrentCheckPointPitch						= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].fCheckPointPitchSecondary
				sFMMCmenu.iCurrentCheckpointPassState					= GET_CURRENT_CHECKPOINT_ORIENTATION_STATE(sFMMCMenu.iCheckpointNum, TRUE)
				sFMMCmenu.fCurrentCheckpointScale						= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].fCheckPointScaleSecondary
				sFMMCMenu.fCheckpointRespawnOffset 						= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].sCheckpointRespawnSecondary.fRespawnOverride
				sFMMCmenu.fCurrentCheckpointSuperTallRange 				= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].fCheckpointSuperTallShrinkRangeSecondary
				
				IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_GIVE_HELPTEXT_TO_SECONDARY_CHECKPOINT)
					sFMMCmenu.iCheckpointHelpTextToUse					= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointHelpTextToUse
					sFMMCmenu.iCheckpointHelpTextTriggerRadius			= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointHelpTextTriggerRadius
					sFMMCmenu.iCheckpointHelpTextLap 					= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iCheckpointNum].iCheckpointHelpTextLap
				ENDIF
				
				IF NOT FMMC_IS_ROCKSTAR_DEV()
					CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
					CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
				ENDIF
				
			ELSE
				IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_AIR)
				OR IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD)
				OR IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitsetTwo, ciCHECKPOINT_UNDERWATER)
				OR IS_AIR_RACE_CREATOR()
					PRINTLN("SETTING THIS HEIGHT BECCAUSE UNDERWATER - ", IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitsetTwo, ciCHECKPOINT_UNDERWATER))
					sFMMCmenu.fCreationHeightIncrease					= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPoint.z
					PRINTLN("sFMMCmenu.fCreationHeightIncrease	 - ", sFMMCmenu.fCreationHeightIncrease)
				ENDIF
				sFMMCmenu.fCurrentCheckPointPitch						= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].fCheckPointPitch
				sFMMCmenu.fCurrentCheckpointScale						= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].fCheckPointScale
				sFMMCmenu.iCheckpointWrongWayTime						= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointWrongWayTime
				sFMMCmenu.vCurrentCheckpointArrowDirectionOverride		= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverride
				sFMMCmenu.fCurrentCheckpointVisualScale					= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].fCheckPointVisualScale
				sFMMCMenu.fCheckpointRespawnOffset 						= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].sCheckpointRespawn.fRespawnOverride
				sFMMCmenu.fCurrentCheckpointSuperTallRange 				= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].fCheckpointSuperTallShrinkRange
				
				IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_GIVE_HELPTEXT_TO_SECONDARY_CHECKPOINT)
					sFMMCmenu.iCheckpointHelpTextToUse						= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointHelpTextToUse
					sFMMCmenu.iCheckpointHelpTextTriggerRadius				= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointHelpTextTriggerRadius
					sFMMCmenu.iCheckpointHelpTextLap 						= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iCheckpointNum].iCheckpointHelpTextLap
				ENDIF
				
				sFMMCmenu.iCurrentCheckpointTransform 					= g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointTransformIndex
				sFMMCmenu.iCurrentCheckpointPassState					= GET_CURRENT_CHECKPOINT_ORIENTATION_STATE(sFMMCMenu.iCheckpointNum)
				
				IF NOT FMMC_IS_ROCKSTAR_DEV()
					CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS)
					CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS)
				ENDIF
				
			ENDIF
			
			IF IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu) != bCachedCheckpointCircular
				bCachedCheckpointCircular = IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu)
			ENDIF
			IF IS_CURRENT_CHECKPOINT_OVERRIDDEN(sFMMCmenu)
				IF bSecondary
					vCheckpointPos = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary
				ELSE
					vCheckpointPos = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPoint
				ENDIF
			ENDIF
			sCurrentVarsStruct.vCoronaPos.Z = sFMMCmenu.fCreationHeightIncrease
			
			IF NOT (bSecondary AND IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary))
				SET_FUNCTIONALITY_FROM_CHECKPOINT()
			ENDIF
			
			REFRESH_MENU(sFMMCmenu)
			
			SET_BIT(iHelpBitSet, biEditingCheckPoint)
			
			SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
		ENDIF
		
	ENDIF
	
	DEAL_WITH_OVERRIDING_CHECKPOINT_POSITION(vCheckpointPos)
	
	MAINTAIN_RESPAWN_ANCHOR_OBJ(vCheckpointPos)
	
	IF IS_AIR_RACE_CREATOR()
	OR IS_CURRENT_CHECKPOINT_AIR(sFMMCmenu)
		DRAW_GENERIC_SCORE(ROUND(vCheckpointPos.z), "FMMC_CHEIGHT", -1, HUD_COLOUR_WHITE, HUDORDER_DONTCARE, FALSE, "FMMC_LENGTHM")
	ENDIF
	
	IF iCheckpointCreationStage = CREATION_STAGE_PLACE
		IF NOT IS_BIT_SET(iHelpBitSet, biCheckPointInCorona)
		AND NOT IS_BIT_SET(iHelpBitSet, biEditingCheckPoint)
			DEAL_WITH_INSERTING_CHECKPOINT()
		ENDIF
	ENDIF
	
	IF IS_LONG_BIT_SET(sCurrentVarsStruct.iTooManyEntities, ciTOO_MANY_CHECKPOINTS)
		IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, GET_ACCEPT_BUTTON(sFMMCdata)) OR FMMC_IS_MAP_ACCEPT_JUST_PRESSED(sFMMCmenu)
		AND sFMMCMenu.iSelectedEntity = -1
			DO_TOO_MANY_ENTITY_ERROR(sCurrentVarsStruct, flashColourCP, "FMMC_HELP3CL")
		ENDIF
	ENDIF
	
	INT i
	
	IF sFMMCmenu.iEntityCreation != CREATION_TYPE_SECONDARY_CHECKPOINT
		IF g_FMMC_STRUCT.iNumberOfCheckPoints >= GET_FMMC_MAX_NUM_CHECKPOINTS() - 1
		AND sFMMCMenu.iCheckpointNum >= GET_FMMC_MAX_NUM_CHECKPOINTS() - 1
			SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
			SET_LONG_BIT(sCurrentVarsStruct.iTooManyEntities, ciTOO_MANY_CHECKPOINTS)
			IF flashColourCP = HUDFLASHING_NONE
				DRAW_GENERIC_BIG_DOUBLE_NUMBER(g_FMMC_STRUCT.iNumberOfCheckPoints-1, GET_FMMC_MAX_NUM_CHECKPOINTS()-2, "FMMC_AB_06", -1, HUD_COLOUR_WHITE, HUDORDER_DONTCARE, FALSE, flashColourCP, 0)
			ELSE
				DRAW_GENERIC_BIG_DOUBLE_NUMBER(g_FMMC_STRUCT.iNumberOfCheckPoints-1, GET_FMMC_MAX_NUM_CHECKPOINTS()-2, "FMMC_AB_06", -1, HUD_COLOUR_WHITE, HUDORDER_DONTCARE, FALSE, flashColourCP, 500)
			ENDIF
			DELETE_CHECKPOINT_RESPAWN_VEHICLES()
			EXIT
		ELSE
			flashColourCP = HUDFLASHING_NONE
			DRAW_GENERIC_BIG_DOUBLE_NUMBER(g_FMMC_STRUCT.iNumberOfCheckPoints-1, GET_FMMC_MAX_NUM_CHECKPOINTS()-2, "FMMC_AB_06", -1, HUD_COLOUR_WHITE, HUDORDER_DONTCARE, FALSE, flashColourCP, 0)
			CLEAR_LONG_BIT(sCurrentVarsStruct.iTooManyEntities, ciTOO_MANY_CHECKPOINTS)
		ENDIF
	ELSE
		DRAW_GENERIC_BIG_DOUBLE_NUMBER(g_FMMC_STRUCT.iNumberOfSecondaryCheckPoints, GET_FMMC_MAX_NUM_CHECKPOINTS()-2, "FMMC_AB_06s", -1, HUD_COLOUR_WHITE, HUDORDER_DONTCARE, FALSE, HUDFLASHING_NONE, 0)
	ENDIF
	
	IF NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
	AND sFMMCmenu.iSelectedEntity = -1
		SET_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
		SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_CHECKPOINT)
		SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
		REFRESH_MENU(sFMMCMenu)
		PRINTLN("DO_CHECKPOINT_CREATION - Setting ciLOCAL_CHECKPOINT_PRIMARY and going to CREATION_STAGE_WAIT")
		EXIT
	ENDIF
	
	IF vCheckpointPos.z < cfCameraMinHeight
		FOR i = 0 TO 2
			IF DOES_ENTITY_EXIST(checkpointVehicles[i])
				DELETE_VEHICLE(checkpointVehicles[i])
				PRINTLN("DO_CHECKPOINT_CREATION - Deleting checkpointVehicles[",i,"]")
			ENDIF
		ENDFOR
		EXIT
	ENDIF
	
	SWITCH iCheckpointCreationStage
		
		CASE CREATION_STAGE_WAIT
			IF IS_VECTOR_IN_WORLD_BOUNDS(vCheckpointPos)
				IF mnRaceCar != GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary)
					IF IS_MODEL_VALID(mnRaceCar)
						SET_MODEL_AS_NO_LONGER_NEEDED(mnRaceCar)
					ENDIF
					mnRaceCar = GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary)
					PRINTLN(" - 21 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
				ENDIF
				
				IF IS_MODEL_VALID(mnRaceCar)
					REQUEST_MODEL(mnRaceCar)
					IF HAS_MODEL_LOADED(mnRaceCar)
						FOR i = 0 TO 2
							IF DOES_ENTITY_EXIST(checkpointVehicles[i])
								DELETE_VEHICLE(checkpointVehicles[i])
							ENDIF
							IF DOES_ENTITY_EXIST(warpVehicles[i])
								DELETE_VEHICLE(warpVehicles[i])
							ENDIF
							checkpointVehicles[i] = CREATE_VEHICLE(mnRaceCar, GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(CHECKPOINT_RESPAWN_BASE_OFFSET(vCheckpointPos), sCurrentVarsStruct.fCreationHeading, CHECKPOINT_VEHICLE_OFFSET(i)))
							PRINTLN("[RACE CREATOR] Creating checkpointVehicles[",i,"] (2)")
							SET_ENTITY_HEADING(checkpointVehicles[i], sCurrentVarsStruct.fCreationHeading)
							MOVE_ANY_WARP_VEHICLES(i)
							IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
							AND NOT IS_BIT_SET(iLocalBitset, biEntityInCorona)
								IF bPassedTheCPRespawnTest[i] = TRUE
									SET_RESPAWN_VEHICLE_COLOURS(i, 111, 256)
								ELSE
									SET_RESPAWN_VEHICLE_COLOURS(i, 27, 150)
								ENDIF
							ELSE
								IF bPassedTheCPRespawnTest[i] = TRUE
									SET_RESPAWN_VEHICLE_COLOURS(i, 111, 90)
								ELSE
									SET_RESPAWN_VEHICLE_COLOURS(i, 27, 90)
								ENDIF
							ENDIF
							
							IF mnRaceCar = FIXTER //This means it's a stand-in for an on-foot transform
								SET_ENTITY_VISIBLE(checkpointVehicles[i], FALSE)
							ENDIF
							SET_ENTITY_COLLISION(checkpointVehicles[i], FALSE)
							
							bFinishedTheCPRespawnTest[i] = FALSE
							sButtonShapeTest[i].bDoStartShapeTest = FALSE
							sButtonShapeTest[i].stiShapeTest  = NULL
						ENDFOR
						GET_RACE_CAR_DIMENSIONS()
						SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_PLACE)
					ENDIF
				ELSE
					PRINTLN("DO_CHECKPOINT_CREATION - mnRaceCar is not a valid model. mnRaceCar = ", mnRaceCar)
				ENDIF
			ENDIF
		BREAK
		
		CASE CREATION_STAGE_PLACE
			
			IF mnRaceCar != GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary)
				SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
			ENDIF

			#IF IS_DEBUG_BUILD
			IF IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD5)
				CURCHECKPOINT_DEBUG(vCheckpointPos)
			ENDIF
			#ENDIF
			
			IF g_FMMC_STRUCT_ENTITIES.iNumberOfZones != 0
			AND NOT FMMC_IS_ROCKSTAR_DEV()
				IF VDIST2_2D(sCurrentVarsStruct.vCoronaPos, g_FMMC_STRUCT_ENTITIES.sPlacedZones[0].sPublicZoneData.vZone_Centre) < POW(cfPitStopMarkerRange, 2)
					IF NOT IS_BIT_SET(sFMMCMenu.iFMMCMenuBitset, ciFMMCMenuBS_CoronaCloseToPitStop)
						SET_BIT(sFMMCMenu.iFMMCMenuBitset, ciFMMCMenuBS_CoronaCloseToPitStop)
						REFRESH_MENU_ASAP(sFMMCmenu)
					ENDIF
				ELSE
					IF IS_MENU_ITEM_SELECTED("FMMC_RSD_PSEC")
					AND IS_OPEN_WHEEL_RACE()
						DRAW_MARKER_SPHERE(g_FMMC_STRUCT_ENTITIES.sPlacedZones[0].sPublicZoneData.vZone_Centre, cfPitStopMarkerRange, 204, 163, 0, 0.5)
					ENDIF
					CLEAR_BIT(sFMMCMenu.iFMMCMenuBitset, ciFMMCMenuBS_CoronaCloseToPitStop)
					INT iBitToUse 
					iBitToUse = ciCHECKPOINT_UsePitStopMarker
					IF NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
						iBitToUse = ciCHECKPOINT_UsePitStopMarkerSecondary
					ENDIF
					IF sFMMCMenu.iPitStopMarkerCheckpoint = -1
						CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, iBitToUse)
						REFRESH_MENU_ASAP(sFMMCmenu)
					ELSE
						IF sFMMCMenu.iPitStopMarkerCheckpoint = sFMMCMenu.iSelectedEntity
						AND sFMMCMenu.bPitStopMarkerSecondary = NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
							CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, iBitToUse)
							SET_PIT_STOP_MARKER_CHECKPOINT(-1)
							REFRESH_MENU_ASAP(sFMMCmenu)
						ENDIF
					ENDIF
				ENDIF
			ENDIF

			VECTOR vVehiclePos
			IF NOT IS_CURRENT_CHECKPOINT_IGNORE_RESPAWNS(sFMMCmenu)
				
				FLOAT fWaterHeight
				Vector vMin, vMax
				FOR i = 0 TO 2
					fWaterHeight = 0
					IF DOES_ENTITY_EXIST(checkpointVehicles[i])
					AND (IS_BOAT_RACE_CREATOR() OR NOT (IS_VEHICLE_IN_WATER(checkpointVehicles[i])AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu)))
						
						//Getting model name so we can check if it is an on-foot transform model
						MODEL_NAMES mn
						IF sFMMCMenu.iCurrentCheckpointTransform > -1
							mn = g_FMMC_STRUCT.mnTransformModel[sFMMCMenu.iCurrentCheckpointTransform]
						ELSE
							mn = DUMMY_MODEL_FOR_SCRIPT
						ENDIF
						
						//Set the convertible transform menu bit if the chosen vehicle isn't an on-foot transform model and is also considered a convertible
						IF NOT IS_ON_FOOT_TRANSFORM_MODEL(mn) AND IS_VEHICLE_A_CONVERTIBLE(checkpointVehicles[i], TRUE) AND NOT IS_THIS_MODEL_A_PLANE(mn)
							IF NOT IS_BIT_SET(sFMMCMenu.iMiscBitSet, bsConvertibleTransformMenu)
								SET_BIT(sFMMCMenu.iMiscBitSet, bsConvertibleTransformMenu)
								REFRESH_MENU(sFMMCMenu)
							ENDIF
						ELSE
							IF IS_BIT_SET(sFMMCMenu.iMiscBitSet, bsConvertibleTransformMenu)
								CLEAR_BIT(sFMMCMenu.iMiscBitSet, bsConvertibleTransformMenu)
								REFRESH_MENU(sFMMCMenu)
							ENDIF
						ENDIF
						
						IF IS_CURRENT_CHECKPOINT_CUSTOM_RESPAWN_ROTATION(sFMMCMenu)
							IF IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
								SET_ENTITY_ROTATION(checkpointVehicles[i],<<sFMMCMenu.vCurrentCheckpointArrowDirectionOverride.x,0,sFMMCMenu.vCurrentCheckpointArrowDirectionOverride.z>>)
							ELSE
								SET_ENTITY_ROTATION(checkpointVehicles[i],<<sFMMCMenu.vCurrentCheckpointArrowDirectionOverrideSecondary.x,0,sFMMCMenu.vCurrentCheckpointArrowDirectionOverrideSecondary.z>>)
							ENDIF
							SET_ENTITY_COORDS_NO_OFFSET(checkpointVehicles[i], GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(CHECKPOINT_RESPAWN_BASE_OFFSET(vCheckpointPos), sCurrentVarsStruct.fCreationHeading, CHECKPOINT_VEHICLE_OFFSET(i)))
							MOVE_ANY_WARP_VEHICLES(i)
						ELIF IS_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu)
							SET_ENTITY_ROTATION_FOR_NON_BILLBOARD_RESPAWN(checkpointVehicles[i], sFMMCMenu.fCurrentCheckPointPitch, sCurrentVarsStruct.fCreationHeading)
							SET_ENTITY_COORDS_NO_OFFSET(checkpointVehicles[i], CHECKPOINT_ROTATED_VEHICLE_OFFSET(i, sCurrentVarsStruct.fCreationHeading, sFMMCMenu.fCurrentCheckPointPitch))
							MOVE_ANY_WARP_VEHICLES(i)
						ELSE
							SET_ENTITY_ROTATION(checkpointVehicles[i], <<0,0,0>>)
							GET_MODEL_DIMENSIONS(mnRaceCar, vMin, vMax)
							SET_ENTITY_COORDS_NO_OFFSET(checkpointVehicles[i], GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(CHECKPOINT_RESPAWN_BASE_OFFSET(vCheckpointPos), sCurrentVarsStruct.fCreationHeading, CHECKPOINT_VEHICLE_OFFSET(i)))
							SET_ENTITY_HEADING(checkpointVehicles[i], sCurrentVarsStruct.fCreationHeading)
							MOVE_ANY_WARP_VEHICLES(i)
							IF NOT IS_AIR_RACE_CREATOR()
							AND NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCmenu)
							AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu)
								IF POSITION_IS_ABOVE_WATER_LEVEL(GET_ENTITY_COORDS(checkpointVehicles[i]))
								OR IS_BOAT_RACE_CREATOR()
									IF IS_BOAT_RACE_CREATOR()
										SET_VEHICLE_ON_GROUND_PROPERLY(checkpointVehicles[i])
									ELSE
										vVehiclePos = GET_ENTITY_COORDS(checkpointVehicles[i])
										IF GET_WATER_HEIGHT(vVehiclePos + <<0,0,1.5>>, fWaterHeight)
											vVehiclePos.z = fWaterHeight
											vVehiclePos.z -= vMin.z
											vVehiclePos.z += 0.3
											SET_ENTITY_COORDS_NO_OFFSET(checkpointVehicles[i], vVehiclePos)
											SET_ENTITY_ROTATION(checkpointVehicles[i], <<0,0,sCurrentVarsStruct.fCreationHeading>>)
											MOVE_ANY_WARP_VEHICLES(i)
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						ENDIF
					ELSE
						IF IS_VECTOR_IN_WORLD_BOUNDS(vCheckpointPos)
							IF IS_MODEL_VALID(mnRaceCar)
								REQUEST_MODEL(mnRaceCar)
								IF HAS_MODEL_LOADED(mnRaceCar)
							
									PRINTLN(i, " CREATED AS NEW")
									IF DOES_ENTITY_EXIST(checkpointVehicles[i])
										DELETE_VEHICLE(checkpointVehicles[i])
									ENDIF
									IF DOES_ENTITY_EXIST(warpVehicles[i])
										DELETE_VEHICLE(warpVehicles[i])
									ENDIF
									
									IF mnRaceCar != GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary)
										SET_MODEL_AS_NO_LONGER_NEEDED(mnRaceCar)
										mnRaceCar = GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary)
										REQUEST_MODEL(mnRaceCar)
										PRINTLN(" - 20 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
									ENDIF
									
									BOOL bBlockCheckpointVehicleCreation
									BOOL bDriveOnlyDeluxoState
									bDriveOnlyDeluxoState = IS_CURRENT_DELUXO_CHECKPOINT_DRIVE_ONLY(GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary), sFMMCMenu)
									IF IS_DELUXO_CHECKPOINT_DRIVE_ONLY(GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT), sFMMCMenu.iCheckpointNum, bSecondary)
									AND GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary) = DELUXO
										bDriveOnlyDeluxoState = TRUE
									ENDIF
									
									IF NOT CAN_VEHICLE_EASILY_RESPAWN_IN_WATER(GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT), bDriveOnlyDeluxoState)
									OR GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT) = DELUXO
									OR IS_THIS_FAIL_REASON_SET(sCurrentVarsStruct, bInvalidWarpAirVeh)
									OR IS_THIS_FAIL_REASON_SET(sCurrentVarsStruct, bInvalidWarpWaterVeh)
										vVehiclePos = GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(CHECKPOINT_RESPAWN_BASE_OFFSET(vCheckpointPos), sCurrentVarsStruct.fCreationHeading, CHECKPOINT_VEHICLE_OFFSET(i))
										GET_WATER_HEIGHT_NO_WAVES(vVehiclePos + <<0,0,1.5>>, fWaterHeight)
										PRINTLN("url:bugstar:4424316 - fWaterHeight: ",fWaterHeight)

										IF (sCurrentVarsStruct.vCoronaPos.z - fWaterHeight) < 25.0
											PRINTLN("url:bugstar:4424316 - 1 vVehiclePos: ", vVehiclePos)
											VECTOR vRotate
											vRotate = <<sFMMCMenu.fCurrentCheckPointPitch,0.0,0.0>>
											ROTATE_VECTOR_FMMC(vVehiclePos, vRotate)										

											PRINTLN("url:bugstar:4424316 - 2 rotated: ",vVehiclePos, " fWaterHeight: ", fWaterHeight)
											IF vVehiclePos.z < fWaterHeight*3
											OR vVehiclePos.z > 1300
												bBlockCheckpointVehicleCreation = TRUE
											ENDIF
											IF vVehiclePos.z < fWaterHeight
												bBlockCheckpointVehicleCreation = TRUE
											ENDIF
										ELSE
											PRINTLN("url:bugstar:4424316 - ",sCurrentVarsStruct.vCoronaPos.z," - ",fWaterHeight,": ", sCurrentVarsStruct.vCoronaPos.z - fWaterHeight)
										ENDIF
									ENDIF
									
									IF NOT HAS_MODEL_LOADED(mnRaceCar)
										bBlockCheckpointVehicleCreation = TRUE
									ENDIF
									
									IF NOT bBlockCheckpointVehicleCreation
										checkpointVehicles[i] = CREATE_VEHICLE(mnRaceCar, GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(CHECKPOINT_RESPAWN_BASE_OFFSET(vCheckpointPos), sCurrentVarsStruct.fCreationHeading, CHECKPOINT_VEHICLE_OFFSET(i)))
										PRINTLN("[RACE CREATOR] Creating checkpointVehicles[",i,"]")
										SET_ENTITY_HEADING(checkpointVehicles[i], sCurrentVarsStruct.fCreationHeading)
										
										GET_MODEL_DIMENSIONS(mnRaceCar, vMin, vMax)
										SET_ENTITY_COORDS_NO_OFFSET(checkpointVehicles[i], GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(CHECKPOINT_RESPAWN_BASE_OFFSET(vCheckpointPos), sCurrentVarsStruct.fCreationHeading, CHECKPOINT_VEHICLE_OFFSET(i)))
										SET_ENTITY_HEADING(checkpointVehicles[i], sCurrentVarsStruct.fCreationHeading)
										MOVE_ANY_WARP_VEHICLES(i)
										IF NOT IS_AIR_RACE_CREATOR()
											IF POSITION_IS_ABOVE_WATER_LEVEL(GET_ENTITY_COORDS(checkpointVehicles[i]))
											OR IS_BOAT_RACE_CREATOR()
												PRINTLN(i, " NEW ABOVE WATER")
												IF IS_BOAT_RACE_CREATOR()
													SET_VEHICLE_ON_GROUND_PROPERLY(checkpointVehicles[i])
												ELSE
													vVehiclePos = GET_ENTITY_COORDS(checkpointVehicles[i])
													IF GET_WATER_HEIGHT(vVehiclePos + <<0,0,1.5>>, fWaterHeight)
													
														PRINTLN(i, " fWaterHeight = ", fWaterHeight, " vMin.z = ", vMin.z)
														vVehiclePos.z = fWaterHeight
														vVehiclePos.z -= vMin.z
														vVehiclePos.z += 0.3
														SET_ENTITY_COORDS_NO_OFFSET(checkpointVehicles[i], vVehiclePos)
														SET_ENTITY_ROTATION(checkpointVehicles[i], <<0,0,sCurrentVarsStruct.fCreationHeading>>)
														MOVE_ANY_WARP_VEHICLES(i)
													ENDIF
												ENDIF
											ENDIF
										ENDIF
										
										bFinishedTheCPRespawnTest[i] = FALSE
										sButtonShapeTest[i].bDoStartShapeTest = FALSE
										
										IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
										AND NOT IS_BIT_SET(iLocalBitset, biEntityInCorona)
											IF bPassedTheCPRespawnTest[i] = TRUE
												SET_RESPAWN_VEHICLE_COLOURS(i, 111, 256)
											ELSE
												SET_RESPAWN_VEHICLE_COLOURS(i, 27, 150)
											ENDIF
										ELSE
											IF bPassedTheCPRespawnTest[i] = TRUE
												SET_RESPAWN_VEHICLE_COLOURS(i, 111, 90)
											ELSE
												SET_RESPAWN_VEHICLE_COLOURS(i, 27, 90)
											ENDIF
										ENDIF
										
										SET_ENTITY_COLLISION(checkpointVehicles[i], FALSE)
									ENDIF
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				ENDFOR
			ENDIF			
			
			IF IS_TRANSFORM_RACE()
			OR IS_SPECIAL_VEHICLE_RACE()
				bNoRespawnWarning = IS_CURRENT_CHECKPOINT_INVALID(GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary))
			ENDIF
			
			IF IS_CURRENT_CHECKPOINT_WATER(sFMMCmenu) AND mnRaceCar = DELUXO
			AND (NOT FMMC_IS_ROCKSTAR_DEV() OR sFMMCMenu.fCheckpointRespawnHeightOffset = 0)
				sFMMCMenu.fCheckpointRespawnHeightOffset = 3.0
			ELSE
				IF NOT FMMC_IS_ROCKSTAR_DEV()
					sFMMCMenu.fCheckpointRespawnHeightOffset = 0.0
				ENDIF
			ENDIF
			
			IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
			OR NOT IS_AIR_RACE_CREATOR()
				IF IS_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu)
				AND sFMMCMenu.iCurrentAxis = FREE_ROTATION_PITCH
					sFMMCmenu.fCurrentCheckPointPitch -= ADD_TO_CURRENT_HEADING(sCurrentVarsStruct.fRotationVeloc)
					IF sFMMCmenu.fCurrentCheckPointPitch < -89.1
						sFMMCmenu.fCurrentCheckPointPitch = -89.1
					ELIF sFMMCmenu.fCurrentCheckPointPitch > 89.1
						sFMMCmenu.fCurrentCheckPointPitch = 89.1
					ENDIF
				ELSE
					sCurrentVarsStruct.fCreationHeading -= ADD_TO_CURRENT_HEADING(sCurrentVarsStruct.fRotationVeloc)
				ENDIF
			ENDIF
			
			IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				IF sCurrentVarsStruct.fRotationVeloc = 0
					IF GET_ENTITY_SPEED(PLAYER_PED_ID()) > 1
						IF sCurrentVarsStruct.fCreationHeading < GET_ENTITY_HEADING(PLAYER_PED_ID())
							IF GET_ENTITY_HEADING(PLAYER_PED_ID()) - sCurrentVarsStruct.fCreationHeading > 180
								sCurrentVarsStruct.fCreationHeading -= 5
							ELSE
								sCurrentVarsStruct.fCreationHeading += 5
							ENDIF
						ELIF sCurrentVarsStruct.fCreationHeading > GET_ENTITY_HEADING(PLAYER_PED_ID())
							IF sCurrentVarsStruct.fCreationHeading - GET_ENTITY_HEADING(PLAYER_PED_ID()) > 180
								sCurrentVarsStruct.fCreationHeading += 5
							ELSE
								sCurrentVarsStruct.fCreationHeading -= 5
							ENDIF
						ENDIF
						IF sCurrentVarsStruct.fCreationHeading > 360
							sCurrentVarsStruct.fCreationHeading -= 360
						ENDIF
						IF sCurrentVarsStruct.fCreationHeading < 0
							sCurrentVarsStruct.fCreationHeading += 360
						ENDIF
						
						IF GET_ENTITY_HEADING(PLAYER_PED_ID()) - sCurrentVarsStruct.fCreationHeading > 0
						AND GET_ENTITY_HEADING(PLAYER_PED_ID()) - sCurrentVarsStruct.fCreationHeading < 10
							sCurrentVarsStruct.fCreationHeading = GET_ENTITY_HEADING(PLAYER_PED_ID())
						ENDIF
						
						IF GET_ENTITY_HEADING(PLAYER_PED_ID()) - sCurrentVarsStruct.fCreationHeading < 0
						AND GET_ENTITY_HEADING(PLAYER_PED_ID()) - sCurrentVarsStruct.fCreationHeading > -10
							sCurrentVarsStruct.fCreationHeading = GET_ENTITY_HEADING(PLAYER_PED_ID())
						ENDIF
					ENDIF
				ENDIF
			ENDIF
			
			CLEAR_BIT(iHelpBitSet,biPlacementFail)
			//Turn red when checkpoints cannot be placed for whatever reason
			IF (NOT IS_CURRENT_CHECKPOINT_IGNORE_RESPAWNS(sFMMCmenu))
			AND CHECKPOINT_CAR_VALID_CHECK()
				
				IF iNumButtonCarsPassed = 0
				AND NOT WAS_LAST_CHECKPOINT_A_WARP(sFMMCmenu)
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bCPSpawnFail)
					PRINTLN("[RH] failed because of spawnpoint position")
				ELIF iNumWarpPasses < 3
				AND WAS_LAST_CHECKPOINT_A_WARP(sFMMCmenu)
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bInvalidWarpExit)
				ELSE
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, TRUE)
				ENDIF
				
				IF vCheckpointPos.z < (cfCameraMinHeight * 0.95)
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bRestrictedFail)
				ENDIF
				
				IF !g_sMPTunables.bENABLE_AC_UNDERWATER_CHECKPOINTS
				AND IS_BIT_SET(g_iUnderwaterEditModeBS, ciUnderwaterEditMode_Active)
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bRestrictedFail)
				ENDIF
				
				PRINTLN("iNumWarpPasses = ", iNumWarpPasses)
				
				IF iNumWarpPasses = 3
					SET_CURRENT_CHECKPOINT_VALID_WARP_EXIT(sFMMCMenu, TRUE)
				ELSE
					SET_CURRENT_CHECKPOINT_VALID_WARP_EXIT(sFMMCMenu, FALSE)
				ENDIF
				
				iNumButtonCarsPassed = 0
				iNumWarpPasses = 0
				
				FOR i = 0 TO 2
					bFinishedTheCPRespawnTest[i] = FALSE
					sButtonShapeTest[i].bDoStartShapeTest = FALSE
				ENDFOR
			ENDIF
			
			IF IS_CURRENT_CHECKPOINT_IGNORE_RESPAWNS(sFMMCmenu)
				DELETE_CHECKPOINT_RESPAWN_VEHICLES()
			ENDIF
			
			IF NOT IS_COLLISION_MARKED_OUTSIDE(sCurrentVarsStruct.vCoronaPos)
			AND NOT FMMC_IS_ROCKSTAR_DEV()
			AND NOT CONTENT_IS_USING_ARENA()
				PRINTLN("Blocking checkpoint creation due to being inside")
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bRestrictedFail)
			ENDIF
			
			FOR i = 0 TO 2
				IF DOES_ENTITY_EXIST(checkpointVehicles[i]) 
				AND IS_ENTITY_TOUCHING_MODEL(checkpointVehicles[i], INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_bblock_qp3")))
					SET_BIT(iHelpBitSet,biPlacementFail)
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					PRINTLN("[JS] Touching small quarterpipe, blocking as this can cause spawning issues")
				ENDIF
			ENDFOR
			
			IF NOT CAN_CHECK_POINT_BE_PLACED_HERE_IN_THIS_RACE_TYPE(sFMMCMenu, sCurrentVarsStruct, mnRaceCar, IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround), IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu))
				SET_BIT(iHelpBitSet,biPlacementFail)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
			ENDIF
			
			IF IS_CORONA_UNDERWATER()
			AND NOT CAN_VEHICLE_EASILY_RESPAWN_UNDERWATER(mnRaceCar)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bWaterFail)
			ENDIF
			
			IF IS_OPEN_WHEEL_RACE()
			AND IS_SECONDARY_START_CHECKPOINT_PLACEMENT()
			AND sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp != -1
				IF NOT IS_VECTOR_WITHIN_PIT_PROP_AREA(sCurrentVarsStruct.vCoronaPos, sCurrentVarsStruct.sSecStartCheckpoint.iStartGridProp)
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bNotOnGridProp)
				ENDIF
			ENDIF
			
			//Checkpoint Height Offset
			IF FMMC_IS_ROCKSTAR_DEV()
				IF IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu)
					IF IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_LS)
						IF fCheckpointHeightOffset < 0.0
							fCheckpointHeightOffset += 0.2
						ENDIF
					ELIF IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_RS)
						IF fCheckpointHeightOffset > -18.0
							fCheckpointHeightOffset -= 0.2
						ENDIF
					ENDIF
				ENDIF
				
				IF IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu)
				OR IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_X)
					fCheckpointHeightOffset = 0.0
				ENDIF
			ENDIF
			
			IF (sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE OR sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_OVERRIDE)
			AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_HELP_TEXT_TRIGGER_DISTANCE
			AND sFMMCmenu.iCheckpointHelpTextToUse > -1
				FLOAT fRadius
				fRadius = TO_FLOAT(sFMMCmenu.iCheckpointHelpTextTriggerRadius)
				INT iR, iG, iB, iA
				GET_HUD_COLOUR(HUD_COLOUR_PURPLE,iR, iG, iB, iA)
				DRAW_MARKER_SPHERE(vCheckpointPos, fRadius, iR, iG, iB, 0.5)
			ENDIF
			
			DO_DISTANCE_FROM_LAST_CHECKPOINT(sFMMCMenu.iCheckpointNum)
			PRINTLN("IS_BIT_SET(iHelpBitSet,biDistanceFail)", IS_BIT_SET(iHelpBitSet,biDistanceFail))
			PRINTLN("IS_BIT_SET(iHelpBitSet, biCheckPointInCorona)", IS_BIT_SET(iHelpBitSet, biCheckPointInCorona))

			IF IS_BIT_SET(iHelpBitSet,biDistanceFail)
				IF NOT IS_BIT_SET(iHelpBitSet, biCheckPointInCorona)
				OR sFMMCMenu.iSelectedEntity != -1
				OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
					PRINTLN("DO_DISTANCE_FROM_LAST_CHECKPOINT - blocking placement")
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				ENDIF
			ENDIF
			
			DO_DISTANCE_FROM_STARTING_GRID()
			PRINTLN("(2)IS_BIT_SET(iHelpBitSet,biDistanceFail)", IS_BIT_SET(iHelpBitSet,biDistanceFail))
			PRINTLN("(2) IS_BIT_SET(iHelpBitSet, biCheckPointInCorona)", IS_BIT_SET(iHelpBitSet, biCheckPointInCorona))
			IF IS_BIT_SET(iHelpBitSet,biDistanceFail)
				IF NOT IS_BIT_SET(iHelpBitSet, biCheckPointInCorona)
				OR sFMMCMenu.iSelectedEntity != -1
					PRINTLN("DO_DISTANCE_FROM_STARTING_GRID - blocking placement")
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				ENDIF
			ENDIF
			
			IF (sFMMCMenu.iSelectedEntity = 0 AND bSecondary)
			AND NOT IS_SECONDARY_START_CHECKPOINT_ALLOWED()	//No Secondary Checkpoint for Starting Grid
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
			ENDIF
			
			IF sCurrentVarsStruct.bitsetOkToPlace != BS_CAN_PLACE
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				IF sCurrentVarsStruct.bitsetOkToPlace = BS_CANT_PLACE__DIST_FAIL
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bDistFail)
				ELSE
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bMapFail)
					PRINTLN("[RH] the point has failed the distance check")
				ENDIF
			ENDIF
			
			IF FMMC_IS_ROCKSTAR_DEV()
				IF IS_CURRENT_CHECKPOINT_AIR(sFMMCmenu)
				OR IS_CURRENT_CHECKPOINT_IGNORE_RESPAWNS(sFMMCmenu)
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, TRUE)
				ENDIF
			ENDIF
			
			IF NOT FMMC_IS_ROCKSTAR_DEV()
			AND DOES_POINT_APPEAR_TO_BE_UNDER_MAP(sCurrentVarsStruct, vCheckpointPos)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bMapFail)
				PRINTLN("[RH] The point is under the map")
			ENDIF
			
			INT iPrevCP
			iPrevCP = sFMMCMenu.iCheckpointNum - 1
			IF iPrevCP < 0
				iPrevCP = g_FMMC_STRUCT.iNumberOfCheckPoints - 1
			ENDIF
			IF NOT FMMC_IS_ROCKSTAR_DEV()
			OR NOT IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_X)
				IF WAS_LAST_CHECKPOINT_A_WARP(sFMMCMenu)
					IF IS_CHECKPOINT_TOO_FAR_FOR_WARP(vCheckpointPos, iPrevCP, bSecondary, TRUE)
						PRINTLN("Blocking placement - too far for warp")
						SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bDestTooFarFromWarp)
						SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					ENDIF
				ENDIF
				IF IS_CURRENT_CHECKPOINT_WARP(sFMMCMenu)
				AND sFMMCMenu.iSelectedEntity > -1
				AND sFMMCMenu.iSelectedEntity < g_FMMC_STRUCT.iNumberOfCheckPoints-1
					IF IS_CHECKPOINT_TOO_FAR_FOR_WARP(vCheckpointPos, sFMMCMenu.iSelectedEntity+1, bSecondary, TRUE)
						PRINTLN("Blocking placement - too far for warp")
						SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bWarpTooFarFromDest)
						SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					ENDIF
				ENDIF
			ENDIF
			IF IS_CURRENT_CHECKPOINT_WARP(sFMMCMenu)
			AND WAS_LAST_CHECKPOINT_A_WARP(sFMMCMenu)
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bDoubleWarp)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
			ENDIF
			
			IF g_FMMC_Struct.iCheckpointFunctionality = ciORIENTATION_CHECKPOINT
			AND (NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu) AND NOT IS_AIR_RACE_CREATOR() AND NOT IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCMenu))
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bOrientationLand)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
			ENDIF
			
			IF DOES_ENTITY_EXIST(checkpointVehicles[0])
				IF (sFMMCmenu.iCurrentCheckpoint_StrombergOption = CHECKPOINT_STROMBERGOPTION_DRIVEONLY OR sFMMCmenu.iCurrentCheckpoint_StrombergOption_Secondary = CHECKPOINT_STROMBERGOPTION_DRIVEONLY)
				AND (IS_CORONA_UNDERWATER() OR IS_CHECK_POINT_ON_WATER(sCurrentVarsStruct))
					IF GET_ENTITY_MODEL(checkpointVehicles[0]) = STROMBERG
						SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bDriveOnlyUnderwater)
						SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					ENDIF
				ENDIF
			ENDIF
			
			IF WAS_LAST_CHECKPOINT_A_WARP(sFMMCMenu)
				IF IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu)
				AND NOT CAN_VEHICLE_EASILY_RESPAWN_IN_WATER(GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary), IS_CURRENT_DELUXO_CHECKPOINT_DRIVE_ONLY(GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary), sFMMCmenu))
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bInvalidWarpWaterVeh)
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				ENDIF
				IF IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)
				AND NOT CAN_VEHICLE_EASILY_RESPAWN_IN_AIR(GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary), IS_CURRENT_DELUXO_CHECKPOINT_DRIVE_ONLY(GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, bSecondary), sFMMCmenu))
					SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bInvalidWarpAirVeh)
					SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				ENDIF
			ENDIF
			
			IF IS_PUBLIC_ARENA_CREATOR()
			AND NOT IS_VECTOR_IN_INTERIOR_INSTANCE(sCurrentVarsStruct.vCoronaPos, g_ArenaInterior)
				SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
				SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bNotInArenaFail)
			ENDIF
			
			IF DOES_ENTITY_EXIST(sCurrentVarsStruct.vCoronaHitEntity)
			AND IS_ENTITY_AN_OBJECT(sCurrentVarsStruct.vCoronaHitEntity)
				IF IS_ENTITY_ALIVE(sCurrentVarsStruct.vCoronaHitEntity)
				AND DOES_ENTITY_BELONG_TO_THIS_SCRIPT(sCurrentVarsStruct.vCoronaHitEntity)
					IF IS_MODEL_AN_ASSAULT_TARGET_EXTRA_LARGE(GET_ENTITY_MODEL(sCurrentVarsStruct.vCoronaHitEntity))
					OR IS_MODEL_AN_ASSAULT_TARGET_LARGE(GET_ENTITY_MODEL(sCurrentVarsStruct.vCoronaHitEntity))
					OR IS_MODEL_AN_ASSAULT_TARGET_MEDIUM(GET_ENTITY_MODEL(sCurrentVarsStruct.vCoronaHitEntity))
					OR IS_MODEL_AN_ASSAULT_TARGET_SMALL(GET_ENTITY_MODEL(sCurrentVarsStruct.vCoronaHitEntity))
						SET_THE_PLACEMENT_FAIL_AS_THIS_REASON(sCurrentVarsStruct, bRestrictedFail)
						SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					ENDIF
				ENDIF
			ENDIF
			
			//Checkpoint Placement
			IF NOT IS_BIT_SET(iHelpBitSet, bCanInsertCheck)
				IF IS_BIT_SET(sFMMCdata.iBitSet, bPerformingPlacementShapeTest)
					IF CAN_PLACE_BUTTON_BE_PRESSED(sFMMCmenu, sCurrentVarsStruct)
						IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, GET_ACCEPT_BUTTON(sFMMCdata))  OR FMMC_IS_MAP_ACCEPT_JUST_PRESSED(sFMMCmenu)
							IF sCurrentVarsStruct.bAreaIsGoodForPlacement
							AND NOT IS_BIT_SET(iHelpBitSet,biDistanceFail)
								PRINTLN("PLACING CHECKPOINT IN NEW STYLE")
								IF sCurrentVarsStruct.bitsetOkToPlace = BS_CAN_PLACE
									HeightShapeTest = NULL
									FOR i = 0 TO 2
										bFinishedTheCPRespawnTest[i] = FALSE
										sButtonShapeTest[i].bDoStartShapeTest = FALSE
									ENDFOR
									iNumButtonCarsPassed = 0
									iNumWarpPasses = 0
									vTempCheckpointPos = vCheckpointPos + <<0.0, 0.0, fCheckpointHeightOffset>>
									
									IF IS_SPECIAL_VEHICLE_RACE()
									AND WILL_THIS_CHECKPOINT_CHANGE_RACE_TYPE()
										sCurrentVarsStruct.iEntityCreationStatus = STAGE_SWITCH_RACE_TYPES_CHECKPOINT_WARNING
									ELSE
										IF DOES_ENTITY_EXIST(checkpointVehicles[0])
											mnCachedRespawnModel = GET_ENTITY_MODEL(checkpointVehicles[0])
										ELSE
											mnCachedRespawnModel = DUMMY_MODEL_FOR_SCRIPT
										ENDIF
										iCheckpointCachePlace = sFMMCMenu.iCheckpointNum
										SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_DONE)
									ENDIF
								ELSE
									CHECK_AREA_RESTRICTIONS()
								ENDIF
								
							ELSE
								
								PLAY_SOUND_FRONTEND(-1, "ERROR", GET_SOUND_SET_FROM_CREATOR_TYPE())
								sCurrentVarsStruct.bDisplayFailReason = TRUE
								sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()
								IF IS_THIS_FAIL_REASON_SET(sCurrentVarsStruct, bLocalReasonFail)
									sCurrentVarsStruct.sFailReason = "FMMC_HELP2CL"
								ELIF IS_THIS_FAIL_REASON_SET(sCurrentVarsStruct, bLocalReasonFail2)
									sCurrentVarsStruct.sFailReason = "FMMC_HELP4CL"
								ELIF IS_THIS_FAIL_REASON_SET(sCurrentVarsStruct, bLocalReasonFail3)
									sCurrentVarsStruct.sFailReason = "FMMC_HELP1CL"
								ELSE
									sCurrentVarsStruct.sFailReason = GET_GENERIC_PLACEMENT_FAIL_DESCRIPTION(sCurrentVarsStruct)
								ENDIF
								PRINTLN("TOO CLOSE TO OTHER ANOTHER CHECKPOINT")
								PRINTLN("HIT CHECKPOINT FAIL REASON: ", sCurrentVarsStruct.sFailReason)
							ENDIF
						ENDIF
					ELSE
						SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
					ENDIF
				ELSE
					SET_BIT(sFMMCdata.iBitSet, bPerformingPlacementShapeTest)
				ENDIF
				
			ENDIF
			
			FOR i = 0 TO 2
				IF DOES_ENTITY_EXIST(checkpointVehicles[i])
				AND NOT IS_ENTITY_DEAD(checkpointVehicles[i])
					vVehiclePos = GET_ENTITY_COORDS(checkpointVehicles[i])	
					SET_ENTITY_COORDS_NO_OFFSET(checkpointVehicles[i], vVehiclePos + <<0,0,0.3>>)
					MOVE_ANY_WARP_VEHICLES(i)
				ENDIF
			ENDFOR
			
			// B* 1508891, don't allow air race checkpoints to be placed intersecting the ground
			IF NOT IS_BIT_SET(iLocalBitset, biEntityInCorona)
				IF IS_CURRENT_CHECKPOINT_ROUND(sFMMCMenu)
				OR IS_CURRENT_CHECKPOINT_AIR(sFMMCmenu)
				OR WAS_LAST_CHECKPOINT_A_WARP(sFMMCmenu)
				OR IS_CURRENT_CHECKPOINT_PIT_ENTRY(sFMMCmenu)
					IF IS_AIR_RACE_CREATOR()
					AND NOT ARE_STUNT_PROPS_AND_FEATURES_ALLOWED()
						CHECK_DISTANCE_FROM_GROUND(FALSE)
					ENDIF
					DRAW_CURRENT_CHECKPOINT_MARKER(vCheckpointPos)
				ENDIF
			ENDIF
			
		BREAK
		
		CASE CREATION_STAGE_DONE
			
			fHeight = 0.0
						
			//Last minute checks
			IF g_FMMC_Struct.iCheckpointFunctionality = ciTRANSFORM_CHECKPOINT
				PRINTLN("DO_CHECKPOINT_CREATION - CREATION_STAGE_DONE - It was a transform checkpoint! mnCachedRespawnModel is ", mnCachedRespawnModel)
				
				IF GET_ENTITY_MODEL(checkpointVehicles[0]) != mnCachedRespawnModel
					IF mnCachedRespawnModel != DUMMY_MODEL_FOR_SCRIPT
						PRINTLN("DO_CHECKPOINT_CREATION - CREATION_STAGE_DONE - Models are different, so cancelling the creation of this checkpoint!")
						SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
						EXIT
					ELSE
						PRINTLN("DO_CHECKPOINT_CREATION - mnCachedRespawnModel is just DUMMY_MODEL_FOR_SCRIPT")
					ENDIF
				ENDIF
			ENDIF
						
			IF NOT IS_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu)
				FOR i = 0 TO FMMC_MAX_NUM_CHECKPOINT_RESPAWN - 1
					IF DOES_ENTITY_EXIST(checkpointVehicles[i])
					AND NOT IS_ENTITY_DEAD(checkpointVehicles[i])
						SET_ENTITY_COORDS(checkpointVehicles[i], GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(CHECKPOINT_RESPAWN_BASE_OFFSET(vTempCheckpointPos), sCurrentVarsStruct.fCreationHeading, CHECKPOINT_VEHICLE_OFFSET(i)))
						SET_ENTITY_HEADING(checkpointVehicles[i], sCurrentVarsStruct.fCreationHeading)
						SET_VEHICLE_ON_GROUND_PROPERLY(checkpointVehicles[i])
						MOVE_ANY_WARP_VEHICLES(i)
					ENDIF
				ENDFOR
			ENDIF
						
			IF WAS_LAST_CHECKPOINT_A_WARP(sFMMCmenu)
				SET_CURRENT_CHECKPOINT_ROUND(sFMMCmenu, FALSE)
				PRINTLN("Clearing ciCHECKPOINT_ROUND because we don't want to retain the forced circular style from the checkpoint just placed")
			ENDIF
			
			IF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_CUSTOM
				sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
			ENDIF
			
			IF CHECKPOINT_CAR_VALID_CHECK(TRUE, sFMMCMenu.iCheckpointNum, bSecondary)
			AND START_HEIGHT_AREA_TEST(vTempCheckpointPos)
				
				IF sFMMCmenu.iCurrentCheckpointTransform > ciTRANSFORM_CORONA_VEHICLE
					IF g_FMMC_Struct.mnTransformModel[sFMMCmenu.iCurrentCheckpointTransform] = DUMMY_MODEL_FOR_SCRIPT
						sFMMCmenu.iCurrentCheckpointTransform = -1
					ENDIF
				ENDIF
				
				DELETE_BLIPS_AND_CHECKPOINTS()
				
				LIMIT_BITS_FOR_CHECKPOINT_FUNCTIONALITY_AND_TYPE()
				
				IF sFMMCMenu.iSelectedEntity != -1
					LIMIT_BITS_FOR_PRIMARY_SECONDARY_BITSET(sFMMCMenu.iSelectedEntity, bSecondary)
					UPDATE_CURRENT_CHECK_POINT(sFMMCMenu.iSelectedEntity, vTempCheckpointPos, bSecondary)
				ELSE
					IF NOT (sFMMCMenu.iSelectedEntity = 0 AND bSecondary)	//No Secondary Checkpoint for Starting Grid
						DROP_A_CHECK_POINT(vTempCheckpointPos, bSecondary)
					ENDIF
				ENDIF	
				
				sFMMCmenu.vCurrentCheckpointArrowDirectionOverride = <<0.0, 0.0, 0.0>>
				sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary = <<0.0, 0.0, 0.0>>
				
				sFMMCmenu.iCheckpointHelpTextToUse							= -1
				sFMMCmenu.iCheckpointHelpTextTriggerRadius					= 0
				sFMMCmenu.iCheckpointHelpTextLap							= 0
				
				IF bSecondary
					PRINTLN("[JJT] Made a change. Resetting bRaceTestSecondaryCompleted (21)")
					RESET_SECONDARY_RACE_TEST(sFMMCmenu)
				ELSE
					IF sFMMCMenu.iCheckpointNum != -1
					AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary)
						RESET_PRIMARY_RACE_TEST(sFMMCmenu)
					ELSE
						PRINTLN("[JJT] Made a change. Resetting bRaceTestPrimaryCompleted & bRaceTestSecondaryCompleted (21)")
						RESET_RACE_TEST(sFMMCmenu)
					ENDIF
				ENDIF
				
				//PD when placing a secondary checkpoint and the next point does not have a secondary point
				//go straight to placing the next checkpoints secondary position.
				IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
				AND sFmmcMenu.iSelectedEntity = 0
					SET_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
					SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_CHECKPOINT)
					sFMMCMenu.iSelectedEntity = -1
					sFMMCMenu.iCheckpointNum = g_FMMC_STRUCT.iNumberOfCheckPoints
				ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
				AND sFmmcMenu.iSelectedEntity != -1
				AND sFMMCmenu.iSelectedEntity < g_FMMC_STRUCT.iNumberOfCheckPoints-1
				AND IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSelectedEntity + 1].vCheckPointSecondary)
				AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSelectedEntity + 1].vCheckPoint)
					PRINTLN("[SEC CHECK6] current checkpoint is ", sFMMCmenu.iSelectedEntity)
					PRINTLN("[SEC CHECK6] Next checkpoint is ", sFMMCmenu.iSelectedEntity + 1)
					PRINTLN("[SEC CHECK6] sticking with secondary as next checkpoint doesn't have one")
					sFMMCmenu.iSelectedEntity++
					
				ELIF IS_CURRENT_CHECKPOINT_WARP(sFMMCmenu)
				AND sFMMCMenu.iSelectedEntity > -1
					IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
					AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSelectedEntity + 1].vCheckPointSecondary)
						IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSelectedEntity + 1].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT_SECONDARY)
							sFMMCmenu.iSelectedEntity++
						ELSE
							SET_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
							SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_CHECKPOINT)
							sFMMCMenu.iSelectedEntity = -1
						ENDIF
					ELIF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSelectedEntity + 1].vCheckPoint)
					AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSelectedEntity + 1].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT)
						sFMMCmenu.iSelectedEntity++
						IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
							SET_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
							SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_CHECKPOINT)
						ENDIF
					ELSE
						IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
							SET_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
							SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_CHECKPOINT)
						ENDIF
						sFMMCMenu.iSelectedEntity = -1
					ENDIF
					
				ELSE
					PRINTLN("[SEC CHECK6] going back to regular checkpoints")
					SET_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
					SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_CHECKPOINT)
					sFMMCMenu.iSelectedEntity = -1
				ENDIF
				
				RESET_ENTITY_CREATION_MENU_ASAP(sCurrentVarsStruct)
				
				MPGlobalsScoreHud.iGoalFadeFlashing_GenericScore[0] = 255
				REINIT_NET_TIMER(MPGlobalsScoreHud.iGoalMetFlashing_GenericScore[0], TRUE)
				
				CREATE_PLACEMENT_PARTICLE_FX(sCurrentVarsStruct.bCoronaOnWater, vCheckpointPos)
				
				PLAY_SOUND_FRONTEND(-1, "PLACE_CHECKPOINT", GET_CREATOR_SPECIFIC_SOUND_SET())
				PRINTSTRING("CONFIRM SOUND EFFECT!!!")PRINTNL()
				
				sFMMCendStage.bMajorEditOnLoadedMission = TRUE //Check for Bobby
				sCurrentVarsStruct.creationStats.bMadeAChange = TRUE
				
				sCurrentVarsStruct.bDisplayFailReason = FALSE
				
				IF sFMMCmenu.iCurrentCheckpointTransform > 0
					SET_RACE_AS_TRANSFORM_RACE()
				ENDIF
				
				CHECK_FOR_POTENTIAL_INVALID_CHECKPOINTS()
								
				IF g_sMPTunables.bRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_ENABLE
					IF IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
						IF iCheckpointCachePlace > -1
						AND IS_BIT_SET(sCheckpointStruct.iCheckpointNeedsReplacingBS[GET_LONG_BITSET_INDEX(iCheckpointCachePlace)], GET_LONG_BITSET_BIT(iCheckpointCachePlace))
							PRINTLN("[LM-MM][DO_CHECKPOINT_CREATION] - CREATION_STAGE_DONE - (main) Clearing iCheckpointNeedsReplacingBS for iCheckpoint: ", iCheckpointCachePlace)
							CLEAR_BIT(sCheckpointStruct.iCheckpointNeedsReplacingBS[GET_LONG_BITSET_INDEX(iCheckpointCachePlace)], GET_LONG_BITSET_BIT(iCheckpointCachePlace))
						ENDIF
					ELSE
						IF iCheckpointCachePlace > -1
						AND IS_BIT_SET(sCheckpointStruct.iCheckpointNeedsReplacingBSSec[GET_LONG_BITSET_INDEX(iCheckpointCachePlace)], GET_LONG_BITSET_BIT(iCheckpointCachePlace))
							PRINTLN("[LM-MM][DO_CHECKPOINT_CREATION] - CREATION_STAGE_DONE - (main) Clearing iCheckpointNeedsReplacingBS for iCheckpoint: ", iCheckpointCachePlace)
							CLEAR_BIT(sCheckpointStruct.iCheckpointNeedsReplacingBSSec[GET_LONG_BITSET_INDEX(iCheckpointCachePlace)], GET_LONG_BITSET_BIT(iCheckpointCachePlace))
						ENDIF
					ENDIF
					
					POPULATE_VEHICLE_MODEL_CHECKPOINTS_FOR_CREATOR()
				ENDIF
				
				SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
				CLEAR_BIT(iHelpBitSet, biCheckPointInCorona)
				CLEAR_BIT(iHelpBitSet, biEditingCheckPoint)
				CLEAR_BIT(iHelpBitSet, biInsertedCheckPoint)
				CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_0)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_1)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_2)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_SECONDARY_0)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_SECONDARY_1)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_SECONDARY_2)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT_SECONDARY)
				sFMMCmenu.iCurrentCheckpointTransform = -1
				sFMMCmenu.fCheckpointRespawnOffset = 0.0
				sFMMCmenu.fCheckpointRespawnHeightOffset = 0.0
				sFMMCmenu.fCurrentCheckPointPitch = 0.0
				sFMMCmenu.iStartingGrid_DeluxoOption = 0
				sFMMCmenu.iCurrentCheckpoint_DeluxoOption = -1
				sFMMCmenu.iCurrentCheckpoint_StrombergOption = -1
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN_SECONDARY)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_RESPAWN_OFFSET)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_WARP)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_NON_BILLBOARD_SECONDARY)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_USE_VERTICAL_CAM)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_USE_VERTICAL_CAM_SECONDARY)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT_SECONDARY)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_DONT_USE_AIR_SCALE)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_SWAP_DRIVER_AND_PASSENGER)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_SWAP_DRIVER_AND_PASSENGER_SECONDARY)
				
				sFMMCMenu.iCurrentAxis = FREE_ROTATION_NORMAL
				g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
				
				SET_OVERRIDE_POSITION_COORDS(sFMMCmenu, <<0,0,0>>)
				fCheckpointHeightOffset = 0
				
				REFRESH_MENU(sFMMCmenu)
				
			ENDIF
		BREAK
	ENDSWITCH
	
	UPDATE_THE_CORONA_DISC_VALUES(sCurrentVarsStruct, NULL, TRUE, TRUE, fHeight, bDraw)
	
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////            MAINTAIN CHECKPOINTS  	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

FUNC BOOL GET_CHECK_POINT_IN_CORONA(INT &iCheckPoint)
	INT i 
	FOR i = 0 TO GET_FMMC_MAX_NUM_CHECKPOINTS() // Needs to go to full value, not value -1 for base jump editor).
		IF i <= (GET_FMMC_MAX_NUM_CHECKPOINTS() - 1)
			IF IS_CHECK_POINT_IN_CORONA(sCurrentVarsStruct, i)
				iCheckPoint = i
				RETURN TRUE
			ENDIF
		ENDIF
	ENDFOR
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_POINT_INVALID_FOR_CHECKPOINT_RESPAWN(VECTOR vPoint)
	VECTOR vProbe, vTempReturn
	FLOAT fTempHeight
	vProbe = vPoint + <<0,0,0.5>>
	
	IF NOT (g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BOAT OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BOAT_P2P)
	AND TEST_PROBE_AGAINST_ALL_WATER(vProbe, vProbe - <<0,0,5.5>>, SCRIPT_INCLUDE_MOVER | SCRIPT_INCLUDE_OBJECT, vTempReturn) = SCRIPT_WATER_TEST_RESULT_WATER
		PRINTLN("IS_POINT_INVALID_FOR_CHECKPOINT_RESPAWN - removing point left above water")
		RETURN TRUE
	ENDIF
	
	IF GET_GROUND_Z_FOR_3D_COORD(vProbe, fTempHeight)
		IF vProbe.Z - fTempHeight > 1.0
			PRINTLN("IS_POINT_INVALID_FOR_CHECKPOINT_RESPAWN - removing point left above ground")
			RETURN TRUE
		ENDIF
	ENDIF
	RETURN FALSE
ENDFUNC


FUNC BOOL DOES_CHECKPOINT_HAVE_ANY_RESPAWNS(INT iCheckpoint)
	INT i
	REPEAT 3 i
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawn.vRespawnPos[i])
			PRINTLN("DOES_CHECKPOINT_HAVE_ANY_RESPAWNS - Respawns ", i, " is valid for checkpoint ", iCheckpoint)
			RETURN TRUE
		ENDIF
	ENDREPEAT
	PRINTLN("DOES_CHECKPOINT_HAVE_ANY_RESPAWNS - No respawns for checkpoint ", iCheckpoint)
	RETURN FALSE
ENDFUNC

FUNC BOOL DOES_SECONDARY_CHECKPOINT_HAVE_ANY_RESPAWNS(INT iCheckpoint)
	INT i
	REPEAT 3 i
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawnSecondary.vRespawnPos[i])
			PRINTLN("DOES_CHECKPOINT_HAVE_ANY_RESPAWNS - Respawns ", i, " is valid for secondary checkpoint ", iCheckpoint)
			RETURN TRUE
		ENDIF
	ENDREPEAT
	PRINTLN("DOES_CHECKPOINT_HAVE_ANY_RESPAWNS - No respawns for secondary checkpoint ", iCheckpoint)
	RETURN FALSE
ENDFUNC

PROC REMOVE_INVALID_RESPAWNS_FOR_CHECKPOINT(INT iCheckpoint, VECTOR vMin, VECTOR vMax)
	INT i
	REPEAT 3 i
		IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_WATER)
		AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_AIR)
		AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS)
		AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_UNDERWATER)
			IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawn.vRespawnPos[i])
			AND IS_POINT_IN_AXIS_ALIGNED_AREA(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawn.vRespawnPos[i], vMin, vMax)
				PRINTLN("REMOVE_INVALID_RESPAWNS_FOR_CHECKPOINT checking checkpoint ", iCheckpoint, " respawn ", i)
				IF IS_POINT_INVALID_FOR_CHECKPOINT_RESPAWN(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawn.vRespawnPos[i])
					g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawn.vRespawnPos[i] = <<0,0,0>>
					PRINTLN("REMOVE_INVALID_RESPAWNS_FOR_CHECKPOINT removing checkpoint respawn")
				ENDIF
			ENDIF
		ENDIF
	ENDREPEAT
	IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary)
		IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_WATER_SECONDARY)
		AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_AIR_SECONDARY)
		AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
		AND NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_UNDERWATER_SECONDARY)
			//if all respawns are empty
			IF NOT DOES_SECONDARY_CHECKPOINT_HAVE_ANY_RESPAWNS(i)
				//if the checkpoint position is in the area of the prop and no longer valid
				IF IS_POINT_IN_AXIS_ALIGNED_AREA(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary, vMin, vMax)
				AND NOT IS_POINT_INVALID_FOR_CHECKPOINT_RESPAWN(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary)
					//delete the secondary
					g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary = EMPTY_VEC()
				ENDIF
			ELSE
			//if there are some valid respawns
				REPEAT 3 i
					//check each of those for validity
					IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawnSecondary.vRespawnPos[i])
					AND IS_POINT_IN_AXIS_ALIGNED_AREA(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawnSecondary.vRespawnPos[i], vMin, vMax)
						PRINTLN("REMOVE_INVALID_RESPAWNS_FOR_CHECKPOINT checking secondary checkpoint ", iCheckpoint, " respawn ", i)
						IF IS_POINT_INVALID_FOR_CHECKPOINT_RESPAWN(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawnSecondary.vRespawnPos[i])
							g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawnSecondary.vRespawnPos[i] = <<0,0,0>>
							PRINTLN("REMOVE_INVALID_RESPAWNS_FOR_CHECKPOINT removing secondary checkpoint respawn")
						ENDIF
					ENDIF
				ENDREPEAT
				//if there are none after removing invalid, delete the secondary
				IF NOT DOES_SECONDARY_CHECKPOINT_HAVE_ANY_RESPAWNS(i)
					g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary = EMPTY_VEC()
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL IS_CHECKPOINT_IGNORE_RESPAWNS(INT iCheckpoint, BOOL bSecondary)

	IF NOT bSecondary
		RETURN IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS)
	ELSE
		//use the vector to see if the secondary checkpoint exists
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary)
			RETURN IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
		ELSE
			//if the next secondary check doesn't exist, we want to go back onto the primary checkpoint
			RETURN IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS)
		ENDIF
	ENDIF
ENDFUNC


//sorry about the specificity there's a deadline coming up
FUNC BOOL IS_GRID_INVALID_DUE_TO_PROP_DELETION()
	
	IF NOT IS_CHECKPOINT_WATER(0, FALSE)
	AND NOT IS_CHECKPOINT_AIR(0, FALSE)
	AND NOT IS_CHECKPOINT_IGNORE_RESPAWNS(0, FALSE)
	AND NOT (g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BOAT OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BOAT_P2P)
		INT i
		REPEAT g_FMMC_STRUCT.iNumParticipants i
			IF IS_POINT_INVALID_FOR_CHECKPOINT_RESPAWN(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[i].vPos)
				RETURN TRUE
			ENDIF
		ENDREPEAT
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

/// PURPOSE:
/// Turns on the BOOL to switch camera, makes sure player is not on the ground
PROC ACTIVATE_CAMERA_SWITCH()
	bSwitchingCam = TRUE 										// Making this true sets the bool inside DEAL_WITH_SKY_CAM_SWITCH to make it start
	PRINTLN("bSwitchingCam = TRUE, vSwitchVec = ", vSwitchVec)
ENDPROC

PROC MAINTAIN_PLACED_CHECKPOINTS()
	
	INT i
	#if IS_DEBUG_BUILD
		INT j
		FLOAT fTempx
		bRaceRespawnFail = FALSE
	#ENDIF
	BOOL bPlaneCorona
	
	IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
	AND iCheckpointCreationStage = CREATION_STAGE_PLACE
		IF IS_BIT_SET(iHelpBitSet, bCanInsertCheck)
			IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, GET_ACCEPT_BUTTON(sFMMCdata)) OR FMMC_IS_MAP_ACCEPT_JUST_PRESSED(sFMMCmenu)
			AND CAN_PLACE_BUTTON_BE_PRESSED(sFMMCmenu, sCurrentVarsStruct)
				DELETE_BLIPS_AND_CHECKPOINTS()
				IF INSERT_CHECKPOINT_IN_ARRAY(iCheckPointToUpdate)
					PLAY_SOUND_FRONTEND(-1, "PLACE_CHECKPOINT", GET_CREATOR_SPECIFIC_SOUND_SET())
					sFMMCendStage.bMajorEditOnLoadedMission = TRUE //Check for Bobby
					SET_BIT(iHelpBitSet, biInsertedCheckPoint)
					SET_BIT(sFMMCmenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_BLOCK_TYPE_CHANGE)
					REFRESH_MENU(sFMMCmenu)
					sFMMCMenu.iSelectedEntity = iCheckPointToUpdate+1
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	#IF IS_DEBUG_BUILD
	FOR i = 0 TO (GET_FMMC_MAX_NUM_CHECKPOINTS() - 1)
		bIndiRespawnFails[i] = FALSE
	ENDFOR
	#ENDIF
	
	INT iOldSwitchNum = sFMMCmenu.iSwitchCam
	
	//2868106
	//When deleting props, checkpoints and respawns on the prop should also be deleted
	IF IS_BIT_SET(iLocalBitSet, biCheckpointRespawnHeightTestNeeded)
		FOR i = 1 TO g_FMMC_STRUCT.iNumberOfCheckPoints - 1
			REMOVE_INVALID_RESPAWNS_FOR_CHECKPOINT(i, sFMMCmenu.vDeletedPropBoxMin, sFMMCmenu.vDeletedPropBoxMax)
		ENDFOR
		FOR i = g_FMMC_STRUCT.iNumberOfCheckPoints - 1 TO 1 STEP -1
			IF NOT IS_CHECKPOINT_WATER(i, FALSE)
			AND NOT IS_CHECKPOINT_AIR(i, FALSE)
			AND NOT IS_CHECKPOINT_IGNORE_RESPAWNS(i, FALSE)
				IF NOT DOES_CHECKPOINT_HAVE_ANY_RESPAWNS(i)
					DELETE_A_CHECK_POINT(i)
				ENDIF
			ENDIF
		ENDFOR
		IF IS_GRID_INVALID_DUE_TO_PROP_DELETION()
			DELETE_STARTING_GRID()
		ENDIF
		CLEAR_BIT(iLocalBitSet, biCheckpointRespawnHeightTestNeeded)
	ENDIF
	
	bCanGrabSecondary = FALSE
	
	sCurrentVarsStruct.bHighlightSecondary = FALSE
	sCurrentVarsStruct.iHightlightCheckpoint = -1
	
	MAINTAIN_CHECKPOINT_INDICES(sCheckpointStruct.sCheckpointIndexStruct)
	
	REPEAT g_FMMC_STRUCT.iNumberOfCheckPoints i
	
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint)
		
			#IF IS_DEBUG_BUILD
				DRAW_DEBUG_TEXT_ABOVE_COORDS(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, GET_STRING_FROM_INT(i), 5.0)
				
				//Re-use this whenever you need to display some debug info on checkpoints!//
				//CHECKPOINT DEBUG
//				VECTOR vExtraCheckpointDebugPos = g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint
//				vExtraCheckpointDebugPos.z += 10.0
//				
//				TEXT_LABEL_63 tlCPDebug = "EXTRA DEBUG "
//				DRAW_DEBUG_TEXT_ABOVE_COORDS(vExtraCheckpointDebugPos, tlCPDebug, 5.0)
			#ENDIF
			
			IF NOT DOES_BLIP_EXIST(sCheckpointStruct.bi[i])
				CREATE_CHECKPOINT_BLIP(i)
			ENDIF
			
			IF !(sFMMCMenu.iSelectedEntity = i AND sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT)
			AND NOT DOES_CHECKPOINT_HAVE_VALID_CHECKPOINT_INDEX(i, FALSE, sCheckpointStruct.sCheckpointIndexStruct)
			AND i = 0 //Only do this for the starting grid
				DRAW_CHECKPOINT_MARKER(i, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, FALSE)
			ENDIF
			
			//Draw trigger size indicators for the checkpoint
			IF IS_BIT_SET(sFMMCMenu.iFMMCMenuBitset2, ciFMMCmenuBS2_ToggleRaceCheckpointTriggerDisplay)
				IF !(sFMMCMenu.iSelectedEntity = i AND sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT)
				AND DOES_CHECKPOINT_HAVE_VALID_CHECKPOINT_INDEX(i, FALSE, sCheckpointStruct.sCheckpointIndexStruct)
				OR i = 0 // Do this for the starting grid
					DRAW_CHECKPOINT_TRIGGER_MARKER(i, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, FALSE)
				ENDIF
			ENDIF
			
			IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
			
				#IF IS_DEBUG_BUILD
					DRAW_DEBUG_TEXT_ABOVE_COORDS(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary, GET_STRING_FROM_INT(i), 5.0, 255)
				#ENDIF
				IF NOT DOES_BLIP_EXIST(sCheckpointStruct.biSecondary[i])
					CREATE_SECONDARY_CHECKPOINT_BLIP(i)
				ENDIF
				IF !(sFMMCMenu.iSelectedEntity = i AND sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
				AND NOT DOES_CHECKPOINT_HAVE_VALID_CHECKPOINT_INDEX(i, TRUE, sCheckpointStruct.sCheckpointIndexStruct)
				AND i = 0 //Only do this for the starting grid
					DRAW_CHECKPOINT_MARKER(i, g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary, TRUE)
				ENDIF
				
			ELSE
				IF DOES_BLIP_EXIST(sCheckpointStruct.biSecondary[i])
					DELETE_CHECKPOINT_SECONDARY_BLIP(i)
				ENDIF
			ENDIF
			
			BOOL bNewEntity = FALSE
			
			IF IS_ENTITY_IN_THE_CORONA_NEW(sFMMCmenu, sHCS, sCurrentVarsStruct, iLocalBitSet, CREATION_TYPE_CHECKPOINT, i, NULL, bPlaneCorona, HUD_COLOUR_RED, sFMMCdata, sFMMCendStage)
				bNewEntity = TRUE
				PRINTLN("[SEC CHECK3] entity grabbed")
			ELIF IS_ENTITY_IN_THE_CORONA_NEW(sFMMCmenu, sHCS, sCurrentVarsStruct, iLocalBitSet, CREATION_TYPE_SECONDARY_CHECKPOINT, i, NULL, bPlaneCorona, HUD_COLOUR_RED, sFMMCdata, sFMMCendStage)
			AND (i != 0 OR IS_SECONDARY_START_CHECKPOINT_ALLOWED())
				bNewEntity = TRUE
				IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
					sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
					PRINTLN("[ORANGE PROBS] - setting to secondary here 4")
					PRINTLN("[SEC CHECK3] setting entity creation to checkpoint 2")
				ENDIF
			ENDIF
		
			INT iLastCheckpoint
			IF sFMMCMenu.iSelectedEntity = -1
				iLastCheckpoint = g_FMMC_STRUCT.iNumberOfCheckPoints - 1
			ELSE
				iLastCheckpoint = sFMMCMenu.iSelectedEntity - 1
			ENDIF
			IF !bCanGrabSecondary
				IF ARE_SECONDARY_CHECKPOINTS_ALLOWED()
				AND (i > 0 OR (IS_SECONDARY_START_GRID_CREATION() AND FMMC_IS_ROCKSTAR_DEV()))
				AND (i < g_FMMC_STRUCT.iNumberOfCheckPoints-1 OR NOT IS_THIS_A_POINT_TO_POINT_RACE() OR (IS_SECONDARY_START_GRID_CREATION() AND FMMC_IS_ROCKSTAR_DEV()))
				AND NOT IS_THIS_A_WARPING_CHECKPOINT(iLastCheckpoint, FALSE)
				AND NOT IS_THIS_A_WARPING_CHECKPOINT(iLastCheckpoint, TRUE)
					IF IS_CHECK_POINT_IN_CORONA(sCurrentVarsStruct, i)
						bCanGrabSecondary = TRUE
					ENDIF
				ENDIF
			ENDIF
			
			IF bNewEntity
				IF IS_BIT_SET(iLocalBitSet, biPickupButtonPressed)
					PICK_UP_PLACED_ENTITY(sCurrentVarsStruct, sFMMCmenu, sFMMCmenu.iEntityCreation, i)
					IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
						PRINTLN("[SEC CHECK5] setting entity creation to checkpoint 2")
						sCurrentVarsStruct.fCreationHeading = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].fCheckPointRespawn
						sFMMCmenu.fCreationHeightIncrease = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPoint.z
						IF sFMMCMenu.iSelectedEntity = 0
							sCurrentVarsStruct.fCreationHeading = g_FMMC_STRUCT.fRaceStartHeading
						ENDIF
					ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
						CLEAR_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
						PRINTLN("[ORANGE PROBS] - IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY) = FALSE 1")
						sCurrentVarsStruct.fCreationHeading = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].fCheckPointRespawnSecondary
						sFMMCmenu.fCreationHeightIncrease = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPoint.z
					ENDIF
					CLEAR_BIT(iLocalBitSet, biPickupButtonPressed)
					RESET_ENTITY_CREATION_MENU_ASAP(sCurrentVarsStruct)
				ELIF IS_BIT_SET(iLocalBitSet, biDeleteButtonPressed)
					IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
						DELETE_SECONDARY_CHECKPOINT(i)
						PLAY_SOUND_FRONTEND(-1, "DELETE", GET_CREATOR_SPECIFIC_SOUND_SET())
						PRINTLN("[SEC CHECK3] deleted secondary checkpoint ", i)
					ELIF i != 0
						DELETE_A_CHECK_POINT(i)
						PLAY_SOUND_FRONTEND(-1, "DELETE", GET_CREATOR_SPECIFIC_SOUND_SET())
						PRINTLN("sCurrentVarsStruct.fCreationHeading = ", sCurrentVarsStruct.fCreationHeading)
					ELSE
						DELETE_STARTING_GRID()
						PLAY_SOUND_FRONTEND(-1, "DELETE", GET_CREATOR_SPECIFIC_SOUND_SET())
						PRINTLN("sCurrentVarsStruct.fCreationHeading = ", sCurrentVarsStruct.fCreationHeading)
					ENDIF
					sCurrentVarsStruct.creationStats.bMadeAChange = TRUE
					PRINTLN("[JJT] Made a change. Resetting bRaceTestPrimaryCompleted & bRaceTestSecondaryCompleted (22)")
					RESET_RACE_TEST(sFMMCmenu)
					CLEAR_BIT(iLocalBitSet, biDeleteButtonPressed)
					CHECK_FOR_POTENTIAL_INVALID_CHECKPOINTS()
					RESET_ENTITY_CREATION_MENU_ASAP(sCurrentVarsStruct)
				ELIF IS_BIT_SET(iLocalBitSet, biPlaceSecondaryCheckpointButtonPressed)
				AND ARE_STUNT_PROPS_AND_FEATURES_ALLOWED()
				AND (i != 0 OR FMMC_IS_ROCKSTAR_DEV())
					IF sFMMCmenu.iEntityCreation != CREATION_TYPE_SECONDARY_CHECKPOINT
						IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
						AND NOT CONTENT_IS_USING_ARENA()
							vSwitchVec = g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary
							fSwitchHeading = g_FMMC_STRUCT.sPlacedCheckpoint[i].fCheckPointRespawnSecondary
							ACTIVATE_CAMERA_SWITCH()
						ENDIF
						PRINTLN("[SEC CHECK3] - Bit set biPlaceSecondaryCheckpointButtonPressed")
						sFMMCMenu.iSelectedEntity = i
						
						SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_SECONDARY_CHECKPOINT)
						PRINTLN("[ORANGE PROBS] - setting to secondary here 3")
						CLEAR_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
						PRINTLN("[ORANGE PROBS] - IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY) = FALSE 2")
						IF g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].fCheckPointRespawnSecondary != 0.0
							sCurrentVarsStruct.fCreationHeading = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].fCheckPointRespawnSecondary
						ENDIF
						IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPoint)
							sFMMCmenu.fCreationHeightIncrease = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPoint.z
						ENDIF
						RESET_ENTITY_CREATION_MENU_ASAP(sCurrentVarsStruct)
						SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
					ENDIF
				ENDIF
			ENDIF
			
			CLEAR_BIT(iLocalBitSet, biPlaceSecondaryCheckpointButtonPressed)
			
		ELSE
			
			IF DOES_BLIP_EXIST(sCheckpointStruct.bi[i])
				DELETE_CHECKPOINT_SECONDARY_BLIP(i)
			ENDIF
			
		ENDIF
		
		#IF IS_DEBUG_BUILD
		IF FMMC_IS_ROCKSTAR_DEV()
			REPEAT FMMC_MAX_NUM_CHECKPOINT_RESPAWN j
				IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS)
					IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
						IF GET_SCREEN_COORD_FROM_WORLD_COORD(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary, fTempx, fTempx)
							DRAW_DEBUG_SPHERE(g_FMMC_STRUCT.sPlacedCheckpoint[i].sCheckpointRespawnSecondary.vRespawnPos[j], 0.5, 0, 0, 255, 150)
						ENDIF
					ENDIF
				ENDIF
				IF NOT IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
					IF GET_SCREEN_COORD_FROM_WORLD_COORD(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint, fTempx, fTempx)
						DRAW_DEBUG_SPHERE(g_FMMC_STRUCT.sPlacedCheckpoint[i].sCheckpointRespawn.vRespawnPos[j], 0.5, 0, 0, 255, 150)
					ENDIF
				ENDIF
			ENDREPEAT
		ENDIF
		#ENDIF
		
	ENDREPEAT
	
	
	IF iOldSwitchNum != sFMMCmenu.iSwitchCam
		REFRESH_MENU(sFMMCMenu)
	ENDIF
	
	DRAW_LINES_TO_CHECKPOINTS()
	
ENDPROC

PROC DELETE_ALL_INVALID_PROPS_FOR_OPEN_WHEEL()
	INT i,j,k
	INT iMaxPropSaved
	
	REPEAT g_FMMC_STRUCT.iNumberOfPropTemplates i
		iMaxPropSaved = GET_NUMBER_OF_PROPS_IN_SAVED_TEMPLATE(i) - 1
		FOR j = iMaxPropSaved TO 0 STEP -1
			IF IS_PROP_ON_OPEN_WHEEL_BLACKLIST(g_FMMC_STRUCT.sSavedPropTemplates[i].mn[j])
			OR IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT.sSavedPropTemplates[i].mn[j], PROP_LIBRARY_STUNT_AIR_TUBES)
			OR IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT.sSavedPropTemplates[i].mn[j], PROP_LIBRARY_STUNT_TUBE)
			OR IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT.sSavedPropTemplates[i].mn[j], PROP_LIBRARY_STUNT_NEON_TUBE)
			OR IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT.sSavedPropTemplates[i].mn[j], PROP_LIBRARY_STUNT_RAMPS)
			OR IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT.sSavedPropTemplates[i].mn[j], PROP_LIBRARY_STUNT_SETPIECES)
				CLEAR_PROP_TEMPLATE_MODEL(g_FMMC_STRUCT.sSavedPropTemplates[i],j)
				FOR k = j TO iMaxPropSaved
					IF k < iMaxPropSaved
						MOVE_PROP_TEMPLATE_MODEL(g_FMMC_STRUCT.sSavedPropTemplates[i],k+1,k)
					ENDIF
				ENDFOR
			ENDIF
		ENDFOR
	ENDREPEAT
	
	FOR i = g_FMMC_STRUCT_ENTITIES.iNumberOfProps-1 TO 0 STEP -1
		IF IS_PROP_ON_OPEN_WHEEL_BLACKLIST(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn)
		OR IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn, PROP_LIBRARY_STUNT_AIR_TUBES)
		OR IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn, PROP_LIBRARY_STUNT_TUBE)
		OR IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn, PROP_LIBRARY_STUNT_NEON_TUBE)
		OR IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn, PROP_LIBRARY_STUNT_RAMPS)
		OR IS_PROP_MODEL_INSIDE_LIBRARY(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn, PROP_LIBRARY_STUNT_SETPIECES)
			REMOVE_MODEL_FROM_CREATOR_BUDGET(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn)
			DELETE_LAST_PROP_PLACED(sPropStruct, i, sFMMCmenu.iEntityCreation)
		ENDIF
	ENDFOR
	BOOL bRemovedCheckpoint
	FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints - 1
		FLOAT fTempHeight = 0
		VECTOR vProbe = g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPoint + <<0.0, 0.0, 0.5>>
		IF GET_GROUND_Z_FOR_3D_COORD(vProbe, fTempHeight)
			IF vProbe.Z - fTempHeight > 1.0
				DELETE_A_CHECK_POINT(i)
				bRemovedCheckpoint = TRUE
			ENDIF
		ENDIF
		
		vProbe = g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary + <<0.0, 0.0, 0.5>>
		IF GET_GROUND_Z_FOR_3D_COORD(vProbe, fTempHeight)
			IF vProbe.Z - fTempHeight > 1.0
				DELETE_SECONDARY_CHECKPOINT(i)
				bRemovedCheckpoint = TRUE
			ENDIF
		ENDIF
		
		IF bRemovedCheckpoint
			bRemovedCheckpoint = FALSE
			i = -1
		ENDIF
		
	ENDFOR
	
	FMMC_REMOVE_ALL_STUNT_JUMPS()
ENDPROC

PROC MAINTAIN_SWITCHED_RACE_REQUIREMENTS()
	
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteWaterCheckpoints)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: DELETE_WATER_CHECKPOINTS")
		DELETE_WATER_CHECKPOINTS()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteWaterCheckpoints)
	ENDIF
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteUnderwaterCheckpoints)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: DELETE_UNDERWATER_CHECKPOINTS")
		DELETE_UNDERWATER_CHECKPOINTS()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteUnderwaterCheckpoints)
	ENDIF
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteAirCheckpoints)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: DELETE_AIR_CHECKPOINTS")
		DELETE_AIR_CHECKPOINTS()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteAirCheckpoints)
	ENDIF
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciResetFunctionalityCheckpoints)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: RESET_FUNCTIONALITY_CHECKPOINTS")
		RESET_FUNCTIONALITY_CHECKPOINTS()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciResetFunctionalityCheckpoints)	
	ENDIF
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteStuntProps)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: DELETE_ALL_STUNT_PROPS")
		DELETE_ALL_STUNT_PROPS()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteStuntProps)		
	ENDIF
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciClearTransformData)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: REMOVE_ALL_TRANSFORM_MODELS")
		REMOVE_ALL_TRANSFORM_MODELS()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciClearTransformData)
	ENDIF
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteTargetProps)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: DELETE_ALL_TARGET_PROPS")
		DELETE_ALL_TARGET_PROPS()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteTargetProps)
	ENDIF	
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciResetSeatSwapCheckpoints)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: DELETE_ALL_TARGET_PROPS")
		RESET_SEAT_SWAP_CHECKPOINTS()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciResetSeatSwapCheckpoints)
	ENDIF
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteOpenWheelFeatures)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: DELETE_ALL_OPEN_WHEEL_FEATURES")
		DELETE_ALL_OPEN_WHEEL_FEATURES()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteOpenWheelFeatures)
	ENDIF
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteInvalidOpenWheelProps)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: DELETE_ALL_INVALID_PROPS_FOR_OPEN_WHEEL")
		DELETE_ALL_INVALID_PROPS_FOR_OPEN_WHEEL()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeleteInvalidOpenWheelProps)
	ENDIF
	IF IS_BIT_SET(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeletePublicZones)
		PRINTLN("MAINTAIN_SWITCHED_RACE_REQUIREMENTS Calling: DELETE_ALL_PUBLIC_PLACED_ZONES")
		DELETE_ALL_PUBLIC_PLACED_ZONES()
		CLEAR_BIT(sCurrentVarsStruct.iRaceSwitchManagementBitset, ciDeletePublicZones)
	ENDIF
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////           	 HIDDEN PROPS		  	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////



PROC HIDE_PROPS()
	LEGACY_INITIALISE_WORLD_PROPS()
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////            STUNT JUMP PLACEMENT  	        //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
///    
FUNC VECTOR SJ_START(VECTOR vCentre, BOOL bMax = FALSE)
	VECTOR vReturn = <<-10, -10, -6>>
	IF bMax
		vReturn = <<10, 10, 6>>
	ENDIF
	vReturn = vCentre + vReturn
	RETURN vReturn
ENDFUNC

FUNC VECTOR SJ_END(VECTOR vCentre, BOOL bMax = FALSE)
	VECTOR vReturn = <<-7, -7, -3>>
	IF bMax
		vReturn = <<7, 7, 3>>
	ENDIF
	vReturn = vCentre + vReturn
	RETURN vReturn
ENDFUNC

PROC PLACE_STUNTJUMPS()
	INT i 
	
	ENABLE_STUNT_JUMP_SET(ciUGC_PLAYER_SJS_GROUP)
	
	FOR i = 0 TO (g_FMMC_STRUCT.iNumberOfSj -1)
		
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sStuntJumps[i].vStartPos)
			IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sStuntJumps[i].vEndPos)
				IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sStuntJumps[i].vCameraPos)
					IF NOT IS_BIT_SET(sCurrentVarsStruct.iStuntJumpBitSet, i)
						sCurrentVarsStruct.sjsID[i] = ADD_STUNT_JUMP(SJ_START(g_FMMC_STRUCT.sStuntJumps[i].vStartPos), 
														SJ_START(g_FMMC_STRUCT.sStuntJumps[i].vStartPos, TRUE),
														SJ_END	(g_FMMC_STRUCT.sStuntJumps[i].vEndPos),
														SJ_END	(g_FMMC_STRUCT.sStuntJumps[i].vEndPos, TRUE), 
														g_FMMC_STRUCT.sStuntJumps[i].vCameraPos, 
														0, 
														ciUGC_PLAYER_SJS_GROUP)	
						SET_BIT(sCurrentVarsStruct.iStuntJumpBitSet, i)
						PRINTSTRING("Adding stunt jumps - ")PRINTINT(i)PRINTSTRING(" at vector - ")PRINTVECTOR(g_FMMC_STRUCT.sStuntJumps[i].vStartPos)PRINTNL()					
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDFOR
ENDPROC

FUNC BOOL IS_STARTING_CHECKPOINT_ON_FOOT_TRANSFORM()
	IF IS_TRANSFORM_RACE()
	AND g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointTransformIndex > -1
	AND IS_ON_FOOT_TRANSFORM_MODEL(g_FMMC_STRUCT.mnTransformModel[g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointTransformIndex])
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

//PURPOSE: Clears all data for the current node. Nodes placed ahead of this node will stay exactly where they are
PROC CLEAR_PATH_NODE(INT iNodeIndex)
	RECORDING_PATH_NODE rpBlank
	sRaceCreatorRecordingInfo.rpAllNodes[iNodeIndex] = rpBlank
ENDPROC

//PURPOSE: Moves all nodes ahead of this one back by one and clears this node if it is the end of the line
PROC REMOVE_PATH_NODE(INT iNodeIndex)
	
	//Move all nodes ahead down by one
	INT i
	FOR i = iNodeIndex TO (iCurNumberOfRecordingNodes - 1)
		IF i = iCurNumberOfRecordingNodes - 1
			CLEAR_PATH_NODE(i)
			CLEAR_BIT(sRaceCreatorRecordingInfo.iPathCutoffsBS[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
		ELSE
			sRaceCreatorRecordingInfo.rpAllNodes[i] = sRaceCreatorRecordingInfo.rpAllNodes[i + 1]
			PRINTLN("CLEAR_PATH_NODE - Setting node ", i, " to be node ", i + 1)
			
			IF IS_BIT_SET(sRaceCreatorRecordingInfo.iPathCutoffsBS[GET_LONG_BITSET_INDEX(i + 1)], GET_LONG_BITSET_BIT(i + 1))
				SET_BIT(sRaceCreatorRecordingInfo.iPathCutoffsBS[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
			ELSE
				CLEAR_BIT(sRaceCreatorRecordingInfo.iPathCutoffsBS[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
			ENDIF
		ENDIF
	ENDFOR
	
	IF iCurNumberOfRecordingNodes > 0
		iCurNumberOfRecordingNodes--
	ENDIF
	PRINTLN("CLEAR_PATH_NODE - Clearing node ", iNodeIndex, " || Clearing the relevant bit within PathCutoffBS[", GET_LONG_BITSET_INDEX(iNodeIndex), "]")
ENDPROC

#IF FEATURE_GEN9_EXCLUSIVE
PROC SET_VEHICLE_AS_HSW_VEHICLE(VEHICLE_INDEX viVeh)
	IF NOT IS_THIS_A_HSW_RACE()
		PRINTLN("SET_VEHICLE_AS_HSW_VEHICLE - Not an HSW Race")
		EXIT
	ENDIF
	
	SET_UP_VEHICLE_AS_HSW_VEHICLE(viVeh)
	
ENDPROC
#ENDIF

FUNC BOOL MAKE_PLAYER_CAR()
	CLEAR_BIT(sFMMCdata.iBitSet, bOverrideCar)
	
	VECTOR vWarpCoords
	FLOAT fWarpHeading
	
	IF IS_STARTING_CHECKPOINT_ON_FOOT_TRANSFORM()
		
		PRINTLN("MAKE_PLAYER_CAR - Starting with on-foot transform!")
		
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
			
			PRINTLN("MAKE_PLAYER_CAR - vWarpCoords = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint")
			vWarpCoords = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
			fWarpHeading = g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointRespawn
			
		ELIF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT_ENTITIES.sPlacedPed[0].vPos)
			
			PRINTLN("MAKE_PLAYER_CAR - vWarpCoords = g_FMMC_STRUCT_ENTITIES.sPlacedPed[0].vPos")
			vWarpCoords = g_FMMC_STRUCT_ENTITIES.sPlacedPed[0].vPos
			fWarpHeading = g_FMMC_STRUCT_ENTITIES.sPlacedPed[0].fHead
		
		ENDIF
		
		IF IS_VECTOR_ZERO(vWarpCoords)
			PRINTLN("MAKE_PLAYER_CAR - vWarpCoords = vCoronaTemp")
			vWarpCoords = vCoronaTemp
		ENDIF
		
		IF NOT IS_PED_INJURED(PLAYER_PED_ID())
			
			FREEZE_ENTITY_POSITION(PLAYER_PED_ID(),FALSE)
			SET_ENTITY_COORDS(PLAYER_PED_ID(), vWarpCoords)
			SET_ENTITY_HEADING(PLAYER_PED_ID(), fWarpHeading)
			GIVE_WEAPON_TO_PED(PLAYER_PED_ID(), GADGETTYPE_PARACHUTE, 1, FALSE, FALSE) 
            SET_CURRENT_PED_WEAPON(PLAYER_PED_ID(), WEAPONTYPE_UNARMED)
			//SET_CURRENT_PED_WEAPON(PLAYER_PED_ID(), GADGETTYPE_PARACHUTE)
			SET_ENTITY_VISIBLE(PLAYER_PED_ID(), TRUE)
			SET_GAMEPLAY_CAM_RELATIVE_HEADING()
			RETURN TRUE
			
		ENDIF
		
	ELSE
		IF IS_BIT_SET(sFMMCdata.iBitSet, bMakeCar)
			PRINTLN("MAKE_PLAYER_CAR()!!")
			
			mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
			PRINTLN(" - 19 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
			IF IS_BOAT_RACE_CREATOR()
			AND mnRaceCar = NINEF
				PRINTLN("MAKE_PLAYER_CAR - [LH][RACES] Replacing the NINEF with a JETMAX for test as this is a boat race.")
				mnRaceCar = JETMAX
				SET_BIT(sFMMCdata.iBitSet, bOverrideCar)
			ENDIF
			
			IF IS_TRANSFORM_RACE()
				IF g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointTransformIndex > -1
					PRINTLN("MAKE_PLAYER_CAR - [LH][RACES] Using Transform Model on Checkpoint 0 to start")
					mnRaceCar = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(0, FALSE)
					PRINTLN(" - 18 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
					SET_BIT(sFMMCdata.iBitSet, bOverrideCar)
				ENDIF
				
				IF sFMMCmenu.iCurrentCheckpointTransform >= 0
					IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
					OR sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
						PRINTLN("MAKE_PLAYER_CAR - [TMS][RACES] Using Transform Model from Checkpoint we're currently placing to start")
						mnRaceCar = GET_TRANSFORM_MODEL_FROM_INDEX(sFMMCmenu.iCurrentCheckpointTransform)
						PRINTLN(" - 17 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
						SET_BIT(sFMMCdata.iBitSet, bOverrideCar)
					ENDIF
				ENDIF
				
				IF DOES_ENTITY_EXIST(checkpointVehicles[0])
					PRINTLN("MAKE_PLAYER_CAR - [TMS][RACES] Using Transform Model from checkpointVehicles[0]")
					mnRaceCar = GET_ENTITY_MODEL(checkpointVehicles[0])
					PRINTLN(" - 16 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
					SET_BIT(sFMMCdata.iBitSet, bOverrideCar)
				ENDIF

				IF mnLastTransform != DUMMY_MODEL_FOR_SCRIPT
					mnRaceCar = mnLastTransform
					SET_BIT(sFMMCdata.iBitSet, bOverrideCar)
					PRINTLN(" - 24 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
				ENDIF
			ENDIF
			
			IF NOT IS_MODEL_VALID(mnRaceCar)
				PRINTLN("MAKE_PLAYER_CAR - mnRaceCar isn't valid, so we're just setting it to NINEF")				
				mnRaceCar = NINEF
				PRINTLN(" - 25 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
				SET_BIT(sFMMCdata.iBitSet, bOverrideCar)
			ENDIF
			
			REQUEST_MODEL(mnRaceCar)
			IF HAS_MODEL_LOADED(mnRaceCar)
				IF NOT IS_PED_INJURED(PLAYER_PED_ID())
					IF DOES_ENTITY_EXIST(viPlayerCar)
						IF IS_PED_IN_VEHICLE(PLAYER_PED_ID(), viPlayerCar)
							SET_ENTITY_COORDS(PLAYER_PED_ID(), GET_ENTITY_COORDS(viPlayerCar, FALSE))
							FREEZE_ENTITY_POSITION(PLAYER_PED_ID(), TRUE)
						ENDIF
						DELETE_VEHICLE(viPlayerCar)
					ENDIF
					
					VECTOR vTemp
					FLOAT fTemp
					
					IF IS_PED_UNINJURED(PLAYER_PED_ID())
						fTemp = GET_ENTITY_HEADING(PLAYER_PED_ID())
					ENDIF
					
					IF IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
						
						IF iRespawnState != RESPAWN_NEW_VEHICLE
							PRINTLN("MAKE_PLAYER_CAR - Not Respawning, Go to the start.")
							vTemp = g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[0].vPos
							
							IF IS_VECTOR_ZERO(vTemp)
								PRINTLN("MAKE_PLAYER_CAR - Backup! vPos is origin for some reason so spawning at checkpoint 0 instead")
								vTemp = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
							ENDIF
						ELSE
							PRINTLN("MAKE_PLAYER_CAR - Create during respawn. iCurrentCheckPoint = ", iCurrentCheckPoint)
							IF iCurrentCheckPoint > 0
								vTemp = g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint - 1].vCheckPoint
							ELSE
								vTemp = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
							ENDIF
							
							IF NOT IS_THIS_MODEL_A_SUB(mnRaceCar)
								FLOAT fWaterHeight = 0.0
								FLOAT fHeightBuffer = 2.0
								
								IF GET_WATER_HEIGHT(vTemp, fWaterHeight)
									IF fWaterHeight > vTemp.z - fHeightBuffer
										vTemp.z = fWaterHeight + fHeightBuffer
										PRINTLN("MAKE_PLAYER_CAR - Putting vehicle up above wave height due to the spawn point being too close to waves. vTemp is now ", vTemp)
									ENDIF
								ENDIF
							ELSE
								PRINTLN("MAKE_PLAYER_CAR - Not worrying about water height because mnRaceCar is a sub")
							ENDIF
						ENDIF
					ELSE
						vTemp = vCoronaTemp
					ENDIF
					
					PRINTLN("MAKE_PLAYER_CAR - About to create vehicle at position: ", vTemp, " and heading ", fTemp, ", with model ", mnRaceCar)
					viPlayerCar = CREATE_VEHICLE(mnRaceCar, vTemp, fTemp, FALSE, FALSE)
					PRINTLN("[RACE CREATOR] Creating viPlayerCar")
					IF DOES_ENTITY_EXIST(viPlayerCar)
					AND IS_VEHICLE_DRIVEABLE(viPlayerCar)
						PRINTLN("VEHICLE IS CREATED!")
						SET_ENTITY_COORDS(PLAYER_PED_ID(), vTemp)
						FREEZE_ENTITY_POSITION(PLAYER_PED_ID(),FALSE)
						
						IF sFMMCMenu.iRadioState = 1
							PRINTLN("[JJT][RADIO] respawning, turning music to ", iTestModeRadioStation, ". ", GET_RADIO_STATION_NAME(iTestModeRadioStation))
							
							SET_RADIO_TO_STATION_NAME(GET_RADIO_STATION_NAME(iTestModeRadioStation))
							IF IS_VEHICLE_DRIVEABLE(viPlayerCar)
								SET_VEHICLE_RADIO_ENABLED(viPlayerCar, iTestModeRadioStation != 255)	
							ENDIF
						ENDIF
						//SET_VEHICLE_COLOURS(viPlayerCar, 109, 109)
						CLEAR_PED_TASKS_IMMEDIATELY(PLAYER_PED_ID())
						SET_PED_RESET_FLAG(PLAYER_PED_ID(), PRF_SuppressInAirEvent, TRUE)
						SET_PED_INTO_VEHICLE(PLAYER_PED_ID(), viPlayerCar)
						
						IF DECOR_IS_REGISTERED_AS_TYPE("Not_Allow_As_Saved_Veh",DECOR_TYPE_INT)
							DECOR_SET_INT(viPlayerCar,"Not_Allow_As_Saved_Veh",1)
						ENDIF
						
						IF CONTENT_IS_USING_ARENA()
							APPLY_ARENA_SETTINGS_TO_PLAYER_VEH(viPlayerCar)
						ENDIF
						
						#IF FEATURE_GEN9_EXCLUSIVE
						SET_VEHICLE_AS_HSW_VEHICLE(viPlayerCar)
						#ENDIF
						
						IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentyThree, ciOptionsBS23_DisableAIVehicleSwerve)
							SET_VEHICLE_CAUSES_SWERVING(viPlayerCar, FALSE)
							PRINTLN("Setting SET_VEHICLE_CAUSES_SWERVING to false on player's vehicle")
						ENDIF
						
						IF IS_OPEN_WHEEL_RACE()
						AND NOT IS_VEHICLE_FUCKED_MP(viPlayerCar)
							SET_UP_OPEN_WHEEL_TIRES(viPlayerCar)
						ENDIF
						
						IF IS_THIS_MODEL_A_PLANE(GET_ENTITY_MODEL(viPlayerCar))
							IF iCurrentCheckPoint > 0
								PRINTLN("MAKE_PLAYER_CAR - Giving rolling start!")
								SET_VEHICLE_FORWARD_SPEED(viPlayerCar, 25.0)
								SET_VEHICLE_ENGINE_ON(viPlayerCar, TRUE, TRUE)
								SET_HELI_BLADES_FULL_SPEED(viPlayerCar)
							ENDIF
						ENDIF
						
						
					
						IF NOT IS_VEHICLE_FUCKED(viPlayerCar)
							PRINTLN("NOT IS_VEHICLE_FUCKED(viPlayerCar)")
							SET_VEHICLE_ENGINE_ON(viPlayerCar, TRUE, TRUE)
							IF g_FMMC_STRUCT.iRaceMode != ciRACE_SUB_TYPE_GTA
								SET_VEHICLE_DOORS_LOCKED(viPlayerCar, VEHICLELOCK_LOCKED)
							ENDIF
							
							INT iPrevCheckPoint
							iPrevCheckPoint = iCurrentCheckpoint - 1
							IF iPrevCheckPoint < 0 
								iPrevCheckPoint = iMaxCheckpoints - 1
							ENDIF
							
							IF IS_FAKE_MULTIPLAYER_MODE_SET()
							AND NOT IS_OPEN_WHEEL_RACE()
								PRINTLN("MAKE_PLAYER_CAR() VEHICLE CREATED WITH ADDITIONAL PROOFS!")
								SET_ENTITY_PROOFS(viPlayerCar, TRUE, TRUE, TRUE, TRUE, TRUE)
							ELSE
								PRINTLN("MAKE_PLAYER_CAR() VEHICLE MADE WITH STANDARD PROOFS")
								SET_ENTITY_PROOFS(viPlayerCar, TRUE, TRUE, TRUE, FALSE, TRUE)
							ENDIF
							SET_VEHICLE_FIXED(viPlayerCar)
							SET_VEHICLE_IS_STOLEN(viPlayerCar,FALSE)
							
							IF IS_THIS_MODEL_A_BIKE(mnRaceCar)
								SET_BIKE_EASY_TO_LAND(viPlayerCar, TRUE)
							ENDIF
							IF mnRaceCar = RUINER2
								SET_VEHICLE_WEAPON_CAN_TARGET_OBJECTS(viPlayerCar, TRUE)
								PRINTLN("[MAKE_PLAYER_CAR] SET_VEHICLE_WEAPON_CAN_TARGET_OBJECTS = TRUE")
								
								IF IS_ENTITY_IN_AIR(viPlayerCar)
									IF GET_VEHICLE_HAS_PARACHUTE(viPlayerCar)
										IF GET_VEHICLE_CAN_DEPLOY_PARACHUTE(viPlayerCar)
											VEHICLE_START_PARACHUTING(viPlayerCar)
										ENDIF
									ENDIF
								ENDIF
							ENDIF
							IF mnRaceCar = STROMBERG
							OR mnRaceCar = TOREADOR
								SET_TRANSFORM_TO_SUBMARINE_USES_ALTERNATE_INPUT(viPlayerCar, TRUE)
							ENDIF
							IF mnRaceCar = BLAZER5
								IF GET_HAS_RETRACTABLE_WHEELS(viPlayerCar)
									IF IS_CHECKPOINT_WATER(0, FALSE) // IS_ENTITY_IN_WATER(viPlayerCar)
										SET_WHEELS_RETRACTED_INSTANTLY(viPlayerCar)
										PRINTLN("[MAKE_PLAYER_CAR] SET_WHEELS_RETRACTED_INSTANTLY")
									ELSE
										SET_WHEELS_EXTENDED_INSTANTLY(viPlayerCar)
										g_SpawnData.bExtendVehicleWheelsInstantly = TRUE
										PRINTLN("[MAKE_PLAYER_CAR] SET_WHEELS_EXTENDED_INSTANTLY")
									ENDIF
								ENDIF
							ENDIF
							IF mnRaceCar = SUBMERSIBLE
							OR mnRaceCar = SUBMERSIBLE2
								IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetSixteen, ciRACE_TUNED_SUBMERSIBLE)
									IF DOES_ENTITY_EXIST(viPlayerCar)
										PRINTLN("[MAKE_PLAYER_CAR] - Upping Sub Speed")
										INCREASE_SUBMERSIBLE_SPEED(viPlayerCar)
									ENDIF
								ENDIF
							ENDIF
							IF DOES_VEHICLE_NEED_LIVERY_IN_TEST(mnRaceCar)
								IF GET_NUM_MOD_KITS(viPlayerCar) > 0
									SET_VEHICLE_MOD_KIT(viPlayerCar, 0)
									PRINTLN("[Vehicle Mod/Livery] Applying Mod Kit.")
								ENDIF
								
								IF GET_NUM_VEHICLE_MODS(viPlayerCar, MOD_LIVERY) > 0
									SET_VEHICLE_MOD(viPlayerCar, MOD_LIVERY, 0, FALSE)
									PRINTLN("[Vehicle Mod/Livery] Liveries applied, via mods.")
								ELSE
									IF GET_VEHICLE_LIVERY_COUNT(viPlayerCar) > 0
										SET_VEHICLE_LIVERY(viPlayerCar, 0)
										PRINTLN("[Vehicle Mod/Livery] Liveries applied, default.")
									ELIF GET_VEHICLE_LIVERY2_COUNT(viPlayerCar) > 0
										SET_VEHICLE_LIVERY2(viPlayerCar, 0)
										PRINTLN("[Vehicle Mod/Livery] Liveries 2 applied, default")
									ELSE
										PRINTLN("[Vehicle Mod/Livery] No Liveries for this vehicle")
									ENDIF
								ENDIF
							ENDIF
							
							IF mnRaceCar = RCBANDITO
								IF GET_VEHICLE_MOD_KIT(viPlayerCar) != 0
									SET_VEHICLE_MOD_KIT(viPlayerCar, 0)
									PRINTLN("MAKE_PLAYER_CAR - Giving rc bandito jump mod kit")
								ENDIF

								SET_VEHICLE_MOD(viPlayerCar, MOD_ENGINEBAY3, 2)
								PRINTLN("MAKE_PLAYER_CAR - Giving rc bandito jump mod")
							ENDIF
						ENDIF
					ELSE
						PRINTLN("VEHICLE IS STILL BEING CREATED!")
						RETURN FALSE
					ENDIF
					SET_MODEL_AS_NO_LONGER_NEEDED(mnRaceCar)
					CLEAR_BIT(sFMMCdata.iBitSet, bMakeCar)
					PRINTLN("MAKE_PLAYER_CAR() returns TRUE")
					RETURN TRUE
				ENDIF
			ENDIF
		ENDIF
		
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

/// PURPOSE:
///  This is the inital release of the AI cars, tasks them to go to first checkpoint.   
PROC RELEASE_RACERS_FROM_GRID()
	
	IF IS_AIR_RACE_CREATOR()
		IF IS_PED_UNINJURED(PLAYER_PED_ID())
			FREEZE_ENTITY_POSITION(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), FALSE)
			IF IS_PED_IN_ANY_PLANE(PLAYER_PED_ID())
				SET_VEHICLE_FORWARD_SPEED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()),AIR_CHECKPOINT_SPEED)
				CONTROL_LANDING_GEAR(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), LGC_RETRACT_INSTANT)
			ELSE
				SET_HELI_BLADES_FULL_SPEED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
				ACTIVATE_PHYSICS(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
			ENDIF
		ENDIF
	ENDIF
	
	//Need to set this so checkpoint 0 is active. 
	iCurrentCheckPoint = 1 // *674498
	
ENDPROC

PROC REMOVE_TEMP_ENTITES_IF_NOT_NEEDED(INT iCurrentState)
	
	MODEL_NAMES oldModel
	IF iCurrentState !=CREATION_TYPE_WEAPONS
		IF DOES_ENTITY_EXIST(sWepStruct.viCoronaWep)
			PRINTLN("REMOVE_TEMP_ENTITES_IF_NOT_NEEDED - Called on weapon")
			oldModel = GET_ENTITY_MODEL(sWepStruct.viCoronaWep)
			DELETE_OBJECT(sWepStruct.viCoronaWep)					
			SET_MODEL_AS_NO_LONGER_NEEDED(oldModel)
		ENDIF
	ENDIF
	IF iCurrentState != CREATION_TYPE_PROPS
		IF DOES_ENTITY_EXIST(sPropStruct.viCoronaObj)
			PRINTLN("REMOVE_TEMP_ENTITES_IF_NOT_NEEDED - Called on prop")
			oldModel = GET_ENTITY_MODEL(sPropStruct.viCoronaObj)
			DELETE_OBJECT(sPropStruct.viCoronaObj)			
			SET_MODEL_AS_NO_LONGER_NEEDED(oldModel)
		ENDIF
		DELETE_CURRENT_PROP_TEMPLATE_OBJECTS(sPropStruct)
	ENDIF
	IF iCurrentState != CREATION_TYPE_DYNOPROPS
		IF DOES_ENTITY_EXIST(sDynoPropStruct.viCoronaObj)
			PRINTLN("REMOVE_TEMP_ENTITES_IF_NOT_NEEDED - Called on dynoprop")
			oldModel = GET_ENTITY_MODEL(sDynoPropStruct.viCoronaObj)
			DELETE_OBJECT(sDynoPropStruct.viCoronaObj)
			SET_MODEL_AS_NO_LONGER_NEEDED(oldModel)
			
			// [ChildDyno]
			IF GET_MODEL_NAME_OF_CHILD_PROP_FOR_DYNO(oldModel) != DUMMY_MODEL_FOR_SCRIPT
				IF DOES_ENTITY_EXIST(sDynoPropStruct.oiChildTemp)
					DELETE_OBJECT(sDynoPropStruct.oiChildTemp)
				ENDIF
				SET_MODEL_AS_NO_LONGER_NEEDED(oldModel)
			ENDIF
		ENDIF
	ENDIF
	IF iCurrentState != CREATION_TYPE_UNIT
		IF DOES_ENTITY_EXIST(sUnitStruct.oiBaseObject)
			DELETE_CORONA_UNIT_ENTITIES(sUnitStruct)
		ENDIF
	ENDIF
	IF iCurrentState != CREATION_TYPE_CHECKPOINT
	AND g_FMMC_STRUCT.iNumberOfCheckPoints = 0
		CLEAR_BIT(iLocalBitSet,bMakeNewGridNeeded)
	ENDIF
ENDPROC

PROC CANCEL_ENTITY_CREATION(INT iTypePassed)	
	
	IF sFMMCMenu.bStuntAlarmPreview
		sFMMCMenu.bStuntAlarmPreview = FALSE
		DEAL_WITH_CHANGING_STUNT_ALARM_PREVIEW(sFMMCmenu)
	ENDIF
	
	INT i
	
	IF sFMMCMenu.iSelectedEntity = -1
		
		IF sCurrentVarsStruct.mnThingToPlaceForBudget != DUMMY_MODEL_FOR_SCRIPT
			REMOVE_MODEL_FROM_CREATOR_BUDGET(sCurrentVarsStruct.mnThingToPlaceForBudget)
			sCurrentVarsStruct.mnThingToPlaceForBudget = DUMMY_MODEL_FOR_SCRIPT
		ENDIF
		
		IF g_FMMC_STRUCT_ENTITIES.iNumberOfWeapons  < FMMC_MAX_WEAPONS
			g_FMMC_STRUCT_ENTITIES.sPlacedWeapon[g_FMMC_STRUCT_ENTITIES.iNumberOfWeapons].vPos 	= <<0.0,0.0,0.0>>
		ENDIF
		
		IF iTypePassed = CREATION_TYPE_WEAPONS
			FLOAT fSize
			FOR i = 0 TO (g_FMMC_STRUCT_ENTITIES.iNumberOfWeapons - 1)
				IF IS_SPECIAL_WEAPON_BLIP(g_FMMC_STRUCT_ENTITIES.sPlacedWeapon[i].pt)
					fSize = 1
				ELSE
					fSize = 1
				ENDIF
				CREATE_FMMC_BLIP(sWepStruct.biWeaponBlip[i], GET_ENTITY_COORDS(sWepStruct.oiWeapon[i]), HUD_COLOUR_GREEN, "", fSize)
				SET_BLIP_SPRITE(sWepStruct.biWeaponBlip[i] , GET_CORRECT_BLIP_SPRITE_FMMC(g_FMMC_STRUCT_ENTITIES.sPlacedWeapon[i].pt,g_FMMC_STRUCT_ENTITIES.sPlacedWeapon[i].iSubType))
			ENDFOR
			UNLOAD_ALL_FMMC_WEAPON_ASSETS(FALSE, sWepStruct)
			
		ELIF iTypePassed = CREATION_TYPE_PROPS
			FOR i = 0 TO (g_FMMC_STRUCT_ENTITIES.iNumberOfProps - 1)
				IF DOES_ENTITY_EXIST(sPropStruct.oiObject[i])
					CREATE_FMMC_BLIP(sPropStruct.biObject[i], GET_ENTITY_COORDS(sPropStruct.oiObject[i]), HUD_COLOUR_PURPLE, "FMMC_B_5", 1)
				ENDIF
			ENDFOR
			
			IF NOT sFMMCMenu.bPropSnapped
				UNLOAD_ALL_PROP_MODELS(sFMMCmenu)
			ELSE
				PRINTLN("[JJT] sFMMCMenu.bPropSnapped is true, not calling UNLOAD_ALL_PROP_MODELS")
			ENDIF
			
		ELIF iTypePassed = CREATION_TYPE_DYNOPROPS
			FOR i = 0 TO (g_FMMC_STRUCT_ENTITIES.iNumberOfDynoProps - 1)
				CREATE_FMMC_BLIP(sDynoPropStruct.biObject[i], GET_ENTITY_COORDS(sDynoPropStruct.oiObject[i]), HUD_COLOUR_NET_PLAYER2, "FMMC_B_13", 1)
			ENDFOR
			UNLOAD_ALL_PROP_MODELS(sFMMCmenu)
			
		ELIF iTypePassed	=  CREATION_TYPE_TRIGGER
			IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartPos)
				BLIP_SPRITE blip = GET_TRIGGER_RADAR_BLIP()
				IF blip != RADAR_TRACE_INVALID
					SET_BLIP_SPRITE(sStartEndBlips.biStart, blip)
					SET_BLIP_NAME_FROM_TEXT_FILE(sStartEndBlips.biStart, "FMMC_B_4")
				ENDIF
			ENDIF
		ELIF iTypePassed = CREATION_TYPE_UNIT
			FOR i = 0 TO (g_FMMC_STRUCT_ENTITIES.iNumberOfUnitsPlaced - 1)
				CREATE_FMMC_BLIP(sUnitStruct.sEntities[i].biBlip, g_FMMC_STRUCT_ENTITIES.sPlacedUnits[i].vPos, HUD_COLOUR_ORANGE, "FMMC_BLP_UNT", 1)
			ENDFOR
			UNLOAD_ALL_UNIT_MODELS(sFMMCmenu)
			
		ELIF iTypePassed =  CREATION_TYPE_CHECKPOINT
		OR iTypePassed	=  CREATION_TYPE_SECONDARY_CHECKPOINT
			SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_NONE)
			IF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN)
				CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN_SECONDARY)
				SET_OVERRIDE_POSITION_COORDS(sFMMCmenu, <<0,0,0>>)
				IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
					DELETE_STARTING_GRID_VEHICLES()
				ENDIF
				DELETE_CHECKPOINT_RESPAWN_VEHICLES()
			ENDIF
		ENDIF
		
		IF DOES_BLIP_EXIST(bCameraTriggerBlip)
			REMOVE_BLIP(bCameraTriggerBlip)
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE
		AND sFMMCMenu.bPropSnapped
			PRINTLN("[JJT] Exited from prop menu, resetting prop snapping")
			
			CLEAR_SNAP_DATA(sPropStruct, sFMMCmenu)
			sFMMCMenu.vPropSnapLockArea = <<0,0,0>>
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_ZONES_BASE
		OR sFMMCmenu.sActiveMenu = eFmmc_PUBLIC_ZONES
			sFMMCmenu.sMenuZone.vPos[0] = <<0,0,0>>
		ENDIF
		
		IF sFMMCmenu.sActiveMenu != eFMMC_GENERIC_OVERRIDE_POSITION
		AND sFMMCmenu.sActiveMenu != eFmmc_GENERIC_OVERRIDE_ROTATION
		AND sFMMCmenu.sActiveMenu != eFmmc_PROP_ADVANCED_OPTIONS
		AND sFMMCmenu.sActiveMenu != eFmmc_SNAPPING_OPTIONS
		AND sFMMCmenu.sActiveMenu != eFMMC_OFFSET_POSITION
		AND sFMMCmenu.sActiveMenu != eFMMC_OFFSET_ROTATION
		AND sFMMCmenu.sActiveMenu != eFmmc_SOUND_TRIGGER_OPTIONS
		AND sFMMCmenu.sActiveMenu != eFmmc_PROP_SIGN_TRIGGER_OPTIONS
			CLEAR_BIT(sFMMCmenu.iPropBitset, ciFMMC_PROP_Rotation_Override)
			CLEAR_BIT(sFMMCmenu.iPropBitset, ciFMMC_PROP_Position_Override)
			CLEAR_BIT(sFMMCmenu.iDynoPropBitset, ciFMMC_DYNOPROP_Position_Override)
		ENDIF
		
		IF sFMMCmenu.sActiveMenu != eFMMC_GENERIC_OVERRIDE_POSITION
		AND sFMMCmenu.sActiveMenu != eFmmc_GENERIC_OVERRIDE_ROTATION
		AND sFMMCmenu.sActiveMenu != eFmmc_PROP_ADVANCED_OPTIONS
		AND sFMMCmenu.sActiveMenu != eFmmc_SNAPPING_OPTIONS
		AND sFMMCmenu.sActiveMenu != eFMMC_OFFSET_POSITION
		AND sFMMCmenu.sActiveMenu != eFMMC_OFFSET_ROTATION
		AND sFMMCmenu.sActiveMenu != eFmmc_SOUND_TRIGGER_OPTIONS
		AND sFMMCmenu.sActiveMenu != eFmmc_PROP_SIGN_TRIGGER_OPTIONS
		AND sFMMCmenu.sActiveMenu != eFmmc_CHECKPOINT_OVERRIDE
			SET_OVERRIDE_POSITION_COORDS(sFMMCmenu, <<0,0,0>>)
			SET_OVERRIDE_ROTATION_VECTOR(sFMMCmenu, <<0,0,0>>)
		ENDIF
		
		SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_NONE)
		SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
		sWepStruct.iSwitchingINT = CREATION_STAGE_WAIT
		SET_CURRENT_GENERIC_CREATION_STAGE(CREATION_STAGE_WAIT)
		sStuntJump.iSwitchingINT = CREATION_STAGE_WAIT
		iTriggerCreationStage = CREATION_STAGE_WAIT
		sCurrentVarsStruct.fCheckPointSize = ciDEFAULT_CHECK_POINT_SIZE
		sHCS.hcCurrentCoronaColour = sHCS.hcDefaultCoronaColour
		sCurrentVarsStruct.iSubOptionStatus = FMMC_SUB_DEFAULT
		sCurrentVarsStruct.iZoneCreationStage = CREATION_STAGE_WAIT
		
		IF NOT sFMMCMenu.bPropSnapped
			REMOVE_TEMP_ENTITES_IF_NOT_NEEDED(sFMMCmenu.iEntityCreation)
		ELSE
			PRINTLN("[JJT] sFMMCMenu.bPropSnapped is true, not calling REMOVE_TEMP_ENTITES_IF_NOT_NEEDED")
		ENDIF
		
	ELSE
		
		PLAY_SOUND_FRONTEND(-1, "EDIT", GET_CREATOR_SPECIFIC_SOUND_SET())
		
		IF iTypePassed	=  CREATION_TYPE_WEAPONS
			CANCEL_FROM_EDITING_WEAPON(sFMMCmenu, sWepStruct, sFMMCMenu.iSelectedEntity, FALSE, sCurrentVarsStruct)
			sWepStruct.iSwitchingINT = CREATION_STAGE_WAIT
			
		ELIF iTypePassed =  CREATION_TYPE_PROPS
			IF IS_MENU_A_RESET_MENU(sFMMCmenu.sMenuBack)
				CANCEL_FROM_EDITING_PROP(sPropStruct, sFMMCMenu.iSelectedEntity)
				SET_CURRENT_GENERIC_CREATION_STAGE(CREATION_STAGE_WAIT)
			ENDIF
			
		ELIF iTypePassed =  CREATION_TYPE_DYNOPROPS
			CANCEL_FROM_EDITING_DYNOPROP(sPropStruct, sDynoPropStruct, sFMMCMenu.iSelectedEntity)
			SET_CURRENT_GENERIC_CREATION_STAGE(CREATION_STAGE_WAIT)
			
		ELIF iTypePassed = CREATION_TYPE_UNIT
			CANCEL_FROM_EDITING_UNIT(sUnitStruct, sFMMCMenu.iSelectedEntity)
			SET_CURRENT_GENERIC_CREATION_STAGE(CREATION_STAGE_WAIT)
			
		ELIF iTypePassed = CREATION_TYPE_CHECKPOINT
		OR iTypePassed = CREATION_TYPE_SECONDARY_CHECKPOINT
			IF sFMMCmenu.sActiveMenu != eFmmc_CHECKPOINT_OVERRIDE
			AND sFMMCmenu.sActiveMenu != efmmc_CHECKPOINT_DEV_OPTIONS
			
				SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
				
				IF NOT IS_BIT_SET(iHelpBitSet, biInsertedCheckPoint) //If it was an inserted checkpoint, just delete if player cancels out
					
					BOOL bUpdateMenu = TRUE
					
					REVERT_TO_STORED_CHECKPOINT(sFMMCMenu.iSelectedEntity, sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
					
					IF sFMMCMenu.iSelectedEntity = 0
						g_FMMC_STRUCT.fRaceStartHeading = fTempHed
						g_FMMC_STRUCT.iNumParticipants = iEditedGridPlayers
						g_FMMC_STRUCT.iRaceClass	   = iEditedGridClass
						g_FMMC_STRUCT.iGridType		   = iEditedGridSize
						SET_GRID_WIDTH(fEditedGridWidth)
						
						//Clear other settings that are invalid for the starting grid (just in case)...
						IF NOT IS_SECONDARY_START_CHECKPOINT_ALLOWED()
							g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary				= <<0.0,0.0,0.0>>
							g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawn.vRespawnPos[0]	= <<0.0,0.0,0.0>>
							g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawn.vRespawnPos[1]	= <<0.0,0.0,0.0>>
							g_FMMC_STRUCT.sPlacedCheckpoint[0].sCheckpointRespawn.vRespawnPos[2]	= <<0.0,0.0,0.0>>
							g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointRespawnSecondary		= 0.0
							g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckpointArrowDirectionOverrideSecondary	= <<0.0,0.0,0.0>>
						ENDIF
						//g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointScale					= 1.0
						g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointWrongWayTime			= -1
						g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointPassState 				= 0
						g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckpointArrowDirectionOverride			= <<0.0,0.0,0.0>>
						g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointHelpTextToUse			= -1
						g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointHelpTextLap				= 0
						g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointHelpTextTriggerRadius	= 0
						g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointBitset					= 0
						g_FMMC_STRUCT.sPlacedCheckpoint[0].iCheckpointBitsetTwo				= 0
						
						
						VECTOR vCheckpointPosToUse = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPoint
						IF IS_SECONDARY_START_GRID_CREATION()
							vCheckpointPosToUse = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPointSecondary
						ENDIF
						
						IF iTypePassed != CREATION_TYPE_SECONDARY_CHECKPOINT
							DELETE_STARTING_GRID_VEHICLES()
							SET_BIT(iLocalBitSet,bMakeNewGridNeeded)
						ENDIF
						
						SET_GRID_TYPE_VEHICLE_BITS(sFMMCmenu, FALSE)
						CHECK_VALID_CLASSES(sFMMCmenu)
						mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
						PRINTLN(" - 15 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
						IF iTypePassed != CREATION_TYPE_SECONDARY_CHECKPOINT
							SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS(vCheckpointPosToUse)
							IF NOT MAKE_START_GRID_VEHICLES(vCheckpointPosToUse,g_FMMC_STRUCT.fRaceStartHeading, TRUE)
								bNeedToFinishStartGrid = TRUE
							ENDIF
						ENDIF
						
						
						IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartPos)
							
							IF NOT GRID_IS_CLOSE_ENOUGH_TO_TRIGGER(g_FMMC_STRUCT.vStartingGrid)
						//	OR (IS_SECONDARY_START_CHECKPOINT_ALLOWED() AND NOT GRID_IS_CLOSE_ENOUGH_TO_TRIGGER(g_FMMC_STRUCT.vSecStartGrid))
							OR IS_VECTOR_ZERO(vCheckpointPosToUse)
								DELETE_CHECKPOINT_RESPAWN_VEHICLES()
								
								SET_LONG_BIT(sFMMCMenu.iBitActive,PAN_CAM_PLACE)
								IF DOES_BLIP_EXIST(bCameraTriggerBlip)
									REMOVE_BLIP(bCameraTriggerBlip)
								ENDIF
								
								SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_NONE)
								SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
								sWepStruct.iSwitchingINT 	= CREATION_STAGE_WAIT
								SET_CURRENT_GENERIC_CREATION_STAGE(CREATION_STAGE_WAIT)
								sStuntJump.iSwitchingINT	= CREATION_STAGE_WAIT	
								iTriggerCreationStage							= CREATION_STAGE_WAIT
								sCurrentVarsStruct.iZoneCreationStage 										= CREATION_STAGE_WAIT
								sCurrentVarsStruct.fCheckPointSize = ciDEFAULT_CHECK_POINT_SIZE
								sHCS.hcCurrentCoronaColour = sHCS.hcDefaultCoronaColour
								sCurrentVarsStruct.iSubOptionStatus = FMMC_SUB_DEFAULT
								
								REMOVE_TEMP_ENTITES_IF_NOT_NEEDED(sFMMCmenu.iEntityCreation)
								
								bUpdateMenu = FALSE
							ENDIF
						ENDIF
						
						IF iTypePassed = CREATION_TYPE_SECONDARY_CHECKPOINT
							sFMMCMenu.iCheckpointNum = g_FMMC_STRUCT.iNumberOfCheckPoints
						ENDIF
						
						IF bUpdateMenu
							REFRESH_MENU(sFMMCMenu)
						ENDIF
					ENDIF
					
					SET_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
					
					PRINTLN("[ORANGE PROBS] - IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY) = FALSE 3")
					
					CLEAR_BIT(iHelpBitSet, biEditingCheckPoint)
					CLEAR_BIT(iHelpBitSet, biInsertedCheckPoint)
					CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
					
					IF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
						CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN)
						CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN_SECONDARY)
						SET_OVERRIDE_POSITION_COORDS(sFMMCmenu, <<0,0,0>>)
					ENDIF
					
					CHECK_FOR_POTENTIAL_INVALID_CHECKPOINTS()
					
					IF bUpdateMenu = FALSE
						sFMMCMenu.iSelectedEntity = -1
					ENDIF
					
				ELSE
					
					// Delete the inserted checkpoint
					DELETE_A_CHECK_POINT(sFMMCMenu.iSelectedEntity)
					CLEAR_BIT(iHelpBitSet, biEditingCheckPoint)
					CLEAR_BIT(iHelpBitSet, biInsertedCheckPoint)
					CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
					
				ENDIF
				
				//Reset the functionality away from warp as we don't want people sneaking it in
				IF g_FMMC_Struct.iCheckpointFunctionality = ciWARP_CHECKPOINT
					g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
					CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_WARP)
					CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
				ENDIF
				
				REFRESH_MENU_ASAP(sFMMCmenu)
			ENDIF
		ENDIF
	ENDIF
	
ENDPROC

PROC RACE_LENGTH_TEXT()

	//race length
	IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
	
		STRING DistanceTitle = "FMMC_LENGTH"
		IF g_FMMC_STRUCT.iPointToPoint = 0
			DistanceTitle = "FMMC_LENGTHL"
		ENDIF
		STRING NumberString = "FM_ISC_DIST2" 
		FLOAT fDist = CALCULATE_RACE_LENGTH()
				
		BOOL bFail = RACE_TOO_SHORT(fDist)
		
		IF SHOULD_USE_METRIC_MEASUREMENTS()
			fDist = fDist/1000
		ELSE
			fDist = CONVERT_METRES_TO_MILES(fDist)
		ENDIF
		

		DRAW_GENERIC_SCORE(0, DistanceTitle, -1, HUD_COLOUR_WHITE, HUDORDER_TOP, FALSE, NumberString, TRUE, fDist, HUDFLASHING_NONE, 0, HUD_COLOUR_PURE_WHITE, bFail)
		IF fDist < 10.0
			SET_DECIMAL_POINTS_FOR_BOTTOM_RIGHT_HUD_THIS_FRAME(2)
		ENDIF
	ENDIF
	
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////              	CAMERAS				    	//////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

PROC WARP_CAMERA_TO_START_LOCATION(FMMC_CAM_DATA &sCamDataPassed, FLOAT fHeight = 40.0)
	IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
		IF DOES_CAM_EXIST(sCamDataPassed.cam)
			SET_CAM_COORD(sCamDataPassed.cam, g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint+<<0.0,0.0, fHeight>>)
		ENDIF
	ELIF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartingGrid)
		IF DOES_CAM_EXIST(sCamDataPassed.cam)
			SET_CAM_COORD(sCamDataPassed.cam, g_FMMC_STRUCT.vStartingGrid+<<0.0,0.0, fHeight>>)
		ENDIF
	ENDIF
ENDPROC


/// PURPOSE:
///  Deals with increasing / decreasing the selection number. 
///  Number is used to set a vector vSwitchVec - This is used inside DEAL_WITH_SKY_CAM_SWITCH
///  Also sets BOOL bSwitchingCam = TRUE - This starts the switch camera action inside DEAL_WITH_SKY_CAM_SWITCH
PROC DEAL_WITH_CAMERA_SWITCH_SELECTION(BOOL bIncrease)
	
	IF NOT HAS_NET_TIMER_STARTED(sFMMCmenu.tdCycleSwitchCooldownTimer)
		START_NET_TIMER(sFMMCmenu.tdCycleSwitchCooldownTimer)		
	ELIF HAS_NET_TIMER_STARTED(sFMMCmenu.tdCycleSwitchCooldownTimer)
		REINIT_NET_TIMER(sFMMCmenu.tdCycleSwitchCooldownTimer)
	ENDIF
	
	IF NOT FMMC_IS_ROCKSTAR_DEV()
		IF SHOULD_CYCLE_ITEMS_BE_BLOCKED(sFMMCMenu)
			EXIT
		ENDIF
	ENDIF
	
	PLAY_EDIT_MENU_ITEM_SOUND()
	
	IF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE // Checkpoint base switching
		IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
			IF bSwitchingCam = FALSE
//				IF NOT IS_BIT_SET(iHelpBitSet,bFirstTimeActive)
					IF bIncrease
						IF DOES_CAM_EXIST(sCamData.cam)
						OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
							sFMMCmenu.iSwitchCam ++
							IF sFMMCmenu.iSwitchCam < 0
								sFMMCmenu.iSwitchCam = 1
							ENDIF
							INT iSecondaryCheckpointLimit
							IF IS_RACE_P2P()
							AND sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
								iSecondaryCheckpointLimit = 2
							ELSE
								iSecondaryCheckpointLimit = 1
							ENDIF
							IF sFMMCmenu.iSwitchCam > g_FMMC_STRUCT.iNumberOfCheckPoints - iSecondaryCheckpointLimit			// If we go past current numebr we have set to 0
								IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
									sFMMCmenu.iSwitchCam = 1
								ELSE
									sFMMCmenu.iSwitchCam = 0
								ENDIF
							ENDIF
							PRINTLN("DEAL_WITH_CAMERA_SWITCH_SELECTION: iSwitchCam = ", sFMMCmenu.iSwitchCam)
							IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
							AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSwitchCam].vCheckPointSecondary)
								vSwitchVec = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSwitchCam].vCheckPointSecondary 			// Set the vector this is used inside DEAL_WITH_SKY_CAM_SWITCH
							ELSE
								vSwitchVec = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSwitchCam].vCheckPoint 			// Set the vector this is used inside DEAL_WITH_SKY_CAM_SWITCH
							ENDIF
							IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
								vSwitchVec.z += 15
								IF IS_AIR_RACE_CREATOR()
									vSwitchVec.z += 40
									sFMMCmenu.fCreationHeightIncrease = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSwitchCam].vCheckPoint.z
								ENDIF
							ENDIF
							fSwitchHeading = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSwitchCam].fCheckPointRespawn
							PRINTLN("DEAL_WITH_CAMERA_SWITCH_SELECTION: vSwitchVec = ", vSwitchVec)
							ACTIVATE_CAMERA_SWITCH()
						ENDIF
					ELSE
						IF DOES_CAM_EXIST(sCamData.cam)
						OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
							sFMMCmenu.iSwitchCam --
							IF sFMMCmenu.iSwitchCam < 0											// If we go below zero set it to number we have -1
							OR (sFMMCmenu.iSwitchCam = 0 AND sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
								sFMMCmenu.iSwitchCam = g_FMMC_STRUCT.iNumberOfCheckPoints-1
							ENDIF
							IF sFMMCmenu.iSwitchCam > g_FMMC_STRUCT.iNumberOfCheckPoints - 1			// If we go past current numebr we have set to 0
								sFMMCmenu.iSwitchCam = 0
							ENDIF
							PRINTLN("DEAL_WITH_CAMERA_SWITCH_SELECTION: iSwitchCam = ", sFMMCmenu.iSwitchCam)
							IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
							AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSwitchCam].vCheckPointSecondary)
								vSwitchVec = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSwitchCam].vCheckPointSecondary 			// Set the vector this is used inside DEAL_WITH_SKY_CAM_SWITCH
							ELSE
								vSwitchVec = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSwitchCam].vCheckPoint 			// Set the vector this is used inside DEAL_WITH_SKY_CAM_SWITCH
							ENDIF
							IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
								vSwitchVec.z += 15
								IF IS_AIR_RACE_CREATOR()
									vSwitchVec.z += 40
									sFMMCmenu.fCreationHeightIncrease = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSwitchCam].vCheckPoint.z
								ENDIF
							ENDIF
							fSwitchHeading = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCmenu.iSwitchCam].fCheckPointRespawn
							PRINTLN("DEAL_WITH_CAMERA_SWITCH_SELECTION: vSwitchVec = ", vSwitchVec)
							ACTIVATE_CAMERA_SWITCH()						
						ENDIF
					ENDIF
//				ENDIF
			ENDIF
		ENDIF
	
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PICKUP_BASE // Weapon base switching
	
		IF g_FMMC_STRUCT_ENTITIES.iNumberOfWeapons > 0
			IF bSwitchingCam = FALSE
				IF bIncrease
					IF DOES_CAM_EXIST(sCamData.cam)
					OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
						sFMMCmenu.iSwitchCam ++ 
						IF sFMMCmenu.iSwitchCam < 0											
							sFMMCmenu.iSwitchCam = 1
						ENDIF
						IF sFMMCmenu.iSwitchCam > g_FMMC_STRUCT_ENTITIES.iNumberOfWeapons - 1
							sFMMCmenu.iSwitchCam = 0
						ENDIF
						vSwitchVec = g_FMMC_STRUCT_ENTITIES.sPlacedWeapon[sFMMCmenu.iSwitchCam].vPos
						ACTIVATE_CAMERA_SWITCH()
					ENDIF
				ELSE
					IF DOES_CAM_EXIST(sCamData.cam)
					OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
						sFMMCmenu.iSwitchCam --
						IF sFMMCmenu.iSwitchCam > g_FMMC_STRUCT_ENTITIES.iNumberOfWeapons - 1
							sFMMCmenu.iSwitchCam = 0
						ENDIF
						IF sFMMCmenu.iSwitchCam < 0
							sFMMCmenu.iSwitchCam = g_FMMC_STRUCT_ENTITIES.iNumberOfWeapons-1
						ENDIF
						vSwitchVec = g_FMMC_STRUCT_ENTITIES.sPlacedWeapon[sFMMCmenu.iSwitchCam].vPos
						ACTIVATE_CAMERA_SWITCH()
					ENDIF
				ENDIF
				IF IS_BIT_sET(sFMMCdata.iBitSet, bOnTheGround)
					sCurrentVarsStruct.iMenuState = MENU_STATE_SWITCH_CAM
				ENDIF	
			ENDIF
		ENDIF
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE // Prop base switching
	
		IF g_FMMC_STRUCT_ENTITIES.iNumberOfProps > 0
			IF bSwitchingCam = FALSE	
				IF bIncrease
					IF DOES_CAM_EXIST(sCamData.cam)
					OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
						sFMMCmenu.iSwitchCam ++
						IF sFMMCmenu.iSwitchCam < 0											
							sFMMCmenu.iSwitchCam = 1
						ENDIF
						IF sFMMCmenu.iSwitchCam > g_FMMC_STRUCT_ENTITIES.iNumberOfProps - 1
							sFMMCmenu.iSwitchCam = 0
						ENDIF
						vSwitchVec = g_FMMC_STRUCT_ENTITIES.sPlacedProp[sFMMCmenu.iSwitchCam].vPos
						IF DOES_ENTITY_EXIST(sPropStruct.viCoronaObj)
						AND sFMMCmenu.iPropLibrary = PROP_LIBRARY_STUNT_RAISEDTRACK
							FLOAT fObjHeight = GET_MODEL_HEIGHT(GET_ENTITY_MODEL(sPropStruct.viCoronaObj))
							vSwitchVec.z += fObjHeight * 2
						ENDIF
						ACTIVATE_CAMERA_SWITCH()
					ENDIF
				ELSE
					IF DOES_CAM_EXIST(sCamData.cam)
					OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
						sFMMCmenu.iSwitchCam --
						IF sFMMCmenu.iSwitchCam > g_FMMC_STRUCT_ENTITIES.iNumberOfProps - 1
							sFMMCmenu.iSwitchCam = 0
						ENDIF
						IF sFMMCmenu.iSwitchCam < 0
							sFMMCmenu.iSwitchCam = g_FMMC_STRUCT_ENTITIES.iNumberOfProps-1
						ENDIF
						vSwitchVec = g_FMMC_STRUCT_ENTITIES.sPlacedProp[sFMMCmenu.iSwitchCam].vPos
						IF DOES_ENTITY_EXIST(sPropStruct.viCoronaObj)
						AND sFMMCmenu.iPropLibrary = PROP_LIBRARY_STUNT_RAISEDTRACK
							FLOAT fObjHeight = GET_MODEL_HEIGHT(GET_ENTITY_MODEL(sPropStruct.viCoronaObj))
							vSwitchVec.z += fObjHeight * 2
						ENDIF
						ACTIVATE_CAMERA_SWITCH()
						
					ENDIF
				ENDIF				
				IF IS_BIT_sET(sFMMCdata.iBitSet, bOnTheGround)
					sCurrentVarsStruct.iMenuState = MENU_STATE_SWITCH_CAM
				ENDIF	
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_DYNOPROP_BASE // Prop base switching
	
		IF g_FMMC_STRUCT_ENTITIES.iNumberOfDynoProps > 0
			IF bSwitchingCam = FALSE	
				IF bIncrease
					IF DOES_CAM_EXIST(sCamData.cam)
					OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
						sFMMCmenu.iSwitchCam ++
						IF sFMMCmenu.iSwitchCam < 0											
							sFMMCmenu.iSwitchCam = 1
						ENDIF
						IF sFMMCmenu.iSwitchCam > g_FMMC_STRUCT_ENTITIES.iNumberOfDynoProps - 1
							sFMMCmenu.iSwitchCam = 0
						ENDIF
						vSwitchVec = g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[sFMMCmenu.iSwitchCam].vPos
						FLOAT fObjHeight = GET_MODEL_HEIGHT(GET_ENTITY_MODEL(sDynoPropStruct.viCoronaObj))
						vSwitchVec.z += 3
						vSwitchVec.z += fObjHeight * 4
						ACTIVATE_CAMERA_SWITCH()
					ENDIF
				ELSE
					IF DOES_CAM_EXIST(sCamData.cam)
					OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
						sFMMCmenu.iSwitchCam --
						IF sFMMCmenu.iSwitchCam > g_FMMC_STRUCT_ENTITIES.iNumberOfDynoProps - 1
							sFMMCmenu.iSwitchCam = 0
						ENDIF
						IF sFMMCmenu.iSwitchCam < 0
							sFMMCmenu.iSwitchCam = g_FMMC_STRUCT_ENTITIES.iNumberOfDynoProps-1
						ENDIF
						vSwitchVec = g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[sFMMCmenu.iSwitchCam].vPos
						FLOAT fObjHeight = GET_MODEL_HEIGHT(GET_ENTITY_MODEL(sDynoPropStruct.viCoronaObj))
						vSwitchVec.z += 3
						vSwitchVec.z += fObjHeight * 4
						ACTIVATE_CAMERA_SWITCH()
					ENDIF
				ENDIF				
				IF IS_BIT_sET(sFMMCdata.iBitSet, bOnTheGround)
					sCurrentVarsStruct.iMenuState = MENU_STATE_SWITCH_CAM
				ENDIF	
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = efMMC_WORLD_PROPS
		IF g_FMMC_STRUCT_ENTITIES.iNumberOfWorldProps > 0
			IF bSwitchingCam = FALSE
				IF bIncrease
					IF DOES_CAM_EXIST(sCamData.cam)
					OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
						sFMMCmenu.iSwitchCam ++
						IF sFMMCmenu.iSwitchCam < 0											
							sFMMCmenu.iSwitchCam = 1
						ENDIF
						IF sFMMCmenu.iSwitchCam > g_FMMC_STRUCT_ENTITIES.iNumberOfWorldProps - 1
							sFMMCmenu.iSwitchCam = 0
						ENDIF
						vSwitchVec = g_FMMC_STRUCT_ENTITIES.sWorldProps[sFMMCmenu.iSwitchCam].vPos
						ACTIVATE_CAMERA_SWITCH()
					ENDIF
				ELSE
					IF DOES_CAM_EXIST(sCamData.cam)
					OR IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
						sFMMCmenu.iSwitchCam --
						IF sFMMCmenu.iSwitchCam > g_FMMC_STRUCT_ENTITIES.iNumberOfWorldProps - 1
							sFMMCmenu.iSwitchCam = 0
						ENDIF
						IF sFMMCmenu.iSwitchCam < 0
							sFMMCmenu.iSwitchCam = g_FMMC_STRUCT_ENTITIES.iNumberOfWorldProps-1
						ENDIF
						vSwitchVec = g_FMMC_STRUCT_ENTITIES.sWorldProps[sFMMCmenu.iSwitchCam].vPos
						ACTIVATE_CAMERA_SWITCH()
					ENDIF
				ENDIF
				IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
					sCurrentVarsStruct.iMenuState = MENU_STATE_SWITCH_CAM
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC

PROC EDIT_SIGN_TRIGGER_OPTIONS_MENU(INT iChange)
	
	IF iChange <> 0		
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = STM_PROP_OPT_TRIG_SPEED
			EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.fTriggerSpeed, TO_FLOAT(iChange*5), 260.0, 0.0) 
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = STM_PROP_OPT_TRIG_DISTANCE
			EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.fTriggerDistance, TO_FLOAT(iChange*5), 300.0, 0.0)
		ENDIF
	ENDIF	
ENDPROC

PROC EDIT_SOUND_TRIGGER_OPTIONS_MENU(INT iChange)
	IF iChange <> 0	
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_SND_ID
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSTMSoundID, iChange, GET_SOUND_STRING_ID_MAX())	
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_RADIUS
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSTMTriggerRadius, (iChange*5), 151)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_LIMIT
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSTMTriggerLimit, iChange, 100)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_ONCE_PER_LAP
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropBitSet,  ciFMMC_PROP_Sound_Trigger_Play_Once_Per_Lap)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_IS_INVISIBLE
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropBitSet,  ciFMMC_PROP_Sound_Trigger_Is_Invisible)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_IS_CYLINDER
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropBitSet2,  ciFMMC_PROP2_CylindricalSoundTrigger)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_TRIG_CYLINDER_HEIGHT
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSTMCylinderHeight, iChange, 100)
		ENDIF
	ENDIF	
ENDPROC

PROC EDIT_RECORD_PATH_MENU(INT iChangeValue)
	UNUSED_PARAMETER(iChangeValue)
	
	IF IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_PATH_LOCKED)
		EXIT
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PATH_MENU_TYPE
	AND NOT CURRENTLY_RECORDING_PATH()
		EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentPathTypeIndex, iChangeValue, 2)
	ENDIF
	
	IF NOT IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_RECORDING_EXISTS)
		EXIT
	ENDIF

	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PATH_MENU_RECORDING_ENABLED
	AND IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround) 
		//EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, g_FMMC_STRUCT.iOptionsMenuBitSetSeventeen, ciRACE_CREATOR_RECORDING_ENABLED)
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PATH_MENU_CLEAR_CERTAIN_PATH
		EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentPathIndex, iChangeValue, sFMMCmenu.iCurrentNumberOfPaths)
	ENDIF

	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PATH_MENU_HIDE_PATH
		EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentPathHideIndex, iChangeValue, 4)
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PATH_MENU_CYCLE
		IF sFMMCmenu.iCurrentNumberOfPaths > 0
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentPathCycleIndex, iChangeValue, sFMMCmenu.iCurrentNumberOfPaths)
			SET_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_TELEPORT_TO_PATH)
		ENDIF
	ENDIF
ENDPROC

PROC UPDATE_PLACEMENT_TYPE_FOR_TRANSFORM()
	IF IS_BOAT_TRANSFORM(sFMMCMenu)
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			SET_BIT(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			SET_BIT(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER_SECONDARY)
		ENDIF
	ELSE
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			IF IS_BIT_SET(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER)
				CLEAR_BIT(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER)
			ENDIF
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			IF IS_BIT_SET(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER_SECONDARY)
				CLEAR_BIT(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER)
			ENDIF
		ENDIF
	ENDIF
ENDPROC

PROC EDIT_STARTING_GRID_OPTIONS_MENU(INT iChangeValue)
	
	// Maximum Players
	IF IS_MENU_ITEM_SELECTED("FMMC_TR_M1")
		INT iMinimum = 0
		INT iChangeStep = 1
		IF IS_TARGET_ASSAULT_RACE()
			iMinimum = 2 //It says 2 but this actually makes 4 the minimum
			iChangeStep = 2
		ENDIF
		
		EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, g_FMMC_STRUCT.iNumParticipants, iChangeValue * iChangeStep, GET_MAX_PLAYER_FOR_RACE_TYPE(), iMinimum)
		
	// Grid Dimensions
	ELIF IS_MENU_ITEM_SELECTED("FMMC_MC21")
		IF CAN_GRID_DIMENSIONS_BE_CHANGED(sFMMCMenu)
			DEAL_WITH_GRID_SIZE(iChangeValue > 0)
		ENDIF
		
	// Starting Grid Size
	ELIF IS_MENU_ITEM_SELECTED("FMMC_T2_M18")
		IF CAN_GRID_SIZE_BE_CHANGED(sFMMCMenu)
			EDIT_CREATOR_RACE_GRID_MENU_ITEM(iChangeValue)
			DELETE_STARTING_GRID_VEHICLES()
			SET_GRID_TYPE_VEHICLE_BITS(sFMMCmenu, FALSE)
			CHECK_VALID_CLASSES(sFMMCmenu)
			SET_BIT(iLocalBitSet,bMakeNewGridNeeded)
		ENDIF
		
	// Stunt Grid Layout
	ELIF IS_MENU_ITEM_SELECTED("FMMC_T2_SSG")
		IF CAN_GRID_SIZE_BE_CHANGED(sFMMCMenu)
			g_FMMC_STRUCT.bStuntGrid = !g_FMMC_STRUCT.bStuntGrid
			SET_BIT(iLocalBitSet,bMakeNewGridNeeded)
			
			IF g_FMMC_STRUCT.bStuntGrid
				PRINTLN("Saving Starting grid size as: ", g_FMMC_STRUCT.fGridWidth, " / ", g_FMMC_STRUCT.fGridLength)
				sFMMCmenu.fPreStuntLayout_Width = g_FMMC_STRUCT.fGridWidth
				sFMMCmenu.fPreStuntLayout_Length = g_FMMC_STRUCT.fGridLength
				
				DEAL_WITH_GRID_SIZE(iChangeValue > 0)
			ELSE
				PRINTLN("Setting Starting grid size to: ", sFMMCmenu.fPreStuntLayout_Width, " / ", sFMMCmenu.fPreStuntLayout_Length)
				SET_GRID_WIDTH(sFMMCmenu.fPreStuntLayout_Width)
				SET_GRID_LENGTH(sFMMCmenu.fPreStuntLayout_Length)
			ENDIF
		ENDIF
		
	// Starting Vehicle
	ELIF IS_MENU_ITEM_SELECTED("FMMCSTG_TM")
		INT i
		INT iMaxTransforms = 2
		INT iFMMCMaxTransforms = FMMC_MAX_TRANSFORM_MODELS
			
		IF NOT FMMC_IS_ROCKSTAR_DEV()
			iFMMCMaxTransforms = FMMC_MAX_PUBLIC_TRANSFORM_MODELS
		ENDIF
		FOR i = 1 TO iFMMCMaxTransforms-1
			IF g_FMMC_STRUCT.mnTransformModel[i] != DUMMY_MODEL_FOR_SCRIPT
				iMaxTransforms++
			ENDIF
		ENDFOR
		IF iMaxTransforms > iFMMCMaxTransforms
			iMaxTransforms = iFMMCMaxTransforms
		ENDIF
		
		IF FMMC_IS_ROCKSTAR_DEV()
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointTransform, iChangeValue, iMaxTransforms, -1)
		ELSE
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointTransform, iChangeValue, iMaxTransforms, 0)
		ENDIF
		UPDATE_PLACEMENT_TYPE_FOR_TRANSFORM()
		DELETE_STARTING_GRID_VEHICLES()
		SET_BIT(iLocalBitSet,bMakeNewGridNeeded)

	// Checkpoint Scale	
	ELIF IS_MENU_ITEM_SELECTED("FMMC_TR_GRSC")
		EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.fCurrentCheckpointScale, TO_FLOAT(iChangeValue)*0.5, 5.0, 1.0, FALSE)
		
	// Starting Deluxo State
	ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_STDO")
		EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iStartingGrid_DeluxoOption, iChangeValue, STARTGRID_DELUXOOPTION_MAX, STARTGRID_DELUXOOPTION_DRIVE)	
	//Checkpoint Deluxo Option
	ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHDO")
	
		IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpoint_DeluxoOption_Secondary, iChangeValue, CHECKPOINT_DELUXOOPTION_MAX, CHECKPOINT_DELUXOOPTION_DEFAULT)
		ELSE
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpoint_DeluxoOption, iChangeValue, CHECKPOINT_DELUXOOPTION_MAX, CHECKPOINT_DELUXOOPTION_DEFAULT)
		ENDIF
		
	//Checkpoint Stromberg Option
	ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHSO")
	
		IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpoint_StrombergOption_Secondary, iChangeValue, CHECKPOINT_STROMBERGOPTION_MAX, CHECKPOINT_STROMBERGOPTION_DEFAULT)
		ELSE
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpoint_StrombergOption, iChangeValue, CHECKPOINT_STROMBERGOPTION_MAX, CHECKPOINT_STROMBERGOPTION_DEFAULT)
		ENDIF
	//Checkpoint Style
	ELIF (IS_MENU_ITEM_SELECTED("FMMC_MENU_CHKST")
	AND NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)) //3877012
	AND SHOULD_BE_ABLE_TO_CHANGE_CHECKPOINT_STYLE(sFMMCMenu)
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_ROUND)
		ENDIF
	ENDIF
		
	// Things the starting grid needs to deal with after changing
	INT i
	FOR i = 0 To (g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles - 1)
		sButtonShapeTest[i].bDoStartShapeTest = FALSE
		sButtonShapeTest[i].stiShapeTest = NULL
		sButtonShapeTest[i].iGridCheckState = 0
	ENDFOR
	mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
	PRINTLN(" - 14 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
	SORT_OUT_THE_GRID_SIZE_AND_DIMENSIONS(sCurrentVarsStruct.vCoronaPos)
	
ENDPROC

PROC EDIT_CHECKPOINT_OPTIONS_MENU(INT iChangeValue)
	
	INT iBitsetOffset = 0
	IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
		iBitsetOffset = 3
	ENDIF
	
	INT i
	
	MODEL_NAMES mnSwap = DUMMY_MODEL_FOR_SCRIPT
	IF sFMMCMenu.iCurrentCheckpointTransform > -1
		mnSwap = g_FMMC_STRUCT.mnTransformModel[sFMMCMenu.iCurrentCheckpointTransform]
	ENDIF
	
	//Place Checkpoint
	IF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHK2")
		INT iMaxSecondaryCheckpoints = g_FMMC_STRUCT.iNumberOfCheckPoints
		IF NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
			REVERT_TO_STORED_CHECKPOINT(sFMMCMenu.iSelectedEntity, TRUE)
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSelectedEntity, iChangeValue, iMaxSecondaryCheckpoints, 1)
			CLEAR_BIT(iHelpBitSet, biEditingCheckPoint)
		ENDIF
		
	//Checkpoint Type
	ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHKTP")
		INT iNecessaryCheckpoints = 1
		IF g_FMMC_STRUCT.iNumberOfCheckpoints > iNecessaryCheckpoints
		AND NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_BLOCK_TYPE_CHANGE)
			IF IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
				IF sFMMCmenu.iSelectedEntity > -1
					IF bSafeToRevert = TRUE
						REVERT_TO_STORED_CHECKPOINT(sFMMCMenu.iSelectedEntity, FALSE)
					ELSE
						PRINTLN("DEAL_WITH_CHECKPOINT_OPTIONS - Exiting without doing REVERT_TO_STORED_CHECKPOINT because it's not safe to revert the checkpoint just yet")
						STORE_CHECKPOINT_FOR_EDITING(sFMMCMenu.iSelectedEntity, FALSE)
						EXIT
					ENDIF
				ENDIF
				
				SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_SECONDARY_CHECKPOINT)
				PRINTLN("[ORANGE PROBS] - setting to secondary here 2")
				
				CLEAR_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
				CLEAR_BIT(iHelpBitSet, biEditingCheckPoint)
				PRINTLN("[ORANGE PROBS] - IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY) = FALSE 4")
				sFMMCmenu.iSelectedEntity = GET_CLOSEST_CHECKPOINT(sCurrentVarsStruct.vCoronaPos)
				IF sFMMCmenu.iSelectedEntity = 0
					sFMMCmenu.iSelectedEntity = 1
				ELIF sFMMCmenu.iSelectedEntity = g_FMMC_STRUCT.iNumberOfCheckPoints-1
				AND IS_RACE_P2P()
					sFMMCmenu.iSelectedEntity = g_FMMC_STRUCT.iNumberOfCheckPoints-2
				ENDIF
				g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
			ELSE
				IF sFMMCmenu.iSelectedEntity > -1
					REVERT_TO_STORED_CHECKPOINT(sFMMCMenu.iSelectedEntity, TRUE)
				ENDIF
				
				SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_CHECKPOINT)
				PRINTLN("[SEC CHECK5] setting entity creation to checkpoint 1")
				
				CLEAR_BIT(iHelpBitSet, biEditingCheckPoint)
				sFMMCmenu.iSelectedEntity = -1
				g_FMMC_Struct.iCheckpointFunctionality = ciREGULAR_CHECKPOINT
				SET_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
			ENDIF
		ENDIF
		
	//Checkpoint Functionality
	ELIF IS_MENU_ITEM_SELECTED("FMMC_CHP_FUNC")
		CHANGE_CHECKPOINT_FUNCTIONALITY(iChangeValue)
		
	//Checkpoint Style
	ELIF (IS_MENU_ITEM_SELECTED("FMMC_MENU_CHKST")
	AND NOT IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu)) //3877012
	AND SHOULD_BE_ABLE_TO_CHANGE_CHECKPOINT_STYLE(sFMMCMenu)
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_ROUND)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_ROUND_SECONDARY)
		ENDIF
	ELIF IS_MENU_ITEM_SELECTED("FMMC_RSD_PSEC")
	AND IS_OPEN_WHEEL_RACE()
	AND SHOULD_BE_ABLE_TO_SET_PIT_LANE_ENTRY_CHECKPOINT(sFMMCmenu)
		INT iBitToUse = ciCHECKPOINT_UsePitStopMarker
		IF NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
			iBitToUse = ciCHECKPOINT_UsePitStopMarkerSecondary
		ENDIF
		EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitsetTwo, iBitToUse)
		CLEAR_BIT(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_ROUND)
		CLEAR_BIT(sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_ROUND_SECONDARY)
	//Transform Vehicle
	ELIF IS_MENU_ITEM_SELECTED("FMMCCMENU_TM")
		IF NOT (sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT AND IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY))
		AND NOT (sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT AND IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_WARP))
		AND iCheckpointCreationStage != CREATION_STAGE_DONE
			INT iMaxTransforms = 2
			INT iFMMCMaxTransforms = FMMC_MAX_TRANSFORM_MODELS
			
			IF NOT FMMC_IS_ROCKSTAR_DEV()
				iFMMCMaxTransforms = FMMC_MAX_PUBLIC_TRANSFORM_MODELS
			ENDIF
			
			FOR i = 1 TO iFMMCMaxTransforms-1
				IF g_FMMC_STRUCT.mnTransformModel[i] != DUMMY_MODEL_FOR_SCRIPT
					iMaxTransforms++
				ENDIF
			ENDFOR
			IF iMaxTransforms > iFMMCMaxTransforms
				iMaxTransforms = iFMMCMaxTransforms
			ENDIF
			
			//3875001
			IF iChangeValue!=0
				CLEAR_TRANSFORM_OPTIONS(sFMMCMenu)
			ENDIF
			
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointTransform, iChangeValue, iMaxTransforms, 0)
			UPDATE_PLACEMENT_TYPE_FOR_TRANSFORM()
			DELETE_CHECKPOINT_RESPAWN_VEHICLES()
			SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
		ENDIF
		
	//Transform Option 1
	ELIF IS_MENU_ITEM_SELECTED(GET_TRANSFORM_OPTION_FOR_BIT_1(sFMMCMenu, mnSwap))
		EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_0 + iBitsetOffset)
		
	//Transform Option 2
	ELIF IS_MENU_ITEM_SELECTED(GET_TRANSFORM_OPTION_FOR_BIT_2(mnSwap))
		EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_1 + iBitsetOffset)
		
	//Transform Option 3
	ELIF IS_MENU_ITEM_SELECTED("FMMC_CHK_IVF")
		EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_2 + iBitsetOffset)
		
	//VTOL Respawn
	ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_RVTOL")
		EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_VTOL_RESPAWN)
		
	//Smooth Pass Orientation
	ELIF IS_MENU_ITEM_SELECTED("FMMC_RSD_CHKS")
		IF IS_AIR_RACE_CREATOR()
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointPassState, iChangeValue, CHECKPOINT_PASS_STATE_MAX, -1)
		ELSE
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointPassState, iChangeValue, CHECKPOINT_PASS_STATE_MAX, 0)
		ENDIF
		
	//Lock Checkpoint Angle
	ELIF IS_MENU_ITEM_SELECTED("FMMC_CST_NB")
		IF IS_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu)
			SET_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu, FALSE)
		ELSE
			SET_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu)
		ENDIF
		
	//Checkpoint Rotation
	ELIF IS_MENU_ITEM_SELECTED("FMMC_PRP_ROT")
		IF IS_CURRENT_CHECKPOINT_NON_BILLBOARD(sFMMCMenu)
			CHANGE_2D_ROTATION_AXIS(sFMMCmenu)
		ENDIF
		
	//Checkpoint Scale
	ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHKS")
		IF FMMC_IS_ROCKSTAR_DEV()
			EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.fCurrentCheckpointScale, TO_FLOAT(iChangeValue)*0.1, 3.0, 0.3, FALSE)
		ELSE
			EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.fCurrentCheckpointScale, TO_FLOAT(iChangeValue)*0.5, 2.0, 1.0, FALSE)
		ENDIF
		
	//Respawn Offset
	ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHO")
		EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.fCheckpointRespawnOffset, TO_FLOAT(iChangeValue), 50.0, -15.0, FALSE)
		
	//Cycle Between Checkpoints
	ELIF IS_MENU_ITEM_SELECTED("FMMCCMENU_CYC_C")
		DEAL_WITH_CAMERA_SWITCH_SELECTION(iChangeValue > 0)
		
	//Checkpoint Deluxo Option
	ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHDO")
		IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpoint_DeluxoOption_Secondary, iChangeValue, CHECKPOINT_DELUXOOPTION_MAX, CHECKPOINT_DELUXOOPTION_DEFAULT)
		ELSE
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpoint_DeluxoOption, iChangeValue, CHECKPOINT_DELUXOOPTION_MAX, CHECKPOINT_DELUXOOPTION_DEFAULT)
		ENDIF
		
	//Checkpoint Stromberg Option
	ELIF IS_MENU_ITEM_SELECTED("FMMC_MENU_CHSO")
		IF sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpoint_StrombergOption_Secondary, iChangeValue, CHECKPOINT_STROMBERGOPTION_MAX, CHECKPOINT_STROMBERGOPTION_DEFAULT)
		ELSE
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpoint_StrombergOption, iChangeValue, CHECKPOINT_STROMBERGOPTION_MAX, CHECKPOINT_STROMBERGOPTION_DEFAULT)
		ENDIF
		
	ENDIF
	
	IF iCheckpointCreationStage = CREATION_STAGE_DONE
		SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
	ENDIF
ENDPROC

PROC EDIT_DEV_CHECKPOINT_OPTIONS_MENU(INT iChangeValue)

	//Dev only
	//Respawn Offset
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_RESPAWN_OFFSET
		EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.fCheckpointRespawnOffset, TO_FLOAT(iChangeValue), 50.0, -15.0, FALSE)
	//Respawn Offset Height
	ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_RESPAWN_OFFSET_HEIGHT
	AND (IS_CURRENT_CHECKPOINT_AIR(sFMMCMenu) OR IS_CURRENT_CHECKPOINT_UNDERWATER(sFMMCmenu) OR (IS_CURRENT_CHECKPOINT_WATER(sFMMCMenu) AND GET_CURRENT_CHECKPOINT_VEH_MODEL(sFMMCMenu, (sFMMCMenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)) = DELUXO))
		EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.fCheckpointRespawnHeightOffset, TO_FLOAT(iChangeValue), 75.0, -75.0, FALSE)
	ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_CATCHUP
		EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_DISABLE_CATCHUP)
	ENDIF
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_SLIPSTREAM
		EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_DISABLE_SLIPSTREAM)
	ENDIF
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_WRONG_WAY_TIME
		EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCheckpointWrongWayTime, iChangeValue, 60, -1)
	ENDIF
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_RESTRICTED_SPACE
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_RESTRICTED_SPACE_SECONDARY)
		ELSE
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_RESTRICTED_SPACE)
		ENDIF
	ENDIF
	
	//Checkpoint Help Text
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_HELP_TEXT_ID
		EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCheckpointHelpTextToUse, iChangeValue, ci_CHECKPOINT_HELP_TEXT_MAX, -1)
	ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_HELP_TEXT_LAP
		EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCheckpointHelpTextLap, iChangeValue, g_FMMC_STRUCT.iNumLaps+1, 0)
	ENDIF
	
	//Checkpoint Help Text Trigger Distance
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_HELP_TEXT_TRIGGER_DISTANCE
		IF sFMMCmenu.iCheckpointHelpTextTriggerRadius >= 100
			iChangeValue *= 2
		ENDIF
		IF sFMMCmenu.iCheckpointHelpTextTriggerRadius >= 200
			iChangeValue *= 2
		ENDIF
		EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCheckpointHelpTextTriggerRadius, iChangeValue*5, 401, 0)
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_IGNORE_RESPAWNS
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_IGNORE_RESPAWNS_SECONDARY)
		ENDIF
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_CENTRED_LOCATE
		EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_CENTRED_LOCATE)
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_SECONDARY_HAS_HELPTEXT
		EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_GIVE_HELPTEXT_TO_SECONDARY_CHECKPOINT)
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_USE_VERTICAL_CAM
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_USE_VERTICAL_CAM)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitset, ciCHECKPOINT_USE_VERTICAL_CAM_SECONDARY)
		ENDIF
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_DONT_USE_AIR_SCALE
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_DONT_USE_AIR_SCALE)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_DONT_USE_AIR_SCALE_SECONDARY)
		ENDIF
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_IGNORE_Z_CHECK
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_IGNORE_Z_COORD_CHECK)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_IGNORE_Z_COORD_CHECK_SECONDARY)
		ENDIF
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_CHECKPOINT_VISUAL_SCALE
		FLOAT fChange = TO_FLOAT(iChangeValue)
		fChange *= 0.1
		EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.fCurrentCheckpointVisualScale, fChange, 2.0, 0.0)
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_RESTRICTED_Z_CHECK
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_RestrictZCheck)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_RestrictZCheckSecondary)
		ENDIF
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_USE_PIT_STOP_MARKER
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarker)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_UsePitStopMarkerSecondary)
		ENDIF
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_USE_LOWER_ICON
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_LowerIcon)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_LowerIconSecondary)
		ENDIF
	ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_SUPER_TALL_CHECKPOINT
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_SuperTall)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_SuperTallSecondary)
		ENDIF
	ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_SUPER_TALL_RANGE
		FLOAT fChange = TO_FLOAT(iChangeValue)
		ADD_FLOAT_CHANGE_VALUE_MODIFIER(fChange, sFMMCmenu.fCurrentCheckpointSuperTallRange, 0, 10.0)
		EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.fCurrentCheckpointSuperTallRange, fChange, 500.0, 50.0)
	ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_INCREMENT_WANTED
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_IncrementWanted)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_IncrementWantedSecondary)
		ENDIF
	ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_INCREMENT_WANTED_TO_MAX
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_IncrementWantedToMax)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_IncrementWantedToMaxSecondary)
		ENDIF
	ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_DEV_OPTIONS_LOW_ALPHA
		IF sFMMCmenu.iEntityCreation = CREATION_TYPE_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_LowAlphaCPBlip)
		ELIF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCurrentCheckpointBitsetTwo, ciCHECKPOINT_LowAlphaCPBlipSecondary)
		ENDIF
	ENDIF
		
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////              MENU INPUTS			            //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

PROC EDIT_MENU_OPTIONS(INT iChangeValue)
	
	INT iMaximum
	
	MODEL_NAMES mnTemp
	
	IF sFMMCmenu.sActiveMenu = eFmmc_RC_VEHICLE_BOOSTS
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_ALLOW_VEHICLE_SPEED_BOOSTS_ENABLE
			IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetSeven, ciALLOW_LECTRO_BOOST)
				CLEAR_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetSeven, ciALLOW_LECTRO_BOOST)
			ELSE
				SET_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetSeven, ciALLOW_LECTRO_BOOST)
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_ALLOW_VEHICLE_SPEED_BOOSTS_TYPE
			IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetSeven, ciALLOW_LECTRO_BOOST)
				EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, g_FMMC_STRUCT.iVehicleBoostEnableDelay, iChangeValue, 21)
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_ALLOW_VEHICLE_SPEED_BOOSTS_LAP
			IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetSeven, ciALLOW_LECTRO_BOOST)
			AND g_FMMC_STRUCT.iNumLaps != 0
			AND !IS_RACE_P2P()
				EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, g_FMMC_STRUCT.iVehicleBoostEnableOnLap, iChangeValue, g_FMMC_STRUCT.iNumLaps+2, 1)
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_TARGET_RACE_OPTIONS
		INT iCreatorPos = GET_CREATOR_MENU_SELECTION(sFMMCmenu)
		IF iCreatorPos = TARGETRACE_IS_TARGET_RACE
			TOGGLE_MENU_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetEighteen, ciOptionsBS18_IS_TARGET_RACE)
		ELIF iCreatorPos = TARGETRACE_TARGET_RACE_SYNC_PLAYERS
			TOGGLE_MENU_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetEighteen, ciOptionsBS18_TARGET_RACE_SYNC_ALL_PLAYERS)
		ELIF iCreatorPos = TARGETRACE_DISABLE_DAMAGE_VEH
			TOGGLE_MENU_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetEighteen, ciOptionsBS18_DISABLE_DAMAGE_VEH)
		ELIF iCreatorPos = TARGETRACE_SHOW_HEALTH_BAR_VEH
			TOGGLE_MENU_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetEleven, ciENABLE_VEHICLE_OVERHEAD_HEALTH)
		ELSE
			
			INT iPlace
			REPEAT FMMC_MAX_POS_FINAL_BONUS_POINTS iPlace
				IF iCreatorPos = TARGETRACE_BONUS_POINTS_FINAL+iPlace
					EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, g_FMMC_STRUCT.iPointsByWinner[iPlace], iChangeValue, 100,0)
				ENDIF
			ENDREPEAT
			INT iBase = TARGETRACE_BONUS_POINTS_FINAL + FMMC_MAX_POS_FINAL_BONUS_POINTS
			REPEAT FMMC_MAX_POS_CHECKPOINTS_BONUS_POINTS iPlace
				IF iCreatorPos = iBase+iPlace
					EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, g_FMMC_STRUCT.iPointsByCheckpoints[iPlace], iChangeValue, 100,0)
				ENDIF
			ENDREPEAT
			INT j,i
			iBase = TARGETRACE_BONUS_POINTS_FINAL + FMMC_MAX_POS_FINAL_BONUS_POINTS + FMMC_MAX_POS_CHECKPOINTS_BONUS_POINTS
			REPEAT ENUM_TO_INT(TARGET_SIZE_COUNT) i
				REPEAT ENUM_TO_INT(TARGET_DIFFICULTY_COUNT) j
					IF iCreatorPos = (iBase+j)
						EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, g_FMMC_STRUCT.iPointsByTargetSize[i][j], iChangeValue, 100,-100)
					ENDIF
				ENDREPEAT
				iBase += ENUM_TO_INT(TARGET_DIFFICULTY_COUNT)
			ENDREPEAT
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_TIMED_EXPLOSION_RACE_OPTIONS
		EDIT_TIMED_EXPLOSION_RACE_OPTIONS_MENU(sFMMCMenu, iChangeValue, sFMMCendStage)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_DEV_ONLY_OPTIONS
		EDIT_DEV_ONLY_RACE_OPTIONS_MENU(sFMMCMenu, iChangeValue, sFMMCendStage)
	ELIF sFMMCMenu.sActiveMenu = eFMMC_Race_Public_Lobby_Options
	AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) != ciRACE_LOBBY_MIN_LAPS
		EDIT_PUBLIC_LOBBY_RACE_OPTIONS(sFMMCmenu, iChangeValue, sFMMCendStage)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_RACE_IPL_OPTIONS
		SWITCH GET_CREATOR_MENU_SELECTION(sFMMCmenu)
			CASE ciRACE_IPL_UNION_DEPOSITORY
				EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, g_FMMC_STRUCT.iInteriorBS, INTERIOR_UNION_DEPOSITORY)
				SET_INTERIOR_STATE(INTERIOR_DT1_03_CARPARK, IS_BIT_SET(g_FMMC_STRUCT.iInteriorBS, INTERIOR_UNION_DEPOSITORY))
				IF IS_BIT_SET(g_FMMC_STRUCT.iInteriorBS, INTERIOR_UNION_DEPOSITORY)
					SET_BUILDING_STATE(BUILDINGNAME_ES_BANK_CAR_PARK_SHUTTERS, BUILDINGSTATE_DESTROYED) 
					SET_BUILDING_STATE(BUILDINGNAME_IPL_BIG_SCORE_BANK, BUILDINGSTATE_DESTROYED)
				ELSE
					SET_BUILDING_STATE(BUILDINGNAME_ES_BANK_CAR_PARK_SHUTTERS, BUILDINGSTATE_NORMAL) 
					SET_BUILDING_STATE(BUILDINGNAME_IPL_BIG_SCORE_BANK, BUILDINGSTATE_NORMAL)
				ENDIF
			BREAK
		ENDSWITCH
	ELIF sFMMCmenu.sActiveMenu = efmmc_IPL_ISLAND
		EDIT_ISLAND_IPL_OPTIONS_MENU(sFMMCmenu, sFMMCendStage)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_DEV_LAP_OPTIONS
		EDIT_DEV_LAP_OPTIONS_MENU(sFMMCMenu, iChangeValue, sFMMCendStage)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PURSUIT_RACE_OPTION
		EDIT_PURSUIT_RACE_OPTIONS(sFMMCmenu, sFMMCendStage, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = efmmc_RACE_CORONA_OPTIONS
		EDIT_RACE_CORONA_OPTIONS_MENU(sFMMCMenu)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_CoronaModOptions
		EDIT_DISABLE_CORONA_MOD_OPTIONS_MENU(sFMMCMenu)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_DESTRUCTION_DERBY_RACE
		EDIT_DESTRUCTION_DERBY_RACE_MENU(sFMMCMenu, sFMMCendStage, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_ANTI_GRIEFING
		EDIT_ANTI_GRIEF_OPTIONS_MENU(sFMMCMenu, sFMMCendStage, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = eFMMC_RACE_WEAPON_OPTIONS
		EDIT_RACE_WEAPON_OPTIONS_MENU(sFMMCmenu, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_TOP
		EDIT_ARENA_TOP_MENU(sFMMCmenu, sFMMCendStage, iChangeValue)
		
	ELIF sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_MISC
		EDIT_ARENA_MISC_MENU(sFMMCMenu, sFMMCendStage)
	ELIF sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_SETTINGS
		EDIT_ARENA_OPTIONS_MENU(sFMMCMenu, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_RANDOM_LIGHTING
		EDIT_ARENA_RANDOM_LIGHTING_MENU(sFMMCMenu, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_EXTRAS	
		EDIT_ARENA_EXTRAS_MENU(sFMMCMenu)
	ELIF sFMMCmenu.sActiveMenu = eFMMC_AVAILABLE_VEHICLE_LIBRARIES
		EDIT_ARENA_RACE_VEHICLE_LIBRARIES_MENU(sFMMCmenu, sFMMCendStage, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = eFMMC_DEFAULT_VEHICLE_LIBRARIES
		EDIT_ARENA_RACE_DEFAULT_VEHICLES_LIST_MENU(sFMMCmenu, sFMMCendStage, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = eFMMC_OPEN_WHEEL_TIRES
		EDIT_OPEN_WHEEL_TIRE_OPTIONS_MENU(sFMMCmenu, iChangeValue, sFMMCendStage)
	ELIF sFMMCmenu.sActiveMenu = eFMMC_OPEN_WHEEL_TEST
		EDIT_OPEN_WHEEL_TEST_MENU(sFMMCmenu, sFMMCendStage, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_OVERRIDE
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = POS_OVERRIDE_USE_OVERRIDE
			IF IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
				TOGGLE_MENU_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN)
				IF NOT IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN)
					SET_OVERRIDE_POSITION_COORDS(sFMMCmenu, <<0,0,0>>)
				ENDIF
			ELSE
				TOGGLE_MENU_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN_SECONDARY)
				IF NOT IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN_SECONDARY)
					SET_OVERRIDE_POSITION_COORDS(sFMMCmenu, <<0,0,0>>)
				ENDIF
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = efmmc_IPL_LIST
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) != IPL_YACHT
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, g_FMMC_STRUCT.iIPLOptions, GET_CREATOR_MENU_SELECTION(sFMMCmenu))
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_CUSTOM
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = BASIC_VEHICLE_MENU_LIBRARY
			EDIT_CREATOR_VEHICLE_LIBRARY_MENU_ITEM(sFMMCMenu, sFMMCmenu.iVehicleLibrary, sFMMCMenu.iVehicleType, iChangeValue)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = BASIC_VEHICLE_MENU_CREATE
			IF sFMMCMenu.iVehicleLibrary = VEHICLE_LIBRARY_RACE_PED
				IF FMMC_IS_ROCKSTAR_DEV()
				OR g_sMPTunables.bTR_RACE_CREATOR_BEAST_TRANSFORM
					EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iVehicleType, iChangeValue, 2)
				ELSE
					IF sFMMCmenu.iVehicleType != 0
						sFMMCmenu.iVehicleType = 0
					ENDIF
				ENDIF
			ELSE
				EDIT_CREATOR_VEHICLE_TYPE_MENU_ITEM(sFMMCMenu, sFMMCmenu.iVehicleLibrary, sFMMCMenu.iVehicleType, iChangeValue)
			ENDIF
		ENDIF
		IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
		OR sFMMCMenu.iSelectedEntity = 0
			DELETE_STARTING_GRID_VEHICLES()
		ELSE
			DELETE_CHECKPOINT_RESPAWN_VEHICLES()
		ENDIF
		SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PICKUP_BASE
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 0
			sFMMCmenu.iCurrentEntitySelection[CREATION_TYPE_WEAPON_LIBRARY] = sFMMCmenu.iWepLibrary
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentEntitySelection[CREATION_TYPE_WEAPON_LIBRARY], iChangeValue, FMMC_VEH_WEAPON_LIBRARY_MAX)
			CHANGE_WEAPON_LIBRARY(sFMMCmenu, sWepStruct, sFMMCmenu.iCurrentEntitySelection[CREATION_TYPE_WEAPON_LIBRARY], FALSE)
			sFMMCMenu.iWepClips = 0// Assuming that the first subtype in every category returns false for DOES_MENU_WEAPON_DEFINE_CLIPS
			sWepStruct.iNumberOfClips = sFMMCMenu.iWepClips
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 1
			IF sFMMCmenu.iWepLibrary = FMMC_VEH_WEAPON_LIBRARY_GUNS
				iMaximum = FMMC_MAX_NUM_VEH_GUNS
			ELIF sFMMCmenu.iWepLibrary = FMMC_VEH_WEAPON_LIBRARY_THROWN
				iMaximum = FMMC_MAX_NUM_VEH_THROWN
			ELIF sFMMCmenu.iWepLibrary = FMMC_VEH_WEAPON_LIBRARY_SPECIAL
				IF IS_BOAT_RACE_CREATOR()
					iMaximum = FMMC_MAX_NUM_VEH_SPECIAL - 1
				ELSE
					IF FMMC_IS_ROCKSTAR_DEV()
						iMaximum = FMMC_MAX_NUM_VEH_SPECIAL+4
					ELSE
						IF g_FMMC_STRUCT.iRaceMode = ciRACE_SUB_TYPE_GTA
						AND NOT IS_PUBLIC_ARENA_CREATOR()
							iMaximum = FMMC_MAX_NUM_VEH_SPECIAL+1
						ELSE
							iMaximum = FMMC_MAX_NUM_VEH_SPECIAL
						ENDIF
					ENDIF
				ENDIF
			ENDIF
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentEntitySelection[CREATION_TYPE_WEAPONS], iChangeValue, iMaximum)
			CHANGE_WEAPON_TYPE(sFMMCmenu, sWepStruct, sFMMCmenu.iCurrentEntitySelection[CREATION_TYPE_WEAPONS], FALSE, iChangeValue > 0, iMaximum)
			sFMMCMenu.iWepClips = MENU_WEAPON_DEFAULT_CLIPS(sFMMCMenu)
			sWepStruct.iNumberOfClips = sFMMCMenu.iWepClips
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 2
			DEAL_WITH_CAMERA_SWITCH_SELECTION(iChangeValue > 0)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 3
			IF DOES_MENU_WEAPON_DEFINE_CLIPS(sFMMCMenu)
				iMaximum = MENU_WEAPON_MAXIMUM_CLIPS(sFMMCMenu)
				iChangeValue *= MENU_WEAPON_CLIPS_CHANGEVALUE(sFMMCMenu)
				EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCMenu.iWepClips, iChangeValue, iMaximum + 1)
				sWepStruct.iNumberOfClips = sFMMCMenu.iWepClips
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PHOTO_CAM_BASE
		EDIT_PHOTO_CAM_BASE_MENU(sFMMCMenu, sFMMCendStage)
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_ZONES_BASE
		IF FMMC_IS_ROCKSTAR_DEV()
			EDIT_ZONE_BASE_MENU(sFMMCMenu, sCurrentVarsStruct, sFMMCendStage, iChangeValue)
		ENDIF
		
	ELIF sFMMCmenu.sActiveMenu = eFMMC_ZONE_TYPE_SPECIFIC_OPTIONS
		EDIT_ZONE_TYPE_SPECIFIC_OPTIONS_MENU(sFMMCMenu, sFMMCendStage, iChangeValue)
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PUBLIC_ZONES
		EDIT_PUBLIC_ZONE_PLACEMENT_OPTIONS(sFMMCmenu, sFMMCendStage, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_RACE_CREATOR_RECORDINGS
		EDIT_RECORD_PATH_MENU(iChangeValue)	
	ELIF sFMMCmenu.sActiveMenu = efMMC_WORLD_PROPS
		EDIT_WORLD_PROPS_BASE_MENU(sFMMCendStage, sFMMCMenu, iChangeValue)
	
		IF FMMC_IS_ROCKSTAR_DEV()
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = WORLD_PROPS_UNSELECTED_CYCLE_PROPS
				DEAL_WITH_CAMERA_SWITCH_SELECTION(iChangeValue > 0)
			ENDIF
		ELSE
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = FIXTURE_REMOVAL__CYCLE
				DEAL_WITH_CAMERA_SWITCH_SELECTION(iChangeValue > 0)
			ENDIF
		ENDIF
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PROP_SIGN_TRIGGER_OPTIONS
		EDIT_SIGN_TRIGGER_OPTIONS_MENU(iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_SOUND_TRIGGER_OPTIONS
		EDIT_SOUND_TRIGGER_OPTIONS_MENU(iChangeValue)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE
		mnTemp = GET_CREATOR_PROP_MODEL(sFMMCMenu.iPropLibrary, sFMMCMenu.iPropType)
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_LIBRARY
			CLEAR_LONG_BITSET(sCurrentVarsStruct.iTooManyEntities)
			CHANGE_PROP_LIBRARY(sFMMCmenu, iChangeValue)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_CREATE
			CHANGE_PROP_TYPE(sFMMCmenu, iChangeValue)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_DRAW_PROP_NUMS
			IF FMMC_IS_ROCKSTAR_DEV()
				EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iCreatorInfoBitset, ciCIB_DRAW_PROP_NUMBERS)
			ENDIF
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_SET_INVISIBLE
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropBitSet, ciFMMC_PROP_SetInvisible)
		ENDIF
		IF NOT IS_STUNT_LIBRARY(sFMMCMenu.iPropLibrary)
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ROTATION_TYPE
				IF (NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround) OR FMMC_IS_ROCKSTAR_DEV())
				AND IS_PROP_SUITABLE_FOR_ROTATION(mnTemp,sFMMCMenu.bPropSnapped)
					CHANGE_FREE_ROTATION_AXIS(sFMMCmenu, iChangeValue, sPropStruct.viCoronaObj)
					PRINTLN("[LH] CHANGE_FREE_ROTATION_AXIS non-stunt")
				ENDIF
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_STACKING
				IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
					EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_STACK)
					REFRESH_MENU(sFMMCmenu)
				ENDIF
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_SNAPPING
			AND (FMMC_IS_ROCKSTAR_DEV() AND sFMMCmenu.iPropLibrary = PROP_LIBRARY_TEMPLATES)
				EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_ACTIVE)
				ENSURE_A_SNAP_MODE_IS_ACTIVE(sFMMCmenu)
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iMenuLengthForSnappingOptions
			AND (sFMMCMenu.iPropLibrary = PROP_LIBRARY_TEMPLATES)
				IF FMMC_IS_ROCKSTAR_DEV()
					EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_ACTIVE)
					ENSURE_A_SNAP_MODE_IS_ACTIVE(sFMMCmenu)
				ENDIF		
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iMenuLengthForSnappingEntity
			AND (sFMMCMenu.iPropLibrary = PROP_LIBRARY_TEMPLATES)
				IF FMMC_IS_ROCKSTAR_DEV()
					EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropSnapParentEntity, iChangeValue, GET_NUMBER_OF_PROPS_IN_SAVED_TEMPLATE(sFMMCmenu.iProptype), -1)
				ENDIF
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_COLOUR 
			AND NOT g_sMPTunables.bDisable_Prop_Colour
				MODEL_NAMES mnProp = GET_CREATOR_PROP_MODEL(sFMMCMenu.iPropLibrary, sFMMCMenu.iPropType)
				IF CAN_SET_MODEL_TINT(mnProp)
					INT i
					
					REPEAT MAX_COLOUR_PALETTE i
						EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropColour, iChangeValue, MAX_COLOUR_PALETTE)
						
						IF IS_PROP_COLOUR_VALID(mnProp, sFMMCmenu.iPropColour)
							BREAKLOOP
						ENDIF
					ENDREPEAT
				ENDIF
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = GET_CORRECT_CYCLE_PROPS_OPTION(sFMMCmenu)
				DEAL_WITH_CAMERA_SWITCH_SELECTION(iChangeValue > 0)
			ENDIF
		ELSE
			MODEL_NAMES mnProp = GET_CREATOR_PROP_MODEL(sFMMCMenu.iPropLibrary, sFMMCMenu.iPropType)
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_COLOUR AND NOT g_sMPTunables.bDisable_Prop_Colour
				
				IF sFMMCMenu.iPropLibrary = PROP_LIBRARY_STUNT_NEON_TUBE
					CHANGE_PROP_TYPE(sFMMCmenu, iChangeValue*PROP_LIBRARY_STUNT_NEON_TUBE_TYPES)
					REFRESH_MENU(sFMMCmenu)
				ELSE
					INT i
					
					REPEAT MAX_COLOUR_PALETTE i
						EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropColour, iChangeValue, MAX_COLOUR_PALETTE)
						
						IF IS_PROP_COLOUR_VALID(mnProp, sFMMCmenu.iPropColour)
							BREAKLOOP
						ENDIF
					ENDREPEAT
				ENDIF
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_ROTATION_TYPE
				IF (NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround) OR FMMC_IS_ROCKSTAR_DEV())
				AND IS_PROP_SUITABLE_FOR_ROTATION(mnTemp,sFMMCMenu.bPropSnapped)
					CHANGE_FREE_ROTATION_AXIS(sFMMCmenu, iChangeValue, sPropStruct.viCoronaObj)
					PRINTLN("[LH] CHANGE_FREE_ROTATION_AXIS stunt")
				ENDIF
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_STACKING
				IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
					EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_STACK)
					REFRESH_MENU(sFMMCmenu)
				ENDIF
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iMenuLengthForPressurePad
			AND IS_THIS_MODEL_A_TRAP_PRESSURE_PAD(mnProp)
				EDIT_PRESSUREPAD_TRAP_SELECTION_MENU_ITEM(sFMMCendStage, sFMMCMenu, iChangeValue)
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iMenuLengthForPressurePadDelay
			AND sFMMCMenu.iObjectPressurePadIndex >= 0
				EDIT_TRAP_PRESSUREPAD_DELAY_MENU_ITEM(sFMMCMenu, sFMMCendStage, iChangeValue)
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iPropTurretTower_MenuPos
				EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iPropBitSet2,  ciFMMC_PROP2_UseAsTurret)
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iPropTurretTower_Heading
				EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCMenu.fTurretHeading, TO_FLOAT(iChangeValue)*5, 365.0, 0.0)
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SHARED_SNAPPING
				IF IS_STUNT_TRACK_LIBRARY(sFMMCMenu.iPropLibrary)
				OR IS_SNAPPABLE_STUNT_PROP(mnProp)
				OR (FMMC_IS_ROCKSTAR_DEV() AND sFMMCmenu.iPropLibrary = PROP_LIBRARY_TEMPLATES)
					EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_ACTIVE)
					ENSURE_A_SNAP_MODE_IS_ACTIVE(sFMMCmenu)
				ENDIF
			ELIF sFMMCmenu.iPropLibrary = PROP_LIBRARY_STUNT_SPECIAL
				IF mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("PROP_FLARE_01"))
				OR mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("ind_prop_firework_01"))
				OR mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("ind_prop_firework_03"))
					IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_ST_FLARE_PLAYERS AND NOT g_sMPTunables.bDisable_Fireworks_players_to_trigger_for
						EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iPropBitSet,  ciFMMC_PROP_TriggerForAllRacers)
					ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_ST_FLARE_LAPS AND NOT g_sMPTunables.bDisable_Fireworks_Laps_to_Trigger_on
						EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCMenu.iPropBitSet,  ciFMMC_PROP_TriggerOnEachLap)
					ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_ST_FLARE_RADIUS
						IF sFMMCmenu.iPropEffectSubType = ciSTUNT_FIREWORK_VFX_SMOKE
							EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.fPTFXTriggerRadius, 0.0, 1000.0,FALSE,1.0, 30.0, 2)
						ELSE
							EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.fPTFXTriggerRadius, 1.0, 1000.0,FALSE,1.0, 30.0, 2)
						ENDIF
					ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_ST_FLARE_SUB_TYPE
						
						IF sFMMCmenu.iPropEffectSubType != ciSTUNT_FIREWORK_VFX_SMOKE
						AND sFMMCmenu.fPTFXTriggerRadius < 1.0
							sFMMCmenu.fPTFXTriggerRadius = 1.0
						ENDIF
						
						EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropEffectSubType, iChangeValue, ciSTUNT_FIREWORK_VFX_MAX, 0)
					ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_ST_FLARE_COLOUR
						EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropColouring, iChangeValue, ciHUD_COLOUR_MAX -1)
					ENDIF
					
				ELIF mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_race_tannoy"))
					IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iAlarmTypePos
						EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iAlarmSound, iChangeValue, 12)
						DEAL_WITH_CHANGING_STUNT_ALARM_PREVIEW(sFMMCmenu, TRUE)
					ENDIF	
				ENDIF
			ENDIF
			IF IS_SPEED_BOOST_PROP(mnProp)
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCmenu.iSpeedBoostPropMenuPosition
					EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSpeedBoostAmount, iChangeValue, 6, 1, TRUE)
				ENDIF		
			ENDIF
			IF mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_track_SlowDown"))
			OR mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_track_SlowDown_T1"))
			OR mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_track_SlowDown_T2")) 
			OR IS_PROP_CAPABLE_OF_SLOW_DOWN(mnProp)
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCmenu.iSpeedBoostPropMenuPosition
					EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSpeedBoostAmount, iChangeValue, 4, 1, TRUE)
				ENDIF		
			ENDIF			
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = GET_CORRECT_CYCLE_PROPS_OPTION(sFMMCmenu)
				DEAL_WITH_CAMERA_SWITCH_SELECTION(iChangeValue > 0)
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PROP_ADVANCED_OPTIONS
		SWITCH GET_CREATOR_MENU_SELECTION(sFMMCmenu)
			CASE PROP_ADVANCED_MENU_LOCK_DELETE
				EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropBitSet, ciFMMC_PROP_Lock_Delete)
			BREAK
			
			CASE PROP_ADVANCED_MENU_LEVEL_OF_DETAIL
				EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iLODDistance, iChangeValue * 15, 5000)
			BREAK
			
			CASE PROP_ADVANCED_MENU_NO_COLLISION
				EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropBitSet2, ciFMMC_PROP2_NoCollision)
			BREAK
		ENDSWITCH		
	ELIF sFMMCmenu.sActiveMenu = eFMMC_GENERIC_OVERRIDE_POSITION
		SWITCH sFMMCmenu.iEntityCreation
			CASE CREATION_TYPE_PROPS
				EDIT_GENERIC_OVERRIDE_POSITION_MENU(sFMMCmenu, sFMMCendStage, CURRENTLY_USING_FMMC_OVERRIDE_POSITION(sFMMCmenu), sFMMCMenu.iPropBitset2, ciFMMC_PROP2_Clamp_X_Override_Value, ciFMMC_PROP2_Clamp_Y_Override_Value, ciFMMC_PROP2_Clamp_Z_Override_Value)
			BREAK
			DEFAULT
				INT iDummyBS
				EDIT_GENERIC_OVERRIDE_POSITION_MENU(sFMMCmenu, sFMMCendStage, CURRENTLY_USING_FMMC_OVERRIDE_POSITION(sFMMCmenu), iDummyBS)
			BREAK
		ENDSWITCH
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_GENERIC_OVERRIDE_ROTATION
		EDIT_GENERIC_OVERRIDE_ROTATION_MENU(sFMMCmenu, sFMMCendStage, CURRENTLY_USING_FMMC_OVERRIDE_ROTATION(sFMMCmenu))
		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_SNAPPING_OPTIONS
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SNAPPING_PROXIMITY
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_PROXIMITY)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SNAPPING_TRIGGERED
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_TRIGGERED)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SNAPPING_CHAIN
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_CHAIN)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SNAPPING_OVERRIDE
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_OVERRIDES)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_SNAPPING_ANGLE
			//Sets the angle to 0 first if it's currently -1
			IF sFMMCmenu.iCustomSnapRotationAngle = -1
				EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCustomSnapRotationAngle, 1, 0, 0, FALSE)
			ENDIF
			
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCustomSnapRotationAngle, iChangeValue * ciFMMC_SnapRotationAngleIncrement, 270, 0, FALSE)
			
			//Sets the angle to -1 if it's been set to 0
			IF sFMMCmenu.iCustomSnapRotationAngle = 0
				EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCustomSnapRotationAngle, -1, -1, -1, FALSE)
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFMMC_OFFSET_POSITION
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_USE_OFFSET
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_USE_POSITION_OFFSET)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_FREE_CAMERA
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_USE_FREE_CAMERA)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_LOCK_POSITION
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_LOCK_POSITION)
		ENDIF
		IF IS_BIT_SET(sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_USE_POSITION_OFFSET)
			IF IS_DISABLED_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_RLEFT)
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_X
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetPosition.x, -100.0, 100.0, FALSE, 0.2, 30.0, 2)
				ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_Y
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetPosition.y, -100.0, 100.0, FALSE, 0.2, 30.0, 2)
				ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_Z
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetPosition.z, -100.0, 100.0, FALSE, 0.2, 30.0, 2)
				ENDIF
			ELSE
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_X
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetPosition.x, -100.0, 100.0, FALSE, 0.01, 1.0, 0.01)
				ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_Y
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetPosition.y, -100.0, 100.0, FALSE, 0.01, 1.0, 0.01)
				ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_Z
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetPosition.z, -100.0, 100.0, FALSE, 0.01, 1.0, 0.01)
				ENDIF
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFMMC_OFFSET_ROTATION
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_USE_OFFSET
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_USE_ROTATION_OFFSET)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_FREE_CAMERA
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_USE_FREE_CAMERA)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_LOCK_POSITION
			EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_LOCK_ROTATION)
		ENDIF
		IF IS_BIT_SET(sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_USE_ROTATION_OFFSET)
			IF IS_DISABLED_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_RLEFT)
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_X
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetRotation.x, 0.0, 360.0, TRUE, 0.5, 60.0, 2)
				ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_Y
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetRotation.y, 0.0, 360.0, TRUE, 0.5, 60.0, 2)
				ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_Z
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetRotation.z, 0.0, 360.0, TRUE, 0.5, 60.0, 2)
				ENDIF
			ELSE
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_X
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetRotation.x, 0.0, 360.0, TRUE, 0.05, 5.0, 0.01)
				ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_Y
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetRotation.y, 0.0, 360.0, TRUE, 0.05, 5.0, 0.01)
				ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PROP_MENU_OFFSET_Z
					EDIT_FLOAT_VALUE_WITH_TIME_BASED_ACCELERATION(sCurrentVarsStruct.bResetEntityCreationMenuASAP, sFMMCmenu, sFMMCmenu.vOffsetRotation.z, 0.0, 360.0, TRUE, 0.05, 5.0, 0.01)
				ENDIF
			ENDIF
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_DYNOPROP_BASE
		mnTemp = GET_CREATOR_PROP_MODEL(sFMMCMenu.iPropLibrary, sFMMCMenu.iPropType)
		
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = DYNOPROP_MENU_CATEGORY
			CLEAR_LONG_BITSET(sCurrentVarsStruct.iTooManyEntities)
			CHANGE_PROP_LIBRARY(sFMMCmenu, iChangeValue)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = DYNOPROP_MENU_TYPE
			CHANGE_PROP_TYPE(sFMMCmenu, iChangeValue)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = DYNOPROP_MENU_ROTATION_TYPE
			IF (NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround) OR FMMC_IS_ROCKSTAR_DEV())
			AND IS_PROP_SUITABLE_FOR_ROTATION(mnTemp,sFMMCMenu.bPropSnapped)
				CHANGE_FREE_ROTATION_AXIS(sFMMCmenu, iChangeValue, sDynoPropStruct.viCoronaObj)
				PRINTLN("[LH] CHANGE_FREE_ROTATION_AXIS (Dynoprop)")
			ENDIF
			
		ELIF (GET_CREATOR_MENU_SELECTION(sFMMCmenu) = DYNOPROP_MENU_COLOUR
		AND NOT g_sMPTunables.bDisable_Prop_Colour 
		AND DOES_PROP_HAVE_EXTRA_COLOURS(mnTemp))	//colour changing
			INT i
			
			REPEAT MAX_COLOUR_PALETTE i
				EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCmenu.iPropColour, iChangeValue, MAX_COLOUR_PALETTE)
				
				IF IS_PROP_COLOUR_VALID(mnTemp, sFMMCmenu.iPropColour)
					BREAKLOOP
				ENDIF
			ENDREPEAT
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = (sFMMCMenu.iCurrentMenuLength - 1)
			DEAL_WITH_CAMERA_SWITCH_SELECTION(iChangeValue > 0)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iTrapProximityOptionIndex
			EDIT_TRAP_PROXIMITY_SETTING_MENU_ITEM(sFMMCmenu, sFMMCendStage, iChangeValue)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iTrapRespawnTimeIndex
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCMenu.iTrapRespawnTime, iChangeValue, 30, -1)
			
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iPropSpawnLapOptionIndex
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCMenu.iPropSpawnLap, iChangeValue, ciRC_MAX_TYPE_NUM_LAPS, 0)
		ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iPropCleanUpOptionIndex
			EDIT_CREATOR_INT_MENU_ITEM(sFMMCendStage, sFMMCMenu.iPropCleanUpLap, iChangeValue, ciRC_MAX_TYPE_NUM_LAPS, 0)
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
		BOOL bSecondaryStartCheckpointAllowed = IS_SECONDARY_START_CHECKPOINT_ALLOWED() AND NOT IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
		
		IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
		OR (sFMMCMenu.iSelectedEntity = 0 AND NOT bSecondaryStartCheckpointAllowed)
			EDIT_STARTING_GRID_OPTIONS_MENU(iChangeValue)
		ELSE
			EDIT_CHECKPOINT_OPTIONS_MENU(iChangeValue)
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = efmmc_CHECKPOINT_DEV_OPTIONS
		EDIT_DEV_CHECKPOINT_OPTIONS_MENU(iChangeValue)		
	ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_ASS_VECTOR
		FLOAT fIncrement = TO_FLOAT(iChangeValue) * 0.1
		IF IS_DISABLED_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_RUP)
			fIncrement = TO_FLOAT(iChangeValue) * 0.5
		ENDIF
		IF (sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
			SWITCH GET_CREATOR_MENU_SELECTION(sFMMCmenu)
				CASE CHECKPOINT_ASS_VECTOR_X
					EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary.X, fIncrement, 100.0, -100.0)
				BREAK
				CASE CHECKPOINT_ASS_VECTOR_Y
					IF NOT IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT_SECONDARY)
						EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary.Y, fIncrement, 100.0, -100.0)
					ENDIF
				BREAK
				CASE CHECKPOINT_ASS_VECTOR_Z
					EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary.Z, fIncrement, 100.0, -100.0)
				BREAK
				CASE CHECKPOINT_ASS_VECTOR_PURPOSE
					EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT_SECONDARY)
				BREAK
			ENDSWITCH
		ELSE
			SWITCH GET_CREATOR_MENU_SELECTION(sFMMCmenu)
				CASE CHECKPOINT_ASS_VECTOR_X
					EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.vCurrentCheckpointArrowDirectionOverride.X, fIncrement, 360.0, -360.0)
				BREAK
				CASE CHECKPOINT_ASS_VECTOR_Y
					IF NOT IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT)
						EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.vCurrentCheckpointArrowDirectionOverride.Y, fIncrement, 360.0, -360.0)
					ENDIF
				BREAK
				CASE CHECKPOINT_ASS_VECTOR_Z
					EDIT_CREATOR_FLOAT_MENU_ITEM(sFMMCendStage, sFMMCMenu, sFMMCmenu.vCurrentCheckpointArrowDirectionOverride.Z, fIncrement, 360.0, -360.0)
				BREAK
				CASE CHECKPOINT_ASS_VECTOR_PURPOSE
					EDIT_CREATOR_BITSET_MENU_ITEM(sFMMCendStage, sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT)
				BREAK
			ENDSWITCH
		ENDIF
	ELIF sFMMCmenu.sActiveMenu = eFmmc_UNIT_BASE
		EDIT_UNIT_BASE_OPTIONS(sFMMCMenu, sFMMCendStage, iChangeValue, sUnitStruct)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_UNIT_VEH_SETUP
		EDIT_UNIT_VEHICLE_OPTIONS(sFMMCMenu, sFMMCendStage, iChangeValue, sUnitStruct)
	ELIF sFMMCmenu.sActiveMenu = eFmmc_UNIT_PED
		EDIT_UNIT_PED_OPTIONS(sFMMCMenu, sFMMCendStage, iChangeValue)	
	ELIF sFMMCmenu.sActiveMenu = eFmmc_SHARED_AMBIENT_OPTIONS
		EDIT_SHARED_AMBIENT_OPTIONS_MENU(sFMMCMenu, sFMMCendStage, iChangeValue)
	ELIF sFMMCmenu.sActiveMenu != eFmmc_RC_SELECT_CLASSES
		//Set options
		sFMMCendStage.bMajorEditOnLoadedMission = TRUE
		EDIT_MISSION_DETAILS_MENU(sFMMCmenu, sFMMCendStage, iChangeValue > 0, GET_CREATOR_MENU_SELECTION(sFMMCmenu), sFMMCmenu.iOptionsMenuBitSet)
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_DEFAULT_VEHICLE
			mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
			PRINTLN(" - 13 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
		ENDIF
		MAINTAIN_POINT_TO_POINT_OPTION()
		//Changing grid size option
		IF IS_BIT_SET(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_GRID_TYPE)
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_GRID_TYPE
				SET_GRID_TYPE_VEHICLE_BITS(sFMMCmenu, FALSE)
				CHECK_VALID_CLASSES(sFMMCmenu)
				SET_BIT(iLocalBitSet,bMakeNewGridNeeded)
			ENDIF
		ENDIF
	 //Add above this ELIF not below it!
	ELSE
		EXIT
	ENDIF
	
	RESET_UP_BUTTON_HELP()
	REFRESH_MENU(sFMMCMenu)
	
ENDPROC

FUNC BOOL DEAL_WITH_SKIPPING_EMPTY_OPTIONS(INT iDirection)
	INT iSavedSelection = GET_CREATOR_MENU_SELECTION(sFMMCmenu)
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) > sFMMCmenu.iCurrentMenuLength-1
		SET_CREATOR_MENU_SELECTION(sFMMCmenu, 0)
	ENDIF
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) < 0
		SET_CREATOR_MENU_SELECTION(sFMMCmenu, sFMMCmenu.iCurrentMenuLength - 1)
	ENDIF
	
	IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_PATH_RECORDING
		AND NOT IS_PATH_RECORDING_AVAILABLE()
			PRINTLN("DEAL_WITH_SKIPPING_EMPTY_OPTIONS - Skipping OPTION_RACE_PATH_RECORDING")
			SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu) + iDirection)
			RETURN TRUE
		ENDIF
		
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_ARENA_VARIATIONS
		AND NOT CONTENT_IS_USING_ARENA()
			PRINTLN("DEAL_WITH_SKIPPING_EMPTY_OPTIONS - Skipping OPTION_RACE_ARENA_VARIATIONS")
			SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu) + iDirection)
			RETURN TRUE
		ENDIF
		
		IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_VEHICLE_CLASS
		AND CONTENT_IS_USING_ARENA()
			PRINTLN("DEAL_WITH_SKIPPING_EMPTY_OPTIONS - Skipping OPTION_RACE_VEHICLE_CLASS")
			SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu) + iDirection)
			RETURN TRUE
		ENDIF
	ENDIF

	IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
	
		BOOL bSelectingArenaProps = GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ARENA_PRO_MENU_ITEM_RACE
		
		IF g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_AIR_P2P
		OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_AIR
			bSelectingArenaProps = GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ARENA_PRO_MENU_ITEM_RACE
		ENDIF
		
		IF bSelectingArenaProps
		AND NOT CONTENT_IS_USING_ARENA()
		AND NOT FMMC_IS_ROCKSTAR_DEV()
			PRINTLN("DEAL_WITH_SKIPPING_EMPTY_OPTIONS - Skipping ARENA_PRO_MENU_ITEM_RACE | iDirection: ", iDirection)
			SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu) + iDirection)
			RETURN TRUE
		ENDIF
		
		IF g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_BOAT_P2P
		OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_BOAT
		OR IS_PUBLIC_ARENA_CREATOR()
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = HID_MENU_ITEM_RACE - 1
			AND NOT FMMC_IS_ROCKSTAR_DEV()
				PRINTLN("DEAL_WITH_SKIPPING_EMPTY_OPTIONS - Skipping HID_MENU_ITEM_RACE | iDirection: ", iDirection)
				SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu) + iDirection)
				RETURN TRUE
			ENDIF
		ENDIF
	ENDIF
	
	IF g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_AIR_P2P
	OR g_FMMC_STRUCT.iRaceType =  FMMC_RACE_TYPE_AIR
	OR IS_TRANSFORM_RACE()
	OR IS_TARGET_ASSAULT_RACE()
	OR IS_PUBLIC_ARENA_CREATOR()
	
		IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
		AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PPU_MENU_ITEM_RACE
			IF ARE_STUNT_PROPS_AND_FEATURES_ALLOWED()
				SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu) + iDirection)
				RETURN TRUE
			ELSE
				SET_CREATOR_MENU_SELECTION(sFMMCmenu, MAP_MENU_ITEM_RACE)
				RETURN TRUE
			ENDIF
		ENDIF
		
		IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
		AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = STU_MENU_ITEM_RACE
		AND NOT IS_TRANSFORM_RACE()
		AND NOT IS_TARGET_ASSAULT_RACE()
		AND NOT IS_PUBLIC_ARENA_CREATOR()
			IF ARE_STUNT_PROPS_AND_FEATURES_ALLOWED()
				SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu) + iDirection)
				RETURN TRUE
			ELSE
				SET_CREATOR_MENU_SELECTION(sFMMCmenu, CHP_MENU_ITEM_RACE)
				RETURN TRUE
			ENDIF
		ENDIF
//		IF sFMMCmenu.sActiveMenu = eFmmc_RACE_DELETE_BASE
//		AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 2
//			SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu) + iDirection)
//		ENDIF
		IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
		AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = HID_MENU_ITEM_RACE
		AND NOT IS_TRANSFORM_RACE()
		AND NOT FMMC_IS_ROCKSTAR_DEV()
			SET_CREATOR_MENU_SELECTION(sFMMCmenu, CHP_MENU_ITEM_RACE)
			RETURN TRUE
		ENDIF
	ENDIF
	IF g_FMMC_STRUCT.bMissionIsPublished
		IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU
		AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TOP_MENU_SAVE
			SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu) + iDirection)
			
		ENDIF
	ENDIF
	
	IF sFMMCmenu.sActiveMenu = eFmmc_RC_SELECT_CLASSES
		INT iStart, i
		iStart = GET_CREATOR_MENU_SELECTION(sFMMCmenu)
		PRINTLN("UP/DOWN IN THE CLASS MENU")
		PRINTLN("iStart = ", iStart)
		PRINTLN("MAX IN CLASS = ", GET_SELECTION_MAX_VEHICLE_CLASS(g_FMMC_STRUCT.iRaceType))
		IF iDirection > 0	
			PRINTLN("Direction = Downwards")
			FOR i = iStart to GET_SELECTION_MAX_VEHICLE_CLASS(g_FMMC_STRUCT.iRaceType)
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = i
					PRINTLN("i = ", i)
					IF NOT IS_BIT_SET(sFMMCmenu.iClassActive, i)
						SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu)+1)
						PRINTLN("NOT AVAILABLE = ", i, " move on to item ", GET_CREATOR_MENU_SELECTION(sFMMCmenu))
						IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) > sFMMCmenu.iCurrentMenuLength - 1
							SET_CREATOR_MENU_SELECTION(sFMMCmenu, 0)
							i = 0
							PRINTLN("GREATER THAN MAX. i = ", i, " move on to item ", GET_CREATOR_MENU_SELECTION(sFMMCmenu))
						ENDIF
					ENDIF
				ENDIF
			ENDFOR
		ELSE
			PRINTLN("Direction = Upwards")
			FOR i = -iStart TO 0
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = -i
				AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) <= GET_SELECTION_MAX_VEHICLE_CLASS(g_FMMC_STRUCT.iRaceType)
					PRINTLN("i = ", i)
					IF NOT IS_BIT_SET(sFMMCmenu.iClassActive, -i)
						SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu)-1)
						PRINTLN("NOT AVAILABLE = ", i, " move on to item ", GET_CREATOR_MENU_SELECTION(sFMMCmenu))
						IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) < 0
							SET_CREATOR_MENU_SELECTION(sFMMCmenu, sFMMCmenu.iCurrentMenuLength - 1)
							i = -(sFMMCmenu.iCurrentMenuLength - 1)
							PRINTLN("GREATER THAN MAX. i = ", i, " move on to item ", GET_CREATOR_MENU_SELECTION(sFMMCmenu))
						ENDIF
					ENDIF
				ENDIF
			ENDFOR
		ENDIF
	ENDIF
	
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) > sFMMCmenu.iCurrentMenuLength-1
		SET_CREATOR_MENU_SELECTION(sFMMCmenu, 0)
	ENDIF
	IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) < 0
		SET_CREATOR_MENU_SELECTION(sFMMCmenu, sFMMCmenu.iCurrentMenuLength - 1)
	ENDIF
	
	IF SHOULD_CURRENT_SELECTION_BE_SKIPPED(sFMMCmenu)
		SKIP_EMPTY_OPTION(sFMMCmenu, iDirection)
		RETURN TRUE
	ENDIF
	
	IF iSavedSelection != GET_CREATOR_MENU_SELECTION(sFMMCmenu)
		PRINTLN("PD DEAL_WITH_SKIPPING_EMPTY_OPTIONS - skipped from ", iSavedSelection, " to ", GET_CREATOR_MENU_SELECTION(sFMMCmenu) )
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

PROC HANDLE_MOUSE_ENTITY_SELECTION_CANCEL_AND_SWITCH(eFMMC_MENU_ENUM itemMenu, INT iNewItemIndex, INT iMaxItems)
	// cancel out of stuff
	CANCEL_ENTITY_CREATION(sFMMCmenu.iEntityCreation) 		
	IF sFMMCMenu.iSelectedEntity != -1	
		sFMMCMenu.iSelectedEntity = -1
	ENDIF

	// force the menu to be the one that we want
	GO_TO_MENU(sFMMCMenu, sFMMCdata, itemMenu)
	REFRESH_MENU(sFMMCMenu)

	// instead of looping through until the switch cam increases we force it
	sFMMCmenu.iSwitchCam = iNewItemIndex - 1
	DEAL_WITH_CAMERA_SWITCH_SELECTION(TRUE)
	SET_CURSOR_POSITION(0.5, 0.5)
	PLAY_SOUND_FRONTEND(-1, "NAV_UP_DOWN", GET_SOUND_SET_FROM_CREATOR_TYPE())
	
	UNUSED_PARAMETER(iMaxItems)
ENDPROC

PROC HANDLE_MOUSE_ENTITY_SELECTION(BOOL bTesting = FALSE)

	BOOL bMouseOverCorona = FALSE
	
	IF NOT FMMC_DO_HANDLE_MOUSE_SELECTION_CHECK(sFMMCmenu, sCurrentVarsStruct, bMouseOverCorona, bTesting)
		EXIT
	ENDIF
	
	FP_FMMC_MOUSE_ENTITY_SELECT_HANDLER funcPtr = &HANDLE_MOUSE_ENTITY_SELECTION_CANCEL_AND_SWITCH
	
	// check objects
	IF FMMC_HANDLE_MOUSE_DYNOPROP_SELECTION(sFMMCmenu, sDynoPropStruct, sCurrentVarsStruct, iLocalBitSet, funcPtr)
		EXIT
	ENDIF
	
	IF FMMC_HANDLE_MOUSE_PROP_SELECTION(sFMMCmenu, sPropStruct, sCurrentVarsStruct, iLocalBitSet, funcPtr)
		EXIT
	ENDIF
	
	IF FMMC_HANDLE_MOUSE_SPAWN_POINT_SELECTION(sFMMCmenu, sPedStruct, sCurrentVarsStruct, iLocalBitSet, funcPtr)
		EXIT
	ENDIF
	
	IF FMMC_HANDLE_MOUSE_WEAPON_SELECTION(sFMMCmenu, sWepStruct, sCurrentVarsStruct, sInvisibleObjects, iLocalBitSet, funcPtr)
		EXIT
	ENDIF
	
	IF IS_AIR_RACE_CREATOR()
		IF FMMC_HANDLE_MOUSE_CHECKPOINT_SELECTION(sFMMCmenu, sCurrentVarsStruct, iLocalBitSet, funcPtr, DEFAULT, 8.0)
			EXIT
		ENDIF
	ELSE
		IF FMMC_HANDLE_MOUSE_CHECKPOINT_SELECTION(sFMMCmenu, sCurrentVarsStruct, iLocalBitSet, funcPtr)
			EXIT
		ENDIF	
	ENDIF
	
	IF (bMouseOverCorona = FALSE) AND NOT IS_CONTROL_PRESSED(FRONTEND_CONTROL, GET_CREATOR_CAMERA_ORBIT_TOGGLE_BUTTON())
		FMMC_SET_CURSOR_MAP_ACCEPT_BIT(sFMMCmenu, FALSE)
	ENDIF
ENDPROC

PROC DRAW_ARROW(VECTOR vStart, VECTOR vEnd, FLOAT fLineWidth = 0.5, FLOAT fArrowSize = 1.0)
	VECTOR vForward
	VECTOR vRight
	VECTOR vUp
	
	vForward = NORMALISE_VECTOR(vEnd - vStart)
	
	//Get Major Axis
	VECTOR vMajor = <<ABSF(vForward.X), ABSF(vForward.Y), ABSF(vForward.Z)>>
	
	IF vMajor.X > vMajor.Y AND vMajor.X > vMajor.Z
		vMajor = <<1, 0, 0>>
	ELIF vMajor.Y > vMajor.X AND vMajor.Y > vMajor.Z
		vMajor = <<0, 1, 0>>
	ELIF vMajor.Z > vMajor.X AND vMajor.Z > vMajor.Y
		vMajor = <<0, 0, 1>>
	ENDIF
	
	IF NOT ARE_VECTORS_EQUAL(vMajor, vForward)
		vRight = CROSS_PRODUCT(vMajor, vForward)
		
		vUp = CROSS_PRODUCT(vForward, vRight)
	ELSE
		IF ARE_VECTORS_EQUAL(vMajor, <<1, 0, 0>>)
			vRight = <<0, 0 - vForward.X, 0>>
			vUp = <<0, 0, 1>>
		ELIF ARE_VECTORS_EQUAL(vMajor, <<0, 1, 0>>)
			vRight = <<vForward.Y, 0, 0>>
			vUp = <<0, 0, 1>>
		ELIF ARE_VECTORS_EQUAL(vMajor, <<0, 0, 1>>)
			vRight = <<1, 0, 0>>
			vUp = <<0, -1, 0>>
		ENDIF
	ENDIF
	
	VECTOR vLineStartTop = vStart + (vUp * fLineWidth)
	VECTOR vLineStartLeft = vStart + ((vRight * -1.0) * fLineWidth)
	VECTOR vLineStartRight = vStart + (vRight * fLineWidth)
	
	VECTOR vLineEndTop = vEnd + (vUp * fLineWidth)
	VECTOR vLineEndLeft = vEnd + ((vRight * -1.0) * fLineWidth)
	VECTOR vLineEndRight = vEnd + (vRight * fLineWidth)
	
	VECTOR vLineArrowTop = vEnd + (vUp * fArrowSize)
	VECTOR vLineArrowLeft = vEnd + ((vRight * -1.0) * fArrowSize)
	VECTOR vLineArrowRight = vEnd + (vRight * fArrowSize)
	VECTOR vLineArrowPoint = vEnd + (vForward * fArrowSize)
	
	//Draw Line
	DRAW_POLY(vLineStartTop, vLineStartRight, vLineStartLeft, 255, 0, 0, 150)
	
	DRAW_POLY(vLineStartTop, vLineEndRight, vLineStartRight, 255, 0, 0, 150)
	DRAW_POLY(vLineStartTop, vLineEndTop, vLineEndRight, 255, 0, 0, 150)
	
	DRAW_POLY(vLineEndTop, vLineStartLeft, vLineEndLeft, 255, 0, 0, 150)
	DRAW_POLY(vLineEndTop, vLineStartTop, vLineStartLeft, 255, 0, 0, 150)
	
	DRAW_POLY(vLineStartLeft, vLineEndRight, vLineStartRight, 255, 0, 0, 150)
	DRAW_POLY(vLineStartLeft, vLineEndLeft, vLineEndRight, 255, 0, 0, 150)
	
	//Draw Point
	DRAW_POLY(vLineArrowTop, vLineArrowRight, vLineArrowLeft, 255, 0, 0, 150)
	
	DRAW_POLY(vLineArrowTop, vLineArrowPoint, vLineArrowRight, 255, 0, 0, 150)
	DRAW_POLY(vLineArrowTop, vLineArrowLeft, vLineArrowPoint, 255, 0, 0, 150)
	DRAW_POLY(vLineArrowLeft, vLineArrowPoint, vLineArrowRight, 255, 0, 0, 150)
	
	//Wireframe
	DRAW_LINE(vLineStartTop, vLineStartLeft, 255, 0, 0, 255)
	DRAW_LINE(vLineStartLeft, vLineStartRight, 255, 0, 0, 255)
	DRAW_LINE(vLineStartRight, vLineStartTop, 255, 0, 0, 255)
	
	DRAW_LINE(vLineStartTop, vLineEndTop, 255, 0, 0, 255)
	DRAW_LINE(vLineStartLeft, vLineEndLeft, 255, 0, 0, 255)
	DRAW_LINE(vLineStartRight, vLineEndRight, 255, 0, 0, 255)
	
	DRAW_LINE(vLineEndTop, vLineEndLeft, 255, 0, 0, 255)
	DRAW_LINE(vLineEndLeft, vLineEndRight, 255, 0, 0, 255)
	DRAW_LINE(vLineEndRight, vLineEndTop, 255, 0, 0, 255)
	
	DRAW_LINE(vLineArrowTop, vLineArrowLeft, 255, 0, 0, 255)
	DRAW_LINE(vLineArrowLeft, vLineArrowRight, 255, 0, 0, 255)
	DRAW_LINE(vLineArrowRight, vLineArrowTop, 255, 0, 0, 255)
	
	DRAW_LINE(vLineArrowTop, vLineArrowPoint, 255, 0, 0, 255)
	DRAW_LINE(vLineArrowLeft, vLineArrowPoint, 255, 0, 0, 255)
	DRAW_LINE(vLineArrowRight, vLineArrowPoint, 255, 0, 0, 255)
ENDPROC

FUNC BOOL IS_PATH_NODE_INVALID(INT iNode)
	IF iNode >= 0
	AND iNode < ciRaceRecordNodePoolSize
		RETURN IS_VECTOR_ZERO(sRaceCreatorRecordingInfo.rpAllNodes[iNode].vNodePosition)
	ELSE
		RETURN TRUE
	ENDIF
ENDFUNC

FUNC BOOL IS_PATH_NODE_SECONDARY(INT iNode)
	IF iNode >= 0
	AND GET_LONG_BITSET_INDEX(iNode) < ciRaceRecord_CutoffBitsets
		RETURN IS_BIT_SET(sRaceCreatorRecordingInfo.iPathSecondaryNodesBS[GET_LONG_BITSET_INDEX(iNode)], GET_LONG_BITSET_BIT(iNode))
	ELSE
		RETURN FALSE
	ENDIF
ENDFUNC

FUNC BOOL IS_PATH_NODE_A_PATH_ENDING(INT iNode)
	IF iNode >= 0
	AND GET_LONG_BITSET_INDEX(iNode) < ciRaceRecord_CutoffBitsets
		RETURN IS_BIT_SET(sRaceCreatorRecordingInfo.iPathCutoffsBS[GET_LONG_BITSET_INDEX(iNode)], GET_LONG_BITSET_BIT(iNode))
	ELSE
		RETURN FALSE
	ENDIF
ENDFUNC

FUNC BOOL IS_PATH_NODE_A_PATH_BEGINNING(INT iNode)
	IF iNode >= 1
	AND GET_LONG_BITSET_INDEX(iNode - 1) < ciRaceRecord_CutoffBitsets
		RETURN IS_BIT_SET(sRaceCreatorRecordingInfo.iPathCutoffsBS[GET_LONG_BITSET_INDEX(iNode - 1)], GET_LONG_BITSET_BIT(iNode - 1))
	ELSE
		RETURN FALSE
	ENDIF
ENDFUNC

PROC CLEAR_CERTAIN_PATH(INT iPathIndex)
	INT i = 0
	
	IF sRaceCreatorRecordingInfo.iStaggeredRemoval_State = PREC_RSTATE_NONE
		SET_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_PATH_LOCKED)
		IF IS_SCREEN_FADED_IN()
		OR IS_SCREEN_FADING_IN()
			DO_SCREEN_FADE_OUT(500)
		ENDIF
		IF IS_SCREEN_FADED_OUT()
		AND NOT IS_SCREEN_FADING_OUT()
			sRaceCreatorRecordingInfo.iStaggeredRemoval_State = PREC_RSTATE_FINDING_START
			PRINTLN("CLEAR_CERTAIN_PATH || PREC_RSTATE_NONE - Moving to PREC_RSTATE_FINDING_START")
		ENDIF
		
		//SET_CREATOR_MENU_SELECTION(sFMMCmenu, PATH_MENU_RECORDING_ENABLED)
		//REFRESH_MENU(sFMMCmenu)
	ENDIF
	
	//Finding path start
	IF sRaceCreatorRecordingInfo.iStaggeredRemoval_State = PREC_RSTATE_FINDING_START
	
		sRaceCreatorRecordingInfo.iStaggeredRemovalIndex = 0
		
		INT iCurPath = 0
		FOR i = 0 TO (ciRaceRecordNodePoolSize - 1)
		
			IF iCurPath = iPathIndex
			OR iPathIndex = 0
				sRaceCreatorRecordingInfo.iStaggeredRemovalIndex = i
				PRINTLN("CLEAR_CERTAIN_PATH - Found start of path ", iPathIndex, " at node ", i)
				i = ciRaceRecordNodePoolSize //Exiting loop early
				RELOOP
			ENDIF
			
			IF IS_PATH_NODE_A_PATH_ENDING(i)
				iCurPath++
				PRINTLN("CLEAR_CERTAIN_PATH - Moving on to path ", iCurPath, " now, due to node ", i, " being a path ending")
			ELSE
				PRINTLN("CLEAR_CERTAIN_PATH - Node ", i, " is nothing special")
			ENDIF
		ENDFOR
		
		sRaceCreatorRecordingInfo.iStaggeredRemoval_State = PREC_RSTATE_REMOVING
		PRINTLN("CLEAR_CERTAIN_PATH || PREC_RSTATE_FINDING_START - Moving to PREC_RSTATE_REMOVING")
	ENDIF
	
	IF sRaceCreatorRecordingInfo.iStaggeredRemoval_State = PREC_RSTATE_REMOVING
		INT iLoopCounter = 0
		PRINTLN("CLEAR_CERTAIN_PATH - Starting to delete nodes starting from node ", sRaceCreatorRecordingInfo.iStaggeredRemovalIndex)
		
		//Deleting all nodes until we see a gap
		IF sRaceCreatorRecordingInfo.iStaggeredRemovalIndex > -1
			FOR i = sRaceCreatorRecordingInfo.iStaggeredRemovalIndex TO (ciRaceRecordNodePoolSize - 1)
				IF IS_PATH_NODE_A_PATH_ENDING(i)
				OR IS_PATH_NODE_INVALID(i)
				
					IF IS_PATH_NODE_INVALID(i)
						PRINTLN("CLEAR_CERTAIN_PATH - Node ", i, " was invalid! Clearing this one and then stopping.")
					ELSE
						PRINTLN("CLEAR_CERTAIN_PATH - Node ", i, " was the end of the path! Clearing this one and then stopping.")
					ENDIF
					
					REMOVE_PATH_NODE(i)
					i = ciRaceRecordNodePoolSize //Ending the loop early
					
					sRaceCreatorRecordingInfo.iStaggeredRemoval_State = PREC_RSTATE_FINISHUP
					PRINTLN("CLEAR_CERTAIN_PATH || PREC_RSTATE_REMOVING - Moving to PREC_RSTATE_FINISHUP")
				ELSE
					PRINTLN("CLEAR_CERTAIN_PATH - Removing node ", i)
					REMOVE_PATH_NODE(i)
					i--
				ENDIF
				
				iLoopCounter++
				IF iLoopCounter >= ciRACE_PATH_NODES_CLEARED_PER_FRAME
					sRaceCreatorRecordingInfo.iStaggeredRemovalIndex = i + 1
					PRINTLN("CLEAR_CERTAIN_PATH - Stopping at ", i, " for now")
					EXIT
				ENDIF
			ENDFOR
			
		ELSE
			sRaceCreatorRecordingInfo.iStaggeredRemoval_State = PREC_RSTATE_FINISHUP
			PRINTLN("CLEAR_CERTAIN_PATH || PREC_RSTATE_REMOVING - Moving to PREC_RSTATE_FINISHUP")
		ENDIF
	ENDIF
	
	IF sRaceCreatorRecordingInfo.iStaggeredRemoval_State = PREC_RSTATE_FINISHUP
		IF IS_SCREEN_FADING_OUT()
		OR IS_SCREEN_FADED_OUT()
			DO_SCREEN_FADE_IN(500)
		ENDIF
		
		IF IS_SCREEN_FADED_IN()
		AND NOT IS_SCREEN_FADING_IN()
			IF sFMMCMenu.iCurrentPathIndex > 0
				sFMMCMenu.iCurrentPathIndex--
			ENDIF
			
			CLEAR_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_PATH_LOCKED)
			CLEAR_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_CLEAR_CERTAIN_PATH)
			sRaceCreatorRecordingInfo.iStaggeredRemoval_State = PREC_RSTATE_NONE
			PRINTLN("CLEAR_CERTAIN_PATH || PREC_RSTATE_REMOVING - Moving to PREC_RSTATE_NONE")
			//SET_CREATOR_MENU_SELECTION(sFMMCmenu, PATH_MENU_CLEAR_CERTAIN_PATH)
			//REFRESH_MENU(sFMMCmenu)
		ENDIF
	ENDIF
ENDPROC

PROC CLEAR_RECORDED_PATH()
	INT iLoopVar = 0
	INT iLoopVarCutoffs = 0
	
	REPEAT iCurNumberOfRecordingNodes iLoopVar
		CLEAR_PATH_NODE(iLoopVar)
	ENDREPEAT
	
	REPEAT ciRaceRecord_CutoffBitsets iLoopVarCutoffs
		sRaceCreatorRecordingInfo.iPathCutoffsBS[iLoopVarCutoffs] = 0
	ENDREPEAT
	
	iCurNumberOfRecordingNodes = 0
	CLEAR_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_CLEAR_RECORDING)
ENDPROC

FUNC INT FIND_BEGINNING_OF_PATH(INT iPath)
	INT i
	INT iCurrentPath = 0
	
	FOR i = 0 TO iCurNumberOfRecordingNodes
		IF i > 0
		AND IS_PATH_NODE_A_PATH_ENDING(i - 1)
			PRINTLN("FIND_BEGINNING_OF_PATH - Found beginning of path ", iPath, " at node ", i)
			iCurrentPath++
		ENDIF
		
		IF iCurrentPath = iPath
			PRINTLN("FIND_BEGINNING_OF_PATH - Found path we're looking for: ", iPath, " at node ", i)
			RETURN i
		ENDIF
	ENDFOR
	
	RETURN -1
ENDFUNC

PROC TELEPORT_TO_PATH(INT iPath)
	
	SWITCH sRaceCreatorRecordingInfo.iCycleItemsState
		
		CASE PREC_STATE_NONE
		
		BREAK
		
		CASE PREC_STATE_FIND
			INT iNode 
			iNode = FIND_BEGINNING_OF_PATH(iPath)
				
			IF iNode > -1
				sRaceCreatorRecordingInfo.vCycleTeleportPos = sRaceCreatorRecordingInfo.rpAllNodes[iNode].vNodePosition
				
				sRaceCreatorRecordingInfo.iCycleItemsState = PREC_STATE_FADEOUT
				PRINTLN("TELEPORT_TO_PATH || PREC_STATE_FIND - Moving to PREC_STATE_FADEOUT")
			ELSE
				sRaceCreatorRecordingInfo.iCycleItemsState = PREC_STATE_NONE
				PRINTLN("TELEPORT_TO_PATH || PREC_STATE_FIND - Moving to PREC_STATE_NONE")
			ENDIF
		BREAK
		
		CASE PREC_STATE_FADEOUT
			DO_SCREEN_FADE_OUT(800)
			
			IF IS_SCREEN_FADED_OUT()
			AND NOT IS_SCREEN_FADING_OUT()
				IF NEW_LOAD_SCENE_START_SPHERE(sRaceCreatorRecordingInfo.vCycleTeleportPos, 100.0)
					sRaceCreatorRecordingInfo.iCycleItemsState = PREC_STATE_LOADING_AREA
					PRINTLN("TELEPORT_TO_PATH || PREC_STATE_FADEOUT - Moving to PREC_STATE_LOADING_AREA")
				ELSE
					PRINTLN("TELEPORT_TO_PATH || PREC_STATE_FADEOUT - Waiting for load scene to start")
				ENDIF
			ENDIF
		BREAK
		
		CASE PREC_STATE_LOADING_AREA
			IF IS_NEW_LOAD_SCENE_ACTIVE()
				IF IS_NEW_LOAD_SCENE_LOADED()
					sRaceCreatorRecordingInfo.iCycleItemsState = PREC_STATE_TELEPORTING
					PRINTLN("TELEPORT_TO_PATH || PREC_STATE_LOADING_AREA - Moving to PREC_STATE_TELEPORTING")
				ENDIF
			ENDIF
		BREAK
		
		CASE PREC_STATE_TELEPORTING
			IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
				SET_ENTITY_COORDS(GET_VEHICLE_PED_IS_USING(PLAYER_PED_ID()), sRaceCreatorRecordingInfo.vCycleTeleportPos)
			ELSE
				SET_ENTITY_COORDS(PLAYER_PED_ID(), sRaceCreatorRecordingInfo.vCycleTeleportPos)
			ENDIF
			sCamData.camPos = sRaceCreatorRecordingInfo.vCycleTeleportPos + <<0.0, 0.0, 35.0>>
			sRaceCreatorRecordingInfo.iCycleItemsState = PREC_STATE_FADEIN
			PRINTLN("TELEPORT_TO_PATH || PREC_STATE_TELEPORTING - Moving to PREC_STATE_FADEIN")
		BREAK
		
		CASE PREC_STATE_FADEIN
			DO_SCREEN_FADE_IN(800)
			
			IF IS_SCREEN_FADED_IN()
			AND NOT IS_SCREEN_FADING_IN()
				NEW_LOAD_SCENE_STOP()
				sRaceCreatorRecordingInfo.iCycleItemsState = PREC_STATE_NONE
				PRINTLN("TELEPORT_TO_PATH || PREC_STATE_FADEIN - Moving to PREC_STATE_NONE")
			ENDIF
		BREAK
	ENDSWITCH
ENDPROC

FUNC BOOL IS_PATH_NODE_HIDDEN(INT iNode)

	IF sFMMCmenu.iCurrentPathHideIndex = PATH_HIDE_PRIMARY
		IF NOT IS_PATH_NODE_SECONDARY(iNode)
			RETURN TRUE
		ENDIF
	ENDIF
	
	IF sFMMCmenu.iCurrentPathHideIndex = PATH_HIDE_SECONDARY
		IF IS_PATH_NODE_SECONDARY(iNode)
			RETURN TRUE
		ENDIF
	ENDIF
	
	IF sFMMCmenu.iCurrentPathHideIndex = PATH_HIDE_ALL
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

//PURPOSE: Displays the recorded path (url:bugstar:3799917)
PROC DRAW_RECORDED_PATH()

	INT loopVar = 0
	INT iMaxNodesRequiredBeforeAnim = 6
	INT iCurrentPathIndex = 0
	
	INT red, blue, green, a
	VECTOR vPlayerPos = GET_ENTITY_COORDS(PLAYER_PED_ID())
	
	#IF IS_DEBUG_BUILD
	BOOL bShowDebug = IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD6)
	#ENDIF
	
	//Sine value
	INT c = 50 + ROUND((GET_ANIMATED_SINE_VALUE(5) * 200.0))
	
	REPEAT iCurNumberOfRecordingNodes loopVar
	
		FLOAT nodeSize = 0.06
		INT speed = sRaceCreatorRecordingInfo.rpAllNodes[loopVar].iNodeSpeed
		BOOL bIsSelectedPath = FALSE
		
		//LOD - this bool prevents drawing distant or hidden nodes
		BOOL bPointIsVisible = FALSE
		BOOL bDrawThisBox = FALSE, bDrawThisConnector = FALSE
		
		// Only use LOD after placing lot of nodes
		IF iCurNumberOfRecordingNodes < 300
			bPointIsVisible = TRUE
			
			bDrawThisBox = TRUE
			bDrawThisConnector = TRUE
		ELSE
			bPointIsVisible = VDIST2(sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition, vPlayerPos) < 50000 OR IS_SPHERE_VISIBLE(sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition, 3.0)
			bDrawThisConnector = bPointIsVisible
			
			IF bPointIsVisible
				bDrawThisBox = VDIST2(sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition, vPlayerPos) < 20000
			ENDIF
		ENDIF
		
		IF NOT IS_VECTOR_ZERO(sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition)
		
			//Changes the colour of the node and line based on the player's speed
			red = 0 + ROUND(speed * 0.5)
			blue = 350 - ROUND(speed * 0.5)
			green = 0
			a = 255
			
			INT iHighlightNode = FLOOR(fRecording_NodeIndex)
			
			IF iCurNumberOfRecordingNodes > iMaxNodesRequiredBeforeAnim
				IF iHighlightNode = loopVar
					nodeSize = nodeSize * 1.7
				ENDIF
				IF iHighlightNode = loopVar + 1
				OR iHighlightNode = loopVar - 1
					nodeSize = nodeSize * 1.5
				ENDIF
			ENDIF
			
			VECTOR vBoxOffset = <<nodeSize, nodeSize, nodeSize>>
			
			IF loopVar = 0
			OR IS_PATH_NODE_A_PATH_ENDING(loopVar)
			OR IS_PATH_NODE_A_PATH_ENDING(loopVar - 1)
				vBoxOffset = vBoxOffset * 0.8
				vBoxOffset.z *= 4.5
			ENDIF
			
			IF loopVar = 0
			OR IS_PATH_NODE_A_PATH_ENDING(loopVar - 1)
				IF loopVar > 0
					iCurrentPathIndex++
				ENDIF
				
				#IF IS_DEBUG_BUILD
				IF bShowDebug
					TEXT_LABEL_63 tlDebugTextLeft = "Path "
					tlDebugTextLeft += (iCurrentPathIndex)
					DRAW_DEBUG_TEXT_ABOVE_COORDS(sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition, tlDebugTextLeft, 1.0, 255, 255, 255)
				ENDIF
				#ENDIF
			ENDIF
			
			IF IS_PATH_NODE_SECONDARY(loopVar)
				INT tempGreen = green
				green = red
				red = tempGreen
			ENDIF
			
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PATH_MENU_CLEAR_CERTAIN_PATH
			AND sFMMCmenu.iCurrentPathIndex = iCurrentPathIndex
			AND sFMMCmenu.sActiveMenu = eFmmc_RACE_CREATOR_RECORDINGS
				bIsSelectedPath = TRUE
			ENDIF
			
			#IF IS_DEBUG_BUILD
			IF bShowDebug
				TEXT_LABEL_63 tlDebugText2 = ""
				tlDebugText2 += (loopVar)
				
				IF IS_PATH_NODE_A_PATH_ENDING(loopVar)
					tlDebugText2 += " / Ending"
				ENDIF
				
				DRAW_DEBUG_TEXT_ABOVE_COORDS(sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition, tlDebugText2, 0.5, red, 0, blue)
			ENDIF
			#ENDIF
			
			IF sRaceCreatorRecordingInfo.rpAllNodes[loopVar].iNode_MyPathIndex = -1
				sRaceCreatorRecordingInfo.rpAllNodes[loopVar].iNode_MyPathIndex = iCurrentPathIndex
			ENDIF
			
			IF bIsSelectedPath
				vBoxOffset *= 1.05
				red = 255
				green = 255
				blue = 255
				a = c
			ENDIF
			
			IF bPointIsVisible
				IF bDrawThisBox
					IF (loopVar < (iCurNumberOfRecordingNodes - 1)
					OR NOT CURRENTLY_RECORDING_PATH() //Don't draw a box for the most recent one if you're currently recording
					OR NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
					OR IS_PATH_NODE_A_PATH_ENDING(loopVar))
						IF NOT IS_PATH_NODE_HIDDEN(loopVar)
							IF iHighlightNode = loopVar AND iCurNumberOfRecordingNodes > iMaxNodesRequiredBeforeAnim
								//Highlighted/white version
								DRAW_BOX(sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition - vBoxOffset, sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition + vBoxOffset, 255, 255, 255, a)
							ELSE
								DRAW_BOX(sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition - vBoxOffset, sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition + vBoxOffset, red, green, blue, a)
							ENDIF
						ENDIF
					ENDIF
				ENDIF
					
				IF bDrawThisConnector
					IF loopVar > 0
						//Draws a line to the previous node if there is one
						IF NOT IS_VECTOR_ZERO(sRaceCreatorRecordingInfo.rpAllNodes[loopVar - 1].vNodePosition)
						AND NOT IS_PATH_NODE_A_PATH_ENDING(loopVar - 1)
						AND NOT IS_PATH_NODE_HIDDEN(loopVar)
							VECTOR pos1 = sRaceCreatorRecordingInfo.rpAllNodes[loopVar].vNodePosition
							VECTOR pos2 = sRaceCreatorRecordingInfo.rpAllNodes[loopVar - 1].vNodePosition
							DRAW_POLY_BETWEEN_CHECKPOINTS(pos1, pos2, pos1, 0.15, red, green, blue, ROUND(a * 0.5))
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDREPEAT
	
	//Draws a line from the previous node to the player
	IF CURRENTLY_RECORDING_PATH()
	AND IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
	AND NOT IS_PATH_NODE_A_PATH_ENDING(iCurNumberOfRecordingNodes - 1)
	AND NOT IS_PATH_NODE_HIDDEN(iCurNumberOfRecordingNodes - 1)
	AND iCurNumberOfRecordingNodes > 0
		IF iCurNumberOfRecordingNodes < ciRaceRecordNodePoolSize
			VECTOR pos1 = sRaceCreatorRecordingInfo.rpAllNodes[iCurNumberOfRecordingNodes - 1].vNodePosition
			VECTOR pos2 = vPlayerPos
			DRAW_POLY_BETWEEN_CHECKPOINTS(pos1, pos2, pos1, 0.15, red, green, blue, ROUND(a * 0.5))
		ENDIF
	ENDIF
	
	sFMMCmenu.iCurrentNumberOfPaths = (iCurrentPathIndex + 1)
	
	FLOAT fNodeHighlightSpeedThisFrame = 16
	fRecording_NodeIndex += fNodeHighlightSpeedThisFrame * GET_FRAME_TIME()
	
	IF fRecording_NodeIndex >= iCurNumberOfRecordingNodes
		fRecording_NodeIndex = 0
	ENDIF
ENDPROC

PROC RECORDED_PATH_CREATE_CUTOFF(INT iEndOfPath)
	IF iEndOfPath >= 0
	AND GET_LONG_BITSET_INDEX(iEndOfPath) < ciRaceRecord_CutoffBitsets
		PRINTLN("[RacePathRecordings] Creating cutoff just after node ", iEndOfPath, ". Bitset Index is ", GET_LONG_BITSET_INDEX(iEndOfPath), " and bitset bit is ", GET_LONG_BITSET_BIT(iEndOfPath))
		SET_BIT(sRaceCreatorRecordingInfo.iPathCutoffsBS[GET_LONG_BITSET_INDEX(iEndOfPath)], GET_LONG_BITSET_BIT(iEndOfPath))
	ENDIF
	
	CLEAR_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_CUTOFF_RECORDING_ASAP)
	
	IF sFMMCmenu.sActiveMenu = eFmmc_RACE_CREATOR_RECORDINGS
		REFRESH_MENU(sFMMCmenu)
	ENDIF
ENDPROC
PROC RECORDED_PATH_MARK_NODE_AS_PRIMARY(INT iNode)
	IF iNode >= 0
	AND GET_LONG_BITSET_INDEX(iNode) < ciRaceRecord_CutoffBitsets
		PRINTLN("[RacePathRecordings] Setting node ", iNode, " to be primary. Bitset Index is ", GET_LONG_BITSET_INDEX(iNode), " and bitset bit is ", GET_LONG_BITSET_BIT(iNode))
		CLEAR_BIT(sRaceCreatorRecordingInfo.iPathSecondaryNodesBS[GET_LONG_BITSET_INDEX(iNode)], GET_LONG_BITSET_BIT(iNode))
	ENDIF
ENDPROC
PROC RECORDED_PATH_MARK_NODE_AS_SECONDARY(INT iNode)
	IF iNode >= 0
	AND GET_LONG_BITSET_INDEX(iNode) < ciRaceRecord_CutoffBitsets
		PRINTLN("[RacePathRecordings] Setting node ", iNode, " to be secondary. Bitset Index is ", GET_LONG_BITSET_INDEX(iNode), " and bitset bit is ", GET_LONG_BITSET_BIT(iNode))
		SET_BIT(sRaceCreatorRecordingInfo.iPathSecondaryNodesBS[GET_LONG_BITSET_INDEX(iNode)], GET_LONG_BITSET_BIT(iNode))
	ENDIF
ENDPROC

PROC RECORDED_PATH_CREATE_NODE(BOOL bSecondary)
	
	CLEAR_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_PATH_CREATE_NODE_ASAP)
	REINIT_NET_TIMER(stRecordTimer)
	
	IF iCurNumberOfRecordingNodes >= ciRaceRecordNodePoolSize
		PRINTLN("[RacePathRecordings] RECORDED_PATH_CREATE_NODE - Max number of nodes reached!")
		bShowingMaxedPathAlert = TRUE
		EXIT
	ENDIF
		
	//Record player's position into node position array
	sRaceCreatorRecordingInfo.rpAllNodes[iCurNumberOfRecordingNodes].vNodePosition = GET_ENTITY_COORDS(PLAYER_PED_ID())
	sRaceCreatorRecordingInfo.rpAllNodes[iCurNumberOfRecordingNodes].iNodeSpeed = ROUND(GET_ENTITY_SPEED(PLAYER_PED_ID()) * 20)
	
	IF bSecondary
		RECORDED_PATH_MARK_NODE_AS_SECONDARY(iCurNumberOfRecordingNodes)
	ELSE
		RECORDED_PATH_MARK_NODE_AS_PRIMARY(iCurNumberOfRecordingNodes)
	ENDIF
	
	PRINTLN("[RacePathRecordings] RECORDED_PATH_CREATE_NODE - Saved player pos for node ", iCurNumberOfRecordingNodes, " and the pos is ", sRaceCreatorRecordingInfo.rpAllNodes[iCurNumberOfRecordingNodes].vNodePosition)
	iRaceRecordingIntervalLength = 1000 - sRaceCreatorRecordingInfo.rpAllNodes[iCurNumberOfRecordingNodes].iNodeSpeed * 2
	
	IF iRaceRecordingIntervalLength < 250
		iRaceRecordingIntervalLength = 250
	ENDIF
	
	iCurNumberOfRecordingNodes++
	
	IF iCurNumberOfRecordingNodes >= ciRaceRecordNodePoolSize
		bShowingMaxedPathAlert = TRUE
	ENDIF
ENDPROC

FUNC BOOL CAN_PLAYER_RECORD_PATHS()
	RETURN IS_ENTITY_VISIBLE(PLAYER_PED_ID()) OR IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
ENDFUNC

//PURPOSE: Records a path and calls the function to display the recorded path (url:bugstar:3799917)
PROC MAINTAIN_RECORDED_PATH()
	
	BOOL bQuickDebug = FALSE
	BOOL bPlayerAlive = IS_ENTITY_ALIVE(PLAYER_PED_ID())
	
	IF bShowingMaxedPathAlert
		SET_WARNING_MESSAGE("FMMC_REC_FULL", FE_WARNING_OK)
		
		IF CURRENTLY_RECORDING_PATH()
			CLEAR_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetSeventeen, ciRACE_CREATOR_RECORDING_ENABLED)
			REFRESH_MENU(sFMMCmenu)
		ENDIF
		
		IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
		OR IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
		OR IS_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_SPRINT)
		OR IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_SPRINT)
			bShowingMaxedPathAlert = FALSE
		ENDIF
		
		EXIT
	ENDIF
	
	//If testing or driving in creator mode, save the position of the player at regular intervals
	IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround) OR ((sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION OR sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY))
	
		IF bPlayerAlive
			IF NOT CAN_PLAYER_RECORD_PATHS()
				EXIT
			ENDIF
		ELSE
			EXIT
		ENDIF
		
		IF CURRENTLY_RECORDING_PATH()
		AND IS_SCREEN_FADED_IN()
		AND NOT IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_PATH_LOCKED)
		
			IF NOT HAS_NET_TIMER_STARTED(stRecordTimer)
				REINIT_NET_TIMER(stRecordTimer)
			ENDIF
			
			#IF IS_DEBUG_BUILD
			IF IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD1)
				bQuickDebug = TRUE
				iRaceRecordingIntervalLength = 1
				
				TEXT_LABEL_63 tlDebugText
				tlDebugText += "Nodes so far: "
				tlDebugText += iCurNumberOfRecordingNodes
				tlDebugText += " / "
				tlDebugText += ciRaceRecordNodePoolSize
				DRAW_DEBUG_TEXT_2D(tlDebugText, <<0.35, 0.45, 0.5>>)
			ENDIF
			#ENDIF
			
			IF (GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(stRecordTimer) > iRaceRecordingIntervalLength)
			OR (iCurNumberOfRecordingNodes < 1)
			
				IF iCurNumberOfRecordingNodes < ciRaceRecordNodePoolSize
					IF IS_ENTITY_ALIVE(PLAYER_PED_ID())
						
						BOOL bEnterNewNode = TRUE
						
						IF iCurNumberOfRecordingNodes > 0							
							IF VDIST2(GET_ENTITY_COORDS(PLAYER_PED_ID()), sRaceCreatorRecordingInfo.rpAllNodes[iCurNumberOfRecordingNodes - 1].vNodePosition) < 20
							AND NOT bQuickDebug
								bEnterNewNode = FALSE
							ENDIF
						ENDIF
						
						IF bEnterNewNode
							SET_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_PATH_CREATE_NODE_ASAP)
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	IF IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_CLEAR_CERTAIN_PATH)
		PRINTLN("About to try and delete path ", sFMMCMenu.iCurrentPathIndex)
		CLEAR_CERTAIN_PATH(sFMMCMenu.iCurrentPathIndex)
	ENDIF
	
	IF IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_CLEAR_RECORDING)
		CLEAR_RECORDED_PATH()
	ENDIF
	
	IF iCurNumberOfRecordingNodes > 0
	AND bPlayerAlive
		IF NOT IS_PATH_NODE_A_PATH_ENDING(iCurNumberOfRecordingNodes - 1) //If the last node is trying to connect to us...
		AND VDIST2(GET_ENTITY_COORDS(PLAYER_PED_ID()), sRaceCreatorRecordingInfo.rpAllNodes[iCurNumberOfRecordingNodes - 1].vNodePosition) > (POW(fDistanceLimitForLine, 2.0) + (GET_ENTITY_SPEED(PLAYER_PED_ID()) * 1.25)) //But we're too far away...
			SET_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_CUTOFF_RECORDING_ASAP) //Cut off the path because we're too far away
			PRINTLN("[RacePathRecordings] Setting ciCIB_CUTOFF_RECORDING_ASAP due to being too far from the previous node")
		ENDIF
	ENDIF
	
	IF IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_CUTOFF_RECORDING_ASAP)
	AND iCurNumberOfRecordingNodes > 0
		RECORDED_PATH_CREATE_CUTOFF(iCurNumberOfRecordingNodes - 1)
	ENDIF
	
	IF IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_TELEPORT_TO_PATH)
	AND iCurNumberOfRecordingNodes > 0
		sRaceCreatorRecordingInfo.iCycleItemsState = PREC_STATE_FIND
		CLEAR_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_TELEPORT_TO_PATH)
	ENDIF
	
	TELEPORT_TO_PATH(sFMMCMenu.iCurrentPathCycleIndex)
	
	IF IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_PATH_CREATE_NODE_ASAP)
	AND IS_SCREEN_FADED_IN()
	AND bPlayerAlive
	AND CAN_PLAYER_RECORD_PATHS()
		RECORDED_PATH_CREATE_NODE(sFMMCmenu.iCurrentPathTypeIndex = PATH_TYPE_SECONDARY)
	ENDIF
	
	IF iCurNumberOfRecordingNodes > 0
		IF NOT IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_RECORDING_EXISTS)
			SET_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_RECORDING_EXISTS)
			REFRESH_MENU(sFMMCmenu)
		ENDIF
	ELSE
		IF IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_RECORDING_EXISTS)
			CLEAR_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_RECORDING_EXISTS)
			REFRESH_MENU(sFMMCmenu)
		ENDIF
	ENDIF
	
	//Don't draw the path when loading in
	IF IS_SKYSWOOP_AT_GROUND() AND NOT IS_SKYSWOOP_IN_SKY()
		DRAW_RECORDED_PATH()
	ENDIF
ENDPROC

FUNC BOOL DO_WARNING_SCREEN_CONFIRMATION_MENU(BOOL &bResponse)
	
	IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
	OR IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
		bResponse = TRUE
		PRINTLN("DO_WARNING_SCREEN_CONFIRMATION_MENU - Returning true!")
		RETURN TRUE
	ELIF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL)
	OR IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL)
		bResponse = FALSE
		PRINTLN("DO_WARNING_SCREEN_CONFIRMATION_MENU - Returning false!")
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC INT GET_NEW_AUDIO_SCORE()
	RETURN g_FMMC_STRUCT.iNewAudioScore
ENDFUNC

PROC SET_RACE_MUSIC(INT iAudioTrackPassedIn, INT iMoodType, BOOL bForce = FALSE)
	
	// Is it playing?
	IF iAudioTrack != iAudioTrackPassedIn
	OR bForce		
		PRINTLN("[LM][RaceMusic][SET_RACE_MUSIC] - iAudioTrack was: ", iAudioTrack, " Setting to: ", iAudioTrackPassedIn, " TrackName: ", GET_PUBLIC_CONTROLLER_AUDIO_TRACK_NAME(iAudioTrack))
		TRIGGER_MUSIC_EVENT(GET_PUBLIC_CONTROLLER_AUDIO_TRACK_NAME(iAudioTrackPassedIn))
		RESET_NET_TIMER(tdSpeedTimeMaintainedJustChanged)
		START_NET_TIMER(tdSpeedTimeMaintainedJustChanged)
		iAudioTrack = iAudioTrackPassedIn
	ENDIF
	
	// Change mood type.
	IF iAudioMood != iMoodType
	OR bForce
		PRINTLN("[LM][RaceMusic][SET_RACE_MUSIC] - iAudioMood was: ", iAudioMood, " Setting to: ", iMoodType, " MoodName: ", GET_PUBLIC_CONTROLLER_AUDIO_MOOD_NAME(iAudioTrack, iMoodType))
		TRIGGER_MUSIC_EVENT(GET_PUBLIC_CONTROLLER_AUDIO_MOOD_NAME(iAudioTrackPassedIn, iMoodType))
		RESET_NET_TIMER(tdSpeedTimeMaintainedJustChanged)
		START_NET_TIMER(tdSpeedTimeMaintainedJustChanged)
		iAudioMood = iMoodType
	ENDIF
ENDPROC

FUNC BOOL CAN_MUSIC_MOOD_CHANGE_YET()
	IF HAS_NET_TIMER_EXPIRED_READ_ONLY(tdSpeedTimeMaintainedJustChanged, ci_MOOD_JUST_CHANGED_DELAY_TIME)
	AND HAS_NET_TIMER_STARTED(tdSpeedTimeMaintainedJustChanged)
		RETURN TRUE	
	ENDIF
	REINIT_NET_TIMER(tdSpeedTimeMaintainedFast)
	REINIT_NET_TIMER(tdSpeedTimeMaintainedMedium)
	REINIT_NET_TIMER(tdSpeedTimeMaintainedSlow)
	RETURN FALSE
ENDFUNC

PROC PROCESS_RACE_MUSIC_DYNAMIC()
	
	PED_INDEX pedPlayer = PLAYER_PED_ID()
	VEHICLE_INDEX vehPlayer	
	MODEL_NAMES mnVeh
	BOOL bIsEntityInAir
	BOOL bAirVehicle
	FLOAT fEntitySpeed	
	
	IF NOT IS_PED_INJURED(pedPlayer)
		IF IS_PED_IN_ANY_VEHICLE(pedPlayer)				
			vehPlayer = GET_VEHICLE_PED_IS_IN(pedPlayer)
			
			fEntitySpeed = VMAG2(GET_ENTITY_VELOCITY(vehPlayer))
			
			mnVeh = GET_ENTITY_MODEL(vehPlayer)
			
			IF IS_THIS_MODEL_A_HELI(mnVeh)
			OR IS_THIS_MODEL_A_PLANE(mnVeh)
				bAirVehicle = TRUE
			ENDIF
			IF IS_ENTITY_IN_AIR(vehPlayer)
				bIsEntityInAir = TRUE
			ENDIF
		ELSE
			fEntitySpeed = VMAG2(GET_ENTITY_VELOCITY(pedPlayer))
			IF IS_ENTITY_IN_AIR(pedPlayer)
				bIsEntityInAir = TRUE
			ENDIF
		ENDIF	
			
		IF NOT bAirVehicle
			IF NOT bIsEntityInAir
				IF fEntitySpeed > 1500
					IF CAN_MUSIC_MOOD_CHANGE_YET()
						START_NET_TIMER(tdSpeedTimeMaintainedFast)
						REINIT_NET_TIMER(tdSpeedTimeMaintainedMedium)
						REINIT_NET_TIMER(tdSpeedTimeMaintainedSlow)
						IF HAS_NET_TIMER_EXPIRED_READ_ONLY(tdSpeedTimeMaintainedFast, ci_SPEED_JUST_CHANGED_DELAY_TIME)
							SET_RACE_MUSIC(GET_NEW_AUDIO_SCORE(), MUSIC_VEHICLE_CHASE)
						ENDIF
					ENDIF
				ELIF fEntitySpeed > 500
					IF CAN_MUSIC_MOOD_CHANGE_YET()
						REINIT_NET_TIMER(tdSpeedTimeMaintainedFast)
						START_NET_TIMER(tdSpeedTimeMaintainedMedium)
						REINIT_NET_TIMER(tdSpeedTimeMaintainedSlow)
						IF HAS_NET_TIMER_EXPIRED_READ_ONLY(tdSpeedTimeMaintainedMedium, ci_SPEED_JUST_CHANGED_DELAY_TIME)
							SET_RACE_MUSIC(GET_NEW_AUDIO_SCORE(), MUSIC_ACTION)
						ENDIF
					ENDIF
				ELSE
					IF CAN_MUSIC_MOOD_CHANGE_YET()
						REINIT_NET_TIMER(tdSpeedTimeMaintainedFast)
						REINIT_NET_TIMER(tdSpeedTimeMaintainedMedium)
						START_NET_TIMER(tdSpeedTimeMaintainedSlow)
						IF HAS_NET_TIMER_EXPIRED_READ_ONLY(tdSpeedTimeMaintainedSlow, (ci_SPEED_JUST_CHANGED_DELAY_TIME*3))
							SET_RACE_MUSIC(GET_NEW_AUDIO_SCORE(), MUSIC_SUSPENSE)
						ENDIF
						
					ENDIF
				ENDIF
			ELSE
				IF CAN_MUSIC_MOOD_CHANGE_YET()
					REINIT_NET_TIMER(tdSpeedTimeMaintainedFast)
					REINIT_NET_TIMER(tdSpeedTimeMaintainedMedium)
					START_NET_TIMER(tdSpeedTimeMaintainedSlow)
					IF HAS_NET_TIMER_EXPIRED_READ_ONLY(tdSpeedTimeMaintainedSlow, ci_SPEED_JUST_CHANGED_DELAY_TIME)
						SET_RACE_MUSIC(GET_NEW_AUDIO_SCORE(), MUSIC_AIRBORNE)
					ENDIF
				ENDIF
			ENDIF
		ELSE
			IF fEntitySpeed > 3000
				IF CAN_MUSIC_MOOD_CHANGE_YET()
					START_NET_TIMER(tdSpeedTimeMaintainedFast)
					REINIT_NET_TIMER(tdSpeedTimeMaintainedSlow)
					REINIT_NET_TIMER(tdSpeedTimeMaintainedMedium)
					IF HAS_NET_TIMER_EXPIRED_READ_ONLY(tdSpeedTimeMaintainedFast, ci_SPEED_JUST_CHANGED_DELAY_TIME)
						SET_RACE_MUSIC(GET_NEW_AUDIO_SCORE(), MUSIC_VEHICLE_CHASE)
					ENDIF
				ENDIF
			ELIF fEntitySpeed > 1250					
				IF CAN_MUSIC_MOOD_CHANGE_YET()
					REINIT_NET_TIMER(tdSpeedTimeMaintainedFast)
					START_NET_TIMER(tdSpeedTimeMaintainedMedium)
					REINIT_NET_TIMER(tdSpeedTimeMaintainedSlow)
					IF HAS_NET_TIMER_EXPIRED_READ_ONLY(tdSpeedTimeMaintainedMedium, ci_SPEED_JUST_CHANGED_DELAY_TIME)
						SET_RACE_MUSIC(GET_NEW_AUDIO_SCORE(), MUSIC_ACTION)
					ENDIF
				ENDIF
			ELSE
				IF CAN_MUSIC_MOOD_CHANGE_YET()
					REINIT_NET_TIMER(tdSpeedTimeMaintainedFast)
					REINIT_NET_TIMER(tdSpeedTimeMaintainedMedium)
					START_NET_TIMER(tdSpeedTimeMaintainedSlow)
					IF HAS_NET_TIMER_EXPIRED_READ_ONLY(tdSpeedTimeMaintainedSlow, ci_SPEED_JUST_CHANGED_DELAY_TIME)
						SET_RACE_MUSIC(GET_NEW_AUDIO_SCORE(), MUSIC_AIRBORNE)
					ENDIF
				ENDIF
			ENDIF
		ENDIF
		
		#IF IS_DEBUG_BUILD
			IF GET_COMMANDLINE_PARAM_EXISTS("sc_TestingRaceMusicMoodController")
				TEXT_LABEL_63 dbg_Tl63 = "Speed: "
				dbg_Tl63 += ROUND(fEntitySpeed)
				DRAW_DEBUG_TEXT_2D(dbg_Tl63, <<0.2, 0.3, 0.3>>)
				
				dbg_Tl63 = "Track: "
				dbg_Tl63 += GET_PUBLIC_CONTROLLER_AUDIO_TRACK_NAME(g_FMMC_STRUCT.iNewAudioScore)
				DRAW_DEBUG_TEXT_2D(dbg_Tl63, <<0.2, 0.35, 0.35>>)
				
				dbg_Tl63 = "Mood: "
				dbg_Tl63 += GET_PUBLIC_CONTROLLER_AUDIO_MOOD_NAME(g_FMMC_STRUCT.iNewAudioScore, iAudioMood)
				DRAW_DEBUG_TEXT_2D(dbg_Tl63, <<0.2, 0.4, 0.4>>)
				
				dbg_Tl63 = "Fast: "
				dbg_Tl63 += GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(tdSpeedTimeMaintainedFast)
				DRAW_DEBUG_TEXT_2D(dbg_Tl63, <<0.2, 0.45, 0.45>>)
				
				dbg_Tl63 = "Medium: "
				dbg_Tl63 += GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(tdSpeedTimeMaintainedMedium)
				DRAW_DEBUG_TEXT_2D(dbg_Tl63, <<0.2, 0.5, 0.5>>)
				
				dbg_Tl63 = "Slow: "
				dbg_Tl63 += GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(tdSpeedTimeMaintainedSlow)
				DRAW_DEBUG_TEXT_2D(dbg_Tl63, <<0.2, 0.55, 0.55>>)
				
				dbg_Tl63 = "JustPlayed: "
				dbg_Tl63 += GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(tdSpeedTimeMaintainedJustChanged)
				DRAW_DEBUG_TEXT_2D(dbg_Tl63, <<0.2, 0.6, 0.6>>)
				
				dbg_Tl63 = "bIsEntityInAir: "
				dbg_Tl63 += PICK_STRING(bIsEntityInAir, "TRUE", "FALSE")
				DRAW_DEBUG_TEXT_2D(dbg_Tl63, <<0.2, 0.65, 0.65>>)
				
			ENDIF	
		#ENDIF			
	ELSE
		
	ENDIF
ENDPROC

PROC PROCESS_BULLETPROOF_TYRES()
	IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetEighteen, ciOptionsBS18_BULLETPROOF_TYRES)
	AND IS_ENTITY_ALIVE(PLAYER_PED_ID())
		VEHICLE_INDEX viVeh
		
		IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
			viVeh = GET_VEHICLE_PED_IS_USING(PLAYER_PED_ID())
			
			IF DOES_ENTITY_EXIST(viVeh)
			AND GET_VEHICLE_TYRES_CAN_BURST(viVeh)
				PRINTLN("[PROCESS_BULLETPROOF_TYRES] Setting player's vehicle tyres cannot burst.")
				SET_VEHICLE_TYRES_CAN_BURST(viVeh, FALSE)
			ENDIF
		ENDIF
	ENDIF
ENDPROC

PROC REMOVE_TRANSFORM_FROM_POOL(INT iTransformToRemove)
	
	INT i
	
	PRINTLN("REMOVE_TRANSFORM_FROM_POOL - Removing Index ", i)
	
	FOR i = iTransformToRemove TO FMMC_MAX_TRANSFORM_MODELS-2
		g_FMMC_STRUCT.mnTransformModel[i] = g_FMMC_STRUCT.mnTransformModel[i+1]
	ENDFOR
	g_FMMC_STRUCT.mnTransformModel[FMMC_MAX_TRANSFORM_MODELS-1] = DUMMY_MODEL_FOR_SCRIPT
	
	REPEAT g_FMMC_STRUCT.iNumberOfCheckPoints i
		IF g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndex = iTransformToRemove
			CLEAR_TRANSFORM_OPTIONS_FROM_CHECKPOINT(i)
			g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndex = -1
		ELIF g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndex > iTransformToRemove
			g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndex--
		ENDIF
		IF g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary = iTransformToRemove
			CLEAR_TRANSFORM_OPTIONS_FROM_SECONDARY_CHECKPOINT(i)
			g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary = -1
		ELIF g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary > iTransformToRemove
			g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary--
		ENDIF
	ENDREPEAT
	
	//IF GET_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(g_FMMC_STRUCT.iRaceClass, g_FMMC_STRUCT.iVehicleModel) = DUMMY_MODEL_FOR_SCRIPT
	//	g_FMMC_STRUCT.iRaceClass = 1
	//	g_FMMC_STRUCT.iVehicleModel = 1
	//ENDIF
	
	//IF GET_DEFAULT_VEHICLE_MODEL(sFMMCmenu) = DUMMY_MODEL_FOR_SCRIPT
		sFMMCMenu.iCurrentCheckpointTransform = -1
		PRINTLN("REMOVE_TRANSFORM_FROM_POOL - Setting sFMMCMenu.iCurrentCheckpointTransform to -1")
	//ENDIF
	
ENDPROC

FUNC BOOL IS_INTERIOR_VALID_TO_WARP_TO()

	INTERIOR_NAME_ENUM eInterior = GET_INTERIOR_NAME_ENUM_FROM_MENU_OPTION(sFMMCmenu.sActiveMenu, GET_CREATOR_MENU_SELECTION(sFMMCMenu))
	
	INTERIOR_INSTANCE_INDEX iIdx = NULL
	
	IF eInterior != INTERIOR_MAX_NUM
		INTERIOR_DATA_STRUCT structInteriorData = GET_INTERIOR_DATA(eInterior)
		IF NOT ARE_VECTORS_EQUAL(structInteriorData.vPos, <<0,0,0>>)
			iIdx = GET_INTERIOR_AT_COORDS_WITH_TYPE(structInteriorData.vPos, structInteriorData.sInteriorName)
		ENDIF
	ENDIF
	
	IF IS_VALID_INTERIOR(iIdx)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC enumFMMC_CIRCLE_MENU_ACTIONS RETURN_CIRCLE_MENU_SELECTIONS()
	
	INT i
	
	IF LOAD_MENU_ASSETS()
		DRAW_MENU_SELECTION(GET_CREATOR_MENU_SELECTION(sFMMCmenu))
	ENDIF
	
	IF sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE
		PRINTLN("[PD SELECTION] current row selection is ", GET_CREATOR_MENU_SELECTION(sFMMCmenu))
	ENDIF
	
	BOOL bSubmenuActive = NOT IS_MENU_A_RESET_MENU(sFMMCmenu.sMenuBack)
	
	IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, GET_ACCEPT_BUTTON(sFMMCdata))
	OR FFMC_IS_ACCEPT_JUST_PRESSED(sFMMCmenu)
	OR (FMMC_IS_CIRCLE_MENU_A_CAMERA_MENU(sFMMCmenu.sActiveMenu) AND FMMC_IS_MAP_ACCEPT_JUST_PRESSED(sFMMCmenu))
		IF IS_THIS_OPTION_SELECTABLE()
			
			IF sFMMCmenu.sActiveMenu = eFmmc_HELP_TEXT_SETUP
				PRINTLN("[RCC][CUSTOM HELP TEXT][ON-SCREEN KEYBOARD] IS_THIS_OPTION_SELECTABLE: Set Bit i: ", GET_CREATOR_MENU_SELECTION(sFMMCmenu))
				SET_BIT(iHelpTextEditing, GET_CREATOR_MENU_SELECTION(sFMMCmenu))
			ENDIF
			
			IF sFMMCmenu.sActiveMenu = eFmmc_SOUND_TRIGGER_OPTIONS
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = SND_PROP_OPT_SND_PREVIEW
					DEAL_WITH_PREVIEWING_SOUND_TRIGGERS(sFMMCMenu)
					REFRESH_MENU(sFMMCmenu)
				ENDIF
			ENDIF
			
			sCurrentVarsStruct.bResetUpHelp = TRUE
			IF IS_THIS_OPTION_A_MENU_ACTION()
			OR IS_THIS_OPTION_A_MENU_GOTO() 
				IF (sFMMCmenu.sActiveMenu != eFmmc_PAN_CAM_BASE OR GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 1)
				AND sFMMCmenu.sActiveMenu != eFmmc_PHOTO_CAM_BASE
				AND sFMMCmenu.sActiveMenu != eFmmc_FINISH_CAM_BASE
					PLAY_SOUND_FRONTEND(-1, "SELECT", GET_SOUND_SET_FROM_CREATOR_TYPE())
					PRINTSTRING("CONFIRM SOUND EFFECT!!!")PRINTNL()
				ENDIF
				IF IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
					sFMMCendStage.bMajorEditOnLoadedMission = TRUE
					sCurrentVarsStruct.creationStats.bMadeAChange = TRUE
					PRINTLN("[JJT] Made a change. Resetting bRaceTestPrimaryCompleted & bRaceTestSecondaryCompleted (23)")
					RESET_RACE_TEST(sFMMCmenu)
				ENDIF
			ENDIF
			
			IF sFMMCmenu.sActiveMenu = eFmmc_DEV_ONLY_OPTIONS
			AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = DEVONLY_RACE_SET_POST_SPAWN
				SET_POSITION_FROM_CREATOR(sFMMCdata, sCurrentVarsStruct, g_FMMC_STRUCT.vPostMissionPos[sFMMCmenu.iSelectedTeam])
				REFRESH_MENU(sFMMCmenu)
			ENDIF
			
			IF sFMMCmenu.sActiveMenu = eFmmc_TEST_BASE
				IF SHOULD_MENU_BE_DRAWN(sFMMCData, sFMMCMenu, sCurrentVarsStruct, menuScrollController,2, TRUE, bShowMenu)
					sFMMCmenu.iCurrentMenuLength = 3
					bShowMenuHighlight = TRUE
					IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 0
						sCurrentVarsStruct.iRaceStatus = TEST_RACE_RESTART
						RETURN eFmmc_Action_Null
					ELIF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 1
						sCurrentVarsStruct.iRaceStatus = TEST_RACE_CLEANUP
						RETURN eFmmc_Action_Null
					ELIF (GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 2
					AND g_sMPtunables.bENABLE_AC_VEHICLE_RECORDING)
						GO_TO_MENU(sFMMCmenu, sFMMCdata, eFmmc_RACE_CREATOR_RECORDINGS)
						RETURN eFmmc_Action_Null
					ENDIF
				ENDIF
			ELIF sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE
			AND IS_STUNT_LIBRARY(sFMMCMenu.iPropLibrary)
			AND sFMMCmenu.iPropLibrary = PROP_LIBRARY_STUNT_SPECIAL
			AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = sFMMCMenu.iPreviewSoundPos
			AND GET_CREATOR_PROP_MODEL(sFMMCMenu.iPropLibrary, sFMMCMenu.iPropType) = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_race_tannoy"))
				sFMMCmenu.bStuntAlarmPreview = !sFMMCmenu.bStuntAlarmPreview
				DEAL_WITH_CHANGING_STUNT_ALARM_PREVIEW(sFMMCmenu)
				REFRESH_MENU(sFMMCmenu)
			ELIF GET_CREATOR_MENU_SELECTION(sFMMCMenu) = WORLD_PROPS_SELECTED_MODEL_ENTER_MANUALLY
			AND sFMMCmenu.sActiveMenu = efMMC_WORLD_PROPS
			AND IS_BIT_SET(sFMMCmenu.sCurrentWorldProp.iBitset, ciFMMC_WorldPropManuallyPlaced)
				sCurrentVarsStruct.iMenuState = MENU_STATE_ENTER_SIMPLE_TL63					
			ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_ASS_VECTOR
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = CHECKPOINT_ASS_VECTOR_CLEAR
					IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
						sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary = <<0.0, 0.0, 0.0>>
					ELSE
						sFMMCmenu.vCurrentCheckpointArrowDirectionOverride = <<0.0, 0.0, 0.0>>
					ENDIF
				ENDIF
				REFRESH_MENU(sFMMCmenu)
			ELIF sFMMCmenu.sActiveMenu = eFMMC_AVAILABLE_VEHICLES
				HANDLE_ARENA_RACE_VEHICLE_SELECTION(sFMMCmenu, sFMMCendStage)
				REFRESH_MENU(sFMMCmenu)
			ELSE
				PRINTSTRING("FMMC_CROSS_MAIN_MENU")PRINTNL()
				IF sFMMCmenu.sMenuGoto[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] != eFmmc_Null_item
				
					IF sFMMCmenu.sActiveMenu = eFmmc_RC_SELECT_CLASSES
						IF NOT IS_BIT_SET(sFMMCmenu.iClassActive, GET_CREATOR_MENU_SELECTION(sFMMCmenu))
							PRINTSTRING("This vehicle class is unavailable")PRINTNL()
							RETURN eFmmc_Action_Null
						ENDIF
					ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
					AND GET_CREATOR_MENU_SELECTION(sFMMCMenu) = SSCP_MENU_ITEM_RACE
						IF sFMMCmenu.iEntityCreation != CREATION_TYPE_SECONDARY_CHECKPOINT
						AND ARE_SECONDARY_CHECKPOINTS_ALLOWED()
//							IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary)
//							AND NOT CONTENT_IS_USING_ARENA()
//								vSwitchVec = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary
//								fSwitchHeading = g_FMMC_STRUCT.sPlacedCheckpoint[0].fCheckPointRespawnSecondary
//								ACTIVATE_CAMERA_SWITCH()
//							ENDIF
							PRINTLN("[SEC CHECK3] - Going to pit stop placement menu")
							sFMMCMenu.iSelectedEntity = 0
							
							SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_SECONDARY_CHECKPOINT)
							PRINTLN("[ORANGE PROBS] - setting to secondary here 3")
							CLEAR_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
							PRINTLN("[ORANGE PROBS] - IS_BIT_SET(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY) = FALSE 2")
							IF g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].fCheckPointRespawnSecondary != 0.0
								sCurrentVarsStruct.fCreationHeading = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].fCheckPointRespawnSecondary
							ENDIF
							IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPoint)
								sFMMCmenu.fCreationHeightIncrease = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPoint.z
							ENDIF
							RESET_ENTITY_CREATION_MENU_ASAP(sCurrentVarsStruct)
							SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
						ENDIF
					ELIF sFMMCmenu.sMenuGoto[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] = eFmmc_UNIT_BASE
						IF sFMMCMenu.iSelectedEntity = -1
							g_FMMC_STRUCT_ENTITIES.sEditedUnit.sUnitVeh[sFMMCmenu.iUnitEntity].mnVehicleModel = GET_DEFAULT_MODEL_NAME_FOR_UNIT_VEHICLE(g_FMMC_STRUCT_ENTITIES.sEditedUnit.iUnitType)
						ENDIF
						sFMMCmenu.iVehicleLibrary = GET_CREATOR_VEHICLE_LIBRARY_FROM_MODEL(g_FMMC_STRUCT_ENTITIES.sEditedUnit.sUnitVeh[sFMMCmenu.iUnitEntity].mnVehicleModel)
						sFMMCmenu.iVehicleType = GET_CREATOR_VEHICLE_TYPE_FROM_MODEL(g_FMMC_STRUCT_ENTITIES.sEditedUnit.sUnitVeh[sFMMCmenu.iUnitEntity].mnVehicleModel)
						
						g_FMMC_STRUCT_ENTITIES.sEditedUnit.mnPedModel = GET_DEFAULT_MODEL_NAME_FOR_UNIT_PED(g_FMMC_STRUCT_ENTITIES.sEditedUnit.iUnitType)
						sFMMCMenu.iPedLibrary = GET_PED_LIBRARY_FROM_MODEL(g_FMMC_STRUCT_ENTITIES.sEditedUnit.mnPedModel, sFMMCMenu)
						sFMMCMenu.iPedType = GET_PED_TYPE_FROM_MODEL(g_FMMC_STRUCT_ENTITIES.sEditedUnit.mnPedModel, sFMMCMenu)
					ELIF sFMMCmenu.sMenuGoto[GET_CREATOR_MENU_SELECTION(sFMMCmenu)] = eFmmc_UNIT_VEH_SETUP
						sFMMCmenu.iUnitEntity = GET_CREATOR_MENU_SELECTION(sFMMCmenu)
						PRINTLN("[Units] sFMMCmenu.iUnitEntity set to: ", sFMMCmenu.iUnitEntity)
						IF sFMMCMenu.iSelectedEntity = -1
							g_FMMC_STRUCT_ENTITIES.sEditedUnit.sUnitVeh[sFMMCmenu.iUnitEntity].mnVehicleModel = GET_DEFAULT_MODEL_NAME_FOR_UNIT_VEHICLE(g_FMMC_STRUCT_ENTITIES.sEditedUnit.iUnitType)
							g_FMMC_STRUCT_ENTITIES.sEditedUnit.sUnitVeh[sFMMCmenu.iUnitEntity].iVehicleModPreset = -1
						ENDIF
						sFMMCmenu.iVehicleLibrary = GET_CREATOR_VEHICLE_LIBRARY_FROM_MODEL(g_FMMC_STRUCT_ENTITIES.sEditedUnit.sUnitVeh[sFMMCmenu.iUnitEntity].mnVehicleModel)
						sFMMCmenu.iVehicleType = GET_CREATOR_VEHICLE_TYPE_FROM_MODEL(g_FMMC_STRUCT_ENTITIES.sEditedUnit.sUnitVeh[sFMMCmenu.iUnitEntity].mnVehicleModel)
						
					ENDIF
					
					PRINTSTRING("Set up menu")PRINTNL()
					//If it is then reset up the menu
					GO_TO_MENU(sFMMCMenu, sFMMCdata)
					
					IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = OPTION_RACE_CLASS_CHOOSE
						SET_CREATOR_MENU_SELECTION(sFMMCmenu, iClassSelection)
					ELSE
						SET_CREATOR_MENU_SELECTION(sFMMCmenu, 0)
					ENDIF
					IF sFMMCmenu.sActiveMenu = eFmmc_RC_SELECT_CLASSES
						INT iLoop
						FOR iLoop = 0 TO (sFMMCmenu.iCurrentMenuLength -1)
							IF NOT IS_BIT_SET(sFMMCmenu.iClassActive,iLoop)
								PRINTLN("NOT AVAILABLE = ", iLoop)
								IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = iLoop
									SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu)+1)
								ENDIF
							ENDIF	
						ENDFOR
					ELIF sFMMCmenu.sActiveMenu = eFmmc_PAN_CAM_BASE
					OR sFMMCmenu.sActiveMenu = eFmmc_FINISH_CAM_BASE
					OR sFMMCmenu.sActiveMenu = eFmmc_PHOTO_CAM_BASE
						IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
							sCurrentVarsStruct.iMenuState = MENU_STATE_SWITCH_CAM
						ENDIF
					ELIF sFMMCmenu.sActiveMenu = eFmmc_PUBLIC_ZONES
						PRINTLN("RETURN_CIRCLE_MENU_SELECTIONS - Setting public menu default parameters")
						//Set up for the pit stop
						sFMMCMenu.sMenuZone.fRadius = 5.0
						sFMMCMenu.sMenuZone.fHeight = 3.0
						sFMMCMenu.sMenuZone.fZoneValue = 100.0
						sFMMCMenu.sMenuZone.fZoneValue2 = 15.0
						sFMMCMenu.sMenuZone.sPublicZoneData.fZone_Length = 20.0
					ENDIF
					RESET_UP_BUTTON_HELP()
					REFRESH_MENU(sFMMCMenu)

					RETURN eFmmc_Action_Null		
				ENDIF
				
				IF sFMMCmenu.sActiveMenu = eFmmc_PAN_CAM_BASE
				AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = 0
					IF bInitialIntroCamSetup
						RETURN eFmmc_Action_Null
					ELIF GET_DISTANCE_BETWEEN_COORDS(g_FMMC_STRUCT.vStartPos, GET_ENTITY_COORDS(PLAYER_PED_ID())) > 100
						PLAY_SOUND_FRONTEND(-1, "ERROR", GET_SOUND_SET_FROM_CREATOR_TYPE())
						PRINTSTRING("ERROR SOUND EFFECT")PRINTNL()
						sCurrentVarsStruct.bDisplayFailReason = TRUE
						sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()
						sCurrentVarsStruct.sFailReason = "FMMC_ER_023"
						RETURN eFmmc_Action_Null
					ENDIF
				ENDIF
				
				IF sFMMCmenu.sActiveMenu = eFmmc_FINISH_CAM_BASE
					VECTOR vCoords
					
					IF IS_RACE_P2P()
						vCoords = g_FMMC_STRUCT.sPlacedCheckpoint[g_FMMC_STRUCT.iNumberOfCheckPoints - 1].vCheckPoint
					ELSE
						vCoords = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
					ENDIF
					
					IF bInitialIntroCamSetup
						RETURN eFmmc_Action_Null
					ELIF GET_DISTANCE_BETWEEN_COORDS(vCoords, GET_ENTITY_COORDS(PLAYER_PED_ID())) > 100
						PLAY_SOUND_FRONTEND(-1, "ERROR", GET_SOUND_SET_FROM_CREATOR_TYPE())
						PRINTSTRING("ERROR SOUND EFFECT")PRINTNL()
						sCurrentVarsStruct.bDisplayFailReason = TRUE
						sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()
						sCurrentVarsStruct.sFailReason = "FMMC_ER_038"
						RETURN eFmmc_Action_Null
					ENDIF
				ENDIF
				
				IF sFMMCmenu.sActiveMenu != eFmmc_ROAMING_SPECTATOR_OPTIONS
				AND sFMMCmenu.sActiveMenu != eFmmc_DEV_AMBIENT_OPTIONS
					RETURN  sFMMCmenu.sMenuAction[GET_CREATOR_MENU_SELECTION(sFMMCmenu)]
				ENDIF
				
			ENDIF
		ELSE
			IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TOP_MENU_PUBLISH
				OR GET_CREATOR_MENU_SELECTION(sFMMCmenu) = TOP_MENU_SAVE
					CHECK_FOR_BLOCKED_PRIVILEGES(sFMMCmenu)
				ENDIF
			ENDIF
			
			PLAY_SOUND_FRONTEND(-1, "ERROR", GET_SOUND_SET_FROM_CREATOR_TYPE())
			PRINTSTRING("ERROR SOUND EFFECT")PRINTNL()								
		ENDIF
	ENDIF
	
	IF FMMC_IS_CANCEL_JUST_PRESSED(sFMMCmenu)
	OR SHOULD_FORCE_MENU_BACKOUT(sFMMCMenu)
	
		sCurrentVarsStruct.bDisplayFailReason = FALSE
		IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
		OR sFMMCmenu.sActiveMenu = eFmmc_RACE_CREATOR_RECORDINGS
			BOOL bCancelEverything = TRUE

			IF (sFMMCMenu.iCurrentMenuSection != MENU_SECTION_DEFAULT 
			AND GET_MENU_SECTION_FROM_MENU(sFMMCmenu.sMenuBack) = sFMMCMenu.iCurrentMenuSection)
			OR SHOULD_FORCE_MENU_BACKOUT(sFMMCMenu)
				bCancelEverything = FALSE
			ENDIF
			
			IF bCancelEverything
				CANCEL_ENTITY_CREATION(sFMMCmenu.iEntityCreation)
			ENDIF
			
			sCurrentVarsStruct.bResetUpHelp = TRUE
			IF IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
				IF IS_AIR_RACE_CREATOR()
				AND g_FMMC_STRUCT.iRaceMode = ciRACE_SUB_TYPE_GTA
					IF IS_BIT_SET(g_FMMC_STRUCT.iAvailableVehicleBitSet[GET_RACE_CLASS_FROM_MENU(eFmmc_RC_SELECT_HELIS, sFMMCmenu)], 3) 
					AND IS_BIT_SET(g_FMMC_STRUCT.iAvailableVehicleBitSet[GET_RACE_CLASS_FROM_MENU(eFmmc_RC_SELECT_HELIS, sFMMCmenu)], 4)
						g_FMMC_STRUCT.iRaceMode = ciRACE_SUB_TYPE_STANDARD
					ENDIF
				ENDIF
				
				PLAY_SOUND_FRONTEND(-1, "BACK", GET_SOUND_SET_FROM_CREATOR_TYPE())
				BOOL bOnlyCycles
				IF IS_ANY_CLASS_VALID(sFMMCmenu, bOnlyCycles)
				OR g_FMMC_STRUCT.iVehicleModel = 99
				
					PRINTLN("VALID CLASSES")
					
					//Check to make sure our current selection is still valid - If not start list from 0 and check what is
					IF NOT IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet, g_FMMC_STRUCT.iRaceClass)
						SET_RACE_CLASS(0)
						CHECK_VALID_CLASSES(sFMMCmenu)
					ENDIF
					
					INT iMaxValue
					iMaxValue = GET_SELECTION_MAX_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iRaceClass)+1	
					iMaxValue += GET_SELECTION_MAX_DLC_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iRaceClass)
					IF NOT IS_AIR_RACE(g_FMMC_STRUCT.iRaceType)
					AND NOT IS_BOAT_RACE(g_FMMC_STRUCT.iRaceType)
						iMaxValue--
					ENDIF
					
					PRINTLN("CHECK IF VEHMO IS TOO HIGH. g_FMMC_STRUCT.iVehicleModel = ", g_FMMC_STRUCT.iVehicleModel, ", iMaxValue = ", iMaxValue)
					
					IF g_FMMC_STRUCT.iVehicleModel > iMaxValue
						g_FMMC_STRUCT.iVehicleModel = iMaxValue
					ENDIF
					GET_AVAILABLE_DEFAULT_VEHICLE_FROM_AVAILABLE_ONES_IN_cLASS(iMaxValue)
					
					IF sFMMCmenu.sMenuBack != eFmmc_Null_item
						iClassSelection = GET_CREATOR_MENU_SELECTION(sFMMCmenu)
						
						IF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_CUSTOM
							PRINTLN("[1] Clearing start grid vehicles now!")
							DELETE_STARTING_GRID_VEHICLES()
							SET_BIT(iLocalBitSet, bMakeNewGridNeeded)
						ENDIF
						
						GO_BACK_TO_MENU(sFMMCMenu)
						CLEAR_BIT(iLocalBitSet, biHaveShownConfirmScreenInMenu)
						RESET_UP_BUTTON_HELP()
						IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
							DELETE_STARTING_GRID_VEHICLES()
						ENDIF
						IF SHOULD_CURRENT_SELECTION_BE_SKIPPED(sFMMCMenu)
							SET_CREATOR_MENU_SELECTION(sFMMCMenu, 0)
						ENDIF
					ENDIF
					
				ELSE
					
					IF g_FMMC_STRUCT.iVehicleModel = 99
						PRINTLN("g_FMMC_STRUCT.iVehicleModel = 99")
					ELSE
						PRINTLN("NO VALID CLASSES")
					ENDIF
					
					sCurrentVarsStruct.bDisplayFailReason = TRUE
					sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()	
					IF bOnlyCycles
						sCurrentVarsStruct.sFailReason = "FMMC_ER_037"
					ELIF sFMMCmenu.sActiveMenu = eFmmc_RC_SELECT_OPENWHEEL
						sCurrentVarsStruct.sFailReason = "FMMC_ER_036B"
					ELSE
						sCurrentVarsStruct.sFailReason = "FMMC_ER_036"
					ENDIF
					
					RESET_UP_BUTTON_HELP()
					
				ENDIF
			ELSE
				IF sFMMCmenu.sActiveMenu = eFmmc_STUNT_JUMP_BASE
					PLAY_SOUND_FRONTEND(-1, "BACK", GET_SOUND_SET_FROM_CREATOR_TYPE())
					sStuntJump.iSwitchingINT = CREATION_STAGE_WAIT
					IF g_FMMC_STRUCT.iNumberOfSj < FMMC_MAX_NUM_STUNTJUMPS
						g_FMMC_STRUCT.sStuntJumps[g_FMMC_STRUCT.iNumberOfSj].vStartPos = <<0,0,0>>
						g_FMMC_STRUCT.sStuntJumps[g_FMMC_STRUCT.iNumberOfSj].vEndPos = <<0,0,0>>
						g_FMMC_STRUCT.sStuntJumps[g_FMMC_STRUCT.iNumberOfSj].vCameraPos = <<0,0,0>>
					ENDIF
					SET_LONG_BIT(sFMMCMenu.iBitActive,STU_MENU_ITEM_STR)
					CLEAR_LONG_BIT(sFMMCMenu.iBitActive,STU_MENU_ITEM_END)
					CLEAR_LONG_BIT(sFMMCMenu.iBitActive,STU_MENU_ITEM_CAM)
				ELIF sFMMCmenu.sActiveMenu = eFmmc_SNAPPING_OPTIONS
				OR sFMMCmenu.sActiveMenu = eFmmc_PROP_ADVANCED_OPTIONS
					CHECK_IF_SNAPPING_SHOULD_BE_TURNED_OFF(sFMMCmenu)
				ELIF sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE
				OR sFMMCmenu.iEntityCreation != CREATION_TYPE_PROPS
					sFMMCmenu.bChainSnapBroken = FALSE
					sPropStruct.iRotTimerStart = -1
					sFMMCmenu.bForceRotate = FALSE
				ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
					//sFMMCmenu.iCurrentCheckpointTransform = -1
					sFMMCMenu.iCurrentAxis = FREE_ROTATION_NORMAL
				ELIF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_BASE
					sFMMCMenu.iCurrentTransformIndex = -1
					CHECK_FOR_POTENTIAL_INVALID_CHECKPOINTS()
				ELIF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_CUSTOM
					IF DOES_ANOTHER_TRANSFORM_HAVE_THIS_MODEL()
					OR (GET_USED_CREATOR_BUDGET() >= 1 AND NOT FMMC_IS_ROCKSTAR_DEV())
						IF sFMMCMenu.iCurrentTransformIndex > -1
							g_FMMC_STRUCT.mnTransformModel[sFMMCMenu.iCurrentTransformIndex] = DUMMY_MODEL_FOR_SCRIPT
						ENDIF
						IF(GET_USED_CREATOR_BUDGET() >= 1 AND NOT FMMC_IS_ROCKSTAR_DEV())
							sCurrentVarsStruct.bDisplayFailReason = TRUE
							sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()
							sCurrentVarsStruct.sFailReason = "FMMC_ER_CTMM"
						ENDIF
					ELSE
						PLAY_SOUND_FRONTEND(-1, "YES", GET_SOUND_SET_FROM_CREATOR_TYPE())
					ENDIF
				ENDIF
				
				IF (sFMMCMenu.iSelectedEntity != -1 AND NOT bSubmenuActive)
				OR sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
					IF sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT
						SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_CHECKPOINT)
					ENDIF
					sFMMCMenu.iSelectedEntity = -1
					REFRESH_MENU(sFMMCmenu)
				ELSE
					IF sFMMCmenu.sMenuBack != eFmmc_Null_item
						PLAY_SOUND_FRONTEND(-1, "BACK", GET_SOUND_SET_FROM_CREATOR_TYPE())
						
						IF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_CUSTOM
							PRINTLN("[2] Clearing start grid vehicles now!")
							DELETE_STARTING_GRID_VEHICLES()
							SET_BIT(iLocalBitSet, bMakeNewGridNeeded)
						ENDIF
						
						GO_BACK_TO_MENU(sFMMCMenu)
						REFRESH_MENU(sFMMCmenu)
						RESET_UP_BUTTON_HELP()
						IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
							DELETE_STARTING_GRID_VEHICLES()
						ENDIF
						CLEAR_BIT(iLocalBitSet, biHaveShownConfirmScreenInMenu)
						IF SHOULD_CURRENT_SELECTION_BE_SKIPPED(sFMMCMenu)
							SET_CREATOR_MENU_SELECTION(sFMMCMenu, 0)
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_X)
		IF sFMMCmenu.sActiveMenu = eFmmc_RC_SELECT_CLASSES
			PLAY_SOUND_FRONTEND(-1, "EDIT", GET_CREATOR_SPECIFIC_SOUND_SET())
			GO_TO_MENU(sFMMCmenu, sFMMCdata, GET_RACE_CLASS_MENU_GO_TO(GET_RACE_CLASS_FROM_MENU(sFMMCmenu.sActiveMenu, sFMMCmenu)))
			RESET_UP_BUTTON_HELP()
			RETURN eFmmc_Action_Null
		ELIF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_BASE
			IF g_FMMC_STRUCT.mnTransformModel[sFMMCmenu.iCurrentSelection+1] != DUMMY_MODEL_FOR_SCRIPT
				REMOVE_TRANSFORM_FROM_POOL(sFMMCmenu.iCurrentSelection+1)
				REFRESH_MENU(sFMMCMenu)
				RESET_RACE_TEST(sFMMCmenu)
				PLAY_SOUND_FRONTEND(-1, "DELETE", GET_CREATOR_SPECIFIC_SOUND_SET())
			ENDIF
		ELIF sFMMCmenu.sActiveMenu = efmmc_ARENAMENUS_TOP
			IF (GET_CREATOR_MENU_SELECTION(sFMMCMenu) = ARENA_OPTIONS_ACTIVATE_ARENA AND FMMC_IS_ROCKSTAR_DEV())
				IF IS_INTERIOR_VALID_TO_WARP_TO()
					sCurrentVarsStruct.iMenuState = MENU_STATE_SWITCH_CAM
					bInteriorWarp = TRUE
				ENDIF
			ENDIF
		ELIF sFMMCmenu.sActiveMenu = eFMMC_AVAILABLE_VEHICLE_LIBRARIES
			IF (GET_CREATOR_MENU_SELECTION(sFMMCmenu) - ARENA_R_VEHICLE_LIST_MAX) >= 0
				sFMMCmenu.iVehicleLibrary = GET_CREATOR_MENU_SELECTION(sFMMCmenu) - (ARENA_R_VEHICLE_LIST_MAX)
			ENDIF
			//If it is then reset up the menu
			GO_TO_MENU(sFMMCmenu, sFMMCdata, eFMMC_AVAILABLE_VEHICLES)
		ELIF sFMMCmenu.sActiveMenu = efmmc_IPL_ISLAND
			IF IS_BIT_SET(iIPLLoadBitSet, ciIPLBS_IslandLoaded)
						
				vIPLSelected = GET_ISLAND_IPL_WARP_LOCATION(sFMMCmenu)
				
				IF NOT IS_VECTOR_ZERO(vIPLSelected)
					IF VDIST(GET_ENTITY_COORDS(PLAYER_PED_ID()), vIPLSelected) > 100
						IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
							SWAP_CAMERAS(sCamData, sFMMCdata, sFMMCMenu, sCurrentVarsStruct, TRUE, FALSE, TRUE)
						ENDIF
					
						SET_ENTITY_COORDS(PLAYER_PED_ID(), vIPLSelected)
					ENDIF
				ENDIF
			ENDIF
		ELIF sFMMCmenu.sActiveMenu = eFmmc_DEV_ONLY_OPTIONS
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = DEVONLY_RACE_SET_POST_SPAWN
				g_FMMC_STRUCT.vPostMissionPos[sFMMCmenu.iSelectedTeam] = <<0,0,0>>
				REFRESH_MENU(sFMMCmenu)
			ENDIF
		ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
			IF NOT IS_BIT_SET(sFMMCmenu.iCachedHelpBitset, FMMC_HELP_BUTTON_DELETE)
				IF IS_BIT_SET(sFMMCMenu.iFMMCMenuBitset2, ciFMMCmenuBS2_ToggleRaceCheckpointTriggerDisplay)
					CLEAR_BIT(sFMMCMenu.iFMMCMenuBitset2, ciFMMCmenuBS2_ToggleRaceCheckpointTriggerDisplay)
				ELSE
					SET_BIT(sFMMCMenu.iFMMCMenuBitset2, ciFMMCmenuBS2_ToggleRaceCheckpointTriggerDisplay)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	IF sFMMCmenu.sActiveMenu = eFmmc_HELP_TEXT_SETUP
		FOR i = 0 TO ci_CHECKPOINT_HELP_TEXT_MAX-1
			PRINTLN("[RCC][CUSTOM HELP TEXT][ON-SCREEN KEYBOARD] is ", i, " set")
			IF IS_BIT_SET(iHelpTextEditing, i)
				PRINTLN("[RCC][CUSTOM HELP TEXT][ON-SCREEN KEYBOARD] ", i, " is set. calling run keyboard")
				IF DEAL_WITH_SETTING_CUSTOM_HELP_TEXT(sFMMCendStage, i)
					REFRESH_MENU(sFMMCmenu)
					CLEAR_BIT(iHelpTextEditing, i)
					PRINTLN("[RCC][CUSTOM HELP TEXT][ON-SCREEN KEYBOARD] Hiding: " , i)
				ELSE
					PRINTLN("[RCC][CUSTOM HELP TEXT][ON-SCREEN KEYBOARD] showing: ", i)
				ENDIF
			ENDIF
		ENDFOR	
	ENDIF
	
	IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
		IF NOT IS_BIT_SET(iHelpBitSet, biEditingCheckPoint)
		AND NOT IS_AVAILABLE_VEHICLE_SELECTION_ACTIVE(sFMMCMenu)
		AND sFMMCmenu.sActiveMenu != eFmmc_MAIN_OPTIONS_BASE
		AND sFMMCmenu.sActiveMenu != eFmmc_PAN_CAM_BASE
		AND sFMMCmenu.sActiveMenu != eFmmc_PHOTO_CAM_BASE
		AND sFMMCmenu.sActiveMenu != eFmmc_FINISH_CAM_BASE
		AND bSwitchingCam = FALSE
		AND NOT(HAS_CURRENT_PROP_BEEN_FREE_ROTATED(sFMMCmenu) AND IS_PC_VERSION() AND IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL))
		AND NOT	IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_RACE_PATH_LOCKED)
			IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, GET_CREATOR_SWITCH_CAMERA_BUTTON())
			OR IS_BIT_SET(iHelpBitSet, biSwitchCheckActive)
			OR IS_BIT_SET(sFMMCmenu.iCreatorInfoBitset, ciCIB_SWITCH_CAMERA_NOW)
				IF sCurrentVarsStruct.bitsetOkToPlace = BS_CAN_PLACE
				OR IS_AIR_RACE_CREATOR()
					IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
							
							IF IS_AIR_RACE_CREATOR()
							AND sFMMCmenu.sActiveMenu != eFmmc_CHECKPOINT_BASE
								sCurrentVarsStruct.vCoronaPos = GET_CAM_COORD(GET_RENDERING_CAM())
							ENDIF
							
							CLEAR_BIT(sFMMCmenu.iCreatorInfoBitset, ciCIB_SWITCH_CAMERA_NOW)
							
							IF iCurNumberOfRecordingNodes > 0
							AND CURRENTLY_RECORDING_PATH()
								SET_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_CUTOFF_RECORDING_ASAP)
								PRINTLN("[RacePathRecordings] Setting ciCIB_CUTOFF_RECORDING_ASAP due to switching cam!")
							ENDIF
							
							IF IS_BOAT_RACE_CREATOR()
							AND NOT IS_CHECK_POINT_ON_WATER(sCurrentVarsStruct)
								
								PRINTSTRING("GROUND NOT WATER CLEAR THE BIT")PRINTNL()
								sCurrentVarsStruct.bDisplayFailReason = TRUE
								sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()
								sCurrentVarsStruct.sFailReason = "FMMC_ER_032"
								
								PLAY_SOUND_FRONTEND(-1, "ERROR", GET_SOUND_SET_FROM_CREATOR_TYPE())
								CLEAR_BIT(iHelpBitSet, biSwitchCheckActive)
								
							ELIF NOT FMMC_IS_THIS_A_SLOPE(sCurrentVarsStruct.vCoronaPos, NULL, 12, (ciSTART_CHECK_POINT_SIZE *0.5), DEFAULT, DEFAULT, IS_VEHICLE_MODEL_WATER_BASED(mnRaceCar))
							OR IS_AIR_RACE_CREATOR()
								IF NOT IS_BIT_SET(iHelpBitSet, biSwitchCheckActive)
									SET_BIT(iHelpBitSet, biSwitchCheckActive)
									sCurrentVarsStruct.sCoronaShapeTest.vPos = sCurrentVarsStruct.vCoronaPos
									sCurrentVarsStruct.sCoronaShapeTest.bDoStartShapeTest = TRUE
									IS_AREA_AROUND_CORONA_CLEAR(sCurrentVarsStruct.sCoronaShapeTest, 5.0 , sCurrentVarsStruct.bFirstShapeTestCheckDone, NULL, PLAYER_PED_ID())
								ENDIF
								IF IS_AREA_AROUND_CORONA_CLEAR(sCurrentVarsStruct.sCoronaShapeTest, 5.0 , sCurrentVarsStruct.bFirstShapeTestCheckDone, NULL, PLAYER_PED_ID())
									IF IS_BOAT_RACE_CREATOR()
									OR IS_CURRENT_VEHICLE_BOAT(mnRaceCar)
										IF IS_CHECK_POINT_ON_WATER(sCurrentVarsStruct)
											IF NOT IS_SCREEN_FADING_OUT()
												PRINTSTRING("DOING FADE OUT MOVING TO SWITCH CAM CLASS")PRINTNL()
												DO_SCREEN_FADE_OUT(500)
												vCoronaTemp = sCurrentVarsStruct.vCoronaPos
												sCurrentVarsStruct.iMenuState = MENU_STATE_SWITCH_CAM
												sCurrentVarsStruct.bResetUpHelp = TRUE
											ENDIF
										ELSE
											PRINTSTRING("Water Race - We are NOT over water do not switch")PRINTNL()
										ENDIF
									ELSE
										IF NOT IS_CHECK_POINT_ON_WATER(sCurrentVarsStruct)
										OR IS_AIR_RACE_CREATOR()
											IF NOT IS_SCREEN_FADING_OUT()
												PRINTSTRING("DOING FADE OUT MOVING TO SWITCH CAM CLASS")PRINTNL()
												DO_SCREEN_FADE_OUT(500)
												vCoronaTemp = sCurrentVarsStruct.vCoronaPos
												sCurrentVarsStruct.iMenuState = MENU_STATE_SWITCH_CAM
												sCurrentVarsStruct.bResetUpHelp = TRUE
											ENDIF
										ELSE
											PRINTSTRING("Land Race - We are over water do not switch")PRINTNL()
										ENDIF
									ENDIF
								ELSE
									IF sCurrentVarsStruct.sCoronaShapeTest.bDoStartShapeTest = FALSE
										PRINTSTRING("AREA NOT CLEAR, CLEAR THE BIT")PRINTNL()
										sCurrentVarsStruct.bDisplayFailReason = TRUE
										sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()
										sCurrentVarsStruct.sFailReason = "FMMC_ER_016"
										PLAY_SOUND_FRONTEND(-1, "ERROR", GET_SOUND_SET_FROM_CREATOR_TYPE())
										CLEAR_BIT(iHelpBitSet, biSwitchCheckActive)
									ENDIF
								ENDIF
							ELSE
								PRINTSTRING("GROUND NOT FLAT CLEAR THE BIT")PRINTNL()
								sCurrentVarsStruct.bDisplayFailReason = TRUE
								sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()
								sCurrentVarsStruct.sFailReason = "FMMC_ER_017"
								
								PLAY_SOUND_FRONTEND(-1, "ERROR", GET_SOUND_SET_FROM_CREATOR_TYPE())
								CLEAR_BIT(iHelpBitSet, biSwitchCheckActive)
							ENDIF
					ELSE
						IF IS_BIT_SET(sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_ACTIVE)
							CLEAR_BIT(sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_ACTIVE)
							SET_BIT(iHelpBitSet, biSwitchCheckActive)
						ELSE
							IF NOT IS_SCREEN_FADED_OUT()
								PRINTSTRING("doing fade out when we are on ground")PRINTNL()
								DO_SCREEN_FADE_OUT(500)
								sCurrentVarsStruct.iMenuState = MENU_STATE_SWITCH_CAM
								sCamData.camPos = GET_ENTITY_COORDS(PLAYER_PED_ID()) + <<0.0, 0.0, 35.0>>
								sCurrentVarsStruct.bResetUpHelp = TRUE
								PRINTSTRING("WE ARE ON GROUND SWAP CAMERA AND CLEAR BIT")PRINTNL()
							ENDIF
						ENDIF
					ENDIF
				ELSE
					PLAY_SOUND_FRONTEND(-1, "ERROR", GET_SOUND_SET_FROM_CREATOR_TYPE())
					PRINTSTRING("CANT SWITCH ERROR SOUND EFFECT!!!")PRINTNL()
					sCurrentVarsStruct.bDisplayFailReason = TRUE
					sCurrentVarsStruct.iFailDescriptionTimer = GET_GAME_TIMER()
					sCurrentVarsStruct.sFailReason = "FMMC_ER_026"
				ENDIF
			ENDIF
		ELSE
			IF IS_BIT_SET(iHelpBitSet, biEditingCheckPoint)
			AND sFMMCmenu.sActiveMenu != eFmmc_CHECKPOINT_BASE
			AND sFMMCmenu.sActiveMenu != efmmc_CHECKPOINT_DEV_OPTIONS
			AND sFMMCmenu.sActiveMenu != eFmmc_CHECKPOINT_ASS_VECTOR
			AND sFMMCmenu.sActiveMenu != eFmmc_CHECKPOINT_OVERRIDE
				CLEAR_BIT(iHelpBitSet, biEditingCheckPoint)
			ENDIF
		ENDIF
	ENDIF
	
	IF NOT sFMMCendStage.bHasValidROS
		sFMMCendStage.bHasValidROS = NETWORK_HAS_VALID_ROS_CREDENTIALS()
		IF sFMMCendStage.bHasValidROS //clear any SC unavailable messages
			REFRESH_MENU(sFMMCMenu)
		ENDIF
	ENDIF
	
	IF FMMC_CURSOR_IS_NEW_SELECTION(sFMMCmenu)
		REFRESH_MENU(sFMMCMenu)
		sCurrentVarsStruct.bResetUpHelp = TRUE
	ENDIF
	
	IF MENU_CONTROL_DOWN_CREATOR(menuScrollController)
		IF sFMMCmenu.iCurrentMenuLength > 1
			PLAY_SOUND_FRONTEND(-1, "NAV_UP_DOWN", GET_SOUND_SET_FROM_CREATOR_TYPE())
			PRINTSTRING("SCROLL SOUND EFFECT 1")PRINTNL()
		ENDIF
		SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu)+1)
		WHILE DEAL_WITH_SKIPPING_EMPTY_OPTIONS(1)
			PRINTLN("[TMS] Skipping options... (down)")
		ENDWHILE
		REFRESH_MENU(sFMMCMenu)
		sCurrentVarsStruct.bResetUpHelp = TRUE
	ENDIF
	
	IF MENU_CONTROL_UP_CREATOR(menuScrollController)
		IF sFMMCmenu.iCurrentMenuLength > 1
			PLAY_SOUND_FRONTEND(-1, "NAV_UP_DOWN", GET_SOUND_SET_FROM_CREATOR_TYPE())
			PRINTSTRING("SCROLL SOUND EFFECT 2")PRINTNL()
		ENDIF
		SET_CREATOR_MENU_SELECTION(sFMMCmenu, GET_CREATOR_MENU_SELECTION(sFMMCmenu)-1)
		WHILE DEAL_WITH_SKIPPING_EMPTY_OPTIONS(-1)
			PRINTLN("[TMS] Skipping options (up)...")
		ENDWHILE
		REFRESH_MENU(sFMMCMenu)
		sCurrentVarsStruct.bResetUpHelp = TRUE
	ENDIF
	
	IF IS_THIS_OPTION_SELECTABLE()
	AND IS_THIS_OPTION_TOGGLEABLE()
		IF (IS_THIS_OPTION_A_MENU_GOTO() AND sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE)
		OR NOT IS_THIS_OPTION_A_MENU_GOTO()
			IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) > 31
				PRINTLN("PD SHITTY MENU ITEMS - through checks ")
			ENDIF
			IF sFMMCmenu.sActiveMenu = eFMMC_OFFSET_POSITION AND (GET_CREATOR_MENU_SELECTION(sFMMCmenu) >= PROP_MENU_OFFSET_X AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) <= PROP_MENU_OFFSET_Z)
			OR sFMMCmenu.sActiveMenu = eFMMC_OFFSET_ROTATION AND (GET_CREATOR_MENU_SELECTION(sFMMCmenu) >= PROP_MENU_OFFSET_X AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) <= PROP_MENU_OFFSET_Z)
				IF IS_BIT_SET(sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_USE_POSITION_OFFSET)
				OR IS_BIT_SET(sFMMCmenu.iPlacementOverrides, ciBS_PLACEMENT_OVERRIDE_USE_ROTATION_OFFSET)
					CLEAR_BIT(menuScrollController.iBitSet, 2)	//Left
					CLEAR_BIT(menuScrollController.iBitSet, 3)	//Right
				ENDIF
			ENDIF
			IF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_ASS_VECTOR
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) != CHECKPOINT_ASS_VECTOR_PURPOSE
					CLEAR_BIT(menuScrollController.iBitSet, 2)	//Left
					CLEAR_BIT(menuScrollController.iBitSet, 3)	//Right
				ENDIF
			ENDIF
			INT iChange = 0
			IF MENU_CONTROL_LEFT_CREATOR(menuScrollController)
				iChange = -1
			ELIF MENU_CONTROL_RIGHT_CREATOR(menuScrollController)
				iChange = 1
			ENDIF
			
			IF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_ASS_VECTOR
				IF sFMMCMenu.iSelectedEntity >= 0 AND sFMMCMenu.iSelectedEntity < GET_FMMC_MAX_NUM_CHECKPOINTS()
					IF (sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT)
						IF NOT IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT_SECONDARY)
							DRAW_LINE(sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>>, sCurrentVarsStruct.vCoronaPos + sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary, 255, 0, 0, 255)
							
							DRAW_POLY(sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary + <<0.5, 0.0, 0.0>>,
									  sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary + <<0.0, 0.5, 0.0>>,
									  sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary + <<0.0, -0.5, 0.0>>,
									  255, 0, 0, 255)
							
							DRAW_POLY(sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary + <<-0.5, 0.0, 0.0>>,
									  sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary + <<0.0, -0.5, 0.0>>,
									  sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary + <<0.0, 0.5, 0.0>>,
									  255, 0, 0, 255)
							DRAW_LINE(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary + <<0.0, 0.0, 0.1>>, g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary, 255, 0, 0, 255)
							
							DRAW_POLY(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary + <<0.5, 0.0, 0.0>>,
									  g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary + <<0.0, 0.5, 0.0>>,
									  g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary + <<0.0, -0.5, 0.0>>,
									  255, 0, 0, 255)
							
							DRAW_POLY(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary + <<-0.5, 0.0, 0.0>>,
									  g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary + <<0.0, -0.5, 0.0>>,
									  g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPointSecondary + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverrideSecondary + <<0.0, 0.5, 0.0>>,
									  255, 0, 0, 255)
						ENDIF
					ELSE
						IF NOT IS_BIT_SET(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_CUSTOM_RESPAWN_ROT)
							DRAW_LINE(sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>>, sCurrentVarsStruct.vCoronaPos + sFMMCmenu.vCurrentCheckpointArrowDirectionOverride, 255, 0, 0, 255)
							
							DRAW_POLY(sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverride + <<0.5, 0.0, 0.0>>,
									  sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverride + <<0.0, 0.5, 0.0>>,
									  sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverride + <<0.0, -0.5, 0.0>>,
									  255, 0, 0, 255)
							
							DRAW_POLY(sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverride + <<-0.5, 0.0, 0.0>>,
									  sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverride + <<0.0, -0.5, 0.0>>,
									  sCurrentVarsStruct.vCoronaPos + <<0.0, 0.0, 0.1>> + sFMMCmenu.vCurrentCheckpointArrowDirectionOverride + <<0.0, 0.5, 0.0>>,
									  255, 0, 0, 255)
							DRAW_LINE(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPoint + <<0.0, 0.0, 0.1>>, g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPoint + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverride, 255, 0, 0, 255)
							
							DRAW_POLY(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPoint + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverride + <<0.5, 0.0, 0.0>>,
									  g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPoint + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverride + <<0.0, 0.5, 0.0>>,
									  g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPoint + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverride + <<0.0, -0.5, 0.0>>,
									  255, 0, 0, 255)
							
							DRAW_POLY(g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPoint + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverride + <<-0.5, 0.0, 0.0>>,
									  g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPoint + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverride + <<0.0, -0.5, 0.0>>,
									  g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckPoint + <<0.0, 0.0, 0.1>> + g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iCheckpointNum].vCheckpointArrowDirectionOverride + <<0.0, 0.5, 0.0>>,
									  255, 0, 0, 255)
						ENDIF
					ENDIF
				ENDIF
			ENDIF
			
			IF sFMMCmenu.sActiveMenu =  eFmmc_DEV_PROOFS_OPTIONS
				EDIT_DEV_PLAYER_PROOFS_OPTIONS_MENU(sFMMCMenu, sFMMCendStage, sCurrentVarsStruct, iChange)
			ENDIF
			
			IF sFMMCmenu.sActiveMenu = eFmmc_ROAMING_SPECTATOR_OPTIONS
				EDIT_ROAMING_SPECTATOR_OPTIONS_MENU(sFMMCmenu, sFMMCendStage, sCurrentVarsStruct, iChange)
			ENDIF
			
			IF sFMMCmenu.sActiveMenu = eFmmc_DEV_AMBIENT_OPTIONS
				EDIT_DEV_AMBIENT_OPTIONS(sFMMCmenu, sFMMCendStage, iChange)
			ENDIF
			
			IF sFMMCmenu.sActiveMenu = eFMMC_Race_Public_Lobby_Options
				IF GET_CREATOR_MENU_SELECTION(sFMMCmenu) = ciRACE_LOBBY_MIN_LAPS
					IF (iChange != 0
					AND g_FMMC_STRUCT.iMinimumLaps + iChange > g_FMMC_STRUCT.iNumLaps)
					AND NOT IS_BIT_SET(iLocalBitSet, biHaveShownConfirmScreenInMenu)
					AND g_FMMC_STRUCT.iNumLaps != GET_MAXIMUM_VALUE_FOR_MINIMUM_LAPS()-1
						sCurrentVarsStruct.iLastChangeValue = iChange
						TRIGGER_CONFIRMATION_SCREEN(sCurrentVarsStruct, "SC_AYS", "RC_MNL_CH")
					ELSE
						EDIT_PUBLIC_LOBBY_RACE_OPTIONS(sFMMCMenu, iChange, sFMMCendStage)
					ENDIF
				ENDIF
			ENDIF
			
			IF iChange != 0
				PLAY_SOUND_FRONTEND(-1, "NAV_UP_DOWN", GET_SOUND_SET_FROM_CREATOR_TYPE())
				PRINTSTRING("SCROLL SOUND EFFECT 5")PRINTNL()
				EDIT_MENU_OPTIONS(iChange)
			ENDIF
			
		ENDIF
	ENDIF
	//url:bugstar:4641525
	IF  sFMMCmenu.sActiveMenu = eFmmc_ON_GROUND_RACE_OPTIONS
		CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN)
		CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_OVERRIDDEN_SECONDARY)
		SET_OVERRIDE_POSITION_COORDS(sFMMCmenu, <<0,0,0>>)
		SET_CREATION_TYPE(sFMMCMenu, CREATION_TYPE_NONE)
		
		IF g_FMMC_STRUCT.iNumberOfCheckPoints = 0
			DELETE_STARTING_GRID_VEHICLES()
		ENDIF
		DELETE_CHECKPOINT_RESPAWN_VEHICLES()
	ELIF sFMMCmenu.sActiveMenu = eFmmc_PURSUIT_RACE_OPTION
	AND GET_CREATOR_MENU_SELECTION(sFMMCmenu) = PURSUIT_OPTION_EVASION_RADIUS
		DRAW_MARKER_SPHERE(g_FMMC_STRUCT.sPlacedCheckpoint[g_FMMC_STRUCT.iNumberOfCheckPoints-1].vCheckPoint, g_FMMC_STRUCT.fPursuitFinishEvasionRadius, 255, 0, 255, 0.25)
	ENDIF

	RETURN eFmmc_Action_Null
ENDFUNC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////               Testing The Race               //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

FUNC BOOL DOES_SECONDARY_CHECKPOINT_EXIST(INT iCheckpoint)
	IF IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary)
		RETURN FALSE
	ELSE
		RETURN TRUE
	ENDIF
ENDFUNC

FUNC VECTOR GET_CHECKPOINT_COORDS_FOR_TEST(INT iCheckpoint, BOOL bSecondary)
	IF NOT bSecondary
		RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPoint
	ELSE
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary)
			RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary
		ELSE
			//if the next secondary check doesn't exist, we want to go back onto the primary checkpoint
			RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPoint
		ENDIF
	ENDIF
ENDFUNC


FUNC VECTOR GET_CHECKPOINT_COORDS_FOR_RESPAWN_TEST(INT iCheckpoint, INT iRand, BOOL bSecondary)
	IF NOT bSecondary
		RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawn.vRespawnPos[iRand]
	ELSE
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary)
			RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawnSecondary.vRespawnPos[iRand]
		ELSE
			RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].sCheckpointRespawn.vRespawnPos[iRand]
		ENDIF
	ENDIF
ENDFUNC

FUNC FLOAT GET_CHECKPOINT_HEADING_FOR_RESPAWN_TEST(INT iCheckpoint, BOOL bSecondary)
	IF NOT bSecondary
		RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckPointRespawn
	ELSE
		IF g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckPointRespawnSecondary != 0.0
			RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckPointRespawnSecondary
		ELSE
			//if the next secondary check doesn't exist, we want to go back onto the primary heading
			RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckPointRespawn
		ENDIF
	ENDIF
ENDFUNC

FUNC FLOAT GET_CHECKPOINT_PITCH_FOR_RESPAWN_TEST(INT iCheckpoint, BOOL bSecondary)
	IF NOT bSecondary
		RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckPointPitch
	ELSE
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].vCheckPointSecondary)
			RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckPointPitchSecondary
		ELSE
			//if the next secondary check doesn't exist, we want to go back onto the primary heading
			RETURN g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].fCheckPointPitch
		ENDIF
	ENDIF
ENDFUNC

/// PURPOSE:
///    The "Test Completed" warning message. Also checks for the button presses to continue or restart.
PROC DO_END_TEST_RACE_MENU()
	
	SET_WARNING_MESSAGE_WITH_HEADER("FMMC_ENDTEST","FMMC_ENDTEST2", FE_WARNING_OKRETRY,"",FALSE,-1,"","",TRUE )
	IF IS_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
	OR IS_DISABLED_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
	OR IS_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL)
	OR IS_DISABLED_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL)
		sCurrentVarsStruct.iRaceStatus = TEST_RACE_CLEANUP
	ENDIF
	IF IS_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_X)
	OR IS_DISABLED_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_X)
		sCurrentVarsStruct.iRaceStatus = TEST_RACE_RESTART
	ENDIF
	
	IF CONTENT_IS_USING_ARENA()
		IF IS_SCREEN_FADED_IN()
			DO_SCREEN_FADE_OUT(0)
		ENDIF
	ENDIF
	
ENDPROC

FUNC BOOL HAS_CHECKPOINT_HELP_TEXT_BEEN_PLAYED()
	RETURN IS_BIT_SET(iHelpTextBitset, iHBS_CHECKPOINT_HELP_TEXT_PLAYED)
ENDFUNC

PROC CLEAR_CHECKPOINT_HELP_TEXT_BEEN_PLAYED()
	PRINTLN("[RCC][PROCESS_CHECKPOINT_HELP_TEXT] - Clearing: iHBS_CHECKPOINT_HELP_TEXT_PLAYED")
	CLEAR_BIT(iHelpTextBitset, iHBS_CHECKPOINT_HELP_TEXT_PLAYED)
ENDPROC

FUNC BOOL SHOULD_CHECKPOINT_HELP_TEXT_BE_PLAYED(INT iNextCheckpoint, INT iNextCheckpointData)
	IF g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpointData].iCheckpointHelpTextToUse > -1
		IF (g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpointData].iCheckpointHelpTextLap = iCurrentLap
		OR g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpointData].iCheckpointHelpTextLap = 0)
			IF NOT HAS_CHECKPOINT_HELP_TEXT_BEEN_PLAYED()
				VECTOR vPlayerCoords = GET_ENTITY_COORDS(GET_PLAYER_PED(PLAYER_ID()))
				VECTOR vNextCheckpointCoords = g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpoint].vCheckPoint
				VECTOR vNextCheckpointSecondaryCoords = g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpoint].vCheckPointSecondary
				FLOAT fDistance = TO_FLOAT(g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpointData].iCheckpointHelpTextTriggerRadius)
							
				IF VDIST2(vPlayerCoords, vNextCheckpointCoords) < POW(fDistance, 2)
				OR VDIST2(vPlayerCoords, vNextCheckpointSecondaryCoords) < POW(fDistance, 2)
					RETURN TRUE
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	RETURN FALSE
ENDFUNC

PROC PROCESS_CHECKPOINT_HELP_TEXT()

	INT iNextCheckpoint = iCurrentCheckpoint
	INT iNextCheckpointData = iNextCheckpoint + 1
	
	IF iNextCheckpointData > GET_FMMC_MAX_NUM_CHECKPOINTS() - 1
		iNextCheckpointData = 0
	ENDIF
	
	IF SHOULD_CHECKPOINT_HELP_TEXT_BE_PLAYED(iNextCheckpoint, iNextCheckpointData)
		IF IS_HELP_MESSAGE_BEING_DISPLAYED()
			CLEAR_HELP(TRUE)
		ENDIF
		
		PRINTLN("[RCC][PROCESS_CHECKPOINT_HELP_TEXT] - Printing Help Text. Label ID: ", g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpoint].iCheckpointHelpTextToUse, " For checkpoint index: ", iNextCheckpoint)
		PRINT_HELP(g_FMMC_STRUCT.tl23CheckPointHelpText[g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpointData].iCheckpointHelpTextToUse], 7500)
		SET_BIT(iHelpTextBitset, iHBS_CHECKPOINT_HELP_TEXT_PLAYED)
	ENDIF
ENDPROC

PROC PLAY_RACE_CHECKPOINT_NOISE(BOOL bOrientationCheckpoint = FALSE)
	IF bOrientationCheckpoint
	AND iHitOrientation > 0
		IF iHitOrientation = ciORIENTATION_SUCCESS
			PLAY_SOUND_FRONTEND(-1, "Orientation_Success", "DLC_Air_Race_Sounds_Player", FALSE)
			ANIMPOSTFX_PLAY("MP_SmugglerCheckpoint", 1000, FALSE)
		ELSE
			PLAY_SOUND_FRONTEND(-1, "Orientation_Fail", "DLC_Air_Race_Sounds_Player", FALSE)
		ENDIF
	ELSE
		PLAY_SOUND_FRONTEND(-1, "CHECKPOINT_NORMAL", "HUD_MINI_GAME_SOUNDSET", FALSE)
	ENDIF
ENDPROC

FUNC INT GET_ALPHA_FOR_CURRENT_CHECKPOINT(INT iCheckpoint, VECTOR vCheckpoint, BOOL bSecondary = FALSE)
	INT iA
	
	FLOAT fDis = GET_DISTANCE_BETWEEN_COORDS(vCheckpoint, GET_ENTITY_COORDS(PLAYER_PED_ID()))
	
	IF (!bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_SuperTall))
	OR (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_SuperTallSecondary))
		IF fDis > 255.0
			iA = 255
		ELSE
			iA = ROUND(fDis)
			CLAMP_INT(iA, 50, 255)
		ENDIF
	ELSE
		IF fDis > 200.0
			iA = 150
		ELSE
			iA = ROUND(fDis)
			iA = (iA / 2) + 50
		ENDIF
	ENDIF
	
	RETURN iA
ENDFUNC

PROC BLIP_CURRENT_TEST_CHECKPOINT(INT iCCheckpoint, FLOAT fHeight, BOOL bRaceFlag = FALSE,BOOL bIsWhite = FALSE, BOOL bDoPulse = TRUE)

	INT iR, iG, iB, iA, iR2, iG2, iB2, iA2, iPreviousCheck
	VECTOR currentCheckpoint, nextCheckpoint, prevCheckpoint
	BOOL bIsSecondaryTest = (sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY)
	BOOL bSecondary = FALSE
	IF bIsSecondaryTest
		IF DOES_SECONDARY_CHECKPOINT_EXIST(iCCheckpoint)
			bSecondary = TRUE
		ENDIF
	ENDIF
	BOOL bLastSecondary = bSecondary
	fHeight = fHeight
	
	FLOAT fCheckPointSize 
	FLOAT fPlacementIncrease
	FLOAT fCheckpointScale = GET_CHECKPOINT_SCALE(iCCheckpoint, bSecondary)
	
	BOOL bRound = IS_CHECKPOINT_ROUND(iCCheckpoint, bSecondary)	OR IS_THIS_A_TRANSFORM_CHECKPOINT(iCCheckpoint, bSecondary, mnRaceCar)	OR IS_THIS_A_WARPING_CHECKPOINT(iCCheckpoint, bSecondary)
	
	fCheckPointSize = GET_CHECKPOINT_VISUAL_SIZE(bRound, fCheckpointScale, IS_CHECKPOINT_AIR_STYLE(iCCheckpoint, bSecondary), IS_CHECKPOINT_UNDERWATER(iCCheckpoint, bSecondary), iCCheckpoint, IS_THIS_RC_CAR_RACE())
	
	IF IS_CHECKPOINT_AIR_STYLE(iCCheckpoint, bSecondary)
		IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCCheckpoint, bSecondary)
			fPlacementIncrease = 6.0
		ELSE
			fPlacementIncrease = 2.0
		ENDIF
	ELIF IS_CHECKPOINT_ROUND(iCCheckpoint, bSecondary)
		fPlacementIncrease = 11.0
	ELIF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwenty, ciOptionsBS20_AllCheckpointsFlags)
		fPlacementIncrease = GET_VISUAL_SCALE_PLACEMENT_MOD(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].fCheckpointVisualScale)
	ELIF IS_THIS_RC_CAR_RACE()
	OR IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowerIcon)
	OR (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowerIconSecondary))
		fPlacementIncrease = RC_CAR_CHECKPOINT_PLACE_INC
	ELSE
		fPlacementIncrease = 4.0
		IF g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].fCheckpointVisualScale != 1.0
			fPlacementIncrease = GET_VISUAL_SCALE_PLACEMENT_MOD(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].fCheckpointVisualScale)
		ENDIF
	ENDIF
	
	IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCCheckpoint, bSecondary, mnRaceCar)
		GET_HUD_COLOUR(HUD_COLOUR_RED, iR, iG, iB, iA)
	ELIF bIsWhite = TRUE
		GET_HUD_COLOUR(HUD_COLOUR_YELLOWLIGHT, iR, iG, iB, iA) //HUD_COLOUR_WHITE
	ELSE
		GET_HUD_COLOUR(HUD_COLOUR_YELLOW, iR, iG, iB, iA)
	ENDIF
	
	IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwenty, ciOptionsBS20_AllCheckpointsFlags)
		GET_HUD_COLOUR(HUD_COLOUR_YELLOW, iR2, iG2, iB2, iA2)
	ELSE
		GET_HUD_COLOUR(HUD_COLOUR_NORTH_BLUE, iR2, iG2, iB2, iA2)
	ENDIF
	
	IF NOT DOES_BLIP_EXIST(bi_CurrentCheckPoint)
		currentCheckpoint = GET_CHECKPOINT_COORDS_FOR_TEST(iCCheckpoint, bSecondary)
		IF iCCheckpoint = g_FMMC_STRUCT.iNumberOfCheckPoints - 1
			nextCheckpoint = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
		ELSE
			nextCheckpoint = GET_CHECKPOINT_COORDS_FOR_TEST(iCCheckpoint+1, bSecondary)
		ENDIF
		// Previous checkpoint
		iPreviousCheck = iCCheckpoint - 1
		IF iPreviousCheck < 0
			iPreviousCheck = g_FMMC_STRUCT.iNumberOfCheckPoints - 1
		ENDIF
		bLastSecondary =  bIsSecondaryTest AND DOES_SECONDARY_CHECKPOINT_EXIST(iPreviousCheck)
		prevCheckpoint = GET_CHECKPOINT_COORDS_FOR_TEST(iPreviousCheck, bLastSecondary)
		
		IF IS_VECTOR_ZERO(currentCheckpoint)
			EXIT
		ENDIF
		
		bi_CurrentCheckPoint = ADD_BLIP_FOR_COORD(currentCheckpoint)
		SET_BLIP_NAME_FROM_TEXT_FILE(bi_CurrentCheckPoint,"FMMC_B_6")
		IF NOT bRaceFlag
			IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCCheckpoint, bSecondary, mnRaceCar)
				SET_BLIP_SPRITE(bi_CurrentCheckPoint, RADAR_TRACE_TF_CHECKPOINT)
				SET_BLIP_COLOUR(bi_CurrentCheckPoint, BLIP_COLOUR_RED)
			ELSE
				SET_BLIP_COLOUR(bi_CurrentCheckPoint, BLIP_COLOUR_YELLOW)
			ENDIF
			IF IS_CHECKPOINT_WATER(iCCheckpoint, bSecondary)
				INT iSR, iSG, iSB, iSA
				GET_HUD_COLOUR(HUD_COLOUR_BLUEDARK, iSR, iSG, iSB, iSA)
				APPLY_SECONDARY_COLOUR_TO_BLIP(bi_CurrentCheckPoint, iSR, iSG, iSB)
				PRINTLN("[BLIP_CURRENT_TEST_CHECKPOINT]  APPLY_SECONDARY_COLOUR_TO_BLIP iCCheckpoint =  ", iCCheckpoint)
			ENDIF
			
			SET_BLIP_SCALE(bi_CurrentCheckPoint, BLIP_SIZE_NETWORK_CHECKPOINT)
			SET_BLIP_PRIORITY(bi_CurrentCheckPoint, BLIPPRIORITY_HIGHEST)
			
			IF !bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowAlphaCPBlip)
			OR bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowAlphaCPBlipSecondary)
				SET_BLIP_ALPHA(bi_CurrentCheckPoint, 125)
			ENDIF
			
			CHECKPOINT_TYPE cpType
			cpType = CHECKPOINT_TYPE_NEEDED(iCCheckpoint, g_FMMC_STRUCT.iRaceClass, DEFAULT, DEFAULT, bSecondary, mnRaceCar)
			
			IF IS_PED_UNINJURED(PLAYER_PED_ID())
				iA = GET_ALPHA_FOR_CURRENT_CHECKPOINT(iCCheckpoint, currentCheckpoint, bSecondary)
			ENDIF
			
			IF NOT IS_AIR_RACE_CREATOR()
			AND (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitset, ciCHECKPOINT_RESTRICTED_SPACE)
			OR (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_RESTRICTED_SPACE_SECONDARY) AND bSecondary))
				FLOAT fRestrictedSize = FMMC_CHECKPOINT_SIZE
				FLOAT fRestrictedPlacement = 2.0
				IF IS_THIS_RC_CAR_RACE()
					fRestrictedSize = RC_CAR_CHECKPOINT_SIZE
					fRestrictedPlacement = 1.0
				ENDIF
				ci_CurrentCheckPoint = CREATE_CHECKPOINT(cpType,
														 currentCheckpoint + <<0.0, 0.0, fRestrictedPlacement>>,
														 CHECKPOINT_POINT_AT(iCCheckpoint, currentCheckpoint, nextCheckpoint + <<0.0, 0.0, fPOINT_AT_INCREASE>>, bSecondary),
														 fRestrictedSize * 1 * 0.66,
														 iR, iG, iB,iA)
			ELSE
				ci_CurrentCheckPoint = CREATE_CHECKPOINT(cpType,
														 currentCheckpoint + <<0.0, 0.0, fPlacementIncrease>>,
														 CHECKPOINT_POINT_AT(iCCheckpoint, currentCheckpoint, nextCheckpoint + <<0.0, 0.0, fPOINT_AT_INCREASE>>, bSecondary),
														 fCheckPointSize,
														 iR, iG, iB,iA)
			ENDIF
			IF IS_CHECKPOINT_CUSTOM_RESPAWN_ROTATION(iCCheckpoint, bSecondary)
			OR IS_CHECKPOINT_NON_BILLBOARD(iCCheckpoint, bSecondary)
				VECTOR vOffsetCP = currentCheckpoint
				IF NOT IS_AIR_RACE_CREATOR()
				AND (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitset, ciCHECKPOINT_RESTRICTED_SPACE)
				OR (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_RESTRICTED_SPACE_SECONDARY) AND bSecondary))
					vOffsetCP += <<0.0, 0.0, 2.0>>
				ELSE
					vOffsetCP += <<0.0, 0.0, fPlacementIncrease>>
				ENDIF
				
				SET_CHECKPOINT_FORCE_DIRECTION(ci_CurrentCheckPoint)
				
				IF IS_THIS_AN_ORIENTATION_CHECKPOINT(iCCheckpoint, bSecondary, g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iNumberOfCheckPoints)
					SET_CHECKPOINT_DIRECTION(ci_CurrentCheckPoint, vOffsetCP - GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<GET_CHECKPOINT_PITCH_FOR_RESPAWN_TEST(iCCheckpoint, bSecondary), 0.0, GET_CHECKPOINT_HEADING_FOR_RESPAWN_TEST(iCCheckpoint, bSecondary)>>))
				ELSE
					SET_CHECKPOINT_DIRECTION(ci_CurrentCheckPoint, vOffsetCP + GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<GET_CHECKPOINT_PITCH_FOR_RESPAWN_TEST(iCCheckpoint, bSecondary), 0.0, GET_CHECKPOINT_HEADING_FOR_RESPAWN_TEST(iCCheckpoint, bSecondary)>>))
				ENDIF
			ENDIF
			IF IS_THIS_RC_CAR_RACE()
			OR IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowerIcon)
			OR (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowerIconSecondary))
				SET_CHECKPOINT_INSIDE_CYLINDER_HEIGHT_SCALE(ci_CurrentCheckPoint, RC_CAR_CHECKPOINT_ARROW_HEIGHT)
				SET_CHECKPOINT_INSIDE_CYLINDER_SCALE(ci_CurrentCheckPoint, RC_CAR_CHECKPOINT_ARROW_SCALE)
			ENDIF
			SET_CHECKPOINT_RGBA2(ci_CurrentCheckPoint,iR2, iG2, iB2, iA)
			IF NOT IS_AIR_RACE_CREATOR()
			AND NOT IS_BOAT_RACE_CREATOR()
			AND NOT IS_CHECKPOINT_WATER(iCCheckpoint, bSecondary)
			AND NOT IS_CHECKPOINT_AIR(iCCheckpoint, bSecondary)
			AND NOT IS_THIS_A_TRANSFORM_CHECKPOINT(iCCheckpoint, bSecondary, mnRaceCar)
			AND NOT IS_THIS_A_WARPING_CHECKPOINT(iCCheckpoint, bSecondary)
			AND NOT IS_CHECKPOINT_UNDERWATER(iCCheckpoint, bSecondary)
				CLIP_THE_CHECKPOINT(ci_CurrentCheckPoint,currentCheckpoint)
			ENDIF
		ELSE
			SET_BLIP_SPRITE(bi_CurrentCheckPoint,RADAR_TRACE_RACEFLAG)
			SET_BLIP_COLOUR(bi_CurrentCheckPoint,BLIP_COLOUR_WHITE)
			SET_BLIP_PRIORITY(bi_CurrentCheckPoint, BLIPPRIORITY_HIGH)
			SET_BLIP_SCALE(bi_CurrentCheckPoint, BLIP_SIZE_NETWORK_CHECKPOINT)
			
			GET_HUD_COLOUR(HUD_COLOUR_YELLOW, iR, iG, iB, iA)
			
			CHECKPOINT_TYPE cpType
			IF IS_AIR_RACE_CREATOR()
			OR IS_CHECKPOINT_AIR(iCCheckpoint, bSecondary)
			OR IS_CHECKPOINT_ROUND(iCCheckpoint, bSecondary)
				cpType = CHECKPOINT_RACE_AIR_FLAG
			ELIF IS_BOAT_RACE_CREATOR()
			OR IS_CHECKPOINT_WATER(iCCheckpoint, bSecondary)
				cpType = CHECKPOINT_RACE_WATER_FLAG
			ELSE
				cpType = CHECKPOINT_RACE_GROUND_FLAG
			ENDIF
			
			IF IS_PED_UNINJURED(PLAYER_PED_ID())
				iA = GET_ALPHA_FOR_CURRENT_CHECKPOINT(iCCheckpoint, currentCheckpoint, bSecondary)
			ENDIF
			
			ci_CurrentCheckPoint = CREATE_CHECKPOINT(cpType,
													 currentCheckpoint + <<0.0, 0.0, fPlacementIncrease>>,
													 CHECKPOINT_POINT_AT(iCCheckpoint, (currentCheckpoint + <<0.0, 0.0, fPlacementIncrease>>), nextCheckpoint + <<0.0, 0.0, fPOINT_AT_INCREASE>>, bSecondary),
													 fCheckPointSize,
													 iR, iG, iB,iA)
			IF IS_CHECKPOINT_CUSTOM_RESPAWN_ROTATION(iCCheckpoint, bSecondary)
			OR IS_CHECKPOINT_NON_BILLBOARD(iCCheckpoint, bSecondary)
				SET_CHECKPOINT_FORCE_DIRECTION(ci_CurrentCheckPoint)
				SET_CHECKPOINT_DIRECTION(ci_CurrentCheckPoint, currentCheckpoint + <<0,0,fPlacementIncrease>> + GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<GET_CHECKPOINT_PITCH_FOR_RESPAWN_TEST(iCCheckpoint, bSecondary), 0.0, GET_CHECKPOINT_HEADING_FOR_RESPAWN_TEST(iCCheckpoint, bSecondary)>>))
			ENDIF
			SET_CHECKPOINT_RGBA2(ci_CurrentCheckPoint,iR2, iG2, iB2, iA)
			IF IS_THIS_RC_CAR_RACE()
			OR IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowerIcon)
			OR (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowerIconSecondary))
				SET_CHECKPOINT_INSIDE_CYLINDER_HEIGHT_SCALE(ci_CurrentCheckPoint, RC_CAR_CHECKPOINT_ARROW_HEIGHT)
				SET_CHECKPOINT_INSIDE_CYLINDER_SCALE(ci_CurrentCheckPoint, RC_CAR_CHECKPOINT_ARROW_SCALE)
			ENDIF
			IF NOT IS_AIR_RACE_CREATOR()
			AND NOT IS_BOAT_RACE_CREATOR()
			AND NOT IS_CHECKPOINT_WATER(iCCheckpoint, bSecondary)
			AND NOT IS_CHECKPOINT_AIR(iCCheckpoint, bSecondary)
			AND NOT IS_THIS_A_TRANSFORM_CHECKPOINT(iCCheckpoint, bSecondary, mnRaceCar)
			AND NOT IS_CHECKPOINT_UNDERWATER(iCCheckpoint, bSecondary)
				CLIP_THE_CHECKPOINT(ci_CurrentCheckPoint,currentCheckpoint)
			ENDIF
		ENDIF
		IF IS_BOAT_RACE_CREATOR()
		OR IS_CHECKPOINT_WATER(iCCheckpoint, bSecondary)
		OR NOT IS_AIR_RACE_CREATOR()
			SET_CHECKPOINT_HEIGHT(ci_CurrentCheckPoint, iCCheckpoint, bSecondary)
		ENDIF
		
		IF bDoPulse
			CHECKPOINT_TYPE cpType = CHECKPOINT_TYPE_NEEDED(iPreviousCheck, g_FMMC_STRUCT.iRaceClass, DEFAULT, DEFAULT, bLastSecondary, mnRaceCar)
			IF iHitOrientation > 0
				IF iHitOrientation = ciORIENTATION_SUCCESS
					GET_HUD_COLOUR(HUD_COLOUR_GREEN, iR, iG, iB, iPrevAlpha)
				ELSE
					GET_HUD_COLOUR(HUD_COLOUR_WHITE, iR, iG, iB, iPrevAlpha)
				ENDIF
			ELSE
				GET_HUD_COLOUR(HUD_COLOUR_WHITE, iR, iG, iB, iPrevAlpha)
			ENDIF
			iPrevAlpha = 180
			IF ciPreviousCheckPoint != NULL
				DELETE_CHECKPOINT(ciPreviousCheckPoint)
			ENDIF
			ciPreviousCheckPoint = CREATE_CHECKPOINT(cpType, 
													 prevCheckpoint, 
													 CHECKPOINT_POINT_AT(iPreviousCheck, (prevCheckpoint + <<0.0, 0.0, fPlacementIncrease>>), currentCheckpoint, bLastSecondary), 
													 fCheckPointSize, 
													 iR, iG, iB, 0)
			IF IS_CHECKPOINT_CUSTOM_RESPAWN_ROTATION(iPreviousCheck, bLastSecondary)
			OR IS_CHECKPOINT_NON_BILLBOARD(iPreviousCheck, bLastSecondary)
				SET_CHECKPOINT_FORCE_DIRECTION(ciPreviousCheckPoint)	
				SET_CHECKPOINT_DIRECTION(ciPreviousCheckPoint, prevCheckpoint + <<0.0, 0.0, fPlacementIncrease>> + GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<GET_CHECKPOINT_PITCH_FOR_RESPAWN_TEST(iPreviousCheck, bSecondary), 0.0, GET_CHECKPOINT_HEADING_FOR_RESPAWN_TEST(iPreviousCheck, bLastSecondary)>>))
			ENDIF
			SET_CHECKPOINT_RGBA2(ciPreviousCheckPoint, iR, iG, iB, iPrevAlpha)
			IF IS_THIS_RC_CAR_RACE()
			OR IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowerIcon)
			OR (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowerIconSecondary))
				SET_CHECKPOINT_INSIDE_CYLINDER_HEIGHT_SCALE(ciPreviousCheckPoint, RC_CAR_CHECKPOINT_ARROW_HEIGHT)
				SET_CHECKPOINT_INSIDE_CYLINDER_SCALE(ciPreviousCheckPoint, RC_CAR_CHECKPOINT_ARROW_SCALE)
			ENDIF
		ENDIF
	ELSE
		IF ci_CurrentCheckPoint != NULL
			
			currentCheckpoint = GET_CHECKPOINT_COORDS_FOR_TEST(iCCheckpoint, bSecondary)
			IF IS_PED_UNINJURED(PLAYER_PED_ID())
				iA = GET_ALPHA_FOR_CURRENT_CHECKPOINT(iCCheckpoint, currentCheckpoint, bSecondary)
				SET_CHECKPOINT_RGBA(ci_CurrentCheckPoint,iR, iG, iB, iA)
			ENDIF
		ENDIF
	ENDIF
	
	// Fade out the white checkpoint
	IF ciPreviousCheckPoint != NULL
		iPrevAlpha -= 25
		IF iPrevAlpha > 0
			IF iHitOrientation > 0
				IF iHitOrientation = ciORIENTATION_SUCCESS
					GET_HUD_COLOUR(HUD_COLOUR_GREEN, iR, iG, iB, iA)
				ELSE
					GET_HUD_COLOUR(HUD_COLOUR_WHITE, iR, iG, iB, iA)
				ENDIF
			ELSE
				GET_HUD_COLOUR(HUD_COLOUR_WHITE, iR, iG, iB, iA)
			ENDIF
			SET_CHECKPOINT_RGBA(ciPreviousCheckPoint,iR, iG, iB, 0)
			SET_CHECKPOINT_RGBA2(ciPreviousCheckPoint, iR, iG, iB, iPrevAlpha)
		ELSE
			DELETE_CHECKPOINT(ciPreviousCheckPoint)
			iHitOrientation = 0
		ENDIF
	ENDIF

ENDPROC
PROC BLIP_NEXT_TEST_CHECKPOINT(VECTOR nextCheckpoint, INT iNextCheckpoint, BOOL bRaceFlag = FALSE)
	INT iR, iG, iB, iA,iR2, iG2, iB2
	FLOAT fCheckPointSize = (CHECKPOINT_VISUAL_SIZE * AIR_CHECKPOINT_VISUAL_SIZE_MODIFIER)
	VECTOR nextNextCheckpoint
	FLOAT fDis //Used for distance between player and checkpoint
	
	BOOL bIsSecondaryTest = (sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY)
	
	FLOAT fCheckpointScale = GET_CHECKPOINT_SCALE(iNextCheckpoint, bIsSecondaryTest)
	
	IF NOT DOES_BLIP_EXIST(bi_NextCheckPoint)
		bi_NextCheckPoint = ADD_BLIP_FOR_COORD(nextCheckpoint)
		SET_BLIP_NAME_FROM_TEXT_FILE(bi_NextCheckPoint,"FMMC_B_6")
		IF NOT bRaceFlag
		OR IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentyEight, ciOptionsBS28_AlwaysBlipNextCheckpointWithDot)
			IF IS_THIS_A_TRANSFORM_CHECKPOINT(iNextCheckpoint, (bIsSecondaryTest AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpoint].vCheckPointSecondary)), mnRaceCar)
				SET_BLIP_SPRITE(bi_NextCheckPoint, RADAR_TRACE_TF_CHECKPOINT)
				SET_BLIP_COLOUR(bi_NextCheckPoint, BLIP_COLOUR_RED)
			ELSE
				SET_BLIP_COLOUR(bi_NextCheckPoint, BLIP_COLOUR_YELLOW)
			ENDIF
			IF IS_CHECKPOINT_WATER(iNextCheckpoint, bIsSecondaryTest)
				INT iSR, iSG, iSB, iSA
				GET_HUD_COLOUR(HUD_COLOUR_BLUEDARK, iSR, iSG, iSB, iSA)
				APPLY_SECONDARY_COLOUR_TO_BLIP(bi_NextCheckPoint, iSR, iSG, iSB)
				PRINTLN("[BLIP_NEXT_TEST_CHECKPOINT]  APPLY_SECONDARY_COLOUR_TO_BLIP iNextCheckpoint =  ", iNextCheckpoint)
			ENDIF
			
			SET_BLIP_SCALE(bi_NextCheckPoint, BLIP_SIZE_NETWORK_CHECKPOINT_HIT)
			
			IF !bIsSecondaryTest AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowAlphaCPBlip)
			OR bIsSecondaryTest AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_LowAlphaCPBlipSecondary)
				SET_BLIP_ALPHA(bi_NextCheckPoint, 125)
			ENDIF
			
			IF IS_CHECKPOINT_AIR_STYLE(iNextCheckpoint, bIsSecondaryTest)
				CHECKPOINT_TYPE cpType = CHECKPOINT_TYPE_NEEDED(iNextCheckpoint, g_FMMC_STRUCT.iRaceClass, DEFAULT, DEFAULT, (bIsSecondaryTest AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iNextCheckpoint].vCheckPointSecondary)), mnRaceCar)
				GET_HUD_COLOUR(HUD_COLOUR_YELLOW, iR, iG, iB, iA)
				GET_HUD_COLOUR(HUD_COLOUR_NORTH_BLUE, iR2, iG2, iB2, iA)
				IF iNextCheckpoint = g_FMMC_STRUCT.iNumberOfCheckPoints - 1
					nextNextCheckpoint = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
				ELSE
					nextNextCheckpoint = GET_CHECKPOINT_COORDS_FOR_TEST(iNextCheckpoint+1, bIsSecondaryTest)
				ENDIF
				IF IS_PED_UNINJURED(PLAYER_PED_ID())
					fDis = GET_DISTANCE_BETWEEN_COORDS(nextCheckpoint,GET_ENTITY_COORDS(PLAYER_PED_ID()))
					IF fDis > 200.0
						iA = 150
					ELSE
						iA = ROUND(fDis)
						iA = (iA / 2) + 50
					ENDIF
				ENDIF
				
				FLOAT fPlacementIncrease
				IF IS_CHECKPOINT_AIR_STYLE(iNextCheckpoint, bIsSecondaryTest)
					IF IS_THIS_A_TRANSFORM_CHECKPOINT(iNextCheckpoint, bIsSecondaryTest)
						fPlacementIncrease = 6.0
					ELSE
						fPlacementIncrease = 2.0
					ENDIF
				ELIF IS_CHECKPOINT_ROUND(iNextCheckpoint, bIsSecondaryTest)
					fPlacementIncrease = 11.0
				ELIF IS_THIS_RC_CAR_RACE()
					fPlacementIncrease = RC_CAR_CHECKPOINT_PLACE_INC
				ELSE
					fPlacementIncrease = 4.0
				ENDIF
				
				nextCheckpoint += <<0.0, 0.0, fPlacementIncrease>>
				ci_NextCheckPoint = CREATE_CHECKPOINT(cpType, 
													  nextCheckpoint, 
													  CHECKPOINT_POINT_AT(iNextCheckpoint, 
													  					  nextCheckpoint,
													  					  nextNextCheckpoint + <<0.0, 0.0, fPOINT_AT_INCREASE>>,
																		  bIsSecondaryTest), 
													  FMMC_CHECKPOINT_SIZE * 1 * 0.66 * fCheckpointScale, 
													  iR, iG, iB, iA)
				
				IF IS_CHECKPOINT_CUSTOM_RESPAWN_ROTATION(iNextCheckpoint, bIsSecondaryTest)
				OR IS_CHECKPOINT_NON_BILLBOARD(iNextCheckpoint, bIsSecondaryTest)
					SET_CHECKPOINT_FORCE_DIRECTION(ci_NextCheckPoint)	
					FLOAT fPitch = GET_CHECKPOINT_PITCH_FOR_RESPAWN_TEST(iNextCheckpoint, bIsSecondaryTest)
					FLOAT fHeading = GET_CHECKPOINT_HEADING_FOR_RESPAWN_TEST(iNextCheckpoint, bIsSecondaryTest)
					SET_CHECKPOINT_DIRECTION(ci_NextCheckPoint, nextCheckpoint + GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<fPitch, 0.0, fHeading>>))
				ENDIF
				SET_CHECKPOINT_RGBA2(ci_NextCheckPoint, iR2, iG2, iB2, iA)
			ENDIF
		ELSE
			IF iCurrentLap = iMaxNumLaps
				SET_BLIP_SPRITE(bi_NextCheckPoint,RADAR_TRACE_RACEFLAG)
				SET_BLIP_SCALE(bi_NextCheckPoint, BLIP_SIZE_NETWORK_CHECKPOINT)
				SET_BLIP_COLOUR(bi_NextCheckPoint,BLIP_COLOUR_WHITE)
				IF IS_AIR_RACE_CREATOR()
					GET_HUD_COLOUR(HUD_COLOUR_YELLOW, iR, iG, iB, iA)
					GET_HUD_COLOUR(HUD_COLOUR_NORTH_BLUE, iR2, iG2, iB2, iA)
					
					IF IS_PED_UNINJURED(PLAYER_PED_ID())
						fDis = GET_DISTANCE_BETWEEN_COORDS(nextCheckpoint,GET_ENTITY_COORDS(PLAYER_PED_ID()))
						IF fDis > 200.0
							iA = 150
						ELSE
							iA = ROUND(fDis)
							iA = (iA / 2) + 50
						ENDIF
					ENDIF
					nextCheckpoint += <<0.0, 0.0, 2.0>>
					ci_NextCheckPoint = CREATE_CHECKPOINT(CHECKPOINT_RACE_AIR_FLAG, 
														  nextCheckpoint,
														  CHECKPOINT_POINT_AT(iNextCheckpoint, 
														  					  nextCheckpoint,
														  					  nextNextCheckpoint + <<0.0, 0.0, fPOINT_AT_INCREASE>>,
																			  bIsSecondaryTest), 
														  fCheckPointSize * fCheckpointScale,
														  iR, iG, iB, iA)
					
					IF IS_CHECKPOINT_CUSTOM_RESPAWN_ROTATION(iNextCheckpoint, bIsSecondaryTest)
					OR IS_CHECKPOINT_NON_BILLBOARD(iNextCheckpoint, bIsSecondaryTest)
						SET_CHECKPOINT_FORCE_DIRECTION(ci_NextCheckPoint)	
						FLOAT fPitch = GET_CHECKPOINT_PITCH_FOR_RESPAWN_TEST(iNextCheckpoint, bIsSecondaryTest)
						FLOAT fHeading = GET_CHECKPOINT_HEADING_FOR_RESPAWN_TEST(iNextCheckpoint, bIsSecondaryTest)
						SET_CHECKPOINT_DIRECTION(ci_NextCheckPoint, nextCheckpoint + GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<fPitch, 0.0, fHeading>>))
					ENDIF
					SET_CHECKPOINT_RGBA2(ci_CurrentCheckPoint, iR2, iG2, iB2, iA)
				ENDIF
			ELSE
				SET_BLIP_COLOUR_FROM_HUD_COLOUR(bi_NextCheckPoint, HUD_COLOUR_YELLOWLIGHT)
				SET_BLIP_SCALE(bi_NextCheckPoint, BLIP_SIZE_NETWORK_CHECKPOINT_HIT)
			ENDIF
		ENDIF
	ELSE
		IF ci_NextCheckPoint != NULL
		
			IF IS_PED_UNINJURED(PLAYER_PED_ID())
				GET_HUD_COLOUR(HUD_COLOUR_YELLOW, iR, iG, iB, iA)
				iA = GET_ALPHA_FOR_CURRENT_CHECKPOINT(iNextCheckpoint, nextCheckpoint, bIsSecondaryTest)
				SET_CHECKPOINT_RGBA(ci_NextCheckPoint,iR, iG, iB, iA)
			ENDIF
		ENDIF
	ENDIF
ENDPROC
PROC REMOVE_CHECKPOINTS()
	IF DOES_BLIP_EXIST(bi_CurrentCheckPoint)
		REMOVE_BLIP(bi_CurrentCheckPoint)
	ENDIF
	IF DOES_BLIP_EXIST(bi_NextCheckPoint)
		REMOVE_BLIP(bi_NextCheckPoint)
	ENDIF
	DELETE_CHECKPOINT(ci_CurrentCheckPoint)	
	IF ci_NextCheckPoint != NULL
		DELETE_CHECKPOINT(ci_NextCheckPoint)
	ENDIF
ENDPROC
PROC DRAW_TEST_CHECKPOINTS(INT iCheckPoint, INT iNextCheckPoint = -1, BOOL bDoPulse = TRUE)
	BOOL bIsSecondaryTest = (sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY)

	//VECTOR 	currentCheckpoint 	= g_FMMC_STRUCT.sPlacedCheckpoint[iCheckPoint].vCheckPoint 
	VECTOR vNextCheckpoint = GET_CHECKPOINT_COORDS_FOR_TEST(iNextCheckPoint, bIsSecondaryTest)
	FLOAT 	fCheckpointHeight 	= g_FMMC_STRUCT.sPlacedCheckpoint[iCheckPoint].fCheckPointHeight
	
	IF NOT IS_RACE_P2P()
		IF iCheckPoint = 0
			IF iCurrentLap = iMaxNumLaps
				BLIP_CURRENT_TEST_CHECKPOINT(iCheckPoint, fCheckPointHeight, TRUE, FALSE, bDoPulse)
			ELSE
				BLIP_CURRENT_TEST_CHECKPOINT(iCheckPoint, fCheckPointHeight, FALSE, TRUE, bDoPulse)
			ENDIF
		ELIF iNextCheckPoint = 0
		AND iCurrentLap = iMaxNumLaps
			BLIP_CURRENT_TEST_CHECKPOINT(iCheckPoint, fCheckPointHeight, FALSE, FALSE, bDoPulse)
			BLIP_NEXT_TEST_CHECKPOINT(vNextCheckpoint, iNextCheckPoint, TRUE)
		ELSE
			BLIP_CURRENT_TEST_CHECKPOINT(iCheckPoint, fCheckPointHeight, FALSE, FALSE, bDoPulse)
			BLIP_NEXT_TEST_CHECKPOINT(vNextCheckpoint, iNextCheckPoint)
		ENDIF
	ELSE
		IF iCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints-1
			BLIP_CURRENT_TEST_CHECKPOINT(iCheckPoint, fCheckPointHeight, TRUE, FALSE, bDoPulse)
		ELIF iNextCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints-1
			BLIP_CURRENT_TEST_CHECKPOINT(iCheckPoint, fCheckPointHeight, FALSE, FALSE, bDoPulse)
			BLIP_NEXT_TEST_CHECKPOINT(vNextCheckpoint, iNextCheckPoint, TRUE)
		ELSE
			BLIP_CURRENT_TEST_CHECKPOINT(iCheckPoint, fCheckPointHeight, FALSE, FALSE, bDoPulse)
			BLIP_NEXT_TEST_CHECKPOINT(vNextCheckpoint, iNextCheckPoint)
		ENDIF
	ENDIF
ENDPROC

PROC DEAL_WITH_ORIENTATION_SLOW_DOWN()
	IF (GET_GAME_TIMER() - iSlowTime) > ORIENTATION_AIR_RES_LENGTH
		SET_AIR_DRAG_MULTIPLIER_FOR_PLAYERS_VEHICLE(PLAYER_ID(), 1.0)
		iSlowTime = 0
	ENDIF
	IF (GET_GAME_TIMER() - iSlowTime) > 1500
		IF ANIMPOSTFX_IS_RUNNING("CrossLine")
			ANIMPOSTFX_STOP("CrossLine")
			ANIMPOSTFX_PLAY("CrossLineOut", 0, FALSE)
		ENDIF
	ENDIF
ENDPROC

PROC SET_RACE_STATUS(INT iStatus)
	sCurrentVarsStruct.iRaceStatus = iStatus
	PRINTLN("[MMacK] Race Test State Is ", iStatus)
ENDPROC

SCRIPT_TIMER tdExplosionTimer
SCRIPT_TIMER tdExplosionCheckpointTime

FUNC INT GET_EXPLOSION_RACE_TIME_REMAINING()
	RETURN (g_FMMC_STRUCT.iRaceExplosionTimerLength*1000) - GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(tdExplosionTimer)
ENDFUNC
PROC PROCESS_TEST_TIMED_EXPLOSION_RACE()
	IF NOT IS_TIMED_EXPLOSION_RACE()
		EXIT
	ENDIF
	
	IF NOT HAS_NET_TIMER_STARTED(tdExplosionTimer)
		REINIT_NET_TIMER(tdExplosionTimer)
	ELSE
		//Explode after time runs out
		IF GET_EXPLOSION_RACE_TIME_REMAINING() <= 0
			PRINTLN("[EXPLOSION RACE] - PROCESS_TIMED_EXPLOSION - Exploding vehicle as time has run out: ", GET_EXPLOSION_RACE_TIME_REMAINING())
			SET_RACE_STATUS(TEST_RACE_END)
		ENDIF
	ENDIF
	
	IF NOT HAS_NET_TIMER_STARTED(tdExplosionCheckpointTime)
		REINIT_NET_TIMER(tdExplosionCheckpointTime)
		PRINTLN("[EXPLOSION RACE] - PROCESS_TIMED_EXPLOSION - Starting Checkpoint explosion timer")
	ENDIF
	
ENDPROC

FUNC BOOL HAS_PLAYER_HIT_CHECKPOINT(INT iCheckpoint, VECTOR vCheckPoint, FLOAT fSize, BOOL bSecondary)
	VECTOR vPlayerPos = GET_ENTITY_COORDS(PLAYER_PED_ID())

	IF GET_DISTANCE_BETWEEN_COORDS(vPlayerPos, vCheckPoint, TRUE) <= fSize
	AND (IS_SCREEN_FADED_IN() AND NOT IS_SCREEN_FADING_IN() AND NOT IS_SCREEN_FADED_OUT())
		IF IS_Z_VALID_FOR_CHECKPOINT(iCheckpoint, vCheckPoint,bSecondary)
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL MAINTAIN_TEST_CHECKPOINTS(BOOL bDoPulse = TRUE)


	VECTOR checkpoint
	
	FLOAT fCheckPointSize
	BOOL bIsSecondaryTest = (sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY)
	BOOL bSecondary = FALSE
	IF bIsSecondaryTest
		IF DOES_SECONDARY_CHECKPOINT_EXIST(iCurrentCheckpoint)
		OR (IS_SECONDARY_START_CHECKPOINT_ALLOWED() AND iCurrentCheckpoint = g_FMMC_STRUCT.iNumberOfCheckPoints AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary))
			bSecondary = TRUE
		ENDIF
	ENDIF
	
	MODEL_NAMES mnModelToCheckTransformWith = mnRaceCar
	INT iCheckpointToCheck = iCurrentCheckPoint
	
	IF NOT IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
		mnModelToCheckTransformWith = DUMMY_MODEL_FOR_SCRIPT
	ENDIF
	
	IF iCurrentCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints
		iCheckpointToCheck = 0
	ENDIF
	
	fCheckPointSize = GET_CHECKPOINT_TRIGGER_SIZE(iCheckpointToCheck, bSecondary)
	
	VECTOR vCheckpointCentredLocate = <<0.0, 0.0, 0.0>>
	
	IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint].iCheckpointBitset, ciCHECKPOINT_CENTRED_LOCATE)
	AND IS_CHECKPOINT_ROUND(iCurrentCheckPoint, bSecondary)
		vCheckpointCentredLocate.Z = 11
		IF NOT IS_CHECKPOINT_AIR_STYLE(iCurrentCheckPoint, bSecondary)
			fCheckPointSize = fCheckPointSize / 2.0
		ENDIF
	ENDIF
	
	IF NOT IS_RACE_P2P()
		//last
		IF iCurrentCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints
			IF bSecondary
				checkpoint = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary
			ELSE
				checkpoint = g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint
			ENDIF
			DRAW_TEST_CHECKPOINTS(0,1,bDoPulse)
			PRINTLN("JT TEST 1 - iCurrentCheckPoint: ", iCurrentCheckPoint, " g_FMMC_STRUCT.iNumberOfCheckPoints: ", g_FMMC_STRUCT.iNumberOfCheckPoints)
			PRINTLN("JT TEST - g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary: ", g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary, " g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint: ", g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
		//second to last
		ELIF iCurrentCheckPoint + 1 = g_FMMC_STRUCT.iNumberOfCheckPoints
			checkpoint = GET_CHECKPOINT_COORDS_FOR_TEST(iCurrentCheckPoint, bSecondary)
			DRAW_TEST_CHECKPOINTS(iCurrentCheckPoint, 0,bDoPulse)
		ELSE
			DRAW_TEST_CHECKPOINTS(iCurrentCheckPoint, iCurrentCheckPoint + 1,bDoPulse)
			checkpoint = GET_CHECKPOINT_COORDS_FOR_TEST(iCurrentCheckPoint, bSecondary)
		ENDIF
		
		IF IS_THIS_AN_ORIENTATION_CHECKPOINT(iCurrentCheckpoint, bSecondary, g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iNumberOfCheckPoints)
			INT iR, iG, iB, iA
			IF NOT DOES_PLAYER_MATCH_ORIENTATION_CHECKPOINT(viPlayerCar, GET_CHECKPOINT_ORIENTATION_STATE(iCurrentCheckpoint, bSecondary), iCurrentCheckpoint, bSecondary)
				GET_HUD_COLOUR(HUD_COLOUR_RED, iR, iG, iB, iA)
			ELSE
				GET_HUD_COLOUR(HUD_COLOUR_NORTH_BLUE, iR, iG, iB, iA)
			ENDIF
			FLOAT fDis = GET_DISTANCE_BETWEEN_COORDS(checkPoint,GET_ENTITY_COORDS(PLAYER_PED_ID()))
			IF fDis > 200.0
				iA = 150
			ELSE
				iA = ROUND(fDis)
				iA = (iA / 2) + 50
			ENDIF
			SET_CHECKPOINT_RGBA2(ci_CurrentCheckPoint, iR, iG, iB, iA)
		ENDIF
		
		//Do some hot J skipping if needed
		#IF IS_DEBUG_BUILD
			IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_J)
				IF NOT IS_PED_INJURED(PLAYER_PED_ID())
					SET_PED_COORDS_KEEP_VEHICLE(PLAYER_PED_ID(), checkpoint)
					IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
						SET_ENTITY_HEADING(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), PICK_FLOAT(bSecondary, g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint].fCheckPointRespawnSecondary, g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint].fCheckPointRespawn))
						SET_GAMEPLAY_CAM_RELATIVE_HEADING()
					ENDIF
				ENDIF
			ENDIF
		#ENDIF
				
		//Check that the player has got to the coordinate
		IF NOT IS_PED_INJURED(PLAYER_PED_ID())
			IF HAS_PLAYER_HIT_CHECKPOINT(iCurrentCheckpoint, checkPoint + vCheckpointCentredLocate, fCheckPointSize, bSecondary)
				
				PRINTLN("[VehSwap][VehWarp] Player has reached checkpoint ", iCurrentCheckPoint)
				MODEL_NAMES mnPrevSwap = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iCurrentCheckpoint, FALSE)
				MODEL_NAMES mnPrevSecondarySwap = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iCurrentCheckpoint, TRUE)
				IF mnPrevSwap != mnPrevSecondarySwap
					IF bSecondary
						IF mnPrevSwap != DUMMY_MODEL_FOR_SCRIPT
						AND NOT IS_ON_FOOT_TRANSFORM_MODEL(mnPrevSwap)
							SET_MODEL_AS_NO_LONGER_NEEDED(mnPrevSwap)
							PRINTLN("[VehSwap][VehWarp] Setting ", mnPrevSwap, " as no longer needed")
						ENDIF
					ELSE
						IF mnPrevSecondarySwap != DUMMY_MODEL_FOR_SCRIPT
						AND NOT IS_ON_FOOT_TRANSFORM_MODEL(mnPrevSecondarySwap)
							SET_MODEL_AS_NO_LONGER_NEEDED(mnPrevSecondarySwap)
							PRINTLN("[VehSwap][VehWarp] Setting ", mnPrevSecondarySwap, " as no longer needed")
						ENDIF
					ENDIF
				ENDIF
				IF iCurrentCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints
				AND iCurrentLap = g_FMMC_STRUCT.iNumLaps+1 // Adding one so it goes 3/3 etc.
					PRINTLN("[JS][VehSwap] - MAINTAIN_TEST_CHECKPOINTS - Removing checkpoints / ", iCurrentCheckPoint)
					REMOVE_CHECKPOINTS()
					RETURN TRUE
				ELSE
					IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCurrentCheckpoint, bSecondary, mnModelToCheckTransformWith)
						PRINTLN("[JS][VehSwap] - MAINTAIN_TEST_CHECKPOINTS - Initialising Vehicle Swap. Checkpoint: ", iCurrentCheckpoint)
						IF DOES_PARTICLE_FX_LOOPED_EXIST(sVehicleSwap.ptfxID) 
							STOP_PARTICLE_FX_LOOPED(sVehicleSwap.ptfxID, FALSE)
						ENDIF
						SET_VEHICLE_SWAP_STATE(sVehicleSwap.eVehicleSwapState, eVehicleSwapState_INITIALISE)
						IF mnRaceCar = V_RES_D_DILDO_B
							CLEANUP_RACE_BEAST_MODE()
						ENDIF
						mnRaceCar = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iCurrentCheckpoint, bSecondary)
						PRINTLN(" - 12 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
						mnLastTransform = mnRaceCar
						IF bSwappedOnFoot AND IS_THIS_MODEL_A_PLANE(mnRaceCar)
							INT iBitsetOffset = PICK_INT(bSecondary, 3, 0)
							IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].iCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_2 + iBitsetOffset)
								PRINTLN("[JS][VehSwap] - MAINTAIN_TEST_CHECKPOINTS - Horizontal plane swap")
								SET_BIT(sVehicleSwap.iBitSet, ciVEHSWAPBS_HORIZONTAL_PLANE_SWAP)
							ENDIF
						ENDIF
						IF IS_ON_FOOT_TRANSFORM_MODEL(mnRaceCar)
							INT iBitsetOffset = PICK_INT(bSecondary, 3, 0)
							IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].iCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_0 + iBitsetOffset)
								PRINTLN("[JS][VehSwap] - MAINTAIN_TEST_CHECKPOINTS - Skydive")
								SET_BIT(sVehicleSwap.iBitSet, ciVEHSWAPBS_PED_PARACHUTING)
							ENDIF
							bSwappedOnFoot = TRUE
							#IF IS_DEBUG_BUILD
							IF GET_COMMANDLINE_PARAM_EXISTS("sc_4391190Debug")
								PRINTLN("[4391190] - bSwappedOnFoot - TRUE 4 iCurrentCheckpoint: ", iCurrentCheckpoint, " Prev CP: ", iCurrentCheckpoint-1)
							ENDIF
							#ENDIF
						ENDIF
					ELSE
						PRINTLN("[JS][VehSwap] - MAINTAIN_TEST_CHECKPOINTS - Not a transform checkpoint / ", iCurrentCheckPoint)
					ENDIF
					IF IS_THIS_A_WARPING_CHECKPOINT(iCurrentCheckpoint, bSecondary)
						IF sVehicleWarp.eVehicleWarpState != eVehicleWarpState_IDLE
							IF DOES_PARTICLE_FX_LOOPED_EXIST(sVehicleWarp.ptfxID) 
								STOP_PARTICLE_FX_LOOPED(sVehicleWarp.ptfxID, FALSE)
							ENDIF
							IF HAS_NET_TIMER_STARTED(sVehicleWarp.tdGhosted)
								RESET_NET_TIMER(sVehicleWarp.tdGhosted)
							ENDIF
							SET_LOCAL_PLAYER_AS_GHOST(FALSE)
							VEHICLE_WARP_DATA sEmpty
							sVehicleWarp = sEmpty
						ENDIF
						INT iNextCheckpoint = iCurrentCheckpoint + 1
						IF iNextCheckpoint = g_FMMC_STRUCT.iNumberOfCheckPoints
							iNextCheckpoint = 0
						ENDIF
						VEHICLE_INDEX viPlayerVeh
						IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
							viPlayerVeh = GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())
						ENDIF
						IF GET_SAFE_WARP_DATA_FROM_CHECKPOINT(sVehicleWarp.sPrevData.vPosition, sVehicleWarp.sPrevData.vRotation, iNextCheckpoint, bSecondary,viPlayerVeh,g_FMMC_STRUCT.iRaceType,g_FMMC_STRUCT.iNumberOfCheckPoints,<<0,0,0>>,0)
							PRINTLN("[JS][VehWarp] Warping (B) from CP", iCurrentCheckPoint, " to CP ", iNextCheckpoint)
							SET_VEHICLE_WARP_STATE(sVehicleWarp.eVehicleWarpState, eVehicleWarpState_WARP)
						#IF IS_DEBUG_BUILD
						ELSE
							PRINTLN("[JS][VehWarp] CAN'T FIND SAFE WARP COORDS")
						#ENDIF
						ENDIF
						
						PRINTLN("[JS][VehSwap] - MAINTAIN_TEST_CHECKPOINTS - IS warp checkpoint / ", iCurrentCheckPoint)
					ELSE
						PRINTLN("[JS][VehSwap] - MAINTAIN_TEST_CHECKPOINTS - Not a warp checkpoint / ", iCurrentCheckPoint)
					ENDIF
					IF IS_THIS_AN_ORIENTATION_CHECKPOINT(iCurrentCheckpoint, bSecondary, g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iNumberOfCheckPoints)
						IF NOT DOES_PLAYER_MATCH_ORIENTATION_CHECKPOINT(viPlayerCar, GET_CHECKPOINT_ORIENTATION_STATE(iCurrentCheckpoint, bSecondary), iCurrentCheckpoint, bSecondary)
							iHitOrientation = ciORIENTATION_FAILED
							iSlowTime = GET_GAME_TIMER()
							SET_VEHICLE_FORWARD_SPEED(viPlayerCar, (GET_VEHICLE_ESTIMATED_MAX_SPEED(viPlayerCar)/ORIENTATION_SPEED_CUT))
							SET_AIR_DRAG_MULTIPLIER_FOR_PLAYERS_VEHICLE(PLAYER_ID(), 15.0)
							IF NOT ANIMPOSTFX_IS_RUNNING("CrossLine")
								ANIMPOSTFX_PLAY("CrossLine", 0, TRUE)
							ENDIF
						ELSE
							iHitOrientation = ciORIENTATION_SUCCESS
							IF iSlowTime > 0
								SET_AIR_DRAG_MULTIPLIER_FOR_PLAYERS_VEHICLE(PLAYER_ID(), 1.0)
								iSlowTime = 0
								IF ANIMPOSTFX_IS_RUNNING("CrossLine")
									ANIMPOSTFX_STOP("CrossLine")
									ANIMPOSTFX_PLAY("CrossLineOut", 0, FALSE)
								ENDIF
							ENDIF
						ENDIF
					ELSE
						IF iSlowTime > 0
							SET_AIR_DRAG_MULTIPLIER_FOR_PLAYERS_VEHICLE(PLAYER_ID(), 1.0)
							iSlowTime = 0
							IF ANIMPOSTFX_IS_RUNNING("CrossLine")
								ANIMPOSTFX_STOP("CrossLine")
								ANIMPOSTFX_PLAY("CrossLineOut", 0, FALSE)
							ENDIF
						ENDIF
					ENDIF
					IF NOT IS_THIS_A_TRANSFORM_CHECKPOINT(iCurrentCheckpoint, bSecondary, mnModelToCheckTransformWith)
					AND NOT IS_THIS_A_WARPING_CHECKPOINT(iCurrentCheckpoint - 1, bSecondary)
					AND NOT IS_THIS_A_WARPING_CHECKPOINT(iCurrentCheckpoint, bSecondary)
						PLAY_RACE_CHECKPOINT_NOISE(IS_THIS_AN_ORIENTATION_CHECKPOINT(iCurrentCheckpoint, bSecondary, g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iNumberOfCheckPoints))
					ENDIF
					IF IS_TIMED_EXPLOSION_RACE()
						INT iTimeBonus
						iTimeBonus = (g_FMMC_STRUCT.iCheckpointExplMax * 1000) - GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(tdExplosionCheckpointTime)
						PRINTLN("[BONUS TIME] iTimeBonus: ", iTimeBonus, " Checkpoint: ", iCurrentCheckpoint, " Min Time: ", g_FMMC_STRUCT.iCheckpointExplMin)
						IF iTimeBonus < (g_FMMC_STRUCT.iCheckpointExplMin * 1000)
							iTimeBonus = (g_FMMC_STRUCT.iCheckpointExplMin * 1000)
							PRINTLN("[BONUS TIME] Setting iTimeBonus to the minimum amount: ", iTimeBonus)
						ENDIF
						
						PRINTLN("[EXPLOSION RACE][MAINTAIN_CHECKPOINTS] - Just hit checkpoint ", iCurrentCheckpoint, " with ", GET_EXPLOSION_RACE_TIME_REMAINING(), " remaining.")
						PRINTLN("[EXPLOSION RACE][MAINTAIN_CHECKPOINTS] - Time bonus for this checkpoint: ", iTimeBonus)
						tdExplosionTimer.timer = GET_TIME_OFFSET(tdExplosionTimer.timer, iTimeBonus)
						PRINTLN("[EXPLOSION RACE][MAINTAIN_CHECKPOINTS] - Adjusted time remaining: ", GET_EXPLOSION_RACE_TIME_REMAINING())
						REINIT_NET_TIMER(tdExplosionCheckpointTime)
					ENDIF
					
					IF iCurrentCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints
						iCurrentLap ++
						iCurrentCheckPoint = 0
						IF IS_BIT_SET(iHelpBitSet,bFirstLap) //If first lap, best time becomes first lap time.
							iBestTime = GET_GAME_TIMER() - iCurrentTime
							CLEAR_BIT(iHelpBitSet,bFirstLap)
						ENDIF
						IF NOT bTestStatBeenIncreased
							sCurrentVarsStruct.creationStats.iTimesTestedLoc++
							sCurrentVarsStruct.creationStats.bMadeAChange = FALSE
							bTestStatBeenIncreased = TRUE
						ENDIF
						SET_BIT(iHelpBitSet,bUpdateTimers)
					ELSE
						CLEAR_CHECKPOINT_HELP_TEXT_BEEN_PLAYED()
						iCurrentCheckPoint++
					ENDIF
				ENDIF
				IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCurrentCheckpoint, bSecondary, mnModelToCheckTransformWith)
					MODEL_NAMES mnSwap = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iCurrentCheckpoint, bSecondary)
					IF mnSwap != DUMMY_MODEL_FOR_SCRIPT
					AND NOT IS_ON_FOOT_TRANSFORM_MODEL(mnSwap)
						REQUEST_MODEL(mnSwap)
					ENDIF
				ENDIF
				REMOVE_CHECKPOINTS()
			ENDIF
		ENDIF
		
		DRAW_GENERIC_BIG_DOUBLE_NUMBER(iCurrentLap, g_FMMC_STRUCT.iNumLaps+1, "TIM_LAP", -1, HUD_COLOUR_WHITE, HUDORDER_FIFTHBOTTOM)
		
	ELSE
		
		IF iCurrentCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints
		OR iCurrentCheckPoint + 1 = g_FMMC_STRUCT.iNumberOfCheckPoints
			checkpoint = GET_CHECKPOINT_COORDS_FOR_TEST(iCurrentCheckPoint, bSecondary)
			DRAW_TEST_CHECKPOINTS(iCurrentCheckPoint,iCurrentCheckPoint,bDoPulse)
		ELSE
			DRAW_TEST_CHECKPOINTS(iCurrentCheckPoint, iCurrentCheckPoint + 1,bDoPulse)
			checkpoint = GET_CHECKPOINT_COORDS_FOR_TEST(iCurrentCheckPoint, bSecondary)
		ENDIF
		
	
		//Do some hot J skipping if needed			
		#IF IS_DEBUG_BUILD
			IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_J)
				IF NOT IS_PED_INJURED(PLAYER_PED_ID())
					SET_PED_COORDS_KEEP_VEHICLE(PLAYER_PED_ID(), checkpoint)
				ENDIF
			ENDIF
		#ENDIF
		
		IF IS_THIS_AN_ORIENTATION_CHECKPOINT(iCurrentCheckpoint, bSecondary, g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iNumberOfCheckPoints)
			INT iR, iG, iB, iA
			IF NOT DOES_PLAYER_MATCH_ORIENTATION_CHECKPOINT(viPlayerCar, GET_CHECKPOINT_ORIENTATION_STATE(iCurrentCheckpoint, bSecondary), iCurrentCheckpoint, bSecondary)
				GET_HUD_COLOUR(HUD_COLOUR_RED, iR, iG, iB, iA)
			ELSE
				GET_HUD_COLOUR(HUD_COLOUR_NORTH_BLUE, iR, iG, iB, iA)
			ENDIF
			FLOAT fDis = GET_DISTANCE_BETWEEN_COORDS(checkPoint,GET_ENTITY_COORDS(PLAYER_PED_ID()))
			IF fDis > 200.0
				iA = 150
			ELSE
				iA = ROUND(fDis)
				iA = (iA / 2) + 50
			ENDIF
			SET_CHECKPOINT_RGBA2(ci_CurrentCheckPoint, iR, iG, iB, iA)
		ENDIF
		
		//Check that the player has got to the coordinate
		IF NOT IS_PED_INJURED(PLAYER_PED_ID())
			IF HAS_PLAYER_HIT_CHECKPOINT(iCurrentCheckpoint, checkPoint + vCheckpointCentredLocate, fCheckPointSize, bSecondary)
				
				PRINTLN("[VehSwap][VehWarp][P2P] Player has reached checkpoint ", iCurrentCheckPoint)
				
				MODEL_NAMES mnPrevSwap = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iCurrentCheckpoint, FALSE)
				MODEL_NAMES mnPrevSecondarySwap = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iCurrentCheckpoint, TRUE)
				IF mnPrevSwap != mnPrevSecondarySwap
					IF bSecondary
						IF mnPrevSwap != DUMMY_MODEL_FOR_SCRIPT
						AND NOT IS_ON_FOOT_TRANSFORM_MODEL(mnPrevSwap)
							SET_MODEL_AS_NO_LONGER_NEEDED(mnPrevSwap)
							PRINTLN("[VehSwap][VehWarp][P2P] Setting ", mnPrevSwap, " as no longer needed")
						ENDIF
					ELSE
						IF mnPrevSecondarySwap != DUMMY_MODEL_FOR_SCRIPT
						AND NOT IS_ON_FOOT_TRANSFORM_MODEL(mnPrevSecondarySwap)
							SET_MODEL_AS_NO_LONGER_NEEDED(mnPrevSecondarySwap)
							PRINTLN("[VehSwap][VehWarp][P2P] Setting ", mnPrevSecondarySwap, " as no longer needed")
						ENDIF
					ENDIF
				ENDIF
				
				IF iCurrentCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints-1
					REMOVE_CHECKPOINTS()
					RETURN TRUE
				ELSE
					IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCurrentCheckpoint, bSecondary, mnModelToCheckTransformWith)
						PRINTLN("[JS][VehSwap] - MAINTAIN_TEST_CHECKPOINTS - Initialising Vehicle Swap. Checkpoint: ", iCurrentCheckpoint)
						IF DOES_PARTICLE_FX_LOOPED_EXIST(sVehicleSwap.ptfxID) 
							STOP_PARTICLE_FX_LOOPED(sVehicleSwap.ptfxID, FALSE)
						ENDIF
						SET_VEHICLE_SWAP_STATE(sVehicleSwap.eVehicleSwapState, eVehicleSwapState_INITIALISE)
						IF mnRaceCar = V_RES_D_DILDO_B
							CLEANUP_RACE_BEAST_MODE()
						ENDIF
						mnRaceCar = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iCurrentCheckpoint, bSecondary)
						PRINTLN(" - 11 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
						mnLastTransform = mnRaceCar
						IF bSwappedOnFoot AND IS_THIS_MODEL_A_PLANE(mnRaceCar)
							INT iBitsetOffset = PICK_INT(bSecondary, 3, 0)
							IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].iCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_2 + iBitsetOffset)
								PRINTLN("[JS][VehSwap] - MAINTAIN_TEST_CHECKPOINTS - Horizontal plane swap")
								SET_BIT(sVehicleSwap.iBitSet, ciVEHSWAPBS_HORIZONTAL_PLANE_SWAP)
							ENDIF
						ENDIF
						IF IS_ON_FOOT_TRANSFORM_MODEL(mnRaceCar)
							INT iBitsetOffset = PICK_INT(bSecondary, 3, 0)
							IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].iCheckpointBitset, ciCHECKPOINT_VEHICLE_SWAP_VEHOPTION_0 + iBitsetOffset)
								PRINTLN("[JS][VehSwap] - MAINTAIN_TEST_CHECKPOINTS - Skydive")
								SET_BIT(sVehicleSwap.iBitSet, ciVEHSWAPBS_PED_PARACHUTING)
							ENDIF
							bSwappedOnFoot = TRUE
							#IF IS_DEBUG_BUILD
							IF GET_COMMANDLINE_PARAM_EXISTS("sc_4391190Debug")
								PRINTLN("[4391190] - bSwappedOnFoot - TRUE 3 iCurrentCheckpoint: ", iCurrentCheckpoint, " Prev CP: ", iCurrentCheckpoint-1)
							ENDIF
							#ENDIF
						ENDIF
					ENDIF
					IF IS_THIS_A_WARPING_CHECKPOINT(iCurrentCheckpoint, bSecondary)
						IF sVehicleWarp.eVehicleWarpState != eVehicleWarpState_IDLE
							IF DOES_PARTICLE_FX_LOOPED_EXIST(sVehicleWarp.ptfxID) 
								STOP_PARTICLE_FX_LOOPED(sVehicleWarp.ptfxID, FALSE)
							ENDIF
							IF HAS_NET_TIMER_STARTED(sVehicleWarp.tdGhosted)
								RESET_NET_TIMER(sVehicleWarp.tdGhosted)
							ENDIF
							SET_LOCAL_PLAYER_AS_GHOST(FALSE)
							VEHICLE_WARP_DATA sEmpty
							sVehicleWarp = sEmpty
						ENDIF
						INT iNextCheckpoint = iCurrentCheckpoint + 1
						IF iNextCheckpoint = g_FMMC_STRUCT.iNumberOfCheckPoints
							iNextCheckpoint = 0
						ENDIF
						VEHICLE_INDEX viPlayerVeh
						IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
							viPlayerVeh = GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())
						ENDIF
						IF GET_SAFE_WARP_DATA_FROM_CHECKPOINT(sVehicleWarp.sPrevData.vPosition, sVehicleWarp.sPrevData.vRotation, iNextCheckpoint, bSecondary,viPlayerVeh,g_FMMC_STRUCT.iRaceType,g_FMMC_STRUCT.iNumberOfCheckPoints,<<0,0,0>>,0)
							PRINTLN("[JS][VehWarp] Warping (A) from CP", iCurrentCheckPoint, " to CP ", iNextCheckpoint)
							SET_VEHICLE_WARP_STATE(sVehicleWarp.eVehicleWarpState, eVehicleWarpState_WARP)
						#IF IS_DEBUG_BUILD
						ELSE
							ASSERTLN("[JS][VehWarp] CAN'T FIND SAFE WARP COORDS")
						#ENDIF
						ENDIF
					ENDIF
					IF IS_THIS_AN_ORIENTATION_CHECKPOINT(iCurrentCheckpoint, bSecondary, g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iNumberOfCheckPoints)
						IF NOT DOES_PLAYER_MATCH_ORIENTATION_CHECKPOINT(viPlayerCar, GET_CHECKPOINT_ORIENTATION_STATE(iCurrentCheckpoint, bSecondary), iCurrentCheckpoint, bSecondary)
							iHitOrientation = ciORIENTATION_FAILED
							iSlowTime = GET_GAME_TIMER()
							SET_VEHICLE_FORWARD_SPEED(viPlayerCar, (GET_VEHICLE_ESTIMATED_MAX_SPEED(viPlayerCar)/ORIENTATION_SPEED_CUT))
							SET_AIR_DRAG_MULTIPLIER_FOR_PLAYERS_VEHICLE(PLAYER_ID(), 15.0)
							IF NOT ANIMPOSTFX_IS_RUNNING("CrossLine")
								ANIMPOSTFX_PLAY("CrossLine", 0, TRUE)
							ENDIF
						ELSE
							iHitOrientation = ciORIENTATION_SUCCESS
							IF iSlowTime > 0
								SET_AIR_DRAG_MULTIPLIER_FOR_PLAYERS_VEHICLE(PLAYER_ID(), 1.0)
								iSlowTime = 0
								IF ANIMPOSTFX_IS_RUNNING("CrossLine")
									ANIMPOSTFX_STOP("CrossLine")
									ANIMPOSTFX_PLAY("CrossLineOut", 0, FALSE)
								ENDIF
							ENDIF
						ENDIF
					ELSE
						IF iSlowTime > 0
							SET_AIR_DRAG_MULTIPLIER_FOR_PLAYERS_VEHICLE(PLAYER_ID(), 1.0)
							iSlowTime = 0
							IF ANIMPOSTFX_IS_RUNNING("CrossLine")
								ANIMPOSTFX_STOP("CrossLine")
								ANIMPOSTFX_PLAY("CrossLineOut", 0, FALSE)
							ENDIF
						ENDIF
					ENDIF
					IF NOT IS_THIS_A_TRANSFORM_CHECKPOINT(iCurrentCheckpoint, bSecondary, mnModelToCheckTransformWith)
					AND NOT IS_THIS_A_WARPING_CHECKPOINT(iCurrentCheckpoint, bSecondary)
					AND NOT IS_THIS_A_WARPING_CHECKPOINT(iCurrentCheckpoint - 1, bSecondary)
						PLAY_RACE_CHECKPOINT_NOISE(IS_THIS_AN_ORIENTATION_CHECKPOINT(iCurrentCheckpoint, bSecondary, g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iNumberOfCheckPoints))
					ENDIF
					
					IF IS_TIMED_EXPLOSION_RACE()
						INT iTimeBonus
						iTimeBonus = (g_FMMC_STRUCT.iCheckpointExplMax * 1000) - GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(tdExplosionCheckpointTime)
						IF iTimeBonus < (g_FMMC_STRUCT.iCheckpointExplMin * 1000)
							iTimeBonus = (g_FMMC_STRUCT.iCheckpointExplMin * 1000)
						ENDIF
						
						PRINTLN("[EXPLOSION RACE][MAINTAIN_CHECKPOINTS] - Just hit checkpoint ", iCurrentCheckpoint, " with ", GET_EXPLOSION_RACE_TIME_REMAINING(), " remaining.")
						PRINTLN("[EXPLOSION RACE][MAINTAIN_CHECKPOINTS] - Time bonus for this checkpoint: ", iTimeBonus)
						tdExplosionTimer.timer = GET_TIME_OFFSET(tdExplosionTimer.timer, iTimeBonus)
						PRINTLN("[EXPLOSION RACE][MAINTAIN_CHECKPOINTS] - Adjusted time remaining: ", GET_EXPLOSION_RACE_TIME_REMAINING())
						REINIT_NET_TIMER(tdExplosionCheckpointTime)
					ENDIF
					
					IF IS_PURSUIT_RACE()
					
						IF (!bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_IncrementWantedToMax))
						OR (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_IncrementWantedToMaxSecondary))
							SET_BIT(sPursuitRace.iPursuitBitset, ciPursuitBS_IncrementWantedToMax)
							PRINTLN("[Pursuit] Checkpoint hit - setting ciPursuitBS_IncrementWanted")
						ENDIF
						
						IF (!bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_IncrementWanted))
						OR (bSecondary AND IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_IncrementWantedSecondary))
							IF NOT IS_BIT_SET(sPursuitRace.iPursuitBitset, ciPursuitBS_IncrementWantedToMax)
								SET_BIT(sPursuitRace.iPursuitBitset, ciPursuitBS_IncrementWanted)
								PRINTLN("[Pursuit] Checkpoint hit - setting ciPursuitBS_IncrementWanted")
							ENDIF
						ENDIF
						
						
					ENDIF
					
					IF iCurrentCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints-1
						iCurrentLap ++
						iCurrentCheckPoint = 0
						
						INT iProp
						FOR iProp = 0 TO GET_FMMC_MAX_NUM_PROPS()-1
							CLEAR_BIT(g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].iPropBitset, ciFMMC_PROP_Sound_Trigger_Played_This_Lap)
						ENDFOR
					ELSE
						
						iCurrentCheckPoint++
					ENDIF
				ENDIF
				IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCurrentCheckpoint, bSecondary, mnModelToCheckTransformWith)
					MODEL_NAMES mnSwap = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iCurrentCheckpoint, bSecondary)
					IF mnSwap != DUMMY_MODEL_FOR_SCRIPT
					AND NOT IS_ON_FOOT_TRANSFORM_MODEL(mnSwap)
						REQUEST_MODEL(mnSwap)
					ENDIF
				ENDIF
				REMOVE_CHECKPOINTS()
			ENDIF
		ENDIF
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL PROCESS_RACE_COUNTDOWN()
	IF IS_OPEN_WHEEL_RACE()
		IF NOT HAS_NET_TIMER_STARTED(tdOWCountdown)
		AND NOT bOWTimerStarted
			
			IF iOWLightsOffTimerLength = -1
				iOWLightsOffTimerLength = GET_RANDOM_INT_IN_RANGE(1000, 5001)
				PRINTLN("[OWCD] PROCESS_RACE_COUNTDOWN iOWLightsOffTimerLength = ", iOWLightsOffTimerLength)
			ENDIF
			
			SCRIPT_TIMER sTimerTemp
			IF NOT HAS_NET_TIMER_STARTED(sTimerTemp)
				START_NET_TIMER(sTimerTemp) 
			ENDIF
			
			REINIT_NET_TIMER(tdOWCountdown)
			tdOWCountdown = GET_NET_TIMER_OFFSET(sTimerTemp, ciOWCountdown + iOWLightsOffTimerLength)
			PRINTLN("PROCESS_RACE_COUNTDOWN - Starting OW Countdown timer ")
			bOWTimerStarted = TRUE
		ELSE
			SCRIPT_TIMER sTimerTemp
			IF NOT HAS_NET_TIMER_STARTED(sTimerTemp)
				START_NET_TIMER(sTimerTemp) 
			ENDIF
			IF GET_ABS_NET_TIMER_DIFFERENCE(tdOWCountdown, sTimerTemp) <= ciOWCountdown + iOWLightsOffTimerLength
				IF UPDATE_OPEN_WHEEL_RACE_COUNTDOWN(uiCountdown.uiCountdown,
												uiCountdown.iBitFlags,
												iCountdownFrameCount,
												sOpenWheelUI,
												ciOWCountdown + iOWLightsOffTimerLength,
												iOWLightsOffTimerLength,
												TRUE,
												tdOWCountdown,
												tdOWDummyBoostTimer,
												FALSE)
					IF NOT HAS_NET_TIMER_STARTED(tdOWCountdownCleanup)
						REINIT_NET_TIMER(tdOWCountdownCleanup)
					ENDIF
				ENDIF
				
				IF HAS_NET_TIMER_STARTED(tdOWCountdownCleanup)
				AND HAS_NET_TIMER_EXPIRED_READ_ONLY(tdOWCountdownCleanup, 1000)
					RESET_NET_TIMER(tdOWCountdown)
					RESET_NET_TIMER(tdOWDummyBoostTimer)
					RESET_NET_TIMER(tdOWCountdownCleanup)
					bOWTimerStarted = FALSE
					PRINTLN("PROCESS_RACE_COUNTDOWN - OW - RETURNING TRUE")
					RETURN TRUE
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN UPDATE_MINIGAME_COUNTDOWN_UI(uiCountdown, TRUE, FALSE, TRUE, 3, TRUE, FALSE, TRUE)
	ENDIF
	
	IF IS_BITMASK_AS_ENUM_SET(uiCountdown.iBitFlags, CNTDWN_RACE_UI_Played_1)
	AND NOT IS_BITMASK_AS_ENUM_SET(uiCountdown.iBitFlags, CNTDWN_RACE_UI_Played_Go)
		IF NOT HAS_NET_TIMER_STARTED(tdBoostBlockTimer)
			REINIT_NET_TIMER(tdBoostBlockTimer)
		ELSE
			IF HAS_NET_TIMER_EXPIRED_READ_ONLY(tdBoostBlockTimer, 500)
				IF IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_VEH_ACCELERATE)
					bBlockBoost = TRUE
					PRINTLN("PROCESS_RACE_COUNTDOWN - Setting bBlockBoost")
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

/// PURPOSE: Countdown UI
PROC RACE_COUNTDOWN()

	SWITCH iCountDownTimer
	
		CASE RACE_SUBSTATE_SETUP
			REQUEST_MINIGAME_COUNTDOWN_UI(uiCountdown)
			uiCountdown.iBitFlags = 0
			CANCEL_TIMER(uiCountdown.CountdownTimer)
			PRINTLN("[TimerBroken] moving to RACE_SUBSTATE_RUNNING")
			iCountDownTimer = RACE_SUBSTATE_RUNNING
		BREAK
		
		CASE RACE_SUBSTATE_RUNNING
			IF HAS_MINIGAME_COUNTDOWN_UI_LOADED(uiCountdown)
				IF PROCESS_RACE_COUNTDOWN()
					PRINTLN("[TimerBroken] moving to RACE_SUBSTATE_CLEANUP")
					iCountDownTimer = RACE_SUBSTATE_CLEANUP
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_SUBSTATE_CLEANUP
		
			// Release countdown timer
			RELEASE_MINIGAME_COUNTDOWN_UI(uiCountdown)
			// Update states
			PRINTLN("[TimerBroken] moving to RACE_SUBSTATE_DONE")
			iCountDownTimer = RACE_SUBSTATE_DONE
		BREAK
		
		CASE RACE_SUBSTATE_DONE
			
		BREAK
		
	ENDSWITCH
ENDPROC

PROC CLEANUP_PURSUIT_RACE_TEST()
	PURSUIT_RACE_CLEANUP()
	PURSUIT_RACE_VARS sTempPursuit
	sPursuitRace = sTempPursuit
ENDPROC



/// PURPOSE:
/// Checks the best lap time and updates it if needed
/// Also updates the current lap time when update is called.
PROC MAINTAIN_TIMES()

	INT iTempTime
	IF IS_BIT_SET(iHelpBitSet,bUpdateTimers)
		iTempTime = GET_GAME_TIMER() - iCurrentTime
		IF iTempTime < iBestTime
			iBestTime = iTempTime
		ENDIF	
		iCurrentTime = GET_GAME_TIMER()
		CLEAR_BIT(iHelpBitSet,bUpdateTimers)		
	ENDIF

ENDPROC

FUNC BOOL bJUMP_BACK_A_CHECKPOINT_RESPAWN(INT previousCheckpoint, BOOL bSecondary)

	IF previousCheckpoint < (GET_FMMC_MAX_NUM_CHECKPOINTS() - 1)
	AND previousCheckpoint > -1
		IF IS_CHECKPOINT_IGNORE_RESPAWNS(previousCheckpoint, bSecondary)
			RETURN TRUE
		ENDIF
	ENDIF

	RETURN FALSE
ENDFUNC

FUNC VECTOR GET_RESPAWN_COORDS_FOR_TEST(BOOL &bNewVeh, INT iRespawnPoint, INT iCheckpoint)
	BOOL bSecondary = sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY
	INT i
	FOR i = iCheckpoint TO 0 STEP -1
		IF bSecondary
		AND IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckPointSecondary)
			PRINTLN("[JS] - GET_RESPAWN_COORDS_FOR_TEST - Secondary path invalid, switching to primary. CP: ", i)
			bSecondary = FALSE
		ENDIF
		IF NOT bJUMP_BACK_A_CHECKPOINT_RESPAWN(i, bSecondary)
			PRINTLN("[JS] - GET_RESPAWN_COORDS_FOR_TEST - Found last valid CP: ", i)
			BREAKLOOP
		ENDIF
	ENDFOR
	IF i < 0
		PRINTLN("[JS] - GET_RESPAWN_COORDS_FOR_TEST - Spawning at the grid")
		i = 0
		iCurrentCheckPoint = 1
		bSecondary = FALSE
	ELSE
		iCurrentCheckPoint = i + 1
	ENDIF
	IF IS_TRANSFORM_RACE()
		MODEL_NAMES mnTransform = GET_LAST_TRANSFORM_MODEL_BEFORE_CHECKPOINT(sFMMCMenu, i, bSecondary)
		IF mnTransform != DUMMY_MODEL_FOR_SCRIPT
			IF IS_ON_FOOT_TRANSFORM_MODEL(mnTransform)
				bSwappedOnFoot = TRUE
				#IF IS_DEBUG_BUILD
				IF GET_COMMANDLINE_PARAM_EXISTS("sc_4391190Debug")
					PRINTLN("[4391190] - bSwappedOnFoot - TRUE 2 iCurrentCheckpoint: ", iCurrentCheckpoint, " Prev CP: ", iCurrentCheckpoint-1)
				ENDIF
				#ENDIF
			ELSE
				IF mnLastTransform != mnTransform
					bNewVeh = TRUE
					mnLastTransform = mnTransform
				ENDIF
			ENDIF
		ENDIF
	ELSE
		bNewVeh = FALSE
	ENDIF
	REMOVE_CHECKPOINTS()
	IF IS_VECTOR_ZERO(GET_CHECKPOINT_COORDS_FOR_RESPAWN_TEST(i, iRespawnPoint, bSecondary))							
		RETURN GET_CHECKPOINT_COORDS_FOR_TEST(i, bSecondary)
	ELSE
		RETURN GET_CHECKPOINT_COORDS_FOR_RESPAWN_TEST(i, iRespawnPoint, bSecondary)
	ENDIF
ENDFUNC

FUNC STRING GET_RESPAWN_STATE_AS_STRING(INT iState)
	SWITCH iState
		CASE RESPAWN_INIT			RETURN "RESPAWN_INIT"
		CASE RESPAWN_SET			RETURN "RESPAWN_SET"
		CASE RESPAWN_CHECK			RETURN "RESPAWN_CHECK"
		CASE RESPAWN_ACTIVE			RETURN "RESPAWN_ACTIVE"
		CASE RESPAWN_WAIT			RETURN "RESPAWN_WAIT"
		CASE RESPAWN_NEW_VEHICLE	RETURN "RESPAWN_NEW_VEHICLE"
	ENDSWITCH
	
	RETURN "INVALID RESPAWN STATE"
ENDFUNC

PROC SET_FORCE_RESPAWN_NOW()
	PRINTLN("SET_FORCE_RESPAWN_NOW - Setting to force a respawn now")
	iRespawnState = RESPAWN_ACTIVE
	SET_BIT(sFMMCdata.iBitSet, bMakeCar)
	SET_BIT(iHelpBitSet,bForceRespawnActive)
ENDPROC

/// PURPOSE:
/// Handles player respawning if they crash during a test race.   
PROC DEAL_WITH_RESPAWNING(BOOL IsRacing = TRUE)
	VEHICLE_INDEX vehPlayer
	MODEL_NAMES vehModel
	
	BOOL bIsSecondaryTest = (sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY)
	IF IsRacing
		//Check players vehicle for auto-respawn
		IF NOT IS_BIT_SET(iHelpBitSet,bForceRespawnActive)
			IF IS_PED_UNINJURED(PLAYER_PED_ID())
				IF NOT bSwappedOnFoot
					IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
						IF NOT IS_VEHICLE_DRIVEABLE(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
							IF NOT IS_BIT_SET(iHelpBitSet,bForceRespawnActive)
								#IF IS_DEBUG_BUILD
								IF GET_COMMANDLINE_PARAM_EXISTS("sc_4391190Debug")
									PRINTLN("[4391190] - Setting state to active here 1")
								ENDIF
								#ENDIF
								SET_FORCE_RESPAWN_NOW()
							ENDIF
						ENDIF
					ELSE
						#IF IS_DEBUG_BUILD
						IF GET_COMMANDLINE_PARAM_EXISTS("sc_4391190Debug")
							PRINTLN("[4391190] - Setting state to active here 2")
						ENDIF
						#ENDIF
						SET_FORCE_RESPAWN_NOW()
					ENDIF
				ENDIF
			ENDIF
		ENDIF
				
		IF IS_BIT_SET(iHelpBitSet,biInvinsibleVehicle)
			iInvinceGetTime = GET_GAME_TIMER()
			IF iInvinceGetTime -  iInvinceWaitTime > 3000
				IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
					SET_ENTITY_INVINCIBLE(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), FALSE)
					CLEAR_BIT(iHelpBitSet,biInvinsibleVehicle)
				ENDIF
			ENDIF
		ENDIF
		
		DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_EXIT)
		
		PRINTLN("DEAL_WITH_RESPAWNING - Current State: ", GET_RESPAWN_STATE_AS_STRING(iRespawnState))
		
		//Check player pressing button respawn
		IF IS_CONTROL_PRESSED(PLAYER_CONTROL, INPUT_VEH_EXIT)
		OR IS_DISABLED_CONTROL_PRESSED(PLAYER_CONTROL, INPUT_VEH_EXIT)
		OR IS_BIT_SET(iHelpBitSet,bForceRespawnActive)
		OR iRespawnState = RESPAWN_ACTIVE
		OR iRespawnState = RESPAWN_NEW_VEHICLE
		OR iRespawnState = RESPAWN_WAIT
			SWITCH iRespawnState
			
				CASE RESPAWN_SET
					iWaitTime = GET_GAME_TIMER()
					iRespawnState = RESPAWN_INIT
				BREAK
				CASE RESPAWN_INIT
					iGetTime = GET_GAME_TIMER()
					
					IF iGetTime - iWaitTime > 500
						iRespawnState = RESPAWN_CHECK
					ENDIF
					
				BREAK
				
				CASE RESPAWN_CHECK
					ms = GET_GAME_TIMER()
					
					DRAW_GENERIC_METER(ms - iGetTime, 1500, "FMMC_AB_12", HUD_COLOUR_RED, 0, HUDORDER_EIGHTHBOTTOM, -1, -1, FALSE, TRUE)
					
					IF ms - iGetTime >= 1500
						iRespawnState = RESPAWN_ACTIVE	
					ENDIF
					
				BREAK
				
				CASE RESPAWN_ACTIVE
				
					PRINTLN("DEAL_WITH_RESPAWNING - RESPAWN_ACTIVE")
					
					//Stop recording when respawning
					CLEAR_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetSeventeen, ciRACE_CREATOR_RECORDING_ENABLED)
					
					SET_PLAYER_CONTROL(PLAYER_ID(), FALSE)
					
					IF IS_PED_UNINJURED(PLAYER_PED_ID())
						IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
						AND IS_VEHICLE_DRIVEABLE(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
						
							PRINTLN("DEAL_WITH_RESPAWNING - FADING OUT")
							
							DO_SAFE_FADE_OUT()
							
							IF IS_SCREEN_FADED_OUT()
								INT iRandy,iTotalChecks
								iRandy = GET_RANDOM_INT_IN_RANGE(0, 3)
								
								IF iCurrentCheckPoint = 0
									PRINTLN("DEAL_WITH_RESPAWNING - iCurrentCheckPoint = 0. Change It!")
									iCurrentCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints
								ENDIF
								PRINTLN("DEAL_WITH_RESPAWNING - Randy Respawn starts at ", iRandy, ", iCurrentCheckPoint = ", iCurrentCheckPoint)
								
								WHILE ARE_VECTORS_EQUAL(GET_CHECKPOINT_COORDS_FOR_RESPAWN_TEST(iCurrentCheckPoint-1, iRandy, bIsSecondaryTest), <<0,0,0>>)
								AND iTotalChecks < 4
									PRINTLN("DEAL_WITH_RESPAWNING - Randy Respawn ", iRandy, " is zero")
									iRandy++
									iTotalChecks++
									IF iRandy >= 3
										iRandy = 0
									ENDIF
									PRINTLN("DEAL_WITH_RESPAWNING - New Randy Respawn is ", iRandy, " and total checks is ", iTotalChecks)
								ENDWHILE
								VECTOR vRespawnPos
								IF g_sMPTunables.bENABLE_SM_NEW_IGNORE_RESPAWNS
									BOOL bNewVeh
									vRespawnPos = GET_RESPAWN_COORDS_FOR_TEST(bNewVeh, iRandy, iCurrentCheckPoint - 1)
									IF bNewVeh 
										CLEAR_PED_TASKS_IMMEDIATELY(PLAYER_PED_ID())
										IF DOES_ENTITY_EXIST(viPlayerCar)
											DELETE_VEHICLE(viPlayerCar)
										ENDIF
										IF NOT bSwappedOnFoot
											SET_BIT(sFMMCdata.iBitSet, bMakeCar)
											iRespawnState = RESPAWN_NEW_VEHICLE
										ENDIF
										EXIT
									ENDIF
								ELSE
									IF IS_VECTOR_ZERO(GET_CHECKPOINT_COORDS_FOR_RESPAWN_TEST(iCurrentCheckPoint-1, iRandy, bIsSecondaryTest))							
										vRespawnPos = GET_CHECKPOINT_COORDS_FOR_TEST(iCurrentCheckPoint-1, bIsSecondaryTest)
									ELSE
										vRespawnPos = GET_CHECKPOINT_COORDS_FOR_RESPAWN_TEST(iCurrentCheckPoint-1, iRandy, bIsSecondaryTest)
									ENDIF
								ENDIF
								
								PRINTLN("DEAL_WITH_RESPAWNING - Final Respawn = <<", vRespawnPos.x, ", ", vRespawnPos.y, ", ", vRespawnPos.z, ">>")
								
								SET_ENTITY_COORDS(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()),vRespawnPos)
								IF IS_CHECKPOINT_CUSTOM_RESPAWN_ROTATION(iCurrentCheckPoint-1, bIsSecondaryTest)
									IF bIsSecondaryTest
									AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint-1].vCheckPointSecondary)
										SET_ENTITY_ROTATION(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()),<<g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint-1].vCheckpointArrowDirectionOverrideSecondary.x,0,g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint-1].vCheckpointArrowDirectionOverrideSecondary.z>>)
									ELSE
										SET_ENTITY_ROTATION(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()),<<g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint-1].vCheckpointArrowDirectionOverride.x,0,g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint-1].vCheckpointArrowDirectionOverride.z>>)
									ENDIF
								ELSE
									SET_ENTITY_ROTATION_FOR_NON_BILLBOARD_RESPAWN(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), GET_CHECKPOINT_PITCH_FOR_RESPAWN_TEST(iCurrentCheckPoint-1, bIsSecondaryTest), GET_CHECKPOINT_HEADING_FOR_RESPAWN_TEST(iCurrentCheckPoint-1, bIsSecondaryTest))
								ENDIF
								IF NOT IS_AIR_RACE_CREATOR()
								AND NOT IS_CHECKPOINT_AIR(iCurrentCheckPoint-1, bIsSecondaryTest)
									SET_VEHICLE_ON_GROUND_PROPERLY(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
								ENDIF
								SET_GAMEPLAY_CAM_RELATIVE_HEADING()
								SET_VEHICLE_FIXED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))						
								IF DOES_ENTITY_EXIST(PLAYER_PED_ID())
									IF NOT IS_ENTITY_DEAD(PLAYER_PED_ID())
										WAIT_FOR_WORLD_TO_LOAD(GET_ENTITY_COORDS(PLAYER_PED_ID()))
									ENDIF
								ENDIF
								
								vehPlayer = GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())
								vehModel = GET_ENTITY_MODEL(vehPlayer)
								
								IF vehModel = BLAZER5
									IF GET_HAS_RETRACTABLE_WHEELS(vehPlayer)
										IF IS_ENTITY_IN_WATER(vehPlayer)
											SET_WHEELS_RETRACTED_INSTANTLY(vehPlayer)
											PRINTLN("[DEAL_WITH_RESPAWNING] SET_WHEELS_RETRACTED_INSTANTLY")
										ELSE
											SET_WHEELS_EXTENDED_INSTANTLY(vehPlayer)
											g_SpawnData.bExtendVehicleWheelsInstantly = TRUE
											PRINTLN("[DEAL_WITH_RESPAWNING] SET_WHEELS_EXTENDED_INSTANTLY")
										ENDIF
									ENDIF
								ENDIF
								IF vehModel = RUINER2
									IF IS_ENTITY_IN_AIR(vehPlayer)
										IF GET_VEHICLE_HAS_PARACHUTE(vehPlayer)
											IF GET_VEHICLE_CAN_DEPLOY_PARACHUTE(vehPlayer)
												VEHICLE_START_PARACHUTING(vehPlayer)
											ENDIF
										ENDIF
									ENDIF
								ENDIF
								
								IF mnRaceCar = V_RES_D_DILDO_B
									APPLY_BEAST_CLOTHES()
									SET_PED_RESET_FLAG(PLAYER_PED_ID(), PRF_DisableParachuting, TRUE)
									SET_DISABLE_HIGH_FALL_DEATH(PLAYER_PED_ID(), TRUE)
									SET_PLAYER_FALL_DISTANCE_TO_TRIGGER_RAGDOLL_OVERRIDE(PLAYER_ID(), 85.0)
								ENDIF
								
								IF vehModel = OPPRESSOR
									IF IS_ENTITY_IN_AIR(vehPlayer)
										SET_GLIDER_ACTIVE(vehPlayer, TRUE)
									ENDIF
								ENDIF
								
								CLEAR_BIT(iHelpBitSet,biWarpPedIntoVehicle)
								CLEAR_BIT(iHelpBitSet,bForceRespawnActive)
								PRINTLN("DEAL_WITH_RESPAWNING - FADING IN")
								SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
								FREEZE_ENTITY_POSITION(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), FALSE)
								DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_EXIT)
								DO_SAFE_FADE_IN()
								SET_ENTITY_INVINCIBLE(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), TRUE)
								
								BOOL bInVTOLMode
								bInVTOLMode = FALSE
								 
								IF (iCurrentCheckPoint - 1) >= 0
									IF DOES_THIS_MODEL_HAVE_VERTICAL_FLIGHT_MODE(vehModel)
										IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint - 1].iCheckpointBitsetTwo, ciCHECKPOINT_VTOL_RESPAWN)
											PRINTLN("DEAL_WITH_RESPAWNING - Putting vehicle into vertical flight mode due to ciCHECKPOINT_VTOL_RESPAWN being set on checkpoint ", iCurrentCheckPoint - 1)
											SET_VEHICLE_FLIGHT_NOZZLE_POSITION_IMMEDIATE(vehPlayer, 1.0)
											SET_VEHICLE_FORWARD_SPEED(vehPlayer, 0.0)
											bInVTOLMode = TRUE
										ELSE
											SET_VEHICLE_FLIGHT_NOZZLE_POSITION_IMMEDIATE(vehPlayer, 0.0)
											bInVTOLMode = FALSE
										ENDIF
										CONTROL_LANDING_GEAR(vehPlayer, LGC_RETRACT_INSTANT)
									ENDIF
								ENDIF
								
								IF (IS_AIR_RACE_CREATOR()
								OR IS_CHECKPOINT_AIR(iCurrentCheckPoint-1, bIsSecondaryTest))
								AND NOT IS_PED_INJURED(PLAYER_PED_ID())
								AND NOT bInVTOLMode
									IF IS_PED_IN_ANY_PLANE(PLAYER_PED_ID())
										SET_VEHICLE_FORWARD_SPEED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), AIR_CHECKPOINT_SPEED) 
										CONTROL_LANDING_GEAR(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), LGC_RETRACT_INSTANT) 
										IF IS_VEHICLE_MODEL(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), HYDRA)
										OR IS_VEHICLE_MODEL(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), TULA)
											SET_VEHICLE_FLIGHT_NOZZLE_POSITION_IMMEDIATE(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), 0.0)
										ENDIF
									ELSE 
										IF IS_PED_IN_ANY_HELI(PLAYER_PED_ID())
											SET_HELI_BLADES_FULL_SPEED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
											ACTIVATE_PHYSICS(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
										ENDIF
									ENDIF
								ENDIF
								
								IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentyFive, ciOptionsBS25_RetainVehicleExtrasDamageThroughManualRespawn)
								AND NOT IS_PED_INJURED(PLAYER_PED_ID())
									HIDE_DAMAGED_VEHICLE_EXTRAS(viPlayerCar, iVehicleExtrasBS)
									iVehicleExtrasBS = 0
									PRINTLN("DEAL_WITH_RESPAWNING - Hiding damaged vehicle extras and resetting extras BS")
								ELSE
									iVehicleExtrasBS = 0
									PRINTLN("DEAL_WITH_RESPAWNING - Resetting extras BS")
								ENDIF
								
								IF g_SpawnData.bUseAlternateVehicleForm
									IF GET_ENTITY_MODEL(vehPlayer) = DELUXO
										PRINTLN("DEAL_WITH_RESPAWNING - [SetSpawnVehicleAttributes] - [Deluxo] Putting the Deluxo into hover mode instantly due to g_SpawnData.bUseAlternateVehicleForm")
										
										SET_SPECIAL_FLIGHT_MODE_RATIO(vehPlayer, cfDeluxo_InstantRatio - GET_FRAME_TIME())
										SET_SPECIAL_FLIGHT_MODE_TARGET_RATIO(vehPlayer, 1.0)
										
										SET_CAN_DELUXO_HOVER(vehPlayer, TRUE)
										SET_CAN_DELUXO_FLY(vehPlayer, TRUE)
										
										IF g_SpawnData.bDeluxoFlightBoost
											SET_HOVER_MODE_WING_RATIO(vehPlayer, 1.0)
											PRINTLN("DEAL_WITH_RESPAWNING - [SetSpawnVehicleAttributes] - [Deluxo] Putting the Deluxo into flight mode instantly due to g_SpawnData.bDeluxoFlightBoost")
											g_SpawnData.bDeluxoFlightBoost = FALSE
										ENDIF
										
										g_SpawnData.bUseAlternateVehicleForm = FALSE
									ELIF GET_ENTITY_MODEL(vehPlayer) = STROMBERG
									AND IS_ENTITY_IN_WATER(vehPlayer)
										PRINTLN("DEAL_WITH_RESPAWNING - [Stromberg] Putting Stromberg into submarine mode on spawn due to g_SpawnData.bUseAlternateVehicleForm")
										TRANSFORM_TO_SUBMARINE(vehPlayer, TRUE)
										g_SpawnData.bUseAlternateVehicleForm = FALSE
									ENDIF
								ENDIF
								
								SET_BIT(iHelpBitSet,biInvinsibleVehicle)
								iInvinceWaitTime = GET_GAME_TIMER()
								CLEAR_BIT(sFMMCdata.iBitSet, bTestHelpTextDone)	
								iRespawnState = RESPAWN_WAIT
							ENDIF
						ELSE
							//2401010 issue is here.
							DO_SAFE_FADE_OUT()
							SET_BIT(sFMMCdata.iBitSet, bMakeCar)
							IF IS_SCREEN_FADED_OUT()
								IF DOES_ENTITY_EXIST(viPlayerCar)
								AND IS_ENTITY_ALIVE(PLAYER_PED_ID())
								AND NOT bSwappedOnFoot
									IF NOT IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
										DELETE_VEHICLE(viPlayerCar)
										iRespawnState = RESPAWN_NEW_VEHICLE
									ELSE
										IF IS_ENTITY_DEAD(viPlayerCar)
											TASK_LEAVE_ANY_VEHICLE(PLAYER_PED_ID(), 1, ECF_WARP_PED)
										ELSE
											TASK_LEAVE_VEHICLE(PLAYER_PED_ID(),viPlayerCar,ECF_WARP_PED)
										ENDIF
									ENDIF
								ELSE
									IF bSwappedOnFoot
										PRINTLN("DEAL_WITH_RESPAWNING - ON FOOT SPAWN DUE TO VEHICLE SWAP")
										CLEAR_BIT(sFMMCdata.iBitSet, bMakeCar)
										INT iRandy,iTotalChecks
										iRandy = GET_RANDOM_INT_IN_RANGE(0,3)
										
										IF iCurrentCheckPoint = 0
											PRINTLN("DEAL_WITH_RESPAWNING - iCurrentCheckPoint = 0. Change It!")
											iCurrentCheckPoint = g_FMMC_STRUCT.iNumberOfCheckPoints
										ENDIF
										PRINTLN("DEAL_WITH_RESPAWNING -Randy Respawn starts at ", iRandy, ", iCurrentCheckPoint = ", iCurrentCheckPoint)
										
										WHILE ARE_VECTORS_EQUAL(GET_CHECKPOINT_COORDS_FOR_RESPAWN_TEST(iCurrentCheckPoint-1, iRandy, bIsSecondaryTest), <<0,0,0>>)
										AND iTotalChecks < 4
											PRINTLN("DEAL_WITH_RESPAWNING -Randy Respawn ", iRandy, " is zero")
											iRandy++
											iTotalChecks++
											IF iRandy >= 3
												iRandy = 0
											ENDIF
											PRINTLN("DEAL_WITH_RESPAWNING -New Randy Respawn is ", iRandy, " and total checks is ", iTotalChecks)
										ENDWHILE
										
										VECTOR vRespawnPos 
										IF g_sMPTunables.bENABLE_SM_NEW_IGNORE_RESPAWNS
											BOOL bNewVeh
											vRespawnPos = GET_RESPAWN_COORDS_FOR_TEST(bNewVeh, iRandy,iCurrentCheckPoint - 1)
										ELSE
											IF IS_VECTOR_ZERO(GET_CHECKPOINT_COORDS_FOR_RESPAWN_TEST(iCurrentCheckPoint-1, iRandy, bIsSecondaryTest))							
												vRespawnPos = GET_CHECKPOINT_COORDS_FOR_TEST(iCurrentCheckPoint-1, bIsSecondaryTest)
											ELSE
												vRespawnPos = GET_CHECKPOINT_COORDS_FOR_RESPAWN_TEST(iCurrentCheckPoint-1, iRandy, bIsSecondaryTest)
											ENDIF
										ENDIF
										
										PRINTLN("DEAL_WITH_RESPAWNING - Final Respawn = <<", vRespawnPos.x, ", ", vRespawnPos.y, ", ", vRespawnPos.z, ">>")
										SET_ENTITY_COORDS(PLAYER_PED_ID(),vRespawnPos)
										SET_ENTITY_HEADING(PLAYER_PED_ID(),GET_CHECKPOINT_HEADING_FOR_RESPAWN_TEST(iCurrentCheckPoint-1, bIsSecondaryTest))
										SET_GAMEPLAY_CAM_RELATIVE_HEADING()
										FREEZE_ENTITY_POSITION(PLAYER_PED_ID(), FALSE)
										DO_SAFE_FADE_IN()
										CLEAR_BIT(iHelpBitSet,bForceRespawnActive)
										PRINTLN("DEAL_WITH_RESPAWNING - FADING IN")
										SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
										iRespawnState = RESPAWN_SET
									ELSE
										iRespawnState = RESPAWN_NEW_VEHICLE
									ENDIF
								ENDIF
								IF NOT bSwappedOnFoot
									iRespawnState = RESPAWN_NEW_VEHICLE
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				BREAK
				
				CASE RESPAWN_NEW_VEHICLE
					PRINTLN("DEAL_WITH_RESPAWNING - RESPAWN_NEW_VEHICLE")
					IF DOES_ENTITY_EXIST(viPlayerCar)
					AND IS_VEHICLE_DRIVEABLE(viPlayerCar)
						PRINTLN("DEAL_WITH_RESPAWNING - PLAYER CAR EXISTS. WARP IN")
						IF NOT (IS_OPEN_WHEEL_RACE() AND IS_FAKE_MULTIPLAYER_MODE_SET())
							SET_ENTITY_INVINCIBLE(viPlayerCar, TRUE)
						ENDIF
						IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biWarpPedIntoVehicle)
							TASK_ENTER_VEHICLE(PLAYER_PED_ID(), viPlayerCar, 1, VS_DRIVER, PEDMOVEBLENDRATIO_RUN, ECF_WARP_PED)
							SET_BIT(sFMMCdata.iBitSet, biWarpPedIntoVehicle)
						ELSE
							IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
								CLEAR_BIT(iHelpBitSet,biWarpPedIntoVehicle)
								iRespawnState = RESPAWN_ACTIVE
							ENDIF
						ENDIF
					ELSE
						IF MAKE_PLAYER_CAR()
							IF DOES_ENTITY_EXIST(viPlayerCar)
							AND NOT (IS_OPEN_WHEEL_RACE() AND IS_FAKE_MULTIPLAYER_MODE_SET())
								SET_ENTITY_INVINCIBLE(viPlayerCar, TRUE)
							ENDIF
							PRINTLN("DEAL_WITH_RESPAWNING - CAR HAS BEEN CREATED!")
							iRespawnState = RESPAWN_ACTIVE
						ENDIF
					ENDIF
				BREAK
				
				CASE RESPAWN_WAIT
					IF NOT IS_CONTROL_PRESSED(PLAYER_CONTROL, INPUT_VEH_EXIT)
					AND NOT IS_DISABLED_CONTROL_PRESSED(PLAYER_CONTROL, INPUT_VEH_EXIT)
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_EXIT)
						iRespawnState = RESPAWN_SET
					ENDIF
				BREAK
			ENDSWITCH 
		ELSE
			iRespawnState = RESPAWN_SET
		ENDIF
	ELSE
		//Check players vehicle for auto-respawn
		IF IS_PED_UNINJURED(PLAYER_PED_ID())
			IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
				IF NOT IS_VEHICLE_DRIVEABLE(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
					SWAP_CAMERAS(sCamData, sFMMCdata, sFMMCMenu, sCurrentVarsStruct, TRUE,FALSE,FALSE,TRUE)
					SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, FALSE)
					CLEAR_BIT(iLocalBitSet,biPedWasInVehicle)
				ELSE
					SET_BIT(iLocalBitSet,biPedWasInVehicle)
				ENDIF
			ELSE
				IF IS_SCREEN_FADED_IN()
					IF IS_BIT_SET(iLocalBitSet,biPedWasInVehicle)
						SWAP_CAMERAS(sCamData, sFMMCdata, sFMMCMenu, sCurrentVarsStruct, TRUE,FALSE,FALSE,TRUE)
						CLEAR_BIT(iLocalBitSet,biPedWasInVehicle)
						SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, FALSE)
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC

/// PURPOSE:
///  Fail safe for loading area when testing race,
///  Will time out and force screen fade in.
FUNC BOOL FAIL_SAFE_TIMER()

	IF iFailSafeTimer - iGetTime  > 10000
		RETURN TRUE
	ELSE
		RETURN FALSE
	ENDIF
	
ENDFUNC

PROC POLICE_ACTIVE(BOOL bCopsOnOff)
	
	IF bCopsOnOff
		ENABLE_DISPATCH_SERVICE(DT_POLICE_AUTOMOBILE, TRUE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_AUTOMOBILE_WAIT_CRUISING, TRUE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_AUTOMOBILE_WAIT_PULLED_OVER, TRUE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_BOAT, TRUE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_HELICOPTER, TRUE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_RIDERS, TRUE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_ROAD_BLOCK, TRUE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_VEHICLE_REQUEST, TRUE)
		SET_MAX_WANTED_LEVEL(5)
	ELSE
		ENABLE_DISPATCH_SERVICE(DT_POLICE_AUTOMOBILE, FALSE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_AUTOMOBILE_WAIT_CRUISING, FALSE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_AUTOMOBILE_WAIT_PULLED_OVER, FALSE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_BOAT, FALSE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_HELICOPTER, FALSE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_RIDERS, FALSE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_ROAD_BLOCK, FALSE)
		ENABLE_DISPATCH_SERVICE(DT_POLICE_VEHICLE_REQUEST, FALSE)
		SET_MAX_WANTED_LEVEL(0)
	ENDIF

ENDPROC

PROC SET_TIME_FOR_RACE(INT iSwitch)
	
	
	
	IF NOT NETWORK_IS_GAME_IN_PROGRESS()
		IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwo, ciFORCE_SPECIFIC_TOD)
			SET_CLOCK_TIME(g_FMMC_STRUCT.iTODOverrideHours, g_FMMC_STRUCT.iTODOverrideMinutes, 0)
			EXIT
		ENDIF
		SWITCH iSwitch
			CASE TIME_OFF
			BREAK
			CASE TIME_MORNING	 
				SET_CLOCK_TIME(6, 0, 0)			
			BREAK
			CASE TIME_NOON			
				SET_CLOCK_TIME(12, 0, 0)	
			BREAK
			CASE TIME_NIGHT					
				SET_CLOCK_TIME(21, 0, 0)		
			BREAK
			DEFAULT 
				#IF IS_DEBUG_BUILD 
					SCRIPT_ASSERT("net_common_functions.sch Problem in CLIENT_OVERRIDE_CLOCK_TIME") 
				#ENDIF
			BREAK
		ENDSWITCH
	ELSE	
		IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwo, ciFORCE_SPECIFIC_TOD)
			NETWORK_OVERRIDE_CLOCK_TIME(g_FMMC_STRUCT.iTODOverrideHours, g_FMMC_STRUCT.iTODOverrideMinutes, 0)
			EXIT
		ENDIF
		SWITCH g_FMMC_STRUCT.iTimeOfDay
			CASE TIME_OFF
			BREAK
			CASE TIME_MORNING	 
				NETWORK_OVERRIDE_CLOCK_TIME(6, 0, 0)			
			BREAK
			CASE TIME_NOON			
				NETWORK_OVERRIDE_CLOCK_TIME(12, 0, 0)	
			BREAK
			CASE TIME_NIGHT					
				NETWORK_OVERRIDE_CLOCK_TIME(21, 0, 0)		
			BREAK
		ENDSWITCH
	ENDIF

ENDPROC

/// PURPOSE:
///    Control the player doing the start grid boost
PROC DO_VEH_START_BOOST()

	IF bAllowBoost		
		IF NOT IS_AIR_RACE_CREATOR()
		AND g_FMMC_STRUCT.iRaceClass <> FMMC_VEHICLE_CLASS_CYCLES
		AND IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
		AND !bBlockBoost
			IF NOT IS_VEHICLE_FUCKED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
				if iBoostTimer < 0
					iBoostTimer = GET_GAME_TIMER() + 500
				ELSE
					IF GET_GAME_TIMER() < iBoostTimer
						IF IS_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_VEH_ACCELERATE) 
							ANIMPOSTFX_PLAY("RaceTurbo", 0, FALSE)
							START_VEHICLE_BOOST(0.5, FALSE)
							bAllowBoost = FALSE
						ENDIF
					ELSE
						bAllowBoost = FALSE
					ENDIF
				ENDIF
			ENDIF
		ELSE
			bAllowBoost = FALSE
		ENDIF
	ENDIF
ENDPROC

PROC HANDLE_STUNT_CAM_UPSIDE_DOWN_TEST()
	IF IS_STUNT_RACE()
		IF IS_TRANSFORM_RACE()
			IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
				MODEL_NAMES mn = GET_ENTITY_MODEL(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
				IF IS_THIS_MODEL_A_HELI(mn)
				OR IS_THIS_MODEL_A_PLANE(mn)
				OR mn = SUBMERSIBLE
				OR mn = SUBMERSIBLE2
					EXIT
				ENDIF
			ENDIF
		ENDIF
		USE_VEHICLE_CAM_STUNT_SETTINGS_THIS_UPDATE()
		BOOL bSecondary = FALSE
		IF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY
			IF DOES_SECONDARY_CHECKPOINT_EXIST(iCurrentCheckpoint)
				bSecondary = TRUE
			ENDIF
		ENDIF
		IF IS_THIS_CHECKPOINT_USING_VERTICAL_CAM(iCurrentCheckpoint, bSecondary)
			USE_DEDICATED_STUNT_CAMERA_THIS_UPDATE("FOLLOW_VEHICLE_STUNT_CAMERA")
		ENDIF
	ENDIF
ENDPROC

PROC MAINTAIN_TEST_PROPS()
	INT i, y, iThisSlot
	TEXT_LABEL_15 tl15
	FOR i = 0 TO GET_FMMC_MAX_NUM_PROPS()-1
		IF g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_race_tannoy"))
			iThisSlot = -1
			IF DOES_ENTITY_EXIST(sPropStruct.oiObject[i])
				FOR y = 0 TO ciMAX_NUM_ALARM_PROPS-1
					IF iStuntAlarmLinkedPropIDs[y] = i
						iThisSlot = y
						BREAKLOOP
					ENDIF
				ENDFOR
				
				IF iThisSlot = -1 //we need to give this alarm a sound
					FOR y = 0 TO ciMAX_NUM_ALARM_PROPS-1
						//find the first free slot
						IF iStuntAlarmSoundIDs[y] = -1
							iStuntAlarmSoundIDs[y] = GET_SOUND_ID()
							iStuntAlarmLinkedPropIDs[y] = i
							
							tl15 = "Alarm_"
							IF g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].iAlarmSound < 10
								tl15 += "0"
							ENDIF
							tl15 += g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].iAlarmSound
							
							PLAY_SOUND_FROM_COORD(iStuntAlarmSoundIDs[y], tl15, g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].vPos, "DLC_Stunt_Race_Alarms_Soundset")
							BREAKLOOP
						ENDIF
					ENDFOR
				ENDIF
			ELSE
				//find this props linked sound ID
				FOR y = 0 TO ciMAX_NUM_ALARM_PROPS-1
					IF iStuntAlarmLinkedPropIDs[y] = i
						iThisSlot = y
						BREAKLOOP
					ENDIF
				ENDFOR
				
				//if we have a sound id, end it
				IF iThisSlot != -1
					iStuntAlarmLinkedPropIDs[iThisSlot] = -1
					IF iStuntAlarmSoundIDs[iThisSlot] >= 0
						PRINTLN("[JJT] MAINTAIN_TEST_PROPS - Stopping sound iStuntAlarmSoundIDs[",iThisSlot,"]")
						STOP_SOUND(iStuntAlarmSoundIDs[iThisSlot])
						RELEASE_SOUND_ID(iStuntAlarmSoundIDs[iThisSlot])
					ELSE
						PRINTLN("[JJT] MAINTAIN_TEST_PROPS - iStuntAlarmSoundIDs[",iThisSlot,"] was invalid!")
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDFOR
ENDPROC

FUNC BOOL SHOULD_TRIGGER_FIREWORK_FX_IN_TEST(INT iProp)
	IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].iPropBitset, ciFMMC_PROP_TriggerOnEachLap)
		RETURN TRUE
	ELIF iCurrentLap = iMaxNumLaps
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_PROP_A_PTFX_EMITTER(INT iProp)
	
	IF g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].mn = PROP_FLARE_01
	OR g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].mn = ind_prop_firework_03
	OR g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].mn = ind_prop_firework_01	
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC


CONST_INT ciMAX_PTFX 200
CONST_INT ciMAX_CurrentActivePTFX 20
PTFX_ID ptfxRaceTriggerPTFX[ciMAX_PTFX]
INT iCurrentNumActivePTFX
FLOAT fDistToCheck

PROC RENDER_TRIGGERED_PTFX_IN_TEST_MODE()
	
	//PTFX_ID ptfxIDRef

	BOOL bNewLap = FALSE
	IF iLastLap != iCurrentLap
		bNewLap = TRUE
		iLastLap = iCurrentLap
	ENDIF
	INT i

	FOR i = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfProps-1
	
		IF IS_PROP_A_PTFX_EMITTER( i )
			IF bNewLap
				IF IS_BIT_SET(iPropsWithFlarePFTXbs[GET_LONG_BITSET_INDEX(i)],GET_LONG_BITSET_BIT(i))
					CLEAR_BIT(iPropsWithFlarePFTXbs[GET_LONG_BITSET_INDEX(i)],GET_LONG_BITSET_BIT(i))
					PRINTLN("RENDER_TRIGGERED_PTFX_IN_TEST_MODE - new lap clearing bit set")
				ENDIF
			ENDIF
			
			
			
			IF NOT IS_BIT_SET(iPropsWithFlarePFTXbs[GET_LONG_BITSET_INDEX(i)],GET_LONG_BITSET_BIT(i))
				IF DOES_ENTITY_EXIST(sPropStruct.oiObject[i])
					fDistToCheck = TO_FLOAT(((100 * 100)))
					
					IF g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].fPTFXTriggerRadius > 0
						fDistToCheck = g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].fPTFXTriggerRadius
					ENDIF
					
					IF NOT IS_PED_INJURED(PLAYER_PED_ID())
						IF VDIST2(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].vPos, GET_ENTITY_COORDS(PLAYER_PED_ID())) < fDistToCheck * fDistToCheck
							PRINTLN("RENDER_TRIGGERED_PTFX_IN_TEST_MODE - RENDER_TRIGGERED_PTFX_IN_TEST_MODE - in RANGE -",i)
							IF SHOULD_TRIGGER_FIREWORK_FX_IN_TEST(i)
								PRINTLN("RENDER_TRIGGERED_PTFX_IN_TEST_MODE - RENDER_TRIGGERED_PTFX_IN_TEST_MODE - should trigger ptfx -",i)
								
								IF g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].iPropEffectSubType = ciSTUNT_FIREWORK_VFX_SMOKE
									//ptfxIDRef = NULL
								ELSE
									//ptfxIDRef = NULL
								ENDIF
								
								PRINTLN("RENDER_TRIGGERED_PTFX_IN_TEST_MODE - RENDER_TRIGGERED_PTFX_IN_TEST_MODE - stunt -",i)
								IF g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].iPropEffectSubType = ciSTUNT_FIREWORK_VFX_SMOKE
									IF iCurrentNumActivePTFX < ciMAX_CurrentActivePTFX
										IF CREATE_STUNT_FIREWORK_FX(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].iPropEffectSubType, sPropStruct.oiObject[i], g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].iPropColouring, ptfxRaceTriggerPTFX[i],g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].vPos)
											SET_BIT(iPropsWithFlarePFTXbs[GET_LONG_BITSET_INDEX(i)],GET_LONG_BITSET_BIT(i))
											PRINTLN("RENDER_TRIGGERED_PTFX_IN_TEST_MODE - iCurrentNumActivePTFX - increase",iCurrentNumActivePTFX)
											iCurrentNumActivePTFX ++
										ENDIF
									ENDIF
								ELSE
									IF iCurrentNumActivePTFX < ciMAX_CurrentActivePTFX
										PTFX_ID tempID = NULL
										IF CREATE_STUNT_FIREWORK_FX(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].iPropEffectSubType, sPropStruct.oiObject[i], g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].iPropColouring, tempID, g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].vPos)
											SET_BIT(iPropsWithFlarePFTXbs[GET_LONG_BITSET_INDEX(i)],GET_LONG_BITSET_BIT(i))
											iCurrentNumActivePTFX ++
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			ELSE
				IF g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].iPropEffectSubType = ciSTUNT_FIREWORK_VFX_SMOKE
					IF NOT IS_PED_INJURED(PLAYER_PED_ID())
						fDistToCheck = TO_FLOAT(((100 * 100)))
					
						IF g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].fPTFXTriggerRadius > 0
							fDistToCheck = g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].fPTFXTriggerRadius
						ENDIF
						IF VDIST2(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].vPos, GET_ENTITY_COORDS(PLAYER_PED_ID())) > fDistToCheck + 500 * fDistToCheck + 500
							IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxRaceTriggerPTFX[i])
								STOP_PARTICLE_FX_LOOPED(ptfxRaceTriggerPTFX[i],TRUE)
								CLEAR_BIT(iPropsWithFlarePFTXbs[GET_LONG_BITSET_INDEX(i)],GET_LONG_BITSET_BIT(i))
								PRINTLN("RENDER_TRIGGERED_PTFX_IN_TEST_MODE - iCurrentNumActivePTFX - decrease",iCurrentNumActivePTFX)
								iCurrentNumActivePTFX --
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ENDIF

	ENDFOR

ENDPROC


PROC DO_PLANE_ROLLING_START(INT iRollingStartTime = 2000)
	PRINTLN("LHx Rolling Start 2")
	IF bAllowRollingStart
		PRINTLN("LHx Rolling Start 3")
		IF (IS_AIR_RACE_CREATOR() OR IS_CHECKPOINT_AIR(0, FALSE)) 
			PRINTLN("LHx Rolling Start 4")
			IF NOT IS_VEHICLE_FUCKED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
				PRINTLN("LHx Rolling Start 5")
				IF IS_THIS_MODEL_A_PLANE(GET_ENTITY_MODEL(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())))
					PRINTLN("LHx Rolling Start 6")
					IF IS_ENTITY_ALIVE(PLAYER_PED_ID())
						IF iRollingStartTimer < 0
							iRollingStartTimer = GET_GAME_TIMER() + iRollingStartTime				
						ELIF iRollingStartTimer > GET_GAME_TIMER()
							
							VECTOR vGoToTempPos
							VECTOR vVehiclePos
							
							vVehiclePos = GET_ENTITY_COORDS(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))	
							vGoToTempPos = GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(vVehiclePos,GET_ENTITY_HEADING(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())),<<0.0,400.0,1.0>>)
						
							//APPLY_FORCE_TO_ENTITY(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), APPLY_TYPE_FORCE, <<0.0, 40.0, 5.0>>, <<0.0, 2.0, 0.0>>, 0, TRUE, TRUE, TRUE)
							SET_VEHICLE_FORWARD_SPEED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()),25.0)
							SET_VEHICLE_ENGINE_ON(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()),TRUE,TRUE)
							SET_HELI_BLADES_FULL_SPEED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
							
							IF GET_SCRIPT_TASK_STATUS(PLAYER_PED_ID(), SCRIPT_TASK_VEHICLE_DRIVE_TO_COORD) <> PERFORMING_TASK
							AND GET_SCRIPT_TASK_STATUS(PLAYER_PED_ID(), SCRIPT_TASK_VEHICLE_DRIVE_TO_COORD) <> WAITING_TO_START_TASK
								TASK_VEHICLE_DRIVE_TO_COORD(PLAYER_PED_ID(), GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), vGoToTempPos, 20.0, 
									DRIVINGSTYLE_NORMAL, DUMMY_MODEL_FOR_SCRIPT, DRIVINGMODE_PLOUGHTHROUGH, 2.0, 10.0)
							ENDIF
							
						ELSE
							iRollingStartTimer = -1
							bAllowRollingStart = FALSE
						ENDIF
						IF GET_LANDING_GEAR_STATE(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())) = LGS_LOCKED_DOWN
							CONTROL_LANDING_GEAR(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), LGC_RETRACT_INSTANT)
						ENDIF
					ENDIF
				ELSE
					bAllowRollingStart = FALSE
				ENDIF
			ELSE
				bAllowRollingStart = FALSE
			ENDIF
		ELSE
			bAllowRollingStart = FALSE
		ENDIF
	ENDIF
ENDPROC

PROC TEST_INIT_STUFF()
	
	//Clearing the player of any other sessions
	IF sCurrentVarsStruct.iRaceStatus != TEST_RACE_RESTART
		PRINTLN("Calling SET_FAKE_MULTIPLAYER_MODE to clear the player of any previous sessions - url:bugstar:4427342")
		SET_FAKE_MULTIPLAYER_MODE(FALSE)
	ENDIF
	
	IF DOES_ENTITY_EXIST(viPlayerCar)
		IF NOT IS_ENTITY_DEAD(viPlayerCar) AND NOT IS_ENTITY_DEAD(PLAYER_PED_ID()) AND IS_PED_IN_VEHICLE(PLAYER_PED_ID(), viPlayerCar)
			SET_ENTITY_COORDS(PLAYER_PED_ID(), GET_ENTITY_COORDS(PLAYER_PED_ID()))
		ENDIF
		WAIT(0)	
		DELETE_VEHICLE(viPlayerCar)
		FREEZE_ENTITY_POSITION(PLAYER_PED_ID(), TRUE)
	ENDIF
	IF DOES_ENTITY_EXIST(sCurrentVarsStruct.viMapEscapeVeh)
		DELETE_VEHICLE(sCurrentVarsStruct.viMapEscapeVeh)
	ENDIF
	INT i
	FOR i = 0 TO 7
		IF DOES_ENTITY_EXIST(sPropStruct.viWaterCornerVehs[i])
			DELETE_VEHICLE(sPropStruct.viWaterCornerVehs[i])
		ENDIF
	ENDFOR
	SET_BIT(sFMMCdata.iBitSet, bMakeCar)
	
	IF DOES_ENTITY_EXIST(oiRepawnAnchor)
		DELETE_OBJECT(oiRepawnAnchor)
	ENDIF
	
	IF IS_PC_VERSION()
		IF (bPCScriptedControlLoaded)
			SHUTDOWN_PC_SCRIPTED_CONTROLS()
			bPCScriptedControlLoaded = FALSE
		ENDIF
			
		bPCScriptedControlLoaded = INIT_PC_SCRIPTED_CONTROLS("NET GTA RACE")
	ENDIF
				
	DELETE_STARTING_GRID_VEHICLES()
	iCheckPointToUpdate = 0
	CLEAR_HELP()
							
	SET_CREATOR_AUDIO(FALSE, FALSE)
	
	FMMC_REMOVE_ALL_PROPS(sPropStruct, FALSE)
	FMMC_REMOVE_ALL_DYNOPROPS(sDynoPropStruct, FALSE, sObjStruct)
	FMMC_REMOVE_ALL_WEAPONS(sWepStruct, FALSE)
	FMMC_REMOVE_ALL_UNITS(sUnitStruct, FALSE)
	
	IF sStartEndBlips.ciStartType != NULL
		DELETE_CHECKPOINT(sStartEndBlips.ciStartType)
		sStartEndBlips.ciStartType = NULL
	ENDIF
	IF DOES_BLIP_EXIST(bPhotoBlip)
		REMOVE_BLIP(bPhotoBlip)
	ENDIF
	IF DOES_BLIP_EXIST(sStartEndBlips.biStart)
		REMOVE_BLIP(sStartEndBlips.biStart)
	ENDIF
	IF DOES_BLIP_EXIST(bCameraPanBlip)
		REMOVE_BLIP(bCameraPanBlip)
	ENDIF
	
	iCurrentNumActivePTFX = 0
	
	DELETE_BLIPS_AND_CHECKPOINTS()
ENDPROC

PROC PRINT_RESPAWN_HELP()
	IF NOT IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("FMMCC_TEST8")
		IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
			VEHICLE_INDEX viPlayer = GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())
			IF DOES_ENTITY_EXIST(viPlayer) AND NOT IS_ENTITY_DEAD(viPlayer)
				IF IS_VEHICLE_STUCK_TIMER_UP(viPlayer, VEH_STUCK_HUNG_UP, 30000)
				OR IS_VEHICLE_STUCK_TIMER_UP(viPlayer, VEH_STUCK_JAMMED, 60000)
				OR IS_VEHICLE_STUCK_TIMER_UP(viPlayer, VEH_STUCK_ON_ROOF, 20000)
				OR IS_VEHICLE_STUCK_TIMER_UP(viPlayer, VEH_STUCK_ON_SIDE, 3000)
					CLEAR_HELP()
					PRINT_HELP("FMMCC_TEST8")
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC

/// PURPOSE:
/// Adds speed zones around props to stop traffic driving up / into them.
PROC ADD_PROP_SPEED_ZONES()
	
	INT i
	VECTOR vObjectCoords
	IF g_FMMC_STRUCT_ENTITIES.iNumberOfProps > 0
		FOR i = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfProps-1
			IF DOES_ENTITY_EXIST(sPropStruct.oiObject[i])
				IF NOT IS_PROP_ANY_PAD(g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn)
					vObjectCoords = GET_ENTITY_COORDS(sPropStruct.oiObject[i])
					iPropSpeedZones[i] = ADD_ROAD_NODE_SPEED_ZONE(vObjectCoords,10.0, 0.0, TRUE)
				ENDIF
			ENDIF
		ENDFOR
	ENDIF
	
ENDPROC

FUNC BOOL IS_PED_IN_ZONE(PED_INDEX tempPed, INT iZone, BOOL b3DCheck = TRUE, BOOL bCheckZ = FALSE)
	
	IF NOT IS_PED_INJURED(tempPed)
		RETURN IS_LOCATION_IN_FMMC_ZONE(GET_ENTITY_COORDS(tempPed), iZone, b3DCheck,FALSE, bCheckZ)
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

PROC SELECT_NEXT_WAVE_DAMPING_SCALER(PED_INDEX pedTemp)
	
	INT iZone = -1
	INT iZonesToConsiderBS
	
	INT i
	FLOAT fSmallestLength = 99999
	VECTOR vLengthTemp
	FLOAT fTempLength
	INT iTempDampingZoneBitset = iWaveDampingZoneBitset
	
	FOR i = 0 TO (FMMC_MAX_NUM_ZONES - 1)
		IF IS_BIT_SET(iTempDampingZoneBitset, i)
			//pick ones of smallest length
			//from those, pick one w closest centrepoint
			
			vLengthTemp = g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[1] - g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0]
			vLengthTemp.z = 0
			
			fTempLength = VMAG(vLengthTemp)
			
			IF fTempLength < (fSmallestLength * 0.9)
				fSmallestLength = fTempLength
				iZonesToConsiderBS = 0
				SET_BIT(iZonesToConsiderBS, i)
				iZone = i
			ELIF (fTempLength >= (fSmallestLength * 0.9))
			AND (fTempLength <= (fSmallestLength * 1.1))
				SET_BIT(iZonesToConsiderBS, i)
				iZone = -1
			ENDIF
			
			CLEAR_BIT(iTempDampingZoneBitset, i)
		ENDIF
		
		IF iTempDampingZoneBitset = 0
			i = FMMC_MAX_NUM_ZONES //Break out, we've checked all the zones we need to!
		ENDIF
	ENDFOR
	
	IF iZone = -1
	AND iZonesToConsiderBS > 0
		//Have more than one zone to consider, find the one with the closest centrepoint:
		
		VECTOR vPlayer = GET_ENTITY_COORDS(pedTemp)
		
		fSmallestLength = 999999999
		
		FOR i = 0 TO (FMMC_MAX_NUM_ZONES - 1)
			IF IS_BIT_SET(iZonesToConsiderBS, i)
				
				fTempLength = VDIST2(vPlayer, ((g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0] + g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[1]) * 0.5) )
				
				IF fTempLength < fSmallestLength
					fSmallestLength = fTempLength
					iZone = i
				ENDIF
				
				CLEAR_BIT(iZonesToConsiderBS, i)
			ENDIF
			
			IF iZonesToConsiderBS = 0
				i = FMMC_MAX_NUM_ZONES //Break out, we've checked all the zones we need to!
			ENDIF
		ENDFOR
		
	ENDIF
	
	PRINTLN("[RC] SELECT_NEXT_WAVE_DAMPING_SCALER - next zone found is ",iZone)
	
	IF iZone != -1
		IF GET_DEEP_OCEAN_SCALER() != g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZone].fZoneValue2
			PRINTLN("[RC] SELECT_NEXT_WAVE_DAMPING_SCALER - calling SET_DEEP_OCEAN_SCALER for ",iZone," with value ",g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZone].fZoneValue2)
			SET_DEEP_OCEAN_SCALER(g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZone].fZoneValue2)
		ENDIF
	ELSE
		IF GET_DEEP_OCEAN_SCALER() != 1.0
			PRINTLN("[RC] SELECT_NEXT_WAVE_DAMPING_SCALER - Calling RESET_DEEP_OCEAN_SCALER")
			RESET_DEEP_OCEAN_SCALER()
		ENDIF
	ENDIF
	
ENDPROC

PROC PROCESS_EVERY_FRAME_ZONES_LOGIC()
	INT iZone
	BOOL bInZone
	FOR iZone = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfZones-1
		bInZone = IS_PED_IN_ZONE(PLAYER_PED_ID(), iZone)
		SWITCH g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZone].iType
			CASE ciFMMC_ZONE_TYPE__RACE_PIT_ZONE
				VEHICLE_INDEX viVehTouse
				IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
					viVehTouse = GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())
					IF DOES_ENTITY_EXIST(viVehTouse)
						PROCESS_PIT_CORONA(iZone, viVehToUse, bInZone)
					ENDIF
				ENDIF
			BREAK
		ENDSWITCH
	ENDFOR
ENDPROC

PROC CREATE_BLIP_FOR_PIT_STOP(INT iZone)
	IF NOT DOES_BLIP_EXIST(bi_ZoneBlip[iZone])
		VECTOR v1, v2
		v1 = g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZone].vPos[0]
		v2 = g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZone].vPos[1]
		VECTOR vMiddle 
		vMiddle = (v1 + v2) * <<0.5,0.5,0.5>>
		
		IF NOT IS_VECTOR_ZERO(vMiddle)
			bi_ZoneBlip[iZone] = ADD_BLIP_FOR_COORD(vMiddle)
			IF IS_OPEN_WHEEL_RACE()
				SET_BLIP_SPRITE(bi_ZoneBlip[iZone], RADAR_TRACE_PICKUP_REPAIR)
				SET_BLIP_SCALE(bi_ZoneBlip[iZone], 1.6)
			ELSE
				SET_BLIP_SPRITE(bi_ZoneBlip[iZone], RADAR_TRACE_BENNYS)
			ENDIF
			SET_BLIP_COLOUR(bi_ZoneBlip[iZone], GET_BLIP_COLOUR_FROM_HUD_COLOUR(HUD_COLOUR_BLUE))
			
			SET_BLIP_NAME_FROM_TEXT_FILE(bi_ZoneBlip[iZone], "DESTDER_PSB")
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_ZONES()

	IF g_FMMC_STRUCT_ENTITIES.iNumberOfZones = 0
		EXIT
	ENDIF
	
	IF (iLocalZoneCheckBitset[0] > 0)
	OR (iLocalZoneCheckBitset[1] > 0)
		
		IF iZoneStaggeredLoop >= g_FMMC_STRUCT_ENTITIES.iNumberOfZones
			iZoneStaggeredLoop = 0
		ENDIF
		
		PED_INDEX pedTemp
		pedTemp = GET_SPECTATOR_CURRENT_FOCUS_PED()
		IF pedTemp = NULL
			pedTemp = GET_PLAYER_PED(PLAYER_ID())
		ENDIF
					
		SWITCH g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZoneStaggeredLoop].iType	
			CASE ciFMMC_ZONE_TYPE__WATER_DAMPENING // We'll only get here if fZoneValue2 != 1.0
			
				IF IS_PED_IN_ZONE(pedTemp, iZoneStaggeredLoop)
					
					//don't want to keep switching between this and other zones we're in! use a bitset!!
					IF NOT IS_BIT_SET(iWaveDampingZoneBitset, iZoneStaggeredLoop)
						IF GET_DEEP_OCEAN_SCALER() != g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZoneStaggeredLoop].fZoneValue2
							PRINTLN("[RC] PROCESS_ZONES, Zone ", iZoneStaggeredLoop, ", Wave Amounts - Calling SET_DEEP_OCEAN_SCALER w value ",g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZoneStaggeredLoop].fZoneValue2)
							SET_DEEP_OCEAN_SCALER(g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZoneStaggeredLoop].fZoneValue2)
						ENDIF
						
						SET_BIT(iWaveDampingZoneBitset, iZoneStaggeredLoop)
					ENDIF
					DISABLE_IN_WATER_PTFX(TRUE)
				ELSE
					IF IS_BIT_SET(iWaveDampingZoneBitset, iZoneStaggeredLoop)
						PRINTLN("[RC] PROCESS_ZONES, Zone ", iZoneStaggeredLoop, ", Wave Amounts - No longer in this zone")
						
						CLEAR_BIT(iWaveDampingZoneBitset, iZoneStaggeredLoop)
						IF iWaveDampingZoneBitset = 0
							DISABLE_IN_WATER_PTFX(FALSE)
						ENDIF
						IF iWaveDampingZoneBitset > 0
							IF GET_DEEP_OCEAN_SCALER() = g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZoneStaggeredLoop].fZoneValue2 //If this one is the zone running right now
								SELECT_NEXT_WAVE_DAMPING_SCALER(pedTemp)
							ENDIF
						ELSE
							IF GET_DEEP_OCEAN_SCALER() != 1.0
								PRINTLN("[RC] PROCESS_ZONES, Zone ", iZoneStaggeredLoop, ", Wave Amounts - Calling RESET_DEEP_OCEAN_SCALER")
								RESET_DEEP_OCEAN_SCALER()
							ENDIF
						ENDIF
						
					ENDIF
				ENDIF
			BREAK
			
			CASE ciFMMC_ZONE_TYPE__RACE_PIT_ZONE
				
				pedTemp = GET_SPECTATOR_CURRENT_FOCUS_PED()
				IF pedTemp = NULL
					pedTemp = GET_PLAYER_PED(PLAYER_ID())
				ENDIF
				
				CREATE_BLIP_FOR_PIT_STOP(iZoneStaggeredLoop)
				
				IF IS_PED_IN_ANY_VEHICLE(pedTemp)
					VEHICLE_INDEX viVehTouse
					viVehTouse = GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())
					
					IF DOES_ENTITY_EXIST(viVehTouse)
						IF IS_PED_IN_ZONE(pedTemp, iZoneStaggeredLoop)

							bInPits = (GET_ENTITY_SPEED(viVehToUse) < 1.0)
							IF bInPits
							AND IS_OPEN_WHEEL_RACE()
							AND GET_VEHICLE_BODY_HEALTH(viVehToUse) = 1000
							AND ARE_ALL_TIRES_FULLY_HEALED(viVehToUse)
								IF NOT bRepaired
									bRepaired = TRUE
									IF iVehicleExtrasBS != 0
										iVehicleExtrasBS = 0
										PRINTLN("ciFMMC_ZONE_TYPE__RACE_PIT_ZONE - Clearing iDamagedExtrasBitset")
										SET_OPEN_WHEEL_HEALTH_VEHICLE_PARTS_FIXED(sOpenWheelUI)
									ENDIF
									SET_OPEN_WHEEL_HEALTH_TYRES_REPAIRED(viVehToUse, sOpenWheelUI)
									CLEAR_BIT(sOpenWheelUI.iOWUI_Bitset, ciOWUI_BS_F_Left_Burst)
									CLEAR_BIT(sOpenWheelUI.iOWUI_Bitset, ciOWUI_BS_F_Right_Burst)
									CLEAR_BIT(sOpenWheelUI.iOWUI_Bitset, ciOWUI_BS_R_Left_Burst)
									CLEAR_BIT(sOpenWheelUI.iOWUI_Bitset, ciOWUI_BS_R_Right_Burst)
								ENDIF
							ELSE
								bRepaired = FALSE
							ENDIF
							PERFORM_RACE_PIT_STOP(viVehTouse, g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZoneStaggeredLoop].fZoneValue, tdPitStopHealTimer, bRepaired, iZoneStaggeredLoop, sOpenWheelUI, DEFAULT)
							
						ELSE
							SET_AIR_DRAG_MULTIPLIER_FOR_PLAYERS_VEHICLE(PLAYER_ID(), 1.0)
							bInPits = FALSE
						ENDIF
					ENDIF
				ENDIF
			BREAK
			
			CASE ciFMMC_ZONE_TYPE__SET_AIR_DRAG_MULTIPLIER
				IF IS_PED_IN_ZONE(PLAYER_PED_ID(), iZoneStaggeredLoop)
					PRINTLN("[RC] PROCESS_ZONES Player has entered Player Vehicle Slow zone - Setting air drag multiplier to ", g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZoneStaggeredLoop].fZoneValue)
					SET_AIR_DRAG_MULTIPLIER_FOR_PLAYERS_VEHICLE(PLAYER_ID(), g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZoneStaggeredLoop].fZoneValue)
				ELSE
					PRINTLN("[RC] PROCESS_ZONES Player has left Player Vehicle Slow zone - Re-setting air drag multiplier")
					SET_AIR_DRAG_MULTIPLIER_FOR_PLAYERS_VEHICLE(PLAYER_ID(), 1.0)
				ENDIF
			BREAK
		ENDSWITCH
		
		iZoneStaggeredLoop++
	ENDIF
	
	PROCESS_EVERY_FRAME_ZONES_LOGIC()
ENDPROC

PROC PROCESS_ISLAND_BOUNDS()
	
	//Ignore this if we're not using the Island IPL
	IF NOT IS_BIT_SET(g_FMMC_STRUCT.iIPLOptions, IPL_ISLAND)
		EXIT
	ENDIF
	
	PED_INDEX piLocalPlayerPed = PLAYER_PED_ID()

	IF IS_PED_INJURED(piLocalPlayerPed)
		EXIT
	ENDIF
	
	VECTOR vPlayerPos = GET_ENTITY_COORDS(piLocalPlayerPed)
	VECTOR vIslandBoundsPos = <<4800.0, -5200.0, 0.0>>
	FLOAT fBoundsRadius = 1600.0
	
	//VECTOR vDebugPos0 = vIslandBoundsPos
	//vDebugPos0.z -= 100.0
	//VECTOR vDebugPos1 = vIslandBoundsPos
	//vDebugPos1.z += 100.0
	//DRAW_CYLINDER(vDebugPos0, vDebugPos1, fBoundsRadius, 0, 0, 255, 120)
	
	FLOAT fVDist2 = VDIST2_2D(vPlayerPos, vIslandBoundsPos)

	IF fVDist2 > (fBoundsRadius * fBoundsRadius)
	AND NOT IS_BIT_SET(iHelpBitSet,bForceRespawnActive)
		PRINTLN("[RC] PROCESS_ISLAND_BOUNDS - OUT OF BOUNDS")
		SET_FORCE_RESPAWN_NOW()
	ENDIF
	
ENDPROC

/// PURPOSE: This function will find and return the first unused array position in the iWaterCalmingQuad array of water calming quads.
///    If a value of -1 is returned, there are no free entries in the array and we have reached the maximum number of water calming quads.
///    This value is currently set at 8 which is a script limit, but the code limit on the number of quads is also 8.
FUNC INT GET_FREE_WATER_CALMING_QUAD()
	
	INT iQuadNum = -1
	
	INT iQuad
	
	FOR iQuad = 0 TO (FMMC_MAX_WATER_CALMING_QUADS - 1)
		IF iWaterCalmingQuad[iQuad] = -1
			iQuadNum = iQuad
			iQuad = FMMC_MAX_WATER_CALMING_QUADS
		ENDIF
	ENDFOR
	
	RETURN iQuadNum
	
ENDFUNC

FUNC BOOL SHOULD_CREATE_ZONE(INT iZone)
	IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZone].vPos[0])
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC CREATE_ZONES()
	DEBUG_PRINTCALLSTACK()
	INT i
	
	VECTOR vZonePos0 , vZonePos1
	
	FOR i = 0 TO (g_FMMC_STRUCT_ENTITIES.iNumberOfZones-1)
		
		IF NOT IS_BIT_SET(iLocalZoneBitset[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
		
			BOOL bShouldCreateZone = FALSE // B* 2233648
			bShouldCreateZone = SHOULD_CREATE_ZONE( i )
		
			IF( bShouldCreateZone )
				CPRINTLN( DEBUG_SIMON, "CREATE_ZONES - Creating zone this frame iZone: ", i, " vPos: ", g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0])
				IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0])
				
					VECTOR vcenter = (g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0] + g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[1])
					vcenter.x = vcenter.x/2
					vcenter.y = vcenter.y/2
					vcenter.z = vcenter.z/2
									
					vZonePos0 = g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0]
					vZonePos1 = g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[1]
					
					IF g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].iAreaType != ciFMMC_ZONE_SHAPE__SPHERE
						vZonePos0.z = g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0].z - 100.0
						vZonePos1.z = g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[1].z + 500.0
					ENDIF
					
					SWITCH g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].iType
						
						CASE ciFMMC_ZONE_TYPE__CLEAR_ALL // Peds + Vehicles
							IF iPopMultiArea[i] = -1
								iPopMultiArea[i] = ADD_POP_MULTIPLIER_AREA(vZonePos0, vZonePos1, 0, 0, TRUE, FALSE)
							ENDIF
							IF NOT DOES_SCENARIO_BLOCKING_AREA_EXISTS(vZonePos0, vZonePos1)
								IF sbiPopScenarioArea[i] = NULL
									sbiPopScenarioArea[i] = ADD_SCENARIO_BLOCKING_AREA(vZonePos0, vZonePos1)
								ENDIF									
							ELSE
								PRINTLN("[Zones][Zone ", i, "] CREATE_THIS_ZONE - ADD_SCENARIO_BLOCKING_AREA - ciFMMC_ZONE_TYPE__CLEAR_ALL - failed - already exists")
							ENDIF
							SET_VEHICLE_GENERATORS_AND_ROADS_INACTIVE_FOR_ZONE(i, TRUE, iBitsetVehicleGeneratorsActiveArea, iBitsetSetRoadsArea)
							
							PRINTLN("[Zones][Zone ", i, "] CREATE_THIS_ZONE - turning off vehs and peds in area: ", i, " pos 0: ", vZonePos0, " pos 1: ", vZonePos1)
							PRINTLN("[Zones][Zone ", i, "] CREATE_THIS_ZONE - area been given id: ", iPopMultiArea[i])
						BREAK
					
						CASE ciFMMC_ZONE_TYPE__WATER_DAMPENING
							IF g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].fZoneValue != 1.0
								IF iZoneWaterCalmingQuadID[i] = -1
									INT iQuad
									iQuad = GET_FREE_WATER_CALMING_QUAD()
									
									IF iQuad > -1
									AND iQuad < FMMC_MAX_WATER_CALMING_QUADS
									AND iWaterCalmingQuad[iQuad] = -1
										iWaterCalmingQuad[iQuad] = ADD_EXTRA_CALMING_QUAD(vZonePos0.x,vZonePos0.y,vZonePos1.x,vZonePos1.y,g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].fZoneValue)
										iZoneWaterCalmingQuadID[i] = iQuad
										PRINTLN("[RC] CREATE_ZONES - Added water calming quad ",i," as iQuad ",iQuad, " Actual Quad Num: ", iWaterCalmingQuad[iQuad], " Dampening: ", g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].fZoneValue)
										SET_BIT(iLocalZoneBitset[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
									ELSE
										CASSERTLN(DEBUG_CONTROLLER,"[RC] CREATE_ZONES - Trying to create too many water dampening zones/quads! There is a maximum of 8.")
										PRINTLN("[RC] CREATE_ZONES - Trying to create too many water dampening zones/quads! There is a maximum of 8.")
									ENDIF
								ENDIF
							ENDIF
							
							IF g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].fZoneValue2 != 1.0
								SET_BIT(iLocalZoneCheckBitset[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
								PRINTLN("[RC] CREATE_ZONES - Every frame check zone w iType ",g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].iType," in area: ",i," pos 0: ",g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0]," pos 1: ",g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[1])
							ENDIF
							
						BREAK
						
						CASE ciFMMC_ZONE_TYPE__RACE_PIT_ZONE
							SET_BIT(iLocalZoneBitset[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
							SET_BIT(iLocalZoneCheckBitset[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
							CREATE_BLIP_FOR_PIT_STOP(i)
						BREAK
						
						CASE ciFMMC_ZONE_TYPE__SET_AIR_DRAG_MULTIPLIER
							SET_BIT(iLocalZoneBitset[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
							SET_BIT(iLocalZoneCheckBitset[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
						BREAK
						
						CASE ciFMMC_ZONE_TYPE__DISPATCH_SPAWN_BLOCK
							IF iDispatchBlockZone[i] = -1
								SWITCH g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].iAreaType
									CASE ciFMMC_ZONE_SHAPE__AXIS_ALIGNED_BOX
										VECTOR v1, v2
										FLOAT fWidth
										fWidth = g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[1].x - g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0].x
										
										vZonePos0 = g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0]
										vZonePos1 = g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[1]
										
										v1 = vZonePos0 + <<fWidth/2, 0, 0>>
										v2 = vZonePos1 - <<fWidth/2, 0, 0>>
										
										PRINTLN("[RC] CREATE_ZONES - Adding Dispatch axis-aligned disabled zone. vPos[0] = ", g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[0], " vPos[1] = ", g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].vPos[1],"; converted: v1 ",v1," v2 ",v2," fWidth ",fWidth)
										iDispatchBlockZone[i] = ADD_DISPATCH_SPAWN_ANGLED_BLOCKING_AREA(v1, v2, fWidth)
									BREAK
									CASE ciFMMC_ZONE_SHAPE__SPHERE
										PRINTLN("[RC] CREATE_ZONES - Adding Block Dispatch Spawn Sphere")
										iDispatchBlockZone[i] = ADD_DISPATCH_SPAWN_SPHERE_BLOCKING_AREA(vZonePos0, g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].fRadius)
									BREAK
									CASE ciFMMC_ZONE_SHAPE__ANGLED_AREA
										PRINTLN("[RC] CREATE_ZONES - Adding Block Dispatch Spawn Area")
										iDispatchBlockZone[i] = ADD_DISPATCH_SPAWN_ANGLED_BLOCKING_AREA(vZonePos0, vZonePos1, g_FMMC_STRUCT_ENTITIES.sPlacedZones[i].fRadius)
									BREAK
								ENDSWITCH
							ENDIF
							SET_BIT(iLocalZoneBitset[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
							SET_BIT(iLocalZoneCheckBitset[GET_LONG_BITSET_INDEX(i)], GET_LONG_BITSET_BIT(i))
						BREAK

					ENDSWITCH
				ENDIF
			ENDIF	
		ENDIF
	ENDFOR
			
ENDPROC

PROC CLEAN_UP_WAVE_CALMING_QUADS()
	INT iQuad	
	
	FOR iQuad = 0 TO (FMMC_MAX_WATER_CALMING_QUADS - 1)
		IF iWaterCalmingQuad[iQuad] != -1
			PRINTLN("[RC] REMOVE_EXTRA_CALMING_QUAD - Removing water calming quad as iQuad ",iQuad)
			REMOVE_EXTRA_CALMING_QUAD(iWaterCalmingQuad[iQuad])
			iWaterCalmingQuad[iQuad] = -1
		ENDIF
	ENDFOR
	
	DISABLE_IN_WATER_PTFX(FALSE)
	
	
ENDPROC

PROC CLEAN_UP_ZONES()
	
	INT iZone	
	FOR iZone = 0 TO (FMMC_MAX_NUM_ZONES-1)
		PRINTLN("CLEAN_UP_ZONES - Clearing zone ", iZone)
		iZoneWaterCalmingQuadID[iZone] = -1
		
		IF iDispatchBlockZone[iZone] != -1
			REMOVE_DISPATCH_SPAWN_BLOCKING_AREA(iDispatchBlockZone[iZone])
			iDispatchBlockZone[iZone] = -1
			PRINTLN("CLEAN_UP_ZONES - Cleaning up dispatch blocking zone")
		ENDIF
		
		IF iPopMultiArea[iZone] != -1
			IF DOES_POP_MULTIPLIER_AREA_EXIST(iPopMultiArea[iZone])
				REMOVE_POP_MULTIPLIER_AREA(iPopMultiArea[iZone], TRUE)
				PRINTLN("CLEAN_UP_ZONES - iPopMultiArea cleaned up: ",iZone," native area id: ",iPopMultiArea[iZone])
			ENDIF
		ENDIF
		IF sbiPopScenarioArea[iZone] != NULL
			REMOVE_SCENARIO_BLOCKING_AREA(sbiPopScenarioArea[iZone])
			PRINTLN("CLEAN_UP_ZONES - sbiPopScenarioArea cleaned up: ",iZone," native area id: ",NATIVE_TO_INT(sbiPopScenarioArea[iZone]))
		ENDIF
		
		IF g_FMMC_STRUCT_ENTITIES.sPlacedZones[iZone].iType = ciFMMC_ZONE_TYPE__CLEAR_ALL
			SET_VEHICLE_GENERATORS_AND_ROADS_INACTIVE_FOR_ZONE(iZone, FALSE, iBitsetVehicleGeneratorsActiveArea, iBitsetSetRoadsArea, TRUE, TRUE)
		ENDIF
		
		CLEAR_BIT(iLocalZoneBitset[GET_LONG_BITSET_INDEX(iZone)], GET_LONG_BITSET_BIT(iZone))
	ENDFOR
ENDPROC

PROC DISABLE_VEHICLE_WEAPONS()
	VEHICLE_INDEX tempVeh
	PED_INDEX playerPed = PLAYER_PED_ID()
	SET_CURRENT_PED_WEAPON(PLAYER_PED_ID(), WEAPONTYPE_UNARMED)
	SET_PED_CAN_SWITCH_WEAPON(PLAYER_PED_ID(), FALSE) 
	
	IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
	
		IF IS_ENTITY_ALIVE( GET_VEHICLE_PED_IS_IN(playerPed))
			
			tempVeh = GET_VEHICLE_PED_IS_IN(playerPed)
			MODEL_NAMES modelName = GET_ENTITY_MODEL(tempVeh)
			IF modelName = BLAZER5
				DISABLE_VEHICLE_WEAPON(TRUE, WEAPONTYPE_DLC_VEHICLE_CANNON_BLAZER, tempVeh, playerPed)
			ELIF modelName = RUINER2
				DISABLE_VEHICLE_WEAPON(TRUE,WEAPONTYPE_DLC_VEHICLE_RUINER_BULLET, tempVeh,playerPed)
				DISABLE_VEHICLE_WEAPON(TRUE,WEAPONTYPE_DLC_VEHICLE_RUINER_ROCKET, tempVeh,playerPed)
				SET_VEHICLE_WEAPON_RESTRICTED_AMMO(tempVeh, 0, 0)
			ELIF modelName = STROMBERG
				DISABLE_VEHICLE_WEAPON(TRUE, WEAPONTYPE_DLC_VEHICLE_SUBCAR_MG, tempVeh, playerPed)
				DISABLE_VEHICLE_WEAPON(TRUE, WEAPONTYPE_DLC_VEHICLE_SUBCAR_MISSILE, tempVeh, playerPed)
				DISABLE_VEHICLE_WEAPON(TRUE, WEAPONTYPE_DLC_VEHICLE_SUBCAR_TORPEDO, tempVeh, playerPed)
				SET_VEHICLE_WEAPON_RESTRICTED_AMMO(tempVeh, 0, 0)
			ENDIF
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL ALLOW_KERS()

	// 2722008 Allow Kers for sStunt Races
	IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetSeven, ciALLOW_LECTRO_BOOST)
		IF IS_BIT_SET(iLocalTestBitset, ciBS_RACE_TEST_BOOST_DELAY_FINISHED)
			RETURN TRUE
		ELIF g_FMMC_STRUCT.iVehicleBoostEnableDelay = 0
		AND g_FMMC_STRUCT.iVehicleBoostEnableOnLap = 1
			SET_BIT(iLocalTestBitset, ciBS_RACE_TEST_BOOST_DELAY_FINISHED)
			RETURN TRUE
		ELSE
			
			IF g_FMMC_STRUCT.iVehicleBoostEnableOnLap <= iCurrentLap
			OR IS_RACE_P2P()
				IF HAS_NET_TIMER_STARTED(tdVehicleBoostDelayTimer)
				OR g_FMMC_STRUCT.iVehicleBoostEnableDelay = 0
					IF HAS_NET_TIMER_EXPIRED_READ_ONLY(tdVehicleBoostDelayTimer, g_FMMC_STRUCT.iVehicleBoostEnableDelay*1000)
					OR g_FMMC_STRUCT.iVehicleBoostEnableDelay = 0
						SET_BIT(iLocalTestBitset, ciBS_RACE_TEST_BOOST_DELAY_FINISHED)
						
						IF IS_OPEN_WHEEL_RACE()
							SETUP_NEW_BIG_MESSAGE(BIG_MESSAGE_GENERIC_TEXT, "OW_KER_SHRD")
						ELSE
							SETUP_NEW_BIG_MESSAGE(BIG_MESSAGE_GENERIC_TEXT, "SPR_BOO_SHRD")
						ENDIF
						RETURN TRUE
					ENDIF
				ELSE
					START_NET_TIMER(tdVehicleBoostDelayTimer)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	RETURN FALSE
ENDFUNC

PROC BLOCK_VEHICLE_KERS_AND_BOOST()
	BOOL allowKers = ALLOW_KERS()
	VEHICLE_INDEX veh
	PED_INDEX piPed = GET_PLAYER_PED(PLAYER_ID())
	
	IF IS_PED_IN_ANY_VEHICLE(piPed)
		veh = GET_VEHICLE_PED_IS_IN(piPed)
		
		IF DOES_ENTITY_EXIST(veh)
			IF NOT IS_ENTITY_DEAD(veh)
				IF NETWORK_HAS_CONTROL_OF_ENTITY(veh)
					IF GET_VEHICLE_HAS_KERS(veh)
						SET_VEHICLE_KERS_ALLOWED(veh, allowKers)
						IF allowKers
							IF NOT bKersEnabed
								SET_ALLOW_ABILITY_BAR(TRUE)
								SET_ABILITY_BAR_VISIBILITY(TRUE)
								SET_ABILITY_BAR_VALUE(-1, 100)
								FLASH_ABILITY_BAR(3000)
								bKersEnabed = TRUE
								PRINTLN("BLOCK_VEHICLE_KERS_AND_BOOST - Enabling 1")
							ENDIF
						ELSE
							bKersEnabed = FALSE
						ENDIF
						PRINTLN("...setting kers state")
					ELIF IS_VEHICLE_MODEL(veh, VOLTIC2)
					OR IS_VEHICLE_MODEL(veh, OPPRESSOR)
					OR IS_VEHICLE_MODEL(veh, VIGILANTE)
						IF allowKers
							IF IS_BIT_SET(iLocalTestBitset, ciBS_RACE_TEST_BOOST_BLOCKED)
								ENABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_ROCKET_BOOST)
								PRINTLN("Enabling voltic boost")
								CLEAR_BIT(iLocalTestBitset, ciBS_RACE_TEST_BOOST_BLOCKED)
								PRINTLN("BLOCK_VEHICLE_KERS_AND_BOOST - Enabling 2")
							ENDIF
						ELSE
							DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_ROCKET_BOOST)
							SET_BIT(iLocalTestBitset, ciBS_RACE_TEST_BOOST_BLOCKED)
							PRINTLN("Disabling voltic boost")
						ENDIF
					ELSE
						PRINTLN("...vehicle doesn't have kers and is not a voltic")
					ENDIF
				ELSE
					PRINTLN("...don't have control of vehicle")
				ENDIF
			ELSE
				PRINTLN("...vehicle is dead")
			ENDIF
		ELSE
			PRINTLN("...vehicle doesn't exist")
		ENDIF
	ENDIF
	
	IF IS_OPEN_WHEEL_RACE()
		IF bKersEnabed
		AND NOT IS_BIT_SET(iLocalTestBitset, ciBS_OW_KERS_HELP_SHOWN)
			IF NOT HAS_NET_TIMER_STARTED(tdKERSHelpText)
				REINIT_NET_TIMER(tdKERSHelpText)
			ELIF HAS_NET_TIMER_EXPIRED(tdKERSHelpText, ciOW_KERS_HELP_TIMER)
				PRINT_HELP("OW_KER_HELP", ciOW_KERS_HELP_DISPLAY)
				SET_BIT(iLocalTestBitset, ciBS_OW_KERS_HELP_SHOWN)
			ENDIF
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_TEST_MODE_VEHICLE_SWAP()
	IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCurrentCheckpoint, TRUE, mnRaceCar)
		MODEL_NAMES mnNextSwap = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iCurrentCheckpoint, TRUE)
		IF mnNextSwap != DUMMY_MODEL_FOR_SCRIPT
		AND NOT IS_ON_FOOT_TRANSFORM_MODEL(mnNextSwap)
			IF mnNextSwap = RUINER2
				REQUEST_CLIP_SET("anim@veh@skydive@parachute@chute")
			ELIF IS_ON_FOOT_TRANSFORM_MODEL(mnNextSwap)
				REQUEST_ANIM_DICT("skydive@freefall")
			ENDIF
			PRELOAD_VEHICLE_AUDIO_BANK(ENUM_TO_INT(mnNextSwap))
			REQUEST_MODEL(mnNextSwap)
		ENDIF
	ENDIF
	IF IS_THIS_A_TRANSFORM_CHECKPOINT(iCurrentCheckpoint, FALSE, mnRaceCar)
		MODEL_NAMES mnNextSwap = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iCurrentCheckpoint, FALSE)
		IF mnNextSwap != DUMMY_MODEL_FOR_SCRIPT
		AND NOT IS_ON_FOOT_TRANSFORM_MODEL(mnNextSwap)
			IF mnNextSwap = RUINER2
				REQUEST_CLIP_SET("anim@veh@skydive@parachute@chute")
			ELIF IS_ON_FOOT_TRANSFORM_MODEL(mnNextSwap)
				REQUEST_ANIM_DICT("skydive@freefall")
			ENDIF
			PRELOAD_VEHICLE_AUDIO_BANK(ENUM_TO_INT(mnNextSwap))
			REQUEST_MODEL(mnNextSwap)
		ENDIF
	ENDIF
	INT iPrevCheckPoint
	iPrevCheckPoint = iCurrentCheckpoint - 1
	IF iPrevCheckPoint < 0 
		iPrevCheckPoint = iMaxCheckpoints - 1
	ENDIF
	BOOL bSecondary = FALSE
	IF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY
		IF DOES_SECONDARY_CHECKPOINT_EXIST(iPrevCheckPoint)
			bSecondary = TRUE
		ENDIF
	ENDIF
	MODEL_NAMES mnSwap = GET_TRANSFORM_MODEL_FROM_CHECKPOINT(iPrevCheckpoint, bSecondary)
	VEHICLE_SWAP_STATE ePreState = sVehicleSwap.eVehicleSwapState
	PROCESS_VEHICLE_SWAP(sVehicleSwap, mnSwap)
	IF (ePreState = eVehicleSwapState_CREATE
	OR ePreState = eVehicleSwapState_INITIALISE)
	AND sVehicleSwap.eVehicleSwapState != eVehicleSwapState_CREATE
	AND sVehicleSwap.eVehicleSwapState != eVehicleSwapState_INITIALISE
		IF NOT IS_ON_FOOT_TRANSFORM_MODEL(mnSwap)
			IF bSwappedOnFoot
				bSwappedOnFoot = FALSE
				#IF IS_DEBUG_BUILD
				IF GET_COMMANDLINE_PARAM_EXISTS("sc_4391190Debug")
					PRINTLN("[4391190] - bSwappedOnFoot - FALSE 3 iCurrentCheckpoint: ", iCurrentCheckpoint, " Prev CP: ", iCurrentCheckpoint-1)
				ENDIF
				#ENDIF
			ENDIF
			IF iSprintSoundID > -1
				IF NOT HAS_SOUND_FINISHED(iSprintSoundID)
					STOP_SOUND(iSprintSoundID)
				ENDIF
			ENDIF
		ENDIF
		IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
			VEHICLE_INDEX viTemp
			viTemp = GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())
			IF viPlayerCar != viTemp
				viPlayerCar = viTemp
			ENDIF
			
			IF IS_FAKE_MULTIPLAYER_MODE_SET()
				PRINTLN("[JS][VehSwap] - PROCESS_TEST_MODE_VEHICLE_SWAP - VEHICLE CREATED WITH ADDITIONAL PROOFS!")
				SET_ENTITY_PROOFS(viPlayerCar, TRUE, TRUE, TRUE, TRUE, TRUE)
			ELSE
				PRINTLN("[JS][VehSwap] - PROCESS_TEST_MODE_VEHICLE_SWAP - VEHICLE MADE WITH STANDARD PROOFS")
				SET_ENTITY_PROOFS(viPlayerCar, TRUE, TRUE, TRUE, FALSE, TRUE)
			ENDIF
			SET_VEHICLE_FIXED(viPlayerCar)
			
			IF bSHOULD_SET_BIKES_EASY_TO_LAND()
				SET_BIKE_EASY_TO_LAND(viTemp, TRUE)
			ENDIF
		ENDIF
		iTransSpecBS = 0
		PROCESS_VEHICLE_SPECIFIC_OPTIONS(mnSwap, sVehicleSwap.viNewVeh, iPrevCheckPoint, bSecondary)
		PROCESS_TRANSFORMATION_SOUNDS(FALSE)
		IF sVehicleSwap.eVehicleSwapState = eVehicleSwapState_APPLY_FORCES
			VS_PROCESS_APPLY_FORCES(sVehicleSwap, mnSwap)
		ENDIF
	ENDIF
	IF sVehicleSwap.eVehicleSwapState != eVehicleSwapState_CREATE
		IF bSwappedOnFoot
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_ENTER)
		ENDIF
		MAINTAIN_VEHICLE_SPECIFIC_OPTIONS(mnRaceCar, sVehicleSwap.viNewVeh, iPrevCheckPoint, bSecondary, HAS_NET_TIMER_STARTED(sVehicleSwap.tdGhosted), iSprintSoundID, iTransSpecBS)
	ENDIF
ENDPROC

FUNC FLOAT GET_TRAFFIC_DENSITY_FOR_RACE_TEST()
	SWITCH g_FMMC_STRUCT.iTraffic
		CASE TRAFFIC_OFF
			RETURN 0.0
		CASE TRAFFIC_ON
			RETURN 0.7
		CASE TRAFFIC_LOW
			RETURN 0.2
		CASE TRAFFIC_MEDIUM
			RETURN 0.5
		CASE TRAFFIC_HIGH
			RETURN 1.0
	ENDSWITCH
	RETURN 0.0
ENDFUNC

PROC PROCESS_TEST_MODE_VEHCILE_WARP()
	PROCESS_VEHICLE_WARP(sVehicleWarp)
ENDPROC

FUNC STRING GET_MUSIC_START_NAME()

	VECTOR vPos
	IF NOT IS_ENTITY_DEAD(PLAYER_PED_ID())
		vPos = GET_ENTITY_COORDS(PLAYER_PED_ID())
	ENDIF

	IF GET_HASH_OF_MAP_AREA_AT_COORDS(vPos) = MAP_AREA_CITY
		RETURN "MP_MC_START_CITY"
	ELIF GET_HASH_OF_MAP_AREA_AT_COORDS(vPos) = MAP_AREA_COUNTRYSIDE
		RETURN "MP_MC_START_COUNTRY"
	ELSE
		RETURN "MP_MC_START"
	ENDIF
ENDFUNC

FUNC STRING GET_MUSIC_MOOD_NAME()
	IF IS_THIS_TRANSFORM_INFERNO()
		RETURN "HALLOWEEN_START_MUSIC"
	ENDIF
	
	SWITCH g_FMMC_STRUCT.iAudioScore
		CASE AUDIO_ACTION 		RETURN "MP_MC_ACTION"
		CASE AUDIO_CHASE    	RETURN "MP_MC_VEHICLE_CHASE"
	ENDSWITCH
	
	RETURN ""
ENDFUNC

PROC PROCESS_PICKUP_TICKER()
	IF bApplyHealthForPickup
		SET_ENTITY_HEALTH(viPlayerCar,999)
		bApplyHealthForPickup = FALSE
	ENDIF
	///////
	INT iEventID
	EVENT_NAMES ThisScriptEvent	
	STRUCT_PICKUP_EVENT PickupData
	TEXT_LABEL_15 labelTemp
	
	REPEAT GET_NUMBER_OF_EVENTS(SCRIPT_EVENT_QUEUE_NETWORK) iEventID
	
		ThisScriptEvent = GET_EVENT_AT_INDEX(SCRIPT_EVENT_QUEUE_NETWORK, iEventID)
					
		SWITCH ThisScriptEvent
			// Weapon pickup tickers
			CASE EVENT_NETWORK_PLAYER_COLLECTED_PICKUP
				IF GET_EVENT_DATA(SCRIPT_EVENT_QUEUE_NETWORK, iEventID, PickupData, SIZE_OF(PickupData))
					IF IS_ENTITY_ALIVE(PLAYER_PED_ID())
						IF PickupData.PlayerIndex = PLAYER_ID()
							labelTemp = GET_CORRECT_TICKER_STRING(PickupData.PickupType,PickupData.PickupAmount)
							PRINT_WEAPON_TICKER(labelTemp) 
							IF PickupData.PickupType = PICKUP_VEHICLE_HEALTH_STANDARD
							OR PickupData.PickupType = PICKUP_VEHICLE_HEALTH_STANDARD_LOW_GLOW
								bApplyHealthForPickup = TRUE
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			BREAK				
		ENDSWITCH
	ENDREPEAT
	///////////
ENDPROC

#IF IS_DEBUG_BUILD
PROC DEBUG_DRAW_CHECKPOINT_SPHERE(VECTOR vCheckPoint, FLOAT fDistanceCheck, HUD_COLOURS hcColour)
	IF bDebugShowCheckpointInfo 
		INT iRed, iGreen, iBlue, iAlpha
		GET_HUD_COLOUR(hcColour, iRed, iGreen, iBlue, iAlpha)
		iAlpha = 100
		
		DRAW_MARKER(MARKER_SPHERE, vCheckPoint, <<0,0,0>>, <<0,0,0>>, <<fDistanceCheck,fDistanceCheck,fDistanceCheck>>, iRed, iGreen, iBlue, iAlpha) 
	//	DRAW_DEBUG_SPHERE(vCheckPoint, fDistanceCheck, iRed, iGreen, iBlue, iAlpha)
	ENDIF
ENDPROC

PROC DEBUG_SHOW_CHECKPOINT_INFO()
	IF IS_DEBUG_KEY_JUST_PRESSED(KEY_D, KEYBOARD_MODIFIER_CTRL_SHIFT, "NO")
		IF !bDebugShowCheckpointInfo
			bDebugShowCheckpointInfo = TRUE
		ELSE
			bDebugShowCheckpointInfo = FALSE
		ENDIF
	ENDIF
	
	IF bDebugShowCheckpointInfo
		FLOAT fDrawX, fDrawY
		INT r,g,b,a
		BOOL bSecondary = FALSE 
		IF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY
			IF DOES_SECONDARY_CHECKPOINT_EXIST(iCurrentCheckpoint)
			OR (IS_SECONDARY_START_CHECKPOINT_ALLOWED() AND iCurrentCheckpoint = g_FMMC_STRUCT.iNumberOfCheckPoints AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary))
				bSecondary = TRUE
			ENDIF
		ENDIF
		
		VECTOR vCheckpoint 		= g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint].vCheckPoint
		IF bSecondary
			vCheckpoint 		= g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckPoint].vCheckPointSecondary
		ENDIF
		FLOAT fScale 			= GET_CHECKPOINT_SCALE(iCurrentCheckpoint, bSecondary)
		FLOAT fTextScaleChk 	= 0.35
		VECTOR vRespawnPos		= GET_CHECKPOINT_COORDS_FOR_RESPAWN_TEST(iCurrentCheckPoint, 0, bSecondary)
		
		FLOAT fCheckpointSize	= GET_CHECKPOINT_TRIGGER_SIZE(iCurrentCheckPoint, bSecondary)
		
		INT iChkAlpha
		IF IS_PED_UNINJURED(PLAYER_PED_ID())
			FLOAT fDis
			fDis = GET_DISTANCE_BETWEEN_COORDS(vCheckpoint,GET_ENTITY_COORDS(PLAYER_PED_ID()))
			IF fDis > 200.0
				iChkAlpha = 150
			ELSE
				iChkAlpha = ROUND(fDis)
				iChkAlpha = (iChkAlpha / 2) + 50
			ENDIF
		ENDIF
		
		fDrawX = 0.7 // Start x pos text
		fDrawY = 0.3 // Start y pos
		
		IF bSecondary
			// YELLOW: Restricted	
			SET_TEXT_SCALE(0.0000, fTextScaleChk)
			GET_HUD_COLOUR(HUD_COLOUR_ORANGELIGHT, r,g,b,a)
			SET_TEXT_COLOUR(r,g,b,a)		
			DISPLAY_TEXT(fDrawX, fDrawY, "DBG_SEC")
		ENDIF
	
		IF IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].iCheckpointBitset, ciCHECKPOINT_RESTRICTED_SPACE)
		OR (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].iCheckpointBitsetTwo, ciCHECKPOINT_RESTRICTED_SPACE_SECONDARY) AND bSecondary)
			// YELLOW: Restricted	
			SET_TEXT_SCALE(0.0000, fTextScaleChk)
			GET_HUD_COLOUR(HUD_COLOUR_REDLIGHT, r,g,b,a)
			SET_TEXT_COLOUR(r,g,b,a)		
			DISPLAY_TEXT(fDrawX, fDrawY + 0.03, "DBG_RST")
		ENDIF
			
		// YELLOW: Current checkpoint	
		SET_TEXT_SCALE(0.0000, fTextScaleChk)
		GET_HUD_COLOUR(HUD_COLOUR_YELLOWLIGHT, r,g,b,a)
		SET_TEXT_COLOUR(r,g,b,a)		
		DISPLAY_TEXT_WITH_NUMBER(fDrawX, fDrawY + 0.06, "NUMBER", iCurrentCheckpoint)
		
		// YELLOW: Current checkpoint Pos	
		SET_TEXT_SCALE(0.0000, fTextScaleChk)
		GET_HUD_COLOUR(HUD_COLOUR_YELLOWLIGHT, r,g,b,a)
		SET_TEXT_COLOUR(r,g,b,a)
		DISPLAY_TEXT_WITH_VECTOR(fDrawX, fDrawY + 0.09, "SPN_V", vCheckpoint, 2)
		
		// YELLOW: Scale	
		SET_TEXT_SCALE(0.0000, fTextScaleChk)
		GET_HUD_COLOUR(HUD_COLOUR_YELLOWLIGHT, r,g,b,a)
		SET_TEXT_COLOUR(r,g,b,a)
		DISPLAY_TEXT_WITH_FLOAT(fDrawX, fDrawY + 0.12, "NUMBER", fScale, 1)
		
		// ORANGE: Secondary checkpoint, current	
		IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].vCheckPointSecondary)
			SET_TEXT_SCALE(0.0000, fTextScaleChk)
			GET_HUD_COLOUR(HUD_COLOUR_ORANGELIGHT, r,g,b,a)
			SET_TEXT_COLOUR(r,g,b,a)
			DISPLAY_TEXT_WITH_VECTOR(fDrawX, fDrawY + 0.15, "SPN_V", g_FMMC_STRUCT.sPlacedCheckpoint[iCurrentCheckpoint].vCheckPointSecondary, 2)
		ENDIF
		
		// BLACK: Alpha	
		SET_TEXT_SCALE(0.0000, fTextScaleChk)
		GET_HUD_COLOUR(HUD_COLOUR_GREY, r,g,b,a)
		SET_TEXT_COLOUR(r,g,b,a)
		DISPLAY_TEXT_WITH_NUMBER(fDrawX, fDrawY + 0.18, "NUMBER", iChkAlpha, 1)
		
		// GREEN: Respawn location
		IF NOT IS_VECTOR_ZERO(vRespawnPos)
			SET_TEXT_SCALE(0.0000, fTextScaleChk)
			GET_HUD_COLOUR(HUD_COLOUR_GREEN, r,g,b,a)
			SET_TEXT_COLOUR(r,g,b,a)
			DISPLAY_TEXT_WITH_VECTOR(fDrawX, fDrawY + 0.21, "SPN_V", vRespawnPos, 2)
		ENDIF
		
		STRING sText
		
		IF IS_CHECKPOINT_ROUND(iCurrentCheckpoint, bSecondary)
			PRINTLN("IS_CHECKPOINT_ROUND = ", iCurrentCheckpoint)
			sText = "DBG_RND"
		ENDIF
		
		IF NOT IS_STRING_NULL_OR_EMPTY(sText)
			SET_TEXT_SCALE(0.0000, fTextScaleChk)
			GET_HUD_COLOUR(HUD_COLOUR_BLACK, r,g,b,a)
			SET_TEXT_COLOUR(r,g,b,a)
			DISPLAY_TEXT(fDrawX, fDrawY + 0.24, sText)
		ENDIF
		
		STRING sText2 
		IF IS_THIS_AN_ORIENTATION_CHECKPOINT(iCurrentCheckpoint, bSecondary, g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iNumberOfCheckPoints)
			PRINTLN("IS_THIS_AN_ORIENTATION_CHECKPOINT = ", iCurrentCheckpoint)
			sText2 = "DBG_ORT"
		ENDIF
		
		IF NOT IS_STRING_NULL_OR_EMPTY(sText2)
			SET_TEXT_SCALE(0.0000, fTextScaleChk)
			GET_HUD_COLOUR(HUD_COLOUR_GREEN, r,g,b,a)
			SET_TEXT_COLOUR(r,g,b,a)
			DISPLAY_TEXT(fDrawX, fDrawY + 0.27, sText2)
		ENDIF
		
		STRING sText3
		IF IS_CHECKPOINT_IGNORE_RESPAWNS(iCurrentCheckpoint, bSecondary)
			PRINTLN("IS_CHECKPOINT_IGNORE_RESPAWNS = ", iCurrentCheckpoint)
			sText3 = "DBG_IGN"
		ENDIF
		
		IF NOT IS_STRING_NULL_OR_EMPTY(sText3)
			SET_TEXT_SCALE(0.0000, fTextScaleChk)
			GET_HUD_COLOUR(HUD_COLOUR_RED, r,g,b,a)
			SET_TEXT_COLOUR(r,g,b,a)
			DISPLAY_TEXT(fDrawX, fDrawY + 0.36, sText3)
		ENDIF
		
		// draw black box
		DRAW_RECT(0.8, 0.470, 0.25, fDrawY, 0, 0, 0, 128)
		
		DEBUG_DRAW_CHECKPOINT_SPHERE(vCheckpoint, fCheckpointSize, HUD_COLOUR_GREEN)
	ENDIF
ENDPROC
#ENDIF

/// PURPOSE:
///    Handles the running / management of running a test race. 
/// PARAMS:
///    bShouldUseAI - Should AI be used in the test race.
PROC DEAL_WITH_TEST_BEING_ACTIVE()
	VEHICLE_INDEX vehIndex
	SET_TIME_FOR_RACE(g_FMMC_STRUCT.iTimeOfDay)
	INT i, iPtfx
	#IF IS_DEBUG_BUILD
		INT i2 = 0
	#ENDIF
	FLOAT fTrafficDensity
	BOOL bTrafficDisabled
	fTrafficDensity = GET_TRAFFIC_DENSITY_FOR_RACE_TEST()
	IF fTrafficDensity = 0
		bTrafficDisabled = TRUE
	ELSE
		bTrafficDisabled = FALSE
	ENDIF
	FLOAT fPedDensity = 0.2
	IF g_FMMC_STRUCT.iPedDensity = 1	//PED_DENSITY_OFF
		fPedDensity = 0.0
	ENDIF
	FM_MAINTAIN_MISSION_DENSITYS_THIS_FRAME(fPedDensity, 0.0, 0.0, fTrafficDensity, fTrafficDensity, fTrafficDensity, fTrafficDensity, bTrafficDisabled)
	
	IF NOT IS_PLAYER_ONLINE()
		SET_RACE_STATUS(TEST_RACE_CLEANUP)
	ENDIF
	
	IF NOT SCRIPT_IS_CLOUD_AVAILABLE()
		SET_RACE_STATUS(TEST_RACE_CLEANUP)
		sCurrentVarsStruct.iEntityCreationStatus = STAGE_CLOUD_FAILURE
	ENDIF
	
	VECTOR vPlayerCoords 
	MODEL_NAMES mnTemp
	
//	IF NOT HAS_NAMED_PTFX_ASSET_LOADED("scr_indep_fireworks")
//	AND NOT HAS_NAMED_PTFX_ASSET_LOADED("scr_lowrider")
//		PRINTLN("[JJT] RACE TEST - LOADING scr_indep_fireworks OR scr_lowrider")
//		REQUEST_NAMED_PTFX_ASSET("scr_indep_fireworks")
//		REQUEST_NAMED_PTFX_ASSET("scr_lowrider")
//	ENDIF
	SWITCH sCurrentVarsStruct.iRaceStatus
	
		CASE TEST_RACE_INIT			
			
			FOR i = 0 TO ciMAX_NUM_ALARM_PROPS-1
				iStuntAlarmLinkedPropIDs[i] = -1
				iStuntAlarmSoundIDs[i] = -1
			ENDFOR
			SET_AUDIO_FLAG("DisableFlightMusic", TRUE)
			SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, FALSE)
			iSeamineBS = 0
			
			IF IS_OPEN_WHEEL_RACE()
				OPEN_WHEEL_UI_INFO sBlankOWUI
				sOpenWheelUI = sBlankOWUI
				iOWLightsOffTimerLength = -1
				RESET_NET_TIMER(tdOWCountdown)
				RESET_NET_TIMER(tdOWDummyBoostTimer)
				RESET_NET_TIMER(tdOWCountdownCleanup)
				bOWTimerStarted = FALSE
			ENDIF
			bBlockBoost = FALSE
			
			REQUEST_NAMED_PTFX_ASSET("scr_indep_fireworks")
			REQUEST_NAMED_PTFX_ASSET("scr_lowrider")
			
			IF GET_NEW_AUDIO_SCORE() > -1
				SET_RACE_MUSIC(GET_NEW_AUDIO_SCORE(), MUSIC_SUSPENSE, TRUE)
			ELSE
				IF NOT ARE_STRINGS_EQUAL(GET_MUSIC_MOOD_NAME(), "")
					TRIGGER_MUSIC_EVENT(GET_MUSIC_START_NAME())
					TRIGGER_MUSIC_EVENT(GET_MUSIC_MOOD_NAME())
					PRINTLN("Starting track: ", GET_MUSIC_MOOD_NAME())
				ELSE
					PRINTLN("Music is set to 'Off'")
				ENDIF
			ENDIF

			PRINTLN("[JJT] RACE TEST - LOADING scr_indep_fireworks OR scr_lowrider")
			mnLastTransform = DUMMY_MODEL_FOR_SCRIPT			
			NET_PRINT("*BAH - TEST RACE INNIT")NET_NL()
			DO_SAFE_FADE_OUT()
			IF IS_SCREEN_FADED_OUT()
			
				SET_BIT(sFMMCdata.iBitSet, biTestMissionActive)
				
				IF NOT IS_FAKE_MULTIPLAYER_MODE_SET()
					TEST_INIT_STUFF()
					SET_STORE_ENABLED(FALSE) 

					IF NOT IS_PED_INJURED(PLAYER_PED_ID())
						SET_PED_CONFIG_FLAG(PLAYER_PED_ID(),PCF_WillFlyThroughWindscreen,FALSE)
					ENDIF
								
					DELETE_WAYPOINTS_FROM_THIS_PLAYER()
					SET_WAYPOINT_OFF()
					PRINTSTRING("SET FAKE MP ")PRINTNL()
					
					IF IS_ENTITY_ALIVE(PLAYER_PED_ID())
						FREEZE_ENTITY_POSITION(PLAYER_PED_ID(), TRUE)
					ENDIF
						
					IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
						bOnGroundBeforeTest = TRUE
					ELSE
						bOnGroundBeforeTest = FALSE
					ENDIF
					
					
					SET_FAKE_MULTIPLAYER_MODE(TRUE)
					PRINTSTRING("PASSED SET FAKE MP ")PRINTNL()
				ENDIF
				
				IF IS_FAKE_MULTIPLAYER_MODE_SET() 
					PRINTSTRING("IS_FAKE_MULTIPLAYER_MODE_SET() = TRUE")PRINTNL()
					IF NOT IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwo, ciFORCE_SPECIFIC_TOD)
						IF g_FMMC_STRUCT.iTimeOfDay = TIME_OFF
							//Using the default time from the fmmc header for the creator.
							NETWORK_OVERRIDE_CLOCK_TIME(14, 15, 0)
						ENDIF
					ENDIF
					
					FOR i = 0 TO GET_FMMC_MAX_NUM_PROPS()-1
						CLEAR_BIT(iPropsWithFlarePFTXbs[GET_LONG_BITSET_INDEX(i)],GET_LONG_BITSET_BIT(i))
					ENDFOR

					SET_WEATHER_FOR_FMMC_MISSION(g_FMMC_STRUCT.iWeather)
					PRINTSTRING("NETWORK_IS_GAME_IN_PROGRESS() = TRUE")PRINTNL()
						
					ALLOW_MISSION_CREATOR_WARP(FALSE)
					
					//Adds speed zone at starting grid location
					iSpeedZoneIndexGrid = ADD_ROAD_NODE_SPEED_ZONE(g_FMMC_STRUCT.sPlacedCheckpoint[iCheckPointToUpdate].vCheckPoint,SLOW_NODE_RADIUS, SLOW_NODE_SPEED, TRUE)
										
					RESET_INVISIBLE_OBJECT_POSITIONS(sInvisibleObjects)
					
					HIDE_PROPS()
					
					//RESET POPULATION
					IF g_FMMC_STRUCT.iTraffic = TRAFFIC_OFF
						IF IS_ENTITY_ALIVE(PLAYER_PED_ID())
							CLEAR_AREA_OF_VEHICLES(GET_ENTITY_COORDS(PLAYER_PED_ID()), 500, FALSE, FALSE, FALSE, FALSE, TRUE)
							DELETE_VEHICLE_GEN_VEHICLES_IN_AREA(GET_ENTITY_COORDS(PLAYER_PED_ID()), 500)
						ENDIF
						DISABLE_VEHICLE_GEN_ON_MISSION(TRUE)
				 		SET_VEHICLE_POPULATION_BUDGET(0)
						SET_REDUCE_VEHICLE_MODEL_BUDGET(TRUE)
						DISABLE_VEHICLE_DISTANTLIGHTS(TRUE)
					ELSE
				 		SET_ALL_VEHICLE_GENERATORS_ACTIVE()
						SET_VEHICLE_POPULATION_BUDGET(3)
						SET_REDUCE_VEHICLE_MODEL_BUDGET(FALSE)
						DISABLE_VEHICLE_DISTANTLIGHTS(FALSE)
					ENDIF
					
					SET_PED_POPULATION_BUDGET(3)	
					SET_REDUCE_PED_MODEL_BUDGET(FALSE)
											
					// Request rocket weapon
					REQUEST_WEAPON_ASSET(WEAPONTYPE_RPG)
					REQUEST_WEAPON_ASSET(WEAPONTYPE_VEHICLE_ROCKET)
					
					iCountDownTimer = RACE_SUBSTATE_SETUP // For timer
			
					IF g_FMMC_STRUCT.iPolice = 0
					OR g_FMMC_STRUCT.iRaceInitialCPWantedLevel != 0
						POLICE_ACTIVE(TRUE)
					ELSE
						POLICE_ACTIVE(FALSE)
					ENDIF
					
					IF NOT bRestartingRaceTest
						bTestStatBeenIncreased = FALSE
					ENDIF
					bRestartingRaceTest = FALSE
					
					IF DOES_ENTITY_EXIST(sCurrentVarsStruct.obCoronaObject)
	        			DELETE_OBJECT(sCurrentVarsStruct.obCoronaObject)
					ENDIF
					
					IF DOES_ENTITY_EXIST(sCurrentVarsStruct.viMapEscapeVeh)
						DELETE_VEHICLE(sCurrentVarsStruct.viMapEscapeVeh)
					ENDIF
					
					SET_BIGMAP_ACTIVE(FALSE, FALSE)
								
					RESET_PLACED_PROP_ARRAY()
					
					iMaxCheckpoints = g_FMMC_STRUCT.iNumberOfCheckPoints
					
					IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_P2P
					OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BOAT_P2P
					OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_AIR_P2P
						iCurrentLap = - 1
						iBestTime = -1
						iMaxCheckpoints = g_FMMC_STRUCT.iNumberOfCheckPoints - 1
						iMaxNumLaps = -1
						iCurrentTime = -1
					ELSE
						iCurrentLap = 1
						SET_BIT(iHelpBitSet,bFirstLap)
						iMaxNumLaps = g_FMMC_STRUCT.iNumLaps+1
					ENDIF
					
					iBestTime = -1 //SET BEST TIME OFF TO START
					
					SET_BIT(sFMMCdata.iBitSet, bCameraActive)		
					SWAP_CAMERAS(sCamData, sFMMCdata, sFMMCMenu, sCurrentVarsStruct, FALSE,FALSE,FALSE)
					SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, TRUE)
					
					IF IS_PC_VERSION()
						IF (bPCScriptedControlLoaded)
							SHUTDOWN_PC_SCRIPTED_CONTROLS()
							bPCScriptedControlLoaded = FALSE
						ENDIF
							
						bPCScriptedControlLoaded = INIT_PC_SCRIPTED_CONTROLS("NET GTA RACE")
					ENDIF

					SET_RACE_STATUS(TEST_WAIT_FOR_NETWORK)
				ENDIF
				
				FOR i = 0 TO (FMMC_MAX_NUM_ZONES-1)
					iZoneWaterCalmingQuadID[i] = -1
					iDispatchBlockZone[i] = -1
					iPopMultiArea[i] = -1
				ENDFOR
				FOR i = 0 TO (FMMC_MAX_WATER_CALMING_QUADS - 1)
					iWaterCalmingQuad[i] = -1
				ENDFOR
				CREATE_ZONES()
			ENDIF
		BREAK
		
		CASE TEST_WAIT_FOR_NETWORK
			IF NETWORK_IS_GAME_IN_PROGRESS()
			OR NOT SCRIPT_IS_CLOUD_AVAILABLE()
				SET_RACE_STATUS(TEST_RACE_SETUP)
			ELSE
				PRINTLN("Uh oh Something went wrong to create the race test")
				IF HAS_NET_TIMER_STARTED(stFailsafe)
					REINIT_NET_TIMER(stFailsafe)
				ELSE
					IF GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(stFailsafe) > 2500
						SET_RACE_STATUS(TEST_RACE_SETUP)
					ENDIF
				ENDIF
			ENDIF
		BREAK
		
		CASE TEST_RACE_SETUP
			
			IF NOT IS_PED_INJURED(PLAYER_PED_ID())
				IF NOT IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
					SET_ENTITY_COLLISION(PLAYER_PED_ID(), TRUE)
				ENDIF
				
				IF GET_ENTITY_HEALTH(PLAYER_PED_ID()) != GET_PED_MAX_HEALTH(PLAYER_PED_ID())
					SET_ENTITY_HEALTH(PLAYER_PED_ID(), GET_PED_MAX_HEALTH(PLAYER_PED_ID()))
					PRINTLN("TEST_RACE_SETUP - Setting player back to full health")
				ENDIF
				
			ENDIF
			
			IF MAKE_PLAYER_CAR()
				IF NOT IS_STARTING_CHECKPOINT_ON_FOOT_TRANSFORM()
					
					IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[0].vPos)
						SET_ENTITY_COORDS(viPlayerCar, g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[0].vPos)
					ENDIF
					SET_ENTITY_HEADING(viPlayerCar, g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[0].fHead)
					//SET_VEHICLE_RADIO_ENABLED(viPlayerCar, FALSE)
					FREEZE_ENTITY_POSITION(viPlayerCar, TRUE)
					IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetEight, ciBIKES_DONT_WIPE_OUT)
						IF IS_THIS_MODEL_A_BIKE(GET_ENTITY_MODEL(viPlayerCar))
							SET_BIKE_EASY_TO_LAND(viPlayerCar, TRUE)
							PRINTLN("Setting Bike easy to land!")
						ENDIF
					ENDIF
				ENDIF
				
				SET_PLAYER_CONTROL(PLAYER_ID(), FALSE)
				iCurrentCheckPoint = 1
				CLEAR_BIT(sFMMCdata.iBitSet, bResetMenu)
				CLEAR_BIT(sFMMCdata.iBitSet, bCameraActive)
				SET_ENTITY_VISIBLE(PLAYER_PED_ID(), TRUE)
				IF DOES_ENTITY_EXIST(PLAYER_PED_ID())
				AND NOT IS_PED_INJURED(PLAYER_PED_ID())
					SET_ENTITY_INVINCIBLE(PLAYER_PED_ID(), TRUE)
				ENDIF
				
				SET_GAMEPLAY_CAM_RELATIVE_HEADING()
				SET_VEHICLES_COLLISION(TRUE)
				REMOVE_PROP_SPEED_ZONES(iPropSpeedZones)
				DELETE_BLIPS_AND_CHECKPOINTS()
				SET_RACE_STATUS(TEST_RACE_PROPS)
				
				iVehicleMode_Deluxo = -1
				iVehicleMode_Stromberg = -1
				iVehicleExtrasBS = 0
				//GRAB_AND_STORE_TRIGGERED_PTFX_PROPS()
				IF g_FMMC_STRUCT.iVehicleBoostEnableDelay = 0
				AND g_FMMC_STRUCT.iVehicleBoostEnableOnLap = 1
					BLOCK_VEHICLE_KERS_AND_BOOST()
				ENDIF
				
				PRINTSTRING("Race Set up ")PRINTNL()
			ENDIF
			
			IF IS_STARTING_CHECKPOINT_ON_FOOT_TRANSFORM()
				bSwappedOnFoot = TRUE
				#IF IS_DEBUG_BUILD
				IF GET_COMMANDLINE_PARAM_EXISTS("sc_4391190Debug")
					PRINTLN("[4391190] - bSwappedOnFoot - TRUE 1 iCurrentCheckpoint: ", iCurrentCheckpoint, " Prev CP: ", iCurrentCheckpoint-1)
				ENDIF
				#ENDIF
			ENDIF
			
			IF CONTENT_IS_USING_ARENA()
			AND NOT IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentyOne, ciOptionsBS21_Disable_Arena_Mode)
				SET_IN_ARENA_MODE(TRUE)
				PREVENT_LOCAL_PLAYER_FALLING_OUT_WHEN_DEAD()
				
				IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentyOne, ciOptionsBS21_EnableVehicleShuntCombat)
					SET_VEHICLE_COMBAT_MODE(TRUE)
					PRINTLN("[ARENA][SHUNTING] Enabling vehicle combat")
				ENDIF
				PRINTLN("[ARENA][SHUNTING] Turning on 'Arena Mode'")
			ENDIF
			
		BREAK
		
		CASE TEST_RACE_PROPS
			PRINTSTRING("TEST_RACE_PROPS")PRINTNL()
			IF CREATE_ALL_CREATOR_PROPS(sPropStruct, iPropModelTimers, FALSE, TRUE)
				SET_RACE_STATUS(TEST_RACE_DYNOPROPS)
				SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, FALSE)
			ENDIF
		BREAK
		
		CASE TEST_RACE_DYNOPROPS
			PRINTSTRING("TEST_RACE_DYNOPROPS")PRINTNL()
			
			//Clear Destructible Prop Fragments
			INT ii
			REPEAT g_FMMC_STRUCT_ENTITIES.iNumberOfDynoProps ii
				IF g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[ii].mn != DUMMY_MODEL_FOR_SCRIPT
					CLEAR_AREA(g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[ii].vPos, 25.0, TRUE, TRUE)
				ENDIF
			ENDREPEAT
			
			IF CREATE_FMMC_DYNOPROPS_SP(sDynoPropStruct.oiObject, TRUE)
				ADD_PROP_SPEED_ZONES()
				SET_RACE_STATUS(TEST_RACE_PICKUPS)
				RESET_NET_TIMER(tdSessionErrorTimeout)
			ENDIF
		BREAK
		
		CASE TEST_RACE_PICKUPS
			PRINTSTRING("TEST_RACE_PICKUPS")PRINTNL()
			IF NETWORK_IS_SESSION_STARTED()
			OR (HAS_NET_TIMER_STARTED(tdSessionErrorTimeout) AND HAS_NET_TIMER_EXPIRED_READ_ONLY(tdSessionErrorTimeout, ci_SESSION_ERROR_TIMEOUT))
				IF g_FMMC_STRUCT.iRaceMode != 1
					SET_RACE_STATUS(TEST_RACE_UNITS)
				ELIF CREATE_TEST_PICKUPS(sWepStruct)
					FOR i = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfWeapons - 1
						IF DOES_PICKUP_EXIST(sWepStruct.Pickups[i])
							SET_PICKUP_REGENERATION_TIME(sWepStruct.Pickups[i], WEAPON_RESPAWN_TIME)
						ENDIF
					ENDFOR
					SET_RACE_STATUS(TEST_RACE_UNITS)
				ENDIF
			ELSE
				START_NET_TIMER(tdSessionErrorTimeout)
				PRINTLN("TEST_RACE_PICKUPS - Waiting for NETWORK_IS_SESSION_STARTED!!")
			ENDIF
		BREAK
		
		CASE TEST_RACE_UNITS
			PRINTLN("TEST_RACE_UNITS")
			IF CREATE_ALL_PLACED_UNITS(sUnitStruct.sEntities, TRUE)
				INIT_TEST_UNIT_ENTITIES(sUnitRuntime, sUnitStruct.sEntities)
				SET_BIT(sUnitRuntime.iUnitRuntimeBS, ciUNIT_RUNTIME_BS_RACE_INTRO_STARTED)
				SET_RACE_STATUS(TEST_RACE_LOAD_AREA)
			ENDIF

		BREAK
		
		CASE TEST_RACE_LOAD_AREA
		
			IF NOT IS_NEW_LOAD_SCENE_ACTIVE()
				IF NOT IS_PED_INJURED(PLAYER_PED_ID())
					NEW_LOAD_SCENE_START_SPHERE(GET_PLAYER_COORDS(PLAYER_ID()),30.0)
					iGetTime = GET_GAME_TIMER()
				ENDIF
			ELSE
			
				IF IS_NEW_LOAD_SCENE_LOADED()
				OR GET_GAME_TIMER() - iGetTime > 10000
					SET_GAMEPLAY_CAM_RELATIVE_HEADING()

					IF IS_VEHICLE_DRIVEABLE(viPlayerCar)
						SET_VEHICLE_RADIO_ENABLED(viPlayerCar, FALSE)
						FREEZE_ENTITY_POSITION(viPlayerCar, FALSE)
						bApplyHealthForPickup = TRUE
						IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[0].vPos)
							SET_ENTITY_COORDS(viPlayerCar, g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[0].vPos)
							SET_ENTITY_HEADING(viPlayerCar, g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[0].fHead )
						ENDIF
						
						IF IS_ENTITY_ALIVE(PLAYER_PED_ID())
						AND NOT IS_PED_IN_VEHICLE(PLAYER_PED_ID(), viPlayerCar)
							TASK_ENTER_VEHICLE(PLAYER_PED_ID(), viPlayerCar, 1, VS_DRIVER, PEDMOVEBLENDRATIO_RUN, ECF_WARP_PED)
						ENDIF
					ENDIF
					BOOL bAirCheckpoint
					bAirCheckpoint = IS_CHECKPOINT_AIR(0, FALSE)
					IF IS_AIR_RACE_CREATOR()
					OR (IS_THIS_MODEL_A_PLANE(mnRaceCar) AND bAirCheckpoint)
					OR (mnRaceCar = THRUSTER AND bAirCheckpoint)//url:bugstar:4498501
						IF DOES_ENTITY_EXIST(viPlayerCar)
							IF IS_THIS_MODEL_A_PLANE(GET_ENTITY_MODEL(viPlayerCar))
								bAllowRollingStart = TRUE
								PRINTLN("LHx Rolling Start 1")
								iRollingStartTimer = -1
								SET_VEHICLE_ENGINE_ON(viPlayerCar,TRUE,TRUE)
								SET_VEHICLE_FORWARD_SPEED(viPlayerCar, AIR_CHECKPOINT_SPEED) 
								IF IS_VEHICLE_MODEL(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), HYDRA)
								OR IS_VEHICLE_MODEL(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), TULA)
									SET_VEHICLE_FLIGHT_NOZZLE_POSITION_IMMEDIATE(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), 0.0)
								ENDIF
								CONTROL_LANDING_GEAR(viPlayerCar, LGC_RETRACT_INSTANT)
							ELSE
								SET_HELI_BLADES_FULL_SPEED(viPlayerCar)
								ACTIVATE_PHYSICS(viPlayerCar)
							ENDIF
						ENDIF
					ENDIF
					
					IF NOT DOES_RACE_HAVE_A_RADIO_MIX()
						PRINTLN("[JJT][RADIO] starting test, turning music to ", iTestModeRadioStation, ". ", GET_RADIO_STATION_NAME(iTestModeRadioStation))
						SET_RADIO_TO_STATION_NAME(GET_RADIO_STATION_NAME(iTestModeRadioStation))
						IF IS_VEHICLE_DRIVEABLE(viPlayerCar)
							SET_VEHICLE_RADIO_ENABLED(viPlayerCar, iTestModeRadioStation != 255)	
						ENDIF
					ENDIF
					
					IF IS_AIR_RACE_CREATOR()
					OR bAirCheckpoint
						DO_PLANE_ROLLING_START(4000)
					ELSE
						IF IS_ENTITY_ALIVE(viPlayerCar)
							IF GET_VEHICLE_HAS_LANDING_GEAR(viPlayerCar)
								IF GET_LANDING_GEAR_STATE(viPlayerCar) != LGS_LOCKED_DOWN
									CONTROL_LANDING_GEAR(viPlayerCar, LGC_DEPLOY_INSTANT)
								ENDIF
							ENDIF
						ENDIF
					ENDIF
					
					SET_STARTING_GRID_DELUXO_SETTINGS(viPlayerCar,0) //4434850
					PROCESS_STROMBERG_START_GRID(viPlayerCar,0)
					DO_SCREEN_FADE_IN(500)
					NEW_LOAD_SCENE_STOP()
					iGetTime = GET_GAME_TIMER()
					SET_RACE_STATUS(TEST_RACE_COUNT_DOWN)
				ENDIF
				
			ENDIF
			
		BREAK
		
		CASE TEST_RACE_COUNT_DOWN
			
			IF GET_NEW_AUDIO_SCORE() > -1
				IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
					IF IS_MOBILE_PHONE_RADIO_ACTIVE()
						SET_VEH_RADIO_STATION(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), "OFF")
						SET_RADIO_TO_STATION_INDEX( 255 )
						SET_MOBILE_PHONE_RADIO_STATE(FALSE)
					ENDIF
				ENDIF
			ENDIF
			
			IF IS_AIR_RACE_CREATOR()
			OR IS_CHECKPOINT_AIR(0, FALSE)
				DO_PLANE_ROLLING_START(4000)
			ELSE
				IF IS_ENTITY_ALIVE(viPlayerCar)
					IF GET_VEHICLE_HAS_LANDING_GEAR(viPlayerCar)
						IF GET_LANDING_GEAR_STATE(viPlayerCar) != LGS_LOCKED_DOWN
							CONTROL_LANDING_GEAR(viPlayerCar, LGC_DEPLOY_INSTANT)
						ENDIF
					ENDIF
				ENDIF
			ENDIF
			
			IF IS_ENTITY_ALIVE(viPlayerCar) 
				IF GET_ENTITY_MODEL(viPlayerCar) = DELUXO
				AND IS_CHECKPOINT_AIR(0, FALSE)
					PRINTLN("Setting velocity of player's DELUXO to 0,0,0 while countdown is going")
					SET_ENTITY_VELOCITY(viPlayerCar, <<0.0, 0.0, 0.0>>)
				ENDIF
			ENDIF
			
			IF IS_STARTING_CHECKPOINT_ON_FOOT_TRANSFORM()
				FREEZE_ENTITY_POSITION(PLAYER_PED_ID(), TRUE)
			ENDIF
			
			SET_ACTIVE_MENU(sFMMCMenu, eFmmc_TEST_BASE)
			SET_CREATOR_MENU_SELECTION(sFMMCmenu, 0)
			
			REFRESH_MENU(sFMMCmenu)
			RESET_NET_TIMER(tdExplosionCheckpointTime)
			RESET_NET_TIMER(tdExplosionTimer)
			
			PROCESS_FMMC_UNITS(sUnitRuntime)
			
			IF IS_SCREEN_FADED_IN()
			
				RACE_COUNTDOWN()
				
				MAINTAIN_TEST_CHECKPOINTS(FALSE)

				IF g_FMMC_STRUCT.iRaceMode = ciRACE_SUB_TYPE_GTA
					BLIP_PICKUPS_CREATOR(sWepStruct)
				ELSE
					DISABLE_VEHICLE_WEAPONS()
				ENDIF
				
				IF iCountDownTimer = RACE_SUBSTATE_DONE
				OR IS_BITMASK_AS_ENUM_SET(uiCountdown.iBitFlags, CNTDWN_UI_Played_Go)
					iCurrentCheckPoint = 1
					iRaceTestStartTime = GET_GAME_TIMER()	
					iCurrentTime = iRaceTestStartTime
					NEW_LOAD_SCENE_STOP()
					REMOVE_ROAD_NODE_SPEED_ZONE(iSpeedZoneIndexGrid)
					IF IS_STARTING_CHECKPOINT_ON_FOOT_TRANSFORM()
						FREEZE_ENTITY_POSITION(PLAYER_PED_ID(), FALSE)
					ENDIF
					// Player control true
					SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
					
					bAllowBoost = TRUE
					//RESET_NET_TIMER(stBoostTimer)
					iBoostTimer = -1
					bKersEnabed = FALSE
					
					IF HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator)
						PRINT_HELP("FMMCC_TEST8")	// Hold ~INPUT_FRONTEND_RUP~ to respawn
					ENDIF
					CLEAR_PED_TASKS(PLAYER_PED_ID())
					SET_RACE_STATUS(TEST_RACE_ACTIVE)
				ENDIF
				
			ELIF NOT IS_SCREEN_FADING_IN()
			
				DO_SCREEN_FADE_IN(500)
				
			ENDIF
			
		BREAK
		
		CASE TEST_RACE_ACTIVE
			
			RACE_COUNTDOWN()	// Finish off the countdown display
			SET_FAR_RIGHT_TITLE_POSITION_HUD_THIS_FRAME()
			INT iTimeToShow 
			iTimeToShow = GET_GAME_TIMER() - iRaceTestStartTime
			IF IS_TIMED_EXPLOSION_RACE()
				iTimeToShow = GET_EXPLOSION_RACE_TIME_REMAINING()
			ENDIF
			MAINTAIN_BIG_MESSAGE()
			DRAW_LOOP_RACE_HUD(iTimeToShow, // RaceTime - The timer
					0,		// friend/world/crew/personal record
					"",  // TimerTitle - The title of the timer. Defaults to TIME with "" passed in
					iCurrentLap,   // LapNumber - Number of laps
					iMaxNumLaps,   // LapMaxNumber - Max number of laps
					"",   // LapTitle - The title of the lap meter. Defaults to LAP with "" Passed in
					-1,   // PositionNum - The position Number
					-1,   // PositionMaxNumber - The position maximum number
					"",   // PositionTitle - The title of the position number. Defaults to POSITION with "" Passed in 
					0, // ExtraTimeGiven - If any extra time is given to the timer, pass this in to display +xs -xs
					HUD_COLOUR_WHITE, //PlacementColour - The position numbers can change colour
					iCurrentCheckPoint,       // CheckpointNumber - if you have a checkpoint bar the current number //iCurrentCheckPoint-1
					iMaxCheckpoints+1,    // CheckpointMaxNum - if you have a checkpoint bar, the maximum number
					"", 
					HUD_COLOUR_WHITE,
					-1,
					-1,
					"",
					HUD_COLOUR_RED,
					iBestTime,
					"",
					GET_GAME_TIMER() - iCurrentTime,
					"")
			 
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_EXIT) // DO NOT LET PLAYE EXIT VEHICLE
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_CIN_CAM) // DO NOT LET THEM USE CINEMATIC CAM
			
			DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_CHARACTER_WHEEL) // DO NOT LET THEM SWITCH
			
			// B*2217613 - Commented out the line below as rockets don't work during a test race?
			IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
				ENABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_HORN)
				ENABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_VEH_HORN)
			ENDIF
			
			IF PROCESS_RACE_RADIO_MIX(IS_BIT_SET(iLocalTestBitset, ciBS_RACE_MIX_SET))
				SET_BIT(iLocalTestBitset, ciBS_RACE_MIX_SET)
			ENDIF
			
			PROCESS_RACE_MUSIC_DYNAMIC()
			PRINT_RESPAWN_HELP()
			
			IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentyOne, ciOptionsBS21_ShowVehicleHealthRace)
				DRAW_RACE_VEHICLE_HEALTH_BAR(bInPits AND NOT bRepaired, DEFAULT)
			ENDIF
			
			IF bInPits
				SET_BIT(sOpenWheelUI.iOWUI_Bitset, ciOWUI_BS_Pits)
			ELSE
				CLEAR_BIT(sOpenWheelUI.iOWUI_Bitset, ciOWUI_BS_Pits)
			ENDIF
			DRAW_OPEN_WHEEL_HUD(sOpenWheelUI)
			
			PROCESS_PURSUIT_RACE(sPursuitRace, g_FMMC_STRUCT.iRaceMaxWantedLevel, iCurrentCheckpoint, iCurrentCheckpoint-1, iRespawnState = RESPAWN_ACTIVE)
			
			PROCESS_FMMC_UNITS(sUnitRuntime)
			
			IF g_FMMC_STRUCT_ENTITIES.iNumberOfWorldProps != 0
				LEGACY_PROCESS_WORLD_PROPS(iWorldPropIterator, sRunTimeWorldPropData)
				iWorldPropIterator++
				IF iWorldPropIterator >= g_FMMC_STRUCT_ENTITIES.iNumberOfWorldProps
					iWorldPropIterator = 0
				ENDIF
			ENDIF
			
			IF g_FMMC_STRUCT.iRaceInitialCPWantedLevel = 0
				//Stop random cop events during test race
				SUPRESS_RANDOM_EVENT_THIS_FRAME(RC_COP_PURSUE , FALSE)
				SUPRESS_RANDOM_EVENT_THIS_FRAME(RC_COP_PURSUE_VEHICLE_FLEE_SPAWNED , FALSE)
			ENDIF
			
			SET_ALL_RANDOM_PEDS_FLEE_THIS_FRAME(PLAYER_ID())

			// Draw stamina bar for cycle races
			IF g_FMMC_STRUCT.iRaceClass = FMMC_VEHICLE_CLASS_CYCLES
				FLOAT fPlayerStamina
				INT iPlayerStamina
				HUD_COLOURS hcolorEnergy
				
				IF DOES_ENTITY_EXIST(PLAYER_PED_ID())
					IF NOT IS_ENTITY_DEAD(PLAYER_PED_ID())
						fPlayerStamina = GET_PLAYER_SPRINT_STAMINA_REMAINING(PLAYER_ID())
						iPlayerStamina = (100 - FLOOR(fPlayerStamina))
					ENDIF
				ENDIF
				
				IF iPlayerStamina <= 0
					hcolorEnergy = HUD_COLOUR_BLACK
				ELSE
					hcolorEnergy = HUD_COLOUR_BLUE
				ENDIF
				
				DRAW_GENERIC_METER(iPlayerStamina, 100, "STAMINA_LEFT", hcolorEnergy, -1, HUDORDER_TOP, -1, -1, FALSE, TRUE)
			ENDIF
			
			PROCESS_NET_EVENTS(sHeistIslandTravel, sFMREScriptEventdata)
			MAINTAIN_TEST_PROPS()
			
			DO_VEH_START_BOOST()
			UPDATE_VEHICLE_BOOSTING(FALSE)
			UPDATE_VEHICLE_ROCKETS()
			HANDLE_STUNT_CAM_UPSIDE_DOWN_TEST()
			//RENDER_FLARE_PTFX_IN_TEST()
			RENDER_TRIGGERED_PTFX_IN_TEST_MODE()
			
			PROCESS_CHECKPOINT_HELP_TEXT()
			BLOCK_VEHICLE_KERS_AND_BOOST()
			
			IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
				vehIndex = GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())
				
				IF GET_HAS_RETRACTABLE_WHEELS(vehIndex)
					IF(GET_ENTITY_MODEL(vehIndex) = BLAZER5)
					
						IF NOT IS_BIT_SET(iLocalTestBitset, ciBS_RACE_TEST_RETRACTABLE_WHEELS)
							SET_VEHICLE_USE_BOOST_BUTTON_FOR_WHEEL_RETRACT(TRUE)
							SET_BIT(iLocalTestBitset, ciBS_RACE_TEST_RETRACTABLE_WHEELS)
							PRINTLN("[NET_RACES] SWAP_RETRACTABLE_BLAZER_WHEEL_BUTTON, YES ")
						ENDIF
					ENDIF
				ENDIF
				
				PROCESS_VEHICLE_EXTRAS_DAMAGE(iVehicleExtrasBS, vehIndex, sOpenWheelUI)
			ENDIF
			
			PROCESS_BULLETPROOF_TYRES()
			
			IF NOT IS_PED_INJURED(PLAYER_PED_ID())
				vPlayerCoords = GET_ENTITY_COORDS(PLAYER_PED_ID())
			ENDIF
			
			INT iProp
			FOR iProp = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfProps -1
				IF DOES_ENTITY_EXIST(sPropStruct.oiObject[iProp])
					MAINTAIN_PLACED_PROPS_PARTICLE_EFFECTS_TEST(iProp, sPropStruct.oiObject[iProp], ptfx_LocalRaceCreatorTest, iPropPTFXCreated)
					MAINTAIN_PLACED_AUDIO_TRIGGER_PROPS(iProp, vPlayerCoords)
				ENDIF
				MAINTAIN_SPEED_BOOST_ALPHA_FLASH(sPropStruct.oiObject[iProp], iProp)
				IF IS_INFLATABLE_STUNT_PROP(g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].mn)
					IF VDIST2(g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].vPos, GET_ENTITY_COORDS(PLAYER_PED_ID(), FALSE)) >
					ciSPECIAL_RACES_DESTRUCTIBLE_PROP_RESPAWN_DISTANCE * ciSPECIAL_RACES_DESTRUCTIBLE_PROP_RESPAWN_DISTANCE
						IF HAS_OBJECT_BEEN_BROKEN(sPropStruct.oiObject[iProp])
							DELETE_OBJECT(sPropStruct.oiObject[iProp])
							CLEAR_AREA(g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].vPos, 10.0, FALSE)
							sPropStruct.oiObject[iProp] = CREATE_OBJECT(g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].mn, g_FMMC_STRUCT_ENTITIES.sPlacedProp[iProp].vPos, FALSE, FALSE)
							SET_UP_FMMC_PROP_RC(sPropStruct.oiObject[iProp], iProp, TRUE) //I don't think this should be using this function...
						ENDIF
					ENDIF
				ENDIF
				
				IF DOES_ENTITY_EXIST(sPropStruct.oiObject[iProp])
					IF IS_THIS_MODEL_A_TRAP_PRESSURE_PAD(GET_ENTITY_MODEL(sPropStruct.oiObject[iProp]))
						PROCESS_ARENA_TRAP_PRESSUREPAD(sPropStruct.oiObject[iProp], iProp, sTrapInfo_Host, sTrapInfo_Local)
					ENDIF
				ENDIF
			ENDFOR	
			
			PROCESS_PUTTING_OUT_FIREPIT_FIRES(sTrapInfo_Local)
			PROCESS_PRELOOP_ARENA_TRAPS(sTrapInfo_Local)
			
			INT iDynoprop
			FOR iDynoprop = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfDynoProps -1
				IF DOES_ENTITY_EXIST(sDynoPropStruct.oiObject[iDynoprop])
					IF IS_MODEL_SPECIAL_RACES_DESTRUCTIBLE_PROP(g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].mn)
						IF VDIST2(g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].vPos, GET_ENTITY_COORDS(PLAYER_PED_ID(), FALSE)) >
						ciSPECIAL_RACES_DESTRUCTIBLE_PROP_RESPAWN_DISTANCE * ciSPECIAL_RACES_DESTRUCTIBLE_PROP_RESPAWN_DISTANCE
							IF HAS_OBJECT_BEEN_BROKEN(sDynoPropStruct.oiObject[iDynoprop])
								DELETE_OBJECT(sDynoPropStruct.oiObject[iDynoprop])
								CLEAR_AREA(g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].vPos, 10.0, FALSE)
								sDynoPropStruct.oiObject[iDynoprop] = CREATE_OBJECT(g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].mn, g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].vPos, FALSE, FALSE)
								SET_UP_FMMC_DYNOPROP_SP(sDynoPropStruct.oiObject[iDynoprop], iDynoprop, TRUE)
							ENDIF
						ENDIF
					ENDIF
					//Particle FX Override
					IF NOT IS_BIT_SET(iTestModeBitsetParticleOverride, PARTICLE_FX_OVERRIDE_BOX_PILE)
						IF g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].mn = INT_TO_ENUM(MODEL_NAMES, HASH("sr_prop_sr_boxpile_03"))
							REQUEST_NAMED_PTFX_ASSET("scr_sr_adversary")
							IF NOT HAS_NAMED_PTFX_ASSET_LOADED("scr_sr_adversary")			
								PRINTLN("[TEST_RACE_ACTIVE] Not loaded scr_sr_adversary effect asset yet")
							ELSE
								PRINTLN("[TEST_RACE_ACTIVE] Loaded scr_sr_adversary effect asset")
								PRINTLN("[TEST_RACE_ACTIVE] SET_PARTICLE_FX_OVERRIDE \"ent_dst_gen_cardboard\" with \"scr_sr_dst_cardboard\"")
								SET_PARTICLE_FX_OVERRIDE("ent_dst_gen_cardboard", "scr_sr_dst_cardboard")
								SET_BIT(iTestModeBitsetParticleOverride, PARTICLE_FX_OVERRIDE_BOX_PILE)
							ENDIF
						ENDIF
					ENDIF
					
					//SeaMine
					PROCESS_UGC_SEA_MINES(sDynoPropStruct.oiObject[iDynoprop], iDynoprop, TRUE, iSeamineBS)
					
					//Arena Traps
					PROCESS_ARENA_TRAPS(sDynoPropStruct.oiObject[iDynoprop], iDynoprop, TRUE, sTrapInfo_Host, sTrapInfo_Local)
					
					PROCESS_REMOVING_TARGETTABLE_FROM_DYNO_PROP(sDynoPropStruct.oiObject[iDynoprop])
				ELSE
					CLEANUP_TRAP(iDynoprop, sTrapInfo_Host, sTrapInfo_Local)
				ENDIF
			ENDFOR	
			
			
			#IF IS_DEBUG_BUILD
				IF bApplyPadChanges = TRUE					
					REPEAT g_FMMC_STRUCT_ENTITIES.iNumberOfProps i2
						INITIALIZE_SPEED_BOOST_PROPS(i2, sPropStruct.oiObject[i2])
					ENDREPEAT
					bApplyPadChanges = FALSE
				ENDIF
				DEBUG_SHOW_CHECKPOINT_INFO()
			#ENDIF
			
			IF g_VehicleRocketInfo.bIsCollected = TRUE
			OR g_VehicleBoostInfo.bCollected = TRUE
			OR g_VehicleGunInfo.bCollected = TRUE
				DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_HORN)
				SET_LOCAL_PLAYER_PERMITTED_TO_COLLECT_SPECIAL_PICKUPS(FALSE) //This will need changing for rocket model name
			ELSE
				SET_LOCAL_PLAYER_PERMITTED_TO_COLLECT_SPECIAL_PICKUPS(TRUE) //This will need changing for rocket model name
			ENDIF
			
			PROCESS_ZONES()
			
			PROCESS_ISLAND_BOUNDS()
			
			MAINTAIN_TIMES()	
			IF g_FMMC_STRUCT.iRaceMode = ciRACE_SUB_TYPE_GTA
				BLIP_PICKUPS_CREATOR(sWepStruct)
			ELSE
				DISABLE_VEHICLE_WEAPONS()
			ENDIF
			PLACE_STUNTJUMPS()
			DEAL_WITH_RESPAWNING()
			DEAL_WITH_ORIENTATION_SLOW_DOWN()
			
			IF MAINTAIN_TEST_CHECKPOINTS()					
				CLEAR_HELP()
				IF DOES_ENTITY_EXIST(PLAYER_PED_ID())
				AND NOT IS_PED_INJURED(PLAYER_PED_ID())
					SET_ENTITY_INVINCIBLE(PLAYER_PED_ID(), TRUE)
					SET_RACE_STATUS(TEST_RACE_END)
					STOP_CONTROL_SHAKE(PLAYER_CONTROL)
					IF NOT bTestStatBeenIncreased
						sCurrentVarsStruct.creationStats.iTimesTestedLoc++
						sCurrentVarsStruct.creationStats.bMadeAChange = FALSE
					ENDIF
					CHECK_FOR_END_CONDITIONS_MET(TRUE)
				ENDIF
	
		
			#IF IS_DEBUG_BUILD
				IF FMMC_IS_ROCKSTAR_DEV()
					IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_4)
						IF NOT IS_BIT_SET(iLocalBitSet, biSlipstreamActive)
							SET_BIT(iLocalBitSet, biSlipstreamActive)
							MODIFY_VEHICLE_TOP_SPEED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()),25)
							PRINT_HELP("FMMC_RC_SPON", 2000)
						ELSE
							CLEAR_BIT(iLocalBitSet, biSlipstreamActive)
							MODIFY_VEHICLE_TOP_SPEED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()),0)
							PRINT_HELP("FMMC_RC_SPOFF", 2000)
						ENDIF
					ENDIF
				ENDIF
			#ENDIF
			ENDIF
			PROCESS_TEST_MODE_VEHICLE_SWAP()
			PROCESS_TEST_MODE_VEHCILE_WARP()
			#IF IS_DEBUG_BUILD
			IF GET_COMMANDLINE_PARAM_EXISTS("sc_4391190Debug")
				PRINTLN("[4391190] - iCurrentCheckpnt: ", iCurrentCheckPoint)
			ENDIF
			#ENDIF
			PROCESS_DELUXO_SETTINGS(iCurrentCheckPoint, g_FMMC_STRUCT.iNumberOfCheckPoints, iVehicleMode_Deluxo, (sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY), bInstantTransform)
			PROCESS_STROMBERG_SETTING(iCurrentCheckPoint, g_FMMC_STRUCT.iNumberOfCheckPoints, iVehicleMode_Stromberg, (sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY), bInstantTransform)
			PROCESS_PICKUP_TICKER()
			PROCESS_TEST_TIMED_EXPLOSION_RACE()
		BREAK
		
		CASE TEST_RACE_END
		
			PRINTLN("[JJT] TEST_RACE_END")
			IF bTestStatBeenIncreased
				IF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION
					PRINTLN("[JJT] TEST_RACE_END - MENU_STATE_TEST_MISSION - setting bRaceTestPrimaryCompleted to true as they have completed a lap. iCurrentLap = ", iCurrentLap)
					sFMMCmenu.bRaceTestPrimaryCompleted = TRUE
					SET_BIT(g_FMMC_STRUCT.biTeamTestComplete, 0)
				ELIF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY
					PRINTLN("[JJT] TEST_RACE_END - MENU_STATE_TEST_MISSION_SECONDARY - setting bRaceTestSecondaryCompleted to true as they have completed a lap. iCurrentLap = ", iCurrentLap)
					sFMMCmenu.bRaceTestSecondaryCompleted = TRUE
					SET_BIT(g_FMMC_STRUCT.biTeamTestComplete, 1)
				ENDIF
			ENDIF
			
			DO_SAFE_FADE_OUT()
			
			IF IS_PC_VERSION() AND (bPCScriptedControlLoaded)
				SHUTDOWN_PC_SCRIPTED_CONTROLS()
				bPCScriptedControlLoaded = FALSE
			ENDIF
		
			REQUEST_ADDITIONAL_TEXT("FMMC", ODDJOB_TEXT_SLOT)
			
			SET_IN_ARENA_MODE(FALSE)
			SET_VEHICLE_COMBAT_MODE(FALSE)
			
			iVehicleExtrasBS = 0
			bKersEnabed = FALSE
			
			IF HAS_THIS_ADDITIONAL_TEXT_LOADED("FMMC", ODDJOB_TEXT_SLOT)
				DO_END_TEST_RACE_MENU()
			ENDIF
		BREAK
				
		CASE TEST_RACE_CLEANUP
		
			PRINTLN("[JJT] TEST_RACE_CLEANUP")			
			FOR iPtfx = 0 TO ciMAX_NUM_PLACEABLE_PTFX-1
				IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfx_LocalRaceCreatorTest[iPtfx])
					REMOVE_PARTICLE_FX(ptfx_LocalRaceCreatorTest[iPtfx], TRUE)
				ENDIF
			ENDFOR
			iPropPTFXCreated = 0
			
			CLEAN_UP_WAVE_CALMING_QUADS()
			CLEAN_UP_ZONES()
			iLocalTestBitset = 0
			RESET_NET_TIMER(tdVehicleBoostDelayTimer)
			
			IF bTestStatBeenIncreased
				IF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION
					PRINTLN("[JJT] TEST_RACE_CLEANUP - MENU_STATE_TEST_MISSION - setting bRaceTestPrimaryCompleted to true as they have completed a lap. iCurrentLap = ", iCurrentLap)
					sFMMCmenu.bRaceTestPrimaryCompleted = TRUE
					SET_BIT(g_FMMC_STRUCT.biTeamTestComplete, 0)
				ELIF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY
					PRINTLN("[JJT] TEST_RACE_CLEANUP - MENU_STATE_TEST_MISSION_SECONDARY - setting bRaceTestSecondaryCompleted to true as they have completed a lap. iCurrentLap = ", iCurrentLap)
					sFMMCmenu.bRaceTestSecondaryCompleted = TRUE
					SET_BIT(g_FMMC_STRUCT.biTeamTestComplete, 1)
				ENDIF
			ENDIF
			mnLastTransform = DUMMY_MODEL_FOR_SCRIPT	
			SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, TRUE)
			bSwappedOnFoot = FALSE
			#IF IS_DEBUG_BUILD
			IF GET_COMMANDLINE_PARAM_EXISTS("sc_4391190Debug")
				PRINTLN("[4391190] - bSwappedOnFoot - FALSE 2 iCurrentCheckpoint: ", iCurrentCheckpoint, " Prev CP: ", iCurrentCheckpoint-1)
			ENDIF
			bDebugShowCheckpointInfo = FALSE
			#ENDIF
			IF NOT IS_SCREEN_FADED_OUT()
				DO_SCREEN_FADE_OUT(0)
			ENDIF
			SET_MOBILE_PHONE_RADIO_STATE(FALSE)
			SET_RADIO_TO_STATION_INDEX(255)
			
			IF IS_THIS_TRANSFORM_INFERNO()
				TRIGGER_MUSIC_EVENT("SMG_MP_MUSIC_STOP")
			ELSE
				TRIGGER_MUSIC_EVENT("MP_MC_STOP")
			ENDIF
			
			//DO_SAFE_FADE_OUT()
			sCurrentVarsStruct.iEntityCreationStatus = STAGE_DEAL_WITH_RECREATING_MISSION
			SET_RACE_STATUS(TEST_RACE_INIT)
			g_VehicleBoostInfo.bCollected = FALSE
			g_VehicleRocketInfo.bIsCollected = FALSE
			g_VehicleGunInfo.bCollected = FALSE
			
			IF NOT sFMMCmenu.bPreviewHiddenFixtures
				CLEANUP_HIDE_PROPS()
			ENDIF
			
			SET_VEHICLE_USE_BOOST_BUTTON_FOR_WHEEL_RETRACT(FALSE)
			
			IF ANIMPOSTFX_IS_RUNNING("CrossLine")
				PRINTLN("Ending PTFX 'CrossLine' because the test is ending")
				ANIMPOSTFX_STOP("CrossLine")
				ANIMPOSTFX_PLAY("CrossLineOut", 0, FALSE)
			ENDIF
			
			FOR i = 0 TO ciMAX_NUM_ALARM_PROPS-1
				PRINTLN("RACE TEST CLEANUP iStuntAlarmSoundIDs[",i,"] = ", iStuntAlarmSoundIDs[i])
				iStuntAlarmLinkedPropIDs[i] = -1
				IF iStuntAlarmSoundIDs[i] >= 0
					STOP_SOUND(iStuntAlarmSoundIDs[i])
					RELEASE_SOUND_ID(iStuntAlarmSoundIDs[i])
					iStuntAlarmSoundIDs[i] = -1
				ENDIF
			ENDFOR
			
			FOR i = 0 TO ciMAX_PTFX - 1
				IF DOES_PARTICLE_FX_LOOPED_EXIST( ptfxRaceTriggerPTFX[i] )
					REMOVE_PARTICLE_FX(ptfxRaceTriggerPTFX[i])
				ENDIF
			ENDFOR
			
			IF DOES_PARTICLE_FX_LOOPED_EXIST(sVehicleSwap.ptfxID) 
				STOP_PARTICLE_FX_LOOPED(sVehicleSwap.ptfxID, FALSE)
				PRINTLN("[JS][VehSwap] PTFX Stopped (Creator 1)")
			ENDIF
			
			IF IS_PC_VERSION() AND (bPCScriptedControlLoaded)
				SHUTDOWN_PC_SCRIPTED_CONTROLS()
				bPCScriptedControlLoaded = FALSE
			ENDIF
			SET_OVERRIDE_WEATHER("CLEAR")
			SET_STORE_ENABLED(TRUE) 
			ANIMPOSTFX_STOP("MP_race_crash")
			iResetState = RESET_STATE_FADE
			
			//Particle FX Override Cleanup
			IF IS_BIT_SET(iTestModeBitsetParticleOverride, PARTICLE_FX_OVERRIDE_BOX_PILE)
				PRINTLN("[TEST_RACE_CLEANUP] RESET_PARTICLE_FX_OVERRIDE \"ent_dst_gen_cardboard\"")
				RESET_PARTICLE_FX_OVERRIDE("ent_dst_gen_cardboard")
				CLEAR_BIT(iTestModeBitsetParticleOverride, PARTICLE_FX_OVERRIDE_BOX_PILE)
			ENDIF
			
			mnTemp = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
			IF mnRaceCar != mnTemp
				mnRaceCar = mnTemp
				PRINTLN(" - 10 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
				REQUEST_MODEL(mnTemp)
			ENDIF
			SET_LOCAL_PLAYER_AS_GHOST(FALSE, TRUE)
			IF iSprintSoundID > -1
				IF NOT HAS_SOUND_FINISHED(iSprintSoundID)
					STOP_SOUND(iSprintSoundID)
				ENDIF
			ENDIF
			CLEANUP_RACE_BEAST_MODE()
			REMOVE_PARTICLE_FX_FROM_ENTITY(PLAYER_PED_ID())
			
			IF IS_OPEN_WHEEL_RACE()
				IF HAS_SCALEFORM_MOVIE_LOADED(sOpenWheelUI.eOWVehHealthMovie)
					PRINTLN("RACE - Cleanup - Unloading sOpenWheelUI.eOWVehHealthMovie")
					SET_SCALEFORM_MOVIE_AS_NO_LONGER_NEEDED(sOpenWheelUI.eOWVehHealthMovie)
				ENDIF
				OPEN_WHEEL_UI_INFO sBlankOWUI
				sOpenWheelUI = sBlankOWUI
				
			ENDIF
			CLEANUP_PURSUIT_RACE_TEST()
			CLEAR_UNITS_RUNTIME_STRUCT(sUnitRuntime)
		BREAK
		
		CASE TEST_RACE_RESTART
			PRINTLN("[JJT] RACE TEST RESTART")
			
			FOR iPtfx = 0 TO ciMAX_NUM_PLACEABLE_PTFX-1
				IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfx_LocalRaceCreatorTest[iPtfx])
					REMOVE_PARTICLE_FX(ptfx_LocalRaceCreatorTest[iPtfx], TRUE)
				ENDIF
			ENDFOR
			iPropPTFXCreated = 0
			
			iLocalTestBitset = 0
			RESET_NET_TIMER(tdVehicleBoostDelayTimer)
			
			FOR i = 0 TO ciMAX_NUM_ALARM_PROPS-1
				PRINTLN("[JJT] RACE TEST RESTART iStuntAlarmSoundIDs[",i,"] = ", iStuntAlarmSoundIDs[i])
				iStuntAlarmLinkedPropIDs[i] = -1
				IF iStuntAlarmSoundIDs[i] >= 0
					STOP_SOUND(iStuntAlarmSoundIDs[i])
					RELEASE_SOUND_ID(iStuntAlarmSoundIDs[i])
					iStuntAlarmSoundIDs[i] = -1
				ENDIF
			ENDFOR
			mnLastTransform = DUMMY_MODEL_FOR_SCRIPT	
			IF bTestStatBeenIncreased
				IF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION
					PRINTLN("[JJT] TEST_RACE_RESTART - MENU_STATE_TEST_MISSION - setting bRaceTestPrimaryCompleted to true as they have completed a lap")
					sFMMCmenu.bRaceTestPrimaryCompleted = TRUE
					SET_BIT(g_FMMC_STRUCT.biTeamTestComplete, 0)
				ELIF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY
					PRINTLN("[JJT] TEST_RACE_RESTART - MENU_STATE_TEST_MISSION_SECONDARY - setting bRaceTestSecondaryCompleted to true as they have completed a lap")
					sFMMCmenu.bRaceTestSecondaryCompleted = TRUE
					SET_BIT(g_FMMC_STRUCT.biTeamTestComplete, 1)
				ENDIF
			ENDIF
			bSwappedOnFoot = FALSE
			#IF IS_DEBUG_BUILD
			IF GET_COMMANDLINE_PARAM_EXISTS("sc_4391190Debug")
				PRINTLN("[4391190] - bSwappedOnFoot - FALSE 1 iCurrentCheckpoint: ", iCurrentCheckpoint, " Prev CP: ", iCurrentCheckpoint-1)
			ENDIF
			#ENDIF
			mnTemp = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
			IF mnRaceCar != mnTemp
				mnRaceCar = mnTemp
				PRINTLN(" - 9 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
				REQUEST_MODEL(mnTemp)
			ENDIF
			SET_LOCAL_PLAYER_AS_GHOST(FALSE, TRUE)
			IF iSprintSoundID > -1
				IF NOT HAS_SOUND_FINISHED(iSprintSoundID)
					STOP_SOUND(iSprintSoundID)
				ENDIF
			ENDIF
			CLEANUP_RACE_BEAST_MODE()
			REMOVE_PARTICLE_FX_FROM_ENTITY(PLAYER_PED_ID())
			IF IS_SCREEN_FADED_OUT()
				TEST_INIT_STUFF()
				REMOVE_CHECKPOINTS()
				g_VehicleBoostInfo.bCollected = FALSE
				g_VehicleRocketInfo.bIsCollected = FALSE
				g_VehicleGunInfo.bCollected = FALSE
				sCurrentVarsStruct.iRaceStatus = TEST_RACE_INIT	
				bRestartingRaceTest = TRUE
				iResetState = RESET_STATE_FADE		
			ENDIF
			IF NOT IS_SCREEN_FADED_OUT()
				DO_SCREEN_FADE_OUT(0)
			ENDIF
			IF IS_OPEN_WHEEL_RACE()
				IF HAS_SCALEFORM_MOVIE_LOADED(sOpenWheelUI.eOWVehHealthMovie)
					PRINTLN("RACE - Cleanup - Unloading sOpenWheelUI.eOWVehHealthMovie")
					SET_SCALEFORM_MOVIE_AS_NO_LONGER_NEEDED(sOpenWheelUI.eOWVehHealthMovie)
				ENDIF
				OPEN_WHEEL_UI_INFO sBlankOWUI
				sOpenWheelUI = sBlankOWUI
			ENDIF
			CLEANUP_PURSUIT_RACE_TEST()
			CLEAR_UNITS_RUNTIME_STRUCT(sUnitRuntime)
		BREAK
	
	ENDSWITCH
	
	IF NOT IS_PAUSE_MENU_ACTIVE()
		IF sCurrentVarsStruct.iRaceStatus = TEST_RACE_ACTIVE
		
			BOOL bIsTopMenu = sFMMCmenu.sActiveMenu != eFmmc_RACE_CREATOR_RECORDINGS
			
			IF USING_EXTRA_ON_GROUND_MENU(sFMMCdata, sFMMCmenu)
				IF sFMMCmenu.sActiveMenu != eFmmc_ON_GROUND_RACE_OPTIONS
					bIsTopMenu = FALSE
				ELSE
					sFMMCmenu.sMenuBack = eFmmc_Null_item
					bIsTopMenu = TRUE
				ENDIF
			ENDIF
			
			
			IF SHOULD_MENU_BE_DRAWN(sFMMCData, sFMMCMenu, sCurrentVarsStruct, menuScrollController,2, bIsTopMenu, bShowMenu)
			AND NOT FMMC_PROCESS_ENTITY_LIST_MENU(sFMMCMenu, sFMMCData, sCurrentVarsStruct)	
			
				SET_INSTRUCTIONAL_BUTTONS_UNDER_HUD_THIS_FRAME(2) //This is temp to see if HUD moves up when menu is open - May need removing.
				FMMC_DO_MENU_ACTIONS(	RETURN_CIRCLE_MENU_SELECTIONS(),
										sCurrentVarsStruct, sFMMCmenu, 
										sFMMCData, sFMMCendStage, sHCS)
				
//				IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL)
//					IF sFMMCmenu.sActiveMenu != eFmmc_RACE_CREATOR_RECORDINGS
//						CLEAR_BIT(sFMMCdata.iBitSet, bResetMenu)
//					ENDIF
//				ENDIF
				
				bShowMenuHighlight = TRUE
			ENDIF
			IF sCurrentVarsStruct.bResetUpHelp
				RESET_UP_BUTTON_HELP()
				sCurrentVarsStruct.bResetUpHelp  = FALSE
			ENDIF
		ENDIF
	ENDIF
	
ENDPROC

FUNC BOOL RESET_THE_MISSION_UP_SAFELY()

	INT i

	SWITCH iResetState
		CASE RESET_STATE_FADE
			PRINTLN("RESET_STATE_FADE")			
			
			iResetState = RESET_STATE_CLEAR
			
			IF bOnGroundBeforeTest = FALSE
				IF NOT IS_PED_INJURED(PLAYER_PED_ID())
					CLEAR_PED_TASKS_IMMEDIATELY(PLAYER_PED_ID())				
					SET_PED_CAN_BE_KNOCKED_OFF_VEHICLE(PLAYER_PED_ID(), KNOCKOFFVEHICLE_DEFAULT)
					SET_PED_CONFIG_FLAG(PLAYER_PED_ID(), PCF_WillFlyThroughWindscreen, FALSE)	
				ENDIF
				CLEAR_BIT(sFMMCdata.iBitSet, bCameraActive)
				PRINTLN("CLEAR_BIT(sFMMCdata.iBitSet, bCameraActive) GO BACK TO CAMERA")
			ELSE
				SET_BIT(sFMMCdata.iBitSet, bCameraActive)	
				PRINTLN("SET_BIT(sFMMCdata.iBitSet, bCameraActive) GO BACK TO GROUND")
			ENDIF
			SWAP_CAMERAS(sCamData, sFMMCdata, sFMMCMenu, sCurrentVarsStruct, FALSE, FALSE, FALSE, TRUE)
			SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, TRUE)
			
			DETACH_ENTITY(PLAYER_PED_ID())
			FREEZE_ENTITY_POSITION(PLAYER_PED_ID(), TRUE)	
						
			RESET_INVISIBLE_OBJECT_POSITIONS(sInvisibleObjects)
			
		BREAK
		
		CASE RESET_STATE_CLEAR
			PRINTLN("RESET_STATE_CLEAR")		
			
			REMOVE_PROP_SPEED_ZONES(iPropSpeedZones)
			
			FMMC_REMOVE_ALL_PROPS(sPropStruct, FALSE)
			FMMC_REMOVE_ALL_DYNOPROPS(sDynoPropStruct, FALSE, sObjStruct)
			FMMC_REMOVE_ALL_WEAPONS(sWepStruct, FALSE)
			FMMC_REMOVE_ALL_UNITS(sUnitStruct, FALSE)
			
			IF DOES_BLIP_EXIST(sStartEndBlips.biStart)
				REMOVE_BLIP(sStartEndBlips.biStart)
			ENDIF							
			IF sStartEndBlips.ciStartType != NULL
				DELETE_CHECKPOINT(sStartEndBlips.ciStartType)
				sStartEndBlips.ciStartType = NULL
			ENDIF
			
			DISABLE_STUNT_JUMP_SET(ciUGC_PLAYER_SJS_GROUP)
			
			FOR i = 0 TO (g_FMMC_STRUCT.iNumberOfSj -1)
				IF IS_BIT_SET(sCurrentVarsStruct.iStuntJumpBitSet, i)
					CLEAR_BIT(sCurrentVarsStruct.iStuntJumpBitSet, i)
					DELETE_STUNT_JUMP(sCurrentVarsStruct.sjsID[i])
				ENDIF
			ENDFOR
			
			DELETE_BLIPS_AND_CHECKPOINTS()
			
			IF bOnGroundBeforeTest = FALSE
				DELETE_STARTING_GRID_VEHICLES()
			ENDIF
					
			iCurrentLap = 0
			iCountdownTimer = 0 
			
			REMOVE_CHECKPOINTS()
						
			RESET_PLACED_PROP_ARRAY()
			
			SETUP_FMMC_SCRIPT(sFMMCMenu, sHCS, sCurrentVarsStruct, TRUE)
			iResetState = RESET_STATE_WEAPONS
		BREAK
		
		CASE RESET_STATE_WEAPONS
			PRINTLN("RESET_STATE_WEAPONS")
			IF CREATE_ALL_CURRENT_PICKUPS(sWepStruct, FALSE, sCurrentVarsStruct)
				iResetState = RESET_STATE_PROPS
			ENDIF
		BREAK
		
		CASE RESET_STATE_PROPS
			IF CREATE_ALL_CREATOR_PROPS(sPropStruct,iPropModelTimers, DEFAULT, TRUE)
				iResetState = RESET_STATE_DYNOPROPS
			ENDIF
		BREAK
		
		CASE RESET_STATE_DYNOPROPS
			IF CREATE_ALL_CREATOR_DYNOPROPS(sDynoPropStruct)
				iResetState = RESET_STATE_UNITS
			ENDIF
		BREAK
		
		CASE RESET_STATE_UNITS
			PRINTLN("RESET_STATE_UNITS")
			IF CREATE_ALL_PLACED_UNITS(sUnitStruct.sEntities)
				PRINTLN("RESET_STATE_UNITS - Moving to RESET_STATE_OTHER")
				iResetState = RESET_STATE_OTHER
			ENDIF
		BREAK
		
		CASE RESET_STATE_OTHER
			
			REQUEST_STREAMED_TEXTURE_DICT("MPMissMarkers256")
			IF HAS_STREAMED_TEXTURE_DICT_LOADED("MPMissMarkers256")
				
				IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
					FOR i = 0 TO g_FMMC_STRUCT.iNumberOfCheckPoints-1
						PRINTLN("[LH][ORIG] Checking Checkpoint ",i," sitting at position ", g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckpoint)
						IF IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[i].vCheckpoint)
							PRINTLN("[LH][ORIG] DELETING CHECKPOINT AT ORIGIN!")
							DELETE_A_CHECK_POINT(i)
						ENDIF
					ENDFOR
				ENDIF
				
				INT iMissionType
				IF IS_GROUND_RACE_CREATOR()
					iMissionType = 0
				ELIF IS_BOAT_RACE_CREATOR()
					iMissionType = 1
				ELSE
					iMissionType = 2
				ENDIF
				
				HAS_PATCHED_START_LOGO_STATE_SWAPPED(TRUE, iMissionType)
				
				g_FMMC_STRUCT.iContactChar = CONVERT_CHARACTER_INT_TO_MENU_OPTION(g_FMMC_STRUCT.iContactCharEnum)
				
				if NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartPos)					
					CREATE_TRIGGER_BLIP_AND_CORONA_WITH_DECAL(sStartEndBlips.biStart, sHCS.hcStartCoronaColour, sStartEndBlips.ciStartType)
					SET_MENU_BITS_TRIGGER_PLACED()
				ENDIF
				
				IF g_FMMC_STRUCT.iVehicleModel = 99
					PRINTLN("CLEAR ALL THE CLASS BITS, THIS IS A JET RACE")
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_INDUSTRIAL)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_UTILITY)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_VANS)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SUPER)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SPORTS)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_COUPES)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_MUSCLE)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SEDANS)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_CLASSICS)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SUV)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_COMPACTS)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_OFF_ROAD)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_BIKES)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_CYCLES)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SPECIAL)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_WEAPONISED)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_CONTENDER)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_OPEN_WHEEL)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_GOKART)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_TUNER)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW_T1)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW_T2)
					SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW_T3)
					
					SET_BIT(g_FMMC_STRUCT.iRaceClassBitSet, FMMC_VEHICLE_CLASS_PLANE)
				ENDIF
				
				iResetState = RESET_STATE_FINISH
			
			ENDIF
		BREAK
		CASE RESET_STATE_FINISH
			IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
				PRINTLN("RESET_STATE_FINISH: MAKE_START_GRID_VEHICLES")
				IF MAKE_START_GRID_VEHICLES(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, g_FMMC_STRUCT.fRaceStartHeading, TRUE, TRUE)
					iResetState = RESET_STATE_FADE				
					RETURN TRUE
				ENDIF
			ELSE
				iResetState = RESET_STATE_FADE				
				RETURN TRUE
			ENDIF
		BREAK
	ENDSWITCH
	RETURN FALSE
ENDFUNC

/// PURPOSE:
///    Used to set the initial Default Vehicle and Class
PROC SET_INITIAL_VEHICLE_MODEL()
	IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_STANDARD
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_P2P
		SET_RACE_CLASS(FMMC_VEHICLE_CLASS_SPORTS)
	ENDIF
	
	IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_STUNT
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_STUNT_P2P
		IF IS_SPECIAL_VEHICLE_RACE()
			SET_RACE_CLASS(FMMC_VEHICLE_CLASS_SPECIAL)
		ELSE
			SET_RACE_CLASS(FMMC_VEHICLE_CLASS_SPORTS)
		ENDIF
	ENDIF
	
	IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_TARGET
	OR g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_TARGET_P2P
		SET_RACE_CLASS(FMMC_VEHICLE_CLASS_WEAPONISED)
	ENDIF
	
	IF IS_AIR_RACE_CREATOR()
		SET_RACE_CLASS(FMMC_VEHICLE_CLASS_PLANE)
		g_FMMC_STRUCT.iVehicleModel = 5 //stunt
	ENDIF
	
	IF IS_THIS_DESTRUCTION_DERBY_RACE_TYPE()
		SET_RACE_CLASS(FMMC_VEHICLE_CLASS_WEAPONISED)
	ENDIF
	
	IF  g_FMMC_STRUCT.iRaceClass = -1
    AND  g_FMMC_STRUCT.iVehicleModel = -1
		SET_RACE_CLASS(0)
		g_FMMC_STRUCT.iVehicleModel = 0
		mnRaceCar = GET_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(0, 0)
		PRINTLN(" - 8 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
	ELIF g_FMMC_STRUCT.iVehicleModel = -1
		g_FMMC_STRUCT.iVehicleModel = 0
		mnRaceCar = GET_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(g_FMMC_STRUCT.iRaceClass, 0)   
		PRINTLN(" - 7 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
	ELSE
		mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
		PRINTLN(" - 6 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
	ENDIF
	
	IF IS_GROUND_RACE_CREATOR()
		bIsGroundRace = TRUE
	ELIF IS_BOAT_RACE_CREATOR()
		bIsGroundRace = FALSE
	ELIF IS_AIR_RACE_CREATOR()
		bIsGroundRace = FALSE
		sFMMCmenu.fCreationHeightIncrease = 0.0
		fZMin = 10.0
	ENDIF
	
	IF mnRaceCar = DUMMY_MODEL_FOR_SCRIPT
		PRINTLN(" mnRaceCar IS A DUMMY MODEL ")
		mnRaceCar = NINEF
	ENDIF

	REQUEST_MODEL(mnRaceCar)
	
	g_FMMC_STRUCT.iOldRaceClass = g_FMMC_STRUCT.iRaceClass
	
ENDPROC

//For setting genric cloud data used in other controllers for races
PROC SET_DEFAULTS_FOR_NEW_RACE()
	IF NOT IS_STRING_NULL_OR_EMPTY(g_FMMC_STRUCT.tl63MissionName)
		EXIT
	ENDIF
	
	g_FMMC_STRUCT.iAudioScore = AUDIO_OFF
ENDPROC

//////////////////////////////     Pre game         //////////////////////////////
PROC PROCESS_PRE_GAME()

	INT iLoop
	
	IF NOT HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator)
		SET_RACE_TYPE(FMMC_RACE_TYPE_STANDARD)
	ENDIF
	CLEAR_BIT_ALERT(sFMMCmenu)
	//Set up script
	SETUP_FMMC_SCRIPT(sFMMCMenu, sHCS, sCurrentVarsStruct)
	
	g_FMMC_STRUCT.tl63MissionName = ""
	g_FMMC_STRUCT.tl63MissionDecription[0] = ""
	
	//So starting grid is selected
	sCurrentVarsStruct.iSubOptionStatus = FMMC_SUB_DEFAULT
	
	//So the camera is active
	SET_BIT(sFMMCdata.iBitSet, bCameraActive)
	
	SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_OPTIONS)
	SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_CREATOR)
	SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_SAVE)
	SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_RADIO)
	SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_EXIT)
	
	SET_BIT(g_FMMC_STRUCT.iOptionsMenuBitSet, ciVOTING_ENABLED)
	
	//Set starting menu bits so they are all active to start
	SET_LONG_BIT(sFMMCMenu.iBitActive, TRIG_MENU_ITEM_RACE)	//~s~Drop a check point.
	SET_LONG_BIT(sFMMCMenu.iBitActive, MAP_MENU_ITEM_RACE)	//~s~Display map
	SET_LONG_BIT(sFMMCMenu.iBitActive, FIN_MENU_ITEM_RACE)
	
	//Please remove bit 32 from this if you add to this.
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_NAME)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_DESCRIPTION)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_TAGS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_PHOTO)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_NO_PLAYERS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_TYPE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_ROUTE_TYPE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_NO_LAPS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_LOBBY_OPTIONS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_FORCE_CAMERA)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_CLASS_CHOOSE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_VEHICLE_CLASS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_DEFAULT_VEHICLE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_ARENA_VARIATIONS)
	//SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_PHONE_CONTACT)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_POLICE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_BG_MUSIC)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_AUDIO_MUSIC)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_RADIO)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_CAM_TRIGGER)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_AI_DENISTY)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_SWITCH_TYPE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_TRANSFORM_VEHICLES)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_PATH_RECORDING)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_AMBIENT_OPTIONS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_CUSTOM_VEHICLES)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_ALLOW_LECTRO_BOOST)
	//Please remove bit 32 from this if you add to this.
	
	IF NOT g_sMPTunables.bDisable_Stunt_RP_Bonus
		IF IS_GROUND_RACE_CREATOR()
			SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_STUNT_RP_BONUS)
		ELSE
			CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_STUNT_RP_BONUS)
		ENDIF
	ELSE
		CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_STUNT_RP_BONUS)
	ENDIF
	
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_GHOST_AT_START_OF_RACE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_ANTI_GRIEF_GHOSTING)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_DISABLE_CATCHUP)
	
	IF IS_GROUND_RACE_CREATOR()
		SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_GRID_TYPE) // Only allow different grid sizes for ground race
	ELSE
		CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_GRID_TYPE)
	ENDIF
	
	//Start the checkpoint menu on regular checkpoints
	SET_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
	
	SET_LONG_BIT(sFMMCMenu.iBitActive, WEP_MENU_ITEM_CYCL) //-- Cycle points option in checkpoints.
	SET_LONG_BIT(sFMMCMenu.iBitActive, CHP_MENU_ITEM_CYCL) //-- Cycle points option in checkpoints.
	SET_LONG_BIT(sFMMCMenu.iBitActive, CHP_MENU_ITEM_ADDCP) //-- Add Checkpoint option in Checkpoint menu
	SET_LONG_BIT(sFMMCMenu.iBitActive, STU_MENU_ITEM_STR) //--Stunt jump start point selection.		
	
	FMMC_SET_INTIAL_MISSION_OPTION_VALUES()
	
	INITIALISE_MODEL_ARRAYS(sPedStruct,	sWepStruct, sObjStruct, sFMMCmenu, FALSE)
	
	//Set the creation type to be a race
	sFMMCmenu.iScriptCreationType = SCRIPT_CREATION_TYPE_RACE
	
	tutRaceCreator.bDisabled = FALSE // Controls initial tutorial status - On / Off.
	
	g_FMMC_STRUCT.bIsPremiumRace                	= FALSE
	
	SET_PLAYER_SELECTING_DLC_VEHICLE(IS_TARGET_ASSAULT_RACE() OR IS_PUBLIC_ARENA_CREATOR())
	
	bSwitchingCam					=	FALSE //Used for jumping between checkpoints
	
	SET_GRID_LENGTH(0.0)
	SET_GRID_WIDTH(0.0)
	
	IF g_bFMMC_TutorialSelectedFromMpSkyMenu 
		#IF IS_DEBUG_BUILD PRINT_TUT_STRING("g_bFMMC_TutorialSelectedFromMpSkyMenu is set!") #ENDIF
		tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_INIT
		tutRaceCreator.bDisabled = FALSE
		tutRaceCreator.iRaceTutorialBitset = 0
		SET_BIT(tutRaceCreator.iRaceTutorialBitset, biRT_PLayerWantsToDoTurtorial)
		g_bFMMC_TutorialSelectedFromMpSkyMenu = FALSE
	ENDIF
	
	g_FMMC_STRUCT.iNumLaps = 1	
	
	g_FMMC_STRUCT.iNumParticipants = 6
	
	SET_CREATOR_MENU_SELECTION(sFMMCmenu, 0)
	
	sFMMCmenu.fCurrentCheckpointScale = 1.0
	sFMMCmenu.iCurrentCheckpointBitset = 0
	sFMMCmenu.iCheckpointWrongWayTime = -1
	sFMMCmenu.iCurrentCheckpointPassState = -1
	sFMMCmenu.iCurrentCheckpointTransform = -1
	
	sFMMCmenu.vCurrentCheckpointArrowDirectionOverride = <<0.0, 0.0, 0.0>>
	sFMMCmenu.vCurrentCheckpointArrowDirectionOverrideSecondary = <<0.0, 0.0, 0.0>>
	
	IF NOT IS_PED_INJURED(PLAYER_PED_ID())
		SET_ENTITY_VISIBLE(PLAYER_PED_ID(), FALSE)
		SET_ENTITY_INVINCIBLE(PLAYER_PED_ID(), TRUE)
		SET_ENTITY_PROOFS(PLAYER_PED_ID(), TRUE, TRUE, TRUE, TRUE, TRUE)
		SET_PED_CONFIG_FLAG(PLAYER_PED_ID(),PCF_WillFlyThroughWindscreen,FALSE)
	ENDIF
		
	ENABLE_DISPATCH_SERVICE(DT_FIRE_DEPARTMENT, FALSE)
	ENABLE_DISPATCH_SERVICE(DT_AMBULANCE_DEPARTMENT, FALSE)
	POLICE_ACTIVE(FALSE)
	
	g_FMMC_STRUCT.tl63MissionName = ""
	
	SET_ACTIVE_MENU(sFMMCMenu, eFmmc_TOP_MENU)
	
	g_FMMC_STRUCT.iTriathlonTransition1 = -1 //*TEMP - TO MAKE TRIATHOLON
	g_FMMC_STRUCT.iTriathlonTransition2 = -1
	
	g_FMMC_STRUCT.iMusic = GET_RANDOM_INT_IN_RANGE(0, ciRC_MAX_TYPE_RACE_RADIO)
	STRING sTempRadio
	sTempRadio = GET_RADIO_STATION_NAME(g_FMMC_STRUCT.iMusic)
	g_FMMC_STRUCT.iMusic = GET_HASH_KEY(sTempRadio)
	
	SET_CREATOR_AUDIO(TRUE, FALSE)
 	
	IF NOT IS_SPECIAL_VEHICLE_RACE()
		MODEL_NAMES mnDLCVeh
		INT iClass
		REPEAT FMMC_VEHICLE_CLASS_MAX+ciVEHICLE_CLASS_MAX_OFFSET iClass
			REPEAT GET_SELECTION_MAX_DLC_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, iClass, FALSE, FALSE, TRUE) iLoop
				mnDLCVeh = GET_VALID_DLC_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(iClass, iLoop, g_FMMC_STRUCT.iRaceType)
				
				IF mnDLCVeh != DUMMY_MODEL_FOR_SCRIPT
				AND IS_MODEL_A_VEHICLE(mnDLCVeh)
				AND NOT IS_FAKE_DLC_VEHICLE(mnDLCVeh)
					IF iClass = FMMC_VEHICLE_CLASS_SPECIAL
					AND iLoop > 0
						PRINTLN("Setting first vehicle in FMMC_VEHICLE_CLASS_SPECIAL class")
					ELSE
						PRINTLN("Turning on vehicle! Class: ", iClass, " || Veh: ", iLoop)
						SET_BIT(g_FMMC_STRUCT.iAvailDLCVehicleBS[iClass][GET_LONG_BITSET_INDEX(iLoop)], GET_LONG_BITSET_BIT(iLoop))
					ENDIF
				ENDIF
			ENDREPEAT
		ENDREPEAT
	ELSE
		PRINTLN("Not ticking vehicle available boxes due to this being a Special Vehicle race")
	ENDIF
	
	GENERATE_VEHICLE_STATS_FOR_ALL_VEHICLE_CLASSES(sVehStats)
	
	SET_INITIAL_VEHICLE_MODEL()
	DELETE_BLIPS_AND_CHECKPOINTS()
	
	IF ARE_STUNT_PROPS_AND_FEATURES_ALLOWED()
		//Changing the default prop library for the Race Creator
		IF IS_AIR_RACE(g_FMMC_STRUCT.iRaceType)
			sFMMCmenu.iPropLibrary = PROP_LIBRARY_STUNT_AIR_TUBES
		ELIF IS_TARGET_ASSAULT_RACE()
			sFMMCmenu.iPropLibrary = PROP_LIBRARY_TARGET_ASSAULT
		ELSE
			sFMMCmenu.iPropLibrary = PROP_LIBRARY_STUNT_TRACK
		ENDIF
	ENDIF
	
	FOR iLoop = 0 TO PROP_LIBRARY_MAX_ITEMS-1
		sFMMCmenu.iNumberOfPropsInLibrary[iLoop] = -1
	ENDFOR
	CLEAR_CACHED_AVAILABLE_VEHICLE_COUNTS()
	
	sFMMCmenu.vDeletedPropBoxMax = EMPTY_VEC()
	sFMMCmenu.vDeletedPropBoxMin = EMPTY_VEC()
	
	IF CONTENT_IS_USING_ARENA()
	OR IS_PUBLIC_ARENA_CREATOR()
		INIT_UGC_ARENA_PREGAME(sTrapInfo_Local)
	ENDIF
	
	// Defualt to on. url:bugstar:5125967
	IF FMMC_IS_ROCKSTAR_DEV()
		SET_BIT(g_FMMC_STRUCT.iOptionsMenuBitSetEighteen, ciOptionsBS18_NEVER_FORCE_STUNT_GRID)
	ENDIF
	
	g_iMyRaceTyresSelection = 0
	
	sFMMCMenu.sMenuZone.iType = ciFMMC_ZONE_TYPE__WATER_DAMPENING
	
	SET_DEFAULTS_FOR_NEW_RACE()
	
	sFMMCmenu.iSelectedTeam = 0
	
	RESET_PLACED_PROP_ARRAY()
	
ENDPROC

PROC DEAL_WITH_SELECTING_TRIGGER_LOCATION()
	
	INT iMissionType
	IF IS_GROUND_RACE_CREATOR()
		iMissionType = 0
	ELIF IS_BOAT_RACE_CREATOR()
		iMissionType = 1
	ELSE
		iMissionType = 2
	ENDIF
	
	IF DO_TRIGGER_CREATION(sFMMCmenu, sCurrentVarsStruct, sFMMCdata, sStartEndBlips.biStart, sHCS.hcStartCoronaColour,sStartEndBlips.ciStartType, sFMMCendStage, iTriggerCreationStage, iMissionType)	
		IF HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator)
			SET_MENU_BITS_TRIGGER_PLACED()
		ENDIF
	ENDIF
ENDPROC

PROC UPDATE_PLAYER_CAR()
	
	IF mnRaceCar != GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
	AND sCurrentVarsStruct.iMenuState != MENU_STATE_LOADING_AREA
		mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
		PRINTLN(" - 5 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
		//DO_SAFE_FADE_OUT()
		IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
			IF NOT IS_SCREEN_FADED_OUT() AND NOT IS_SCREEN_FADING_OUT()
				DO_SCREEN_FADE_OUT(500)
			ENDIF
		ENDIF
		bKeepCamAngle = TRUE
		sCurrentVarsStruct.iMenuState = MENU_STATE_LOADING_AREA
	ENDIF
	
ENDPROC

PROC SET_RACE_SUBTYPE()
	IF IS_THIS_RACE_THIS_VEHICLE_CLASS_ONLY(FMMC_VEHICLE_CLASS_TUNER)
	AND FMMC_IS_ROCKSTAR_DEV()
		g_FMMC_STRUCT.iMissionSubType = FMMC_RACE_SUBTYPE_TUNER_RACE
	ELSE
		g_FMMC_STRUCT.iMissionSubType = 0
	ENDIF
	PRINTLN("SET_RACE_SUBTYPE - Setting g_FMMC_STRUCT.iMissionSubType to ", g_FMMC_STRUCT.iMissionSubType)
ENDPROC

PROC CHECK_FOR_TRANSFORM_CHECKPOINTS(BOOL bAggressiveCheck = FALSE)
	
	INT i
	BOOL bFoundTransform
	
	IF g_bFMMC_EnteredRaceCreatorAsTransform
		SET_RACE_AS_TRANSFORM_RACE()
	ENDIF
	
	REPEAT g_FMMC_STRUCT.iNumberOfCheckPoints i
		IF g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndex > 0
		OR IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_WARP)
			PRINTLN("[LH] CHECK_FOR_TRANSFORM_CHECKPOINTS - Transform/Warp found on Checkpoint ",i," with index ", g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndex)
			SET_RACE_AS_TRANSFORM_RACE()
			bFoundTransform = TRUE
		ENDIF
		IF g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary > 0
		OR IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY)
			PRINTLN("[LH] CHECK_FOR_TRANSFORM_CHECKPOINTS - Transform/Warp found on Secondary Checkpoint ",i," with index ", g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary)
			SET_RACE_AS_TRANSFORM_RACE()
			bFoundTransform = TRUE
		ENDIF
	ENDREPEAT
	
	IF bAggressiveCheck
	AND NOT bFoundTransform
	
		SET_RACE_SUBTYPE()
		
		//4357735
		REPEAT g_FMMC_STRUCT.iNumberOfCheckPoints i
			g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndex = -1
			g_FMMC_STRUCT.sPlacedCheckpoint[i].iCheckpointTransformIndexSecondary  = -1
		ENDREPEAT
	ENDIF
	
ENDPROC

PROC CHECK_FOR_SPECIAL_RACES()
	
	IF (IS_SPECIAL_VEHICLE_RACE() OR g_bFMMC_EnteredRaceCreatorAsSpecial)
	AND NOT IS_TRANSFORM_RACE()
		PRINTLN("[LH] CHECK_FOR_SPECIAL_RACE_FEATURES - Setting race as a Special Vehicle Race for Social Club")
		SET_RACE_AS_SPECIAL_VEHICLE_RACE(sFMMCmenu)
		g_FMMC_STRUCT.iMissionSubType = FMMC_RACE_SUBTYPE_SPECIAL_VEHICLE_RACE
	ENDIF
	
ENDPROC

PROC CHECK_IF_RACE_IS_A_TARGET_ASSAULT_RACE()
	
	IF g_bFMMC_EnteredRaceCreatorAsTargetAssault
	OR (NOT IS_TARGET_ASSAULT_RACE()
		AND (IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetEighteen, ciOptionsBS18_IS_TARGET_RACE)
		OR (DOES_RACE_HAVE_ANY_TARGET_PROPS() AND NOT FMMC_IS_ROCKSTAR_DEV())
		OR IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet, FMMC_VEHICLE_CLASS_WEAPONISED)))
	AND NOT IS_THIS_DESTRUCTION_DERBY_RACE_TYPE()
		
		SET_RACE_AS_TARGET_RACE(sFMMCmenu)
	ENDIF
	
	g_bFMMC_EnteredRaceCreatorAsTargetAssault = FALSE
ENDPROC

PROC CHECK_IF_RACE_IS_A_DESTRUCTION_DERBY_RACE()
	IF IS_DESTRUCTION_DERBY_RACE()
		IF g_FMMC_STRUCT.iRaceClass != FMMC_VEHICLE_CLASS_CONTENDER
			PRINTLN("CHECK_IF_RACE_IS_A_DESTRUCTION_DERBY_RACE - Changing to Destruction Derby Race")
			SET_RACE_AS_DESTRUCTION_DERBY_RACE(sFMMCmenu)
		ENDIF
		INT i
		FOR i = 0 TO ciNumOfDLCVehBitsets-1
			g_FMMC_STRUCT.iAvailDLCVehicleBS[FMMC_VEHICLE_CLASS_WEAPONISED][i] = 0
			g_FMMC_STRUCT.iAvailableCommonVehicles[0][VEHICLE_LIBRARY_WEAPONISED][i] = 0
		ENDFOR
		g_FMMC_STRUCT.iDefaultCommonVehicleForType[VEHICLE_LIBRARY_WEAPONISED] = 0
	ENDIF
ENDPROC

PROC CHECK_IF_RACE_IS_A_ARCADE_RACE()
	IF IS_TIMED_EXPLOSION_RACE()
	AND g_FMMC_STRUCT.iRaceClass != FMMC_VEHICLE_CLASS_CONTENDER
		PRINTLN("CHECK_IF_RACE_IS_A_ARCADE_RACE - Changing to Arcade Race")
		SET_RACE_AS_ARCADE_RACE(sFMMCmenu)
	ENDIF
ENDPROC

PROC CHECK_FOR_OPEN_WHEEL_RACE()
	PRINTLN("CHECK_FOR_OPEN_WHEEL_RACE called")
	IF (IS_OPEN_WHEEL_RACE() OR g_bFMMC_EnteredRaceCreatorAsOpenWheel)
	AND NOT IS_TRANSFORM_RACE()
		PRINTLN("[LH] CHECK_FOR_OPEN_WHEEL_RACE - Setting race as a Open Wheel Race for Social Club")
		SET_RACE_AS_OPEN_WHEEL(sFMMCmenu)
	ENDIF
	
ENDPROC

PROC CHECK_FOR_STREET_RACE()
	PRINTLN("CHECK_FOR_STREET_RACE called")
	IF IS_STREET_RACE() OR g_bFMMC_EnteredRaceCreatorAsStreet
	AND NOT IS_TRANSFORM_RACE()
	AND FMMC_IS_ROCKSTAR_DEV()
		PRINTLN("CHECK_FOR_STREET_RACE - Setting race as a Street Race for Social Club")
		SET_RACE_AS_STREET_RACE(sFMMCMenu)
	ENDIF
ENDPROC

PROC CHECK_FOR_PURSUIT_RACE()
	PRINTLN("CHECK_FOR_PURSUIT_RACE called")
	IF IS_PURSUIT_RACE() OR g_bFMMC_EnteredRaceCreatorAsPursuit
	AND NOT IS_TRANSFORM_RACE()
	AND FMMC_IS_ROCKSTAR_DEV()
		PRINTLN("CHECK_FOR_PURSUIT_RACE - Setting race as a Pursuit Race for Social Club")
		SET_RACE_AS_PURSUIT_RACE(sFMMCMenu)
	ENDIF
ENDPROC

#IF FEATURE_GEN9_EXCLUSIVE
PROC CHECK_FOR_HSW_RACE()
	PRINTLN("CHECK_FOR_HSW_RACE called")
	IF IS_THIS_A_HSW_RACE() OR g_bFMMC_EnteredRaceCreatorAsHSW
	AND NOT IS_TRANSFORM_RACE()
	AND ARE_HSW_CREATOR_FEATURES_ALLOWED()
		PRINTLN("CHECK_FOR_HSW_RACE - Setting race as a HSW for Social Club")
		SET_RACE_AS_HSW_RACE(sFMMCMenu)
	ENDIF
ENDPROC
#ENDIF

PROC TEMP_FIX_FOR_4517734()
	
	IF IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet, FMMC_VEHICLE_CLASS_WEAPONISED)
	AND IS_BIT_SET(g_FMMC_STRUCT.iRaceClassBitSet, FMMC_VEHICLE_CLASS_SPECIAL)
		SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SPECIAL)
		SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_WEAPONISED)
		IF g_FMMC_STRUCT.iRaceClassBitSet = 0
			SET_BIT(g_FMMC_STRUCT.iRaceClassBitSet, FMMC_VEHICLE_CLASS_SPORTS)
		ENDIF
	ENDIF
	
ENDPROC

FUNC BOOL SHOULD_RACE_BE_A_STUNT_RACE()
	
	IF IS_TUNER_RACE()
		PRINTLN("SHOULD_RACE_BE_A_STUNT_RACE - Forcing race to not be stunt as it is a tuner race")
		RETURN FALSE
	ENDIF
	
	IF DOES_RACE_HAVE_ANY_STUNT_PROPS()
	OR g_bFMMC_EnteredRaceCreatorViaStuntMenu
	OR IS_TRANSFORM_RACE()
	OR IS_PUBLIC_ARENA_CREATOR()
		PRINTLN("SHOULD_RACE_BE_A_STUNT_RACE - Forcing race to be stunt as it meets a stunt criteria")
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	 
ENDFUNC

PROC CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE(BOOL bAggressiveCheck = FALSE)
	PRINTLN("CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE - Checking if this is a stunt race")
	DEBUG_PRINTCALLSTACK()
	
	TEMP_FIX_FOR_4517734()
		
	CHECK_IF_RACE_IS_A_TARGET_ASSAULT_RACE()
	CHECK_IF_RACE_IS_A_DESTRUCTION_DERBY_RACE()
	CHECK_IF_RACE_IS_A_ARCADE_RACE()
	CHECK_FOR_OPEN_WHEEL_RACE()
	CHECK_FOR_STREET_RACE()
	CHECK_FOR_PURSUIT_RACE()
	#IF FEATURE_GEN9_EXCLUSIVE
	CHECK_FOR_HSW_RACE()
	#ENDIF
	
	IF NOT IS_TARGET_ASSAULT_RACE()
	AND NOT IS_THIS_DESTRUCTION_DERBY_RACE_TYPE()
	AND NOT IS_THIS_ARCADE_RACE_TYPE()
	AND NOT IS_OPEN_WHEEL_RACE()
	AND NOT IS_TUNER_RACE()
	#IF FEATURE_GEN9_EXCLUSIVE
	AND NOT IS_THIS_A_HSW_RACE()
	#ENDIF
		CHECK_FOR_TRANSFORM_CHECKPOINTS(bAggressiveCheck)
		CHECK_FOR_SPECIAL_RACES()
		
		IF NOT IS_TRANSFORM_RACE()
		AND NOT IS_SPECIAL_VEHICLE_RACE()
			
			SET_RACE_SUBTYPE()
			
		ENDIF
		
		IF SHOULD_RACE_BE_A_STUNT_RACE()
			
			PRINTLN("CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE - THIS IS A STUNT RACE")
			SET_RACE_AS_STUNT_RACE()
			g_bFMMC_EnteredRaceCreatorViaStuntMenu = FALSE
			g_bFMMC_EnteredRaceCreatorAsTransform = FALSE
			g_bFMMC_EnteredRaceCreatorAsSpecial = FALSE
			g_bFMMC_EnteredRaceCreatorAsOpenWheel = FALSE
			g_bFMMC_EnteredRaceCreatorAsPursuit = FALSE
			g_bFMMC_EnteredRaceCreatorAsStreet = FALSE
			#IF FEATURE_GEN9_EXCLUSIVE
			g_bFMMC_EnteredRaceCreatorAsHSW = FALSE
			#ENDIF
		ELSE
			IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_STUNT
				IF IS_THIS_A_BIKE_ONLY()
				OR IS_THIS_A_CYCLE_ONLY()
					SET_RACE_TYPE(FMMC_RACE_TYPE_BIKE_AND_CYCLE)
					PRINTLN("CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE - No Stunt props detected! Saving race as FMMC_RACE_TYPE_BIKE_AND_CYCLE ")
				ELSE
					SET_RACE_TYPE(FMMC_RACE_TYPE_STANDARD)
					PRINTLN("CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE - No Stunt props detected! Saving race as FMMC_RACE_TYPE_STANDARD ")
				ENDIF
			ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_STUNT_P2P
				IF IS_THIS_A_BIKE_ONLY()
				OR IS_THIS_A_CYCLE_ONLY()
					SET_RACE_TYPE(FMMC_RACE_TYPE_BIKE_AND_CYCLE_P2P)
					PRINTLN("CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE - No Stunt props detected! Saving race as FMMC_RACE_TYPE_BIKE_AND_CYCLE_P2P ")
				ELSE
					SET_RACE_TYPE(FMMC_RACE_TYPE_P2P)
					PRINTLN("CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE - No Stunt props detected! Saving race as FMMC_RACE_TYPE_P2P ")
				ENDIF
				PRINTLN("CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE - No Stunt props detected! Saving race as FMMC_RACE_TYPE_P2P ")
			ENDIF
		ENDIF
	ENDIF
	
ENDPROC

/// PURPOSE:
///  Handles player options in the race creator and updates them accordingly
///  This is only really used for the grid right now, vehicle models etc. 
PROC DEAL_WITH_OPTION_CHANGES()
	
	IF IS_SCREEN_FADED_OUT() OR IS_SCREEN_FADING_OUT() OR IS_SCREEN_FADING_IN()
		DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_LEFT)
		DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_RIGHT)
		DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL)
		DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
	ENDIF
	IF NOT IS_BIT_SET(iLocalBitSet,bMakeNewGridNeeded)
		IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE
			IF mnRaceCar != GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu) //Vehicle model has changed
			AND NOT IS_BIT_SET(sFMMCdata.iBitSet, bOverrideCar)
				IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
					IF NOT IS_SCREEN_FADED_OUT() AND NOT IS_SCREEN_FADING_OUT()
						DO_SCREEN_FADE_OUT(500)
					ELIF IS_SCREEN_FADED_OUT()
						mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
						PRINTLN(" - 4 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
						bKeepCamAngle = TRUE
						sCurrentVarsStruct.iMenuState = MENU_STATE_LOADING_AREA
						DELETE_STARTING_GRID_VEHICLES()
						IF IS_PED_UNINJURED(PLAYER_PED_ID())
							SET_BIT(iLocalBitSet,bMakeNewGridNeeded)
						ENDIF
						DO_SCREEN_FADE_IN(500)
					ENDIF
				ENDIF
			ELSE
				IF DOES_ENTITY_EXIST(sVehStruct.viRaceCar[0])
					IF GET_ENTITY_MODEL(sVehStruct.viRaceCar[0]) != mnRaceCars[0]
					AND GET_ENTITY_MODEL(sVehStruct.viRaceCar[0]) != mnRaceCars[1]
					AND GET_ENTITY_MODEL(sVehStruct.viRaceCar[0]) != mnRaceCars[2]
					AND GET_ENTITY_MODEL(sVehStruct.viRaceCar[0]) != mnRaceCars[3]
					AND GET_ENTITY_MODEL(sVehStruct.viRaceCar[0]) != mnRaceCars[4]
					AND GET_ENTITY_MODEL(sVehStruct.viRaceCar[0]) != mnRaceCars[5]
						DELETE_STARTING_GRID_VEHICLES()
						PRINTLN("OPTION CHANGES 3")
						MAKE_START_GRID_VEHICLES(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, g_FMMC_STRUCT.fRaceStartHeading, TRUE)
					ENDIF
				ELSE
					DELETE_STARTING_GRID_VEHICLES()
					PRINTLN("OPTION CHANGES 2")
					MAKE_START_GRID_VEHICLES(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, g_FMMC_STRUCT.fRaceStartHeading, TRUE)
				ENDIF
			ENDIF	
		ENDIF
	ENDIF
	
	IF IS_BIT_SET(iLocalBitSet,bMakeNewGridNeeded)
		IF bSwitchingCam = FALSE
			IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
				PRINTLN("OPTION CHANGES: MAKE_START_GRID_VEHICLES")
				IF MAKE_START_GRID_VEHICLES(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint, g_FMMC_STRUCT.fRaceStartHeading, TRUE, TRUE)
					CLEAR_BIT(iLocalBitSet,bMakeNewGridNeeded)
					SET_VEHICLES_COLLISION(TRUE)
					PRINTLN("DO GRID SETUP FOR STUNT MAKING START GRID")
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
ENDPROC

PROC CONTROL_CAMERA_AND_CORONA()
		
	IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
		
		sCurrentVarsStruct.bSelectedAnEntity = FALSE			
		IF IS_BIT_SET(iLocalBitSet,biEntityInCorona)
		AND sCurrentVarsStruct.iHoverEntityType != CREATION_TYPE_CHECKPOINT
		AND sCurrentVarsStruct.iHoverEntityType != CREATION_TYPE_PROPS
			sCurrentVarsStruct.bSelectedAnEntity = TRUE
		ENDIF
		
		INT iOkToPlace
		
		INT iDistFail = 500
		
		FLOAT fLastCamDistOverride = 15.0
		
		// GIANT PROPS - stt_prop_stunt_ramp / stt_prop_stunt_wideramp
		IF sFMMCmenu.iPropLibrary = PROP_LIBRARY_STUNT_RAMPS
			MODEL_NAMES mnProp 
			mnProp = GET_CREATOR_PROP_MODEL(sFMMCMenu.iPropLibrary, sFMMCMenu.iPropType)
			IF mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_ramp"))
			OR mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("stt_prop_stunt_wideramp"))
				iDistFail = 1000
			ENDIF
		ENDIF
		
		IF IS_STUNT_LIBRARY(sFMMCmenu.iPropLibrary)
			fLastCamDistOverride = 30
		ENDIF
		
		IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
			IF NOT IS_PED_INJURED(PLAYER_PED_ID())
				
				IF IS_ANY_OTHER_CHECK_POINT_IN_CORONA(sCurrentVarsStruct, sFMMCMenu , 3.0)
				OR IS_BIT_SET(iLocalBitSet,biEntityInCorona)
					SET_BIT(iHelpBitSet, biCheckPointInCorona)
					CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
				ELSE
					IF NOT IS_BIT_SET(iHelpBitSet, bCanInsertCheck)
						IF NOT IS_BIT_SET(iHelpBitSet,biPlacementFail)
							CLEAR_BIT(iHelpBitSet, biCheckPointInCorona)
						ENDIF
					ENDIF		
				ENDIF
				DEAL_WITH_RESPAWNING(FALSE)
				DEAL_WITH_HITTING_MAX_ENTITES(sCurrentVarsStruct, sFMMCmenu)
				
				IF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE //If we are in checkpoint menu, make sure corona is players position - Makes placing points easier.
					sCurrentVarsStruct.vCoronaPos = GET_ENTITY_COORDS(PLAYER_PED_ID())
					IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
						IF NOT IS_BOAT_RACE_CREATOR()
							sCurrentVarsStruct.vCoronaPos.Z -= (GET_MODEL_HEIGHT(GET_ENTITY_MODEL(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID())))/2)
						ENDIF
						IF IS_ENTITY_IN_WATER(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
							sCurrentVarsStruct.bCoronaOnWater = TRUE
						ELSE
							sCurrentVarsStruct.bCoronaOnWater = FALSE
						ENDIF
						FLOAT fGroundZ
						GET_GROUND_Z_FOR_3D_COORD(GET_ENTITY_COORDS(PLAYER_PED_ID()), fGroundZ)
						IF fGroundZ > sCurrentVarsStruct.vCoronaPos.Z
							sCurrentVarsStruct.vCoronaPos.Z = fGroundZ
						ENDIF
					ENDIF
				ELSE
					VECTOR vDummyRot = GET_FINAL_RENDERED_CAM_ROT()
					
					BOOL bCamInterpolating = FALSE
					IF DOES_CAM_EXIST(GET_RENDERING_CAM())
						bCamInterpolating = IS_CAM_INTERPOLATING(GET_RENDERING_CAM())
					ENDIF
					
					IF NOT IS_PLAYER_SWITCH_IN_PROGRESS()
					AND sFMMCmenu.sActiveMenu != eFmmc_PAN_CAM_BASE
					AND sFMMCmenu.sActiveMenu != eFmmc_PHOTO_CAM_BASE
					AND sFMMCmenu.sActiveMenu != eFmmc_FINISH_CAM_BASE
					AND sFMMCmenu.sActiveMenu != efmmc_ARENAMENUS_TOP
					AND NOT bCamInterpolating
						iOkToPlace = sCurrentVarsStruct.bitsetOkToPlace
						sFMMCmenu.fCreationHeightIncrease = 0
						MAINTAIN_SCREEN_CENTER_COORD(vDummyRot, sInvisibleObjects, sCurrentVarsStruct, sFMMCmenu, TRUE, sHCS.hcCurrentCoronaColour, sFMMCmenu.fCreationHeightIncrease, sFMMCMenu.fCreationHeightIncrease != 0.0, IS_BOAT_RACE_CREATOR(), TRUE, FALSE, TRUE, IS_BOAT_RACE_CREATOR(), DEFAULT, DEFAULT, iDistFail, fLastCamDistOverride)
						IF iOkToPlace != sCurrentVarsStruct.bitsetOkToPlace
							RESET_UP_BUTTON_HELP()
						ENDIF
					ENDIF
				ENDIF
				
				IF NOT IS_TRANSFORM_RACE()
					IF NOT IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
						IF iOnFootTimer = -1
							iOnFootTimer = GET_GAME_TIMER()
						ENDIF
						IF (GET_GAME_TIMER() - iOnFootTimer) > 3000
							iOnFootTimer = -1
							SWAP_CAMERAS(sCamData, sFMMCdata, sFMMCMenu, sCurrentVarsStruct,FALSE,FALSE,TRUE,FALSE)
							SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, TRUE)
						ENDIF
					ELSE
						iOnFootTimer = -1
					ENDIF
				ENDIF
				
				IF IS_PLAYER_IN_A_MAP_ESCAPE(viPlayerCar)
					IF iMapEscapeTimer = -1
						iMapEscapeTimer = GET_GAME_TIMER()
					ENDIF
					IF (GET_GAME_TIMER() - iMapEscapeTimer) > 500
						iMapEscapeTimer = -1
						SWAP_CAMERAS(sCamData, sFMMCdata, sFMMCMenu, sCurrentVarsStruct,FALSE,FALSE,TRUE,FALSE)
						SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, TRUE)
					ENDIF
				ELSE
					iMapEscapeTimer = -1
				ENDIF
				
			ENDIF
			
		ELSE
			
			MAINTAIN_FMMC_CAMERA(sFMMCdata, sCamData, sCurrentVarsStruct.iMenuState, 40.0)
			IF IS_BIT_SET(sFMMCData.iBitSet, bSetCameraAbovePlacedPropTemplate)
				IF DOES_CAM_EXIST(sCamData.cam)
					PRINTLN("[MAINTAIN_CAMERA] - IS_BIT_SET(sFMMCData.iBitSet, bSetCameraAbovePlacedPropTemplate)")
					SET_CAMERA_ABOVE_PLACED_PROP_TEMPLATE(sCamData, sPropStruct.oiObject, TRUE)
				ELSE
					PRINTLN("[MAINTAIN_CAMERA] - sCamData.cam does not exist!")
				ENDIF
			ENDIF
			
			IF IS_BIT_SET(sFMMCdata.iBitSet, bCameraActive)
			
				IF IS_ANY_OTHER_CHECK_POINT_IN_CORONA(sCurrentVarsStruct, sFMMCMenu , 3.0)
				OR IS_BIT_SET(iLocalBitSet,biEntityInCorona)
					IF NOT IS_BIT_SET(iHelpBitSet, biEditingCheckPoint)
						SET_BIT(iHelpBitSet, biCheckPointInCorona)
						CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
					ELSE
						IF NOT IS_BIT_SET(iHelpBitSet,biPlacementFail)
						AND NOT IS_BIT_SET(iHelpBitSet,biDistanceFail)
							SET_BIT(iHelpBitSet, biCheckPointInCorona)
							CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
						ELSE
							SET_BIT(iHelpBitSet, biCheckPointInCorona)
							CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
						ENDIF
					ENDIF
				ELSE
					
					IF NOT IS_BIT_SET(iHelpBitSet, bCanInsertCheck)
						IF NOT IS_BIT_SET(iHelpBitSet,biPlacementFail)
						AND NOT IS_BIT_SET(iHelpBitSet,biDistanceFail)
							CLEAR_BIT(iHelpBitSet, biCheckPointInCorona)
						ELSE
							CLEAR_BIT(iHelpBitSet, biCheckPointInCorona)
						ENDIF
					ENDIF

				ENDIF
				DEAL_WITH_HITTING_MAX_ENTITES(sCurrentVarsStruct, sFMMCmenu)
				IF NOT IS_PLAYER_SWITCH_IN_PROGRESS()	
				AND sFMMCmenu.sActiveMenu != eFmmc_PAN_CAM_BASE
				AND sFMMCmenu.sActiveMenu != eFmmc_PHOTO_CAM_BASE
				AND sFMMCmenu.sActiveMenu != eFmmc_FINISH_CAM_BASE
					VECTOR vDummyRot = <<0,0,0>>
					IF DOES_CAM_EXIST(sCamData.cam)
						vDummyRot = GET_CAM_ROT(sCamData.cam)
					ENDIF
					iOkToPlace = sCurrentVarsStruct.bitsetOkToPlace
					
					MAINTAIN_SCREEN_CENTER_COORD(vDummyRot, sInvisibleObjects, sCurrentVarsStruct, sFMMCmenu, TRUE, sHCS.hcCurrentCoronaColour, sFMMCmenu.fCreationHeightIncrease, sFMMCmenu.fCreationHeightIncrease != 0, IS_BOAT_RACE_CREATOR(), FALSE, FALSE, FALSE, IS_BOAT_RACE_CREATOR(), NOT IS_AIR_RACE_CREATOR(), DEFAULT, iDistFail)
					IF iOkToPlace != sCurrentVarsStruct.bitsetOkToPlace
						RESET_UP_BUTTON_HELP()
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF	

ENDPROC

PROC INCREMENT_TO_NEXT_CP_CHECK()
	iCPWarpDestInvalidationVehIterator++
	IF iCPWarpDestInvalidationVehIterator >= FMMC_MAX_NUM_CHECKPOINT_RESPAWN
		iCPWarpDestInvalidationPointIterator++
		iCPWarpDestInvalidationVehIterator = 0
		IF iCPWarpDestInvalidationPointIterator >= g_FMMC_STRUCT.iNumberOfCheckPoints
			iCPWarpDestInvalidationPointIterator = 1
			
			IF bSecondaryShapeTest	
				bSecondaryShapeTest = FALSE
			ELSE
				bSecondaryShapeTest = TRUE
			ENDIF
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_CHECKPOINT_WARP_DESTINATION_INVALIDATION()
	
	IF iCPWarpDestInvalidationPointIterator < GET_FMMC_MAX_NUM_CHECKPOINTS()	
	AND iCPWarpDestInvalidationPointIterator > 0		
		IF (NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].sCheckpointRespawn.vRespawnPos[iCPWarpDestInvalidationVehIterator]) AND NOT bSecondaryShapeTest)
		OR (NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].sCheckpointRespawnSecondary.vRespawnPos[iCPWarpDestInvalidationVehIterator]) AND bSecondaryShapeTest)
			
			IF (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator-1].iCheckpointBitset, ciCHECKPOINT_WARP) AND NOT bSecondaryShapeTest)
			OR (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator-1].iCheckpointBitset, ciCHECKPOINT_WARP_SECONDARY) AND bSecondaryShapeTest)
				
				IF (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT) AND NOT bSecondaryShapeTest)
				OR (IS_BIT_SET(g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT_SECONDARY) AND bSecondaryShapeTest)
					FLOAT fRadius = 0.135					
					VECTOR vPos
					VECTOR vStart
					VECTOR vEnd
					//VECTOR vDirection
					//FLOAT fHead
					//FLOAT fPitch
					IF bSecondaryShapeTest
						vStart = g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].sCheckpointRespawnSecondary.vRespawnPos[iCPWarpDestInvalidationVehIterator]
						//fHead = g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].fCheckPointRespawnSecondary
						//fPitch = g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].fCheckPointRespawnSecondary
					ELSE
						vStart = g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].sCheckpointRespawn.vRespawnPos[iCPWarpDestInvalidationVehIterator]
						//fHead = g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].fCheckPointRespawn
						//fPitch = g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].fCheckPointPitch
					ENDIF
					
					VECTOR vNormal
					INT iHitSomething
					ENTITY_INDEX hitEntity
					/*
					vDirection = GET_DIRECTIONAL_VECTOR_FROM_ROTATION(<<fPitch, 0.0, fHead>>)
					
					vEnd = GET_OFFSET_FROM_COORD_IN_WORLD_COORDS(vStart, -fHead, (<<0.0, fFarPoint, 0.0>>))

					DRAW_DEBUG_LINE(<<vStart.x, vStart.y, vStart.z-fRadius>>, <<vEnd.x, vEnd.y, vEnd.z-fRadius>>)
					DRAW_DEBUG_LINE(<<vStart.x, vStart.y, vStart.z+fRadius>>, <<vEnd.x, vEnd.y, vEnd.z+fRadius>>)
					*/
					
					vEnd = vStart
					DRAW_MARKER(MARKER_SPHERE, vstart, (<<0.0, 0.0, 0.0>>), (<<0.0, 0.0, 0.0>>), (<<0.135, 0.135, 0.135>>), 255, 255, 255, 255)
					
					shapeTestResults_CPWarpDest = GET_SHAPE_TEST_RESULT(shapeTestIndex_CPWarpDest, iHitSomething, vPos, vNormal, hitEntity)
					IF shapeTestResults_CPWarpDest = SHAPETEST_STATUS_RESULTS_READY				
						IF DOES_ENTITY_EXIST(hitEntity)
						AND IS_ENTITY_AN_OBJECT(hitEntity)							
							IF bSecondaryShapeTest
								CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT_SECONDARY)
							ELSE
								CLEAR_BIT(g_FMMC_STRUCT.sPlacedCheckpoint[iCPWarpDestInvalidationPointIterator].iCheckpointBitsetTwo, ciCHECKPOINT_VALID_WARP_EXIT)
							ENDIF
						ENDIF				
						INCREMENT_TO_NEXT_CP_CHECK()
						
					ELIF shapeTestResults_CPWarpDest =  SHAPETEST_STATUS_NONEXISTENT
						shapeTestIndex_CPWarpDest = START_SHAPE_TEST_CAPSULE(vStart, vEnd, fRadius, SCRIPT_INCLUDE_OBJECT, DEFAULT, SCRIPT_SHAPETEST_OPTION_IGNORE_NO_COLLISION | SCRIPT_SHAPETEST_OPTION_IGNORE_SEE_THROUGH | SCRIPT_SHAPETEST_OPTION_IGNORE_GLASS)		
					ENDIF
				ELSE
					INCREMENT_TO_NEXT_CP_CHECK()
				ENDIF
			ELSE
				INCREMENT_TO_NEXT_CP_CHECK()
			ENDIF
		ELSE
			INCREMENT_TO_NEXT_CP_CHECK()
		ENDIF
	ENDIF	
ENDPROC

//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////               TUTORIAL			            //////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////

PROC CLEANUP_TUTORIAL()
	
	CLEAR_BIT(iHelpBitSet, biTutorialRunning)
	RESET_HUD_COMPONENT_VALUES(NEW_HUD_SUBTITLE_TEXT)
	tutRaceCreator.iRaceTutorialBitset = 0
	SET_LONG_BIT(sFMMCMenu.iBitActive, TRIG_MENU_ITEM_RACE)	//~s~Drop a check point.
	SET_LONG_BIT(sFMMCMenu.iBitActive, MAP_MENU_ITEM_RACE)	//~s~Display map
	SET_LONG_BIT(sFMMCMenu.iBitActive, FIN_MENU_ITEM_RACE)
	
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_NAME)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_DESCRIPTION)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_TAGS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_PHOTO)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_NO_PLAYERS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_TYPE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_ROUTE_TYPE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_NO_LAPS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_GRID_TYPE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_CLASS_CHOOSE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_FORCE_CAMERA)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_VEHICLE_CLASS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_DEFAULT_VEHICLE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_ARENA_VARIATIONS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_LOBBY_OPTIONS)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_PHONE_CONTACT)	
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_VOTING)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_POLICE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_RADIO)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_BG_MUSIC)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_CAM_TRIGGER)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_AI_DENISTY)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_SWITCH_TYPE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_TRANSFORM_VEHICLES)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_PATH_RECORDING)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_ALLOW_LECTRO_BOOST)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_AMBIENT_OPTIONS)
	//Please remember to remove bit 32 from this if you add to this.
	
	IF IS_GROUND_RACE_CREATOR()
	AND NOT g_sMPTunables.bDisable_Stunt_RP_Bonus
		SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_STUNT_RP_BONUS)
	ELSE
		CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_STUNT_RP_BONUS)
	ENDIF
	
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_GHOST_AT_START_OF_RACE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_ANTI_GRIEF_GHOSTING)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_DISABLE_CATCHUP)
	SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_RADIO)
	
	IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartPos)
		SET_LONG_BIT(sFMMCMenu.iBitActive, PAN_MENU_ITEM_RACE)
		SET_LONG_BIT(sFMMCMenu.iBitActive, PPU_MENU_ITEM_RACE)
		SET_LONG_BIT(sFMMCMenu.iBitActive, PRO_MENU_ITEM_RACE)
		SET_LONG_BIT(sFMMCMenu.iBitActive, ARENA_PRO_MENU_ITEM_RACE)
		SET_LONG_BIT(sFMMCMenu.iBitActive, HID_MENU_ITEM_RACE)
		SET_LONG_BIT(sFMMCMenu.iBitActive, STU_MENU_ITEM_RACE)
		SET_LONG_BIT(sFMMCMenu.iBitActive, RES_MENU_ITEM_RACE)
		SET_LONG_BIT(sFMMCMenu.iBitActive, ZNE_MENU_ITEM_RACE)
	ENDIF
	
	bShowMenu = TRUE	
	
	CHECK_FOR_END_CONDITIONS_MET()

	REFRESH_MENU(sFMMCMenu)
	NET_NL()NET_PRINT("fm_race_creator.sch CLEANUP_TUTORIAL - calling USING_MISSION_CREATOR(TRUE)  ")	
	USING_MISSION_CREATOR(TRUE)
	
ENDPROC

FUNC BOOL THE_HELP_MESSAGE_HAS_FINISHED()
	IF (GET_GAME_TIMER() - tutRaceCreator.iTutTimer) > 10000
	OR NOT IS_HELP_MESSAGE_BEING_DISPLAYED()
	#IF IS_DEBUG_BUILD	
		or IS_KEYBOARD_KEY_JUST_PRESSED(KEY_J)
	#ENDIF
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC DO_RACE_CREATOR_TUTORIAL_V2()
	
	bShowMenu = FALSE
	PRINTLN("[TMSTEMP] bShowMenu = FALSE (3)")
	
	sTutorialDescription = ""

	SWITCH tutRaceCreator.tutorialStage
		CASE RACE_CREATOR_TUTORIAL_STAGE_INIT		
					
			IF NOT IS_BIT_SET(iHelpBitSet, biTutorialRunning)
				SET_BIT(iHelpBitSet, biTutorialRunning)
				#IF IS_DEBUG_BUILD  PRINT_TUT_STRING("Set tutorial as running....") #ENDIF
			ENDIF
			
			if not IS_SCREEN_FADING_OUT()
				IF NOT IS_PLAYER_SWITCH_IN_PROGRESS()
					g_FMMC_STRUCT.iMissionType = FMMC_TYPE_RACE				
																	
					CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_CREATOR)
					CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_SAVE)
					CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_RADIO)
					
					SET_LONG_BIT(sFMMCMenu.iBitActive, CHP_MENU_ITEM_ADDCP)
					
					CLEAR_ALL_MAIN_MENU_BITS(sFMMCmenu)
					
					NET_NL()NET_PRINT("fm_race_creator.sch DO_RACE_CREATOR_TUTORIAL_V2 - calling USING_MISSION_CREATOR(TRUE)  ")	
					USING_MISSION_CREATOR(TRUE)								
					
					SET_RACE_TYPE(FMMC_RACE_TYPE_STANDARD) // FORCE RACE TYPE

					IF NOT IS_PED_INJURED(PLAYER_PED_ID())
						SET_CURRENT_PED_WEAPON(PLAYER_PED_ID(), WEAPONTYPE_UNARMED, TRUE)
					ENDIF
					
	       			SET_ACTIVE_MENU(sFMMCMenu, eFmmc_TOP_MENU)
					
					REFRESH_MENU(sFMMCMenu)
					
					tutRaceCreator.iTutTimer = GET_GAME_TIMER()
					tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_INTRO 
					#IF IS_DEBUG_BUILD
						PRINT_TUT_STRING("RACE_CREATOR_TUTORIAL_STAGE_INIT -> RACE_CREATOR_TUTORIAL_STAGE_FADE")
					#ENDIF
				ELSE
					#IF IS_DEBUG_BUILD
						PRINT_TUT_STRING("Waiting for player switch")
					#ENDIF
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_INTRO			
					
			IF (GET_GAME_TIMER() - tutRaceCreator.iTutTimer) > 1000
				IF HAS_ADDITIONAL_TEXT_LOADED(ODDJOB_TEXT_SLOT)
					PRINT_HELP("FMMC_RC_T0", 10000) //Welcome to the Race Creator. This tutorial will teach you how to create a route which you can then race. 
					IF IS_HELP_MESSAGE_BEING_DISPLAYED()
					tutRaceCreator.iTutTimer = GET_GAME_TIMER()
					tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_MENU_INTRO //RACE_CREATOR_TUTORIAL_STAGE_PLACE_TRIGGER_START
					#IF IS_DEBUG_BUILD
						PRINT_TUT_STRING("RACE_CREATOR_TUTORIAL_STAGE_INTRO -> RACE_CREATOR_TUTORIAL_STAGE_MENU_INTRO")
					#ENDIF
					ENDIF
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_MENU_INTRO			
			
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("FMMC_RC_T20", 10000) //The first stage is to set some options for your race.
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_MENU_INTRO2 //RACE_CREATOR_TUTORIAL_STAGE_PLACE_TRIGGER_START
				SET_CREATOR_MENU_SELECTION(sFMMCmenu, 0)
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_MENU_INTRO2		
			
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("RC_T_DET", 10000) //The first stage is to set some options for your race.
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_FIRST_MENU //RACE_CREATOR_TUTORIAL_STAGE_PLACE_TRIGGER_START
				SET_CREATOR_MENU_SELECTION(sFMMCmenu, 0)				
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_FIRST_MENU			
			IF THE_HELP_MESSAGE_HAS_FINISHED()	
				PRINT_HELP("FMMC_RC_TMW", 10000)
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_START_INTERP				
			ENDIF			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_START_INTERP
		
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				CLEAR_HELP()							
				SET_LONG_BIT(sFMMCMenu.iBitActive, TRIG_MENU_ITEM_RACE)
				SET_LONG_BIT(sFMMCMenu.iBitActive, FIN_MENU_ITEM_RACE)
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_MENU_SELECT_DETAILS
			ENDIF

		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_MENU_SELECT_DETAILS
		
			bShowMenu = TRUE
			
			sTutorialDescription = "FMMC_RC_TG2" // The options menu lets you configure your race by setting how many players can take part, the number of laps, if weapons can be used etc.
			
			IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE	
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_MENU_SET_DETAILS
			ENDIF
			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_MENU_SET_DETAILS
			IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU
				sTutorialDescription = "FMMC_RC_TG2"
			ELIF sFMMCmenu.sActiveMenu = eFmmc_PHOTO_CAM_BASE
				IF IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_PHOTO)	
					sTutorialDescription = "RC_T_DTP"
				ELSE
					sTutorialDescription = "RC_T_RDT"
				ENDIF
			ELSE
				sTutorialDescription = "FMMC_DM_T18" // The options menu lets you configure your race by setting how many players can take part, the number of laps, if weapons can be used etc.
			ENDIF
			
			IF NOT IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_TITLE)
			AND NOT IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_DESC)
			AND NOT IS_BIT_SET(sFMMCmenu.iBitMenuItemAlert, ciMENU_ALERT_PHOTO)		
			AND sFMMCmenu.sActiveMenu != eFmmc_PAN_CAM_BASE
			AND sFMMCmenu.sActiveMenu != eFmmc_PHOTO_CAM_BASE
			AND sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
				PRINT_HELP("FMMC_RC_T22", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_CREATOR)
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_MENU_SET_DETAILS_FINISH				
				ENDIF
			ELSE
				bShowMenu = TRUE				
			ENDIF
			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_MENU_SET_DETAILS_FINISH
			IF THE_HELP_MESSAGE_HAS_FINISHED()			
				
				IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU
					PRINT_HELP("FMMC_RC_T80", 10000)
					sTutorialDescription = "FMMC_DM_T50"
					IF IS_HELP_MESSAGE_BEING_DISPLAYED()
					tutRaceCreator.iTutTimer = GET_GAME_TIMER()
					tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_WARP_EXP
					ENDIF
				ELSE
					sTutorialDescription = "RC_T_DETL"
					bShowMenu = TRUE
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_WARP_EXP			
			IF THE_HELP_MESSAGE_HAS_FINISHED()				
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_SELECT_TRIGGER				
			ENDIF			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_SELECT_TRIGGER
		
			
			IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU				
				sTutorialDescription = "FMMC_DM_T50" // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE				
				sTutorialDescription = "FMMC_RC_TG0"  // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
				sTutorialDescription = "FMMC_DM_T11"
			ELSE
				sTutorialDescription = "FMMC_DM_T12"
			ENDIF
			
			IF sFMMCmenu.sActiveMenu = eFmmc_SELECT_START_END
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_MORE_TRIGGER_HELP			
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				PRINT_HELP("DM_T_TRGH1", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				ENDIF
			ELSE
				bShowMenu = TRUE
			ENDIF
			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_MORE_TRIGGER_HELP
		
			IF THE_HELP_MESSAGE_HAS_FINISHED()		
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_PLACE_TRIGGER_START
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_TRIGGER_START
	
			IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU				
				sTutorialDescription = "FMMC_DM_T50" // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE				
				sTutorialDescription = "FMMC_RC_TG0"  // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
				sTutorialDescription = "FMMC_DM_T11"
			ELIF sFMMCmenu.sActiveMenu = eFmmc_SELECT_START_END
				sTutorialDescription = "FMMC_DM_T2"
			ELSE
				sTutorialDescription = "FMMC_DM_T12"
			ENDIF
			
			IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartPos)		
			AND iTriggerCreationStage < CREATION_STAGE_DONE
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_LOBBY_CAM_HELP			
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				PRINT_HELP("DM_T_LOBH", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				ENDIF
			ELSE
				bShowMenu = TRUE
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_LOBBY_CAM_HELP
		
			IF THE_HELP_MESSAGE_HAS_FINISHED()	
				CLEAR_HELP()
				SET_LONG_BIT(sFMMCMenu.iBitActive, PAN_MENU_ITEM_RACE)
				iHelpBitSetOld = -1
				sCurrentVarsStruct.bResetUpHelp  = TRUE
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_LOBBY_CAM_PLACE
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
			ENDIF
			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_LOBBY_CAM_PLACE
		
			bShowMenu = TRUE 
			
			IF sFMMCmenu.sActiveMenu = eFmmc_PAN_CAM_BASE			
				sTutorialDescription = "DM_T_LOB1"	
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
				sTutorialDescription = "DM_T_LOB0"				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU
				sTutorialDescription = "FMMC_DM_T50"
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE
				sTutorialDescription = "FMMC_RC_TG0"
			ELSE
				sTutorialDescription = "FMMC_DM_T12"
			ENDIF
			
			IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vCameraPanPos)	
			
				sTutorialDescription = "FMMC_DM_T12"
				SET_LONG_BIT(sFMMCMenu.iBitActive, CHP_MENU_ITEM_RACE)
				IF sFMMCmenu.sActiveMenu != eFmmc_PAN_CAM_BASE
					PRINT_HELP("FMMC_RC_T1", 10000) //The trigger location is the most important part of a deathmatch. T
					IF IS_HELP_MESSAGE_BEING_DISPLAYED()	
					tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_TRIGGER_FINISH			
					tutRaceCreator.iTutTimer = GET_GAME_TIMER()	
					ENDIF
				ENDIF
			ENDIF
			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_TRIGGER_FINISH
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_GRID_INTRO
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_GRID_INTRO			
			IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU				
				sTutorialDescription = "FMMC_DM_T50" // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE				
				sTutorialDescription = "FMMC_RC_TG0"  // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
				sTutorialDescription = "FMMC_RC_CHCP"
			ELSE
				sTutorialDescription = "FMMC_DM_T12"
			ENDIF
			IF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE	
				PRINT_HELP("FMMC_RC_T2", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_GRID_HELP
				ENDIF
			ELSE
				bShowMenu = TRUE
			ENDIF
		BREAK		
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_GRID_HELP
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_GRID
			ENDIF
		BREAK			
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_GRID
			IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU				
				sTutorialDescription = "FMMC_DM_T50" // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE				
				sTutorialDescription = "FMMC_RC_TG0"  // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
				sTutorialDescription = "FMMC_RC_CHCP"			
			ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
				sTutorialDescription = "FMMC_START"
			ELSE
				sTutorialDescription = "FMMC_DM_T12"
			ENDIF
			IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
			AND iCheckpointCreationStage < CREATION_STAGE_DONE
				PRINT_HELP("FMMC_RC_T61", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_CP_INTRO1
				ENDIF
			ELSE
				bShowMenu = TRUE
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_CP_INTRO1
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("FMMC_RC_T62", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_CP_INTRO2
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_CP_INTRO2
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("FMMC_RC_T82", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_CP_INTRO3
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_CP_INTRO3
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("FMMC_RC_T83", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_CP_INTRO4
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_CP_INTRO4
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_CP
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_CP
			bShowMenu = TRUE
			IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU				
				sTutorialDescription = "FMMC_DM_T50" // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE				
				sTutorialDescription = "FMMC_RC_TG0"  // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
			ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
				sTutorialDescription = "FMMC_RC_CHCP"			
			ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
				sTutorialDescription = "FMMC_RC_T63"
			ELSE
				sTutorialDescription = "FMMC_DM_T12"
			ENDIF
			IF g_FMMC_STRUCT.iNumberOfCheckPoints > 3
			AND iCheckpointCreationStage < CREATION_STAGE_DONE
				PRINT_HELP("FMMC_RC_T64", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH_INTRO
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH_INTRO
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
					PRINT_HELP("FMMC_RC_T65_PC", 10000)
				ELSE
					PRINT_HELP("FMMC_RC_T65", 10000)
				ENDIF
								
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH_HELP
				ENDIF
			ENDIF			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH_HELP
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH	
				sCurrentVarsStruct.bResetUpHelp  = TRUE
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH
			
			sTutorialDescription = "FMMC_RC_T66"
			
			IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				IF IS_SCREEN_FADED_IN()
					PRINT_HELP("FMMC_RC_T67", 10000)
					IF IS_HELP_MESSAGE_BEING_DISPLAYED()
					tutRaceCreator.iTutTimer = GET_GAME_TIMER()
					tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH_HELP2	
					ENDIF
				ENDIF
			ELSE
				bShowMenu = TRUE
			ENDIF
			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH_HELP2
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_CP_ON_GROUND	
				iTutorialCheckpoints = g_FMMC_STRUCT.iNumberOfCheckPoints
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_PLACE_CP_ON_GROUND
			
			IF IS_BIT_SET(sFMMCdata.iBitSet, bResetMenu)
			OR NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU				
					sTutorialDescription = "FMMC_DM_T50" // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
				ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE				
					sTutorialDescription = "FMMC_RC_TG0"  // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
				ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
					sTutorialDescription = "FMMC_RC_CHCP"			
				ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
					sTutorialDescription = "FMMC_RC_T68"
				ELSE
					sTutorialDescription = "FMMC_DM_T12"
				ENDIF				
			ELSE
				sTutorialDescription = "FMMC_T_OM"
			ENDIF
			
			IF iTutorialCheckpoints > g_FMMC_STRUCT.iNumberOfCheckPoints
				iTutorialCheckpoints = g_FMMC_STRUCT.iNumberOfCheckPoints
			ENDIF
			
			IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH			
			ELIF iCheckpointCreationStage = CREATION_STAGE_WAIT
			AND iTutorialCheckpoints < g_FMMC_STRUCT.iNumberOfCheckPoints
				PRINT_HELP("FMMC_RC_T69", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_WAIT_FOR_EDIT_HELP
				ENDIF
			ELSE
				bShowMenu = TRUE
			ENDIF
			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_WAIT_FOR_EDIT_HELP
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				IF SHOULD_USE_METRIC_MEASUREMENTS()
					PRINT_HELP_WITH_FLOAT("RC_T_LNG", 1.0, 1, 10000)					
				ELSE
					PRINT_HELP_WITH_FLOAT("RC_T_LNG", 0.62, 2, 10000)
				ENDIF
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_WAIT_FOR_INSERT_HELP
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_WAIT_FOR_INSERT_HELP
		
			RACE_LENGTH_TEXT()
			DRAW_GENERIC_BIG_DOUBLE_NUMBER(g_FMMC_STRUCT.iNumberOfCheckPoints-1, GET_FMMC_MAX_NUM_CHECKPOINTS()-2, "FMMC_AB_06", -1, HUD_COLOUR_WHITE, HUDORDER_DONTCARE, FALSE, flashColourCP, 0)
			SET_INSTRUCTIONAL_BUTTONS_UNDER_HUD_THIS_FRAME(2)
			
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
					PRINT_HELP("FMMC_RC_T84_PC", 10000)
				ELSE
					PRINT_HELP("FMMC_RC_T84", 10000)
				ENDIF
				
				SET_BIT(sFMMCdata.iBitSet, bResetMenu)
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_FINISH_CPS_INTRO			
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_FINISH_CPS_INTRO
		
			RACE_LENGTH_TEXT()
			DRAW_GENERIC_BIG_DOUBLE_NUMBER(g_FMMC_STRUCT.iNumberOfCheckPoints-1, GET_FMMC_MAX_NUM_CHECKPOINTS()-2, "FMMC_AB_06", -1, HUD_COLOUR_WHITE, HUDORDER_DONTCARE, FALSE, flashColourCP, 0)
			SET_INSTRUCTIONAL_BUTTONS_UNDER_HUD_THIS_FRAME(2)
			
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("RC_T_INSRT", 10000)
				SET_BIT(sFMMCdata.iBitSet, bResetMenu)
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_FINISH_CPS_INTRO2			
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_FINISH_CPS_INTRO2		
			
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				bShowMenu = TRUE
				SET_BIT(sFMMCdata.iBitSet, bResetMenu)
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_FINISH_CPS	
			ELSE
				RACE_LENGTH_TEXT()
				DRAW_GENERIC_BIG_DOUBLE_NUMBER(g_FMMC_STRUCT.iNumberOfCheckPoints-1, GET_FMMC_MAX_NUM_CHECKPOINTS()-2, "FMMC_AB_06", -1, HUD_COLOUR_WHITE, HUDORDER_DONTCARE, FALSE, flashColourCP, 0)
				SET_INSTRUCTIONAL_BUTTONS_UNDER_HUD_THIS_FRAME(2)			
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_FINISH_CPS
		
			IF IS_BIT_SET(sFMMCdata.iBitSet, bResetMenu)
			OR NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU				
					sTutorialDescription = "FMMC_DM_T50" // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
				ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE				
					sTutorialDescription = "FMMC_RC_TG0"  // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
				ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
					sTutorialDescription = "FMMC_RC_CHCP"			
				ELIF sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
					sTutorialDescription = "FMMC_RC_T70"
				ELSE
					sTutorialDescription = "FMMC_DM_T12"
				ENDIF
			ELSE
				sTutorialDescription = "FMMC_T_OM"
			ENDIF
			
			IF g_FMMC_STRUCT.fRaceTotalLength > 1000
			AND iCheckpointCreationStage < CREATION_STAGE_DONE
				PRINT_HELP("FMMC_RC_T71", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				IF SCRIPT_IS_CLOUD_AVAILABLE()
					SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)	
				ENDIF
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_TEST_INTRO	
				ENDIF
			ELSE
				bShowMenu = TRUE
			ENDIF
			
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_TEST_INTRO
			IF SCRIPT_IS_CLOUD_AVAILABLE()
				IF NOT IS_BIT_SET(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
					SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)	
				ENDIF
			ELSE
				IF IS_BIT_SET(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
					CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)		
				ENDIF
			ENDIF
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				bShowMenu = TRUE
				SET_BIT(sFMMCdata.iBitSet, bResetMenu)
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_SELECT_TEST			
			ENDIF

		BREAK
		CASE RACE_CREATOR_TUTORIAL_STAGE_SELECT_TEST
			IF SCRIPT_IS_CLOUD_AVAILABLE()
				IF NOT IS_BIT_SET(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
					SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)	
				ENDIF
			ELSE
				IF IS_BIT_SET(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
					CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)		
				ENDIF
			ENDIF
			IF IS_BIT_SET(sFMMCdata.iBitSet, bResetMenu)
			OR NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				IF sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU				
					sTutorialDescription = "FMMC_DM_T23" // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
				ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_OPTIONS_BASE				
					sTutorialDescription = "FMMC_RC_TG0"  // Press ~INPUT_FRONTEND_CANCEL~ to switch to the Main Menu.				
				ELIF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
					sTutorialDescription = "FMMC_RC_TG0"	
				ELSE
					sTutorialDescription = "FMMC_DM_T12"
				ENDIF
			ELSE
				sTutorialDescription = "FMMC_T_OM"
			ENDIF
			
			IF IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)	
				IF IS_SCREEN_FADED_IN()
					PRINT_HELP("FMMC_RC_T73", 10000)
					IF IS_HELP_MESSAGE_BEING_DISPLAYED()				
					tutRaceCreator.iTutTimer = GET_GAME_TIMER()
					tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_TEST_HELP1
					ENDIF
				ENDIF
			ELSE				
				bShowMenu = TRUE			
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_TEST_HELP1
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("RC_T_TST1", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_TEST_HELP2
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_TEST_HELP2
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("RC_T_TST2", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_TEST_HELP3
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_TEST_HELP3
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_TEST
			ENDIF
		BREAK		
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_TEST	
		
			bShowMenu = TRUE
			IF sCurrentVarsStruct.creationStats.iTimesTestedLoc = 0
				sTutorialDescription = "DM_T_COMT"
			ENDIF
			
			IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)	
				IF sCurrentVarsStruct.creationStats.iTimesTestedLoc > 0
					tutRaceCreator.iTutTimer = GET_GAME_TIMER()
					tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_END1
				ELSE
					tutRaceCreator.iTutTimer = GET_GAME_TIMER()
					tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_FAIL_TEST
				ENDIF
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_FAIL_TEST
			IF sCurrentVarsStruct.iEntityCreationStatus != STAGE_DEAL_WITH_LOADING
				PRINTLN("RACE_CREATOR_TUTORIAL_STAGE_FAIL_TEST")
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				DO_SCREEN_FADE_IN(500)
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_FAIL_TEST_HELP
			ENDIF
		BREAK
		
		CASE RACE_CREATOR_TUTORIAL_STAGE_FAIL_TEST_HELP
			IF IS_SCREEN_FADED_IN()
				PRINT_HELP("RC_T_FAIL", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage = RACE_CREATOR_TUTORIAL_STAGE_TEST_INTRO
				ENDIF
			ENDIF
		BREAK
		CASE RACE_CREATOR_TUTORIAL_STAGE_END1		
			IF (GET_GAME_TIMER() - tutRaceCreator.iTutTimer) > 1000
			AND IS_SCREEN_FADED_IN()
				PRINT_HELP("FMMC_RC_T74", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()	
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_END2
				ENDIF
			ENDIF	
		BREAK
		CASE RACE_CREATOR_TUTORIAL_STAGE_END2		
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("FMMC_RC_T75", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()	
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_END3
				ENDIF
			ENDIF	
		BREAK
		CASE RACE_CREATOR_TUTORIAL_STAGE_END3		
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("FMMC_RC_T76", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()	
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_END4
				ENDIF
			ENDIF	
		BREAK
		CASE RACE_CREATOR_TUTORIAL_STAGE_END4		
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("RC_T_SV1", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()	
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_END5
				ENDIF
			ENDIF	
		BREAK
		CASE RACE_CREATOR_TUTORIAL_STAGE_END5		
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				PRINT_HELP("RC_T_SV2", 10000)
				IF IS_HELP_MESSAGE_BEING_DISPLAYED()	
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_END6
				ENDIF
			ENDIF	
		BREAK
		CASE RACE_CREATOR_TUTORIAL_STAGE_END6		
			IF THE_HELP_MESSAGE_HAS_FINISHED()
				tutRaceCreator.iTutTimer = GET_GAME_TIMER()
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_DONE
				CLEANUP_TUTORIAL()
			ENDIF	
		BREAK	
		 
	ENDSWITCH
	
	
	IF IS_PED_INJURED(PLAYER_PED_ID())
		#IF IS_DEBUG_BUILD
		PRINT_TUT_STRING("Player injured!")
		#ENDIF
	ELSE
		SET_ENTITY_INVINCIBLE(PLAYER_PED_ID(), TRUE)
	ENDIF	
	
	if bShowMenu = FALSE
		DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, GET_CREATOR_SWITCH_CAMERA_BUTTON())
	ELSE	
		if tutRaceCreator.tutorialStage < RACE_CREATOR_TUTORIAL_STAGE_PLACE_CAMERA_SWITCH
			DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, GET_CREATOR_SWITCH_CAMERA_BUTTON())
		ENDIF
		IF IS_SCREEN_FADED_IN()
		AND NOT IS_STRING_NULL_OR_EMPTY(sTutorialDescription)	
			SET_HUD_COMPONENT_POSITION(NEW_HUD_SUBTITLE_TEXT, 0, -0.0775)		
			PRINT_NOW(sTutorialDescription, 1, 1)
		ENDIF
	ENDIF
	
	#IF IS_DEBUG_BUILD
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_S)
			IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
				CLEAR_HELP()
				CLEANUP_TUTORIAL()
				SET_RACE_CREATOR_TUTORIAL_COMPLETE(tutRaceCreator)
				tutRaceCreator.tutorialStage= RACE_CREATOR_TUTORIAL_STAGE_DONE
				MENU_INITILISATION()
			ENDIF
		ENDIF
	#ENDIF
ENDPROC

FUNC BOOL CONVERT_VEHICLE_MODEL_NUM_TO_DLC_MODEL()

	IF g_FMMC_STRUCT.iVehicleModel >= GET_SELECTION_MAX_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iRaceClass)
	AND g_FMMC_STRUCT.iVehicleModel != 99	
	
		INT iDLCVeh = g_FMMC_STRUCT.iVehicleModel - GET_SELECTION_MAX_VEHICLE_TYPE(g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iRaceClass)
		MODEL_NAMES vReturnModel = GET_VALID_DLC_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(g_FMMC_STRUCT.iRaceClass, iDLCVeh, g_FMMC_STRUCT.iRaceType)
	
		g_FMMC_STRUCT.iVehicleModel = ENUM_TO_INT( vReturnModel ) 
		RETURN TRUE
	ENDIF					
	RETURN FALSE			
ENDFUNC

//Visualise the flare positions 
PROC VISUALISE_FLARE_POSITIONS()
	INT i
	FOR i = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfProps -1
		IF sFMMCmenu.iPropLibrary = PROP_LIBRARY_STUNT_SPECIAL
			IF sCurrentVarsStruct.iRaceStatus < TEST_RACE_COUNT_DOWN
				IF sFMMCMenu.iSelectedEntity != i
				AND g_FMMC_STRUCT_ENTITIES.iNumberOfProps != i
					MODEL_NAMES mnProp 
					mnProp = g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].mn
					
					IF mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("PROP_FLARE_01"))
					OR mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("ind_prop_firework_01"))
					OR mnProp = INT_TO_ENUM(MODEL_NAMES, HASH("ind_prop_firework_03"))
						//PRINTLN("PTFX - DRAWING FLARE VISULATION FOR - firework: ", i)
						DRAW_MARKER(MARKER_SPHERE, g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].vPos, <<0.0, 0.0, 0.0>>, <<0.0, 0.0, 0.0>>, << g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].fPTFXTriggerRadius,  g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].fPTFXTriggerRadius,  g_FMMC_STRUCT_ENTITIES.sPlacedProp[i].fPTFXTriggerRadius>>, 200, 150, 0, 100, FALSE, FALSE, EULER_XYZ, FALSE, NULL_STRING(), NULL_STRING(), FALSE)
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDFOR
ENDPROC

// This function converts the iVehicleModel number to be the correct DLC model index selected in the 
// Available Vehicles/Default Vehicles selection of the Race Details menu.
// If a new vehicle is added elsewhere but not here it will cause the model to be a different
// one than the one selected
PROC CONVERT_DLC_MODEL_TO_VEHICLE_MODEL_NUM()
	
	IF g_FMMC_STRUCT.iVehicleModel != 0
	
		MODEL_NAMES mnDLC = INT_TO_ENUM( MODEL_NAMES, g_FMMC_STRUCT.iVehicleModel )
		
		IF mnDLC != DUMMY_MODEL_FOR_SCRIPT AND IS_MODEL_VALID(mnDLC)
			
			PRINTLN("CONVERT_DLC_MODEL_TO_VEHICLE_MODEL_NUM mnDLC = ", GET_MODEL_NAME_FOR_DEBUG(mnDlc))
			DEBUG_PRINTCALLSTACK()
			
			// Note: The number added at the end of each GET_SELECTION_MAX_VEHICLE_TYPE is be the index of the new DLC vehicle
			// after the end of the vanilla list. e.g. if there were two new DLC vehicles in a particular class (say one from Beach 
			// and one from Hipster), then the one from Beach would be + 0 (as it is the 1st new car added in), and the one from
			// Hipster would be + 1 (as it is the 2nd)
			BOOL bAlreadyFound
			INT iVehicleClass, iVehicleIndex
			REPEAT FMMC_VEHICLE_CLASS_TOTAL iVehicleClass
				REPEAT ciRC_MAX_VEHICLES_IN_CORONA iVehicleIndex
					IF GET_DLC_VEHICLE_MODEL_FROM_RACE_TYPE_AND_SELECTION(iVehicleClass, iVehicleIndex) = mnDlc
						
						IF iVehicleClass != g_FMMC_STRUCT.iRaceClass
						AND bAlreadyFound
							PRINTLN("CONVERT_DLC_MODEL_TO_VEHICLE_MODEL_NUM - Found vehicle in class ", iVehicleClass, " but already found and this isn't in default race class!")
							RELOOP
						ENDIF
						
						g_FMMC_STRUCT.iVehicleModel = GET_SELECTION_MAX_VEHICLE_TYPE( g_FMMC_STRUCT.iRaceType, g_FMMC_STRUCT.iRaceClass ) + iVehicleIndex
						bAlreadyFound = TRUE
						PRINTLN("CONVERT_DLC_MODEL_TO_VEHICLE_MODEL_NUM - g_FMMC_STRUCT.iVehicleModel = ", g_FMMC_STRUCT.iVehicleModel," iVehicleClass = ", iVehicleClass, " iVehicleIndex) = ", iVehicleIndex ," g_FMMC_STRUCT.iRaceClass = ", g_FMMC_STRUCT.iRaceClass)
					ENDIF
				ENDREPEAT
			ENDREPEAT
		
		ENDIF
	
	ENDIF
	
ENDPROC

PROC CONSTRAIN_NUMBER_OF_PARTICIPANTS()
	//Cap the number of players as people are somehow using array overruns to bump up the numbers
	IF NOT IS_TRANSFORM_RACE()
		IF g_FMMC_STRUCT.iNumParticipants >= OPTION_RACE_MAX_NO_PLAYERS - 1
			IF IS_TARGET_ASSAULT_RACE()
				g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles = CEIL((TO_FLOAT(OPTION_RACE_MAX_NO_PLAYERS + 1)/2))
			ELSE
				g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles = OPTION_RACE_MAX_NO_PLAYERS + 1
			ENDIF
		ENDIF
	ELSE
		IF g_FMMC_STRUCT.iNumParticipants >= GET_RACE_MAX_NO_TRANSFORM_PLAYERS() - 1
			g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles = GET_RACE_MAX_NO_TRANSFORM_PLAYERS() + 1
		ENDIF
	ENDIF
	
	PRINTLN("CONSTRAIN_NUMBER_OF_PARTICIPANTS - g_FMMC_STRUCT.iNumParticipants: ", g_FMMC_STRUCT.iNumParticipants, " / g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles: ", g_FMMC_STRUCT_ENTITIES.iNumberOfVehicles)
ENDPROC

PROC RESETUP_RACE()
	
	//Convert bike races back
	IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BIKE_AND_CYCLE_P2P
		SET_RACE_TYPE(FMMC_RACE_TYPE_P2P)
	ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BIKE_AND_CYCLE
		PRINTLN("PD RACE TYPE: Setting Race type to FMMC_RACE_TYPE_STANDARD 2")
		SET_RACE_TYPE(FMMC_RACE_TYPE_STANDARD)
	ENDIF
	
	//Convert OnFoot back
	IF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_ON_FOOT_P2P
		SET_RACE_TYPE(FMMC_RACE_TYPE_P2P)
		#IF IS_DEBUG_BUILD
			bOnFootRace = TRUE
		#ENDIF
	ELIF g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_ON_FOOT
		PRINTLN("PD RACE TYPE: Setting Race type to FMMC_RACE_TYPE_STANDARD 3")
		SET_RACE_TYPE(FMMC_RACE_TYPE_STANDARD)
		#IF IS_DEBUG_BUILD
			bOnFootRace = TRUE
		#ENDIF
	ENDIF
	
	PRINTLN("Type of race loaded =", g_FMMC_STRUCT.iRaceType)
	
	IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
		SWAP_CAMERAS(sCamData, sFMMCdata, sFMMCMenu, sCurrentVarsStruct, FALSE,FALSE,FALSE)
		SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, TRUE)
	ENDIF
	
	IF NOT IS_RACE_P2P()
		MOVE_CHECK_POINTS_UP_ONE()
	ELSE // Its a point to point race
		IF g_FMMC_STRUCT.iNumLaps = -1
			g_FMMC_STRUCT.iNumLaps = 2
		ENDIF
	ENDIF
				
	//Sets correct grid menu options based off type
	IF IS_GROUND_RACE_CREATOR()
		SET_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_GRID_TYPE) // Only allow different grid sizes for ground race
	ELSE
		CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet,OPTION_RACE_GRID_TYPE)
	ENDIF
	
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_CLASS_CHOOSE)
	SET_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_TRANSFORM_VEHICLES)
	
	IF IS_GROUND_RACE_CREATOR()
		bIsGroundRace = TRUE
	ELIF IS_BOAT_RACE_CREATOR()
		bIsGroundRace = FALSE
	ELIF IS_AIR_RACE_CREATOR()
		bIsGroundRace = FALSE
		sFMMCmenu.fCreationHeightIncrease = 0.0
		fZMin = 10.0
	ENDIF
	
	DELETE_STARTING_GRID_VEHICLES()
	mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
	PRINTLN(" - 3 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
	REQUEST_MODEL(mnRaceCar)
	
	IF NOT IS_BIT_SET(iLocalBitSet, biMenuSetUpAfterStartPlaced)
		SET_BIT(iLocalBitSet, biMenuSetUpAfterStartPlaced)
	ENDIF
	
	sCurrentVarsStruct.iSubOptionStatus = FMMC_SUB_DEFAULT
	
	CLEANUP_BLIMP(sBlimpSign)
	
ENDPROC

FUNC BOOL PREPARE_RACE_TO_BE_SAVED_OR_PUBLISHED()
	
	sCurrentVarsStruct.creationStats.bSuccessfulSave = FALSE
	
	IF g_FMMC_STRUCT.iRank = 0
		g_FMMC_STRUCT.iRank = 1
	ENDIF
	IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSet, ciVOTING_ENABLED) 
		CLEAR_BIT(g_FMMC_STRUCT.iMissionTypeBitSet, ciMISSION_OPTION_BS_VOTING_DISABLED) 
	ELSE
		SET_BIT(g_FMMC_STRUCT.iMissionTypeBitSet, ciMISSION_OPTION_BS_VOTING_DISABLED) 
	ENDIF
	
	INT i
	FOR i = 0 to GET_SELECTION_MAX_VEHICLE_CLASS(g_FMMC_STRUCT.iRaceType)
		IF NOT IS_BIT_SET(sFMMCmenu.iClassActive, i)
			SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, i)
		ENDIF
	ENDFOR
	
	
	//url:bugstar:4235484 Bobby told me this was causing problems and agreed to take the blam if this lands me in trouble jail
	//CLEAR_BIT(g_FMMC_STRUCT.iMissionTypeBitSet, ciMISSION_OPTION_BS_MISSION_IS_NOT_PLAYABLE)
	
	#IF IS_DEBUG_BUILD
		IF bOnFootRace = TRUE
			IF IS_RACE_P2P()
				SET_RACE_TYPE(FMMC_RACE_TYPE_ON_FOOT_P2P)
			ELSE
				SET_RACE_TYPE(FMMC_RACE_TYPE_ON_FOOT)
			ENDIF
			g_FMMC_STRUCT.iRaceMode = 1
		ENDIF
		IF bMakeJetRace = TRUE
			CLEAR_BIT(g_FMMC_STRUCT.iRaceClassBitSet,FMMC_VEHICLE_CLASS_HELI)
			SET_BIT(g_FMMC_STRUCT.iOptionsMenuBitSet, ciFORCE_VEHICLE_TYPE)
			g_FMMC_STRUCT.iRaceMode = 1
			g_FMMC_STRUCT.iVehicleModel = 99
			PRINTSTRING("THIS IS A JET RACE")PRINTNL()
		ENDIF
	#ENDIF
	
	PRINTLN("PRE CONVERT_VEHICLE_MODEL_NUM_TO_DLC_MODEL g_FMMC_STRUCT.iVehicleModel = ", g_FMMC_STRUCT.iVehicleModel )
	BOOL bValidConvertion = CONVERT_VEHICLE_MODEL_NUM_TO_DLC_MODEL()

	IF g_FMMC_STRUCT.iVehicleModel != 0
	AND bValidConvertion
		MODEL_NAMES mVehicleModel = INT_TO_ENUM( MODEL_NAMES, g_FMMC_STRUCT.iVehicleModel)
		IF mVehicleModel != DUMMY_MODEL_FOR_SCRIPT
			PRINTLN("POST CONVERT_VEHICLE_MODEL_NUM_TO_DLC_MODEL g_FMMC_STRUCT.iVehicleModel = ", GET_MODEL_NAME_FOR_DEBUG(mVehicleModel))
		ENDIF
	ENDIF

	//Check for cycle / bike race only
	IF IS_GROUND_RACE_CREATOR()
	AND NOT IS_STUNT_RACE()
		IF IS_THIS_A_BIKE_ONLY()
		OR IS_THIS_A_CYCLE_ONLY()
			IF IS_RACE_P2P()
				PRINTSTRING("g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BIKE_AND_CYCLE_P2P")PRINTNL()
				SET_RACE_TYPE(FMMC_RACE_TYPE_BIKE_AND_CYCLE_P2P)
			ELSE
				PRINTSTRING("g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_BIKE_AND_CYCLE")PRINTNL()
				SET_RACE_TYPE(FMMC_RACE_TYPE_BIKE_AND_CYCLE)
			ENDIF
		ENDIF
	ENDIF
	
	IF IS_TIMED_EXPLOSION_RACE()
		IF IS_RACE_P2P()
			PRINTLN("g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_ARCADE_RACE_P2P")
			SET_RACE_TYPE(FMMC_RACE_TYPE_ARCADE_RACE_P2P)
		ELSE
			PRINTLN("g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_ARCADE_RACE")
			SET_RACE_TYPE(FMMC_RACE_TYPE_ARCADE_RACE)
		ENDIF
	ENDIF
	
	IF IS_DESTRUCTION_DERBY_RACE()
		IF IS_RACE_P2P()
			PRINTLN("g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_DESTRUCTION_DERBY_P2P")
			SET_RACE_TYPE(FMMC_RACE_TYPE_DESTRUCTION_DERBY_P2P)
		ELSE
			PRINTLN("g_FMMC_STRUCT.iRaceType = FMMC_RACE_TYPE_DESTRUCTION_DERBY")
			SET_RACE_TYPE(FMMC_RACE_TYPE_DESTRUCTION_DERBY)
		ENDIF
	ENDIF
	
	IF CONTENT_IS_USING_ARENA()
		INIT_PUBLIC_ARENA_CREATOR(sFMMCmenu)
	ENDIF
	
	RETURN TRUE
ENDFUNC

PROC ON_GROUND_PROCESSING()
	IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
		
		IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_DOWN)
		AND NOT IS_BIT_SET(sFMMCMenu.iCreatorInfoBitset, ciCIB_TEST_MODE_ACTIVE)
		AND IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("FMMCC_TEST3")
			GO_TO_MENU(sFMMCmenu, sFMMCdata, eFmmc_ON_GROUND_RACE_OPTIONS)
			SET_CREATOR_MENU_SELECTION(sFMMCmenu, 0)
			REFRESH_MENU(sFMMCmenu)
			
			PRINTLN("ON_GROUND_PROCESSING - Opening extra on-ground only top menu")
		ENDIF
				
		IF IS_ENTITY_ALIVE(PLAYER_PED_ID())
		AND IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
			VEHICLE_INDEX viPlayerVeh = GET_VEHICLE_PED_IS_USING(PLAYER_PED_ID())
			IF DOES_ENTITY_EXIST(viPlayerVeh)
			AND IS_ENTITY_ALIVE(viPlayerVeh)
			
				IF IS_ENTITY_ALIVE(sCurrentVarsStruct.viMapEscapeVeh)
					SET_ENTITY_NO_COLLISION_ENTITY(viPlayerVeh, sCurrentVarsStruct.viMapEscapeVeh, FALSE)
				ENDIF
				
				IF DOES_ENTITY_EXIST(sCurrentVarsStruct.obCoronaObject)
					SET_ENTITY_NO_COLLISION_ENTITY(viPlayerVeh, sCurrentVarsStruct.obCoronaObject, FALSE)
					SET_ENTITY_COMPLETELY_DISABLE_COLLISION(sCurrentVarsStruct.obCoronaObject, FALSE)
				ENDIF
				
				IF GET_ENTITY_MODEL(viPlayerVeh) = STROMBERG
				OR GET_ENTITY_MODEL(viPlayerVeh) = TOREADOR
					SET_TRANSFORM_TO_SUBMARINE_USES_ALTERNATE_INPUT(viPlayerCar, TRUE)
					DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_DUCK)						
					
					DISABLE_VEHICLE_WEAPON(TRUE, WEAPONTYPE_DLC_VEHICLE_SUBCAR_MG, viPlayerCar, PLAYER_PED_ID())
					DISABLE_VEHICLE_WEAPON(TRUE, WEAPONTYPE_DLC_VEHICLE_SUBCAR_MISSILE, viPlayerCar, PLAYER_PED_ID())
					DISABLE_VEHICLE_WEAPON(TRUE, WEAPONTYPE_DLC_VEHICLE_SUBCAR_TORPEDO, viPlayerCar, PLAYER_PED_ID())
					HIDE_HUD_COMPONENT_THIS_FRAME(NEW_HUD_RETICLE)
					
					VECTOR vPos = GET_ENTITY_COORDS(viPlayerVeh)
					VECTOR vVel = GET_ENTITY_VELOCITY(viPlayerVeh)
					//VECTOR vRot = GET_ENTITY_ROTATION(viPlayerVeh)
					FLOAT fHeight = cfCameraMinHeight
					
					IF vPos.z < fHeight
						vPos.z = fHeight
						PRINTLN("Limiting player depth")
						IF vVel.z < 0.0
							SET_ENTITY_VELOCITY(viPlayerVeh, <<vVel.x, vVel.y, 0.0>>)
							PRINT_HELP("RCR_DEEP")
						ENDIF
					ENDIF
					
					IF NOT bDriveCam_GivenHelpText
					AND IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("FMMCC_TEST3")
						PRINT_HELP("STRRCE_HELP_1")
						bDriveCam_GivenHelpText = TRUE
					ENDIF
					
					IF IS_MENU_ITEM_SELECTED("FMMC_PRP_ROT")
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_SUB_TURN_HARD_LEFT)
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_SUB_TURN_HARD_RIGHT)
					ENDIF
				ELIF GET_ENTITY_MODEL(viPlayerVeh) = DELUXO
					IF NOT bDriveCam_GivenHelpText
					AND IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("FMMCC_TEST3")
					AND IS_CONTROL_ENABLED(PLAYER_CONTROL, INPUT_VEH_TRANSFORM)
						PRINT_HELP("DELRCE_HELP_1")
						bDriveCam_GivenHelpText = TRUE
					ENDIF
				ENDIF
			ENDIF
			
			IF NOT IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("FMMCC_TEST3")
				DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_BIKE_WINGS)
			ENDIF
		ENDIF
	ELSE
		bDriveCam_GivenHelpText = FALSE
	ENDIF
ENDPROC

PROC PROCESS_RACE_CREATOR_IPLS()
	IF IS_BIT_SET(g_FMMC_STRUCT.iIPLOptions, IPL_ISLAND)
		IF NOT IS_BIT_SET(iIPLLoadBitSet, ciIPLBS_IslandLoaded)
		OR IS_BIT_SET(sFMMCmenu.iFMMCMenuBitset, ciFMMCmenuBS_RefreshIPL)
			IF HEIST_ISLAND_LOADING__LOAD_ISLAND_IPLS()
			AND SET_MISSION_ISLAND_CUSTOMISATION()
				SET_BIT(iIPLLoadBitSet, ciIPLBS_IslandLoaded)
				PRINTLN("PRE_FRAME_CREATOR_IPL_PROCESSING - ciIPLBS_IslandLoaded now set")
				CLEAR_BIT(sFMMCmenu.iFMMCMenuBitset, ciFMMCmenuBS_RefreshIPL)
			ENDIF
		ENDIF
	ELSE
		IF IS_BIT_SET(iIPLLoadBitSet, ciIPLBS_IslandLoaded)
			HEIST_ISLAND_LOADING__UNLOAD_ISLAND_IPLS()
			UNLOAD_MISSION_ISLAND_CUSTOMISATION()
			CLEAR_BIT(iIPLLoadBitSet, ciIPLBS_IslandLoaded)
			PRINTLN("PRE_FRAME_CREATOR_IPL_PROCESSING - ciIPLBS_IslandLoaded cleared")
		ENDIF
	ENDIF
ENDPROC

#IF IS_DEBUG_BUILD
PROC DEBUG_PROCESS_SHOW_PROP_NUMBERS()
	
	IF NOT bShowPropNumbers
		EXIT
	ENDIF
	
	INT iProp
	FOR iProp = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfProps-1
		IF DOES_ENTITY_EXIST(sPropStruct.oiObject[iProp])
			TEXT_LABEL_3 tl3 = iProp
			DRAW_DEBUG_TEXT_ABOVE_ENTITY(sPropStruct.oiObject[iProp], tl3, 0.0)
		ENDIF
	ENDFOR
	
ENDPROC
#ENDIF


//////////////////////////////     Main Loop          //////////////////////////////
SCRIPT	
		
	// JA: Adjust params needed to load in requested race
	IF IS_PAUSE_MENU_REQUESTING_TO_EDIT_A_MISSION()
		PRINTLN("[JA@PAUSEMENU] Set up which file to load into creator", GET_PAUSE_MENU_MISSION_FILE_TO_LOAD())
		sFMMCendStage.iLoadDeleteStage  = ciLOAD_DELETE_STAGE_LOAD
		sFMMCendStage.iMenuReturn		= GET_PAUSE_MENU_MISSION_FILE_TO_LOAD()
	ENDIF
	CLEAN_UP_PAUSE_MENU_MISSION_CREATOR_DATA()
	
	////////////  Set Up 
	PROCESS_PRE_GAME()
	
	IF (HAS_FORCE_CLEANUP_OCCURRED(FORCE_CLEANUP_FLAG_SP_TO_MP))
		SCRIPT_CLEANUP(TRUE)
	ENDIF
	
	IF IS_ARENA_CREATOR()
		INIT_PUBLIC_ARENA_CREATOR(sFMMCmenu)
		PRINTLN("[ARENA] SET_UP_INTERIOR(INTERIOR_V_ARENA)")
		SET_UP_INTERIOR(INTERIOR_V_ARENA)
		SET_MENU_BITS_TRIGGER_PLACED()
	ENDIF
	
	// Used for the model memory budget. Must be initiated at the start.
	INIT_CREATOR_BUDGET()
	
	sFMMCmenu.bAllowMouseInput = TRUE
	sFMMCmenu.bAllowMouseSelection = TRUE
	
	#IF IS_DEBUG_BUILD
		//Make widgets
		CREATE_WIDGETS()
		SET_UP_FMMC_SKIP_NAMES(sFMMCendStage.SkipMenu)
	#ENDIF
		
	IF CAN_CHECK_POINT_BE_PLACED_IN_THE_AIR(sFMMCMenu)
		SET_BIT(iLocalBitSet, bSetCheckPointHeight)	// This will determine wether checkpoints can be rasied through the rest of the creator
	ENDIF
	
	//Set vehicles type to be not locked initially
	CLEAR_BIT(g_FMMC_STRUCT.iOptionsMenuBitSet, ciFORCE_VEHICLE_TYPE)
	
	SET_GRID_TYPE_VEHICLE_BITS(sFMMCmenu)
	SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(TRUE, FMMC_VEHICLE_CLASS_VANS)
	
	CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE()
	
	// Set up the timers to track the time spent creating a mission
	sCurrentVarsStruct.creationStats.iStartTimeMS = GET_GAME_TIMER()
	sCurrentVarsStruct.creationStats.iCurrentTimeMS = GET_GAME_TIMER()
	
	#IF IS_DEBUG_BUILD 
	INITIALIZE_ADDITIONAL_DEBUG_AND_WIDGETS()
	#ENDIF
	
	
	// Main loop.
	
	WHILE TRUE
		#IF IS_DEBUG_BUILD iPrintNum = 0 #ENDIF
		PROCESS_SINGLEPLAYER_MODEL_ON_CREATOR(bIsCreatorModelSetSPTC,bIsMaleSPTC)
		FMMC_FAKE_LEFT_AND_RIGHT_INPUTS_FOR_MENUS(sFMMCmenu)
		
		PROCESS_RACE_CREATOR_IPLS()
		
		// One wait to rule them all. This can be the ONLY wait from here on in.....
		WAIT(0)
						
		PROCESS_PUBLIC_ARENA_CREATOR(sFMMCmenu, sCamData, sCurrentVarsStruct, g_ArenaInterior)
		
		//Prevent recording whilst in the creator
		REPLAY_PREVENT_RECORDING_AND_UI_THIS_FRAME()
		
		PROCESS_CREATOR_EVENTS(sCurrentVarsStruct, sFMMCmenu)
		
		KEEP_CAMERA_WITHIN_WORLD_BOUNDS(sCamData)

		PROCESS_ON_DEMAND_MENU_REFRESHING(sFMMCmenu)
		
		IS_SECONDARY_START_CHECKPOINT_REQUIRED()
		PROCESS_PIT_STOP_MARKER_CHECKPOINT()
		
		FMMC_HANDLE_KEYBOARD_AND_MOUSE(sFMMCmenu, NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive) OR (bShowMenu), bShowMenuHighlight AND bShowMenu)
		IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL) != bLastUseMouseKeyboard
			bLastUseMouseKeyboard = IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
			RESET_UP_BUTTON_HELP()
		ENDIF

		// B*2202378 - Horn is on E and so is Rotate Object
		IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
			IF IS_GAMEPLAY_CAM_RENDERING() AND NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
				DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_HORN)
			ENDIF
		ENDIF
		
		#IF IS_DEBUG_BUILD
		IF bForceEndTest
			SET_RACE_STATUS(TEST_RACE_END)
			bForceEndTest = FALSE
		ENDIF
		
		PROCESS_FORCED_PUBLIC_CREATOR_FOR_DEV(sFMMCmenu, bForcedPublicCreator)
		
		DEBUG_PROCESS_SHOW_PROP_NUMBERS()
		#ENDIF
		
		IF IS_THIS_OPTION_TOGGLEABLE()
			IF GET_FRAME_COUNT() % 10 = 0
				PRINTLN("Disabling INPUT_VEH_HEADLIGHT because this option is toggleable")
			ENDIF
			
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_HEADLIGHT)
		ENDIF
		
		IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL,INPUT_VEH_RADIO_WHEEL)
		ENDIF
		
		IF g_FMMC_STRUCT.bStuntGrid
			IF iSetupStuntInitialStuntGrid = 0
				PRINTLN("DO GRID SETUP FOR STUNT")
				SET_BIT(iLocalBitSet,bMakeNewGridNeeded)
				iSetupStuntInitialStuntGrid = 1
			ENDIF
		ELSE
			IF iSetupStuntInitialStuntGrid = 1
				iSetupStuntInitialStuntGrid = 0
			ENDIF
		ENDIF
		
		FMMC_UPDATE_MENU_EXCLUSIVITY_IN_TEST_MODE(sFMMCdata)
		
		MAINTAIN_CHECKPOINT_PEDS()
		
		HANDLE_ARENA_INTERIOR_ENTITY_CHANGE(sFMMCMenu, sCamData, vArenaCamCoords, g_ArenaInterior, sPropStruct)
		
		PROCESS_CREATOR_ARENA(sFMMCdata, sFMMCmenu, g_ArenaInterior, interiorArena_VIPLounge, sCamData, sFMMCMenu.bRefreshArena, IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive))
		
		IF sFMMCData.bArenaCamStuck
			REFRESH_ARENA(sFMMCMenu, FALSE, TRUE)		
		ENDIF
		IF sFMMCData.bClearPlacedStuffForMajorArenaChange
			FMMC_REMOVE_ALL_CHECKPOINTS(sCheckpointStruct)
			
			DELETE_STARTING_GRID_VEHICLES()
			DELETE_CHECKPOINT_RESPAWN_VEHICLES()
			
			FMMC_REMOVE_ALL_PROPS(sPropStruct, TRUE)
			FMMC_REMOVE_ALL_DYNOPROPS(sDynoPropStruct, TRUE, sObjStruct)
			
			FMMC_REMOVE_ALL_UNITS(sUnitStruct, TRUE)
			
			CLEAR_BIT(g_FMMC_STRUCT.iPhoto, FMMC_PHOTO_TAKEN)
			g_FMMC_STRUCT.vDetailsPhotoPos = <<0, 0, 0>>
			
			PRINTLN("[TMS][ARENACREATOR][ARENA] Clearing certain placed things due to bClearPlacedStuffForMajorArenaChange")
			sFMMCData.bClearPlacedStuffForMajorArenaChange = FALSE
		ENDIF
		
		bShowMenuHighlight = FALSE	
		#IF IS_DEBUG_BUILD
		#IF SCRIPT_PROFILER_ACTIVE
		SCRIPT_PROFILER_START_OF_FRAME()
		#ENDIF
		#ENDIF	
				
		sCurrentVarsStruct.bDiscVisible = FALSE	
		sCurrentVarsStruct.bCanCreateADecalThisFrame = TRUE	
		
		IF HAS_RESUMED_FROM_SUSPEND()
			PRINTLN("[MMacK][Connected] Resumed")
			sCurrentVarsStruct.iEntityCreationStatus = STAGE_DEAL_WITH_RECREATING_MISSION
			sCurrentVarsStruct.iMenuState = MENU_STATE_PAN_CAM
		ENDIF
		
		IF NOT bHasStuntAudioBeenLoaded
			PRINTLN("[JJT] Loading in Stunt audio banks")
			IF REQUEST_SCRIPT_AUDIO_BANK("DLC_STUNT/STUNT_RACE_01")
			AND REQUEST_SCRIPT_AUDIO_BANK("DLC_STUNT/STUNT_RACE_02")
			AND REQUEST_SCRIPT_AUDIO_BANK("DLC_STUNT/STUNT_RACE_03")
				PRINTLN("[JJT] STUNT AUDIO BANKS LOADED")
				bHasStuntAudioBeenLoaded = TRUE
			ENDIF
		ENDIF
		
		IF NOT bHasAirAudioBeenLoaded
			PRINTLN("[JS] Loading in Air/Transform audio banks")
			IF REQUEST_SCRIPT_AUDIO_BANK("DLC_AIRRACES/AIR_RACE_01")
			AND REQUEST_SCRIPT_AUDIO_BANK("DLC_AIRRACES/AIR_RACE_02")
				PRINTLN("[JS] AIR/TRANSFORM AUDIO BANKS LOADED")
				bHasAirAudioBeenLoaded = TRUE
			ENDIF
		ENDIF
		
		IF NOT bHasTransformEffectsLoaded
			REQUEST_NAMED_PTFX_ASSET("scr_as_trans")
			IF HAS_NAMED_PTFX_ASSET_LOADED("scr_as_trans")
				PRINTLN("[JS] Transform PTFX loaded")
				bHasTransformEffectsLoaded = TRUE
			ENDIF
		ENDIF
		
		BOOL bHideRadar = FALSE		
		IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
			sCurrentVarsStruct.creationStats.iCreatingTimeMS += GET_GAME_TIMER() - sCurrentVarsStruct.creationStats.iCurrentTimeMS
			FM_MAINTAIN_MISSION_DENSITYS_THIS_FRAME()
			
			FMMC_MAINTAIN_TIME_AND_WEATHER(g_FMMC_STRUCT.iTimeOfDay)
			IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)	
				DISABLE_ADDITIONAL_CONTROLS()
			ENDIF
			FMMC_HIDE_HUD_ELEMENTS(sFMMCdata, sFMMCmenu, bHideRadar)
			MAINTAIN_CAMERA_ROTATION_LIMITS(sCamData, sFMMCmenu.sActiveMenu, sCurrentVarsStruct, bInitialIntroCamSetup, bInitialIntroCamWarp)
			DEAL_WITH_PHOTO_PREVIEW(PPS, sFMMCendStage.sTakePhotoVars, sCurrentVarsStruct.iMenuState, sFMMCmenu.sActiveMenu = eFmmc_PHOTO_CAM_BASE AND iIntroCamPlacementStage = 2 AND NOT IS_BIT_SET(sFMMCmenu.iMiscBitSet, bsHidePreviewPhoto),sFMMCmenu.sActiveMenu = eFmmc_PHOTO_CAM_BASE)
			DEAL_WITH_THE_PLACING_INTRO_CAM(SF_Movie_Gallery_Shutter_Index, sFMMCmenu.sActiveMenu, iIntroCamPlacementStage, bInitialIntroCamSetup, bShowMenu, sCurrentVarsStruct.iMenuState,sCurrentVarsStruct.iEntityCreationStatus)
			CONSTRAIN_NUMBER_OF_PARTICIPANTS()
		ENDIF
		sCurrentVarsStruct.creationStats.iCurrentTimeMS = GET_GAME_TIMER()
		
		IF sFMMCmenu.iEntityCreation != CREATION_TYPE_CHECKPOINT
		AND sFMMCmenu.iEntityCreation != CREATION_TYPE_SECONDARY_CHECKPOINT
			CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER)
			CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_WATER_SECONDARY)
			CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_AIR)
			CLEAR_BIT(sFMMCmenu.iCurrentCheckpointBitset, ciCHECKPOINT_AIR_SECONDARY)
		ENDIF
		
		//Add all the rockstar blips to the map
		DISPLAY_ALL_CURRENT_ROCKSTAR_CREATED(sFMMCendStage.sRocStarCreatedVars, sGetUGC_content)
		
		//Handles the race path display feature (if it is enabled)
		MAINTAIN_RECORDED_PATH()
						
		// Tracking time in creator mode
		IF SCRIPT_IS_CLOUD_AVAILABLE()
			TRACK_TIME_IN_CREATOR_MODE()
		ENDIF

		// James A: Pause menu launching new mission / mode
		IF IS_PAUSE_MENU_REQUESTING_TRANSITION()
			sCurrentVarsStruct.iEntityCreationStatus = STAGE_DEAL_WITH_FINISHING
		ENDIF
		
		// Brenda: MainTransition is launching a new mission / mode
		IF IS_TRANSITION_TELLING_CREATOR_TO_CLEANUP()
			sCurrentVarsStruct.iEntityCreationStatus = STAGE_DEAL_WITH_FINISHING
			TRIGGER_TRANSITION_MENU_ACTIVE(TRUE) 
			PRINTLN("[JA@PAUSEMENU] Clean up race creator due to IS_TRANSITION_TELLING_CREATOR_TO_CLEANUP")
			SCRIPT_CLEANUP(TRUE)
		ENDIF
		
		//setup doors
		CREATOR_DOORS_SETUP(iDoorSlowLoop,iDoorSetupStage, FMMC_TYPE_RACE)
		
		DO_BLIMP_SIGNS(sBlimpSign, sCurrentVarsStruct.iMenuState = STAGE_DEAL_WITH_FINISHING)
		
		//B*2830391 - Continue creating the starting grid if the player has cancelled moving it
		IF bNeedToFinishStartGrid
			IF MAKE_START_GRID_VEHICLES(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint,g_FMMC_STRUCT.fRaceStartHeading, TRUE)
				bNeedToFinishStartGrid = FALSE
			ENDIF
		ENDIF
		
		PRINTLN("[TEMPPRINT] sFMMCMenu.fCurrentAxisRotation = ", sFMMCMenu.fCurrentAxisRotation)
		
		IF IS_BIT_SET(iHelpBitSet, biInsertedCheckPoint)
			IF NOT IS_BIT_SET(sFMMCmenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_BLOCK_TYPE_CHANGE)
				SET_BIT(sFMMCmenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_BLOCK_TYPE_CHANGE)
				REFRESH_MENU(sFMMCmenu)
			ENDIF
		ELSE
			IF IS_BIT_SET(sFMMCmenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_BLOCK_TYPE_CHANGE)
				CLEAR_BIT(sFMMCmenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_BLOCK_TYPE_CHANGE)
				REFRESH_MENU(sFMMCmenu)
			ENDIF
		ENDIF
		
		#IF IS_DEBUG_BUILD
		IF IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD5)
			TEXT_LABEL_63 tlDebugTextLeft = "Underwater Placement Allowed: "
			tlDebugTextLeft += BOOL_TO_INT(IS_UNDERWATER_PLACEMENT_ALLOWED(sFMMCmenu))
			DRAW_DEBUG_TEXT_2D(tlDebugTextLeft, <<0.25, 0.25, 0.5>>)
			
			TEXT_LABEL_63 tlDebugTextLeft2 = "Recording Allowed: "
			tlDebugTextLeft2 += BOOL_TO_INT(g_sMPtunables.bENABLE_AC_VEHICLE_RECORDING)
			tlDebugTextLeft2 += " || Seamines: "
			tlDebugTextLeft2 += BOOL_TO_INT(g_sMPtunables.bAC_ENABLE_SEAMINES_CREATORS)
			DRAW_DEBUG_TEXT_2D(tlDebugTextLeft2, <<0.25, 0.5, 0.5>>)
			
			IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD4)
				g_sMPtunables.bENABLE_AC_VEHICLE_RECORDING = !g_sMPtunables.bENABLE_AC_VEHICLE_RECORDING
				g_sMPTunables.bAC_ENABLE_SEAMINES_CREATORS = !g_sMPTunables.bAC_ENABLE_SEAMINES_CREATORS
			ENDIF
		ENDIF
		#ENDIF
		
		IF sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION
		OR sCurrentVarsStruct.iMenuState = MENU_STATE_TEST_MISSION_SECONDARY
			SET_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_TEST_MODE_ACTIVE)
		ELSE
			CLEAR_BIT(sFMMCMenu.iCreatorInfoBitset, ciCIB_TEST_MODE_ACTIVE)
		ENDIF
		
		#IF IS_DEBUG_BUILD
		DRAW_PROP_LINE(sCurrentVarsStruct,sPropStruct)
		#ENDIF
								
		//On-ground processing
		ON_GROUND_PROCESSING()
		
		
		
		#IF IS_DEBUG_BUILD
//		DRAW_ANGLED_AREA(vAngledAreaDebug_1, vAngledAreaDebug_2, fAngledAreaDebug_Width, 255, 100, 100, 190)
//		DRAW_DEBUG_SPHERE(vAngledAreaDebug_1, 5.0, 0, 255, 0, 255)
//		DRAW_DEBUG_SPHERE(vAngledAreaDebug_2, 5.0, 0, 0, 255, 255)
//		
//		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD1)
//			vAngledAreaDebug_1 = GET_ENTITY_COORDS(PLAYER_PED_ID())
//			float fFloor = 0
//			GET_GROUND_Z_FOR_3D_COORD(vAngledAreaDebug_1, fFloor)
//			vAngledAreaDebug_1.z = fFloor
//		ENDIF
//		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD2)
//			vAngledAreaDebug_2 = GET_ENTITY_COORDS(PLAYER_PED_ID())
//		ENDIF
//		IF IS_KEYBOARD_KEY_PRESSED(KEY_RIGHT)
//			fAngledAreaDebug_Width += GET_FRAME_TIME() * 5
//		ENDIF
//		IF IS_KEYBOARD_KEY_PRESSED(KEY_LEFT)
//			fAngledAreaDebug_Width -= GET_FRAME_TIME() * 5
//		ENDIF
//		
//		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD5)
//			PRINTLN("vAngledAreaDebug_1 : ", vAngledAreaDebug_1)
//			PRINTLN("vAngledAreaDebug_2 : ", vAngledAreaDebug_2)
//			PRINTLN("fAngledAreaDebug_Width : ", fAngledAreaDebug_Width)
//		ENDIF
		#ENDIF
		
		SWITCH sCurrentVarsStruct.iEntityCreationStatus
			CASE STAGE_CHECK_TO_LOAD_CREATION
				PRINTSTRING("STAGE_CHECK_TO_LOAD_CREATION")PRINTNL()				
				IF g_bFMMC_LoadFromMpSkyMenu = TRUE
				
					IF LOAD_A_MISSION_INTO_THE_CREATOR(sGetUGC_content, sFMMCendStage, g_sFMMC_LoadedMission)
						IF g_FMMC_STRUCT.bMissionIsPublished
							sFMMCmenu.bRaceTestPrimaryCompleted = TRUE
							sFMMCmenu.bRaceTestSecondaryCompleted = TRUE
						ENDIF
						IF IS_BIT_SET(g_FMMC_STRUCT.biTeamTestComplete, 0)
							PRINTLN("Setting bRaceTestPrimaryCompleted to TRUE due to g_FMMC_STRUCT.biTeamTestComplete")
							sFMMCmenu.bRaceTestPrimaryCompleted = TRUE
						ENDIF
						IF IS_BIT_SET(g_FMMC_STRUCT.biTeamTestComplete, 1)
							PRINTLN("Setting bRaceTestSecondaryCompleted to TRUE due to g_FMMC_STRUCT.biTeamTestComplete")
							sFMMCmenu.bRaceTestSecondaryCompleted = TRUE
						ENDIF
						sCurrentVarsStruct.iEntityCreationStatus = STAGE_DEAL_WITH_LOADING	
						IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartPos)
							sCamData.camPos = g_FMMC_STRUCT.vStartPos + <<0,-0.5, 20>>
						ENDIF
						
						sFMMCMenu.iForcedWeapon = GET_CREATOR_WEAPON_INDEX_FROM_WEAPON_TYPE(GET_DEATHMATCH_CREATOR_RESPAWN_WEAPON(g_FMMC_STRUCT_ENTITIES.iWeaponPallet))
					ENDIF
					
					INT iCount
					REPEAT GET_FMMC_MAX_WORLD_PROPS() iCount
						IF g_FMMC_STRUCT_ENTITIES.sWorldProps[iCount].mn = prop_cctv_cam_06a
						OR g_FMMC_STRUCT_ENTITIES.sWorldProps[iCount].mn = prop_cctv_cam_07a
							REMOVE_WORLD_PROP(iCount)
							iCount--
						ENDIF
					ENDREPEAT
					
				ELSE
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_LOAD
				ENDIF
			BREAK
			CASE STAGE_ENTITY_PLACEMENT_LOAD
				REQUEST_MODEL(mnRaceCar)
				IF HAS_MODEL_LOADED(mnRaceCar)
					IF HAS_ADDITIONAL_TEXT_LOADED(ODDJOB_TEXT_SLOT)
						IF LOAD_MENU_ASSETS()
							SET_BIT(iLocalBitSet,bMakeNewGridNeeded)
							GET_RACE_CAR_DIMENSIONS()
							
							IF HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator)
								CHECK_FOR_END_CONDITIONS_MET()
							ENDIF
							
							MENU_INITILISATION()
							IF g_sMPTunables.bRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_ENABLE
								POPULATE_VEHICLE_MODEL_CHECKPOINTS_FOR_CREATOR()
							ENDIF
							PRINTSTRING("EveryThingLoaded")PRINTNL()
							sCurrentVarsStruct.iEntityCreationStatus = STAGE_CG_TO_NG_WARNING
						ELSE
							PRINTSTRING("LOAD_MENU_ASSETS() = FALSE")PRINTNL()
						ENDIF
					ELSE
						PRINTSTRING("IF HAS_ADDITIONAL_TEXT_LOADED(MISSION_TEXT_SLOT) = FALSE")PRINTNL()
					ENDIF
				ENDIF
			BREAK
			CASE STAGE_CG_TO_NG_WARNING
				IF g_FMMC_STRUCT.bIsUGCjobNG
				OR IS_STRING_EMPTY(g_FMMC_STRUCT.tl63MissionName)
				OR DRAW_CG_TO_NG_WARNING()
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
				ENDIF
			BREAK
			CASE STAGE_ENTITY_PLACEMENT_SETUP
				
				IF g_sMPTunables.bRACE_CREATOR_PREVENT_VALID_WARP_DESTINATIONS_WITH_PROP_INTERSECTIONS
					PROCESS_CHECKPOINT_WARP_DESTINATION_INVALIDATION()
				ENDIF
				
				IF (NOT HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator))
					DO_RACE_CREATOR_TUTORIAL_V2()
					IF bShowMenu = FALSE
						IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
							HIDE_HUD_AND_RADAR_THIS_FRAME()
						ENDIF
						sCurrentVarsStruct.bDisableEditingDuringTutorial = TRUE
					ELSE
						sCurrentVarsStruct.bDisableEditingDuringTutorial = FALSE
					ENDIF
				ENDIF
				
				IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
				AND sCurrentVarsStruct.iEntityCreationStatus  != STAGE_DEAL_WITH_FINISHING
				AND sCurrentVarsStruct.iEntityCreationStatus  != STAGE_ENTITY_PLACEMENT_END_MENU
					IF bHideRadar
						SET_BIGMAP_ACTIVE(FALSE, FALSE)
					ELSE
						SET_BIGMAP_ACTIVE(TRUE, FALSE)
					ENDIF
					IF MAINTAIN_FMMC_RADIO(sFMMCmenu, menuScrollController)
						REFRESH_MENU(sFMMCMenu)
						sCurrentVarsStruct.bResetUpHelp  = TRUE
						RESET_UP_BUTTON_HELP()
						iTestModeRadioStation = GET_PLAYER_RADIO_STATION_INDEX()
						PRINTLN("[JJT][RADIO] Saved, music to ", iTestModeRadioStation, ". ", GET_RADIO_STATION_NAME(iTestModeRadioStation))
					ENDIF
				ENDIF
				
				//Deal with the camera
				IF g_TurnOnCreatorHud // *1028298 - Check for brenda
					CONTROL_CAMERA_AND_CORONA()	
					HANDLE_MOUSE_ENTITY_SELECTION(IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive))
				ENDIF
				
				IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
				OR IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
					DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_SPECIAL_ABILITY) //TURN OFF SPECIAL ABILITY
					DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_SHUFFLE) //TURN OFF SHUFFLE
					DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_ROOF) //TURN OFF ROOF/HYDRAULIC LEGS
					
					IF sFMMCmenu.sActiveMenu = eFmmc_RACE_CREATOR_RECORDINGS 
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL,INPUT_VEH_NEXT_RADIO)
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL,INPUT_VEH_PREV_RADIO)
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL,INPUT_VEH_NEXT_RADIO_TRACK)
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL,INPUT_VEH_PREV_RADIO_TRACK)
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL,INPUT_VEH_RADIO_WHEEL)
					ENDIF
				ENDIF
				
				REMOVE_TEMP_ENTITES_IF_NOT_NEEDED(sFMMCmenu.iEntityCreation)
				
				IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
					#IF IS_DEBUG_BUILD												
					// [LM][CopyAndPaste] - Needs to be above the MAINTAIN placed entity kind of functions.
					PROCESS_COPY_PASTE_FRONTEND_LOGIC(sCurrentVarsStruct)
					sFMMCMenu.iCopyFromEntity = -1
					sFMMCMenu.iCopyFromEntityTeam = -1
					IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vPostMissionPos[sFMMCmenu.iSelectedTeam])
						DRAW_MARKER(MARKER_SPHERE, g_FMMC_STRUCT.vPostMissionPos[sFMMCmenu.iSelectedTeam], <<0,0,0>>, <<0,0,0>>, <<1.0,1.0,1.0>>, 0, 0, 255, 100, FALSE, TRUE)
					ENDIF
					#ENDIF
					
					MAINTAIN_SWITCHED_RACE_REQUIREMENTS()
					RESET_MAINTAIN_PLACED_ENTITY_VARIABLES(iLocalBitSet, sCurrentVarsStruct)
					MAINTAIN_PLACED_TRIGGER_LOCATION(g_FMMC_STRUCT.vStartPos, sStartEndBlips.biStart, sStartEndBlips.ciStartType, g_FMMC_STRUCT.vCameraPanPos, bCameraPanBlip, bPhotoBlip)
					MAINTAIN_PLACED_ENTITIES(sFMMCmenu, sHCS, sCurrentVarsStruct, sPedStruct, sVehStruct, sWepStruct, sObjStruct, sLocStruct, sTrainCreationStruct, sPropStruct, sDynoPropStruct, sInvisibleObjects, sFMMCdata, g_CreatorsSelDetails, sFMMCendStage, sCamData, iLocalBitSet)
					MAINTAIN_PLACED_CHECKPOINTS()
					MAINTAIN_WORLD_PROPS(sFMMCmenu,sCurrentVarsStruct, iLocalBitSet)
					MAINTAIN_TRANSFORM_MODEL_MANAGEMENT()
					MAINTAIN_PLACED_UNITS(sUnitStruct, sCurrentVarsStruct, sFMMCmenu, sFMMCdata, sFMMCendStage, sHCS, iLocalBitSet)
					
					IF NOT FMMC_IS_ROCKSTAR_DEV()
						MAINTAIN_PLACED_PUBLIC_ZONES(sCurrentVarsStruct, iLocalBitSet, sFMMCmenu, bi_ZoneBlip)
					ELSE
						MAINTAIN_PLACED_ZONES(sCurrentVarsStruct, iLocalBitSet, sFMMCmenu)
					ENDIF
					
					IF sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_BASE
					OR sFMMCmenu.sActiveMenu = eFmmc_TRANSFORM_VEHICLE_CUSTOM
						MAINTAIN_TRANSFORM_VEHICLES()
					ENDIF
					IF g_FMMC_STRUCT.iRaceClass != -1
						DEAL_WITH_OPTION_CHANGES()
					ENDIF
					
					HANDLE_MAP_EXITING_PLAYERS(TRUE)					
				ENDIF
				
				IF IS_TRANSFORM_RACE()
				AND g_sMPTunables.bRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_ENABLE
					PROCESS_CHECKPOINT_MODEL_CHANGED_AMENDMENT_REQUIRED()
				ENDIF
				
				SWITCH sCurrentVarsStruct.iMenuState
					CASE MENU_STATE_DEFAULT
#IF IS_DEBUG_BUILD
						IF sFMMCmenu.sActiveMenu != eFmmc_TOP_MENU
						AND HAS_CREATOR_SEARCH_BEEN_TRIGGERED()
							sCurrentVarsStruct.iMenuState = MENU_STATE_SEARCH
						ELSE // Else rest of function
#ENDIF
						// This was spamming so added a NOT as the native needs to be inverted - for some reason..
						IF NOT GET_TOGGLE_PAUSED_RENDERPHASES_STATUS()
							RESET_PAUSED_RENDERPHASES()
						ENDIF
						
						SET_FAR_RIGHT_TITLE_POSITION_HUD_THIS_FRAME()
		
						#if IS_DEBUG_BUILD
						IF bMakeJetRace = TRUE
							IF NOT IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSet, ciFORCE_VEHICLE_TYPE)
								CLEAR_BIT(g_FMMC_STRUCT.iRaceClassBitSet,FMMC_VEHICLE_CLASS_HELI)
								SET_BIT(g_FMMC_STRUCT.iOptionsMenuBitSet, ciFORCE_VEHICLE_TYPE)
								g_FMMC_STRUCT.iRaceMode = 1
								g_FMMC_STRUCT.iVehicleModel = 99
								SET_RACE_CLASS(FMMC_VEHICLE_CLASS_PLANE)
								
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_INDUSTRIAL)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_UTILITY)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_VANS)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SUPER)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SPORTS)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_COUPES)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_MUSCLE)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SEDANS)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_CLASSICS)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SUV)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_COMPACTS)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_OFF_ROAD)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_BIKES)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_CYCLES)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SPECIAL)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_WEAPONISED)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_CONTENDER)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_OPEN_WHEEL)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_GOKART)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_TUNER)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW_T1)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW_T2)
								SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW_T3)
								
								SET_BIT(g_FMMC_STRUCT.iRaceClassBitSet, g_FMMC_STRUCT.iRaceClass)
								
								IF mnRaceCar != DUMMY_MODEL_FOR_SCRIPT
									SET_MODEL_AS_NO_LONGER_NEEDED(mnRaceCar)
								ENDIF
								
								mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
								PRINTLN(" - 2 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
								REQUEST_MODEL(mnRaceCar)
								
							ENDIF
						ENDIF
						
						#ENDIF
						
						IF NOT IS_PLAYER_SWITCH_IN_PROGRESS()
								
							CHECK_FOR_END_CONDITIONS_MET()
							
							IF sFMMCmenu.sActiveMenu = eFmmc_MAIN_MENU_BASE
								SET_AREA_GOOD_FOR_PLACEMENT(sCurrentVarsStruct, FALSE)
								sCurrentVarsStruct.bFirstShapeTestCheckDone = FALSE
								sCurrentVarsStruct.sCoronaShapeTest.bDoStartShapeTest = FALSE
								sCurrentVarsStruct.sCoronaShapeTest.stiShapeTest  = NULL	
							ENDIF
							
							IF SHOULD_MENU_BE_DRAWN(sFMMCData, sFMMCMenu, sCurrentVarsStruct, menuScrollController, 2, sFMMCmenu.sActiveMenu = eFmmc_TOP_MENU, bShowMenu)
							AND NOT FMMC_PROCESS_ENTITY_LIST_MENU(sFMMCMenu, sFMMCData, sCurrentVarsStruct)	
							
								bShowMenuHighlight = TRUE
								FMMC_DO_MENU_ACTIONS(	RETURN_CIRCLE_MENU_SELECTIONS(),
														sCurrentVarsStruct, sFMMCmenu, 
														sFMMCData, sFMMCendStage, sHCS)
								
								IF sFMMCmenu.sActiveMenu != eFmmc_CHECKPOINT_BASE
									CLEAR_BIT(iHelpBitSet, bCanInsertCheck)
								ENDIF
								
								DEAL_WITH_SETTING_HEIGHT_ON_ENTITY(sFMMCmenu, sCamData, sCurrentVarsStruct, IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround), CAN_HEIGHT_BE_SET_FOR_ENTITY(sFMMCmenu, sFMMCmenu.iEntityCreation, FALSE), fZMin)
								
								IF g_sMenuData.bHelpCreated = FALSE
								AND sCurrentVarsStruct.iMenuState != MENU_STATE_TITLE
									PRINTLN("RESETTING HELP")
									RESET_UP_BUTTON_HELP()
								ENDIF
								DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_NEXT_CAMERA)
								
								IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)	
									IF DOES_ENTITY_EXIST(viPlayerCar)
										IF IS_PED_UNINJURED(PLAYER_PED_ID())
											IF NOT IS_PED_IN_VEHICLE(PLAYER_PED_ID(),viPlayerCar)
												DELETE_VEHICLE(viPlayerCar)
											ENDIF
										ENDIF
									ENDIF
								ENDIF
								
								IF sCurrentVarsStruct.iMenuState != MENU_STATE_SWITCH_CAM
									BOOL bReloadMenu
									bReloadMenu = FALSE
									IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
										DEAL_WITH_SKY_CAM_SWITCH(sFMMCdata,bSwitchingCam,vSwitchVec,sCamData, bReloadMenu)
									ELSE
										DEAL_WITH_PLAYER_WARP_TO_ITEM(sFMMCdata,bSwitchingCam,vSwitchVec,fSwitchHeading, bReloadMenu, IS_BOAT_RACE_CREATOR())
									ENDIF
									IF bReloadMenu
										REFRESH_MENU(sFMMCMenu)
									ENDIF
								ENDIF
								
								IF sFMMCMenu.bToggleFixturePreview
									sFMMCMenu.bPreviewHiddenFixtures = !sFMMCMenu.bPreviewHiddenFixtures
									
									IF sFMMCMenu.bPreviewHiddenFixtures
										HIDE_PROPS()
									ELSE
										CLEANUP_HIDE_PROPS()
									ENDIF
									
									sFMMCMenu.bToggleFixturePreview = FALSE
									REFRESH_MENU(sFMMCMenu)
								ENDIF
								
								SWITCH sFMMCmenu.iEntityCreation
									CASE - 1
										sCurrentVarsStruct.iHoverEntityType  = -1
										if sFMMCmenu.sActiveMenu != eFmmc_TOP_MENU
										AND sFMMCmenu.sActiveMenu != eFmmc_MAIN_OPTIONS_BASE
											UPDATE_THE_CORONA_DISC_VALUES(sCurrentVarsStruct, NULL, TRUE, TRUE, fDEFAULT_PLACEMENT_DISC_HEIGHT)
										ELSE
											UPDATE_THE_CORONA_DISC_VALUES(sCurrentVarsStruct, NULL, TRUE, TRUE, fDEFAULT_PLACEMENT_DISC_HEIGHT, FALSE)
										ENDIF
									BREAK
									CASE CREATION_TYPE_PAN_CAM
										BOOL bResetCamMenu
										bResetCamMenu = FALSE
										MAINTAIN_PLACING_INTRO_CAMERAS(sFMMCmenu, bCameraTriggerBlip, bResetCamMenu, bInitialIntroCamSetup)
										UPDATE_THE_CORONA_DISC_VALUES(sCurrentVarsStruct, NULL, TRUE, TRUE, fDEFAULT_PLACEMENT_DISC_HEIGHT, FALSE)
										IF bResetCamMenu
											sCurrentVarsStruct.bResetUpHelp = TRUE
											REFRESH_MENU(sFMMCMenu)
										ENDIF
										BREAK
									CASE CREATION_TYPE_TRIGGER 									
										DEAL_WITH_SELECTING_TRIGGER_LOCATION()
										BREAK
									CASE CREATION_TYPE_WEAPONS 											
										DO_WEAPON_CREATION(sWepStruct, sObjStruct, sCurrentVarsStruct, sHCS, sFMMCmenu, sFMMCdata,sFMMCendStage, FMMC_MAX_WEAPONS, FALSE, iLocalBitSet)
										BREAK
									CASE CREATION_TYPE_FMMC_ZONE
										IF sFMMCmenu.sActiveMenu = eFmmc_PUBLIC_ZONES
											DO_PUBLIC_ZONE_CREATION(sCurrentVarsStruct, sFMMCmenu, GET_MAX_PLACED_ZONES())
											DRAW_GENERIC_BIG_DOUBLE_NUMBER(g_FMMC_STRUCT_ENTITIES.iNumberOfZones, GET_MAX_PLACED_ZONES(), "FMMCCMENU_18T", -1)
										ELSE	
											DO_ZONE_CREATION(sCurrentVarsStruct, sFMMCmenu, sFMMCendStage)
											DRAW_GENERIC_BIG_DOUBLE_NUMBER(g_FMMC_STRUCT_ENTITIES.iNumberOfZones,  GET_MAX_PLACED_ZONES(),	"FMMCCMENU_18", -1, HUD_COLOUR_GREEN)
										ENDIF
									BREAK
									CASE CREATION_TYPE_PROPS 
										
										IF sFMMCMenu.iAlarmPreviewSoundID >= 0
											IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
												sFMMCmenu.vCamPos = GET_GAMEPLAY_CAM_COORD()
											ELSE
												sFMMCmenu.vCamPos = GET_CAM_COORD(sCamData.cam)
											ENDIF
											UPDATE_SOUND_COORD(sFMMCMenu.iAlarmPreviewSoundID, sFMMCMenu.vCamPos)
										ENDIF
										IF IS_BIT_SET(sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_REFRESH_MENU)
											REFRESH_MENU(sFMMCmenu)
											CLEAR_BIT(sFMMCmenu.iSnappingBitset, ciBS_SNAPPING_REFRESH_MENU)
										ENDIF
										DO_PROP_CREATION(sPropStruct, sVehStruct, sObjStruct, sCurrentVarsStruct, sHCS, sFMMCmenu, sFMMCdata,sFMMCendStage, sCamData, sPedStruct, sTrainCreationStruct, GET_FMMC_MAX_NUM_PROPS(), iLocalBitSet)
										BREAK								
									CASE CREATION_TYPE_DYNOPROPS 
										DO_DYNOPROP_CREATION(sDynoPropStruct, sPropStruct, sVehStruct, sCurrentVarsStruct, sHCS, sFMMCmenu, sFMMCdata, sFMMCendStage, sCamData, sPedStruct, sTrainCreationStruct, FMMC_MAX_NUM_DYNOPROPS, iLocalBitSet)
										BREAK								
									CASE CREATION_TYPE_STUNT_JUMPS
										DO_STUNTJUMP_CREATION(sStuntJump, sCurrentVarsStruct, sFMMCmenu, sFMMCdata, sFMMCendStage, fStuntCamZ)									
										BREAK							
									CASE CREATION_TYPE_CHECKPOINT
									CASE CREATION_TYPE_SECONDARY_CHECKPOINT
										RACE_LENGTH_TEXT()	
										
										IF sFMMCMenu.iSelectedEntity = -1
											IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
											AND NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.vStartPos)
												IF NOT GRID_IS_CLOSE_ENOUGH_TO_TRIGGER(g_FMMC_STRUCT.vStartingGrid)
													PICK_UP_PLACED_ENTITY(sCurrentVarsStruct, sFMMCmenu, CREATION_TYPE_CHECKPOINT, 0)
													IF sFMMCMenu.iSelectedEntity > -1
														sCurrentVarsStruct.fCreationHeading = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].fCheckPointRespawn
														sFMMCmenu.fCreationHeightIncrease = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPoint.z
													ENDIF
													sCurrentVarsStruct.fCreationHeading = g_FMMC_STRUCT.fRaceStartHeading
												ENDIF
											ENDIF
											IF IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
											AND g_FMMC_STRUCT.iNumberOfCheckPoints > 0
												IF sFMMCmenu.iSelectedEntity = -1
													sFMMCmenu.iSelectedEntity = 0
												ENDIF
												SET_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
												PICK_UP_PLACED_ENTITY(sCurrentVarsStruct, sFMMCmenu, CREATION_TYPE_CHECKPOINT, 0)
												sCurrentVarsStruct.fCreationHeading = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].fCheckPointRespawn
												sFMMCmenu.fCreationHeightIncrease = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPoint.z
												sCurrentVarsStruct.fCreationHeading = g_FMMC_STRUCT.fRaceStartHeading
											ENDIF
											
//											IF IS_SECONDARY_START_CHECKPOINT_ALLOWED()
//												IF IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPointSecondary)
//												AND g_FMMC_STRUCT.iNumberOfCheckPoints > 0
//													IF sFMMCmenu.iSelectedEntity = -1
//														sFMMCmenu.iSelectedEntity = 0
//													ENDIF
//													CLEAR_BIT(sFMMCMenu.iLocalCheckpointBitset, ciLOCAL_CHECKPOINT_PRIMARY)
//													PICK_UP_PLACED_ENTITY(sCurrentVarsStruct, sFMMCmenu, CREATION_TYPE_SECONDARY_CHECKPOINT, 0)
//													sCurrentVarsStruct.fCreationHeading = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].fCheckPointRespawnSecondary
//													sFMMCmenu.fCreationHeightIncrease = g_FMMC_STRUCT.sPlacedCheckpoint[sFMMCMenu.iSelectedEntity].vCheckPointSecondary.z
//												ENDIF
//											ENDIF
										ENDIF
									
										IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
										AND (sFMMCMenu.iSelectedEntity != 0
										OR (sFMMCMenu.iSelectedEntity = 0 AND IS_SECONDARY_START_CHECKPOINT_ALLOWED() AND sFMMCmenu.iEntityCreation = CREATION_TYPE_SECONDARY_CHECKPOINT))
											DO_CHECKPOINT_CREATION()
										ELSE
											DO_STARTING_GRID_CREATION()
										ENDIF
									BREAK
									CASE CREATION_TYPE_WORLD_PROPS
										DO_WORLD_PROP_SELECTION(sFMMCmenu, sCurrentVarsStruct)
									BREAK
									CASE CREATION_TYPE_UNIT
										DO_UNIT_CREATION(sCurrentVarsStruct, sUnitStruct, sFMMCmenu, sFMMCdata, sHCS, iLocalBitSet)
									BREAK
								ENDSWITCH
								
								SET_INSTRUCTIONAL_BUTTONS_UNDER_HUD_THIS_FRAME(2)
								
							ELSE
								DELETE_CHECKPOINT_RESPAWN_VEHICLES()
								
								sCurrentVarsStruct.bDiscVisible = FALSE
								SET_CURRENT_GENERIC_CREATION_STAGE(CREATION_STAGE_WAIT)
								
								IF DOES_ENTITY_EXIST(sWepStruct.viCoronaWep)
									DELETE_OBJECT(sWepStruct.viCoronaWep)
								ENDIF
								IF DOES_ENTITY_EXIST(sPropStruct.viCoronaObj)
									DELETE_OBJECT(sPropStruct.viCoronaObj)
								ENDIF
								DELETE_CURRENT_PROP_TEMPLATE_OBJECTS(sPropStruct)
								IF DOES_ENTITY_EXIST(sDynoPropStruct.viCoronaObj)
									DELETE_OBJECT(sDynoPropStruct.viCoronaObj)
								ENDIF
								INT i
								FOR i = 0 TO 7
									IF DOES_ENTITY_EXIST(sPropStruct.viWaterCornerVehs[i])
										DELETE_VEHICLE(sPropStruct.viWaterCornerVehs[i])
									ENDIF
								ENDFOR
							ENDIF
						ELSE
							PRINTLN("[ARENA][TMS465] Player switch in progress")
						ENDIF
						
						IF NOT IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
							IF sCurrentVarsStruct.iEntityCreationStatus != STAGE_ENTITY_PLACEMENT_END_MENU
							AND sCurrentVarsStruct.iEntityCreationStatus != STAGE_DEAL_WITH_FINISHING
							AND sCurrentVarsStruct.iEntityCreationStatus != STAGE_ENTITY_PLACEMENT_PUBLISH
							AND sCurrentVarsStruct.iEntityCreationStatus != STAGE_DEAL_WITH_SAVING
								IF g_FMMC_STRUCT.iNumberOfCheckPoints >  1
									IF HAS_CHECKPOINT_NUMBERS_LOADED()
										DRAW_CHECKPOINT_NUMBERS()
									ENDIF
								ENDIF
							ENDIF
						ENDIF
						
						CHECK_FOR_MENU_SET_UP(sCurrentVarsStruct, sPedStruct, sVehStruct, sWepStruct, sObjStruct, sFMMCmenu)
						
						IF sCurrentVarsStruct.bResetUpHelp
						AND (sCurrentVarsStruct.bFirstShapeTestCheckDone OR sFMMCmenu.iEntityCreation = -1 OR sFMMCmenu.iEntityCreation = CREATION_TYPE_PAN_CAM)
							PRINTLN("sCurrentVarsStruct.bResetUpHelp = TRUE")
							RESET_UP_BUTTON_HELP()
							sCurrentVarsStruct.bResetUpHelp  = FALSE
						ENDIF
						
						RESET_UP_BUTTON_HELP()
#IF IS_DEBUG_BUILD
						ENDIF // Else search function
#ENDIF
					BREAK
					
					CASE MENU_STATE_PLACE_CAM
						
						IF PPS.iStage != WAIT_PREVIEW_PHOTO
						AND PPS.iStage != CLEANUP_PREVIEW_PHOTO
						AND sFMMCendStage.sTakePhotoVars.iTakePhotoStage != ciFMMC_TAKE_PHOTO_STAGE_OPEN_SHUT
							PPS.iStage = CLEANUP_PREVIEW_PHOTO
							PPS.iPreviewPhotoDelayCleanup = 0
						ENDIF
							
						IF sFMMCmenu.sActiveMenu = eFmmc_PHOTO_CAM_BASE
							REMOVE_DECALS_FOR_PHOTOS(sFMMCendStage.sTakePhotoVars.iTakePhotoStage, sStartEndBlips, sPedStruct, sTeamSpawnStruct, sWepStruct, sObjStruct, sHCS.hcStartCoronaColour)
						ENDIF
						
						IF TAKE_PHOTO_FOR_FMMC(sFMMCendStage.sTakePhotoVars, SF_Movie_Gallery_Shutter_Index, sFMMCmenu.sActiveMenu = eFmmc_PHOTO_CAM_BASE)
							IF sFMMCmenu.sActiveMenu = eFmmc_PAN_CAM_BASE
								g_FMMC_STRUCT.vCameraPanPos = GET_CAM_COORD(GET_RENDERING_CAM())
								g_FMMC_STRUCT.vCameraPanRot = GET_CAM_ROT(GET_RENDERING_CAM())
								VECTOR vRot
								vRot = GET_CAM_ROT(GET_RENDERING_CAM())
								g_FMMC_STRUCT.fCameraPanHead = vRot.z
								PRINTLN("PAN CAM POSITIONED Rot - ", g_FMMC_STRUCT.vCameraPanRot, " Vector - ", g_FMMC_STRUCT.vCameraPanPos)								
							ELIF sFMMCmenu.sActiveMenu = eFmmc_FINISH_CAM_BASE
								g_FMMC_STRUCT.vCameraFinishPos = GET_CAM_COORD(GET_RENDERING_CAM())
								g_FMMC_STRUCT.vCameraFinishRot = GET_CAM_ROT(GET_RENDERING_CAM())
								g_FMMC_STRUCT.fCameraFinishFOV = GET_CAM_FOV(GET_RENDERING_CAM())
								PRINTLN("FINISH CAM POSITIONED Rot - ", g_FMMC_STRUCT.vCameraFinishRot, " Vector - ", g_FMMC_STRUCT.vCameraFinishPos, " FOV - ", g_FMMC_STRUCT.fCameraFinishFOV)
							ENDIF
							sFMMCendStage.bMajorEditOnLoadedMission = TRUE
							REFRESH_MENU(sFMMCMenu)
							sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
							IF g_FMMC_STRUCT.iNumberOfCheckPoints > 0
								PRINTLN("MENU_STATE_PLACE_CAM: MAKE_START_GRID_VEHICLES")
								MAKE_START_GRID_VEHICLES(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint,g_FMMC_STRUCT.fRaceStartHeading, TRUE, TRUE)
							ENDIF
						ENDIF
					BREAK
					
					CASE MENU_STATE_PAN_CAM
						IF DEAL_WITH_CREATOR_CAMERA_PAN_PREVIEW(iCamPanState, raceIntroData, vInitialPreviewPos)	
							// Shonky fix for 2102449
							IF !SCRIPT_IS_CLOUD_AVAILABLE()
								IF NOT IS_SCREEN_FADED_IN()
									DO_SCREEN_FADE_IN(500)
								ENDIF
							ENDIF
							sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
						ENDIF
					BREAK
					
					CASE MENU_STATE_TITLE
						IF bDelayAFrame = FALSE
							IF DEAL_WITH_SETTING_MISSION_TEXT(sFMMCendStage, TRUE)
								sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
								REFRESH_MENU(sFMMCMenu)
								bDelayAFrame = TRUE
							ELSE
								bShowMenuHighlight = FALSE
							ENDIF
						ELSE
							bDelayAFrame = FALSE
						ENDIF
					BREAK
					
					CASE MENU_STATE_DESCRIPTION
						IF bDelayAFrame = FALSE
							IF DEAL_WITH_SETTING_MISSION_TEXT(sFMMCendStage, FALSE)
								REFRESH_MENU(sFMMCMenu)
								sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
								bDelayAFrame = TRUE
							ELSE
								bShowMenuHighlight = FALSE
							ENDIF
						ELSE
							bDelayAFrame = FALSE
						ENDIF
					BREAK
					
					CASE MENU_STATE_BLIMP_MESSAGE
						IF bDelayAFrame = FALSE
							IF DEAL_WITH_SETTING_MISSION_TEXT(sFMMCendStage, FALSE, FALSE, TRUE)
								REFRESH_MENU(sFMMCMenu)
								sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
								bDelayAFrame = TRUE

								CLEANUP_BLIMP(sBlimpSign)

							ELSE
								bShowMenuHighlight = FALSE
							ENDIF
						ELSE
							bDelayAFrame = FALSE
						ENDIF
					BREAK
					
#IF IS_DEBUG_BUILD
					CASE MENU_STATE_SEARCH
						IF bDelayAFrame = FALSE
							IF DEAL_WITH_MENU_SEARCH(sFMMCendStage, sFMMCmenu)	
								sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
								REFRESH_MENU(sFMMCmenu)
								bDelayAFrame = TRUE
							ENDIF
						ELSE
							bDelayAFrame = FALSE
						ENDIF
					BREAK
#ENDIF				
					
					CASE MENU_STATE_TAGS
						IF bDelayAFrame = FALSE
							IF DEAL_WITH_SETTING_MISSION_TEXT(sFMMCendStage, FALSE, TRUE)
								REFRESH_MENU(sFMMCMenu)
								sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
								bDelayAFrame = TRUE
							ELSE
								bShowMenuHighlight = FALSE
							ENDIF
						ELSE
							bDelayAFrame = FALSE
						ENDIF
					BREAK
						
					CASE MENU_STATE_SWITCH_CAM
						IF NOT IS_SCREEN_FADED_OUT()
							PRINTSTRING("screen not faded out yet, calling fade out")PRINTNL()
							IF DOES_ENTITY_EXIST(sWepStruct.viCoronaWep)
								SET_ENTITY_ALPHA(sWepStruct.viCoronaWep, 0, FALSE)
							ENDIF
							IF DOES_ENTITY_EXIST(sPropStruct.viCoronaObj)
								SET_ENTITY_ALPHA(sPropStruct.viCoronaObj, 0, FALSE)
							ENDIF
							IF DOES_ENTITY_EXIST(sDynoPropStruct.viCoronaObj)
								SET_ENTITY_ALPHA(sDynoPropStruct.viCoronaObj, 0, FALSE)
							ENDIF
							DO_SCREEN_FADE_OUT(500)
						ELSE
							PRINTSTRING("Screen is faded out do swap cams")PRINTNL()
							IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
								SWAP_CAMERAS(sCamData, sFMMCdata, sFMMCMenu, sCurrentVarsStruct,TRUE,FALSE,TRUE,FALSE)
								SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, FALSE)
							ELSE
								SWAP_CAMERAS(sCamData, sFMMCdata, sFMMCMenu, sCurrentVarsStruct,FALSE,FALSE,TRUE,FALSE)
								SET_AIR_CHECKPOINT_COLLISION(sPropStruct.oiObject, TRUE)
								//Clear Destructible Prop Fragments
								INT iDynoprop
								REPEAT g_FMMC_STRUCT_ENTITIES.iNumberOfDynoProps iDynoprop
									IF g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].mn != DUMMY_MODEL_FOR_SCRIPT
										IF DOES_ENTITY_EXIST(sDynoPropStruct.oiObject[iDynoprop])
											IF HAS_OBJECT_BEEN_BROKEN(sDynoPropStruct.oiObject[iDynoprop])
												DELETE_OBJECT(sDynoPropStruct.oiObject[iDynoprop])
												CLEAR_AREA(g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].vPos, 25.0, FALSE)
												sDynoPropStruct.oiObject[iDynoprop] = CREATE_OBJECT(g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].mn, g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].vPos, FALSE, FALSE)
												SET_UP_FMMC_DYNOPROP_SP(sDynoPropStruct.oiObject[iDynoprop], iDynoprop, TRUE)
											ENDIF
										ENDIF
									ENDIF
								ENDREPEAT
							ENDIF
							NEW_LOAD_SCENE_START_SPHERE(GET_ENTITY_COORDS(PLAYER_PED_ID()), 20)
							RESET_UP_BUTTON_HELP()
							sCurrentVarsStruct.iMenuState = MENU_STATE_LOADING_AREA
						ENDIF
					BREAK
					
					CASE MENU_STATE_LOADING_AREA
						
						IF NOT IS_NEW_LOAD_SCENE_ACTIVE()
						OR IS_NEW_LOAD_SCENE_LOADED()
							PRINTSTRING("SCENE LOADED")PRINTNL()
							IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
								SET_BIT(sFMMCdata.iBitSet, bMakeCar)
								IF MAKE_PLAYER_CAR()
									IF DOES_ENTITY_EXIST(viPlayerCar)
										SET_VEHICLE_FIXED(viPlayerCar)
										SET_ENTITY_PROOFS(viPlayerCar, TRUE, TRUE, TRUE, TRUE, TRUE)
										FREEZE_ENTITY_POSITION(viPlayerCar, FALSE)
										SET_VEHICLE_CAN_BE_VISIBLY_DAMAGED(viPlayerCar,FALSE)
										SET_VEHICLE_RADIO_ENABLED(viPlayerCar, FALSE)
										SET_ENTITY_VISIBLE(PLAYER_PED_ID(), TRUE)
										IF NOT bKeepCamAngle
											SET_GAMEPLAY_CAM_RELATIVE_HEADING()
										ENDIF
										bKeepCamAngle = FALSE
										IF DOES_ENTITY_EXIST(PLAYER_PED_ID())
										AND NOT IS_PED_DEAD_OR_DYING(PLAYER_PED_ID())
											SET_PED_CONFIG_FLAG(PLAYER_PED_ID(),PCF_WillFlyThroughWindscreen,FALSE)
											SET_PED_CAN_BE_KNOCKED_OFF_VEHICLE(PLAYER_PED_ID(), KNOCKOFFVEHICLE_NEVER)
										ENDIF
										//For Planes
										IF IS_AIR_RACE_CREATOR()
											PRINTSTRING("PILOT SCHOOL VEHICLE!")PRINTNL()
											SET_VEHICLE_USED_FOR_PILOT_SCHOOL(viPlayerCar, TRUE)
											
											IF IS_PED_IN_ANY_PLANE(PLAYER_PED_ID())
												SET_VEHICLE_FORWARD_SPEED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), AIR_CHECKPOINT_SPEED) 
												CONTROL_LANDING_GEAR(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()), LGC_RETRACT_INSTANT) 
												
											ELSE // Must be helicopter
												SET_HELI_BLADES_FULL_SPEED(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
												ACTIVATE_PHYSICS(GET_VEHICLE_PED_IS_IN(PLAYER_PED_ID()))
											ENDIF
										ENDIF
										
									ENDIF
									
									RESET_INVISIBLE_OBJECT_POSITIONS(sInvisibleObjects)
									NEW_LOAD_SCENE_STOP()
									DO_SCREEN_FADE_IN(500)
									CLEAR_BIT(iHelpBitSet, biSwitchCheckActive)	
									
									// Make cars invisible behind us
									SET_CHECKPOINT_VEHICLE_VISIBILITY(0)
									RESET_UP_BUTTON_HELP()
									IF bInteriorWarp
										sCurrentVarsStruct.iMenuState = MENU_STATE_WARP_TO_INTERIOR
									ELSE
										sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
									ENDIF
								ENDIF
							ELSE
								IF IS_HELP_MESSAGE_BEING_DISPLAYED()
									CLEAR_HELP(TRUE)
								ENDIF
								NEW_LOAD_SCENE_STOP()
								IF DOES_ENTITY_EXIST(viPlayerCar)
									DELETE_VEHICLE(viPlayerCar)
								ENDIF
								DO_SCREEN_FADE_IN(500)
								FREEZE_ENTITY_POSITION(PLAYER_PED_ID(), TRUE)
								CLEAR_BIT(iHelpBitSet, biSwitchCheckActive)
								RESET_INVISIBLE_OBJECT_POSITIONS(sInvisibleObjects)
								RESET_UP_BUTTON_HELP()
								sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
							ENDIF
							
							IF DOES_ENTITY_EXIST(sWepStruct.viCoronaWep)
								RESET_ENTITY_ALPHA(sWepStruct.viCoronaWep)
							ENDIF
							IF DOES_ENTITY_EXIST(sPropStruct.viCoronaObj)
								RESET_ENTITY_ALPHA(sPropStruct.viCoronaObj)
							ENDIF
							IF DOES_ENTITY_EXIST(sDynoPropStruct.viCoronaObj)
								RESET_ENTITY_ALPHA(sDynoPropStruct.viCoronaObj)
							ENDIF
						ELSE
							PRINTSTRING("WAITING FOR SCENE TO LOAD")PRINTNL()
						ENDIF
					BREAK
					
					CASE MENU_STATE_TEST_MISSION
					CASE MENU_STATE_TEST_MISSION_SECONDARY
						DEAL_WITH_TEST_BEING_ACTIVE()
					BREAK
					
					CASE MENU_STATE_CUSTOM_TEMPLATE_NAME
						IF bDelayAFrame = FALSE
							IF DEAL_WITH_SETTING_CUSTOM_TEMPLATE_NAME(sFMMCendStage, g_FMMC_STRUCT.iNumberOfPropTemplates-1)
								sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
								REFRESH_MENU(sFMMCmenu)
								bDelayAFrame = TRUE
							ENDIF
						ELSE
							bDelayAFrame = FALSE
						ENDIF
					BREAK
					
					CASE MENU_STATE_WARP_TO_INTERIOR
						IF HANDLE_PLAYER_INTERIOR_WARP(iWarpState, iWarpStateTimeoutStart, sFMMCmenu, sFMMCdata, sCamData, sCurrentVarsStruct)
							bInteriorWarp = FALSE
						ENDIF
					BREAK
					
					CASE MENU_STATE_SET_SPEC_OBJ_TEXT
						IF bDelayAFrame = FALSE
							IF sFMMCMenu.iSelectedTeam > -1
								IF DEAL_WITH_SETTING_SIMPLE_TL63(sFMMCendStage, g_FMMC_STRUCT.tl63_RoamingSpectatorObjectiveTextOverride[sFMMCMenu.iSelectedTeam])
									sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
									REFRESH_MENU(sFMMCmenu)
									bDelayAFrame = TRUE
								ENDIF
							ENDIF
						ELSE
							bDelayAFrame = FALSE
						ENDIF
					BREAK
					
					CASE MENU_STATE_CONFIRMATION_SCREEN
						HANDLE_CONFIRMATION_SCREEN(sFMMCmenu, sCurrentVarsStruct, sFMMCendStage, sPedStruct, sTeamSpawnStruct[0], iLocalBitSet)
					BREAK
										
					#IF IS_DEBUG_BUILD
					CASE MENU_STATE_ADD_CUSTOM_PROP
						IF bDelayAFrame = FALSE
							IF DEAL_WITH_SETTING_MISSION_TEXT(sFMMCendStage, FALSE, FALSE, FALSE, TRUE)
								REFRESH_MENU(sFMMCMenu)
								sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
								bDelayAFrame = TRUE
								SET_KEYBOARD_MODE(KEYBOARD_MODE_DEBUG)
							ENDIF
						ELSE
							bDelayAFrame = FALSE
						ENDIF
					BREAK
					
					CASE MENU_STATE_ENTER_SIMPLE_TL63
						IF bDelayAFrame = FALSE
						
							TEXT_LABEL_63 tl63Return
							INT iCap
							iCap = -1
														
							IF GET_CREATOR_MENU_SELECTION(sFMMCMenu) = WORLD_PROPS_SELECTED_MODEL_ENTER_MANUALLY
							AND sFMMCmenu.sActiveMenu = efMMC_WORLD_PROPS
								IF sFMMCmenu.iSelectedEntity != -1
									tl63Return = FMMC_GET_MODEL_NAME_FOR_DEBUG(g_FMMC_STRUCT_ENTITIES.sWorldProps[sFMMCmenu.iSelectedEntity].mn)
								ELSE
									tl63Return = FMMC_GET_MODEL_NAME_FOR_DEBUG(sFMMCmenu.sCurrentWorldProp.mn)
								ENDIF
								iCap = 63
							ENDIF
								
							IF DEAL_WITH_SETTING_SIMPLE_TL63(sFMMCendStage, tl63Return, iCap)
																
								IF GET_CREATOR_MENU_SELECTION(sFMMCMenu) = WORLD_PROPS_SELECTED_MODEL_ENTER_MANUALLY
								AND sFMMCmenu.sActiveMenu = efMMC_WORLD_PROPS
									IF sFMMCmenu.iSelectedEntity != -1
										g_FMMC_STRUCT_ENTITIES.sWorldProps[sFMMCmenu.iSelectedEntity].mn = INT_TO_ENUM(MODEL_NAMES, GET_HASH_KEY(tl63return))
									ELSE
										sFMMCmenu.sCurrentWorldProp.mn = INT_TO_ENUM(MODEL_NAMES, GET_HASH_KEY(tl63return))
									ENDIF						
								ENDIF
								
								SET_KEYBOARD_MODE(KEYBOARD_MODE_DEBUG)
								
								tl63return = ""
								sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
								REFRESH_MENU(sFMMCmenu)
								bDelayAFrame = TRUE
							ENDIF
						ELSE
							bDelayAFrame = FALSE
						ENDIF
					BREAK
					#ENDIF
				ENDSWITCH
				
				BLIP_INDEX biFurthestBlip
				IF sFMMCmenu.bZoomedOutRadar
					biFurthestBlip = GET_FURTHEST_BLIP_TO_PLAYER(sCheckpointStruct.bi, sVehStruct.biVehicleBlip, sWepStruct.biWeaponBlip, sPropStruct.biObject, sDynoPropStruct.biObject, sStartEndBlips.biStart, bCameraPanBlip, sCurrentVarsStruct.biLocateBlip)
				ENDIF
				IF IS_BIT_SET(sFMMCdata.iBitSet, biTestMissionActive)
					CONTROL_PLAYER_BLIP(TRUE, sCurrentVarsStruct, sFMMCmenu.iEntityCreation, TRUE, biFurthestBlip)
				ELSE
					IF sFMMCmenu.sActiveMenu != eFmmc_PAN_CAM_BASE
					AND sFMMCmenu.sActiveMenu != eFmmc_PHOTO_CAM_BASE
					AND sFMMCmenu.sActiveMenu != eFmmc_FINISH_CAM_BASE
					AND sFMMCmenu.sActiveMenu != eFmmc_MAIN_OPTIONS_BASE
					AND sFMMCmenu.sActiveMenu != eFmmc_TOP_MENU
					AND sFMMCmenu.sActiveMenu != eFmmc_RADIO_MENU
						CONTROL_PLAYER_BLIP(FALSE, sCurrentVarsStruct, sFMMCmenu.iEntityCreation, sFMMCmenu.bZoomedOutRadar, biFurthestBlip)
					ELSE
						CONTROL_PLAYER_BLIP(TRUE, sCurrentVarsStruct, sFMMCmenu.iEntityCreation, sFMMCmenu.bZoomedOutRadar, biFurthestBlip)
					ENDIF
				ENDIF
				
				BOOL bHideMarker
				IF sFMMCmenu.sActiveMenu = eFmmc_PAN_CAM_BASE
				OR sFMMCmenu.sActiveMenu = eFmmc_PHOTO_CAM_BASE
				OR sFMMCmenu.sActiveMenu = eFmmc_FINISH_CAM_BASE
					bHideMarker = TRUE
				ELSE
					bHideMarker = FALSE
				ENDIF
				
				IF sFMMCmenu.sActiveMenu = eFmmc_RADIO_MENU
					sCurrentVarsStruct.bDiscVisible = FALSE
				ENDIF
				
				IF IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround) 
				AND NOT (sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_BASE
				OR sFMMCmenu.sActiveMenu = eFmmc_CHECKPOINT_OVERRIDE
				OR sFMMCmenu.sActiveMenu = efmmc_CHECKPOINT_DEV_OPTIONS
				OR sFMMCmenu.sActiveMenu = eFmmc_SELECT_START_END 
				OR sFMMCmenu.sActiveMenu = eFmmc_PROP_BASE
				OR sFMMCmenu.sActiveMenu = eFmmc_PICKUP_BASE)
					bHideMarker = TRUE
				ENDIF
				
				MAINTAIN_PLACEMENT_DISC(sCurrentVarsStruct, sFMMCmenu, iLocalBitSet, sFMMCdata.iBitSet, bHideMarker, sFMMCmenu.iEntityCreation = -1)
				
			BREAK
			
			CASE STAGE_NO_RESPAWN_POINTS_WARNING
				IF g_sMPTunables.bENABLE_SM_NEW_IGNORE_RESPAWNS
					SET_WARNING_MESSAGE_WITH_HEADER("PM_INF_QMFT","FMMC_WAR_NOR", FE_WARNING_OK,"",FALSE,-1,"","",TRUE)
				ELSE
					SET_WARNING_MESSAGE_WITH_HEADER("PM_INF_QMFT","FMMC_WAR_NRT", FE_WARNING_OK,"",FALSE,-1,"","",TRUE)
				ENDIF
				IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
				OR IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
				ENDIF
			BREAK
			
			CASE STAGE_SWITCH_RACE_TYPES_VEHICLE_TOGGLE_WARNING
				SET_WARNING_MESSAGE_WITH_HEADER("PM_INF_QMFT",sFMMCMenu.sWarningMessage, FE_WARNING_OKCANCEL,"",FALSE,-1,"","",TRUE)
				IF DO_WARNING_SCREEN_CONFIRMATION_MENU(bWarningScreenResult)
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
					IF bWarningScreenResult
						FMMC_DO_MENU_ACTIONS(sFMMCMenu.eCachedAction,sCurrentVarsStruct,sFMMCmenu,sFMMCData, sFMMCendStage, sHCS)
					ENDIF
				ENDIF
			BREAK
			
			CASE STAGE_CHANGE_RACE_TYPES_WARNING
				SET_WARNING_MESSAGE_WITH_HEADER("PM_INF_QMFT",sFMMCMenu.sWarningMessage, FE_WARNING_OKCANCEL,"",FALSE,-1,"","",TRUE)
				IF DO_WARNING_SCREEN_CONFIRMATION_MENU(bWarningScreenResult)
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
					IF bWarningScreenResult
						FMMC_DO_MENU_ACTIONS(sFMMCMenu.eCachedAction,sCurrentVarsStruct,sFMMCmenu,sFMMCData, sFMMCendStage, sHCS)
					ENDIF
				ENDIF
			BREAK
			
			CASE STAGE_SWITCH_RACE_TYPES_CHECKPOINT_WARNING
				SET_WARNING_MESSAGE_WITH_HEADER("PM_INF_QMFT",sFMMCMenu.sWarningMessage, FE_WARNING_OKCANCEL,"",FALSE,-1,"","",TRUE)
				IF DO_WARNING_SCREEN_CONFIRMATION_MENU(bWarningScreenResult)
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
					IF bWarningScreenResult
						UPDATE_RACE_FOR_SPECIAL_VEHICLE(ARE_STRINGS_EQUAL("SR_VWAR_WCP", sFMMCMenu.sWarningMessage))
						SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_DONE)
					ELSE
						SET_CURRENT_CHECKPOINT_CREATION_STAGE(CREATION_STAGE_WAIT)
					ENDIF
				ENDIF
			BREAK
			
			CASE STAGE_DELETE_ALL
			CASE STAGE_DELETE_PROPS
			CASE STAGE_DELETE_DYNOPROPS
			CASE STAGE_DELETE_CHECKPOINTS
			CASE STAGE_DELETE_WEAPONS
			CASE STAGE_DELETE_ON_FOOT_JUMPS
			CASE STAGE_DELETE_STUNT_JUMPS
			CASE STAGE_DELETE_REMOVED_FIXTURES
			CASE STAGE_DELETE_ZONES
			CASE STAGE_DELETE_UNITS
				//Deal with confirming selection
				IF NOT IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
					IF DOES_CAM_EXIST(sCamData.cam)
						IF IS_PED_UNINJURED(PLAYER_PED_ID())
							SET_ENTITY_COORDS(PLAYER_PED_ID(), GET_CAM_COORD(sCamData.cam))
							SET_ENTITY_ROTATION(PLAYER_PED_ID(), GET_CAM_ROT(sCamData.cam))
						ENDIF
					ENDIF
				ENDIF
				DO_CONFIRMATION_MENU_RACE()
			BREAK
			
			CASE STAGE_CLOUD_FAILURE
				FMMC_DRAW_CLOUD_FAIL_WARNING(bCreatorLimitedCloudDown, bSignedOut, NOT HAS_RACE_CREATOR_TUTORIAL_COMPLETED(tutRaceCreator))
				IF IS_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT)
					IF NOT IS_SCREEN_FADED_IN()
						DO_SCREEN_FADE_IN(500)
					ENDIF
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
					REFRESH_MENU(sFMMCMenu)
				ENDIF
			BREAK
			
			CASE STAGE_ENTITY_PLACEMENT_END_MENU
				IF DO_END_MENU()
		 			sCurrentVarsStruct.iEntityCreationStatus = STAGE_DEAL_WITH_FINISHING
				ENDIF
			BREAK
			
			//Deal With LOADING a previous mission
			CASE STAGE_DEAL_WITH_LOADING
				
				IF SET_SKYSWOOP_UP(TRUE)
				OR CONTENT_IS_USING_ARENA()
				
					IF g_FMMC_STRUCT.iVehicleModel = 99
						SET_RACE_CLASS(FMMC_VEHICLE_CLASS_PLANE)
					ENDIF
					
					CONVERT_DLC_MODEL_TO_VEHICLE_MODEL_NUM()
					mnRaceCar = GET_DEFAULT_VEHICLE_MODEL(sFMMCMenu)
					PRINTLN(" - 1 - mnRaceCar updating to: ", GET_MODEL_NAME_FOR_DEBUG(mnRaceCar))
					
					IF RESET_THE_MISSION_UP_SAFELY()
						INT i
						IF IS_AIR_RACE_CREATOR()
							REPEAT FMMC_VEHICLE_CLASS_MAX+ciVEHICLE_CLASS_MAX_OFFSET i
								IF i != FMMC_VEHICLE_CLASS_HELI
								AND i != FMMC_VEHICLE_CLASS_PLANE
								AND i != FMMC_VEHICLE_CLASS_JETS
									SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, i)
									CLEAR_BIT(sFMMCmenu.iClassActive,i)
								ENDIF
							ENDREPEAT
						ELIF IS_BOAT_RACE_CREATOR()
							REPEAT FMMC_VEHICLE_CLASS_MAX+ciVEHICLE_CLASS_MAX_OFFSET i
								IF i != FMMC_VEHICLE_CLASS_BOAT
									SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, i)
									CLEAR_BIT(sFMMCmenu.iClassActive,i)
								ENDIF
							ENDREPEAT
						ENDIF
						
						#IF IS_DEBUG_BUILD
						PRINT_FMMC_DEBUGDATA()
						MAINTAIN_ENTITY_DETAIL_EXPORT(g_FMMC_STRUCT.bOutputEntityDetailsOnLoad)
						#ENDIF
						WARP_CAMERA_TO_START_LOCATION(sCamData, 30.0)
						
						RESETUP_RACE()
						
						g_FMMC_STRUCT.iOldRaceClass = g_FMMC_STRUCT.iRaceClass
						
						sCurrentVarsStruct.creationStats.bEditingACreation = true
						
						PRINTLN("iVehicleModel = ", g_FMMC_STRUCT.iVehicleModel, " iRaceClass = ", g_FMMC_STRUCT.iRaceClass)
						
						IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSet, ciFORCE_VEHICLE_TYPE)
						OR g_FMMC_STRUCT.iVehicleModel = 99
							PRINTLN("VEHICLES WERE LOCKED OLD STYLE")
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_INDUSTRIAL)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_UTILITY)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_VANS)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SUPER)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SPORTS)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_COUPES)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_MUSCLE)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SEDANS)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_CLASSICS)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SUV)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_COMPACTS)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_OFF_ROAD)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_BIKES)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_CYCLES)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_SPECIAL)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_WEAPONISED)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_CONTENDER)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_OPEN_WHEEL)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_GOKART)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_TUNER)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW_T1)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW_T2)
							SET_AVAILABILITY_OF_ALL_VEHICLES_IN_CLASS(FALSE, FMMC_VEHICLE_CLASS_HSW_T3)
							
							SET_BIT(g_FMMC_STRUCT.iRaceClassBitSet, g_FMMC_STRUCT.iRaceClass)
							
							IF g_FMMC_STRUCT.iVehicleModel != 99
								CLEAR_BIT(g_FMMC_STRUCT.iAvailableVehicleBitSet[g_FMMC_STRUCT.iRaceClass], g_FMMC_STRUCT.iVehicleModel)
							ENDIF
							CLEAR_BIT(g_FMMC_STRUCT.iOptionsMenuBitSet, ciFORCE_VEHICLE_TYPE)
						ELSE
							IF g_FMMC_STRUCT.iGridType != FMMC_VEHICLE_CLASS_SPECIAL 
								SET_GRID_TYPE_VEHICLE_BITS(sFMMCmenu, FALSE)
							ELSE
								PRINTLN("Not calling SET_GRID_TYPE_VEHICLE_BITS on FMMC_VEHICLE_CLASS_SPECIAL")
							ENDIF
						ENDIF
						IF IS_BIT_SET(g_FMMC_STRUCT.iMissionTypeBitSet, ciMISSION_OPTION_BS_VOTING_DISABLED) 
							CLEAR_BIT(g_FMMC_STRUCT.iOptionsMenuBitSet, ciVOTING_ENABLED)
						ELSE
							SET_BIT(g_FMMC_STRUCT.iOptionsMenuBitSet, ciVOTING_ENABLED)
						ENDIF
						
						CHECK_VALID_CLASSES(sFMMCmenu)
						
						CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE()
						CHECK_FOR_ILLEGAL_SECONDARY_CHECKPOINTS()
						
						ADD_ALL_TRANSFORM_MODELS_TO_CREATOR_BUDGET()
							
						IF IS_LOADING_ICON_ACTIVE()
							SET_LOADING_ICON_INACTIVE()
						ENDIF
						
						IF g_FMMC_STRUCT.bMissionIsPublished
							sCurrentVarsStruct.creationStats.bMadeAChange = FALSE
							SET_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_TEST)
						ENDIF
						
						IF NOT IS_VECTOR_ZERO(g_FMMC_STRUCT.sPlacedCheckpoint[0].vCheckPoint)
							CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_NO_PLAYERS)
							//CLEAR_BIT(sFMMCmenu.iOptionsMenuBitSet, OPTION_RACE_GRID_TYPE)
						ENDIF
						
						IF sFMMCmenu.iRadioState = FMMC_RADIO_MAX_OPTIONS_STATE
							SET_MOBILE_PHONE_RADIO_STATE(TRUE)
						ENDIF
						
						REFRESH_MENU(sFMMCMenu)
						
						sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_LOAD
						sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT
						PRINTLN("LOADING SUCCESS --- CREATED")
						
						IF NOT CONTENT_IS_USING_ARENA()
							DO_SCREEN_FADE_IN(500)
						ENDIF
					ENDIF
				ENDIF
			BREAK
			
			CASE STAGE_DEAL_WITH_SAVING

				IF bContentReadyForUGC = FALSE
					CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE(TRUE)
					CHECK_FOR_ILLEGAL_SECONDARY_CHECKPOINTS()
					IF PREPARE_RACE_TO_BE_SAVED_OR_PUBLISHED()
						bContentReadyForUGC = TRUE
					ENDIF
				ELSE
					IF IS_THIS_RACE_BICYCLES_ONLY(sFMMCmenu)
						IF NOT IS_BIT_SET(g_FMMC_STRUCT.iMissionTypeBitSet, ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY)
							SET_BIT(g_FMMC_STRUCT.iMissionTypeBitSet, ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY)
							PRINTLN("FMMC ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY set - this race is set to bikes only")
						ENDIF
					ELSE
						IF IS_BIT_SET(g_FMMC_STRUCT.iMissionTypeBitSet, ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY)
							CLEAR_BIT(g_FMMC_STRUCT.iMissionTypeBitSet, ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY)
						ENDIF
					ENDIF
					IF SAVE_THIS_CREATION(sGetUGC_content, sFMMCendStage, sCurrentVarsStruct.creationStats)//SAVE_MISSION_TO_UGC_SERVER(sGetUGC_content, sFMMCendStage, FALSE, FALSE)
						sFMMCendStage.iEndStage = 0
						sFMMCendStage.dataStruct.iLoadStage = 0
						sFMMCendStage.iPublishConformationStage = 0
						sFMMCendStage.iPublishStage = 0
						sFMMCendStage.iButtonBitSet = 0
						CONVERT_DLC_MODEL_TO_VEHICLE_MODEL_NUM()
						#IF IS_DEBUG_BUILD
						PRINT_FMMC_DEBUGDATA(FALSE)	
						#ENDIF
						sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
						sFMMCendStage.iEndStage = ciFMMC_END_STAGE_SET_UP
						SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
						sCurrentVarsStruct.bSwitching = FALSE
						sCurrentVarsStruct.stiScreenCentreLOS = NULL
						RESETUP_RACE()
						bContentReadyForUGC = FALSE
						IF NOT IS_STRING_NULL_OR_EMPTY(sFMMCendStage.tl23ReturnedContexID)
							sFMMCendStage.tl23LoadedContexID = sFMMCendStage.tl23ReturnedContexID
							// Removed for: 2162073/2162036 CREATOR_WRITE_TO_LEADERBOARD(sCurrentVarsStruct.creationStats, sFMMCendStage.tl23ReturnedContexID)
						ENDIF
						DO_SCREEN_FADE_IN(200)
					ENDIF
					IF sFMMCendStage.oskStatus = OSK_CANCELLED
						sFMMCendStage.iEndStage = 0
						sFMMCendStage.dataStruct.iLoadStage = 0
						sFMMCendStage.iPublishConformationStage = 0
						sFMMCendStage.iPublishStage = 0
						sFMMCendStage.iButtonBitSet = 0
						CONVERT_DLC_MODEL_TO_VEHICLE_MODEL_NUM()
						sFMMCendStage.oskStatus = OSK_PENDING
						sFMMCendStage.iKeyBoardStatus = 0
						sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
						sFMMCendStage.iEndStage = ciFMMC_END_STAGE_SET_UP
						SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
						sCurrentVarsStruct.bSwitching = FALSE
						sCurrentVarsStruct.stiScreenCentreLOS = NULL
						bContentReadyForUGC = FALSE
						DO_SCREEN_FADE_IN(200)
						#IF IS_DEBUG_BUILD
						PRINTLN("oskStatus = OSK_CANCELLED")
						#ENDIF
					ENDIF
				ENDIF
			BREAK
			
			CASE STAGE_ENTITY_PLACEMENT_PUBLISH
				

				
				IF bContentReadyForUGC = FALSE
					CHECK_IF_RACE_SHOULD_BE_A_STUNT_RACE(TRUE)
					CHECK_FOR_ILLEGAL_SECONDARY_CHECKPOINTS()
					IF PREPARE_RACE_TO_BE_SAVED_OR_PUBLISHED()
						bContentReadyForUGC = TRUE
					ENDIF
				ELSE
					IF IS_THIS_RACE_BICYCLES_ONLY(sFMMCmenu)
						IF NOT IS_BIT_SET(g_FMMC_STRUCT.iMissionTypeBitSet, ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY)
							SET_BIT(g_FMMC_STRUCT.iMissionTypeBitSet, ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY)
							PRINTLN("FMMC ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY set - this race is set to bikes only")
						ENDIF
					ELSE
						IF IS_BIT_SET(g_FMMC_STRUCT.iMissionTypeBitSet, ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY)
							CLEAR_BIT(g_FMMC_STRUCT.iMissionTypeBitSet, ciROCKSTAR_CREATED_MISSION_IS_PUSH_BIKE_ONLY)
						ENDIF
					ENDIF

					IF PUBLISH_THIS_CREATION(sGetUGC_content, sFMMCendStage, sCurrentVarsStruct.creationStats)
						REQUEST_SYSTEM_ACTIVITY_TYPE_PUBLISHED_RACE(g_FMMC_STRUCT.tl63MissionName)
						sFMMCendStage.iEndStage = 0
						sFMMCendStage.dataStruct.iLoadStage = 0
						sFMMCendStage.iPublishConformationStage = 0
						sFMMCendStage.iPublishStage = 0
						sFMMCendStage.iButtonBitSet = 0
						CONVERT_DLC_MODEL_TO_VEHICLE_MODEL_NUM()
						#IF IS_DEBUG_BUILD
						PRINT_FMMC_DEBUGDATA(FALSE)	
						#ENDIF
			 			sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
						sFMMCendStage.iEndStage = ciFMMC_END_STAGE_SET_UP
						SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
						sCurrentVarsStruct.bSwitching = FALSE
						sCurrentVarsStruct.stiScreenCentreLOS = NULL
						RESETUP_RACE()
						bContentReadyForUGC = FALSE
						
						//B*2690100 - temp fix for this
						IF !g_FMMC_HEADER_STRUCT.bHavePublishedRace
							PRINTLN("[LH] Setting g_FMMC_HEADER_STRUCT.bHavePublishedRace to true!")
							g_FMMC_HEADER_STRUCT.bHavePublishedRace = TRUE
						ENDIF
						
						IF sCurrentVarsStruct.creationStats.bSuccessfulSave = TRUE
							sFMMCendStage.bMajorEditOnLoadedMission = FALSE
							IF NOT IS_STRING_NULL_OR_EMPTY(sFMMCendStage.tl23ReturnedContexID)
								sFMMCendStage.tl23LoadedContexID = sFMMCendStage.tl23ReturnedContexID
								// Removed for: 2162073/2162036 CREATOR_WRITE_TO_LEADERBOARD(sCurrentVarsStruct.creationStats, sFMMCendStage.tl23ReturnedContexID)
							ENDIF
						ENDIF
						CHECK_FOR_END_CONDITIONS_MET()
						CLEAR_BIT(sFMMCmenu.iTopMenuActive, TOP_MENU_SAVE)
						REFRESH_MENU(sFMMCMenu)
						DO_SCREEN_FADE_IN(200)
					ENDIF
					IF sFMMCendStage.oskStatus = OSK_CANCELLED
						sFMMCendStage.iEndStage = 0
						sFMMCendStage.dataStruct.iLoadStage = 0
						sFMMCendStage.iPublishConformationStage = 0
						sFMMCendStage.iPublishStage = 0
						sFMMCendStage.iButtonBitSet = 0
						CONVERT_DLC_MODEL_TO_VEHICLE_MODEL_NUM()
						sFMMCendStage.oskStatus = OSK_PENDING
						sFMMCendStage.iKeyBoardStatus = 0
						bContentReadyForUGC = FALSE
						sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
						sFMMCendStage.iEndStage = ciFMMC_END_STAGE_SET_UP
						SET_PLAYER_CONTROL(PLAYER_ID(), TRUE)
						sCurrentVarsStruct.bSwitching = FALSE
						sCurrentVarsStruct.stiScreenCentreLOS = NULL
						DO_SCREEN_FADE_IN(200)
						#IF IS_DEBUG_BUILD
						PRINTLN("oskStatus = OSK_CANCELLED")
						#ENDIF
					ENDIF
				ENDIF
			BREAK
			
			//Deal With ENDING THE the FMMC Script
			CASE STAGE_DEAL_WITH_FINISHING
				PRINTLN("[JS] STAGE_DEAL_WITH_FINISHING")
				IF IS_TRANSITION_TELLING_CREATOR_TO_CLEANUP()
					TRIGGER_TRANSITION_MENU_ACTIVE(TRUE) 
					PRINTLN("[JA@PAUSEMENU] Clean up race creator due to IS_TRANSITION_TELLING_CREATOR_TO_CLEANUP")
					SCRIPT_CLEANUP(TRUE)
				ELIF IS_PAUSE_MENU_REQUESTING_TRANSITION()
					TRIGGER_TRANSITION_MENU_ACTIVE(TRUE) 
					PRINTLN("[JA@PAUSEMENU] Clean up race creator due to pause menu requesting transition")
					DO_SCREEN_FADE_IN(200)
					SCRIPT_CLEANUP(TRUE)
				ELIF DEAL_WITH_FINISHING_CREATOR(sFMMCendStage)
				
					IF NOT CONTENT_IS_USING_ARENA()
						DO_SCREEN_FADE_IN(200)
					ENDIF
					
					PRINTLN("[END CREATOR] DONE")
				 	SCRIPT_CLEANUP(FALSE)
				ENDIF	
			BREAK	
			
			CASE STAGE_DEAL_WITH_RECREATING_MISSION
			
				IF IS_PED_IN_ANY_VEHICLE(PLAYER_PED_ID())
					PRINTLN("IN A VEHICLE")
				ELSE
					PRINTLN("OUTSIDE A VEHICLE")
				ENDIF
			
				if not IS_SCREEN_FADING_OUT()	
					PRINTLN("[Xbone] Reset up mission screen fading out = false")
					IF IS_FAKE_MULTIPLAYER_MODE_SET()
						PRINTLN("[Xbone] Fake MP set FALSE")
						SET_FAKE_MULTIPLAYER_MODE(FALSE)
					ELSE
						PRINTLN("[Xbone] Checking Player")
						IF NOT IS_PLAYER_ONLINE() OR NOT NETWORK_IS_GAME_IN_PROGRESS() 
							PRINTLN("[Xbone] Trying to reset up")
							IF RESET_THE_MISSION_UP_SAFELY()
								PRINTLN("[Xbone] Actually setting up")
								IF NOT IS_PLAYER_ONLINE()
									g_Private_MultiplayerCreatorNeedsToEnd = TRUE
									g_Private_IsMultiplayerCreatorRunning = FALSE
								ENDIF
								
								SET_ACTIVE_MENU(sFMMCMenu, eFmmc_TOP_MENU)
								
								iHelpBitSetOld = -1
								sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_SETUP
								CLEAR_BIT(sFMMCdata.iBitSet, biTestMissionActive)	
								iResetState = RESET_STATE_FADE
								
								DISABLE_VEHICLE_GEN_ON_MISSION(false)
								
								ALLOW_MISSION_CREATOR_WARP(NOT IS_PUBLIC_ARENA_CREATOR())
								
								sFMMCdata.vPlayerPos = <<0,0,10>>
								CHECK_FOR_END_CONDITIONS_MET()
								REFRESH_MENU(sFMMCMenu)
								
								SET_CREATOR_AUDIO(TRUE, FALSE)								
								IF sFMMCmenu.iRadioState = FMMC_RADIO_MAX_OPTIONS_STATE
									SET_MOBILE_PHONE_RADIO_STATE(TRUE)
								ENDIF	
								
								FREEZE_ENTITY_POSITION(PLAYER_PED_ID(), TRUE)	
								
								if IS_BIT_SET(sFMMCdata.iBitSet, bOnTheGround)
									IF IS_ENTITY_ALIVE(PLAYER_PED_ID())
										vCoronaTemp = GET_ENTITY_COORDS(PLAYER_PED_ID())
									ENDIF
									sCurrentVarsStruct.iMenuState = MENU_STATE_LOADING_AREA		
								ELSE
									sCurrentVarsStruct.iMenuState = MENU_STATE_DEFAULT		
								ENDIF
								IF g_sMPTunables.bRACE_CREATOR_WARP_DESTINATION_VEHICLE_SIZE_DIFFERENCE_ENABLE
									POPULATE_VEHICLE_MODEL_CHECKPOINTS_FOR_CREATOR()
								ENDIF
							ELSE
								PRINTLN("[Xbone] Not setting up as FALSE")
							ENDIF
						ELSE
							SET_FAKE_MULTIPLAYER_MODE(FALSE)
						ENDIF
					ENDIF
				ENDIF
			BREAK
		ENDSWITCH
				
		VISUALISE_FLARE_POSITIONS()
	
		#IF IS_DEBUG_BUILD
	
			IF bGetUGC_byIDWithString
			AND bLoadFromOtherUaer
				STRING stWidgetContents 
				stWidgetContents = GET_CONTENTS_OF_TEXT_WIDGET(twID)
				IF IS_STRING_NULL(stWidgetContents)
					bGetUGC_byIDWithString = FALSE
				ENDIF
				IF GET_UGC_BY_CONTENT_ID(sGetUGC_content, stWidgetContents)			
					bGetUGC_byIDWithString = FALSE
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_DEAL_WITH_LOADING	
					CORRECT_MAX_FOR_MENUS_FROM_UGC(g_FMMC_STRUCT.iMissionType, g_FMMC_STRUCT.iNumParticipants, g_FMMC_STRUCT.iRaceType)
				ENDIF
			ENDIF
			
			UPDATE_WIDGETS()
			
			#IF IS_DEBUG_BUILD
			MAINTAIN_ENTITY_DETAIL_EXPORT()
			#ENDIF
			
			#IF SCRIPT_PROFILER_ACTIVE 
				ADD_SCRIPT_PROFILE_MARKER("process iEntityCreationStatus")
			#ENDIF
			
			IF sCurrentVarsStruct.bSaveXml
				SAVE_FM_MISSION_CREATOR_DATA(iXmlToSave, TRUE, iForceRaceType)
				sCurrentVarsStruct.bSaveXml = FALSE
			ENDIF
			#IF SCRIPT_PROFILER_ACTIVE 
				ADD_SCRIPT_PROFILE_MARKER("SAVE_FM_MISSION_CREATOR_DATA")
			#ENDIF
			
			IF bLoadXML
				IF LOAD_XML_DATA(iXmlToLoad, TRUE)
					IF NOT IS_BIT_SET(iLocalBitSet, biMenuSetUpAfterStartPlaced)
						SET_BIT(iLocalBitSet, biMenuSetUpAfterStartPlaced)
						REFRESH_MENU(sFMMCMenu)	
					ENDIF
					sCurrentVarsStruct.iSubOptionStatus = FMMC_SUB_DEFAULT
					DELETE_BLIPS_AND_CHECKPOINTS()
					PLACE_STARTING_CARS()
					WARP_CAMERA_TO_START_LOCATION(sCamData, 100.0)
					IF g_FMMC_STRUCT.iNumLaps = 0
					OR g_FMMC_STRUCT.iNumLaps = -1
						g_FMMC_STRUCT.iNumLaps = 1
					ENDIF
					bLoadXML = FALSE
				ENDIF
			ENDIF
			#IF SCRIPT_PROFILER_ACTIVE 
				ADD_SCRIPT_PROFILE_MARKER("bLoadXML")
			#ENDIF
			
			//Maintain_Hud_Creator_Tool(wgGroup)
			IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_F)
				IF IS_FAKE_MULTIPLAYER_MODE_SET() = FALSE
					sCurrentVarsStruct.iEntityCreationStatus = STAGE_ENTITY_PLACEMENT_END_MENU
				ENDIF
			ENDIF
			#IF SCRIPT_PROFILER_ACTIVE 
				ADD_SCRIPT_PROFILE_MARKER("IS_KEYBOARD_KEY_JUST_PRESSED(KEY_F)")
				SCRIPT_PROFILER_END_OF_FRAME()
			#ENDIF
			
			IF g_bDisableCreatorForceTest
				sCurrentVarsStruct.creationStats.bMadeAChange = FALSE
				sCurrentVarsStruct.creationStats.iTimesTestedLoc = 1
			ENDIF
		#ENDIF
		IF IS_BIT_SET(sFMMCdata.iBitSet, bMenuJustChangedPlacementBlocker)
			PRINTLN("[LM] - Creator Bit - Clearing bMenuJustChangedPlacementBlocker")
			CLEAR_BIT(sFMMCdata.iBitSet, bMenuJustChangedPlacementBlocker)
		ENDIF
		
		//Quit if the player is in singleplayer
		IF GET_NUMBER_OF_THREADS_RUNNING_THE_SCRIPT_WITH_THIS_HASH(hash("main")) != 0
			PRINTLN("[LH] The player has escaped to singleplayer! Cleaning up Creator.")
			SCRIPT_CLEANUP(TRUE)
		ENDIF
		
		//Quit if the player is in Freemode
		IF g_Private_Gamemode_Current = GAMEMODE_FM
		AND NETWORK_IS_GAME_IN_PROGRESS()
			PRINTLN("[LH] A Network Game is in Progress! Cleaning up Creator.")
			SCRIPT_CLEANUP(TRUE)
		ENDIF
		
		//If we've been signed out the wait for Brenda to dealwith cleanup
		IF g_bKillFMMC_SignedOut
			SCRIPT_CLEANUP(TRUE)
			PRINTLN("g_bKillFMMC_SignedOut = TRUE")
		ENDIF
		
		IF GET_NUMBER_OF_THREADS_RUNNING_THE_SCRIPT_WITH_THIS_HASH(hash("freemode")) != 0
			PRINTLN("The player has escaped to freemode! Cleaning up Creator.")
			SCRIPT_CLEANUP(TRUE)
			NETWORK_BAIL_FROM_CREATOR()
		ENDIF
	ENDWHILE
ENDSCRIPT


