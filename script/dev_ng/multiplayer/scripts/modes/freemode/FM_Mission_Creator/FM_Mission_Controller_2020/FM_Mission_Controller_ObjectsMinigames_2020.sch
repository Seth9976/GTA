// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### System: GTA V Online Mission Controller - Object Minigames --------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Script Name: FM_Mission_Controller_2020.sc ------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Contains functions to run minigames
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### This script was forked from FM_Mission_Controller.sc at the beginning of 2020		 																				  
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

USING "FM_Mission_Controller_EntityObjectives_2020.sch"

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Heist Bags ------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions relating to the spawning of bags for minigames.  -------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

FUNC BOOL SHOULD_USE_ARMOUR_BAG_ANIMS()
	IF GET_PED_DRAWABLE_VARIATION(LocalPlayerPed, PED_COMP_SPECIAL2) = 0
		#IF IS_DEBUG_BUILD
			IF iDebugDrillOutfitCheckOverride > -1
				sApplyOutfitData.eOutfit = INT_TO_ENUM(MP_OUTFIT_ENUM, iDebugDrillOutfitCheckOverride)
			ENDIF
		#ENDIF
		
		//Some thicker outfits will require the armoured version of the bag anims to play.
		HEIST_OUTFIT_SYTLE eStyle = GET_STYLE_FROM_OUTFIT(ENUM_TO_INT(sApplyOutfitData.eOutfit))
		
		CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [SHOULD_USE_ARMOUR_BAG_ANIMS] eOutfit = ", ENUM_TO_INT(sApplyOutfitData.eOutfit), " eStyle = ", ENUM_TO_INT(eStyle))
		
		SWITCH eStyle
			//Every outfit in these styles should use the armoured anims.
			CASE OUTFIT_STYLE_HEAVY_COMBAT
			CASE OUTFIT_STYLE_CASUAL_STEALTH
			CASE OUTFIT_STYLE_CASUAL_PILOT
			CASE OUTFIT_STYLE_SMART_SUITS
			CASE OUTFIT_STYLE_SLOPPY_SUITS
			CASE OUTFIT_STYLE_SHARP_SUITS
			CASE OUTFIT_STYLE_MINIMAL_SUITS
			CASE OUTFIT_STYLE_TUXEDOS
			CASE OUTFIT_STYLE_REFUSE_COLLECTOR
			CASE OUTFIT_STYLE_NIGHT_BIKER
			CASE OUTFIT_STYLE_PRISON_OFFICER
			CASE OUTFIT_STYLE_COVERALLS
				CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [SHOULD_USE_ARMOUR_BAG_ANIMS] outfit style needs armoured anims.")
			
				RETURN TRUE
			BREAK
			
			//Every outfit in these styles should use the unarmoured anims.
			CASE OUTFIT_STYLE_POLICE
			CASE OUTFIT_STYLE_PRISONER
			CASE OUTFIT_STYLE_TOURIST
			CASE OUTFIT_STYLE_HAZCHEM
				CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [SHOULD_USE_ARMOUR_BAG_ANIMS] outfit style needs unarmoured anims.")
			
				RETURN FALSE
			BREAK

			//These styles have a mixture of outfits, some need the armoured anims and some don't.
			CASE OUTFIT_STYLE_STREET
			CASE OUTFIT_STYLE_CASUAL
			CASE OUTFIT_STYLE_DRIVER
			CASE OUTFIT_STYLE_STREET_COMBAT
			CASE OUTFIT_STYLE_TACTICAL_STEALTH
			CASE OUTFIT_STYLE_LIGHT_COMBAT
			CASE OUTFIT_STYLE_STEALTH_PILOT
			CASE OUTFIT_STYLE_FIGHTER_PILOT
				SWITCH sApplyOutfitData.eOutfit
					CASE OUTFIT_HEIST_STREET_2
					CASE OUTFIT_HEIST_CASUAL_1
					CASE OUTFIT_HEIST_STREET_COMBAT_0
					CASE OUTFIT_HEIST_STREET_COMBAT_2
					CASE OUTFIT_HEIST_LIGHT_COMBAT_2
					CASE OUTFIT_HEIST_TACTICAL_STEALTH_0
					CASE OUTFIT_HEIST_TACTICAL_STEALTH_2
					CASE OUTFIT_HEIST_DRIVER_0
					CASE OUTFIT_HEIST_DRIVER_1
					CASE OUTFIT_HEIST_DRIVER_2
					CASE OUTFIT_HEIST_FLIGHT_SUIT_0
					CASE OUTFIT_HEIST_FLIGHT_SUIT_1
					CASE OUTFIT_HEIST_FLIGHT_SUIT_3
						CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [SHOULD_USE_ARMOUR_BAG_ANIMS] Specific outfit needs armoured anims.")
					
						RETURN TRUE
					BREAK
				ENDSWITCH
			BREAK
		ENDSWITCH
	ELSE
		CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [SHOULD_USE_ARMOUR_BAG_ANIMS] Player is wearing armour, use armoured anims.")
	
		//If armour is on then always play the armoured bag anims.
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL SHOULD_USE_SUIT_BAG_ANIMS()

	#IF IS_DEBUG_BUILD
		IF iDebugDrillOutfitCheckOverride > -1
			sApplyOutfitData.eOutfit = INT_TO_ENUM(MP_OUTFIT_ENUM, iDebugDrillOutfitCheckOverride)
		ENDIF
	#ENDIF

	//Some outfits will require the suit version of the bag anims to play.
	HEIST_OUTFIT_SYTLE eStyle = GET_STYLE_FROM_OUTFIT(ENUM_TO_INT(sApplyOutfitData.eOutfit))
	
	CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [SHOULD_USE_SUIT_BAG_ANIMS] eOutfit = ", ENUM_TO_INT(sApplyOutfitData.eOutfit), " eStyle = ", ENUM_TO_INT(eStyle))
	
	SWITCH eStyle
		//Every outfit in these styles should use the suit anims.
		CASE OUTFIT_STYLE_SMART_SUITS
		CASE OUTFIT_STYLE_SLOPPY_SUITS
		CASE OUTFIT_STYLE_SHARP_SUITS
		CASE OUTFIT_STYLE_MINIMAL_SUITS
		CASE OUTFIT_STYLE_TUXEDOS
			CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [SHOULD_USE_SUIT_BAG_ANIMS] outfit style needs armoured anims.")
		
			RETURN TRUE
		BREAK
	ENDSWITCH
	
	RETURN FALSE
ENDFUNC

FUNC BOOL CREATE_HACK_BAG_OBJECTS(BOOL bSetInvisible = FALSE)
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_playerBD[iPartToUse].netMiniGameObj3)
		REQUEST_MODEL(MC_playerBD_1[iLocalPart].mnHeistGearBag)
		IF HAS_MODEL_LOADED(MC_playerBD_1[iLocalPart].mnHeistGearBag)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_BAG)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_BAG)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_BAG)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					IF FMMC_CREATE_NET_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3, MC_playerBD_1[iLocalPart].mnHeistGearBag,GET_ENTITY_COORDS(LocalPlayerPed),bIsLocalPlayerHost)
						SET_ENTITY_COLLISION(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3), FALSE)
						SET_ENTITY_INVINCIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3), TRUE)
						SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3), NOT bSetInvisible)
						SET_MODEL_AS_NO_LONGER_NEEDED(MC_playerBD_1[iLocalPart].mnHeistGearBag)
						
						CDEBUG1LN(DEBUG_MISSION, "[AW_MISSION] CREATE_BAG_OBJECTS: successfully created bag object.")
						CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_BAG)
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

PROC DELETE_HACK_BAG_OBJECT()
	OBJECT_INDEX tempObj
	
	IF NETWORK_DOES_NETWORK_ID_EXIST(MC_playerBD[iPartToUse].netMiniGameObj3)
		tempObj = NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3)
		
		IF NETWORK_HAS_CONTROL_OF_NETWORK_ID(MC_playerBD[iPartToUse].netMiniGameObj3)
			CDEBUG1LN(DEBUG_MISSION, "[AW_MISSION] DELETE_BAG_OBJECT: deleted bag object.")
		
			DELETE_OBJECT(tempObj)
		ELSE
			CDEBUG1LN(DEBUG_MISSION, "[AW_MISSION] DELETE_BAG_OBJECT: set bag as no longer needed.")
		
			CLEANUP_NET_ID(MC_playerBD[iPartToUse].netMiniGameObj3)
		ENDIF
		
		MC_RESERVE_NETWORK_MISSION_OBJECTS(-1)
	ENDIF
ENDPROC

FUNC BOOL CREATE_BAG_OBJECTS_AT_POSITION(VECTOR vPosition, BOOL bSetInvisible = FALSE, BOOL bSetNoAlpha = FALSE)

	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[0])
		REQUEST_MODEL(MC_playerBD_1[iLocalPart].mnHeistGearBag)
		IF HAS_MODEL_LOADED(MC_playerBD_1[iLocalPart].mnHeistGearBag)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_BAG)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_BAG)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_BAG)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					PRINTLN("[RCC MISSION] CREATE_BAG_OBJECTS_AT_POSITION - GET_NUM_RESERVED_MISSION_OBJECTS: ", GET_NUM_RESERVED_MISSION_OBJECTS(FALSE))
					IF FMMC_CREATE_NET_OBJ(niMinigameObjects[0], MC_playerBD_1[iLocalPart].mnHeistGearBag,vPosition, FALSE)
						SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[0]), FALSE)
						SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[0]), TRUE)
						SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[0]), NOT bSetInvisible)
						SET_MODEL_AS_NO_LONGER_NEEDED(MC_playerBD_1[iLocalPart].mnHeistGearBag)
						SET_NETWORK_ID_CAN_MIGRATE(niMinigameObjects[0], FALSE)
						SET_NETWORK_ID_EXISTS_ON_ALL_MACHINES(niMinigameObjects[0], TRUE)
						
						IF bSetNoAlpha
							SET_ENTITY_ALPHA(NET_TO_OBJ(niMinigameObjects[0]), 0, FALSE)
						ENDIF

						PRINTLN("[RCC MISSION] CREATE_BAG_OBJECTS_AT_POSITION: successfully created bag object at position ", vPosition)
						CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_BAG)
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC STRING GET_BAG_ENTER_ANIM_NAME()
	
	STRING sThisString
	
	IF SHOULD_USE_ARMOUR_BAG_ANIMS()
		sThisString = "Hack_Enter_bag"
	ELSE
		IF SHOULD_USE_SUIT_BAG_ANIMS() 
			sThisString = "Hack_Enter_SUIT_bag"
		ELSE
			sThisString = "Hack_Enter_NO_ARMOUR_bag"
		ENDIF
	ENDIF

	PRINTLN("[AW_MISSION]GET_HACK_ENTER_ANIM_NAME -  ",sThisString)
	
	RETURN sThisString
	
ENDFUNC

FUNC STRING GET_BAG_LOOP_ANIM_NAME()
	
	STRING sThisString
	
	IF SHOULD_USE_ARMOUR_BAG_ANIMS()
		sThisString = "Hack_Loop_bag"
	ELSE
		IF SHOULD_USE_SUIT_BAG_ANIMS() 
			sThisString = "Hack_Loop_SUIT_bag"
		ELSE
			sThisString = "Hack_Loop_NO_ARMOUR_bag"
		ENDIF
	ENDIF

	PRINTLN("[AW_MISSION]GET_HACK_LOOP_ANIM_NAME -  ",sThisString)
	
	RETURN sThisString
	
ENDFUNC

FUNC STRING GET_BAG_EXIT_ANIM_NAME()
	
	STRING sThisString
	
	IF SHOULD_USE_ARMOUR_BAG_ANIMS()
		sThisString = "Hack_Exit_bag"
	ELSE
		IF SHOULD_USE_SUIT_BAG_ANIMS() 
			sThisString = "Hack_Exit_SUIT_bag"
		ELSE
			sThisString = "Hack_Exit_NO_ARMOUR_bag"
		ENDIF
	ENDIF

	PRINTLN("[AW_MISSION]GET_HACK_EXIT_ANIM_NAME -  ",sThisString)
	
	RETURN sThisString
	
ENDFUNC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Utility ---------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions that can be used by all kinds of minigames.  -----------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

// Disables phone, character wheel and selector 
PROC SUPPRESS_PLAYER_HUD_WHILE_IN_MINIGAME()
	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_MULTIPLAYER_INFO)
	DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_MULTIPLAYER_INFO) 
	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_CHARACTER_WHEEL)
	DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_CHARACTER_WHEEL) 
	DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_PHONE)	
	DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_CELLPHONE_UP)
	DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_CELLPHONE_DOWN)
	DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_CELLPHONE_CANCEL)
	DISABLE_SELECTOR_THIS_FRAME()
	DISABLE_CELLPHONE_CAMERA_APP_THIS_FRAME_ONLY()	
	DISABLE_CELLPHONE_THIS_FRAME_ONLY()
	DISABLE_DPADDOWN_THIS_FRAME()
	DISABLE_REPLAY_RECORDING_UI_THIS_FRAME()
ENDPROC

FUNC BOOL HAS_PLAYER_PRESSED_ACCEPT_BUTTON()
	IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
		IF IS_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_CURSOR_ACCEPT)
		OR IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_CURSOR_ACCEPT)
			RETURN TRUE
		ENDIF
	ELSE
		IF IS_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_FRONTEND_ACCEPT)
		OR IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_FRONTEND_ACCEPT)
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL HAS_PLAYER_PRESSED_BACK_OUT_BUTTON()
	IF NOT IS_PAUSE_MENU_ACTIVE()
		IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
			DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_PAUSE)
			
			IF IS_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_CURSOR_CANCEL)
			OR IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_CURSOR_CANCEL)
				RETURN TRUE
			ENDIF
		ELSE
			IF IS_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_FRONTEND_CANCEL)
			OR IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_FRONTEND_CANCEL)
				RETURN TRUE
			ENDIF
		ENDIF
	ENDIF
	RETURN FALSE
ENDFUNC

PROC DISPLAY_MINIGAME_PROMPT(STRING sText, INT iObj = -1, BOOL bCurvedWindow = TRUE)
	
	IF iObj < FMMC_MAX_NUM_OBJECTS
	AND iObj > -1
		IF NOT IS_STRING_NULL_OR_EMPTY(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].tlObjectInteractionPromptText)
			sText = TEXT_LABEL_TO_STRING(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].tlObjectInteractionPromptText)
		ENDIF
	ENDIF
	
	DISPLAY_HELP_TEXT_THIS_FRAME(sText, bCurvedWindow)
	SET_BIT(iLocalBoolCheck32, LBOOL32_MINIGAME_HELP_TEXT_SHOWING_THIS_FRAME)
ENDPROC

PROC SHOW_MINIGAME_CONTROLS_HELPTEXT(STRING sHelptextForController, STRING sHelptextForMouseAndKeyboard, INT iObj, BOOL bCurvedWindow)
	IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
		DISPLAY_MINIGAME_PROMPT(sHelptextForMouseAndKeyboard, iObj, bCurvedWindow)		
	ELSE
		DISPLAY_MINIGAME_PROMPT(sHelptextForController, iObj, bCurvedWindow)	
	ENDIF
ENDPROC

PROC SET_REMOTE_PLAYERS_INVISIBLE_THIS_FRAME()	
	INT iPart = -1
	WHILE DO_PARTICIPANT_LOOP(iPart, DPLF_EXCLUDE_LOCAL_PART | DPLF_FILL_PLAYER_IDS |  DPLF_CHECK_PLAYER_OK)			
		SET_PLAYER_INVISIBLE_LOCALLY(piParticipantLoop_PlayerIndex, TRUE)				
	ENDWHILE
ENDPROC

FUNC BOOL IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON(BOOL bMainCheck, BOOL bCheckVehicle = TRUE)

	UNUSED_PARAMETER(bMainCheck) // Only used for prints so far
	
	IF NOT bLocalPlayerPedOk
		// The player's ped isn't okay!
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | bLocalPlayerPedOk is FALSE!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | bLocalPlayerPedOk is FALSE!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_PAUSE_MENU_ACTIVE()
		// The pause menu is on screen!
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Pause menu is active!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Pause menu is active!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_PHONE_ONSCREEN()
		// The phone is on screen!
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Phone is active!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Phone is active!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF bCheckVehicle
		IF IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
			// Player is driving!
			#IF IS_DEBUG_BUILD
			IF bMainCheck
				PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is in a vehicle!")
			ELSE
				PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is in a vehicle!")
			ENDIF
			#ENDIF
			
			RETURN TRUE
		ENDIF
	ENDIF
	
	IF IS_LOCAL_PLAYER_USING_DRONE()
	OR IS_PLAYER_INITIALISING_DRONE()
	OR IS_DRONE_CLEANING_UP()
		// Player is using a drone!
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is using a drone!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is using a drone!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_INTERACTION_MENU_OPEN()
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is using the Interaction menu!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is using the Interaction menu!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_HUD_COMPONENT_ACTIVE(NEW_HUD_WEAPON_WHEEL)
	OR IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_SELECT_WEAPON)
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is using the weapon wheel!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is using the weapon wheel!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_PED_SPRINTING(LocalPlayerPed)
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is sprinting!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is sprinting!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_PED_JUMPING(LocalPlayerPed)
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is jumping!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is jumping!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_PED_CLIMBING(LocalPlayerPed)
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is climbing!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is climbing!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_PED_LANDING(LocalPlayerPed)
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is landing!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is landing!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_PED_PERFORMING_MELEE_ACTION(LocalPlayerPed)
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is performing a melee action!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is performing a melee action!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_BROWSER_OPEN()
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is using the phone browser!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is using the phone browser!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_AIMING_THROUGH_SNIPER_SCOPE(LocalPlayerPed)
	OR (IS_CONTROL_PRESSED(PLAYER_CONTROL, INPUT_AIM) AND GET_CURRENT_PLAYER_WEAPON_TYPE() != WEAPONTYPE_UNARMED)
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is using a sniper scope!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Player is using a sniper scope!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF g_bMissionEnding
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Blocked by g_bMissionEnding!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Blocked by g_bMissionEnding!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF IS_SKYSWOOP_IN_SKY()
		#IF IS_DEBUG_BUILD
		IF bMainCheck
			PRINTLN("[CanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Blocked by IS_SKYSWOOP_IN_SKY()!")
		ELSE
			PRINTLN("[SPAMCanInteract] IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON | Blocked by IS_SKYSWOOP_IN_SKY()!")
		ENDIF
		#ENDIF
		
		RETURN TRUE
	ENDIF

	RETURN FALSE
ENDFUNC

PROC SET_OBJECT_TO_BE_PICKED_UP_ASAP(INT iObj)
	iObjectToPickUpASAP = iObj
	
	PRINTLN("[Objects][Object ", iObj, "] SET_OBJECT_TO_BE_PICKED_UP_ASAP | Setting obj ", iObjectToPickUpASAP, " to be picked up ASAP!")
	DEBUG_PRINTCALLSTACK()
ENDPROC

PROC SET_OBJECT_AS_HACKED(INT iObj)
	IF MC_playerBD[iLocalPart].iObjHacked != iObj
		MC_playerBD[iLocalPart].iObjHacked = iObj
		PRINTLN("[Objects][Object ", iObj, "] SET_OBJECT_AS_HACKED | Setting object ", iObj, " as hacked!")
		
		IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectToPickUpAfterMinigame > -1
			SET_OBJECT_TO_BE_PICKED_UP_ASAP(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectToPickUpAfterMinigame)
		ENDIF
		
		IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iPreReqToCompleteAfterMinigame > -1
			SET_PREREQUISITE_COMPLETED(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iPreReqToCompleteAfterMinigame, TRUE)
		ENDIF
	ENDIF
ENDPROC

PROC SET_CURRENT_OBJECT_AS_HACKED(BOOL bClearObjHacking = FALSE)
	IF MC_playerBD[iLocalPart].iObjHacking > -1
		SET_OBJECT_AS_HACKED(MC_playerBD[iLocalPart].iObjHacking)
	ELSE
		PRINTLN("[Objects][Object ", MC_playerBD[iLocalPart].iObjHacking, "] SET_CURRENT_OBJECT_AS_HACKED | iObjHacking is -1! Unable to mark as hacked")
		ASSERTLN("[Objects][Object ", MC_playerBD[iLocalPart].iObjHacking, "] SET_CURRENT_OBJECT_AS_HACKED | iObjHacking is -1! Unable to mark as hacked")
	ENDIF
	
	IF bClearObjHacking
		PRINTLN("[Objects][Object ", MC_playerBD[iLocalPart].iObjHacking, "] SET_CURRENT_OBJECT_AS_HACKED | Clearing iObjHacking")
		CLEAR_OBJECT_HACKING()
	ENDIF
ENDPROC
FUNC BOOL SHOULD_CHECK_ANIM_EVENTS_ON_PROP(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__BOMB_PLANT
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CUT_OUT_PAINTING
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__USE_KEY_ON_DOOR
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__GLASS_CUTTING
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__OPEN_CRATE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC PROCESS_INTERACT_WITH_ANIMATED_PROP_TAGS(INTERACT_WITH_PARAMS& sInteractWithParams, OBJECT_INDEX oiSpawnedProp)
	
	// Player events
	IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("Create"))
		SET_ENTITY_VISIBLE(oiSpawnedProp, TRUE)
		PRINTLN("[InteractWith_SpawnedProps] PROCESS_INTERACT_WITH_ANIMATED_PROP_TAGS - 'Create' event fired on local player | Making prop visible")
	ENDIF
	
	IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("Delete"))
		SET_ENTITY_VISIBLE(oiSpawnedProp, FALSE)
		PRINTLN("[InteractWith_SpawnedProps] PROCESS_INTERACT_WITH_ANIMATED_PROP_TAGS - 'Delete' event fired on local player | Hiding prop")
	ENDIF
	
	// Entity events
	IF SHOULD_CHECK_ANIM_EVENTS_ON_PROP(sInteractWithParams)
		IF HAS_ANIM_EVENT_FIRED(oiSpawnedProp, HASH("Create"))
			SET_ENTITY_VISIBLE(oiSpawnedProp, TRUE)
			PRINTLN("[InteractWith_SpawnedProps] PROCESS_INTERACT_WITH_ANIMATED_PROP_TAGS - 'Create' event fired on oiSpawnedProp | Making prop visible")
		ENDIF
		
		IF HAS_ANIM_EVENT_FIRED(oiSpawnedProp, HASH("Delete"))
			SET_ENTITY_VISIBLE(oiSpawnedProp, FALSE)
			PRINTLN("[InteractWith_SpawnedProps] PROCESS_INTERACT_WITH_ANIMATED_PROP_TAGS - 'Delete' event fired on oiSpawnedProp | Hiding prop")
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL HAS_ANIM_BREAKOUT_EVENT_FIRED()

	IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("BREAKOUT"))
	OR HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("Breakout"))
		PRINTLN("HAS_ANIM_BREAKOUT_EVENT_FIRED | Hit a BREAKOUT")
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC PROCESS_HACKING_CLEANUP()
	IF g_FMMC_STRUCT.bRememberToCleanUpHacking
		PRINTLN("[AW_MISSION] SHOULD CLEAN UP HACKING ")
		IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
			PRINTLN("[AW_MISSION] SS RUNNING ")
			IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.99
				DELETE_HACKING_KEYCARD_OBJECT()
				DELETE_LAPTOP_OBJECT()
				APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
				RUN_LOCAL_PLAYER_PROOF_SETTING(TRUE)				
				DELETE_HACK_BAG_OBJECT()
				SET_PED_USING_ACTION_MODE(LocalPlayerPed,TRUE)
				REMOVE_ANIM_DICT("anim@heists@ornate_bank@hack")
				SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,TRUE,FALSE)
				PRINTLN("[AW_MISSION] LAPTOP HACK CLEAN UP ")
				g_FMMC_STRUCT.bRememberToCleanUpHacking = FALSE
			ENDIF
		ELSE
			DELETE_HACKING_KEYCARD_OBJECT()
			DELETE_LAPTOP_OBJECT()
			APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
			RUN_LOCAL_PLAYER_PROOF_SETTING(TRUE)			
			DELETE_HACK_BAG_OBJECT()
			SET_PED_USING_ACTION_MODE(LocalPlayerPed,TRUE)
			REMOVE_ANIM_DICT("anim@heists@ornate_bank@hack")
			SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,TRUE,FALSE)
			PRINTLN("[AW_MISSION] SS NOT RUNNING LAPTOP HACK CLEAN UP ")
			g_FMMC_STRUCT.bRememberToCleanUpHacking = FALSE
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL HAS_MINIGAME_TIMER_BEEN_INITIALISED(INT iStoreSlot = 0)

	IF iStoreSlot = 0
		IF HAS_NET_TIMER_STARTED(stMGTimer0) 
			RETURN TRUE
		ENDIF
	ELIF iStoreSlot = 1
		IF HAS_NET_TIMER_STARTED(stMGTimer1) 
			RETURN TRUE
		ENDIF
	ELSE 
		SCRIPT_ASSERT("[RCC MISSION] - Invalid telemetry store slot - should be either 0 or 1 if you require more slots see Adam W")
	ENDIF
	
	RETURN FALSE

ENDFUNC

PROC START_MINIGAME_TIMER_FOR_TELEMETRY(INT iStoreSlot = 0)

	IF iStoreSlot = 0
		REINIT_NET_TIMER(stMGTimer0) 
	ELIF iStoreSlot = 1
		REINIT_NET_TIMER(stMGTimer1) 
	ELSE 
		SCRIPT_ASSERT("[RCC MISSION] - Invalid telemetry store slot - should be either 0 or 1 if you require more slots see Adam W")
	ENDIF

ENDPROC

PROC STORE_MINIGAME_TIMER_FOR_TELEMETRY(INT iStoreSlot = 0)

	IF iStoreSlot = 0
		g_sJobHeistInfo.m_minigameTimeTaken0  = GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(stMGTimer0)
	ELIF iStoreSlot = 1
		g_sJobHeistInfo.m_minigameTimeTaken1  = GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(stMGTimer1)
	ELSE 
		SCRIPT_ASSERT("[RCC MISSION] - Invalid telemetry store slot - should be either 0 or 1 if you require more slots see Adam W")
	ENDIF

ENDPROC

//Call once to increase attempts
PROC INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(INT iStoreSlot = 0)

	IF iStoreSlot = 0
		iMGAttempts0 ++ 
	ELIF iStoreSlot = 1
		iMGAttempts1 ++ 
	ELSE 
		SCRIPT_ASSERT("[RCC MISSION] - Invalid telemetry store slot - should be either 0 or 1 if you require more slots see Adam W")
	ENDIF

ENDPROC

PROC STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(INT iStoreSlot = 0)

	IF iStoreSlot = 0
		g_sJobHeistInfo.m_minigameNumberOfTimes0   = iMGAttempts0
	ELIF iStoreSlot = 1
		g_sJobHeistInfo.m_minigameNumberOfTimes1   = iMGAttempts1
	ELSE 
		SCRIPT_ASSERT("[RCC MISSION] - Invalid telemetry store slot - should be either 0 or 1 if you require more slots see Adam W")
	ENDIF

ENDPROC

/// PURPOSE:
///    Checks if another player is potentially occupying a given position.
/// PARAMS:
///    vPos - The position to check.
///    fRadius - If the player is within this radius around the position then they are considered occupying it.
FUNC BOOL IS_ANOTHER_PLAYER_BLOCKING_THE_MINIGAME_OBJECT(OBJECT_INDEX obj, FLOAT fRadius)
	VECTOR vObjPos = GET_ENTITY_COORDS(obj)
	VECTOR vObjOffset1 = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(obj, <<-0.3, 0.0, 0.0>>) + <<0.0, 0.0, 2.0>>
	VECTOR vObjOffset2 = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(obj, <<-0.3, -1.25, 0.0>>) + <<0.0, 0.0, -1.5>>
	
	#IF IS_DEBUG_BUILD
		IF bHumaneSyncLockDebug
			DRAW_DEBUG_ANGLED_AREA(vObjOffset1, vObjOffset2, 1.0,255,0,0,100)
		ENDIF
	#ENDIF

	INT iPartLoop
	PRINTLN("[PLAYER_LOOP] - IS_ANOTHER_PLAYER_BLOCKING_THE_MINIGAME_OBJECT")
	FOR iPartLoop = 0 TO (GET_MAXIMUM_PLAYERS_ON_MISSION() - 1)
		PARTICIPANT_INDEX currentParticipant = INT_TO_PARTICIPANTINDEX(iPartLoop)
	
		IF NETWORK_IS_PARTICIPANT_ACTIVE(currentParticipant)
			PLAYER_INDEX currentPlayer = NETWORK_GET_PLAYER_INDEX(currentParticipant)
		
			IF IS_NET_PLAYER_OK(NETWORK_GET_PLAYER_INDEX(currentParticipant))
			AND currentPlayer != LocalPlayer
				PED_INDEX partPed = GET_PLAYER_PED(currentPlayer)
				VECTOR vPedPos = GET_ENTITY_COORDS(partPed)
				FLOAT fDistFromPos = VDIST(vPedPos, vObjPos)
				
				IF fDistFromPos < fRadius
				AND fDistFromPos < VDIST(GET_ENTITY_COORDS(LocalPlayerPed), vObjPos)
				AND IS_ENTITY_IN_ANGLED_AREA(partPed, vObjOffset1, vObjOffset2, 0.75)
					PRINTLN("[RCC MISSION][MINIGAME][IS_ANOTHER_PLAYER_BLOCKING_POSITION] Player ", iPartLoop, " is blocking position ", vObjPos, " distance = ", fDistFromPos)
					
					RETURN TRUE
				ENDIF
			ENDIF
		ENDIF
	ENDFOR
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_ANOTHER_PLAYER_BLOCKING_CONTAINER_LOCATION(OBJECT_INDEX obj, FLOAT fRadius)
	VECTOR vObjPos = GET_ENTITY_COORDS(obj)
	VECTOR vObjOffset1 = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(obj, <<-0.3, 0.0, 0.0>>) + <<0.0, 0.0, 2.0>>
	VECTOR vObjOffset2 = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(obj, <<-0.3, -1.25, 0.0>>) + <<0.0, 0.0, -1.5>>

	INT iPartLoop
	PRINTLN("[PLAYER_LOOP] - IS_ANOTHER_PLAYER_BLOCKING_CONTAINER_LOCATION")
	FOR iPartLoop = 0 TO (GET_MAXIMUM_PLAYERS_ON_MISSION() - 1)
		PARTICIPANT_INDEX currentParticipant = INT_TO_PARTICIPANTINDEX(iPartLoop)
	
		IF NETWORK_IS_PARTICIPANT_ACTIVE(currentParticipant)
			PLAYER_INDEX currentPlayer = NETWORK_GET_PLAYER_INDEX(currentParticipant)
		
			IF IS_NET_PLAYER_OK(NETWORK_GET_PLAYER_INDEX(currentParticipant))
			AND currentPlayer != LocalPlayer
				PED_INDEX partPed = GET_PLAYER_PED(currentPlayer)
				VECTOR vPedPos = GET_ENTITY_COORDS(partPed)
				FLOAT fDistFromPos = VDIST(vPedPos, vObjPos)
				
				IF fDistFromPos < fRadius
				AND fDistFromPos < VDIST(GET_ENTITY_COORDS(LocalPlayerPed), vObjPos)
				AND IS_ENTITY_IN_ANGLED_AREA(partPed, vObjOffset1, vObjOffset2, 0.75)
					PRINTLN("[TRACKIFY] [RCC MISSION] [IS_ANOTHER_PLAYER_BLOCKING_POSITION] Player ", iPartLoop, " is blocking position ", vObjPos, " distance = ", fDistFromPos)
					
					RETURN TRUE
				ENDIF
			ENDIF
		ENDIF
	ENDFOR
	
	RETURN FALSE
ENDFUNC

/// PURPOSE:
///    Checks if any mission vehicle is potentially occupying a given position.
/// PARAMS:
///    vPos - The position to check.
///    fRadius - If the vehicle is within this radius around the position then they are considered occupying it.
FUNC BOOL IS_THE_MINIGAME_OBJECT_BLOCKED_BY_VEH(OBJECT_INDEX obj, FLOAT fRadius)
	VECTOR vObjPos = GET_ENTITY_COORDS(obj)
	VECTOR vObjOffset1 = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(obj, <<-0.3, 0.0, 0.0>>) + <<0.0, 0.0, 2.0>>
	VECTOR vObjOffset2 = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(obj, <<-0.3, -1.25, 0.0>>) + <<0.0, 0.0, -1.5>>
	
	INT iVeh
						
	FOR iVeh = 0 TO (MC_serverBD.iNumVehCreated - 1)
		IF(NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(MC_serverBD_1.sFMMC_SBD.niVehicle[iveh]))
			VEHICLE_INDEX tempVeh = NET_TO_VEH(MC_serverBD_1.sFMMC_SBD.niVehicle[iveh])
			VECTOR vVehPos = GET_ENTITY_COORDS(tempVeh)
			FLOAT fDistFromPos = VDIST(vVehPos, vObjPos)
		
			IF fDistFromPos < fRadius
			AND fDistFromPos < VDIST(GET_ENTITY_COORDS(LocalPlayerPed), vObjPos)
			AND IS_ENTITY_IN_ANGLED_AREA(tempVeh, vObjOffset1, vObjOffset2, 0.75)
				PRINTLN("[HACKING] [RCC MISSION] [IS_THE_MINIGAME_OBJECT_BLOCKED_BY_VEH] Vehicle ", iveh, " is blocking position ", vObjPos, " distance = ", fDistFromPos)
					
				RETURN TRUE
			ENDIF
		ENDIF
	ENDFOR
	
	RETURN FALSE
ENDFUNC

PROC SET_HACK_FAIL_BIT_SET(INT iCall)

	UNUSED_PARAMETER(iCall)
	
	IF NOT IS_BIT_SET(MC_playerBD[iLocalPart].iHackFailBitset, MC_playerBD[iLocalPart].iObjHacking)
		PRINTLN("SET_HACK_FAIL_BIT_SET - Call ", iCall, " - Setting MC_playerBD[iLocalPart].iHackFailBitset bit ", MC_playerBD[iLocalPart].iObjHacking)
		DEBUG_PRINTCALLSTACK()
		
		SET_BIT(MC_playerBD[iLocalPart].iHackFailBitset, MC_playerBD[iLocalPart].iObjHacking)
	ENDIF
ENDPROC

FUNC BOOL SHOULD_OBJECT_INTERACTION_HELP_TEXT_BE_BLOCKED()
	
	IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("CH_EMP_HELP")
		CDEBUG1LN(DEBUG_MISSION, "SHOULD_OBJECT_INTERACTION_HELP_TEXT_BE_BLOCKED() Return TRUE, blocked due to CH_EMP_HELP help message being displayed.")
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_PLAYER_REQUIRED_DIST_TO_INTERACT_WITH_KEYPAD(PED_INDEX pedToCheck, OBJECT_INDEX tempObj)

	VECTOR vKeypadInteractPoint = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, << 0.0, -0.9, 0.0 >>)
	FLOAT fKeypadInteractZ = vKeypadInteractPoint.z
	IF GET_GROUND_Z_FOR_3D_COORD((vKeypadInteractPoint + << 0.0, 0.0, 0.5>>), fKeypadInteractZ)
		vKeypadInteractPoint.z = fKeypadInteractZ + 1.0 //If we got a valid ground pos + 1.0 for waist height.
	ELSE
		fKeypadInteractZ = vKeypadInteractPoint.z //If this fails use the object Z value.
	ENDIF

	IF VDIST2(GET_ENTITY_COORDS(pedToCheck, FALSE), vKeypadInteractPoint) <= (0.9 * 0.9)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC


// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Drilling --------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions relating to the drilling minigame.  --------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

FUNC BOOL CREATE_DRILL_OBJECT(BOOL bSetInvisible = FALSE)
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[0])
		REQUEST_MODEL(hei_prop_heist_drill)
		IF HAS_MODEL_LOADED(hei_prop_heist_drill)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[0])
						IF FMMC_CREATE_NET_OBJ(niMinigameObjects[0],hei_prop_heist_drill,GET_ENTITY_COORDS(LocalPlayerPed), bIsLocalPlayerHost)
							FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[0]), TRUE)
							SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[0]), FALSE)
							ATTACH_ENTITY_TO_ENTITY(NET_TO_OBJ(niMinigameObjects[0]),LocalPlayerPed,GET_PED_BONE_INDEX(LocalPlayerPed,BONETAG_PH_R_HAND),<<0,0,0>>,<<0,0,0>>)
							SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[0]), TRUE)
							SET_NETWORK_ID_CAN_MIGRATE(niMinigameObjects[0], FALSE)
							SET_MODEL_AS_NO_LONGER_NEEDED(hei_prop_heist_drill)
							
							SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[0]), NOT bSetInvisible)
							
							CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL)
							RETURN TRUE
						ENDIF
					ELSE
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC DELETE_DRILL_OBJECT()
	OBJECT_INDEX tempObj
	
	IF NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[0])
		tempObj = NET_TO_OBJ(niMinigameObjects[0])
		
		IF NETWORK_HAS_CONTROL_OF_NETWORK_ID(niMinigameObjects[0])
			PRINTLN("[DRILLING] - [RCC MISSION] DELETE_DRILL_OBJECT: deleted object.")
			DELETE_OBJECT(tempObj)
		ELSE
			PRINTLN("[DRILLING] - [RCC MISSION] DELETE_DRILL_OBJECT: set object as no longer needed.")
			CLEANUP_NET_ID(niMinigameObjects[0])
		ENDIF
		
		MC_RESERVE_NETWORK_MISSION_OBJECTS(-1)
	ENDIF
ENDPROC

FUNC BOOL CREATE_DRILL_BAG_OBJECT(BOOL bSetInvisible = FALSE)

	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
		REQUEST_MODEL(MC_playerBD_1[iLocalPart].mnHeistGearBag)
		IF HAS_MODEL_LOADED(MC_playerBD_1[iLocalPart].mnHeistGearBag)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_BAG)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_BAG)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_BAG)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
						IF FMMC_CREATE_NET_OBJ(niMinigameObjects[1],MC_playerBD_1[iLocalPart].mnHeistGearBag,GET_ENTITY_COORDS(LocalPlayerPed), bIsLocalPlayerHost)
							FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
							SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
							SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
							SET_NETWORK_ID_CAN_MIGRATE(niMinigameObjects[1], FALSE)
							SET_MODEL_AS_NO_LONGER_NEEDED(MC_playerBD_1[iLocalPart].mnHeistGearBag)
							
							SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), NOT bSetInvisible)
							CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_BAG)
							
							RETURN TRUE
						ENDIF
					ELSE
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC DELETE_DRILL_BAG_OBJECT()
	OBJECT_INDEX tempObj
	
	IF NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
		tempObj = NET_TO_OBJ(niMinigameObjects[1])
		
		IF NETWORK_HAS_CONTROL_OF_NETWORK_ID(niMinigameObjects[1])
			PRINTLN("[DRILLING] - [RCC MISSION] DELETE_DRILL_BAG_OBJECT: deleted object.")
			DELETE_OBJECT(tempObj)
		ELSE
			PRINTLN("[DRILLING] - [RCC MISSION] DELETE_DRILL_BAG_OBJECT: set object as no longer needed.")
			CLEANUP_NET_ID(niMinigameObjects[1])
		ENDIF
		
		MC_RESERVE_NETWORK_MISSION_OBJECTS(-1)
	ENDIF
ENDPROC

FUNC BOOL CREATE_DRILL_BOX_OBJECT(VECTOR vPos, VECTOR vRot)
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[2])
		REQUEST_MODEL(HEI_PROP_HEIST_DEPOSIT_BOX)
		IF HAS_MODEL_LOADED(HEI_PROP_HEIST_DEPOSIT_BOX)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_BOX)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_BOX)
			ENDIF
			
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_BOX)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					
					IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[2])
						IF FMMC_CREATE_NET_OBJ(niMinigameObjects[2],HEI_PROP_HEIST_DEPOSIT_BOX, vPos, bIsLocalPlayerHost)
							SET_ENTITY_COORDS_NO_OFFSET(NET_TO_OBJ(niMinigameObjects[2]), vPos)
							SET_ENTITY_ROTATION(NET_TO_OBJ(niMinigameObjects[2]), vRot)
							FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[2]), TRUE)
							SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[2]), FALSE)
							SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[2]), TRUE)
							SET_NETWORK_ID_CAN_MIGRATE(niMinigameObjects[2], FALSE)
							SET_MODEL_AS_NO_LONGER_NEEDED(HEI_PROP_HEIST_DEPOSIT_BOX)
							
							PRINTLN("[DRILLING] - [RCC MISSION] [CREATE_DRILL_BOX_OBJECT] - Object created at ", vPos, " ", vRot)
							
							IF LocalPlayerCurrentInterior != NULL
							AND iLocalPlayerCurrentRoomKey != 0
								PRINTLN("[DRILLING] - [RCC MISSION] [CREATE_DRILL_BOX_OBJECT] - Forcing room for object.")
								FORCE_ROOM_FOR_ENTITY(NET_TO_OBJ(niMinigameObjects[2]), LocalPlayerCurrentInterior, iLocalPlayerCurrentRoomKey)
							ENDIF
							
							CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_BOX)
							
							RETURN TRUE
						ENDIF
					ELSE
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC DELETE_DRILL_BOX_OBJECT()
	OBJECT_INDEX tempObj
	
	IF NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[2])
		tempObj = NET_TO_OBJ(niMinigameObjects[2])
		
		IF NETWORK_HAS_CONTROL_OF_NETWORK_ID(niMinigameObjects[2])
			PRINTLN("[DRILLING] - [RCC MISSION] DELETE_DRILL_BOX_OBJECT: deleted object.")
			DELETE_OBJECT(tempObj)
		ELSE
			PRINTLN("[DRILLING] - [RCC MISSION] DELETE_DRILL_BOX_OBJECT: set object as no longer needed.")
			CLEANUP_NET_ID(niMinigameObjects[2])
		ENDIF
		
		MC_RESERVE_NETWORK_MISSION_OBJECTS(-1)
	ENDIF
ENDPROC

///Creates a small hole object that's placed over the keyhole of the deposit box, so it looks like the drill has gone through it.
FUNC BOOL CREATE_DRILL_HOLE_OBJECT(VECTOR vPos, VECTOR vRot)
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[3])
		REQUEST_MODEL(HEI_PROP_HEI_DRILL_HOLE)
		IF HAS_MODEL_LOADED(HEI_PROP_HEI_DRILL_HOLE)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_HOLE)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_HOLE)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_HOLE)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[3])
						IF FMMC_CREATE_NET_OBJ(niMinigameObjects[3],HEI_PROP_HEI_DRILL_HOLE, vPos, bIsLocalPlayerHost)
							SET_ENTITY_COORDS_NO_OFFSET(NET_TO_OBJ(niMinigameObjects[3]), vPos)
							SET_ENTITY_ROTATION(NET_TO_OBJ(niMinigameObjects[3]), vRot)
							FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[3]), TRUE)
							SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[3]), FALSE)
							SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[3]), TRUE)
							SET_NETWORK_ID_CAN_MIGRATE(niMinigameObjects[3], FALSE)
							SET_MODEL_AS_NO_LONGER_NEEDED(HEI_PROP_HEI_DRILL_HOLE)
							
							PRINTLN("[DRILLING] - [RCC MISSION] [CREATE_DRILL_HOLE_OBJECT] - Object created at ", vPos, " ", vRot)
							IF LocalPlayerCurrentInterior != NULL
							AND iLocalPlayerCurrentRoomKey != 0
								PRINTLN("[DRILLING] - [RCC MISSION] [CREATE_DRILL_HOLE_OBJECT] - Forcing room for object.")
								FORCE_ROOM_FOR_ENTITY(NET_TO_OBJ(niMinigameObjects[3]), LocalPlayerCurrentInterior, iLocalPlayerCurrentRoomKey)
							ENDIF
							
							CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_HOLE)
							
							RETURN TRUE
						ENDIF
					ELSE
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL HAVE_DRILL_WALL_AND_DOOR_MODELS_LOADED(BOOL bMakeDoor, BOOL bMakeWall)
	BOOL bReturn = TRUE
	IF bMakeWall 
	AND NOT	HAS_MODEL_LOADED(HEI_PROP_HEIST_SAFEDEPOSIT)
		bReturn = FALSE
	ENDIF
	IF bMakeDoor
	AND NOT HAS_MODEL_LOADED(HEI_PROP_HEIST_SAFEDEPDOOR)
		bReturn = FALSE
	ENDIF
	RETURN bReturn
ENDFUNC

FUNC BOOL CREATE_DRILL_WALL_AND_DOOR_OBJECT(VECTOR vPos, VECTOR vRot, VECTOR vPosDoor, VECTOR vRotDoor, INT iMinigameObj)
	BOOL bMakeDoor, bMakeWall
	INT iNumObjects
	
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameWall)		
		REQUEST_MODEL(HEI_PROP_HEIST_SAFEDEPOSIT)
		bMakeWall = TRUE
		iNumObjects++
	ENDIF
	
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor)
		REQUEST_MODEL(HEI_PROP_HEIST_SAFEDEPDOOR)
		bMakeDoor = TRUE
		iNumObjects++
	ENDIF
	
	IF bMakeWall = FALSE
	AND bMakeDoor = FALSE
		RETURN TRUE
	ENDIF
	
	IF HAVE_DRILL_WALL_AND_DOOR_MODELS_LOADED(bMakeWall, bMakeDoor)
		IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_WALL_AND_DOOR )
			MC_RESERVE_NETWORK_MISSION_OBJECTS(iNumObjects)
			SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_WALL_AND_DOOR)
		ENDIF
		IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_WALL_AND_DOOR )
			IF CAN_REGISTER_MISSION_OBJECTS(iNumObjects)
				IF bMakeWall
					IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameWall)
						IF FMMC_CREATE_NET_OBJ(MC_serverBD_2.niDrillMinigameWall, HEI_PROP_HEIST_SAFEDEPOSIT, vPos, bIsLocalPlayerHost)
							SET_ENTITY_COORDS_NO_OFFSET(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), vPos)
							SET_ENTITY_ROTATION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), vRot)
							FREEZE_ENTITY_POSITION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), TRUE)
							SET_ENTITY_COLLISION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), TRUE)
							SET_ENTITY_INVINCIBLE(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), TRUE)
							SET_MODEL_AS_NO_LONGER_NEEDED(HEI_PROP_HEIST_SAFEDEPOSIT)
							
							PRINTLN("[DRILLING] [RCC MISSION] [CREATE_DRILL_WALL_OBJECT] - Object created at ", vPos, " ", vRot)
							
							//2036823 - the wall is not appearing in the interior, for now hard code it in. If we want the drilling minigame to work elsewhere this will need to be redone.
							//INTERIOR_INSTANCE_INDEX interiorCurrent = GET_INTERIOR_AT_COORDS_WITH_TYPE(<<-2953.6, 484.5, 16.0>>, "hei_generic_bank_dlc")
							//FORCE_ROOM_FOR_ENTITY(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), interiorCurrent, HASH("bankvault"))
							
							//New version: doesn't require the interior to be streamed beforehand.
							INTERIOR_INSTANCE_INDEX interiorCurrent = GET_INTERIOR_AT_COORDS_WITH_TYPEHASH(<<-2953.6, 484.5, 16.0>>, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iMinigameObj].iInterior)
							CDEBUG1LN(DEBUG_MISSION, "[DRILLING] [RCC MISSION] [CREATE_DRILL_WALL_OBJECT] Retaining wall in interior, instance index = ", NATIVE_TO_INT(interiorCurrent))
							RETAIN_ENTITY_IN_INTERIOR(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), interiorCurrent)
						ENDIF
					ENDIF
				ENDIF
				
				IF bMakeDoor
					IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor)
						IF FMMC_CREATE_NET_OBJ(MC_serverBD_2.niDrillMinigameDoor, HEI_PROP_HEIST_SAFEDEPDOOR, vPosDoor, bIsLocalPlayerHost)
							SET_ENTITY_COORDS_NO_OFFSET(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), vPosDoor)
							SET_ENTITY_ROTATION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), vRotDoor)
							FREEZE_ENTITY_POSITION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), TRUE)
							SET_ENTITY_COLLISION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), TRUE)
							SET_ENTITY_INVINCIBLE(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), TRUE)
							SET_MODEL_AS_NO_LONGER_NEEDED(HEI_PROP_HEIST_SAFEDEPDOOR)
							
							PRINTLN("[DRILLING] [RCC MISSION] [CREATE_DRILL_DOOR_OBJECT] - Object created at ", vPosDoor, " ", vRotDoor)
							
							INTERIOR_INSTANCE_INDEX interiorCurrent = GET_INTERIOR_AT_COORDS_WITH_TYPEHASH(<<-2953.6, 484.5, 16.0>>, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iMinigameObj].iInterior)
							CDEBUG1LN(DEBUG_MISSION, "[DRILLING] [RCC MISSION] [CREATE_DRILL_WALL_OBJECT] Retaining door in interior, instance index = ", NATIVE_TO_INT(interiorCurrent))
							RETAIN_ENTITY_IN_INTERIOR(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), interiorCurrent)
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	
	IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameWall)
	AND NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor)
		CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_DRILL_WALL_AND_DOOR)
		RETURN TRUE
	ENDIF

	RETURN FALSE
ENDFUNC

//Variables here moved to FM_Mission_Controller_USING header - search for vPlayAnimAdvancedPlayback

///Creates the wall that's used for the drilling minigame: the wall is created at an offset to the given minigame object.
///This has to be created in advance as the player can reach the drilling location before the rule has started.
FUNC BOOL CREATE_DRILL_MINIGAME_PROPS(INT iObj)
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameWall)
	OR NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor)
		IF NETWORK_DOES_NETWORK_ID_EXIST(GET_OBJECT_NET_ID(iObj))
			OBJECT_INDEX objMinigame = NET_TO_OBJ(GET_OBJECT_NET_ID(iObj))
		
			IF DOES_ENTITY_EXIST(objMinigame)
				VECTOR vDepositWallOffsetFromObj = <<0.33, -0.06, -0.01>>
				VECTOR vDepositDoorOffsetFromObj = <<-0.176, -0.245, -0.02>>
			
				//2036823 - The minigame object position seems to change when launching from the planning board. Currently the reason is unknown but reset it here and log that it changed.
				IF VDIST(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos, <<-2952.17, 484.632, 15.935>>) < 5.0
					VECTOR vObjPos = GET_ENTITY_COORDS(objMinigame)
					VECTOR vObjRot = GET_ENTITY_ROTATION(objMinigame)
					
					IF NOT ARE_VECTORS_ALMOST_EQUAL(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos, <<-2952.17, 484.632, 15.935>>, 0.01)
					OR NOT ARE_VECTORS_ALMOST_EQUAL(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot, <<0.0, 0.0, -92.458>>, 0.01)
						PRINTLN("[RCC MISSION] [DRILLING] Minigame object creator data has moved! ", g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos, " ", g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot)
						
						g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos = <<-2952.17, 484.632, 15.935>>
						g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot = <<0.0, 0.0, -92.458>>
						SET_ENTITY_COORDS(objMinigame, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos)
						SET_ENTITY_ROTATION(objMinigame, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot)
					ENDIF
					
					IF NOT ARE_VECTORS_ALMOST_EQUAL(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos, vObjPos, 0.01)
					OR NOT ARE_VECTORS_ALMOST_EQUAL(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot, vObjRot, 0.01)
						PRINTLN("[RCC MISSION] [DRILLING] Minigame object has moved from ", g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos, " ", 
								  g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot, " to ", vObjPos, " ", vObjRot)
						
						SET_ENTITY_COORDS(objMinigame, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos)
						SET_ENTITY_ROTATION(objMinigame, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot)
					ENDIF
				ENDIF
				
				CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [DRILLING] Creating drill wall props, minigame obj pos = ", g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos)
				
				CREATE_DRILL_WALL_AND_DOOR_OBJECT(GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(objMinigame, vDepositWallOffsetFromObj), GET_ENTITY_ROTATION(objMinigame), 
												  GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(objMinigame, vDepositDoorOffsetFromObj), GET_ENTITY_ROTATION(objMinigame), iobj)
			ENDIF
		ELSE
			PRINTLN("[RCC MISSION] [DRILLING] Minigame object does not exist.")
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

///PURPOSE: Handles updates to the position and shaking of the camera while drilling.
PROC UPDATE_DRILLING_CAMERA()
	CONST_FLOAT DRILL_CAM_ROT_SPEED 		45.0
	CONST_FLOAT DRILL_CAM_HEIGHT_SPEED 		1.0
	CONST_FLOAT DRILL_CAM_ROT_MIN			-30.0
	CONST_FLOAT DRILL_CAM_ROT_MAX			40.0
	CONST_FLOAT DRILL_CAM_HEIGHT_MIN		-0.1
	CONST_FLOAT DRILL_CAM_HEIGHT_MAX		0.6

	IF DOES_CAM_EXIST(sDrillData.cam)
		SET_USE_HI_DOF()
	
		//Apply shake based on drill power.
		sDrillData.fCurrentCamShake += ((0.1 + (sDrillData.fCurrentDrillPower * 0.9)) - sDrillData.fCurrentCamShake) * 0.15
		SET_CAM_SHAKE_AMPLITUDE(sDrillData.cam, sDrillData.fCurrentCamShake) 
		
		//Allow the player to rotate the camera around the player.
		VECTOR vPosDiff = sDrillData.vCamStartPos - sDrillData.vCamPointPos
		FLOAT fDesiredCamSpeedZ = -GET_CONTROL_NORMAL(FRONTEND_CONTROL, INPUT_SCRIPT_RIGHT_AXIS_X) * DRILL_CAM_ROT_SPEED
		
		sDrillData.fDesiredCamRotOffset = sDrillData.fDesiredCamRotOffset +@ fDesiredCamSpeedZ
		
		IF sDrillData.fDesiredCamRotOffset > DRILL_CAM_ROT_MAX
			sDrillData.fDesiredCamRotOffset = DRILL_CAM_ROT_MAX
		ELIF sDrillData.fDesiredCamRotOffset < DRILL_CAM_ROT_MIN
			sDrillData.fDesiredCamRotOffset = DRILL_CAM_ROT_MIN
		ENDIF
		
		sDrillData.fCamRotOffset = COSINE_INTERP_FLOAT(sDrillData.fCamRotOffset, sDrillData.fDesiredCamRotOffset, 0.5)
		
		ROTATE_VECTOR_FMMC(vPosDiff, <<0.0, 0.0, sDrillData.fCamRotOffset>>)
		
		//Allow the player to move the camera up/down.
		FLOAT fDesiredCamSpeedHeight = GET_CONTROL_NORMAL(FRONTEND_CONTROL, INPUT_SCRIPT_RIGHT_AXIS_Y) * DRILL_CAM_HEIGHT_SPEED
		
		IF IS_LOOK_INVERTED()
			fDesiredCamSpeedHeight = -fDesiredCamSpeedHeight
		ENDIF
		
		sDrillData.fDesiredCamHeightOffset = sDrillData.fDesiredCamHeightOffset +@ fDesiredCamSpeedHeight
		
		IF sDrillData.fDesiredCamHeightOffset > DRILL_CAM_HEIGHT_MAX
			sDrillData.fDesiredCamHeightOffset = DRILL_CAM_HEIGHT_MAX
		ELIF sDrillData.fDesiredCamHeightOffset < DRILL_CAM_HEIGHT_MIN
			sDrillData.fDesiredCamHeightOffset = DRILL_CAM_HEIGHT_MIN
		ENDIF
		
		sDrillData.fCamHeightOffset = COSINE_INTERP_FLOAT(sDrillData.fCamHeightOffset, sDrillData.fDesiredCamHeightOffset, 0.5)
		vPosDiff = vPosDiff + <<0.0, 0.0, sDrillData.fCamHeightOffset>>
		
		SET_CAM_COORD(sDrillData.cam, sDrillData.vCamPointPos + vPosDiff)
		
		//Set the minimap to replicate the cam rotation.
		VECTOR vCamRot = GET_CAM_ROT(sDrillData.cam)
		
		IF vCamRot.z < 0.0
			vCamRot.z += 360.0
		ENDIF
		
		LOCK_MINIMAP_ANGLE(ROUND(vCamRot.z))

		//Debug widget for controlling DOF on the cam.
		#IF IS_DEBUG_BUILD
			IF fDebugDrillCamNearDofStart > 0.0
			AND fDebugDrillCamNearDofEnd > 0.0
			AND fDebugDrillCamFarDofStart > 0.0
			AND fDebugDrillCamFarDofEnd > 0.0
				SET_USE_HI_DOF()
				
				SET_CAM_DOF_PLANES(sDrillData.cam, fDebugDrillCamNearDofStart, fDebugDrillCamNearDofEnd, fDebugDrillCamFarDofStart, fDebugDrillCamFarDofEnd)
			ENDIF
		#ENDIF
	ENDIF
ENDPROC

PROC UPDATE_DRILL_BIT_ANIM(FLOAT fCurrentSpeed)
	IF NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[0])
		IF NOT IS_ENTITY_PLAYING_ANIM(NET_TO_OBJ(niMinigameObjects[0]), "anim@heists@fleeca_bank@drilling", "drill_straight_idle_drill_bit")
			PLAY_ENTITY_ANIM(NET_TO_OBJ(niMinigameObjects[0]), "drill_straight_idle_drill_bit", "anim@heists@fleeca_bank@drilling",
							 INSTANT_BLEND_IN, TRUE, FALSE, DEFAULT, DEFAULT)	
		ELSE
			SET_ENTITY_ANIM_SPEED(NET_TO_OBJ(niMinigameObjects[0]), "anim@heists@fleeca_bank@drilling", "drill_straight_idle_drill_bit", fCurrentSpeed)
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_DRILL_MINI_GAME(OBJECT_INDEX tempObj,INT iobj)
	#IF IS_DEBUG_BUILD
		INT iPrevHackProgress = iHackProgress
	#ENDIF
	
	VECTOR vDrillPTFXOffsetFromObj = <<0.074, -0.235, -0.02>>
	VECTOR vDrillPTFXRotation = <<90.0, 0.0, 0.0>>
	VECTOR vDrillHoleOffsetFromDoor = <<0.249, 0.0117, 0.0025>>

	IF MC_playerBD[iPartToUse].iObjNear = -1
		IF GET_DISTANCE_BETWEEN_ENTITIES(LocalPlayerPed,tempObj) <= 3.0
			SET_OBJ_NEAR(iObj)
		ENDIF
	ENDIF		
	
	/*IF MC_playerBD[iPartToUse].iObjHacked = -1
	AND iHackProgress < DRILL_STATE_WAITING_FOR_OUTRO
		CREATE_DRILL_MINIGAME_PROPS(iobj)
	ENDIF*/
	
	//Have the driller take control of the objects that were created at the start of the mission.
	IF NETWORK_DOES_NETWORK_ID_EXIST(GET_OBJECT_NET_ID(iObj))
		IF NOT NETWORK_HAS_CONTROL_OF_NETWORK_ID(GET_OBJECT_NET_ID(iObj))
			NETWORK_REQUEST_CONTROL_OF_NETWORK_ID(GET_OBJECT_NET_ID(iObj))
			CDEBUG1LN(DEBUG_MISSION, "[DRILLING] Driller is requesting control of creator object.")
		ENDIF
	ENDIF
	
	IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameWall)
		IF NOT NETWORK_HAS_CONTROL_OF_NETWORK_ID(MC_serverBD_2.niDrillMinigameWall)
			NETWORK_REQUEST_CONTROL_OF_NETWORK_ID(MC_serverBD_2.niDrillMinigameWall)
			CDEBUG1LN(DEBUG_MISSION, "[DRILLING] Driller is requesting control of deposit box wall.")
		ENDIF
	ENDIF
	
	IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor)
		IF NOT NETWORK_HAS_CONTROL_OF_NETWORK_ID(MC_serverBD_2.niDrillMinigameDoor)
			NETWORK_REQUEST_CONTROL_OF_NETWORK_ID(MC_serverBD_2.niDrillMinigameDoor)
			CDEBUG1LN(DEBUG_MISSION, "[DRILLING] Driller is requesting control of deposit box door.")
		ENDIF
	ENDIF

	IF MC_playerBD[iPartToUse].iObjHacked = -1
		//2094394 - The drill wall is created at the start of the mission and seems to move slightly at some point before the 
		//minigame starts. If this happens we need to put it back in the correct spot.
		IF DOES_ENTITY_EXIST(tempObj) 
		AND iHackProgress < DRILL_STATE_DRILLING
			//First check that the minigame object matches the original creator position.
			IF (DOES_ENTITY_EXIST(tempObj) AND NETWORK_HAS_CONTROL_OF_NETWORK_ID(GET_OBJECT_NET_ID(iObj)))
				VECTOR vObjPos = GET_ENTITY_COORDS(tempObj)
				VECTOR vObjRot = GET_ENTITY_ROTATION(tempObj)
				
				IF NOT ARE_VECTORS_ALMOST_EQUAL(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos, vObjPos, 0.01)
				OR NOT ARE_VECTORS_ALMOST_EQUAL(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot, vObjRot, 0.01)
					PRINTLN("[DRILLING] Creator object needs to be moved!")
					PRINTLN("[DRILLING] Creator position/rotation = ", g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos, " ", g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot)
					PRINTLN("[DRILLING] Current position/rotation = ", vObjPos, " ", vObjRot)
					
					SET_ENTITY_COORDS(tempObj, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos)
					SET_ENTITY_ROTATION(tempObj, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot)
				ENDIF
			ENDIF
			
			//Next check if the wall is in the correct place relative to the minigame object.
			IF (NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameWall) AND NETWORK_HAS_CONTROL_OF_NETWORK_ID(MC_serverBD_2.niDrillMinigameWall))
				VECTOR vDepositWallOffsetFromObj = <<0.33, -0.06, -0.01>>
				VECTOR vWallPos = GET_ENTITY_COORDS(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall))
				VECTOR vWallRot = GET_ENTITY_ROTATION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall))
				VECTOR vDesiredWallPos = GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot.z, vDepositWallOffsetFromObj)
				
				IF ABSF(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot.z - vWallRot.z) > 0.1
				OR NOT ARE_VECTORS_ALMOST_EQUAL(vDesiredWallPos, vWallPos, 0.005) //2239244 - The wall position needs to be accurate to less than a centimetre, otherwise it may leave the interior.
					PRINTLN("[DRILLING] Wall object needs to be moved!")
					PRINTLN("[DRILLING] Desired position/rotation = ", vDesiredWallPos, " ", g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot)
					PRINTLN("[DRILLING] Current position/rotation = ", vWallPos, " ", vWallRot)
					
					SET_ENTITY_COORDS_NO_OFFSET(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), vDesiredWallPos)
					SET_ENTITY_ROTATION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot)
					SET_NETWORK_ID_CAN_MIGRATE(MC_serverBD_2.niDrillMinigameWall, FALSE) //Once driller has control we want them to keep it.
					
					//2237023 - Add the object back into the interior in case it was removed when it moved out of position.
					INTERIOR_INSTANCE_INDEX interiorCurrent = GET_INTERIOR_AT_COORDS_WITH_TYPEHASH(<<-2953.6, 484.5, 16.0>>, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iInterior)
					CDEBUG1LN(DEBUG_MISSION, "[DRILLING] Retaining wall in interior, instance index = ", NATIVE_TO_INT(interiorCurrent))
					RETAIN_ENTITY_IN_INTERIOR(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), interiorCurrent)
				ENDIF
			ENDIF
			
			//Finally check that the door is in the correct place relative to the minigame object.
			IF (NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor) AND NETWORK_HAS_CONTROL_OF_NETWORK_ID(MC_serverBD_2.niDrillMinigameDoor))
				VECTOR vDepositDoorOffsetFromObj = <<-0.176, -0.245, -0.02>>
				VECTOR vDoorPos = GET_ENTITY_COORDS(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor))
				VECTOR vDoorRot = GET_ENTITY_ROTATION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor))
				VECTOR vDesiredDoorPos = GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot.z, vDepositDoorOffsetFromObj)
				
				IF ABSF(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot.z - vDoorRot.z) > 0.1
				OR NOT ARE_VECTORS_ALMOST_EQUAL(vDesiredDoorPos, vDoorPos, 0.005)
					PRINTLN("[DRILLING] Door object needs to be moved!")
					PRINTLN("[DRILLING] Desired position/rotation = ", vDesiredDoorPos, " ", g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot)
					PRINTLN("[DRILLING] Current position/rotation = ", vDoorPos, " ", vDoorRot)
					
					SET_ENTITY_COORDS_NO_OFFSET(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), vDesiredDoorPos)
					SET_ENTITY_ROTATION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot)
					SET_NETWORK_ID_CAN_MIGRATE(MC_serverBD_2.niDrillMinigameDoor, FALSE)
					
					//2237023 - Add the object back into the interior in case it was removed when it moved out of position.
					INTERIOR_INSTANCE_INDEX interiorCurrent = GET_INTERIOR_AT_COORDS_WITH_TYPEHASH(<<-2953.6, 484.5, 16.0>>, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iInterior)
					CDEBUG1LN(DEBUG_MISSION, "[DRILLING] Retaining door in interior, instance index = ", NATIVE_TO_INT(interiorCurrent))
					RETAIN_ENTITY_IN_INTERIOR(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), interiorCurrent)
				ENDIF
			ENDIF
		ENDIF
	
		IF MC_serverBD.iObjHackPart[iobj] = -1
			IF MC_playerBD[iPartToUse].iObjHacking = -1
				//Check if the player has triggered the minigame: do distance and button press check.
				IF bPlayerToUseOK
				AND NOT g_bMissionEnding
					REQUEST_DRILL_MINIGAME_ASSETS(sDrillData)
					
					//2152186 - Broadcast to spectators/remote players that the player is now on the drilling minigame and the assets need to be requested.
					IF NOT IS_BIT_SET(sDrillData.iBitset, DRILL_BITSET_HAS_BROADCAST_ASSET_REQUEST)
						BROADCAST_SCRIPT_EVENT_FMMC_DRILL_ASSET(ciEVENT_DRILL_ASSET_REQUEST)
						SET_BIT(sDrillData.iBitset, DRILL_BITSET_HAS_BROADCAST_ASSET_REQUEST)
					ENDIF
				
					IF GET_DISTANCE_BETWEEN_ENTITIES(LocalPlayerPed,tempObj) < 4.0
						VECTOR vDrillAAOffset = <<0,-1.8,0>>
						VECTOR vDrillGotoOffset = <<0,-0.75,0>>
						VECTOR vAACoordOb 
						VECTOR vAACoordPro
						vAACoordOb = GET_ENTITY_COORDS(tempObj)
						vAACoordOb.z = vAACoordOb.z + 2.0
						
						vAACoordPro = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vDrillAAOffset)
						vAACoordPro.z = vAACoordPro.z - 1.5

						vGoToPoint = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vDrillGotoOffset)
						
						DRAW_DEBUG_CROSS(vGoToPoint,0.5,0,0,255,255)
						
						IF IS_ENTITY_IN_ANGLED_AREA( LocalPlayerPed, vAACoordOb, vAACoordPro, 5.000000)
							IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
								IF NOT IS_PHONE_ONSCREEN()
									IF NOT IS_CUTSCENE_PLAYING()
									AND NOT IS_BIT_SET(MC_playerBD[iLocalPart].iClientBitset2, PBBOOL2_PLAYING_MOCAP_CUTSCENE)
									AND NOT g_bCelebrationScreenIsActive
									AND IS_GAMEPLAY_CAM_RENDERING()
									AND GET_SKYFREEZE_STAGE() != SKYFREEZE_FROZEN
										DISPLAY_MINIGAME_PROMPT("MC_DRILL_1", iObj, TRUE)
										
										IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL,INPUT_CONTEXT)
											SET_OBJECT_HACKING(iObj)
											CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
											CLEAR_BIT(sDrillData.iBitset, DRILL_BITSET_HAS_BROADCAST_ASSET_REQUEST)
											NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE | NSPC_PREVENT_EVERYBODY_BACKOFF | NSPC_LEAVE_CAMERA_CONTROL_ON)
											
											RESET_NET_TIMER(tdHackTimer)
											iHackLimitTimer = 0
											
											IF NOT HAS_MINIGAME_TIMER_BEEN_INITIALISED(1)
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DRILLING) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 1")
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DRILLING) - START MINIGAME TIMER - SLOT 1")							
												INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(1)
												START_MINIGAME_TIMER_FOR_TELEMETRY(1)
											ELSE
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DRILLING) VALUES NOT INITIALISED - TIMER ALREADY STARTED")
											ENDIF
											
											iHackProgress = DRILL_STATE_INITIALISE
											PRINTLN("[RCC MISSION] [DRILLING] local player has started drilling, part: ",iPartToUse)
										ENDIF
									ELSE
										IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("MC_DRILL_1")
											CLEAR_HELP()
										ENDIF
									ENDIF
								ELSE
									IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("MC_DRILL_1")
										CLEAR_HELP()
									ENDIF
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			ELSE
				//If we've failed but haven't triggered the minigame yet then quit.
				IF IS_BIT_SET(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
					TASK_CLEAR_LOOK_AT(LocalPlayerPed)
					CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
					CLEAR_OBJECT_HACKING()
					
					FORCE_QUIT_FAIL_DRILL_MINIGAME_KEEP_DATA(sDrillData)
					CLEAR_PED_TASKS(LocalPlayerPed)
					NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
					SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed, TRUE)
					ENABLE_INTERACTION_MENU()
					Unpause_Objective_Text()
					PRINTLN("[RCC MISSION] [DRILLING] local player has failed drilling, part: ",iPartToUse)
					iHackProgress++
					iHackLimitTimer = 0
					iHackProgress = DRILL_STATE_INITIALISE
				ENDIF
			ENDIF
		ELSE
			IF MC_playerBD[iPartToUse].iObjHacking != -1
				IF MC_serverBD.iObjHackPart[iobj] = iPartToUse
					//2159869 - If the mission fails while this player is drilling then force a cleanup.
					IF (NOT bPlayerToUseOK) OR g_bMissionEnding
						IF iHackProgress != DRILL_STATE_CLEANUP
						AND iHackProgress != DRILL_STATE_DO_BAG_SWAP
						AND iHackProgress != DRILL_STATE_FAILSAFE
							//2216351 - Make sure all cleanup is done in a single frame if a fail triggers, as the drill logic
							//may not be run again due to the broadcast flags getting wiped on fail.
							
							//NOTE: there's a bag pop due to it streaming in a few frames after the fail, 
							//as long as the bag is given back on a retry we can avoid giving it here and stop the pop.
							//APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
						
							IF bLocalPlayerPedOk
								CLEAR_PED_TASKS_IMMEDIATELY(LocalPlayerPed)
								FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
							ENDIF
						
							PRINTLN("[RCC MISSION] [DRILLING] Mission failed, forcing cleanup.")
							iHackProgress = DRILL_STATE_CLEANUP
						ENDIF
					ENDIF
				
					IF iHackProgress > DRILL_STATE_INITIALISE
						DRAW_DEBUG_CROSS(vGoToPoint,0.5,0,0,255,255)
						
						#IF IS_DEBUG_BUILD
							IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_J)
								PRINTLN("[RCC MISSION] [DRILLING] Player J-skipped drilling minigame.")
							
								APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
								SET_BIT(sDrillData.iBitset, DRILL_BITSET_IS_MINIGAME_COMPLETE)
								iHackProgress = DRILL_STATE_DO_BAG_SWAP
							ENDIF
						#ENDIF
					ENDIF

					//Block the player from spinning the camera while in the drilling minigame.
					IF iHackProgress >= DRILL_STATE_STARTING_INTRO
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_LOOK_LR)
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_LOOK_UD)
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_LOOK_BEHIND)
						DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_DETONATE)
						
						//2074382 - Expand the player's capsule to stop other players walking into the drill.
						IF IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
							//SET_PED_DESIRED_HEADING(LocalPlayerPed, GET_ENTITY_HEADING(LocalPlayerPed))
							SET_PED_CAPSULE(LocalPlayerPed, 0.54)
						ENDIF
					ENDIF
					
					DISABLE_CELLPHONE_THIS_FRAME_ONLY()

					SWITCH iHackProgress
						CASE DRILL_STATE_INITIALISE //Begin requesting assets, lock the player into the game and fetch the coord the player needs to go to.
							IF DOES_ENTITY_EXIST(tempObj)
								NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE | NSPC_PREVENT_EVERYBODY_BACKOFF | NSPC_LEAVE_CAMERA_CONTROL_ON)
								REINIT_NET_TIMER(tdHackTimer)
								REQUEST_DRILL_MINIGAME_ASSETS(sDrillData)
								INITIALISE_MINIGAME_VALUES(sDrillData)
								START_AUDIO_SCENE("DLC_HEIST_MINIGAME_FLEECA_DRILLING_SCENE")
								iHackProgress = DRILL_STATE_WAITING_FOR_ASSETS
								
								IF NOT HAS_NET_TIMER_STARTED(stMGTimer0)
									REINIT_NET_TIMER(stMGTimer0)
								ENDIF

								IF sDrillData.iDrillSoundID = -1
									sDrillData.iDrillSoundID = GET_SOUND_ID()
								ENDIF
								
								//Output the wall and door positions in case something has gone wrong.
								#IF IS_DEBUG_BUILD
									VECTOR vDebugWallPos, vDebugDoorPos
								
									IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameWall)
										vDebugWallPos = GET_ENTITY_COORDS(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall))
									ENDIF
									
									IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor)
										vDebugDoorPos = GET_ENTITY_COORDS(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor))
									ENDIF
									
									PRINTLN("[DRILLING] Minigame has started, wall pos = ", vDebugWallPos, ", door pos =  ", vDebugDoorPos)
								#ENDIF
							ENDIF
						BREAK
						
						CASE DRILL_STATE_WAITING_FOR_ASSETS //Wait for the assets to load, once ready then task the player into the right spot.
							FLOAT fGroundZTemp
						
							REQUEST_DRILL_MINIGAME_ASSETS(sDrillData)
						
							IF HAVE_DRILL_ASSETS_LOADED(sDrillData)									
								//Task the player to walk to where they will be when the anim triggers.
								IF bLocalPlayerPedOk
								AND NOT IS_PED_PERFORMING_MELEE_ACTION(LocalPlayerPed)
								AND NOT IS_PED_RAGDOLL(LocalPlayerPed)
								AND NOT IS_PED_RUNNING(LocalPlayerPed)
								AND NOT IS_PED_JUMPING(LocalPlayerPed)
									vPlayAnimAdvancedPlayback = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vSceneNodeOffsetFromObj)
									fObjRot = GET_ENTITY_HEADING(tempObj)
									vGoToPoint = GET_ANIM_INITIAL_OFFSET_POSITION("anim@heists@fleeca_bank@drilling", "intro", vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>)
									GET_GROUND_Z_FOR_3D_COORD(vGoToPoint + <<0.0, 0.0, 0.5>>, fGroundZTemp)
									vGoToPoint.z = fGroundZTemp
								
									NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE | NSPC_PREVENT_EVERYBODY_BACKOFF | NSPC_LEAVE_CAMERA_CONTROL_ON)
									CLEAR_PED_TASKS(LocalPlayerPed)
									GET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
									
									IF VDIST(GET_ENTITY_COORDS(LocalPlayerPed), vGoToPoint + <<0.0, 0.0, 1.0>>) >= 0.9
									
										SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
									
										SEQUENCE_INDEX seq				
										OPEN_SEQUENCE_TASK(seq)
											PRINTLN("[AW_MISSION] - [RCC MISSION] Distance between player and goto", GET_DISTANCE_BETWEEN_COORDS(GET_ENTITY_COORDS(LocalPlayerPed), vGoToPoint, FALSE))
											TASK_FOLLOW_NAV_MESH_TO_COORD(NULL, vGoToPoint, PEDMOVE_WALK, DEFAULT_TIME_BEFORE_WARP, 0.1, ENAV_STOP_EXACTLY, fObjRot)
											PRINTLN("[AW_MISSION] - [RCC MISSION] Too far away using goto ")
										CLOSE_SEQUENCE_TASK(seq)
										TASK_PERFORM_SEQUENCE(LocalPlayerPed, seq)
										CLEAR_SEQUENCE_TASK(seq)
										
										CLEAR_BIT(sDrillData.iBitset, DRILL_BITSET_SKIP_WALK_TO_POSITION)
									ELSE
										SET_BIT(sDrillData.iBitset, DRILL_BITSET_SKIP_WALK_TO_POSITION)
									ENDIF
								
									PRINTLN("[DRILLING] - [RCC MISSION] vGoTo: ", vGoToPoint)
									PRINTLN("[DRILLING] - [RCC MISSION] Heading: ", fObjRot)
	
									REINIT_NET_TIMER(tdHackTimer)
									iSafetyTimer = GET_GAME_TIMER()
									iHackProgress = DRILL_STATE_STARTING_INTRO
								ENDIF
							ELSE
								PRINTLN("[RCC MISSION] [DRILLING] WAITING FOR HAVE_DRILL_ASSETS_LOADED")
							ENDIF
						BREAK
						
						CASE DRILL_STATE_STARTING_INTRO //Begin the drilling intro.
							CREATE_DRILL_BAG_OBJECT(TRUE)
							CREATE_DRILL_OBJECT(TRUE)
						
							VECTOR vInitialRot
							FLOAT fDistFromAnimStart, fHeadingDiffFromAnimStart
							vInitialRot = GET_ANIM_INITIAL_OFFSET_ROTATION("anim@heists@fleeca_bank@drilling", "intro", vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>)
							fDistFromAnimStart = VDIST(GET_ENTITY_COORDS(LocalPlayerPed, FALSE), vGoToPoint + <<0.0, 0.0, 1.0>>)
							fHeadingDiffFromAnimStart = ABSF(GET_ENTITY_HEADING(LocalPlayerPed) - vInitialRot.z)
							
							IF fHeadingDiffFromAnimStart > 180.0
								fHeadingDiffFromAnimStart -= 360.0
							ENDIF
						
							//sDrillData.iDebugNumPrintsThisFrame = 0
							//DRAW_FLOAT_TO_DRILL_DEBUG(sDrillData, fDistFromAnimStart, "fDistFromAnimStart")
							//DRAW_FLOAT_TO_DRILL_DEBUG(sDrillData, fHeadingDiffFromAnimStart, "fHeadingDiffFromAnimStart")
						
							IF GET_SCRIPT_TASK_STATUS(LocalPlayerPed,SCRIPT_TASK_PERFORM_SEQUENCE) <> PERFORMING_TASK
							OR IS_BIT_SET(sDrillData.iBitset, DRILL_BITSET_SKIP_WALK_TO_POSITION) //2092239 - Just start the anims if the player is near the box.
							OR (fDistFromAnimStart < 0.2 AND ABSF(fHeadingDiffFromAnimStart) < 10.0)
							OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,6000)
								IF CREATE_DRILL_OBJECT(TRUE)
								AND CREATE_DRILL_BAG_OBJECT(TRUE)		
									TASK_MOVE_NETWORK_ADVANCED_BY_NAME(LocalPlayerPed, "minigame_drilling", vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>, DEFAULT,
																	   0.5, DEFAULT, "anim@heists@fleeca_bank@drilling", MOVE_USE_KINEMATIC_PHYSICS)
									//This makes sure the move network phase is in sync with the bag: bForceZeroTimestep needs to be TRUE otherwise the move network ends up ahead.
									FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed, DEFAULT, TRUE) 
									//2119705 - Freezing the player stops issues with physics affecting the move network and causing the player to not line up with the door.
									FREEZE_ENTITY_POSITION(LocalPlayerPed, TRUE)
									
									FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
									sDrillData.iSyncScene = NETWORK_CREATE_SYNCHRONISED_SCENE(vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>, DEFAULT, TRUE)
									IF SHOULD_USE_ARMOUR_BAG_ANIMS()
										NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[1]), sDrillData.iSyncScene,
																	  			"anim@heists@fleeca_bank@drilling", "bag_intro", INSTANT_BLEND_IN, WALK_BLEND_OUT)
									ELSE
										NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[1]), sDrillData.iSyncScene,
																	  			"anim@heists@fleeca_bank@drilling", "bag_intro_no_armour", INSTANT_BLEND_IN, WALK_BLEND_OUT)	
									ENDIF										
									NETWORK_ADD_SYNCHRONISED_SCENE_CAMERA(sDrillData.iSyncScene, "anim@heists@fleeca_bank@drilling", "intro_cam")
									NETWORK_FORCE_LOCAL_USE_OF_SYNCED_SCENE_CAMERA(sDrillData.iSyncScene)
									NETWORK_START_SYNCHRONISED_SCENE(sDrillData.iSyncScene)
									
									SET_PED_PROOFS_FOR_MINIGAME(LocalPlayerPed)
									Pause_Objective_Text()
									
									iSafetyTimer = GET_GAME_TIMER()
									DISABLE_INTERACTION_MENU() 
									iHackProgress = DRILL_STATE_REMOVE_BAG
								ENDIF
							ENDIF
						BREAK
						
						CASE DRILL_STATE_REMOVE_BAG //The bag component needs to be removed before we make the bag object visible, otherwise we get two bags in a frame.
							IF NOT (IS_SCRIPTED_CONVERSATION_ONGOING() AND IS_SUBTITLE_PREFERENCE_SWITCHED_ON() AND IS_MESSAGE_BEING_DISPLAYED())
								HIDE_HUD_COMPONENT_THIS_FRAME(NEW_HUD_SUBTITLE_TEXT)
							ENDIF
							HIDE_HUD_AND_RADAR_THIS_FRAME()
							THEFEED_HIDE_THIS_FRAME() 
						
							IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene))
							OR (NOT IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene)) AND CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 500))
								//2080153 - Clear area of bombs when starting the minigame.
								CLEAR_AREA_OF_PROJECTILES(GET_ENTITY_COORDS(LocalPlayerPed), 3.0, TRUE)
								
								//Hide player's weapon.
								//If we skipped the walk then we need to remove the weapon when the scene starts to prevent pops (normally it's removed during the walk).
								IF IS_BIT_SET(sDrillData.iBitset, DRILL_BITSET_SKIP_WALK_TO_POSITION)
									SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
								ENDIF
								SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed, FALSE, FALSE)
							
								//2239244 - Failsafe in case the wall object isn't in the interior: force it again just as the minigame starts.
								INTERIOR_INSTANCE_INDEX interiorObject
								INT iObjectRoom
								
								IF LocalPlayerCurrentInterior != NULL
								AND iLocalPlayerCurrentRoomKey != 0
									IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameWall)
										interiorObject = GET_INTERIOR_FROM_ENTITY(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall))
										iObjectRoom = GET_ROOM_KEY_FROM_ENTITY(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall))
									ENDIF
								
									IF LocalPlayerCurrentInterior != interiorObject
									OR iLocalPlayerCurrentRoomKey != iObjectRoom
										CDEBUG1LN(DEBUG_MISSION, "[DRILLING] Wall object is not in interior, forcing room.")
										CDEBUG1LN(DEBUG_MISSION, "[DRILLING] interiorPlayer = ", NATIVE_TO_INT(LocalPlayerCurrentInterior))
										CDEBUG1LN(DEBUG_MISSION, "[DRILLING] interiorObject = ", NATIVE_TO_INT(interiorObject))
										CDEBUG1LN(DEBUG_MISSION, "[DRILLING] iPlayerRoom = ", iLocalPlayerCurrentRoomKey)
										CDEBUG1LN(DEBUG_MISSION, "[DRILLING] iObjectRoom = ", iObjectRoom)
										
										FORCE_ROOM_FOR_ENTITY(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall), LocalPlayerCurrentInterior, iLocalPlayerCurrentRoomKey)
									ENDIF
								ENDIF
							
								REMOVE_PLAYER_BAG()
								iHackProgress = DRILL_STATE_WAITING_FOR_INTRO
							ENDIF
						BREAK
						
						CASE DRILL_STATE_WAITING_FOR_INTRO //Wait for the intro anim to end, then start drilling.
							HIDE_HUD_AND_RADAR_THIS_FRAME()
							THEFEED_HIDE_THIS_FRAME() 

							//Now is a good time to create the drill hole object: hide it under the ground for later.
							CREATE_DRILL_HOLE_OBJECT(GET_ENTITY_COORDS(LocalPlayerPed) + <<0.0, 0.0, -5.0>>, <<0.0, 0.0, 0.0>>)

							//Handle making the drill visible: needs to be synced with the player pulling the drill out the bag.
							IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene))
								//Do the bag swap once the scene is playing and the component bag is gone.
								IF NOT IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(niMinigameObjects[1]))
								AND HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed) 
									SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
								ENDIF
								
								IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene)) >= 0.36
									SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[0]), TRUE)
								ENDIF
							ENDIF
						
							IF (IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed) AND GET_TASK_MOVE_NETWORK_EVENT(LocalPlayerPed, "IntroFinished"))
							OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 12000)
								IF IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
								AND IS_TASK_MOVE_NETWORK_READY_FOR_TRANSITION(LocalPlayerPed) 
									IF REQUEST_TASK_MOVE_NETWORK_STATE_TRANSITION(LocalPlayerPed, "Cutting")
										//Set the props to be visible again just in case something happened with the anim.
										IF NOT IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(niMinigameObjects[1]))
											REMOVE_PLAYER_BAG()
											SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
										ENDIF
										
										SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[0]), TRUE) 
										
										NETWORK_STOP_SYNCHRONISED_SCENE(sDrillData.iSyncScene)											
										sDrillData.iSyncScene = -1
										
										//The anim offset won't work with the bag attached, instead we need to calculate the anim offset and attach it at that offset manually.
										//Anim offsets from Malcolm: position = x -0.071451 y 0.197707 z -0.052787 		rotation = x 12.861300 y 14.866415 z -8.128334 
										/*VECTOR vPlayerRootPos, vPlayerRootRot, vBagPos, vBagRot, vBagPosOffset, vBagRotOffset
										vPlayerRootPos = GET_ENTITY_COORDS(LocalPlayerPed)
										vPlayerRootRot = GET_ENTITY_ROTATION(LocalPlayerPed)
										vBagPos = GET_ANIM_INITIAL_OFFSET_POSITION("anim@heists@fleeca_bank@drilling", "bag_drill_loop", vPlayerRootPos, vPlayerRootRot)
										vBagRot = GET_ANIM_INITIAL_OFFSET_ROTATION("anim@heists@fleeca_bank@drilling", "bag_drill_loop", vPlayerRootPos, vPlayerRootRot)
										vBagPosOffset = GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS(LocalPlayerPed, vBagPos)
										vBagRotOffset = vBagRot - vPlayerRootRot
										
										PRINTLN("[AW_MISSION] - [RCC MISSION] Attaching drill bag, vPlayerRootPos = ", vPlayerRootPos)
										PRINTLN("[AW_MISSION] - [RCC MISSION] Attaching drill bag, vPlayerRootRot = ", vPlayerRootRot)
										PRINTLN("[AW_MISSION] - [RCC MISSION] Attaching drill bag, vBagPos = ", vBagPos)
										PRINTLN("[AW_MISSION] - [RCC MISSION] Attaching drill bag, vBagRot = ", vBagRot)
										PRINTLN("[AW_MISSION] - [RCC MISSION] Attaching drill bag, vBagPosOffset = ", vBagPosOffset)
										PRINTLN("[AW_MISSION] - [RCC MISSION] Attaching drill bag, vBagRotOffset = ", vBagRotOffset)*/
										
										ATTACH_ENTITY_TO_ENTITY(NET_TO_OBJ(niMinigameObjects[1]), LocalPlayerPed, GET_PED_BONE_INDEX(LocalPlayerPed, BONETAG_PH_L_HAND), 
																<<0.0, 0.0, 0.0>>, <<0.0, 0.0, 0.0>>, 
																DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE)
										IF SHOULD_USE_ARMOUR_BAG_ANIMS()
											PLAY_ENTITY_ANIM(NET_TO_OBJ(niMinigameObjects[1]), "bag_drill_straight_idle", "anim@heists@fleeca_bank@drilling",
															 INSTANT_BLEND_IN, TRUE, FALSE, DEFAULT, DEFAULT)
										ELSE
											PLAY_ENTITY_ANIM(NET_TO_OBJ(niMinigameObjects[1]), "bag_straight_idle_no_armour", "anim@heists@fleeca_bank@drilling",
															 INSTANT_BLEND_IN, TRUE, FALSE, DEFAULT, DEFAULT)
										ENDIF
										FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(NET_TO_OBJ(niMinigameObjects[1]))									

										sDrillData.cam = CREATE_CAMERA(CAMTYPE_SCRIPTED, TRUE)
										sDrillData.fCamRotOffset = 0.0
										sDrillData.fDesiredCamRotOffset = 0.0
										sDrillData.fCamHeightOffset = 0.0
										sDrillData.fDesiredCamHeightOffset = 0.0
										//Old position: changed for 2133226
										//sDrillData.vCamStartPos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(LocalPlayerPed, <<0.4396, -0.5454, 0.6720>>)
										//sDrillData.vCamPointPos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(LocalPlayerPed, <<0.2494, 0.2582, 0.3885>>)
										sDrillData.vCamStartPos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(LocalPlayerPed, <<0.9193, -0.5807, 0.0869>>)
										sDrillData.vCamPointPos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(LocalPlayerPed, <<0.1376, 0.4819, 0.4162>>)
										sDrillData.fCurrentCamShake = 0.1
										SET_CAM_COORD(sDrillData.cam, sDrillData.vCamStartPos)
										POINT_CAM_AT_COORD(sDrillData.cam, sDrillData.vCamPointPos)
										SET_CAM_FOV(sDrillData.cam, 39.9877)
										SHAKE_CAM(sDrillData.cam, "HAND_SHAKE", sDrillData.fCurrentCamShake)
										SET_USE_HI_DOF()
										SET_CAM_DOF_PLANES(sDrillData.cam, 0.0, 0.0, 1.645, 2.070)
										RENDER_SCRIPT_CAMS(TRUE, FALSE)											
										Unpause_Objective_Text()
								
										//Call the update procedure a frame early to allow the HUD to draw in time with the camera cut.
										RUN_DRILL_MINIGAME(sDrillData)
										DISPLAY_MINIGAME_PROMPT("MC_DRILL_3", iObj, TRUE)
										iHackProgress = DRILL_STATE_DRILLING
									ENDIF
								ENDIF
							ENDIF
							
							//If we haven't switched to the gameplay camera yet then hide the objective text.
							IF iHackProgress != DRILL_STATE_DRILLING
							AND NOT (IS_SCRIPTED_CONVERSATION_ONGOING() AND IS_SUBTITLE_PREFERENCE_SWITCHED_ON() AND IS_MESSAGE_BEING_DISPLAYED())
								HIDE_HUD_COMPONENT_THIS_FRAME(NEW_HUD_SUBTITLE_TEXT)
							ENDIF
							
							//If the player loses their move network task then reset.
							IF NOT IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
							AND CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 500)
								DELETE_DRILL_OBJECT()
								iSafetyTimer = GET_GAME_TIMER()
								iHackProgress = DRILL_STATE_FAILSAFE
							ENDIF
						BREAK
						
						CASE DRILL_STATE_DRILLING //Run the actual minigame.
							RUN_DRILL_MINIGAME(sDrillData)
							UPDATE_DRILLING_CAMERA()
							
							sDrillData.fDrillBitAnimSpeed = sDrillData.fDrillBitAnimSpeed + ((sDrillData.fCurrentDrillPower - sDrillData.fDrillBitAnimSpeed) * 0.8)
							UPDATE_DRILL_BIT_ANIM(sDrillData.fDrillBitAnimSpeed)
							
							//Set the weights for the drilling move network. Network games are limited to 2 signals per frame so we need to stagger them.
							IF IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
								//SET_TASK_MOVE_NETWORK_SIGNAL_FLOAT(LocalPlayerPed, "x_axis", 1.0 - ((sDrillData.fCurrentLeanPos * 0.5) + 0.5))
							
								SET_TASK_MOVE_NETWORK_SIGNAL_FLOAT(LocalPlayerPed, "z_axis", sDrillData.fCurrentForwardLeanPos + sDrillData.fForwardLeanExtraAmountForPins)
								SET_TASK_MOVE_NETWORK_SIGNAL_FLOAT(LocalPlayerPed, "drill_force", 1.0 - sDrillData.fCurrentDrillAnimPower)
							ENDIF
							
							//2077048 - Create the drill box under the floor in advance so it has time to load for remote players.
							IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[2])
								CREATE_DRILL_BOX_OBJECT(GET_ENTITY_COORDS(tempObj) - <<0.0, 0.0, 3.0>>, GET_ENTITY_ROTATION(tempObj))
							ENDIF
							
							//Attach the drill hole object to the door once the player has drilled a little bit into the lock.
							IF NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[3])
							AND NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor)
								OBJECT_INDEX objDrillHole
								objDrillHole = NET_TO_OBJ(niMinigameObjects[3])
							
								IF NOT IS_ENTITY_ATTACHED(objDrillHole)
								AND sDrillData.fCurrentProgress > DRILL_START_POINT
									FREEZE_ENTITY_POSITION(objDrillHole, FALSE)
									ATTACH_ENTITY_TO_ENTITY(objDrillHole, NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), 0, vDrillHoleOffsetFromDoor, <<0.0, 0.0, 0.0>>)
									CDEBUG1LN(DEBUG_MISSION, "[DRILLING] Attaching drill hole object to door.")
								ENDIF
							ENDIF
							
							//If we win then play an outro, if we screw up then play a fail anim.
							IF HAS_PLAYER_BEAT_DRILL_MINIGAME(sDrillData)
								IF IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
								AND IS_TASK_MOVE_NETWORK_READY_FOR_TRANSITION(LocalPlayerPed) 
									//IF REQUEST_TASK_MOVE_NETWORK_STATE_TRANSITION(LocalPlayerPed, "Success")	
										//This makes sure the move network phase is in sync with the bag: bForceZeroTimestep needs to be TRUE otherwise the move network ends up ahead.
										//NOTE: commented out for 2197790 (see below).
										//FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed, DEFAULT, TRUE) 
									
										//The box is being treated as outside the interior, so force the right interior room here.
										IF LocalPlayerCurrentInterior != NULL
										AND iLocalPlayerCurrentRoomKey != 0
											FORCE_ROOM_FOR_ENTITY(NET_TO_OBJ(niMinigameObjects[2]), LocalPlayerCurrentInterior, iLocalPlayerCurrentRoomKey)
										ENDIF
									
										//Bag has to be detached before starting the scene.
										DETACH_ENTITY(NET_TO_OBJ(niMinigameObjects[1]))
									
										//Setup the outro scene.
										sDrillData.iSyncScene = NETWORK_CREATE_SYNCHRONISED_SCENE(vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>, DEFAULT, TRUE)
										//2197790 - The move network and synced scene don't always sync on remote machines, so the player's outro anim is now just played as part of the synced scene
										//(instead of using the move network 'Success' transition).
										NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, sDrillData.iSyncScene, "anim@heists@fleeca_bank@drilling", "outro", 
																			  INSTANT_BLEND_IN, NORMAL_BLEND_OUT,
																			  SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON | SYNCED_SCENE_ABORT_ON_DEATH, 
									  										  RBF_PLAYER_IMPACT)
										IF SHOULD_USE_ARMOUR_BAG_ANIMS()
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[1]), sDrillData.iSyncScene,
																		  			"anim@heists@fleeca_bank@drilling", "bag_outro", INSTANT_BLEND_IN, NORMAL_BLEND_OUT)
										ELSE
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[1]), sDrillData.iSyncScene,
																		  			"anim@heists@fleeca_bank@drilling", "bag_outro_no_armour", INSTANT_BLEND_IN, NORMAL_BLEND_OUT)
										ENDIF
										NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[2]), sDrillData.iSyncScene,
																	  			"anim@heists@fleeca_bank@drilling", "safety_boxoutro", INSTANT_BLEND_IN, NORMAL_BLEND_OUT)
										NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), sDrillData.iSyncScene,
																	  			"anim@heists@fleeca_bank@drilling", "outro_door", INSTANT_BLEND_IN, NORMAL_BLEND_OUT)
										NETWORK_ADD_SYNCHRONISED_SCENE_CAMERA(sDrillData.iSyncScene, "anim@heists@fleeca_bank@drilling", "outro_cam")
										NETWORK_FORCE_LOCAL_USE_OF_SYNCED_SCENE_CAMERA(sDrillData.iSyncScene)										
										NETWORK_START_SYNCHRONISED_SCENE(sDrillData.iSyncScene)
									
										IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor)
											USE_PARTICLE_FX_ASSET("FM_Mission_Controler")
											START_NETWORKED_PARTICLE_FX_NON_LOOPED_ON_ENTITY("scr_drill_out", NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), <<0.25, 0.0, 0.0>>, vDrillPTFXRotation)
											CDEBUG1LN(DEBUG_MISSION, "[DRILLING] Drill door exists, playing particle effect attached to door.")
										ELSE
											USE_PARTICLE_FX_ASSET("FM_Mission_Controler")
											START_NETWORKED_PARTICLE_FX_NON_LOOPED_ON_ENTITY("scr_drill_out", tempObj, vDrillPTFXOffsetFromObj, vDrillPTFXRotation)
											CDEBUG1LN(DEBUG_MISSION, "[DRILLING] Drill door does not exist, playing particle effect at coord.")
										ENDIF
									
										Pause_Objective_Text()
										sDrillData.fDrillBitAnimSpeed = 1.0
										iSafetyTimer = GET_GAME_TIMER()
										iHackProgress = DRILL_STATE_WAITING_FOR_OUTRO
									//ENDIF
								ENDIF
							ELSE
								//Work out which transition to play and play it.
								IF HAS_PLAYER_MESSED_UP_DRILLING(sDrillData)
									IF IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
									AND IS_TASK_MOVE_NETWORK_READY_FOR_TRANSITION(LocalPlayerPed) 	
										//NOTE: leaning is currenly disabled, the left fail anim looks better than the right one so just use that every time.
										/*BOOL bTransitionReady
										
										IF DID_PLAYER_MESS_UP_DRILLING_ON_LEFT_SIDE(sDrillData)
											bTransitionReady = REQUEST_TASK_MOVE_NETWORK_STATE_TRANSITION(LocalPlayerPed, "LeftFailure")
										ELSE
											bTransitionReady = REQUEST_TASK_MOVE_NETWORK_STATE_TRANSITION(LocalPlayerPed, "RightFailure")
										ENDIF*/
									
										IF REQUEST_TASK_MOVE_NETWORK_STATE_TRANSITION(LocalPlayerPed, "LeftFailure")
											SET_EXPECTED_CLONE_NEXT_TASK_MOVE_NETWORK_STATE(LocalPlayerPed, "Cutting")
											USE_PARTICLE_FX_ASSET("FM_Mission_Controler")
											START_NETWORKED_PARTICLE_FX_NON_LOOPED_ON_ENTITY("scr_drill_out", tempObj, vDrillPTFXOffsetFromObj, vDrillPTFXRotation)
										
											PLAY_SOUND_FROM_ENTITY(-1, "Drill_Jam", LocalPlayerPed, "DLC_HEIST_FLEECA_SOUNDSET", TRUE, 20)
										
											iSafetyTimer = GET_GAME_TIMER()
											INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(1)
											PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DRILLING) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 1")
											
											iHackProgress = DRILL_STATE_MESSED_UP
											sDrillData.fDrillBitAnimSpeed = 1.0
										ENDIF
									ENDIF
								ENDIF
							ENDIF
							
							//2077289 - This feature has been removed, however keep it for debugging purposes only.
							//Allow the player to back out if they haven't messed up or passed yet.
							#IF IS_DEBUG_BUILD
								IF iHackProgress = DRILL_STATE_DRILLING
								AND sDrillData.bDisplayDebug
									IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_CONTEXT)
										IF IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
										AND IS_TASK_MOVE_NETWORK_READY_FOR_TRANSITION(LocalPlayerPed) 
											IF REQUEST_TASK_MOVE_NETWORK_STATE_TRANSITION(LocalPlayerPed, "Quit")	
												//This makes sure move network phase is in sync with the bag: bForceZeroTimestep needs to be TRUE otherwise the move network ends up ahead.
												FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed, DEFAULT, TRUE) 
											
												//Play the exit scene on the bag.
												DETACH_ENTITY(NET_TO_OBJ(niMinigameObjects[1]))
												sDrillData.iSyncScene = NETWORK_CREATE_SYNCHRONISED_SCENE(vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>, DEFAULT, TRUE)
												IF SHOULD_USE_ARMOUR_BAG_ANIMS()
													NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[1]), sDrillData.iSyncScene,
																				  			"anim@heists@fleeca_bank@drilling", "bag_exit", INSTANT_BLEND_IN, NORMAL_BLEND_OUT)
												ELSE
													NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[1]), sDrillData.iSyncScene,
																				  			"anim@heists@fleeca_bank@drilling", "bag_exit_no_armour", INSTANT_BLEND_IN, NORMAL_BLEND_OUT)
												ENDIF										
												NETWORK_ADD_SYNCHRONISED_SCENE_CAMERA(sDrillData.iSyncScene, "anim@heists@fleeca_bank@drilling", "exit_cam")
												NETWORK_FORCE_LOCAL_USE_OF_SYNCED_SCENE_CAMERA(sDrillData.iSyncScene)
												NETWORK_START_SYNCHRONISED_SCENE(sDrillData.iSyncScene)
											
												Pause_Objective_Text()
												iSafetyTimer = GET_GAME_TIMER()
												iHackProgress = DRILL_STATE_BACK_OUT
											ENDIF
										ENDIF
									ENDIF
								ENDIF
							#ENDIF
							
							//If the player loses their move network task then reset.
							IF NOT IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
								DELETE_DRILL_OBJECT()
								iSafetyTimer = GET_GAME_TIMER()
								iHackProgress = DRILL_STATE_FAILSAFE
							ENDIF
							
							//Update the drill audio: the drill is silent when no power is applied, if power is applied the sound depends on whether the drill is in the sweet spot or not.
							IF sDrillData.iDrillSoundID != -1
								IF sDrillData.fCurrentDrillPower = 0.0
								OR iHackProgress = DRILL_STATE_MESSED_UP
									IF NOT HAS_SOUND_FINISHED(sDrillData.iDrillSoundID)
										STOP_SOUND(sDrillData.iDrillSoundID)
									ENDIF
								ELSE
									IF HAS_SOUND_FINISHED(sDrillData.iDrillSoundID)
										// Changed range to 0 , see 2228844
										PLAY_SOUND_FROM_ENTITY(sDrillData.iDrillSoundID, "Drill", LocalPlayerPed, "DLC_HEIST_FLEECA_SOUNDSET", TRUE, 0)
									ENDIF
								
									IF sDrillData.fCurrentDrillPosY < sDrillData.fCurrentSweetSpotMin
										SET_VARIABLE_ON_SOUND(sDrillData.iDrillSoundID, "DrillState", 0.0)
									ELIF sDrillData.fCurrentDrillPosY <= sDrillData.fCurrentSweetSpotMin
										SET_VARIABLE_ON_SOUND(sDrillData.iDrillSoundID, "DrillState", 0.5)
									ELSE
										SET_VARIABLE_ON_SOUND(sDrillData.iDrillSoundID, "DrillState", 1.0)
									ENDIF
								ENDIF 
							ENDIF
							
							//Update drill particle effects (currently placeholder).
							//First effect: debris that appears when successfully drilling
							IF DrillptfxIndex = NULL
								USE_PARTICLE_FX_ASSET("FM_Mission_Controler")
								DrillptfxIndex = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_drill_debris", tempObj, vDrillPTFXOffsetFromObj, vDrillPTFXRotation)
								SET_PARTICLE_FX_LOOPED_EVOLUTION(DrillptfxIndex, "power", 0.0)
							ELSE
								IF sDrillData.fCurrentDrillPosY >= sDrillData.fCurrentSweetSpotMin
								AND sDrillData.fCurrentDrillPosY <= sDrillData.fCurrentSweetSpotMax
									SET_PARTICLE_FX_LOOPED_EVOLUTION(DrillptfxIndex, "power", sDrillData.fCurrentDrillPower)
								ELSE
									SET_PARTICLE_FX_LOOPED_EVOLUTION(DrillptfxIndex, "power", 0.0)
								ENDIF
							ENDIF
							
							//Second effect: plays when the drill is overheating.
							IF OverheatptfxIndex = NULL
								USE_PARTICLE_FX_ASSET("FM_Mission_Controler")
								OverheatptfxIndex = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_drill_overheat", tempObj, vDrillPTFXOffsetFromObj, vDrillPTFXRotation)
								SET_PARTICLE_FX_LOOPED_EVOLUTION(OverheatptfxIndex, "heat", 0.0)
							ELSE
								IF sDrillData.fCurrentDrillPosY > sDrillData.fCurrentSweetSpotMax
								AND sDrillData.fCurrentDrillPower > 0.0
									SET_PARTICLE_FX_LOOPED_EVOLUTION(OverheatptfxIndex, "heat", sDrillData.fCurrentHeatLevel)
								ELSE
									SET_PARTICLE_FX_LOOPED_EVOLUTION(OverheatptfxIndex, "heat", 0.0)
								ENDIF
							ENDIF
							
							//Help text: display every frame except if we've just triggered a state change or if something went wrong that would affect the drilling minigame.
							IF iHackProgress = DRILL_STATE_DRILLING
							AND IS_SAFE_TO_PLAY_DRILL_MINIGAME()
							AND NOT IS_BIT_SET(MC_playerBD[iLocalPart].iClientBitset2, PBBOOL2_PLAYING_MOCAP_CUTSCENE)
								DISPLAY_MINIGAME_PROMPT("MC_DRILL_3", iObj, TRUE)
							ENDIF
						BREAK
						
						CASE DRILL_STATE_WAITING_FOR_OUTRO //Wait for the outro to finish and clean up.
							HIDE_HUD_AND_RADAR_THIS_FRAME()
							THEFEED_HIDE_THIS_FRAME() 
							IF NOT (IS_SCRIPTED_CONVERSATION_ONGOING() AND IS_SUBTITLE_PREFERENCE_SWITCHED_ON() AND IS_MESSAGE_BEING_DISPLAYED())
								HIDE_HUD_COMPONENT_THIS_FRAME(NEW_HUD_SUBTITLE_TEXT)
							ENDIF
						
							IF DOES_CAM_EXIST(sDrillData.cam)
								DESTROY_CAM(sDrillData.cam)
								RENDER_SCRIPT_CAMS(FALSE, FALSE)
							ENDIF
							
							IF DrillptfxIndex!= NULL
								STOP_PARTICLE_FX_LOOPED(DrillptfxIndex)
								DrillptfxIndex = NULL
							ENDIF
							
							IF OverheatptfxIndex != NULL
								STOP_PARTICLE_FX_LOOPED(OverheatptfxIndex)
								OverheatptfxIndex = NULL
							ENDIF
							
							IF sDrillData.iDrillSoundID != -1
								IF NOT HAS_SOUND_FINISHED(sDrillData.iDrillSoundID)
									STOP_SOUND(sDrillData.iDrillSoundID)
								ENDIF
							ENDIF
							
							//Drill bit speed is set to 1.0 at the start of this sequence, gradually bring it down to zero.
							sDrillData.fDrillBitAnimSpeed = sDrillData.fDrillBitAnimSpeed * 0.75
							UPDATE_DRILL_BIT_ANIM(sDrillData.fDrillBitAnimSpeed)
							
							//Handle deleting the drill and the safety deposit box: both need to be synched with when they go inside the bag.
							IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene))
								IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene)) >= 0.38
									DELETE_DRILL_OBJECT()
								ENDIF
								
								//NOTE: Can't delete the box as it breaks the synchronized scene, make it invisible instead and delete later.
								IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene)) >= 0.68
									SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[2]), FALSE)
								ENDIF
							ENDIF
		
							PRELOAD_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
		
							IF (IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene))
							AND GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene)) >= 0.9)
							OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 12000)
								APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
								
								UNLOCK_MINIMAP_ANGLE()
								SET_GAMEPLAY_CAM_RELATIVE_HEADING(0.0)
								SET_GAMEPLAY_CAM_RELATIVE_PITCH(0.0)
								
								iSafetyTimer = GET_GAME_TIMER()
								iHackProgress = DRILL_STATE_DO_BAG_SWAP
							ENDIF
						BREAK
						
						CASE DRILL_STATE_DO_BAG_SWAP //Safety stage to make sure the bag swap is done correctly (currently the bag component doesn't appear straight away even when preloaded).
							IF NOT (IS_SCRIPTED_CONVERSATION_ONGOING() AND IS_SUBTITLE_PREFERENCE_SWITCHED_ON() AND IS_MESSAGE_BEING_DISPLAYED())
								HIDE_HUD_COMPONENT_THIS_FRAME(NEW_HUD_SUBTITLE_TEXT)
							ENDIF
						
							IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)
							OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 2000)
								IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene))
									NETWORK_STOP_SYNCHRONISED_SCENE(sDrillData.iSyncScene)
								ENDIF
								sDrillData.iSyncScene = -1
							
								DELETE_DRILL_OBJECT()
								DELETE_DRILL_BOX_OBJECT()
								DELETE_DRILL_BAG_OBJECT()
								
								FREEZE_ENTITY_POSITION(LocalPlayerPed, FALSE)
								
								//IF IS_PED_WEARING_HIGH_HEELS(LocalPlayerPed)
									CLEAR_PED_TASKS_IMMEDIATELY(LocalPlayerPed)
									FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
								//ELSE
								//	CLEAR_PED_TASKS(LocalPlayerPed)
								//ENDIF
								
								//This should only get hit if the mission failed while drilling, during normal flow the camera has already been destroyed.
								IF DOES_CAM_EXIST(sDrillData.cam)
									DESTROY_CAM(sDrillData.cam)
									RENDER_SCRIPT_CAMS(FALSE, FALSE)
								ENDIF
							
								IF IS_BIT_SET(sDrillData.iBitset, DRILL_BITSET_IS_MINIGAME_COMPLETE)
									PRINTLN("[DRILLING] - [RCC MISSION] DRILL_STATE_DO_BAG_SWAP - Tasking player to turn towards exit.")
									TASK_TURN_PED_TO_FACE_COORD(LocalPlayerPed, GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(LocalPlayerPed, <<4.0, 0.0, 0.0>>))
								ENDIF
							
								iHackProgress = DRILL_STATE_CLEANUP
							ELSE
								HIDE_HUD_AND_RADAR_THIS_FRAME()
								THEFEED_HIDE_THIS_FRAME() 
							ENDIF
						BREAK

						CASE DRILL_STATE_CLEANUP //Final cleanup: can enter this state either by passing or backing out of the game. If we backed out we need to be able to retrigger.
							IF NOT (IS_SCRIPTED_CONVERSATION_ONGOING() AND IS_SUBTITLE_PREFERENCE_SWITCHED_ON() AND IS_MESSAGE_BEING_DISPLAYED())
								HIDE_HUD_COMPONENT_THIS_FRAME(NEW_HUD_SUBTITLE_TEXT)
							ENDIF
							
							IF sDrillData.iSyncScene != -1
								IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene))
									NETWORK_STOP_SYNCHRONISED_SCENE(sDrillData.iSyncScene)
								ENDIF
								sDrillData.iSyncScene = -1
							ENDIF
						
							CLEAR_OBJECT_HACKING()
						
							IF IS_BIT_SET(sDrillData.iBitset, DRILL_BITSET_IS_MINIGAME_COMPLETE)
								SET_CURRENT_OBJECT_AS_HACKED()
								STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(1)
								STORE_MINIGAME_TIMER_FOR_TELEMETRY(1)
								PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DRILL) - STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 1")
								PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DRILL) - STORE_MINIGAME_TIMER_FOR_TELEMETRY( - SLOT 1")
								
								MC_PlayerBD[iPartToUse].iHackTime = GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(stMGTimer0)
								MC_playerBD[iPartToUse].iNumHacks++
								PRINTLN("[RCC MISSION] inumHacks HEIST TELEMETRY DRILLING MINI GAME  -", MC_playerBD[iPartToUse].iNumHacks)
								CPRINTLN(DEBUG_MISSION, "DRILL_BITSET_IS_MINIGAME_COMPLETE - TRUE - FORCE_QUIT_PASS_DRILL_MINIGAME_KEEP_DATA")
								FORCE_QUIT_PASS_DRILL_MINIGAME_KEEP_DATA(sDrillData, TRUE, FALSE, !g_bMissionEnding)
							ELSE
								MC_serverBD.iObjHackPart[iobj] = -1
								CPRINTLN(DEBUG_MISSION, "DRILL_BITSET_IS_MINIGAME_COMPLETE - FALSE - FORCE_QUIT_PASS_DRILL_MINIGAME_KEEP_DATA")
								FORCE_QUIT_PASS_DRILL_MINIGAME_KEEP_DATA(sDrillData, FALSE, FALSE, !g_bMissionEnding)
							ENDIF
							
							//Normally the minigame objects will have been deleted before this point, but do it again just in case.
							IF DrillptfxIndex!= NULL
								STOP_PARTICLE_FX_LOOPED(DrillptfxIndex)
								DrillptfxIndex = NULL
							ENDIF
							
							IF OverheatptfxIndex != NULL
								STOP_PARTICLE_FX_LOOPED(OverheatptfxIndex)
								OverheatptfxIndex = NULL
							ENDIF
							
							DELETE_DRILL_BOX_OBJECT()
							DELETE_DRILL_OBJECT()
							DELETE_DRILL_BAG_OBJECT()
							
							RESET_NET_TIMER(tdHackTimer)
							ENABLE_INTERACTION_MENU()
							BROADCAST_SCRIPT_EVENT_FMMC_DRILL_ASSET(ciEVENT_DRILL_ASSET_CLEANUP)
							Unpause_Objective_Text()
							
							STOP_AUDIO_SCENE("DLC_HEIST_MINIGAME_FLEECA_DRILLING_SCENE")
							
							IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor)
								FREEZE_ENTITY_POSITION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor), TRUE)
							ENDIF
							
							//This should only get hit if the mission failed while drilling, during normal flow the camera has already been destroyed.
							IF DOES_CAM_EXIST(sDrillData.cam)
								DESTROY_CAM(sDrillData.cam)
								RENDER_SCRIPT_CAMS(FALSE, FALSE)
							ENDIF
							
							UNLOCK_MINIMAP_ANGLE()
							
							IF bLocalPlayerPedOk
								FREEZE_ENTITY_POSITION(LocalPlayerPed, FALSE)
								SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,TRUE,FALSE)
								IF NOT g_bMissionEnding
									NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
								ENDIF
								RELEASE_PED_PRELOAD_VARIATION_DATA(LocalPlayerPed)
								REFRESH_LOCAL_PLAYER_PROOFS()
								
								IF eWeaponBeforeMinigame != WEAPONTYPE_UNARMED
								AND HAS_PED_GOT_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
									SET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
								ENDIF
							ENDIF
							
							IF sDrillData.iDrillSoundID != -1
								IF NOT HAS_SOUND_FINISHED(sDrillData.iDrillSoundID)
									STOP_SOUND(sDrillData.iDrillSoundID)
								ENDIF
								
								RELEASE_SOUND_ID(sDrillData.iDrillSoundID)
								sDrillData.iDrillSoundID = -1
							ENDIF
							
							SET_SCALEFORM_MOVIE_AS_NO_LONGER_NEEDED(sDrillData.sfDrillHud)

							//REMOVE_PTFX_ASSET()
							iHackLimitTimer = 0
							iHackProgress = DRILL_STATE_INITIALISE
						BREAK
						
						CASE DRILL_STATE_MESSED_UP //Fail case: once the fail anim has finished then reset and begin the game again.
							RUN_DRILL_MINIGAME(sDrillData)
							UPDATE_DRILLING_CAMERA()
							DISPLAY_MINIGAME_PROMPT("MC_DRILL_4", iObj, TRUE)
							
							IF DrillptfxIndex!= NULL
								STOP_PARTICLE_FX_LOOPED(DrillptfxIndex)
								DrillptfxIndex = NULL
							ENDIF
							
							IF OverheatptfxIndex != NULL
								STOP_PARTICLE_FX_LOOPED(OverheatptfxIndex)
								OverheatptfxIndex = NULL
							ENDIF
							
							//Drill bit speed is set to 1.0 at the start of this sequence, gradually bring it down to zero.
							sDrillData.fDrillBitAnimSpeed = sDrillData.fDrillBitAnimSpeed * 0.85
							UPDATE_DRILL_BIT_ANIM(sDrillData.fDrillBitAnimSpeed)
							
							IF IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
							OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,6000)
								//Leaning is currently disabled, we always trigger the left fail now so only check for that event.
								/*BOOL bEventFired
								
								IF DID_PLAYER_MESS_UP_DRILLING_ON_LEFT_SIDE(sDrillData)
									bEventFired = GET_TASK_MOVE_NETWORK_EVENT(LocalPlayerPed, "LeftFailFinish")
								ELSE
									bEventFired = GET_TASK_MOVE_NETWORK_EVENT(LocalPlayerPed, "RightFailFinish")
								ENDIF*/
							
								IF GET_TASK_MOVE_NETWORK_EVENT(LocalPlayerPed, "LeftFailFinish")
									IF IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
									AND IS_TASK_MOVE_NETWORK_READY_FOR_TRANSITION(LocalPlayerPed) 
										IF REQUEST_TASK_MOVE_NETWORK_STATE_TRANSITION(LocalPlayerPed, "Cutting")
											sDrillData.iCurrentState = DRILL_MINIGAME_STATE_INITIALISE
											iHackProgress = DRILL_STATE_DRILLING
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						BREAK
						
						CASE DRILL_STATE_BACK_OUT //Player chose to back out of the drill minigame: wait for the back out anim to finish then clean up.
							HIDE_HUD_AND_RADAR_THIS_FRAME()
							THEFEED_HIDE_THIS_FRAME() 
							IF NOT (IS_SCRIPTED_CONVERSATION_ONGOING() AND IS_SUBTITLE_PREFERENCE_SWITCHED_ON() AND IS_MESSAGE_BEING_DISPLAYED())
								HIDE_HUD_COMPONENT_THIS_FRAME(NEW_HUD_SUBTITLE_TEXT)
							ENDIF
						
							IF DOES_CAM_EXIST(sDrillData.cam)
								DESTROY_CAM(sDrillData.cam)
								RENDER_SCRIPT_CAMS(FALSE, FALSE)
							ENDIF
						
							IF sDrillData.iDrillSoundID != -1
								IF NOT HAS_SOUND_FINISHED(sDrillData.iDrillSoundID)
									STOP_SOUND(sDrillData.iDrillSoundID)
								ENDIF
							ENDIF

							//Fix for 2236982, after submission.
							IF DrillptfxIndex!= NULL
								STOP_PARTICLE_FX_LOOPED(DrillptfxIndex)
								DrillptfxIndex = NULL
							ENDIF
							
							IF OverheatptfxIndex != NULL
								STOP_PARTICLE_FX_LOOPED(OverheatptfxIndex)
								OverheatptfxIndex = NULL
							ENDIF
						
							//Handle deleting the drill: needs to be synched with when they go inside the bag.
							IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene))
								IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene)) >= 0.32
									DELETE_DRILL_OBJECT()
								ENDIF
							ENDIF
		
							PRELOAD_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
		
							IF (IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene))
							AND GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sDrillData.iSyncScene)) >= 0.98)
							OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 8000)
								APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
								SET_PLAYER_BACKED_OUT_OF_DRILLING(sDrillData)
								
								UNLOCK_MINIMAP_ANGLE()
								SET_GAMEPLAY_CAM_RELATIVE_HEADING(0.0)
								
								iSafetyTimer = GET_GAME_TIMER()
								iHackProgress = DRILL_STATE_DO_BAG_SWAP
							ENDIF
						BREAK
						
						CASE DRILL_STATE_FAILSAFE //Enter this case if something goes wrong (i.e. the player is knocked out of their move network tasks, or the mission failed while drilling).
							HIDE_HUD_AND_RADAR_THIS_FRAME()
							THEFEED_HIDE_THIS_FRAME() 
						
							APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
							iSafetyTimer = GET_GAME_TIMER()
							iHackProgress = DRILL_STATE_DO_BAG_SWAP
						BREAK
					ENDSWITCH
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	#IF IS_DEBUG_BUILD
		IF iPrevHackProgress != iHackProgress
			PRINTLN("[DRILLING] - [RCC MISSION] iHackProgress changed from ", iPrevHackProgress, " to ", iHackProgress)
		ENDIF
		
		IF IS_KEYBOARD_KEY_PRESSED(KEY_SPACE)
		OR IS_KEYBOARD_KEY_PRESSED(KEY_RBRACKET)
			VECTOR vDrillWallPos, vDrillDoorPos, vDrillWallRot, vDrillDoorRot
		
			IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameWall)
				vDrillWallPos = GET_ENTITY_COORDS(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall))
				vDrillWallRot = GET_ENTITY_ROTATION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameWall))
			ENDIF
			
			IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_2.niDrillMinigameDoor)
				vDrillDoorPos = GET_ENTITY_COORDS(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor))
				vDrillDoorRot = GET_ENTITY_ROTATION(NET_TO_OBJ(MC_serverBD_2.niDrillMinigameDoor))
			ENDIF
		
			CDEBUG1LN(DEBUG_MISSION, "[DRILLING] Dumping drilling state.")
			CDEBUG1LN(DEBUG_MISSION, "[DRILLING] vDrillWallPos = ", vDrillWallPos)
			CDEBUG1LN(DEBUG_MISSION, "[DRILLING] vDrillWallRot = ", vDrillWallRot)
			CDEBUG1LN(DEBUG_MISSION, "[DRILLING] vDrillDoorPos = ", vDrillDoorPos)
			CDEBUG1LN(DEBUG_MISSION, "[DRILLING] vDrillDoorRot = ", vDrillDoorRot)
			CDEBUG1LN(DEBUG_MISSION, "[DRILLING] iHackProgress = ", iHackProgress)
		ENDIF
	#ENDIF
ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Vault Drilling Minigame -----------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions relating to the Vault Drilling minigame.  --------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROC CORRECT_VAULT_DRILL_OBJECT_IF_INCORRECTLY_PLACED(OBJECT_INDEX tempObj, INT iobj)

	IF DOES_ENTITY_EXIST(tempObj) 
		AND iHackProgress < VAULT_DRILL_STATE_DRILLING
		//First check that the minigame object matches the original creator position.
		IF (DOES_ENTITY_EXIST(tempObj) AND NETWORK_HAS_CONTROL_OF_NETWORK_ID(GET_OBJECT_NET_ID(iObj)))
			VECTOR vObjPos = GET_ENTITY_COORDS(tempObj)
			VECTOR vObjRot = GET_ENTITY_ROTATION(tempObj)
			
			IF NOT ARE_VECTORS_ALMOST_EQUAL(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos, vObjPos, 0.01)
			OR NOT ARE_VECTORS_ALMOST_EQUAL(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot, vObjRot, 0.01)
				SET_ENTITY_COORDS(tempObj, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vPos)
				SET_ENTITY_ROTATION(tempObj, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].vRot)
			ENDIF
		ENDIF

	ENDIF
	
ENDPROC

PROC FORCE_VAULT_DRILL_MINIGAME_TO_RESET_IF_FAILED_BEFORE_TRIGGER()
	//If we've failed but haven't triggered the minigame yet then quit.

	IF IS_BIT_SET(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
		TASK_CLEAR_LOOK_AT(LocalPlayerPed)
		CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
		CLEAR_OBJECT_HACKING()

		FORCE_QUIT_FAIL_VAULT_DRILL_MINIGAME_KEEP_DATA(sVaultDrillData)
		CLEAR_PED_TASKS(LocalPlayerPed)
		NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
		SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed, TRUE)
		ENABLE_INTERACTION_MENU()
		Unpause_Objective_Text()
		PRINTLN("[RCC MISSION] [VAULT_DRILLING] local player has failed drilling, part: ",iPartToUse)

		iHackLimitTimer = 0
		iHackProgress = VAULT_DRILL_STATE_INITIALISE
	ENDIF				
ENDPROC

PROC HANDLE_VAULT_DRILL_TRIGGER_AND_PROMPT(OBJECT_INDEX tempObj, INT iobj)
	
	IF iHackProgress >  VAULT_DRILL_STATE_BEGIN
		EXIT
	ENDIF

	IF GET_DISTANCE_BETWEEN_ENTITIES(LocalPlayerPed,tempObj) < 3.0
		VECTOR vDrillAAOffset = <<0,-1.8,0>>
		VECTOR vDrillGotoOffset = <<0,-0.75,0>>
		VECTOR vAACoordOb 
		VECTOR vAACoordPro
		vAACoordOb = GET_ENTITY_COORDS(tempObj)
		vAACoordOb.z = vAACoordOb.z + 2.0
		
		vAACoordPro = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vDrillAAOffset)
		vAACoordPro.z = vAACoordPro.z - 1.5

		vGoToPoint = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vDrillGotoOffset)
		
		IF IS_ENTITY_IN_ANGLED_AREA( LocalPlayerPed, vAACoordOb, vAACoordPro, 1.2)
			IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
				IF NOT IS_PHONE_ONSCREEN()
					IF NOT IS_CUTSCENE_PLAYING()
					AND NOT IS_BIT_SET(MC_playerBD[iLocalPart].iClientBitset2, PBBOOL2_PLAYING_MOCAP_CUTSCENE)
					AND NOT g_bCelebrationScreenIsActive
					AND IS_GAMEPLAY_CAM_RENDERING()
					AND GET_SKYFREEZE_STAGE() != SKYFREEZE_FROZEN
						DISPLAY_MINIGAME_PROMPT("MC_DRILL_1", iObj, TRUE)
						
						IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL,INPUT_CONTEXT)
							SET_OBJECT_HACKING(iObj)
							CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
							CLEAR_BIT(sVaultDrillData.iBitset, DRILL_BITSET_HAS_BROADCAST_ASSET_REQUEST)
														
							RESET_NET_TIMER(tdHackTimer)
							iHackLimitTimer = 0
							
							IF NOT HAS_MINIGAME_TIMER_BEEN_INITIALISED(1)
								PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DRILLING) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 1")
								PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DRILLING) - START MINIGAME TIMER - SLOT 1")							
								INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(1)
								START_MINIGAME_TIMER_FOR_TELEMETRY(1)
							ELSE
								PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DRILLING) VALUES NOT INITIALISED - TIMER ALREADY STARTED")
							ENDIF
							
							iHackProgress =  VAULT_DRILL_STATE_BEGIN
							PRINTLN("[RCC MISSION] [DRILLING] local player has started drilling, part: ",iPartToUse , " on object: ", iobj)
						ENDIF
					ELSE
						IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("MC_DRILL_1")
							CLEAR_HELP()
						ENDIF
					ENDIF
				ELSE
					IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("MC_DRILL_1")
						CLEAR_HELP()
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF


ENDPROC

PROC VAULT_DRILL_DEBUG_DISPLAY_SERVER_STATES(INT iobj)
	UNUSED_PARAMETER(iobj)
	#IF IS_DEBUG_BUILD 
		
		TEXT_LABEL_63 State = ""
		
		
		State = "MC_playerBD[iPartToUse].iObjHacked:  " 
		State += CONVERT_INT_TO_STRING(MC_playerBD[iPartToUse].iObjHacked) 
		
		SET_TEXT_SCALE(0.4,0.4)
		DISPLAY_TEXT_WITH_LITERAL_STRING(0.05,0.15, "STRING", State)		
		
		State = " MC_serverBD.iObjHackPart["
		State += CONVERT_INT_TO_STRING( iobj)
		State += "] :  " 
		State += CONVERT_INT_TO_STRING( MC_serverBD.iObjHackPart[iobj] )  		
		SET_TEXT_SCALE(0.4,0.4)
		DISPLAY_TEXT_WITH_LITERAL_STRING(0.05,0.25, "STRING", State)	
		
		State = "  MC_playerBD[iPartToUse].iObjHacking :  " 
		State += CONVERT_INT_TO_STRING(  MC_playerBD[iPartToUse].iObjHacking)  		
		SET_TEXT_SCALE(0.4,0.4)
		DISPLAY_TEXT_WITH_LITERAL_STRING(0.05,0.35, "STRING", State)	
		

	#ENDIF
ENDPROC

PROC CLEANUP_VAULT_DRILL_MINI_GAME(OBJECT_INDEX tempObj, INT iobj, INT iLocalParti)
	UNUSED_PARAMETER(tempObj)
	IF NOT (IS_SCRIPTED_CONVERSATION_ONGOING() AND IS_SUBTITLE_PREFERENCE_SWITCHED_ON() AND IS_MESSAGE_BEING_DISPLAYED())
		HIDE_HUD_COMPONENT_THIS_FRAME(NEW_HUD_SUBTITLE_TEXT)
	ENDIF
	
	CLEAR_OBJECT_HACKING()

	IF IS_BIT_SET(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_IS_MINIGAME_COMPLETE)
		SET_CURRENT_OBJECT_AS_HACKED()
		STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(1)
		STORE_MINIGAME_TIMER_FOR_TELEMETRY(1)
		PRINTLN("[RCC MISSION][TELEMETRY] HACKING (VAULT_DRILL) - STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 1")
		PRINTLN("[RCC MISSION][TELEMETRY] HACKING (VAULT_DRILL) - STORE_MINIGAME_TIMER_FOR_TELEMETRY( - SLOT 1")
		
		MC_PlayerBD[iLocalParti].iHackTime = GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(stMGTimer0)
		MC_playerBD[iLocalParti].iNumHacks++
		PRINTLN("[RCC MISSION] inumHacks HEIST TELEMETRY DRILLING MINI GAME  -", MC_playerBD[iLocalParti].iNumHacks)
		CPRINTLN(DEBUG_MISSION, "VAULT_DRILL_BITSET_IS_MINIGAME_COMPLETE - TRUE - FORCE_QUIT_PASS_VAULT_DRILL_MINIGAME_KEEP_DATA")
		FORCE_QUIT_PASS_VAULT_DRILL_MINIGAME_KEEP_DATA(sVaultDrillData, iLocalParti, TRUE, FALSE, !g_bMissionEnding)
	ELSE
		
		BROADCAST_SCRIPT_EVENT_FMMC_VAULT_DRILL_PROGRESS(iobj, FLOOR(sVaultDrillData.fCurrentProgress * 100), sVaultDrillData.iCurrentObstruction  )
		
		
		CPRINTLN(DEBUG_MISSION, "DRILL_BITSET_IS_MINIGAME_COMPLETE - FALSE - FORCE_QUIT_PASS_DRILL_MI NIGAME_KEEP_DATA")
		FORCE_QUIT_PASS_VAULT_DRILL_MINIGAME_KEEP_DATA(sVaultDrillData, iLocalParti, FALSE, FALSE, !g_bMissionEnding)
	ENDIF
	
	RESET_NET_TIMER(tdHackTimer)		
	Unpause_Objective_Text()
	ENABLE_INTERACTION_MENU()
	
	IF bLocalPlayerPedOk
		FREEZE_ENTITY_POSITION(LocalPlayerPed, FALSE)
		SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,TRUE,FALSE)
		IF NOT g_bMissionEnding
			NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
		ENDIF
		RELEASE_PED_PRELOAD_VARIATION_DATA(LocalPlayerPed)
		REFRESH_LOCAL_PLAYER_PROOFS()
		
		IF eWeaponBeforeMinigame != WEAPONTYPE_UNARMED
		AND HAS_PED_GOT_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
			SET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
		ENDIF
	ENDIF
	BROADCAST_SCRIPT_EVENT_FMMC_VAULT_DRILL_ASSET(ciEVENT_VAULT_DRILL_ASSET_CLEANUP)
	iHackLimitTimer = 0
	RESET_NET_TIMER(tdHackTimer)		
	CLEAR_OBJECT_HACKING()
ENDPROC

PROC VAULT_DRILL_SETUP_DIFFICULTY(INT iobj)
	BOOL bSkip = IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iObjectBitSetFour, cibsOBJ4_VaultDoor_SkipOutro)
	
	IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iObjectBitSetFour, cibsOBJ4_VaultDoor_AllowLaser)
		IF g_FMMC_STRUCT.iDifficulity = DIFF_HARD
		
			SETUP_DRILL_TYPE(sVaultDrillData, TRUE, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iNumberOfObstructions_Hard, 
				g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].fDifficultyOfObstructionsLaser_Hard, bSkip)	
			PRINTLN("[RCC MISSION] [VAULT_DRILLING] VAULT_DRILL_STATE_BEGIN: SETUP FOR LASER - HARD")
		ELSE
			SETUP_DRILL_TYPE(sVaultDrillData, TRUE, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iNumberOfObstructions, 
				g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].fDifficultyOfObstructionsLaser, bSkip)	
			PRINTLN("[RCC MISSION] [VAULT_DRILLING] VAULT_DRILL_STATE_BEGIN: SETUP FOR LASER - NORMAL")
		ENDIF
	ELSE
		IF g_FMMC_STRUCT.iDifficulity = DIFF_HARD
			SETUP_DRILL_TYPE(sVaultDrillData, FALSE, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iNumberOfObstructions_Hard, 
				g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].fDifficultyOfObstructions_Hard, bSkip)	
			PRINTLN("[RCC MISSION] [VAULT_DRILLING] VAULT_DRILL_STATE_BEGIN: SETUP FOR DRILL - HARD")
		ELSE							
			SETUP_DRILL_TYPE(sVaultDrillData, FALSE, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iNumberOfObstructions, 
				g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].fDifficultyOfObstructions, bSkip)	
			PRINTLN("[RCC MISSION] [VAULT_DRILLING] VAULT_DRILL_STATE_BEGIN: SETUP FOR DRILL - NORMAL")
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_VAULT_DRILL_MINI_GAME(OBJECT_INDEX tempObj, INT iobj)
	
	IF MC_playerBD[iPartToUse].iObjHacked != -1
		EXIT
	ENDIF
	
	STRING sVaultDrillingAnimDict 		=	VAULT_DRILL__GET_ANIM_DICTIONARY_DRILL()
	STRING sVaultDrillingAnimDict_Laser = 	VAULT_DRILL__GET_ANIM_DICTIONARY_LASER()	
	
	//VAULT_DRILL_DEBUG_DISPLAY_SERVER_STATES(iobj)
	IF MC_playerBD[iPartToUse].iObjNear = -1
		IF GET_DISTANCE_BETWEEN_ENTITIES(LocalPlayerPed,tempObj) <= 3.0
			SET_OBJ_NEAR(iObj)
		ENDIF
	ENDIF		
	IF iHackProgress >= VAULT_DRILL_STATE_BEGIN
	//	VAULT_DRILL_DEBUG_DISPLAY_VARIABLES(sVaultDrillData)
	ENDIF
	
	IF MC_playerBD[iLocalPart].iObjHacking > -1
	AND MC_playerBD[iLocalPart].iObjHacking != iObj
		// We're already interacting with a different object - ignore this one
		EXIT
	ENDIF
	
	//Have the driller take control of the objects that were created at the start of the mission.
	IF NETWORK_DOES_NETWORK_ID_EXIST(GET_OBJECT_NET_ID(iObj))
		IF NOT NETWORK_HAS_CONTROL_OF_NETWORK_ID(GET_OBJECT_NET_ID(iObj))
			NETWORK_REQUEST_CONTROL_OF_NETWORK_ID(GET_OBJECT_NET_ID(iObj))
			CDEBUG1LN(DEBUG_MISSION, "[VAULT DRILL] Driller is requesting control of creator object.")
		ENDIF
	ENDIF


	IF MC_serverBD.iObjHackPart[iobj] = -1
		CORRECT_VAULT_DRILL_OBJECT_IF_INCORRECTLY_PLACED(tempObj, iobj)
		IF MC_playerBD[iPartToUse].iObjHacking = -1
			//Check if the player has triggered the minigame: do distance and button press check.
			IF bPlayerToUseOK
			AND NOT g_bMissionEnding
				SETUP_DRILL_TYPE(sVaultDrillData, IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iObjectBitSetFour, cibsOBJ4_VaultDoor_AllowLaser), g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iNumberOfObstructions, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].fDifficultyOfObstructions, IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iObjectBitSetFour, cibsOBJ4_VaultDoor_SkipOutro))
				REQUEST_VAULT_DRILL_MINIGAME_ASSETS(sVaultDrillData, MC_playerBD_1[iLocalPart].mnHeistGearBag)
				
				//2152186 - Broadcast to spectators/remote players that the player is now on the drilling minigame and the assets need to be requested.
				IF NOT IS_BIT_SET(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_HAS_BROADCAST_ASSET_REQUEST)
					IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iObjectBitSetFour, cibsOBJ4_VaultDoor_AllowLaser)
						BROADCAST_SCRIPT_EVENT_FMMC_VAULT_DRILL_ASSET(ciEVENT_VAULT_DRILL_ASSET_REQUEST_LASER)
					ELSE
						BROADCAST_SCRIPT_EVENT_FMMC_VAULT_DRILL_ASSET(ciEVENT_VAULT_DRILL_ASSET_REQUEST)
					ENDIF
				
					SET_BIT(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_HAS_BROADCAST_ASSET_REQUEST)
				ENDIF
			
				HANDLE_VAULT_DRILL_TRIGGER_AND_PROMPT(tempObj, iobj)
			ENDIF
		ELSE
			FORCE_VAULT_DRILL_MINIGAME_TO_RESET_IF_FAILED_BEFORE_TRIGGER()
		ENDIF
	ELSE
		IF MC_playerBD[iPartToUse].iObjHacking != -1
			IF MC_serverBD.iObjHackPart[iobj] = iPartToUse
				//2159869 - If the mission fails while this player is drilling then force a cleanup.
				IF (NOT bPlayerToUseOK) OR g_bMissionEnding
					IF iHackProgress != VAULT_DRILL_STATE_CLEANUP
					AND iHackProgress != VAULT_DRILL_STATE_DO_BAG_SWAP
					
						
						//NOTE: there's a bag pop due to it streaming in a few frames after the fail, 
						//as long as the bag is given back on a retry we can avoid giving it here and stop the pop.
						//APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
					
						IF bLocalPlayerPedOk
							CLEAR_PED_TASKS_IMMEDIATELY(LocalPlayerPed)
							FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
						ENDIF
					
						PRINTLN("[VAULT DRILL] Mission failed, forcing cleanup.")
						iHackProgress = VAULT_DRILL_STATE_CLEANUP
					ENDIF
				
					PRINTLN("[VAULT DRILL] Mission failed, forcing cleanup.")
					iHackProgress = VAULT_DRILL_STATE_CLEANUP
				ENDIF
			
			
				IF iHackProgress >= DRILL_STATE_STARTING_INTRO
					//2074382 - Expand the player's capsule to stop other players walking into the drill.
					SET_PED_CAPSULE(LocalPlayerPed, 1.0)
				ENDIF
				
				DISABLE_CELLPHONE_THIS_FRAME_ONLY()
				
				///
				///    	 Main Minigame loop
				///    	 
				
				SWITCH iHackProgress
					CASE VAULT_DRILL_STATE_BEGIN //Begin requesting assets, lock the player into the game and fetch the coord the player needs to go to.
						PRINTLN("[RCC MISSION] [VAULT_DRILLING] VAULT_DRILL_STATE_BEGIN.")
					
					
						IF DOES_ENTITY_EXIST(tempObj)
							NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE | NSPC_PREVENT_EVERYBODY_BACKOFF | NSPC_LEAVE_CAMERA_CONTROL_ON)
							REINIT_NET_TIMER(tdHackTimer)
							
							VAULT_DRILL_SETUP_DIFFICULTY(iobj)
							
							REQUEST_VAULT_DRILL_MINIGAME_ASSETS(sVaultDrillData, MC_playerBD_1[iLocalPart].mnHeistGearBag)
							
							CLEAR_BIT(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_ALREADY_STARTED)
							
							INT  i
							
							FOR i = 0 TO (FMMC_MAX_VAULT_DRILL_GAMES -1)
								IF MC_serverBD.iObjVaultDrillIDs[i] = iobj
									IF MC_serverBD.iObjVaultDrillProgress[i] > 0
										SET_BIT(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_ALREADY_STARTED)
										
										sVaultDrillData.iCurrentObstruction = 	MC_serverBD.iObjVaultDrillDiscs[i] 		
										sVaultDrillData.fCurrentProgress 	= 	TO_FLOAT(MC_serverBD.iObjVaultDrillProgress[i]) /100.0
										CPRINTLN(DEBUG_MISSION, "[RCC MISSION] [VAULT_DRILLING] SETTING UP VALUES: MC_serverBD.iObjVaultDrillIDs[i]", MC_serverBD.iObjVaultDrillIDs[i], " i: ", i, "MC_serverBD.iObjVaultDrillDiscs[i]:  ", MC_serverBD.iObjVaultDrillDiscs[i], 
											" sVaultDrillData.fCurrentProgress: ", sVaultDrillData.fCurrentProgress, "  ", MC_serverBD.iObjVaultDrillProgress[i])
											
									ENDIF
									BREAKLOOP
								ENDIF
							ENDFOR
							
							CLEAR_BIT(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_DID_PLAYER_MESS_UP)
							
							IF NOT HAS_NET_TIMER_STARTED(stMGTimer0)
								REINIT_NET_TIMER(stMGTimer0)
							ENDIF

							IF sVaultDrillData.iDrillSoundID = -1
								sVaultDrillData.iDrillSoundID = GET_SOUND_ID()
							ENDIF
							
							NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE | NSPC_PREVENT_EVERYBODY_BACKOFF | NSPC_LEAVE_CAMERA_CONTROL_ON)
							START_AUDIO_SCENE("DLC_HEIST_MINIGAME_FLEECA_DRILLING_SCENE")
							iHackProgress = VAULT_DRILL_STATE_WAITING_FOR_ASSETS
							PRINTLN(DEBUG_MISSION,"[VAULT DRILL] VAULT_DRILL_STATE_WAITING_FOR_ASSETS.")
						ENDIF
					BREAK
					
					CASE VAULT_DRILL_STATE_WAITING_FOR_ASSETS //Wait for the assets to load, once ready then task the player into the right spot.
						FLOAT fGroundZTemp
						
						VAULT_DRILL_SETUP_DIFFICULTY(iobj)
												
						REQUEST_VAULT_DRILL_MINIGAME_ASSETS(sVaultDrillData, MC_playerBD_1[iLocalPart].mnHeistGearBag)
						
						IF HAVE_VAULT_DRILL_ASSETS_LOADED(sVaultDrillData, MC_playerBD_1[iLocalPart].mnHeistGearBag)									
							//Task the player to walk to where they will be when the anim triggers.
							IF bLocalPlayerPedOk
							AND NOT IS_PED_PERFORMING_MELEE_ACTION(LocalPlayerPed)
							AND NOT IS_PED_RAGDOLL(LocalPlayerPed)
							AND NOT IS_PED_RUNNING(LocalPlayerPed)
							AND NOT IS_PED_JUMPING(LocalPlayerPed)

								fObjRot = GET_ENTITY_HEADING(tempObj)
								
								IF IS_BIT_SET(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_USE_LASER)
									vPlayAnimAdvancedPlayback 	= GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, VAULT_DRILL__GET_OFFSET_FOR_MINIGAME_ROOT_LASER())
									vGoToPoint					= GET_ANIM_INITIAL_OFFSET_POSITION(sVaultDrillingAnimDict_Laser, "intro", vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>)
								ELSE
									vPlayAnimAdvancedPlayback 	= GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, VAULT_DRILL__GET_OFFSET_FOR_MINIGAME_ROOT())
									vGoToPoint 					= GET_ANIM_INITIAL_OFFSET_POSITION(sVaultDrillingAnimDict, "intro", vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>)
								ENDIF
								
								GET_GROUND_Z_FOR_3D_COORD(vGoToPoint + <<0.0, 0.0, 5.0>>, fGroundZTemp)
								vGoToPoint.z = fGroundZTemp
							
								NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE | NSPC_PREVENT_EVERYBODY_BACKOFF | NSPC_LEAVE_CAMERA_CONTROL_ON)
								CLEAR_PED_TASKS(LocalPlayerPed)
								GET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
								
								PRINTLN(DEBUG_MISSION,"[VAULT DRILL] - [RCC MISSION] vGoTo: ", vGoToPoint)
								PRINTLN(DEBUG_MISSION,"[VAULT DRILL] - [RCC MISSION] Heading: ", fObjRot)

								REINIT_NET_TIMER(tdHackTimer)
								iSafetyTimer 		= GET_GAME_TIMER()
								
								IF VDIST(GET_ENTITY_COORDS(LocalPlayerPed), vGoToPoint + <<0.0, 0.0, 1.0>>) >= 0.9
									
									SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
								
									SEQUENCE_INDEX seq				
									OPEN_SEQUENCE_TASK(seq)
										PRINTLN("[AW_MISSION] - [RCC MISSION] Distance between player and goto", GET_DISTANCE_BETWEEN_COORDS(GET_ENTITY_COORDS(LocalPlayerPed), vGoToPoint, FALSE))
										TASK_FOLLOW_NAV_MESH_TO_COORD(NULL, vGoToPoint, PEDMOVE_WALK, DEFAULT_TIME_BEFORE_WARP, 0.1, ENAV_STOP_EXACTLY, fObjRot)
										PRINTLN("[AW_MISSION] - [RCC MISSION] Too far away using goto ")
									CLOSE_SEQUENCE_TASK(seq)
									TASK_PERFORM_SEQUENCE(LocalPlayerPed, seq)
									CLEAR_SEQUENCE_TASK(seq)
									
									CLEAR_BIT(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_SKIP_WALK_TO_POSITION)
								ELSE
									SET_BIT(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_SKIP_WALK_TO_POSITION)
								ENDIF
								
								iHackProgress 		= VAULT_DRILL_STATE_STARTING_INTRO
								PRINTLN(DEBUG_MISSION,"[VAULT DRILL] - iHackProgress 		= VAULT_DRILL_STATE_STARTING_INTRO")
								
							ENDIF
					
						ENDIF
					BREAK
					
					CASE VAULT_DRILL_STATE_STARTING_INTRO //Begin the drilling intro.
												
						VECTOR vInitialRot
						FLOAT fDistFromAnimStart, fHeadingDiffFromAnimStart
						
						
						IF IS_BIT_SET(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_USE_LASER)
							vInitialRot = GET_ANIM_INITIAL_OFFSET_ROTATION(sVaultDrillingAnimDict_Laser, "intro", vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>)
						ELSE
							vInitialRot = GET_ANIM_INITIAL_OFFSET_ROTATION(sVaultDrillingAnimDict, "intro", vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>)
						ENDIF
						
						fDistFromAnimStart = VDIST2(GET_ENTITY_COORDS(LocalPlayerPed, FALSE), vGoToPoint + <<0.0, 0.0, 1.0>>)
						fHeadingDiffFromAnimStart = ABSF(GET_ENTITY_HEADING(LocalPlayerPed) - vInitialRot.z)
						
						IF fHeadingDiffFromAnimStart > 180.0
							fHeadingDiffFromAnimStart -= 360.0
						ENDIF
						
						IF GET_SCRIPT_TASK_STATUS(LocalPlayerPed,SCRIPT_TASK_PERFORM_SEQUENCE) <> PERFORMING_TASK
						OR IS_BIT_SET(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_SKIP_WALK_TO_POSITION) 
						OR (fDistFromAnimStart < 0.04 AND ABSF(fHeadingDiffFromAnimStart) < 10.0)
						OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,6000)
							
							INT iVaults, iTeam
						
							iTeam	=	MC_playerBD[iPartToUse].iteam
							iVaults =  MC_serverBD.iNumObjHighestPriority[iTeam]

							//Created the props by here.
							SET_PED_PROOFS_FOR_MINIGAME(LocalPlayerPed)
							Pause_Objective_Text()
							
							iSafetyTimer = GET_GAME_TIMER()
							DISABLE_INTERACTION_MENU() 
							
							RUN_VAULT_DRILL_MINIGAME(sVaultDrillData, niMinigameObjects, iSafetyTimer, tempObj, iLocalPart,  iVaults, iObj, DEFAULT, MC_playerBD_1[iLocalPart].mnHeistGearBag, MC_playerBD_1[iLocalPart].eHeistGearBagType )
							
							iHackProgress = VAULT_DRILL_STATE_DRILLING
							PRINTLN(DEBUG_MISSION,"[VAULT_DRILLING] - iHackProgress 		= VAULT_DRILL_STATE_DRILLING")
						ENDIF
					BREAK
					
					CASE VAULT_DRILL_STATE_DRILLING //Run the actual minigame.
													
						INT iVaults, iTeam
						
						iTeam	=	MC_playerBD[iPartToUse].iteam
						iVaults =  MC_serverBD.iNumObjHighestPriority[iTeam]
						
						RUN_VAULT_DRILL_MINIGAME(sVaultDrillData, niMinigameObjects, iSafetyTimer, tempObj, iLocalPart,  iVaults, iObj, DEFAULT, MC_playerBD_1[iLocalPart].mnHeistGearBag, MC_playerBD_1[iLocalPart].eHeistGearBagType)
						
						IF IS_BIT_SET(sVaultDrillData.iBitset , VAULT_DRILL_BITSET_MESS_UP_TRIGGERED_FOR_TELEMETRY)
							iSafetyTimer = GET_GAME_TIMER()
							INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(1)
							CPRINTLN(DEBUG_MISSION,"[VAULT DRILL] HACKING (DRILLING) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 1")
							CLEAR_BIT(sVaultDrillData.iBitset , VAULT_DRILL_BITSET_MESS_UP_TRIGGERED_FOR_TELEMETRY)
						ENDIF
						
						IF IS_BIT_SET(sVaultDrillData.iBitset , VAULT_DRILL_BITSET_IS_MINIGAME_COMPLETE)
						OR IS_BIT_SET(sVaultDrillData.iBitset , VAULT_DRILL_BITSET_IS_BACK_OUT_COMPLETE)
							CPRINTLN(DEBUG_MISSION,"[VAULT DRILL] Cleanup start for: ", iPartToUse )
							iHackProgress =  VAULT_DRILL_STATE_CLEANUP
						ENDIF
					BREAK
					
				

					CASE VAULT_DRILL_STATE_CLEANUP //Final cleanup: can enter this state either by passing or backing out of the game. If we backed out we need to be able to retrigger.
						CLEANUP_VAULT_DRILL_MINI_GAME(tempObj, iobj, iLocalPart)
						MC_serverBD.iObjHackPart[iobj] = -1
						CLEAR_BIT(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_IS_BACK_OUT_COMPLETE)
						CLEAR_BIT(sVaultDrillData.iBitset, VAULT_DRILL_BITSET_ALREADY_STARTED)
						
						CPRINTLN(DEBUG_MISSION,"[VAULT DRILL] Cleanup finished for: ", iPartToUse )
						iHackProgress =  VAULT_DRILL_STATE_INITIALISE
					BREAK
					
				
				ENDSWITCH
			ELSE
				CPRINTLN(DEBUG_MISSION, "[VAULT DRILL] SECOND PLAYER ATTEMPTING : kicking out: ", iPartToUse )
				CPRINTLN(DEBUG_MISSION, "[VAULT DRILL] SECOND PLAYER ATTEMPTING : current player on minigame: ", MC_serverBD.iObjHackPart[iobj] )
				CPRINTLN(DEBUG_MISSION, "[VAULT DRILL] SECOND PLAYER ATTEMPTING : Object this player is attempting: ",	MC_playerBD[iPartToUse].iObjHacking )
				
				FORCE_VAULT_DRILL_MINIGAME_TO_RESET_IF_FAILED_BEFORE_TRIGGER()
				VAULT_DRILL_GAME_ENDING_SKIP(sVaultDrillData, niMinigameObjects, iSafetyTimer, LocalPlayerPed, iLocalPart)
				CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
				FORCE_QUIT_PASS_VAULT_DRILL_MINIGAME_KEEP_DATA(sVaultDrillData, iLocalPart, FALSE, TRUE, TRUE, TRUE)
				CLEAR_OBJECT_HACKING()
				
				//Kick player out as someone is already playing the minigame
				FREEZE_ENTITY_POSITION(LocalPlayerPed, FALSE)
				SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,TRUE,FALSE)
				
				iHackProgress =  VAULT_DRILL_STATE_INITIALISE
				
				IF eWeaponBeforeMinigame != WEAPONTYPE_UNARMED
				AND HAS_PED_GOT_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
					SET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Thermite --------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions relating to the thermite minigame.  --------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC FORCE_OBJECT_ROOM_TO_MATCH_PLAYER(OBJECT_INDEX obj)
	IF DOES_ENTITY_EXIST(obj)
		
		IF LocalPlayerCurrentInterior != NULL
		AND iLocalPlayerCurrentRoomKey != 0
		AND IS_INTERIOR_READY(LocalPlayerCurrentInterior)
			PRINTLN("[AW_MISSION] - [RCC MISSION] FORCE_OBJECT_ROOM_TO_MATCH_PLAYER: forcing room for object.")
			
			FORCE_ROOM_FOR_ENTITY(obj, LocalPlayerCurrentInterior, iLocalPlayerCurrentRoomKey)
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL CREATE_THERMAL_CHARGE_OBJECT(BOOL bSetInvisible = FALSE)
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
		REQUEST_MODEL(HEI_PROP_HEIST_THERMITE)
		
		IF HAS_MODEL_LOADED(HEI_PROP_HEIST_THERMITE)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_THERMITE_CHARGE )
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_THERMITE_CHARGE)
			ENDIF
			
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_THERMITE_CHARGE )
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					IF FMMC_CREATE_NET_OBJ(niMinigameObjects[1],HEI_PROP_HEIST_THERMITE,GET_ENTITY_COORDS(LocalPlayerPed), FALSE)
						SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
						SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
						SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), NOT bSetInvisible)
						SET_MODEL_AS_NO_LONGER_NEEDED(HEI_PROP_HEIST_THERMITE)
						SET_NETWORK_ID_CAN_MIGRATE(niMinigameObjects[1], FALSE)
						
						PRINTLN("[THERMITE] - [RCC MISSION] CREATE_THERMAL_CHARGE_OBJECT: successfully created thermite object.")
						
						//Make sure the object is being treated as part of the interior.
						FORCE_OBJECT_ROOM_TO_MATCH_PLAYER(NET_TO_OBJ(niMinigameObjects[1]))
						CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_THERMITE_CHARGE)
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

PROC DELETE_THERMAL_CHARGE_OBJECT()
	OBJECT_INDEX tempObj
	
	IF NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
		tempObj = NET_TO_OBJ(niMinigameObjects[1])
		
		IF NETWORK_HAS_CONTROL_OF_NETWORK_ID(niMinigameObjects[1])
			PRINTLN("[THERMITE] - [RCC MISSION] DELETE_THERMAL_CHARGE_OBJECT: deleted thermite object.")
		
			DELETE_OBJECT(tempObj)
		ELSE
			PRINTLN("[THERMITE] - [RCC MISSION] DELETE_THERMAL_CHARGE_OBJECT: set thermite as no longer needed.")
		
			CLEANUP_NET_ID(niMinigameObjects[1])
		ENDIF
		
		MC_RESERVE_NETWORK_MISSION_OBJECTS(-1)
	ENDIF
ENDPROC

FUNC BOOL CREATE_FLASHING_THERMAL_CHARGE_OBJECT(VECTOR vPos, BOOL bSetInvisible = FALSE)
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[2])
		REQUEST_MODEL(HEI_PROP_HEIST_THERMITE_FLASH)
		
		IF HAS_MODEL_LOADED(HEI_PROP_HEIST_THERMITE_FLASH)
			
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_THERMITE_CHARGE_FLASH )
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_THERMITE_CHARGE_FLASH)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_THERMITE_CHARGE_FLASH )
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					IF FMMC_CREATE_NET_OBJ(niMinigameObjects[2],HEI_PROP_HEIST_THERMITE_FLASH, vPos, FALSE)
						SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[2]), FALSE)
						SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[2]), TRUE)
						SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[2]), NOT bSetInvisible)
						SET_MODEL_AS_NO_LONGER_NEEDED(HEI_PROP_HEIST_THERMITE_FLASH)
						SET_NETWORK_ID_CAN_MIGRATE(niMinigameObjects[2], FALSE)
						
						PRINTLN("[THERMITE] - [RCC MISSION] CREATE_FLASHING_THERMAL_CHARGE_OBJECT: successfully created object.")
						
						//Make sure the object is being treated as part of the interior.
						FORCE_OBJECT_ROOM_TO_MATCH_PLAYER(NET_TO_OBJ(niMinigameObjects[2]))
						CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_THERMITE_CHARGE_FLASH)
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

PROC DELETE_FLASHING_THERMAL_CHARGE_OBJECT()
	OBJECT_INDEX tempObj
	
	IF NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[2])
		tempObj = NET_TO_OBJ(niMinigameObjects[2])
		
		IF NETWORK_HAS_CONTROL_OF_NETWORK_ID(niMinigameObjects[2])
			PRINTLN("[THERMITE] - [RCC MISSION] DELETE_FLASHING_THERMAL_CHARGE_OBJECT: deleted object.")
		
			DELETE_OBJECT(tempObj)
		ELSE
			PRINTLN("[THERMITE] - [RCC MISSION] DELETE_FLASHING_THERMAL_CHARGE_OBJECT: set as no longer needed.")
		
			CLEANUP_NET_ID(niMinigameObjects[2])
		ENDIF
		
		MC_RESERVE_NETWORK_MISSION_OBJECTS(-1)
	ENDIF
ENDPROC

///Removes the thermite object and replaces it with a thermite explosion effect.
PROC ACTIVATE_THERMITE_EFFECT(OBJECT_INDEX objMinigame, INT iMinigameObjID, VECTOR vThermitePos, VECTOR vThermiteRot, VECTOR vSparkEffectOffset, VECTOR vDripEffectOffset, BOOL bIsKeypadObject = FALSE)
	IF DOES_ENTITY_EXIST(objMinigame)
		DETACH_ENTITY(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
		FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
		SET_ENTITY_COORDS_NO_OFFSET(NET_TO_OBJ(niMinigameObjects[1]), vThermitePos)
		SET_ENTITY_ROTATION(NET_TO_OBJ(niMinigameObjects[1]), vThermiteRot)
		SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
		SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[2]), FALSE)
		PRINTLN("[THERMITE] - [RCC MISSION] [ACTIVATE_THERMITE_EFFECT] Placed thermite object at: ", vThermitePos, " ", vThermiteRot)
		
		//2092725 - planting sticky bombs on the doors causes issues when the door is swapped later.
		CLEAR_AREA_OF_PROJECTILES(GET_ENTITY_COORDS(objMinigame), 1.5, TRUE)
				
		//Make sure the effect height is consistent with the animation, as the creator object may be placed at different heights.
		VECTOR vMinigameObjPos = GET_ENTITY_COORDS(objMinigame)
		vSparkEffectOffset.z = vThermitePos.z - vMinigameObjPos.z
		vDripEffectOffset.z = vThermitePos.z - vMinigameObjPos.z
		
		IF bIsKeypadObject //Process locally for keypad objects. //url:bugstar:6058740 	
			IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iMinigameObjID].iObjectBitSetFour, cibsOBJ4_SpookNearbyWhenUsed)
				IF spookPedsAtCoordInRadius != NULL
					CALL spookPedsAtCoordInRadius(vMinigameObjPos, 7.5, ciSpookCoordID_THERMITE_PLACED, LocalPlayerPed)
				ENDIF
			ENDIF
			BROADCAST_FMMC_THERMITE_EFFECT_EVENT(GET_ORDERED_PARTICIPANT_NUMBER(iLocalPart), iMinigameObjID, OBJ_TO_NET(objMinigame), vDripEffectOffset, vSparkEffectOffset, TRUE, FALSE, FALSE, FALSE, FALSE)
			EXIT
		ENDIF
		
		//Begin the thermite explosion: use the same offset as the scene to make sure it lines up with the thermite.
		//NOTE: We could attach the effect to the thermite itself but we might end up deleting the thermite object early.
		IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermite[THERMITE_DRIP_EFFECT_INDEX])
			OBJECT_INDEX objTempDoor
			
			IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iMinigameObjID].iObjectBitSetFour, cibsOBJ4_SpookNearbyWhenUsed)
				IF spookPedsAtCoordInRadius != NULL
					CALL spookPedsAtCoordInRadius(vMinigameObjPos, 7.5, ciSpookCoordID_THERMITE_PLACED, LocalPlayerPed)
				ENDIF
			ENDIF
			
			IF DOES_ENTITY_EXIST(objTempDoor)
				VECTOR vOffsetFromDoor = GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS(objTempDoor, GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(objMinigame, vDripEffectOffset))
				USE_PARTICLE_FX_ASSET("scr_ornate_heist")
				ptfxThermite[THERMITE_DRIP_EFFECT_INDEX] = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_heist_ornate_metal_drip", objTempDoor, vOffsetFromDoor, <<0.0, 0.0, 0.0>>)
				
				CDEBUG1LN(DEBUG_MISSION, "[THERMITE] [RCC MISSION] ACTIVATE_THERMITE_EFFECT Playing thermite drip effect on door.")
			ELSE
				USE_PARTICLE_FX_ASSET("scr_ornate_heist")
				ptfxThermite[THERMITE_DRIP_EFFECT_INDEX] = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_heist_ornate_metal_drip", objMinigame, vDripEffectOffset, <<0.0, 0.0, 0.0>>)
				
				CDEBUG1LN(DEBUG_MISSION, "[THERMITE] [RCC MISSION] ACTIVATE_THERMITE_EFFECT Playing thermite drip effect on minigame object.")
			ENDIF
		ENDIF
		
		IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermite[THERMITE_SPARK_EFFECT_INDEX])
			USE_PARTICLE_FX_ASSET(sPTFXThermalAsset)
			ptfxThermite[THERMITE_SPARK_EFFECT_INDEX] = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_heist_ornate_thermal_burn_patch", objMinigame, vSparkEffectOffset, <<0.0, 0.0, 0.0>>)
		ENDIF
		
		//Flag indicates that the thermite has started burning: if the player dies while this flag is set then we don't force them to plant the charge again after respawning.
		SET_BIT(iThermiteBitset, THERMITE_BITSET_IS_THERMITE_BURNING)
		iThermiteSmokeEffectTimer = 0
	ENDIF
ENDPROC

/// PURPOSE:
///    Handles creating and updating the local (not networked) versions of the thermite PTFX.
PROC UPDATE_LOCAL_THERMITE_EFFECTS()
	
	INT i
	REPEAT ciMAX_LOCAL_THERMITE_PTFX i
	
		IF IS_BIT_SET(iThermiteLocalBitset[i], THERMITE_LOCAL_BITSET_CREATE_LOCAL_THERMITE_PTFX) 
			
			sPTFXThermalAsset = "scr_ch_finale" //Currently only used on Casino Heist Finale. Make sure we're using this asset if player hasn't placed one yet.
			REQUEST_NAMED_PTFX_ASSET(sPTFXThermalAsset)
			REQUEST_NAMED_PTFX_ASSET("scr_ornate_heist")
			
			IF HAS_NAMED_PTFX_ASSET_LOADED(sPTFXThermalAsset)
			AND HAS_NAMED_PTFX_ASSET_LOADED("scr_ornate_heist")
				IF DOES_ENTITY_EXIST(oiLocalThermiteTarget[i])
					IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalDrip[i])
						USE_PARTICLE_FX_ASSET("scr_ornate_heist")
						ptfxThermiteLocalDrip[i] = START_PARTICLE_FX_LOOPED_ON_ENTITY("scr_heist_ornate_metal_drip", oiLocalThermiteTarget[i], vThermiteLocalDripOffset[i], <<0.0, 0.0, 0.0>>)
									
						CDEBUG1LN(DEBUG_MISSION, "[THERMITE] UPDATE_LOCAL_THERMITE_EFFECTS Playing thermite drip effect on minigame object locally. Placed by Ordered Participant: ", i)
					ENDIF
						
					IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalSpark[i])
						vThermiteLocalSparkOffset[i] = << 0.0, 0.0, 0.0>>
						USE_PARTICLE_FX_ASSET(sPTFXThermalAsset)
						ptfxThermiteLocalSpark[i] = START_PARTICLE_FX_LOOPED_ON_ENTITY("scr_ch_finale_thermal_burn", oiLocalThermiteTarget[i], vThermiteLocalSparkOffset[i], <<0.0, 0.0, 0.0>>)
									
						CDEBUG1LN(DEBUG_MISSION, "[THERMITE] UPDATE_LOCAL_THERMITE_EFFECTS Playing thermite drip effect on minigame object locally. Placed by Ordered Participant: ", i)
					ENDIF
				ENDIF
			ENDIF
			
			IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalDrip[i])
			AND DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalSpark[i])
				CLEAR_BIT(iThermiteLocalBitset[i], THERMITE_LOCAL_BITSET_CREATE_LOCAL_THERMITE_PTFX)	
				SET_BIT(iThermiteLocalBitset[i], THERMITE_LOCAL_BITSET_IS_THERMITE_BURNING)
				iThermiteLocalDripTimer[i] = 0
			ENDIF
		ELSE
			//Also update spark die off effect here if running locally.
			IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalSpark[i])
				IF IS_BIT_SET(iThermiteLocalBitset[i], THERMITE_LOCAL_BITSET_START_LOCAL_SPARK_DIE_OFF_EVO)
					IF GET_GAME_TIMER() - iThermiteLocalSparkTimer[i] < (THERMAL_CHARGE_DURATION - 10000) //2 seconds
						FLOAT fEvoRatio
						fEvoRatio = TO_FLOAT(GET_GAME_TIMER() - iThermiteLocalSparkTimer[i] - (THERMAL_CHARGE_DURATION - 10000)) / 2000.0
													
						IF fEvoRatio > 1.0
							fEvoRatio = 1.0
						ENDIF
						
						SET_PARTICLE_FX_LOOPED_EVOLUTION(ptfxThermiteLocalSpark[i], "DieOff", fEvoRatio)
					
					ELSE
					
						IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalSpark[i])
							STOP_PARTICLE_FX_LOOPED(ptfxThermiteLocalSpark[i])
						ENDIF
						
						iThermiteLocalSparkTimer[i] = 0
						CLEAR_BIT(iThermiteLocalBitset[i], THERMITE_LOCAL_BITSET_START_LOCAL_SPARK_DIE_OFF_EVO)
						CLEAR_BIT(iThermiteLocalBitset[i], THERMITE_LOCAL_BITSET_IS_ANY_THERMITE_PROCESSING)
						
						IF IS_BIT_SET(iThermiteLocalBitset[i], THERMITE_LOCAL_BITSET_IS_THERMITE_BURNING)
							CLEAR_BIT(iThermiteLocalBitset[i], THERMITE_LOCAL_BITSET_IS_THERMITE_BURNING)
						ENDIF
					ENDIF
				ELSE //Failsafe to end the local ptfx after time if still running.
					IF iThermiteLocalSparkTimer[i] != 0
					AND GET_GAME_TIMER() - iThermiteLocalSparkTimer[i] > (THERMAL_CHARGE_DURATION + 1000)
						iThermiteLocalSparkTimer[i] = GET_GAME_TIMER()
						SET_BIT(iThermiteLocalBitset[i], THERMITE_LOCAL_BITSET_START_LOCAL_SPARK_DIE_OFF_EVO)
						CDEBUG1LN(DEBUG_MISSION, "[THERMITE] UPDATE_LOCAL_THERMITE_EFFECTS Setting THERMITE_LOCAL_BITSET_START_LOCAL_SPARK_DIE_OFF_EVO from failsafe timer. Placed by Ordered Participant: ", i)
					ENDIF
				ENDIF
			ENDIF
		ENDIF
		
		//Update drip die off effect here if running locally.
		IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalDrip[i])
			IF iThermiteLocalDripTimer[i] = 0
				IF NOT IS_BIT_SET(iThermiteLocalBitset[i], THERMITE_LOCAL_BITSET_START_LOCAL_SPARK_DIE_OFF_EVO) //Don't modify the effect if the thermite is currently actively burning (i.e. the door hasn't unlocked yet).
					iThermiteLocalDripTimer[i] = GET_GAME_TIMER()
					
					CDEBUG1LN(DEBUG_MISSION, "[THERMITE] UPDATE_LOCAL_THERMITE_EFFECTS Starting local drip effect timer. Placed by Ordered Participant: ", i)
				ENDIF
			ELSE
				//Have the effect die down over time: once the evo reaches 1.0 we no longer need it.
				FLOAT fEvoRatio = TO_FLOAT(GET_GAME_TIMER() - iThermiteLocalDripTimer[i]) / 4000
				
				IF fEvoRatio > 1.0
					fEvoRatio = 1.0
				ENDIF
				
				SET_PARTICLE_FX_LOOPED_EVOLUTION(ptfxThermiteLocalDrip[i], "DIE_OFF", fEvoRatio)
				
				IF fEvoRatio = 1.0
					STOP_PARTICLE_FX_LOOPED(ptfxThermiteLocalDrip[i])
					
					CDEBUG1LN(DEBUG_MISSION, "[THERMITE] UPDATE_LOCAL_THERMITE_EFFECTS Local Drip effect has been stopped. fEvoRatio = ", fEvoRatio, " Placed by Ordered Participant: ", i)
				ENDIF
			ENDIF
		ENDIF
	ENDREPEAT

ENDPROC

///2174654 - Handles the dying off of the thermite drip effect: this effect is triggered within the thermite rule but carries on after the rule has finished, so needs to be cleaned up separately.
PROC UPDATE_THERMITE_DRIP_EFFECT()
	CONST_INT THERMITE_PTFX_DIE_OFF_DURATION 	4000	
	
	//This is for the old networked only version of the thermite ptfx. Local implementation is in UPDATE_LOCAL_THERMITE_EFFECTS().
	IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermite[THERMITE_DRIP_EFFECT_INDEX])
		IF iThermiteSmokeEffectTimer = 0
			IF NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_IS_THERMITE_BURNING) //Don't modify the effect if the thermite is currently actively burning (i.e. the door hasn't unlocked yet).
				iThermiteSmokeEffectTimer = GET_GAME_TIMER()
				
				CDEBUG1LN(DEBUG_MISSION, "[THERMITE] [RCC MISSION] [UPDATE_THERMITE_DRIP_EFFECT] Starting drip effect timer.")
			ENDIF
		ELSE
			//Grab the open ratio of the door: if any player opens the door then stop the effect immediately otherwise it'll look like it's floating mid-air.
			FLOAT fDoorOpenRatio = 0.0
			INT iLastThermiteDoorHash = -1
		
			IF iLastThermiteDoorHash != -1
				fDoorOpenRatio = DOOR_SYSTEM_GET_OPEN_RATIO(iLastThermiteDoorHash)
			ENDIF
		
			//Have the effect die down over time: once the evo reaches 1.0 we no longer need it.
			FLOAT fEvoRatio = TO_FLOAT(GET_GAME_TIMER() - iThermiteSmokeEffectTimer) / THERMITE_PTFX_DIE_OFF_DURATION
			
			IF fEvoRatio > 1.0
				fEvoRatio = 1.0
			ENDIF
			
			//If the door was opened then force the evo to zero so the drips die off quickly.
			IF ABSF(fDoorOpenRatio) > 0.02
				fEvoRatio = 0.0
			ENDIF
			
			SET_PARTICLE_FX_LOOPED_EVOLUTION(ptfxThermite[THERMITE_DRIP_EFFECT_INDEX], "DIE_OFF", fEvoRatio)
			
			IF fEvoRatio = 1.0
			OR ABSF(fDoorOpenRatio) > 0.02
				STOP_PARTICLE_FX_LOOPED(ptfxThermite[THERMITE_DRIP_EFFECT_INDEX])
				
				CDEBUG1LN(DEBUG_MISSION, "[THERMITE] [RCC MISSION] [UPDATE_THERMITE_DRIP_EFFECT] Drip effect has been stopped. fEvoRatio = ", fEvoRatio, " fDoorOpenRatio = ", fDoorOpenRatio)
			ENDIF
		ENDIF
	ENDIF
	
ENDPROC

/// PURPOSE:
///    Checks if another player is potentially occupying a given position.
/// PARAMS:
///    vPos - The position to check.
///    fRadius - If the player is within this radius around the position then they are considered occupying it.
FUNC BOOL IS_ANOTHER_PLAYER_BLOCKING_THERMITE_LOCATION(INT iObj, OBJECT_INDEX obj, FLOAT fRadius, BOOL bIsKeypadObject = FALSE, BOOL bIsPlayerInKeypadRange = FALSE)
	VECTOR vObjPos = GET_ENTITY_COORDS(obj)
	VECTOR vObjOffset1 = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(obj, <<-0.3, 0.0, 0.0>>) + <<0.0, 0.0, 2.0>>
	VECTOR vObjOffset2 = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(obj, <<-0.3, -1.25, 0.0>>) + <<0.0, 0.0, -1.5>>
	FLOAT fLocalPlayerSquaredDistFromObj = VDIST2(GET_ENTITY_COORDS(LocalPlayerPed), vObjPos)
	
	IF bIsKeypadObject
		
		IF bIsPlayerInKeypadRange
			IF NOT IS_BIT_SET(iThermiteKeypadInRangeBS, iObj)
				SET_BIT(iThermiteKeypadInRangeBS, iObj)
			ENDIF
		ELSE
			IF IS_BIT_SET(iThermiteKeypadInRangeBS, iObj)
				CLEAR_BIT(iThermiteKeypadInRangeBS, iObj)
			ENDIF
		ENDIF
	ENDIF
	
	INT iPartsChecked = 0
	INT iPartLoop
	PRINTLN("[PLAYER_LOOP] - IS_ANOTHER_PLAYER_BLOCKING_THERMITE_LOCATION")
	FOR iPartLoop = 0 TO (GET_MAXIMUM_PLAYERS_ON_MISSION() - 1)
		
		IF iPartLoop = iLocalPart
			RELOOP
		ENDIF
		
		PARTICIPANT_INDEX currentParticipant = INT_TO_PARTICIPANTINDEX(iPartLoop)
		
		IF NOT NETWORK_IS_PARTICIPANT_ACTIVE(currentParticipant)	
			RELOOP
		ENDIF
		
		IF IS_PARTICIPANT_A_SPECTATOR(iPartLoop)
			RELOOP
		ENDIF
		
		PLAYER_INDEX currentPlayer = NETWORK_GET_PLAYER_INDEX(currentParticipant)
	
		IF IS_NET_PLAYER_OK(currentPlayer)
			PED_INDEX partPed = GET_PLAYER_PED(currentPlayer)
			VECTOR vPedPos = GET_ENTITY_COORDS(partPed)
			FLOAT fSquaredDistFromPos = VDIST2(vPedPos, vObjPos)
			
			IF NOT bIsKeypadObject
				IF fSquaredDistFromPos < (fRadius * fRadius)
				AND fSquaredDistFromPos < fLocalPlayerSquaredDistFromObj
				AND IS_ENTITY_IN_ANGLED_AREA(partPed, vObjOffset1, vObjOffset2, 0.75)
					PRINTLN("[THERMITE] [RCC MISSION] [IS_ANOTHER_PLAYER_BLOCKING_POSITION] Player ", iPartLoop, " is blocking position ", vObjPos, " squared distance = ", fSquaredDistFromPos)
					
					RETURN TRUE
				ENDIF
			ELSE
				IF (bIsPlayerInKeypadRange OR IS_BIT_SET(MC_playerBD_1[iLocalPart].iKeypadThermiteInRangeBS, iObj))
				AND (IS_PLAYER_REQUIRED_DIST_TO_INTERACT_WITH_KEYPAD(partPed, obj) OR IS_BIT_SET(MC_playerBD_1[iPartLoop].iKeypadThermiteInRangeBS, iObj))
					PRINTLN("[THERMITE] [RCC MISSION] [IS_ANOTHER_PLAYER_BLOCKING_POSITION] Player ", iPartLoop, " is blocking position ", vObjPos, " squared distance = ", fSquaredDistFromPos)
					
					RETURN TRUE
				ENDIF
			ENDIF
		ENDIF
			
		iPartsChecked ++
	
		IF iPartsChecked >= MC_serverBD.iTotalNumPart - 1
			BREAKLOOP
		ENDIF
			
	ENDFOR
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_SAFE_TO_START_THERMITE()
	IF NOT IS_PED_PERFORMING_MELEE_ACTION(LocalPlayerPed)
	AND NOT IS_PED_RAGDOLL(LocalPlayerPed)
	AND NOT IS_PLAYER_CLIMBING(LocalPlayer)
	AND NOT IS_PED_FALLING(LocalPlayerPed)
	AND NOT IS_ENTITY_IN_AIR(LocalPlayerPed)
	AND NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed, TRUE)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_PLAYER_CLOSE_ENOUGH_TO_THERMITE_TRIGGER(STRING strThermiteAnimDict, STRING strThermiteClip)
	VECTOR vInitialRot = GET_ANIM_INITIAL_OFFSET_ROTATION(strThermiteAnimDict, strThermiteClip, vThermitePlaybackPos, <<0.0, 0.0, fObjRot>>)
	FLOAT fDistFromAnimStart = VDIST(GET_ENTITY_COORDS(LocalPlayerPed, FALSE), vThermiteGotoPoint + <<0.0, 0.0, 1.0>>)
	FLOAT fDistFromAnimRoot = VDIST(GET_ENTITY_COORDS(LocalPlayerPed, FALSE), vThermitePlaybackPos)
	FLOAT fDistBetweenGotoAndAnimRoot = VDIST(vThermitePlaybackPos, vThermiteGotoPoint + <<0.0, 0.0, 1.0>>)
	FLOAT fHeadingDiffFromAnimStart = ABSF(GET_ENTITY_HEADING(LocalPlayerPed) - vInitialRot.z)
	
	IF fHeadingDiffFromAnimStart > 180.0
		fHeadingDiffFromAnimStart -= 360.0
	ENDIF
	
	CDEBUG1LN(DEBUG_MISSION, "[THERMITE] - [RCC MISSION] IS_PLAYER_CLOSE_ENOUGH_TO_THERMITE_TRIGGER fDistFromAnimStart = ", fDistFromAnimStart, 
			  " fHeadingDiffFromAnimStart = ", fHeadingDiffFromAnimStart, 
			  " fDistBetweenGotoAndAnimRoot = ", fDistBetweenGotoAndAnimRoot,
			  " fDistFromAnimRoot = ", fDistFromAnimRoot)
	
	//2200153 - Updated the 'close enough' check so if the player would have to walk backwards to the anim trigger point we just start the anim instead.
	IF fDistFromAnimStart < 0.3
	OR (fDistFromAnimRoot < fDistBetweenGotoAndAnimRoot AND fDistFromAnimStart < 0.7)
		IF ABSF(fHeadingDiffFromAnimStart) < 120.0
			CDEBUG1LN(DEBUG_MISSION, "[THERMITE] - [RCC MISSION] Player close enough to thermite anim start.")
			
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_PLAYER_SECONDARY_ANIM_COMPLETE(STRING sDict, STRING sAnim)
	IF NOT IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sDict, sAnim)
		RETURN TRUE
	ENDIF
	
	RETURN GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed, sDict, sAnim) > 0.98
ENDFUNC

FUNC BOOL PLAY_SECONDARY_ANIM_ON_PLAYER(STRING sDict, STRING sAnim, STRING sFilter, BOOL bLooping = FALSE)
	ANIM_DATA sAnimDataNone
	ANIM_DATA sAnimDataBlend
	
	sAnimDataBlend.type = APT_SINGLE_ANIM
	sAnimDataBlend.dictionary0 = sDict
	sAnimDataBlend.anim0 = sAnim
	sAnimDataBlend.phase0 = 0.0
	sAnimDataBlend.rate0 = 1.0
	sAnimDataBlend.filter = GET_HASH_KEY(sFilter)
	
	INT iAnimFlags = 0
	iAnimFlags += ENUM_TO_INT(AF_SECONDARY)
	iAnimFlags += ENUM_TO_INT(AF_TAG_SYNC_CONTINUOUS)
	iAnimFlags += ENUM_TO_INT(AF_BLENDOUT_WRT_LAST_FRAME)
	
	IF bLooping
		iAnimFlags += ENUM_TO_INT(AF_LOOPING)
	ENDIF
	
	iAnimFlags += ENUM_TO_INT(AF_UPPERBODY)
	sAnimDataBlend.flags = INT_TO_ENUM(ANIMATION_FLAGS, iAnimFlags)
	
	IF GET_SCRIPT_TASK_STATUS(LocalPlayerPed, SCRIPT_TASK_PLAY_ANIM) != WAITING_TO_START_TASK
	AND NOT IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sDict, sAnim)
		PRINTLN("[SecondaryAnim] Player starting secondary anim: ", sDict, " / ", sAnim, " || Filter: ", sFilter, " / bLooping: ", bLooping)
		TASK_SCRIPTED_ANIMATION(LocalPlayerPed, sAnimDataBlend, sAnimDataNone, sAnimDataNone, SLOW_BLEND_DURATION, SLOW_BLEND_DURATION)
		FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
	ENDIF
	
	RETURN IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sDict, sAnim)
ENDFUNC

PROC UPDATE_THERMITE_COVER_EYES_ANIM(OBJECT_INDEX objMinigame)
	IF iHackProgress >= THERMITE_STATE_DO_BAG_SWAP
	AND HAS_ANIM_DICT_LOADED("anim@heists@ornate_bank@thermal_charge")
		BOOL bForcedAnimUpdateThisFrame = FALSE
	
		IF IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_IS_COVER_EYES_ANIM_PLAYING)
			VECTOR vPlayerPos = GET_ENTITY_COORDS(LocalPlayerPed)
			VECTOR vDoorPos = GET_ENTITY_COORDS(objMinigame)
			FLOAT fDistFromObject = VDIST(GET_ENTITY_COORDS(LocalPlayerPed), GET_ENTITY_COORDS(objMinigame))
			FLOAT fHeadingToObject = GET_HEADING_FROM_VECTOR_2D(vDoorPos.x - vPlayerPos.x, vDoorPos.y - vPlayerPos.y)
			FLOAT fPlayerHeading = GET_ENTITY_HEADING(LocalPlayerPed)
			FLOAT fHeadingDiff = ABSF(fHeadingToObject - fPlayerHeading)
	
			IF fHeadingDiff > 180.0
				fHeadingDiff = ABSF(fHeadingDiff - 360.0)
			ENDIF
			
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_AIM)
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_ATTACK)
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_ATTACK2)
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_MELEE_ATTACK_ALTERNATE)
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_RELOAD)
			
			IF fDistFromObject > 2.5
			OR (fHeadingDiff > 135.0 AND fDistFromObject > 0.8)
			OR (fHeadingDiff > 165.0 AND fDistFromObject > 0.4)
			OR IS_CUTSCENE_PLAYING() //fix for B*2170948
			OR (iHackProgress = THERMITE_STATE_WAIT_FOR_EXPLOSION AND GET_GAME_TIMER() - iSafetyTimer >= THERMAL_CHARGE_DURATION - 500)
			OR iHackProgress = THERMITE_STATE_FAIL_CLEANUP
				IF NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_FORCED_ANIM_UPDATE_LAST_FRAME)
					CDEBUG1LN(DEBUG_MISSION, "[THERMITE] [RCC MISSION] [PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE] Stopping cover eyes anim: fDistFromObject = ", fDistFromObject,
							 " fHeadingToObject = ", fHeadingToObject, " fPlayerHeading = ", fPlayerHeading, " timer = ", GET_GAME_TIMER() - iSafetyTimer)
				
					ANIM_DATA sAnimDataNone
					ANIM_DATA sAnimDataBlend
					INT iAnimFlags
					sAnimDataBlend.type = APT_SINGLE_ANIM
					sAnimDataBlend.anim0 = "cover_eyes_exit"
					sAnimDataBlend.dictionary0 = "anim@heists@ornate_bank@thermal_charge"
					sAnimDataBlend.phase0 = 0.0
					sAnimDataBlend.rate0 = 1.0
					sAnimDataBlend.filter = GET_HASH_KEY("BONEMASK_HEAD_NECK_AND_L_ARM")
					iAnimFlags = 0
					iAnimFlags += ENUM_TO_INT(AF_SECONDARY)
					iAnimFlags += ENUM_TO_INT(AF_UPPERBODY)
					sAnimDataBlend.flags = INT_TO_ENUM(ANIMATION_FLAGS, iAnimFlags)
					TASK_SCRIPTED_ANIMATION(LocalPlayerPed, sAnimDataBlend, sAnimDataNone, sAnimDataNone, DEFAULT, DEFAULT)
					FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
					CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_IS_COVER_EYES_ANIM_PLAYING)
					CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_IS_COVER_EYES_INTRO_PLAYING)
					iTimeStoppedCoverEyesAnim = GET_GAME_TIMER()
					bForcedAnimUpdateThisFrame = TRUE
				ENDIF
			ELSE
				IF IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_IS_COVER_EYES_INTRO_PLAYING)
					BOOL bAnimPlaying = IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, "anim@heists@ornate_bank@thermal_charge", "cover_eyes_intro")
					IF (bAnimPlaying AND GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed, "anim@heists@ornate_bank@thermal_charge", "cover_eyes_intro") > 0.98)
					OR NOT bAnimPlaying
						ANIM_DATA sAnimDataNone
						ANIM_DATA sAnimDataBlend
						INT iAnimFlags
						sAnimDataBlend.type = APT_SINGLE_ANIM
						sAnimDataBlend.anim0 = "cover_eyes_loop"
						sAnimDataBlend.dictionary0 = "anim@heists@ornate_bank@thermal_charge"
						sAnimDataBlend.phase0 = 0.0
						sAnimDataBlend.rate0 = 1.0
						sAnimDataBlend.filter = GET_HASH_KEY("BONEMASK_HEAD_NECK_AND_L_ARM")
						iAnimFlags = 0
						iAnimFlags += ENUM_TO_INT(AF_SECONDARY)
						iAnimFlags += ENUM_TO_INT(AF_LOOPING)
						iAnimFlags += ENUM_TO_INT(AF_UPPERBODY)
						sAnimDataBlend.flags = INT_TO_ENUM(ANIMATION_FLAGS, iAnimFlags)
						TASK_SCRIPTED_ANIMATION(LocalPlayerPed, sAnimDataBlend, sAnimDataNone, sAnimDataNone, DEFAULT, DEFAULT)
						FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
						CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_IS_COVER_EYES_INTRO_PLAYING)
						bForcedAnimUpdateThisFrame = TRUE
						
						CDEBUG1LN(DEBUG_MISSION, "[THERMITE] [PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE] Blending from intro to loop.")
					ENDIF
				ENDIF
			ENDIF
		ELSE
			//Give the player's weapon back as soon as the cover eyes anim has ended.
			IF iTimeStoppedCoverEyesAnim != 0
				DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_AIM)
				DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_ATTACK)
				DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_ATTACK2)
				DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_MELEE_ATTACK_ALTERNATE)
				DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_RELOAD)
			
				IF GET_GAME_TIMER() - iTimeStoppedCoverEyesAnim >= 700
					IF eWeaponBeforeMinigame != WEAPONTYPE_UNARMED
					AND HAS_PED_GOT_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
						WEAPON_TYPE eCurrentWeapon
						GET_CURRENT_PED_WEAPON(LocalPlayerPed, eCurrentWeapon)
					
						CDEBUG1LN(DEBUG_MISSION, "[THERMITE] [RCC MISSION] [PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE] Giving weapon back to player. ")
					
						//Only switch weapons if the player is unarmed, if they switched weapons before the anim ended then let them keep that weapon.
						IF eCurrentWeapon = WEAPONTYPE_UNARMED
							SET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
						ENDIF
						
						eWeaponBeforeMinigame = WEAPONTYPE_UNARMED
					ENDIF
					
					iTimeWeaponReturnedAfterThermite = GET_GAME_TIMER()
					iTimeStoppedCoverEyesAnim = 0
				ENDIF
			ELSE
				//2239913 - Have the player's arm go back up if they turn around back towards the thermite.
				IF (iHackProgress = THERMITE_STATE_WAIT_FOR_EXPLOSION OR iHackProgress = THERMITE_STATE_DO_DOOR_SWAP)
				AND (GET_GAME_TIMER() - iSafetyTimer < THERMAL_CHARGE_DURATION - 500)
				AND (GET_GAME_TIMER() - iTimeWeaponReturnedAfterThermite > 800)
				AND NOT IS_CUTSCENE_PLAYING()
				AND NOT IS_PLAYER_FREE_AIMING(LocalPlayer)
				AND NOT IS_PED_RELOADING(LocalPlayerPed)
					VECTOR vPlayerPos = GET_ENTITY_COORDS(LocalPlayerPed)
					VECTOR vDoorPos = GET_ENTITY_COORDS(objMinigame)
					FLOAT fDistFromObject = VDIST(GET_ENTITY_COORDS(LocalPlayerPed), GET_ENTITY_COORDS(objMinigame))
					FLOAT fHeadingToObject = GET_HEADING_FROM_VECTOR_2D(vDoorPos.x - vPlayerPos.x, vDoorPos.y - vPlayerPos.y)
					FLOAT fPlayerHeading = GET_ENTITY_HEADING(LocalPlayerPed)
					FLOAT fHeadingDiff = ABSF(fHeadingToObject - fPlayerHeading)
			
					IF fHeadingDiff > 180.0
						fHeadingDiff = ABSF(fHeadingDiff - 360.0)
					ENDIF
					
					IF fDistFromObject <= 2.0
					AND fHeadingDiff < 90.0
						ANIM_DATA sAnimDataNone
						ANIM_DATA sAnimDataBlend
						INT iAnimFlags
						sAnimDataBlend.type = APT_SINGLE_ANIM
						sAnimDataBlend.anim0 = "cover_eyes_intro"
						sAnimDataBlend.dictionary0 = "anim@heists@ornate_bank@thermal_charge"
						sAnimDataBlend.phase0 = 0.0
						sAnimDataBlend.rate0 = 1.0
						sAnimDataBlend.filter = GET_HASH_KEY("BONEMASK_HEAD_NECK_AND_L_ARM")
						iAnimFlags = 0
						iAnimFlags += ENUM_TO_INT(AF_SECONDARY)
						iAnimFlags += ENUM_TO_INT(AF_HOLD_LAST_FRAME)
						iAnimFlags += ENUM_TO_INT(AF_UPPERBODY)
						sAnimDataBlend.flags = INT_TO_ENUM(ANIMATION_FLAGS, iAnimFlags)
						TASK_SCRIPTED_ANIMATION(LocalPlayerPed, sAnimDataBlend, sAnimDataNone, sAnimDataNone, DEFAULT, DEFAULT)
						//FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
						iTimeStoppedCoverEyesAnim = 0
						SET_BIT(iThermiteBitset, THERMITE_BITSET_IS_COVER_EYES_ANIM_PLAYING)
						SET_BIT(iThermiteBitset, THERMITE_BITSET_IS_COVER_EYES_INTRO_PLAYING)
						
						CDEBUG1LN(DEBUG_MISSION, "[THERMITE] [PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE] Restarting cover eyes anim: fDistFromObject = ", fDistFromObject,
						 		  " fHeadingToObject = ", fHeadingToObject, " fPlayerHeading = ", fPlayerHeading)
					ENDIF
				ENDIF
			ENDIF
		ENDIF
		
		//2242031 - Keep track of whether we called FORCE_PED_AI_AND_ANIMATION_UPDATE, in case the next frame a different state
		//tries to call it again.
		IF bForcedAnimUpdateThisFrame
			SET_BIT(iThermiteBitset, THERMITE_BITSET_FORCED_ANIM_UPDATE_LAST_FRAME)
		ELSE
			IF IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_FORCED_ANIM_UPDATE_LAST_FRAME)
				CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_FORCED_ANIM_UPDATE_LAST_FRAME)
			ENDIF
		ENDIF
	ENDIF
ENDPROC

/// PURPOSE:
///    Handles the creation of the main thermite synched scene: this is in a second function as there are 
///    multiple moments during the thermite minigame where it could be safe to start the anim.
PROC START_THERMITE_SYNCHRONIZED_SCENE(STRING strAnimDict, OBJECT_INDEX objMinigame, BOOL bIsKeypadObject = FALSE)
	
	STRING sAnimClip = "thermal_charge"
	IF bIsKeypadObject
		IF IS_PED_WEARING_HIGH_HEELS(LocalPlayerPed)
			sAnimClip = "thermal_charge_female_female"
		ELSE
			sAnimClip = "thermal_charge_male_male"
		ENDIF
	ENDIF
	
	STOP_SYNC_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
		
	MC_playerBD[iPartToUse].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(vThermitePlaybackPos, <<0,0, GET_ENTITY_HEADING(objMinigame)>>, EULER_YXZ, TRUE)
	NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID, strAnimDict, sAnimClip, 
										  1.25, WALK_BLEND_OUT, 
										  SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON | SYNCED_SCENE_ABORT_ON_DEATH, 
										  RBF_PLAYER_IMPACT, 1.25)
	
	//2185876 - Play different bag anims depending on what outfit the player is wearing.
	IF IS_PED_WEARING_HIGH_HEELS(LocalPlayerPed)
		IF bIsKeypadObject
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), MC_playerBD[iPartToUse].iSynchSceneID, 
												 strAnimDict, "thermal_charge_female_p_m_bag_var22_arm_s", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
												 
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[1]), MC_playerBD[iPartToUse].iSynchSceneID, 
											 strAnimDict, "thermal_charge_female_hei_prop_heist_thermite", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
												 
		ELSE
			IF SHOULD_USE_ARMOUR_BAG_ANIMS()
				NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), MC_playerBD[iPartToUse].iSynchSceneID, 
												 strAnimDict, "bag_thermal_charge", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
			ELSE
				NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), MC_playerBD[iPartToUse].iSynchSceneID, 
												 strAnimDict, "bag_thermal_charge_no_armour", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
			ENDIF
		ENDIF
	ELSE
		IF bIsKeypadObject
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), MC_playerBD[iPartToUse].iSynchSceneID, 
											 strAnimDict, "thermal_charge_male_p_m_bag_var22_arm_s", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
											 
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[1]), MC_playerBD[iPartToUse].iSynchSceneID, 
											 strAnimDict, "thermal_charge_male_hei_prop_heist_thermite", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
											 
		ELIF SHOULD_USE_SUIT_BAG_ANIMS()
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), MC_playerBD[iPartToUse].iSynchSceneID, 
											 strAnimDict, "bag_thermal_charge_suit", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
		ELIF SHOULD_USE_ARMOUR_BAG_ANIMS()
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), MC_playerBD[iPartToUse].iSynchSceneID, 
											 strAnimDict, "bag_thermal_charge", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
		ELSE
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), MC_playerBD[iPartToUse].iSynchSceneID, 
											 strAnimDict, "bag_thermal_charge_no_armour", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
		ENDIF
	ENDIF
	
	IF NOT bIsKeypadObject
		ATTACH_ENTITY_TO_ENTITY(NET_TO_OBJ(niMinigameObjects[1]), LocalPlayerPed, GET_PED_BONE_INDEX(LocalPlayerPed, BONETAG_PH_R_HAND), 
								<<0.0, 0.0, 0.0>>, <<0.0, 0.0, 0.0>>)
	ENDIF
	
	NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
	
	FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(NET_TO_OBJ(niMinigameObjects[0]))
	iThermiteBagStage = THERMITE_BAG_STAGE_PLAYERS_BAG_VISIBLE //This kicks off the checks for making the animated bag visible at the right time.
	iThermiteBagReturnStage = THERMITE_BAG_RETURN_STAGE_WAITING_FOR_ANIM //This kicks off the checks for returning the component bag near the end of the anim.
	
	CDEBUG1LN(DEBUG_MISSION, "[THERMITE] - [RCC MISSION] Starting thermite scene, vThermitePlaybackPos = ", vThermitePlaybackPos)
ENDPROC

/// PURPOSE:
///    Handles the swap from the animated bag back to the player's component bag that occurs near the end of the thermite anim.
///    This has been separated from the main thermite state logic for bug 2215313.
PROC UPDATE_THERMITE_BAG_RETURN()
	IF iThermiteBagReturnStage = THERMITE_BAG_RETURN_STAGE_WAITING_FOR_ANIM
		PRELOAD_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
		
		//Give back the bag component, this may take a few frames so wait until the next stage before removing the bag object.
		IF (IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
		AND GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) >= 0.71)
		OR (NOT IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) AND CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 1000))
		OR IS_CUTSCENE_PLAYING() //If the fail cutscene kicks in just reset the bag immediately.
			APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
			RELEASE_PRELOADED_MP_HEIST_OUTFIT(LocalPlayerPed)
			
			CDEBUG1LN(DEBUG_MISSION, "[THERMITE] UPDATE_THERMITE_BAG_RETURN - bringing back component bag.")
			iThermiteBagFadeTimer = GET_GAME_TIMER()
			iThermiteBagReturnStage = THERMITE_BAG_RETURN_STAGE_WAITING_FOR_COMPONENT_BAG	
		ENDIF
	ELIF iThermiteBagReturnStage = THERMITE_BAG_RETURN_STAGE_WAITING_FOR_COMPONENT_BAG
		IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)
			INT iTimeDiff = GET_GAME_TIMER() - iThermiteBagFadeTimer
			
			IF iTimeDiff > 350
				iTimeDiff = 350
			ENDIF
			
			INT iBagAlpha = ROUND(255.0 - ((TO_FLOAT(iTimeDiff) / 350.0) * 255.0))
		
			IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[0]))
				SET_ENTITY_ALPHA(NET_TO_OBJ(niMinigameObjects[0]), iBagAlpha, FALSE)
			ENDIF
		
			IF iTimeDiff >= 350
			OR IS_CUTSCENE_PLAYING()
				CDEBUG1LN(DEBUG_MISSION, "[THERMITE] UPDATE_THERMITE_BAG_RETURN - hiding animated bag.")
				SET_ENTITY_ALPHA(NET_TO_OBJ(niMinigameObjects[0]), 0, FALSE)
			
				//No longer deleting the bag in normal playthrough as this can cause synching issues with the bag on remote machines.
				//If the fail cutscene kicked in then delete the bag immediately.
				IF IS_CUTSCENE_PLAYING()
					CDEBUG1LN(DEBUG_MISSION, "[THERMITE] UPDATE_THERMITE_BAG_RETURN - mocap triggered, deleting bag object.")
					DELETE_BAG_OBJECT()	
				ENDIF

				iThermiteBagReturnStage = THERMITE_BAG_RETURN_STAGE_SWAP_COMPLETE
			ENDIF
		ENDIF
	ENDIF
ENDPROC

/// PURPOSE: Manage blowing up doors with thermite.
PROC PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE(OBJECT_INDEX tempObj, INT iobj, BOOL bIsKeypadObject = FALSE)
	//If the player is wearing heels we need to use a different set of anims for the main scene.
	
	TEXT_LABEL_63 strAnimDict
	TEXT_LABEL_63 strAnimClip = "thermal_charge"
	
	IF bIsKeypadObject
		strAnimClip = "thermal_charge_male_male"
		strAnimDict = "anim_heist@hs3f@ig13_thermal_charge@thermal_charge@male@"
	ELSE
		strAnimDict = "anim@heists@ornate_bank@thermal_charge"
	ENDIF
	
	IF IS_PED_WEARING_HIGH_HEELS(LocalPlayerPed)
		IF bIsKeypadObject
			strAnimClip = "thermal_charge_female_female"
			strAnimDict = "anim_heist@hs3f@ig13_thermal_charge@thermal_charge@female@"
		ELSE
			strAnimDict = "anim@heists@ornate_bank@thermal_charge_heels"
		ENDIF
	ENDIF
	
	VECTOR vAACoordOb 
	VECTOR vAACoordPro
	VECTOR vThermalChargeAAOffset = <<0.0, -2.8, 0.0>>
	vAACoordOb = GET_ENTITY_COORDS(tempObj)
	vAACoordOb.z = vAACoordOb.z + 2.0
	
	vAACoordPro = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,vThermalChargeAAOffset)
	vAACoordPro.z = vAACoordPro.z - 1.5
	
	vGoToPoint = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,vGoToPointOffset)

	IF MC_playerBD[iPartToUse].iObjNear = -1
		IF IS_ENTITY_IN_ANGLED_AREA( LocalPlayerPed, vAACoordOb, vAACoordPro, 3.000000, TRUE)
			SET_OBJ_NEAR(iObj)
		ENDIF
	ENDIF
	
	VECTOR vInitialRot
	FLOAT fGroundZTemp
	INT iPrevHackProgress = iHackProgress

	#IF IS_DEBUG_BUILD
		UPDATE_THERMITE_DEBUG(tempObj)
	#ENDIF

	//2200153 - The bag synched scene might start early, therefore we need to perform the timing checks for making the bag visible outside of the main stage checks.
	IF iThermiteBagStage = THERMITE_BAG_STAGE_PLAYERS_BAG_VISIBLE
		IF (IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) AND GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) >= 0.05)
		OR (NOT IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) AND CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 500))
			REMOVE_PLAYER_BAG()
			iThermiteBagStage = THERMITE_BAG_STAGE_OBJECT_BAG_INVISIBLE
		ENDIF
	ELIF iThermiteBagStage = THERMITE_BAG_STAGE_OBJECT_BAG_INVISIBLE
		//Do the bag swap once the scene is playing and the component bag is gone.
		IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)	
			SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[0]), TRUE)
			SET_ENTITY_ALPHA(NET_TO_OBJ(niMinigameObjects[0]), 255, FALSE)
			iThermiteBagStage = THERMITE_BAG_STAGE_OBJECT_BAG_VISIBLE
		ENDIF
	ENDIF
	
	INT iLocalOrderedPart = GET_ORDERED_PARTICIPANT_NUMBER(iLocalPart)

	IF MC_playerBD[iPartToUse].iObjHacked = -1
		IF MC_serverBD.iObjHackPart[iobj] = -1
			IF MC_playerBD[iPartToUse].iObjHacking = -1
				IF bPlayerToUseOK
					REQUEST_THERMITE_ASSETS(bIsKeypadObject)
				
					//2191877 - Special case: if the player already planted thermite but died before it finished then on the restart jump straight to the relevant section.
					IF ((DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermite[THERMITE_SPARK_EFFECT_INDEX]) AND IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_IS_THERMITE_BURNING))
					OR (DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalSpark[iLocalOrderedPart]) AND IS_BIT_SET(iThermiteLocalBitset[iLocalOrderedPart], THERMITE_LOCAL_BITSET_IS_THERMITE_BURNING)))
					AND HAVE_THERMITE_ASSETS_LOADED(bIsKeypadObject)
						SET_OBJECT_HACKING(iObj)
						CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset, MC_playerBD[iPartToUse].iObjHacking)
						RESET_NET_TIMER(tdHackTimer)
						iHackLimitTimer = 0
						iHackProgress = THERMITE_STATE_DO_DOOR_SWAP
						CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_IS_COVER_EYES_ANIM_PLAYING)
						CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_HAS_DOOR_SOUND_TRIGGERED)
						PRINTLN("[THERMITE] [RCC MISSION] PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE - Demolitions player died while waiting for thermite to finish, jumping to stage ", iHackProgress)
					ENDIF
				
					IF GET_DISTANCE_BETWEEN_ENTITIES(LocalPlayerPed,tempObj) < 6.0
						
						DRAW_DEBUG_CROSS(vGoToPoint,0.5,0,0,255,255)
						
						IF IS_ENTITY_IN_ANGLED_AREA( LocalPlayerPed, vAACoordOb, vAACoordPro, 3.000000)
							IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
								BOOL bCanInteractWithKeypad = TRUE
			
								IF bIsKeypadObject
									bCanInteractWithKeypad = IS_PLAYER_REQUIRED_DIST_TO_INTERACT_WITH_KEYPAD(LocalPlayerPed, tempObj)
								ENDIF
								
								BOOL bCrewBlockingThermite = IS_ANOTHER_PLAYER_BLOCKING_THERMITE_LOCATION(iobj, tempObj, 1.25, bIsKeypadObject, bCanInteractWithKeypad)
									
								IF NOT IS_PHONE_ONSCREEN()
								AND NOT IS_CUTSCENE_PLAYING()
								AND IS_PLAYER_CONTROL_ON(LocalPlayer)
								AND NOT IS_BROWSER_OPEN()
								AND bCanInteractWithKeypad
								AND NOT bCrewBlockingThermite
									IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL,INPUT_CONTEXT)
									AND IS_SAFE_TO_START_THERMITE()
										//Initialise these variables before doing anything else
										eWeaponBeforeMinigame = WEAPONTYPE_UNARMED
										iThermiteBitset = 0
										iThermiteBagStage = THERMITE_BAG_STAGE_ANIM_NOT_STARTED
										iThermiteBagReturnStage = THERMITE_BAG_RETURN_STAGE_ANIM_NOT_STARTED
										GET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
									
										//fix for B*2174653 - task the ped to walk to the anim start point on the button press
										IF HAVE_THERMITE_ASSETS_LOADED(bIsKeypadObject)
											SEQUENCE_INDEX LocalSequenceIndex
										
											CLEAR_PED_TASKS(LocalPlayerPed)
											NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE|NSPC_PREVENT_EVERYBODY_BACKOFF|NSPC_LEAVE_CAMERA_CONTROL_ON|NSPC_ALLOW_PAD_SHAKE|NSPC_REENABLE_CONTROL_ON_DEATH)
											SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
											
											fObjRot = GET_ENTITY_HEADING(tempObj)
											
											IF bIsKeypadObject
												vThermiteSceneOffsetFromObj = <<-0.02, 0.00, -0.08>>
											ELSE
												vThermiteSceneOffsetFromObj = <<-0.02, -0.05, -0.08>> //Keep in sync with FM_Mission_Controller_USING.sch
											ENDIF
											
											vThermitePlaybackPos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vThermiteSceneOffsetFromObj)
											vThermiteGotoPoint = GET_ANIM_INITIAL_OFFSET_POSITION(strAnimDict, strAnimClip, vThermitePlaybackPos, <<0.0, 0.0, fObjRot>>)
											vInitialRot = GET_ANIM_INITIAL_OFFSET_ROTATION(strAnimDict, strAnimClip, vThermitePlaybackPos, <<0.0, 0.0, fObjRot>>)
											GET_GROUND_Z_FOR_3D_COORD(vThermiteGotoPoint + <<0.0, 0.0, 0.5>>, fGroundZTemp)
											vThermiteGotoPoint.z = fGroundZTemp
											
											IF bIsKeypadObject
												//Adjust Z of scene node to match ground pos, in case there are slight differences in where the creator objects were placed.
												vThermitePlaybackPos.z = vThermiteGotoPoint.z + 1.37
											ELSE
												//Adjust Z of scene node to match ground pos, in case there are slight differences in where the creator objects were placed.
												vThermitePlaybackPos.z = vThermiteGotoPoint.z + 1.08
											ENDIF
											
											IF IS_PLAYER_CLOSE_ENOUGH_TO_THERMITE_TRIGGER(strAnimDict, strAnimClip)
												CDEBUG1LN(DEBUG_MISSION, "[THERMITE] - [RCC MISSION] Attempting to play thermite scene early.")
											
												CREATE_BAG_OBJECTS_AT_POSITION(vThermitePlaybackPos + <<0.0, 0.0, -5.0>>, FALSE, TRUE)
												CREATE_THERMAL_CHARGE_OBJECT(TRUE)
												CREATE_FLASHING_THERMAL_CHARGE_OBJECT(GET_ENTITY_COORDS(LocalPlayerPed), TRUE)
												
												IF NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[0])
												AND NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
												AND NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[2])
													CDEBUG1LN(DEBUG_MISSION, "[THERMITE] - [RCC MISSION] Objects successfully created, playing thermite scene early.")
												
													START_THERMITE_SYNCHRONIZED_SCENE(strAnimDict, tempObj, bIsKeypadObject)
													SET_BIT(iThermiteBitset, THERMITE_BITSET_TRIGGERED_ANIMS_EARLY)
												ENDIF
											ELSE
												PRINTLN("[THERMITE] - [RCC MISSION] Distance between player and goto ", VDIST(GET_ENTITY_COORDS(LocalPlayerPed), vGoToPoint))
											
												OPEN_SEQUENCE_TASK(LocalSequenceIndex)
													TASK_FOLLOW_NAV_MESH_TO_COORD(NULL, vThermiteGotoPoint + <<0.0, 0.0, 0.1>>, PEDMOVE_WALK, DEFAULT_TIME_BEFORE_WARP, 0.2, 
																			      ENAV_STOP_EXACTLY | ENAV_GO_FAR_AS_POSSIBLE_IF_TARGET_NAVMESH_NOT_LOADED, vInitialRot.z)
												CLOSE_SEQUENCE_TASK(LocalSequenceIndex)
												TASK_PERFORM_SEQUENCE(LocalPlayerPed, LocalSequenceIndex)
												CLEAR_SEQUENCE_TASK(LocalSequenceIndex)
												
												SET_BIT(iThermiteBitset, THERMITE_BITSET_WALK_TASK_GIVEN_EARLY)
											ENDIF
										ENDIF

										PRINTLN("[THERMITE] [RCC MISSION] local player has started blow door with thermal charge, part: ", iPartToUse)
										
										IF bIsKeypadObject
											//Trigger processing event.
											BROADCAST_FMMC_THERMITE_EFFECT_EVENT(iLocalOrderedPart, iobj, OBJ_TO_NET(tempObj), <<0,0,0>>, <<0,0,0>>, FALSE, FALSE, TRUE, FALSE, FALSE)
											SET_BIT(iThermiteKeypadIsProcessing, iObj)
										ENDIF
										
										SET_OBJECT_HACKING(iObj)
										CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset, MC_playerBD[iPartToUse].iObjHacking)
										RESET_NET_TIMER(tdHackTimer)
										iHackLimitTimer = 0
										iHackProgress = THERMITE_STATE_INITIALISE
									ELSE
										IF bIsKeypadObject
											IF NOT SHOULD_OBJECT_INTERACTION_HELP_TEXT_BE_BLOCKED()
												DISPLAY_MINIGAME_PROMPT("MC_THERCH_1", iObj, TRUE)
											ENDIF
										ELSE
											DISPLAY_MINIGAME_PROMPT("MC_THERCH_1", iObj, TRUE)
										ENDIF
									ENDIF
								ELSE
									IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("MC_THERCH_1")
										CLEAR_HELP()
									ENDIF
									
									//Display help text if another player is blocking the thermite location.
									IF bCrewBlockingThermite
										IF bIsKeypadObject
											DISPLAY_MINIGAME_PROMPT("MC_THRBLK_KP", iObj, TRUE)
										ELSE
											DISPLAY_MINIGAME_PROMPT("MC_THERBLCK", iObj, TRUE)
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ELSE
			//Main flow.
			IF MC_playerBD[iPartToUse].iObjHacking != -1
				IF MC_serverBD.iObjHackPart[iobj] = iPartToUse
					SEQUENCE_INDEX ThisSequenceIndex

					#IF IS_DEBUG_BUILD
						IF bDebugIsThermiteDebuggingEnabled
						AND iHackProgress > 0
						AND iHackProgress <= THERMITE_STATE_START_ANIM 
							DRAW_DEBUG_CROSS(vGoToPoint,0.5,0,0,255,255)
						ENDIF
					#ENDIF
					
					IF iHackProgress < THERMITE_STATE_WAIT_FOR_EXPLOSION
						DISABLE_CELLPHONE_THIS_FRAME_ONLY()
					ENDIF
					
					IF bIsKeypadObject
						IF iHackProgress < THERMITE_STATE_DO_DOOR_SWAP
						AND NOT bPlayerToUseOK
							iHackProgress = THERMITE_STATE_FAIL_CLEANUP
							PRINTLN("[THERMITE] - [RCC MISSION] Player placing thermite no longer ok to use! Bailing to THERMITE_STATE_FAIL_CLEANUP.")
						ENDIF
					ENDIF

					//2090004 - Handle breaking the player out of the cover eyes anims and giving their weapon back.
					UPDATE_THERMITE_COVER_EYES_ANIM(tempObj)
					UPDATE_THERMITE_BAG_RETURN()
					
					BOOL bCanInteractWithKeypad = TRUE

					SWITCH iHackProgress
						CASE THERMITE_STATE_INITIALISE
							IF DOES_ENTITY_EXIST(tempObj)
								NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE | NSPC_PREVENT_EVERYBODY_BACKOFF | NSPC_LEAVE_CAMERA_CONTROL_ON | NSPC_REENABLE_CONTROL_ON_DEATH)
								REINIT_NET_TIMER(tdHackTimer)
								
								REQUEST_THERMITE_ASSETS(bIsKeypadObject)
								
								//Reset the thermite PTFX IDs: if something went wrong with a previous thermite door we want to guarantee we at least have clean IDs for the current door.
								IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermite[THERMITE_DRIP_EFFECT_INDEX])
									STOP_PARTICLE_FX_LOOPED(ptfxThermite[THERMITE_DRIP_EFFECT_INDEX])
								ENDIF
							
								IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermite[THERMITE_SPARK_EFFECT_INDEX])
									STOP_PARTICLE_FX_LOOPED(ptfxThermite[THERMITE_SPARK_EFFECT_INDEX])
								ENDIF
								
								IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalDrip[iLocalOrderedPart])
									STOP_PARTICLE_FX_LOOPED(ptfxThermiteLocalDrip[iLocalOrderedPart])
								ENDIF
								
								IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalSpark[iLocalOrderedPart])
									STOP_PARTICLE_FX_LOOPED(ptfxThermiteLocalSpark[iLocalOrderedPart])
								ENDIF
								
								ptfxThermite[THERMITE_DRIP_EFFECT_INDEX] = NULL
								ptfxThermite[THERMITE_SPARK_EFFECT_INDEX] = NULL
								
								ptfxThermiteLocalDrip[iLocalOrderedPart] = NULL
								ptfxThermiteLocalSpark[iLocalOrderedPart] = NULL
								
								iTimeStoppedCoverEyesAnim = 0
								iHackProgress = THERMITE_STATE_WAITING_FOR_ASSETS
							ENDIF
						BREAK
						
						CASE THERMITE_STATE_WAITING_FOR_ASSETS
							IF HAVE_THERMITE_ASSETS_LOADED(bIsKeypadObject)			
								IF bLocalPlayerPedOk
									IF NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_WALK_TASK_GIVEN_EARLY)
									AND NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_TRIGGERED_ANIMS_EARLY)
										CLEAR_PED_TASKS(LocalPlayerPed)	
									ENDIF
									
									SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
									NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE|NSPC_PREVENT_EVERYBODY_BACKOFF|NSPC_LEAVE_CAMERA_CONTROL_ON|NSPC_ALLOW_PAD_SHAKE|NSPC_REENABLE_CONTROL_ON_DEATH)
									
									fObjRot = GET_ENTITY_HEADING(tempObj)
									
									IF bIsKeypadObject
										vThermiteSceneOffsetFromObj = <<-0.02, 0.00, -0.08>>
									ELSE
										vThermiteSceneOffsetFromObj = <<-0.02, -0.05, -0.08>> //Keep in sync with FM_Mission_Controller_USING.sch
									ENDIF
									
									vThermitePlaybackPos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vThermiteSceneOffsetFromObj)
									vThermiteGotoPoint = GET_ANIM_INITIAL_OFFSET_POSITION(strAnimDict, strAnimClip, vThermitePlaybackPos, <<0.0, 0.0, fObjRot>>)
									vInitialRot = GET_ANIM_INITIAL_OFFSET_ROTATION(strAnimDict, strAnimClip, vThermitePlaybackPos, <<0.0, 0.0, fObjRot>>)
									GET_GROUND_Z_FOR_3D_COORD(vThermiteGotoPoint + <<0.0, 0.0, 0.5>>, fGroundZTemp)
									vThermiteGotoPoint.z = fGroundZTemp
									
									IF bIsKeypadObject
										//Adjust Z of scene node to match ground pos, in case there are slight differences in where the creator objects were placed.
										vThermitePlaybackPos.z = vThermiteGotoPoint.z + 1.37
									ELSE
										//Adjust Z of scene node to match ground pos, in case there are slight differences in where the creator objects were placed.
										vThermitePlaybackPos.z = vThermiteGotoPoint.z + 1.08
									ENDIF
									
									IF NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_WALK_TASK_GIVEN_EARLY)
									AND NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_TRIGGERED_ANIMS_EARLY)
										PRINTLN("[THERMITE] - [RCC MISSION] Distance between player and goto ", VDIST(GET_ENTITY_COORDS(LocalPlayerPed), vGoToPoint))
									
										OPEN_SEQUENCE_TASK(ThisSequenceIndex)
											TASK_FOLLOW_NAV_MESH_TO_COORD(NULL, vThermiteGotoPoint + <<0.0, 0.0, 0.1>>, PEDMOVE_WALK, DEFAULT_TIME_BEFORE_WARP, 0.2, 
																	      ENAV_STOP_EXACTLY | ENAV_GO_FAR_AS_POSSIBLE_IF_TARGET_NAVMESH_NOT_LOADED, vInitialRot.z)
										CLOSE_SEQUENCE_TASK(ThisSequenceIndex)
										TASK_PERFORM_SEQUENCE(LocalPlayerPed, ThisSequenceIndex)
										CLEAR_SEQUENCE_TASK(ThisSequenceIndex)
									ENDIF
									
									iSafetyTimer = GET_GAME_TIMER()
									iHackProgress = THERMITE_STATE_START_ANIM
									
									CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_WALK_TASK_GIVEN_EARLY)
								ENDIF
							ELSE
								PRINTLN("[RCC MISSION] [THERMITE] WAITING FOR HAVE_THERMITE_ASSETS_LOADED")
							ENDIF
						BREAK
						
						CASE THERMITE_STATE_START_ANIM
							//2040428 - The bag needs to be created in advance to prevent popping when starting the animation.
							//Also create all the other objects in advance to prevent any delays playing the anim.
							CREATE_BAG_OBJECTS_AT_POSITION(vThermitePlaybackPos + <<0.0, 0.0, -5.0>>, FALSE, TRUE)
							CREATE_THERMAL_CHARGE_OBJECT(TRUE)
							CREATE_FLASHING_THERMAL_CHARGE_OBJECT(GET_ENTITY_COORDS(LocalPlayerPed), TRUE)
						
							//Allow progress once the player is close enough to the synched scene start point (or if something went wrong).
							IF GET_SCRIPT_TASK_STATUS(LocalPlayerPed, SCRIPT_TASK_PERFORM_SEQUENCE) <> PERFORMING_TASK
							OR IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_TRIGGERED_ANIMS_EARLY)
							OR IS_PLAYER_CLOSE_ENOUGH_TO_THERMITE_TRIGGER(strAnimDict, strAnimClip)
							OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 6000)
								IF HAS_ANIM_DICT_LOADED(strAnimDict)
									IF NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[0])
									AND NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
									AND NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[2])
										IF DOES_ENTITY_HAVE_DRAWABLE(NET_TO_OBJ(niMinigameObjects[0]))
										AND DOES_ENTITY_HAVE_DRAWABLE(NET_TO_OBJ(niMinigameObjects[1]))
											
											IF bIsKeypadObject
												bCanInteractWithKeypad = IS_PLAYER_REQUIRED_DIST_TO_INTERACT_WITH_KEYPAD(LocalPlayerPed, tempObj)
											ENDIF	
											
											IF NOT IS_ANOTHER_PLAYER_BLOCKING_THERMITE_LOCATION(iobj, tempObj, 1.25, bIsKeypadObject, bCanInteractWithKeypad)
											OR IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_TRIGGERED_ANIMS_EARLY)
												
												IF bIsKeypadObject 
												AND NOT IS_BIT_SET(g_FMMC_STRUCT.sFMMCEndConditions[MC_playerBD[iPartToUse].iteam].iTeamBitset4, ciBS4_TEAM_PER_PLAYER_THERMAL_CHARGES)
												AND MC_serverBD_1.iTeamThermalCharges[MC_playerBD[iPartToUse].iteam] = 0 //Check another player hasn't used the last thermite before this point.
													PRINTLN("[THERMITE] [RCC MISSION] Another player used the final thermal charge, cancelling tasks.")
													iHackProgress = THERMITE_STATE_FAIL_CLEANUP
													BREAK
												ENDIF
												
												IF NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_TRIGGERED_ANIMS_EARLY)
													START_THERMITE_SYNCHRONIZED_SCENE(strAnimDict, tempObj, bIsKeypadObject)
												ENDIF

												SET_PED_PROOFS_FOR_MINIGAME(LocalPlayerPed)
												
												vThermitePosWhenPlaced = <<0.0, 0.0, 0.0>>
												vThermiteRotWhenPlaced = <<0.0, 0.0, 0.0>>
												
												IF bIsKeypadObject
													//Deduct thermite total amount here if required. 
													IF IS_BIT_SET(g_FMMC_STRUCT.sFMMCEndConditions[MC_playerBD[iPartToUse].iteam].iTeamBitset4, ciBS4_TEAM_PER_PLAYER_THERMAL_CHARGES)
														IF MC_playerBD_1[iPartToUse].iThermitePerPlayerRemaining = 1
															PRINTLN("[THERMITE] [RCC MISSION] Player is using their final remaining charge. Setting iThermiteKeypadWasLastPlayerCharge for ", iObj)
															SET_BIT(iThermiteKeypadWasLastPlayerCharge, iObj)	
														ENDIF
														
														IF MC_playerBD_1[iPartToUse].iThermitePerPlayerRemaining > 0
															MC_playerBD_1[iPartToUse].iThermitePerPlayerRemaining = (MC_playerBD_1[iPartToUse].iThermitePerPlayerRemaining - 1)
															PRINTLN("[THERMITE] [RCC MISSION] Player is using limited thermal charges and has just used one. ", MC_playerBD_1[iPartToUse].iThermitePerPlayerRemaining, " charges remain.")
														ENDIF
													ELSE
														BROADCAST_FMMC_THERMITE_EFFECT_EVENT(iLocalOrderedPart, iobj, OBJ_TO_NET(tempObj), <<0,0,0>>, <<0,0,0>>, FALSE, FALSE, FALSE, FALSE, FALSE, TRUE)
													ENDIF
												ENDIF
												
												CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_TRIGGERED_ANIMS_EARLY)
												iSafetyTimer = GET_GAME_TIMER()
												iHackProgress = THERMITE_STATE_REMOVE_BAG
											ELSE
												PRINTLN("[THERMITE] [RCC MISSION] Another player blocking thermite pos, cancelling tasks.")
												
												iHackProgress = THERMITE_STATE_FAIL_CLEANUP
											ENDIF
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						BREAK
						
						//The bag component needs to be removed at a specific point in the anim to get the smoothest transition. It also has to be removed before we make the bag object visible.
						//2200153 - the player bag removal is now done outside the main states due to the anim potentially starting early. This case is still here but shouldn't do anything.
						CASE THERMITE_STATE_REMOVE_BAG 
							IF (IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) AND GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) >= 0.07)
							OR (NOT IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) AND CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 500))
								//REMOVE_PLAYER_BAG()
								iHackProgress = THERMITE_STATE_WAIT_FOR_ANIM
							ENDIF
						BREAK
						
						CASE THERMITE_STATE_WAIT_FOR_ANIM
							INT iLocalSynchSceneID
							iLocalSynchSceneID = NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)
						
							IF IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSynchSceneID)
								//Set the thermite object visible when the player takes it out of the bag.
								IF NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_SET_THERMITE_OBJECT_VISIBLE)
									IF GET_SYNCHRONIZED_SCENE_PHASE(iLocalSynchSceneID) > 0.24
									OR (bIsKeypadObject AND HAS_ANIM_EVENT_FIRED(NET_TO_OBJ(niMinigameObjects[1]), HASH("Create")))
										SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
										
										//2080062: we have to make the flashing thermite object visible before it's used as setting an entity visible fades in for remote players.
										//As it's not ready to be used yet we need to warp the object under the map, it can't be created under the map to begin with as that stops 
										//the light from rendering.
										SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[2]), TRUE)
										SET_ENTITY_COORDS_NO_OFFSET(NET_TO_OBJ(niMinigameObjects[2]), GET_ENTITY_COORDS(LocalPlayerPed) + <<0.0, 0.0, -5.0>>)
										
										PRINTLN("[THERMITE] - [RCC MISSION] [PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE] Made thermite object visible.")
										SET_BIT(iThermiteBitset, THERMITE_BITSET_SET_THERMITE_OBJECT_VISIBLE)
									ENDIF
								ENDIF
								
								//Switch the standard thermite object with the flashing one once it's on the wall.
								IF NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_SET_THERMITE_OBJECT_TO_FLASH)
									IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("armed")) 
									OR GET_SYNCHRONIZED_SCENE_PHASE(iLocalSynchSceneID) > 0.54
										SET_ENTITY_COORDS_NO_OFFSET(NET_TO_OBJ(niMinigameObjects[2]), GET_ENTITY_COORDS(NET_TO_OBJ(niMinigameObjects[1])))
										SET_ENTITY_ROTATION(NET_TO_OBJ(niMinigameObjects[2]), GET_ENTITY_ROTATION(NET_TO_OBJ(niMinigameObjects[1])))
										FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[2]), TRUE)
										FORCE_OBJECT_ROOM_TO_MATCH_PLAYER(NET_TO_OBJ(niMinigameObjects[2]))
										SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
										
										PRINTLN("[THERMITE] - [RCC MISSION] [PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE] switched thermite object with flashing version.")
										SET_BIT(iThermiteBitset, THERMITE_BITSET_SET_THERMITE_OBJECT_TO_FLASH)
									ENDIF
								ENDIF
																
								//Store the correct position of the thermite object so we can freeze it there later.
								IF GET_SYNCHRONIZED_SCENE_PHASE(iLocalSynchSceneID) >= 0.45
								AND vThermitePosWhenPlaced.x = 0.0
								AND vThermitePosWhenPlaced.y = 0.0
								AND vThermitePosWhenPlaced.z = 0.0
									vThermitePosWhenPlaced = GET_ENTITY_COORDS(NET_TO_OBJ(niMinigameObjects[1]))
									vThermiteRotWhenPlaced = GET_ENTITY_ROTATION(NET_TO_OBJ(niMinigameObjects[1]))
									PRINTLN("[THERMITE] - [RCC MISSION] [PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE] 1 - vThermitePosWhenPlaced: ", vThermitePosWhenPlaced, " vThermiteRotWhenPlaced: ", vThermiteRotWhenPlaced)
								ENDIF
							ENDIF
							
							//2234235 - Check if the crowd control fail cutscene has triggered during the thermite anim.
							//If so we need to deal with cleanup as the cutscene interferes with the normal flow.
							IF NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_MOCAP_TRIGGERED_DURING_ANIM)
								IF IS_CUTSCENE_PLAYING()
									CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [THERMITE] - Mocap cutscene triggered during plant thermite anim.")
									SET_BIT(iThermiteBitset, THERMITE_BITSET_MOCAP_TRIGGERED_DURING_ANIM)
								ENDIF
							ENDIF
							
							//Debug: force the scene to terminate to test how it progresses.
//								#IF IS_DEBUG_BUILD
//									IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD5)
//										IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
//											NETWORK_STOP_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
//											MC_playerBD[iPartToUse].iSynchSceneID = -1
//										ENDIF
//									ENDIF
//								#ENDIF
							
							//Place the thermite in the correct position and make invisible (the particle effect will be played over the top).
							//This is synched with the player lifting their arm up.
							IF IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(niMinigameObjects[2]))
							AND IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSynchSceneID)
							AND GET_SYNCHRONIZED_SCENE_PHASE(iLocalSynchSceneID) >= 0.833
								ACTIVATE_THERMITE_EFFECT(tempObj, iobj, vThermitePosWhenPlaced, vThermiteRotWhenPlaced, vThermiteSparkEffectOffset, vThermiteDripEffectOffset, bIsKeypadObject)
							ENDIF

							IF (IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSynchSceneID)
							AND GET_SYNCHRONIZED_SCENE_PHASE(iLocalSynchSceneID) >= 0.9)
							OR (NOT IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSynchSceneID) AND CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 1000))
								//If the scene stopped early (e.g. a fail cutscene kicked in) then make sure everything is reset.
								IF NOT IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSynchSceneID)						
									IF vThermitePosWhenPlaced.x = 0.0
									AND vThermitePosWhenPlaced.y = 0.0
									AND vThermitePosWhenPlaced.z = 0.0
										vThermitePosWhenPlaced = vThermitePlaybackPos
										vThermiteRotWhenPlaced = GET_ENTITY_ROTATION(tempObj)
										PRINTLN("[THERMITE] - [RCC MISSION] [PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE] 2 - vThermitePosWhenPlaced: ", vThermitePosWhenPlaced, " vThermiteRotWhenPlaced: ", vThermiteRotWhenPlaced)
									ENDIF
									
									SET_ENTITY_COORDS_NO_OFFSET(NET_TO_OBJ(niMinigameObjects[2]), vThermitePosWhenPlaced)
									SET_ENTITY_ROTATION(NET_TO_OBJ(niMinigameObjects[2]), vThermiteRotWhenPlaced)
									SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[2]), TRUE)
									SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
									
									PRINTLN("[THERMITE] - [RCC MISSION] PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE: Thermite scene was terminated early.")
								ENDIF
								
								IF bIsKeypadObject //url:bugstar:6084762
									SET_BIT(iThermiteBitset, THERMITE_BITSET_FORCED_ANIM_UPDATE_LAST_FRAME)
								ENDIF
								
								iSafetyTimer = GET_GAME_TIMER()
								iHackProgress = THERMITE_STATE_DO_BAG_SWAP
							ENDIF
						BREAK
						
						//NOTE: the bag swap has been separated from the main flow as it now happens before the anim ends
						//see (UPDATE_THERMITE_BAG_RETURN), this stage can potentially be removed.
						CASE THERMITE_STATE_DO_BAG_SWAP //Attempts to synch the bag component being added and the object being removed.
							IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)
							OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 2000)								
								IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
									NETWORK_STOP_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
									MC_playerBD[iPartToUse].iSynchSceneID = -1
								ENDIF
							
								IF NOT IS_CUTSCENE_PLAYING() //fix for B*2242031
								AND NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_MOCAP_TRIGGERED_DURING_ANIM)
									ANIM_DATA sAnimDataNone
									ANIM_DATA sAnimDataBlend
									INT iAnimFlags
									sAnimDataBlend.type = APT_SINGLE_ANIM
									sAnimDataBlend.anim0 = "cover_eyes_loop"
									sAnimDataBlend.dictionary0 = "anim@heists@ornate_bank@thermal_charge"
									sAnimDataBlend.phase0 = 0.0
									sAnimDataBlend.rate0 = 1.0
									sAnimDataBlend.filter = GET_HASH_KEY("BONEMASK_HEAD_NECK_AND_L_ARM")
									iAnimFlags = 0
									iAnimFlags += ENUM_TO_INT(AF_SECONDARY)
									iAnimFlags += ENUM_TO_INT(AF_LOOPING)
									iAnimFlags += ENUM_TO_INT(AF_UPPERBODY)
									sAnimDataBlend.flags = INT_TO_ENUM(ANIMATION_FLAGS, iAnimFlags)
									TASK_SCRIPTED_ANIMATION(LocalPlayerPed, sAnimDataBlend, sAnimDataNone, sAnimDataNone, DEFAULT, DEFAULT)
									FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
									iTimeStoppedCoverEyesAnim = 0
									SET_BIT(iThermiteBitset, THERMITE_BITSET_IS_COVER_EYES_ANIM_PLAYING)
								ENDIF
								
								REFRESH_LOCAL_PLAYER_PROOFS()
							
								//Place the thermite in the correct position and make invisible (the particle effect will be played over the top).
								//NOTE: This gets run in the previous stage, so it should only run here if something went wrong with the synched scene.
								IF IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(niMinigameObjects[2]))
									ACTIVATE_THERMITE_EFFECT(tempObj, iobj, vThermitePosWhenPlaced, vThermiteRotWhenPlaced, vThermiteSparkEffectOffset, vThermiteDripEffectOffset, bIsKeypadObject)
								ENDIF
								
								iSafetyTimer = GET_GAME_TIMER()
								iHackProgress = THERMITE_STATE_DO_DOOR_SWAP
								
								//Debug widget: force a fail cleanup here. Use this to allow testing the thermite anims on the same door repeatedly.
								#IF IS_DEBUG_BUILD
									IF bDebugEnableThermiteReplay
										iHackProgress = THERMITE_STATE_FAIL_CLEANUP
									ENDIF
								#ENDIF
							ENDIF
						BREAK
						
						CASE THERMITE_STATE_DO_DOOR_SWAP
							//Allow player control once the blend out is complete.
							IF bLocalPlayerPedOk
							AND NOT IS_PLAYER_CONTROL_ON(LocalPlayer)
								IF GET_GAME_TIMER() - iSafetyTimer > 500
									NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
									
									//SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,TRUE,FALSE)
									
									//IF eWeaponBeforeMinigame != WEAPONTYPE_UNARMED
									//AND HAS_PED_GOT_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
									//	SET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
									//ENDIF
								ENDIF
							ENDIF
						
							IF GET_GAME_TIMER() - iSafetyTimer > 6000
							OR IS_CUTSCENE_PLAYING() //fix for B*2170948
							OR IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_MOCAP_TRIGGERED_DURING_ANIM)
								iHackProgress = THERMITE_STATE_WAIT_FOR_EXPLOSION
							ENDIF
						BREAK
						
						CASE THERMITE_STATE_WAIT_FOR_EXPLOSION
							//Control the particle effect evo.
							IF GET_GAME_TIMER() - iSafetyTimer > (THERMAL_CHARGE_DURATION - 2000)
							AND (DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermite[THERMITE_SPARK_EFFECT_INDEX]) OR DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalSpark[iLocalOrderedPart]))
								IF NOT bIsKeypadObject
									FLOAT fEvoRatio
									fEvoRatio = TO_FLOAT(GET_GAME_TIMER() - iSafetyTimer - (THERMAL_CHARGE_DURATION - 2000)) / 2000.0
									
									IF fEvoRatio > 1.0
										fEvoRatio = 1.0
									ENDIF
									
									SET_PARTICLE_FX_LOOPED_EVOLUTION(ptfxThermite[THERMITE_SPARK_EFFECT_INDEX], "DieOff", fEvoRatio)
								ELSE
									IF NOT IS_BIT_SET(iThermiteLocalBitset[iLocalOrderedPart], THERMITE_LOCAL_BITSET_START_LOCAL_SPARK_DIE_OFF_EVO)
										BROADCAST_FMMC_THERMITE_EFFECT_EVENT(iLocalOrderedPart, iObj, OBJ_TO_NET(tempObj), <<0,0,0>>, <<0,0,0>>, FALSE, TRUE, FALSE, FALSE, FALSE)
									ENDIF
								ENDIF
							ENDIF
							
							//2174662 - Play a sound effect of the door breaking.
							IF NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_HAS_DOOR_SOUND_TRIGGERED)
								IF GET_GAME_TIMER() - iSafetyTimer > (THERMAL_CHARGE_DURATION - 2000)
									IF bIsKeypadObject
										PLAY_SOUND_FROM_COORD(-1, "keypad_break", GET_ENTITY_COORDS(tempObj), "dlc_ch_heist_thermal_charge_sounds", TRUE, 30)
									ELSE
										PLAY_SOUND_FROM_COORD(-1, "Gate_Lock_Break", GET_ENTITY_COORDS(tempObj), "DLC_HEISTS_ORNATE_BANK_FINALE_SOUNDS", TRUE, 30)
									ENDIF
									
									IF bIsKeypadObject
										BROADCAST_FMMC_THERMITE_EFFECT_EVENT(iLocalOrderedPart, iObj, OBJ_TO_NET(tempObj), <<0,0,0>>, <<0,0,0>>, FALSE, TRUE, FALSE, TRUE, FALSE)
										
										//Update/Unlock any linked doors when passing.
										IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iLinkedDoor1 > -1
											BROADCAST_FMMC_UPDATE_DOOR_OFF_RULE_EVENT(TRUE, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iLinkedDoor1, ciUPDATE_DOOR_OFF_RULE_METHOD__THERMITE)
										ENDIF

										IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iLinkedDoor2 > -1
											BROADCAST_FMMC_UPDATE_DOOR_OFF_RULE_EVENT(TRUE, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iLinkedDoor2, ciUPDATE_DOOR_OFF_RULE_METHOD__THERMITE)
										ENDIF
										
										IF NOT IS_BIT_SET(sMissionLocalContinuityVars.iGeneralLocalTrackingBitset, ciContinuityGenericTrackingBS_ThermiteUsed)
											PRINTLN("[JS][CONTINUITY] - THERMITE - Setting thermite as used")
											SET_BIT(sMissionLocalContinuityVars.iGeneralLocalTrackingBitset, ciContinuityGenericTrackingBS_ThermiteUsed)
										ENDIF
									ENDIF
									
									SET_BIT(iThermiteBitset, THERMITE_BITSET_HAS_DOOR_SOUND_TRIGGERED)
								ENDIF
							ENDIF
							
							//The anim has to be timed with the spark PTFX stopping, so stop them here and then wait a bit longer before progressing to cleanup so the anim can finish.
							IF GET_GAME_TIMER() - iSafetyTimer > THERMAL_CHARGE_DURATION									
								IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermite[THERMITE_SPARK_EFFECT_INDEX])
									STOP_PARTICLE_FX_LOOPED(ptfxThermite[THERMITE_SPARK_EFFECT_INDEX])
								ENDIF
								
								IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalSpark[iLocalOrderedPart])
									STOP_PARTICLE_FX_LOOPED(ptfxThermiteLocalSpark[iLocalOrderedPart])
								ENDIF
							ENDIF

							//Progress in the following cases:
							// - The 'cover eyes' anim has stopped.
							// - A mocap cutscene triggered while waiting for the door to open.
							IF CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, THERMAL_CHARGE_DURATION + 500)
							OR IS_CUTSCENE_PLAYING() //fix for B*2170948
							OR IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_MOCAP_TRIGGERED_DURING_ANIM)
							OR (GET_GAME_TIMER() - iSafetyTimer > THERMAL_CHARGE_DURATION AND iTimeStoppedCoverEyesAnim = 0 AND NOT IS_BIT_SET(iThermiteBitset, THERMITE_BITSET_IS_COVER_EYES_ANIM_PLAYING))
								iHackProgress = THERMITE_STATE_CLEANUP
							ENDIF
						BREAK

						CASE THERMITE_STATE_CLEANUP
						CASE THERMITE_STATE_FAIL_CLEANUP
							//The drip/smoke effect now continues after this rule ends: it'll be stopped after a certain amount of time or if the player plants another thermal charge.
							//IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermite[THERMITE_DRIP_EFFECT_INDEX])
							//	STOP_PARTICLE_FX_LOOPED(ptfxThermite[THERMITE_DRIP_EFFECT_INDEX])
							//ENDIF
							
							IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermite[THERMITE_SPARK_EFFECT_INDEX])
								STOP_PARTICLE_FX_LOOPED(ptfxThermite[THERMITE_SPARK_EFFECT_INDEX])
							ENDIF
							
							IF DOES_PARTICLE_FX_LOOPED_EXIST(ptfxThermiteLocalSpark[iLocalOrderedPart])
								STOP_PARTICLE_FX_LOOPED(ptfxThermiteLocalSpark[iLocalOrderedPart])
							ENDIF
							
							CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_IS_THERMITE_BURNING)
							CLEAR_BIT(iThermiteLocalBitset[iLocalOrderedPart], THERMITE_LOCAL_BITSET_IS_THERMITE_BURNING)
							CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_TRIGGERED_ANIMS_EARLY)
							CLEAR_BIT(iThermiteBitset, THERMITE_BITSET_WALK_TASK_GIVEN_EARLY)
							
							//If something failed with the thermite bag swap then force the player's bag back on here.
							IF iThermiteBagReturnStage != THERMITE_BAG_RETURN_STAGE_SWAP_COMPLETE
								CDEBUG1LN(DEBUG_MISSION, "[THERMITE] Bag return failed, forcing player's bag back on.")
							ENDIF
							
							DELETE_BAG_OBJECT()
							DELETE_THERMAL_CHARGE_OBJECT()
							DELETE_FLASHING_THERMAL_CHARGE_OBJECT()
							
							REMOVE_THERMITE_ASSETS(bIsKeypadObject)
							ENABLE_INTERACTION_MENU()

							IF bLocalPlayerPedOk
								SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,TRUE,FALSE)
								NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
								REFRESH_LOCAL_PLAYER_PROOFS()
								
								IF eWeaponBeforeMinigame != WEAPONTYPE_UNARMED
								AND HAS_PED_GOT_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
									SET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
								ENDIF
							ENDIF
							
							IF bIsKeypadObject
								IF iHackProgress = THERMITE_STATE_FAIL_CLEANUP
									BROADCAST_FMMC_THERMITE_EFFECT_EVENT(iLocalOrderedPart, iObj, OBJ_TO_NET(tempObj), <<0,0,0>>, <<0,0,0>>, FALSE, FALSE, FALSE, FALSE, TRUE)
									PRELOAD_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
									APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
									RELEASE_PRELOADED_MP_HEIST_OUTFIT(LocalPlayerPed)
								ENDIF
								
								iThermiteLocalSparkTimer[iLocalOrderedPart] = 0
								iThermiteLocalDripTimer[iLocalOrderedPart] = 0
								CLEAR_BIT(iThermiteLocalBitset[iLocalOrderedPart], THERMITE_LOCAL_BITSET_START_LOCAL_SPARK_DIE_OFF_EVO)
								CLEAR_BIT(iThermiteKeypadIsProcessing, iObj)
							ENDIF
							
							RESET_NET_TIMER(tdHackTimer)
							CLEAR_OBJECT_HACKING()
							iHackLimitTimer = 0
							iThermiteSmokeEffectTimer = 0
							iThermiteBagStage = THERMITE_BAG_STAGE_ANIM_NOT_STARTED
							iHackProgress = THERMITE_STATE_INITIALISE
						BREAK
					ENDSWITCH
				ENDIF
			ELSE
				IF bIsKeypadObject
					IF MC_serverBD.iObjHackPart[iobj] != -1
					AND MC_serverBD.iObjHackPart[iobj] != iLocalPart
				
						//Block using cover near the keypads for hacking if a hack is ongoing by another player.
						IF IS_PLAYER_REQUIRED_DIST_TO_INTERACT_WITH_KEYPAD(LocalPlayerPed, tempObj)
							DISABLE_CONTROL_ACTION(FRONTEND_CONTROL,INPUT_COVER)
							IF IS_PED_IN_COVER(LocalPlayerPed)
								CLEAR_PED_TASKS(LocalPlayerPed)
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF

	IF iPrevHackProgress != iHackProgress
		PRINTLN("[THERMITE] - [RCC MISSION] PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE: iHackProgress changed from ", iPrevHackProgress, " to ", iHackProgress)
	ENDIF
ENDPROC

///PURPOSE: This function controls hiding/showing a remote player's Heist Bag during the Thermite minigame
PROC PROCESS_REMOTE_PLAYER_THERMITE_OBJECTS(INT iPart, PED_INDEX ped, INT iLocalSyncScene)

	INT iOrderedPart = GET_ORDERED_PARTICIPANT_NUMBER(iPart)
	PRINTLN("PROCESS_REMOTE_PLAYER_THERMITE_OBJECTS - iPart: ", iPart, " iOrderedPart: ", iOrderedPart)
	IF iOrderedPart = -1
		EXIT
	ENDIF
	
	//First two bits are the intro: keep the bag object hidden until the correct phase.
	//Second two bits are the outro: the bag object visible until the correct phase.
	IF NOT IS_BIT_SET(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_COMPONENT_REMOVED)
		IF IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSyncScene)
		OR GET_SCRIPT_TASK_STATUS(ped, SCRIPT_TASK_SYNCHRONIZED_SCENE) = PERFORMING_TASK
			//Make sure the bag starts hidden: this needs to happen before iLocalSyncScene is valid otherwise
			//you get a couple of frames where the bag is already playing the synched scene and is visible.
			OBJECT_INDEX bagObj = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(ped), 10.0, MC_playerBD_1[iPart].mnHeistGearBag, FALSE, FALSE, FALSE)
			
			IF DOES_ENTITY_EXIST(bagObj)
				CDEBUG1LN(DEBUG_MISSION, "[THERMITE] - remote bag object found, setting alpha to 0.")
				SET_ENTITY_ALPHA(bagObj, 0, FALSE)
			ENDIF
			
			IF IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSyncScene)
				IF IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@thermal_charge", "thermal_charge")
				OR IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@thermal_charge_heels", "thermal_charge")
				OR IS_ENTITY_PLAYING_ANIM(ped, "anim_heist@hs3f@ig13_thermal_charge@thermal_charge@male@", "thermal_charge_male_male")
				OR IS_ENTITY_PLAYING_ANIM(ped, "anim_heist@hs3f@ig13_thermal_charge@thermal_charge@female@", "thermal_charge_female_female")
					IF GET_SYNCHRONIZED_SCENE_PHASE(iLocalSyncScene) >= 0.05
						SET_PED_COMPONENT_VARIATION(ped, PED_COMP_HAND, 0, 0) 	//hide the bag component variation
						SET_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_COMPONENT_REMOVED)
						CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [THERMITE] - Removing bag component.")
					ELSE
						APPLY_DUFFEL_BAG_HEIST_GEAR(ped, iPart) //Make sure the bag component remains.
					ENDIF
				ENDIF
			ENDIF
		ELSE
			//Anims aren't running, reset the flags in case we need to check the bag again later.
			CLEAR_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_COMPONENT_REMOVED)
			CLEAR_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_OBJECT_REVEALED)
			CLEAR_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_OBJECT_HIDDEN)
			CLEAR_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_COMPONENT_RESTORED)
		ENDIF
	ELIF NOT IS_BIT_SET(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_OBJECT_REVEALED)
		IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(ped)
			CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [THERMITE] - Revealing bag object.")
			OBJECT_INDEX bagObj = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(ped), 0.5, MC_playerBD_1[iPart].mnHeistGearBag, FALSE, FALSE, FALSE)
			
			IF DOES_ENTITY_EXIST(bagObj)
				CDEBUG1LN(DEBUG_MISSION, "[THERMITE] - remote bag object found, setting alpha to 255.")
				SET_ENTITY_ALPHA(bagObj, 255, FALSE)
			ENDIF
			
			SET_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_OBJECT_REVEALED)
		ENDIF
	ELIF NOT IS_BIT_SET(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_COMPONENT_RESTORED)
		IF IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSyncScene)
		OR GET_SCRIPT_TASK_STATUS(ped, SCRIPT_TASK_SYNCHRONIZED_SCENE) = PERFORMING_TASK	
			IF IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSyncScene)
			AND GET_SYNCHRONIZED_SCENE_PHASE(iLocalSyncScene) >= 0.71
				iThermiteRemoteBagFadeTimer[iOrderedPart] = GET_GAME_TIMER()
				APPLY_DUFFEL_BAG_HEIST_GEAR(ped, iPart) //Restore the bag component variation
				SET_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_COMPONENT_RESTORED)
				CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [THERMITE] - Restoring bag component.")
			ELSE
				SET_PED_COMPONENT_VARIATION(ped, PED_COMP_HAND, 0, 0) //Make sure the bag remains hidden.
			ENDIF
		ELSE
			//Something has gone wrong: reset the bag state immediately.
			CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [THERMITE] - Synchronized scene terminated mid-swap, resetting bag.")
			
			iThermiteRemoteBagFadeTimer[iOrderedPart] = 0 //Skip the fade.
			APPLY_DUFFEL_BAG_HEIST_GEAR(ped, iPart) //Restore the bag component variation
			SET_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_COMPONENT_RESTORED)
		ENDIF
	ELIF NOT IS_BIT_SET(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_OBJECT_HIDDEN)
		IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(ped)
			OBJECT_INDEX bagObj = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(ped), 0.5, MC_playerBD_1[iPart].mnHeistGearBag, FALSE, FALSE, FALSE)
			
			INT iTimeDiff = GET_GAME_TIMER() - iThermiteRemoteBagFadeTimer[iOrderedPart]

			IF iTimeDiff > 250
				iTimeDiff = 250
			ENDIF
			
			INT iBagAlpha = ROUND(255.0 - ((TO_FLOAT(iTimeDiff) / 500.0) * 255.0))
		
			IF DOES_ENTITY_EXIST(bagObj)
				CDEBUG1LN(DEBUG_MISSION, "[THERMITE] - remote bag object found, setting alpha to ", iBagAlpha)
				SET_ENTITY_ALPHA(bagObj, iBagAlpha, FALSE)
			ENDIF
			
			IF iTimeDiff >= 250
				IF DOES_ENTITY_EXIST(bagObj)
					SET_ENTITY_ALPHA(bagObj, 0, FALSE)
				ENDIF
				
				SET_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_OBJECT_HIDDEN)
				CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [THERMITE] - Hiding bag object.")
			ENDIF
		ENDIF
	ELSE
		//Once the scene terminates reset all the flags in case we need to run this again later.
		IF NOT IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSyncScene)
		AND GET_SCRIPT_TASK_STATUS(ped, SCRIPT_TASK_SYNCHRONIZED_SCENE) != PERFORMING_TASK
			CDEBUG1LN(DEBUG_MISSION, "[RCC MISSION] [THERMITE] - Scene has ended, resetting flags.")
		
			CLEAR_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_COMPONENT_REMOVED)
			CLEAR_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_OBJECT_REVEALED)
			CLEAR_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_OBJECT_HIDDEN)
			CLEAR_BIT(iThermiteLocalBitset[iOrderedPart], THERMITE_LOCAL_BITSET_REMOTE_BAG_COMPONENT_RESTORED)
		ENDIF
	ENDIF
	
ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Cash Grab -------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions relating to the Cash Grab minigame.  -------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

FUNC BOOL BAG_CAPACITY__CAN_ADD_LOOT_TO_BAG(FLOAT fWeightToAdd)
	IF NOT BAG_CAPACITY__IS_ENABLED()
		RETURN TRUE
	ENDIF
	
	RETURN (MC_playerBD[iLocalPart].sLootBag.fCurrentBagCapacity + fWeightToAdd) <= BAG_CAPACITY__GET_MAX_CAPACITY()

ENDFUNC

FUNC INT GET_LOOT_TYPE_FROM_MODEL(MODEL_NAMES mnLoot)
	
	IF IS_GOLD_PILE(mnLoot)
		RETURN ciLOOT_TYPE_GOLD
	ELIF IS_COKE_PILE(mnLoot)
		RETURN ciLOOT_TYPE_COKE
	ELIF IS_WEED_PILE(mnLoot)
		RETURN ciLOOT_TYPE_WEED
	ELIF IS_PAINTING(mnLoot)
		RETURN ciLOOT_TYPE_PAINTING
	ENDIF
	
	RETURN ciLOOT_TYPE_CASH
ENDFUNC

PROC BAG_CAPACITY__PROCESS_FULL_BAG_TICKER()
	IF MC_playerBD[iLocalPart].sLootBag.fCurrentBagCapacity >= BAG_CAPACITY__GET_MAX_CAPACITY()
		IF NOT IS_BIT_SET(iLocalBoolCheck32, LBOOL32_SENT_BAG_FULL_TICKER)
			BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_PlayerBagFull)
			SET_BIT(iLocalBoolCheck32, LBOOL32_SENT_BAG_FULL_TICKER)
		ENDIF
	ELSE
		CLEAR_BIT(iLocalBoolCheck32, LBOOL32_SENT_BAG_FULL_TICKER)
	ENDIF
ENDPROC

PROC BAG_CAPACITY__ADD_LOOT(FLOAT fWeightToAdd, INT iLootType, BOOL bForceLoot = FALSE)
	IF BAG_CAPACITY__CAN_ADD_LOOT_TO_BAG(fWeightToAdd)
	OR bForceLoot
		MC_playerBD[iLocalPart].sLootBag.fCurrentBagCapacity += fWeightToAdd
		PRINTLN("[BagCapacity] BAG_CAPACITY__ADD_LOOT - Bag is now at ", MC_playerBD[iLocalPart].sLootBag.fCurrentBagCapacity, "/", BAG_CAPACITY__GET_MAX_CAPACITY())
		MC_playerBD[iLocalPart].sLootBag.fCurrentCapacity[iLootType] += fWeightToAdd
		PRINTLN("[BagCapacity] BAG_CAPACITY__ADD_LOOT - Loot type ", iLootType," is now at ", MC_playerBD[iLocalPart].sLootBag.fCurrentCapacity[iLootType], "/", BAG_CAPACITY__GET_MAX_CAPACITY())
		
		sMissionLocalContinuityVars.sLootBag.fCurrentBagCapacity = MC_playerBD[iLocalPart].sLootBag.fCurrentBagCapacity
		PRINTLN("[BagCapacity][Continuity] BAG_CAPACITY__ADD_LOOT - Total bag capacity is now at ", sMissionLocalContinuityVars.sLootBag.fCurrentBagCapacity)
		sMissionLocalContinuityVars.sLootBag.fCurrentCapacity[iLootType] = MC_playerBD[iLocalPart].sLootBag.fCurrentCapacity[iLootType]
		PRINTLN("[BagCapacity][Continuity] BAG_CAPACITY__ADD_LOOT - Loot type ", iLootType," is now at ", sMissionLocalContinuityVars.sLootBag.fCurrentCapacity[iLootType])
		
		REQUEST_OBJECTIVE_TEXT_DELAY(ciOBJECTIVE_TEXT_DELAY_PLAYER, FALSE #IF IS_DEBUG_BUILD , "BAG_CAPACITY__ADD_LOOT - Weight changed" #ENDIF )
		
		BAG_CAPACITY__SET_MOST_GRABBED_LOOT_TYPE(iLootType)
		
		BAG_CAPACITY__PROCESS_FULL_BAG_TICKER()
		
	ENDIF
ENDPROC

FUNC FLOAT BAG_CAPACITY__GET_LOOT_WEIGHT_FOR_GRAB(MODEL_NAMES mnType, INT iLootType = -1)

	FLOAT fWeight = g_sMPTunables.fHeistBagCapacity_Cash
	#IF IS_DEBUG_BUILD
	IF ciBAG_CAPACITY_WEIGHT__CASH != 0.0
		fWeight = ciBAG_CAPACITY_WEIGHT__CASH
	ENDIF
	#ENDIF
		
	IF IS_COKE_TROLLEY(mnType)
	OR IS_COKE_PILE(mnType)
	OR iLootType = ciLOOT_TYPE_COKE
		fWeight = g_sMPTunables.fHeistBagCapacity_Coke
		#IF IS_DEBUG_BUILD
		IF ciBAG_CAPACITY_WEIGHT__COKE != 0.0
			fWeight = ciBAG_CAPACITY_WEIGHT__COKE
		ENDIF
		#ENDIF
	ELIF IS_GOLD_TROLLEY(mnType)
	OR IS_GOLD_PILE(mnType)
	OR iLootType = ciLOOT_TYPE_GOLD
		fWeight = g_sMPTunables.fHeistBagCapacity_Gold
		#IF IS_DEBUG_BUILD
		IF ciBAG_CAPACITY_WEIGHT__GOLD != 0.0
			fWeight = ciBAG_CAPACITY_WEIGHT__GOLD
		ENDIF
		#ENDIF
	ELIF IS_WEED_PILE(mnType)
	OR iLootType = ciLOOT_TYPE_WEED
		fWeight = g_sMPTunables.fHeistBagCapacity_Weed
		#IF IS_DEBUG_BUILD
		IF ciBAG_CAPACITY_WEIGHT__WEED != 0.0
			fWeight = ciBAG_CAPACITY_WEIGHT__WEED
		ENDIF
		#ENDIF
	ELIF IS_PAINTING(mnType)
	OR iLootType = ciLOOT_TYPE_PAINTING
		fWeight = g_sMPTunables.fHeistBagCapacity_Painting
		#IF IS_DEBUG_BUILD
		IF ciBAG_CAPACITY_WEIGHT__PAINTING != 0.0
			fWeight = ciBAG_CAPACITY_WEIGHT__PAINTING
		ENDIF
		#ENDIF
	ENDIF
	
	RETURN fWeight
ENDFUNC

FUNC INT CASH_GRAB_GET_NUMBER_OF_ITEMS_THIS_GRAB(MODEL_NAMES mnType, INT iGrabbed)
	
	INT iNumToGrab
	
	IF IS_GOLD_PILE(mnType)
		SWITCH iGrabbed
			CASE 1 iNumToGrab = 2 BREAK
			CASE 2 iNumToGrab = 4 BREAK
			CASE 3 iNumToGrab = 2 BREAK
			CASE 4 iNumToGrab = 4 BREAK
			CASE 5 iNumToGrab = 4 BREAK
			CASE 6 iNumToGrab = 4 BREAK
			CASE 7 iNumToGrab = 4 BREAK
		ENDSWITCH
	ELSE
		SWITCH iGrabbed
			CASE 1 	iNumToGrab = 5 BREAK
			CASE 2 	iNumToGrab = 5 BREAK
			CASE 3 	iNumToGrab = 4 BREAK
			CASE 4 	iNumToGrab = 3 BREAK
			CASE 5 	iNumToGrab = 2 BREAK
			CASE 6 	iNumToGrab = 4 BREAK
			CASE 7 	iNumToGrab = 6 BREAK
			CASE 8 	iNumToGrab = 6 BREAK
			CASE 9 	iNumToGrab = 8 BREAK
			CASE 10 iNumToGrab = 2 BREAK
		ENDSWITCH
	ENDIF
	
	FLOAT fWeight = BAG_CAPACITY__GET_LOOT_WEIGHT_FOR_GRAB(mnType) * iNumToGrab
	IF NOT BAG_CAPACITY__CAN_ADD_LOOT_TO_BAG(fWeight)
		PRINTLN("CASH_GRAB_GET_NUMBER_OF_ITEMS_THIS_GRAB - Not enough space for ", iNumToGrab)
		FLOAT fSpaceLeft = BAG_CAPACITY__GET_MAX_CAPACITY() - MC_playerBD[iLocalPart].sLootBag.fCurrentBagCapacity
		FLOAT fToGrab = fSpaceLeft / BAG_CAPACITY__GET_LOOT_WEIGHT_FOR_GRAB(mnType)
		iNumToGrab = CEIL(fToGrab)
		PRINTLN("CASH_GRAB_GET_NUMBER_OF_ITEMS_THIS_GRAB - fSpaceLeft: ", fSpaceLeft, " fToGrab: ", fToGrab, " iNumToGrab: ", iNumToGrab)
	ENDIF
	
	PRINTLN("CASH_GRAB_GET_NUMBER_OF_ITEMS_THIS_GRAB - iNumToGrab ", iNumToGrab)
	
	RETURN iNumToGrab
ENDFUNC

FUNC BOOL IS_THERE_ENOUGH_SPACE_IN_BAG_FOR_LOOT(MODEL_NAMES mnType)
	IF BAG_CAPACITY__IS_ENABLED()
		IF IS_GRAB_PILE(mnType)
			IF MC_playerBD[iLocalPart].sLootBag.fCurrentBagCapacity >= BAG_CAPACITY__GET_MAX_CAPACITY()
				RETURN FALSE
			ENDIF
		ELIF IS_PAINTING(mnType)
			IF NOT BAG_CAPACITY__CAN_ADD_LOOT_TO_BAG(BAG_CAPACITY__GET_LOOT_WEIGHT_FOR_GRAB(mnType))
				RETURN FALSE
			ENDIF
		ENDIF
	ENDIF
	
	RETURN TRUE
ENDFUNC	

FUNC FLOAT CASH_GRAB_GET_ANIMATION_RESUMPTION_PHASE_FROM_INT_GOLD_PILE(INT iValue)
	
	SWITCH iValue
		CASE 1 	RETURN 0.0958
		CASE 2 	RETURN 0.2087
		CASE 3 	RETURN 0.2971
		CASE 4 	RETURN 0.4157
		CASE 5 	RETURN 0.6179
		CASE 6 	RETURN 0.8007
		CASE 7 	RETURN 1.0
	ENDSWITCH
	
	RETURN 0.0
ENDFUNC

FUNC FLOAT CASH_GRAB_GET_ANIMATION_RESUMPTION_PHASE_FROM_INT_LOOT_PILE(INT iValue, BOOL bGold)
		
	IF bGold
		RETURN CASH_GRAB_GET_ANIMATION_RESUMPTION_PHASE_FROM_INT_GOLD_PILE(iValue)
	ENDIF
	
	SWITCH iValue
		CASE 1 	RETURN 0.0733
		CASE 2 	RETURN 0.1845
		CASE 3 	RETURN 0.2902
		CASE 4 	RETURN 0.3774
		CASE 5 	RETURN 0.4464
		CASE 6 	RETURN 0.5419
		CASE 7 	RETURN 0.6674
		CASE 8 	RETURN 0.7896
		CASE 9 	RETURN 0.8836
		CASE 10 RETURN 1.0
	ENDSWITCH
	
	RETURN 0.0
ENDFUNC

FUNC BOOL CREATE_MONEY_OBJECT()
	
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
		REQUEST_MODEL(HEI_PROP_HEIST_CASH_PILE)
		IF HAS_MODEL_LOADED(HEI_PROP_HEIST_CASH_PILE)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					PRINTLN("[RCC MISSION] CREATE_MONEY_OBJECT - GET_NUM_RESERVED_MISSION_OBJECTS: ", GET_NUM_RESERVED_MISSION_OBJECTS(FALSE))
					IF FMMC_CREATE_NET_OBJ(niMinigameObjects[1], HEI_PROP_HEIST_CASH_PILE, GET_ENTITY_COORDS(LocalPlayerPed), bIsLocalPlayerHost)
						FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
						SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
						ATTACH_ENTITY_TO_ENTITY(NET_TO_OBJ(niMinigameObjects[1]),LocalPlayerPed,GET_PED_BONE_INDEX(LocalPlayerPed,BONETAG_PH_L_HAND),<<0,0,0>>,<<0,0,0>>)
						SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
						SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
						SET_MODEL_AS_NO_LONGER_NEEDED(HEI_PROP_HEIST_CASH_PILE)
						
						PRINTLN("[RCC MISSION] CREATE_MONEY_OBJECT: successfully created money.")
						CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL CREATE_COKE_OBJECT()
	
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
		REQUEST_MODEL(INT_TO_ENUM(MODEL_NAMES, HASH("imp_prop_impexp_coke_pile")))
		IF HAS_MODEL_LOADED(INT_TO_ENUM(MODEL_NAMES, HASH("imp_prop_impexp_coke_pile")))
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					PRINTLN("[RCC MISSION] CREATE_COKE_OBJECT - GET_NUM_RESERVED_MISSION_OBJECTS: ", GET_NUM_RESERVED_MISSION_OBJECTS(FALSE))
					IF FMMC_CREATE_NET_OBJ(niMinigameObjects[1], INT_TO_ENUM(MODEL_NAMES, HASH("imp_prop_impexp_coke_pile")), GET_ENTITY_COORDS(LocalPlayerPed), bIsLocalPlayerHost)
						FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
						SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
						ATTACH_ENTITY_TO_ENTITY(NET_TO_OBJ(niMinigameObjects[1]),LocalPlayerPed,GET_PED_BONE_INDEX(LocalPlayerPed,BONETAG_PH_L_HAND),<<0,0,0>>,<<0,0,0>>)
						SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
						SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
						SET_MODEL_AS_NO_LONGER_NEEDED(INT_TO_ENUM(MODEL_NAMES, HASH("imp_prop_impexp_coke_pile")))
						
						PRINTLN("[RCC MISSION] CREATE_COKE_OBJECT: successfully created money.")
						CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL CREATE_DIAMOND_OBJECT()
	
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
		REQUEST_MODEL(INT_TO_ENUM(MODEL_NAMES, HASH("ch_Prop_Vault_Dimaondbox_01a")))
		IF HAS_MODEL_LOADED(INT_TO_ENUM(MODEL_NAMES, HASH("ch_Prop_Vault_Dimaondbox_01a")))
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					PRINTLN("[RCC MISSION] CREATE_COKE_OBJECT - GET_NUM_RESERVED_MISSION_OBJECTS: ", GET_NUM_RESERVED_MISSION_OBJECTS(FALSE))
					IF FMMC_CREATE_NET_OBJ(niMinigameObjects[1], INT_TO_ENUM(MODEL_NAMES, HASH("ch_Prop_Vault_Dimaondbox_01a")), GET_ENTITY_COORDS(LocalPlayerPed), bIsLocalPlayerHost)
						FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
						SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
						ATTACH_ENTITY_TO_ENTITY(NET_TO_OBJ(niMinigameObjects[1]),LocalPlayerPed,GET_PED_BONE_INDEX(LocalPlayerPed,BONETAG_PH_L_HAND),<<0,0,0>>,<<0,0,0>>)
						SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
						SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
						SET_MODEL_AS_NO_LONGER_NEEDED(INT_TO_ENUM(MODEL_NAMES, HASH("ch_Prop_Vault_Dimaondbox_01a")))
						
						PRINTLN("[RCC MISSION] CREATE_DIAMOND_OBJECT: successfully created Diamond Box.")
						CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL CREATE_GOLD_OBJECT()
	
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[1])
		REQUEST_MODEL(CH_PROP_GOLD_BAR_01A)
		IF HAS_MODEL_LOADED(CH_PROP_GOLD_BAR_01A)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					PRINTLN("[RCC MISSION] CREATE_COKE_OBJECT - GET_NUM_RESERVED_MISSION_OBJECTS: ", GET_NUM_RESERVED_MISSION_OBJECTS(FALSE))
					IF FMMC_CREATE_NET_OBJ(niMinigameObjects[1], CH_PROP_GOLD_BAR_01A, GET_ENTITY_COORDS(LocalPlayerPed), bIsLocalPlayerHost)
						FREEZE_ENTITY_POSITION(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
						SET_ENTITY_COLLISION(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
						ATTACH_ENTITY_TO_ENTITY(NET_TO_OBJ(niMinigameObjects[1]),LocalPlayerPed,GET_PED_BONE_INDEX(LocalPlayerPed,BONETAG_PH_L_HAND),<<0,0,0>>,<<0,0,0>>)
						SET_ENTITY_INVINCIBLE(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
						SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
						SET_MODEL_AS_NO_LONGER_NEEDED(CH_PROP_GOLD_BAR_01A)
						
						PRINTLN("[RCC MISSION] CREATE_GOLD_OBJECT: successfully created Gold Bar.")
						CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_MONEY)
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

PROC UPDATE_CASH_GRAB_SCRIPTED_CAMERA(S_CASH_GRAB_DATA &data, OBJECT_INDEX tempObj)

	CONST_FLOAT CAM_ROT_SPEED 			20.0
	CONST_FLOAT CAM_ROT_MIN				-9.0
	CONST_FLOAT CAM_ROT_MAX				9.0
	CONST_FLOAT CAM_HEIGHT_SPEED 		1.0
	CONST_FLOAT CAM_HEIGHT_MIN			-0.1
	CONST_FLOAT CAM_HEIGHT_MAX			0.5
	
	IF DOES_ENTITY_EXIST(tempObj)

		SWITCH data.eState
		
			CASE HBGS_INTRO_ANIM
			
				IF NOT DOES_CAM_EXIST(data.cameraIndex)
				
					//check if ped is playing intro anim first before starting camera animation
					IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
					//OR IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
					
						IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.050
						//IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, GET_HEIST_BAG_MINIGAME_ANIM_DICT(tempObj, IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS)), "intro")
					
							data.cameraIndex 	= CREATE_CAMERA(CAMTYPE_SCRIPTED, FALSE)

							SET_CAM_COORD(data.cameraIndex, GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vCashGrabCamAttachOffsetEnd))
							POINT_CAM_AT_ENTITY(data.cameraIndex, tempObj, vCashGrabCamPointOffsetEnd)
							SET_CAM_FOV(data.cameraIndex, 55.6419)
							
							SET_CAM_ACTIVE(data.cameraIndex, TRUE)
							SET_CAM_PARAMS(data.cameraIndex, GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vCashGrabCamAttachOffsetStart), vCashGrabCamRotationStart, 55.6419)
							SET_CAM_PARAMS(data.cameraIndex, GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vCashGrabCamAttachOffsetEnd), vCashGrabCamRotationEnd, 55.6419, 2000,
										   GRAPH_TYPE_DECEL, GRAPH_TYPE_DECEL)
							
							SHAKE_CAM(data.cameraIndex, "HAND_SHAKE", 0.1)
							
							data.vCamStartPos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vCashGrabCamAttachOffsetEnd)
							data.vCamPointPos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj, vCashGrabCamPointOffsetEnd)
							
							data.fCamRotOffset				= 0.0
							data.fDesiredCamRotOffset 		= 0.0
							data.fCamHeightOffset 			= 0.0
							data.fDesiredCamHeightOffset 	= 0.0
							
							IF NOT IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentyFour, ciOptionsBS24_ShowHUDDuringCashGrab)
								DISPLAY_HUD(FALSE)
								DISPLAY_RADAR(FALSE)
							ENDIF
							
							RENDER_SCRIPT_CAMS(TRUE, FALSE)
							
						ENDIF
					ENDIF

				ENDIF
				
			BREAK
			
			CASE HBGS_IDLE_ANIM
			CASE HBGS_GRAB_ANIM
			CASE HBGS_EXIT_ANIM
			
				IF DOES_CAM_EXIST(data.cameraIndex)
				
					VECTOR 	vPosDiff
					FLOAT 	fDesiredCamSpeedZ
					FLOAT 	fDesiredCamSpeedHeight
				
					vPosDiff 					= data.vCamStartPos - data.vCamPointPos
					fDesiredCamSpeedZ 			= GET_CONTROL_NORMAL(FRONTEND_CONTROL, INPUT_SCRIPT_LEFT_AXIS_X) * CAM_ROT_SPEED
					data.fDesiredCamRotOffset 	= data.fDesiredCamRotOffset +@ fDesiredCamSpeedZ
					
					#IF IS_DEBUG_BUILD
						DRAW_DEBUG_SPHERE(data.vCamStartPos, 0.025, 255, 0, 0)
						DRAW_DEBUG_SPHERE(data.vCamPointPos, 0.025, 0, 255, 0)
					#ENDIF
					
					IF data.fDesiredCamRotOffset > CAM_ROT_MAX
					      data.fDesiredCamRotOffset = CAM_ROT_MAX
					ELIF data.fDesiredCamRotOffset < CAM_ROT_MIN
					      data.fDesiredCamRotOffset = CAM_ROT_MIN
					ENDIF

					data.fCamRotOffset = COSINE_INTERP_FLOAT(data.fCamRotOffset, data.fDesiredCamRotOffset, 0.5)
					
					ROTATE_VECTOR_FMMC(vPosDiff, <<0.0, 0.0, data.fCamRotOffset>>)
					
					//Allow the player to move the camera up/down.
					fDesiredCamSpeedHeight = -GET_CONTROL_NORMAL(FRONTEND_CONTROL, INPUT_SCRIPT_LEFT_AXIS_Y) * CAM_HEIGHT_SPEED
					
					data.fDesiredCamHeightOffset = data.fDesiredCamHeightOffset +@ fDesiredCamSpeedHeight
					
					IF data.fDesiredCamHeightOffset > CAM_HEIGHT_MAX
						data.fDesiredCamHeightOffset = CAM_HEIGHT_MAX
					ELIF data.fDesiredCamHeightOffset < CAM_HEIGHT_MIN
						data.fDesiredCamHeightOffset = CAM_HEIGHT_MIN
					ENDIF
					
					data.fCamHeightOffset = COSINE_INTERP_FLOAT(data.fCamHeightOffset, data.fDesiredCamHeightOffset, 0.5)
					
					vPosDiff = vPosDiff + <<0.0, 0.0, data.fCamHeightOffset>>

					SET_CAM_COORD(data.cameraIndex, data.vCamPointPos + vPosDiff)
					
				ENDIF

			BREAK
		
		ENDSWITCH
		
	ENDIF

ENDPROC

FUNC BOOL IS_PLAYER_CLOSE_ENOUGH_TO_START_CASH_GRAB_INTRO(OBJECT_INDEX tempObj, STRING AnimDict, STRING sIntroAnim)

	VECTOR vObjectPosition 			= GET_ENTITY_COORDS(tempObj)
	VECTOR vObjectRotation 			= GET_ENTITY_ROTATION(tempObj)
	VECTOR vPlayerPosition			= GET_ENTITY_COORDS(LocalPlayerPed, FALSE)
	VECTOR vInitialOffsetRotation 	= GET_ANIM_INITIAL_OFFSET_ROTATION(AnimDict, sIntroAnim, vObjectPosition, vObjectRotation)
	VECTOR vInitialOffsetPosition 	= GET_ANIM_INITIAL_OFFSET_POSITION(AnimDict, sIntroAnim, vObjectPosition, vObjectRotation)

	FLOAT fDistFromAnimPosition		= VDIST(vPlayerPosition, vInitialOffsetPosition)
	FLOAT fHeadingDiffFromAnimStart = ABSF(GET_ENTITY_HEADING(LocalPlayerPed) - vInitialOffsetRotation.z)

	IF fHeadingDiffFromAnimStart > 180.0
		fHeadingDiffFromAnimStart -= 360.0
	ENDIF

	//DRAW_DEBUG_LINE(vPlayerPosition, vInitialOffsetPosition)
	//DRAW_DEBUG_TEXT_2D(GET_STRING_FROM_FLOAT(fDistFromAnimPosition), << 0.1, 0.2, 0.0 >>)
	//DRAW_DEBUG_TEXT_2D(GET_STRING_FROM_FLOAT(ABSF(fHeadingDiffFromAnimStart)), << 0.1, 0.3, 0.0 >>)

	IF (fDistFromAnimPosition < 0.315)
		IF ABSF(fHeadingDiffFromAnimStart) < 120.0
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_CASH_GRAB_RUN_ON_THIS_OBJECT()
	
	IF sInteractWithVars.eInteractWith_CurrentState != IW_STATE_IDLE
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC BOOL CASH_GRAB_CAN_LOCAL_PLAYER_USE()
	RETURN NOT IS_BROWSER_OPEN()
	AND NOT IS_PHONE_ONSCREEN()
	AND NOT IS_CUTSCENE_PLAYING()
	AND IS_PLAYER_CONTROL_ON(LocalPlayer)
ENDFUNC

FUNC BOOL CASH_GRAB_SHOULD_BE_BLOCKED(OBJECT_INDEX oiCashGrab)
	
	IF NOT DOES_ENTITY_EXIST(oiCashGrab)
		RETURN TRUE
	ENDIF
	
	VECTOR vCashGrabAngledArea1 = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(oiCashGrab, vCashGrabAngledAreaOffset1)
	VECTOR vCashGrabAngledArea2 = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(oiCashGrab, vCashGrabAngledAreaOffset2)
	
	IF NOT IS_ENTITY_IN_ANGLED_AREA(LocalPlayerPed, vCashGrabAngledArea1, vCashGrabAngledArea2, fCashGrabAngledAreaWidth, DEFAULT, DEFAULT, TM_ON_FOOT)
		RETURN FALSE
	ENDIF
	
	IF IS_COKE_TROLLEY(GET_ENTITY_MODEL(oiCashGrab))
		INT iSearchFlags = VEHICLE_SEARCH_FLAG_RETURN_LAW_ENFORCER_VEHICLES + VEHICLE_SEARCH_FLAG_RETURN_MISSION_VEHICLES + VEHICLE_SEARCH_FLAG_RETURN_RANDOM_VEHICLES + VEHICLE_SEARCH_FLAG_RETURN_VEHICLES_CONTAINING_GROUP_MEMBERS + VEHICLE_SEARCH_FLAG_RETURN_VEHICLES_CONTAINING_A_PLAYER + VEHICLE_SEARCH_FLAG_RETURN_VEHICLES_CONTAINING_A_DEAD_OR_DYING_PED + VEHICLE_SEARCH_FLAG_ALLOW_VEHICLE_OCCUPANTS_TO_BE_PERFORMING_A_SCRIPTED_TASK + VEHICLE_SEARCH_FLAG_ALLOW_LAW_ENFORCER_VEHICLES_WITH_WANTED_LEVEL
		VECTOR vCentre = vCashGrabAngledArea1 + ((vCashGrabAngledArea2 - vCashGrabAngledArea1) / 2.0)
		VEHICLE_INDEX viClosestVeh = GET_CLOSEST_VEHICLE(vCentre, 1.5, DUMMY_MODEL_FOR_SCRIPT, iSearchFlags)
		
		IF viClosestVeh != NULL
			IF DOES_VEHICLE_OVERLAP_ANGLED_AREA(viClosestVeh, vCashGrabAngledArea1, vCashGrabAngledArea2, fCashGrabAngledAreaWidth)
				RETURN TRUE
				PRINTLN("[RCC MISSION][CashGrab] - SHOULD_BLOCK_CASH_GRAB - Blocking Coke Grab as there is a vehicle in the way")
			ENDIF
		ENDIF
	ENDIF
								
	IF sInteractWithVars.iInteractWith_HelptextGiverIndex != -1
	OR sInteractWithVars.iInteractWith_LastFrameHelptextGiverIndex != -1
		PRINTLN("[RCC MISSION][CashGrab] - SHOULD_BLOCK_CASH_GRAB - An Interact-With is taking priority.")
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC CASH_GRAB_DISPLAY_HELP_TEXT_START(MODEL_NAMES mnCashGrabModel)

	IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentySix, ciOptionsBS26_LimitedCashGrabBagSize)
	AND g_TransitionSessionNonResetVars.iLocalPlayerCashGrabbed >= iMaxCashLocalPlayerCanCarry
		IF NOT IS_BIT_SET(iLocalBoolCheck20, LBOOL20_SHOWN_BAG_FULL_HELP)
			SET_BIT(iLocalBoolCheck20, LBOOL20_SHOWN_BAG_FULL_HELP)
			PRINT_HELP("MC_GRAB_FULL", DEFAULT_HELP_TEXT_TIME)
		ENDIF
	ELSE
		IF IS_COKE_TROLLEY(mnCashGrabModel)
			DISPLAY_MINIGAME_PROMPT("MC_GRAB_6")
		ELIF IS_DIAMOND_TROLLEY(mnCashGrabModel)
			DISPLAY_MINIGAME_PROMPT("MC_GRAB_7")
		ELIF IS_GOLD_TROLLEY(mnCashGrabModel)
			DISPLAY_MINIGAME_PROMPT("START_GRAB_2")
		ELSE
			DISPLAY_MINIGAME_PROMPT("MC_GRAB_1")
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL CASH_GRAB_ALLOW_TO_START(MODEL_NAMES mnCashGrabModel)
	
	IF BAG_CAPACITY__IS_ENABLED()
		IF NOT IS_THERE_ENOUGH_SPACE_IN_BAG_FOR_LOOT(mnCashGrabModel)
			RETURN FALSE
		ENDIF
	ELIF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentySix, ciOptionsBS26_LimitedCashGrabBagSize)
		IF g_TransitionSessionNonResetVars.iLocalPlayerCashGrabbed >= iMaxCashLocalPlayerCanCarry
			RETURN FALSE
		ENDIF
	ENDIF
	
	RETURN TRUE
	
ENDFUNC

PROC CASH_GRAB_INIT_STRUCT(INT iObj, OBJECT_INDEX oiCashGrab)
	MODEL_NAMES mnCashGrabModel = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iObj].mnInteractable_Model
	SWITCH g_FMMC_STRUCT.iDifficulity
		CASE DIFF_EASY 		sCashGrabData.fMissionDifficultyModifier = g_sMPTunables.fheist_difficulty_easy 	BREAK
		CASE DIFF_NORMAL 	sCashGrabData.fMissionDifficultyModifier = g_sMPTunables.fheist_difficulty_normal 	BREAK
		CASE DIFF_HARD 		sCashGrabData.fMissionDifficultyModifier = g_sMPTunables.fheist_difficulty_hard 	BREAK
		DEFAULT				sCashGrabData.fMissionDifficultyModifier = g_sMPTunables.fheist_difficulty_normal	BREAK
	ENDSWITCH
	
	sCashGrabData.iCashGrabOngoingInteractionIndex = GET_ONGOING_INTERACTION_INDEX(iObj)
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT - Setting iCashGrabOngoingInteractionIndex to ", sCashGrabData.iCashGrabOngoingInteractionIndex)
	
	// Uses an option on the cash grab object to decide the value
	sCashGrabData.iBonusCashPiles		= 0
	sCashGrabData.iBaseCashPileValue 	= g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iObj].sConsequences.iInteractable_CashConsequence
	sCashGrabData.iBonusCashPileValue	= g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iObj].sConsequences.iInteractable_CashConsequence
	sCashGrabData.fMissionDifficultyModifier = 1.0
	
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT - MC_ServerBD.sCashGrab.iCashGrabBasePilesGrabbed[",iObj,"]: ", MC_ServerBD.sCashGrab.iCashGrabBasePilesGrabbed[iObj])
	
	sCashGrabData.iBonusCashPilesGrabbed= MC_ServerBD.sCashGrab.iCashGrabBonusPilesGrabbed[iObj]
	sCashGrabData.iTotalCashPiles 		= MC_ServerBD.sCashGrab.iCashGrabBonusPilesGrabbed[iObj] + MC_ServerBD.sCashGrab.iCashGrabBasePilesGrabbed[iObj]
	
	IF IS_GOLD_TROLLEY(mnCashGrabModel)
		sCashGrabData.iTotalCashPiles += 23
	ENDIF
	
	#IF IS_DEBUG_BUILD
	IF bSingleItemCashGrab
		sCashGrabData.iTotalCashPiles = 44
	ENDIF
	#ENDIF
	
	IF IS_PED_WEARING_HIGH_HEELS(LocalPlayerPed)
		SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS)
	ELSE
		CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS)
	ENDIF
	
	sCashGrabData.sBagAnimDict = GET_HEIST_BAG_MINIGAME_ANIM_DICT(oiCashGrab, IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS))
	
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT: 	sCashGrabData.fMissionDifficultyModifier = ", sCashGrabData.fMissionDifficultyModifier)
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT:	sCashGrabData.iBaseCashPileValue = ", sCashGrabData.iBaseCashPileValue)
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT:	sCashGrabData.iBonusCashPileValue = ", sCashGrabData.iBonusCashPileValue)
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT:	sCashGrabData.iTotalCashPiles = ", sCashGrabData.iTotalCashPiles)
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT:	sCashGrabData.iBonusCashPiles = ", sCashGrabData.iBonusCashPiles)
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT:	sCashGrabData.iBonusCashPilesGrabbed = ", sCashGrabData.iBonusCashPilesGrabbed)
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT:	MC_ServerBD.sCashGrab.iCashGrabBonusPilesGrabbed[iObj] = ", MC_ServerBD.sCashGrab.iCashGrabBonusPilesGrabbed[iObj])
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT:	MC_ServerBD.sCashGrab.iCashGrabTotal[iObj] = ", MC_ServerBD.sCashGrab.iCashGrabTotal[iObj])
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT:	Wearing heels: ", BOOL_TO_STRING(IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS)))
	PRINTLN("[CashGrab] CASH_GRAB_INIT_STRUCT:	Bag Anim Dict: ", sCashGrabData.sBagAnimDict)
	
	//Reset any other cash grab variables.
	CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_BAG_REMOVED)
	CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_CASH_BAGGED)
	CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_ANIM_EVENTS_STARTED)
	CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_SKIP_WALK_AND_DO_INTRO)
	CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_BAG_PROP_LOCALLY_VISIBLE)
	
	
ENDPROC

PROC CASH_GRAB_SET_START_POSITION_AND_ROTATION_FOR_ANIM(STRING sAnim, OBJECT_INDEX oiCashGrab, VECTOR &vStartPosition, VECTOR &vStartRotation)
	vStartPosition = GET_ANIM_INITIAL_OFFSET_POSITION(sCashGrabData.sBagAnimDict, sAnim, GET_ENTITY_COORDS(oiCashGrab), GET_ENTITY_ROTATION(oiCashGrab))
	vStartRotation = GET_ANIM_INITIAL_OFFSET_ROTATION(sCashGrabData.sBagAnimDict, sAnim, GET_ENTITY_COORDS(oiCashGrab), GET_ENTITY_ROTATION(oiCashGrab))
ENDPROC

PROC CASH_GRAB_SET_NEW_STATE(INT iNewState)
	PRINTLN("[CashGrab] CASH_GRAB_SET_NEW_STATE - Setting state from ", iCashGrabState, " to ", iNewState)
	DEBUG_PRINTCALLSTACK()
	iCashGrabState = iNewState
ENDPROC

PROC CASH_GRAB_SET_NEW_ANIM_STATE(HEIST_BAG_GRAB_STATE eNewState)
	PRINTLN("[CashGrab] CASH_GRAB_SET_NEW_ANIM_STATE - Setting state from ", sCashGrabData.eState, " to ", eNewState)
	DEBUG_PRINTCALLSTACK()
	sCashGrabData.eState = eNewState
ENDPROC

PROC CASH_GRAB_DISPLAY_HELP_TEXT_CONTROLS(MODEL_NAMES mnCashGrabModel, INT iObj)
	SWITCH sCashGrabData.eState
		CASE HBGS_INTRO_ANIM
		CASE HBGS_IDLE_ANIM
		CASE HBGS_GRAB_ANIM
			IF DOES_CAM_EXIST(sCashGrabData.cameraIndex)
			OR IS_GRAB_PILE(mnCashGrabModel)
				IF IS_COKE_TROLLEY(mnCashGrabModel)
				OR IS_COKE_PILE(mnCashGrabModel)
				OR IS_WEED_PILE(mnCashGrabModel)
					IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iObj].iInteractableBS, ciInteractableBS_DisableBackingOut)
						IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_5_MK_b")
						ELSE
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_5_b")
						ENDIF
					ELSE
						IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_5_MK")
						ELSE
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_5")
						ENDIF
					ENDIF
				ELIF IS_DIAMOND_TROLLEY(mnCashGrabModel)
					IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iObj].iInteractableBS, ciInteractableBS_DisableBackingOut)
						IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_7_MK_b")
						ELSE
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_7_TP_b")
						ENDIF
					ELSE
						IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_7_MK")
						ELSE
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_7_TP")
						ENDIF
					ENDIF
				ELIF IS_GOLD_TROLLEY(mnCashGrabModel)
				OR IS_GOLD_PILE(mnCashGrabModel)
					IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iObj].iInteractableBS, ciInteractableBS_DisableBackingOut)
						IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_4b_b")
						ELSE
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_4_b")
						ENDIF
					ELSE
						IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_4b")
						ELSE
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_4")
						ENDIF
					ENDIF
				ELSE
					IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iObj].iInteractableBS, ciInteractableBS_DisableBackingOut)
						IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_3_MK_b")
						ELSE
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_3_b")
						ENDIF
					ELSE
						IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_3_MK")
						ELSE
							DISPLAY_MINIGAME_PROMPT("MC_GRAB_3")
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		BREAK
	ENDSWITCH
ENDPROC

FUNC BOOL CASH_GRAB_IS_ANIM_STAGE_RUNNING(STRING sPlayerAnim)
	RETURN NOT IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
	OR NOT IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
	OR NOT IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sCashGrabData.sBagAnimDict, sPlayerAnim)
ENDFUNC

FUNC STRING CASH_GRAB_GET_CASH_ANIM_NAME(MODEL_NAMES mnCashGrabModel)
	IF IS_LOOT_PILE(mnCashGrabModel)
		RETURN "grab_cash"
	ELIF IS_GOLD_PILE(mnCashGrabModel)
		RETURN "grab_gold"
	ENDIF
	
	RETURN "cart_cash_dissapear"
ENDFUNC

FUNC STRING CASH_GRAB_GET_INTRO_ANIM_NAME(MODEL_NAMES mnCashGrabModel)
	IF IS_GRAB_PILE(mnCashGrabModel)
		RETURN "enter"
	ENDIF
	
	RETURN "intro"
ENDFUNC

PROC CASH_GRAB_FACIAL_ANIM(STRING sFacialAnim, MODEL_NAMES mnCashGrabModel)
	IF IS_GRAB_PILE(mnCashGrabModel)
		PLAY_FACIAL_ANIM(LocalPlayerPed, sFacialAnim, sCashGrabData.sBagAnimDict)
	ENDIF
ENDPROC

				
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Cash Grab - Walk up
// ##### Description: <DESCRIPTION>
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC CASH_GRAB_PROCESS_WALK_UP_ANIM(OBJECT_INDEX oiCashGrab, MODEL_NAMES mnCashGrabModel)
	
	SET_PED_CAN_LEG_IK(LocalPlayerPed, FALSE)
	CREATE_BAG_OBJECTS_AT_POSITION(GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(oiCashGrab, << 0.0, 0.0, -2.0 >>), TRUE)

	IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(oiCashGrab)
		NETWORK_REQUEST_CONTROL_OF_ENTITY(oiCashGrab)
	ENDIF

	IF bPlayerToUseOK
		IF GET_SCRIPT_TASK_STATUS(LocalPlayerPed,SCRIPT_TASK_PERFORM_SEQUENCE) = FINISHED_TASK
		OR HAS_NET_TIMER_EXPIRED(tdHackTimer, DEFAULT_TIME_BEFORE_WARP / 2)
		OR IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_WALK_TASK_GIVEN_EARLY)
		OR IS_PLAYER_CLOSE_ENOUGH_TO_START_CASH_GRAB_INTRO(oiCashGrab, sCashGrabData.sBagAnimDict, CASH_GRAB_GET_INTRO_ANIM_NAME(mnCashGrabModel))
			IF NETWORK_HAS_CONTROL_OF_ENTITY(oiCashGrab)
			
				REINIT_NET_TIMER(tdHackTimer)
				SET_PED_PROOFS_FOR_MINIGAME(LocalPlayerPed)
			
				CASH_GRAB_SET_NEW_ANIM_STATE(HBGS_INTRO_ANIM)
			ENDIF
		ENDIF
	ENDIF
ENDPROC	

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Cash Grab - Intro
// ##### Description: Functions for the intro stage of cash grab
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC CASH_GRAB_INTRO_SYNC_SCENE_ADD_BAG(MODEL_NAMES mnCashGrabModel)
	IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[0]))
													
		STRING sBagAnimDictName, sBagAnimName
		
		sBagAnimDictName = sCashGrabData.sBagAnimDict
	
		IF IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS)
			IF SHOULD_USE_SUIT_BAG_ANIMS()
				sBagAnimName = "bag_intro_suit"
			ELSE
				IF SHOULD_USE_ARMOUR_BAG_ANIMS()
					sBagAnimName = "bag_intro"
				ELSE
					sBagAnimName = "bag_inro_no_armour"
				ENDIF
			ENDIF
		ELSE
			IF SHOULD_USE_SUIT_BAG_ANIMS()
				sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_intro_suit_female", "bag_intro_suit")
			ELSE
				IF SHOULD_USE_ARMOUR_BAG_ANIMS()
					sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_intro_female", "bag_intro")
				ELSE
					sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_inro_no_armour_female", "bag_inro_no_armour")
				ENDIF
			ENDIF
		ENDIF
		
		IF IS_GRAB_PILE(mnCashGrabModel)
			sBagAnimName =  "enter_bag"
		ENDIF
		
		PRINTLN("[CashGrab] CASH_GRAB_INTRO_SYNC_SCENE_ADD_BAG - Playing bag HBGS_INTRO_ANIM synched scene animation ", sBagAnimDictName, "/", sBagAnimName, ".")
		NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), MC_playerBD[iPartToUse].iSynchSceneID,
												 sBagAnimDictName, sBagAnimName, INSTANT_BLEND_IN, NORMAL_BLEND_OUT)

		FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(NET_TO_OBJ(niMinigameObjects[0]))
	ENDIF
ENDPROC

PROC CASH_GRAB_INTRO_SYNC_SCENE_ADD_PLAYER(MODEL_NAMES mnCashGrabModel)
	TASK_CLEAR_LOOK_AT(LocalPlayerPed)
	
	STRING sIntroAnim = CASH_GRAB_GET_INTRO_ANIM_NAME(mnCashGrabModel)
	
	PRINTLN("[CashGrab] CASH_GRAB_INTRO_SYNC_SCENE_ADD_PLAYER - ", sCashGrabData.sBagAnimDict, " / ", CASH_GRAB_GET_INTRO_ANIM_NAME(mnCashGrabModel))
	
	NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID,
										  sCashGrabData.sBagAnimDict, sIntroAnim,
										  WALK_BLEND_IN, NORMAL_BLEND_OUT,
										  SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_USE_PHYSICS
										  | SYNCED_SCENE_ON_ABORT_STOP_SCENE, RBF_VEHICLE_IMPACT | RBF_PLAYER_IMPACT, WALK_BLEND_IN)
	FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed, DEFAULT, TRUE)
ENDPROC

PROC CASH_GRAB_PROCESS_INTRO_ANIM(OBJECT_INDEX oiCashGrab, MODEL_NAMES mnCashGrabModel)
	
	IF CASH_GRAB_IS_ANIM_STAGE_RUNNING(CASH_GRAB_GET_INTRO_ANIM_NAME(mnCashGrabModel))
		
		IF bPlayerToUseOK
			//create bag prop under the map/trolley initially
			IF CREATE_BAG_OBJECTS_AT_POSITION(GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(oiCashGrab, << 0.0, 0.0, -2.0 >>))
				
				IF IS_COKE_TROLLEY(mnCashGrabModel)
					CREATE_COKE_OBJECT()
				ELIF IS_DIAMOND_TROLLEY(mnCashGrabModel)
					CREATE_DIAMOND_OBJECT()
				ELIF IS_GOLD_TROLLEY(mnCashGrabModel)
					CREATE_GOLD_OBJECT()
				ELSE
					CREATE_MONEY_OBJECT()
				ENDIF
				
				IF NETWORK_HAS_CONTROL_OF_ENTITY(oiCashGrab)
					REMOVE_DECALS_FROM_OBJECT(oiCashGrab)
				ELSE
					NETWORK_REQUEST_CONTROL_OF_ENTITY(oiCashGrab)
				ENDIF
				
				//create player synchronised scene
				MC_playerBD[iPartToUse].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(oiCashGrab), GET_ENTITY_ROTATION(oiCashGrab), EULER_YXZ, TRUE, FALSE)
				
				//play bag animation							  
				CASH_GRAB_INTRO_SYNC_SCENE_ADD_BAG(mnCashGrabModel)
				
				//task player
				CASH_GRAB_INTRO_SYNC_SCENE_ADD_PLAYER(mnCashGrabModel)
											
				//start synchronised scene
				NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
				
				//create trolley synchronised scene
				PRINTLN("[RUN_CASH_GRAB_MINIGAME]  starting idle animation at phase: ", sCashGrabData.fGrabPhase)
				sCashGrabData.iTrolleySceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(oiCashGrab),
																			  GET_ENTITY_ROTATION(oiCashGrab),
																			  EULER_YXZ, TRUE, FALSE, DEFAULT,
																			  sCashGrabData.fGrabPhase, 0.0)	
			
				//play trolley animation
				IF DOES_ENTITY_EXIST(oiCashGrab)
					NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(oiCashGrab, sCashGrabData.iTrolleySceneID,
															 sCashGrabData.sBagAnimDict ,CASH_GRAB_GET_CASH_ANIM_NAME(mnCashGrabModel),
															 INSTANT_BLEND_IN, SLOW_BLEND_OUT, SYNCED_SCENE_USE_PHYSICS)
					FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(oiCashGrab)
				ENDIF
		
				//start trolley synchronised scene
				NETWORK_START_SYNCHRONISED_SCENE(sCashGrabData.iTrolleySceneID)
								
				CASH_GRAB_FACIAL_ANIM("enter_facial", mnCashGrabModel)
				
			ENDIF
		ENDIF

	ELSE //when intro scene is running
	
		IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
	
			//swap the variation bag with bag object once the bag animation is playing
			IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[0]))
				IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.340
					//remove player bag
					IF NOT IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_BAG_REMOVED)
						REMOVE_PLAYER_BAG()
						SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_BAG_REMOVED)															
					ELSE
						//make the prop bag appear
						IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)  
							IF NOT IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(niMinigameObjects[0]))
								//make the bag prop visible once the anim is playing and streaming requests are done
								SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_BAG_PROP_LOCALLY_VISIBLE)
								SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[0]), TRUE)
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			ENDIF

			//move into idle state at the end of intro synched scene
			IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) >= 0.99
				CASH_GRAB_SET_NEW_ANIM_STATE(HBGS_IDLE_ANIM)
			ENDIF
			
		ENDIF
	
	ENDIF
ENDPROC


				
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Cash Grab - Idle
// ##### Description: Functions for the idle stage of cash grab
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROC CASH_GRAB_IDLE_SYNC_SCENE_ADD_BAG(MODEL_NAMES mnCashGrabModel)
	IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[0]))
		
		STRING sBagAnimDictName, sBagAnimName
					
		sBagAnimDictName = sCashGrabData.sBagAnimDict
	
		IF IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS)
			IF SHOULD_USE_SUIT_BAG_ANIMS()
				sBagAnimName = "bag_grab_idle_suit"
			ELSE
				IF SHOULD_USE_ARMOUR_BAG_ANIMS()
					sBagAnimName = "bag_grab_idle"
				ELSE
					sBagAnimName = "bag_grab_idle_no_armour"
				ENDIF
			ENDIF
		ELSE
			IF SHOULD_USE_SUIT_BAG_ANIMS()
				sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_grab_idle_suit_female",  "bag_grab_idle_suit")
			ELSE
				IF SHOULD_USE_ARMOUR_BAG_ANIMS()
					sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_grab_idle_female",  "bag_grab_idle")
				ELSE
					sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_grab_idle_no_armour_female", "bag_grab_idle_no_armour")
				ENDIF
			ENDIF
		ENDIF
		
		IF IS_GRAB_PILE(mnCashGrabModel)
			sBagAnimName = "grab_idle_bag"
		ENDIF
		
		PRINTLN("[RUN_CASH_GRAB_MINIGAME] Playing bag HBGS_IDLE_ANIM synched scene animation ", sBagAnimDictName, "/", sBagAnimName, ".")
		NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), MC_playerBD[iPartToUse].iSynchSceneID,
												 sBagAnimDictName, sBagAnimName, REALLY_SLOW_BLEND_IN, SLOW_BLEND_OUT)
													 
		//FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(NET_TO_OBJ(niMinigameObjects[0]))
	ENDIF
ENDPROC

PROC CASH_GRAB_PROCESS_IDLE_CONTROLS(INT iObj)
	
	IF (IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL) AND IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_CURSOR_CANCEL))
	OR (NOT IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL) AND IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL))
	OR (IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentySix, ciOptionsBS26_LimitedCashGrabBagSize) AND g_TransitionSessionNonResetVars.iLocalPlayerCashGrabbed >= iMaxCashLocalPlayerCanCarry)
		IF NOT IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iObj].iInteractableBS, ciInteractableBS_DisableBackingOut)
			CASH_GRAB_SET_NEW_ANIM_STATE(HBGS_EXIT_ANIM)
			EXIT
		ENDIF
	ENDIF
	
	IF (IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL) AND IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_CURSOR_ACCEPT))
	OR (NOT IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL) AND IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_ACCEPT))
		CASH_GRAB_SET_NEW_ANIM_STATE(HBGS_GRAB_ANIM)
	ENDIF

ENDPROC

PROC CASH_GRAB_PROCESS_IDLE_ANIM(OBJECT_INDEX oiCashGrab, MODEL_NAMES mnCashGrabModel, INT iObj)

	IF CASH_GRAB_IS_ANIM_STAGE_RUNNING("grab_idle")
		//handle trolley
		
			//create trolley synchronised scene
			PRINTLN("[RUN_CASH_GRAB_MINIGAME]  starting idle animation at phase: ", sCashGrabData.fGrabPhase)
			sCashGrabData.iTrolleySceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(oiCashGrab),
																			  GET_ENTITY_ROTATION(oiCashGrab),
																			  EULER_YXZ, TRUE, FALSE, DEFAULT,
																			  sCashGrabData.fGrabPhase, 0.0)
			PRINTLN("[RUN_CASH_GRAB_MINIGAME] HBGS_IDLE_ANIM Starting scene sCashGrabData.iTrolleySceneID with id ", sCashGrabData.iTrolleySceneID, " and rate 0.0")
			PRINTLN("[RUN_CASH_GRAB_MINIGAME] HBGS_IDLE_ANIM Local scene id from network id for sCashGrabData.iTrolleySceneID is ", NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
							
			//play trolley animation
			IF DOES_ENTITY_EXIST(oiCashGrab)
				NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(oiCashGrab, sCashGrabData.iTrolleySceneID,
														 sCashGrabData.sBagAnimDict  ,CASH_GRAB_GET_CASH_ANIM_NAME(mnCashGrabModel),
														 INSTANT_BLEND_IN, SLOW_BLEND_OUT, SYNCED_SCENE_USE_PHYSICS)
				FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(oiCashGrab)
			ENDIF
			
			
			//start trolley synchronised scene
			NETWORK_START_SYNCHRONISED_SCENE(sCashGrabData.iTrolleySceneID)
		
		//handle player and bag
		
		//create player synchronised scene
		MC_playerBD[iPartToUse].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(oiCashGrab), GET_ENTITY_ROTATION(oiCashGrab), EULER_YXZ, FALSE, TRUE)
		
		//play bag animation							  
		CASH_GRAB_IDLE_SYNC_SCENE_ADD_BAG(mnCashGrabModel)
		
		//task player 
		NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID,
											  sCashGrabData.sBagAnimDict , "grab_idle",
											  REALLY_SLOW_BLEND_IN, NORMAL_BLEND_OUT,
											  SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_USE_PHYSICS
											  | SYNCED_SCENE_ON_ABORT_STOP_SCENE, RBF_VEHICLE_IMPACT | RBF_PLAYER_IMPACT)
		FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed, DEFAULT, TRUE)
									
		//start player synchronised scene
		NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
		
		CASH_GRAB_FACIAL_ANIM("grab_idle_facial", mnCashGrabModel)

	ELSE	//when idle scene is running
	
		//print trolley scene information
		IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
			PRINTLN("[RUN_CASH_GRAB_MINIGAME] HBGS_IDLE_ANIM: Trolley scene information 
					  sCashGrabData.iTrolleySceneID = ", sCashGrabData.iTrolleySceneID,
					" local id from sCashGrabData.iTrolleySceneID = ", NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID),
					" scene phase = ", GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)),
					" scene rate = ", GET_SYNCHRONIZED_SCENE_RATE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)))
		ENDIF
	
		//check for player input
		IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
			IF NOT IS_PAUSE_MENU_ACTIVE()
				
				CASH_GRAB_PROCESS_IDLE_CONTROLS(iObj)
				
			ENDIF
		ENDIF
	
	ENDIF
ENDPROC


				
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Cash Grab - Grab
// ##### Description: Functions for the grab state
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC CASH_GRAB_GRAB_SYNC_SCENE_ADD_BAG(MODEL_NAMES mnCashGrabModel)
	IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[0]))
		
			STRING sBagAnimDictName, sBagAnimName
						
			sBagAnimDictName = sCashGrabData.sBagAnimDict 
		
			IF IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS)
				IF SHOULD_USE_SUIT_BAG_ANIMS()
					sBagAnimName = "bag_grab_suit"
				ELSE
					IF SHOULD_USE_ARMOUR_BAG_ANIMS()
						sBagAnimName = "bag_grab"
					ELSE
						sBagAnimName = "bag_grab_no_armour"
					ENDIF
				ENDIF
			ELSE
				IF SHOULD_USE_SUIT_BAG_ANIMS()
					sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_grab_suit_female",  "bag_grab_suit")
				ELSE
					IF SHOULD_USE_ARMOUR_BAG_ANIMS()
						sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_grab_female",  "bag_grab")
					ELSE
						sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_grab_no_armour_female", "bag_grab_no_armour")
					ENDIF
				ENDIF
			ENDIF
			
			IF IS_GRAB_PILE(mnCashGrabModel)
				sBagAnimName = "grab_bag"
			ENDIF
			
			PRINTLN("[RUN_CASH_GRAB_MINIGAME] Playing bag HBGS_GRAB_ANIM synched scene animation ", sBagAnimDictName, "/", sBagAnimName, ".")
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), sCashGrabData.iTrolleySceneID,
													 sBagAnimDictName, sBagAnimName, REALLY_SLOW_BLEND_IN, NORMAL_BLEND_OUT)
			
			FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(NET_TO_OBJ(niMinigameObjects[0]))
		ENDIF
ENDPROC

FUNC BOOL CASH_GRAB_HAS_LOOT_BEEN_BAGGED(PED_INDEX ped, MODEL_NAMES mnCashGrabModel)
	IF IS_ENTITY_PLAYING_ANIM(ped, sCashGrabData.sBagAnimDict, "grab")
		STRING sAnimEvent = "RELEASE_CASH_DESTROY"
		IF IS_GRAB_PILE(mnCashGrabModel)
			sAnimEvent = "LOOTED"
		ENDIF
		RETURN HAS_ANIM_EVENT_FIRED(ped, GET_HASH_KEY(sAnimEvent))
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC CASH_GRAB_PROCESS_GRAB_ANIM(OBJECT_INDEX oiCashGrab, MODEL_NAMES mnCashGrabModel, INT iObj)
	IF NOT IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sCashGrabData.sBagAnimDict , "grab")
											
		//create trolley synchronised scene
		sCashGrabData.iTrolleySceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(oiCashGrab),
																		  GET_ENTITY_ROTATION(oiCashGrab),
																		  EULER_YXZ, TRUE, FALSE, DEFAULT,
																		  sCashGrabData.fGrabPhase, 1.0)

		//play bag animation							  
		CASH_GRAB_GRAB_SYNC_SCENE_ADD_BAG(mnCashGrabModel)
		
		//task player 
		NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, sCashGrabData.iTrolleySceneID,
											  sCashGrabData.sBagAnimDict, "grab",
											  SLOW_BLEND_IN, SLOW_BLEND_OUT,
											  SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_USE_PHYSICS
											  | SYNCED_SCENE_ON_ABORT_STOP_SCENE, RBF_VEHICLE_IMPACT | RBF_PLAYER_IMPACT)
		
		//play trolley animation
		IF DOES_ENTITY_EXIST(oiCashGrab)
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(oiCashGrab, sCashGrabData.iTrolleySceneID,
													 sCashGrabData.sBagAnimDict, CASH_GRAB_GET_CASH_ANIM_NAME(mnCashGrabModel),
													 INSTANT_BLEND_IN, SLOW_BLEND_OUT, SYNCED_SCENE_USE_PHYSICS)
			FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(oiCashGrab)
		ENDIF
									
		//start trolley synchronised scene
		NETWORK_START_SYNCHRONISED_SCENE(sCashGrabData.iTrolleySceneID)

		RESET_CASH_GRAB_SPEED(sCashGrabData)
		
		CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_GRAB_ANIM_STOPPED)
		
		CASH_GRAB_FACIAL_ANIM("grab_facial", mnCashGrabModel)
	
	ELSE	//when grab scene is running
		
		FLOAT fMaxSpeed 
		fMaxSpeed = 1.5
		IF IS_GOLD_TROLLEY(mnCashGrabModel)
			fMaxSpeed = 1.2
		ENDIF
		
		UPDATE_CASH_GRAB_SPEED(sCashGrabData, 0.75, fMaxSpeed)
		
		//hide and unhide the cash pile prop in player's hand based on grab anim events
		IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sCashGrabData.sBagAnimDict, "grab")
			IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, GET_HASH_KEY("CASH_APPEAR"))
				PRINTLN(GET_THIS_SCRIPT_NAME(), ": Anim event CASH_APPEAR fired at phase ", GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)), ".")
				IF NOT IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_ANIM_EVENTS_STARTED)
					IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[1])) AND NOT IS_ENTITY_DEAD(NET_TO_OBJ(niMinigameObjects[1]))
						SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), TRUE)
						SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_ANIM_EVENTS_STARTED)
						PRINTLN(GET_THIS_SCRIPT_NAME(), ": Received anim event CASH_APPEAR at phase ", GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)), ".")
					ENDIF
				ENDIF
			ENDIF
			IF NOT IS_GRAB_PILE(mnCashGrabModel)
				IF CASH_GRAB_HAS_LOOT_BEEN_BAGGED(LocalPlayerPed, mnCashGrabModel)
					PRINTLN(GET_THIS_SCRIPT_NAME(), ": Anim event RELEASE_CASH_DESTROY fired at phase ", GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)), ".")
					IF IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_ANIM_EVENTS_STARTED)
						IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[1]))
						AND NOT IS_ENTITY_DEAD(NET_TO_OBJ(niMinigameObjects[1]))
							SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
							SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_CASH_BAGGED)
							CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_ANIM_EVENTS_STARTED)
							PRINTLN(GET_THIS_SCRIPT_NAME(), ": Received anim event RELEASE_CASH_DESTROY at phase ", GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)), ".")
						ENDIF
					ENDIF
				ENDIF
				IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, GET_HASH_KEY("EXIT"))
					PRINTLN(GET_THIS_SCRIPT_NAME(), ": Anim event EXIT fired at phase ", GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)), ".")
					IF IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_ANIM_EVENTS_STARTED)
						IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[1]))
						AND NOT IS_ENTITY_DEAD(NET_TO_OBJ(niMinigameObjects[1]))
							SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[1]), FALSE)
							SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_CASH_BAGGED)
							CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_ANIM_EVENTS_STARTED)
							PRINTLN(GET_THIS_SCRIPT_NAME(), ": Received anim event RELEASE_CASH_DESTROY at phase ", GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)), ".")
						ENDIF
					ENDIF
				ENDIF
			ELSE
				IF CASH_GRAB_HAS_LOOT_BEEN_BAGGED(LocalPlayerPed, mnCashGrabModel)
					PRINTLN(GET_THIS_SCRIPT_NAME(), ": Anim event LOOTED fired at phase ", GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)), ".")
					SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_CASH_BAGGED)
				ENDIF
				
				IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, GET_HASH_KEY("EXIT"))
					PRINTLN(GET_THIS_SCRIPT_NAME(), ": Anim event EXIT fired at phase ", GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)), ".")
					SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_CASH_BAGGED)
				ENDIF
			ENDIF
		ENDIF
	
		//set the phase and rate of the synched scene
		IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
		
			//keep setting the scene rate based on speed calculated from player input
			SET_SYNCHRONIZED_SCENE_RATE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID), sCashGrabData.fGrabSpeed)
			
			//update this value as we need it for the progress bar
			sCashGrabData.fGrabPhase = GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
		ENDIF
		
		//check for minigame completion
		//and for grabbing interruption
		PRINTLN("[KH][CashGrab_SPAM] PROCESS_CASH_GRAB - Start of End of CASH_GRAB_PROCESS_GRAB_ANIM")
		IF NOT IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_MINIGAME_COMPLETED)
			
			//check for player input
			IF NOT IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_GRAB_ANIM_STOPPED)
				IF NOT IS_PAUSE_MENU_ACTIVE()
					IF (IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL) AND IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_CURSOR_CANCEL))
					OR (NOT IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL) AND IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL))
					OR (IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentySix, ciOptionsBS26_LimitedCashGrabBagSize) AND g_TransitionSessionNonResetVars.iLocalPlayerCashGrabbed >= iMaxCashLocalPlayerCanCarry)
						SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_GRAB_ANIM_STOPPED)
					ENDIF
				ENDIF
			ENDIF
			
			IF IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_CASH_BAGGED)
			
				//increment the number of piles grabbed
				sCashGrabData.iTotalCashPiles++
			
				IF sCashGrabData.fGrabSpeed < 1.0
				OR IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_GRAB_ANIM_STOPPED)
									
					sCashGrabData.fGrabPhase = CASH_GRAB_GET_ANIMATION_RESUMPTION_PHASE_FROM_INT_LOOT_PILE(sCashGrabData.iTotalCashPiles, IS_GOLD_PILE(mnCashGrabModel))
				
					CASH_GRAB_SET_NEW_ANIM_STATE(HBGS_IDLE_ANIM)

				ENDIF
				
				IF IS_BIT_SET(g_FMMC_STRUCT.iPointAwardsBS, ciFMMC_USE_SCORE_OFF_RULE_MINIGAMES)
					IF IS_LOW_CASH_TROLLEY(mnCashGrabModel)
						iLowCashStacksGrabbed++
						IF iLowCashStacksGrabbed = 15
							iLowCashStacksGrabbed = 0
						ENDIF
					ELSE
						iCashStacksGrabbed++
						IF iCashStacksGrabbed = 9
							iCashStacksGrabbed = 0
						ENDIF
					ENDIF
				ENDIF
				
				INT iStacksToGrab = CASH_GRAB_GET_NUMBER_OF_ITEMS_THIS_GRAB(mnCashGrabModel, sCashGrabData.iTotalCashPiles)
				
				IF BAG_CAPACITY__IS_ENABLED()
					INT iLooted
					FOR iLooted = 0 TO iStacksToGrab-1
						BAG_CAPACITY__ADD_LOOT(BAG_CAPACITY__GET_LOOT_WEIGHT_FOR_GRAB(mnCashGrabModel), GET_LOOT_TYPE_FROM_MODEL(mnCashGrabModel), TRUE)
					ENDFOR
				ENDIF
								
				IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iObj].iInteractableBS, ciInteractableBS_SlowPlayerDown)
				AND MC_playerBD[iLocalPart].sLootBag.iStolenGoods < ciSTOLEN_GOODS_SLOW_SCALE_END
					INT iStolenGoodsJustGrabbed = iStacksToGrab
					IF IS_GOLD_PILE(mnCashGrabModel)
						iStolenGoodsJustGrabbed *= ciSTOLEN_GOODS_GOLD_MULTIPLIER
					ENDIF
					MC_playerBD[iLocalPart].sLootBag.iStolenGoods += iStolenGoodsJustGrabbed
					
					sMissionLocalContinuityVars.sLootBag.iStolenGoods = MC_playerBD[iLocalPart].sLootBag.iStolenGoods
					PRINTLN("[CONTINUITY][CashGrab] PROCESS_CASH_GRAB - sMissionLocalContinuityVars.sLootBag.iStolenGoods = ", sMissionLocalContinuityVars.sLootBag.iStolenGoods)
					
					IF NOT IS_BIT_SET(MC_playerBD[iLocalPart].sLootBag.iLootBitSet, ciLootBitset_StolenGoods_Heavy)
					AND (IS_GOLD_TROLLEY(mnCashGrabModel) 
						OR IS_GOLD_PILE(mnCashGrabModel))
						
						SET_BIT(MC_playerBD[iLocalPart].sLootBag.iLootBitSet, ciLootBitset_StolenGoods_Heavy)
						sMissionLocalContinuityVars.sLootBag.iLootBitSet = MC_playerBD[iLocalPart].sLootBag.iLootBitSet
						PRINTLN("[CONTINUITY][CashGrab] PROCESS_CASH_GRAB - Setting stolen goods as heavy")
					ELIF NOT IS_BIT_SET(MC_playerBD[iLocalPart].sLootBag.iLootBitSet, ciLootBitset_StolenGoods_Medium)
					AND (IS_COKE_TROLLEY(mnCashGrabModel)
						OR IS_COKE_PILE(mnCashGrabModel)
						OR IS_WEED_PILE(mnCashGrabModel))
						
						SET_BIT(MC_playerBD[iLocalPart].sLootBag.iLootBitSet, ciLootBitset_StolenGoods_Medium)
						sMissionLocalContinuityVars.sLootBag.iLootBitSet = MC_playerBD[iLocalPart].sLootBag.iLootBitSet
						PRINTLN("[CONTINUITY][CashGrab] PROCESS_CASH_GRAB - Setting stolen goods as medium")
					ENDIF
					PRINTLN("[CashGrab] PROCESS_CASH_GRAB - iStolenGoods: ", MC_playerBD[iLocalPart].sLootBag.iStolenGoods)
				ENDIF
				
				BOOL bIsFinalCashPile = GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)) >= 1.0
				
				//check for bonus value cash piles, their counter is incremented when host processes script event
				//check for local number of bonus piles grabbed as network lag can make the bonus piles count be out of sync, see B*2097960						
				IF 	MC_ServerBD.sCashGrab.iCashGrabBonusPilesGrabbed[iObj] < sCashGrabData.iBonusCashPiles
				AND sCashGrabData.iBonusCashPilesGrabbed < sCashGrabData.iBonusCashPiles
					PRINTLN("[CashGrab] PROCESS_CASH_GRAB - Adding bonus cash pile")
					
					INT iCashValue = sCashGrabData.iBonusCashPileValue * iStacksToGrab
					
					//broadcast event about bonus cash pile grabbed
					BROADCAST_SCRIPT_EVENT_GRAB_CASH(iObj, iCashValue, sCashGrabData.iTotalCashPiles, TRUE, bIsFinalCashPile, IS_LOW_CASH_TROLLEY(mnCashGrabModel))
					
					IF bIsFinalCashPile
						IF sCashGrabData.iCashGrabOngoingInteractionIndex > -1
							PRINTLN("[CashGrab][Interactable ", iObj, "] PROCESS_CASH_GRAB | Setting ciONGOING_INTERACTION_BS__CASH_GRAB_COMPLETE (Bonus Cash Pile)")
							SET_BIT(sOngoingInteractionVars[sCashGrabData.iCashGrabOngoingInteractionIndex].iOngoingInteractionBS, ciONGOING_INTERACTION_BS__CASH_GRAB_COMPLETE)
						ELSE
							PRINTLN("[CashGrab][Interactable ", iObj, "] PROCESS_CASH_GRAB | iCashGrabOngoingInteractionIndex is invalid!!")
							ASSERTLN("[CashGrab][Interactable ", iObj, "] PROCESS_CASH_GRAB | iCashGrabOngoingInteractionIndex is invalid!!")
						ENDIF
					ENDIF
					
					PROCESS_ISLAND_HEIST_CASH_GRAB_TELEMETRY(GET_LOOT_TYPE_FROM_MODEL(mnCashGrabModel), iStacksToGrab, iCashValue, ROUND(BAG_CAPACITY__GET_LOOT_WEIGHT_FOR_GRAB(mnCashGrabModel)))
					
					//increment the local number of bonus piles grabbed
					sCashGrabData.iBonusCashPilesGrabbed++
					
					IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentySix, ciOptionsBS26_LimitedCashGrabBagSize)
						//Add to your local cash so we can track how much the local player has
						g_TransitionSessionNonResetVars.iLocalPlayerCashGrabbed += sCashGrabData.iBaseCashPileValue
						PRINTLN("[CashGrab] PROCESS_CASH_GRAB - g_TransitionSessionNonResetVars.iLocalPlayerCashGrabbed: ", g_TransitionSessionNonResetVars.iLocalPlayerCashGrabbed)
					ENDIF
					
					ADD_TO_LOCAL_CASH_GRABBED(iCashValue)
				ELSE
					PRINTLN("[CashGrab] PROCESS_CASH_GRAB - Adding cash pile")
					//check if this would be the last cash pile collected
					INT iMaxCashTake
					INT iCashType
					
					iCashType = FMMC_CASH_ORNATE_BANK
					IF g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iObj].sConsequences.iInteractable_CashConsequence != 0
						iCashType = g_FMMC_STRUCT.iCashReward
					ENDIF
					
					iMaxCashTake = GET_HEIST_MODIFIED_TAKE_FOR_CASH_GRAB(iCashType)
					
					PRINTLN("[CashGrab] PROCESS_CASH_GRAB - sCashGrabData.iBaseCashPileValue: ", sCashGrabData.iBaseCashPileValue)
					PRINTLN("[CashGrab] PROCESS_CASH_GRAB - MC_ServerBD.iGrabbedCashTotalTake: ", GET_TOTAL_CASH_GRAB_TAKE())
					PRINTLN("[CashGrab] PROCESS_CASH_GRAB - iMaxCashTake: ", iMaxCashTake)
					
					IF (GET_TOTAL_CASH_GRAB_TAKE() + sCashGrabData.iBaseCashPileValue) >= iMaxCashTake
						
						PRINTLN("[CashGrab] PROCESS_CASH_GRAB - Final cash pile")
						
						IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentySix, ciOptionsBS26_LimitedCashGrabBagSize)
							sCashGrabData.fGrabPhase = 1.0
							SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_MINIGAME_COMPLETED)
							
							CASH_GRAB_SET_NEW_ANIM_STATE(HBGS_EXIT_ANIM)
						ENDIF
					ENDIF
					
					INT iCashValue = sCashGrabData.iBaseCashPileValue * iStacksToGrab
					
					//broadcast event about default cash pile grabbed
					BROADCAST_SCRIPT_EVENT_GRAB_CASH(iObj, iCashValue, sCashGrabData.iTotalCashPiles, FALSE, bIsFinalCashPile, IS_LOW_CASH_TROLLEY(mnCashGrabModel))
					
					IF bIsFinalCashPile
						IF sCashGrabData.iCashGrabOngoingInteractionIndex > -1
							PRINTLN("[CashGrab][Interactable ", iObj, "] PROCESS_CASH_GRAB | Setting ciONGOING_INTERACTION_BS__CASH_GRAB_COMPLETE")
							SET_BIT(sOngoingInteractionVars[sCashGrabData.iCashGrabOngoingInteractionIndex].iOngoingInteractionBS, ciONGOING_INTERACTION_BS__CASH_GRAB_COMPLETE)
						ELSE
							PRINTLN("[CashGrab][Interactable ", iObj, "] PROCESS_CASH_GRAB | iCashGrabOngoingInteractionIndex is invalid!!")
							ASSERTLN("[CashGrab][Interactable ", iObj, "] PROCESS_CASH_GRAB | iCashGrabOngoingInteractionIndex is invalid!!")
						ENDIF
					ENDIF
					
					PROCESS_ISLAND_HEIST_CASH_GRAB_TELEMETRY(GET_LOOT_TYPE_FROM_MODEL(mnCashGrabModel), iStacksToGrab, iCashValue, ROUND(BAG_CAPACITY__GET_LOOT_WEIGHT_FOR_GRAB(mnCashGrabModel)))
					
					IF IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetTwentySix, ciOptionsBS26_LimitedCashGrabBagSize)
						//Add to your local cash so we can track how much the local player has
						g_TransitionSessionNonResetVars.iLocalPlayerCashGrabbed += sCashGrabData.iBaseCashPileValue
						PRINTLN("[CashGrab] PROCESS_CASH_GRAB - g_TransitionSessionNonResetVars.iLocalPlayerCashGrabbed: ", g_TransitionSessionNonResetVars.iLocalPlayerCashGrabbed)
					ENDIF
					
					ADD_TO_LOCAL_CASH_GRABBED(iCashValue)
				ENDIF
				
				IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
					IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)) >= 1.0
					
						sCashGrabData.fGrabPhase = 1.0
						SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_MINIGAME_COMPLETED)
						
						SET_BIT(iLocalBoolCheck33, LBOOL33_FINISHED_LOOT_GRAB)
						
						CASH_GRAB_SET_NEW_ANIM_STATE(HBGS_EXIT_ANIM)
					ELSE
						PRINTLN("[CashGrab] PROCESS_CASH_GRAB - GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)) < 1.0")
					ENDIF
				ELSE
					PRINTLN("[CashGrab] PROCESS_CASH_GRAB - IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)) = FALSE")
				ENDIF
				
				IF BAG_CAPACITY__IS_ENABLED()
				AND NOT IS_THERE_ENOUGH_SPACE_IN_BAG_FOR_LOOT(mnCashGrabModel)
				
					CASH_GRAB_SET_NEW_ANIM_STATE(HBGS_EXIT_ANIM)
				ENDIF
				
				PRINTLN("[CashGrab] PROCESS_CASH_GRAB - CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_CASH_BAGGED)")
				CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_CASH_BAGGED)
				
				#IF FEATURE_HEIST_ISLAND
				COMPLETE_ISLAND_HEIST_ITEM_REWARD(STEAL_FROM_SECONDARY_TARGET)
				#ENDIF
			ENDIF
			
		ENDIF
		
		PRINTLN("[CashGrab_SPAM] PROCESS_CASH_GRAB - End of CASH_GRAB_PROCESS_GRAB_ANIM")
	ENDIF
	
	IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
		IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)) >= 1.0
		
			sCashGrabData.fGrabPhase = 1.0
			SET_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_MINIGAME_COMPLETED)
			
			CASH_GRAB_SET_NEW_ANIM_STATE(HBGS_EXIT_ANIM)
		ENDIF
	ENDIF
ENDPROC


				
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Cash Grab - Exit
// ##### Description: Functions for the exit state
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROC CASH_GRAB_EXIT_SYNC_SCENE_ADD_BAG(MODEL_NAMES mnCashGrabModel)
	IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[0]))
		
		STRING sBagAnimDictName, sBagAnimName
					
		sBagAnimDictName = sCashGrabData.sBagAnimDict
	
		IF IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS)
			IF SHOULD_USE_SUIT_BAG_ANIMS()
				sBagAnimName = "bag_exit_suit"
			ELSE
				IF SHOULD_USE_ARMOUR_BAG_ANIMS()
					sBagAnimName = "bag_exit"
				ELSE
					sBagAnimName = "bag_exit_no_armour"
				ENDIF
			ENDIF
		ELSE
			IF SHOULD_USE_SUIT_BAG_ANIMS()
				sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_exit_suit_female",  "bag_exit_suit")
			ELSE
				IF SHOULD_USE_ARMOUR_BAG_ANIMS()
					sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_exit_female",  "bag_exit")
				ELSE
					sBagAnimName = PICK_STRING(IS_PLAYER_FEMALE(), "bag_exit_no_armour_female", "bag_exit_no_armour")
				ENDIF
			ENDIF
		ENDIF
		
		IF IS_GRAB_PILE(mnCashGrabModel)
			sBagAnimName = "exit_bag"
		ENDIF
		
		PRINTLN("[CashGrab] Playing bag HBGS_EXIT_ANIM synched scene animation ", sBagAnimDictName, "/", sBagAnimName, ".")
		NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(niMinigameObjects[0]), MC_playerBD[iPartToUse].iSynchSceneID,
												 sBagAnimDictName, sBagAnimName, REALLY_SLOW_BLEND_IN, NORMAL_BLEND_OUT)
												
		FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(NET_TO_OBJ(niMinigameObjects[0]))
	ENDIF
ENDPROC

PROC CASH_GRAB_PROCESS_EXIT_ANIM(OBJECT_INDEX oiCashGrab, MODEL_NAMES mnCashGrabModel)
	IF CASH_GRAB_IS_ANIM_STAGE_RUNNING("exit")
		
		//handle trolley
		//create trolley synchronised scene
		sCashGrabData.iTrolleySceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(oiCashGrab),
																		  GET_ENTITY_ROTATION(oiCashGrab),
																		  EULER_YXZ, TRUE, FALSE, DEFAULT,
																		  sCashGrabData.fGrabPhase, 0.0)
		PRINTLN("[CashGrab] HBGS_EXIT_ANIM Starting scene sCashGrabData.iTrolleySceneID with id ", sCashGrabData.iTrolleySceneID, " and rate 0.0")
		PRINTLN("[CashGrab] HBGS_EXIT_ANIM Local scene id from network id for sCashGrabData.iTrolleySceneID is ", NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
		
									
		IF DOES_ENTITY_EXIST(oiCashGrab)
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(oiCashGrab, sCashGrabData.iTrolleySceneID,
													 sCashGrabData.sBagAnimDict, CASH_GRAB_GET_CASH_ANIM_NAME(mnCashGrabModel),
													 INSTANT_BLEND_IN, SLOW_BLEND_OUT, SYNCED_SCENE_USE_PHYSICS)
			FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(oiCashGrab)
		ENDIF
									
		//start trolley synchronised scene
		NETWORK_START_SYNCHRONISED_SCENE(sCashGrabData.iTrolleySceneID)
		
		//handle player and bag
		
		//create player synchronised scene
		MC_playerBD[iPartToUse].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(oiCashGrab), GET_ENTITY_ROTATION(oiCashGrab), EULER_YXZ, TRUE, FALSE, DEFAULT, DEFAULT, 1.25)
		
		//play bag animation							  
		CASH_GRAB_EXIT_SYNC_SCENE_ADD_BAG(mnCashGrabModel)
		
		//task player 
		NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID,
											  sCashGrabData.sBagAnimDict, "exit",
											  SLOW_BLEND_IN, WALK_BLEND_OUT,
											  SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_USE_PHYSICS
											  | SYNCED_SCENE_ON_ABORT_STOP_SCENE, RBF_VEHICLE_IMPACT | RBF_PLAYER_IMPACT)
		FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed, DEFAULT, TRUE)
									
		//start player synchronised scene
		NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
		
		CASH_GRAB_FACIAL_ANIM("exit_facial", mnCashGrabModel)
		
		//delete the cash pile prop in player's hand
		DELETE_MONEY_OBJECT()
		
	ELSE
		
		//print trolley scene information
		IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
			PRINTLN("[CashGrab] HBGS_EXIT_ANIM: Trolley scene information 
					  sCashGrabData.iTrolleySceneID = ", sCashGrabData.iTrolleySceneID,
					" local id from sCashGrabData.iTrolleySceneID = ", NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID),
					" scene phase = ", GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)),
					" scene rate = ", GET_SYNCHRONIZED_SCENE_RATE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)))
		ENDIF

		
		IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
			IF GET_SYNCHRONIZED_SCENE_RATE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID)) != 0.0
				SET_SYNCHRONIZED_SCENE_RATE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID), 0.0)
				PRINTLN("[CashGrab] HBGS_EXIT_ANIM Setting scene rate sCashGrabData.iTrolleySceneID with id ", sCashGrabData.iTrolleySceneID, " to rate 0.0")
				PRINTLN("[CashGrab] HBGS_EXIT_ANIM Local scene id from network id for sCashGrabData.iTrolleySceneID is ", NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(sCashGrabData.iTrolleySceneID))
			ENDIF
		ENDIF

		IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
			IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sCashGrabData.sBagAnimDict, "exit")
			
				IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) >= 0.70
					
					//set the bag variation back on the player
					APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
					RELEASE_PRELOADED_MP_HEIST_OUTFIT(LocalPlayerPed)
					
					REINIT_NET_TIMER(tdHackTimer)
															
					CASH_GRAB_SET_NEW_STATE(ciCASH_GRAB_STATE_INITIAL_CLEANUP)
					
				ENDIF
			ENDIF
		ENDIF
										
	ENDIF
ENDPROC

PROC CASH_GRAB_EARLY_CLEANUP()
	DELETE_BAG_OBJECT()
	DELETE_MONEY_OBJECT()
	
	IF DOES_CAM_EXIST(sCashGrabData.cameraIndex)
		SET_GAMEPLAY_CAM_RELATIVE_PITCH()
		SET_GAMEPLAY_CAM_RELATIVE_HEADING()
	ENDIF
	CLEANUP_CASH_GRAB_SCRIPTED_CAMERA(sCashGrabData)
	STOP_AUDIO_SCENE("DLC_HEIST_MINIGAME_PAC_CASH_GRAB_SCENE")
	
	IF bPlayerToUseOK
		CLEAR_PED_TASKS(LocalPlayerPed)
		TASK_CLEAR_LOOK_AT(LocalPlayerPed)
	ENDIF
	
	NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
	SET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame, TRUE)
	APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)

	REINIT_NET_TIMER(tdHackTimer)

	ENABLE_INTERACTION_MENU()
	RESET_CASH_GRAB_MINIGAME_DATA(sCashGrabData)
	FORCE_QUIT_FAIL_CASH_GRAB_MINIGAME_KEEP_DATA(sCashGrabData)
		
	PRINTLN("[PROCESS_CASH_GRAB] CASH_GRAB_EARLY_CLEANUP Local player has failed cash grab minigame, part: ", iPartToUse, ". Running fail cleanup 1.")

ENDPROC

FUNC BOOL PROCESS_CASH_GRAB(OBJECT_INDEX oiCashGrab, INT iObj)
	
	IF NOT SHOULD_CASH_GRAB_RUN_ON_THIS_OBJECT()
		RETURN FALSE
	ENDIF
	
	MODEL_NAMES mnCashGrabModel = GET_ENTITY_MODEL(oiCashGrab)
						
	SWITCH iCashGrabState
		
		CASE ciCASH_GRAB_STATE_IDLE
			CASH_GRAB_INIT_STRUCT(iObj, oiCashGrab)
			CASH_GRAB_SET_NEW_STATE(ciCASH_GRAB_STATE_INIT)
		BREAK
		
		CASE ciCASH_GRAB_STATE_INIT
			START_AUDIO_SCENE("DLC_HEIST_MINIGAME_PAC_CASH_GRAB_SCENE")
			NETWORK_REQUEST_CONTROL_OF_ENTITY(oiCashGrab)
			IF NOT HAS_MINIGAME_TIMER_BEEN_INITIALISED(1)
				PRINTLN("[RCC MISSION][TELEMETRY][CashGrab] - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 1")
				PRINTLN("[RCC MISSION][TELEMETRY][CashGrab] - START MINIGAME TIMER - SLOT 1")							
				INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(1)
				START_MINIGAME_TIMER_FOR_TELEMETRY(1)
			ENDIF
			CASH_GRAB_INIT_STRUCT(iObj, oiCashGrab)
			DISABLE_CONTROL_ACTION(CAMERA_CONTROL, INPUT_NEXT_CAMERA)
			
			CLEAR_BIT(iLocalBoolCheck33, LBOOL33_FINISHED_LOOT_GRAB)
			
			IF !g_TransitionSessionNonResetVars.bDisplayCashGrabTake
				BROADCAST_SCRIPT_EVENT_GRAB_CASH_DISPLAY_TAKE()
				g_TransitionSessionNonResetVars.bDisplayCashGrabTake = TRUE
			ENDIF
			
			CASH_GRAB_SET_NEW_STATE(ciCASH_GRAB_STATE_REQUEST_ASSETS)
		BREAK
	
		CASE ciCASH_GRAB_STATE_REQUEST_ASSETS

			SET_PED_CAN_LEG_IK(LocalPlayerPed, FALSE)
			
			IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(oiCashGrab)
				NETWORK_REQUEST_CONTROL_OF_ENTITY(oiCashGrab)
			ENDIF

			IF HAVE_HEIST_BAG_MINIGAME_ASSETS_LOADED(oiCashGrab, IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS), MC_playerBD_1[iLocalPart].mnHeistGearBag)
			
				REMOVE_MENU_HELP_KEYS()
				DISABLE_INTERACTION_MENU()

				IF 	NOT IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_WALK_TASK_GIVEN_EARLY)
				AND NOT IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_SKIP_WALK_AND_DO_INTRO)
					IF bLocalPlayerPedOK
						CLEAR_PED_TASKS(LocalPlayerPed)
					ENDIF
					
					IF GET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame, FALSE)
						SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
					ENDIF
				ENDIF

				//get the phase at which to resume grab animation
				sCashGrabData.fGrabPhase = CASH_GRAB_GET_ANIMATION_RESUMPTION_PHASE_FROM_INT_LOOT_PILE(sCashGrabData.iTotalCashPiles, IS_GOLD_PILE(mnCashGrabModel))

				IF NOT IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_SKIP_WALK_AND_DO_INTRO)

					VECTOR vStartPosition, vStartRotation
					
					CASH_GRAB_SET_START_POSITION_AND_ROTATION_FOR_ANIM(CASH_GRAB_GET_INTRO_ANIM_NAME(GET_ENTITY_MODEL(oiCashGrab)), oiCashGrab, vStartPosition, vStartRotation)

					IF NOT IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_WALK_TASK_GIVEN_EARLY)
						SEQUENCE_INDEX SequenceIndex				
						CLEAR_SEQUENCE_TASK(SequenceIndex)
						OPEN_SEQUENCE_TASK(SequenceIndex)		
							TASK_GO_STRAIGHT_TO_COORD(NULL, vStartPosition, PEDMOVE_WALK, DEFAULT_TIME_BEFORE_WARP, vStartRotation.Z, 0.05)
						CLOSE_SEQUENCE_TASK(SequenceIndex)
						TASK_PERFORM_SEQUENCE(LocalPlayerPed, SequenceIndex)
						CLEAR_SEQUENCE_TASK(SequenceIndex)
						
						TASK_LOOK_AT_ENTITY(LocalPlayerPed, oiCashGrab, DEFAULT_TIME_BEFORE_WARP, SLF_WHILE_NOT_IN_FOV)
					ENDIF
				ENDIF
				
				REINIT_NET_TIMER(tdHackTimer)
				
				CASH_GRAB_SET_NEW_ANIM_STATE(HBGS_APPROACH)
				
				CLEAR_BIT(sCashGrabData.iBitSet, CASH_GRAB_BS_WALK_TASK_GIVEN_EARLY)
				
				IF NOT HAS_NET_TIMER_STARTED(stMGTimer0)
					REINIT_NET_TIMER(stMGTimer0)
				ENDIF
			
				CASH_GRAB_SET_NEW_STATE(ciCASH_GRAB_STATE_PROCESS_ANIMATION)

			ENDIF

		BREAK
		
		CASE ciCASH_GRAB_STATE_PROCESS_ANIMATION

			DISABLE_DPADDOWN_THIS_FRAME()
			DISABLE_SELECTOR_THIS_FRAME()
			DISABLE_CELLPHONE_THIS_FRAME_ONLY()
			
			IF bLocalPlayerPedOk
				SET_PED_RESET_FLAG(LocalPlayerPed, PRF_CannotBeTargetedByAI, FALSE)
			ENDIF
			
			IF NOT IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sCashGrabData.sBagAnimDict, "exit")
				SET_TABLE_GAMES_CAMERA_THIS_UPDATE(TABLE_GAMES_CAMERA_TYPE_BLACK_JACK)
			ENDIF
			
			//handle help
			IF DOES_ENTITY_EXIST(oiCashGrab)
				mnCashGrabModel = GET_ENTITY_MODEL(oiCashGrab)
				CASH_GRAB_DISPLAY_HELP_TEXT_CONTROLS(mnCashGrabModel, iObj)
			ENDIF
			
			//update animation states
			SWITCH sCashGrabData.eState
			
				CASE HBGS_APPROACH
				
					CASH_GRAB_PROCESS_WALK_UP_ANIM(oiCashGrab, mnCashGrabModel)
				
				BREAK
			
				CASE HBGS_INTRO_ANIM
				
					CASH_GRAB_PROCESS_INTRO_ANIM(oiCashGrab, mnCashGrabModel)
				
				BREAK
				
				CASE HBGS_IDLE_ANIM

					CASH_GRAB_PROCESS_IDLE_ANIM(oiCashGrab, mnCashGrabModel, iObj)
					
				BREAK
											
				CASE HBGS_GRAB_ANIM
					
					CASH_GRAB_PROCESS_GRAB_ANIM(oiCashGrab, mnCashGrabModel, iObj)
				
				BREAK
				
				CASE HBGS_EXIT_ANIM
				
					CASH_GRAB_PROCESS_EXIT_ANIM(oiCashGrab, mnCashGrabModel)

				BREAK
			
			ENDSWITCH
		
			#IF IS_DEBUG_BUILD
			//display state of the minigame
			TEXT_LABEL_63 tl63Trolly
			tl63Trolly = "State: "
			tl63Trolly += GET_HEIST_BAG_GRAB_STATE(sCashGrabData)
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.5, 0.0>>)
			tl63Trolly = "Diff: "
			tl63Trolly += GET_HEIST_BAG_GRAB_DIFFICULTY(sCashGrabData)
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.52, 0.0>>)
			tl63Trolly = "Diff mod: "
			tl63Trolly += GET_STRING_FROM_FLOAT(sCashGrabData.fMissionDifficultyModifier)
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.54, 0.0>>)
			//display anim phase and rate
			tl63Trolly = "Anim Phase: "
			tl63Trolly += GET_STRING_FROM_FLOAT(sCashGrabData.fGrabPhase)
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.56, 0.0>>)
			tl63Trolly = "Anim Rate: "
			tl63Trolly += GET_STRING_FROM_FLOAT(sCashGrabData.fGrabSpeed)
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.58, 0.0>>)
			//display total cash piles, bonus cash piles and bonus cash piles grabbed, and total money grabbed
			tl63Trolly = "Total Cash: "
			tl63Trolly += GET_STRING_FROM_INT(MC_ServerBD.sCashGrab.iCashGrabTotal[iobj])
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.6, 0.0>>)
			tl63Trolly = "Bonus grabbed: "
			tl63Trolly += GET_STRING_FROM_INT(MC_ServerBD.sCashGrab.iCashGrabBonusPilesGrabbed[iobj])
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.62, 0.0>>)
			tl63Trolly = "Bonus piles: "
			tl63Trolly += GET_STRING_FROM_INT(sCashGrabData.iBonusCashPiles)
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.64, 0.0>>)
			tl63Trolly = "Total Piles Grabbed: "
			tl63Trolly += GET_STRING_FROM_INT(sCashGrabData.iTotalCashPiles)
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.66, 0.0>>)
			//display base and bonus cash value
			tl63Trolly = "Bonus Pile Value: "
			tl63Trolly += GET_STRING_FROM_INT(sCashGrabData.iBonusCashPileValue)
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.68, 0.0>>)
			tl63Trolly = "Pile Value: "
			tl63Trolly += GET_STRING_FROM_INT(sCashGrabData.iBaseCashPileValue)
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.7, 0.0>>)
			tl63Trolly = "iCashGrabState: "
			tl63Trolly += iCashGrabState
			DRAW_DEBUG_TEXT_2D(tl63Trolly, <<0.65, 0.72, 0.0>>)
			#ENDIF
			
			IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[0]))
				IF IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_BAG_PROP_LOCALLY_VISIBLE)
					PRINTLN("[CashGrab_SPAM] ciCASH_GRAB_STATE_PROCESS_ANIMATION | Setting bag visible locally Case 1")
					SET_ENTITY_LOCALLY_VISIBLE(NET_TO_OBJ(niMinigameObjects[0]))
					
					IF NETWORK_HAS_CONTROL_OF_NETWORK_ID(niMinigameObjects[0])
						SET_ENTITY_VISIBLE(NET_TO_OBJ(niMinigameObjects[0]), TRUE)
						PRINTLN("[CashGrab_SPAM] ciCASH_GRAB_STATE_PROCESS_ANIMATION | Setting bag visible")
					ENDIF
				ENDIF
			ENDIF
		BREAK

		CASE ciCASH_GRAB_STATE_INITIAL_CLEANUP
			
			IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[0]))
				IF IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_BAG_PROP_LOCALLY_VISIBLE)
					PRINTLN("[CashGrab_SPAM] ciCASH_GRAB_STATE_INITIAL_CLEANUP | Setting bag visible locally")

					SET_ENTITY_LOCALLY_VISIBLE(NET_TO_OBJ(niMinigameObjects[0]))
				ELSE
					PRINTLN("[CashGrab] ciCASH_GRAB_STATE_INITIAL_CLEANUP | CASH_GRAB_BS_BAG_PROP_LOCALLY_VISIBLE not set, not setting locally visible")
				ENDIF
			ENDIF
		
			//wait until streaming requests have completed
			//then delete the bag prop, clear tasks and exit the grab minigame
			IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)
			OR HAS_NET_TIMER_EXPIRED(tdHackTimer, 2000)	
		
				IF DOES_ENTITY_EXIST(NET_TO_OBJ(niMinigameObjects[0]))
					PRINTLN("[CashGrab] - Setting bag invisible locally Case 2")
					SET_ENTITY_LOCALLY_INVISIBLE(NET_TO_OBJ(niMinigameObjects[0]))
				ENDIF
				DELETE_MONEY_OBJECT()
				CLEANUP_HEIST_BAG_MINIGAME_ASSETS(oiCashGrab, IS_BIT_SET(sCashGrabData.iBitSet, CASH_GRAB_BS_USE_HIGH_HEELS_ANIMS), MC_playerBD_1[iLocalPart].mnHeistGearBag)
				
				IF NOT IS_GRAB_PILE(mnCashGrabModel)
					SET_GAMEPLAY_CAM_RELATIVE_PITCH()
					SET_GAMEPLAY_CAM_RELATIVE_HEADING()
				ENDIF
				CLEANUP_CASH_GRAB_SCRIPTED_CAMERA(sCashGrabData)
				STOP_AUDIO_SCENE("DLC_HEIST_MINIGAME_PAC_CASH_GRAB_SCENE")
													
				REINIT_NET_TIMER(tdHackTimer)
								
				CASH_GRAB_SET_NEW_STATE(ciCASH_GRAB_STATE_CLEANUP)
				
			ENDIF

		BREAK
		
		CASE ciCASH_GRAB_STATE_CLEANUP
			
			IF NETWORK_DOES_NETWORK_ID_EXIST(niMinigameObjects[0])
				PRINTLN("[KH] 3143565 (PRINTS) - Setting bag invisible locally")
				SET_ENTITY_LOCALLY_INVISIBLE(NET_TO_OBJ(niMinigameObjects[0]))
			ELSE
				PRINTLN("[CashGrab] - Net id doesn't exist not setting locally invisible")
			ENDIF
		
			IF HAS_NET_TIMER_EXPIRED(tdHackTimer, 500)
			
				DELETE_BAG_OBJECT()
				IF bLocalPlayerPedOK
					CLEAR_PED_TASKS(LocalPlayerPed)
					TASK_CLEAR_LOOK_AT(LocalPlayerPed)
				ENDIF
				
				REFRESH_LOCAL_PLAYER_PROOFS()
				APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
				SET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame, TRUE)
		
				MC_PlayerBD[iPartToUse].iHackTime = GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(stMGTimer0)
				MC_playerBD[iPartToUse].iNumHacks++
				PRINTLN("[CashGrab] inumHacks HEIST TELEMETRY CASH GRAB MINIGAME  -", MC_playerBD[iPartToUse].iNumHacks)
				
				ENABLE_INTERACTION_MENU()
								
				STORE_MINIGAME_TIMER_FOR_TELEMETRY(1)
				STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(1)
				PRINTLN("[RCC MISSION][TELEMETRY][CashGrab] - STORE_MINIGAME_TIMER_FOR_TELEMETRY - SLOT 1")
				PRINTLN("[RCC MISSION][TELEMETRY][CashGrab] - STORE_MINIGAME_TIMER_FOR_TELEMETRY - SLOT 1")							
				
				FORCE_QUIT_PASS_CASH_GRAB_MINIGAME_KEEP_DATA(sCashGrabData)
				
				CASH_GRAB_SET_NEW_STATE(ciCASH_GRAB_STATE_IDLE)
				
				RETURN TRUE

			ENDIF
		
		BREAK
		
	ENDSWITCH
	
	PROCESS_CASH_GRAB_FAIL_CLEANUP(iObj, oiCashGrab, CASH_GRAB_GET_CASH_ANIM_NAME(mnCashGrabModel))
	
	RETURN FALSE

ENDFUNC

PROC PROCESS_REMOTE_PLAYER_CASH_GRAB_OBJECTS(PED_INDEX ped, INT iPart, INT iLocalSyncScene)
	
	//set the local visiblity of the cash pile prop in remote player's hand
	IF IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSyncScene)
		
		//set the visibility flags based on the animation events of the grab anim
		IF IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash", "grab")
		OR IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash_heels", "grab")
			IF HAS_ANIM_EVENT_FIRED(ped, GET_HASH_KEY("CASH_APPEAR"))
				SET_BIT(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_CASH_PILE_VISIBLE)
				CLEAR_BIT(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_CASH_PILE_INVISIBLE)
			ENDIF
			IF HAS_ANIM_EVENT_FIRED(ped, GET_HASH_KEY("RELEASE_CASH_DESTROY"))
				CLEAR_BIT(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_CASH_PILE_VISIBLE)
				SET_BIT(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_CASH_PILE_INVISIBLE)
			ENDIF	
		ELSE
			CLEAR_BIT(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_CASH_PILE_VISIBLE)
			SET_BIT(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_CASH_PILE_INVISIBLE)
		ENDIF
		
		
		BOOL bIsCashObject = TRUE
		INT iObj = MC_playerBD[iPart].iObjHacking
		PRINTLN("PROCESS_REMOTE_PLAYER_CASH_GRAB_OBJECTS - iObj: ", iObj)
		IF iObj > -1
			IF NETWORK_DOES_NETWORK_ID_EXIST(GET_OBJECT_NET_ID(iObj))
				IF DOES_ENTITY_EXIST(NET_TO_OBJ(GET_OBJECT_NET_ID(iObj)))
					IF IS_COKE_TROLLEY(GET_ENTITY_MODEL(NET_TO_OBJ(GET_OBJECT_NET_ID(iObj))))
					OR IS_DIAMOND_TROLLEY(GET_ENTITY_MODEL(NET_TO_OBJ(GET_OBJECT_NET_ID(iObj))))
					OR IS_GOLD_TROLLEY(GET_ENTITY_MODEL(NET_TO_OBJ(GET_OBJECT_NET_ID(iObj))))
						bIsCashObject = FALSE
					ENDIF
				ENDIF
			ENDIF
			
			//grab the cash pile object and set the local visibility
			OBJECT_INDEX cashObj
			IF !bIsCashObject
				MODEL_NAMES mnGrabModel
				IF IS_DIAMOND_TROLLEY(GET_ENTITY_MODEL(NET_TO_OBJ(GET_OBJECT_NET_ID(iObj))))
					mnGrabModel = INT_TO_ENUM(MODEL_NAMES, HASH("ch_Prop_Vault_Dimaondbox_01a"))
				ELIF IS_GOLD_TROLLEY(GET_ENTITY_MODEL(NET_TO_OBJ(GET_OBJECT_NET_ID(iObj))))
					mnGrabModel = CH_PROP_GOLD_BAR_01A
				ELSE
					mnGrabModel = INT_TO_ENUM(MODEL_NAMES, HASH("imp_prop_impexp_coke_pile"))
				ENDIF
				cashObj	= GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(ped), 0.5, mnGrabModel, FALSE, FALSE, FALSE)
			ELSE
				cashObj	= GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(ped), 0.5, HEI_PROP_HEIST_CASH_PILE, FALSE, FALSE, FALSE)
			ENDIF
		
		
			IF DOES_ENTITY_EXIST(cashObj)
				IF IS_BIT_SET(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_CASH_PILE_VISIBLE)
					SET_ENTITY_LOCALLY_VISIBLE(cashObj)
				ELIF IS_BIT_SET(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_CASH_PILE_INVISIBLE)
					SET_ENTITY_LOCALLY_INVISIBLE(cashObj)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	//set the local visiblity of the bag during the intro animation
	IF NOT IS_BIT_SET(iCashGrabBitSet[iPart], CASHGRAB_BITSET_REMOTE_BAG_COMPONENT_REMOVED)
		IF IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSyncScene)
		OR GET_SCRIPT_TASK_STATUS(ped, SCRIPT_TASK_SYNCHRONIZED_SCENE) = PERFORMING_TASK
			OBJECT_INDEX bagObj = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(ped), 1.0, MC_playerBD_1[iPart].mnHeistGearBag, FALSE, FALSE, FALSE)
			
			IF DOES_ENTITY_EXIST(bagObj)
				SET_ENTITY_ALPHA(bagObj, 0, FALSE)
			ENDIF
			
			IF IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSyncScene)
				IF IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash", "intro")
				OR IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash_heels", "intro")
					IF GET_SYNCHRONIZED_SCENE_PHASE(iLocalSyncScene) >= 0.325
						SET_PED_COMPONENT_VARIATION(ped, PED_COMP_HAND, 0, 0) 	//hide the bag component variation
						SET_BIT(iCashGrabBitSet[iPart], CASHGRAB_BITSET_REMOTE_BAG_COMPONENT_REMOVED)
					ELSE
						APPLY_DUFFEL_BAG_HEIST_GEAR(ped, iPart) //Make sure the bag component remains.
					ENDIF
				ENDIF
			ENDIF
			
		ELSE
			CLEAR_BIT(iCashGrabBitSet[iPart], CASHGRAB_BITSET_REMOTE_BAG_COMPONENT_REMOVED)
			CLEAR_BIT(iCashGrabBitSet[iPart], CASHGRAB_BITSET_REMOTE_BAG_OBJECT_REVEALED)
		ENDIF
	ELIF NOT IS_BIT_SET(iCashGrabBitSet[iPart], CASHGRAB_BITSET_REMOTE_BAG_OBJECT_REVEALED)
		IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(ped)
			OBJECT_INDEX bagObj = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(ped), 0.5, MC_playerBD_1[iPart].mnHeistGearBag, FALSE, FALSE, FALSE)
			
			IF DOES_ENTITY_EXIST(bagObj)
				SET_ENTITY_ALPHA(bagObj, 255, FALSE)
				SET_ENTITY_LOCALLY_VISIBLE(bagObj)
			ENDIF
			
			SET_BIT(iCashGrabBitSet[iPart], CASHGRAB_BITSET_REMOTE_BAG_OBJECT_REVEALED)
		ENDIF
	ELSE
		IF 	NOT IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSyncScene)
		AND GET_SCRIPT_TASK_STATUS(ped, SCRIPT_TASK_SYNCHRONIZED_SCENE) != PERFORMING_TASK
		AND NOT IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash", "intro")
		AND NOT IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash", "grab_idle")
		AND NOT IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash", "grab")
		AND NOT IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash", "exit")
		AND NOT IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash_heels", "intro")
		AND NOT IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash_heels", "grab_idle")
		AND NOT IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash_heels", "grab")
		AND NOT IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash_heels", "exit")
			CLEAR_BIT(iCashGrabBitSet[iPart], CASHGRAB_BITSET_REMOTE_BAG_COMPONENT_REMOVED)
			CLEAR_BIT(iCashGrabBitSet[iPart], CASHGRAB_BITSET_REMOTE_BAG_OBJECT_REVEALED)
			CLEAR_BIT(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_BAG_COMPONENT_RESTORED)
			CLEAR_BIT(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_BAG_OBJECT_HIDDEN)
		ENDIF
	ENDIF
	
	IF IS_BIT_SET(iCashGrabBitSet[iPart], CASHGRAB_BITSET_REMOTE_BAG_OBJECT_REVEALED)
		OBJECT_INDEX bagObj = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(ped), 0.5, MC_playerBD_1[iPart].mnHeistGearBag, FALSE, FALSE, FALSE)
		IF DOES_ENTITY_EXIST(bagObj)
			SET_ENTITY_LOCALLY_VISIBLE(bagObj)
		ENDIF
	ENDIF

	//set the local visiblity of the bag during the outro animation
	IF NOT IS_BIT_SET(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_BAG_COMPONENT_RESTORED)
		IF IS_SYNCHRONIZED_SCENE_RUNNING(iLocalSyncScene)
			//IF NOT IS_BIT_SET(iCashGrabBitset, CASHGRAB_BITSET_REMOTE_BAG_OBJECT_HIDDEN) 
				IF IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash", "exit")
				OR IS_ENTITY_PLAYING_ANIM(ped, "anim@heists@ornate_bank@grab_cash_heels", "exit")
					IF GET_SYNCHRONIZED_SCENE_PHASE(iLocalSyncScene) >= 0.510//0.395 //0.6
						iCashGrabTimer[iPart] = GET_GAME_TIMER()
						APPLY_DUFFEL_BAG_HEIST_GEAR(ped, iPart)		 	//set the variation bag
						SET_BIT(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_BAG_COMPONENT_RESTORED)
					ELSE
						SET_PED_COMPONENT_VARIATION(ped, PED_COMP_HAND, 0, 0) 	//hide the variation bag
					ENDIF
				ENDIF
			//ENDIF
		//ELSE
		//	CLEAR_BIT(iCashGrabBitset, CASHGRAB_BITSET_REMOTE_BAG_COMPONENT_RESTORED)
		//	CLEAR_BIT(iCashGrabBitset, CASHGRAB_BITSET_REMOTE_BAG_OBJECT_HIDDEN)
		ENDIF
	ELSE
		IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(ped)
		
			//grab remote player's bag prop object and hide it locally until it gets removed by the remote player
			OBJECT_INDEX bagObj = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(ped), 0.5, MC_playerBD_1[iPart].mnHeistGearBag, FALSE, FALSE, FALSE)

			INT iTimeDiff = GET_GAME_TIMER() - iCashGrabTimer[iPart]
			
			IF iTimeDiff > 500
				iTimeDiff = 500
			ENDIF
			
			INT iBagAlpha = ROUND(255.0 - ((TO_FLOAT(iTimeDiff) / 500.0) * 255.0))
			
			IF DOES_ENTITY_EXIST(bagObj)
				IF iTimeDiff >= 500
					SET_ENTITY_ALPHA(bagObj, 0, FALSE)
				ELSE
					SET_ENTITY_ALPHA(bagObj, iBagAlpha, FALSE)
				ENDIF
			ELSE
				CLEAR_BIT(iCashGrabBitset[iPart], CASHGRAB_BITSET_REMOTE_BAG_COMPONENT_RESTORED)
				//CLEAR_BIT(iCashGrabBitset, CASHGRAB_BITSET_REMOTE_BAG_OBJECT_HIDDEN)
			ENDIF
		ELSE
			iCashGrabTimer[iPart] = GET_GAME_TIMER()
		ENDIF
	ENDIF
	
ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Laptop  ---------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions relating to the legacy laptop hacking minigame.  -------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC WIPE_RENDERTARGETS(BOOL bFullScreen)
	IF bFullScreen
		DRAW_RECT(0.5,0.5,1.0,1.0,0,0,0,255)
	ELSE	
		SET_TEXT_RENDER_ID(rt_laptop_monitor)
		DRAW_RECT(f_Hacking_Render_Target_x, f_Hacking_Render_Target_y, f_Hacking_Render_Target_width, f_Hacking_Render_Target_height, 0, 0, 0, 255)  
		SET_TEXT_RENDER_ID(rt_default)
	ENDIF
ENDPROC

PROC REQUEST_LAPTOP_SCALEFORM_ASSETS()
	sfLaptop = REQUEST_SCALEFORM_MOVIE("MPH_BruteForce_Laptop")
	PRINTLN("RC MISSION EQUEST_LAPTOP_SCALEFORM_ASSETS() scale form assets requested")
ENDPROC

FUNC BOOL HAVE_LAPTOP_SCALEFORM_ASSETS_LOADED()
	IF HAS_SCALEFORM_MOVIE_LOADED(sfLaptop)
			PRINTLN("RC MISSION HAVE_LAPTOP_SCALEFORM_ASSETS_LOADED() laptop scaleform assets loaded")
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC SETUP_LAPTOP_RENDERTARGET()
	IF NOT IS_NAMED_RENDERTARGET_REGISTERED("tvscreen")
		REGISTER_NAMED_RENDERTARGET("tvscreen")
	ENDIF
	
	IF NOT IS_NAMED_RENDERTARGET_LINKED(hei_Prop_Hst_Laptop)
		LINK_NAMED_RENDERTARGET(hei_Prop_Hst_Laptop)
	ENDIF
	
	rt_laptop_monitor		= GET_NAMED_RENDERTARGET_RENDER_ID("tvscreen")
	rt_default			= GET_DEFAULT_SCRIPT_RENDERTARGET_RENDER_ID()
ENDPROC

// Setup the render target for the screen
FUNC BOOL IS_LAPTOP_RENDERTARGET_SETUP()
	IF IS_NAMED_RENDERTARGET_REGISTERED("tvscreen")
	AND IS_NAMED_RENDERTARGET_LINKED(hei_Prop_Hst_Laptop)
		rt_laptop_monitor = GET_NAMED_RENDERTARGET_RENDER_ID("tvscreen")
		rt_default		  = GET_DEFAULT_SCRIPT_RENDERTARGET_RENDER_ID()
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC MANAGE_LAPTOP_SCALEFORM(BOOL bWipeToBlack = FALSE)
	
	//TWEAK VALUES
	#IF IS_DEBUG_BUILD
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD4)
			f_Hacking_Render_Target_x =  f_Hacking_Render_Target_x - 0.001
			PRINTLN("RC MISSION f_Hacking_Render_Target_x =",f_Hacking_Render_Target_x)
		ENDIF
		
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD6)
			f_Hacking_Render_Target_x =  f_Hacking_Render_Target_x + 0.001
			PRINTLN("RC MISSION f_Hacking_Render_Target_x =",f_Hacking_Render_Target_x)
		ENDIF
		
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD7)
			f_Hacking_Render_Target_y =  f_Hacking_Render_Target_y - 0.001
			PRINTLN("RC MISSION f_Hacking_Render_Target_y =",f_Hacking_Render_Target_y)
		ENDIF
		
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD9)
			f_Hacking_Render_Target_y =  f_Hacking_Render_Target_y + 0.001
			PRINTLN("RC MISSION f_Hacking_Render_Target_y =",f_Hacking_Render_Target_y)
		ENDIF
		
		//width - height
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_MINUS)
			f_Hacking_Render_Target_width =  f_Hacking_Render_Target_width - 0.001
			PRINTLN("RC MISSION f_Hacking_Render_Target_width =",f_Hacking_Render_Target_width)
		ENDIF
		
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_PLUS)
			f_Hacking_Render_Target_width =  f_Hacking_Render_Target_width + 0.001
			PRINTLN("RC MISSION f_Hacking_Render_Target_width =",f_Hacking_Render_Target_width)
		ENDIF
		
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD0)
			f_Hacking_Render_Target_height =  f_Hacking_Render_Target_height - 0.001
			PRINTLN("RC MISSION f_Hacking_Render_Target_heighth =",f_Hacking_Render_Target_height)
		ENDIF
		
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_DELETE)
			f_Hacking_Render_Target_height =  f_Hacking_Render_Target_height + 0.001
			PRINTLN("RC MISSION f_Hacking_Render_Target_height =",f_Hacking_Render_Target_height)
		ENDIF
	#ENDIF

	IF HAVE_LAPTOP_SCALEFORM_ASSETS_LOADED()
		IF bWipeToBlack
			WIPE_RENDERTARGETS(FALSE)
		ELSE
			PRINTLN("RC MISSION MANAGE_LAPTOP_SCALEFORM - RENDERING")
			SET_TEXT_RENDER_ID(rt_laptop_monitor)
			DRAW_SCALEFORM_MOVIE(sfLaptop, f_Hacking_Render_Target_x, f_Hacking_Render_Target_y, f_Hacking_Render_Target_width, f_Hacking_Render_Target_height, 255, 255, 255, 255)
			SET_TEXT_RENDER_ID(rt_default)
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_HACKING_LAPTOP_SCALEFORM()
	IF MC_serverBD_1.iPlayerHacking != -1
		IF NOT IS_BIT_SET(MC_playerBD[MC_serverBD_1.iPlayerHacking].iClientBitSet2, PBBOOL2_HACKING_MINIGAME_COMPLETED)
		
			//IF iLocalPart != MC_serverBD_1.iPlayerForHackingMG							
				REQUEST_LAPTOP_SCALEFORM_ASSETS()
				IF HAVE_LAPTOP_SCALEFORM_ASSETS_LOADED()
					IF IS_LAPTOP_RENDERTARGET_SETUP()
						MANAGE_LAPTOP_SCALEFORM()
					ELSE
						PRINTLN("RC MISSION PROCESS_HACKING_LAPTOP_SCALEFORM() -  SETTING UP SCALEFORM ASSETS")
						SETUP_LAPTOP_RENDERTARGET()
					ENDIF
				ELSE
					PRINTLN("RC MISSION PROCESS_HACKING_LAPTOP_SCALEFORM() - WAITING ON SCALEFORM ASSETS")
				ENDIF
			//ENDIF
		ELSE
			PRINTLN("RC MISSION PROCESS_HACKING_LAPTOP_SCALEFORM() - PBBOOL2_HACKING_MINIGAME_COMPLETED set")
		ENDIF
	ELSE
		//PRINTLN("RC MISSION PROCESS_HACKING_LAPTOP_SCALEFORM() - MC_serverBD_1.iPlayerHacking != -1")
	ENDIF
	
ENDPROC

PROC FORCE_HACKING_HELP_BUTTONS(BOOL bThisAltHackingGame = FALSE)
	
	CLEAR_MENU_DATA()
	SET_MENU_ITEM_LAYOUT(MENU_ITEM_TEXT)

	SET_MENU_ITEM_TOGGLEABLE(FALSE)
	
	LOAD_MENU_ASSETS()
	
	REMOVE_MENU_HELP_KEYS()
	
	IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
		ADD_MENU_HELP_KEY_INPUT( INPUT_CURSOR_ACCEPT,		"HACK_SEL")	//select
	ELSE
		ADD_MENU_HELP_KEY_INPUT( INPUT_FRONTEND_ACCEPT,		"HACK_SEL")	//select
	ENDIF
	ADD_MENU_HELP_KEY_INPUT( INPUT_FRONTEND_CANCEL,		"HACK_BAC")	//back
	IF NOT bThisAltHackingGame
		ADD_MENU_HELP_KEY_GROUP( INPUTGROUP_FRONTEND_DPAD_LR,	"HACK_MOV")	//move mouse
	ENDIF
	
	PRINTLN("FORCE_HACKING_HELP_BUTTONS() - adding menu" )

ENDPROC

FUNC BOOL SHOULD_USE_SWIPE_KEYCARD_ANIMS(OBJECT_INDEX objThisObj)
	IF GET_ENTITY_MODEL(objThisObj) = hei_prop_hei_bio_panel
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_USE_HACK_USING_LAPTOP_ANIMS(OBJECT_INDEX objThisObj)
	IF GET_ENTITY_MODEL(objThisObj) = hei_prop_hei_securitypanel 
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC STRING GET_LAPTOP_HACK_DICT()
	STRING sThisString
	IF IS_PED_WEARING_HIGH_HEELS(LocalPlayerPed)
		sThisString = "anim@heists@ornate_bank@hack_heels"
	ELSE	
		sThisString = "anim@heists@ornate_bank@hack"
	ENDIF
	
	RETURN sThisString
	
ENDFUNC

FUNC BOOL CREATE_LAPTOP_FOR_HACKING_ANIMS(BOOL bCreateVisible = TRUE)
	
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_playerBD[iPartToUse].netMiniGameObj2)
		REQUEST_MODEL(hei_Prop_Hst_Laptop)
		IF HAS_MODEL_LOADED(hei_Prop_Hst_Laptop)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_LAPTOP)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_LAPTOP)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_LAPTOP)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					IF FMMC_CREATE_NET_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2,hei_Prop_Hst_Laptop,GET_ENTITY_COORDS(LocalPlayerPed), bIsLocalPlayerHost)
						FREEZE_ENTITY_POSITION(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), TRUE)
						SET_ENTITY_COLLISION(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), FALSE)
						SET_ENTITY_INVINCIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), TRUE)
						SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), bCreateVisible)
						SET_MODEL_AS_NO_LONGER_NEEDED(hei_Prop_Hst_Laptop)
						CLEAR_BIT(iLocalBoolCheck12, LBOOL12_OBJ_RES_LAPTOP)
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL CREATE_FAKE_PHONE_FOR_HACKING_ANIMS(BOOL bCreateVisible = TRUE, MODEL_NAMES mnModel = Prop_Phone_ING_03, BOOL bAttach = TRUE)
	
	//Default model - Prop_Phone_ING_03
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_playerBD[iPartToUse].netMiniGameObj2)
		REQUEST_MODEL(mnModel)
		IF HAS_MODEL_LOADED(mnModel)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_MOBILE_PHONE)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_MOBILE_PHONE)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_MOBILE_PHONE)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					IF FMMC_CREATE_NET_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2, mnModel, GET_ENTITY_COORDS(LocalPlayerPed), bIsLocalPlayerHost)
						FREEZE_ENTITY_POSITION(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), TRUE)
						SET_ENTITY_COLLISION(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), FALSE)
						IF bAttach
							ATTACH_ENTITY_TO_ENTITY(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2),LocalPlayerPed,GET_PED_BONE_INDEX(LocalPlayerPed,BONETAG_PH_R_HAND),<<0,0,0>>,<<0,0,0>>)
						ENDIF
						SET_ENTITY_INVINCIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), TRUE)
						SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), bCreateVisible)
						SET_MODEL_AS_NO_LONGER_NEEDED(mnModel)
						CLEAR_BIT(iLocalBoolCheck12, LBOOL12_OBJ_RES_MOBILE_PHONE)
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE

ENDFUNC

FUNC BOOL CREATE_HACKING_KEYCARD_OBJECT(BOOL bCreateVisible = TRUE, BOOL bAttach = TRUE, MODEL_NAMES mnModel = HEI_PROP_HEIST_CARD_HACK_02)
	
	//Default model - Prop_Heist_Card_Hack_02
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_playerBD[iPartToUse].netMiniGameObj)
		REQUEST_MODEL(mnModel)
		IF HAS_MODEL_LOADED(mnModel)
			IF NOT IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_KEYCARD)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				SET_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_KEYCARD)
			ENDIF
			IF IS_BIT_SET(iLocalBoolCheck12,LBOOL12_OBJ_RES_KEYCARD)
				IF CAN_REGISTER_MISSION_OBJECTS(1)
					IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_playerBD[iPartToUse].netMiniGameObj)
						IF FMMC_CREATE_NET_OBJ(MC_playerBD[iPartToUse].netMiniGameObj, mnModel, GET_ENTITY_COORDS(LocalPlayerPed), bIsLocalPlayerHost)
							FREEZE_ENTITY_POSITION(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), TRUE)
							SET_ENTITY_COLLISION(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), FALSE)
							IF bAttach
								ATTACH_ENTITY_TO_ENTITY(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj),LocalPlayerPed,GET_PED_BONE_INDEX(LocalPlayerPed,BONETAG_PH_L_HAND),<<0,0,0>>,<<0,0,0>>)
							ENDIF
							SET_ENTITY_INVINCIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), TRUE)
							SET_MODEL_AS_NO_LONGER_NEEDED(mnModel)
							SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), bCreateVisible)
							CLEAR_BIT(iLocalBoolCheck12,LBOOL12_OBJ_RES_KEYCARD)
							RETURN TRUE
						ENDIF
					ELSE
						RETURN TRUE
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ELSE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC DESKTOP_WALLPAPER GET_HACKING_BACKGROUND(INT ibackground)

	SWITCH ibackground
		CASE ciFMMC_HACK_SCREEN_GENERIC
			RETURN WALL_GENERIC
		BREAK
		CASE  ciFMMC_HACK_SCREEN_FIB
			RETURN WALL_FBI
		BREAK
		CASE ciFMMC_HACK_SCREEN_BANK
			RETURN WALL_BANK		
		BREAK
		CASE ciFMMC_HACK_SCREEN_HUMANE
			RETURN WALL_HUMANE		
		BREAK
		CASE ciFMMC_HACK_SCREEN_GOV
			RETURN WALL_GOVERMENT		
		BREAK
		CASE ciFMMC_HACK_SCREEN_MERRYW
			RETURN WALL_MERRYWEATHER		
		BREAK
	ENDSWITCH
	
	RETURN WALL_GENERIC

ENDFUNC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Legacy Hacking Minigame -----------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions relating to the Pacific Standard hacking minigame.  ----------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNC BOOL IS_OBJECT_A_LAPTOP(OBJECT_INDEX objThisObj)
	IF GET_ENTITY_MODEL(objThisObj) = prop_laptop_01a
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC PROCESS_HACKING_MINI_GAME(OBJECT_INDEX tempObj,INT iobj, BOOL bAltHackingGame = FALSE)
	
	#IF IS_DEBUG_BUILD
		IF iHackProgress > 0
			IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
				IF SHOULD_USE_ARMOUR_BAG_ANIMS()
					PRINTLN("[RCC MISSION][HACK ANIMS] PLAYER WEARING ARMOUR")
				ENDIF
				
				IF SHOULD_USE_SUIT_BAG_ANIMS() 
					PRINTLN("[RCC MISSION][HACK ANIMS] PLAYER WEARING SUIT")
				ENDIF	
				
				IF NOT SHOULD_USE_ARMOUR_BAG_ANIMS()
				AND NOT SHOULD_USE_SUIT_BAG_ANIMS() 
					PRINTLN("[RCC MISSION][HACK ANIMS] PLAYER WEARING NORMAL")
				ENDIF
				
				IF IS_PED_WEARING_HIGH_HEELS(LocalPlayerPed)
					PRINTLN("[RCC MISSION][HACK ANIMS] PLAYER WEARING HEELS")
				ENDIF
			ENDIF
		ENDIF
	#ENDIF
		
	//For the hacking mini game. 
	INT istartLives,iMaxLives,iSpeed,iDecay,iScreenX, iScreenY,iLocalHackLimitTimer
	BOOL bJustBrute,bJustConnect
	BOOL bDownAndOut = TRUE
	INT iThisLocalSceneID
	
	VECTOR vObjRot

	VECTOR vTemp1 
	VECTOR vTemp2
	
	IF MC_playerBD[iPartToUse].iObjNear = -1
		IF GET_DISTANCE_BETWEEN_ENTITIES(LocalPlayerPed,tempObj) <= 3.0
			SET_OBJ_NEAR(iObj)
		ENDIF
	ENDIF

	IF b_cibsLEGACY_FMMC_MINI_GAME_IGNORE_BRUTE
	AND b_cibsLEGACY_FMMC_MINI_GAME_IGNORE_CONNECT
	AND b_cibsLEGACY_FMMC_MINI_GAME_DIFF_EASY
	AND b_cibsLEGACY_FMMC_MINI_GAME_DIFF_HARD
	
	ENDIF
	
	IF NOT IS_VECTOR_ZERO(vHackOffset)
		
	ENDIF
	
	#IF IS_DEBUG_BUILD
		IF NOT bSetUpHackWidgets
			bSetUpHackWidgets = TRUE
		ENDIF
	#ENDIF
	
	IF iHackProgress > 0
		IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
			DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_PAUSE)
		ENDIF
	ENDIF
	
	IF MC_playerBD[iPartToUse].iObjHacked = -1
		IF MC_serverBD.iObjHackPart[iobj] = -1
			IF MC_playerBD[iPartToUse].iObjHacking = -1
				IF bPlayerToUseOK
					IF GET_DISTANCE_BETWEEN_ENTITIES(LocalPlayerPed,tempObj) < 2.0
						IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
							//update
							IF NOT IS_BIT_SET(MC_playerBD[iPartToUse].iRequestHackAnimBitset,iobj)
								REQUEST_ANIM_DICT("anim@heists@humane_labs@emp@hack_door")
								SET_BIT(MC_playerBD[iPartToUse].iRequestHackAnimBitset,iobj)
							ENDIF
							vGoToPointOffset = vHackLaptopGotoOffset
						ELSE
							IF IS_OBJECT_A_LAPTOP(tempObj)
								vGoToPointOffset = vHackLaptopGotoOffset
							ELSE
								vGoToPointOffset = vHackKeypadGotoOffset
							ENDIF
						ENDIF
						
						VECTOR vAACoordOb 
						VECTOR vAACoordPro
						vAACoordOb = GET_ENTITY_COORDS(tempObj)
						vAACoordOb.z = vAACoordOb.z + fThisTweakValue1
						
						vAACoordPro = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,vHackAAOffset)
						vAACoordPro.z = vAACoordPro.z - fThisTweakValue2
						
						DRAW_DEBUG_CROSS(vGoToPoint,0.5,0,0,255,255)
						
						IF IS_ENTITY_IN_ANGLED_AREA( LocalPlayerPed, vAACoordOb, vAACoordPro, 1.200000)
							IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
								IF NOT IS_PHONE_ONSCREEN()
									BOOL IsMiniGameBlocked
						
									IsMiniGameBlocked = IS_THE_MINIGAME_OBJECT_BLOCKED_BY_VEH(tempObj,1.0)
									
									IF NOT IsMiniGameBlocked
										DISPLAY_MINIGAME_PROMPT("MC_HACK_1", iObj, TRUE)
									ENDIF
									IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL,INPUT_CONTEXT)
										IF NOT IsMiniGameBlocked
											SET_OBJECT_HACKING(iObj)
											CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
											CLEAR_BIT(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
											RESET_NET_TIMER(tdHackTimer)
											iHackLimitTimer = 0
											iHackProgress = 0
											
											IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
												IF HAS_ANIM_DICT_LOADED("anim@heists@humane_labs@emp@hack_door")
													FLOAT fGroundZTemp
													SET_PED_USING_ACTION_MODE(LocalPlayerPed,FALSE)
													fObjRot = GET_ENTITY_HEADING(tempObj)
													vGoToPoint = GET_ANIM_INITIAL_OFFSET_POSITION("anim@heists@humane_labs@emp@hack_door", "hack_intro", GET_ENTITY_COORDS(tempObj), <<0.0, 0.0, fObjRot+ 100>>)
													GET_GROUND_Z_FOR_3D_COORD(vGoToPoint + <<0.0, 0.0, 0.5>>, fGroundZTemp)
													vGoToPoint.z = fGroundZTemp
													
													SEQUENCE_INDEX ThisSequenceIndex				
													CLEAR_SEQUENCE_TASK(ThisSequenceIndex)
													OPEN_SEQUENCE_TASK(ThisSequenceIndex)
														TASK_GO_STRAIGHT_TO_COORD(NULL, vGoToPoint, PEDMOVE_WALK,  DEFAULT_TIME_BEFORE_WARP , fObjRot)
														TASK_LOOK_AT_ENTITY(NULL,tempObj,5000)
													CLOSE_SEQUENCE_TASK(ThisSequenceIndex)
													TASK_PERFORM_SEQUENCE(LocalPlayerPed, ThisSequenceIndex)
													CLEAR_SEQUENCE_TASK(ThisSequenceIndex)
													PRINTLN("[RCC MISSION] Dictionary loaded in time - assigning go to")
												ENDIF
											ENDIF
											
											PRINTLN("[RCC MISSION] local player has started hacking, part: ",iPartToUse)
										ENDIF
									ENDIF
								ELSE
									IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("MC_HACK_1")
										CLEAR_HELP()
									ENDIF
								ENDIF
							ENDIF
						ENDIF
					ELSE
						IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
							IF IS_BIT_SET(MC_playerBD[iPartToUse].iRequestHackAnimBitset,iobj)
								IF GET_DISTANCE_BETWEEN_ENTITIES(LocalPlayerPed,tempObj) > 3.0
									REMOVE_ANIM_DICT("anim@heists@humane_labs@emp@hack_door")
									CLEAR_BIT(MC_playerBD[iPartToUse].iRequestHackAnimBitset,iobj)
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			ELSE
				IF IS_BIT_SET(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
					IF bAltHackingGame = TRUE
						PLAY_SOUND_FRONTEND(-1,"Hack_Failed" ,"DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS", FALSE)
					ENDIF
					IF IS_AUDIO_SCENE_ACTIVE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE")
						STOP_AUDIO_SCENE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE" )
					ENDIF
					TASK_CLEAR_LOOK_AT(LocalPlayerPed)
					//SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,TRUE,FALSE)
					CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
					CLEAR_BIT(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
					CLEAR_OBJECT_HACKING()
					CLEANUP_MENU_ASSETS()
					FORCE_QUIT_FAIL_HACKING_MINIGAME(sHackingData)
					RESET_HACKING_DATA(sHackingData)
					CLEAR_PED_TASKS(LocalPlayerPed)
					NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
					ENABLE_INTERACTION_MENU()
					PRINTLN("[RCC MISSION]  local player has failed hacking, part: ",iPartToUse)
					
					iHackProgress++
					iHackLimitTimer = 0
					iHackProgress = 0
				ENDIF
			ENDIF
		ELSE
			
			IF MC_playerBD[iPartToUse].iObjHacking != -1
			
				//check for hacking minigame being interrupted, fix for B*2118175
				IF (NOT bPlayerToUseOK) OR g_bMissionEnding
					IF IS_BIT_SET(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
						IF bAltHackingGame = TRUE
							PLAY_SOUND_FRONTEND(-1,"Hack_Failed" ,"DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS", FALSE)
						ENDIF
						
						IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
							DELETE_LAPTOP_OBJECT()
							DELETE_HACK_BAG_OBJECT()
							DELETE_HACKING_KEYCARD_OBJECT()
							APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
						ENDIF
						
						CLEAN_UP_MINIGAME_OBJECTS()
						
						IF IS_AUDIO_SCENE_ACTIVE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE")
							STOP_AUDIO_SCENE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE" )
						ENDIF
						
						IF bPlayerToUseOK
							CLEAR_PED_TASKS(LocalPlayerPed)
							TASK_CLEAR_LOOK_AT(LocalPlayerPed)
						ENDIF				
						
						CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
						CLEAR_BIT(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
						CLEAR_OBJECT_HACKING()

						CLEANUP_MENU_ASSETS()
						FORCE_QUIT_FAIL_HACKING_MINIGAME(sHackingData)
						RESET_HACKING_DATA(sHackingData)
						
						NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
						ENABLE_INTERACTION_MENU()
						PRINTLN("[RCC MISSION] Local player has failed hacking minigame due to death, part: ", iPartToUse, ". Running fail cleanup.")
						iHackProgress++
						iHackLimitTimer = 0
						iHackProgress = 0
					ENDIF
				ENDIF
				
				IF MC_serverBD.iObjHackPart[iobj] = iPartToUse

					istartLives =4
					iMaxLives = 4
					iSpeed = 50
					iDecay = 7
					
					IF MC_serverBD_4.iCurrentHighestPriority[MC_playerBD[iPartToUse].iteam] < FMMC_MAX_RULES
						iWallPaper = g_FMMC_STRUCT.sFMMCEndConditions[MC_playerBD[iPartToUse].iteam].iHackScreen[MC_serverBD_4.iCurrentHighestPriority[MC_playerBD[iPartToUse].iteam]]
						PRINTLN("[RCC MISSION] [AW_HACKING] iWallPaper: ", iWallPaper)
					ENDIF
				
					FLOAT fGroundZTemp
					
					IF iHackProgress > 0
						DRAW_DEBUG_CROSS(vGoToPoint,0.5,0,0,255,255)
					ENDIF

					SWITCH iHackProgress
						CASE 0
							IF DOES_ENTITY_EXIST(tempObj)
							
								IF bAltHackingGame //3988432
									//Unlock columns
									sColumnData[0].bRowLocked = FALSE
									sColumnData[1].bRowLocked = FALSE
									sColumnData[2].bRowLocked = FALSE
									sColumnData[3].bRowLocked = FALSE
									sColumnData[4].bRowLocked = FALSE
									sColumnData[5].bRowLocked = FALSE
									sColumnData[6].bRowLocked = FALSE
									sColumnData[7].bRowLocked = FALSE
									CLEAR_BIT(sHackingData.bsHacking, BS_NEW_HACKING_GAME_SOLVED)
									PRINTLN("[RCC MISSION] [AW_HACKING] Resetting progress for 'lockpicking' minigame")
								ENDIF
								
								IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
									vGoToPointOffset = vHackKeycardGotoOffset
								ELSE
									IF IS_OBJECT_A_LAPTOP(tempObj)
										vGoToPointOffset = vHackLaptopGotoOffset
									ELSE
										vGoToPointOffset = vHackKeypadGotoOffset
									ENDIF
								ENDIF

								vGoToPoint = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,vGoToPointOffset)
								
								GET_GROUND_Z_FOR_3D_COORD(vGoToPoint,fGroundZTemp)
								vGoToPoint.z = fGroundZTemp 
								
								IF IS_PLAYSTATION_PLATFORM()
								OR IS_XBOX_PLATFORM()
									sKeyPadAnim = "mp_heists@keypad@"
								ENDIF
								
								IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
									//2006221
									sLaptopHackDict = GET_LAPTOP_HACK_DICT()
									REQUEST_MODEL(hei_Prop_Hst_Laptop)
									REQUEST_ANIM_DICT(sLaptopHackDict)
								ELSE
									IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
										//1959134
										REQUEST_MODEL(HEI_PROP_HEI_ID_BIO)
										REQUEST_MODEL(PROP_PHONE_ING_03)
										REQUEST_ANIM_DICT("anim@heists@humane_labs@emp@hack_door")
									ELSE
										IF IS_OBJECT_A_LAPTOP(tempObj)
											REQUEST_ANIM_DICT("missheist_jewel@hacking")
										ELSE
											REQUEST_SCRIPT_AUDIO_BANK("DLC_MPHEIST/HEIST_USE_KEYPAD")
											REQUEST_ANIM_DICT(sKeyPadAnim)
										ENDIF
									ENDIF
								ENDIF
								
								
								PRINTLN("[RCC MISSION] REQUEST_HACKING_MINI_GAME: GET_ENTITY_ROTATION: ", vobjRot)
								
								//sHackingData.b_wallpaper_initialised = FALSE
								CLEAR_BIT(sHackingData.bsHacking,BS_WALLPAPER_INITIALISED)
								IF MC_serverBD_1.iPlayerHacking > -1 AND MC_serverBD_1.iPlayerHacking < GET_MAXIMUM_PLAYERS_ON_MISSION()
								CLEAR_BIT(MC_playerBD[ MC_serverBD_1.iPlayerHacking ].iClientBitSet2, PBBOOL2_HACKING_MINIGAME_COMPLETED)
								ENDIF
								MC_serverBD_1.iPlayerHacking = -1
								REQUEST_HACKING_MINI_GAME()
								CLEANUP_MENU_ASSETS()
								PRINTLN("[RCC MISSION] REQUEST_HACKING_MINI_GAME")
								IF NOT IS_FAKE_MULTIPLAYER_MODE_SET()
									NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE|NSPC_PREVENT_EVERYBODY_BACKOFF|NSPC_LEAVE_CAMERA_CONTROL_ON|NSPC_ALLOW_PAD_SHAKE|NSPC_REENABLE_CONTROL_ON_DEATH)
								ELSE
									NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_PREVENT_EVERYBODY_BACKOFF|NSPC_LEAVE_CAMERA_CONTROL_ON|NSPC_ALLOW_PAD_SHAKE|NSPC_REENABLE_CONTROL_ON_DEATH)
								ENDIF

								REINIT_NET_TIMER(tdHackTimer)
								PRINTLN("[RCC MISSION] SET_SCRIPT_GFX_DRAW_ORDER(GFX_ORDER_BEFORE_HUD)")
								//SET_SCRIPT_GFX_DRAW_ORDER(GFX_ORDER_BEFORE_HUD)
								SET_PED_PROOFS_FOR_MINIGAME(LocalPlayerPed) 
								PRINTLN("[RCC MISSION] hacking details: iStartLives = ", istartLives,",iMaxLives = ",iMaxLives,",iSpeed = ",iSpeed ,",iDecay = ",iDecay)
								iHackProgress++
							ENDIF
						BREAK
						
						CASE 1
						
							
							VECTOR vPlayerCord
						
							IF HAVE_HACKING_ASSETS_LOADED()
							AND LOAD_MENU_ASSETS()	

								IF bAltHackingGame
									sHackingData.bTestHacking = TRUE
								ENDIF
								
								IF bLocalPlayerPedOk
									CLEAR_PED_TASKS(LocalPlayerPed)
									
									//SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,FALSE,FALSE)
									vobjRot = GET_ENTITY_ROTATION(tempObj)
									NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE|NSPC_PREVENT_EVERYBODY_BACKOFF|NSPC_LEAVE_CAMERA_CONTROL_ON|NSPC_ALLOW_PAD_SHAKE|NSPC_REENABLE_CONTROL_ON_DEATH)
									IF GET_SCRIPT_TASK_STATUS(LocalPlayerPed,SCRIPT_TASK_PERFORM_SEQUENCE)<> PERFORMING_TASK
										SEQUENCE_INDEX ThisSequenceIndex				
										CLEAR_SEQUENCE_TASK(ThisSequenceIndex)
										OPEN_SEQUENCE_TASK(ThisSequenceIndex)
											vPlayerCord = GET_ENTITY_COORDS(LocalPlayerPed)
											vPlayerCord.z = vGoToPoint.z
											
											IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
												SET_PED_USING_ACTION_MODE(LocalPlayerPed,FALSE)
												vPlayAnimAdvancedPlayback = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,<<0,0.07,0>>)
												fObjRot = GET_ENTITY_HEADING(tempObj)
												vGoToPoint = GET_ANIM_INITIAL_OFFSET_POSITION(sLaptopHackDict, "hack_enter", vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>)
												GET_GROUND_Z_FOR_3D_COORD(vGoToPoint + <<0.0, 0.0, 0.5>>, fGroundZTemp)
												vGoToPoint.z = fGroundZTemp
											ELIF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
												SET_PED_USING_ACTION_MODE(LocalPlayerPed,FALSE)
												fObjRot = GET_ENTITY_HEADING(tempObj)
												vGoToPoint = GET_ANIM_INITIAL_OFFSET_POSITION("anim@heists@humane_labs@emp@hack_door", "hack_intro", GET_ENTITY_COORDS(tempObj), <<0.0, 0.0, fObjRot+ 100>>)
												GET_GROUND_Z_FOR_3D_COORD(vGoToPoint + <<0.0, 0.0, 0.5>>, fGroundZTemp)
												vGoToPoint.z = fGroundZTemp
											ELIF IS_OBJECT_A_LAPTOP(tempObj)
												fObjRot = GET_ENTITY_HEADING(tempObj)
												vGoToPoint = GET_ANIM_INITIAL_OFFSET_POSITION("missheist_jewel@hacking", "hack_intro", GET_ENTITY_COORDS(tempObj), <<0.0, 0.0, fObjRot>>)
												GET_GROUND_Z_FOR_3D_COORD(vGoToPoint + <<0.0, 0.0, 0.5>>, fGroundZTemp)
												vGoToPoint.z = fGroundZTemp
											ELSE
												fObjRot = GET_ENTITY_HEADING(tempObj)
												vGoToPoint = GET_ANIM_INITIAL_OFFSET_POSITION(sKeyPadAnim, "enter", GET_ENTITY_COORDS(tempObj), <<0.0, 0.0, fObjRot>>)
												GET_GROUND_Z_FOR_3D_COORD(vGoToPoint + <<0.0, 0.0, 0.5>>, fGroundZTemp)
												vGoToPoint.z = fGroundZTemp
											ENDIF
											
											PRINTLN("[AW_MISSION] Distance between player and goto",GET_DISTANCE_BETWEEN_COORDS(vPlayerCord,vGoToPoint, FALSE))
											
											IF GET_DISTANCE_BETWEEN_COORDS(vPlayerCord,vGoToPoint, FALSE) > fUseGoToDistance
												//TASK_FOLLOW_NAV_MESH_TO_COORD(NULL, vGoToPoint, PEDMOVE_WALK,  DEFAULT_TIME_BEFORE_WARP , 0.1, ENAV_STOP_EXACTLY, fObjRot)
												TASK_GO_STRAIGHT_TO_COORD(NULL, vGoToPoint, PEDMOVE_WALK,  DEFAULT_TIME_BEFORE_WARP , fObjRot)
												PRINTLN("[AW_MISSION] Too far away using goto ")
											ENDIF
											TASK_LOOK_AT_ENTITY(NULL,tempObj,5000)
										CLOSE_SEQUENCE_TASK(ThisSequenceIndex)
										TASK_PERFORM_SEQUENCE(LocalPlayerPed, ThisSequenceIndex)
										CLEAR_SEQUENCE_TASK(ThisSequenceIndex)
									ELSE
										PRINTLN("[AW_MISSION] Already performing a task sequence ")
									ENDIF
									
									vTemp1 = GET_ENTITY_COORDS(LocalPlayerPed) 
									vTemp2 = GET_ENTITY_COORDS(tempObj) 
									fObjRot = vobjRot.z
									
									IF IS_OBJECT_A_LAPTOP(tempObj)
										vHackLaptopScenePlayback.z = vTemp1.z - vTemp2.z
									ELSE
										vHackKeypadScenePlayback.z = vTemp1.z - vTemp2.z
									ENDIF
									
									PRINTLN("[AW_MISSION] iThisHackAnimProgress = 2 ")
									IF IS_OBJECT_A_LAPTOP(tempObj)
										PRINTLN("[AW_MISSION] vScenePlayback: ")PRINTLN(vHackLaptopScenePlayback)
									ELSE
										PRINTLN("[AW_MISSION] vScenePlayback: ")PRINTLN(vHackKeypadScenePlayback)
									ENDIF
									PRINTLN("[AW_MISSION] vGoTo: ")PRINTLN(vGoToPoint)
									PRINTLN("[AW_MISSION]Heading: ")PRINTLN(vobjRot.z)
									REQUEST_MISSION_AUDIO_BANK("Vault_Door")
									REINIT_NET_TIMER(tdHackTimer)
									iHackProgress++
								ENDIF

							ELSE
								PRINTLN("[RCC MISSION]  WAITING FOR HAVE_HACKING_ASSETS_LOADED")
							ENDIF
							
						BREAK

						
						CASE 2
							
							IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
								//2006221
								REQUEST_ANIM_DICT(sLaptopHackDict)
								IF HAS_ANIM_DICT_LOADED(sLaptopHackDict)
									iHackProgress++	
								ENDIF
							ELSE
								IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
									//1959134
									REQUEST_ANIM_DICT("anim@heists@humane_labs@emp@hack_door")
									IF HAS_ANIM_DICT_LOADED("anim@heists@humane_labs@emp@hack_door")
										iHackProgress++	
									ENDIF
								ELSE
									IF IS_OBJECT_A_LAPTOP(tempObj)
										IF HAS_ANIM_DICT_LOADED("missheist_jewel@hacking")
											PRINTLN("[AW_MISSION] Laptop iHackProgress = 3 ")
											iHackProgress++
										ENDIF
									ELSE
										IF HAS_ANIM_DICT_LOADED(sKeyPadAnim)
											PRINTLN("[AW_MISSION] Keypad iHackProgress = 3 ")
											vPlayAnimAdvancedPlayback = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,vHackKeypadScenePlayback)
											PRINTLN("[AW_MISSION] vPlayAnimAdvancedPlayback: ")PRINTLN(vPlayAnimAdvancedPlayback)
											iHackProgress++
										ENDIF
									ENDIF
								ENDIF
							ENDIF
	
						BREAK
						
						CASE 3

							FLOAT fDistFromAnimStart, fHeadingDiffFromAnimStart
							VECTOR vInitialRot
							IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
								vInitialRot = GET_ANIM_INITIAL_OFFSET_POSITION(sLaptopHackDict, "hack_enter", vPlayAnimAdvancedPlayback, <<0.0, 0.0, fObjRot>>)
							ELIF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
								vInitialRot = GET_ANIM_INITIAL_OFFSET_POSITION("anim@heists@humane_labs@emp@hack_door", "hack_intro", GET_ENTITY_COORDS(tempObj), <<0.0, 0.0, fObjRot+ 100>>)
							ELIF IS_OBJECT_A_LAPTOP(tempObj)
								vInitialRot = GET_ANIM_INITIAL_OFFSET_POSITION("missheist_jewel@hacking", "hack_intro", GET_ENTITY_COORDS(tempObj), <<0.0, 0.0, fObjRot>>)
							ELSE
								vInitialRot = GET_ANIM_INITIAL_OFFSET_POSITION(sKeyPadAnim, "enter", GET_ENTITY_COORDS(tempObj), <<0.0, 0.0, fObjRot>>)
							ENDIF
						
							fDistFromAnimStart = VDIST(GET_ENTITY_COORDS(LocalPlayerPed, FALSE), vGoToPoint + <<0.0, 0.0, 1.0>>)
							fHeadingDiffFromAnimStart = ABSF(GET_ENTITY_HEADING(LocalPlayerPed) - vInitialRot.z)
							
							IF fHeadingDiffFromAnimStart > 180.0
								fHeadingDiffFromAnimStart -= 360.0
							ENDIF
							
							IF GET_SCRIPT_TASK_STATUS(LocalPlayerPed,SCRIPT_TASK_PERFORM_SEQUENCE)<> PERFORMING_TASK
							OR (fDistFromAnimStart < 0.2 AND ABSF(fHeadingDiffFromAnimStart) < 10.0)
							OR HAS_NET_TIMER_EXPIRED(tdHackTimer, 6000)
								TASK_LOOK_AT_ENTITY(LocalPlayerPed,tempObj,-1)
								
								ADD_MENU_HELP_KEY_INPUT( INPUT_FRONTEND_ACCEPT,		"HACK_SEL")	//select
								ADD_MENU_HELP_KEY_INPUT( INPUT_FRONTEND_CANCEL,		"HACK_BAC")	//back
								ADD_MENU_HELP_KEY_GROUP( INPUTGROUP_FRONTEND_DPAD_LR,	"HACK_MOV")	//move mouse
								
								IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
										IF CREATE_HACK_BAG_OBJECTS(TRUE)
											SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,FALSE)
											vPlayAnimAdvancedPlayback = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,<<0,0.07,0>>)
											PRINTLN("[AW_MISSION] iHackProgress = 4 ")
											iHackProgress++
										ENDIF
								ELSE
									IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
											SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,FALSE)
											//IF CREATE_HACKING_KEYCARD_OBJECT(FALSE)
											IF CREATE_FAKE_PHONE_FOR_HACKING_ANIMS(FALSE)
												vPlayAnimAdvancedPlayback = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,vHackKeycardScenePlayback)
												PRINTLN("[AW_MISSION] iHackProgress = 4 ")
												iHackProgress++
											ENDIF
									ELSE
										IF NOT IS_OBJECT_A_LAPTOP(tempObj)
											PRINTLN("[AW_MISSION] iHackProgress = 4 ")
											iHackProgress++
										ELSE
											PRINTLN("[AW_MISSION]  Laptop iHackProgress = 5 ")
											iHackProgress = 5
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						BREAK
						
						CASE 4
							
							//IF SLIDE_TO_PLAYER_TO_COORD(vTempPosition,vPlayAnimAdvancedPlayback,vTempRotation,<<0,0,fObjRot>>,0.01)
								PRINTLN("[AW_MISSION] iHackProgress = 5 ")
								iHackProgress++
							//ENDIF
						
						BREAK
						
						CASE 5
							IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
								IF HAS_ANIM_DICT_LOADED("anim@heists@ornate_bank@hack")
								OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,6000)
										IF CREATE_LAPTOP_FOR_HACKING_ANIMS(FALSE)
										AND CREATE_HACKING_KEYCARD_OBJECT(FALSE,FALSE)
										
											//The box is being treated as outside the interior, so force the right interior room here.
											IF LocalPlayerCurrentInterior != NULL
											AND iLocalPlayerCurrentRoomKey != 0
												FORCE_ROOM_FOR_ENTITY(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), LocalPlayerCurrentInterior, iLocalPlayerCurrentRoomKey)
												FORCE_ROOM_FOR_ENTITY(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), LocalPlayerCurrentInterior, iLocalPlayerCurrentRoomKey)
												FORCE_ROOM_FOR_ENTITY(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3), LocalPlayerCurrentInterior, iLocalPlayerCurrentRoomKey)
											ENDIF
											
											vPlayAnimAdvancedPlayback = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,<<0,0.07,0>>)
											sBagAnim = GET_BAG_ENTER_ANIM_NAME()
											
											MC_playerBD[iPartToUse].iSynchSceneID  = NETWORK_CREATE_SYNCHRONISED_SCENE(vPlayAnimAdvancedPlayback, <<0,0, GET_ENTITY_HEADING(tempObj)>>, DEFAULT, TRUE)
											//MC_playerBD[iPartToUse].iSynchSceneID  = NETWORK_CREATE_SYNCHRONISED_SCENE(vPlayAnimAdvancedPlayback, <<0,0,0>>, DEFAULT, TRUE)
											NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID, sLaptopHackDict, "hack_enter", NORMAL_BLEND_IN, NORMAL_BLEND_OUT, SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON | SYNCED_SCENE_ABORT_ON_DEATH , RBF_PLAYER_IMPACT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, "hack_enter_card", NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, "hack_enter_laptop", NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, sBagAnim , NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID )

											//SET_PED_USING_ACTION_MODE(LocalPlayerPed,FALSE)
											
											FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3))

											iSafetyTimer = GET_GAME_TIMER()
											iHackProgress++
										ENDIF
								ENDIF
							ELSE
								IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
									//1959134
									REQUEST_ANIM_DICT("anim@heists@humane_labs@emp@hack_door")
									IF HAS_ANIM_DICT_LOADED("anim@heists@humane_labs@emp@hack_door")
									OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,6000)
										g_FMMC_STRUCT.bDisablePhoneInstructions = TRUE
										//vPlayAnimAdvancedPlayback
										vTemp1 = GET_ENTITY_ROTATION(tempObj)
										fObjRot = vTemp1.z 
										fObjRot = fObjRot + 100
										
										//TASK_PLAY_ANIM_ADVANCED(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_intro",GET_ENTITY_COORDS(tempObj),<<0,0,fObjRot>>,SLOW_BLEND_IN,NORMAL_BLEND_OUT,-1, AF_EXTRACT_INITIAL_OFFSET| AF_HIDE_WEAPON | AF_USE_KINEMATIC_PHYSICS | AF_NOT_INTERRUPTABLE | AF_USE_MOVER_EXTRACTION | AF_HOLD_LAST_FRAME )
										
										MC_playerBD[iPartToUse].iSynchSceneID  = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(tempObj),<<0,0,fObjRot>>, DEFAULT, TRUE)
										NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID, "anim@heists@humane_labs@emp@hack_door", "hack_intro", SLOW_BLEND_IN, SLOW_BLEND_OUT, SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON | SYNCED_SCENE_ABORT_ON_DEATH , RBF_PLAYER_IMPACT, WALK_BLEND_IN)
										NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID )
										
										PRINTLN("[AW_MISSION] iHackProgress = 6")
										iSafetyTimer = GET_GAME_TIMER()
										
										HANG_UP_AND_PUT_AWAY_PHONE(TRUE)
										
										iHackProgress++
									ENDIF
								ELSE
									IF IS_OBJECT_A_LAPTOP(tempObj)
										REQUEST_ANIM_DICT("missheist_jewel@hacking")
										IF HAS_ANIM_DICT_LOADED("missheist_jewel@hacking")
											MC_playerBD[iPartToUse].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(vHackLaptopScenePlayback, <<0,0,0>>, EULER_YXZ, TRUE)	
											NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID, "missheist_jewel@hacking", "hack_intro", SLOW_BLEND_IN, NORMAL_BLEND_OUT, SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_HIDE_WEAPON| SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON  | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_ABORT_ON_DEATH, RBF_PLAYER_IMPACT)
											NETWORK_ATTACH_SYNCHRONISED_SCENE_TO_ENTITY(MC_playerBD[iPartToUse].iSynchSceneID,tempObj,-1)
											NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
											PRINTLN("[AW_MISSION] Laptop iHackProgress = 6 ")
											iHackProgress++
										ENDIF
									ELSE
										REQUEST_ANIM_DICT(sKeyPadAnim )
										IF HAS_ANIM_DICT_LOADED(sKeyPadAnim )
											TASK_PLAY_ANIM_ADVANCED(LocalPlayerPed,sKeyPadAnim, "enter",vPlayAnimAdvancedPlayback,<<0,0,fObjRot>>,SLOW_BLEND_IN,NORMAL_BLEND_OUT,-1, AF_HIDE_WEAPON | AF_NOT_INTERRUPTABLE | AF_USE_MOVER_EXTRACTION | AF_HOLD_LAST_FRAME | AF_USE_KINEMATIC_PHYSICS )
											PRINTLN("[AW_MISSION] iHackProgress = 6 ")
											iHackProgress++
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						
						BREAK
						
						CASE 6
							IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
								IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
								OR NOT (IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
								AND CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,500))
									 PRINTLN("[AW_MISSION] Removing Component bag ")
									 PRINTLN("[AW_MISSION] iHackProgress = 7 ")
									 REMOVE_PLAYER_BAG()
									 iHackProgress++
								ENDIF
							ELSE
								iHackProgress++
							ENDIF
						BREAK
						
						CASE 7
							IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
								IF HAS_ANIM_DICT_LOADED(sLaptopHackDict)
									
										
										IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
										OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,8000)
										
											//card
											IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.227
												IF NOT IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj))
													SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), TRUE)
												ENDIF
											ENDIF
											
											//laptop
											IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.714
												IF NOT IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2))
													SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), TRUE)
												ENDIF
											ENDIF
										
											IF DOES_ENTITY_EXIST(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3))
												IF NOT IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3))
												AND HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)  
													SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3), TRUE)
													PRINTLN("[AW_MISSION] Setting minigame bag object visible. ")
												ENDIF
											ENDIF
											
											IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.932
											OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,8000)
												iSafetyTimer = GET_GAME_TIMER()
												PRINTLN("[AW_MISSION] iHackProgress = 8 ")
												iHackProgress++
											ENDIF
										ENDIF
								ENDIF
							ELSE
								IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
									//1959134
									//PHONE
//									IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_intro")
//										IF GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_intro") > 0.15
//											SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), TRUE)
//										ENDIF
//									ENDIF
									
									IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
										IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.15
											SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), TRUE)
										ENDIF
									ENDIF
									
									//IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_intro")
									IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
									OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,6000)
										//IF GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_intro") > 0.5
										IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.5
											IF GET_NUMBER_OF_THREADS_RUNNING_THE_SCRIPT_WITH_THIS_HASH( HASH( "cellphone_flashhand" ) ) = 0
												IF IS_PED_DRUNK(LocalPlayerPed)
													QUIT_DRUNK_CAMERA_IMMEDIATELY()
													Force_All_Drunk_Peds_To_Become_Sober_And_Quit_Camera()
													Make_Ped_Sober(LocalPlayerPed)
												ENDIF
												SET_BIT (BitSet_CellphoneTU, g_BSTU_REMOVE_SNAPMATIC_GRID)
												LAUNCH_CELLPHONE_APPLICATION(AppCamera, FALSE, TRUE, FALSE)
												
												PRINTLN("[AW_MISSION] iHackProgress = 8 ")
												iSafetyTimer = GET_GAME_TIMER()
												iHackProgress++
											ENDIF
										ENDIF
									ELSE
										PRINTLN("[AW_MISSION] Failing hack at stage 6, no keycard anim running")
										SET_HACK_FAIL_BIT_SET(16)
									ENDIF
								ELSE
									IF IS_OBJECT_A_LAPTOP(tempObj)
										IF IS_PAST_SYNC_SCENE_PHASE(MC_playerBD[iPartToUse].iSynchSceneID,0.99)
											MC_playerBD[iPartToUse].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(vHackLaptopScenePlayback, <<0,0,0>>, EULER_YXZ, FALSE,TRUE)	
											NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID, "missheist_jewel@hacking", "hack_loop", NORMAL_BLEND_IN, NORMAL_BLEND_OUT, SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON | SYNCED_SCENE_ABORT_ON_DEATH, RBF_PLAYER_IMPACT)
											NETWORK_ATTACH_SYNCHRONISED_SCENE_TO_ENTITY(MC_playerBD[iPartToUse].iSynchSceneID,tempObj,-1)
											NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
											iSafetyTimer = GET_GAME_TIMER()
											
											IF MC_serverBD_1.iPlayerHacking = -1
												MC_serverBD_1.iPlayerHacking = iLocalPart
											ENDIF
											
											iHackProgress++
											
											PRINTLN("[AW_MISSION] iHackProgress = 8 ")
										ELSE
											iThisLocalSceneID = NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)
											IF iThisLocalSceneID = -1
											OR (NOT IS_SYNCHRONIZED_SCENE_RUNNING(iThisLocalSceneID))
												PRINTLN("[AW_MISSION] Failing hack at stage 6, no synch scene running")
												SET_HACK_FAIL_BIT_SET(14)
											ENDIF
										ENDIF
									ELSE
										IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed,sKeyPadAnim, "enter")
											IF GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed,sKeyPadAnim, "enter") > 0.99
												TASK_PLAY_ANIM(LocalPlayerPed,sKeyPadAnim, "idle_a",NORMAL_BLEND_IN,NORMAL_BLEND_OUT,-1,AF_HIDE_WEAPON | AF_NOT_INTERRUPTABLE | AF_LOOPING | AF_USE_KINEMATIC_PHYSICS)
												iSafetyTimer = GET_GAME_TIMER()
												iHackProgress++
												PRINTLN("[AW_MISSION] iHackProgress = 8 ")
											ENDIF
										ELSE
											PRINTLN("[AW_MISSION] Failing hack at stage 7, no keypad enter anim running")
											SET_HACK_FAIL_BIT_SET(13)
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						BREAK
						
						CASE 8
							IF CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,6000)
								iHackProgress++
							ENDIF
							
							IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
								iHackProgress++
							ELSE
								IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
									// 2200440 - Possible fix
									IF IS_PC_VERSION()
										IF (CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer, 1000)
										AND (NOT IS_SCREEN_FADING_OUT()
										AND NOT IS_SCREEN_FADED_OUT()))
											DO_SCREEN_FADE_OUT(400)
											CPRINTLN(DEBUG_COLIN, "[RCC MISSION] PROCESS HACKING MINIGAME -  - PC Version Calling Screen Fade Out")
										ENDIF
									ENDIF
									
									//1959134
									VECTOR g_Test3dPhonePosVec
									GET_MOBILE_PHONE_POSITION(g_Test3dPhonePosVec)
									
								   	PRINTLN( "[RCC MISSION] PROCESS HACKING MINIGAME - phone position: ", g_Test3dPhonePosVec, " g_Phone_Active_but_Hidden: ", g_Phone_Active_but_Hidden )
									
									IF g_Test3dPhonePosVec.x = 1.5 AND g_Test3dPhonePosVec.z = -17.0
									OR (IS_PC_VERSION() AND IS_SCREEN_FADED_OUT())
										IF (NOT IS_SCREEN_FADING_OUT()
										AND NOT IS_SCREEN_FADED_OUT())
											PRINTLN("[RCC MISSION] PROCESS HACKING MINIGAME - PHONE HAS FILLED SCREEN, DONE")
										ENDIF
										
										HANG_UP_AND_PUT_AWAY_PHONE(TRUE)
										iSafetyTimer = GET_GAME_TIMER()
										CLEAR_MENU_DATA()
										REMOVE_MENU_HELP_KEYS()
										
										IF IS_PC_VERSION()
											DO_SCREEN_FADE_IN(0)
											CPRINTLN(DEBUG_COLIN, "Circuit Hacking: DO_CIRCUIT_MINIGAME_LAUNCH_PHONE_INTRO - PC Version Calling Screen Fade In")
										ENDIF
										PRINTLN("[RCC MISSION][TELEMETRY]HACKING (DATA CRACK) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
										INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
										iHackProgress++
									ENDIF
									
									IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_intro")
										IF CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,6000)
											PRINTLN("[RCC MISSION] PROCESS HACKING MINIGAME - SAFETY TIMER HIT, DONE")
											iSafetyTimer = GET_GAME_TIMER()
											iHackProgress++
										ENDIF
									ELSE
										PRINTLN("[RCC MISSION] PROCESS HACKING MINIGAME - NOT PLAYING ANIM, DONE")
										iSafetyTimer = GET_GAME_TIMER()
										iHackProgress++
									ENDIF
									
								ELSE
									IF IS_OBJECT_A_LAPTOP(tempObj)
										IF IS_PAST_SYNC_SCENE_PHASE(MC_playerBD[iPartToUse].iSynchSceneID,0.4)
											PRINTLN("[AW_MISSION] Laptop iHackProgress = 9 ")
											iHackProgress++
										ELSE
											iThisLocalSceneID = NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)
											IF iThisLocalSceneID = -1
											OR (NOT IS_SYNCHRONIZED_SCENE_RUNNING(iThisLocalSceneID))
												PRINTLN("[AW_MISSION] Failing hack at stage 8, no synch scene running")
												SET_HACK_FAIL_BIT_SET(12)
											ENDIF
										ENDIF
									ELSE
										IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed,sKeyPadAnim, "idle_a")
											IF GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed,sKeyPadAnim, "idle_a") > 0.4
												//IF IS_PAST_SYNC_SCENE_PHASE(MC_playerBD[iPartToUse].iSynchSceneID,0.4)
													PRINTLN("[AW_MISSION] iHackProgress = 9 ")
													iHackProgress++
												//ENDIF
											ENDIF
										ELSE
											PRINTLN("[AW_MISSION] Failing hack at stage 8, no keypad idle anim running")
											SET_HACK_FAIL_BIT_SET(11)
										ENDIF
									ENDIF
								ENDIF
							ENDIF
							
						BREAK
						
						CASE 9
							IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
								IF bLocalPlayerPedOk
									REMOVE_MENU_HELP_KEYS()
									PRINTLN("[RCC MISSION] HAVE_HACKING_ASSETS_LOADED TRUE, MOVING TO HACK STAGE")
									//iWallPaper
									INITIALISE_HACKING_WALLPAPER_AND_ICONS(sHackingData, GET_HACKING_BACKGROUND(iWallPaper))

									SET_BIT(sHackingData.bsHacking,BS_IS_HACKING)
									RUN_HACKING_MINIGAME_WITH_PARAMETERS(sHackingData, istartLives, iMaxLives, iSpeed, iDecay, 8, 0,TRUE, bJustConnect, bJustBrute, TRUE, TRUE, FALSE, bDownAndOut)
									//NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_CLEAR_TASKS  | NSPC_CAN_BE_TARGETTED | NSPC_ALLOW_PLAYER_DAMAGE)
									NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE|NSPC_PREVENT_EVERYBODY_BACKOFF|NSPC_REENABLE_CONTROL_ON_DEATH)
									DISABLE_INTERACTION_MENU() 
									
									IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
										ADD_MENU_HELP_KEY_INPUT( INPUT_CURSOR_ACCEPT,		"HACK_SEL")	//select
									ELSE
										ADD_MENU_HELP_KEY_INPUT( INPUT_FRONTEND_ACCEPT,		"HACK_SEL")	//select
									ENDIF
									ADD_MENU_HELP_KEY_INPUT( INPUT_FRONTEND_CANCEL,		"HACK_BAC")	//back
									IF NOT bAltHackingGame
										ADD_MENU_HELP_KEY_GROUP( INPUTGROUP_SCRIPT_LSTICK_ALL,	"HACK_MOV")	//move mouse
									ENDIF
									
									//GlobalplayerBD_FM[NATIVE_TO_INT(LocalPlayer)].g_bIsHacking = TRUE
									SET_BIT(GlobalplayerBD_FM[NATIVE_TO_INT(LocalPlayer)].boolReplacementBS,GlobalPlayerBroadcastDataFM_BS_g_bIsHacking)
										START_AUDIO_SCENE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE" )
									
										IF bAltHackingGame
											IF NOT HAS_MINIGAME_TIMER_BEEN_INITIALISED(0)
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DATA CRACK) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DATA CRACK) - START MINIGAME TIMER - SLOT 0")
												INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
												START_MINIGAME_TIMER_FOR_TELEMETRY(0)
											ENDIF
										ENDIF
										IF bJustBrute
											IF NOT HAS_MINIGAME_TIMER_BEEN_INITIALISED(0)
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (BRUTEFORCE) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (BRUTEFORCE) - START MINIGAME TIMER - SLOT 0")
												INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
												START_MINIGAME_TIMER_FOR_TELEMETRY(0)
											ENDIF	
										ENDIF
									
									REINIT_NET_TIMER(tdHackTimer)
									
									IF IS_PED_DRUNK(LocalPlayerPed)
										QUIT_DRUNK_CAMERA_IMMEDIATELY()
									ENDIF

									iHackProgress++
								ENDIF
							ELSE
								IF bLocalPlayerPedOk
									REMOVE_MENU_HELP_KEYS()
									PRINTLN("[RCC MISSION] HAVE_HACKING_ASSETS_LOADED TRUE, MOVING TO HACK STAGE")
									//iWallPaper
									INITIALISE_HACKING_WALLPAPER_AND_ICONS(sHackingData, GET_HACKING_BACKGROUND(iWallPaper))

									SET_BIT(sHackingData.bsHacking,BS_IS_HACKING)
									RUN_HACKING_MINIGAME_WITH_PARAMETERS(sHackingData, istartLives, iMaxLives, iSpeed, iDecay, 8, 0,TRUE, bJustConnect, bJustBrute, TRUE, TRUE, FALSE, bDownAndOut)
									//NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_CLEAR_TASKS  | NSPC_CAN_BE_TARGETTED | NSPC_ALLOW_PLAYER_DAMAGE)
									NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE|NSPC_PREVENT_EVERYBODY_BACKOFF|NSPC_REENABLE_CONTROL_ON_DEATH)
									DISABLE_INTERACTION_MENU() 
									IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
										ADD_MENU_HELP_KEY_INPUT( INPUT_CURSOR_ACCEPT,		"HACK_SEL")	//select
									ELSE
										ADD_MENU_HELP_KEY_INPUT( INPUT_FRONTEND_ACCEPT,		"HACK_SEL")	//select
									ENDIF
									ADD_MENU_HELP_KEY_INPUT( INPUT_FRONTEND_CANCEL,		"HACK_BAC")	//back
									IF NOT bAltHackingGame
										ADD_MENU_HELP_KEY_GROUP( INPUTGROUP_SCRIPT_LSTICK_ALL,	"HACK_MOV")	//move mouse
									ENDIF
									//GlobalplayerBD_FM[NATIVE_TO_INT(LocalPlayer)].g_bIsHacking = TRUE
									SET_BIT(GlobalplayerBD_FM[NATIVE_TO_INT(LocalPlayer)].boolReplacementBS,GlobalPlayerBroadcastDataFM_BS_g_bIsHacking)
										IF bAltHackingGame
											IF NOT HAS_MINIGAME_TIMER_BEEN_INITIALISED(0)
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DATA CRACK) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DATA CRACK) - START MINIGAME TIMER - SLOT 0")
												INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
												START_MINIGAME_TIMER_FOR_TELEMETRY(0)
											ENDIF
										ELSE
											IF bJustBrute
												IF NOT HAS_MINIGAME_TIMER_BEEN_INITIALISED(0)
													PRINTLN("[RCC MISSION][TELEMETRY] HACKING (BRUTEFORCE) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
													PRINTLN("[RCC MISSION][TELEMETRY] HACKING (BRUTEFORCE) - START MINIGAME TIMER - SLOT 0")
													INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
													START_MINIGAME_TIMER_FOR_TELEMETRY(0)
												ENDIF	
											ENDIF
										ENDIF
									
										START_AUDIO_SCENE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE" )
									
									
									
									
									REINIT_NET_TIMER(tdHackTimer)

									iHackProgress++
								ENDIF
							ENDIF
						
						BREAK
						
						CASE 10
							
							IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
								FORCE_HACKING_HELP_BUTTONS(bAltHackingGame)
							ENDIF
							
							IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
								IF NOT IS_ENTITY_PLAYING_ANIM(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_loop")
									IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
										IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.99
											TASK_PLAY_ANIM(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_loop",NORMAL_BLEND_IN,NORMAL_BLEND_OUT,-1, AF_EXTRACT_INITIAL_OFFSET | AF_HIDE_WEAPON | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS  | AF_LOOPING)
											PRINTLN("[AW_MISSION] playing hack loop ")
										ENDIF
									ENDIF
								ENDIF
							ENDIF
							
							//Start loop when necessary
							IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
								IF NOT IS_ENTITY_PLAYING_ANIM(LocalPlayerPed,sLaptopHackDict, "hack_loop")
									IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
										IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.99
											
											sBagAnim = GET_BAG_LOOP_ANIM_NAME()
											
											//vPlayAnimAdvancedPlayback = GET_ENTITY_COORDS(tempObj)
											vPlayAnimAdvancedPlayback = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,<<0,0.07,0>>)
											//0.08	
											MC_playerBD[iPartToUse].iSynchSceneID  = NETWORK_CREATE_SYNCHRONISED_SCENE(vPlayAnimAdvancedPlayback, <<0,0, GET_ENTITY_HEADING(tempObj)>>, DEFAULT, FALSE,TRUE)
											NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID, sLaptopHackDict, "hack_loop", NORMAL_BLEND_IN, NORMAL_BLEND_OUT, SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON | SYNCED_SCENE_ABORT_ON_DEATH , RBF_PLAYER_IMPACT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, "hack_loop_card", NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, "hack_loop_laptop", NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict,sBagAnim , NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID )
											
										ENDIF
									ENDIF
								ENDIF
							ENDIF
							
							
							IF NOT IS_BIT_SET(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
							
								
								
								IF NOT HAS_PLAYER_FAILED_HACKING_MP(sHackingData)
									
									//Distance check
							
									IF GET_DISTANCE_BETWEEN_ENTITIES(tempObj,LocalPlayerPed) > 5
										IF NOT IS_BIT_SET(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
											SET_BIT(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
											PRINTLN("[RCC MISSION]  setting iBeginHackFailBitset- quit, part: ",iPartToUse," for object: ",MC_playerBD[iPartToUse].iObjHacking)
											CLEAR_HELP()
											iSafetyTimer = GET_GAME_TIMER()
											IF IS_AUDIO_SCENE_ACTIVE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE")
												STOP_AUDIO_SCENE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE" )
											ENDIF
											
											iHackProgress++
										ENDIF
									ENDIF

									GET_SCREEN_RESOLUTION(iScreenX, iScreenY)
									DRAW_MENU_HELP_SCALEFORM(iScreenX)
									
									IF WarningPopup = TRUE
										PRINTLN("[AW MISSION] POP UP ACTIVE, BLOCKING CANCEL")
									ENDIF
									
									
									IF iThisHacking = 2
									OR iThisHacking = 8
										IF NOT IS_PAUSE_MENU_ACTIVE()
											IF WarningPopup = FALSE
												IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL,INPUT_FRONTEND_CANCEL)
													IF NOT IS_BIT_SET(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
														SET_BIT(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
														PRINTLN("[RCC MISSION] setting iBeginHackFailBitset- quit, part: ",iPartToUse," for object: ",MC_playerBD[iPartToUse].iObjHacking)
														PRINTLN("[RCC MISSION] PLAYER BACKED OUT OF HACKING")
														CLEAN_UP_NEW_HACKING_GAME_SOUNDS()
														IF IS_AUDIO_SCENE_ACTIVE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE")
															STOP_AUDIO_SCENE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE" )
														ENDIF
														iHackProgress++
													ENDIF
												ENDIF
											ENDIF
										ENDIF
									ENDIF
									
									IF bLocalPlayerPedOk
										SET_PED_RESET_FLAG(LocalPlayerPed, PRF_CannotBeTargetedByAI, FALSE)
									ENDIF
									
									DISABLE_DPADDOWN_THIS_FRAME()
									DISABLE_CELLPHONE_THIS_FRAME_ONLY()
									DISABLE_SELECTOR_THIS_FRAME() 
									DISABLE_SCRIPT_HUD_THIS_FRAME(HUDPART_ALL_OVERHEADS)
									
									//IF sHackingData.b_hack_connect_game_solved
									IF IS_BIT_SET(sHackingData.bsHacking,BS_IS_HACKING)
										IF NOT IS_BIT_SET(iLocalBoolCheck2, LBOOL2_HACKING_TICKER_SENT)
											BROADCAST_FMMC_CUSTOM_TICKER_TO_ALL_PLAYERS(TICKER_EVENT_PART_HACK_OBJ)
											PRINTLN("[RCC MISSION] printing part hack ticker")
											SET_BIT(ilocalboolcheck2, LBOOL2_HACKING_TICKER_SENT)
										ENDIF
									ENDIF
									
									IF iThisHacking = 5
									OR iThisHacking = 6
										IF iHackLimitTimer = 0
											IF IS_LOCAL_PLAYER_OBJECTIVE_TIMER_RUNNING()
							      				iHackLimitTimer = GET_CURRENT_OBJECTIVE_TIMER_TIME_REMAINING(GET_LOCAL_PLAYER_TEAM())
												PRINTLN("[RCC MISSION] STORE HACKING TIME ")
											ENDIF
										ENDIF
									ELSE
										iHackLimitTimer = 0
									ENDIF
									IF iHackLimitTimer = 0
										iLocalHackLimitTimer = 60000
									ELSE
										iLocalHackLimitTimer = iHackLimitTimer
									ENDIF
									
									//process hack connect
									RUN_HACKING_MINIGAME_WITH_PARAMETERS(sHackingData, istartLives, iMaxLives, iSpeed, iDecay, 8, 0, TRUE, bJustConnect, bJustBrute, TRUE, TRUE, FALSE, bDownAndOut,iLocalHackLimitTimer)
									
										IF bJustBrute
											IF IS_BIT_SET(sHackingData.bsHacking,BS_BRUTE_FORCE_INCREASE_FAIL_TELEMETRY)
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (BRUTEFORCE) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
												INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
												CLEAR_BIT(sHackingData.bsHacking,BS_BRUTE_FORCE_INCREASE_FAIL_TELEMETRY)
											ENDIF
										ENDIF
										IF bAltHackingGame
											IF sThisDCHacking.iIncrementFailCount = 1
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DATA CRACK) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
												INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
												sThisDCHacking.iIncrementFailCount = -1
											ENDIF
										ENDIF
									
									IF bAltHackingGame
										IF HAS_PLAYER_BEAT_NEW_HACKING(sHackingData)
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DATA CRACK) - STORE_MINIGAME_TIMER_FOR_TELEMETRY - SLOT 0")
												PRINTLN("[RCC MISSION][TELEMETRY] HACKING (DATA CRACK) - STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
												STORE_MINIGAME_TIMER_FOR_TELEMETRY(0)
												STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
											IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("H1_HNG")
												CLEAR_HELP()
											ENDIF
											iSafetyTimer = GET_GAME_TIMER()
											iHackProgress++
										ENDIF
									ELSE
										IF bJustConnect
											IF HAS_PLAYER_BEAT_HACK_CONNECT(sHackingData)
												CLEAR_HELP()
												iSafetyTimer = GET_GAME_TIMER()
												iHackProgress++
											ENDIF
										ELIF bJustBrute
											IF HAS_PLAYER_BEAT_BRUTEFORCE(sHackingData)
												CLEAR_HELP()
													PRINTLN("[RCC MISSION][TELEMETRY] HACKING (BRUTEFORCE) - STORE_MINIGAME_TIMER_FOR_TELEMETRY - SLOT 0")
													PRINTLN("[RCC MISSION][TELEMETRY] HACKING (BRUTEFORCE) - STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
													STORE_MINIGAME_TIMER_FOR_TELEMETRY(0)
													STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
												
												iSafetyTimer = GET_GAME_TIMER()
												iHackProgress++
											ENDIF
										ELSE
											IF HAS_DOWNLOAD_WINDOW_BEEN_OPENED(sHackingData)
												CLEAR_HELP()
												iSafetyTimer = GET_GAME_TIMER()
												iHackProgress++
											ENDIF
										ENDIF
									ENDIF
								ELSE
									IF NOT IS_BIT_SET(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
										SET_BIT(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
										PRINTLN("[RCC MISSION]  setting iBeginHackFailBitset- quit, part: ",iPartToUse," for object: ",MC_playerBD[iPartToUse].iObjHacking)
										CLEAR_HELP()
										iSafetyTimer = GET_GAME_TIMER()
										IF IS_AUDIO_SCENE_ACTIVE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE")
											STOP_AUDIO_SCENE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE" )
										ENDIF
										iHackProgress++
									ENDIF
								ENDIF
							ENDIF
							
						BREAK
						
						CASE 11
							
							IF IS_AUDIO_SCENE_ACTIVE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE")
								STOP_AUDIO_SCENE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE" )
							ENDIF
							
							IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
									IF HAS_ANIM_DICT_LOADED(sLaptopHackDict)
										//vPlayAnimAdvancedPlayback = GET_ENTITY_COORDS(tempObj)
										IF IS_ENTITY_IN_ANGLED_AREA(LocalPlayerPed, <<252.731796,227.221893,100.683220>>, <<253.558563,229.504852,102.683220>>, 1.500000)
										AND NOT IS_BIT_SET(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
											vPlayAnimAdvancedPlayback = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,<<0,0.07,0>>)
											
											sBagAnim = GET_BAG_EXIT_ANIM_NAME()
											
											MC_playerBD[iPartToUse].iSynchSceneID  = NETWORK_CREATE_SYNCHRONISED_SCENE(vPlayAnimAdvancedPlayback, <<0,0, GET_ENTITY_HEADING(tempObj)>>, DEFAULT, FALSE)
											NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID, sLaptopHackDict, "hack_exit", NORMAL_BLEND_IN, WALK_BLEND_OUT, SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON | SYNCED_SCENE_ABORT_ON_DEATH , RBF_PLAYER_IMPACT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, "hack_exit_card", NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, "hack_exit_laptop", NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, sBagAnim , NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID )
											
											SET_GAMEPLAY_CAM_RELATIVE_PITCH()
											SET_GAMEPLAY_CAM_RELATIVE_HEADING()
											NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE|NSPC_PREVENT_EVERYBODY_BACKOFF|NSPC_LEAVE_CAMERA_CONTROL_ON|NSPC_ALLOW_PAD_SHAKE|NSPC_REENABLE_CONTROL_ON_DEATH)
											
											
											iSafetyTimer = GET_GAME_TIMER()
											iHackProgress++
										ELSE
											IF IS_BIT_SET(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
												PRINTLN("[RCC MISSION] - MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking")
											ENDIF
											
											vPlayAnimAdvancedPlayback = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,<<0,0.07,0>>)
											
											sBagAnim = GET_BAG_EXIT_ANIM_NAME()
													
											MC_playerBD[iPartToUse].iSynchSceneID  = NETWORK_CREATE_SYNCHRONISED_SCENE(vPlayAnimAdvancedPlayback, <<0,0, GET_ENTITY_HEADING(tempObj)>>, DEFAULT, TRUE)
											NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID, sLaptopHackDict, "hack_exit", NORMAL_BLEND_IN, WALK_BLEND_OUT, SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON | SYNCED_SCENE_ABORT_ON_DEATH , RBF_PLAYER_IMPACT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, "hack_exit_card", NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, "hack_exit_laptop", NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3), MC_playerBD[iPartToUse].iSynchSceneID,
																		  			sLaptopHackDict, sBagAnim, NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
											NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID )
											
											SET_GAMEPLAY_CAM_RELATIVE_PITCH()
											SET_GAMEPLAY_CAM_RELATIVE_HEADING()
											NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE|NSPC_PREVENT_EVERYBODY_BACKOFF|NSPC_LEAVE_CAMERA_CONTROL_ON|NSPC_ALLOW_PAD_SHAKE|NSPC_REENABLE_CONTROL_ON_DEATH)
											
											iSafetyTimer = GET_GAME_TIMER()
											iHackProgress++
										ENDIF
									ENDIF
							ELSE
								IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
									//1959134
									TASK_PLAY_ANIM(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_outro",NORMAL_BLEND_IN,NORMAL_BLEND_OUT,-1, AF_EXTRACT_INITIAL_OFFSET | AF_HIDE_WEAPON |  AF_USE_KINEMATIC_PHYSICS | AF_NOT_INTERRUPTABLE | AF_ABORT_ON_WEAPON_DAMAGE)
									iTimeOutTimer = GET_GAME_TIMER()
									PLAY_SOUND_FROM_ENTITY(-1,"Hack_Success" ,LocalPlayerPed,"DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS",TRUE,20)
									iHackProgress++
									PRINTLN("[AW_MISSION] Playing hack audio ")
									PRINTLN("[AW_MISSION] iHackProgress = 12 ")
								ELSE
									IF IS_OBJECT_A_LAPTOP(tempObj)
										IF bLocalPlayerPedOk
											MC_playerBD[iPartToUse].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(vHackLaptopScenePlayback, <<0,0,0>>, EULER_YXZ, FALSE)	
											NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID, "missheist_jewel@hacking", "hack_outro", NORMAL_BLEND_IN, NORMAL_BLEND_OUT, SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_HIDE_WEAPON| SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_ABORT_ON_DEATH | SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON, RBF_PLAYER_IMPACT)
											NETWORK_ATTACH_SYNCHRONISED_SCENE_TO_ENTITY(MC_playerBD[iPartToUse].iSynchSceneID,tempObj,-1)
											NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
											PRINTLN("[AW_MISSION] iHackProgress = 12")
											PRINTLN("[AW_MISSION] Playing exit animation")
											iTimeOutTimer = GET_GAME_TIMER()
											iHackProgress++
										ENDIF
									ELSE
										IF bLocalPlayerPedOk
											TASK_PLAY_ANIM(LocalPlayerPed,sKeyPadAnim, "exit",NORMAL_BLEND_IN,NORMAL_BLEND_OUT,-1,AF_HIDE_WEAPON | AF_NOT_INTERRUPTABLE | AF_HOLD_LAST_FRAME)
											PRINTLN("[AW_MISSION] iHackProgress = 12")
											iTimeOutTimer = GET_GAME_TIMER()
											iHackProgress++
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						BREAK
						
						CASE 12
							IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
								
								IF IS_AUDIO_SCENE_ACTIVE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE")
									STOP_AUDIO_SCENE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE" )
								ENDIF
								
								IF HAS_ANIM_DICT_LOADED(sLaptopHackDict)
									IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed,sLaptopHackDict, "hack_exit")
									OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,6000)
										IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)
											//hide objects as they get put in the bag.
											IF IS_ENTITY_IN_ANGLED_AREA(LocalPlayerPed, <<252.731796,227.221893,100.683220>>, <<253.558563,229.504852,102.683220>>, 1.500000)
											AND NOT IS_BIT_SET(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
												IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
												OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,8000)
													IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.6
													OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,8000)
														g_FMMC_STRUCT.bRememberToCleanUpHacking = TRUE
														PRINTLN("[AW_MISSION] Timer expired iHackProgress = 13")
														iHackProgress = 13
													ENDIF
												ENDIF
											ELSE
												IF IS_BIT_SET(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
													PRINTLN("[AW_MISSION] case 12 - MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking")
												ENDIF
												IF IS_SYNCHRONIZED_SCENE_RUNNING(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID))
												OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,8000)
													IF GET_SYNCHRONIZED_SCENE_PHASE(NETWORK_GET_LOCAL_SCENE_FROM_NETWORK_ID(MC_playerBD[iPartToUse].iSynchSceneID)) > 0.915
													OR CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,8000)
															
															DELETE_HACKING_KEYCARD_OBJECT()
															DELETE_LAPTOP_OBJECT()
															APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
															RELEASE_PRELOADED_MP_HEIST_OUTFIT(LocalPlayerPed)
															REFRESH_LOCAL_PLAYER_PROOFS()
															
															PRINTLN("[AW_MISSION] Timer expired iHackProgress = 99")
															CLEAR_PED_TASKS(LocalPlayerPed)
															iHackProgress = 99
													ENDIF
												ENDIF
											ENDIF
										ENDIF
									ENDIF
								ENDIF
							ELSE
							
							
								IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
									IF MANAGE_HACKING_TIMER(iTimeOutTimer,8000)
										CLEAR_PED_TASKS(LocalPlayerPed)
										PRINTLN("[AW_MISSION] Timer expired iHackProgress = 13")
										SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), FALSE)
										DELETE_FAKE_PHONE_OBJECT()
										CLEAN_UP_MINIGAME_OBJECTS()
										REFRESH_LOCAL_PLAYER_PROOFS()
										SET_PED_USING_ACTION_MODE(LocalPlayerPed,TRUE)
										iTimeOutTimer = GET_GAME_TIMER()
										iHackProgress++
									ENDIF
									IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_outro")
										IF IS_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2))
											IF GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_outro") > 0.599
												PRINTLN("[AW_MISSION] Hiding phone")
												SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), FALSE)
											ENDIF
										ENDIF
										IF GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed,"anim@heists@humane_labs@emp@hack_door", "hack_outro") > 0.65 //0.99
											//CLEAR_PED_TASKS(LocalPlayerPed)
											PRINTLN("[AW_MISSION] Breaking out of anim early")
											PRINTLN("[AW_MISSION] iHackProgress = 13")
											SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), FALSE)
											DELETE_FAKE_PHONE_OBJECT()
											CLEAN_UP_MINIGAME_OBJECTS()
											REFRESH_LOCAL_PLAYER_PROOFS()
											SET_PED_USING_ACTION_MODE(LocalPlayerPed,TRUE)
											iTimeOutTimer = GET_GAME_TIMER()
											NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
											iHackProgress++
										ENDIF
									ENDIF
								ELSE
									IF IS_OBJECT_A_LAPTOP(tempObj)
										IF IS_PAST_SYNC_SCENE_PHASE(MC_playerBD[iPartToUse].iSynchSceneID,0.95)
										OR NOT IS_SYNC_SCENE_ACTIVE(MC_playerBD[iPartToUse].iSynchSceneID)
											IF NOT IS_SYNC_SCENE_ACTIVE(MC_playerBD[iPartToUse].iSynchSceneID)
												PRINTLN("[AW_MISSION] SS not active")
											ENDIF
											CLEAR_PED_TASKS(LocalPlayerPed)
											PRINTLN("[AW_MISSION] Coming out of exit anim")
											PRINTLN("[AW_MISSION] iHackProgress = 13")	
											REFRESH_LOCAL_PLAYER_PROOFS()
											iHackProgress++
										ENDIF

										IF MANAGE_HACKING_TIMER(iTimeOutTimer,7000)
											CLEAR_PED_TASKS(LocalPlayerPed)
											PRINTLN("[AW_MISSION] Coming out of exit anim - time expired?")
											PRINTLN("[AW_MISSION] Coming out of exit anim")
											PRINTLN("[AW_MISSION] iHackProgress = 13")
											REFRESH_LOCAL_PLAYER_PROOFS()
											iHackProgress++
										ENDIF
									ELSE
										IF MANAGE_HACKING_TIMER(iTimeOutTimer,4000)
											PRINTLN("[AW_MISSION] TImer expired iHackProgress = 12")
											CLEAR_PED_TASKS(LocalPlayerPed)
											iHackProgress++
										ELSE
											IF IS_ENTITY_PLAYING_ANIM(LocalPlayerPed,sKeyPadAnim, "exit")
												IF GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed,sKeyPadAnim, "exit") > 0.99
													CLEAR_PED_TASKS(LocalPlayerPed)
													PRINTLN("[AW_MISSION] iHackProgress = 13")
													REFRESH_LOCAL_PLAYER_PROOFS()
													iHackProgress++
												ENDIF
											ENDIF
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						BREAK
						
						CASE 99
							IF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
								IF CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iSafetyTimer,1000)
									PRINTLN("[AW_MISSION] iHackProgress = 13")
									iHackProgress++
								ENDIF
							ELSE
								IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)
									PRINTLN("[AW_MISSION] iHackProgress = 13")
									DELETE_HACK_BAG_OBJECT()
									iHackProgress = 13
								ENDIF
							ENDIF
						BREAK
						
						CASE 13
						
							IF IS_BIT_SET(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
								IF NOT IS_BIT_SET(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
									SET_HACK_FAIL_BIT_SET(10)
									PRINTLN("[RCC MISSION]  setting hack fail bitset - quit, part: ",iPartToUse," for object: ",MC_playerBD[iPartToUse].iObjHacking)
								ENDIF
							ELSE
								
								CLEAR_BIT(GlobalplayerBD_FM[NATIVE_TO_INT(LocalPlayer)].boolReplacementBS,GlobalPlayerBroadcastDataFM_BS_g_bIsHacking)//GlobalplayerBD_FM[NATIVE_TO_INT(LocalPlayer)].g_bIsHacking = FALSE
								
								IF SHOULD_USE_HACK_USING_LAPTOP_ANIMS(tempObj)
									SET_PED_USING_ACTION_MODE(LocalPlayerPed,TRUE)
									REMOVE_ANIM_DICT("anim@heists@ornate_bank@hack")
									REMOVE_ANIM_DICT("anim@heists@ornate_bank@hack_heels")
									
								ELIF SHOULD_USE_SWIPE_KEYCARD_ANIMS(tempObj)
									REMOVE_ANIM_DICT("anim@heists@humane_labs@emp@hack_door")
									
								ELSE
									IF IS_OBJECT_A_LAPTOP(tempObj)
										REMOVE_ANIM_DICT("missheist_jewel@hacking")
									ELSE
										REMOVE_ANIM_DICT(sKeyPadAnim)
									ENDIF
								ENDIF
								
								IF bLocalPlayerPedOk
									SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed,TRUE,FALSE)
									NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
								ENDIF
								
								MC_playerBD[iPartToUse].iHackTime = MC_playerBD[iPartToUse].iHackTime + GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(tdHackTimer)
								MC_playerBD[iPartToUse].iNumHacks++
								PRINTLN("[RCC MISSION][TELEMETRY] inumHacks HEIST TELEMETRY HACKING MINIGAME  (COMPUTER) -", MC_playerBD[iPartToUse].iNumHacks)
								
								RESET_NET_TIMER(tdHackTimer)
								ENABLE_INTERACTION_MENU()
								CLEANUP_MENU_ASSETS()
								
								PRINTLN("[RCC MISSION] Player passed hacking minigame.")

								FORCE_QUIT_PASS_HACKING_MINIGAME(sHackingData)
								
								CLEAR_BIT(MC_playerBD[iPartToUse].iRequestHackAnimBitset,MC_playerBD[iPartToUse].iObjHacking)
								CLEAR_BIT(MC_playerBD[iPartToUse].iBeginHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
								SET_CURRENT_OBJECT_AS_HACKED()
								CLEAR_OBJECT_HACKING()
								
								REFRESH_LOCAL_PLAYER_PROOFS()
								PRINTLN("[RCC MISSION] SET_SCRIPT_GFX_DRAW_ORDER(GFX_ORDER_AFTER_HUD)")
								SET_SCRIPT_GFX_DRAW_ORDER(GFX_ORDER_AFTER_HUD)
								TASK_CLEAR_LOOK_AT(LocalPlayerPed)
								CLEAR_BIT (BitSet_CellphoneTU, g_BSTU_REMOVE_SNAPMATIC_GRID)
								g_FMMC_STRUCT.bDisablePhoneInstructions = FALSE
								
								STOP_AUDIO_SCENE("DLC_HEIST_PACIFIC_BANK_HACK_PASSWORD_SCENE" )
								iHackLimitTimer = 0
								iHackProgress = 0
							ENDIF
						BREAK
					ENDSWITCH
				ENDIF
			ENDIF
		ENDIF
	ENDIF

ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Safe Cracking ---------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions relating to the Safe Cracking minigame.  ---------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROC SETUP_SAFE_DATA(OBJECT_INDEX tempObj)

	SafeCrackData.vSafeCoord 				= (GET_ENTITY_COORDS(tempObj)-<<0, 0, 0.04>>) 
	SafeCrackData.fSafeHeading				= GET_ENTITY_HEADING(tempObj)  
	SafeCrackData.vSafeCoord 				= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(SafeCrackData.vSafeCoord, SafeCrackData.fSafeHeading, <<0.40, -0.46, -0.47>>)
	
	//serverBD.SafeData.vSafeDoor				= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(SafeCrackData.vSafeCoord, SafeCrackData.fSafeHeading, <<0, 0, 0.1>>)
	//serverBD.SafeData.fSafeDoorHeading		= SafeCrackData.fSafeHeading
	
	SafeCrackData.vPlayerSafeCrackCoord 	= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(SafeCrackData.vSafeCoord, SafeCrackData.fSafeHeading, <<-0.55, -0.55, 0>>)
	SafeCrackData.fPlayerSafeCrackHeading 	= SafeCrackData.fSafeHeading	
	PRINTLN("[RCC MISSION]   ---->  MISSION CONTROLLER - SafeCrackData.vPlayerSafeCrackCoord ",SafeCrackData.vPlayerSafeCrackCoord)
	
	SafeCrackData.vFloatingHelpMin			= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(SafeCrackData.vSafeCoord, SafeCrackData.fSafeHeading, <<-5, -5, -1.0>>)	
	SafeCrackData.vFloatingHelpMax			= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(SafeCrackData.vSafeCoord, SafeCrackData.fSafeHeading, <<5, 5, 2.0>>)
	SafeCrackData.fFloatingHelpWidth		= 8.5
	PRINTLN("[RCC MISSION]   ---->  MISSION CONTROLLER  - SafeCrackData.vFloatingHelpMin ",SafeCrackData.vFloatingHelpMin) 
	PRINTLN("[RCC MISSION]   ---->  MISSION CONTROLLER  - SafeCrackData.vFloatingHelpMax ",SafeCrackData.vFloatingHelpMax) 
	
	SafeCrackData.vCameraPos				= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(SafeCrackData.vSafeCoord, SafeCrackData.fSafeHeading, <<1.4, -1.2, 0.75+0.5>>)
	SafeCrackData.fCameraFOV				= 60.0
	
	SafeCrackData.vSafeDoorProp				= GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(SafeCrackData.vSafeCoord, SafeCrackData.fSafeHeading, <<0.32, -0.34, -0.68>>)
	
ENDPROC

PROC EXIT_AND_RESET_SAFE_CRACKING_MINI_GAME()
	CPRINTLN(DEBUG_MISSION, "EXIT_AND_RESET_SAFE_CRACKING_MINI_GAME")
	
	CLEAR_OBJECT_HACKING()
	RESET_SAFE_CRACK(SafeCrackData, TRUE)
	CLEAR_SAFE_CRACK_SEQUENCES(SafeCrackData)
	CLEAR_BIT(iLocalBoolCheck2,LBOOL2_START_SAFE_CRACK)
ENDPROC

PROC PROCESS_SAFE_CRACKING_MINI_GAME(OBJECT_INDEX tempObj,INT iobj)
	
	IF MC_playerBD[iPartToUse].iObjHacked = -1
		IF MC_serverBD.iObjHackPart[iobj] = -1
			IF MC_playerBD[iPartToUse].iObjHacking = -1
				IF NOT IS_BIT_SET(iLocalBoolCheck2,LBOOL2_START_SAFE_CRACK)
					CPRINTLN(DEBUG_MISSION, "Calling LBOOL2_START_SAFE_CRACK ot set... ")
					
					IF GET_DISTANCE_BETWEEN_ENTITIES(LocalPlayerPed,tempObj) < 3.0
						IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
							IF NOT IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("SC_START")
								CLEAR_BIT(SafeCrackData.iBitSet, SC_START_HELP_DISPLAYED)
							ENDIF
							VECTOR vAACoordOb 
							VECTOR vAACoordPro
							vAACoordOb = GET_ENTITY_COORDS(tempObj)
							vAACoordOb.z = vAACoordOb.z + fThisTweakValue1
							
							vAACoordPro = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,vHackAAOffset)
							vAACoordPro.z = vAACoordPro.z - fThisTweakValue2
							
							//DRAW_DEBUG_ANGLED_AREA(vAACoordOb, vAACoordPro,1.000000,255,0,0,100)

							IF IS_ENTITY_IN_ANGLED_AREA( LocalPlayerPed, vAACoordOb, vAACoordPro, 1.200000)
								IF CREATE_SAFE_CRACK_SEQUENCES(SafeCrackData, tempObj)
									SETUP_SAFE_DATA(tempObj)
									PRINTLN("SETUP_SAFE_DATA called")
									SET_BIT(iLocalBoolCheck2,LBOOL2_START_SAFE_CRACK)
								ENDIF
							ELSE
								CLEAR_BIT(SafeCrackData.iBitSet, SC_START_HELP_DISPLAYED)
							ENDIF
						ENDIF
					ELSE
						CLEAR_BIT(SafeCrackData.iBitSet, SC_START_HELP_DISPLAYED)
					ENDIF
				ELSE
					CPRINTLN(DEBUG_MISSION, "Calling PROCESS_PLAYER_SAFE_CRACKING - (1)")
					PROCESS_PLAYER_SAFE_CRACKING(SafeCrackData, tempObj, MC_playerBD[iPartToUse].iSafeSyncSceneID[iobj])
					IF IS_PLAYER_SAFE_CRACKING(SafeCrackData)
						PRINTLN("IS_PLAYER_SAFE_CRACKING TRUE")
						SET_OBJECT_HACKING(iObj)
					ENDIF
				ENDIF
			ELSE
				CPRINTLN(DEBUG_MISSION, "Calling PROCESS_PLAYER_SAFE_CRACKING - (2)")
				PROCESS_PLAYER_SAFE_CRACKING(SafeCrackData, tempObj, MC_playerBD[iPartToUse].iSafeSyncSceneID[iobj])
				IF IS_BIT_SET(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
					RESET_SAFE_CRACK(SafeCrackData, TRUE)
					CPRINTLN(DEBUG_MISSION, "PROCESS_SAFE_CRACKING_MINI_GAME - RESET_SAFE_CRACK(SafeCrackData, TRUE) MC_serverBD.iObjHackPart[iobj] = -1")
					CLEAR_SAFE_CRACK_SEQUENCES(SafeCrackData)
					CLEAR_BIT(iLocalBoolCheck2,LBOOL2_START_SAFE_CRACK)
					CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
					CLEAR_OBJECT_HACKING()
				ENDIF
			ENDIF
		ELSE
			IF MC_playerBD[iPartToUse].iObjHacking != -1
				IF MC_serverBD.iObjHackPart[iobj] = iPartToUse	
					IF NOT IS_BIT_SET(MC_playerBD[iPartToUse].iHackFailBitset, MC_playerBD[iPartToUse].iObjHacking)
						IF g_bMissionEnding
							SET_HACK_FAIL_BIT_SET(9)
							PRINTLN("[RCC MISSION]  setting safe fail bitset - mission finished: ",iPartToUse," for object: ",MC_playerBD[iPartToUse].iObjHacking)
						ENDIF
						IF NOT bPlayerToUseOK
							SET_HACK_FAIL_BIT_SET(8)
							PRINTLN("[RCC MISSION]  setting safe fail bitset - dead, part: ",iPartToUse," for object: ",MC_playerBD[iPartToUse].iObjHacking)
						ELSE
							IF GET_DISTANCE_BETWEEN_ENTITIES(LocalPlayerPed,tempObj) >= 3.0
								SET_HACK_FAIL_BIT_SET(7)
								PRINTLN("[RCC MISSION]  setting safe fail bitset - too far, part: ",iPartToUse," for object: ",MC_playerBD[iPartToUse].iObjHacking)
							ENDIF
						ENDIF
						CPRINTLN(DEBUG_MISSION, "Calling PROCESS_PLAYER_SAFE_CRACKING - (3)")
						PROCESS_PLAYER_SAFE_CRACKING(SafeCrackData, tempObj, MC_playerBD[iPartToUse].iSafeSyncSceneID[iobj])
						IF HAS_PLAYER_CRACKED_SAFE(SafeCrackData)
							SET_CURRENT_OBJECT_AS_HACKED()
							EXIT_AND_RESET_SAFE_CRACKING_MINI_GAME()
						ENDIF
					ENDIF
				ELSE
					// We aren't actually the one who's hacking this, it's somebody else. We need to bail
					SET_HACK_FAIL_BIT_SET(7)
					CLEAR_OBJECT_HACKING()
				ENDIF
			ENDIF
		ENDIF
	ENDIF

ENDPROC

PROC CLIENT_MANAGE_SAFE_CRACK_ANIM(INT iobj,OBJECT_INDEX tempObj)

	IF iSpectatorTarget = -1
		IF MC_playerBD[iPartToUse].iSafeSyncSceneID[iobj] = -1
			IF MC_serverBD.iObjHackPart[iobj] != -1
				IF MC_playerBD[MC_serverBD.iObjHackPart[iobj]].iSafeSyncSceneID[iobj] != -1 
					MC_playerBD[iPartToUse].iSafeSyncSceneID[iobj] = MC_playerBD[MC_serverBD.iObjHackPart[iobj]].iSafeSyncSceneID[iobj]
					PRINTLN("[RCC MISSION] CLIENT_MANAGE_SAFE_CRACK_ANIM - iSafeSyncSceneID[", iobj, "] = ", MC_playerBD[iPartToUse].iSafeSyncSceneID[iobj])
				ENDIF
			ENDIF
		ELSE
			MAINTAIN_PASSED_SAFE_CRACK_ANIM(tempObj, MC_playerBD[iPartToUse].iSafeSyncSceneID[iobj])
			
		ENDIF
	ENDIF

ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Open Case -------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions relating to the open case minigame.  -------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROC PROCESS_OPEN_CASE(OBJECT_INDEX tempObj, INT iobj)
	
	IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].mn != HEI_P_ATTACHE_CASE_SHUT_S
		ASSERTLN("[RCC MISSION] PROCESS_OPEN_CASE - Trying to run card clone minigame on an object which isn't the attache case")
		#IF IS_DEBUG_BUILD
		ADD_MISSION_STATE_RUNTIME_ERROR(ENTITY_RUNTIME_ERROR_UNIQUE_ID_CARD_MINIGAME_BEING_USED_WITH_INVALID_MODEL, ENTITY_RUNTIME_ERROR_TYPE_CRITICAL_OBJ, "Trying to run card clone minigame on an object which isn't the attache case!", iobj)
		#ENDIF
	ENDIF
	
	IF MC_playerBD[iPartToUse].iObjHacked = -1
		
		//load animation / model of things
		IF MC_playerBD[iPartToUse].iObjNear = -1
			IF VDIST2(GET_PLAYER_COORDS(LocalPlayer),GET_ENTITY_COORDS(tempObj)) <= 25.0
				REQUEST_ANIM_DICT("anim@heists@ornate_bank@clone_card")
				REQUEST_MODEL(HEI_PROP_HEI_ID_BIO)
				REQUEST_SCRIPT_AUDIO_BANK("DLC_MPHEIST/HEIST_CARD_SCANNER",TRUE)
				REQUEST_MODEL(PROP_PHONE_ING)
			ENDIF
			IF VDIST2(GET_PLAYER_COORDS(LocalPlayer),GET_ENTITY_COORDS(tempObj)) <= 4.0
				IF HAS_ANIM_DICT_LOADED("anim@heists@ornate_bank@clone_card")
				AND HAS_MODEL_LOADED(HEI_PROP_HEI_ID_BIO)
				AND HAS_MODEL_LOADED(PROP_PHONE_ING)
					IF REQUEST_SCRIPT_AUDIO_BANK("DLC_MPHEIST/HEIST_CARD_SCANNER",TRUE)
						SET_OBJ_NEAR(iObj)
						
					ELIF iAudioBankFails >= 20
						PRINTLN("[RCC MISSION] PROCESS_OPEN_CASE - Audio bank DLC_MPHEIST/HEIST_CARD_SCANNER hasn't loaded after ", iAudioBankFails," attempts - giving up and moving on...")
						SET_OBJ_NEAR(iObj)
					ELSE
						iAudioBankFails++
						PRINTLN("[RCC MISSION] PROCESS_OPEN_CASE - Audio bank DLC_MPHEIST/HEIST_CARD_SCANNER hasn't loaded after ", iAudioBankFails," attempts!")
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	
		IF MC_serverBD.iObjHackPart[iobj] = -1
			IF MC_playerBD[iPartToUse].iObjHacking = -1
				IF bPlayerToUseOK
					IF MC_playerBD[iPartToUse].iObjNear = iObj
						IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
							IF NOT IS_PHONE_ONSCREEN()
								DISPLAY_MINIGAME_PROMPT("HUSECASE", iObj, TRUE)
								IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL,INPUT_CONTEXT)
									SET_OBJECT_HACKING(iObj)
									CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,iobj)
									CLEAR_HELP()				
									PRINTLN("[RCC MISSION] PROCESS_OPEN_CASE - Local player has started opening case: ",iobj, ", ipart: ",iPartToUse)
									iHackProgress = 0
								ENDIF
							ELSE
								IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("HUSECASE")
									CLEAR_HELP()
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			ELSE
				IF IS_BIT_SET(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
					CLEAR_BIT(MC_playerBD[iPartToUse].iHackFailBitset,MC_playerBD[iPartToUse].iObjHacking)
					CLEAR_OBJECT_HACKING()
					CLEAR_PED_TASKS(LocalPlayerPed)
					NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
					ENABLE_INTERACTION_MENU()
					PRINTLN("[RCC MISSION] PROCESS_OPEN_CASE - Local player has failed to open case: ",iobj, ", part: ",iPartToUse)
					iHackProgress = 0
				ENDIF
			ENDIF
		ELSE
			//object is in use by someone, is it me?
			IF MC_playerBD[iPartToUse].iObjHacking != -1
				IF MC_serverBD.iObjHackPart[iobj] = iPartToUse
					//use the object!
					SWITCH iHackProgress
						CASE 0
							CLEANUP_MENU_ASSETS() //?
							DISABLE_INTERACTION_MENU()
							NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_ALLOW_PLAYER_DAMAGE|NSPC_PREVENT_EVERYBODY_BACKOFF|NSPC_LEAVE_CAMERA_CONTROL_ON|NSPC_ALLOW_PAD_SHAKE|NSPC_REENABLE_CONTROL_ON_DEATH)
							
							vGoToPoint = GET_ENTITY_COORDS(tempObj)
							vGoToPoint = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,vHackOffset)
							
							FLOAT fGroundZTemp
							GET_GROUND_Z_FOR_3D_COORD(vGoToPoint,fGroundZTemp)
							vGoToPoint.z = fGroundZTemp 
							
							IF bLocalPlayerPedOk
								CLEAR_PED_TASKS(LocalPlayerPed)
								
								OPEN_SEQUENCE_TASK(temp_sequence)
									IF VDIST2(GET_PLAYER_COORDS(LocalPlayer),GET_ENTITY_COORDS(tempObj)) > 0.25 //0.5^2
										TASK_FOLLOW_NAV_MESH_TO_COORD(NULL, vGoToPoint, PEDMOVE_WALK)
									ENDIF
									TASK_SWAP_WEAPON(NULL,FALSE)
									TASK_TURN_PED_TO_FACE_COORD(NULL,GET_ENTITY_COORDS(tempObj))
									//TASK_PLAY_ANIM(NULL,"anim@heists@ornate_bank@clone_card","clone_action")
								CLOSE_SEQUENCE_TASK(temp_sequence)
								
								TASK_PERFORM_SEQUENCE(LocalPlayerPed,temp_sequence)	
								CLEAR_SEQUENCE_TASK(temp_sequence)
								
							ENDIF
							
							PRINTLN("[RCC MISSION] PROCESS_OPEN_CASE - iHackProgress 0 >> 1, player start walking up to case")
							iHackProgress++
						BREAK
						
						CASE 1
							IF NOT IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_PERFORM_SEQUENCE)
								
								IF CAN_REGISTER_MISSION_OBJECTS(2)
									
									MC_RESERVE_NETWORK_MISSION_OBJECTS(2)
									
									MC_playerBD[iPartToUse].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(tempObj), GET_ENTITY_ROTATION(tempObj), EULER_YXZ)
								
									NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iPartToUse].iSynchSceneID, "anim@heists@ornate_bank@clone_card","clone_action", SLOW_BLEND_IN, SLOW_BLEND_OUT, SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_ABORT_ON_WEAPON_DAMAGE, RBF_PLAYER_IMPACT)
									//NETWORK_ATTACH_SYNCHRONISED_SCENE_TO_ENTITY(MC_playerBD[iPartToUse].iSynchSceneID,tempObj,-1)
									
									FMMC_CREATE_NET_OBJ(MC_playerBD[iPartToUse].netMiniGameObj,HEI_PROP_HEI_ID_BIO,GET_ENTITY_COORDS(tempObj),bIsLocalPlayerHost, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE) //Force Create
									
									//Set card as invisible as it spawns in front of the case for a second there
									SET_ENTITY_VISIBLE(NET_TO_ENT(MC_playerBD[iPartToUse].netMiniGameObj),FALSE)
									
									FMMC_CREATE_NET_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3,PROP_PHONE_ING,GET_PLAYER_COORDS(LocalPlayer),bIsLocalPlayerHost, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE) //Force Create
									
									//Stick card in anim
									NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_ENT(MC_playerBD[iPartToUse].netMiniGameObj),MC_playerBD[iPartToUse].iSynchSceneID, "anim@heists@ornate_bank@clone_card","card_clone_action", SLOW_BLEND_IN, SLOW_BLEND_OUT)
									
									NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(tempObj,MC_playerBD[iPartToUse].iSynchSceneID, "anim@heists@ornate_bank@clone_card","case_clone_action", SLOW_BLEND_IN, SLOW_BLEND_OUT)
									
									//Attach phone to hand:
									ATTACH_ENTITY_TO_ENTITY(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3),LocalPlayerPed,GET_PED_BONE_INDEX(LocalPlayerPed,BONETAG_PH_L_HAND),<<0,0,0>>,<<0,0,0>>)
									SET_ENTITY_INVINCIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3), TRUE)
									SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3),FALSE)
									
									NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iPartToUse].iSynchSceneID)
									
									//To prevent camera jump:
									ciWarpCam = CREATE_CAM("DEFAULT_SCRIPTED_CAMERA", FALSE) 
									SET_CAM_ACTIVE(ciWarpCam, TRUE)
									SET_CAM_PARAMS(ciWarpCam, GET_FINAL_RENDERED_CAM_COORD(), GET_FINAL_RENDERED_CAM_ROT(), GET_FINAL_RENDERED_CAM_FOV())
									RENDER_SCRIPT_CAMS(TRUE, FALSE)
									
									PRINTLN("[RCC MISSION] PROCESS_OPEN_CASE - iHackProgress 1 >> 2, beginning synch scene")
									iHackProgress++
								ENDIF
							ENDIF
						BREAK
						
						CASE 2
							
							IF GET_SCRIPT_TASK_STATUS(LocalPlayerPed,SCRIPT_TASK_SYNCHRONIZED_SCENE) = PERFORMING_TASK
								
								//Smooth transition from old camera to new camera angle for player beginning animation
								IF DOES_CAM_EXIST(ciWarpCam)
									IF IS_CAM_ACTIVE(ciWarpCam)
										SET_CAM_ACTIVE(ciWarpCam, FALSE)
									ENDIF
									DESTROY_CAM(ciWarpCam)
									STOP_RENDERING_SCRIPT_CAMS_USING_CATCH_UP(TRUE)
								ENDIF
								
								IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed,GET_HASH_KEY("PHONE_APPEAR"))
									SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3),TRUE)
									SET_ENTITY_VISIBLE(NET_TO_ENT(MC_playerBD[iPartToUse].netMiniGameObj),TRUE)
									PRINTLN("[RCC MISSION] PROCESS_OPEN_CASE - iHackProgress 2 >> 3, phone appearing")
									iHackProgress++
								ENDIF
							ENDIF
						
						BREAK
						
						CASE 3
						
							IF GET_SCRIPT_TASK_STATUS(LocalPlayerPed,SCRIPT_TASK_SYNCHRONIZED_SCENE) = PERFORMING_TASK
								IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed,GET_HASH_KEY("PHONE_DISAPPEAR"))
									SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj3),FALSE)
									PRINTLN("[RCC MISSION] PROCESS_OPEN_CASE - iHackProgress 2 >> 3, phone disappearing")
									iHackProgress++
								ENDIF
							ENDIF
						BREAK
						
						CASE 4
							IF bLocalPlayerPedOk
								
								IF NOT IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_SYNCHRONIZED_SCENE)
									
									DELETE_NET_ID(MC_playerBD[iPartToUse].netMiniGameObj)
									DELETE_NET_ID(MC_playerBD[iPartToUse].netMiniGameObj3)
									
									SET_MODEL_AS_NO_LONGER_NEEDED(HEI_PROP_HEI_ID_BIO)
									SET_MODEL_AS_NO_LONGER_NEEDED(PROP_PHONE_ING)
									
									//Won't need this line once the new model is used (the old model, P_ATTACHE_CASE_01_S, is an open case)
									//PLAY_ENTITY_ANIM(tempObj,"case_clone_action","anim@heists@ornate_bank@clone_card", NORMAL_BLEND_IN, FALSE,TRUE,FALSE,0.999)
									
									REMOVE_ANIM_DICT("anim@heists@ornate_bank@clone_card")
									
									RELEASE_NAMED_SCRIPT_AUDIO_BANK("DLC_MPHEIST/HEIST_CARD_SCANNER")
									iAudioBankFails = 0
									
									MC_RESERVE_NETWORK_MISSION_OBJECTS(-2)
									
									ENABLE_INTERACTION_MENU()
									CLEANUP_MENU_ASSETS() //?
									SET_CURRENT_OBJECT_AS_HACKED()
									CLEAR_OBJECT_HACKING()
									NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
									
									PRINTLN("[RCC MISSION] PROCESS_OPEN_CASE - iHackProgress 4 >> 0, local player has finished opening case: ", iobj)
									iHackProgress = 0
								ENDIF
								
							ENDIF
						BREAK
						
					ENDSWITCH
					
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Interact-With ---------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions relating to the Interact-With minigame.  ---------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC FILL_INTERACT_WITH_PARAMS_FROM_OBJECTIVE_OBJECT(INTERACT_WITH_PARAMS& sInteractWithParams, INT iObj, OBJECT_INDEX tempObj, INT iAnimPresetOverride = -1, INT iAltAnimPresetOverride = -1)

	sInteractWithParams.iInteractWith_AnimPreset = PICK_INT(iAnimPresetOverride = -1, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectInteractionAnim, iAnimPresetOverride)
	sInteractWithParams.iInteractWith_AltAnimSet = PICK_INT(iAltAnimPresetOverride = -1, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectInteractionAnim_AltAnimSet, iAltAnimPresetOverride)
	sInteractWithParams.oiInteractWithEntity = tempObj
	sInteractWithParams.iNetworkedObjectIndex = GET_OBJECT_NET_ID_INDEX(iObj)
	
	INITIALISE_INT_ARRAY(sInteractWithParams.iLinkedObjectIDs, -1)
	
	SET_BIT(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
	sInteractWithParams.iObjectiveObjectIndex = iObj
	
	sInteractWithParams.iPaintingIndex = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iPaintingIndex
	sInteractWithParams.iClothesChangeOutfit = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iClothesChangeOutfit
	sInteractWithParams.iKeypadAccessRequired = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectKeypadAccessRequired
	
	IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectBitSetFour, cibsOBJ4_SpookNearbyWhenUsed)
		SET_BIT(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__SpookNearbyPedsWhenUsed)
	ENDIF
	
	IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectBitSetFour, cibsOBJ4_ShowAltSecondaryObjTxtForNonLeaders)
		SET_BIT(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__ChangeObjTextWhenWaitingForLobbyLeader)
	ENDIF
	
	SET_BIT(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__OnlyReturnTrueAfterCleanup)
	
	IF IS_INTERACT_WITH_ANIM_PRESET_ATTACHED_TO_A_VEHICLE(sInteractWithParams.iInteractWith_AnimPreset)
		sInteractWithParams.iAttachedVehicleIndex = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectInteractionVeh
	
		IF iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex] != g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectInteractionVeh
			iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex] = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectInteractionVeh
			PRINTLN("[Objects][Object ", iObj, "][InteractWith] FILL_INTERACT_WITH_PARAMS_FROM_OBJECTIVE_OBJECT | Setting iInteractObject_AttachedVehicle[", sInteractWithParams.iNetworkedObjectIndex, "] to ", iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex])
		ENDIF
		
	ELIF IS_INTERACT_WITH_ANIM_PRESET_ATTACHED_TO_AN_OBJECT(sInteractWithParams.iInteractWith_AnimPreset)
		sInteractWithParams.iAttachedObjectIndex = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectInteractionObj
	
	ELIF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectInteractionPed > -1
		sInteractWithParams.iAttachedPedIndex = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectInteractionPed
		
	ELIF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectAttachmentPed > -1
		sInteractWithParams.iAttachedPedIndex = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectAttachmentPed
		
	ENDIF
ENDPROC

PROC FILL_INTERACT_WITH_PARAMS_FROM_INTERACTABLE(INTERACT_WITH_PARAMS& sInteractWithParams, INT iInt, OBJECT_INDEX oiInteractable)

	sInteractWithParams.iInteractWith_AnimPreset = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_InteractWithAnimPreset
	sInteractWithParams.iInteractWith_AltAnimSet = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_InteractWithAltAnimSet
	
	sInteractWithParams.oiInteractWithEntity = oiInteractable
	sInteractWithParams.iNetworkedObjectIndex = GET_INTERACTABLE_NET_ID_INDEX(iInt)
	CLEAR_BIT(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__OnlyReturnTrueAfterCleanup)
	
	SET_BIT(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsInteractable)
	sInteractWithParams.iInteractableIndex = iInt
	sInteractWithParams.iOngoingInteractionIndex = GET_ONGOING_INTERACTION_INDEX(iInt)
	
	sInteractWithParams.iPaintingIndex = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_PaintingIndex
	sInteractWithParams.iClothesChangeOutfit = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_Outfit
	sInteractWithParams.iKeypadAccessRequired = 0 // PLACEHOLDER
	CLEAR_BIT(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__SpookNearbyPedsWhenUsed)
	
	IF g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_AttachedEntityType = ciENTITY_TYPE_VEHICLE
		sInteractWithParams.iAttachedVehicleIndex = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_AttachedEntityIndex
		
		IF iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex] != g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_AttachedEntityIndex
			iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex] = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_AttachedEntityIndex
			PRINTLN("[Interactables][Interactable ", iInt, "][InteractWith] FILL_INTERACT_WITH_PARAMS_FROM_INTERACTABLE | Setting iInteractObject_AttachedVehicle[", sInteractWithParams.iNetworkedObjectIndex, "] to ", iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex])
		ENDIF
	
	ELIF g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_AttachedEntityType = ciENTITY_TYPE_DYNO_PROPS
		sInteractWithParams.iAttachedDynopropIndex = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_AttachedEntityIndex
	
	ELIF g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_AttachedEntityType = ciENTITY_TYPE_PED
		sInteractWithParams.iAttachedPedIndex = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_AttachedEntityIndex
		
	ENDIF
	
	sInteractWithParams.iKeycardProp = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_KeycardProp
	sInteractWithParams.iAngleGrinderProp = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iInt].iInteractable_AngleGrinderProp
	
ENDPROC

PROC STOP_INTERACT_WITH_SYNC_SCENE()
	
	PRINTLN("[InteractWith] STOP_INTERACT_WITH_SYNC_SCENE | Stopping the sync-scene")
	STOP_SYNC_SCENE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, TRUE)
	MC_playerBD_1[iLocalPart].iInteractWithSyncedScene = -1
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_CachedInteractWithEntity)
		IF NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithVars.oiInteractWith_CachedInteractWithEntity)
		AND NOT IS_ENTITY_ATTACHED(sInteractWithVars.oiInteractWith_CachedInteractWithEntity)
			PRINTLN("[InteractWith_SPAM] STOP_INTERACT_WITH_SYNC_SCENE | Freezing oiInteractWith_CachedInteractWithEntity")
			FREEZE_ENTITY_POSITION(sInteractWithVars.oiInteractWith_CachedInteractWithEntity, TRUE)
			SET_ENTITY_DYNAMIC(sInteractWithVars.oiInteractWith_CachedInteractWithEntity, FALSE)
		ELSE
			PRINTLN("[InteractWith] STOP_INTERACT_WITH_SYNC_SCENE | We don't have network control of oiInteractWith_CachedInteractWithEntity")
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL WAS_INTERACT_WITH_SUCCESSFUL(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF IS_INTERACT_WITH_ANIM_PRESET_A_HOLD_INPUT(sInteractWithParams.iInteractWith_AnimPreset, sInteractWithParams.iInteractWith_AltAnimSet)
		RETURN sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_LOOPING_ANIMATION
	ENDIF
	
	RETURN NOT IS_BIT_SET(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__InteractionCancelled)
ENDFUNC

FUNC BOOL IS_INTERACT_WITH_WAITING_TO_CLEAN_UP(INTERACT_WITH_PARAMS& sInteractWithParams)
	UNUSED_PARAMETER(sInteractWithParams)
	RETURN sInteractWithVars.eInteractWith_CurrentState = IW_STATE_CLEANUP_WHEN_READY	
ENDFUNC

FUNC BOOL IS_LOCAL_PLAYER_INTERACTING_WITH_THIS_OBJECT(INTERACT_WITH_PARAMS& sInteractWithParams, BOOL bCheckHostDataToo = FALSE)
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
		IF bCheckHostDataToo
			IF MC_serverBD.iObjHackPart[sInteractWithParams.iObjectiveObjectIndex] != iLocalPart
				RETURN FALSE
			ENDIF
		ENDIF
		
		RETURN MC_playerBD[iLocalPart].iObjHacking = sInteractWithParams.iObjectiveObjectIndex
		
	ELIF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsInteractable)
		RETURN GET_FOREGROUND_INTERACTABLE_INDEX() = sInteractWithParams.iInteractableIndex
		
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC SET_INTERACT_WITH_STATE(INTERACT_WITH_STATE newState, INTERACT_WITH_PARAMS &sInteractWithParams)
	IF sInteractWithVars.eInteractWith_CurrentState != newState
		
		sInteractWithVars.eInteractWith_CurrentState = newState
		PRINTLN("[InteractWith] SET_INTERACT_WITH_STATE | sInteractWithVars.eInteractWith_CurrentState is now ", GET_IW_STATE_NAME(sInteractWithVars.eInteractWith_CurrentState), " on sub-anim ", sInteractWithVars.iInteractWith_SubAnimPreset)
		DEBUG_PRINTCALLSTACK()
		
		#IF IS_DEBUG_BUILD
		IF IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD5)
			ASSERTLN("[InteractWith] SET_INTERACT_WITH_STATE | sInteractWithVars.eInteractWith_CurrentState is now ", GET_IW_STATE_NAME(sInteractWithVars.eInteractWith_CurrentState), " on sub-anim ", sInteractWithVars.iInteractWith_SubAnimPreset)
		ENDIF
		#ENDIF
		
		IF sInteractWithParams.onStateChange != NULL
			CALL sInteractWithParams.onStateChange(sInteractWithParams)
		ENDIF
		
	ENDIF
ENDPROC

PROC SET_INTERACT_WITH_ANIM_STAGE(INTERACT_WITH_ANIM_STAGE eStage)
	sInteractWithVars.eInteractWith_CurrentAnimStage = eStage
	PRINTLN("[InteractWith] SET_INTERACT_WITH_ANIM_STAGE | Setting anim stage to ", GET_IW_ANIM_STAGE_NAME(sInteractWithVars.eInteractWith_CurrentAnimStage))
ENDPROC

PROC SET_UP_INTERACT_WITH_PERSISTENT_PROP(INTERACT_WITH_PARAMS& sInteractWithParams, OBJECT_INDEX oiPersistentProp)

	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_RADIO_OVERRIDE
		IF IS_ENTITY_ATTACHED(oiPersistentProp)
			DETACH_ENTITY(oiPersistentProp, FALSE, TRUE)
			
			VECTOR vOffset = <<-0.025, 0.530, 1.0160>>
			VECTOR vRotation = <<-20.0, -90.0, -90.0>>
			
			ATTACH_ENTITY_TO_ENTITY(oiPersistentProp, sInteractWithParams.oiInteractWithEntity, 0, vOffset, vRotation)
			FREEZE_ENTITY_POSITION(oiPersistentProp, TRUE)
			PRINTLN("[InteractWith_PersistentProp] Attaching prop to elec box")
		ENDIF
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
		FREEZE_ENTITY_POSITION(oiPersistentProp, TRUE)
		
	ENDIF
	
ENDPROC

FUNC INT GET_INTERACT_WITH_PERSISTENT_PROP_SLOT_FOR_NETWORK_INDEX(NETWORK_INDEX niProp)
	
	INT iPersistentProp
	FOR iPersistentProp = 0 TO MC_PlayerBD_1[iLocalPart].iInteractWith_NumPersistentProps - 1
		IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_PlayerBD_1[iLocalPart].niInteractWith_PersistentProps[iPersistentProp])
			// Persistent prop slot is empty!
			RELOOP
		ENDIF
		
		IF MC_PlayerBD_1[iLocalPart].niInteractWith_PersistentProps[iPersistentProp] = niProp
			PRINTLN("[InteractWith_PersistentProp] IS_NETWORK_ID_AN_INTERACT_WITH_PERSISTENT_PROP - We've already got this prop saved as a persistent prop! (PP slot: ", iPersistentProp, ")")
			RETURN iPersistentProp
		ENDIF
	ENDFOR
	
	RETURN MC_PlayerBD_1[iLocalPart].iInteractWith_NumPersistentProps // This isn't in the list yet, so add it to the end of the list
ENDFUNC

PROC PUT_INTERACT_WITH_PERSISTENT_PROP_INTO_POST_ANIM_STATE(INTERACT_WITH_PARAMS& sInteractWithParams, INT iSpawnedProp, OBJECT_INDEX oiPersistentProp)
	
	UNUSED_PARAMETER(sInteractWithParams)
	INT iPersistentAnimFlags = ENUM_TO_INT(AF_USE_KINEMATIC_PHYSICS | AF_OVERRIDE_PHYSICS)

	// Keep the entity in the state it was in when the Interact-With ended, by starting an anim on it now based on the anim it was playing with a start phase of 1.0
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].sIW_Exit)
		// Use the Exit anim if there is one
		PRINTLN("[InteractWith_SpawnedProps][InteractWith_PersistentProp] PUT_INTERACT_WITH_PERSISTENT_PROP_INTO_POST_ANIM_STATE | Starting persistent anim on spawned prop ", iSpawnedProp, ": ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].sIW_Exit, " (Exit anim)")
		PLAY_ENTITY_ANIM(oiPersistentProp, sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].sIW_Exit, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
		
	ELIF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].sIW_Looping)
		// Otherwise, use the Looping animation if there is one
		PRINTLN("[InteractWith_SpawnedProps][InteractWith_PersistentProp] PUT_INTERACT_WITH_PERSISTENT_PROP_INTO_POST_ANIM_STATE | Starting persistent anim on spawned prop ", iSpawnedProp, ": ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].sIW_Looping, " (Looping anim)")
		PLAY_ENTITY_ANIM(oiPersistentProp, sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].sIW_Looping, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
	
	ELIF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].sIW_Enter)
		// Enter as a backup last resort
		PRINTLN("[InteractWith_SpawnedProps][InteractWith_PersistentProp] PUT_INTERACT_WITH_PERSISTENT_PROP_INTO_POST_ANIM_STATE | Starting persistent anim on spawned prop ", iSpawnedProp, ": ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].sIW_Enter, " (Enter anim)")
		PLAY_ENTITY_ANIM(oiPersistentProp, sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].sIW_Enter, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
	
	ELSE
		PRINTLN("[InteractWith_SpawnedProps][InteractWith_PersistentProp] PUT_INTERACT_WITH_PERSISTENT_PROP_INTO_POST_ANIM_STATE | Spawned prop ", iSpawnedProp, " is set to be persistent, but has no anims to use!")

	ENDIF
	
	FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(oiPersistentProp)
ENDPROC


PROC TRANSFER_SPAWNED_INTERACT_WITH_PROP_TO_PERSISTENT_PROP(INTERACT_WITH_PARAMS& sInteractWithParams, INT iSpawnedProp)

	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp])
		EXIT
	ENDIF
	
	INT iPersistentPropSlotToUse = GET_INTERACT_WITH_PERSISTENT_PROP_SLOT_FOR_NETWORK_INDEX(MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp])
	
	IF iPersistentPropSlotToUse >= ciINTERACT_WITH__MAX_PERSISTENT_PROPS
		PRINTLN("[InteractWith_SpawnedProps][InteractWith_PersistentProp] TRANSFER_SPAWNED_INTERACT_WITH_PROP_TO_PERSISTENT_PROP - Persistent props list is full!")
		EXIT
	ENDIF
	
	IF SHOULD_CURRENT_INTERACT_WITH_SPAWNED_PROP_BE_PERSISTENT(iSpawnedProp)
		PRINTLN("[InteractWith_SpawnedProps][InteractWith_PersistentProp] Transferring niInteractWith_CurrentSpawnedProps[", iSpawnedProp, "] into sInteractWithVars.niInteractWith_PersistentProp[", iPersistentPropSlotToUse, "]")
		
		MC_PlayerBD_1[iLocalPart].niInteractWith_PersistentProps[iPersistentPropSlotToUse] = MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp]
		SET_NETWORK_ID_CAN_MIGRATE(MC_PlayerBD_1[iLocalPart].niInteractWith_PersistentProps[iPersistentPropSlotToUse], TRUE)
		MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp] = NULL
		MC_PlayerBD_1[iLocalPart].iInteractWith_NumSpawnedProps--
		
		OBJECT_INDEX oiPersistentProp = GET_INTERACT_WITH_PERSISTENT_PROP(iPersistentPropSlotToUse)
		SET_UP_INTERACT_WITH_PERSISTENT_PROP(sInteractWithParams, oiPersistentProp)
		PUT_INTERACT_WITH_PERSISTENT_PROP_INTO_POST_ANIM_STATE(sInteractWithParams, iSpawnedProp, oiPersistentProp)
		
		MC_PlayerBD_1[iLocalPart].iInteractWith_NumPersistentProps++
		PRINTLN("[InteractWith_SpawnedProps][InteractWith_PersistentProp] MC_PlayerBD_1[", iLocalPart, "].iInteractWith_NumPersistentProps is now ", MC_PlayerBD_1[iLocalPart].iInteractWith_NumPersistentProps, " / MC_PlayerBD_1[", iLocalPart, "].iInteractWith_NumSpawnedProps is now ", MC_PlayerBD_1[iLocalPart].iInteractWith_NumSpawnedProps)
	ENDIF
ENDPROC

PROC INTERACT_WITH_TRANSFER_ALL_SPAWNED_PROPS_TO_PERSISTENT_PROPS(INTERACT_WITH_PARAMS& sInteractWithParams)
	INT iSpawnedProp
	FOR iSpawnedProp = 0 TO ciINTERACT_WITH__MAX_SPAWNED_PROPS - 1
		TRANSFER_SPAWNED_INTERACT_WITH_PROP_TO_PERSISTENT_PROP(sInteractWithParams, iSpawnedProp)
	ENDFOR
ENDPROC

FUNC BOOL DOES_INTERACTION_SYNC_SCENE_BLEND_SEAMLESSLY(INTERACT_WITH_PARAMS& sInteractWithParams)
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__HOLD_BUTTON
		CASE ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
		CASE ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
			RETURN TRUE
	ENDSWITCH
	
	IF sInteractWithVars.eInteractWith_CurrentAnimStage != IW_ANIM_STAGE__EXIT
		IF DOES_CURRENT_INTERACT_WITH_HAVE_A_LOOPING_SECTION(sInteractWithParams)
		OR DOES_CURRENT_INTERACT_WITH_HAVE_AN_EXIT_SECTION(sInteractWithParams)
			RETURN TRUE
		ENDIF
	ELSE
		// We're in the exit stage - let the Interact-With end after this unless we have something else we want to blend into
	ENDIF
	
	IF sInteractWithVars.iInteractWith_NextSubAnimPreset > -1
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_DELAY_CLEANUP_UNTIL_SYNC_SCENE_ENDS(INTERACT_WITH_PARAMS& sInteractWithParams)

	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__LeadIntoCutscene)
		RETURN FALSE
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
	AND NOT IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__EnableInteractWithEarlyEndForObjectiveMinigames)
		RETURN TRUE // An object minigame being completed early would move the rule on and Interact-With would no longer be processed
	ENDIF
	
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__BrokeOut)
		RETURN FALSE
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD_INSTANT
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_WAIT_UNTIL_CONVERSATIONS_END(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__DontFinishAnimUntilConversationsEnd)
		IF sInteractWithParams.iInteractWithEndConversationLine = -1
			RETURN TRUE
		ELSE
			RETURN GET_CURRENT_SCRIPTED_CONVERSATION_LINE() < sInteractWithParams.iInteractWithEndConversationLine
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_DELAY_CLEANUP_ON_COMPLETION(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_CASINO_TUNNEL_EXPLOSIVE
		RETURN TRUE
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__BOMB_PLANT
	AND sInteractWithParams.iInteractWith_AltAnimSet != ciIW_ALTANIMSET__PLANTBOMB_IN_FLOOR
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC
FUNC BOOL SHOULD_INTERACT_WITH_HOLD_LAST_FRAME(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF sInteractWithVars.eInteractWith_CurrentAnimStage = IW_ANIM_STAGE__LOOPING
	OR sInteractWithVars.eInteractWith_CurrentAnimStage = IW_ANIM_STAGE__EXIT
		RETURN FALSE
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_CASINO_TUNNEL_EXPLOSIVE
		RETURN TRUE
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__LeadIntoCutscene)
		RETURN TRUE
	ENDIF
	
	IF DOES_INTERACTION_SYNC_SCENE_BLEND_SEAMLESSLY(sInteractWithParams)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_PED_MOVING_FAST_FOR_INTERACT_WITH()

	IF NOT IS_PED_STILL(LocalPlayerPed)
	AND NOT IS_PED_WALKING(LocalPlayerPed)
		RETURN TRUE
	ENDIF
	
	IF IS_PED_RUNNING(LocalPlayerPed)
	OR IS_PED_SPRINTING(LocalPlayerPed)
	OR IS_PED_STRAFING(LocalPlayerPed)
		RETURN TRUE
	ENDIF
	
	IF IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC


FUNC STRING GET_CURRENT_INTERACT_WITH_DICT()
	RETURN sInteractWithVars.sIWAnims.sIW_AnimDict
ENDFUNC

FUNC TEXT_LABEL_63 GET_CURRENT_INTERACT_WITH_ANIM_NAME(INTERACT_WITH_ANIM_ENTITY_INFO& sAnimEntityInfo)

	TEXT_LABEL_63 sResult = ""
	
	SWITCH sInteractWithVars.eInteractWith_CurrentAnimStage
		CASE IW_ANIM_STAGE__ENTER
			sResult = sAnimEntityInfo.sIW_Enter
		BREAK
		CASE IW_ANIM_STAGE__LOOPING
			sResult = sAnimEntityInfo.sIW_Looping
		BREAK
		CASE IW_ANIM_STAGE__EXIT
			sResult = sAnimEntityInfo.sIW_Exit
		BREAK
	ENDSWITCH
	
	RETURN sResult
ENDFUNC

FUNC TEXT_LABEL_63 GET_CURRENT_INTERACT_WITH_ANIM_NAME__PLAYER()
	RETURN GET_CURRENT_INTERACT_WITH_ANIM_NAME(sInteractWithVars.sIWAnims.sPlayerAnims)
ENDFUNC

FUNC TEXT_LABEL_63 GET_CURRENT_INTERACT_WITH_ANIM_NAME__SPAWNED_PROP(INT iSpawnedProp)
	RETURN GET_CURRENT_INTERACT_WITH_ANIM_NAME(sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp])
ENDFUNC

FUNC BOOL DOES_CURRENT_INTERACT_WITH_FEATURE_A_PLAYER_ANIM()
	TEXT_LABEL_63 tlPlayerAnim = GET_CURRENT_INTERACT_WITH_ANIM_NAME__PLAYER()
	RETURN NOT IS_STRING_NULL_OR_EMPTY(tlPlayerAnim)
ENDFUNC

FUNC SYNCED_SCENE_PLAYBACK_FLAGS GET_INTERACT_WITH_SYNC_SCENE_FLAGS(INTERACT_WITH_PARAMS& sInteractWithParams)
	UNUSED_PARAMETER(sInteractWithParams)
	
	SYNCED_SCENE_PLAYBACK_FLAGS sResult = (SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_ABORT_ON_DEATH | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_DONT_INTERRUPT | SYNCED_SCENE_NET_DISREGARD_ATTACHMENT_CHECKS)
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__LeadOutOfCutscene)
		sResult = sResult | SYNCED_SCENE_TAG_SYNC_OUT | SYNCED_SCENE_PRESERVE_VELOCITY
	ENDIF
	
	RETURN sResult
ENDFUNC

FUNC INT GET_INTERACT_WITH_SYNC_SCENE_IK_FLAGS()
	IK_CONTROL_FLAGS ikFlags = AIK_DISABLE_TORSO_IK	| AIK_DISABLE_TORSO_REACT_IK | AIK_LINKED_FACIAL
	RETURN ENUM_TO_INT(ikFlags)
ENDFUNC

FUNC FLOAT GET_INTERACT_WITH_START_PHASE(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__USE_KEYCARD
		RETURN 0.15
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__OPEN_SAFE_DOOR
		RETURN 0.15
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_THERMAL_CHARGE
		RETURN 0.05
	ENDIF

	RETURN 0.0
ENDFUNC

FUNC FLOAT GET_INTERACT_WITH_SKIPPED_TRANSITION_START_PHASE(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
		SWITCH sInteractWithVars.iInteractWith_ObjectsPlacedLocalCounter
			CASE 0		RETURN 0.15
			CASE 1		RETURN 0.125
		ENDSWITCH
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
		SWITCH sInteractWithVars.iInteractWith_ObjectsPlacedLocalCounter
			CASE 0		RETURN 0.15
			CASE 1		RETURN 0.1
		ENDSWITCH
	ENDIF

	RETURN 0.0
ENDFUNC

FUNC BOOL SET_UP_EXTRA_INTERACT_WITH_SYNC_SCENE_ENTITIES(INTERACT_WITH_PARAMS& sInteractWithParams, ENTITY_INDEX eiExtraSyncSceneEntity)

	BOOL bReady = TRUE

	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__CRATE_IN_VAN
			IF DOES_ENTITY_EXIST(sInteractWithParams.oiInteractWithEntity)

				sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity = GET_ENTITY_ATTACHED_TO(sInteractWithParams.oiInteractWithEntity)
				
				IF NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithParams.oiInteractWithEntity)
				AND NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity)
					PRINTLN("[InteractWith] Adding crate to sync scene!")
					NETWORK_ALLOW_REMOTE_ATTACHMENT_MODIFICATION(sInteractWithParams.oiInteractWithEntity, TRUE)
					
					SET_ENTITY_COLLISION(sInteractWithParams.oiInteractWithEntity, FALSE)
					//DETACH_ENTITY(sInteractWithParams.oiInteractWithEntity)
					
					FREEZE_ENTITY_POSITION(sInteractWithParams.oiInteractWithEntity, TRUE)
					SET_ENTITY_DYNAMIC(sInteractWithParams.oiInteractWithEntity, FALSE)
					
					FREEZE_ENTITY_POSITION(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity, TRUE)
					SET_ENTITY_DYNAMIC(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity, FALSE)
					
					NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(sInteractWithParams.oiInteractWithEntity, MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, "anim@GangOps@VAN@DRIVE_GRAB@", "crate_grab_drive", INSTANT_BLEND_IN, INSTANT_BLEND_OUT, SYNCED_SCENE_BLOCK_MOVER_UPDATE)

					bReady = TRUE
					RETURN TRUE
				ELSE
					NETWORK_REQUEST_CONTROL_OF_ENTITY(sInteractWithParams.oiInteractWithEntity)
					NETWORK_REQUEST_CONTROL_OF_ENTITY(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity)
					PRINTLN("[InteractWith_Control] Currently requesting control of sInteractWithParams.oiInteractWithEntity and sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity!")
					RETURN FALSE
				ENDIF
			ELSE
				PRINTLN("[InteractWith] No crate object available!")
			ENDIF
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__SEARCH_BODY_ON_FLOOR
			
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__OPEN_CRATE
			IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__OPENCRATE_DEFAULT
				NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(eiExtraSyncSceneEntity,  MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, "anim@mp_mission@dr_objective", "case_fail", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
			ENDIF
		BREAK
		
	ENDSWITCH
	
	RETURN bReady
ENDFUNC

FUNC TEXT_LABEL_15 GET_INTERACT_WITH_PROMPT(INT iAnimPreset, INT iAltAnimSet, INT iObj)

	IF iObj > -1
		IF NOT IS_STRING_NULL_OR_EMPTY(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].tlObjectInteractionPromptText)
			RETURN g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].tlObjectInteractionPromptText
		ENDIF
	ENDIF
	
	TEXT_LABEL_15 tl15 = "MC_INTOBJ_"
	tl15 += iAnimPreset
	
	SWITCH iAnimPreset
		CASE ciINTERACT_WITH_PRESET__PICK_UP_GUN
		CASE ciINTERACT_WITH_PRESET__PUSH_BUTTON
		CASE ciINTERACT_WITH_PRESET__USE_KEYCARD
		CASE ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
		CASE ciINTERACT_WITH_PRESET__SEARCH_BODY_ON_FLOOR
		CASE ciINTERACT_WITH_PRESET__PICK_UP_INJURED_PED
			tl15 += "_"
			tl15 += iAltAnimSet
		BREAK
	ENDSWITCH
	
	RETURN tl15
ENDFUNC

FUNC FLOAT GET_INTERACTION_DISTANCE_FROM_OBJECT(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	//Use the override setting if it's used
	IF sInteractWithParams.iObjectiveObjectIndex > -1
		IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].fActivationRangeOverride > 0
			#IF IS_DEBUG_BUILD
			IF IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD5)
				DRAW_DEBUG_SPHERE(g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].vPos, g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].fActivationRangeOverride, 255, 255, 255, 100)
			ENDIF
			#ENDIF
			
			RETURN (g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].fActivationRangeOverride * g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].fActivationRangeOverride)
		ENDIF
	ENDIF
	
	//Otherwise use these
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__PUSH_BUTTON
			RETURN 3.5
		CASE ciINTERACT_WITH_PRESET__RUMMAGE_AROUND
			RETURN 0.5
		CASE ciINTERACT_WITH_PRESET__DOWNLOAD
			RETURN 1.0
		CASE ciINTERACT_WITH_PRESET__SEARCH_BODY_ON_FLOOR
		CASE ciINTERACT_WITH_PRESET__PICK_UP_INJURED_PED
			RETURN 8.0
		CASE ciINTERACT_WITH_PRESET__HACK_LAPTOP_USB
			RETURN 3.5
		CASE ciINTERACT_WITH_PRESET__CRATE_IN_VAN
			RETURN 4.0
		CASE ciINTERACT_WITH_PRESET__PLANT_RADIO_OVERRIDE
			RETURN 8.0
		CASE ciINTERACT_WITH_PRESET__CLOTHES
			RETURN 8.0
		CASE ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
		CASE ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
			RETURN 2.0
		CASE ciINTERACT_WITH_PRESET__ENTER_SAFE_COMBINATION_MINIGAME
			RETURN cfENTER_SAFE_COMBINATION_INTERACT_DISTANCE
		CASE ciINTERACT_WITH_PRESET__GLASS_CUTTING
			RETURN cfGLASS_CUTTING_INTERACT_DISTANCE
		CASE ciINTERACT_WITH_PRESET__OPEN_VEHICLE_TRUNK
			RETURN 5.0
		CASE ciINTERACT_WITH_PRESET__DIG_SAND_PILE
			RETURN 4.5
		CASE ciINTERACT_WITH_PRESET__PASS_GUARD
			RETURN 25.5
		CASE ciINTERACT_WITH_PRESET__PLAYER_IN_CAR_ANIM
			SWITCH sInteractWithParams.iInteractWith_AltAnimSet
				CASE ciIW_ALTANIMSET__PLAYERINCAR_PRESSBUTTONS
					RETURN 10.0
				BREAK
			ENDSWITCH
		BREAK
		CASE ciINTERACT_WITH_PRESET__INTERROGATION
			RETURN 20.0
		CASE ciINTERACT_WITH_PRESET__CUTSCENE_LEAD_OUT
			RETURN MAX_FLOAT
	ENDSWITCH
	
	RETURN 2.5
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_REQUIRE_PLAYER_INPUT_TO_START(INTERACT_WITH_PARAMS& sInteractWithParams)

	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__PASS_GUARD
		CASE ciINTERACT_WITH_PRESET__INTERROGATION
		CASE ciINTERACT_WITH_PRESET__CUTSCENE_LEAD_OUT
		CASE ciINTERACT_WITH_PRESET__BEAMHACK_IN_VEHICLE // Handled differently due to vehicle seat
			RETURN FALSE
		BREAK
	ENDSWITCH
	
	RETURN TRUE
ENDFUNC

FUNC BOOL IS_INTERACT_WITH_PRESET_HEADING_DEPENDANT(INT iInteractWithAnimPreset)
	IF iInteractWithAnimPreset = ciINTERACT_WITH_PRESET__ACTIVATE_EXPLOSIVES
	OR iInteractWithAnimPreset = ciINTERACT_WITH_PRESET__ENTER_CASINO_ENTRANCE
	OR iInteractWithAnimPreset = ciINTERACT_WITH_PRESET__PASS_GUARD
	OR iInteractWithAnimPreset = ciINTERACT_WITH_PRESET__PLAYER_IN_CAR_ANIM
	OR iInteractWithAnimPreset = ciINTERACT_WITH_PRESET__PICK_UP_INJURED_PED
	OR iInteractWithAnimPreset = ciINTERACT_WITH_PRESET__CUTSCENE_LEAD_OUT
	OR iInteractWithAnimPreset = ciINTERACT_WITH_PRESET__BEAMHACK_IN_VEHICLE
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_START_INSTANTLY(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__LeadOutOfCutscene)
		RETURN TRUE
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__BEAMHACK_IN_VEHICLE
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_INTERACT_WITH_INSTANT(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD_INSTANT
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__ACTIVATE_EXPLOSIVES
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__ENTER_CASINO_ENTRANCE
		RETURN TRUE
	ENDIF

	RETURN FALSE
ENDFUNC

FUNC BOOL DOES_CURRENT_INTERACT_WITH_HAVE_NO_ANIM(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD_BAR_ONLY
		RETURN TRUE
	ENDIF
	
	IF IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sIW_AnimDict)
		RETURN TRUE
	ENDIF
	
	IF IS_INTERACT_WITH_INSTANT(sInteractWithParams)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF DOES_CURRENT_INTERACT_WITH_HAVE_NO_ANIM(sInteractWithParams)
		RETURN FALSE
	ENDIF
	
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__BOMB_PLANT
			IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__PLANTBOMB_IN_FLOOR
				RETURN FALSE
			ENDIF
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__RUMMAGE_AROUND
		CASE ciINTERACT_WITH_PRESET__SEARCH_FLOOR_GENERIC
		CASE ciINTERACT_WITH_PRESET__PLAYER_IN_CAR_ANIM
			RETURN FALSE
		
	ENDSWITCH
	
	RETURN TRUE
ENDFUNC

FUNC FLOAT GET_INTERACT_WITH_MAX_HEADING_DIFFERENCE_FOR_TURNING_STATE(INTERACT_WITH_PARAMS& sInteractWithParams)

	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__USE_KEYCARD
			SWITCH sInteractWithParams.iInteractWith_AltAnimSet
				CASE ciIW_ALTANIMSET__USEKEYCARD_SYNCLOCKSTYLE_B
					RETURN cfInteractWith__TurningStateMaxHeadingDifference_SyncScene_Huge
				BREAK
			ENDSWITCH
		BREAK
	ENDSWITCH
	
	IF SHOULD_INTERACT_WITH_SYNC_SCENE_BE_ALIGNED_BASED_ON_PLAYER_POSITION(sInteractWithParams)
		RETURN cfInteractWith__TurningStateMaxHeadingDifference_SyncScene_ExtraWide
	ENDIF
	
	IF SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)
		RETURN cfInteractWith__TurningStateMaxHeadingDifference_SyncScene
	ELSE
		RETURN cfInteractWith__TurningStateMaxHeadingDifference_NonSyncScene
	ENDIF
ENDFUNC

FUNC BOOL INIT_INTERACT_WITH_DOWNLOAD_SCREEN()
	sfiDownloadScreen = REQUEST_SCALEFORM_MOVIE("MORGUE_LAPTOP")
	IF HAS_SCALEFORM_MOVIE_LOADED(sfiDownloadScreen)
		CLEAR_BIT(iLocalBoolCheck26, LBOOL26_DOWNLOAD_PAUSE_STARTED)
		
		NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE)
		BEGIN_SCALEFORM_MOVIE_METHOD(sfiDownloadScreen, "SET_PROGRESS_PERCENT")
			SCALEFORM_MOVIE_METHOD_ADD_PARAM_INT(0)
		END_SCALEFORM_MOVIE_METHOD()
		
		fInteractWith_DownloadPercentage = 0.0
		SET_MULTIHEAD_SAFE(TRUE, FALSE, TRUE, TRUE)
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

PROC PROCESS_INTERACT_WITH_DOWNLOAD_SCREEN(INTERACT_WITH_PARAMS& sInteractWithParams, BOOL bUseScaleform = FALSE)

	IF NOT HAS_NET_TIMER_STARTED(sInteractWithVars.stInteractWith_DownloadStutterTimer)
	OR HAS_NET_TIMER_EXPIRED(sInteractWithVars.stInteractWith_DownloadStutterTimer, ciINTERACT_WITH_DOWNLOAD_PAUSE_TIME)
	
		IF NETWORK_GET_RANDOM_INT_RANGED(0, 100) > ciINTERACT_WITH_DOWNLOAD_STUTTER_AMOUNT
		OR fInteractWith_DownloadPercentage <= ciINTERACT_WITH_DOWNLOAD_START_STUTTERING_AT
			
			IF fInteractWith_DownloadPercentage <= ciINTERACT_WITH_DOWNLOAD_START_STUTTERING_AT
				fInteractWith_DownloadPercentage = fInteractWith_DownloadPercentage +@ ciINTERACT_WITH_DOWNLOAD_SPEED
			ELSE
				fInteractWith_DownloadPercentage = fInteractWith_DownloadPercentage +@ TO_FLOAT(NETWORK_GET_RANDOM_INT_RANGED(0, ciINTERACT_WITH_DOWNLOAD_SPEED))
			ENDIF
		ENDIF
		
		IF NOT IS_BIT_SET(iLocalBoolCheck26, LBOOL26_DOWNLOAD_PAUSE_STARTED)
			IF fInteractWith_DownloadPercentage > ciINTERACT_WITH_DOWNLOAD_PAUSE_AT_PERCENT
				fInteractWith_DownloadPercentage = TO_FLOAT(ciINTERACT_WITH_DOWNLOAD_PAUSE_AT_PERCENT)
			ENDIF
			
			IF fInteractWith_DownloadPercentage >= ciINTERACT_WITH_DOWNLOAD_PAUSE_AT_PERCENT
				PRINTLN("Starting stutter timer!")
				START_NET_TIMER(sInteractWithVars.stInteractWith_DownloadStutterTimer)
				SET_BIT(iLocalBoolCheck26, LBOOL26_DOWNLOAD_PAUSE_STARTED)
			ENDIF
		ENDIF
	ENDIF
	
	IF bUseScaleform
	
		IF NOT IS_BIT_SET(iLocalBoolCheck27, LBOOL28_STARTED_DOWNLOAD_SND)
			iInteractWith_DownloadSndID = GET_SOUND_ID()
			PLAY_SOUND_FRONTEND(iInteractWith_DownloadSndID, "laptop_download_loop", "dlc_xm_heists_iaa_morgue_sounds")
		
			iInteractWith_DownloadSndID_Remote = GET_SOUND_ID()
			PLAY_SOUND_FROM_COORD(iInteractWith_DownloadSndID_Remote, "laptop_download_loop", GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), "dlc_xm_heists_iaa_morgue_sounds")
			
			SET_BIT(iLocalBoolCheck27, LBOOL28_STARTED_DOWNLOAD_SND)
		ENDIF
		
		IF HAS_SCALEFORM_MOVIE_LOADED(sfiDownloadScreen)
			BEGIN_SCALEFORM_MOVIE_METHOD(sfiDownloadScreen, "SET_PROGRESS_PERCENT")
				INT iPercentage = ROUND(fInteractWith_DownloadPercentage)
				
				IF iPercentage >= 100
					iPercentage = 100
					
					IF IS_SOUND_ID_VALID(iInteractWith_DownloadSndID)
						IF NOT HAS_SOUND_FINISHED(iInteractWith_DownloadSndID)
							STOP_SOUND(iInteractWith_DownloadSndID)
							RELEASE_SOUND_ID(iInteractWith_DownloadSndID)
						ENDIF
					ENDIF
					
					IF IS_SOUND_ID_VALID(iInteractWith_DownloadSndID_Remote)
						IF NOT HAS_SOUND_FINISHED(iInteractWith_DownloadSndID_Remote)
							STOP_SOUND(iInteractWith_DownloadSndID_Remote)
							RELEASE_SOUND_ID(iInteractWith_DownloadSndID_Remote)
						ENDIF
					ENDIF
				ENDIF
				
				SCALEFORM_MOVIE_METHOD_ADD_PARAM_INT(iPercentage)
			END_SCALEFORM_MOVIE_METHOD()
			DRAW_SCALEFORM_MOVIE_FULLSCREEN(sfiDownloadScreen, 255, 255, 255, 255)
			
			DISABLE_INTERACTION_MENU()
			DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_LEADERBOARD, TRUE)
			DISABLE_DPADDOWN_THIS_FRAME()
		ENDIF
	ELSE
		IF HAS_NET_TIMER_STARTED(sInteractWithVars.stInteractWith_DownloadTimer)
			DRAW_GENERIC_METER(GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sInteractWithVars.stInteractWith_DownloadTimer), ciInteractWith_MeterFillDuration - 500, "IW_DL")
		ENDIF
	ENDIF
ENDPROC

PROC CLEANUP_INTERACT_WITH_DOWNLOAD_SCREEN()
	NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
	START_MINIGAME_DAMAGE_PROTECTION()
	CLEAR_BIT(iLocalBoolCheck26, LBOOL26_DOWNLOAD_PAUSE_STARTED)
	IF HAS_SCALEFORM_MOVIE_LOADED(sfiDownloadScreen)
		SET_SCALEFORM_MOVIE_AS_NO_LONGER_NEEDED(sfiDownloadScreen)
	ENDIF
	
	SET_MULTIHEAD_SAFE(FALSE, FALSE, TRUE, TRUE)
	fInteractWith_DownloadPercentage = 0.0
	
	IF IS_SOUND_ID_VALID(iInteractWith_DownloadSndID)
		IF NOT HAS_SOUND_FINISHED(iInteractWith_DownloadSndID)
			STOP_SOUND(iInteractWith_DownloadSndID)
			RELEASE_SOUND_ID(iInteractWith_DownloadSndID)
		ENDIF
	ENDIF
	
	IF IS_SOUND_ID_VALID(iInteractWith_DownloadSndID_Remote)
		IF NOT HAS_SOUND_FINISHED(iInteractWith_DownloadSndID_Remote)
			STOP_SOUND(iInteractWith_DownloadSndID_Remote)
			RELEASE_SOUND_ID(iInteractWith_DownloadSndID_Remote)
		ENDIF
	ENDIF
	
	CLEAR_BIT(iLocalBoolCheck27, LBOOL28_STARTED_DOWNLOAD_SND)
	
	ENABLE_INTERACTION_MENU()
ENDPROC

FUNC BOOL GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY(ENTITY_INDEX eiEntity, BOOL bReleaseControl)

	IF NOT DOES_ENTITY_EXIST(eiEntity)
		PRINTLN("[InteractWith_Control] GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY | Entity doesn't exist. Skipping control check!")
		RETURN TRUE
	ENDIF
	
	IF NOT NETWORK_HAS_ENTITY_BEEN_REGISTERED_WITH_THIS_THREAD(eiEntity)
		PRINTLN("[InteractWith_Control] GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY | Entity isn't registered to this script! Entity model: ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(eiEntity)))
		ASSERTLN("[InteractWith_Control] GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY | Entity isn't registered to this script! Entity model: ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(eiEntity)))
		RETURN FALSE
	ENDIF
	
	NETWORK_INDEX niEntityNetworkIndex = NETWORK_GET_NETWORK_ID_FROM_ENTITY(eiEntity)
	
	IF bReleaseControl
		PRINTLN("[InteractWith_Control] GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY | Releasing control of ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(eiEntity)))
		
		IF NETWORK_HAS_CONTROL_OF_ENTITY(eiEntity)
			SET_NETWORK_ID_CAN_MIGRATE(niEntityNetworkIndex, TRUE)
		ENDIF
		
		RETURN TRUE
	ENDIF
	
	IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(eiEntity)
		NETWORK_REQUEST_CONTROL_OF_ENTITY(eiEntity)
		PRINTLN("[InteractWith_Control] GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY | Getting control of ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(eiEntity)))
		RETURN FALSE
	ELSE
		PRINTLN("[InteractWith_Control] GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY | Got control! Setting ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(eiEntity)), " as unable to migrate now, using SET_NETWORK_ID_CAN_BE_REASSIGNED")
		SET_NETWORK_ID_CAN_MIGRATE(niEntityNetworkIndex, FALSE)
		SET_NETWORK_ID_CAN_BE_REASSIGNED(niEntityNetworkIndex, TRUE)
		RETURN TRUE
	ENDIF
	
ENDFUNC

FUNC BOOL GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITIES(BOOL bReleaseControl)
	
	BOOL bReady = TRUE
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_CachedInteractWithEntity)
		IF NOT GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY(sInteractWithVars.oiInteractWith_CachedInteractWithEntity, bReleaseControl)
			bReady = FALSE
		ENDIF
	ENDIF
	
	// Prepare the Interact-With entity's attached & linked entities	
	IF DOES_ENTITY_EXIST(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity)
	AND NOT IS_ENTITY_A_VEHICLE(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity)
	AND IS_ENTITY_ALIVE(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity)
		IF NOT GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity, bReleaseControl)
			bReady = FALSE
		ENDIF
	ENDIF
	
	IF NOT IS_BIT_SET(sInteractWithVars.sIWAnims.iInteractWithAnimConfigBS, ciINTERACT_WITH_PARAMS_BS__DontGrabControlOfLinkedPed)
		IF DOES_ENTITY_EXIST(sInteractWithVars.piInteractWith_LinkedPed)
		AND IS_ENTITY_ALIVE(sInteractWithVars.piInteractWith_LinkedPed)
			IF NOT MARK_PED_INVOLVED_IN_INTERACT_WITH(sInteractWithVars.piInteractWith_LinkedPed, TRUE)
				bReady = FALSE
				PRINTLN("[InteractWith_LinkedPeds] GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITIES | Marking linked ped as involved in Interact-With!")
			ENDIF
			
			IF NOT GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY(sInteractWithVars.piInteractWith_LinkedPed, bReleaseControl)
				bReady = FALSE
			ENDIF
		ENDIF
	ENDIF
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_LinkedDynoprop)
		IF NOT GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY(sInteractWithVars.oiInteractWith_LinkedDynoprop, bReleaseControl)
			bReady = FALSE
		ENDIF
	ENDIF
	
	INT iNearbyDynoprop = 0
	FOR iNearbyDynoprop = 0 TO ciINTERACT_WITH__MAX_NEARBY_DYNOPROP_ANIMS - 1
		IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[iNearbyDynoprop])
			IF NOT GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY(sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[iNearbyDynoprop], bReleaseControl)
				bReady = FALSE
			ENDIF
		ENDIF
	ENDFOR
	
	INT iLinkedObjects = 0
	FOR iLinkedObjects = 0 TO ciINTERACT_WITH__MAX_LINKED_OBJECTS - 1
		IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjects])
			IF NOT GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjects], bReleaseControl)
				bReady = FALSE
			ENDIF
		ENDIF
	ENDFOR
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.piInteractWith_NearbyPedUsed)
	AND IS_ENTITY_ALIVE(sInteractWithVars.piInteractWith_NearbyPedUsed)
		IF NOT MARK_PED_INVOLVED_IN_INTERACT_WITH(sInteractWithVars.piInteractWith_NearbyPedUsed, TRUE)
			bReady = FALSE
			PRINTLN("[InteractWith_NearbyPeds] GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITIES | Marking nearby ped as involved in Interact-With!")
		ENDIF
		
		IF NOT GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITY(sInteractWithVars.piInteractWith_NearbyPedUsed, bReleaseControl)
			bReady = FALSE
		ENDIF
	ENDIF
	
	RETURN bReady
ENDFUNC

FUNC INT GET_INTERACT_WITH_INITIAL_SUB_ANIM(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CUT_OUT_PAINTING
		// Start with the progress saved on the server
		RETURN MC_serverBD_1.iCurrentCutPaintingSubAnim[sInteractWithParams.iPaintingIndex]
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__GLASS_CUTTING
		// Use the alternate enter anim if the glass cutter is already on the glass
		IF NETWORK_DOES_NETWORK_ID_EXIST(sGlassCuttingData.niPlacedGlassCutter)
			RETURN ciIW_SUBANIM__GLASSCUT_ENTER_ALT
		ENDIF
	ENDIF
	
	RETURN 0
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_SEQUENCE_QUICKBLEND(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF SHOULD_INTERACT_WITH_START_INSTANTLY(sInteractWithParams)
		PRINTLN("[InteractWith_QuickBlend] SHOULD_INTERACT_WITH_SEQUENCE_QUICKBLEND - Quickblending due to SHOULD_INTERACT_WITH_START_INSTANTLY")
		RETURN TRUE
	ENDIF
	
	IF sInteractWithVars.fInteractWith_DistanceAllowed < 0.09
		PRINTLN("[InteractWith_QuickBlend] SHOULD_INTERACT_WITH_SEQUENCE_QUICKBLEND - fInteractWith_DistanceAllowed (", sInteractWithVars.fInteractWith_DistanceAllowed, ") is too small to allow a quickblend without looking weird (due to heist bags or other props)")
		RETURN FALSE
	ENDIF
	
	VECTOR vStartPosInObjectSpace = GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS(LocalPlayerPed, sInteractWithVars.vInteractWith_PlayerStartPos)
	FLOAT fMinY = -0.8, fMaxY = 0.2
	FLOAT fMaxX = 0.55
	
	IF vStartPosInObjectSpace.y < fMaxY
	AND vStartPosInObjectSpace.y > fMinY
	AND ABSF(vStartPosInObjectSpace.x) < fMaxX
		PRINTLN("[InteractWith_QuickBlend] SHOULD_INTERACT_WITH_SEQUENCE_QUICKBLEND | Start position is behind the player! vStartPosInObjectSpace: ", vStartPosInObjectSpace, " / vInteractWith_PlayerStartPos: ", sInteractWithVars.vInteractWith_PlayerStartPos)
		RETURN TRUE
	ELSE
		PRINTLN("[InteractWith_QuickBlend] SHOULD_INTERACT_WITH_SEQUENCE_QUICKBLEND | Start position isn't valid for a quickblend! vStartPosInObjectSpace: ", vStartPosInObjectSpace, " / vInteractWith_PlayerStartPos: ", sInteractWithVars.vInteractWith_PlayerStartPos)
	ENDIF
	
	IF IS_PED_MOVING_FAST_FOR_INTERACT_WITH()
		IF vStartPosInObjectSpace.x < (fMaxX * 1.5)
			PRINTLN("[InteractWith_QuickBlend] SHOULD_INTERACT_WITH_SEQUENCE_QUICKBLEND | Performing a running blend-in! vStartPosInObjectSpace: ", vStartPosInObjectSpace, " / vInteractWith_PlayerStartPos: ", sInteractWithVars.vInteractWith_PlayerStartPos)
			RETURN TRUE
		ELSE
			PRINTLN("[InteractWith_QuickBlend] SHOULD_INTERACT_WITH_SEQUENCE_QUICKBLEND | Player's running but not positioned for a running blend-in! vStartPosInObjectSpace: ", vStartPosInObjectSpace, " / vInteractWith_PlayerStartPos: ", sInteractWithVars.vInteractWith_PlayerStartPos)
		ENDIF
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL DOES_INTERACT_WITH_REQUIRE_PHONE_ACTIVATION(INTERACT_WITH_PARAMS& sInteractWithParams)

	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__ACTIVATE_EXPLOSIVES
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC FLOAT GET_INTERACT_WITH_COMPLETE_PHASE(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_CASINO_TUNNEL_EXPLOSIVE
		RETURN 0.2
	
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__POWER_BOX_CRANK
		RETURN 0.25
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
		IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__DEALWITHCHAIN_TORCH
			RETURN 0.6
		ELIF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__DEALWITHCHAIN_BOLT_CUTTERS
			RETURN 0.6
		ELIF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__DEALWITHCHAIN_CUTTER_AND_CONTAINER
			RETURN 1.0
		ENDIF
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__BOMB_PLANT
		IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__PLANTBOMB_ON_WALL_PRE_CUTSCENE
			RETURN 0.6
		ENDIF
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
		IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
			RETURN 0.85
		ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
			RETURN 0.75
		ENDIF
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__OPEN_VEHICLE_TRUNK
		RETURN 0.55
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_THERMAL_CHARGE
		RETURN 0.7
	
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PASS_GUARD
		RETURN 0.925
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PICK_UP_INJURED_PED
		RETURN 0.1
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__INTERROGATION
		IF sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_1
		OR sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_2
		OR sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_3
		OR sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_1
		OR sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_2
		OR sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_3
		OR sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_4
			RETURN 0.875
		
		ELIF sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_A
		OR sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_B
			RETURN 0.92
		ENDIF
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__STEAL_LAPTOP_FROM_DJ_DESK
		RETURN 0.1
		
	ENDIF
	
	IF DOES_INTERACTION_SYNC_SCENE_BLEND_SEAMLESSLY(sInteractWithParams)
		RETURN 0.9
	ENDIF
	
	RETURN 1.0
ENDFUNC

FUNC FLOAT GET_INTERACT_WITH_ENTITY_CLEAR_DECAL_PHASE(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
	AND sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__DEALWITHCHAIN_CUTTER_AND_CONTAINER
		RETURN 0.72
	ENDIF
	
	RETURN 9999.9
ENDFUNC

PROC PROCESS_INTERACT_WITH_ENTITY_DECALS(INTERACT_WITH_PARAMS& sInteractWithParams, FLOAT fPhase, BOOL bForceClear = FALSE)
	IF fPhase >= GET_INTERACT_WITH_ENTITY_CLEAR_DECAL_PHASE(sInteractWithParams)
		IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__ClearedDecals)
		AND NOT bForceClear
			// Already cleared the decals once and don't need to do it again this frame
		ELSE
			IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
				// Clear decals on the front of the container rather than the interact-with object for this one
				REMOVE_DECALS_FROM_OBJECT_FACING(sInteractWithVars.oiInteractWith_LinkedDynoprop, GET_ENTITY_FORWARD_VECTOR(sInteractWithVars.oiInteractWith_LinkedDynoprop))
			ELSE
				REMOVE_DECALS_FROM_OBJECT(sInteractWithParams.oiInteractWithEntity)
			ENDIF
			
			PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_ENTITY_DECALS | Clearing decals on Interact-With entity now!")
			SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__ClearedDecals)
		ENDIF
	ENDIF
ENDPROC

PROC PUT_INTERACT_WITH_ENTITY_INTO_POST_ANIM_STATE(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF NOT sInteractWithVars.sIWAnims.sInteractWithEntityAnims.bPersistent
		EXIT
	ENDIF
	
	IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithParams.oiInteractWithEntity)
		PRINTLN("[InteractWith] PUT_INTERACT_WITH_ENTITY_INTO_POST_ANIM_STATE | We don't have control of oiInteractWithEntity")
		EXIT
	ENDIF
	
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__InteractWithEntityIsInPostAnimState)
		// Already in this state!
		EXIT
	ENDIF
			
	INT iPersistentAnimFlags = ENUM_TO_INT(AF_USE_KINEMATIC_PHYSICS | AF_OVERRIDE_PHYSICS)

	// Keep the entity in the state it was in when the Interact-With ended, by starting an anim on it now based on the anim it was playing with a start phase of 1.0
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Exit)
		// Use the Exit anim if there is one
		PRINTLN("[InteractWith] PUT_INTERACT_WITH_ENTITY_INTO_POST_ANIM_STATE | Starting anim on Interact-With Entity set to be persistent: ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Exit, " (Exit anim)")
		PLAY_ENTITY_ANIM(sInteractWithParams.oiInteractWithEntity, sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Exit, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
		
	ELIF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Looping)
		// Otherwise, use the Looping animation if there is one
		PRINTLN("[InteractWith] PUT_INTERACT_WITH_ENTITY_INTO_POST_ANIM_STATE | Starting anim on Interact-With Entity set to be persistent: ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Looping, " (Looping anim)")
		PLAY_ENTITY_ANIM(sInteractWithParams.oiInteractWithEntity, sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Looping, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
	
	ELIF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Enter)
		// Enter as a backup last resort
		PRINTLN("[InteractWith] PUT_INTERACT_WITH_ENTITY_INTO_POST_ANIM_STATE | Starting anim on Interact-With Entity set to be persistent: ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Enter, " (Enter anim)")
		PLAY_ENTITY_ANIM(sInteractWithParams.oiInteractWithEntity, sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Enter, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
	
	ELSE
		PRINTLN("[InteractWith] PUT_INTERACT_WITH_ENTITY_INTO_POST_ANIM_STATE | Interact-With entity is set to be persistent, but has no anims to use!")

	ENDIF
	
	SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__InteractWithEntityIsInPostAnimState)
	FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(sInteractWithParams.oiInteractWithEntity)
	
	PROCESS_INTERACT_WITH_ENTITY_DECALS(sInteractWithParams, 1.0, TRUE)
ENDPROC

PROC PUT_INTERACT_WITH_LINKED_DYNOPROP_INTO_POST_ANIM_STATE(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF NOT sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims.bPersistent
		EXIT
	ENDIF
	
	IF NOT DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_LinkedDynoprop)
		EXIT
	ENDIF
	
	IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithVars.oiInteractWith_LinkedDynoprop)
		PRINTLN("[InteractWith_LinkedDynoprops] PUT_INTERACT_WITH_LINKED_DYNOPROP_INTO_POST_ANIM_STATE | We don't have control of oiInteractWith_LinkedDynoprop")
		EXIT
	ENDIF
	
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__InteractWithDynopropIsInPostAnimState)
		// Already in this state!
		EXIT
	ENDIF
			
	INT iPersistentAnimFlags = ENUM_TO_INT(AF_USE_KINEMATIC_PHYSICS | AF_OVERRIDE_PHYSICS)

	// Keep the entity in the state it was in when the Interact-With ended, by starting an anim on it now based on the anim it was playing with a start phase of 1.0
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims.sIW_Exit)
		// Use the Exit anim if there is one
		PRINTLN("[InteractWith][InteractWith_LinkedDynoprops] PUT_INTERACT_WITH_LINKED_DYNOPROP_INTO_POST_ANIM_STATE | Starting anim on Interact-With Linked Dynoprop set to be persistent: ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims.sIW_Exit, " (Exit anim)")
		PLAY_ENTITY_ANIM(sInteractWithVars.oiInteractWith_LinkedDynoprop, sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims.sIW_Exit, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
		
	ELIF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims.sIW_Looping)
		// Otherwise, use the Looping animation if there is one
		PRINTLN("[InteractWith][InteractWith_LinkedDynoprops] PUT_INTERACT_WITH_LINKED_DYNOPROP_INTO_POST_ANIM_STATE | Starting anim on Interact-With Linked Dynoprop set to be persistent: ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims.sIW_Looping, " (Looping anim)")
		PLAY_ENTITY_ANIM(sInteractWithVars.oiInteractWith_LinkedDynoprop, sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims.sIW_Looping, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
	
	ELIF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims.sIW_Enter)
		// Enter as a backup last resort
		PRINTLN("[InteractWith][InteractWith_LinkedDynoprops] PUT_INTERACT_WITH_LINKED_DYNOPROP_INTO_POST_ANIM_STATE | Starting anim on Interact-With Linked Dynoprop set to be persistent: ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims.sIW_Enter, " (Enter anim)")
		PLAY_ENTITY_ANIM(sInteractWithVars.oiInteractWith_LinkedDynoprop, sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims.sIW_Enter, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
	
	ELSE
		PRINTLN("[InteractWith] PUT_INTERACT_WITH_LINKED_DYNOPROP_INTO_POST_ANIM_STATE | Interact-With entity is set to be persistent, but has no anims to use!")

	ENDIF
	
	SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__InteractWithDynopropIsInPostAnimState)
	FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(sInteractWithParams.oiInteractWithEntity)
	
ENDPROC

PROC PUT_INTERACT_WITH_LINKED_OBJECTS_INTO_POST_ANIM_STATE()
	
	INT iLinkedObjectIndex
	FOR iLinkedObjectIndex = 0 TO ciINTERACT_WITH__MAX_LINKED_OBJECTS - 1
	
		IF NOT sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex].bPersistent
			RELOOP
		ENDIF
		
		IF NOT DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex])
			RELOOP
		ENDIF
		
		IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex])
			PRINTLN("[InteractWith][InteractWith_LinkedObjects ", iLinkedObjectIndex, "] PUT_INTERACT_WITH_LINKED_OBJECT_INTO_POST_ANIM_STATE | We don't have control of the object")
			RELOOP
		ENDIF
		
		IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__InteractWithLinkedObjectIsInPostAnimState0 + iLinkedObjectIndex)
			// Already in this state!
			RELOOP
		ENDIF
				
		INT iPersistentAnimFlags = ENUM_TO_INT(AF_USE_KINEMATIC_PHYSICS | AF_OVERRIDE_PHYSICS)

		// Keep the entity in the state it was in when the Interact-With ended, by starting an anim on it now based on the anim it was playing with a start phase of 1.0
		IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex].sIW_Exit)
			// Use the Exit anim if there is one
			PRINTLN("[InteractWith][InteractWith_LinkedObjects ", iLinkedObjectIndex, "] PUT_INTERACT_WITH_LINKED_OBJECT_INTO_POST_ANIM_STATE | Starting anim on Interact-With Linked Object set to be persistent: ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex].sIW_Exit, " (Exit anim)")
			PLAY_ENTITY_ANIM(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex], sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex].sIW_Exit, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
			
		ELIF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex].sIW_Looping)
			// Otherwise, use the Looping animation if there is one
			PRINTLN("[InteractWith][InteractWith_LinkedObjects ", iLinkedObjectIndex, "] PUT_INTERACT_WITH_LINKED_OBJECT_INTO_POST_ANIM_STATE | Starting anim on Interact-With Linked Object set to be persistent: ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex].sIW_Looping, " (Looping anim)")
			PLAY_ENTITY_ANIM(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex], sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex].sIW_Looping, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
		
		ELIF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex].sIW_Enter)
			// Enter as a backup last resort
			PRINTLN("[InteractWith][InteractWith_LinkedObjects ", iLinkedObjectIndex, "] PUT_INTERACT_WITH_LINKED_OBJECT_INTO_POST_ANIM_STATE | Starting anim on Interact-With Linked Object set to be persistent: ", sInteractWithVars.sIWAnims.sIW_AnimDict, " / ", sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex].sIW_Enter, " (Enter anim)")
			PLAY_ENTITY_ANIM(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex], sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex].sIW_Enter, sInteractWithVars.sIWAnims.sIW_AnimDict, NORMAL_BLEND_IN, FALSE, TRUE, FALSE, 1.0, iPersistentAnimFlags)
		
		ELSE
			PRINTLN("[InteractWith][InteractWith_LinkedObjects ", iLinkedObjectIndex, "] PUT_INTERACT_WITH_LINKED_OBJECT_INTO_POST_ANIM_STATE | Interact-With entity is set to be persistent, but has no anims to use!")

		ENDIF
		
		SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__InteractWithLinkedObjectIsInPostAnimState0 + iLinkedObjectIndex)
		FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex])
		
	ENDFOR
	
ENDPROC

FUNC BOOL SHOULD_INTERACT_WITH_OBJECT_GET_RESET_IF_ANIM_ENDS_EARLY(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK // The chain-lock anim is set up so that it's "complete" as soon as the chain starts moving, so it doesn't matter too much if the player dies mid-animation
			RETURN FALSE
		BREAK
	ENDSWITCH
	
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Enter)
	OR NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Looping)
	OR NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Exit)
		// The entity moves during the Interact-With - if it's not one of the special-cases specified above, we probably want to ensure it gets reset if the player dies mid-animation.
		// Otherwise we can end up with buttons that look pressed when they're not, doors that are open but our systems don't consider them open, levers that are pulled but not really, etc.
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_IGNORE_BREAKOUT_EVENTS(INTERACT_WITH_PARAMS& sInteractWithParams)

	IF SHOULD_INTERACT_WITH_OBJECT_GET_RESET_IF_ANIM_ENDS_EARLY(sInteractWithParams)
		// If this is true, breakouts must be ignored otherwise the object gets reset when the breakout happens.
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL HAS_INTERACT_WITH_ANIMATION_FINISHED(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF DOES_CURRENT_INTERACT_WITH_HAVE_NO_ANIM(sInteractWithParams)
		RETURN TRUE
	ENDIF
	
	IF SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)
		IF GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene) >= GET_INTERACT_WITH_COMPLETE_PHASE(sInteractWithParams)
			PRINTLN("[InteractWith_Finished] HAS_INTERACT_WITH_ANIMATION_FINISHED | Finished due to phase being ", GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene))
			RETURN TRUE
		ENDIF
		
		IF HAS_ANIM_BREAKOUT_EVENT_FIRED()
		AND NOT SHOULD_INTERACT_WITH_IGNORE_BREAKOUT_EVENTS(sInteractWithParams)
			PRINTLN("[InteractWith_Finished] HAS_INTERACT_WITH_ANIMATION_FINISHED | Finished due to 'BREAKOUT' event firing on local player")
			SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__BrokeOut)
			RETURN TRUE
		ENDIF
		
		IF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
			PRINTLN("[InteractWith_Finished] HAS_INTERACT_WITH_ANIMATION_FINISHED | Finished due to Sync Scene no longer running!")
			RETURN TRUE
		ENDIF
	ELSE
		IF NOT IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter)
			PRINTLN("[InteractWith_Finished] HAS_INTERACT_WITH_ANIMATION_FINISHED | Finished due to anim no longer running!")
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL HAS_INTERACT_WITH_DOWNLOAD_FINISHED(INTERACT_WITH_PARAMS& sInteractWithParams)

	//Scaleform way
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__HACK_LAPTOP_USB
	
		FLOAT fDelayWhenFull = 15
		IF fInteractWith_DownloadPercentage >= 100 + fDelayWhenFull
			RETURN TRUE
		ELSE
			RETURN FALSE
		ENDIF
	ENDIF
	
	//Timer way
	IF HAS_NET_TIMER_STARTED(sInteractWithVars.stInteractWith_DownloadTimer)
		IF HAS_NET_TIMER_EXPIRED(sInteractWithVars.stInteractWith_DownloadTimer, ciInteractWith_MeterFillDuration)
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC CLEANUP_INTERACT_WITH__EXTRA_BEHAVIOUR(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_CachedInteractWithEntity)
	AND IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
	AND sInteractWithVars.iInteractWith_CachedObjectiveObjIndex > -1
		
		IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CRATE_IN_VAN
		AND NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(MC_serverBD_1.sFMMC_SBD.niVehicle[g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithVars.iInteractWith_CachedObjectiveObjIndex].iAttachParent])
			
			VEHICLE_INDEX van = NET_TO_VEH(MC_serverBD_1.sFMMC_SBD.niVehicle[g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithVars.iInteractWith_CachedObjectiveObjIndex].iAttachParent])
			FREEZE_ENTITY_POSITION(van, FALSE)
			
			SET_ENTITY_COLLISION(van, TRUE)
			SET_ENTITY_DYNAMIC(van, TRUE)
			
			SET_ENTITY_COLLISION(sInteractWithVars.oiInteractWith_CachedInteractWithEntity, TRUE)
			SET_ENTITY_DYNAMIC(sInteractWithVars.oiInteractWith_CachedInteractWithEntity, TRUE)
			
			ATTACH_OBJECT_TO_FLATBED(NET_TO_OBJ(GET_OBJECT_NET_ID(sInteractWithVars.iInteractWith_CachedObjectiveObjIndex)),
								van,
								GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS(van, GET_ENTITY_COORDS(sInteractWithVars.oiInteractWith_CachedInteractWithEntity)),
								//g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].vAttachOffset,
								g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].vAttachOffsetRotation,
								TRUE, FALSE)
								
			PRINTLN("[InteractWith] Attaching interaction object back on!")
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_INTERACT_WITH_ATTACHED_VEHICLE(INTERACT_WITH_PARAMS& sInteractWithParams)

	IF NOT IS_INTERACT_WITH_ANIM_PRESET_ATTACHED_TO_A_VEHICLE(sInteractWithParams.iInteractWith_AnimPreset)
		// This anim doesn't require an attached vehicle!
		EXIT
	ENDIF
	
	IF iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex] != -1
		// We've already found the attached vehicle or decided we can't use any!
		EXIT
	ENDIF
	
	FLOAT fMaximumDistanceForMyVehicle = 10.0	
	INT iClosestVehIndexSoFar = -1
	
	INT iVehLoop = 0
	FOR iVehLoop = 0 TO (FMMC_MAX_VEHICLES - 1)
	
		IF g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[iVehLoop].mn = DUMMY_MODEL_FOR_SCRIPT
			RELOOP
		ENDIF
		
		IF IS_ENTITY_ALIVE(sInteractWithParams.oiInteractWithEntity)
			FLOAT fDistToVeh = VDIST(GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[iVehLoop].vPos)
			PRINTLN("[InteractWith][ObjVehIndex] Obj ", sInteractWithParams.iObjectiveObjectIndex, " fDistToVeh = ", fDistToVeh, " for vehicle ", iVehLoop)
			
			IF fDistToVeh < fMaximumDistanceForMyVehicle
				fMaximumDistanceForMyVehicle = fDistToVeh
				iClosestVehIndexSoFar = iVehLoop
				PRINTLN("[InteractWith][ObjVehIndex]", "(Obj ", sInteractWithParams.iObjectiveObjectIndex, ") Found a vehicle I'm close enough to! Obj ", sInteractWithParams.iObjectiveObjectIndex, "'s iClosestVehIndexSoFar is now ", iClosestVehIndexSoFar)
			ELSE
				PRINTLN("[InteractWith][ObjVehIndex]", "(Obj ", sInteractWithParams.iObjectiveObjectIndex, ") Too far from veh ", iVehLoop)
			ENDIF
		ENDIF
	ENDFOR
	
	IF iClosestVehIndexSoFar > -1
		iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex] = iClosestVehIndexSoFar
		
		IF NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(MC_serverBD_1.sFMMC_SBD.niVehicle[iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex]])
			SET_ENTITY_NO_COLLISION_ENTITY(NET_TO_ENT(MC_serverBD_1.sFMMC_SBD.niVehicle[iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex]]), sInteractWithParams.oiInteractWithEntity, FALSE)
			PRINTLN("[InteractWith][ObjVehIndex] Setting no collision between niVehicle[", iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex], "] and sInteractWithParams.oiInteractWithEntity")
		ENDIF
		
		PRINTLN("[InteractWith][ObjVehIndex] Closest vehicle has been decided for Obj ", sInteractWithParams.iObjectiveObjectIndex, "! iInteractObject_AttachedVehicle is now ", iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex])
	ENDIF
	
	IF iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex] = -1
		iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex] = -2
		//PRINTLN("[InteractWith][ObjVehIndex] Obj ", sInteractWithParams.iObjectiveObjectIndex, " setting iInteractObject_AttachedVehicle to -2 so that it won't look for a vehicle anymore")
	ENDIF
ENDPROC

FUNC MP_OUTFIT_ENUM GET_FIREMAN_OUTFIT_FOR_CHANGE_CLOTHES()
	INT iPartInTeam = GET_PARTICIPANT_NUMBER_IN_TEAM()
	SWITCH iPartInTeam
		CASE 0 RETURN OUTFIT_CASINO_HEIST_FIREFIGHTER_4
		CASE 1 RETURN OUTFIT_CASINO_HEIST_FIREFIGHTER_5
		CASE 2 RETURN OUTFIT_CASINO_HEIST_FIREFIGHTER_6
		CASE 3 RETURN OUTFIT_CASINO_HEIST_FIREFIGHTER_7
	ENDSWITCH
	RETURN OUTFIT_CASINO_HEIST_FIREFIGHTER_0
ENDFUNC

FUNC MP_OUTFIT_ENUM GET_NOOSE_OUTFIT_FOR_CHANGE_CLOTHES()
	INT iPartInTeam = GET_PARTICIPANT_NUMBER_IN_TEAM()
	SWITCH iPartInTeam
		CASE 0 RETURN OUTFIT_CASINO_HEIST_NOOSE_0
		CASE 1 RETURN OUTFIT_CASINO_HEIST_NOOSE_1
		CASE 2 RETURN OUTFIT_CASINO_HEIST_NOOSE_2
		CASE 3 RETURN OUTFIT_CASINO_HEIST_NOOSE_3
	ENDSWITCH
	RETURN OUTFIT_CASINO_HEIST_NOOSE_0
ENDFUNC

FUNC MP_OUTFIT_ENUM GET_HIGH_ROLLER_OUTFIT_FOR_CHANGE_CLOTHES()
	INT iPartInTeam = GET_PARTICIPANT_NUMBER_IN_TEAM()
	SWITCH iPartInTeam
		CASE 0 RETURN OUTFIT_CASINO_HEIST_HIGH_ROLLER_0
		CASE 1 RETURN OUTFIT_CASINO_HEIST_HIGH_ROLLER_1
		CASE 2 RETURN OUTFIT_CASINO_HEIST_HIGH_ROLLER_2
		CASE 3 RETURN OUTFIT_CASINO_HEIST_HIGH_ROLLER_3
	ENDSWITCH
	RETURN OUTFIT_CASINO_HEIST_HIGH_ROLLER_0
ENDFUNC

FUNC MP_OUTFIT_ENUM GET_ISLAND_GUARD_OUTFIT_FOR_CHANGE_CLOTHES()
	INT iPartInTeam = GET_PARTICIPANT_NUMBER_IN_TEAM()
	SWITCH iPartInTeam
		CASE 0 RETURN OUTFIT_ISLAND_HEIST_GUARD_0
		CASE 1 RETURN OUTFIT_ISLAND_HEIST_GUARD_1
		CASE 2 RETURN OUTFIT_ISLAND_HEIST_GUARD_2
		CASE 3 RETURN OUTFIT_ISLAND_HEIST_GUARD_3
	ENDSWITCH
	RETURN OUTFIT_ISLAND_HEIST_GUARD_0
ENDFUNC

FUNC MP_OUTFIT_ENUM GET_MAINTENANCE_OUTFIT_FOR_CHANGE_CLOTHES()
	INT iPartInTeam = GET_PARTICIPANT_NUMBER_IN_TEAM()
	SWITCH iPartInTeam
		CASE 0 RETURN OUTFIT_CASINO_HEIST_MAINTENANCE_0
		CASE 1 RETURN OUTFIT_CASINO_HEIST_MAINTENANCE_1
		CASE 2 RETURN OUTFIT_CASINO_HEIST_MAINTENANCE_4
		CASE 3 RETURN OUTFIT_CASINO_HEIST_MAINTENANCE_5
	ENDSWITCH
	RETURN OUTFIT_CASINO_HEIST_MAINTENANCE_0
ENDFUNC

FUNC MP_OUTFIT_ENUM GET_CHANGE_CLOTHES_OUTFIT_FROM_SELECTION(INT iOutfitChange)
	SWITCH iOutfitChange
		CASE ciChangeClothesNOOSE		RETURN	GET_NOOSE_OUTFIT_FOR_CHANGE_CLOTHES()
		CASE ciChangeClothesFireman		RETURN	GET_FIREMAN_OUTFIT_FOR_CHANGE_CLOTHES()
		CASE ciChangeClothesHighroller	RETURN	GET_HIGH_ROLLER_OUTFIT_FOR_CHANGE_CLOTHES()
		CASE ciChangeClothesIslandGuard	RETURN	GET_ISLAND_GUARD_OUTFIT_FOR_CHANGE_CLOTHES()
		CASE ciChangeClothesMaintenance	RETURN	GET_MAINTENANCE_OUTFIT_FOR_CHANGE_CLOTHES()
	ENDSWITCH
	
	RETURN OUTFIT_MP_FREEMODE
ENDFUNC

FUNC BOOL IS_INTERACT_WITH_OBJECT_DISABLED_BY_ATTACHED_VEHICLE(INTERACT_WITH_PARAMS& sInteractWithParams, BOOL bSetInteractWithObjText = FALSE, BOOL bDisplayBadAnglePrompt = FALSE)
	
	IF sInteractWithParams.iAttachedVehicleIndex = -1
		RETURN FALSE
	ENDIF
	
	IF iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex] > -1
	AND NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(MC_serverBD_1.sFMMC_SBD.niVehicle[iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex]])
		
		VEHICLE_INDEX viVeh = NET_TO_VEH(MC_serverBD_1.sFMMC_SBD.niVehicle[iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex]])
		
		IF DOES_ENTITY_EXIST(sInteractWithVars.viInteractWith_LinkedVehicle)
			viVeh = sInteractWithVars.viInteractWith_LinkedVehicle
		ENDIF
		
		IF IS_ENTITY_ALIVE(viVeh)
		
			VECTOR vVehUpVector = GET_ENTITY_UP_VECTOR(viVeh)
			
			FLOAT fAllowedRotation = 15.0
			BOOL bBlockedByPlayerRotation = FALSE
			IF ABSF(sInteractWithVars.vInteractWith_CachedInitialPlayerStartRot.x) > fAllowedRotation
			OR ABSF(sInteractWithVars.vInteractWith_CachedInitialPlayerStartRot.y) > fAllowedRotation
				PRINTLN("[CannotInteract] IS_INTERACT_WITH_OBJECT_DISABLED_BY_ATTACHED_VEHICLE | Not allowing interaction because the player would be at a weird angle when doing the animation")
				bBlockedByPlayerRotation = TRUE
			ENDIF
			
			#IF IS_DEBUG_BUILD
			IF bInteractWithDebug
				DRAW_DEBUG_LINE(GET_ENTITY_COORDS(LocalPlayerPed), GET_ENTITY_COORDS(viVeh))
				
				TEXT_LABEL_63 tlVisualDebug = "vVehUpVector: "
				tlVisualDebug += FLOAT_TO_STRING(vVehUpVector.x)
				tlVisualDebug += ", "
				tlVisualDebug += FLOAT_TO_STRING(vVehUpVector.y)
				tlVisualDebug += ", "
				tlVisualDebug += FLOAT_TO_STRING(vVehUpVector.z)
				DRAW_DEBUG_TEXT(tlVisualDebug, GET_ENTITY_COORDS(viVeh), 255, 255, 255, 255)
				
				tlVisualDebug = "CachedInitialPlayerStartRot: "
				tlVisualDebug += FLOAT_TO_STRING(sInteractWithVars.vInteractWith_CachedInitialPlayerStartRot.x)
				tlVisualDebug += ", "
				tlVisualDebug += FLOAT_TO_STRING(sInteractWithVars.vInteractWith_CachedInitialPlayerStartRot.y)
				tlVisualDebug += ", "
				tlVisualDebug += FLOAT_TO_STRING(sInteractWithVars.vInteractWith_CachedInitialPlayerStartRot.z)
				DRAW_DEBUG_TEXT(tlVisualDebug, GET_ENTITY_COORDS(viVeh) - <<0, 0, 3.0>>, 255, 255, 255, 255)
			ENDIF
			#ENDIF
			
			IF vVehUpVector.z <= 0.75
			OR bBlockedByPlayerRotation
				PRINTLN("[CannotInteract] IS_INTERACT_WITH_OBJECT_DISABLED_BY_ATTACHED_VEHICLE | Not allowing interaction because the attached vehicle is at a funny angle")
				
				IF bDisplayBadAnglePrompt
					IF VDIST2(GET_ENTITY_COORDS(LocalPlayerPed), GET_ENTITY_COORDS(viVeh)) < 4.5
						DISPLAY_MINIGAME_PROMPT("MC_INTOBJ_VANG",  sInteractWithParams.iObjectiveObjectIndex, TRUE)
					ENDIF
				ENDIF
					
				IF bSetInteractWithObjText
					sInteractWithVars.iInteractWith_ObjectiveTextToUse = ciObjectiveText_Secondary
				ENDIF
				
				RETURN TRUE
			ELSE
				
			ENDIF
		ELSE
			PRINTLN("[ObjVehIndex][CannotInteract] IS_INTERACT_WITH_OBJECT_DISABLED_BY_ATTACHED_VEHICLE | Obj ", sInteractWithParams.iObjectiveObjectIndex, " | Attached vehicle is dead")
			RETURN TRUE
			
		ENDIF
	ELSE
		PRINTLN("[ObjVehIndex][CannotInteract] IS_INTERACT_WITH_OBJECT_DISABLED_BY_ATTACHED_VEHICLE | Obj ", sInteractWithParams.iObjectiveObjectIndex, " Has no attached vehicle or their attached vehicle is gone")
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_INTERACTION_START_POSITION_CLEAR(VECTOR vStartPos)
	VECTOR vCheckSize = <<0.25, 0.25, 0.25>>
	
	IF IS_AREA_OCCUPIED_SLOW(vStartPos - vCheckSize, vStartPos + vCheckSize, FALSE, TRUE, TRUE, TRUE, FALSE, LocalPlayerPed)
		DRAW_DEBUG_BOX(vStartPos - vCheckSize, vStartPos + vCheckSize, 255, 0, 0, 50)
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC BOOL PLAYER_CAN_START_INTERACT_WITH_MINIGAME_WITH_OBJ(INTERACT_WITH_PARAMS& sInteractWithParams, VECTOR vAnimStartPos, BOOL bMainCheck = FALSE)
	
	VECTOR vMyPos = GET_ENTITY_COORDS(LocalPlayerPed)
	FLOAT fZDifference = ABSF(vMyPos.z - vAnimStartPos.z)
	
	IF sInteractWithVars.bInteractWith_ExtraDebug
		PRINTLN("[ObjVehIndex][CannotInteract] Now checking if interaction should be allowed. sInteractWithParams.iObjectiveObjectIndex: ", sInteractWithParams.iObjectiveObjectIndex)
	ENDIF
	
	IF bMainCheck
	
		IF IS_INTERACT_WITH_OBJECT_DISABLED_BY_ATTACHED_VEHICLE(sInteractWithParams, FALSE, TRUE)
			PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because of IS_INTERACT_WITH_OBJECT_DISABLED_BY_ATTACHED_VEHICLE.")
			RETURN FALSE
		ENDIF
	
		IF NOT DOES_CURRENT_INTERACT_WITH_HAVE_NO_ANIM(sInteractWithParams)
			IF NOT HAS_ANIM_DICT_LOADED(sInteractWithVars.sIWAnims.sIW_AnimDict)
				PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] still loading ", sInteractWithVars.sIWAnims.sIW_AnimDict)
				RETURN TRUE
			ENDIF
		ENDIF
		
		IF IS_INTERACT_WITH_PRESET_HEADING_DEPENDANT(sInteractWithParams.iInteractWith_AnimPreset)
			IF NOT IS_PED_CLOSE_TO_HEADING(LocalPlayerPed, sInteractWithVars.fInteractWith_RequiredHeading, cfInteractWith__InteractionAllowedMaxHeadingDifference)
				PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because the player is facing the wrong way.")
				RETURN FALSE
			ENDIF
		ENDIF
		
	ENDIF
	
	IF IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON(bMainCheck)
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interact-with due to IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON.")
		RETURN FALSE
	ENDIF
	
	IF SHOULD_INTERACT_WITH_PRESET_PROMPT_BE_BLOCKED_IF_POSITION_IS_OCCUPIED(sInteractWithParams.iInteractWith_AnimPreset)
		IF NOT IS_INTERACTION_START_POSITION_CLEAR(sInteractWithVars.vInteractWith_PlayerStartPos)
			PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interact-with due to IS_INTERACTION_START_POSITION_CLEAR.")
			RETURN FALSE
		ENDIF
	ENDIF
	
	IF MC_playerBD[iLocalPart].iObjHacked > -1
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because player is waiting for iObjHacked to pass through. MC_playerBD[", iLocalPart, "].iObjHacked: ", MC_playerBD[iLocalPart].iObjHacked)
		RETURN FALSE
	ENDIF
	
	IF IS_BIT_SET(MC_playerBD[iPartToUse].iClientBitSet, PBBOOL_CLR_SRV_OBJ_BIT)
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because PBBOOL_CLR_SRV_OBJ_BIT is set (We're still in the process of communicating our objective completion with the Host)")
		RETURN FALSE
	ENDIF
	
	IF IS_ENTITY_ON_FIRE(LocalPlayerPed)
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because the player is on fire.")
		RETURN FALSE
	ENDIF
		
	IF IS_PED_PERFORMING_MELEE_ACTION(LocalPlayerPed)
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because the player is performing a melee action.")
		RETURN FALSE
	ENDIF
	
	IF IS_BROWSER_OPEN()
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because Browser is open.")
		RETURN FALSE
	ENDIF
	
	IF IS_PAUSE_MENU_ACTIVE()
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because pause menu is active.")
		RETURN FALSE
	ENDIF
	
	IF IS_INTERACTION_MENU_OPEN()
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because interaction menu is active.")
		RETURN FALSE
	ENDIF
	
	IF IS_HUD_COMPONENT_ACTIVE(NEW_HUD_WEAPON_WHEEL)
	OR IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_SELECT_WEAPON)
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because Weapon Wheel is showing or the player is holding LB/L1.")
		RETURN FALSE
	ENDIF
	
	IF IS_LOCAL_PLAYER_USING_DRONE()
	OR IS_PLAYER_INITIALISING_DRONE()
	OR IS_DRONE_CLEANING_UP()
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because player is using a drone.")
		RETURN FALSE
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__ACTIVATE_EXPLOSIVES
	AND bMainCheck
	
		BOOL bAllPlayersSafe = TRUE
		
		INT iPart = -1
		WHILE DO_PARTICIPANT_LOOP(iPart)
			IF MC_playerBD_1[iPart].iExplosionDangerZoneInsideBS != 0
				bAllPlayersSafe = FALSE
				PRINTLN("[CannotInteract][InteractWith][VaultDoorExplosives] Participant ", iPart, " is in the danger zone!")
				BREAKLOOP
			ELSE
				PRINTLN("[CannotInteract][InteractWith][VaultDoorExplosives] Participant ", iPart, " is safe")
			ENDIF
		ENDWHILE
		
		IF bAllPlayersSafe
			RETURN TRUE
		ELSE
		
			IF MC_playerBD_1[iPartToUse].iExplosionDangerZoneInsideBS = 0
				// I'm not in the zone, but someone else is
				sInteractWithVars.iInteractWith_ObjectiveTextToUse = ciObjectiveText_AltSecondary
			ELSE
				// I'm personally inside the danger zone
				sInteractWithVars.iInteractWith_ObjectiveTextToUse = ciObjectiveText_Secondary
			ENDIF
			
			RETURN FALSE
		ENDIF
	ENDIF
	
	IF fZDifference > GET_INTERACTION_DISTANCE_FROM_OBJECT(sInteractWithParams) * 0.75
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because the Z difference is ", fZDifference)
		RETURN FALSE
	ENDIF
	
	IF sInteractWithParams.iObjectiveObjectIndex > -1
		IF MC_serverBD.iObjHackPart[sInteractWithParams.iObjectiveObjectIndex] != -1
		AND MC_serverBD.iObjHackPart[sInteractWithParams.iObjectiveObjectIndex] != iLocalPart
			PRINTLN("[InteractWith_SPAM][CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because someone is already hacking this object.")
			RETURN FALSE
		ENDIF
	ENDIF
	
	IF IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because the player is in a vehicle.")
		RETURN FALSE
	ENDIF
	
	IF IS_PHONE_ONSCREEN()
		PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because the phone is up.")
		RETURN FALSE
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CLOTHES		
		IF MC_playerBD[iLocalPart].iOutfit = ENUM_TO_INT(GET_CHANGE_CLOTHES_OUTFIT_FROM_SELECTION(g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iClothesChangeOutfit))
			PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because local player is already wearing the chosen outfit.")
			RETURN FALSE
		ENDIF
		
		IF GET_CHANGE_CLOTHES_OUTFIT_FROM_SELECTION(g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iClothesChangeOutfit) = OUTFIT_MP_FREEMODE
			PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Not allowing interaction because no outfit has been chosen for this Heist.")
			RETURN FALSE
		ENDIF
	ENDIF
	
	IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iLinkedDoor1 != -1
		MODEL_NAMES mnDoorModel = INT_TO_ENUM(MODEL_NAMES, HASH("ch_prop_ch_vault_d_door_01a"))
		IF g_FMMC_STRUCT_ENTITIES.sSelectedDoor[g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iLinkedDoor1].mnDoorModel = mnDoorModel
			IF eCasinoDailyCashState != CASINO_DAILY_CASH_STATE__WAITING
				PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Timed door 1 opening from obj ", sInteractWithParams.iObjectiveObjectIndex, " is already running.")
				RETURN FALSE
			ENDIF
		ENDIF
	ENDIF
	
	IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iLinkedDoor2 != -1
		MODEL_NAMES mnDoorModel = INT_TO_ENUM(MODEL_NAMES, HASH("ch_prop_ch_vault_d_door_01a"))
		IF g_FMMC_STRUCT_ENTITIES.sSelectedDoor[g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iLinkedDoor2].mnDoorModel = mnDoorModel
			IF eCasinoDailyCashState != CASINO_DAILY_CASH_STATE__WAITING
				PRINTLN("[CannotInteract][Object_CannotInteract ", sInteractWithParams.iObjectiveObjectIndex, "] Timed door 2 opening from obj ", sInteractWithParams.iObjectiveObjectIndex, " is already running.")
				RETURN FALSE
			ENDIF
		ENDIF
	ENDIF
	
	IF sInteractWithVars.bInteractWith_ExtraDebug
		PRINTLN("[CannotInteract][InteractWith][Object ", sInteractWithParams.iObjectiveObjectIndex, "] Object CAN be interacted with! Made it to the bottom of PLAYER_CAN_START_INTERACT_WITH_MINIGAME_WITH_OBJ")
	ENDIF
	
	RETURN TRUE
ENDFUNC

PROC SET_IW_CAM_STATE(INTERACT_WITH_CAMERA_STATE eNewState)
	IF sInteractWithVars.eInteractWith_CameraState != eNewState
		sInteractWithVars.eInteractWith_CameraState = eNewState
		PRINTLN("[InteractWith_Camera] SET_IW_CAM_STATE - Setting sInteractWithVars.eInteractWith_CameraState to ", sInteractWithVars.eInteractWith_CameraState)
	ENDIF
ENDPROC

PROC CLEANUP_INTERACT_WITH_CAMERA(BOOL bDestroyCamera = TRUE)
	IF DOES_CAM_EXIST(sInteractWithVars.camInteractWith_Camera)
	
		IF bDestroyCamera
			SET_CAM_ACTIVE(sInteractWithVars.camInteractWith_Camera, FALSE)
			DESTROY_CAM(sInteractWithVars.camInteractWith_Camera)
			PRINTLN("[InteractWith_Camera] CLEANUP_INTERACT_WITH_CAMERA | Cleaned up Interact-With camera")
		ENDIF
		
		RENDER_SCRIPT_CAMS(FALSE, TRUE, sInteractWithVars.sIWAnims.sCameraVars.iLerpOut, FALSE)
		PRINTLN("[InteractWith_Camera] CLEANUP_INTERACT_WITH_CAMERA | Setting camera to blend out. sInteractWithVars.sIWAnims.sCameraVars.iLerpOut: ", sInteractWithVars.sIWAnims.sCameraVars.iLerpOut)
	ENDIF
	
	SET_IW_CAM_STATE(IW_CAM_NONE)
ENDPROC

FUNC BOOL SHOULD_INTERACT_WITH_ENTITY_LOSE_COLLISION_AFTER_ANIMATION(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__POWER_BOX_LEVER
		RETURN TRUE
	ENDIF
	
	IF SHOULD_INTERACT_WITH_OBJECT_HIDE_AFTER_ANIMATION(sInteractWithParams)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_ENTITY_FREEZE_AFTER_ANIMATION(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__POWER_BOX_LEVER
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__OPEN_VEHICLE_TRUNK
		RETURN FALSE
	ENDIF
	
	IF SHOULD_INTERACT_WITH_ENTITY_LOSE_COLLISION_AFTER_ANIMATION(sInteractWithParams)
		RETURN TRUE
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_BE_POSITIONED_AT_ATTACHED_PED_TORSO(INTERACT_WITH_PARAMS& sInteractWithParams)
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__SEARCH_BODY_ON_FLOOR
		CASE ciINTERACT_WITH_PRESET__INTERROGATION
			RETURN TRUE
		BREAK
	ENDSWITCH
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_ATTACHED_PED_LOSE_COLLISION_DURING_ANIM(INTERACT_WITH_PARAMS& sInteractWithParams)
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__SEARCH_BODY_ON_FLOOR
			RETURN TRUE
		BREAK
	ENDSWITCH
	
	RETURN FALSE
ENDFUNC

PROC SET_PLAYER_PERFORMING_INTERACT_WITH_CUTSCENE_LEAD_IN(BOOL bIsPerformingLeadIn)
	IF bIsPerformingLeadIn
		SET_BIT(iLocalBoolCheck30, LBOOL30_PERFORMING_INTERACT_WITH_CUTSCENE_LEAD_IN)
		PRINTLN("[InteractWith][InteractWithCutsceneLeadIn] SET_PLAYER_PERFORMING_INTERACT_WITH_CUTSCENE_LEAD_IN | Player is now performing cutscene lead-in!")
	ELSE
		IF IS_BIT_SET(iLocalBoolCheck30, LBOOL30_PERFORMING_INTERACT_WITH_CUTSCENE_LEAD_IN)
			CLEAR_BIT(iLocalBoolCheck30, LBOOL30_PERFORMING_INTERACT_WITH_CUTSCENE_LEAD_IN)
			MC_STOP_NET_TIMER_WITH_TIMESTAMP(sInteractWithVars.iInteractWith_CutsceneLeadInBailTimeStamp)
			PRINTLN("[InteractWith][InteractWithCutsceneLeadIn] SET_PLAYER_PERFORMING_INTERACT_WITH_CUTSCENE_LEAD_IN | Player is no longer performing cutscene lead-in!")
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL IS_PLAYER_BLENDING_INTO_INTERACT_WITH(INTERACT_WITH_PARAMS& sInteractWithParams, FLOAT fPhase, FLOAT fToleranceScalar = 1.0, FLOAT fSafeguardPhase = 0.4)
	
	IF fPhase >= fSafeguardPhase
		// Returning TRUE here just in case the system below doesn't correctly pick up on the player having completed their blend-in. The blend should be complete by this point - no need to continue checking
		RETURN TRUE
	ENDIF
	
	UNUSED_PARAMETER(sInteractWithParams)
	TEXT_LABEL_63 tlAnimName = GET_CURRENT_INTERACT_WITH_ANIM_NAME__PLAYER()
	
	VECTOR vCurrentPos = GET_ENTITY_COORDS(LocalPlayerPed, FALSE)
	VECTOR vCurrentRot = GET_ENTITY_ROTATION(LocalPlayerPed)
	
	VECTOR vIntendedPos = GET_ANIM_INITIAL_OFFSET_POSITION(sInteractWithVars.sIWAnims.sIW_AnimDict, tlAnimName, sInteractWithVars.vInteractWith_CachedSyncScenePos, sInteractWithVars.vInteractWith_CachedSyncSceneRot, fPhase)
	VECTOR vIntendedRot = GET_ANIM_INITIAL_OFFSET_ROTATION(sInteractWithVars.sIWAnims.sIW_AnimDict, tlAnimName, sInteractWithVars.vInteractWith_CachedSyncScenePos, sInteractWithVars.vInteractWith_CachedSyncSceneRot, fPhase)
	
	// Check if the player's current position & rotation match the position & rotation of the current phase in the animation they're playing
	IF VDIST2(vCurrentPos, vIntendedPos) > (0.15 * fToleranceScalar) - GET_FRAME_TIME()
	AND ABSF(GET_ANGLE_BETWEEN_2D_VECTORS(vCurrentRot.x, vCurrentRot.y, vIntendedRot.x, vIntendedRot.y)) > (5.0 * fToleranceScalar) - GET_FRAME_TIME()
		PRINTLN("[InteractWith_SPAM] IS_PLAYER_BLENDING_INTO_INTERACT_WITH | Too far from intended pos/rot! vCurrentPos: ", vCurrentPos, " / vIntendedPos: ", vIntendedPos, " || vCurrentRot: ", vCurrentRot, " / vIntendedRot: ", vIntendedRot)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC UNLOAD_INTERACT_WITH_ANIMS(INTERACT_WITH_PARAMS& sInteractWithParams)
	INTERACT_WITH_ANIM_ASSETS sTemp
	GET_ANIM_INFO_FOR_INTERACT_WITH(sInteractWithParams, sTemp, sInteractWithVars.iInteractWith_SubAnimPreset)
	
	REMOVE_ANIM_DICT(sTemp.sIW_AnimDict)
ENDPROC

PROC CLEANUP_INTERACT_WITH(INTERACT_WITH_PARAMS& sInteractWithParams, BOOL bWasBailed = FALSE)
	
	PRINTLN("[InteractWith] CLEANUP_INTERACT_WITH | Cleaning up Interact-With! sInteractWithParams.iInteractWith_AnimPreset: ", sInteractWithParams.iInteractWith_AnimPreset, " | sInteractWithParams.iObjectiveObjectIndex: ", sInteractWithParams.iObjectiveObjectIndex, " | MC_playerBD_1[iLocalPart].iInteractWithSyncedScene: ", MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
	BOOL bInteractWithEntityExists = DOES_ENTITY_EXIST(sInteractWithParams.oiInteractWithEntity)
	BOOL bHasControlOfInteractWithEntity = FALSE
	
	IF bInteractWithEntityExists
		bHasControlOfInteractWithEntity = NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithParams.oiInteractWithEntity)
	ENDIF
	
	STOP_INTERACT_WITH_SYNC_SCENE()
	
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__BrokeOut)
		CLEAR_PED_TASKS(LocalPlayerPed)
	ENDIF
	
	PROCESS_RESTORE_PLAYER_WEAPON_AFTER_INTERACT_WITH()
	
	SET_PLAYER_PERFORMING_INTERACT_WITH_CUTSCENE_LEAD_IN(FALSE)
	
	CLEANUP_INTERACT_WITH_CAMERA(TRUE)
	
	IF bWasBailed
		PRINTLN("[InteractWith] CLEANUP_INTERACT_WITH | The Interact-With was bailed - Calling STOP_ENTITY_ANIM!")
		
		IF bInteractWithEntityExists
		AND bHasControlOfInteractWithEntity
			SWITCH sInteractWithVars.eInteractWith_CurrentAnimStage
				CASE IW_ANIM_STAGE__ENTER
					STOP_ENTITY_ANIM(sInteractWithParams.oiInteractWithEntity, sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Enter, sInteractWithVars.sIWAnims.sIW_AnimDict, INSTANT_BLEND_OUT)
				BREAK
				CASE IW_ANIM_STAGE__LOOPING
					STOP_ENTITY_ANIM(sInteractWithParams.oiInteractWithEntity, sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Looping, sInteractWithVars.sIWAnims.sIW_AnimDict, INSTANT_BLEND_OUT)
				BREAK
				CASE IW_ANIM_STAGE__EXIT
					STOP_ENTITY_ANIM(sInteractWithParams.oiInteractWithEntity, sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Exit, sInteractWithVars.sIWAnims.sIW_AnimDict, INSTANT_BLEND_OUT)
				BREAK
			ENDSWITCH
			
			FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(sInteractWithParams.oiInteractWithEntity)
			FREEZE_ENTITY_POSITION(sInteractWithParams.oiInteractWithEntity, TRUE)
		ENDIF
		
	ELSE
		IF bInteractWithEntityExists
			PUT_INTERACT_WITH_ENTITY_INTO_POST_ANIM_STATE(sInteractWithParams)
		ENDIF
		
		PUT_INTERACT_WITH_LINKED_DYNOPROP_INTO_POST_ANIM_STATE(sInteractWithParams)
		
	ENDIF
	
	IF bInteractWithEntityExists
	AND bHasControlOfInteractWithEntity
		IF SHOULD_INTERACT_WITH_OBJECT_DISABLE_COLLISION_DURING_ANIMATION(sInteractWithParams)
		AND NOT SHOULD_INTERACT_WITH_ENTITY_LOSE_COLLISION_AFTER_ANIMATION(sInteractWithParams)
			IF IS_ENTITY_VISIBLE(sInteractWithParams.oiInteractWithEntity)
				PRINTLN("[InteractWith] CLEANUP_INTERACT_WITH | Re-enabling collision for Interact-With entity")
				SET_ENTITY_COMPLETELY_DISABLE_COLLISION(sInteractWithParams.oiInteractWithEntity, TRUE)
			ENDIF
		ENDIF
		
		IF SHOULD_INTERACT_WITH_ENTITY_FREEZE_AFTER_ANIMATION(sInteractWithParams)
			PRINTLN("[InteractWith] CLEANUP_INTERACT_WITH | Freezing Interact-With entity")
			FREEZE_ENTITY_POSITION(sInteractWithParams.oiInteractWithEntity, TRUE)
		ENDIF
		IF SHOULD_INTERACT_WITH_ENTITY_LOSE_COLLISION_AFTER_ANIMATION(sInteractWithParams)
			PRINTLN("[InteractWith] CLEANUP_INTERACT_WITH | Turning off collision for Interact-With entity")
			SET_ENTITY_COMPLETELY_DISABLE_COLLISION(sInteractWithParams.oiInteractWithEntity, FALSE)
		ENDIF
		
		IF DOES_ENTITY_EXIST(sInteractWithVars.eiInteractWithEntityCachedAttachmentEntity)
			#IF IS_DEBUG_BUILD
			PRINTLN("[InteractWith] CLEANUP_INTERACT_WITH | Re-attaching oiInteractWithEntity to ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(sInteractWithVars.eiInteractWithEntityCachedAttachmentEntity)))
			#ENDIF
			
			ATTACH_ENTITY_TO_ENTITY_KEEP_CURRENT_TRANSFORM(sInteractWithParams.oiInteractWithEntity, sInteractWithVars.eiInteractWithEntityCachedAttachmentEntity)
		ENDIF
	ENDIF
	
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithIncludedPTFXAsset)
		PRINTLN("[InteractWith] CLEANUP_INTERACT_WITH | Releasing PTFX: ", sInteractWithVars.sIWAnims.sInteractWithIncludedPTFXAsset)
		REMOVE_NAMED_PTFX_ASSET(sInteractWithVars.sIWAnims.sInteractWithIncludedPTFXAsset)
	ENDIF
	
	GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITIES(TRUE)
	
	sInteractWithVars.iInteractWith_Bitset = 0
	
	sInteractWithVars.iInteractWith_CachedAnimPreset = ciINTERACT_WITH_PRESET__NONE
	sInteractWithVars.iInteractWith_SubAnimPreset = 0
	sInteractWithVars.iInteractWith_LastPlayedSubAnimPreset = -1
	sInteractWithVars.iInteractWith_NextSubAnimPreset = -1
	
	sInteractWithVars.sInteractWith_SubEnterAnim = ""
	sInteractWithVars.sInteractWith_SubLoopingAnim = ""
	sInteractWithVars.sInteractWith_SubExitAnim = ""
	
	sInteractWithVars.vInteractWith_CachedSyncScenePos = <<0,0,0>>
	sInteractWithVars.vInteractWith_CachedSyncSceneRot = <<0,0,0>>
	
	sInteractWithVars.vInteractWith_CachedInitialPlayerStartPos = <<0,0,0>>
	sInteractWithVars.vInteractWith_CachedInitialPlayerStartRot = <<0,0,0>>
	
	sInteractWithVars.iInteractWith_AudioBS = 0
	sInteractWithVars.eiInteractWith_CachedSceneAlignmentEntities[sInteractWithParams.iNetworkedObjectIndex] = NULL
	RESET_NET_TIMER(sInteractWithVars.stInteractWith_DownloadTimer)
	sInteractWithVars.eiInteractWithEntityCachedAttachmentEntity = NULL
	
	sInteractWithVars.bInteractWith_Cancelled = FALSE
	
	IF NOT DOES_CURRENT_INTERACT_WITH_HAVE_NO_ANIM(sInteractWithParams)
		REMOVE_ANIM_DICT(sInteractWithVars.sIWAnims.sIW_AnimDict)
		REMOVE_ANIM_DICT(sInteractWithVars.sInteractWith_FailsafeDictionary)
	ENDIF
	
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sInteractWith_AudioBankName)
		RELEASE_NAMED_SCRIPT_AUDIO_BANK(sInteractWithVars.sInteractWith_AudioBankName)
	ENDIF
	
	RESET_NET_TIMER(sInteractWithVars.tdInteractWith_AnimationTimer)
	RESET_NET_TIMER(sInteractWithVars.stInteractWith_BailTimer)
	
	INT iSpawnedProp
	FOR iSpawnedProp = 0 TO ciINTERACT_WITH__MAX_SPAWNED_PROPS - 1
		DELETE_INTERACT_WITH_SPAWNED_PROP(iSpawnedProp)
	ENDFOR
	
	INT iSpawnedPTFX
	FOR iSpawnedPTFX = 0 TO ciINTERACT_WITH__MAX_SPAWNED_PTFX - 1
		IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(sInteractWithVars.piInteractWith_PTFX[iSpawnedPTFX])
			RELOOP
		ENDIF
		
		PRINTLN("[InteractWith] CLEANUP_INTERACT_WITH | Cleaning up piInteractWith_PTFX[", iSpawnedPTFX, "]")
		STOP_PARTICLE_FX_LOOPED(sInteractWithVars.piInteractWith_PTFX[iSpawnedPTFX])
	ENDFOR
	
	INT iNearbyDynoprop = 0
	FOR iNearbyDynoprop = 0 TO ciINTERACT_WITH__MAX_NEARBY_DYNOPROP_ANIMS - 1
		IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[iNearbyDynoprop])
		AND NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[iNearbyDynoprop])
			SET_ENTITY_DYNAMIC(sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[iNearbyDynoprop], FALSE)
			FREEZE_ENTITY_POSITION(sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[iNearbyDynoprop], TRUE)
			PRINTLN("[InteractWith_NearbyDynoprops] CLEANUP_INTERACT_WITH | Freezing sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[", iNearbyDynoprop, "]")
		ENDIF
		
		sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[iNearbyDynoprop] = NULL
	ENDFOR
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.piInteractWith_LinkedPed)
		IF SHOULD_INTERACT_WITH_ATTACHED_PED_LOSE_COLLISION_DURING_ANIM(sInteractWithParams)
		AND NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithVars.piInteractWith_LinkedPed)
			PRINTLN("[InteractWith_LinkedPeds] CLEANUP_INTERACT_WITH | Re-enabling linked ped collision now")
			SET_ENTITY_COMPLETELY_DISABLE_COLLISION(sInteractWithVars.piInteractWith_LinkedPed, TRUE)
			SET_ENTITY_DYNAMIC(sInteractWithVars.piInteractWith_LinkedPed, TRUE)
		ENDIF
		
		MARK_PED_INVOLVED_IN_INTERACT_WITH(sInteractWithVars.piInteractWith_LinkedPed, FALSE)
		sInteractWithVars.piInteractWith_LinkedPed = NULL
	ENDIF
		
	IF DOES_ENTITY_EXIST(sInteractWithVars.piInteractWith_NearbyPedUsed)
		MARK_PED_INVOLVED_IN_INTERACT_WITH(sInteractWithVars.piInteractWith_NearbyPedUsed, FALSE)
		sInteractWithVars.piInteractWith_NearbyPedUsed = NULL
	ENDIF
	
	IF sInteractWithVars.eInteractWith_CurrentState != IW_STATE_IDLE
		CLEANUP_INTERACT_WITH__EXTRA_BEHAVIOUR(sInteractWithParams)
	ENDIF

	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD_BAR_ONLY
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__HACK_LAPTOP_USB
		CLEANUP_INTERACT_WITH_DOWNLOAD_SCREEN()
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
	AND NOT IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsBackgroundAnim)
		CLEAR_OBJECT_HACKING()
	ENDIF
	
	sInteractWithVars.oiInteractWith_CachedInteractWithEntity = NULL
	sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity = NULL
	sInteractWithVars.iInteractWith_CachedObjectiveObjIndex = -1
	
	sInteractWithVars.wtInteractWith_StoredWeapon = WEAPONTYPE_PISTOL
	
	SET_INTERACT_WITH_STATE(IW_STATE_IDLE, sInteractWithParams)
	SET_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__ENTER)

ENDPROC

PROC CLEANUP_CURRENT_INTERACT_WITH()
	INTERACT_WITH_PARAMS sTemp
	CLEANUP_INTERACT_WITH(sTemp)
ENDPROC

PROC BAIL_INTERACT_WITH(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	PRINTLN("[InteractWith][CannotInteract] BAIL_INTERACT_WITH | Bailing Interact-With")
	DEBUG_PRINTCALLSTACK()
	
	SET_BIT(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__InteractionCancelled)
	CLEANUP_INTERACT_WITH(sInteractWithParams, TRUE)
	
	IF bLocalPlayerPedOk
		CLEAR_PED_TASKS(LocalPlayerPed)
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsInteractable)
		BAIL_FOREGROUND_INTERACTION_ASAP()
	ENDIF
ENDPROC

PROC BAIL_CURRENT_INTERACT_WITH()
	INTERACT_WITH_PARAMS sTemp
	BAIL_INTERACT_WITH(sTemp)
ENDPROC

PROC MAKE_INTERACT_WITH_BAIL_ASAP()
	IF NOT IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__BailASAP)
		SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__BailASAP)
		PRINTLN("[InteractWith] MAKE_INTERACT_WITH_BAIL_ASAP | Setting ciInteractWith_Bitset__BailASAP")
	ENDIF
ENDPROC

PROC ATTACH_INTERACT_WITH_SPAWNED_PROP_TO_HAND(INT iSpawnedProp, VECTOR vPositionOffset, VECTOR vRotationOffset, PED_BONETAG eBone = BONETAG_R_HAND)
	IF NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp])
		INT iHandBone = GET_PED_BONE_INDEX(LocalPlayerPed, eBone)
		ENTITY_INDEX eiSpawnedProp = GET_INTERACT_WITH_SPAWNED_PROP(iSpawnedProp)
		
		IF DOES_ENTITY_EXIST(eiSpawnedProp)
		AND NOT IS_ENTITY_ATTACHED(eiSpawnedProp)
			ATTACH_ENTITY_TO_ENTITY(eiSpawnedProp, LocalPlayerPed, iHandBone, vPositionOffset, vRotationOffset)
			PRINTLN("[InteractWith_SpawnedProps] Attaching prop ", iSpawnedProp, " to hand (Bone ", eBone, ")")
		ENDIF
		
		#IF IS_DEBUG_BUILD
		IF HAS_RAG_PLACEMENT_OR_ROTATION_VECTOR_CHANGED()
			ATTACH_ENTITY_TO_ENTITY(eiSpawnedProp, LocalPlayerPed, iHandBone, vPositionOffset + vRagPlacementVector, vRotationOffset + vRagRotationVector)
			PRINTLN("[InteractWith_SpawnedProps] DEBUG Attaching prop ", iSpawnedProp, " to hand (Bone ", eBone, ")")
		ENDIF
		#ENDIF
	ENDIF
ENDPROC

FUNC BOOL SHOULD_INTERACT_WITH_SPAWNED_PROP_BE_HIDDEN_AT_START_OF_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams, INT iSpawnedProp, OBJECT_INDEX oiSpawnedProp)

	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
		CASE ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
		CASE ciINTERACT_WITH_PRESET__PLANT_CASINO_TUNNEL_EXPLOSIVE
		CASE ciINTERACT_WITH_PRESET__USE_KEYCARD
		CASE ciINTERACT_WITH_PRESET__USE_KEY_ON_DOOR
			RETURN TRUE
		BREAK
	ENDSWITCH
	
	IF sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].bHideDuringThisSubAnim
		RETURN TRUE
	ENDIF
	
	IF sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].fPropHideUntilPhase > 0.0
		RETURN TRUE
	ENDIF
	
	IF sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].mnIW_ModelName = GET_INTERACT_WITH_BAG_MODEL_TO_USE()
	AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__UsingHeistBag)
		// Hide heist bags initially, and swap them in later using PROCESS_INTERACT_WITH_HEIST_BAG
		RETURN TRUE
	ENDIF
	
	// If it's hidden right now, keep it hidden and let it become visible after its first frame of animation. If not, let it stay visible
	RETURN NOT IS_ENTITY_VISIBLE(oiSpawnedProp)
	
ENDFUNC

FUNC NETWORK_INDEX GET_EXISTING_PROP_TO_USE_AS_INTERACT_WITH_SPAWNED_PROP(INTERACT_WITH_PARAMS& sInteractWithParams, INT iSpawnedProp)
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__GLASS_CUTTING
		SWITCH iSpawnedProp
			CASE 1
				IF NETWORK_DOES_NETWORK_ID_EXIST(sGlassCuttingData.niPlacedGlassCutter)
					PRINTLN("[InteractWith_SpawnedProps][GlassCutting] GET_EXISTING_PROP_TO_USE_AS_INTERACT_WITH_SPAWNED_PROP | Re-using niPlacedGlassCutter!")
					RETURN sGlassCuttingData.niPlacedGlassCutter
				ENDIF
			BREAK
		ENDSWITCH
	ENDIF
				
	RETURN NULL
ENDFUNC

FUNC BOOL SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP(INTERACT_WITH_PARAMS& sInteractWithParams, INT iSpawnedProp, BOOL& bSpawnedANewProp, BOOL bCreateProps = TRUE, BOOL bForceRecreateProps = FALSE)
	
	IF GET_MODEL_NAME_FOR_CURRENT_INTERACT_WITH_SPAWNED_PROP(sInteractWithParams, iSpawnedProp) = DUMMY_MODEL_FOR_SCRIPT
		RETURN TRUE
	ENDIF
	
	// Deleting old prop in this slot if it already exists
	IF bCreateProps
	AND bForceRecreateProps
		IF NETWORK_DOES_NETWORK_ID_EXIST(GET_INTERACT_WITH_SPAWNED_PROP_NET_ID(iSpawnedProp))
			IF NETWORK_HAS_CONTROL_OF_ENTITY(GET_INTERACT_WITH_SPAWNED_PROP(iSpawnedProp))
				DELETE_INTERACT_WITH_SPAWNED_PROP(iSpawnedProp)
				
			ELSE
				NETWORK_REQUEST_CONTROL_OF_ENTITY(GET_INTERACT_WITH_SPAWNED_PROP(iSpawnedProp))
				PRINTLN("[InteractWith_SpawnedProps] SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP | (1) Requesting control of spawned Interact-With prop ", iSpawnedProp)
				RETURN FALSE
			ENDIF
		ENDIF
	ELSE
		IF NETWORK_DOES_NETWORK_ID_EXIST(GET_INTERACT_WITH_SPAWNED_PROP_NET_ID(iSpawnedProp))
			// It already exists - we just need to make sure we have control of it before we continue
			IF NETWORK_HAS_CONTROL_OF_ENTITY(GET_INTERACT_WITH_SPAWNED_PROP(iSpawnedProp))
				PRINTLN("[InteractWith_SpawnedProps] SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP | Continuing with existing spawned prop ", iSpawnedProp)
				RETURN TRUE
				
			ELSE
				NETWORK_REQUEST_CONTROL_OF_ENTITY(GET_INTERACT_WITH_SPAWNED_PROP(iSpawnedProp))
				PRINTLN("[InteractWith_SpawnedProps] SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP | (2) Requesting control of spawned Interact-With prop ", iSpawnedProp)
				RETURN FALSE
			ENDIF
		ENDIF
	ENDIF
	
	BOOL bReadyToSetUp = FALSE
	BOOL bJustSpawned = FALSE
	MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp] = GET_EXISTING_PROP_TO_USE_AS_INTERACT_WITH_SPAWNED_PROP(sInteractWithParams, iSpawnedProp) // Fill the slot instantly if there's something to use
	
	IF bCreateProps
	AND NOT NETWORK_DOES_NETWORK_ID_EXIST(GET_INTERACT_WITH_SPAWNED_PROP_NET_ID(iSpawnedProp))
		REQUEST_MODEL(GET_MODEL_NAME_FOR_CURRENT_INTERACT_WITH_SPAWNED_PROP(sInteractWithParams, iSpawnedProp))
		
		IF bSpawnedANewProp
			// Already made a prop on this frame! Return FALSE here so we don't make the next one until next frame
			RETURN FALSE
		ENDIF
			
		IF HAS_MODEL_LOADED(GET_MODEL_NAME_FOR_CURRENT_INTERACT_WITH_SPAWNED_PROP(sInteractWithParams, iSpawnedProp))
			IF CAN_REGISTER_MISSION_OBJECTS(1)
				MC_RESERVE_NETWORK_MISSION_OBJECTS(1)
				
				// Spawn the prop underground (but not far enough to get cleaned up by Code) to prevent having remote players potentially see it for a frame or two before the animation kicks in
				VECTOR vSpawnPos = GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity)
				vSpawnPos.z = CLAMP(vSpawnPos.z - cfINTERACT_WITH__SPAWNED_PROP_UNDERGROUND_DISTANCE, -190.0, vSpawnPos.z)
				
				IF FMMC_CREATE_NET_OBJ(MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp], GET_MODEL_NAME_FOR_CURRENT_INTERACT_WITH_SPAWNED_PROP(sInteractWithParams, iSpawnedProp), vSpawnPos, FALSE, TRUE, TRUE, DEFAULT, DEFAULT, TRUE)
					PRINTLN("[InteractWith_SpawnedProps] SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP | Spawned prop ", iSpawnedProp, " for Interact-With has been created!")
					bReadyToSetUp = TRUE
					bJustSpawned = TRUE
					bSpawnedANewProp = TRUE
					MC_PlayerBD_1[iLocalPart].iInteractWith_NumSpawnedProps++
				ELSE
					PRINTLN("[InteractWith_SpawnedProps] SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP | Failed to FMMC_CREATE_NET_OBJ this frame for Spawned prop ", iSpawnedProp)
				ENDIF
			ELSE
				PRINTLN("[InteractWith_SpawnedProps] SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP | Unable to register mission object this frame for Spawned prop ", iSpawnedProp)
			ENDIF
		ENDIF
	ELSE
		bReadyToSetUp = TRUE
	ENDIF
	
	IF bReadyToSetUp
		NETWORK_INDEX niSpawnedProp = MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp]
		ENTITY_INDEX eiSpawnedProp = NET_TO_OBJ(niSpawnedProp)
		
		IF NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(niSpawnedProp)
			PRINTLN("[InteractWith_SpawnedProps] SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP | Initialising spawned prop ", iSpawnedProp, " for Interact-With")
			SET_ENTITY_COMPLETELY_DISABLE_COLLISION(eiSpawnedProp, FALSE)
			SET_ENTITY_DYNAMIC(eiSpawnedProp, FALSE)
			SET_NETWORK_ID_CAN_MIGRATE(niSpawnedProp, FALSE)
			SET_NETWORK_ID_CAN_BE_REASSIGNED(niSpawnedProp, TRUE)
			
			SET_ENTITY_ROTATION(eiSpawnedProp, GET_ENTITY_ROTATION(sInteractWithParams.oiInteractWithEntity))
			
			IF bJustSpawned
				SET_ENTITY_VISIBLE(eiSpawnedProp, FALSE) // Hide spawned props until the anim properly starts
			ENDIF
			
			IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__GLASS_CUTTING
				SWITCH iSpawnedProp
					CASE 1
						sGlassCuttingData.niPlacedGlassCutter = niSpawnedProp
						PRINTLN("[InteractWith_SpawnedProps][GlassCutting] SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP | Caching niPlacedGlassCutter now!")
					BREAK
				ENDSWITCH
			ENDIF
		ELSE
			PRINTLN("[InteractWith_SpawnedProps] SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP | We're ready to set up spawned prop ", iSpawnedProp, " but somehow niSpawnedProp doesn't exixt!")
			RETURN FALSE
		ENDIF
		
		RETURN TRUE
	ELSE
		PRINTLN("[InteractWith_SpawnedProps] SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP | Not ready to set up spawned prop ", iSpawnedProp, "!")
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC PROCESS_INTERACT_WITH_SPAWNED_PROP_INTERIOR_RETAIN(OBJECT_INDEX tempObj, OBJECT_INDEX oiSpawnedProp)
	INTERIOR_INSTANCE_INDEX iiInteriorAtSpawnedProp = GET_INTERIOR_FROM_ENTITY(tempObj)
	
	IF IS_VALID_INTERIOR(iiInteriorAtSpawnedProp)
	AND IS_INTERIOR_READY(iiInteriorAtSpawnedProp)
		INT iTargetRoomKey = GET_ROOM_KEY_FROM_ENTITY(tempObj)
		
		IF GET_INTERIOR_FROM_ENTITY(oiSpawnedProp) != iiInteriorAtSpawnedProp
		OR GET_ROOM_KEY_FROM_ENTITY(oiSpawnedProp) != iTargetRoomKey
			RETAIN_ENTITY_IN_INTERIOR(oiSpawnedProp, iiInteriorAtSpawnedProp)
			FORCE_ROOM_FOR_ENTITY(oiSpawnedProp, iiInteriorAtSpawnedProp, iTargetRoomKey)
			PRINTLN("[InteractWith_SpawnedProps] PROCESS_INTERACT_WITH_SPAWNED_PROP - Forcing spawned prop into interior: ", NATIVE_TO_INT(iiInteriorAtSpawnedProp), " / room: ", iTargetRoomKey)
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_INTERACT_WITH_SPAWNED_PROP_TAGS(INTERACT_WITH_PARAMS& sInteractWithParams, OBJECT_INDEX oiSpawnedProp)
	PROCESS_INTERACT_WITH_ANIMATED_PROP_TAGS(sInteractWithParams, oiSpawnedProp)
ENDPROC

FUNC FLOAT GET_INTERACT_WITH_HEIST_BAG_SWAP_PHASE(INTERACT_WITH_PARAMS& sInteractWithParams)

	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
			RETURN 0.02
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__GLASS_CUTTING
		CASE ciINTERACT_WITH_PRESET__ENTER_SAFE_COMBINATION_MINIGAME
		CASE ciINTERACT_WITH_PRESET__OPEN_SAFE_DOOR
		CASE ciINTERACT_WITH_PRESET__CUT_OUT_PAINTING
			RETURN 0.175
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__PLANT_THERMAL_CHARGE
			RETURN 0.075
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__PICK_UP_HDD
			RETURN 0.01
		BREAK
	ENDSWITCH
	
	RETURN 0.035
ENDFUNC

FUNC BOOL CAN_SWAP_OUT_INTERACT_WITH_HEIST_BAG_FOR_PROP_NOW(INTERACT_WITH_PARAMS& sInteractWithParams, FLOAT fPhase)
	IF IS_PLAYER_BLENDING_INTO_INTERACT_WITH(sInteractWithParams, fPhase, 1.25)
		PRINTLN("[InteractWith] CAN_SWAP_OUT_INTERACT_WITH_HEIST_BAG_FOR_PROP_NOW | Player's still blending!")
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
ENDFUNC

PROC PROCESS_INTERACT_WITH_HEIST_BAG(INTERACT_WITH_PARAMS& sInteractWithParams, INT iSpawnedProp, OBJECT_INDEX oiSpawnedProp, FLOAT fPhase)

	UNUSED_PARAMETER(iSpawnedProp)
	
	IF NOT IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__UsingHeistBag)
		IF fPhase >= GET_INTERACT_WITH_HEIST_BAG_SWAP_PHASE(sInteractWithParams)
		AND CAN_SWAP_OUT_INTERACT_WITH_HEIST_BAG_FOR_PROP_NOW(sInteractWithParams, fPhase)
		
			// We're using a fake version of the player's duffel bag in this Interact-With, so we'll hide their real bag now
			REMOVE_PLAYER_BAG()
			FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
			
			IF HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)
				// Make the fake bag visible now
				IF GET_ENTITY_ALPHA(oiSpawnedProp) < 255
					SET_ENTITY_ALPHA(oiSpawnedProp, 255, FALSE)
					BROADCAST_FMMC_INTERACT_WITH_EVENT(sInteractWithParams.iObjectiveObjectIndex, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, OBJ_TO_NET(oiSpawnedProp), TRUE, FALSE)
				ENDIF
				FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(oiSpawnedProp)
				
				SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__UsingHeistBag)
				PRINTLN("[InteractWith_Bags] INIT_INTERACT_WITH_SPAWNED_PROPS_AS_SYNC_SCENE_STARTS | Bag swap complete!")
				
			ELSE
				PRINTLN("[InteractWith_Bags] INIT_INTERACT_WITH_SPAWNED_PROPS_AS_SYNC_SCENE_STARTS | Waiting for HAVE_ALL_STREAMING_REQUESTS_COMPLETED!")
				
			ENDIF
		ELSE
			SET_ENTITY_ALPHA(oiSpawnedProp, 0, FALSE)
			SET_ENTITY_VISIBLE(oiSpawnedProp, TRUE)
			
		ENDIF
	ELSE
		PRELOAD_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
		
	ENDIF
ENDPROC

PROC PROCESS_INTERACT_WITH_SPAWNED_PROP(INTERACT_WITH_PARAMS& sInteractWithParams, INT iSpawnedProp)
	
	FLOAT fPhase
	FLOAT fHideBeforePhaseToUse = sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].fPropHideUntilPhase
	FLOAT fHideAfterPhaseToUse = sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].fPropHideAfterPhase
	
	IF NOT NETWORK_DOES_NETWORK_ID_EXIST(MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp])
		EXIT
	ENDIF
	
	OBJECT_INDEX oiSpawnedProp = GET_INTERACT_WITH_SPAWNED_PROP(iSpawnedProp)
	NETWORK_REQUEST_CONTROL_OF_ENTITY(oiSpawnedProp)
	
	IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(oiSpawnedProp)
		PRINTLN("[InteractWith_SpawnedProps] PROCESS_INTERACT_WITH_SPAWNED_PROP - I haven't got control of prop ", iSpawnedProp)
		EXIT
	ENDIF
	
	IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		PROCESS_INTERACT_WITH_SPAWNED_PROP_TAGS(sInteractWithParams, oiSpawnedProp)
		fPhase = GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
	ELSE
		fPhase = 0.0
	ENDIF
	
	PROCESS_INTERACT_WITH_SPAWNED_PROP_INTERIOR_RETAIN(sInteractWithParams.oiInteractWithEntity, oiSpawnedProp)
	
	// Process Heist Bag Visibility (Needs to appear a bit later than other props to make the swap smoother)
	IF GET_ENTITY_MODEL(oiSpawnedProp) = GET_INTERACT_WITH_BAG_MODEL_TO_USE()
		PROCESS_INTERACT_WITH_HEIST_BAG(sInteractWithParams, iSpawnedProp, oiSpawnedProp, fPhase)
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsInteractable)
	AND sInteractWithParams.iOngoingInteractionIndex > -1
		IF sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].bPersistent
		AND sOngoingInteractionVars[sInteractWithParams.iOngoingInteractionIndex].niInteractionSpawnedEntity = NULL
			sOngoingInteractionVars[sInteractWithParams.iOngoingInteractionIndex].niInteractionSpawnedEntity = MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp]
			PRINTLN("[InteractWith][Interactables][Interactable ", sInteractWithParams.iInteractableIndex, "] PROCESS_INTERACT_WITH_SPAWNED_PROP | Caching the niInteractionSpawnedEntity for Interactable ", sInteractWithParams.iInteractableIndex, " now!")
		ENDIF
	ENDIF

	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__PLANT_RADIO_OVERRIDE
			IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
				IF fPhase >= 0.41
					IF NETWORK_DOES_NETWORK_ID_EXIST(MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp])
						TRANSFER_SPAWNED_INTERACT_WITH_PROP_TO_PERSISTENT_PROP(sInteractWithParams, iSpawnedProp)
					ENDIF
				ELSE
					ATTACH_INTERACT_WITH_SPAWNED_PROP_TO_HAND(iSpawnedProp, (<<0.15, 0.0, 0.0>>), (<<0.0, 0.0, 0.0>>))
				ENDIF
			ENDIF
		BREAK

		CASE ciINTERACT_WITH_PRESET__SYNC_LOCK_PANEL
			IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
				IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__SYNCLOCK_LEFT
					ATTACH_INTERACT_WITH_SPAWNED_PROP_TO_HAND(iSpawnedProp, (<<0.170, 0.025, 0.030>>), (<<10.0, 80.0, 90.0>>), BONETAG_L_HAND)
					
				ELIF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__SYNCLOCK_RIGHT
					ATTACH_INTERACT_WITH_SPAWNED_PROP_TO_HAND(iSpawnedProp, (<<0.180, 0.025, -0.045>>), (<<6.0, 100.0, 90.0>>), BONETAG_R_HAND)
					
				ENDIF
				
				IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_EXIT_ANIMATION
					fHideAfterPhaseToUse = 0.4
				ENDIF
			ENDIF
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__USE_KEYCARD
			IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__USEKEYCARD_SYNCLOCKSTYLE_A
			OR sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__USEKEYCARD_SYNCLOCKSTYLE_B
			OR sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__USEKEYCARD_SYNCLOCKSTYLE_IAA
			OR sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__USEKEYCARD_SMALL_INSERT
			
				IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
					IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__USEKEYCARD_SYNCLOCKSTYLE_A
						ATTACH_INTERACT_WITH_SPAWNED_PROP_TO_HAND(iSpawnedProp, (<<0.180, 0.025, -0.0455>>), (<<-74.0, 184.6, 185.0>>), BONETAG_R_HAND)
					ELIF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__USEKEYCARD_SYNCLOCKSTYLE_B
						ATTACH_INTERACT_WITH_SPAWNED_PROP_TO_HAND(iSpawnedProp, (<<0.150, 0.025, -0.045>>), (<<40.0, 92.5, 85.3>>), BONETAG_R_HAND)
					ELIF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__USEKEYCARD_SYNCLOCKSTYLE_IAA
						ATTACH_INTERACT_WITH_SPAWNED_PROP_TO_HAND(iSpawnedProp, (<<0.165, 0.03, 0.035>>), (<<-188.835, 262.6, 273.0>>), BONETAG_L_HAND)
					ELIF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__USEKEYCARD_SMALL_INSERT
						IF IS_KEYCARD_PROP_VALID(sInteractWithParams)
							ATTACH_INTERACT_WITH_SPAWNED_PROP_TO_HAND(iSpawnedProp, GET_ATTACH_POSITION_OFFSET_FOR_KEYCARD_PROP(sInteractWithParams), GET_ATTACH_ROTATION_OFFSET_FOR_KEYCARD_PROP(sInteractWithParams), BONETAG_L_HAND)
						ELSE
							ATTACH_INTERACT_WITH_SPAWNED_PROP_TO_HAND(iSpawnedProp, (<<0.165, 0.03, 0.035>>), (<<-188.835, 262.6, 273.0>>), BONETAG_L_HAND)
						ENDIF
					ENDIF
					
					IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_EXIT_ANIMATION
						fHideAfterPhaseToUse = 0.4
					ENDIF
				ENDIF
			ENDIF
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__INTERROGATION
			ATTACH_INTERACT_WITH_SPAWNED_PROP_TO_HAND(iSpawnedProp, (<<0.035, -0.035, -0.010>>), (<<99.720, 168.120, 7.500>>), BONETAG_PH_R_HAND)
		BREAK
		
	ENDSWITCH
	
	IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		BOOL bShouldPropBeVisible = (fPhase >= fHideBeforePhaseToUse) AND (fPhase < fHideAfterPhaseToUse)
		
		IF IS_ENTITY_VISIBLE(oiSpawnedProp) != bShouldPropBeVisible
			SET_ENTITY_VISIBLE(oiSpawnedProp, bShouldPropBeVisible)
		ENDIF
	ENDIF
	
ENDPROC

FUNC ENTITY_INDEX FIND_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	MODEL_NAMES mnObjectModelName = GET_MODEL_FOR_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY(sInteractWithParams)
	ENTITY_INDEX eiEntity
	
	IF mnObjectModelName = GET_ENTITY_MODEL(sInteractWithParams.oiInteractWithEntity)
		PRINTLN("[InteractWith_SPAM][ObjVehIndex] FIND_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY | Using oiInteractWithEntity")
		eiEntity = sInteractWithParams.oiInteractWithEntity
	
	ELIF mnObjectModelName != DUMMY_MODEL_FOR_SCRIPT
	AND NOT IS_MODEL_A_VEHICLE(mnObjectModelName)
		PRINTLN("[InteractWith_SPAM][ObjVehIndex] FIND_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY | Grabbing vehicle using GET_CLOSEST_OBJECT_OF_TYPE")
		eiEntity = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), 40, mnObjectModelName, FALSE, FALSE, FALSE)
		
	ELSE
		
		IF DOES_ENTITY_EXIST(sInteractWithVars.viInteractWith_LinkedVehicle)
			PRINTLN("[InteractWith_SPAM][ObjVehIndex] FIND_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY | Grabbing vehicle from viInteractWith_LinkedVehicle")
			eiEntity = sInteractWithVars.viInteractWith_LinkedVehicle
		
		ELIF DOES_ENTITY_EXIST(sInteractWithVars.piInteractWith_LinkedPed)
			PRINTLN("[InteractWith_SPAM][ObjVehIndex] FIND_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY | Grabbing ped from piInteractWith_LinkedPed")
			eiEntity = sInteractWithVars.piInteractWith_LinkedPed
			
		ELIF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_LinkedDynoprop)
			PRINTLN("[InteractWith_SPAM][ObjVehIndex] FIND_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY | Grabbing dynoprop from oiInteractWith_LinkedDynoprop")
			eiEntity = sInteractWithVars.oiInteractWith_LinkedDynoprop
			
		ELIF iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex] > -1
			IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_1.sFMMC_SBD.niVehicle[iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex]])
			AND NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(MC_serverBD_1.sFMMC_SBD.niVehicle[iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex]])
				PRINTLN("[InteractWith_SPAM][ObjVehIndex] FIND_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY | Grabbing vehicle from iInteractObject_AttachedVehicle")
				eiEntity = NET_TO_ENT(MC_serverBD_1.sFMMC_SBD.niVehicle[iInteractObject_AttachedVehicle[sInteractWithParams.iNetworkedObjectIndex]])
			ENDIF
			
		ELSE
			PRINTLN("[InteractWith_SPAM][ObjVehIndex] FIND_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY | Looking for nearest ", FMMC_GET_MODEL_NAME_FOR_DEBUG(mnObjectModelName))
			eiEntity = GET_CLOSEST_VEHICLE(GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), 255, mnObjectModelName, VEHICLE_SEARCH_FLAG_RETURN_MISSION_VEHICLES)
		ENDIF
	ENDIF
	
	RETURN eiEntity
ENDFUNC

PROC SET_IW_OFFSET_ON_GROUND(ENTITY_INDEX eiAlignmentEntity, VECTOR& vOffset)

	VECTOR vAlignmentCoords = GET_ENTITY_COORDS(eiAlignmentEntity)
	VECTOR vPlayerCoords = GET_ENTITY_COORDS(LocalPlayerPed)
	
	FLOAT fVerticalDistanceBetweenPlayerAndAlignment = vPlayerCoords.z - vAlignmentCoords.z
	vOffset.z = fVerticalDistanceBetweenPlayerAndAlignment
	
ENDPROC

FUNC VECTOR GET_INTERACT_WITH_SYNC_SCENE_ALIGN_OBJ_OFFSET(INTERACT_WITH_PARAMS& sInteractWithParams, ENTITY_INDEX eiAlignmentEntity)
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_RADIO_OVERRIDE
		RETURN GET_ENTITY_FORWARD_VECTOR(eiAlignmentEntity) + <<0, 0, 1.0>>
	
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CLOTHES
		FLOAT fForwardSize = -1.25
		VECTOR vCrateCoords = GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity)
		VECTOR vPlayerCoords = GET_ENTITY_COORDS(LocalPlayerPed)
		VECTOR vDirectionFromPlayer = NORMALISE_VECTOR(vCrateCoords - vPlayerCoords)
		
		VECTOR vFinalOffset = (vDirectionFromPlayer * fForwardSize)
		SET_IW_OFFSET_ON_GROUND(eiAlignmentEntity, vFinalOffset)
		vFinalOffset.z -= 1.0 // Take away 1.0 from the Z due to the little ped coords offset
		RETURN vFinalOffset
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
		VECTOR vOffset = <<0,0,0>>
		VECTOR vVaultForward, vVaultRight, vVaultUp, vVaultPos
		GET_ENTITY_MATRIX(eiAlignmentEntity, vVaultForward, vVaultRight, vVaultUp, vVaultPos)
		
		vOffset += vVaultForward * 0.0
		vOffset += vVaultRight * 0.0
		vOffset += vVaultUp * 0.0

		RETURN vOffset
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
		VECTOR vOffset = <<0,0,0>>
		VECTOR vVaultForward, vVaultRight, vVaultUp, vVaultPos
		GET_ENTITY_MATRIX(eiAlignmentEntity, vVaultForward, vVaultRight, vVaultUp, vVaultPos)
		
		vOffset += vVaultForward * 0.0
		vOffset += vVaultRight * 0.225
		vOffset += vVaultUp * 0.0

		RETURN vOffset
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PUSH_DAILY_CASH_BUTTON
		VECTOR vOffset = <<0,0,0>>
		VECTOR vForward, vRight, vUp, vPos
		GET_ENTITY_MATRIX(eiAlignmentEntity, vForward, vRight, vUp, vPos)
		
		vOffset += vForward * -0.8
		vOffset.z -= 0.30
		
		vOffset -= vRight
		
		RETURN vOffset
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__HOLD_BUTTON
		VECTOR vOffset = <<0,0,0>>
		VECTOR vForward, vRight, vUp, vPos
		GET_ENTITY_MATRIX(eiAlignmentEntity, vForward, vRight, vUp, vPos)
		
		vOffset += vForward * -0.05
		
		RETURN vOffset
	
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__OPEN_VEHICLE_TRUNK
		VECTOR vOffset = <<0,0,0>>
		VECTOR vForward, vRight, vUp, vPos
		GET_ENTITY_MATRIX(eiAlignmentEntity, vForward, vRight, vUp, vPos)
		
		VECTOR vMin
		VECTOR vMax
		GET_MODEL_DIMENSIONS(GET_ENTITY_MODEL(eiAlignmentEntity), vMin, vMax)
		
		FLOAT fVehicleForwardLength = ABSF(vMin.y)
		FLOAT fExtraLength = 0.575
		vOffset += vForward * -(fVehicleForwardLength + fExtraLength)
		SET_IW_OFFSET_ON_GROUND(eiAlignmentEntity, vOffset)
		RETURN vOffset
	
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__INTERROGATION
		IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__INTERROGATION_GOLFCLUB
			FLOAT fForwardSize = -0.15
			VECTOR vGolferCoords = GET_ENTITY_COORDS(eiAlignmentEntity)
			VECTOR vPlayerCoords = GET_ENTITY_COORDS(LocalPlayerPed)
			VECTOR vDirectionFromPlayer = NORMALISE_VECTOR(vPlayerCoords - vGolferCoords)
			vDirectionFromPlayer.z = 0
			
			RETURN (vDirectionFromPlayer * fForwardSize)
		ENDIF
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__GRAB_FUSE
	
		FLOAT fForwardSize = -0.9
		
		VECTOR vEntityCoords = GET_ENTITY_COORDS(eiAlignmentEntity)
		VECTOR vPlayerCoords = GET_ENTITY_COORDS(LocalPlayerPed)
		VECTOR vDirectionFromPlayer = NORMALISE_VECTOR(vEntityCoords - vPlayerCoords)
		VECTOR vFinalOffset = vDirectionFromPlayer * fForwardSize
		
		SET_IW_OFFSET_ON_GROUND(eiAlignmentEntity, vFinalOffset)
		
		vFinalOffset.z -= 1.0 // Take away 1.0 from the Z due to the little ped coords offset
		
		RETURN vFinalOffset
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__BEAMHACK_IN_VEHICLE
		IF IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
			VEHICLE_SEAT vsSeat = GET_PED_VEHICLE_SEAT(LocalPlayerPed, GET_VEHICLE_PED_IS_IN(LocalPlayerPed)) 
			IF vsSeat = VS_BACK_RIGHT
			OR vsSeat = VS_EXTRA_RIGHT_1
			OR vsSeat = VS_EXTRA_RIGHT_2
			OR vsSeat = VS_EXTRA_RIGHT_3
				VECTOR vOffset = <<0,0,0>>
				
				vOffset.x += -0.157
				vOffset.y += -0.525
				
				RETURN vOffset
		
			ENDIF
		ENDIF
	ELSE
		#IF IS_DEBUG_BUILD
		IF bInteractWithDebug
		AND IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD5)
		AND IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD6)
			VECTOR vOffset = <<0,0,0>>
			VECTOR vForward, vRight, vUp, vPos
			GET_ENTITY_MATRIX(eiAlignmentEntity, vForward, vRight, vUp, vPos)
			
			vOffset += vForward * vRagPlacementVector.y
			vOffset += vRight * vRagPlacementVector.x
			vOffset += vUp * vRagPlacementVector.z
			
			RETURN vOffset
		ENDIF
		#ENDIF
	ENDIF
	
	RETURN <<0, 0, 0>>
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_CALCULATE_NEW_OFFSET_WITH_ALIGNMENT_ENTITY(INTERACT_WITH_PARAMS& sInteractWithParams)
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__CUT_OUT_PAINTING
			RETURN TRUE
		BREAK
	ENDSWITCH
	
	RETURN FALSE
ENDFUNC

FUNC VECTOR GET_INTERACT_WITH_SYNC_SCENE_COORDS(INTERACT_WITH_PARAMS& sInteractWithParams, STRING sDict, TEXT_LABEL_63 sAnim, BOOL bIncludeOffset = TRUE)
	
	UNUSED_PARAMETER(sDict)
	UNUSED_PARAMETER(sAnim)
	
	IF NOT IS_VECTOR_ZERO(sInteractWithVars.vInteractWith_CachedSyncScenePos)
		RETURN sInteractWithVars.vInteractWith_CachedSyncScenePos
	ENDIF
	
	ENTITY_INDEX eiCachedSceneAlignmentEntity = sInteractWithVars.eiInteractWith_CachedSceneAlignmentEntities[sInteractWithParams.iNetworkedObjectIndex]
	VECTOR vSceneCoords
	
	IF GET_MODEL_FOR_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY(sInteractWithParams) != DUMMY_MODEL_FOR_SCRIPT
		IF DOES_ENTITY_EXIST(eiCachedSceneAlignmentEntity)
			vSceneCoords = GET_ENTITY_COORDS(sInteractWithVars.eiInteractWith_CachedSceneAlignmentEntities[sInteractWithParams.iNetworkedObjectIndex], FALSE)
			
			IF SHOULD_INTERACT_WITH_CALCULATE_NEW_OFFSET_WITH_ALIGNMENT_ENTITY(sInteractWithParams)
				//This anim is aligned to the Interact-With object. We'll now ensure that the sync scene is correctly aligned to the Interact-With object
				VECTOR vIWObjAnimPos = GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity)
				VECTOR vIWObjOffset = <<0,0,0>>
				
				IF IS_INTERACT_WITH_OBJECT_ANIMATED()
					vIWObjAnimPos = GET_ANIM_INITIAL_OFFSET_POSITION(sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Enter, vSceneCoords, GET_ENTITY_ROTATION(eiCachedSceneAlignmentEntity), sInteractWithVars.fInteractWith_StartPhase)
					vIWObjOffset = vIWObjAnimPos - GET_ENTITY_COORDS(eiCachedSceneAlignmentEntity) // The difference in position between where the Interact-With object is now compared to where it will be as soon as the animation starts
				ENDIF
				
				IF NOT IS_VECTOR_ZERO(vIWObjOffset)
					#IF IS_DEBUG_BUILD
					IF bInteractWithDebug
						DRAW_DEBUG_CROSS(vSceneCoords, 1.0, 0, 0, 255, 125)
						DRAW_DEBUG_CROSS(vIWObjAnimPos, 1.0, 0, 255, 0, ROUND(GET_ANIMATED_SINE_VALUE(15.0) * 255))
						DRAW_DEBUG_LINE(vSceneCoords, vIWObjAnimPos, 0, 255, 0, ROUND(GET_ANIMATED_SINE_VALUE(15.0) * 255))
						DRAW_DEBUG_LINE(vSceneCoords, vSceneCoords - vIWObjOffset, 0, 0, 255, ROUND(GET_ANIMATED_SINE_VALUE(15.0) * 255))
						
						TEXT_LABEL_63 tlDebugTextG
						tlDebugTextG = "vIWObjAnimPos: "
						tlDebugTextG += FLOAT_TO_STRING(vIWObjAnimPos.x)
						tlDebugTextG += ", "
						tlDebugTextG += FLOAT_TO_STRING(vIWObjAnimPos.y)
						tlDebugTextG += ", "
						tlDebugTextG += FLOAT_TO_STRING(vIWObjAnimPos.z)
						DRAW_DEBUG_TEXT_2D(tlDebugTextG, <<0.5, 0.5, 0.5>>)
						
						tlDebugTextG = "vIWObjOffset: "
						tlDebugTextG += FLOAT_TO_STRING(vIWObjOffset.x)
						tlDebugTextG += ", "
						tlDebugTextG += FLOAT_TO_STRING(vIWObjOffset.y)
						tlDebugTextG += ", "
						tlDebugTextG += FLOAT_TO_STRING(vIWObjOffset.z)
						DRAW_DEBUG_TEXT_2D(tlDebugTextG, <<0.5, 0.4, 0.5>>)
					ENDIF
					#ENDIF
					
					#IF IS_DEBUG_BUILD
					IF sInteractWithVars.bInteractWith_ExtraDebug
						PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_SYNC_SCENE_COORDS | Taking away offset: ", vIWObjOffset)
					ENDIF
					#ENDIF
					
					vSceneCoords = vSceneCoords - vIWObjOffset
				ENDIF
			ENDIF
			
			#IF IS_DEBUG_BUILD
			IF sInteractWithVars.bInteractWith_ExtraDebug
				PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_SYNC_SCENE_COORDS | Found an object with this model: ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(eiCachedSceneAlignmentEntity)))
			ENDIF
			#ENDIF
		ELSE
			#IF IS_DEBUG_BUILD
			PRINTLN("[InteractWith] GET_INTERACT_WITH_SYNC_SCENE_COORDS | Couldn't find object to use for sync scene! Model we were looking for was: ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(eiCachedSceneAlignmentEntity)))
			#ENDIF
		ENDIF
	ELIF DOES_INTERACT_WITH_PRESET_ATTACH_SCENE_TO_ENTITY(sInteractWithParams.iInteractWith_AnimPreset)
		vSceneCoords = <<0,0,0>>
	ELSE	
		
		BOOL bBlockGrounding = FALSE
		
		IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_CASINO_TUNNEL_EXPLOSIVE
			vSceneCoords = <<2497.708, -312.771, -71.47>>
		
		ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CUTSCENE_LEAD_OUT
			SWITCH sInteractWithParams.iInteractWith_AltAnimSet
				CASE ciIW_ALTANIMSET__CUTSCENELEADOUT_FRANKLINANDLAMAR
					vSceneCoords = <<-840.799000, -227.500000, 36.259000>>
				BREAK
			ENDSWITCH
			
		ELSE
			IF sInteractWithParams.iAttachedPedIndex > -1
				// Align to the attached ped
				IF DOES_ENTITY_EXIST(sInteractWithVars.piInteractWith_LinkedPed)
					IF SHOULD_INTERACT_WITH_BE_POSITIONED_AT_ATTACHED_PED_TORSO(sInteractWithParams)
					AND WAS_PED_SKELETON_UPDATED(sInteractWithVars.piInteractWith_LinkedPed)
						vSceneCoords = GET_PED_BONE_COORDS(sInteractWithVars.piInteractWith_LinkedPed, BONETAG_SPINE3, <<0,0,0>>)
						
						#IF IS_DEBUG_BUILD
						IF sInteractWithVars.bInteractWith_ExtraDebug
							PRINTLN("[InteractWith][InteractWith_LinkedPeds] GET_INTERACT_WITH_SYNC_SCENE_COORDS | Attaching scene to sInteractWithVars.piInteractWith_LinkedPed's torso!")
						ENDIF
						#ENDIF
					ELSE
						vSceneCoords = GET_ENTITY_COORDS(sInteractWithVars.piInteractWith_LinkedPed, FALSE)
						
						#IF IS_DEBUG_BUILD
						IF sInteractWithVars.bInteractWith_ExtraDebug
							PRINTLN("[InteractWith][InteractWith_LinkedPeds] GET_INTERACT_WITH_SYNC_SCENE_COORDS | Attaching scene to sInteractWithVars.piInteractWith_LinkedPed!")
						ENDIF
						#ENDIF
					ENDIF
				ELSE
					PRINTLN("[InteractWith][InteractWith_LinkedPeds] GET_INTERACT_WITH_SYNC_SCENE_COORDS | sInteractWithVars.piInteractWith_LinkedPed doesn't exist!")
					
				ENDIF
			
			ELIF sInteractWithParams.iAttachedDynopropIndex > -1
				// Align to the attached dynoprop
				IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_LinkedDynoprop)
					vSceneCoords = GET_ENTITY_COORDS(sInteractWithVars.oiInteractWith_LinkedDynoprop, FALSE)
					bBlockGrounding = TRUE
					
					#IF IS_DEBUG_BUILD
					IF sInteractWithVars.bInteractWith_ExtraDebug
						PRINTLN("[InteractWith][InteractWith_LinkedDynoprops] GET_INTERACT_WITH_SYNC_SCENE_COORDS | Attaching scene to sInteractWithVars.oiInteractWith_LinkedDynoprop!")
					ENDIF
					#ENDIF
				ELSE
					PRINTLN("[InteractWith][InteractWith_LinkedDynoprops] GET_INTERACT_WITH_SYNC_SCENE_COORDS | sInteractWithVars.oiInteractWith_LinkedDynoprop doesn't exist!")
				ENDIF
			ELIF sInteractWithParams.iAttachedVehicleIndex > -1
				// Align to the attached vehicle
				IF DOES_ENTITY_EXIST(sInteractWithVars.viInteractWith_LinkedVehicle)
					vSceneCoords = GET_ENTITY_COORDS(sInteractWithVars.viInteractWith_LinkedVehicle, FALSE)
					bBlockGrounding = TRUE
					
					#IF IS_DEBUG_BUILD
					IF sInteractWithVars.bInteractWith_ExtraDebug
						PRINTLN("[InteractWith][InteractWith_LinkedVehicle] GET_INTERACT_WITH_SYNC_SCENE_COORDS | Attaching scene to sInteractWithVars.viInteractWith_LinkedVehicle!")
					ENDIF
					#ENDIF
				ELSE
					PRINTLN("[InteractWith][InteractWith_LinkedVehicle] GET_INTERACT_WITH_SYNC_SCENE_COORDS | sInteractWithVars.viInteractWith_LinkedVehicle doesn't exist!")
				ENDIF	
				
			ELIF sInteractWithParams.iAttachedObjectIndex > -1
			
				// Align to the attached object
				IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_AttachedObject)
					vSceneCoords = GET_ENTITY_COORDS(sInteractWithVars.oiInteractWith_AttachedObject, FALSE)
					bBlockGrounding = TRUE
					
					#IF IS_DEBUG_BUILD
					IF sInteractWithVars.bInteractWith_ExtraDebug
						PRINTLN("[InteractWith][InteractWith_LinkedDynoprops] GET_INTERACT_WITH_SYNC_SCENE_COORDS | Attaching scene to sInteractWithVars.oiInteractWith_AttachedObject!")
					ENDIF
					#ENDIF
				ELSE
					PRINTLN("[InteractWith][InteractWith_LinkedDynoprops] GET_INTERACT_WITH_SYNC_SCENE_COORDS | sInteractWithVars.oiInteractWith_AttachedObject doesn't exist!")
				ENDIF
			
			ELSE
				// Align to the player
				IF DOES_ENTITY_EXIST(LocalPlayerPed)
					vSceneCoords = GET_ENTITY_COORDS(LocalPlayerPed, FALSE)
				ENDIF
			ENDIF
			
			FLOAT fGroundZ = 0
			IF NOT bBlockGrounding
				// Ground the scene
				GET_GROUND_Z_FOR_3D_COORD(vSceneCoords, fGroundZ)
				
				IF ABSF(vSceneCoords.z - fGroundZ) < 5.0
					vSceneCoords.z = fGroundZ
				ELSE
					PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_SYNC_SCENE_COORDS | Grounding the anim moved it too far!")
				ENDIF
			ENDIF
			
			#IF IS_DEBUG_BUILD
			IF sInteractWithVars.bInteractWith_ExtraDebug
				PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_SYNC_SCENE_COORDS | ", vSceneCoords, " / ", fGroundZ, " / Dict: ", sDict, " / Anim: ", sAnim)
			ENDIF
			#ENDIF
		ENDIF
	ENDIF
	
	IF bIncludeOffset
		vSceneCoords += GET_INTERACT_WITH_SYNC_SCENE_ALIGN_OBJ_OFFSET(sInteractWithParams, eiCachedSceneAlignmentEntity)
	ENDIF
	
	#IF IS_DEBUG_BUILD
	IF sInteractWithVars.bInteractWith_ExtraDebug
		PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_SYNC_SCENE_COORDS | Returning " , vSceneCoords)
	ENDIF
	
	IF bInteractWithDebug
	AND IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD5)
		DRAW_DEBUG_CROSS(vSceneCoords, 1.0, 255, 255, 255)
	ENDIF
	#ENDIF
	
	RETURN vSceneCoords
ENDFUNC

FUNC VECTOR GET_INTERACT_WITH_SYNC_SCENE_ALIGN_OBJ_ROTATION_OFFSET(INTERACT_WITH_PARAMS& sInteractWithParams)
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
			RETURN <<0.0, 3.250, 0.0>>
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__PICK_UP_GUN
			SWITCH sInteractWithParams.iInteractWith_AltAnimSet
				CASE ciIW_ALTANIMSET__PICKUPGUN_SHOTGUN
					RETURN <<0.0, 0.0, 180.0>>
				BREAK
			ENDSWITCH
		BREAK
	ENDSWITCH
	
	#IF IS_DEBUG_BUILD
	IF IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD5)
	AND IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD6)
		RETURN vRagRotationVector
	ENDIF
	#ENDIF
	
	RETURN <<0.0, 0.0, 0.0>>
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_ORIENTATION_BE_FLATTENED(INTERACT_WITH_PARAMS& sInteractWithParams)
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__PICK_UP_GUN
		CASE ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
		CASE ciINTERACT_WITH_PRESET__GRAB_FUSE
			RETURN TRUE
		BREAK
	ENDSWITCH
	
	RETURN FALSE
ENDFUNC

FUNC VECTOR GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION(INTERACT_WITH_PARAMS& sInteractWithParams, STRING sDict, TEXT_LABEL_63 sAnim)
	VECTOR vSceneOrientation
	
	UNUSED_PARAMETER(sDict)
	UNUSED_PARAMETER(sAnim)
	
	IF NOT IS_VECTOR_ZERO(sInteractWithVars.vInteractWith_CachedSyncSceneRot)
		RETURN sInteractWithVars.vInteractWith_CachedSyncSceneRot
	ENDIF
	
	ENTITY_INDEX eiCachedSceneAlignmentEntity = sInteractWithVars.eiInteractWith_CachedSceneAlignmentEntities[sInteractWithParams.iNetworkedObjectIndex]
	
	IF GET_MODEL_FOR_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY(sInteractWithParams) != DUMMY_MODEL_FOR_SCRIPT
	AND NOT SHOULD_INTERACT_WITH_SYNC_SCENE_BE_ALIGNED_BASED_ON_PLAYER_POSITION(sInteractWithParams, TRUE)
		IF DOES_ENTITY_EXIST(eiCachedSceneAlignmentEntity)
			vSceneOrientation = GET_ENTITY_ROTATION(eiCachedSceneAlignmentEntity)
			vSceneOrientation += GET_INTERACT_WITH_SYNC_SCENE_ALIGN_OBJ_ROTATION_OFFSET(sInteractWithParams)
			
			VECTOR vSceneCoords = GET_INTERACT_WITH_SYNC_SCENE_COORDS(sInteractWithParams, sDict, sAnim)
			
			IF SHOULD_INTERACT_WITH_CALCULATE_NEW_OFFSET_WITH_ALIGNMENT_ENTITY(sInteractWithParams)
			
				// This anim is aligned to the Interact-With object. We'll now ensure that the sync scene is correctly aligned to the Interact-With object
				VECTOR vIWObjAnimRot = GET_ANIM_INITIAL_OFFSET_ROTATION(sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sInteractWithEntityAnims.sIW_Enter, vSceneCoords, vSceneOrientation, sInteractWithVars.fInteractWith_StartPhase)
				VECTOR vIWObjRotOffset = vIWObjAnimRot - GET_ENTITY_ROTATION(eiCachedSceneAlignmentEntity) // This is the difference in rotation between where the entity is now compared to where it'll be when the animation starts
				
				IF NOT IS_VECTOR_ZERO(vIWObjRotOffset)
					#IF IS_DEBUG_BUILD
					IF bInteractWithDebug
						TEXT_LABEL_63 tlDebugText
						tlDebugText = "Rot Offset || X: "
						tlDebugText += FLOAT_TO_STRING(vIWObjRotOffset.x)
						tlDebugText += " || Y: "
						tlDebugText += FLOAT_TO_STRING(vIWObjRotOffset.y)
						tlDebugText += " || Z: "
						tlDebugText += FLOAT_TO_STRING(vIWObjRotOffset.z)
						DRAW_DEBUG_TEXT(tlDebugText, vSceneCoords)
					ENDIF
					#ENDIF
					
					#IF IS_DEBUG_BUILD
					IF sInteractWithVars.bInteractWith_ExtraDebug
					AND sInteractWithVars.eInteractWith_CurrentState != IW_STATE_IDLE
						PRINTLN("[InteractWith] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | Subtracting offset from orientation: ", vIWObjRotOffset)
					ENDIF
					#ENDIF
					
					vSceneOrientation = vSceneOrientation - vIWObjRotOffset
				ENDIF
			ENDIF
			
			#IF IS_DEBUG_BUILD
			IF sInteractWithVars.bInteractWith_ExtraDebug
				PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | Found an object with this model: ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(eiCachedSceneAlignmentEntity)))
			ENDIF
			#ENDIF
		ELSE
			#IF IS_DEBUG_BUILD
			PRINTLN("[InteractWith] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | Couldn't find object to use for sync scene! Model we were looking for was: ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_MODEL_FOR_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY(sInteractWithParams)))
			#ENDIF
		ENDIF
		
		IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_RADIO_OVERRIDE
			VECTOR vVec = -GET_ENTITY_FORWARD_VECTOR(sInteractWithParams.oiInteractWithEntity)
			FLOAT fHeading = GET_HEADING_FROM_VECTOR_2D(vVec.x, vVec.y)
			vSceneOrientation = <<0, 0, fHeading>>
			PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | ciINTERACT_WITH_PRESET__PLANT_RADIO_OVERRIDE | Setting vSceneOrientation to ", vSceneOrientation)
		
		ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
			vSceneOrientation -= <<0, 0, 90>>
			
		ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
			vSceneOrientation -= <<0, 0, 90>>

		ENDIF		
	ELIF DOES_INTERACT_WITH_PRESET_ATTACH_SCENE_TO_ENTITY(sInteractWithParams.iInteractWith_AnimPreset)
		vSceneOrientation = <<0,0,0>>
	ELIF SHOULD_INTERACT_WITH_SYNC_SCENE_BE_ALIGNED_BASED_ON_PLAYER_POSITION(sInteractWithParams, TRUE)
		
		FLOAT fHeading
		VECTOR vDirection = (GET_INTERACT_WITH_SYNC_SCENE_COORDS(sInteractWithParams, sDict, sAnim, SHOULD_INTERACT_WITH_SYNC_SCENE_BE_ALIGNMENT_INCLUDE_OFFSET_FOR_ROTATION(sInteractWithParams)) - GET_ENTITY_COORDS(LocalPlayerPed, FALSE))
		vDirection.z = 0.0
		VECTOR vVec = NORMALISE_VECTOR(vDirection)
		fHeading = GET_HEADING_FROM_VECTOR_2D(vVec.x, vVec.y)
		
		IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DIG_SAND_PILE
			fHeading += 180.0
			
		ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__INTERROGATION
		AND sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__INTERROGATION_GOLFCLUB
			fHeading += 195.0
		
		ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__SEARCH_BODY_ON_FLOOR
			fHeading -= 270.0
			
		ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__GRAB_FUSE
		AND sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__GRAB_FUSE_LOW
			fHeading += 180
			
		ENDIF
		
		vSceneOrientation = <<0, 0, fHeading>>
		
	ELSE
		IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_CASINO_TUNNEL_EXPLOSIVE
			vSceneOrientation = <<0.0, 0.0, 0.0>>
		
		ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CUTSCENE_LEAD_OUT
			SWITCH sInteractWithParams.iInteractWith_AltAnimSet
				CASE ciIW_ALTANIMSET__CUTSCENELEADOUT_FRANKLINANDLAMAR
					vSceneOrientation = <<0.0, 0.0, 0.0>>
				BREAK
			ENDSWITCH
		ELSE		
			IF sInteractWithParams.iAttachedPedIndex > -1
				// Align to the attached ped
				IF DOES_ENTITY_EXIST(sInteractWithVars.piInteractWith_LinkedPed)
					vSceneOrientation = GET_ENTITY_ROTATION(sInteractWithVars.piInteractWith_LinkedPed)
					vSceneOrientation.x = 0.0
					vSceneOrientation.y = 0.0
					
					IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PICK_UP_INJURED_PED
					AND sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__PICKUPPED_JOHNNYGUNZ
						vSceneOrientation = GET_ENTITY_ROTATION(sInteractWithVars.piInteractWith_LinkedPed)
						vSceneOrientation.z += 120.0
					ENDIF
					
					PRINTLN("[InteractWith][InteractWith_LinkedPeds] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | sInteractWithVars.piInteractWith_LinkedPed is ped ", sInteractWithParams.iAttachedPedIndex, " / vSceneOrientation: ", vSceneOrientation)
				ELSE
					PRINTLN("[InteractWith][InteractWith_LinkedPeds] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | sInteractWithVars.piInteractWith_LinkedPed doesn't exist!")
				ENDIF
				
			ELIF sInteractWithParams.iAttachedDynopropIndex > -1
				// Align to the attached dynoprop
				IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_LinkedDynoprop)
					vSceneOrientation = GET_ENTITY_ROTATION(sInteractWithVars.oiInteractWith_LinkedDynoprop)
					PRINTLN("[interactWith][InteractWith_LinkedDynoprops] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | sInteractWithVars.oiInteractWith_LinkedDynoprop is dynoprop ", sInteractWithParams.iAttachedDynopropIndex)
				ELSE
					PRINTLN("[InteractWith][InteractWith_LinkedDynoprops] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | sInteractWithVars.oiInteractWith_LinkedDynoprop doesn't exist!")
				ENDIF
				
			ELIF sInteractWithParams.iAttachedVehicleIndex > -1
				// Align to the attached vehicle
				IF DOES_ENTITY_EXIST(sInteractWithVars.viInteractWith_LinkedVehicle)
					vSceneOrientation = GET_ENTITY_ROTATION(sInteractWithVars.viInteractWith_LinkedVehicle)
					PRINTLN("[interactWith][InteractWith_LinkedVehicle] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | sInteractWithVars.viInteractWith_LinkedVehicle is vehicle ", sInteractWithParams.iAttachedVehicleIndex)
				ELSE
					PRINTLN("[InteractWith][InteractWith_LinkedVehicle] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | sInteractWithVars.viInteractWith_LinkedVehicle doesn't exist!")	
				ENDIF
				
			ELIF sInteractWithParams.iAttachedObjectIndex > -1
				// Align to the attached object
				IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_AttachedObject)
					vSceneOrientation = GET_ENTITY_ROTATION(sInteractWithVars.oiInteractWith_AttachedObject)
					PRINTLN("[interactWith][InteractWith_LinkedDynoprops] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | sInteractWithVars.oiInteractWith_AttachedObject is Object ", sInteractWithParams.iAttachedObjectIndex)
				ELSE
					PRINTLN("[InteractWith][InteractWith_LinkedDynoprops] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | sInteractWithVars.oiInteractWith_AttachedObject doesn't exist!")
				ENDIF
				
			ELSE
			
				// Align to the player
				vSceneOrientation = <<0, 0, GET_ENTITY_HEADING(LocalPlayerPed)>>
				
			ENDIF
		ENDIF
	ENDIF
	
	IF SHOULD_INTERACT_WITH_ORIENTATION_BE_FLATTENED(sInteractWithParams)
		vSceneOrientation = <<0.0, 0.0, vSceneOrientation.z>>
	ENDIF
		
	#IF IS_DEBUG_BUILD
	IF sInteractWithVars.bInteractWith_ExtraDebug
	AND sInteractWithVars.eInteractWith_CurrentState != IW_STATE_IDLE
		PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION | Returning: ", vSceneOrientation)
	ENDIF
	#ENDIF
	
	RETURN vSceneOrientation	
ENDFUNC

FUNC BOOL ADD_INTERACT_WITH_ENTITY_TO_INTERACT_WITH_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams, FLOAT fBlendInRate = 3.0, FLOAT fBlendOutRate = REALLY_SLOW_BLEND_OUT)
	
	TEXT_LABEL_63 tlInteractWithEntityAnimName = GET_CURRENT_INTERACT_WITH_ANIM_NAME(sInteractWithVars.sIWAnims.sInteractWithEntityAnims)
	
	IF DOES_ENTITY_EXIST(sInteractWithParams.oiInteractWithEntity)
	AND NOT IS_STRING_NULL_OR_EMPTY(tlInteractWithEntityAnimName)
		PRINTLN("[InteractWith] ADD_INTERACT_WITH_ENTITY_TO_INTERACT_WITH_SYNC_SCENE | Interact-With entity added to sync-scene with anim: ", tlInteractWithEntityAnimName)
		SYNCED_SCENE_PLAYBACK_FLAGS eFlags = (SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_DONT_INTERRUPT)
		
		IF SHOULD_INTERACT_WITH_OBJECT_GET_RESET_IF_ANIM_ENDS_EARLY(sInteractWithParams)
			eFlags = (eFlags | SYNCED_SCENE_NET_ON_EARLY_NON_PED_STOP_RETURN_TO_START)
		ENDIF
		
		NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(sInteractWithParams.oiInteractWithEntity, MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, GET_CURRENT_INTERACT_WITH_DICT(), tlInteractWithEntityAnimName, fBlendInRate, fBlendOutRate, eFlags)
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC BOOL ADD_INTERACT_WITH_LINKED_VEHICLE_TO_INTERACT_WITH_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams, FLOAT fBlendInRate = 3.0, FLOAT fBlendOutRate = REALLY_SLOW_BLEND_OUT)
	
	UNUSED_PARAMETER(sInteractWithParams)
	TEXT_LABEL_63 tlInteractWithEntityAnimName = GET_CURRENT_INTERACT_WITH_ANIM_NAME(sInteractWithVars.sIWAnims.sInteractWithLinkedVehicleAnims)
	
	IF DOES_INTERACT_WITH_PRESET_ATTACH_SCENE_TO_ENTITY(sInteractWithParams.iInteractWith_AnimPreset)
		IF DOES_ENTITY_EXIST(sInteractWithVars.viInteractWith_LinkedVehicle)
			PRINTLN("[InteractWith][InteractWith_LinkedVehicle] ADD_INTERACT_WITH_LINKED_VEHICLE_TO_INTERACT_WITH_SYNC_SCENE | Scene attached to Interact-With linked vehicle")
			NETWORK_ATTACH_SYNCHRONISED_SCENE_TO_ENTITY(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, sInteractWithVars.viInteractWith_LinkedVehicle, GET_ENTITY_BONE_INDEX_BY_NAME(sInteractWithVars.viInteractWith_LinkedVehicle, "chassis_dummy"))
		ENDIF
	ENDIF
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.viInteractWith_LinkedVehicle)
	AND NOT IS_STRING_NULL_OR_EMPTY(tlInteractWithEntityAnimName)
		PRINTLN("[InteractWith][InteractWith_LinkedVehicle] ADD_INTERACT_WITH_LINKED_VEHICLE_TO_INTERACT_WITH_SYNC_SCENE | Interact-With linked vehicle added to sync-scene with anim: ", tlInteractWithEntityAnimName)
		NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(sInteractWithVars.viInteractWith_LinkedVehicle, MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, GET_CURRENT_INTERACT_WITH_DICT(), tlInteractWithEntityAnimName, fBlendInRate, fBlendOutRate, (SYNCED_SCENE_NET_ON_EARLY_NON_PED_STOP_RETURN_TO_START | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_DONT_INTERRUPT))
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC BOOL ADD_INTERACT_WITH_LINKED_PED_TO_INTERACT_WITH_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams, FLOAT fBlendInRate = 3.0, FLOAT fBlendOutRate = REALLY_SLOW_BLEND_OUT)
	
	UNUSED_PARAMETER(sInteractWithParams)
	TEXT_LABEL_63 tlInteractWithEntityAnimName = GET_CURRENT_INTERACT_WITH_ANIM_NAME(sInteractWithVars.sIWAnims.sInteractWithLinkedPedAnims)
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.piInteractWith_LinkedPed)
	AND NOT IS_STRING_NULL_OR_EMPTY(tlInteractWithEntityAnimName)
	
		IF SHOULD_INTERACT_WITH_ATTACHED_PED_LOSE_COLLISION_DURING_ANIM(sInteractWithParams)
			PRINTLN("[InteractWith_LinkedPeds] ADD_INTERACT_WITH_LINKED_PED_TO_INTERACT_WITH_SYNC_SCENE | Disabling linked ped collision now")
			SET_ENTITY_COMPLETELY_DISABLE_COLLISION(sInteractWithVars.piInteractWith_LinkedPed, TRUE)
			SET_ENTITY_DYNAMIC(sInteractWithVars.piInteractWith_LinkedPed, TRUE)
		ENDIF
			
		PRINTLN("[InteractWith][InteractWith_LinkedPeds] ADD_INTERACT_WITH_LINKED_PED_TO_INTERACT_WITH_SYNC_SCENE | Interact-With linked ped added to sync-scene with anim: ", tlInteractWithEntityAnimName)
		NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE_WITH_IK(sInteractWithVars.piInteractWith_LinkedPed, MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, GET_CURRENT_INTERACT_WITH_DICT(), tlInteractWithEntityAnimName, fBlendInRate, fBlendOutRate, (SYNCED_SCENE_NET_ON_EARLY_NON_PED_STOP_RETURN_TO_START | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_DONT_INTERRUPT), DEFAULT, fBlendInRate, GET_INTERACT_WITH_SYNC_SCENE_IK_FLAGS())
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC BOOL ADD_INTERACT_WITH_LINKED_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams, FLOAT fBlendInRate = 3.0, FLOAT fBlendOutRate = REALLY_SLOW_BLEND_OUT)
	
	UNUSED_PARAMETER(sInteractWithParams)
	
	TEXT_LABEL_63 tlInteractWithEntityAnimName = GET_CURRENT_INTERACT_WITH_ANIM_NAME(sInteractWithVars.sIWAnims.sInteractWithLinkedDynopropAnims)
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_LinkedDynoprop)
	AND NOT IS_STRING_NULL_OR_EMPTY(tlInteractWithEntityAnimName)
		IF IS_ENTITY_ATTACHED(sInteractWithVars.oiInteractWith_LinkedDynoprop)
			PRINTLN("[InteractWith_LinkedDynoprops] ADD_INTERACT_WITH_LINKED_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE | Detaching linked dynoprop this frame: ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(sInteractWithVars.oiInteractWith_LinkedDynoprop)))
			
			DETACH_ENTITY(sInteractWithVars.oiInteractWith_LinkedDynoprop, FALSE)
			FREEZE_ENTITY_POSITION(sInteractWithVars.oiInteractWith_LinkedDynoprop, TRUE)
			RETURN FALSE
		ENDIF
			
		PRINTLN("[InteractWith][InteractWith_LinkedDynoprops] ADD_INTERACT_WITH_LINKED_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE | Interact-With linked dynoprop added to sync-scene with anim: ", tlInteractWithEntityAnimName)
		NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(sInteractWithVars.oiInteractWith_LinkedDynoprop, MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, GET_CURRENT_INTERACT_WITH_DICT(), tlInteractWithEntityAnimName, fBlendInRate, fBlendOutRate, (SYNCED_SCENE_NET_ON_EARLY_NON_PED_STOP_RETURN_TO_START | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_DONT_INTERRUPT))
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC BOOL ADD_INTERACT_WITH_LINKED_OBJECT_TO_INTERACT_WITH_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams, INT iLinkedObjectIndex, FLOAT fBlendInRate = 3.0, FLOAT fBlendOutRate = REALLY_SLOW_BLEND_OUT)

	UNUSED_PARAMETER(sInteractWithParams)
	
	TEXT_LABEL_63 tlInteractWithEntityAnimName = GET_CURRENT_INTERACT_WITH_ANIM_NAME(sInteractWithVars.sIWAnims.sLinkedObjectAnims[iLinkedObjectIndex])
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex])
	AND NOT IS_STRING_NULL_OR_EMPTY(tlInteractWithEntityAnimName)
		IF IS_ENTITY_ATTACHED(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex])
			PRINTLN("[InteractWith][InteractWith_LinkedObjects ", iLinkedObjectIndex, "] ADD_INTERACT_WITH_LINKED_OBJECT_TO_INTERACT_WITH_SYNC_SCENE | Detaching linked object this frame: ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex])))
			
			DETACH_ENTITY(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex], FALSE)
			FREEZE_ENTITY_POSITION(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex], TRUE)
			
			RETURN FALSE
		ENDIF
			
		PRINTLN("[InteractWith][InteractWith_LinkedObjects ", iLinkedObjectIndex, "] ADD_INTERACT_WITH_LINKED_OBJECT_TO_INTERACT_WITH_SYNC_SCENE | Interact-With linked object added to sync-scene with anim: ", tlInteractWithEntityAnimName)
		NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(sInteractWithVars.oiInteractWith_LinkedObjects[iLinkedObjectIndex], MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, GET_CURRENT_INTERACT_WITH_DICT(), tlInteractWithEntityAnimName, fBlendInRate, fBlendOutRate, (SYNCED_SCENE_NET_ON_EARLY_NON_PED_STOP_RETURN_TO_START | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_DONT_INTERRUPT))
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC OBJECT_INDEX FIND_NEARBY_DYNOPROP_FOR_INTERACT_WITH(INTERACT_WITH_PARAMS& sInteractWithParams, INTERACT_WITH_ANIM_ENTITY_INFO& sNearbyDynopropAnims)

	INT iDynoprop
	FOR iDynoprop = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfDynoProps - 1
		IF g_FMMC_STRUCT_ENTITIES.sPlacedDynoProp[iDynoprop].mn != sNearbyDynopropAnims.mnIW_ModelName
			// This dynoprop isn't the model we're looking for
			RELOOP
		ENDIF
		
		FLOAT fDistanceAllowed = 10.0
		IF VDIST2(GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity)) < POW(fDistanceAllowed, 2.0)
			PRINTLN("[InteractWith_NearbyDynoprops] FIND_NEARBY_DYNOPROP_FOR_INTERACT_WITH | Using dynoprop ", iDynoprop)
			RETURN NET_TO_OBJ(GET_DYNOPROP_NET_ID(iDynoprop))
		ENDIF
	ENDFOR
	
	RETURN NULL
ENDFUNC

FUNC BOOL ADD_NEARBY_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE(INT iDynoProp, INTERACT_WITH_PARAMS& sInteractWithParams, INTERACT_WITH_ANIM_ENTITY_INFO& sNearbyDynopropAnims, FLOAT fBlendInRate = 3.0, FLOAT fBlendOutRate = REALLY_SLOW_BLEND_OUT)
	
	TEXT_LABEL_63 tlAnimForNearbyDynoprop = GET_CURRENT_INTERACT_WITH_ANIM_NAME(sNearbyDynopropAnims)
	
	IF sNearbyDynopropAnims.mnIW_ModelName = DUMMY_MODEL_FOR_SCRIPT
	OR IS_STRING_NULL_OR_EMPTY(tlAnimForNearbyDynoprop)
		RETURN TRUE
	ENDIF
	
	OBJECT_INDEX oiNearbyDynoprop
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[iDynoProp])
		PRINTLN("[InteractWith_NearbyDynoprops] ADD_NEARBY_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE | Using cached dynoprop from oiInteractWith_NearbyDynopropsUsed!")
		oiNearbyDynoprop = sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[iDynoProp]
	ELSE
		PRINTLN("[InteractWith_NearbyDynoprops] ADD_NEARBY_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE | Finding dynoprop to use!")
		oiNearbyDynoprop = FIND_NEARBY_DYNOPROP_FOR_INTERACT_WITH(sInteractWithParams, sNearbyDynopropAnims)
	ENDIF

	IF DOES_ENTITY_EXIST(oiNearbyDynoprop)
		IF NETWORK_HAS_CONTROL_OF_ENTITY(oiNearbyDynoprop)
			#IF IS_DEBUG_BUILD
			PRINTLN("[InteractWith_NearbyDynoprops] ADD_NEARBY_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE | Nearby dynoprop ", FMMC_GET_MODEL_NAME_FOR_DEBUG(sNearbyDynopropAnims.mnIW_ModelName), " added to sync-scene with anim: ", tlAnimForNearbyDynoprop)
			#ENDIF
			
			IF IS_ENTITY_ATTACHED(oiNearbyDynoprop)
				PRINTLN("[InteractWith_NearbyDynoprops] ADD_NEARBY_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE | Detaching dynoprop this frame: ", FMMC_GET_MODEL_NAME_FOR_DEBUG(sNearbyDynopropAnims.mnIW_ModelName))
				DETACH_ENTITY(oiNearbyDynoprop, FALSE)
				RETURN FALSE
			ENDIF
			
			NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(oiNearbyDynoprop, MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, GET_CURRENT_INTERACT_WITH_DICT(), tlAnimForNearbyDynoprop, fBlendInRate, fBlendOutRate, SYNCED_SCENE_USE_PHYSICS)
			RETURN TRUE
			
		ELSE
			NETWORK_REQUEST_CONTROL_OF_ENTITY(oiNearbyDynoprop)
			PRINTLN("[InteractWith_Control][InteractWith_NearbyDynoprops] ADD_NEARBY_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE | Need control of oiNearbyDynoprop!")
			RETURN FALSE
		ENDIF
		
		sInteractWithVars.oiInteractWith_NearbyDynopropsUsed[iDynoProp] = oiNearbyDynoprop
	ELSE
		#IF IS_DEBUG_BUILD
		PRINTLN("[InteractWith][InteractWith_NearbyDynoprops] ADD_NEARBY_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE | Couldn't find a nearby ", FMMC_GET_MODEL_NAME_FOR_DEBUG(sNearbyDynopropAnims.mnIW_ModelName))
		#ENDIF
	ENDIF
	
	IF sNearbyDynopropAnims.bOptional
		// We couldn't find this dynoprop, but the anim should go ahead anyway
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL ADD_SPAWNED_PROP_TO_INTERACT_WITH_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams, INT iSpawnedProp, FLOAT fBlendInRate, FLOAT fBlendOutRate)
	
	IF NOT NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(GET_INTERACT_WITH_SPAWNED_PROP_NET_ID(iSpawnedProp))
		PRINTLN("[InteractWith_SpawnedProps] ADD_SPAWNED_PROP_TO_INTERACT_WITH_SYNC_SCENE | Spawned prop ", iSpawnedProp, " doesn't exist! Skipping over it")
		RETURN TRUE
	ENDIF
	
	OBJECT_INDEX oiSpawnedProp = GET_INTERACT_WITH_SPAWNED_PROP(iSpawnedProp)
	FLOAT fPropBlendInRate = fBlendInRate
	FLOAT fPropBlendOutRate = fBlendOutRate
	
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SkippedTransition)
		fPropBlendInRate = REALLY_SLOW_BLEND_IN
	ELIF sInteractWithVars.iInteractWith_SubAnimPreset > ciIW_SUBANIM__STANDARD
		fPropBlendInRate = INSTANT_BLEND_IN
	ENDIF
	
	TEXT_LABEL_63 tlAnimForSpawnedProp = GET_CURRENT_INTERACT_WITH_ANIM_NAME__SPAWNED_PROP(iSpawnedProp)
	
	IF NOT sInteractWithVars.sIWAnims.sSpawnedPropAnims[iSpawnedProp].bHideDuringThisSubAnim
		IF NOT IS_STRING_NULL_OR_EMPTY(tlAnimForSpawnedProp)
			IF SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)
				NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(oiSpawnedProp, MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, GET_CURRENT_INTERACT_WITH_DICT(), tlAnimForSpawnedProp, fPropBlendInRate, fPropBlendOutRate, GET_INTERACT_WITH_SYNC_SCENE_FLAGS(sInteractWithParams))
				PRINTLN("[InteractWith][InteractWith_SpawnedProps] ADD_SPAWNED_PROP_TO_INTERACT_WITH_SYNC_SCENE | Spawned prop ", iSpawnedProp, " added to sync-scene with anim: ", tlAnimForSpawnedProp, " | fPropBlendInRate: ", fPropBlendInRate)
			ENDIF
		ELSE
			PRINTLN("[InteractWith_SpawnedProps] ADD_SPAWNED_PROP_TO_INTERACT_WITH_SYNC_SCENE | Spawned prop ", iSpawnedProp, " has no anim for this sub-anim!")
		ENDIF
	ELSE
		SET_ENTITY_VISIBLE(oiSpawnedProp, FALSE) // Hide it due to it being set to hide during this sub anim
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC PED_INDEX FIND_NEARBY_PED_FOR_INTERACT_WITH(INTERACT_WITH_PARAMS& sInteractWithParams, INTERACT_WITH_ANIM_ENTITY_INFO& sNearbyPedAnims)

	INT iPed
	FOR iPed = 0 TO g_FMMC_STRUCT_ENTITIES.iNumberOfPeds - 1
		IF g_FMMC_STRUCT_ENTITIES.sPlacedPed[iPed].mn != sNearbyPedAnims.mnIW_ModelName
			// This ped isn't the model we're looking for
			RELOOP
		ENDIF
		
		PED_INDEX piThisPed = GET_FMMC_ENTITY_PED(iPed)
		
		IF NOT DOES_ENTITY_EXIST(piThisPed)
			RELOOP
		ENDIF
		
		FLOAT fDistanceAllowed = 100.0
		IF VDIST2(GET_ENTITY_COORDS(piThisPed, FALSE), GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity, FALSE)) < POW(fDistanceAllowed, 2.0)
			PRINTLN("[InteractWith_SPAM] FIND_NEARBY_PED_FOR_INTERACT_WITH | Using ped ", iPed)
			RETURN piThisPed
		ENDIF
	ENDFOR
	
	RETURN NULL
ENDFUNC

FUNC BOOL ADD_NEARBY_PED_TO_INTERACT_WITH_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams, INTERACT_WITH_ANIM_ENTITY_INFO& sNearbyPedAnims, FLOAT fBlendInRate = 3.0, FLOAT fBlendOutRate = REALLY_SLOW_BLEND_OUT)
	
	TEXT_LABEL_63 tlAnimForNearbyPed = GET_CURRENT_INTERACT_WITH_ANIM_NAME(sNearbyPedAnims)
	
	IF sNearbyPedAnims.mnIW_ModelName = DUMMY_MODEL_FOR_SCRIPT
	OR IS_STRING_NULL_OR_EMPTY(tlAnimForNearbyPed)
		RETURN TRUE
	ENDIF
	
	PED_INDEX piNearbyPed
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.piInteractWith_NearbyPedUsed)
		PRINTLN("[InteractWith_NearbyPeds] ADD_NEARBY_PED_TO_INTERACT_WITH_SYNC_SCENE | Using cached ped piInteractWith_NearbyPedUsed!")
		piNearbyPed = sInteractWithVars.piInteractWith_NearbyPedUsed
	ELSE
		PRINTLN("[InteractWith_NearbyPeds] ADD_NEARBY_PED_TO_INTERACT_WITH_SYNC_SCENE | Finding ped to use!")
		piNearbyPed = FIND_NEARBY_PED_FOR_INTERACT_WITH(sInteractWithParams, sNearbyPedAnims)
	ENDIF

	IF DOES_ENTITY_EXIST(piNearbyPed)
		IF NETWORK_HAS_CONTROL_OF_ENTITY(piNearbyPed)
			#IF IS_DEBUG_BUILD
			PRINTLN("[InteractWith_NearbyPeds] ADD_NEARBY_PED_TO_INTERACT_WITH_SYNC_SCENE | Nearby ped ", FMMC_GET_MODEL_NAME_FOR_DEBUG(sNearbyPedAnims.mnIW_ModelName), " added to sync-scene with anim: ", tlAnimForNearbyPed)
			#ENDIF
			
			IF IS_ENTITY_ATTACHED(piNearbyPed)
				PRINTLN("[InteractWith_NearbyPeds] ADD_NEARBY_PED_TO_INTERACT_WITH_SYNC_SCENE | Detaching ped this frame: ", FMMC_GET_MODEL_NAME_FOR_DEBUG(sNearbyPedAnims.mnIW_ModelName))
				DETACH_ENTITY(piNearbyPed, FALSE)
				RETURN FALSE
			ENDIF
			
			NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE_WITH_IK(piNearbyPed, MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, GET_CURRENT_INTERACT_WITH_DICT(), tlAnimForNearbyPed, fBlendInRate, fBlendOutRate, (SYNCED_SCENE_NET_ON_EARLY_NON_PED_STOP_RETURN_TO_START | SYNCED_SCENE_USE_PHYSICS | SYNCED_SCENE_DONT_INTERRUPT), DEFAULT, fBlendInRate, GET_INTERACT_WITH_SYNC_SCENE_IK_FLAGS())
			RETURN TRUE
			
		ELSE
			NETWORK_REQUEST_CONTROL_OF_ENTITY(piNearbyPed)
			PRINTLN("[InteractWith_Control][InteractWith_NearbyPeds] ADD_NEARBY_PED_TO_INTERACT_WITH_SYNC_SCENE | Need control of piNearbyPed!")
			RETURN FALSE
		ENDIF
		
		sInteractWithVars.piInteractWith_NearbyPedUsed = piNearbyPed
	ELSE
		#IF IS_DEBUG_BUILD
		PRINTLN("[InteractWith][InteractWith_NearbyPeds] ADD_NEARBY_PED_TO_INTERACT_WITH_SYNC_SCENE | Couldn't find a nearby ", FMMC_GET_MODEL_NAME_FOR_DEBUG(sNearbyPedAnims.mnIW_ModelName))
		#ENDIF
	ENDIF
	
	IF sNearbyPedAnims.bOptional
		// We couldn't find this ped, but the anim should go ahead anyway
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL ADD_ALL_ENTITIES_TO_INTERACT_WITH_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams, FLOAT fBlendInRate = SLOW_BLEND_IN, FLOAT fBlendOutRate = REALLY_SLOW_BLEND_OUT)
	
	IF NOT SET_UP_EXTRA_INTERACT_WITH_SYNC_SCENE_ENTITIES(sInteractWithParams, sInteractWithVars.eiInteractWith_CachedSceneAlignmentEntities[sInteractWithParams.iNetworkedObjectIndex])
		PRINTLN("[InteractWith] ADD_ALL_ENTITIES_TO_INTERACT_WITH_SYNC_SCENE | SET_UP_EXTRA_INTERACT_WITH_SYNC_SCENE_ENTITIES returned FALSE")
		RETURN FALSE
	ENDIF
	
	// Add the player
	IF DOES_CURRENT_INTERACT_WITH_FEATURE_A_PLAYER_ANIM()
		sInteractWithVars.tlInteractWith_PlayerCurrentAnimName = GET_CURRENT_INTERACT_WITH_ANIM_NAME__PLAYER()
		NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE_WITH_IK(LocalPlayerPed, MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, GET_CURRENT_INTERACT_WITH_DICT(), sInteractWithVars.tlInteractWith_PlayerCurrentAnimName, fBlendInRate, fBlendOutRate, SYNCED_SCENE_EXPAND_PED_CAPSULE_FROM_SKELETON | GET_INTERACT_WITH_SYNC_SCENE_FLAGS(sInteractWithParams), DEFAULT, fBlendInRate, GET_INTERACT_WITH_SYNC_SCENE_IK_FLAGS())
		PRINTLN("[InteractWith] ADD_ALL_ENTITIES_TO_INTERACT_WITH_SYNC_SCENE | Player added to sync-scene with anim: ", sInteractWithVars.tlInteractWith_PlayerCurrentAnimName)
	ENDIF
	
	// Add the Interact-With Entity, the entity that this minigame/interaction is tied to (if configured to do so)
	IF NOT ADD_INTERACT_WITH_ENTITY_TO_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, fBlendInRate, fBlendOutRate)
		RETURN FALSE
	ENDIF
	
	// Add nearby dynoprops if configured to do so
	INT iNearbyDynoprop = 0
	FOR iNearbyDynoprop = 0 TO sInteractWithVars.sIWAnims.iNumDynopropsToUse - 1
		IF NOT ADD_NEARBY_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE(iNearbyDynoprop, sInteractWithParams, sInteractWithVars.sIWAnims.sNearbyDynopropAnims[iNearbyDynoprop], fBlendInRate, fBlendOutRate)
			RETURN FALSE
		ENDIF
	ENDFOR
	
	// Add spawned props
	INT iSpawnedProp
	FOR iSpawnedProp = 0 TO GET_CURRENT_INTERACT_WITH_NUM_PROPS_TO_SPAWN(sInteractWithParams) - 1
		IF NOT ADD_SPAWNED_PROP_TO_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, iSpawnedProp, fBlendInRate, fBlendOutRate)
			RETURN FALSE
		ENDIF
	ENDFOR
	
	// Add a linked Vehicle if there is one
	IF NOT ADD_INTERACT_WITH_LINKED_VEHICLE_TO_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, fBlendInRate, fBlendOutRate)
		RETURN FALSE
	ENDIF
	
	// Add a linked Ped if there is one
	IF NOT ADD_INTERACT_WITH_LINKED_PED_TO_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, fBlendInRate, fBlendOutRate)
		RETURN FALSE
	ENDIF
	
	// Add nearby Ped if configured to do so
	IF NOT ADD_NEARBY_PED_TO_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, sInteractWithVars.sIWAnims.sNearbyPedAnims, fBlendInRate, fBlendOutRate)
		RETURN FALSE
	ENDIF
	
	// Add a linked Dynoprop if there is one
	IF NOT ADD_INTERACT_WITH_LINKED_DYNOPROP_TO_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, fBlendInRate, fBlendOutRate)
		RETURN FALSE
	ENDIF
	
	// Add linked Objects
	INT iLinkedObject
	FOR iLinkedObject = 0 TO GET_CURRENT_INTERACT_WITH_NUM_LINKED_OBJECTS(sInteractWithParams) - 1
		IF NOT ADD_INTERACT_WITH_LINKED_OBJECT_TO_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, iLinkedObject, fBlendInRate, fBlendOutRate)
			RETURN FALSE
		ENDIF
	ENDFOR
	
	RETURN TRUE
ENDFUNC

PROC PLAY_INTERACT_WITH_FACIAL_ANIMATION(INTERACT_WITH_PARAMS& sInteractWithParams)

	UNUSED_PARAMETER(sInteractWithParams)

	TEXT_LABEL_63 tlFacialAnimName = GET_CURRENT_INTERACT_WITH_ANIM_NAME(sInteractWithVars.sIWAnims.sPlayerFaceAnims)
	
	IF NOT IS_STRING_NULL_OR_EMPTY(tlFacialAnimName)
		PRINTLN("[InteractWith] PLAY_INTERACT_WITH_FACIAL_ANIMATION | Playing facial animation ", tlFacialAnimName)
		PLAY_FACIAL_ANIM(LocalPlayerPed, tlFacialAnimName, GET_CURRENT_INTERACT_WITH_DICT())
	ENDIF
ENDPROC

PROC PLAY_INTERACT_WITH_CAMERA_ANIMATION(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	UNUSED_PARAMETER(sInteractWithParams)
	
	// Add camera
	TEXT_LABEL_63 tlAnimForCamera = GET_CURRENT_INTERACT_WITH_ANIM_NAME(sInteractWithVars.sIWAnims.sCameraAnims)
	
	CAM_ANIMATION_FLAGS eCamAnimFlag = CAF_DEFAULT
	IF sInteractWithVars.eInteractWith_CurrentAnimStage = IW_ANIM_STAGE__LOOPING
		eCamAnimFlag = CAF_LOOPING
	ENDIF
			
	IF NOT IS_STRING_NULL_OR_EMPTY(tlAnimForCamera)
		IF NOT DOES_CAM_EXIST(sInteractWithVars.camInteractWith_Camera)
			sInteractWithVars.camInteractWith_Camera = CREATE_CAMERA(CAMTYPE_ANIMATED, TRUE)
			PRINTLN("[InteractWith_Camera] Creating camera")
		ENDIF
		
		VECTOR vCamAnimPos = GET_POS_FOR_IW_CAMERA(sInteractWithParams, TRUE, TRUE)
		VECTOR vCamAnimRot = GET_ROT_FOR_IW_CAMERA(sInteractWithParams, TRUE)
		PLAY_CAM_ANIM(sInteractWithVars.camInteractWith_Camera, tlAnimForCamera, GET_CURRENT_INTERACT_WITH_DICT(), vCamAnimPos, vCamAnimRot, eCamAnimFlag)
		PRINTLN("[InteractWith][InteractWith_Camera] Playing camera animation ", tlAnimForCamera, " / eCamAnimFlag: ", eCamAnimFlag)
		
		RENDER_SCRIPT_CAMS(TRUE, TRUE, sInteractWithVars.sIWAnims.sCameraVars.iLerpIn)
	ENDIF
ENDPROC

FUNC BOOL PLAY_INTERACT_WITH_IMMEDIATE_CONVERSATION(INTERACT_WITH_PARAMS& sInteractWithParams)
	UNUSED_PARAMETER(sInteractWithParams)
	
	RETURN TRUE
ENDFUNC

PROC PROCESS_INTERACT_WITH_MID_ANIM_CONVERSATIONS(INTERACT_WITH_PARAMS& sInteractWithParams)

	IF NOT IS_SCREEN_FADED_IN()
		EXIT
	ENDIF
	
	FLOAT fPhase = 0.0
	IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		fPhase = GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CUTSCENE_LEAD_OUT
		fPhase = GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		IF NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 0)
			IF fPhase >= 0.01
				STRING sConversationRoot = "FXIG_TRI1_2F"
				IF MC_playerBD[iPartToUse].iTeam = 1
					sConversationRoot = "FXIG_TRI1_2L"
				ENDIF
				
				FMMC_SET_UP_SCRIPTED_ANIM_CONVERSATION("FXIGAUD", sConversationRoot)
				
				INT iPart = -1
				WHILE DO_PARTICIPANT_LOOP(iPart, DPLF_CHECK_PLAYER_OK)
					IF MC_playerBD[iPart].iTeam = 0
						FMMC_ADD_PED_TO_SCRIPTED_ANIM_CONVERSATION(0, iPart, sConversationRoot, "FIX_FRANKLIN", 2, FALSE, DEFAULT, TRUE)
					ELSE
						FMMC_ADD_PED_TO_SCRIPTED_ANIM_CONVERSATION(1, iPart, sConversationRoot, "FIX_LAMAR", 6, FALSE, DEFAULT, TRUE)
					ENDIF
				ENDWHILE
				
				IF FMMC_PLAY_CURRENT_SCRIPTED_ANIM_CONVERSATION(FALSE)
					SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 0)
					PRINTLN("[InteractWith][InteractWith_Conversation] PROCESS_INTERACT_WITH_CONVERSATION | Successfully played ", sConversationRoot)
				ENDIF
			ENDIF
			
		ELIF NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 1)
			IF IS_SCRIPTED_ANIM_CONVERSATION_WAITING_TO_START()
				// Wait for previous line to be playing
				PRINTLN("[InteractWith_SPAM][InteractWith_Conversation] PROCESS_INTERACT_WITH_CONVERSATION | Waiting for previous line (", GET_CURRENT_PLAYING_CONVERSATION_STRING(), ") to start before queueing the next one...")
				
			ELSE
				STRING sConversationRoot = "FXIG_TRI1_1A"
				
				FMMC_SET_UP_SCRIPTED_ANIM_CONVERSATION("FXIGAUD", sConversationRoot)
				
				INT iPart = -1
				WHILE DO_PARTICIPANT_LOOP(iPart, DPLF_CHECK_PLAYER_OK)
					IF MC_playerBD[iPart].iTeam = 0
						FMMC_ADD_PED_TO_SCRIPTED_ANIM_CONVERSATION(0, iPart, sConversationRoot, "FIX_FRANKLIN", 2, FALSE, DEFAULT, TRUE)
					ELSE
						FMMC_ADD_PED_TO_SCRIPTED_ANIM_CONVERSATION(1, iPart, sConversationRoot, "FIX_LAMAR", 6, FALSE, DEFAULT, TRUE)
					ENDIF
				ENDWHILE
				
				IF FMMC_PLAY_CURRENT_SCRIPTED_ANIM_CONVERSATION(FALSE)
					SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 1)
					PRINTLN("[InteractWith][InteractWith_Conversation] PROCESS_INTERACT_WITH_CONVERSATION | Successfully played second root ", sConversationRoot)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC

PROC INIT_INTERACT_WITH_SPAWNED_PROPS_AS_SYNC_SCENE_STARTS(INTERACT_WITH_PARAMS& sInteractWithParams)
	INT iSpawnedProp
	FOR iSpawnedProp = 0 TO sInteractWithVars.sIWAnims.iNumPropsToSpawn - 1
		OBJECT_INDEX oiSpawnedProp = GET_INTERACT_WITH_SPAWNED_PROP(iSpawnedProp)
		
		IF oiSpawnedProp = NULL
			RELOOP
		ENDIF
		
		SWITCH sInteractWithParams.iInteractWith_AnimPreset
			CASE ciINTERACT_WITH_PRESET__GLASS_CUTTING
				IF iSpawnedProp = 3
					SET_ENTITY_COORDS(oiSpawnedProp, GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity))
					SET_ENTITY_ROTATION(oiSpawnedProp, GET_ENTITY_ROTATION(sInteractWithParams.oiInteractWithEntity))
					SET_ENTITY_VISIBLE(sInteractWithParams.oiInteractWithEntity, !IS_ENTITY_VISIBLE(oiSpawnedProp))
					FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(sInteractWithParams.oiInteractWithEntity)
				ENDIF
			BREAK
		ENDSWITCH
		
		PRINTLN("[InteractWith_SpawnedProps] INIT_INTERACT_WITH_SPAWNED_PROPS_AS_SYNC_SCENE_STARTS | Calling FORCE_ENTITY_AI_AND_ANIMATION_UPDATE on spawned prop ", iSpawnedProp)
		FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(oiSpawnedProp)
		
		IF SHOULD_INTERACT_WITH_SPAWNED_PROP_BE_HIDDEN_AT_START_OF_SYNC_SCENE(sInteractWithParams, iSpawnedProp, oiSpawnedProp)
			SET_ENTITY_VISIBLE(oiSpawnedProp, FALSE)
			PRINTLN("[InteractWith_SpawnedProps] INIT_INTERACT_WITH_SPAWNED_PROPS_AS_SYNC_SCENE_STARTS | Hiding spawned prop ", iSpawnedProp, " now due to SHOULD_INTERACT_WITH_SPAWNED_PROP_BE_HIDDEN_AT_START_OF_SYNC_SCENE")
		ELSE
			SET_ENTITY_VISIBLE(oiSpawnedProp, TRUE)
			PRINTLN("[InteractWith_SpawnedProps] INIT_INTERACT_WITH_SPAWNED_PROPS_AS_SYNC_SCENE_STARTS | Making spawned prop ", iSpawnedProp, " visible now!")
		ENDIF
	ENDFOR
ENDPROC

PROC PERFORM_INTERACT_WITH_SYNC_SCENE_START_SPECIAL_CASE_FUNCTIONALITY(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CUTSCENE_LEAD_OUT
		IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__CUTSCENELEADOUT_FRANKLINANDLAMAR
			PRINTLN("[InteractWith] PERFORM_INTERACT_WITH_SYNC_SCENE_START_SPECIAL_CASE_FUNCTIONALITY | Transitioning out of timecycle modifier now!")
			SET_TRANSITION_OUT_OF_TIMECYCLE_MODIFIER(10.0)
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL START_INTERACT_WITH_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF NOT PLAY_INTERACT_WITH_IMMEDIATE_CONVERSATION(sInteractWithParams)
		PRINTLN("[InteractWith] START_INTERACT_WITH_SYNC_SCENE | Waiting for dialogue to start!")
		RETURN FALSE
	ENDIF
	
	#IF IS_DEBUG_BUILD
	TEXT_LABEL_63 tlAnimForPrint = GET_CURRENT_INTERACT_WITH_ANIM_NAME__PLAYER()
	PRINTLN("[InteractWith] START_INTERACT_WITH_SYNC_SCENE | Starting sync scene now for '", tlAnimForPrint, "' / ", sInteractWithVars.sIWAnims.sIW_AnimDict, " || Anim Preset: ", sInteractWithParams.iInteractWith_AnimPreset, " | AnimSet: ", sInteractWithParams.iInteractWith_AltAnimSet, " | SubAnim: ", sInteractWithVars.iInteractWith_SubAnimPreset, " ------------------------- ")
	#ENDIF
	
	NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
	INIT_INTERACT_WITH_SPAWNED_PROPS_AS_SYNC_SCENE_STARTS(sInteractWithParams)
	SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__NeedToRefreezeInteractWithEntity)
	
	PLAY_INTERACT_WITH_FACIAL_ANIMATION(sInteractWithParams)
	PLAY_INTERACT_WITH_CAMERA_ANIMATION(sInteractWithParams)
	PERFORM_INTERACT_WITH_SYNC_SCENE_START_SPECIAL_CASE_FUNCTIONALITY(sInteractWithParams)
	
	IF SHOULD_INTERACT_WITH_OBJECT_DISABLE_COLLISION_DURING_ANIMATION(sInteractWithParams)
		SET_ENTITY_COMPLETELY_DISABLE_COLLISION(sInteractWithParams.oiInteractWithEntity, FALSE)
	ENDIF
	
	IF SHOULD_INTERACT_WITH_OBJECT_DISABLE_OBJECTIVE_TEXT_DURING_ANIMATION(sInteractWithParams)
		PRINTLN("[InteractWith] START_INTERACT_WITH_SYNC_SCENE | Setting ciInteractWith_Bitset__HideObjectiveTextForThisAnim!")
		SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__HideObjectiveTextForThisAnim)
	ELSE
		PRINTLN("[InteractWith_SPAM] START_INTERACT_WITH_SYNC_SCENE | Clearing ciInteractWith_Bitset__HideObjectiveTextForThisAnim!")
		CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__HideObjectiveTextForThisAnim)
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__SpookNearbyPedsWhenUsed)
		IF spookPedsAtCoordInRadius != NULL
			CALL spookPedsAtCoordInRadius(GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), 7.5, ciSpookCoordID_OBJECT_INTERACT_WITH, LocalPlayerPed)
		ENDIF
	ENDIF
	
	RETURN TRUE
	
ENDFUNC

FUNC FLOAT GET_INTERACT_WITH_SYNC_SCENE_RATE(INTERACT_WITH_PARAMS& sInteractWithParams)
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__OPEN_SAFE_DOOR		RETURN 1.65
	ENDSWITCH
	
	RETURN 1.0
ENDFUNC

FUNC BOOL SET_UP_INTERACT_WITH_SYNC_SCENE(INTERACT_WITH_PARAMS& sInteractWithParams, INT iSubAnim = -1, FLOAT fStartPhase = 0.0, FLOAT fBlendInRate = SLOW_BLEND_IN, BOOL bHoldOnLastFrame = FALSE, FLOAT fBlendOutRate = SLOW_BLEND_OUT)

	VECTOR vSceneCoords = GET_INTERACT_WITH_SYNC_SCENE_COORDS(sInteractWithParams, GET_CURRENT_INTERACT_WITH_DICT(), GET_CURRENT_INTERACT_WITH_ANIM_NAME__PLAYER())
	VECTOR vSceneOrientation = GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION(sInteractWithParams, GET_CURRENT_INTERACT_WITH_DICT(), GET_CURRENT_INTERACT_WITH_ANIM_NAME__PLAYER())
		
	IF iSubAnim >= 0
		sInteractWithVars.iInteractWith_SubAnimPreset = iSubAnim
		PRINTLN("[InteractWith] SET_UP_INTERACT_WITH_SYNC_SCENE | Switching to passed-in sub anim: ", iSubAnim)
	ENDIF
	
	IF NOT IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__QuickBlend)
		IF IS_PED_MOVING_FAST_FOR_INTERACT_WITH()
			fBlendInRate = NORMAL_BLEND_IN
		ENDIF
	ENDIF
	
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SlowBlendIn)
		fBlendInRate = SLOW_BLEND_IN
	ENDIF
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SlowBlendOut)
		fBlendOutRate = SLOW_BLEND_OUT
	ENDIF
	
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SkippedTransition)
		fStartPhase = GET_INTERACT_WITH_SKIPPED_TRANSITION_START_PHASE(sInteractWithParams)
	ENDIF
	
	IF DOES_INTERACTION_SYNC_SCENE_BLEND_SEAMLESSLY(sInteractWithParams)
	AND sInteractWithVars.eInteractWith_CurrentAnimStage != IW_ANIM_STAGE__LOOPING
		bHoldOnLastFrame = TRUE
	ENDIF
	
	MC_playerBD_1[iLocalPart].iInteractWithSyncedScene = NETWORK_CREATE_SYNCHRONISED_SCENE(vSceneCoords, vSceneOrientation, DEFAULT, bHoldOnLastFrame, sInteractWithVars.eInteractWith_CurrentAnimStage = IW_ANIM_STAGE__LOOPING, DEFAULT, fStartPhase, GET_INTERACT_WITH_SYNC_SCENE_RATE(sInteractWithParams))
	PRINTLN("[InteractWith_SPAM] SET_UP_INTERACT_WITH_SYNC_SCENE | Created sync scene at: ", vSceneCoords, " / ", vSceneOrientation, " || MC_playerBD_1[iLocalPart].iInteractWithSyncedScene: ", MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
	
	IF MC_playerBD_1[iLocalPart].iInteractWithSyncedScene = -1
		// Something went wrong creating the sync scene! Could be too many at once, could be something else
		PRINTLN("[InteractWith] SET_UP_INTERACT_WITH_SYNC_SCENE | iInteractWithSyncedScene is -1, we must have failed to create the sync scene!!!!!!!!!!!!!!!!!!!!!!!!!!")
		ASSERTLN("[InteractWith] SET_UP_INTERACT_WITH_SYNC_SCENE | iInteractWithSyncedScene is -1, we must have failed to create the sync scene!!!!!!!!!!!!!!!!!!!!!!!!!!")
		BAIL_INTERACT_WITH(sInteractWithParams)
		#IF IS_DEBUG_BUILD
		ADD_MISSION_STATE_RUNTIME_ERROR(ENTITY_RUNTIME_ERROR_UNIQUE_ID_INTERACTABLE_FAILED_TO_CREATE_SCENE, ENTITY_RUNTIME_ERROR_TYPE_CRITICAL_INTERACTABLE, "Failed to create the sync scene!", sInteractWithParams.iInteractableIndex)
		#ENDIF
		RETURN FALSE
	ENDIF
	
	IF ADD_ALL_ENTITIES_TO_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, fBlendInRate, fBlendOutRate)
		// All good!
		sInteractWithVars.vInteractWith_CachedSyncScenePos = vSceneCoords
		sInteractWithVars.vInteractWith_CachedSyncSceneRot = vSceneOrientation
		
		CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SlowBlendIn)
		CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SlowBlendOut)
		CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SkippedTransition)
		
		RETURN TRUE
		
	ELSE
		PRINTLN("[InteractWith] SET_UP_INTERACT_WITH_SYNC_SCENE | ADD_ALL_ENTITIES_TO_INTERACT_WITH_SYNC_SCENE returned FALSE!")
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC RESET_HOLD_BUTTON_INTERACT_DATA()
	RESET_NET_TIMER(sInteractWithVars.stHoldInteractReactTimer)
	RESET_NET_TIMER(sInteractWithVars.stHoldInteractReactDuration)
	sInteractWithVars.eHoldInteractState = HOLD_BUTTON_STATE_WAITING
	sInteractWithVars.bDoneLongHoldReact = FALSE
ENDPROC

PROC SET_DOOR_TO_UPDATE_OFF_RULE_FROM_OBJECT(INTERACT_WITH_PARAMS& sInteractWithParams, BOOL bSet, INT iMethodUsed)

	IF NOT IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
		EXIT
	ENDIF

	IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iLinkedDoor1 > -1
		BROADCAST_FMMC_UPDATE_DOOR_OFF_RULE_EVENT(bSet, g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iLinkedDoor1, iMethodUsed)
	ENDIF

	IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iLinkedDoor2 > -1
		BROADCAST_FMMC_UPDATE_DOOR_OFF_RULE_EVENT(bSet, g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iLinkedDoor2, iMethodUsed)
	ENDIF
ENDPROC

FUNC BOOL SHOULD_PASS_COMPLETED_INTERACT_WITH_MINIGAME(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__InteractionCancelled)
		PRINTLN("[InteractWith] SHOULD_PASS_COMPLETED_INTERACT_WITH_MINIGAME | Returning FALSE due to ciINTERACT_WITH_PARAMS_RUNTIME_BS__InteractionCancelled")
		RETURN FALSE
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
		IF IS_BIT_SET(iLocalBoolCheck32, LBOOL32_COMPLETED_CASINO_VAULT_DOOR_BOMB_PLANT)
			CLEAR_BIT(iLocalBoolCheck32, LBOOL32_COMPLETED_CASINO_VAULT_DOOR_BOMB_PLANT)
			RETURN TRUE
		ELSE
			RETURN FALSE
		ENDIF
	ENDIF
	
	RETURN TRUE
ENDFUNC

PROC PROCESS_INTERACT_WITH_OBJECTIVE_MINIGAME_COMPLETED(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF SHOULD_PASS_COMPLETED_INTERACT_WITH_MINIGAME(sInteractWithParams)
		SET_OBJECT_AS_HACKED(sInteractWithParams.iObjectiveObjectIndex)
		CLEAR_OBJECT_HACKING()
		PRINTLN("[InteractWith] Interaction complete on object ", sInteractWithParams.iObjectiveObjectIndex, ", setting iObjHacked now")
	ELSE
		PRINTLN("[InteractWith] Interaction complete on object ", sInteractWithParams.iObjectiveObjectIndex, ", but it didn't pass!")
	ENDIF
ENDPROC

PROC PROCESS_INTERACT_WITH_INTERACTION_COMPLETED(INTERACT_WITH_PARAMS& sInteractWithParams)
	PRINTLN("[Interactables][Interactable ", GET_FOREGROUND_INTERACTABLE_INDEX(), "] PROCESS_INTERACT_WITH_INTERACTION_COMPLETED | Interact-With sequence completed!")
	UNUSED_PARAMETER(sInteractWithParams)
ENDPROC

//PURPOSE: To process things that should happen when the animation is considered "complete". For some animations, that point is halfway through the animation and not at the end (stepping forward, pressing a button and then stepping back for example)
PROC PROCESS_INTERACT_WITH_COMPLETE(INTERACT_WITH_PARAMS& sInteractWithParams)

	PRINTLN("[InteractWith_SPAM] PROCESS_INTERACT_WITH_COMPLETE | Processing extra behaviour for this Interact-With animation completing!")
	CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__HideHUD)
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__USE_KEYCARD
		IF NOT IS_BIT_SET(sMissionLocalContinuityVars.iGeneralLocalTrackingBitset, ciContinuityGenericTrackingBS_KeycardUsed)
			PRINTLN("[JS][CONTINUITY][InteractWith] - PROCESS_INTERACT_WITH_COMPLETE - Setting keycard as used")
			SET_BIT(sMissionLocalContinuityVars.iGeneralLocalTrackingBitset, ciContinuityGenericTrackingBS_KeycardUsed)
		ENDIF
	ENDIF
	
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__PICK_UP_GUN
			SWITCH sInteractWithParams.iInteractWith_AltAnimSet
				CASE ciIW_ALTANIMSET__PICKUPGUN_SHOTGUN
					GIVE_WEAPON_TO_PED(LocalPlayerPed, WEAPONTYPE_DLC_COMBATSHOTGUN, 50, TRUE, TRUE) // TEMP - Replace with actual shotgun & correct ammo
					sInteractWithVars.wtInteractWith_StoredWeapon = WEAPONTYPE_DLC_COMBATSHOTGUN
					
					#IF FEATURE_HEIST_ISLAND
					IF NOT GET_PACKED_STAT_BOOL(PACKED_STAT_BOOL_WEAPON_COMBATSHOTGUN_UNLOCKED)
						SET_ISLAND_HEIST_MISC_ACTION_USED(ciLocalContinuityTelemetry_miscActions_SPAS12Collected)
						PROCESS_ISLAND_HEIST_UNLOCK_SPAS12()
						PLAY_SOUND_FRONTEND(-1, "shotgun_shard", "dlc_hei4_hidden_collectibles_sounds")
					ELSE
						// Already collected the combat shotgun!
					ENDIF
					#ENDIF
				BREAK
				
				CASE ciIW_ALTANIMSET__PICKUPGUN_GOLDEN_GUN
					GIVE_WEAPON_TO_PED(LocalPlayerPed, WEAPONTYPE_DLC_GADGETPISTOL, 50, TRUE, TRUE) // TEMP - Replace with correct ammo
					sInteractWithVars.wtInteractWith_StoredWeapon = WEAPONTYPE_DLC_GADGETPISTOL
					
					#IF FEATURE_HEIST_ISLAND
					IF NOT GET_PACKED_STAT_BOOL(PACKED_STAT_BOOL_WEAPON_GADGETPISTOL_UNLOCKED)
						SET_ISLAND_HEIST_MISC_ACTION_USED(ciLocalContinuityTelemetry_miscActions_GoldenGunCollected)
						PROCESS_ISLAND_HEIST_UNLOCK_GOLDEN_GUN()
						PLAY_SOUND_FRONTEND(-1, "gadget_pistol_shard", "dlc_hei4_hidden_collectibles_sounds")
					ELSE
						// Already collected the golden gun/gadget pistol!
					ENDIF
					#ENDIF
				BREAK
			ENDSWITCH
		BREAK
	ENDSWITCH
	
ENDPROC

// To process things that should happen just before Interact-With cleans up
PROC PROCESS_INTERACT_WITH_ENDING(INTERACT_WITH_PARAMS& sInteractWithParams)
	INTERACT_WITH_TRANSFER_ALL_SPAWNED_PROPS_TO_PERSISTENT_PROPS(sInteractWithParams)
	
	IF SHOULD_INTERACT_WITH_OBJECT_HIDE_AFTER_ANIMATION(sInteractWithParams)
		PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_ENDING | Hiding Interact-With object now!")
		SET_ENTITY_VISIBLE(sInteractWithParams.oiInteractWithEntity, FALSE)
		SET_ENTITY_COMPLETELY_DISABLE_COLLISION(sInteractWithParams.oiInteractWithEntity, FALSE)
	ENDIF
ENDPROC

FUNC BOOL SHOULD_REAPPLY_HEIST_GEAR_ON_CLOTHES_CHANGE(INTERACT_WITH_PARAMS& sInteractWithParams, INT iTeam)
	
	IF g_FMMC_STRUCT.iGearDefault[iTeam] = -1
		RETURN FALSE
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__CLOTHES_ULP
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
ENDFUNC

PROC PROCESS_INTERACT_WITH_SOUNDS(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	FLOAT fPhase = 0.0
	
	IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		fPhase = GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		
	ELSE
		IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter)
		AND IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter)
			fPhase = GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed, sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter)
		
		ELIF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Exit)
		AND IS_ENTITY_PLAYING_ANIM(LocalPlayerPed, sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Exit)
			fPhase = GET_ENTITY_ANIM_CURRENT_TIME(LocalPlayerPed, sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Exit)
		ENDIF
	ENDIF
	
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__POWER_BOX_CRANK
			IF fPhase >= 0.235
			AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 0)
				PLAY_SOUND_FROM_COORD(-1, "BreakerDown", GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), "DLC_H4_scripted_island_power_sounds", TRUE, 100)
				SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 0)
			ENDIF
			
			IF fPhase >= 0.455
			AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 2)
				PLAY_SOUND_FROM_COORD(-1, "BreakerUp", GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), "DLC_H4_scripted_island_power_sounds", TRUE, 100)
				SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 2)
			ENDIF
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__CLOTHES
		
			IF fPhase >= 0.35
			AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 0)
				PLAY_SOUND_FROM_ENTITY(-1, "Clothes_Swap", LocalPlayerPed, "GTAO_Change_Outfit_Sounds")
				SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 0)
			ENDIF
			
			IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("CHANGE_CLOTHES"))
			AND NOT IS_BIT_SET(MC_playerBD[iLocalPart].iClientBitSet4, PBBOOL4_CHANGED_INTO_DISGUISE)
				INT iTeam 
				iTeam = GET_LOCAL_PLAYER_TEAM()
				MP_OUTFITS_APPLY_DATA   sApplyData
				sApplyData.pedID		= LocalPlayerPed
				sApplyData.eApplyStage 	= AOS_SET
				sApplyData.eOutfit		= GET_CHANGE_CLOTHES_OUTFIT_FROM_SELECTION(sInteractWithParams.iClothesChangeOutfit)
				sApplyData.eGearEar		= sApplyOutfitData.eGearEar
				IF sApplyData.eOutfit != OUTFIT_MP_FREEMODE
					SET_PED_MP_OUTFIT(sApplyData, DEFAULT, DEFAULT, DEFAULT, FALSE)
					SET_BIT(MC_playerBD[iLocalPart].iClientBitSet4, PBBOOL4_CHANGED_INTO_DISGUISE)
					
					#IF FEATURE_HEIST_ISLAND
					SET_ISLAND_HEIST_INTEREST_ITEM_USED(ciContinuityTelemetry_InterestItemBS_UniformUsed)
					#ENDIF
					
					MC_playerBD[iLocalPart].iOutfit = ENUM_TO_INT(sApplyData.eOutfit)
					PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_SOUNDS - Outfit changed! Updated outfit int to: ", MC_playerBD[iLocalPart].iOutfit)
					PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_SOUNDS - g_FMMC_STRUCT.iGearDefault[MC_playerBD[iLocalPart].iteam]: ", g_FMMC_STRUCT.iGearDefault[iTeam])
					
					IF SHOULD_REAPPLY_HEIST_GEAR_ON_CLOTHES_CHANGE(sInteractWithParams, iTeam)
						IF IS_LONG_BIT_SET(g_FMMC_STRUCT.biGearAvailableBitset[iTeam], g_FMMC_STRUCT.iGearDefault[iTeam])
							CACHE_HEIST_GEAR(g_FMMC_STRUCT.iGearDefault[iTeam])
							SET_BAG_FOR_HEIST(iTeam)
							SET_MP_HEIST_GEAR(LocalPlayerPed, sApplyOutfitData.eGear)
							IF IS_HEIST_GEAR_A_BAG(sApplyOutfitData.eGear)
								SET_CACHED_HEIST_GEAR_BAG()
							ENDIF
							
							PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_SOUNDS - Reapplying default heist gear")
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__USE_KEYCARD
			IF fPhase >= 0.257
			AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 0)
				sInteractWithVars.iInteractWith_AudioLoopID = GET_SOUND_ID()
				PLAY_SOUND_FROM_COORD(sInteractWithVars.iInteractWith_AudioLoopID, "generator_on_loop", GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), "dlc_xm_stealavg_sounds", TRUE, 100) // PLACEHOLDER FOR KEYPAD SOUNDS url:bugstar:5967210
				SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 0)
			ENDIF
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__HOLD_BUTTON
			IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_ENTER_ANIMATION
				IF fPhase >= 0.85
				AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 0)
					PLAY_SOUND_FROM_ENTITY(-1, "cash_room_door_button", sInteractWithParams.oiInteractWithEntity, "dlc_ch_heist_finale_sounds", TRUE)
					SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 0)
				ENDIF
			ENDIF
		BREAK
		CASE ciINTERACT_WITH_PRESET__PUSH_DAILY_CASH_BUTTON
			IF fPhase >= 0.257
			AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 0)
				PLAY_SOUND_FROM_ENTITY(-1, "cash_room_door_button", sInteractWithParams.oiInteractWithEntity, "dlc_ch_heist_finale_sounds", TRUE)
				SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 0)
			ENDIF
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__USB_UPLOAD_VIRUS_KEYPAD
			IF fPhase >= 0.45
			AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 0)
				PLAY_SOUND_FROM_COORD(-1, "Hack", GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), "Military_Convoy_HiJack_Sounds", TRUE, 100)
				SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 0)
			ENDIF
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__PLAYER_IN_CAR_ANIM
			IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__PLAYERINCAR_PRESSBUTTONS
				IF fPhase >= 0.05
				AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 0)
					PLAY_SOUND_FROM_COORD(-1, "Keypad_Access_Player", GET_ENTITY_COORDS(LocalPlayerPed, FALSE), "DLC_Security_Data_Leak_2_Sounds", TRUE, 100)
					SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 0)
					
				ELIF fPhase >= 0.95
				AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_AudioBS, 1)
					PLAY_SOUND_FROM_COORD(-1, "Keypad_Access", GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity, FALSE), "DLC_Security_Data_Leak_2_Sounds", TRUE, 100)
					SET_BIT(sInteractWithVars.iInteractWith_AudioBS, 1)
				ENDIF
			ENDIF
		BREAK
	ENDSWITCH
	
ENDPROC

FUNC BOOL DOES_INTERACT_WITH_USE_A_CUSTOM_CAMERA(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	#IF IS_DEBUG_BUILD
	IF bDisableIWCam
		RETURN FALSE
	ENDIF
	#ENDIF
	
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sCameraAnims.sIW_Enter)
	OR NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sCameraAnims.sIW_Looping)
	OR NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sCameraAnims.sIW_Exit)
		RETURN TRUE
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CLOTHES
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL DOES_INTERACT_WITH_CREATE_CAM_ON_ANIM_TAG(INTERACT_WITH_PARAMS& sInteractWithParams)
	#IF IS_DEBUG_BUILD
	IF bDisableIWCam
		RETURN FALSE
	ENDIF
	#ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CLOTHES
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

//For non sync scenes that need particular timings
FUNC BOOL SHOULD_IW_USE_INTERACTION_TIMER_FOR_CAMERA(INTERACT_WITH_PARAMS& sInteractWithParams)
	UNUSED_PARAMETER(sInteractWithParams)
	RETURN FALSE
ENDFUNC

FUNC BOOL HAS_IW_CAM_BEEN_OVERRIDDEN()
	#IF IS_DEBUG_BUILD
	IF NOT IS_VECTOR_ZERO(vIWCamOffsetOverride)
	OR NOT IS_VECTOR_ZERO(vIWCamRotOverride)
		RETURN TRUE
	ENDIF
	#ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_IW_CAM_MOVE_FROM_HOLD(INTERACT_WITH_PARAMS& sInteractWithParams, FLOAT fPhase)

	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CUT_OUT_PAINTING
		IF sInteractWithVars.eInteractWith_CurrentState != IW_STATE_PERFORMING_EXIT_ANIMATION
			PRINTLN("[InteractWith_Camera] SHOULD_IW_CAM_MOVE_FROM_HOLD | Returning False as sInteractWithVars.eInteractWith_CurrentState != IW_STATE_PERFORMING_EXIT_ANIMATION")
			RETURN FALSE
		ENDIF	
	ENDIF
	
	IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("BLEND_OUT"))
		PRINTLN("[InteractWith_Camera] SHOULD_IW_CAM_MOVE_FROM_HOLD | Hit a blend out tag on the player! (BLEND_OUT)")
		RETURN TRUE
	ENDIF

	IF fPhase > sInteractWithVars.sIWAnims.sCameraVars.fPhaseEnd
		PRINTLN("[InteractWith_Camera] SHOULD_IW_CAM_MOVE_FROM_HOLD - Phase has passed.")
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC SET_IW_CAMERA_SHAKE(INTERACT_WITH_PARAMS& sInteractWithParams, CAMERA_INDEX camCamera)	
	INT iInteractWithType = sInteractWithParams.iInteractWith_AnimPreset
	SWITCH iInteractWithType
		CASE ciINTERACT_WITH_PRESET__CUT_OUT_PAINTING
			SHAKE_CAM(camCamera, "HAND_SHAKE", 0.5)
		BREAK
	ENDSWITCH
ENDPROC

PROC PROCESS_INTERACT_WITH_CAMERAS(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF NOT DOES_INTERACT_WITH_USE_A_CUSTOM_CAMERA(sInteractWithParams)
		EXIT
	ENDIF
	
	IF sInteractWithVars.eInteractWith_CurrentState < IW_STATE_PERFORMING_ENTER_ANIMATION
		EXIT
	ENDIF
	
	FLOAT fPhase
	IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		fPhase = GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
	ELSE
		fPhase = 0.0
		
		IF SHOULD_IW_USE_INTERACTION_TIMER_FOR_CAMERA(sInteractWithParams)
			IF HAS_NET_TIMER_STARTED(sInteractWithVars.tdInteractWith_AnimationTimer)
			AND sInteractWithVars.sIWAnims.sCameraVars.iDuration != 0
				INT iInteractWithTime = GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sInteractWithVars.tdInteractWith_AnimationTimer)
				fPhase = TO_FLOAT(iInteractWithTime)/sInteractWithVars.sIWAnims.sCameraVars.iDuration
			ENDIF
		ENDIF
	ENDIF
	
	SWITCH sInteractWithVars.eInteractWith_CameraState
		CASE IW_CAM_NONE
			
		BREAK
		
		CASE IW_CAM_WAITING
			IF DOES_CAM_EXIST(sInteractWithVars.camInteractWith_Camera)
				SET_IW_CAM_STATE(IW_CAM_PROCESSING)
				SET_IW_CAMERA_SHAKE(sInteractWithParams, sInteractWithVars.camInteractWith_Camera)
				EXIT
			ENDIF
			
			IF DOES_INTERACT_WITH_CREATE_CAM_ON_ANIM_TAG(sInteractWithParams)
				IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("START_CAM"))
					PRINTLN("[InteractWith_Camera] PROCESS_INTERACT_WITH_CAMERAS | Creating camera due to START_CAM") 
					sInteractWithVars.camInteractWith_Camera = CREATE_CAM_WITH_PARAMS("DEFAULT_SCRIPTED_CAMERA", GET_POS_FOR_IW_CAMERA(sInteractWithParams, SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)), GET_ROT_FOR_IW_CAMERA(sInteractWithParams, SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)), sInteractWithVars.sIWAnims.sCameraVars.fFOV, TRUE)
					SET_IW_CAM_STATE(IW_CAM_PROCESSING)
					SET_IW_CAMERA_SHAKE(sInteractWithParams, sInteractWithVars.camInteractWith_Camera)
				ENDIF
			ENDIF
		BREAK
		
		CASE IW_CAM_PROCESSING
			#IF IS_DEBUG_BUILD
			IF HAS_IW_CAM_BEEN_OVERRIDDEN()
				IF NOT IS_VECTOR_ZERO(vIWCamOffsetOverride)
					SET_CAM_COORD(sInteractWithVars.camInteractWith_Camera, GET_POS_FOR_IW_CAMERA(sInteractWithParams, SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)))
				ENDIF
				IF NOT IS_VECTOR_ZERO(vIWCamRotOverride)
					SET_CAM_ROT(sInteractWithVars.camInteractWith_Camera, GET_ROT_FOR_IW_CAMERA(sInteractWithParams, SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)))
				ENDIF
				PRINTLN("PROCESS_INTERACT_WITH_CAMERAS - vIWCamOffsetOverride: ", vIWCamOffsetOverride, " vIWCamRotOverride: ", vIWCamRotOverride, " HAS_IW_CAM_BEEN_OVERRIDDEN(): ", HAS_IW_CAM_BEEN_OVERRIDDEN())
			ENDIF
			#ENDIF
			
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_LOOK_BEHIND)
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_LOOK_LR)
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_NEXT_CAMERA)
			DISABLE_CONTROL_ACTION(CAMERA_CONTROL, INPUT_LOOK_UD)
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_PHONE)
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_SELECT_WEAPON)
	
			IF SHOULD_IW_CAM_MOVE_FROM_HOLD(sInteractWithParams, fPhase)
			AND NOT HAS_IW_CAM_BEEN_OVERRIDDEN()
				SET_IW_CAM_STATE(IW_CAM_CLEAN_UP)
			ENDIF
		BREAK
		
		CASE IW_CAM_CLEAN_UP
			CLEANUP_INTERACT_WITH_CAMERA(FALSE)
		BREAK
	ENDSWITCH
ENDPROC

FUNC BOOL SHOULD_SKIP_INTERACT_WITH_SEQUENCE(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF IS_INTERACT_WITH_INSTANT(sInteractWithParams)
		RETURN TRUE
	ENDIF
	
	IF SHOULD_INTERACT_WITH_PRESET_BE_SKIPPED_IF_POSITION_IS_OCCUPIED(sInteractWithParams.iInteractWith_AnimPreset)
		IF NOT IS_INTERACTION_START_POSITION_CLEAR(sInteractWithVars.vInteractWith_PlayerStartPos)
			PRINTLN("[InteractWith] SHOULD_SKIP_INTERACT_WITH_SEQUENCE | Skipping interact-with due to IS_INTERACTION_START_POSITION_CLEAR")
			RETURN FALSE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL HAS_INTERACT_WITH_BUTTON_BEEN_PRESSED(INTERACT_WITH_PARAMS& sInteractWithParams)

	IF DOES_INTERACT_WITH_REQUIRE_PHONE_ACTIVATION(sInteractWithParams)
		RETURN IS_CALLING_CONTACT(CHAR_MP_DETONATEPHONE)
	ENDIF

	IF IS_INTERACT_WITH_ANIM_PRESET_A_HOLD_INPUT(sInteractWithParams.iInteractWith_AnimPreset, sInteractWithParams.iInteractWith_AltAnimSet)
		RETURN IS_DISABLED_CONTROL_PRESSED(PLAYER_CONTROL, INPUT_CONTEXT)
	ELSE
		RETURN IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_CONTEXT)
	ENDIF
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_LOOPING_ANIMATION_END(INTERACT_WITH_PARAMS& sInteractWithParams)

	#IF IS_DEBUG_BUILD
	IF bInteractWithDebug
		// Some debug to comment back in if you need an infinite loop - useful for testing some multi-client things
//		IF IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD2)
//			RETURN TRUE
//		ELSE
//			RETURN FALSE
//		ENDIF
	ENDIF
	#ENDIF
	
	IF IS_INTERACT_WITH_ANIM_PRESET_A_HOLD_INPUT(sInteractWithParams.iInteractWith_AnimPreset, sInteractWithParams.iInteractWith_AltAnimSet)
		IF NOT IS_DISABLED_CONTROL_PRESSED(PLAYER_CONTROL, INPUT_CONTEXT)
			PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_LOOPING_ANIMATION_END | Ending looping section because the button is no longer held")
			RETURN TRUE
		ENDIF
	ENDIF
	
	IF NOT DOES_CURRENT_INTERACT_WITH_HAVE_A_LOOPING_SECTION(sInteractWithParams)
		PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_LOOPING_ANIMATION_END | The current interaction is no longer set to have a looping section")
		RETURN TRUE
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__StopLoopingASAP)
		PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_LOOPING_ANIMATION_END | Ending looping section due to ciINTERACT_WITH_PARAMS_RUNTIME_BS__StopLoopingASAP")
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

//FUNC STRING GET_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_STATE_NAME(INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE state)
//	SWITCH state
//		CASE INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__INIT
//			RETURN "INIT"
//		CASE INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__IDLE
//			RETURN "IDLE"			
//		CASE INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__PLANTING
//			RETURN "PLANTING"			
//		CASE INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__EXITING
//			RETURN "EXITING"			
//	ENDSWITCH
//	
//	RETURN "INVALID STATE"
//ENDFUNC
//PROC SET_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_STATE(INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE newState, BOOL bDontChangeAnim = FALSE)
//	IF MC_playerBD_1[iLocalPart].eiInteractWith_PlantExplosivesState != newState
//		MC_playerBD_1[iLocalPart].eiInteractWith_PlantExplosivesState = newState
//		PRINTLN("[InteractWith][PlantExplosives] Setting state to ", GET_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_STATE_NAME(newState))
//		
//		IF bDontChangeAnim
//			eiInteractWith_PlantExplosivesState_LOCAL = MC_playerBD_1[iLocalPart].eiInteractWith_PlantExplosivesState
//		ENDIF
//	ENDIF
//ENDPROC
//
//FUNC BOOL SHOULD_SKIP_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_ANIM(INTERACT_WITH_PARAMS& sInteractWithParams)
//	
//	FLOAT fPhaseToUse = 1.0
//	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
//		fPhaseToUse = 0.79
//	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
//		fPhaseToUse = 0.83
//	ENDIF
//	
//	IF HAS_ANIM_BREAKOUT_EVENT_FIRED()
//	OR GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene) > fPhaseToUse
//		IF IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_ATTACK2)
//		OR sInteractWithVars.iInteractWith_ObjectsPlacedLocalCounter + 1 >= GET_CURRENT_INTERACT_WITH_NUM_PROPS_TO_SPAWN(sInteractWithParams)
//			RETURN TRUE
//		ENDIF
//	ENDIF
//	
//	RETURN FALSE
//ENDFUNC

PROC PROCESS_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	// NEEDS TO BE REWORKED TO WORK WITH THE NEW SYSTEM IF WE NEED THESE ANIMS FROM THE LEGACY CONTROLLER AGAIN //
	UNUSED_PARAMETER(sInteractWithParams)
	
//	INT iProgress
//	BOOL bFinished = FALSE
//	TEXT_LABEL_15 tlHelpLabel = "MC_PLCV_PL"
//	
//	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
//		iProgress = MC_serverBD_1.iCurrentVaultDoorPlantedExplosives_LeftSide
//		
//	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
//		iProgress = MC_serverBD_1.iCurrentVaultDoorPlantedExplosives_RightSide
//		
//	ENDIF
//	
//	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_LOOK_BEHIND)
//	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_PHONE)
//	
//	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_MOVE_LR)
//	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_MOVE_UD)
//	
//	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_ATTACK)
//	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_ATTACK2)
//	
//	SWITCH MC_playerBD_1[iLocalPart].eiInteractWith_PlantExplosivesState
//		CASE INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__INIT
//			sInteractWithVars.iInteractWith_ObjectsPlacedLocalCounter = iProgress
//			SET_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_STATE(INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__IDLE, TRUE)
//		BREAK
//		
//		CASE INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__IDLE
//		
//			IF sInteractWithVars.iInteractWith_ObjectsPlacedLocalCounter != iProgress
//			AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SkippedTransition)
//				PRINTLN("[InteractWith][PlantExplosives] MISMATCH! Wait for serverBD... sInteractWithVars.iInteractWith_ObjectsPlacedLocalCounter is ", sInteractWithVars.iInteractWith_ObjectsPlacedLocalCounter, " / iProgress is ", iProgress)
//				EXIT
//			ENDIF
//			
//			IF IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_ATTACK2)
//			OR IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SkippedTransition)
//				IF iProgress < GET_CURRENT_INTERACT_WITH_NUM_PROPS_TO_SPAWN(sInteractWithParams)
//					SET_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_STATE(INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__PLANTING)
//					IF IS_HELP_MESSAGE_BEING_DISPLAYED()
//						CLEAR_HELP()
//					ENDIF
//				ELSE
//					PRINTLN("[InteractWith][PlantExplosives] Already planted all of the bombs")
//				ENDIF
//			ELSE
//				IF iProgress + 1 = GET_CURRENT_INTERACT_WITH_NUM_PROPS_TO_SPAWN(sInteractWithParams)
//					tlHelpLabel = "MC_PLCV_PLF"
//				ELSE
//					tlHelpLabel += iProgress
//				ENDIF
//				
//				IF NOT IS_HELP_MESSAGE_BEING_DISPLAYED()
//					IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
//						DISPLAY_MINIGAME_PROMPT(tlHelpLabel,  sInteractWithParams.iObjectiveObjectIndex, TRUE)
//					ELSE
//						DISPLAY_HELP_TEXT_THIS_FRAME(tlHelpLabel, TRUE)
//					ENDIF
//				ENDIF
//			ENDIF
//		BREAK
//	
//		CASE INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__PLANTING
//			IF eiInteractWith_PlantExplosivesState_LOCAL = MC_playerBD_1[iLocalPart].eiInteractWith_PlantExplosivesState
//			AND (NOT IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
//			OR SHOULD_SKIP_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_ANIM(sInteractWithParams))
//				
//				TRANSFER_SPAWNED_INTERACT_WITH_PROP_TO_PERSISTENT_PROP(sInteractWithParams, iProgress)
//				sInteractWithVars.iInteractWith_ObjectsPlacedLocalCounter = iProgress + 1
//				
//				IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT 
//					BROADCAST_FMMC_INTERACT_WITH_EVENT(sInteractWithParams.iObjectiveObjectIndex, FALSE, FALSE, TRUE, FALSE)
//				ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
//					BROADCAST_FMMC_INTERACT_WITH_EVENT(sInteractWithParams.iObjectiveObjectIndex, FALSE, FALSE, FALSE, TRUE)
//				ENDIF
//				
//				IF iProgress + 1 >= GET_CURRENT_INTERACT_WITH_NUM_PROPS_TO_SPAWN(sInteractWithParams)
//					bFinished = TRUE
//				ENDIF
//				
//				IF bFinished
//					PRINTLN("[InteractWith][PlantExplosives] Finished planting all explosives!")
//					SET_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_STATE(INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__EXITING)
//					SET_BIT(iLocalBoolCheck32, LBOOL32_COMPLETED_CASINO_VAULT_DOOR_BOMB_PLANT)
//					EXIT
//				ELSE
//					PRINTLN("[InteractWith][PlantExplosives] Finished planting this one!")
//					SET_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_STATE(INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__IDLE)
//				ENDIF
//				
//				IF SHOULD_SKIP_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_ANIM(sInteractWithParams)
//					SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SlowBlendIn)
//					SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SlowBlendOut)
//					SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SkippedTransition)
//					PROCESS_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES(sInteractWithParams)
//					EXIT
//				ENDIF
//			ENDIF
//		BREAK
//		
//		CASE INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__EXITING
//		
//			IF HAS_ANIM_BREAKOUT_EVENT_FIRED()
//			OR (NOT IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene))
//			OR GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene) > 0.7
//				CLEAR_PED_TASKS(LocalPlayerPed)
//				SET_INTERACT_WITH_STATE(IW_STATE_COMPLETED)
//				SET_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_STATE(INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__INIT)
//			ENDIF
//			
//			EXIT
//	ENDSWITCH
//	
//	IF eiInteractWith_PlantExplosivesState_LOCAL != MC_playerBD_1[iLocalPart].eiInteractWith_PlantExplosivesState
//	OR NOT IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
//	OR IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SkippedTransition)
//	
//		CACHE_ANIM_INFO_FOR_INTERACT_WITH(sInteractWithParams)
//		
//		BOOL bLooping = (MC_playerBD_1[iLocalPart].eiInteractWith_PlantExplosivesState = INTERACT_WITH_PLANT_CASINO_DOOR_EXPLOSIVE_STATE__IDLE)
//		BOOL bSkippedTransition = IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SkippedTransition)
//		
//		IF SET_UP_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, DEFAULT, bLooping, FALSE, DEFAULT, INSTANT_BLEND_IN, DEFAULT, INSTANT_BLEND_OUT, FALSE)
//			IF bSkippedTransition
//			AND iProgress + 1 < ciINTERACT_WITH__MAX_SPAWNED_PROPS
//				IF NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iProgress + 1])
//					OBJECT_INDEX oiNextBomb = NET_TO_OBJ(MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iProgress + 1])
//					PRINTLN("[InteractWith][PlantExplosives] Making the bomb visible now because we'll be skipping its 'Create' tag!")
//					SET_ENTITY_VISIBLE(oiNextBomb, TRUE)
//				ENDIF
//			ENDIF
//		
//			START_INTERACT_WITH_SYNC_SCENE(sInteractWithParams)
//			eiInteractWith_PlantExplosivesState_LOCAL = MC_playerBD_1[iLocalPart].eiInteractWith_PlantExplosivesState
//		ENDIF
//	ENDIF
//	
//	#IF IS_DEBUG_BUILD
//	IF bInteractWithDebug
//		TEXT_LABEL_63 tlDebugText
//		tlDebugText = "BD State: "
//		tlDebugText += GET_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_STATE_NAME(MC_playerBD_1[iLocalPart].eiInteractWith_PlantExplosivesState)
//		DRAW_DEBUG_TEXT_2D(tlDebugText, <<0.25, 0.75, 0.5>>)
//		
//		tlDebugText = "Lc State: "
//		tlDebugText += GET_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES_STATE_NAME(eiInteractWith_PlantExplosivesState_LOCAL)
//		DRAW_DEBUG_TEXT_2D(tlDebugText, <<0.25, 0.775, 0.5>>)
//		
//		tlDebugText = "Left Side: "
//		tlDebugText += MC_serverBD_1.iCurrentVaultDoorPlantedExplosives_LeftSide
//		tlDebugText += " | Right Side: "
//		tlDebugText += MC_serverBD_1.iCurrentVaultDoorPlantedExplosives_RightSide
//		DRAW_DEBUG_TEXT_2D(tlDebugText, <<0.25, 0.8, 0.5>>)
//	ENDIF
//	#ENDIF
ENDPROC

FUNC BOOL IS_PLAYER_CLOSE_ENOUGH_TO_INTERACT_WITH_OBJECT(INTERACT_WITH_PARAMS& sInteractWithParams, VECTOR vTargetPos)
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__ACTIVATE_EXPLOSIVES
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__BEAMHACK_IN_VEHICLE
		RETURN TRUE
	ENDIF
	
	RETURN VDIST2(GET_ENTITY_COORDS(LocalPlayerPed, FALSE), vTargetPos) <= GET_INTERACTION_DISTANCE_FROM_OBJECT(sInteractWithParams) 
ENDFUNC

FUNC FLOAT GET_INTERACT_WITH_DISTANCE_ALLOWED(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__HOLD_BUTTON
		CASE ciINTERACT_WITH_PRESET__PUSH_DAILY_CASH_BUTTON
			RETURN 0.2955
			
		CASE ciINTERACT_WITH_PRESET__SEARCH_FLOOR_GENERIC
			RETURN 0.35
			
		CASE ciINTERACT_WITH_PRESET__USE_KEY_ON_DOOR
			RETURN 0.4
					
		CASE ciINTERACT_WITH_PRESET__USE_KEYCARD
			SWITCH sInteractWithParams.iInteractWith_AltAnimSet
				CASE ciIW_ALTANIMSET__USEKEYCARD_SYNCLOCKSTYLE_B RETURN 0.5
			ENDSWITCH
		BREAK
		CASE ciINTERACT_WITH_PRESET__SEARCH_BROKEN_LAPTOP
			RETURN 0.089
		BREAK
		CASE ciINTERACT_WITH_PRESET__SEARCH_PAPERWORK
			RETURN 0.089
		BREAK
	ENDSWITCH
	
	IF SHOULD_INTERACT_WITH_SYNC_SCENE_BE_ALIGNED_BASED_ON_PLAYER_POSITION(sInteractWithParams)
		RETURN 0.3
	ENDIF
	
	IF SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)
		RETURN 0.1
	ENDIF

	RETURN 0.125
ENDFUNC

PROC BLOCK_INTERACT_WITH_CONFLICTING_INPUTS()
	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_CONTEXT)
	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_WEAPON_SPECIAL_TWO)
	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_HORN, TRUE)
ENDPROC

PROC INTERACT_WITH_MISC_PRE_STATE_MACHINE_PROCESSING(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	INT iSpawnedProp
	FOR iSpawnedProp = 0 TO (GET_CURRENT_INTERACT_WITH_NUM_PROPS_TO_SPAWN(sInteractWithParams) - 1)
		IF GET_MODEL_NAME_FOR_CURRENT_INTERACT_WITH_SPAWNED_PROP(sInteractWithParams, iSpawnedProp) != DUMMY_MODEL_FOR_SCRIPT
			REQUEST_MODEL(GET_MODEL_NAME_FOR_CURRENT_INTERACT_WITH_SPAWNED_PROP(sInteractWithParams, iSpawnedProp))
		ENDIF
	ENDFOR
	
	sInteractWithVars.iInteractWith_ObjectiveTextToUse = ciObjectiveText_Primary
	
	IF sInteractWithVars.bInteractWith_Cancelled
		// Set this bool in interact with params so that outside systems can check it to know if the Interact-With function returned TRUE because it finished or because it was cancelled/failed
		PRINTLN("[InteractWith] Interaction was cancelled!")
		SET_BIT(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__InteractionCancelled)
	ENDIF
	
	PROCESS_INTERACT_WITH_ATTACHED_VEHICLE(sInteractWithParams)
	
ENDPROC

PROC HEAD_TO_INTERACT_WITH_POSITION(INTERACT_WITH_PARAMS& sInteractWithParams, BOOL bForceTask = FALSE)
	
	UNUSED_PARAMETER(sInteractWithParams)
	
	IF NOT DOES_CURRENT_INTERACT_WITH_FEATURE_A_PLAYER_ANIM()
		EXIT
	ENDIF
	
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__QuickBlend)
		EXIT
	ENDIF
	
	IF IS_PED_MOVING_FAST_FOR_INTERACT_WITH()
		PRINTLN("[InteractWith] HEAD_TO_INTERACT_WITH_POSITION | Using FORCE_PED_MOTION_STATE to force the player into motion state MS_ON_FOOT_WALK")
		FORCE_PED_MOTION_STATE(LocalPlayerPed, MS_ON_FOOT_WALK)
	ENDIF
	
	IF NOT bForceTask
		IF IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_FOLLOW_NAV_MESH_TO_COORD)
		OR IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_GO_STRAIGHT_TO_COORD)
			EXIT
		ENDIF
	ENDIF
	
	// Stop/slow down the player if needed
	CLEAR_PED_TASKS(LocalPlayerPed)
	TASK_GO_STRAIGHT_TO_COORD(LocalPlayerPed, sInteractWithVars.vInteractWith_PlayerStartPos, PEDMOVE_WALK, 6000, sInteractWithVars.fInteractWith_RequiredHeading, 0.01)
	
	PRINTLN("[InteractWith] HEAD_TO_INTERACT_WITH_POSITION | Tasking player to go straight to coords ", sInteractWithVars.vInteractWith_PlayerStartPos)
	
ENDPROC

FUNC BOOL INTERACT_WITH_DESTROY_ALL_PERSISTENT_PROPS(BOOL bCreateExplosionEffect = FALSE)
	INT iPersistentProp
	
	INT iPart = -1
	WHILE DO_PARTICIPANT_LOOP(iPart)
		FOR iPersistentProp = 0 TO MC_PlayerBD_1[iPart].iInteractWith_NumPersistentProps - 1
			OBJECT_INDEX oiPersistentProp = GET_INTERACT_WITH_PERSISTENT_PROP(iPersistentProp, iPart)
			
			IF DOES_ENTITY_EXIST(oiPersistentProp)
				IF NETWORK_HAS_CONTROL_OF_ENTITY(oiPersistentProp)
					IF bCreateExplosionEffect
						ADD_EXPLOSION(GET_ENTITY_COORDS(oiPersistentProp), EXP_TAG_HI_OCTANE, 0.5)
					ENDIF
					
					DELETE_OBJECT(oiPersistentProp)
					PRINTLN("[InteractWith] INTERACT_WITH_DESTROY_ALL_PERSISTENT_PROPS - Exploded prop ", iPersistentProp, " from participant ", iPart, "'s list!")
				ENDIF
			ENDIF
		ENDFOR
	ENDWHILE
	
	RETURN TRUE
ENDFUNC

PROC START_INTERACT_WITH_ANIM_STAGE(INTERACT_WITH_ANIM_STAGE eStage, INTERACT_WITH_PARAMS &sInteractWithParams)
	SET_INTERACT_WITH_ANIM_STAGE(eStage)
	SET_INTERACT_WITH_STATE(IW_STATE_PREPARING_ANIMATION, sInteractWithParams)
	SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__RecallInteractWith)
ENDPROC

PROC QUEUE_NEXT_INTERACT_WITH_PRESET_SUB_ANIM(INT iNextSubAnim)
	sInteractWithVars.iInteractWith_NextSubAnimPreset = iNextSubAnim
	PRINTLN("[InteractWith] QUEUE_NEXT_INTERACT_WITH_PRESET_SUB_ANIM | Queuing up to move onto subanim ", iNextSubAnim, " after subanim ", sInteractWithVars.iInteractWith_SubAnimPreset, " is complete!")
ENDPROC

//PURPOSE: Transition the player to a preset sub anim for their current Interact-With. Use the iNextSubAnim parameter to pass in a sub anim to move onto automatically once iSubAnim has been completed.
PROC PLAY_INTERACT_WITH_PRESET_SUB_ANIM(INTERACT_WITH_PARAMS& sInteractWithParams, INT iSubAnim, INT iNextSubAnim = -1)

	UNUSED_PARAMETER(sInteractWithParams)
	
	PRINTLN("[InteractWith] PLAY_INTERACT_WITH_PRESET_SUB_ANIM | Starting sub anim ", iSubAnim)
	sInteractWithVars.iInteractWith_SubAnimPreset = iSubAnim
	
	IF iNextSubAnim > -1
		QUEUE_NEXT_INTERACT_WITH_PRESET_SUB_ANIM(iNextSubAnim)
	ELSE
		IF sInteractWithVars.iInteractWith_NextSubAnimPreset > -1
			PRINTLN("[InteractWith] PLAY_INTERACT_WITH_PRESET_SUB_ANIM | Clearing queued subanim (previously ", sInteractWithVars.iInteractWith_NextSubAnimPreset, ")!")
			sInteractWithVars.iInteractWith_NextSubAnimPreset = -1
		ENDIF
	ENDIF
	
	sInteractWithVars.sInteractWith_SubEnterAnim = ""
	sInteractWithVars.sInteractWith_SubLoopingAnim = ""
	sInteractWithVars.sInteractWith_SubExitAnim = ""
	
	IF sInteractWithVars.eInteractWith_CurrentState	!= IW_STATE_IDLE
	AND sInteractWithVars.eInteractWith_CurrentState != IW_STATE_INIT
	AND sInteractWithVars.eInteractWith_CurrentState != IW_STATE_WALKING
	AND sInteractWithVars.eInteractWith_CurrentState != IW_STATE_TURNING
		START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__ENTER, sInteractWithParams) // Go into the Enter stage of this new subanim
	ENDIF
	
ENDPROC

PROC PLAY_INTERACT_WITH_SUB_ANIM(INTERACT_WITH_PARAMS& sInteractWithParams, STRING sEnterAnim, STRING sLoopingAnim, STRING sExitAnim)

	UNUSED_PARAMETER(sInteractWithParams)
	
	PRINTLN("[InteractWith] PLAY_INTERACT_WITH_SUB_ANIM | sEnterAnim: ", sEnterAnim, " / sLoopingAnim: ", sLoopingAnim, " / sExitAnim: ", sExitAnim)
	sInteractWithVars.iInteractWith_SubAnimPreset = 0
	sInteractWithVars.sInteractWith_SubEnterAnim = sEnterAnim
	sInteractWithVars.sInteractWith_SubLoopingAnim = sLoopingAnim
	sInteractWithVars.sInteractWith_SubExitAnim = sExitAnim
	
	IF sInteractWithVars.eInteractWith_CurrentState	!= IW_STATE_IDLE
	AND sInteractWithVars.eInteractWith_CurrentState != IW_STATE_INIT
	AND sInteractWithVars.eInteractWith_CurrentState != IW_STATE_WALKING
	AND sInteractWithVars.eInteractWith_CurrentState != IW_STATE_TURNING
		START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__ENTER, sInteractWithParams) // Go into the Enter stage of this new subanim
	ENDIF
	
ENDPROC

PROC START_INTERACT_WITH(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
		PRINTLN("[InteractWith] START_INTERACT_WITH | Starting Object Minigame Interact-With sequence on Object ", sInteractWithParams.iObjectiveObjectIndex, " =================================================================================================== ")
	ELIF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsInteractable)
		PRINTLN("[InteractWith] START_INTERACT_WITH | Starting Interactable Interact-With sequence on Interactable ", sInteractWithParams.iInteractableIndex, " =================================================================================================== ")
	ELSE
		PRINTLN("[InteractWith] START_INTERACT_WITH | Starting custom Interact-With sequence", " =================================================================================================== ")
		DEBUG_PRINTCALLSTACK()
	ENDIF
	
	IF SHOULD_INTERACT_WITH_SEQUENCE_QUICKBLEND(sInteractWithParams)
		SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__QuickBlend)
		PRINTLN("[InteractWith_SPAM] START_INTERACT_WITH | Setting ciInteractWith_Bitset__QuickBlend for object ", sInteractWithParams.iObjectiveObjectIndex)
	ENDIF
	
	IF NOT HAS_NET_TIMER_STARTED(sInteractWithVars.stInteractWith_BailTimer)
		REINIT_NET_TIMER(sInteractWithVars.stInteractWith_BailTimer)
		PRINTLN("[InteractWith_SPAM] START_INTERACT_WITH | Starting bail timer!")
	ENDIF
	
	IF NOT SHOULD_SKIP_INTERACT_WITH_SEQUENCE(sInteractWithParams)

		sInteractWithVars.iInteractWith_StartInteractionImmediately = -1
		
		sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity = GET_ENTITY_ATTACHED_TO(sInteractWithParams.oiInteractWithEntity)
		sInteractWithVars.oiInteractWith_CachedInteractWithEntity = sInteractWithParams.oiInteractWithEntity
		
		sInteractWithVars.iInteractWith_CachedAnimPreset = sInteractWithParams.iInteractWith_AnimPreset
		sInteractWithVars.iInteractWith_SubAnimPreset = GET_INTERACT_WITH_INITIAL_SUB_ANIM(sInteractWithParams)
		
		sInteractWithVars.vInteractWith_CachedSyncScenePos = <<0,0,0>>
		sInteractWithVars.vInteractWith_CachedSyncSceneRot = <<0,0,0>>

		IF MC_playerBD_1[iLocalPart].iInteractWithSyncedScene != -1
			NETWORK_STOP_SYNCHRONISED_SCENE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
			PRINTLN("[InteractWith] START_INTERACT_WITH | Stopping existing scene!")
		ENDIF
		
		IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
		AND sInteractWithParams.iObjectiveObjectIndex > -1
		AND NOT IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsBackgroundAnim)
			SET_OBJECT_HACKING(sInteractWithParams.iObjectiveObjectIndex)
			sInteractWithVars.iInteractWith_CachedObjectiveObjIndex = sInteractWithParams.iObjectiveObjectIndex
		ENDIF
		
		IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
			HEAD_TO_INTERACT_WITH_POSITION(sInteractWithParams, TRUE)
		ENDIF
		
		SET_IW_CAM_STATE(IW_CAM_WAITING)
		SET_INTERACT_WITH_STATE(IW_STATE_INIT, sInteractWithParams)
		
	ELSE
		SET_INTERACT_WITH_STATE(IW_STATE_COMPLETED, sInteractWithParams)
		PRINTLN("[InteractWith] START_INTERACT_WITH | Skipping animation due to SHOULD_SKIP_INTERACT_WITH_SEQUENCE")
		
		IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
			SET_OBJECT_HACKING(sInteractWithParams.iObjectiveObjectIndex)
			sInteractWithVars.iInteractWith_CachedObjectiveObjIndex = sInteractWithParams.iObjectiveObjectIndex
		ENDIF
		
		IF NOT DOES_CURRENT_INTERACT_WITH_HAVE_NO_ANIM(sInteractWithParams)
			//Skipping as a failsafe - cover it up with an anim
			TASK_PLAY_ANIM(LocalPlayerPed, sInteractWithVars.sInteractWith_FailsafeDictionary, sInteractWithVars.sInteractWith_FailsafeAnimName, NORMAL_BLEND_IN, SLOW_BLEND_OUT, DEFAULT, AF_HIDE_WEAPON, 0, FALSE)
		ENDIF
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CUT_OUT_PAINTING
		IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
			IF IS_BIT_SET(iObjPaintingForceRightHandBS, sInteractWithParams.iObjectiveObjectIndex)
				sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__CUTPAINTING_RIGHTHAND
			ELIF IS_BIT_SET(iObjPaintingForceLeftHandBS, sInteractWithParams.iObjectiveObjectIndex)
				sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__CUTPAINTING_LEFTHAND
			ENDIF
		ELSE
			IF IS_BIT_SET(iInteractablePaintingForceRightHandBS, sInteractWithParams.iInteractableIndex)
				sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__CUTPAINTING_RIGHTHAND
			ELIF IS_BIT_SET(iInteractablePaintingForceLeftHandBS, sInteractWithParams.iInteractableIndex)
				sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__CUTPAINTING_LEFTHAND
			ENDIF
		ENDIF
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_CASINO_TUNNEL_EXPLOSIVE
		BROADCAST_FMMC_INTERACT_WITH_EVENT(sInteractWithParams.iObjectiveObjectIndex, FALSE, FALSE, FALSE, FALSE, iLocalPart)
		SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed, FALSE, FALSE)
		SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
		SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__HidPlayerWeaponForEndCutscene)
		PRINTLN("[InteractWith] Hiding player weapon and setting ciInteractWith_Bitset__HidPlayerWeaponForEndCutscene")
		
	ENDIF
	
ENDPROC

FUNC BOOL GET_INTERACT_WITH_INFO_AND_LOAD_ANIMS(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF NOT DOES_ENTITY_EXIST(sInteractWithParams.oiInteractWithEntity)
		PRINTLN("[InteractWith] GET_INTERACT_WITH_INFO_AND_LOAD_ANIMS | Bailing for now because sInteractWithParams.oiInteractWithEntity doesn't exist!")
		RETURN FALSE
	ENDIF
	
	CACHE_ANIM_INFO_FOR_INTERACT_WITH(sInteractWithParams)
	sInteractWithVars.sInteractWith_AudioBankName = GET_INTERACT_WITH_AUDIO_BANK(sInteractWithParams)
	
	sInteractWithVars.sInteractWith_FailsafeDictionary = GET_INTERACT_WITH_PLAYER_FAILSAFE_ANIM_DICT(sInteractWithParams)
	sInteractWithVars.sInteractWith_FailsafeAnimName = GET_INTERACT_WITH_PLAYER_FAILSAFE_ANIM_NAME(sInteractWithParams)
	
	sInteractWithVars.vInteractWith_PlayerStartPos = <<0,0,0>>
	sInteractWithVars.vInteractWith_PlayerStartRot = <<0,0,0>>
	sInteractWithVars.fInteractWith_RequiredHeading = GET_HEADING_FROM_ENTITIES_LA(LocalPlayerPed, sInteractWithParams.oiInteractWithEntity)
	
	sInteractWithVars.fInteractWith_DistanceAllowed = GET_INTERACT_WITH_DISTANCE_ALLOWED(sInteractWithParams)
	sInteractWithVars.fInteractWith_StartPhase = GET_INTERACT_WITH_START_PHASE(sInteractWithParams)
	
	sInteractWithVars.viInteractWith_LinkedVehicle = GET_INTERACT_WITH_LINKED_VEHICLE_FROM_PARAMS(sInteractWithParams)
	sInteractWithVars.piInteractWith_LinkedPed = GET_INTERACT_WITH_LINKED_PED_FROM_PARAMS(sInteractWithParams)
	sInteractWithVars.oiInteractWith_LinkedDynoprop = GET_INTERACT_WITH_LINKED_DYNOPROP_FROM_PARAMS(sInteractWithParams)
	sInteractWithVars.oiInteractWith_AttachedObject = GET_INTERACT_WITH_ATTACHED_OBJECT_FROM_PARAMS(sInteractWithParams)
	
	INT i
	FOR i = 0 TO GET_CURRENT_INTERACT_WITH_NUM_LINKED_OBJECTS(sInteractWithParams) - 1
		sInteractWithVars.oiInteractWith_LinkedObjects[i] = GET_INTERACT_WITH_LINKED_OBJECT_FROM_PARAMS(sInteractWithParams, i)
	ENDFOR
	
	// Cache the alignment entity if we need one
	IF NOT DOES_ENTITY_EXIST(sInteractWithVars.eiInteractWith_CachedSceneAlignmentEntities[sInteractWithParams.iNetworkedObjectIndex])
		sInteractWithVars.eiInteractWith_CachedSceneAlignmentEntities[sInteractWithParams.iNetworkedObjectIndex] = FIND_INTERACT_WITH_SCENE_ALIGNMENT_ENTITY(sInteractWithParams)
	
		#IF IS_DEBUG_BUILD
		IF DOES_ENTITY_EXIST(sInteractWithVars.eiInteractWith_CachedSceneAlignmentEntities[sInteractWithParams.iNetworkedObjectIndex])
			PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_INFO_AND_LOAD_ANIMS | Caching alignment entity for networked object ", sInteractWithParams.iNetworkedObjectIndex, " / ", FMMC_GET_MODEL_NAME_FOR_DEBUG(GET_ENTITY_MODEL(sInteractWithVars.eiInteractWith_CachedSceneAlignmentEntities[sInteractWithParams.iNetworkedObjectIndex])))
		ELSE
			PRINTLN("[InteractWith] GET_INTERACT_WITH_INFO_AND_LOAD_ANIMS | COULDN'T FIND ALIGNMENT ENTITY FOR NETWORKED OBJ ", sInteractWithParams.iNetworkedObjectIndex)
		ENDIF
		#ENDIF
	ELSE
		#IF IS_DEBUG_BUILD
		IF IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD5)
			DRAW_DEBUG_SPHERE(GET_ENTITY_COORDS(sInteractWithVars.eiInteractWith_CachedSceneAlignmentEntities[sInteractWithParams.iNetworkedObjectIndex]), 1.5, 0, 0, 255, 100)
		ENDIF
		#ENDIF
	ENDIF
	
	IF NOT IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsInteractable) // Interactables don't need a prompt as part of Interact-With, they handle it as part of Interactable every-frame processing
	AND NOT IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsBackgroundAnim) // Background anims don't need a prompt as part of Interact-With, the prompt for this will be handled within that object minigame separately
		sInteractWithVars.tlInteractWith_Object = GET_INTERACT_WITH_PROMPT(sInteractWithParams.iInteractWith_AnimPreset, sInteractWithParams.iInteractWith_AltAnimSet, sInteractWithParams.iObjectiveObjectIndex)
	ELSE
		sInteractWithVars.tlInteractWith_Object = ""
	ENDIF
	
	sInteractWithVars.iInteractWith_LastFrameProcessed = GET_FRAME_COUNT()
	
	// Load anims
	BOOL bAnimsLoaded
	IF NOT DOES_CURRENT_INTERACT_WITH_HAVE_NO_ANIM(sInteractWithParams)
		REQUEST_ANIM_DICT(sInteractWithVars.sIWAnims.sIW_AnimDict)
		REQUEST_ANIM_DICT(sInteractWithVars.sInteractWith_FailsafeDictionary)
		
		bAnimsLoaded = HAS_ANIM_DICT_LOADED(sInteractWithVars.sIWAnims.sIW_AnimDict)
	ENDIF
	
	// When not interacting yet, or while interacting with this particular one, grab the position and rotation here
	IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_IDLE
	OR IS_LOCAL_PLAYER_INTERACTING_WITH_THIS_OBJECT(sInteractWithParams)
		IF SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)
			IF HAS_ANIM_DICT_LOADED(sInteractWithVars.sIWAnims.sIW_AnimDict)
			AND HAS_ANIM_DICT_LOADED(sInteractWithVars.sInteractWith_FailsafeDictionary)
				IF DOES_CURRENT_INTERACT_WITH_FEATURE_A_PLAYER_ANIM()
					sInteractWithVars.vInteractWith_PlayerStartPos = GET_ANIM_INITIAL_OFFSET_POSITION(sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter, GET_INTERACT_WITH_SYNC_SCENE_COORDS(sInteractWithParams, sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter), GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION(sInteractWithParams, sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter), sInteractWithVars.fInteractWith_StartPhase)
					sInteractWithVars.vInteractWith_PlayerStartRot = GET_ANIM_INITIAL_OFFSET_ROTATION(sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter, GET_INTERACT_WITH_SYNC_SCENE_COORDS(sInteractWithParams, sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter), GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION(sInteractWithParams, sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter), sInteractWithVars.fInteractWith_StartPhase)
				ELSE
					sInteractWithVars.vInteractWith_PlayerStartPos = GET_INTERACT_WITH_SYNC_SCENE_COORDS(sInteractWithParams, "", sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter)
					sInteractWithVars.vInteractWith_PlayerStartRot = GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION(sInteractWithParams, "", sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter)
				ENDIF
				
				sInteractWithVars.fInteractWith_RequiredHeading = CONVERT_FLOAT_TO_ROTATION_VALUE(sInteractWithVars.vInteractWith_PlayerStartRot.z)
				
				IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_IDLE
					sInteractWithVars.vInteractWith_CachedInitialPlayerStartPos = sInteractWithVars.vInteractWith_PlayerStartPos
					sInteractWithVars.vInteractWith_CachedInitialPlayerStartRot = sInteractWithVars.vInteractWith_PlayerStartRot
				ENDIF
				
			ELSE
				sInteractWithVars.vInteractWith_PlayerStartPos = GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity)
				RETURN FALSE
			ENDIF
		ELSE
			sInteractWithVars.vInteractWith_PlayerStartPos = GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity)
			
		ENDIF
	ENDIF
	
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sIWAnims.sInteractWithIncludedPTFXAsset)
		REQUEST_NAMED_PTFX_ASSET(sInteractWithVars.sIWAnims.sInteractWithIncludedPTFXAsset)
		
		IF HAS_NAMED_PTFX_ASSET_LOADED(sInteractWithVars.sIWAnims.sInteractWithIncludedPTFXAsset)
			#IF IS_DEBUG_BUILD
			IF sInteractWithVars.bInteractWith_ExtraDebug
				PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_INFO_AND_LOAD_ANIMS | Successfully loaded PTFX: ", sInteractWithVars.sIWAnims.sInteractWithIncludedPTFXAsset)
			ENDIF
			#ENDIF
		ELSE
			PRINTLN("[InteractWith_SPAM] GET_INTERACT_WITH_INFO_AND_LOAD_ANIMS | Loading PTFX: ", sInteractWithVars.sIWAnims.sInteractWithIncludedPTFXAsset)
			RETURN FALSE
		ENDIF
	ENDIF
	
	RETURN bAnimsLoaded
ENDFUNC

FUNC BOOL IS_CURRENT_INTERACT_WITH_EXEMPT_FROM_BAIL_TIMER(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	#IF IS_DEBUG_BUILD
	IF NOT IS_VECTOR_ZERO(vRagPlacementVector)
	OR NOT IS_VECTOR_ZERO(vRagRotationVector)
		RETURN TRUE
	ENDIF
	#ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CUT_OUT_PAINTING
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__SYNC_LOCK_PANEL
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__VOLTAGE_MINIGAME
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__ENTER_SAFE_COMBINATION_MINIGAME
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__GLASS_CUTTING
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__INTERROGATION
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__BEAMHACK_IN_VEHICLE
		RETURN TRUE
	ENDIF
	
	IF DOES_CURRENT_INTERACT_WITH_HAVE_A_LOOPING_SECTION(sInteractWithParams)
		RETURN TRUE
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsBackgroundAnim)
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_INTERACT_WITH_BAIL(INTERACT_WITH_PARAMS& sInteractWithParams, BOOL& bShouldSkipMinigame)
	
	#IF IS_DEBUG_BUILD
	IF bInteractWithDebug
		IF IS_DEBUG_KEY_JUST_PRESSED(KEY_SEMICOLON, KEYBOARD_MODIFIER_SHIFT, "Bail InteractWith")
			PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_BAIL | Bailing because we pressed debug")
			RETURN TRUE
		ENDIF
	ENDIF
	#ENDIF
	
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__BailASAP)
		PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_BAIL | Bailing due to ciInteractWith_Bitset__BailASAP!")
		RETURN TRUE
	ENDIF
	
	IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_COMPLETED
	OR sInteractWithVars.eInteractWith_CurrentState = IW_STATE_CLEANUP_WHEN_READY
		// No need to bail if we're at the last stages
		RETURN FALSE
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
	AND MC_playerBD[iLocalPart].iObjHacking = sInteractWithParams.iObjectiveObjectIndex
		IF MC_serverBD.iObjHackPart[sInteractWithParams.iObjectiveObjectIndex] > -1
		AND MC_serverBD.iObjHackPart[sInteractWithParams.iObjectiveObjectIndex] != iLocalPart
			PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_BAIL | Bailing because we're hacking this object but the server says someone else is! MC_serverBD.iObjHackPart[", sInteractWithParams.iObjectiveObjectIndex, "]: ", MC_serverBD.iObjHackPart[sInteractWithParams.iObjectiveObjectIndex])
			RETURN TRUE
		ENDIF
	ENDIF
	
	// Haven't started yet
	IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_IDLE
		RETURN FALSE
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame) 
	AND NOT IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsBackgroundAnim)
		IF MC_playerBD[iLocalPart].iObjHacking = -1
			PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_BAIL | Bailing due to iObjHacking!")
			RETURN TRUE
		ENDIF
	
	ELIF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsInteractable)
		IF GET_FOREGROUND_INTERACTABLE_INDEX() = -1
			PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_BAIL | Bailing due to GET_FOREGROUND_INTERACTABLE_INDEX()!")
			RETURN TRUE
		ENDIF
		
	ENDIF
	
	IF IS_PED_CLIMBING(LocalPlayerPed)
	OR IS_PED_JUMPING(LocalPlayerPed)
		PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_BAIL | Bailing because we're climbing/jumping!")
		RETURN TRUE
	ENDIF
	
	IF NOT bLocalPlayerPedOk
		PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_BAIL | Player has died!")
		RETURN TRUE
	ENDIF
	
	IF NOT IS_CURRENT_INTERACT_WITH_EXEMPT_FROM_BAIL_TIMER(sInteractWithParams)
		IF HAS_NET_TIMER_STARTED(sInteractWithVars.stInteractWith_BailTimer)
			IF HAS_NET_TIMER_EXPIRED(sInteractWithVars.stInteractWith_BailTimer, ciInteractWith_BailTime)
				bShouldSkipMinigame = TRUE
				PRINTLN("[InteractWith] SHOULD_INTERACT_WITH_BAIL | Bailing because of the bail timer!")
				RETURN TRUE
			ENDIF
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC PROCESS_INTERACT_WITH_PTFX(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__DEAL_WITH_CHAIN_LOCK
			IF NOT DOES_ENTITY_EXIST(GET_INTERACT_WITH_SPAWNED_PROP(0))
				EXIT
			ENDIF
			
			SWITCH sInteractWithParams.iInteractWith_AltAnimSet
				CASE ciIW_ALTANIMSET__DEALWITHCHAIN_TORCH
					IF HAS_ANIM_EVENT_FIRED(GET_INTERACT_WITH_SPAWNED_PROP(0), HASH("FX_TURN_ON"))
						IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(sInteractWithVars.piInteractWith_PTFX[0])
							USE_PARTICLE_FX_ASSET("scr_ih_fin")
							sInteractWithVars.piInteractWith_PTFX[0] = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_ih_fin_torch_nozzle", GET_INTERACT_WITH_SPAWNED_PROP(0), (<<-0.344, 0.0, 0.093>>), (<<0.0, 0.0, 0.0>>), 1.0, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE)
							PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_PTFX | Creating scr_ih_fin_torch_nozzle")
						ENDIF
						
						IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(sInteractWithVars.piInteractWith_PTFX[1])
							USE_PARTICLE_FX_ASSET("scr_ih_fin")
							sInteractWithVars.piInteractWith_PTFX[1] = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_ih_fin_torch_lock_cutting", sInteractWithParams.oiInteractWithEntity, (<<-0.0, -0.1, -0.01>>), (<<0.0, 0.0, 0.0>>), 1.0, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE)
							PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_PTFX | Creating scr_ih_fin_torch_lock_cutting")
						ENDIF
						
					ELIF HAS_ANIM_EVENT_FIRED(GET_INTERACT_WITH_SPAWNED_PROP(0), HASH("FX_TURN_OFF"))
						IF DOES_PARTICLE_FX_LOOPED_EXIST(sInteractWithVars.piInteractWith_PTFX[0])
							STOP_PARTICLE_FX_LOOPED(sInteractWithVars.piInteractWith_PTFX[0])
							PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_PTFX | Cleaning up scr_ih_fin_torch_nozzle")
							sInteractWithVars.piInteractWith_PTFX[0] = NULL
						ENDIF
						
						IF DOES_PARTICLE_FX_LOOPED_EXIST(sInteractWithVars.piInteractWith_PTFX[1])
							STOP_PARTICLE_FX_LOOPED(sInteractWithVars.piInteractWith_PTFX[1])
							PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_PTFX | Cleaning up scr_ih_fin_torch_lock_cutting")
							sInteractWithVars.piInteractWith_PTFX[1] = NULL
						ENDIF
						
					ENDIF
				BREAK
				
				CASE ciIW_ALTANIMSET__DEALWITHCHAIN_CUTTER_AND_CONTAINER
					IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("vfx_tun_angle_grind_start"))
						IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(sInteractWithVars.piInteractWith_PTFX[0])
							USE_PARTICLE_FX_ASSET("scr_tn_tr")
							sInteractWithVars.piInteractWith_PTFX[0] = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_tn_tr_angle_grinder_sparks", GET_INTERACT_WITH_SPAWNED_PROP(0), (<<0.0, 0.25, 0.0>>), (<<0.0, 0.0, 0.0>>), 1.0, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE)
							PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_PTFX | Creating scr_tn_tr_angle_grinder_sparks")
						ENDIF
						
					ELIF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("vfx_tun_angle_grind_stop"))
						IF DOES_PARTICLE_FX_LOOPED_EXIST(sInteractWithVars.piInteractWith_PTFX[0])
							STOP_PARTICLE_FX_LOOPED(sInteractWithVars.piInteractWith_PTFX[0])
							PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_PTFX | Cleaning up scr_tn_tr_angle_grinder_sparks")
							sInteractWithVars.piInteractWith_PTFX[0] = NULL
						ENDIF
					ENDIF
				BREAK
				
			ENDSWITCH
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__DIG_SAND_PILE
			IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("vfx_tun_dig_dirt_left_start"))
				USE_PARTICLE_FX_ASSET("scr_tn_ia")
				START_NETWORKED_PARTICLE_FX_NON_LOOPED_AT_COORD("scr_tn_ia_dig_dirt_left", GET_PED_BONE_COORDS(LocalPlayerPed, BONETAG_L_HAND, <<0,0,0>>), GET_ENTITY_ROTATION(LocalPlayerPed))
				PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_PTFX | Creating effect for vfx_tun_dig_dirt_left_start")
			ENDIF
			
			IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("vfx_tun_dig_dirt_right_start"))
				USE_PARTICLE_FX_ASSET("scr_tn_ia")
				START_NETWORKED_PARTICLE_FX_NON_LOOPED_AT_COORD("scr_tn_ia_dig_dirt_right", GET_PED_BONE_COORDS(LocalPlayerPed, BONETAG_R_HAND, <<0,0,0>>), GET_ENTITY_ROTATION(LocalPlayerPed))
				PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_PTFX | Creating effect for vfx_tun_dig_dirt_right_start")
			ENDIF
			
			IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("vfx_tun_dig_dirt_forward_start"))
				USE_PARTICLE_FX_ASSET("scr_tn_ia")
				START_NETWORKED_PARTICLE_FX_NON_LOOPED_AT_COORD("scr_tn_ia_dig_dirt_forward", GET_PED_BONE_COORDS(LocalPlayerPed, BONETAG_R_HAND, <<0.0,0,0>>), GET_ENTITY_ROTATION(LocalPlayerPed))
				PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_PTFX | Creating effect for scr_tn_ia_dig_dirt_forward")
			ENDIF
		BREAK
	ENDSWITCH
	
ENDPROC

PROC PROCESS_INTERACT_WITH_PLAYER_ANIM_TAGS(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__GLASS_CUTTING
			SWITCH sInteractWithVars.iInteractWith_SubAnimPreset
				CASE ciIW_SUBANIM__GLASSCUT_SUCCESS
					IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("DELETE_VALUABLE"))
						SET_OBJECT_TO_BE_PICKED_UP_ASAP(g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iObjectToPickUpAfterMinigame) // Set it to be picked up early so we've got it by the time the anim ends
					
						IF sGlassCuttingData.iGlassCuttingLootPropIndex > -1
							PRINTLN("[InteractWith][GlassCutting] PROCESS_INTERACT_WITH_ANIMATED_PROP_TAGS - 'DELETE_VALUABLE' event fired on local player | Broadcasting to hide the loot now!")
							HIDE_PROP(sGlassCuttingData.iGlassCuttingLootPropIndex, TRUE)
						ELSE
							PRINTLN("[InteractWith][GlassCutting] PROCESS_INTERACT_WITH_ANIMATED_PROP_TAGS - 'DELETE_VALUABLE' event fired on local player | We haven't cached an index for the loot!")
						ENDIF
					ENDIF
				BREAK
			ENDSWITCH
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__OPEN_VEHICLE_TRUNK
			IF IS_PAST_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, 0.50)
				IF GET_VEHICLE_DOOR_ANGLE_RATIO(sInteractWithVars.viInteractWith_LinkedVehicle, SC_DOOR_BOOT) < 1.0
					SET_VEHICLE_DOOR_OPEN(sInteractWithVars.viInteractWith_LinkedVehicle, SC_DOOR_BOOT, FALSE, FALSE)
					SET_VEHICLE_DOOR_LATCHED(sInteractWithVars.viInteractWith_LinkedVehicle, SC_DOOR_BOOT, FALSE, TRUE)
					SET_CAR_BOOT_OPEN(sInteractWithVars.viInteractWith_LinkedVehicle)
					PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_ANIMATED_PROP_TAGS | Opening car boot!")
				ENDIF
			ENDIF
		BREAK
		
		CASE ciINTERACT_WITH_PRESET__INTERROGATION
			IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("HIT"))
				IF IS_CAM_CURRENTLY_FIRST_PERSON()
					SHAKE_GAMEPLAY_CAM("SMALL_EXPLOSION_SHAKE", 0.2 * fInteractWithHitShakeScalar)
				ELSE
					SHAKE_GAMEPLAY_CAM("SMALL_EXPLOSION_SHAKE", 0.1 * fInteractWithHitShakeScalar)
				ENDIF
				
				SWITCH sInteractWithVars.iInteractWith_SubAnimPreset
					CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_3
						APPLY_PED_DAMAGE_PACK(sInteractWithVars.piInteractWith_LinkedPed, "HOSPITAL_9", 0, 1.0)	
						TASK_LOOK_AT_ENTITY(sInteractWithVars.piInteractWith_LinkedPed, LocalPlayerPed, -1, SLF_WHILE_NOT_IN_FOV, SLF_LOOKAT_VERY_HIGH)
					BREAK
					CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_3
						APPLY_PED_DAMAGE_PACK(sInteractWithVars.piInteractWith_LinkedPed, "TD_MELEE_FRONT", 0, 1.0)						
						TASK_LOOK_AT_ENTITY(sInteractWithVars.piInteractWith_LinkedPed, LocalPlayerPed, -1, SLF_WHILE_NOT_IN_FOV, SLF_LOOKAT_VERY_HIGH)
					BREAK
					CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_4
						APPLY_PED_DAMAGE_PACK(sInteractWithVars.piInteractWith_LinkedPed, "SCR_FRANKLIN_FINB2", 0, 1.0)						
						TASK_LOOK_AT_ENTITY(sInteractWithVars.piInteractWith_LinkedPed, LocalPlayerPed, -1, SLF_WHILE_NOT_IN_FOV, SLF_LOOKAT_VERY_HIGH)
					BREAK
				ENDSWITCH
				
				SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__ReceivedSpecialCaseAnimEventA)
				PRINTLN("[InteractWith][Interrogation] PROCESS_INTERACT_WITH_ANIMATED_PROP_TAGS | Received hit event! Setting ciInteractWith_Bitset__ReceivedSpecialCaseAnimEventA! sInteractWithVars.iInteractWith_SubAnimPreset: ", sInteractWithVars.iInteractWith_SubAnimPreset)
			ENDIF
		BREAK
	ENDSWITCH
ENDPROC

FUNC BOOL SHOULD_INTERACT_WITH_ANIMATION_HIDE_HUD(INTERACT_WITH_PARAMS& sInteractWithParams)

	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__PICK_UP_GUN
		CASE ciINTERACT_WITH_PRESET__CLOTHES
		CASE ciINTERACT_WITH_PRESET__DIG_SAND_PILE
		CASE ciINTERACT_WITH_PRESET__CUTSCENE_LEAD_OUT
			RETURN TRUE
		BREAK
	ENDSWITCH
	
	RETURN FALSE
ENDFUNC

PROC PROCESS_INTERACT_WITH_ENTITY_AUDIO_ON_HIDE(INTERACT_WITH_PARAMS& sInteractWithParams)

	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__GRAB_FUSE
			PLAY_SOUND_FRONTEND(-1, "PICK_UP", "HUD_FRONTEND_DEFAULT_SOUNDSET")
		BREAK
	ENDSWITCH
	
ENDPROC

PROC PROCESS_INTERACT_WITH_ENTITY_AUDIO_ON_REVEAL(INTERACT_WITH_PARAMS& sInteractWithParams)

	UNUSED_PARAMETER(sInteractWithParams)
//	SWITCH sInteractWithParams.iInteractWith_AnimPreset
//		CASE
//
//		BREAK
//	ENDSWITCH

ENDPROC

PROC PROCESS_INTERACT_WITH_ENTITY_DURING_ANIMS(INTERACT_WITH_PARAMS& sInteractWithParams)

	FLOAT fPhase = 0.0
	IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		fPhase = GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
	ENDIF
	
	IF IS_ENTITY_VISIBLE(sInteractWithParams.oiInteractWithEntity)
		
		BOOL bReceivedHideEvent = FALSE
		IF DOES_ENTITY_HAVE_SKELETON(sInteractWithParams.oiInteractWithEntity) 
		AND DOES_ENTITY_HAVE_ANIM_DIRECTOR(sInteractWithParams.oiInteractWithEntity) 
			bReceivedHideEvent = HAS_ANIM_EVENT_FIRED(sInteractWithParams.oiInteractWithEntity, HASH("DELETE"))
		ENDIF
		
		IF bReceivedHideEvent
			PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_ENTITY_DURING_ANIMS | Hiding Interact-With entity now due to anim event!")
		ENDIF
		
		FLOAT fPropHideAfterPhase
		IF sInteractWithVars.sIWAnims.sInteractWithEntityAnims.bUsePlayerAnimPhase
			fPropHideAfterPhase = sInteractWithVars.sIWAnims.sPlayerAnims.fPropHideAfterPhase
		ELSE
			fPropHideAfterPhase = sInteractWithVars.sIWAnims.sInteractWithEntityAnims.fPropHideAfterPhase
		ENDIF
		
		// Hide the entity if needed
		IF fPropHideAfterPhase <= 1.0
		OR bReceivedHideEvent
			IF fPhase >= fPropHideAfterPhase
			OR bReceivedHideEvent
				PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_ENTITY_DURING_ANIMS | Hiding Interact-With entity now! fPropHideAfterPhase: ", fPropHideAfterPhase)
				SET_ENTITY_VISIBLE(sInteractWithParams.oiInteractWithEntity, FALSE)
				
				PROCESS_INTERACT_WITH_ENTITY_AUDIO_ON_HIDE(sInteractWithParams)
				
				IF sInteractWithParams.iObjectiveObjectIndex > -1
					SET_OBJECT_OVERRIDE_INVISIBILITY_SETTING(sInteractWithParams.iObjectiveObjectIndex, FALSE)
				ENDIF
			ENDIF
		ENDIF
		
	ELSE
		
		BOOL bReceivedShowEvent = FALSE
		IF DOES_ENTITY_HAVE_SKELETON(sInteractWithParams.oiInteractWithEntity) 
		AND DOES_ENTITY_HAVE_ANIM_DIRECTOR(sInteractWithParams.oiInteractWithEntity) 
			bReceivedShowEvent = DOES_ENTITY_HAVE_SKELETON(sInteractWithParams.oiInteractWithEntity) AND HAS_ANIM_EVENT_FIRED(sInteractWithParams.oiInteractWithEntity, HASH("CREATE"))
		ENDIF
		
		IF bReceivedShowEvent
			PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_ENTITY_DURING_ANIMS | Revealing Interact-With entity now due to anim event!")
		ENDIF
				
		FLOAT fPropHideUntilPhase
		IF sInteractWithVars.sIWAnims.sInteractWithEntityAnims.bUsePlayerAnimPhase
			fPropHideUntilPhase = sInteractWithVars.sIWAnims.sPlayerAnims.fPropHideUntilPhase
		ELSE
			fPropHideUntilPhase = sInteractWithVars.sIWAnims.sInteractWithEntityAnims.fPropHideUntilPhase
		ENDIF
		
		// Reveal the entity if needed
		IF fPropHideUntilPhase >= 0.0
		OR bReceivedShowEvent
			IF fPhase >= fPropHideUntilPhase
			OR bReceivedShowEvent
				PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_ENTITY_DURING_ANIMS | Revealing Interact-With entity now! fPropHideUntilPhase: ", fPropHideUntilPhase)
				SET_ENTITY_VISIBLE(sInteractWithParams.oiInteractWithEntity, TRUE)
				
				PROCESS_INTERACT_WITH_ENTITY_AUDIO_ON_REVEAL(sInteractWithParams)
				
				IF sInteractWithParams.iObjectiveObjectIndex > -1
					SET_OBJECT_OVERRIDE_INVISIBILITY_SETTING(sInteractWithParams.iObjectiveObjectIndex, TRUE)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	// Clear decals (bullet holes etc) when needed
	PROCESS_INTERACT_WITH_ENTITY_DECALS(sInteractWithParams, fPhase)
	
ENDPROC

PROC PROCESS_INTERACT_WITH_EXTERNAL_RENDER_TARGETS(INTERACT_WITH_PARAMS& sInteractWithParams)

	FLOAT fPhase = 0.0
	IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		fPhase = GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__INSERT_HDD
		IF fPhase >= 0.285
		AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SentExternalRenderTargetEventA)
			INT iSharedRenderTargetIndex = GET_SHARED_RENDERTARGET_INDEX_FOR_MODEL(INT_TO_ENUM(MODEL_NAMES, HASH("tr_Prop_TR_Monitor_01a")))
			
			IF iSharedRenderTargetIndex > -1
				PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_EXTERNAL_RENDER_TARGETS | Sending 'device detected' event to NAS scaleform")
				BROADCAST_FMMC_SHARED_RENDERTARGET_EVENT(ciSHARED_RT_EVENT_TYPE__PERFORM_SCALEFORM_METHOD, sSharedRTs[iSharedRenderTargetIndex].iEntityType, sSharedRTs[iSharedRenderTargetIndex].iEntityIndex, ciSHARED_RT_EVENT_METHOD__NAS_MONITOR_SHOW_DEVICE_DETECTED_SCREEN)
				SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__SentExternalRenderTargetEventA)
			ELSE
				// Couldn't find a monitor render target to affect!
			ENDIF
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_INTERACT_WITH_PLAYER()
	SET_PED_MAX_MOVE_BLEND_RATIO(LocalPlayerPed, PEDMOVEBLENDRATIO_WALK)
	DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_SELECT_WEAPON)
ENDPROC

PROC PROCESS_INTERACT_WITH_MISC(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	PROCESS_INTERACT_WITH_PLAYER()
	PROCESS_INTERACT_WITH_PTFX(sInteractWithParams)
	PROCESS_INTERACT_WITH_SOUNDS(sInteractWithParams)
	PROCESS_INTERACT_WITH_CAMERAS(sInteractWithParams)
	PROCESS_INTERACT_WITH_PLAYER_ANIM_TAGS(sInteractWithParams)
	PROCESS_INTERACT_WITH_EXTERNAL_RENDER_TARGETS(sInteractWithParams)
	PROCESS_INTERACT_WITH_MID_ANIM_CONVERSATIONS(sInteractWithParams)
	
	IF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__NeedToRefreezeInteractWithEntity)
			PRINTLN("[InteractWith_SPAM] Re-freezing Interact-With entity due to ciInteractWith_Bitset__NeedToRefreezeInteractWithEntity!")
			FREEZE_ENTITY_POSITION(sInteractWithParams.oiInteractWithEntity, TRUE)
			CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__NeedToRefreezeInteractWithEntity)
		ENDIF
	ENDIF
	
	INT iSpawnedProp
	FOR iSpawnedProp = 0 TO ciINTERACT_WITH__MAX_SPAWNED_PROPS - 1
		IF NETWORK_DOES_NETWORK_ID_EXIST(MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[iSpawnedProp])
			PROCESS_INTERACT_WITH_SPAWNED_PROP(sInteractWithParams, iSpawnedProp)
		ENDIF
	ENDFOR
	
	IF IS_ENTITY_ALIVE(sInteractWithParams.oiInteractWithEntity)
		PROCESS_INTERACT_WITH_ENTITY_DURING_ANIMS(sInteractWithParams)
	ENDIF
	
	IF SHOULD_INTERACT_WITH_HIDE_WEAPON_DURING_APPROACH(sInteractWithParams)
		IF NOT IS_BIT_SET(iLocalBoolCheck27, LBOOL27_WEAPON_HAS_BEEN_HIDDEN_BY_INTERACTION)
			WEAPON_TYPE wtCurWeapon
			GET_CURRENT_PED_WEAPON(LocalPlayerPed, wtCurWeapon)
			IF wtCurWeapon != WEAPONTYPE_UNARMED
				SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
				sInteractWithVars.wtInteractWith_StoredWeapon = wtCurWeapon
				SET_BIT(iLocalBoolCheck27, LBOOL27_WEAPON_HAS_BEEN_HIDDEN_BY_INTERACTION)
				PRINTLN("[InteractWith_SPAM] PROCESS_INTERACT_WITH_MISC | Player should now be unarmed")
			ENDIF
		ENDIF
	ENDIF
	
	// Load audio
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sInteractWith_AudioBankName)
		REQUEST_SCRIPT_AUDIO_BANK(sInteractWithVars.sInteractWith_AudioBankName)
	ENDIF
	
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.tlInteractWith_Object)
		IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED(sInteractWithVars.tlInteractWith_Object)
			CLEAR_HELP(TRUE)
		ENDIF
	ENDIF
	
	IF DOES_ENTITY_EXIST(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity)
		IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity)
			NETWORK_REQUEST_CONTROL_OF_ENTITY(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity)
		ELSE
			SET_ENTITY_NO_COLLISION_ENTITY(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity, LocalPlayerPed, FALSE)
			SET_ENTITY_NO_COLLISION_ENTITY(sInteractWithVars.eiInteractWith_CurrentSceneAlignmentEntity_AttachedEntity, sInteractWithParams.oiInteractWithEntity, FALSE)
		ENDIF
	ENDIF
	
	IF SHOULD_INTERACT_WITH_ANIMATION_HIDE_HUD(sInteractWithParams)
		IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		AND NOT HAS_INTERACT_WITH_ANIMATION_FINISHED(sInteractWithParams)
			SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__HideHUD)
		ELSE
			CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__HideHUD)
		ENDIF
	ENDIF
	
	IF SHOULD_INTERACT_WITH_MAKE_SCREEN_FADE_IN(sInteractWithParams)
		FLOAT fPhase = 0.0
		IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
			fPhase = GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		ENDIF
		
		IF fPhase >= 0.05
			IF IS_SCREEN_FADED_OUT()
				DO_SCREEN_FADE_IN(500)
				PRINTLN("[InteractWith_SPAM] PROCESS_INTERACT_WITH_MISC | Fading the screen in!")
			ENDIF
		ENDIF
	ENDIF
	
	IF NOT bIsAnySpectator
		// If this anim is designed to lead into a cutscene, head to the Completed phase ASAP here
		IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__LeadIntoCutscene)
			BOOL bReadyForCutsceneLeadIn = (sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_ENTER_ANIMATION OR sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_LOOPING_ANIMATION OR sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_EXIT_ANIMATION)
			
			IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__LeadIntoCutsceneShouldWaitUntilLoop)
				IF sInteractWithVars.eInteractWith_CurrentAnimStage != IW_ANIM_STAGE__LOOPING
					bReadyForCutsceneLeadIn = FALSE
					PRINTLN("[InteractWith_SPAM] PROCESS_INTERACT_WITH_MISC | Waiting for looping stage before going into cutscene lead-in!")
				ENDIF
			ENDIF
			
			IF SHOULD_INTERACT_WITH_WAIT_UNTIL_CONVERSATIONS_END(sInteractWithParams)
				IF IS_SCRIPTED_CONVERSATION_ONGOING()
					bReadyForCutsceneLeadIn = FALSE
					PRINTLN("[InteractWith_SPAM] PROCESS_INTERACT_WITH_MISC | Waiting for conversation to end before going into cutscene lead-in!")
					
					#IF IS_DEBUG_BUILD
					IF bInteractWithDebug
						DRAW_DEBUG_TEXT_2D("Lead-in waiting for conversation", (<<0.5, 0.5, 0.5>>), 255, 255, 255, 255)
					ENDIF
					#ENDIF
				ENDIF
			ENDIF
			
			IF bReadyForCutsceneLeadIn
				SET_PLAYER_PERFORMING_INTERACT_WITH_CUTSCENE_LEAD_IN(TRUE)
				SET_INTERACT_WITH_STATE(IW_STATE_COMPLETED, sInteractWithParams)
				
				IF sInteractWithParams.iObjectiveObjectIndex > -1
					BROADCAST_FMMC_INTERACT_WITH_EVENT(sInteractWithParams.iObjectiveObjectIndex, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, GET_LOCAL_PLAYER_CURRENT_RULE(TRUE), GET_LOCAL_PLAYER_TEAM(TRUE))
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	IF SHOULD_INTERACT_WITH_END_WITH_INPUT_GAIT(sInteractWithParams)
	AND IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
	AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__StartedInputGait)
		FLOAT fPhase = GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		
		IF fPhase >= 0.9
			CLEAR_PED_TASKS(LocalPlayerPed)
			FORCE_PED_MOTION_STATE(LocalPlayerPed, MS_ON_FOOT_WALK, FALSE, FAUS_CUTSCENE_EXIT) 
			SIMULATE_PLAYER_INPUT_GAIT(LocalPlayer, PEDMOVE_WALK * 0.2, 3500)
			SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__StartedInputGait)
			PRINTLN("[InteractWith_SPAM] PROCESS_INTERACT_WITH_MISC | Simulating player input gait!")
			
			IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__CUTSCENE_LEAD_OUT
				IF sInteractWithParams.iInteractWith_AltAnimSet = ciIW_ALTANIMSET__CUTSCENELEADOUT_FRANKLINANDLAMAR
					PRINTLN("[InteractWith_Camera] START_INTERACT_WITH_CAMERA_BLENDOUT | Playing 'SwitchSceneFranklin' post FX now!")
					ANIMPOSTFX_PLAY("SwitchSceneFranklin", 0, FALSE)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL IS_INTERACT_WITH_ANIMATION_STILL_LOADING(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD_BAR_ONLY
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__HACK_LAPTOP_USB
		IF NOT INIT_INTERACT_WITH_DOWNLOAD_SCREEN()
			//Need to wait for download screen
			RETURN TRUE
		ENDIF
	ENDIF
	
	IF NOT IS_STRING_NULL_OR_EMPTY(sInteractWithVars.sInteractWith_AudioBankName)
		IF NOT REQUEST_SCRIPT_AUDIO_BANK(sInteractWithVars.sInteractWith_AudioBankName, TRUE)
			PRINTLN("[CannotInteract] Not allowing interaction because we're still loading audio bank: ", sInteractWithVars.sInteractWith_AudioBankName)
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC FLOAT GET_INTERACT_WITH_ANIMATION_BLEND_IN_RATE(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__INTERROGATION
		IF sInteractWithVars.iInteractWith_SubAnimPreset >= ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_1
		AND sInteractWithVars.iInteractWith_SubAnimPreset != ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_A
		AND sInteractWithVars.iInteractWith_SubAnimPreset != ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_B
			RETURN NORMAL_BLEND_IN
		ENDIF
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__BEAMHACK_IN_VEHICLE
		RETURN INSTANT_BLEND_IN
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__LeadOutOfCutscene)
		RETURN INSTANT_BLEND_IN
	ENDIF
	
	RETURN REALLY_SLOW_BLEND_IN
ENDFUNC

FUNC FLOAT GET_INTERACT_WITH_ANIMATION_BLEND_OUT_RATE(INTERACT_WITH_PARAMS& sInteractWithParams)

	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__LeadOutOfCutscene)
		RETURN WALK_BLEND_OUT
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PASS_GUARD
		RETURN WALK_BLEND_OUT
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__INTERROGATION
		RETURN INSTANT_BLEND_OUT
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__BEAMHACK_IN_VEHICLE
		RETURN INSTANT_BLEND_OUT
	ENDIF
	
	RETURN SLOW_BLEND_OUT
ENDFUNC

FUNC BOOL PROCESS_STARTING_INTERACT_WITH_ANIMATION(INTERACT_WITH_PARAMS& sInteractWithParams)
				
	IF DOES_CURRENT_INTERACT_WITH_HAVE_NO_ANIM(sInteractWithParams)
		RETURN TRUE
	ENDIF
	
	IF SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)			
		IF SET_UP_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, DEFAULT, sInteractWithVars.fInteractWith_StartPhase, GET_INTERACT_WITH_ANIMATION_BLEND_IN_RATE(sInteractWithParams), SHOULD_INTERACT_WITH_HOLD_LAST_FRAME(sInteractWithParams), GET_INTERACT_WITH_ANIMATION_BLEND_OUT_RATE(sInteractWithParams))
			sInteractWithVars.iInteractWith_LastPlayedSubAnimPreset = sInteractWithVars.iInteractWith_SubAnimPreset
			CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__StartingQueuedSubAnim)
			
			IF IS_BIT_SET(sInteractWithVars.sIWAnims.iInteractWithAnimConfigBS, ciInteractWithAnimConfigBS_MoveToNextSubAnimAfterwards)
				PRINTLN("[InteractWith_SPAM] PROCESS_STARTING_INTERACT_WITH_ANIMATION | This subanim is configured to move onto the next subanim when completed!")
				QUEUE_NEXT_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithVars.iInteractWith_SubAnimPreset + 1)
			ENDIF
			
			IF START_INTERACT_WITH_SYNC_SCENE(sInteractWithParams)
				RETURN TRUE
			ENDIF
		ENDIF
		
	ELSE
		IF NOT IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_PLAY_ANIM)
			PRINTLN("[InteractWith] Trying to play animation")
			
			ANIMATION_FLAGS eAnimationFlags = AF_HIDE_WEAPON
			
			IF IS_PED_IN_ANY_VEHICLE(LocalPlayerPed, TRUE)
				eAnimationFlags = (eAnimationFlags | AF_UPPERBODY)
			ENDIF
			
			TASK_PLAY_ANIM(LocalPlayerPed, sInteractWithVars.sIWAnims.sIW_AnimDict, sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter, NORMAL_BLEND_IN, SLOW_BLEND_OUT, DEFAULT, eAnimationFlags)
			
			IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__SpookNearbyPedsWhenUsed)
				IF spookPedsAtCoordInRadius != NULL
					CALL spookPedsAtCoordInRadius(GET_ENTITY_COORDS(sInteractWithParams.oiInteractWithEntity), 7.5, ciSpookCoordID_OBJECT_INTERACT_WITH, LocalPlayerPed)
				ENDIF
			ENDIF
			
			REINIT_NET_TIMER(sInteractWithVars.tdInteractWith_AnimationTimer)
		ELSE
			SET_INTERACT_WITH_STATE(IW_STATE_PERFORMING_ENTER_ANIMATION, sInteractWithParams)
		ENDIF
	ENDIF
	
	// Failed to start the animation this frame
	PRINTLN("[InteractWith] PROCESS_STARTING_INTERACT_WITH_ANIMATION | Failed to start the animation this frame...")
	RETURN FALSE
ENDFUNC

FUNC BOOL IS_INTERACT_WITH_ONLY_AVAILABLE_FOR_LOBBY_LEADER(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
		IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[sInteractWithParams.iObjectiveObjectIndex].iObjectBitSetFour, cibsOBJ4_OnlyLeaderCanInteract)
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC REMOVE_INTERACT_WITH_PRMOPT_IF_NEEDED(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithParams.iObjectiveObjectIndex = sInteractWithVars.iInteractWith_LastFrameHelptextGiverIndex
		IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED(sInteractWithVars.tlInteractWith_Object)
			PRINTLN("[InteractWith] REMOVE_INTERACT_WITH_PRMOPT_IF_NEEDED | Clearing helptext ", sInteractWithVars.tlInteractWith_Object, " because we're no longer able to Interact-With obj ", sInteractWithParams.iObjectiveObjectIndex)
			CLEAR_ALL_HELP_MESSAGES()
			sInteractWithVars.iInteractWith_HelptextGiverIndex = -1
			sInteractWithVars.iInteractWith_LastFrameHelptextGiverIndex = -1
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL PROCESS_INTERACT_WITH_WAITING_FOR_INPUT(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF IS_INTERACT_WITH_ONLY_AVAILABLE_FOR_LOBBY_LEADER(sInteractWithParams)
		IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__ChangeObjTextWhenWaitingForLobbyLeader)
		AND NOT IS_LOCAL_PLAYER_ABLE_TO_DO_LEADER_RESTRICTED_INTERACTION()
			sInteractWithVars.iInteractWith_ObjectiveTextToUse = ciObjectiveText_AltSecondary
			PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_WAITING_FOR_INPUT | Setting iInteractWith_ObjectiveTextToUse to ciObjectiveText_AltSecondary due to IS_INTERACT_WITH_ONLY_AVAILABLE_FOR_LOBBY_LEADER")
			RETURN FALSE
		ENDIF
	ENDIF
	
	// Already hacking something/someone else is already hacking this
	IF MC_serverBD.iObjHackPart[sInteractWithParams.iObjectiveObjectIndex] != -1
	OR MC_playerBD[iLocalPart].iObjHacking != -1
		REMOVE_INTERACT_WITH_PRMOPT_IF_NEEDED(sInteractWithParams)
		RETURN FALSE
	ENDIF
	
	// No interaction just yet
	IF sInteractWithVars.eInteractWith_CurrentState != IW_STATE_IDLE
	AND NOT SHOULD_SKIP_INTERACT_WITH_SEQUENCE(sInteractWithParams)
	AND NOT IS_PLAYER_PERFORMING_INTERACT_WITH_CUTSCENE_LEAD_IN()
		PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_WAITING_FOR_INPUT | We're not in idle state! Cleaning up")
		CLEANUP_INTERACT_WITH(sInteractWithParams)
	ENDIF
	
	// Adding phone contact for phone activation
	IF DOES_INTERACT_WITH_REQUIRE_PHONE_ACTIVATION(sInteractWithParams)
		IF NOT IS_CONTACT_IN_PHONEBOOK(CHAR_MP_DETONATEPHONE, MULTIPLAYER_BOOK)
			ADD_DETONATE_BOMB_CONTACT(DETONATE_BOMB_INTERACT_WITH)
			PRINTLN("[InteractWith] Adding CHAR_MP_DETONATEPHONE!")
		ENDIF
	ENDIF
	
	IF IS_INTERACT_WITH_OBJECT_DISABLED_BY_ATTACHED_VEHICLE(sInteractWithParams, TRUE, FALSE)
		// Blocked by attached vehicle - objective text will be changed if relevant
	ENDIF
	
	IF NOT IS_PLAYER_CLOSE_ENOUGH_TO_INTERACT_WITH_OBJECT(sInteractWithParams, sInteractWithVars.vInteractWith_PlayerStartPos)
		PRINTLN("[CannotInteract] Player is too far away from sInteractWithParams.iObjectiveObjectIndex ", sInteractWithParams.iObjectiveObjectIndex, " / sInteractWithVars.vInteractWith_PlayerStartPos: ", sInteractWithVars.vInteractWith_PlayerStartPos)
		REMOVE_INTERACT_WITH_PRMOPT_IF_NEEDED(sInteractWithParams)
		RETURN FALSE
	ENDIF
	
	IF SHOULD_INTERACT_WITH_REQUIRE_PLAYER_INPUT_TO_START(sInteractWithParams)
		BLOCK_INTERACT_WITH_CONFLICTING_INPUTS()
	ENDIF
	
	IF PLAYER_CAN_START_INTERACT_WITH_MINIGAME_WITH_OBJ(sInteractWithParams, sInteractWithVars.vInteractWith_PlayerStartPos, TRUE)
		
		IF IS_INTERACT_WITH_ONLY_AVAILABLE_FOR_LOBBY_LEADER(sInteractWithParams)
			IF NOT IS_LOCAL_PLAYER_ABLE_TO_DO_LEADER_RESTRICTED_INTERACTION()
				DISPLAY_MINIGAME_PROMPT("MC_INTOBJ_LOBB", sInteractWithParams.iObjectiveObjectIndex, TRUE)
				RETURN FALSE
			ENDIF
		ENDIF
		
		IF HAS_INTERACT_WITH_BUTTON_BEEN_PRESSED(sInteractWithParams)
		OR NOT SHOULD_INTERACT_WITH_REQUIRE_PLAYER_INPUT_TO_START(sInteractWithParams)
		OR sInteractWithVars.iInteractWith_StartInteractionImmediately = sInteractWithParams.iObjectiveObjectIndex
			IF NOT IS_STRING_NULL_OR_EMPTY (sInteractWithVars.tlInteractWith_Object)
				IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED(sInteractWithVars.tlInteractWith_Object)
					// Clear the prompt immediately to make it extra responsive
					CLEAR_HELP(TRUE)
				ENDIF
			ENDIF
			
			RETURN TRUE
			
		ELSE
			IF NOT DOES_INTERACT_WITH_REQUIRE_PHONE_ACTIVATION(sInteractWithParams)
			AND NOT SHOULD_OBJECT_INTERACTION_HELP_TEXT_BE_BLOCKED()
				sInteractWithVars.iInteractWith_HelptextGiverIndex = sInteractWithParams.iObjectiveObjectIndex
				DISPLAY_MINIGAME_PROMPT(sInteractWithVars.tlInteractWith_Object, sInteractWithParams.iObjectiveObjectIndex, TRUE)
				PRINTLN("[InteractWith_SPAM] Player is being prompted ", sInteractWithVars.tlInteractWith_Object, " by Obj ", sInteractWithParams.iObjectiveObjectIndex)
			ENDIF
		ENDIF
	ELSE		
		PRINTLN("[CannotInteract] Special condition is stopping interaction with obj ", sInteractWithParams.iObjectiveObjectIndex)
		REMOVE_INTERACT_WITH_PRMOPT_IF_NEEDED(sInteractWithParams)
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC PROCESS_INTERACT_WITH_DOWNLOAD_STATE(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__HACK_LAPTOP_USB
		PROCESS_INTERACT_WITH_DOWNLOAD_SCREEN(sInteractWithParams, TRUE)
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD_BAR_ONLY
		PROCESS_INTERACT_WITH_DOWNLOAD_SCREEN(sInteractWithParams, FALSE)
	ENDIF
	
	IF HAS_INTERACT_WITH_DOWNLOAD_FINISHED(sInteractWithParams)
		IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__HACK_LAPTOP_USB
			START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__EXIT, sInteractWithParams)
			
			IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD
			OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__DOWNLOAD_BAR_ONLY
			OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__HACK_LAPTOP_USB
				CLEANUP_INTERACT_WITH_DOWNLOAD_SCREEN()
			ENDIF
		ENDIF
	ELSE
		IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__HACK_LAPTOP_USB
		AND NOT IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
			//Idle anim with USB stick
			START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__LOOPING, sInteractWithParams)
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL PROCESS_INTERACT_WITH_UPLOADING_VIRUS()
	IF RUN_TIMER(sInteractWithVars.stInteractWith_DownloadTimer, ciInteractWith_EMPUploadTime)
		RETURN TRUE
	ELSE
		DRAW_GENERIC_METER(GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sInteractWithVars.stInteractWith_DownloadTimer), ciInteractWith_EMPUploadTime, "IW_UPL")
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL MOVE_ON_TO_QUEUED_INTERACT_WITH_SUB_ANIM(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF sInteractWithVars.iInteractWith_NextSubAnimPreset = -1
		RETURN FALSE
	ENDIF
	
	// We've got a sub anim to move onto!
	PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_ENTER_ANIMATION_HAS_FINISHED | Moving on to iInteractWith_NextSubAnimPreset: ", sInteractWithVars.iInteractWith_NextSubAnimPreset)
	PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, sInteractWithVars.iInteractWith_NextSubAnimPreset)
	SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__StartingQueuedSubAnim)
	SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__RecallInteractWith)
	sInteractWithVars.iInteractWith_NextSubAnimPreset = -1
	RETURN TRUE
	
ENDFUNC

PROC PROCESS_INTERACT_WITH_ENTER_ANIMATION_HAS_FINISHED(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF MOVE_ON_TO_QUEUED_INTERACT_WITH_SUB_ANIM(sInteractWithParams)
		// We've moved on to another sub-anim that was queued
		
	ELIF DOES_CURRENT_INTERACT_WITH_HAVE_A_LOOPING_SECTION(sInteractWithParams)
		START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__LOOPING, sInteractWithParams)
		
	ELIF DOES_CURRENT_INTERACT_WITH_HAVE_AN_EXIT_SECTION(sInteractWithParams)
		START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__EXIT, sInteractWithParams)
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__HACK_LAPTOP_USB
		REINIT_NET_TIMER(sInteractWithVars.stInteractWith_DownloadTimer)
		STOP_INTERACT_WITH_SYNC_SCENE()
		SET_INTERACT_WITH_STATE(IW_STATE_CUSTOM__DOWNLOADING, sInteractWithParams)
		
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__MOVE_YACHT
		STOP_INTERACT_WITH_SYNC_SCENE()
		SET_INTERACT_WITH_STATE(IW_STATE_CUSTOM__YACHT_CUTSCENE, sInteractWithParams)
				
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__LEFT
	OR sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PLANT_VAULT_EXPLOSIVE__RIGHT
		PRINTLN("[InteractWith] Jumping to IW_STATE_CUSTOM__PLANT_VAULT_DOOR_EXPLOSIVES", sInteractWithParams.iObjectiveObjectIndex)
		STOP_INTERACT_WITH_SYNC_SCENE()
		SET_INTERACT_WITH_STATE(IW_STATE_CUSTOM__PLANT_VAULT_DOOR_EXPLOSIVES, sInteractWithParams)
	
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__PASS_GUARD
		SWITCH sInteractWithParams.iInteractWith_AltAnimSet
			CASE ciIW_ALTANIMSET__PASSGUARD_SHOWIDCARD
				TASK_PLAY_ANIM(sInteractWithVars.piInteractWith_LinkedPed, "anim@scripted@player@mission@tunf_uni_ig1_elevator_pass_p1@male@", "idle_guard", NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
				SET_INTERACT_WITH_STATE(IW_STATE_COMPLETED, sInteractWithParams)
			BREAK
			
			CASE ciIW_ALTANIMSET__PASSGUARD_SHOWVEHICLE
				TASK_PLAY_ANIM(sInteractWithVars.piInteractWith_LinkedPed, "anim@scripted@player@mission@tunf_uni_ig1_elevator_pass_p1@male@", "idle_guard", NORMAL_BLEND_IN, NORMAL_BLEND_OUT)
				SET_INTERACT_WITH_STATE(IW_STATE_COMPLETED, sInteractWithParams)
			BREAK
		ENDSWITCH
		
	ELSE
		// Standard animation completion		
		IF NOT HAS_IW_CAM_BEEN_OVERRIDDEN()
			SET_INTERACT_WITH_STATE(IW_STATE_COMPLETED, sInteractWithParams)
		ENDIF
		
	ENDIF
ENDPROC

PROC PROCESS_INTERACT_WITH_LOOPING_ANIMATION_HAS_FINISHED(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF MOVE_ON_TO_QUEUED_INTERACT_WITH_SUB_ANIM(sInteractWithParams)
		// We've moved on to another sub-anim
	ELSE
		PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_LOOPING_ANIMATION_HAS_FINISHED | Stopping the loop now!")
		START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__EXIT, sInteractWithParams)
	ENDIF
ENDPROC

PROC PROCESS_INTERACT_WITH_EXIT_ANIMATION_HAS_FINISHED(INTERACT_WITH_PARAMS& sInteractWithParams)
	IF MOVE_ON_TO_QUEUED_INTERACT_WITH_SUB_ANIM(sInteractWithParams)
		// We've moved on to another sub-anim
	ELSE
		PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_EXIT_ANIMATION_HAS_FINISHED | Exit animation complete!")
		SET_INTERACT_WITH_STATE(IW_STATE_COMPLETED, sInteractWithParams)
	ENDIF
ENDPROC

FUNC BOOL IS_INTERACT_WITH_VALID_TO_PROCESS_THIS_FRAME(INTERACT_WITH_PARAMS& sInteractWithParams, BOOL& bShouldCancel, BOOL& bShouldIgnore)
	
	IF bIsAnySpectator
		PRINTLN("[InteractWith_SPAM][Objects_SPAM][Object_SPAM ", sInteractWithParams.iObjectiveObjectIndex, "] IS_INTERACT_WITH_VALID_TO_PROCESS_THIS_FRAME | Returning FALSE As player is a spectator")
		bShouldIgnore = TRUE
		RETURN FALSE
	ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
		IF GET_FOREGROUND_INTERACTABLE_INDEX() > -1
			// We're busy interacting with some Interactable
			PRINTLN("[InteractWith_SPAM][Objects_SPAM][Object_SPAM ", sInteractWithParams.iObjectiveObjectIndex, "] IS_INTERACT_WITH_VALID_TO_PROCESS_THIS_FRAME | Returning FALSE for object minigame because player is currently interacting with an Interactable")
			bShouldCancel = TRUE
			RETURN FALSE
		ENDIF
	
		IF MC_playerBD[iLocalPart].iObjHacking > -1
		AND MC_playerBD[iLocalPart].iObjHacking != sInteractWithParams.iObjectiveObjectIndex
			// We're already interacting with a different object - ignore this one
			PRINTLN("[InteractWith_SPAM][Objects_SPAM][Object_SPAM ", sInteractWithParams.iObjectiveObjectIndex, "] IS_INTERACT_WITH_VALID_TO_PROCESS_THIS_FRAME | Returning FALSE for object minigame because player is currently hacking something else")
			bShouldIgnore = TRUE
			RETURN FALSE
		ENDIF
	ENDIF
	
	bShouldCancel = FALSE
	RETURN TRUE
ENDFUNC

FUNC BOOL PREPARE_NEARBY_PED_FOR_INTERACT_WITH(INTERACT_WITH_PARAMS& sInteractWithParams)
	TEXT_LABEL_63 tlAnimForNearbyPed = GET_CURRENT_INTERACT_WITH_ANIM_NAME(sInteractWithVars.sIWAnims.sNearbyPedAnims)
	
	IF NOT DOES_ENTITY_EXIST(sInteractWithVars.piInteractWith_NearbyPedUsed)
		PRINTLN("[InteractWith_SPAM] PREPARE_NEARBY_PED_FOR_INTERACT_WITH | Finding ped to use!")
		sInteractWithVars.piInteractWith_NearbyPedUsed = FIND_NEARBY_PED_FOR_INTERACT_WITH(sInteractWithParams, sInteractWithVars.sIWAnims.sNearbyPedAnims)
		RETURN FALSE
	ENDIF
	
	IF NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithVars.piInteractWith_NearbyPedUsed)
		VECTOR vDesiredPosition = GET_ANIM_INITIAL_OFFSET_POSITION(sInteractWithVars.sIWAnims.sIW_AnimDict, tlAnimForNearbyPed, GET_INTERACT_WITH_SYNC_SCENE_COORDS(sInteractWithParams, sInteractWithVars.sIWAnims.sIW_AnimDict, tlAnimForNearbyPed), GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION(sInteractWithParams, sInteractWithVars.sIWAnims.sIW_AnimDict, tlAnimForNearbyPed), sInteractWithVars.fInteractWith_StartPhase)
		VECTOR vDesiredRotation = GET_ANIM_INITIAL_OFFSET_ROTATION(sInteractWithVars.sIWAnims.sIW_AnimDict, tlAnimForNearbyPed, GET_INTERACT_WITH_SYNC_SCENE_COORDS(sInteractWithParams, sInteractWithVars.sIWAnims.sIW_AnimDict, tlAnimForNearbyPed), GET_INTERACT_WITH_SYNC_SCENE_ORIENTATION(sInteractWithParams, sInteractWithVars.sIWAnims.sIW_AnimDict, tlAnimForNearbyPed), sInteractWithVars.fInteractWith_StartPhase)
		
		IF FLAT_VDIST2(GET_ENTITY_COORDS(sInteractWithVars.piInteractWith_NearbyPedUsed), vDesiredPosition) > POW(cfInteractWith__NearbyPedDoWalkDistance, 2.0)
		AND NOT HAS_NET_TIMER_EXPIRED(sInteractWithVars.stInteractWith_BailTimer, ciInteractWith_SkipWalkTime)
			IF NOT IS_PED_PERFORMING_TASK(sInteractWithVars.piInteractWith_NearbyPedUsed, SCRIPT_TASK_GO_STRAIGHT_TO_COORD)
				// Ped is quite far - task them into a suitable position first
				TASK_GO_STRAIGHT_TO_COORD(sInteractWithVars.piInteractWith_NearbyPedUsed, vDesiredPosition, PEDMOVEBLENDRATIO_RUN, 5000, vDesiredRotation.z, 0.2)
				PRINTLN("[InteractWith_SPAM] PREPARE_NEARBY_PED_FOR_INTERACT_WITH | Tasking piNearbyPed to walk into position! tlAnimForNearbyPed: ", tlAnimForNearbyPed, " | vDesiredPosition: ", vDesiredPosition)
			ELSE
				PRINTLN("[InteractWith_SPAM] PREPARE_NEARBY_PED_FOR_INTERACT_WITH | piNearbyPed is currently walking!")
			ENDIF
			
			#IF IS_DEBUG_BUILD
			IF bInteractWithDebug
				DRAW_DEBUG_LINE(GET_ENTITY_COORDS(sInteractWithVars.piInteractWith_NearbyPedUsed), vDesiredPosition, 255, 255, 255)
			ENDIF
			#ENDIF
		ELSE
			PRINTLN("[InteractWith_SPAM] PREPARE_NEARBY_PED_FOR_INTERACT_WITH | piNearbyPed is in position!")
			RETURN TRUE
		ENDIF
	ELSE
		NETWORK_REQUEST_CONTROL_OF_ENTITY(sInteractWithVars.piInteractWith_NearbyPedUsed)
		PRINTLN("[InteractWith_Control] PREPARE_NEARBY_PED_FOR_INTERACT_WITH | Need control of sInteractWithVars.piInteractWith_NearbyPedUsed!")
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC SET_HOLD_BUTTON_INTERACT_STATE(HOLD_BUTTON_INTERACT_STATE eNewState)
	PRINTLN("[InteractWith] SET_HOLD_BUTTON_INTERACT_STATE - Setting state from ", sInteractWithVars.eHoldInteractState, " to ", eNewState)
	sInteractWithVars.eHoldInteractState = eNewState
ENDPROC

FUNC STRING GET_PLAYER_LOOP_ANIM_NAME_FOR_HOLD_BUTTON_INTERACT_WITH(INT iAnim)
	SWITCH iAnim
		CASE 0		RETURN "REACT_A"
		CASE 1		RETURN "REACT_B"
		CASE 2		RETURN "REACT_D"
		CASE 3		RETURN "REACT_E"
	ENDSWITCH
	
	RETURN "REACT_A"
ENDFUNC

PROC PROCESS_HOLD_BUTTON_INTERACT_ANIMS(INTERACT_WITH_PARAMS& sInteractWithParams)

	// NEEDS TO BE REWORKED TO WORK WITH THE NEW SYSTEM IF WE NEED THESE PARTICULAR ANIMS FROM THE LEGACY CONTROLLER AGAIN //
	UNUSED_PARAMETER(sInteractWithParams)
	
//	TEXT_LABEL_63 tl63 = "State: "
//	tl63 += ENUM_TO_INT(sInteractWithVars.eHoldInteractState)
//	DRAW_DEBUG_TEXT_2D(tl63, <<0.1, 0.65, 0.0>>)
//	tl63 = "fPhase: "
//	tl63 += FLOAT_TO_STRING(GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene))
//	DRAW_DEBUG_TEXT_2D(tl63, <<0.1, 0.67, 0.0>>)
//	
//	SWITCH sInteractWithVars.eHoldInteractState
//		CASE HOLD_BUTTON_STATE_WAITING
//			IF NOT HAS_NET_TIMER_STARTED(sInteractWithVars.stHoldInteractReactTimer)
//				REINIT_NET_TIMER(sInteractWithVars.stHoldInteractReactTimer)
//				sInteractWithVars.iHoldInteractReactTimerLength = GET_RANDOM_INT_IN_RANGE(1000, 5001)
//				sInteractWithVars.iHoldInteractReactAnim = GET_RANDOM_INT_IN_RANGE(0, 4)
//				PRINTLN("[InteractWith] PROCESS_HOLD_BUTTON_INTERACT_ANIMS - sInteractWithVars.iHoldInteractReactTimerLength: ", sInteractWithVars.iHoldInteractReactTimerLength, " sInteractWithVars.iHoldInteractReactAnim: ", sInteractWithVars.iHoldInteractReactAnim)
//			ELSE
//				IF HAS_NET_TIMER_EXPIRED(sInteractWithVars.stHoldInteractReactTimer, sInteractWithVars.iHoldInteractReactTimerLength)
//					SET_HOLD_BUTTON_INTERACT_STATE(HOLD_BUTTON_STATE_REACT_START)
//					RESET_NET_TIMER(sInteractWithVars.stHoldInteractReactTimer)
//				ENDIF
//			ENDIF
//			IF NOT HAS_NET_TIMER_STARTED(sInteractWithVars.stHoldInteractReactDuration)
//				REINIT_NET_TIMER(sInteractWithVars.stHoldInteractReactDuration)
//			ENDIF
//		BREAK
//		CASE HOLD_BUTTON_STATE_REACT_START
//			STOP_SYNC_SCENE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
//			IF NOT sInteractWithVars.bDoneLongHoldReact
//			AND HAS_NET_TIMER_EXPIRED(sInteractWithVars.stHoldInteractReactDuration, 20000)
//				//Hand ache/swap
//				IF SET_UP_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, sInteractWithVars.sIWAnims.sIW_AnimDict, "REACT_C", DEFAULT, FALSE, FALSE, DEFAULT, INSTANT_BLEND_IN)
//					START_INTERACT_WITH_SYNC_SCENE(sInteractWithParams)
//					SET_HOLD_BUTTON_INTERACT_STATE(HOLD_BUTTON_STATE_REACT_LOOP)
//					sInteractWithVars.bDoneLongHoldReact = TRUE
//				ENDIF
//			ELSE
//				IF SET_UP_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, GET_PLAYER_LOOP_ANIM_NAME_FOR_HOLD_BUTTON_INTERACT_WITH(sInteractWithVars.iHoldInteractReactAnim), DEFAULT, FALSE, FALSE, DEFAULT, INSTANT_BLEND_IN)
//					START_INTERACT_WITH_SYNC_SCENE(sInteractWithParams)
//					SET_HOLD_BUTTON_INTERACT_STATE(HOLD_BUTTON_STATE_REACT_LOOP)
//				ENDIF
//			ENDIF
//		BREAK
//		CASE HOLD_BUTTON_STATE_REACT_LOOP
//			IF GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene) >= 0.99
//				SET_HOLD_BUTTON_INTERACT_STATE(HOLD_BUTTON_STATE_RETURN_LOOP)
//			ENDIF
//		BREAK
//		CASE HOLD_BUTTON_STATE_RETURN_LOOP
//			STOP_SYNC_SCENE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
//			IF SET_UP_INTERACT_WITH_SYNC_SCENE(sInteractWithParams, DEFAULT, INSTANT_BLEND_IN)
//				START_INTERACT_WITH_SYNC_SCENE(sInteractWithParams)
//				SET_HOLD_BUTTON_INTERACT_STATE(HOLD_BUTTON_STATE_WAITING)
//			ENDIF
//		BREAK
//	ENDSWITCH
ENDPROC

FUNC FLOAT GET_INTERACT_WITH_LOOPING_ANIMATION_BLEND_RATE(INTERACT_WITH_PARAMS& sInteractWithParams)

	SWITCH sInteractWithParams.iInteractWith_AnimPreset
		CASE ciINTERACT_WITH_PRESET__SYNC_LOCK_PANEL
			IF sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__SYNCLOCK_FAIL
				RETURN SLOW_BLEND_IN
			ENDIF
		BREAK
	ENDSWITCH
	
	RETURN INSTANT_BLEND_IN
ENDFUNC

// Returns TRUE when it's time for the anim to stop looping
FUNC BOOL PROCESS_INTERACT_WITH_STATE__LOOPING_ANIMATION(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF SHOULD_INTERACT_WITH_LOOPING_ANIMATION_END(sInteractWithParams)
		RETURN TRUE
	ENDIF
		
	// Process currently playing looping anims if needed
	IF IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
		// Continue looping
		
	ELSE
		// The sync scene stopped for some reason - start the looping stage up again!
		PRINTLN("[InteractWith] IW_STATE_PERFORMING_LOOPING_ANIMATION | Looping sync scene isn't running any more!")
		START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__LOOPING, sInteractWithParams)
		RETURN FALSE
	ENDIF
	
	IF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__HOLD_BUTTON
		PROCESS_HOLD_BUTTON_INTERACT_ANIMS(sInteractWithParams)
	ELIF sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__USB_UPLOAD_VIRUS_KEYPAD
		RETURN PROCESS_INTERACT_WITH_UPLOADING_VIRUS()
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL PREPARE_INTERACT_WITH_ANIMATION(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	BOOL bReady = TRUE
	
	IF IS_INTERACT_WITH_ANIMATION_STILL_LOADING(sInteractWithParams)
		PRINTLN("[InteractWith] PREPARE_INTERACT_WITH_ANIMATION | Waiting for IS_INTERACT_WITH_ANIMATION_STILL_LOADING...")
		bReady = FALSE
	ENDIF
	
	// Prepare spawned props
	INT iSpawnedProp
	BOOL bSpawnedANewProp = FALSE
	FOR iSpawnedProp = 0 TO GET_CURRENT_INTERACT_WITH_NUM_PROPS_TO_SPAWN(sInteractWithParams) - 1
		IF GET_MODEL_NAME_FOR_CURRENT_INTERACT_WITH_SPAWNED_PROP(sInteractWithParams, iSpawnedProp) != DUMMY_MODEL_FOR_SCRIPT
			IF NOT SPAWN_AND_SET_UP_INTERACT_WITH_SPAWNED_PROP(sInteractWithParams, iSpawnedProp, bSpawnedANewProp)
				PRINTLN("[InteractWith] PREPARE_INTERACT_WITH_ANIMATION | Waiting for props...")
				bReady = FALSE
			ENDIF
		ENDIF
	ENDFOR
	
	// Prepare nearby ped if there is one specified
	IF sInteractWithVars.sIWAnims.sNearbyPedAnims.mnIW_ModelName != DUMMY_MODEL_FOR_SCRIPT
		IF NOT PREPARE_NEARBY_PED_FOR_INTERACT_WITH(sInteractWithParams)
			PRINTLN("[InteractWith] PREPARE_INTERACT_WITH_ANIMATION | Waiting for PREPARE_NEARBY_PED_FOR_INTERACT_WITH...")
			bReady = FALSE
		ENDIF
	ENDIF
	
	// Prepare the Interact-With entity
	IF NOT GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITIES(FALSE)
		bReady = FALSE
		PRINTLN("[InteractWith] PREPARE_INTERACT_WITH_ANIMATION | Waiting for GET_OR_RELEASE_CONTROL_OF_INTERACT_WITH_ENTITIES")
	ENDIF
	
	RETURN bReady
ENDFUNC

// Main Interact-With Function. Returns TRUE when the Interact-With ends, whether that be due to the animation(s) finishing or due to a bail for whatever reason
FUNC BOOL PROCESS_INTERACT_WITH_ANIMATION(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	BOOL bShouldIgnore = FALSE
	BOOL bShouldCancel = FALSE
	IF NOT IS_INTERACT_WITH_VALID_TO_PROCESS_THIS_FRAME(sInteractWithParams, bShouldCancel, bShouldIgnore)
		IF bShouldIgnore
			RETURN FALSE
		ENDIF
		
		IF bShouldCancel
			SET_BIT(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__InteractionCancelled)
			PRINTLN("[InteractWith] PROCESS_INTERACT_WITH_ANIMATION | Cancelling due to IS_INTERACT_WITH_VALID_TO_PROCESS_THIS_FRAME")
		ELSE
			PRINTLN("[InteractWith_SPAM] PROCESS_INTERACT_WITH_ANIMATION | Not processing Interact-With this frame due to IS_INTERACT_WITH_VALID_TO_PROCESS_THIS_FRAME")
		ENDIF
		
		RETURN TRUE
	ENDIF
	
	BOOL bInteractWithReadyToStart = GET_INTERACT_WITH_INFO_AND_LOAD_ANIMS(sInteractWithParams)
	INTERACT_WITH_MISC_PRE_STATE_MACHINE_PROCESSING(sInteractWithParams)
	
	#IF IS_DEBUG_BUILD
	INTERACT_WITH_DEBUG(sInteractWithParams)
	#ENDIF
	
	IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
		IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsBackgroundAnim)
			IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_IDLE
				IF bInteractWithReadyToStart
					START_INTERACT_WITH(sInteractWithParams)
				ELSE
					PRINTLN("[InteractWith] Background anim waiting for bInteractWithReadyToStart!")
					RETURN FALSE
				ENDIF
			ENDIF
		ELSE
			IF PROCESS_INTERACT_WITH_WAITING_FOR_INPUT(sInteractWithParams)
				START_INTERACT_WITH(sInteractWithParams)
			ENDIF
			
			IF MC_serverBD.iObjHackPart[sInteractWithParams.iObjectiveObjectIndex] = -1
			AND MC_playerBD[iLocalPart].iObjHacking = -1
				// Exit here - the player hasn't started the minigame yet
				RETURN FALSE
			ENDIF
		ENDIF
		
	ELIF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsInteractable)
		IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_IDLE
		AND GET_FOREGROUND_INTERACTABLE_INDEX() = sInteractWithParams.iInteractableIndex
			// Interactables have their own functionality for taking the D-pad right input. If we get to this point, we just want to skip straight to the Interact-With anim functionality
			START_INTERACT_WITH(sInteractWithParams)
		ENDIF
	ENDIF

	// Things to perform while I am the one in the middle of an interaction (Only after the Host has confirmed it)
	IF IS_LOCAL_PLAYER_INTERACTING_WITH_THIS_OBJECT(sInteractWithParams, TRUE)
		PROCESS_INTERACT_WITH_MISC(sInteractWithParams)
	ENDIF
	
	// Check if we should bail
	BOOL bInteractWith_BailSkipMinigame
	IF SHOULD_INTERACT_WITH_BAIL(sInteractWithParams, bInteractWith_BailSkipMinigame)
		IF bInteractWith_BailSkipMinigame
			CLEAR_PED_TASKS(LocalPlayerPed)
			SET_INTERACT_WITH_STATE(IW_STATE_COMPLETED, sInteractWithParams)
		ELSE
			BAIL_INTERACT_WITH(sInteractWithParams)
			RETURN TRUE
		ENDIF
	ENDIF
	
	// INTERACT-WITH STATE MACHINE BELOW
	SWITCH sInteractWithVars.eInteractWith_CurrentState
		CASE IW_STATE_INIT
			IF sInteractWithParams.iObjectiveObjectIndex > -1
			AND MC_serverBD.iObjHackPart[sInteractWithParams.iObjectiveObjectIndex] != iLocalPart
				IF MC_playerBD[iLocalPart].iObjHacking = sInteractWithParams.iObjectiveObjectIndex
					PRINTLN("[InteractWith] IW_STATE_INIT | Waiting for MC_serverBD.iObjHackPart[", sInteractWithParams.iObjectiveObjectIndex, "] to be me!")
				ELSE
					SET_OBJECT_HACKING(sInteractWithParams.iObjectiveObjectIndex)
				ENDIF
				
			ELIF NOT NETWORK_HAS_CONTROL_OF_ENTITY(sInteractWithParams.oiInteractWithEntity)
				NETWORK_REQUEST_CONTROL_OF_ENTITY(sInteractWithParams.oiInteractWithEntity)
				PRINTLN("[InteractWith_Control] IW_STATE_INIT | Grabbing control of oiInteractWithEntity!")
				
			ELIF IS_ENTITY_ATTACHED(sInteractWithParams.oiInteractWithEntity)
				sInteractWithVars.eiInteractWithEntityCachedAttachmentEntity = GET_ENTITY_ATTACHED_TO(sInteractWithParams.oiInteractWithEntity)
				DETACH_ENTITY(sInteractWithParams.oiInteractWithEntity)
				PRINTLN("[InteractWith_SPAM] IW_STATE_INIT | Detaching oiInteractWithEntity")
				
			ELSE
				// Ready to go!
				IF SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)
					SET_INTERACT_WITH_STATE(IW_STATE_WALKING, sInteractWithParams)
				ELIF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
					SET_INTERACT_WITH_STATE(IW_STATE_TURNING, sInteractWithParams)
				ELSE
					START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__ENTER, sInteractWithParams)
				ENDIF
			ENDIF
		BREAK
		
		CASE IW_STATE_WALKING

			FLOAT fDist
			
			VECTOR vPosNoZ
			vPosNoZ = GET_ENTITY_COORDS(LocalPlayerPed)
			sInteractWithVars.vInteractWith_PlayerStartPos.z = vPosNoZ.z
			
			IF HAS_NET_TIMER_STARTED(sInteractWithVars.stInteractWith_BailTimer)
			AND HAS_NET_TIMER_EXPIRED(sInteractWithVars.stInteractWith_BailTimer, ciInteractWith_SkipWalkTime)
				SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__QuickBlend)
				PRINTLN("[InteractWith] IW_STATE_WALKING | Setting ciInteractWith_Bitset__QuickBlend due to the bail timer exceeding ", ciInteractWith_SkipWalkTime)
			ENDIF
			
			IF SHOULD_INTERACT_WITH_SYNC_SCENE_BE_ALIGNED_BASED_ON_PLAYER_POSITION(sInteractWithParams)
				fDist = VDIST2(GET_ENTITY_COORDS(LocalPlayerPed), sInteractWithVars.vInteractWith_CachedInitialPlayerStartPos)
			ELSE
				fDist = VDIST2(GET_ENTITY_COORDS(LocalPlayerPed), sInteractWithVars.vInteractWith_PlayerStartPos)
			ENDIF
			
			IF fDist > POW(sInteractWithVars.fInteractWith_DistanceAllowed, 2.0)
			AND NOT IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__QuickBlend)
			AND DOES_CURRENT_INTERACT_WITH_FEATURE_A_PLAYER_ANIM()
			AND NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
				HEAD_TO_INTERACT_WITH_POSITION(sInteractWithParams)
				
			ELSE				
				IF IS_PED_CLOSE_TO_HEADING(LocalPlayerPed, sInteractWithVars.fInteractWith_RequiredHeading, GET_INTERACT_WITH_MAX_HEADING_DIFFERENCE_FOR_TURNING_STATE(sInteractWithParams))
				OR IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__QuickBlend)
				OR NOT DOES_CURRENT_INTERACT_WITH_FEATURE_A_PLAYER_ANIM()
				OR IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
					START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__ENTER, sInteractWithParams) // Heading is close enough - go straight for the anim!
					
				ELSE
					SET_INTERACT_WITH_STATE(IW_STATE_TURNING, sInteractWithParams)
					
				ENDIF
			ENDIF
		BREAK
		
		CASE IW_STATE_TURNING
			
			IF HAS_NET_TIMER_STARTED(sInteractWithVars.stInteractWith_BailTimer)
			AND HAS_NET_TIMER_EXPIRED(sInteractWithVars.stInteractWith_BailTimer, ciInteractWith_SkipWalkTime)
				SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__QuickBlend)
				PRINTLN("[InteractWith] IW_STATE_TURNING | Setting ciInteractWith_Bitset__QuickBlend due to the bail timer exceeding ", ciInteractWith_SkipWalkTime)
			ENDIF
			
			IF NOT IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_ACHIEVE_HEADING)
			AND NOT IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_GO_STRAIGHT_TO_COORD)
				TASK_ACHIEVE_HEADING(LocalPlayerPed, sInteractWithVars.fInteractWith_RequiredHeading, 500)
				PRINTLN("[InteractWith] IW_STATE_TURNING | Tasking ped to turn now!")
			ENDIF
			
			IF IS_PED_CLOSE_TO_HEADING(LocalPlayerPed, sInteractWithVars.fInteractWith_RequiredHeading, GET_INTERACT_WITH_MAX_HEADING_DIFFERENCE_FOR_TURNING_STATE(sInteractWithParams))
			OR IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__QuickBlend)
				START_INTERACT_WITH_ANIM_STAGE(IW_ANIM_STAGE__ENTER, sInteractWithParams)
				SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__RecallInteractWith)
			ENDIF
		BREAK
		
		CASE IW_STATE_PREPARING_ANIMATION
			IF PREPARE_INTERACT_WITH_ANIMATION(sInteractWithParams) // This can return FALSE indefinitely while things load without disrupting the current animation
				SET_INTERACT_WITH_STATE(IW_STATE_STARTING_ANIMATION, sInteractWithParams)
				SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__RecallInteractWith)
			ENDIF
		BREAK
		
		CASE IW_STATE_STARTING_ANIMATION
			IF PROCESS_STARTING_INTERACT_WITH_ANIMATION(sInteractWithParams) // This should return TRUE first time and start the sync scene straight away unless something goes wrong!
				REINIT_NET_TIMER(sInteractWithVars.stInteractWith_DownloadTimer)
				
				SWITCH sInteractWithVars.eInteractWith_CurrentAnimStage
					CASE IW_ANIM_STAGE__ENTER
						SET_INTERACT_WITH_STATE(IW_STATE_PERFORMING_ENTER_ANIMATION, sInteractWithParams)
					BREAK
					CASE IW_ANIM_STAGE__LOOPING
						SET_INTERACT_WITH_STATE(IW_STATE_PERFORMING_LOOPING_ANIMATION, sInteractWithParams)
					BREAK
					CASE IW_ANIM_STAGE__EXIT
						SET_INTERACT_WITH_STATE(IW_STATE_PERFORMING_EXIT_ANIMATION, sInteractWithParams)
					BREAK
				ENDSWITCH
				
			ENDIF
		BREAK
		
		CASE IW_STATE_PERFORMING_ENTER_ANIMATION
			IF SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)
				IF IS_PAST_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, 0.9)
				AND NOT DOES_INTERACTION_SYNC_SCENE_BLEND_SEAMLESSLY(sInteractWithParams)
					PUT_INTERACT_WITH_ENTITY_INTO_POST_ANIM_STATE(sInteractWithParams)
					PUT_INTERACT_WITH_LINKED_DYNOPROP_INTO_POST_ANIM_STATE(sInteractWithParams)
				ENDIF
			ENDIF
			
			IF HAS_INTERACT_WITH_ANIMATION_FINISHED(sInteractWithParams)
				PROCESS_INTERACT_WITH_ENTER_ANIMATION_HAS_FINISHED(sInteractWithParams)
			ENDIF
		BREAK
		
		CASE IW_STATE_PERFORMING_LOOPING_ANIMATION
			IF PROCESS_INTERACT_WITH_STATE__LOOPING_ANIMATION(sInteractWithParams)
				PROCESS_INTERACT_WITH_LOOPING_ANIMATION_HAS_FINISHED(sInteractWithParams)
			ENDIF
		BREAK
		
		CASE IW_STATE_PERFORMING_EXIT_ANIMATION
			IF SHOULD_INTERACT_WITH_USE_A_SYNC_SCENE(sInteractWithParams)
				IF IS_PAST_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, 0.9)
					PUT_INTERACT_WITH_ENTITY_INTO_POST_ANIM_STATE(sInteractWithParams)
					PUT_INTERACT_WITH_LINKED_DYNOPROP_INTO_POST_ANIM_STATE(sInteractWithParams)
				ENDIF
			ENDIF
			
			IF HAS_INTERACT_WITH_ANIMATION_FINISHED(sInteractWithParams)
				PROCESS_INTERACT_WITH_EXIT_ANIMATION_HAS_FINISHED(sInteractWithParams)
			ENDIF
		BREAK
		
		CASE IW_STATE_COMPLETED
			PROCESS_INTERACT_WITH_COMPLETE(sInteractWithParams)
			
			IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsObjectiveMinigame)
				// Wait for cleanup - objective is passed after this function returns TRUE
								
			ELIF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsInteractable)
				PROCESS_INTERACT_WITH_INTERACTION_COMPLETED(sInteractWithParams)
				
			ENDIF
			
			SET_INTERACT_WITH_STATE(IW_STATE_CLEANUP_WHEN_READY, sInteractWithParams)
			SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__RecallInteractWith)
		BREAK
		
		CASE IW_STATE_CLEANUP_WHEN_READY
		
			BOOL bReadyToCleanUp
			bReadyToCleanUp = TRUE
			
			IF IS_PAST_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene, 0.9)
				PUT_INTERACT_WITH_ENTITY_INTO_POST_ANIM_STATE(sInteractWithParams)
				PUT_INTERACT_WITH_LINKED_DYNOPROP_INTO_POST_ANIM_STATE(sInteractWithParams)
				PUT_INTERACT_WITH_LINKED_OBJECTS_INTO_POST_ANIM_STATE()
			ENDIF
			
			IF SHOULD_INTERACT_WITH_WAIT_UNTIL_CONVERSATIONS_END(sInteractWithParams)
				IF IS_SCRIPTED_CONVERSATION_ONGOING()
					bReadyToCleanUp = FALSE
					PRINTLN("[InteractWith] IW_STATE_CLEANUP_WHEN_READY | Waiting for conversations to end!")
				ENDIF
			ENDIF
			
			IF SHOULD_INTERACT_WITH_DELAY_CLEANUP_UNTIL_SYNC_SCENE_ENDS(sInteractWithParams)
				IF MC_playerBD_1[iLocalPart].iInteractWithSyncedScene > -1
				AND IS_SYNC_SCENE_RUNNING(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene)
					bReadyToCleanUp = FALSE
					PRINTLN("[InteractWith] IW_STATE_CLEANUP_WHEN_READY | Waiting for sync scene to end!")
				ENDIF
			ENDIF
			
			IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__UsingHeistBag)
			AND bReadyToCleanUp // Only put the real bag back on when we're done waiting for the animation to end
				IF NOT IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__ReappliedHeistBag)
					APPLY_DUFFEL_BAG_HEIST_GEAR(LocalPlayerPed, iLocalPart)
					BROADCAST_FMMC_INTERACT_WITH_EVENT(sInteractWithParams.iObjectiveObjectIndex, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, MC_playerBD_1[iLocalPart].niInteractWith_CurrentSpawnedProps[0], FALSE, TRUE)
					SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__ReappliedHeistBag)
					PRINTLN("[InteractWith] IW_STATE_CLEANUP_WHEN_READY | Setting the heist bag to be re-applied!")
					bReadyToCleanUp = FALSE
					
				ELIF NOT HAVE_ALL_STREAMING_REQUESTS_COMPLETED(LocalPlayerPed)
					PRINTLN("[InteractWith] IW_STATE_CLEANUP_WHEN_READY | Waiting for HAVE_ALL_STREAMING_REQUESTS_COMPLETED!")
					bReadyToCleanUp = FALSE
					
				ELSE
					// We've reapplied the real heist bag, and it has loaded in - we're good to go
					CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__UsingHeistBag)
					PRINTLN("[InteractWith_Bags] IW_STATE_CLEANUP_WHEN_READY | Clearing ciInteractWith_Bitset__UsingHeistBag!")
					
				ENDIF
			ENDIF
			
			IF bReadyToCleanUp
				PROCESS_INTERACT_WITH_ENDING(sInteractWithParams)
				
				IF NOT IS_PLAYER_PERFORMING_INTERACT_WITH_CUTSCENE_LEAD_IN()
					CLEANUP_INTERACT_WITH(sInteractWithParams)
				ENDIF
			ENDIF
			
			IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__OnlyReturnTrueAfterCleanup)
				IF bReadyToCleanUp
					RETURN TRUE
				ELSE
					PRINTLN("[InteractWith] IW_STATE_CLEANUP_WHEN_READY | Waiting for bReadyToCleanUp due to bOnlyReturnTrueAfterCleanup!")
				ENDIF
			ELSE
				RETURN TRUE
			ENDIF
		BREAK
		
		
		// CUSTOM STATES //
		CASE IW_STATE_CUSTOM__YACHT_CUTSCENE
			BROADCAST_FMMC_MOVE_FMMC_YACHT(iLocalPart)
			
			IF IS_BIT_SET(MC_serverBD.iServerBitSet7, SBBOOL7_YACHT_MOVED_TO_DESTINATION)
				PRINTLN("[InteractWith_SPAM] IW_STATE_CUSTOM__YACHT_CUTSCENE - Setting state to IW_STATE_PERFORMING_EXIT_ANIMATION")
				SET_INTERACT_WITH_STATE(IW_STATE_PERFORMING_EXIT_ANIMATION, sInteractWithParams)
			ENDIF
		BREAK
		
		CASE IW_STATE_CUSTOM__DOWNLOADING
			PROCESS_INTERACT_WITH_DOWNLOAD_STATE(sInteractWithParams)
		BREAK
		
		CASE IW_STATE_CUSTOM__PLANT_VAULT_DOOR_EXPLOSIVES
			PROCESS_INTERACT_WITH_PLANT_CASINO_VAULT_DOOR_EXPLOSIVES(sInteractWithParams)
		BREAK
	ENDSWITCH
	
	IF IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__RecallInteractWith)
		#IF IS_DEBUG_BUILD
		IF sInteractWithVars.bInteractWith_ExtraDebug
			PRINTLN("[InteractWith_SPAM] PROCESS_INTERACT_WITH_ANIMATION | Calling Interact-With again straight away due to ciInteractWith_Bitset__RecallInteractWith!")
		ENDIF
		#ENDIF
		
		CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__RecallInteractWith)
		RETURN PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
	ENDIF

	RETURN FALSE
ENDFUNC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Beam Hack
// ##### Description: Processing fucntions for the Beamhack minigame
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC MAKE_PLAYER_PED_HACK_ON_PHONE(OBJECT_INDEX tempObj)
	
	//Make ped look at phone
	FLOAT fHeadingTowardsObj = GET_HEADING_FROM_ENTITIES_LA(LocalPlayerPed, tempObj)
	//SET_PED_USING_ACTION_MODE(LocalPlayerPed, FALSE)
		
	IF NOT IS_PED_CLOSE_TO_HEADING(LocalPlayerPed, fHeadingTowardsObj, 20)
		IF NOT IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_ACHIEVE_HEADING)
		AND NOT IS_PED_RUNNING_MOBILE_PHONE_TASK(LocalPlayerPed)
			TASK_ACHIEVE_HEADING(LocalPlayerPed, fHeadingTowardsObj, 2500)
		ENDIF
	ELSE
		SET_PED_CONFIG_FLAG(LocalPlayerPed, PCF_PhoneDisableTextingAnimations, FALSE)
		SET_PED_CONFIG_FLAG(LocalPlayerPed, PCF_PhoneDisableTalkingAnimations, FALSE)
		
		IF NOT IS_PED_RUNNING_MOBILE_PHONE_TASK(LocalPlayerPed)
		AND NOT HAS_NET_TIMER_STARTED(stHackPhoneTimer)
			
			//IF IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_ACHIEVE_HEADING)
				//CLEAR_PED_TASKS_IMMEDIATELY(LocalPlayerPed)
			//ENDIF
			
			TASK_USE_MOBILE_PHONE(LocalPlayerPed, TRUE, Mode_ToText)
			
			IF g_bHideHackingVisuals
				START_NET_TIMER(stHackPhoneTimer)
			ENDIF
			
			CELL_HORIZONTAL_MODE_TOGGLE(TRUE)
			//GET_SCRIPT_TASK_STATUS(LocalPlayerPed, SCRIPT_TASK_USE_MOBILE_PHONE)
			//FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
			PRINTLN("[RCC MISSION][BeamHackPhone] PROCESS_BEAM_HACK_GAME_MC - PHONE TASK GIVEN - TASK_USE_MOBILE_PHONE - bGotHackPhoneOut set to TRUE")
		ELSE
			CELL_HORIZONTAL_MODE_TOGGLE(TRUE)
			
			IF g_bHideHackingVisuals
				IF HAS_NET_TIMER_EXPIRED(stHackPhoneTimer, 3500)
					RESET_NET_TIMER(stHackPhoneTimer)
					PRINTLN("[BeamHackPhone]  resetting timer")
				ENDIF
			ENDIF
			//TASK_LOOK_AT_COORD(LocalPlayerPed, GET_PED_BONE_COORDS(LocalPlayerPed, BONETAG_PH_R_HAND, <<0,0,0>>), -1, SLF_DEFAULT)
		ENDIF
	ENDIF
ENDPROC


PROC CREATE_AND_START_SYNC_SCENE_ON_LOCAL_PLAYER(VECTOR vPos, VECTOR vRot, STRING sDict, STRING sAnim, BOOL bLooping = FALSE)

	FLOAT fBlend = WALK_BLEND_IN
	
	IF bLooping
		fBlend = 1000
	ENDIF
	
	MC_playerBD[iLocalPart].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(vPos, vRot, DEFAULT, DEFAULT, bLooping)
	NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iLocalPart].iSynchSceneID, sDict, sAnim, REALLY_SLOW_BLEND_IN, REALLY_SLOW_BLEND_OUT, SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_USE_PHYSICS, DEFAULT, fBlend)
	NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iLocalPart].iSynchSceneID)
	
	PRINTLN("[BeamHackAnim] Sync scene has been created and started for anim ", sAnim, "!")
ENDPROC

PROC HANDLE_PHYSICAL_BEAM_HACK_ANIM(OBJECT_INDEX tempObj, INT iobj)

	//ENTITY_INDEX eiHackObj = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(tempObj), 45, XM_BASE_CIA_SERVER_01, FALSE, FALSE, FALSE)
	ENTITY_INDEX eiHackObj = tempObj
	
	STRING sDict = "anim@GangOps@Facility@Servers@"
	STRING sAnim = "HOTWIRE"
	
	REQUEST_ANIM_DICT(sDict)
	
	IF NOT HAS_ANIM_DICT_LOADED(sDict)
		EXIT
	ENDIF
	
	IF NOT DOES_ENTITY_EXIST(eiHackObj)
		eiHackObj = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(tempObj), 45, XM_BASE_CIA_SERVER_02, FALSE, FALSE, FALSE)
		//ASSERTLN("NO eiHackObj")
		//EXIT
	ENDIF
	
	VECTOR vPos = GET_ENTITY_COORDS(eiHackObj)
	VECTOR vRot = GET_ENTITY_ROTATION(eiHackObj)
	
	//Corrections
	FLOAT fPosGroundZ = 0
	GET_GROUND_Z_FOR_3D_COORD(vPos, fPosGroundZ)
	
	VECTOR vPadForwards = GET_ENTITY_FORWARD_VECTOR(eiHackObj)
	vPos -= vPadForwards * (-0.600)
	
	vPos.z = (fPosGroundZ + 0.0)
	
	VECTOR vWalkToPos = GET_ANIM_INITIAL_OFFSET_POSITION(sDict, sAnim, vPos, vRot)
	VECTOR vWalkToRot = GET_ANIM_INITIAL_OFFSET_ROTATION(sDict, sAnim, vPos, vRot)
	FLOAT fWalkToHeading = vWalkToRot.z
	
	FLOAT fDist = VDIST2(vWalkToPos, GET_ENTITY_COORDS(LocalPlayerPed))
	FLOAT fDistAllowed = 1.25
	
	//DRAW_DEBUG_LINE(GET_ENTITY_COORDS(LocalPlayerPed), vPos, 255, 255, 255, 255)
	//DRAW_DEBUG_LINE(GET_ENTITY_COORDS(LocalPlayerPed), vWalkToPos)
	//DRAW_DEBUG_LINE(GET_ENTITY_COORDS(LocalPlayerPed), vWalkToPos, 0, 255, 0, 255)
	
	SWITCH bhaBeamHackAnimState
		CASE BHA_STATE_NONE
			
			IF MC_playerBD[iLocalPart].iObjHacking > -1
			AND NOT IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_GO_STRAIGHT_TO_COORD)
				TASK_GO_STRAIGHT_TO_COORD(LocalPlayerPed, vWalkToPos, PEDMOVEBLENDRATIO_RUN, 6000, fWalkToHeading, 0.15)
				PRINTLN("[BeamHackAnim] BHA_STATE_NONE - Player has been tasked to walk early (for responsive controls)")	
			ENDIF
			
			IF MC_serverBD.iObjHackPart[iobj] = iLocalPart
			AND MC_playerBD[iLocalPart].iObjHacking > -1
				CLEAR_PED_TASKS(LocalPlayerPed)
				bhaBeamHackAnimState = BHA_STATE_WALKING
				CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_ANIMATION_FOR_BEAM_HACK)
			ENDIF
		BREAK
		
		CASE BHA_STATE_WALKING
			IF NOT IS_BIT_SET(iLocalBoolCheck27, LBOOL27_WEAPON_HAS_BEEN_HIDDEN_BY_INTERACTION)
				GET_CURRENT_PED_WEAPON(LocalPlayerPed, sInteractWithVars.wtInteractWith_StoredWeapon)
				SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
				SET_BIT(iLocalBoolCheck27, LBOOL27_WEAPON_HAS_BEEN_HIDDEN_BY_INTERACTION)
				PRINTLN("[BeamHackAnim] BHA_STATE_WALKING - Taking player's weapon away")
			ELSE
				IF NOT IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_GO_STRAIGHT_TO_COORD)
					TASK_GO_STRAIGHT_TO_COORD(LocalPlayerPed, vWalkToPos, PEDMOVEBLENDRATIO_RUN, 6000, fWalkToHeading, 0.15)
					PRINTLN("[BeamHackAnim] BHA_STATE_WALKING - Player has been retasked to walk!")	
				ENDIF
				
				IF fDist <= (fDistAllowed * fDistAllowed)
					bhaBeamHackAnimState = BHA_STATE_ENTER
					PRINTLN("[BeamHackAnim] Player is now entering the BHA_STATE_ENTER state!")
				//ELSE
					//DRAW_DEBUG_SPHERE(vWalkToPos, fDistAllowed, 255, 255, 255, 125)
				ENDIF
			ENDIF
		BREAK
		
		CASE BHA_STATE_ENTER
			IF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
				
				IF NOT IS_BIT_SET(iLocalBoolCheck26, LBOOL26_STARTED_ANIMATION_FOR_BEAM_HACK)
					CREATE_AND_START_SYNC_SCENE_ON_LOCAL_PLAYER(vPos, vRot, sDict, "HOTWIRE_INTRO")
					SET_BIT(iLocalBoolCheck26, LBOOL26_STARTED_ANIMATION_FOR_BEAM_HACK)
				ELSE
					STOP_SYNC_SCENE(MC_playerBD[iLocalPart].iSynchSceneID)
					CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_ANIMATION_FOR_BEAM_HACK)
					bhaBeamHackAnimState = BHA_STATE_LOOPING
					PRINTLN("[BeamHackAnim] BHA_STATE_ENTER - Player is now entering the BHA_STATE_LOOPING state!")
				ENDIF
				
			ENDIF
		BREAK
		
		CASE BHA_STATE_LOOPING
			IF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
				IF NOT IS_BIT_SET(iLocalBoolCheck26, LBOOL26_STARTED_ANIMATION_FOR_BEAM_HACK)
					CREATE_AND_START_SYNC_SCENE_ON_LOCAL_PLAYER(vPos, vRot, sDict, "HOTWIRE", TRUE)
					SET_BIT(iLocalBoolCheck26, LBOOL26_STARTED_ANIMATION_FOR_BEAM_HACK)
				ENDIF
			ENDIF
		BREAK
		
		CASE BHA_STATE_EXIT
			IF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
				
				IF NOT IS_BIT_SET(iLocalBoolCheck26, LBOOL26_STARTED_ANIMATION_FOR_BEAM_HACK)
					CREATE_AND_START_SYNC_SCENE_ON_LOCAL_PLAYER(vPos, vRot, sDict, "HOTWIRE_OUTRO")
					SET_BIT(iLocalBoolCheck26, LBOOL26_STARTED_ANIMATION_FOR_BEAM_HACK)
				ELSE
					STOP_SYNC_SCENE(MC_playerBD[iLocalPart].iSynchSceneID)
					CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_ANIMATION_FOR_BEAM_HACK)
					bhaBeamHackAnimState = BHA_STATE_NONE
					PRINTLN("[BeamHackAnim] BHA_STATE_EXIT - Player is now entering the BHA_STATE_NONE state!")
				ENDIF
				
			ENDIF
		BREAK
		
	ENDSWITCH
ENDPROC

PROC PROCESS_BEAM_HACK_GAME_MC(OBJECT_INDEX tempObj, INT iobj)
	
	HANDLE_PHYSICAL_BEAM_HACK_ANIM(tempObj, iObj)
	
	IF MC_playerBD[iLocalPart].iObjHacked = -1
		IF MC_serverBD.iObjHackPart[iobj] = -1
			IF MC_playerBD[iLocalPart].iObjHacking = -1
				IF IS_BIT_SET(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
					PRINTLN("[BeamHack] Cleaning up because iObjHackPart isn't me!")
					CLEAN_UP_BEAM_HACK_MINIGAME(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
					CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
				ENDIF
				
				IF bLocalPlayerPedOk
					IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
						IF NOT IS_PHONE_ONSCREEN()
							IF GET_DIST2_BETWEEN_ENTITIES(LocalPlayerPed, tempObj) < POW(2.0, 2.0)
							//AND PLAYER_CAN_START_INTERACT_WITH_MINIGAME_WITH_OBJ(-1, tempObj, GET_OBJECT_NET_ID_INDEX(iObj), FALSE, iObj) || To be re-implemented in a beam hack refactor
								IF NOT IS_THE_MINIGAME_OBJECT_BLOCKED_BY_VEH(tempObj,1.0)
									DISPLAY_MINIGAME_PROMPT("MC_HACK_1", iObj, TRUE)
								ENDIF
								DISABLE_CONTROL_ACTION(FRONTEND_CONTROL,INPUT_CONTEXT)
								IF IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL,INPUT_CONTEXT)
									SET_OBJECT_HACKING(iObj)
									SET_BIT(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
									
									IF NETWORK_IS_GAME_IN_PROGRESS()
										NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE)
										PRINTLN("[BeamHackAnim] Taking player control away!")
										DISABLE_INTERACTION_MENU() 
									ELSE
										SET_PLAYER_CONTROL(LocalPlayer, FALSE)
										PRINTLN("[BeamHackAnim] Taking player control away!")
									ENDIF
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				ENDIF
			ENDIF
			
			bhaBeamHackAnimState = BHA_STATE_NONE
		ELSE
			IF MC_serverBD.iObjHackPart[iobj] = iLocalPart AND bLocalPlayerOK
				IF MC_playerBD[iLocalPart].iObjHacked = -1
					IF MC_playerBD[iLocalPart].iObjHacking = iobj
					
						IF GET_DIST2_BETWEEN_ENTITIES(LocalPlayerPed, tempObj) < POW(2.0, 2.0)
							IF (bhaBeamHackAnimState = BHA_STATE_LOOPING OR IS_FAKE_MULTIPLAYER_MODE_SET())
								INT iNumPlays = GET_MP_INT_CHARACTER_STAT(MP_STAT_CR_BEAMHACK)
								PROCESS_BEAM_HACK_MINIGAME(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], iNumPlays)
								IF IS_BIT_SET(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciGOHACKBS_PASSED)
									SET_CURRENT_OBJECT_AS_HACKED()
									CLEAR_OBJECT_HACKING()
									CLEAN_UP_BEAM_HACK_MINIGAME(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
									
									IF bhaBeamHackAnimState = BHA_STATE_LOOPING
									OR bhaBeamHackAnimState = BHA_STATE_ENTER
										bhaBeamHackAnimState = BHA_STATE_EXIT
									ENDIF
									
									CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
									IF NOT IS_FAKE_MULTIPLAYER_MODE_SET()
										PRINTLN("[JS][Beamhack] Incrmenting MP_STAT_CR_BEAMHACK to: ", iNumPlays + 1)
										SET_MP_INT_CHARACTER_STAT(MP_STAT_CR_BEAMHACK, iNumPlays + 1)
									ENDIF
								ELIF IS_BIT_SET(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciGOHACKBS_FAILED)
									MC_playerBD[iLocalPart].iHackingFails++
									CLEAR_OBJECT_HACKING()
									
									CLEAN_UP_BEAM_HACK_MINIGAME(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
									
									IF bhaBeamHackAnimState = BHA_STATE_LOOPING
									OR bhaBeamHackAnimState = BHA_STATE_ENTER
										bhaBeamHackAnimState = BHA_STATE_EXIT
									ENDIF
									
									CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
									
									BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_HackingFail, DEFAULT, DEFAULT, iObj)
									
								ELIF IS_BIT_SET(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciGOHACKBS_QUIT)
									CLEAR_OBJECT_HACKING()
									CLEAN_UP_BEAM_HACK_MINIGAME(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
									
									CLEAN_UP_PHYSICAL_BEAM_HACK_ANIM()
									
									CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
								ENDIF
							ELSE
								PRINTLN("[BeamHack][BeamHackAnim] Not processing minigame yet because we are not yet at BHA_STATE_LOOPING")
							ENDIF
						ELSE
							PRINTLN("[CannotBeamhack] out of range for OBJ ", iObj)
							CLEAR_OBJECT_HACKING()
							CLEAN_UP_BEAM_HACK_MINIGAME(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
							
							IF bhaBeamHackAnimState = BHA_STATE_LOOPING
							OR bhaBeamHackAnimState = BHA_STATE_ENTER
								bhaBeamHackAnimState = BHA_STATE_EXIT
							ENDIF
							
							CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
						ENDIF
					ENDIF
				ENDIF
			ELSE
				IF MC_serverBD.iObjHackPart[iobj] != -1
				AND MC_serverBD.iObjHackPart[iobj] != iLocalPart
				AND MC_playerBD[iLocalPart].iObjHacking = iobj
					PRINTLN("[CannotBeamhack] someone else hacking OBJ ", iObj)
					CLEAR_OBJECT_HACKING()
					CLEAN_UP_BEAM_HACK_MINIGAME(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
					CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Hot wire
// ##### Description: Processing fucntions for the Hotwire minigame
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC PROCESS_HOTWIRE_GAME_MC(OBJECT_INDEX tempObj, INT iobj)

	PRINTLN("[CannotHotwire] Processing Hotwire Obj ", iobj, " --------------------------------------------------")
	IF MC_playerBD[iLocalPart].iObjHacked = -1
		IF MC_serverBD.iObjHackPart[iobj] = -1
			IF MC_playerBD[iLocalPart].iObjHacking = -1
				IF bLocalPlayerPedOk
					IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
						IF NOT IS_PHONE_ONSCREEN()
						AND NOT IS_HUD_COMPONENT_ACTIVE(NEW_HUD_WEAPON_WHEEL)
							IF GET_DIST2_BETWEEN_ENTITIES(LocalPlayerPed, tempObj) < POW(2.0, 2.0)
							//AND PLAYER_CAN_START_INTERACT_WITH_MINIGAME_WITH_OBJ(-1, tempObj, GET_OBJECT_NET_ID_INDEX(iObj), FALSE, iObj) || To be re-implemented in a Hotwire refactor when needed
								
								DISPLAY_MINIGAME_PROMPT("MC_HACK_SERVER", iObj, TRUE)

								DISABLE_CONTROL_ACTION(FRONTEND_CONTROL,INPUT_CONTEXT)
								DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_SELECT_WEAPON)
								IF IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL,INPUT_CONTEXT)
									SET_OBJECT_HACKING(iObj)
									SET_BIT(iLocalBoolCheck26, LBOOL26_STARTED_HOTWIRE_HACK)
								ENDIF
							ELSE
								PRINTLN("[CannotHotwire] Too far or can't Interact-With for OBJ ", iObj)
							ENDIF
						ELSE
							PRINTLN("[CannotHotwire] Phone or weapon wheel for OBJ ", iObj)
						ENDIF
					ELSE
						PRINTLN("[CannotHotwire] Player is in a vehicle", " for OBJ for OBJ ", iObj)
					ENDIF
				ELSE
					PRINTLN("[CannotHotwire] Player ped is not okay", " for OBJ for OBJ ", iObj)
				ENDIF
			ELSE
				PRINTLN("[CannotHotwire] iObjHacking is ", MC_playerBD[iLocalPart].iObjHacking, " for OBJ ", iObj)
			ENDIF
		ELSE
			IF MC_serverBD.iObjHackPart[iobj] = iLocalPart AND bLocalPlayerOK
				IF MC_playerBD[iLocalPart].iObjHacked = -1
					IF MC_playerBD[iLocalPart].iObjHacking = iobj
					
						IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("MC_HACK_SERVER")
							CLEAR_HELP(TRUE)
						ENDIF
						
						IF GET_DIST2_BETWEEN_ENTITIES(LocalPlayerPed, tempObj) < POW(2.0, 2.0)
						
							MAKE_PLAYER_PED_HACK_ON_PHONE(tempObj)
							
							PROCESS_HOTWIRE_MINIGAME(sHotwire[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
							
							IF IS_BIT_SET(sHotwire[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciGOHACKBS_PASSED)
								SET_CURRENT_OBJECT_AS_HACKED()
								CLEAR_OBJECT_HACKING()
								CLEAN_UP_HOTWIRE_MINIGAME(sHotwire[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
								CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_HOTWIRE_HACK)
								
								BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_HackingFail, DEFAULT, DEFAULT, iObj)
									
							ELIF IS_BIT_SET(sHotwire[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciGOHACKBS_FAILED)
								MC_playerBD[iLocalPart].iHackingFails++
								CLEAR_OBJECT_HACKING()
								CLEAN_UP_HOTWIRE_MINIGAME(sHotwire[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
								CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_HOTWIRE_HACK)
								
							ELIF IS_BIT_SET(sHotwire[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciGOHACKBS_QUIT)
								CLEAR_OBJECT_HACKING()
								CLEAN_UP_HOTWIRE_MINIGAME(sHotwire[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
								CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_HOTWIRE_HACK)
								
							ENDIF
						ELSE
							PRINTLN("[CannotHotwire] out of range for OBJ ", iObj)
							CLEAR_OBJECT_HACKING()
							CLEAN_UP_HOTWIRE_MINIGAME(sHotwire[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
							CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_HOTWIRE_HACK)
						ENDIF
					ENDIF
				ENDIF
			ELSE
				IF MC_serverBD.iObjHackPart[iobj] != -1
				AND MC_serverBD.iObjHackPart[iobj] != iLocalPart
				AND MC_playerBD[iLocalPart].iObjHacking = iobj
					PRINTLN("[CannotHotwire] someone else hacking OBJ ", iObj)
					CLEAR_OBJECT_HACKING()
					CLEAN_UP_HOTWIRE_MINIGAME(sHotwire[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)])
					CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_HOTWIRE_HACK)
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC


// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Fingerprint Hack
// ##### Description: Processing fucntions for the Fingerprint Hack minigame
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC CREATE_AND_START_SYNC_SCENE_FINGERPRINT_KEYPAD_HACK(VECTOR vPos, VECTOR vRot, STRING sDict, STRING sAnim, STRING sPhoneAnim, STRING sHackingDeviceAnim, BOOL bLooping = FALSE, FLOAT fBlendIn = REALLY_SLOW_BLEND_IN, FLOAT fBlendOut = REALLY_SLOW_BLEND_OUT, FLOAT fBlend = WALK_BLEND_IN)
	
	IF bLooping
	AND fBlend = WALK_BLEND_IN
		fBlend = 1000
	ENDIF
	
	vFingerprintKeypadHackAnimLastPos = vPos
	vFingerprintKeypadHackAnimLastRot = vRot
	
	STOP_SYNC_SCENE(MC_playerBD[iLocalPart].iSynchSceneID)
	
	MC_playerBD[iLocalPart].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(vPos, vRot, DEFAULT, DEFAULT, bLooping)
	
	NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE(LocalPlayerPed, MC_playerBD[iLocalPart].iSynchSceneID, sDict, sAnim, fBlendIn, fBlendOut, SYNCED_SCENE_HIDE_WEAPON | SYNCED_SCENE_ON_ABORT_STOP_SCENE | SYNCED_SCENE_USE_PHYSICS, DEFAULT, fBlend)
	
	NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iLocalPart].netMiniGameObj), MC_playerBD[iLocalPart].iSynchSceneID, sDict, sHackingDeviceAnim, INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
	NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(NET_TO_OBJ(MC_playerBD[iLocalPart].netMiniGameObj2), MC_playerBD[iLocalPart].iSynchSceneID, sDict, sPhoneAnim, INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
	
	NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iLocalPart].iSynchSceneID)
	
	PRINTLN("[FingerprintKeypadHackAnim] Sync scene has been created and started for anim ", sAnim, "! At vPos << ", vPos.x, ", ", vPos.y, ", ", vPos.z, " >>, vRot << ", vRot.x, ", ", vRot.y, ", ", vRot.z, " >>")
ENDPROC

// Ends the hacking anim gracefully if no longer processing objects.
PROC HANDLE_PHYSICAL_FINGERPRINT_KEYPAD_HACK_ANIM_FALLBACK_CLEANUP()
	
	STRING sDict
	
	IF IS_PED_WEARING_HIGH_HEELS(LocalPlayerPed)
		sDict = "anim_heist@hs3f@ig1_hack_keypad@female@"
	ELSE
		sDict = "anim_heist@hs3f@ig1_hack_keypad@male@"
	ENDIF
	
	STRING sAnim
	STRING sPhoneAnim
	STRING sHackingDeviceAnim 
	
	IF fkhaFingerprintKeypadHackAnimState = FKHA_STATE_SUCCESS_EXIT
		IF IS_BIT_SET(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
			sAnim = "success_react_exit_var_02"
			sPhoneAnim = "success_react_exit_var_02_prop_phone_ing"
			sHackingDeviceAnim = "success_react_exit_var_02_ch_prop_ch_usb_drive01x"
		ELSE
			sAnim = "success_react_exit_var_01"
			sPhoneAnim = "success_react_exit_var_01_prop_phone_ing"
			sHackingDeviceAnim = "success_react_exit_var_01_ch_prop_ch_usb_drive01x"
		ENDIF
	ELIF fkhaFingerprintKeypadHackAnimState = FKHA_STATE_EXIT
		sAnim = "exit"
		sPhoneAnim = "exit_prop_phone_ing"
		sHackingDeviceAnim = "exit_ch_prop_ch_usb_drive01x"
	ELSE fkhaFingerprintKeypadHackAnimState = FKHA_STATE_QUICK_EXIT
		sAnim = "fail_react_quick"
		sPhoneAnim = "fail_react_quick_prop_phone_ing"
		sHackingDeviceAnim = "fail_react_quick_ch_prop_ch_usb_drive01x"
	ENDIF
	
	//FMMC2020 Refactor - see below assert.
	UNUSED_PARAMETER(sAnim)
	UNUSED_PARAMETER(sPhoneAnim)
	UNUSED_PARAMETER(sHackingDeviceAnim)
	
	REQUEST_ANIM_DICT(sDict)
	
	IF NOT HAS_ANIM_DICT_LOADED(sDict)
		EXIT
	ENDIF
	
	IF NOT IS_BIT_SET(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK) 
		// FMMC2020 - What is this? A cleanup function ? an initialisation function ?
		CREATE_AND_START_SYNC_SCENE_FINGERPRINT_KEYPAD_HACK(vFingerprintKeypadHackAnimLastPos, vFingerprintKeypadHackAnimLastRot, sDict, sAnim, sPhoneAnim, sHackingDeviceAnim, FALSE, FAST_BLEND_IN, FAST_BLEND_OUT, INSTANT_BLEND_IN)
		SET_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
	ELIF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
	OR (HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("BREAKOUT")) AND IS_PLAYER_PRESSING_MOVEMENT_INPUT_DURING_EXIT())
		CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
		CLEAN_UP_PHYSICAL_FINGERPRINT_KEYPAD_HACK_ANIM()
		fkhaFingerprintKeypadHackAnimState = FKHA_STATE_NONE
		PRINTLN("[FingerprintKeypadHackAnim] Fallback - Player is now entering the FKHA_STATE_NONE state!")
	ELSE
		HANDLE_FINGERPRINT_KEYPAD_EXIT_HIDING_PROPS()
	ENDIF

ENDPROC

PROC HANDLE_PHYSICAL_FINGERPRINT_KEYPAD_HACK_ANIM(OBJECT_INDEX tempObj, INT iobj)
	
	ENTITY_INDEX eiHackObj = tempObj
	STRING sDict
	
	IF IS_PED_WEARING_HIGH_HEELS(LocalPlayerPed)
		sDict = "anim_heist@hs3f@ig1_hack_keypad@female@"
	ELSE
		sDict = "anim_heist@hs3f@ig1_hack_keypad@male@"
	ENDIF
	
	STRING sAnim
	STRING sPhoneAnim
	STRING sHackingDeviceAnim
	
	IF IS_BIT_SET(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
		sAnim = "action_var_02"
		sPhoneAnim = "action_var_02_prop_phone_ing"
		sHackingDeviceAnim = "action_var_02_ch_prop_ch_usb_drive01x"
	ELSE
		sAnim = "action_var_01"
		sPhoneAnim = "action_var_01_prop_phone_ing"
		sHackingDeviceAnim = "action_var_01_ch_prop_ch_usb_drive01x"
	ENDIF
	
	REQUEST_ANIM_DICT(sDict)
	
	IF NOT HAS_ANIM_DICT_LOADED(sDict)
		EXIT
	ENDIF
	
	IF NOT DOES_ENTITY_EXIST(eiHackObj)
		eiHackObj = GET_CLOSEST_OBJECT_OF_TYPE(GET_ENTITY_COORDS(tempObj), 45, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].mn, FALSE, FALSE, FALSE)
	ENDIF
	
	VECTOR vOffset = << 0.0, 0.0, 0.0 >>
	VECTOR vRot = GET_ENTITY_ROTATION(eiHackObj)
	VECTOR vPos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(eiHackObj, vOffset)
	VECTOR vPosZOffset = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(eiHackObj, <<0.0, -0.86, 0.0>>)
	VECTOR vWalkToPos = GET_ANIM_INITIAL_OFFSET_POSITION(sDict, sAnim, vPos, vRot)
	VECTOR vWalkToRot = GET_ANIM_INITIAL_OFFSET_ROTATION(sDict, sAnim, vPos, vRot)
	FLOAT fPosGroundZ = 0
	
	IF GET_GROUND_Z_FOR_3D_COORD((vPosZOffset + << 0.0, 0.0, 0.5>>), fPosGroundZ)
		vWalkToPos.z = fPosGroundZ
		//Adjust Z of scene node to match ground pos, in case there are slight differences in where the creator objects were placed.
		vPos.z = vWalkToPos.z + 1.36
	ELSE
		//If ground check fails then use the keypad height as a fallback.
		fPosGroundZ = vPos.z
		vWalkToPos.z = fPosGroundZ
		vPos.z = vWalkToPos.z
	ENDIF
	
	FLOAT fWalkToHeading = vWalkToRot.z
	
	FLOAT fDist = VDIST2(vWalkToPos, GET_ENTITY_COORDS(LocalPlayerPed))
	FLOAT fDistAllowed = 1.25
	
	SWITCH fkhaFingerprintKeypadHackAnimState
		CASE FKHA_STATE_NONE
			
			IF MC_playerBD[iLocalPart].iObjHacking > -1
			AND MC_playerBD[iLocalPart].iObjHacking = iObj
			AND NOT IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_GO_STRAIGHT_TO_COORD)
				TASK_GO_STRAIGHT_TO_COORD(LocalPlayerPed, vWalkToPos, PEDMOVEBLENDRATIO_RUN, 6000, fWalkToHeading, 0.15)
				PRINTLN("[FingerprintKeypadHackAnim] FKHA_STATE_NONE - Player has been tasked to walk early (for responsive controls)")	
			ENDIF
			
			IF MC_serverBD.iObjHackPart[iobj] = iLocalPart
			AND MC_playerBD[iLocalPart].iObjHacking > -1
				CLEAR_PED_TASKS(LocalPlayerPed)
				fkhaFingerprintKeypadHackAnimState = FKHA_STATE_WALKING
				CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
			ENDIF
		BREAK
		
		CASE FKHA_STATE_WALKING
			IF NOT IS_BIT_SET(iLocalBoolCheck27, LBOOL27_WEAPON_HAS_BEEN_HIDDEN_BY_INTERACTION)
				GET_CURRENT_PED_WEAPON(LocalPlayerPed, sInteractWithVars.wtInteractWith_StoredWeapon)
				SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
				SET_BIT(iLocalBoolCheck27, LBOOL27_WEAPON_HAS_BEEN_HIDDEN_BY_INTERACTION)
				PRINTLN("[FingerprintKeypadHackAnim] FKHA_STATE_WALKING - Taking player's weapon away")
			ELSE
				IF NOT IS_PED_PERFORMING_TASK(LocalPlayerPed, SCRIPT_TASK_GO_STRAIGHT_TO_COORD)
					TASK_GO_STRAIGHT_TO_COORD(LocalPlayerPed, vWalkToPos, PEDMOVEBLENDRATIO_RUN, 6000, fWalkToHeading, 0.15)
					PRINTLN("[FingerprintKeypadHackAnim] FKHA_STATE_WALKING - Player has been retasked to walk!")
				ENDIF
				
				IF fDist <= (fDistAllowed * fDistAllowed)
				AND CREATE_HACKING_KEYCARD_OBJECT(FALSE, FALSE, INT_TO_ENUM(MODEL_NAMES, HASH("ch_prop_ch_usb_drive01x")))
				AND CREATE_FAKE_PHONE_FOR_HACKING_ANIMS(FALSE, PROP_PHONE_ING, FALSE)
					fkhaFingerprintKeypadHackAnimState = FKHA_STATE_ENTER
					PRINTLN("[FingerprintKeypadHackAnim] Player is now entering the FKHA_STATE_ENTER state!")
				//ELSE
					//DRAW_DEBUG_SPHERE(vWalkToPos, 0.25, 255, 255, 255, 125)
				ENDIF
			ENDIF
		BREAK
		
		CASE FKHA_STATE_ENTER
			
			IF IS_BIT_SET(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
				sAnim = "action_var_02"
				sPhoneAnim = "action_var_02_prop_phone_ing"
				sHackingDeviceAnim = "action_var_02_ch_prop_ch_usb_drive01x"
			ELSE
				sAnim = "action_var_01"
				sPhoneAnim = "action_var_01_prop_phone_ing"
				sHackingDeviceAnim = "action_var_01_ch_prop_ch_usb_drive01x"
			ENDIF
			
			IF NOT IS_BIT_SET(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				CREATE_AND_START_SYNC_SCENE_FINGERPRINT_KEYPAD_HACK(vPos, vRot, sDict, sAnim, sPhoneAnim, sHackingDeviceAnim, FALSE, DEFAULT, DEFAULT)
				SET_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
			ELIF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
			OR IS_PAST_SYNC_SCENE_PHASE(MC_playerBD[iLocalPart].iSynchSceneID, 0.98)
				CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				
				IF GET_RANDOM_INT_IN_RANGE(0, 2) > 0
					SET_BIT(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
				ELSE
					CLEAR_BIT(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
				ENDIF
				
				fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOPING
				PRINTLN("[FingerprintKeypadHackAnim] FKHA_STATE_ENTER - Player is now entering the FKHA_STATE_LOOPING state!")
			ELSE
				//Hacking device visibility
				IF NOT IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj))
					IF HAS_ANIM_EVENT_FIRED(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), HASH("CREATE"))
						SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj), TRUE)
					ENDIF
				ENDIF
				
				//Fake phone visibility
				IF NOT IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2))
					IF HAS_ANIM_EVENT_FIRED(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), HASH("CREATE"))
						SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), TRUE)
					ENDIF
				ENDIF
			ENDIF
		BREAK
		
		CASE FKHA_STATE_LOOPING
			
			IF IS_BIT_SET(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
				sAnim = "hack_loop_var_02"
				sPhoneAnim = "hack_loop_var_02_prop_phone_ing"
				sHackingDeviceAnim = "hack_loop_var_02_ch_prop_ch_usb_drive01x"
			ELSE
				sAnim = "hack_loop_var_01"
				sPhoneAnim = "hack_loop_var_01_prop_phone_ing"
				sHackingDeviceAnim = "hack_loop_var_01_ch_prop_ch_usb_drive01x"
			ENDIF
		
			IF NOT IS_BIT_SET(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK) 
				CREATE_AND_START_SYNC_SCENE_FINGERPRINT_KEYPAD_HACK(vPos, vRot, sDict, sAnim, sPhoneAnim, sHackingDeviceAnim, TRUE, FAST_BLEND_IN, DEFAULT, INSTANT_BLEND_IN)
				SET_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
			ELIF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
				//Did the rest in _main which calls HANDLE_PHYSICAL_FINGERPRINT_KEYPAD_HACK_ANIM_FALLBACK_CLEANUP() in case we aren't processing objects any more. 
				// e.g. success and moves onto the next rule.
				
			ENDIF
		BREAK
		
		//In case of fail, return to an idle loop
		CASE FKHA_STATE_BACK_OUT 
			
			sAnim = "fail_react"
			sPhoneAnim = "fail_react_prop_phone_ing"
			sHackingDeviceAnim = "fail_react_ch_prop_ch_usb_drive01x"
			
			IF NOT IS_BIT_SET(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				CREATE_AND_START_SYNC_SCENE_FINGERPRINT_KEYPAD_HACK(vPos, vRot, sDict, sAnim, sPhoneAnim, sHackingDeviceAnim, FALSE, FAST_BLEND_IN, DEFAULT, INSTANT_BLEND_IN)
				SET_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
			ELIF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
			OR IS_PAST_SYNC_SCENE_PHASE(MC_playerBD[iLocalPart].iSynchSceneID, 0.98)
				CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				DISABLE_INTERACTION_MENU() 
				fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOP_PRE_EXIT
				PRINTLN("[FingerprintKeypadHackAnim] FKHA_STATE_BACK_OUT - Player is now entering the FKHA_STATE_LOOP_PRE_EXIT state!")
			ELSE
				//Fake phone hide
				IF IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2))
					IF HAS_ANIM_EVENT_FIRED(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), HASH("DELETE"))
						SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), FALSE)
					ENDIF
				ENDIF
			ENDIF
		BREAK
		
		//Player decides to fully quit or reattempt the hack
		CASE FKHA_STATE_LOOP_PRE_EXIT
		
			sAnim = "wait_idle"
			sPhoneAnim = "wait_idle_prop_phone_ing"
			sHackingDeviceAnim = "wait_idle_ch_prop_ch_usb_drive01x"
			
			IF NOT IS_BIT_SET(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				CREATE_AND_START_SYNC_SCENE_FINGERPRINT_KEYPAD_HACK(vPos, vRot, sDict, sAnim, sPhoneAnim, sHackingDeviceAnim, TRUE, FAST_BLEND_IN, DEFAULT, INSTANT_BLEND_IN)
				SET_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
			ENDIF
		BREAK
		
		CASE FKHA_STATE_REATTEMPT
			
			sAnim = "reattempt"
			sPhoneAnim = "reattempt_prop_phone_ing"
			sHackingDeviceAnim = "reattempt_ch_prop_ch_usb_drive01x"
			
			IF NOT IS_BIT_SET(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				CREATE_AND_START_SYNC_SCENE_FINGERPRINT_KEYPAD_HACK(vPos, vRot, sDict, sAnim, sPhoneAnim, sHackingDeviceAnim, FALSE, FAST_BLEND_IN, DEFAULT, INSTANT_BLEND_IN)
				SET_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
			ELIF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
			OR IS_PAST_SYNC_SCENE_PHASE(MC_playerBD[iLocalPart].iSynchSceneID, 0.98)
				CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOPING
				PRINTLN("[FingerprintKeypadHackAnim] FKHA_STATE_LOOPING - Player is now entering the FKHA_STATE_LOOPING state!")
			ELSE
				//Fake phone reappear
				IF NOT IS_ENTITY_VISIBLE_TO_SCRIPT(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2))
					IF HAS_ANIM_EVENT_FIRED(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), HASH("CREATE"))
						SET_ENTITY_VISIBLE(NET_TO_OBJ(MC_playerBD[iPartToUse].netMiniGameObj2), TRUE)
					ENDIF
				ENDIF
			ENDIF	
		BREAK
		
		//In case player manually chooses to exit.
		CASE FKHA_STATE_QUICK_EXIT
			
			sAnim = "fail_react_quick"
			sPhoneAnim = "fail_react_quick_prop_phone_ing"
			sHackingDeviceAnim = "fail_react_quick_ch_prop_ch_usb_drive01x"
			
			IF NOT IS_BIT_SET(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				CREATE_AND_START_SYNC_SCENE_FINGERPRINT_KEYPAD_HACK(vPos, vRot, sDict, sAnim, sPhoneAnim, sHackingDeviceAnim, FALSE, FAST_BLEND_IN, FAST_BLEND_OUT, INSTANT_BLEND_IN)
				SET_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
			ELIF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
			OR (HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("BREAKOUT")) AND IS_PLAYER_PRESSING_MOVEMENT_INPUT_DURING_EXIT())
				CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				CLEAN_UP_PHYSICAL_FINGERPRINT_KEYPAD_HACK_ANIM()
				fkhaFingerprintKeypadHackAnimState = FKHA_STATE_NONE
				PRINTLN("[FingerprintKeypadHackAnim] FKHA_STATE_QUICK_EXIT - Player is now entering the FKHA_STATE_NONE state!")
			ELSE
				HANDLE_FINGERPRINT_KEYPAD_EXIT_HIDING_PROPS()
			ENDIF
		BREAK
		
		CASE FKHA_STATE_EXIT
			DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_PAUSE_ALTERNATE)
			
			sAnim = "exit"
			sPhoneAnim = "exit_prop_phone_ing"
			sHackingDeviceAnim = "exit_ch_prop_ch_usb_drive01x"
			
			IF NOT IS_BIT_SET(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				CREATE_AND_START_SYNC_SCENE_FINGERPRINT_KEYPAD_HACK(vPos, vRot, sDict, sAnim, sPhoneAnim, sHackingDeviceAnim, FALSE, FAST_BLEND_IN, FAST_BLEND_OUT, INSTANT_BLEND_IN)
				SET_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
			ELIF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
			OR (HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("BREAKOUT")) AND IS_PLAYER_PRESSING_MOVEMENT_INPUT_DURING_EXIT())
				CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				CLEAN_UP_PHYSICAL_FINGERPRINT_KEYPAD_HACK_ANIM()
				fkhaFingerprintKeypadHackAnimState = FKHA_STATE_NONE
				PRINTLN("[FingerprintKeypadHackAnim] FKHA_STATE_EXIT - Player is now entering the FKHA_STATE_NONE state!")
			ELSE
				HANDLE_FINGERPRINT_KEYPAD_EXIT_HIDING_PROPS()
			ENDIF
			
		BREAK
		
		CASE FKHA_STATE_SUCCESS_EXIT
		
			IF IS_BIT_SET(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
				sAnim = "success_react_exit_var_02"
				sPhoneAnim = "success_react_exit_var_02_prop_phone_ing"
				sHackingDeviceAnim = "success_react_exit_var_02_ch_prop_ch_usb_drive01x"
			ELSE
				sAnim = "success_react_exit_var_01"
				sPhoneAnim = "success_react_exit_var_01_prop_phone_ing"
				sHackingDeviceAnim = "success_react_exit_var_01_ch_prop_ch_usb_drive01x"
			ENDIF
			
			IF NOT IS_BIT_SET(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				CREATE_AND_START_SYNC_SCENE_FINGERPRINT_KEYPAD_HACK(vPos, vRot, sDict, sAnim, sPhoneAnim, sHackingDeviceAnim, FALSE, FAST_BLEND_IN, FAST_BLEND_OUT, INSTANT_BLEND_IN)
				SET_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
			ELIF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
			OR (HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("BREAKOUT")) AND IS_PLAYER_PRESSING_MOVEMENT_INPUT_DURING_EXIT())
				CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
				CLEAN_UP_PHYSICAL_FINGERPRINT_KEYPAD_HACK_ANIM()
				fkhaFingerprintKeypadHackAnimState = FKHA_STATE_NONE
				PRINTLN("[FingerprintKeypadHackAnim] FKHA_STATE_SUCCESS_EXIT - Player is now entering the FKHA_STATE_NONE state!")
			ELSE
				HANDLE_FINGERPRINT_KEYPAD_EXIT_HIDING_PROPS()
			ENDIF
			
		BREAK
	ENDSWITCH

ENDPROC

FUNC BOOL CAN_RUN_THERMITE_FINGERPRINT_KEYPAD_GAME_WITH_LIMITED_CHARGES(INT iObj)
	
	IF g_sCasinoHeistMissionConfigData.eChosenApproachType = CASINO_HEIST_APPROACH_TYPE__STEALTH
	OR g_sCasinoHeistMissionConfigData.eChosenApproachType = CASINO_HEIST_APPROACH_TYPE__SUBTERFUGE
		IF IS_BIT_SET(MC_serverBD_1.sMissionContinuityVars.iGenericTrackingBitset, ciContinuityGenericTrackingBS_DroppedToDirect)
			//Don't allow the thermite game if we've dropped down to the direct branch.
			PRINTLN("[FingerprintKeypadHack] CAN_RUN_THERMITE_FINGERPRINT_KEYPAD_GAME_WITH_LIMITED_CHARGES - Return FALSE - Dropped down to direct from Stealth or Subterfuge approach.")
			RETURN FALSE
		ENDIF
	ENDIF
	
	INT iTeam = MC_playerBD[iPartToUse].iteam
	INT iChargesRemaining
	BOOL bPerPlayer = IS_BIT_SET(g_FMMC_STRUCT.sFMMCEndConditions[iTeam].iTeamBitset4, ciBS4_TEAM_PER_PLAYER_THERMAL_CHARGES)
	
	IF bPerPlayer
		iChargesRemaining = MC_playerBD_1[iPartToUse].iThermitePerPlayerRemaining
	ELSE
		iChargesRemaining = MC_serverBD_1.iTeamThermalCharges[iTeam]
	ENDIF
	
	IF iChargesRemaining > -1 //If not using unlimited charges.
		IF iChargesRemaining = 0
			
			//If the thermite game is currently running when the limit hit 0, then continuing processing for the player that planted it. 
			IF IS_BIT_SET(iThermiteKeypadWasLastTeamCharge[iTeam], iObj)
			OR IS_BIT_SET(iThermiteKeypadWasLastPlayerCharge, iObj)
			OR IS_BIT_SET(iThermiteKeypadIsProcessing, iObj)
			
				IF bPerPlayer
					PRINTLN("[FingerprintKeypadHack] CAN_RUN_THERMITE_FINGERPRINT_KEYPAD_GAME_WITH_LIMITED_CHARGES - Return TRUE - Player has ", iChargesRemaining, " thermal charges remaining but processing is ongoing for final charge.")
				ELSE
					PRINTLN("[FingerprintKeypadHack] CAN_RUN_THERMITE_FINGERPRINT_KEYPAD_GAME_WITH_LIMITED_CHARGES - Return TRUE - Player's team has ", iChargesRemaining, " thermal charges remaining but processing is ongoing for final charge.")
				ENDIF
				RETURN TRUE
			ENDIF
			
			IF bPerPlayer
				PRINTLN("[FingerprintKeypadHack] CAN_RUN_THERMITE_FINGERPRINT_KEYPAD_GAME_WITH_LIMITED_CHARGES - Return FALSE - Player has ", iChargesRemaining, " thermal charges remaining.")
			ELSE
				PRINTLN("[FingerprintKeypadHack] CAN_RUN_THERMITE_FINGERPRINT_KEYPAD_GAME_WITH_LIMITED_CHARGES - Return FALSE - Player's team has ", iChargesRemaining, " thermal charges remaining.")
			ENDIF
			
			RETURN FALSE
		ELSE
			IF bPerPlayer
				PRINTLN("[FingerprintKeypadHack] CAN_RUN_THERMITE_FINGERPRINT_KEYPAD_GAME_WITH_LIMITED_CHARGES - Return TRUE - Player has ", iChargesRemaining, " thermal charges remaining.")
			ELSE
				PRINTLN("[FingerprintKeypadHack] CAN_RUN_THERMITE_FINGERPRINT_KEYPAD_GAME_WITH_LIMITED_CHARGES - Return TRUE - Player's team has ", iChargesRemaining, " thermal charges remaining.")
			ENDIF
		ENDIF
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC INT GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD(INT iIndex, BOOL IsInteractable = FALSE, INT iDecreaseNumberOfPatterns = 0)
	
	INT iRequired

	IF IsInteractable		
		IF g_FMMC_STRUCT.iDifficulity = DIFF_HARD
			iRequired = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iIndex].iInteractable_FingerprintPatternsRequiredHard			
		ELSE
			iRequired = g_FMMC_STRUCT_ENTITIES.sPlacedInteractable[iIndex].iInteractable_FingerprintPatternsRequiredNormal			
		ENDIF	
	
		IF iDecreaseNumberOfPatterns != 0
			iRequired -= iDecreaseNumberOfPatterns		
			// Min 1
			IF iRequired < 1
				iRequired = 1		
			ENDIF
			PRINTLN("[FingerprintKeypadHack] GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD interactable ", iIndex, " - Player has failed this keypad  - Patterns Required reduced by  = ",  iDecreaseNumberOfPatterns, " minumum of 1")
		ENDIF	
		
		// If required is somehow zero or this is an object use the default amount of patterns (4 for hard, 3 for normal)
		IF iRequired <= 0		
			iRequired = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iIndex].iPatternsRequired
			IF g_FMMC_STRUCT.iDifficulity = DIFF_NORMAL
			AND iRequired > 1 //1 Minimum
				iRequired = (iRequired - 1)				
			ENDIF
		ENDIF
		
		IF g_FMMC_STRUCT.iDifficulity = DIFF_HARD
			PRINTLN("[FingerprintKeypadHack] GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD interactable ", iIndex, " - Hard Difficulty - Patterns Required set to = ", iRequired)
		ELSE
			PRINTLN("[FingerprintKeypadHack] GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD interactable ", iIndex, " - Normal Difficulty - Patterns Required set to = ", iRequired)
		ENDIF
	ELSE	
		iRequired = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iIndex].iPatternsRequired		
		BOOL bNormal = FALSE
		//Reduce the number of patterns required by 1 if playing on Normal difficulty, otherwise use the creator set value.
		IF g_FMMC_STRUCT.iDifficulity = DIFF_NORMAL
		AND iRequired > 1 //1 Minimum
			iRequired = (iRequired - 1)
			bNormal = TRUE
		ENDIF
		
		IF iRequired = 4
			IF IS_BIT_SET(iFingerprintKeypadFailedTwice, iIndex)
				iRequired = 2
				PRINTLN("[FingerprintKeypadHack] GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD Obj ", iIndex, " - Player has failed this keypad twice or more - Patterns Required set to = ", iRequired)
			ELIF IS_BIT_SET(iFingerprintKeypadFailedOnce, iIndex)
				iRequired = 3
				PRINTLN("[FingerprintKeypadHack] GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD Obj ", iIndex, " - Player has failed this keypad once - Patterns Required set to = ", iRequired)
			ENDIF
		ELIF iRequired = 3
			IF IS_BIT_SET(iFingerprintKeypadFailedOnce, iIndex)
				iRequired = 2
				PRINTLN("[FingerprintKeypadHack] GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD Obj ", iIndex, " - Player has failed this keypad once or more - Patterns Required set to = ", iRequired)
			ENDIF
		ENDIF
		
		IF bNormal
			PRINTLN("[FingerprintKeypadHack] GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD Obj ", iIndex, " - Normal Difficulty - Patterns required = ", iRequired)
		ELSE
			PRINTLN("[FingerprintKeypadHack] GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD Obj ", iIndex, " - Hard Difficulty - Patterns required = ", iRequired)
		ENDIF
	ENDIF
	
	RETURN iRequired

ENDFUNC

PROC PROCESS_FINGERPRINT_KEYPAD_HACK_GAME_MC(OBJECT_INDEX tempObj, INT iobj, INT iMinigameType)

	IF sInteractWithVars.eInteractWith_CurrentState != IW_STATE_IDLE
		EXIT
	ENDIF
	
	//Check we're using a valid minigame type... fallback to fingerprint clone if not.
	IF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__ORDER_UNLOCK
		PRINTLN("[FingerprintKeypadHack] Processing FingerprintKeypadHack Obj ", iobj, " Minigame type: Order Unlock --------------------------------------------------")
	ELIF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__FINGERPRINT_CLONE
		PRINTLN("[FingerprintKeypadHack] Processing FingerprintKeypadHack Obj ", iobj, " Minigame type: Fingerprint Clone ---------------------------------------------")
	ELSE 
		iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__FINGERPRINT_CLONE
		PRINTLN("[FingerprintKeypadHack] Processing FingerprintKeypadHack Obj ", iobj, " Invalid Minigame type: Fallback to Fingerprint Clone -------------------------")
	ENDIF
	
	//Check if the use thermite option is set and process that mini-game instead.
	IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iobj].iObjectMinigame = ciFMMC_OBJECT_MINIGAME_TYPE__USE_THERMAL_CHARGE
	AND CAN_RUN_THERMITE_FINGERPRINT_KEYPAD_GAME_WITH_LIMITED_CHARGES(iObj) //If we run out of charges then use hacking instead.		
		PROCESS_BLOW_OPEN_DOOR_WITH_THERMAL_CHARGE(tempObj, iobj, TRUE)
		EXIT
	ENDIF
	
	IF iFingerprintKeypadForCurrentAnim > -1
	AND iFingerprintKeypadForCurrentAnim = iObj
		HANDLE_PHYSICAL_FINGERPRINT_KEYPAD_HACK_ANIM(tempObj, iObj) 
	ENDIF
	
	IF MC_playerBD[iLocalPart].iObjHacked = -1
		IF MC_serverBD.iObjHackPart[iobj] = -1
			IF MC_playerBD[iLocalPart].iObjHacking = -1
				IF bLocalPlayerPedOk
					IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
						IF NOT IS_PHONE_ONSCREEN()
						AND NOT IS_HUD_COMPONENT_ACTIVE(NEW_HUD_WEAPON_WHEEL)
							//IF PLAYER_CAN_START_INTERACT_WITH_MINIGAME_WITH_OBJ(-1, tempObj, GET_OBJECT_NET_ID_INDEX(iObj), FALSE, iObj) || TO BE REPLACED IN A FUTURE REFACTOR
							IF IS_PLAYER_REQUIRED_DIST_TO_INTERACT_WITH_KEYPAD(LocalPlayerPed, tempObj)
								IF fkhaFingerprintKeypadHackAnimState  = FKHA_STATE_NONE
									IF NOT SHOULD_OBJECT_INTERACTION_HELP_TEXT_BE_BLOCKED()
										DISPLAY_MINIGAME_PROMPT("MC_INTOBJ_HKKPH", iObj, TRUE) //"... to hack the keypad"
									ENDIF
									DISABLE_CONTROL_ACTION(FRONTEND_CONTROL,INPUT_CONTEXT)
									DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_SELECT_WEAPON)
									IF IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_CONTEXT)
										SET_OBJECT_HACKING(iObj)
										iFingerprintKeypadForCurrentAnim = iobj
										
										IF GET_RANDOM_INT_IN_RANGE(0, 2) > 0
											SET_BIT(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
										ELSE
											CLEAR_BIT(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
										ENDIF
										
										IF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__FINGERPRINT_CLONE
											SET_BIT(iLocalBoolCheck32, LBOOL32_STARTED_FINGERPRINT_CLONE)
										ELIF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__ORDER_UNLOCK
											SET_BIT(iLocalBoolCheck32, LBOOL32_STARTED_ORDER_UNLOCK)
										ENDIF
										
										IF NETWORK_IS_GAME_IN_PROGRESS()
											NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_LEAVE_CAMERA_CONTROL_ON)
											PRINTLN("[FingerprintKeypadHack] Taking player control away!")
											DISABLE_INTERACTION_MENU() 
										ELSE
											SET_PLAYER_CONTROL(LocalPlayer, FALSE)
											PRINTLN("[FingerprintKeypadHack] Taking player control away!")
										ENDIF
									ENDIF
								ENDIF
							ELSE
								PRINTLN("[FingerprintKeypadHack] Too far or can't Interact-With for OBJ ", iObj)
							ENDIF
						ELSE
							PRINTLN("[FingerprintKeypadHack] Phone or weapon wheel for OBJ ", iObj)
						ENDIF
					ELSE
						PRINTLN("[FingerprintKeypadHack] Player is in a vehicle", " for OBJ for OBJ ", iObj)
					ENDIF
				ELSE
					PRINTLN("[FingerprintKeypadHack] Player ped is not okay", " for OBJ for OBJ ", iObj)
				ENDIF
			ELSE
				PRINTLN("[FingerprintKeypadHack] iObjHacking is ", MC_playerBD[iLocalPart].iObjHacking, " for OBJ ", iObj)
			ENDIF
		ELSE
			IF MC_serverBD.iObjHackPart[iobj] = iLocalPart AND bLocalPlayerOK
				IF MC_playerBD[iLocalPart].iObjHacked = -1
					IF MC_playerBD[iLocalPart].iObjHacking = iobj
					
						IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("MC_INTOBJ_HKKPH")
							CLEAR_HELP(TRUE)
						ENDIF
						
						IF GET_DIST2_BETWEEN_ENTITIES(LocalPlayerPed, tempObj) < POW(2.0, 2.0)
							IF fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOPING
							
								IF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__ORDER_UNLOCK
									INT iNumPlays = GET_MP_INT_CHARACTER_STAT(MP_STAT_CR_ORDER)
									BOOL bShowFinalQuitWarning = IS_BIT_SET(iFingerprintKeypadQuitOnce, iObj)
									
									//Don't show the warning about triggering the alarm if it's already triggered.
									IF MC_PlayerBD[iLocalPart].iTeam > -1
										IF HAS_TEAM_TRIGGERED_AGGRO(MC_PlayerBD[iLocalPart].iTeam, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iAggroIndexBS_Entity_Obj)
											IF NOT IS_BIT_SET(sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_TEAM_HAS_AGGRO)
												SET_BIT(sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_TEAM_HAS_AGGRO)
											ENDIF
										ENDIF
									ENDIF
								
									PROCESS_ORDER_UNLOCK_MINIGAME(sOrderUnlockGameplay, sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD(iobj), iNumPlays, bShowFinalQuitWarning)
									
									IF IS_BIT_SET(sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_PASSED)
										SET_CURRENT_OBJECT_AS_HACKED()
										MC_PlayerBD[iLocalPart].iHackTime =  MC_PlayerBD[iLocalPart].iHackTime + GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sOrderUnlockGameplay.sBaseStruct.tdTimer)
										MC_PlayerBD[iLocalPart].iNumHacks++
										CLEAR_OBJECT_HACKING()
										CLEAN_UP_ORDER_UNLOCK(sOrderUnlockGameplay, sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
										START_MINIGAME_DAMAGE_PROTECTION()
										IF NOT IS_FAKE_MULTIPLAYER_MODE_SET()
											PRINTLN("[FingerprintKeypadHack] Incrmenting MP_STAT_CR_ORDER to: ", iNumPlays + 1)
											SET_MP_INT_CHARACTER_STAT(MP_STAT_CR_ORDER, iNumPlays + 1)
										ENDIF
										
										CLEAR_BIT(iLocalBoolCheck32, LBOOL32_STARTED_ORDER_UNLOCK)
										
										IF GET_RANDOM_INT_IN_RANGE(0, 2) > 0
											SET_BIT(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
										ELSE
											CLEAR_BIT(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
										ENDIF
										
										IF fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOPING
										OR fkhaFingerprintKeypadHackAnimState = FKHA_STATE_ENTER
											CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
											fkhaFingerprintKeypadHackAnimState = FKHA_STATE_SUCCESS_EXIT
											PRINTLN("[FingerprintKeypadHackAnim] Player is now entering the FKHA_STATE_SUCCESS_EXIT state!")
										ENDIF
										
										IF NOT IS_BIT_SET(sMissionLocalContinuityVars.iGeneralLocalTrackingBitset, ciContinuityGenericTrackingBS_HackUsed)
											PRINTLN("[JS][CONTINUITY] - HACKING - Setting order unlock as used")
											SET_BIT(sMissionLocalContinuityVars.iGeneralLocalTrackingBitset, ciContinuityGenericTrackingBS_HackUsed)
										ENDIF
									
									ELIF IS_BIT_SET(sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_FAILED)
										IF IS_BIT_SET(sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_TIMED_OUT)
										OR IS_BIT_SET(sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_OUT_OF_LIVES)
											MC_playerBD[iLocalPart].iHackingFails++
											MC_PlayerBD[iLocalPart].iHackTime =  MC_PlayerBD[iLocalPart].iHackTime + GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sOrderUnlockGameplay.sBaseStruct.tdTimer)
											CLEAN_UP_ORDER_UNLOCK(sOrderUnlockGameplay, sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
											START_MINIGAME_DAMAGE_PROTECTION()
											IF NOT IS_BIT_SET(iFingerprintKeypadFailedOnce, iObj)
												SET_BIT(iFingerprintKeypadFailedOnce, iObj)
											ELIF NOT IS_BIT_SET(iFingerprintKeypadFailedTwice, iObj)
												SET_BIT(iFingerprintKeypadFailedTwice, iObj)
											ENDIF
											
											IF fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOPING
											OR fkhaFingerprintKeypadHackAnimState = FKHA_STATE_ENTER
												CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
												fkhaFingerprintKeypadHackAnimState = FKHA_STATE_BACK_OUT
												PRINTLN("[FingerprintKeypadHackAnim] Player is now entering the FKHA_STATE_BACK_OUT state!")
											ENDIF
											
											BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_HackingFail, DEFAULT, DEFAULT, iObj)
									
										ELIF IS_BIT_SET(sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_QUIT)
											MC_PlayerBD[iLocalPart].iHackTime =  MC_PlayerBD[iLocalPart].iHackTime + GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sOrderUnlockGameplay.sBaseStruct.tdTimer)
											CLEAR_OBJECT_HACKING()
											CLEAN_UP_ORDER_UNLOCK(sOrderUnlockGameplay, sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
											START_MINIGAME_DAMAGE_PROTECTION()
											
											IF NOT IS_BIT_SET(iFingerprintKeypadQuitOnce, iObj)
												SET_BIT(iFingerprintKeypadQuitOnce, iObj)
											ELIF MC_PlayerBD[iLocalPart].iTeam > -1
												IF NOT HAS_TEAM_TRIGGERED_AGGRO(MC_PlayerBD[iLocalPart].iTeam, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iAggroIndexBS_Entity_Obj)
													PRINTLN("[FingerprintKeypadHack] - Triggering Aggro for team: ", MC_PlayerBD[iLocalPart].iTeam, " due to player quitting keypad twice iObj: ", iObj)
													BROADCAST_FMMC_TRIGGER_AGGRO_FOR_TEAM(MC_PlayerBD[iLocalPart].iTeam, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iAggroIndexBS_Entity_Obj)
												ENDIF
											ENDIF
											
											IF fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOPING
											OR fkhaFingerprintKeypadHackAnimState = FKHA_STATE_ENTER
												CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
												fkhaFingerprintKeypadHackAnimState = FKHA_STATE_QUICK_EXIT
												PRINTLN("[FingerprintKeypadHackAnim] Player is now entering the FKHA_STATE_QUICK_EXIT state!")
											ENDIF
										ENDIF
									ENDIF
								
								ELSE // iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__FINGERPRINT_CLONE
									
									INT iNumPlays = GET_MP_INT_CHARACTER_STAT(MP_STAT_CR_FINGERPRINT)
									BOOL bShowFinalQuitWarning = IS_BIT_SET(iFingerprintKeypadQuitOnce, iObj)
									
									//Don't show the warning about triggering the alarm if it's already triggered.
									IF MC_PlayerBD[iLocalPart].iTeam > -1
										IF HAS_TEAM_TRIGGERED_AGGRO(MC_PlayerBD[iLocalPart].iTeam, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iAggroIndexBS_Entity_Obj)
											IF NOT IS_BIT_SET(sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_TEAM_HAS_AGGRO)
												SET_BIT(sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_TEAM_HAS_AGGRO)
											ENDIF
										ENDIF
									ENDIF
									
									PROCESS_FINGERPRINT_MINIGAME(sFingerprintCloneGameplay, sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], GET_NUMBER_OF_PATTERNS_REQUIRED_FOR_KEYPAD(iobj), iNumPlays, bShowFinalQuitWarning) 
									IF IS_BIT_SET(sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_PASSED_SECTION)
										iFingerprintClone_PatternDone++
										PRINTLN("[FingerprintKeypadHack] - Number of Patterns passed increased to: ", iFingerprintClone_PatternDone)
									ENDIF
									
									IF IS_BIT_SET(sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_LOST_LIFE) 
										iFingerprintClone_LivesLost++
										PRINTLN("[FingerprintKeypadHack] - Number of lives lost increased to: ", iFingerprintClone_LivesLost)
									ENDIF
									
									IF IS_BIT_SET(sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_PASSED)
										SET_CURRENT_OBJECT_AS_HACKED()
										MC_PlayerBD[iLocalPart].iHackTime =  MC_PlayerBD[iLocalPart].iHackTime + GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sFingerprintCloneGameplay.sBaseStruct.tdTimer)
										MC_PlayerBD[iLocalPart].iNumHacks++
										CLEAR_OBJECT_HACKING()
										CLEAN_UP_FINGERPRINT_CLONE(sFingerprintCloneGameplay, sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
										START_MINIGAME_DAMAGE_PROTECTION()
										iFingerprintClone_PatternDone = 0
										iFingerprintClone_LivesLost = 0
										
										IF NOT IS_FAKE_MULTIPLAYER_MODE_SET()
											PRINTLN("[FingerprintKeypadHack] Incrmenting MP_STAT_CR_FINGERPRINT to: ", iNumPlays + 1)
											SET_MP_INT_CHARACTER_STAT(MP_STAT_CR_FINGERPRINT, iNumPlays + 1)
										ENDIF
										
										CLEAR_BIT(iLocalBoolCheck32, LBOOL32_STARTED_FINGERPRINT_CLONE)
										
										IF GET_RANDOM_INT_IN_RANGE(0, 2) > 0
											SET_BIT(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
										ELSE
											CLEAR_BIT(iLocalBoolCheck32, LBOOL32_FINGERPRINT_HACK_ANIM_USE_ALT)
										ENDIF
										
										IF fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOPING
										OR fkhaFingerprintKeypadHackAnimState = FKHA_STATE_ENTER
											CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
											fkhaFingerprintKeypadHackAnimState = FKHA_STATE_SUCCESS_EXIT
											PRINTLN("[FingerprintKeypadHackAnim] Player is now entering the FKHA_STATE_SUCCESS_EXIT state!")
										ENDIF
										
										IF NOT IS_BIT_SET(sMissionLocalContinuityVars.iGeneralLocalTrackingBitset, ciContinuityGenericTrackingBS_HackUsed)
											PRINTLN("[JS][CONTINUITY] - HACKING - Setting finger print unlock as used")
											SET_BIT(sMissionLocalContinuityVars.iGeneralLocalTrackingBitset, ciContinuityGenericTrackingBS_HackUsed)
										ENDIF
										
									ELIF IS_BIT_SET(sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_FAILED)	
										IF IS_BIT_SET(sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_TIMED_OUT)
										OR IS_BIT_SET(sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_OUT_OF_LIVES)
											MC_playerBD[iLocalPart].iHackingFails++
											MC_PlayerBD[iLocalPart].iHackTime =  MC_PlayerBD[iLocalPart].iHackTime + GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sFingerprintCloneGameplay.sBaseStruct.tdTimer)
											CLEAN_UP_FINGERPRINT_CLONE(sFingerprintCloneGameplay, sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
											START_MINIGAME_DAMAGE_PROTECTION()
											iFingerprintClone_PatternDone = 0
											iFingerprintClone_LivesLost = 0
											
											IF NOT IS_BIT_SET(iFingerprintKeypadFailedOnce, iObj)
												SET_BIT(iFingerprintKeypadFailedOnce, iObj)
											ELIF NOT IS_BIT_SET(iFingerprintKeypadFailedTwice, iObj)
												SET_BIT(iFingerprintKeypadFailedTwice, iObj)
											ENDIF
											
											IF fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOPING
											OR fkhaFingerprintKeypadHackAnimState = FKHA_STATE_ENTER
												CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
												fkhaFingerprintKeypadHackAnimState = FKHA_STATE_BACK_OUT
												PRINTLN("[FingerprintKeypadHackAnim] Player is now entering the FKHA_STATE_BACK_OUT state!")
											ENDIF
											
											BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_HackingFail, DEFAULT, DEFAULT, iObj)
									
										ELIF IS_BIT_SET(sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)].iBS, ciHGBS_QUIT)
											MC_PlayerBD[iLocalPart].iHackTime =  MC_PlayerBD[iLocalPart].iHackTime + GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sFingerprintCloneGameplay.sBaseStruct.tdTimer)
											CLEAN_UP_FINGERPRINT_CLONE(sFingerprintCloneGameplay, sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
											CLEAR_OBJECT_HACKING()
											START_MINIGAME_DAMAGE_PROTECTION()
											
											IF NOT IS_BIT_SET(iFingerprintKeypadQuitOnce, iObj)
												SET_BIT(iFingerprintKeypadQuitOnce, iObj)
											ELIF MC_PlayerBD[iLocalPart].iTeam > -1
												IF NOT HAS_TEAM_TRIGGERED_AGGRO(MC_PlayerBD[iLocalPart].iTeam, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iAggroIndexBS_Entity_Obj)
													PRINTLN("[FingerprintKeypadHack] - Triggering Aggro for team: ", MC_PlayerBD[iLocalPart].iTeam, " due to player quitting keypad twice iObj: ", iObj)
													BROADCAST_FMMC_TRIGGER_AGGRO_FOR_TEAM(MC_PlayerBD[iLocalPart].iTeam, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iAggroIndexBS_Entity_Obj)
												ENDIF
											ENDIF
											
											IF fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOPING
											OR fkhaFingerprintKeypadHackAnimState = FKHA_STATE_ENTER
												CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
												fkhaFingerprintKeypadHackAnimState = FKHA_STATE_QUICK_EXIT
												PRINTLN("[FingerprintKeypadHackAnim] Player is now entering the FKHA_STATE_QUICK_EXIT state!")
											ENDIF
										ENDIF
									ENDIF
								ENDIF
							ELIF fkhaFingerprintKeypadHackAnimState = FKHA_STATE_LOOP_PRE_EXIT 
									
								IF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__FINGERPRINT_CLONE
									CLEAR_BIT(iLocalBoolCheck32, LBOOL32_STARTED_FINGERPRINT_CLONE) 
								ELIF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__ORDER_UNLOCK
									CLEAR_BIT(iLocalBoolCheck32, LBOOL32_STARTED_ORDER_UNLOCK)
								ENDIF
								
								//IF PLAYER_CAN_START_INTERACT_WITH_MINIGAME_WITH_OBJ(-1, tempObj, GET_OBJECT_NET_ID_INDEX(iObj), FALSE, iObj) || TO BE REPLACED IN A FUTURE REFACTOR
									DISPLAY_MINIGAME_PROMPT("MC_INTOBJ_HKKPI", iObj, TRUE)
									DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_CONTEXT)
									DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_SELECT_WEAPON)
									DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL)
									DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_PAUSE_ALTERNATE)
									DISABLE_CELLPHONE_THIS_FRAME_ONLY()
									
									IF IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_CONTEXT)
									
										IF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__FINGERPRINT_CLONE
											SET_BIT(iLocalBoolCheck32, LBOOL32_STARTED_FINGERPRINT_CLONE)
										ELIF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__ORDER_UNLOCK
											SET_BIT(iLocalBoolCheck32, LBOOL32_STARTED_ORDER_UNLOCK)
										ENDIF
									
										CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
										fkhaFingerprintKeypadHackAnimState = FKHA_STATE_REATTEMPT
										PRINTLN("[FingerprintKeypadHackAnim] Player is now entering the FKHA_STATE_REATTEMPT state!")
			
									ELIF IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL,INPUT_FRONTEND_CANCEL)
										CLEAR_OBJECT_HACKING()
										
										CLEAR_BIT(iLocalBoolCheck31, LBOOL31_STARTED_ANIM_FOR_FINGERPRINT_KEYPAD_HACK)
										fkhaFingerprintKeypadHackAnimState = FKHA_STATE_EXIT
										PRINTLN("[FingerprintKeypadHackAnim] Player is now entering the FKHA_STATE_EXIT state!")
									ENDIF
								//ENDIF
							ENDIF
						ELSE
							PRINTLN("[FingerprintKeypadHack] out of range for OBJ ", iObj)
							CLEAR_OBJECT_HACKING()
							
							IF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__FINGERPRINT_CLONE
								CLEAR_BIT(iLocalBoolCheck32, LBOOL32_STARTED_FINGERPRINT_CLONE)
								CLEAN_UP_FINGERPRINT_CLONE(sFingerprintCloneGameplay, sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
							ELIF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__ORDER_UNLOCK
								CLEAR_BIT(iLocalBoolCheck32, LBOOL32_STARTED_ORDER_UNLOCK)
								CLEAN_UP_ORDER_UNLOCK(sOrderUnlockGameplay, sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
							ENDIF
							
							CLEAN_UP_PHYSICAL_FINGERPRINT_KEYPAD_HACK_ANIM()
						ENDIF
					ENDIF
				ENDIF
			ELSE
				IF MC_serverBD.iObjHackPart[iobj] != -1
				AND MC_serverBD.iObjHackPart[iobj] != iLocalPart
				
					//Block using cover near the keypads for hacking if a hack is ongoing by another player.
					IF IS_PLAYER_REQUIRED_DIST_TO_INTERACT_WITH_KEYPAD(LocalPlayerPed, tempObj)
						DISABLE_CONTROL_ACTION(FRONTEND_CONTROL,INPUT_COVER)
						IF IS_PED_IN_COVER(LocalPlayerPed)
							CLEAR_PED_TASKS(LocalPlayerPed)
						ENDIF
					ENDIF
				
					IF MC_playerBD[iLocalPart].iObjHacking = iobj
						PRINTLN("[FingerprintKeypadHack] someone else hacking OBJ ", iObj)
						CLEAR_OBJECT_HACKING()
						
						IF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__FINGERPRINT_CLONE
							CLEAR_BIT(iLocalBoolCheck32, LBOOL32_STARTED_FINGERPRINT_CLONE)
							CLEAN_UP_FINGERPRINT_CLONE(sFingerprintCloneGameplay, sFingerprintClone[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
							
						ELIF iMinigameType = ciFMMC_OBJECT_MINIGAME_TYPE__ORDER_UNLOCK
							CLEAR_BIT(iLocalBoolCheck32, LBOOL32_STARTED_ORDER_UNLOCK)
							CLEAN_UP_ORDER_UNLOCK(sOrderUnlockGameplay, sOrderUnlock[GET_HACKING_STRUCT_INDEX_TO_USE(iObj, ciENTITY_TYPE_OBJECT)], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
						ENDIF
						CLEAN_UP_PHYSICAL_FINGERPRINT_KEYPAD_HACK_ANIM()
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Phone Hacking/Snake ---------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions related to the Snake hacking minigame ------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

FUNC BOOL SHOULD_FORCE_PASS_HACK_MINIGAME()
	INT iTeam = MC_playerBD[iPartToUse].iTeam
	INT iRule = MC_serverBD_4.iCurrentHighestPriority[iTeam]
	
	IF iRule < FMMC_MAX_RULES
		RETURN g_FMMC_STRUCT.sFMMCEndConditions[iTeam].iProgressMinigame[iRule] = 1
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_FORCE_FAIL_HACK_MINIGAME()
	INT iTeam = MC_playerBD[iPartToUse].iTeam
	INT iRule = MC_serverBD_4.iCurrentHighestPriority[iTeam]
	
	IF iRule < FMMC_MAX_RULES
		RETURN g_FMMC_STRUCT.sFMMCEndConditions[iTeam].iProgressMinigame[iRule] = 2
	ENDIF
	
	RETURN FALSE
ENDFUNC


FUNC BOOL MAINTAIN_LESTER_SNAKE_MINIGAME(BOOL bForce = TRUE)
	
	IF NOT IS_BIT_SET(iLocalBoolCheck7, LBOOL7_HACKING_MINIGAME_COMPLETE) OR bForce
	
		INT iTeam = MC_playerBD[iLocalPart].iteam
		INT iRule = MC_serverBD_4.iCurrentHighestPriority[iTeam]
		
		IF IS_SAFE_TO_RUN_FAKE_PHONE_TASK(hackingMinigameData)
			IF NOT IS_PED_RUNNING_MOBILE_PHONE_TASK(LocalPlayerPed)
				TASK_USE_MOBILE_PHONE(LocalPlayerPed, TRUE, Mode_ToText)
				PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - PHONE TASK GIVEN - TASK_USE_MOBILE_PHONE")
			ELSE
				//SET_PED_CAN_PLAY_GESTURE_ANIMS(LocalPlayerPed, FALSE)
				TASK_LOOK_AT_COORD(LocalPlayerPed, GET_PED_BONE_COORDS(LocalPlayerPed, BONETAG_PH_R_HAND, <<0,0,0>>), -1, SLF_DEFAULT)
			ENDIF
		ELSE
			PRINTLN("[RCC MISSION] NOT IS_SAFE_TO_RUN_FAKE_PHONE_TASK")
		ENDIF
		
		#IF IS_DEBUG_BUILD
		IF NOT SHOULD_DEBUG_LAUNCH_PHONE_HACK_MINIGAME() // FIX FOR DEBUG LAUNCH TESTING
		#ENDIF
			IF NOT IS_BIT_SET(MC_playerBD[iLocalPart].iClientBitSet2, PBBOOL2_USE_FAKE_PHONE)
				SET_BIT(MC_playerBD[iLocalPart].iClientBitSet2, PBBOOL2_USE_FAKE_PHONE)
				PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - SET USE FAKE PHONE")
			ENDIF
		#IF IS_DEBUG_BUILD
		ENDIF
		#ENDIF
		
		//DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_AIM)
		NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE)
		
		IF NOT HAS_MINIGAME_TIMER_BEEN_INITIALISED(0)
			PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
			PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - START MINIGAME TIMER - SLOT 0")							
			INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
			START_MINIGAME_TIMER_FOR_TELEMETRY(0)
		ENDIF
		
		IF NOT IS_BIT_SET(hackingMinigameData.i_CircuitBitSet, BIT_SET_CIRCUIT_START_TIMER)
			REINIT_NET_TIMER(stMGTimer0)
			SET_BIT(hackingMinigameData.i_CircuitBitSet, BIT_SET_CIRCUIT_START_TIMER)
		ENDIF
		
		DISABLE_DPADDOWN_THIS_FRAME()
		
		BOOL bHard
		#IF IS_DEBUG_BUILD
		IF SHOULD_DEBUG_LAUNCH_PHONE_HACK_MINIGAME()
			bHard = TRUE
		ELSE
		#ENDIF
			IF IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD)
				bHard = TRUE
			ENDIF
		#IF IS_DEBUG_BUILD
		ENDIF
		#ENDIF
		
		PRINTLN("[RCC MISSION] MC_PlayerBD[iLocalPart].inumHacks test 0 = ", MC_PlayerBD[iLocalPart].inumHacks)

		RUN_CIRCUIT_HACKING_MINIGAME(hackingMinigameData,bHard,DEFAULT,TRUE)
		
		IF IS_BIT_SET(hackingMinigameData.i_CircuitBitSet, BIT_SET_CIRCUIT_LEVEL_FAILED)
			INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
			PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
		ENDIF
		
		IF HAS_PLAYER_BEAT_CIRCUIT_HACKING(hackingMinigameData)
		OR SHOULD_FORCE_PASS_HACK_MINIGAME()
			BROADCAST_HEIST_END_HACK_MINIGAME(ALL_PLAYERS_ON_SCRIPT(TRUE), TRUE, MC_playerBD[iLocalPart].iTeam)
			CLEANUP_AND_QUIT_CIRCUIT_HACKING_MINIGAME(hackingMinigameData, IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD))
			
			SET_BIT(iLocalBoolCheck7,LBOOL7_HACKING_MINIGAME_COMPLETE)
			
			IF IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD)
				SET_BIT(MC_playerBD[iLocalPart].iClientBitSet2, PBBOOL2_HACKING_MINIGAME_COMPLETED)
			ENDIF
			
			SET_PED_CONFIG_FLAG(LocalPlayerPed, PCF_PreventAutoShuffleToDriversSeat, FALSE)
			
			SET_BIT(MC_playerBD[iLocalPart].iClientBitSet2, PBBOOL2_HACKING_MINIGAME_COMPLETED)
			
			PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - AWARD GIVEN - HAS_PLAYER_BEAT_CIRCUIT_HACKING - TRUE")
			MC_playerBD[iLocalPart].iHackMGDialogue = -1
			
			INCREMENT_MEDAL_OBJECTIVES_COMPLETED(iTeam, iRule)
			
			REQUEST_INCREMENT_LOCAL_PLAYER_SCORE_FOR_CURRENT_OBJECTIVE()
			
			STORE_MINIGAME_TIMER_FOR_TELEMETRY(0)
			STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
			PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
			PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - STORE_MINIGAME_TIMER_FOR_TELEMETRY( - SLOT 0")
			
			MC_PlayerBD[iLocalPart].iHackTime = GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(stMGTimer0)
			MC_PlayerBD[iLocalPart].inumHacks++
			PRINTLN("[RCC MISSION] inumHacks HEIST TELEMETRY CIRCUIT BOARD MINIGAME  -", MC_playerBD[iLocalPart].iNumHacks)
			
			#IF IS_DEBUG_BUILD
				bDebugCircuitHack = FALSE
			#ENDIF
			
			RETURN TRUE
			
		ELIF HAS_PLAYER_FAILED_CIRCUIT_HACKING(hackingMinigameData)
		OR SHOULD_FORCE_FAIL_HACK_MINIGAME()
			BROADCAST_HEIST_END_HACK_MINIGAME(ALL_PLAYERS_ON_SCRIPT(TRUE), FALSE, MC_playerBD[iLocalPart].iTeam)
			CLEANUP_AND_QUIT_CIRCUIT_HACKING_MINIGAME(hackingMinigameData, IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD))
			
			SET_BIT(iLocalBoolCheck7, LBOOL7_HACKING_MINIGAME_COMPLETE)
			
			SET_PED_CONFIG_FLAG(LocalPlayerPed, PCF_PreventAutoShuffleToDriversSeat,FALSE)
			
			SET_BIT(MC_playerBD[iLocalPart].iClientBitSet2, PBBOOL2_HACKING_MINIGAME_FAILED)
			MC_playerBD[iLocalPart].iHackMGDialogue = -1
			PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME2 - AWARD GIVEN - HAS_PLAYER_BEAT_CIRCUIT_HACKING - FALSE")
		
			INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
			PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
			
			#IF IS_DEBUG_BUILD
				bDebugCircuitHack = FALSE
			#ENDIF
			
		ELSE
			CLEAR_ANY_OBJECTIVE_TEXT()
			PRINTLN("[RCC MISSION] [MB] Clear_Any_Objective_Text() due to Hacking Minigame (MAINTAIN_LESTER_SNAKE_MINIGAME)")
		ENDIF
	ENDIF
		
	RETURN FALSE
ENDFUNC

PROC PROCESS_LESTER_SNAKE_GAME_MC(OBJECT_INDEX tempObj, INT iobj)
	
	IF MC_playerBD[iLocalPart].iObjHacked = -1
		IF MC_serverBD.iObjHackPart[iobj] = -1
			IF MC_playerBD[iLocalPart].iObjHacking = -1
				IF bLocalPlayerPedOk
					IF GET_DIST2_BETWEEN_ENTITIES(LocalPlayerPed, tempObj) < POW(2.0, 2.0)
					//AND PLAYER_CAN_START_INTERACT_WITH_MINIGAME_WITH_OBJ(-1, tempObj, GET_OBJECT_NET_ID_INDEX(iObj), FALSE, iObj) || To be replaced if there's a future Lester Snake refactor
						vGoToPointOffset = vHackKeypadGotoOffset
						
						VECTOR vAACoordOb 
						VECTOR vAACoordPro
						vAACoordOb = GET_ENTITY_COORDS(tempObj)
						vAACoordOb.z = vAACoordOb.z + fThisTweakValue1
						
						vAACoordPro = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,vHackAAOffset)
						vAACoordPro.z = vAACoordPro.z - fThisTweakValue2
						
						//DRAW_DEBUG_ANGLED_AREA(vAACoordOb, vAACoordPro,1.000000,255,0,0,100)
						
						//vGoToPoint = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(tempObj,vGoToPointOffset)
						
						DRAW_DEBUG_CROSS(vGoToPoint,0.5,0,0,255,255)
						
						//IF IS_ENTITY_IN_ANGLED_AREA( LocalPlayerPed, vAACoordOb, vAACoordPro, 1.200000)
							IF NOT IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
								IF NOT IS_PHONE_ONSCREEN()
								
									BOOL IsMiniGameBlocked
									IsMiniGameBlocked = IS_THE_MINIGAME_OBJECT_BLOCKED_BY_VEH(tempObj,1.0)
									
									IF NOT IsMiniGameBlocked
										DISPLAY_MINIGAME_PROMPT("MC_HACK_1", iObj, TRUE)
									ENDIF
									DISABLE_CONTROL_ACTION(FRONTEND_CONTROL,INPUT_CONTEXT)
									IF IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL,INPUT_CONTEXT)
										SET_OBJECT_HACKING(iObj)
										SET_BIT(iLocalBoolCheck14, LBOOL14_ALLOW_LESTER_SNAKE_MINIGAME)
										SET_BIT(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD)
									ENDIF
									
								ENDIF
							ENDIF
						//ENDIF
					ELSE
						//If the minigame is running and we're too far away to do the hacking, clear it up
						IF IS_BIT_SET(hackingMinigameData.i_CircuitBitSet, BIT_SET_CIRCUIT_GAME_RUNNING)
							CLEANUP_AND_QUIT_CIRCUIT_HACKING_MINIGAME(hackingMinigameData, IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD))
							PRINTLN("clearing up hacking minigame because too far away")
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		
			IF IS_BIT_SET(iLocalBoolCheck7, LBOOL7_HACKING_MINIGAME_COMPLETE) //Clear this while the minigame isn't being played
				CLEAR_BIT(iLocalBoolCheck7, LBOOL7_HACKING_MINIGAME_COMPLETE)
				PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - CLEAR_BIT(iLocalBoolCheck7, LBOOL7_HACKING_MINIGAME_COMPLETE)")
			ENDIF
		ELSE
			IF MC_serverBD.iObjHackPart[iobj] = iLocalPart AND bLocalPlayerOK
				IF MC_playerBD[iLocalPart].iObjHacked = -1
					IF MC_playerBD[iLocalPart].iObjHacking = iobj
					 
						IF MAINTAIN_LESTER_SNAKE_MINIGAME() // Runs the minigame and returns true if the player clears all of the levels
							CLEANUP_AND_QUIT_CIRCUIT_HACKING_MINIGAME(hackingMinigameData, IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD))
							SET_CURRENT_OBJECT_AS_HACKED()
							CLEAR_OBJECT_HACKING()
							PRINTLN("PROCESS_LESTER_SNAKE_GAME_MC - I noticed you won the hacking minigame")
							
							CLEAR_BIT(iLocalBoolCheck14, LBOOL14_ALLOW_LESTER_SNAKE_MINIGAME)
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
ENDPROC

PROC TASK_FAKE_PHONE_HACKING()
	VEHICLE_INDEX e_TempVehicle = GET_VEHICLE_PED_IS_IN(LocalPlayerPed)
	
	SWITCH e_FakePhoneState
		CASE FPPS_INIT
			IF IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
			AND NOT DOES_ENTITY_EXIST(e_DefaultPlayerPhone)
				CPRINTLN(DEBUG_COLIN, "[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 1 - Getting LocalPlayerPed Vehicle")
				
				VECTOR v_TempVector
				v_TempVector = GET_PED_BONE_COORDS(GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT), BONETAG_R_HAND, <<0, 0, 0>>)
				
				CPRINTLN(DEBUG_COLIN, "[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 2 - Get Front Right Seat Ped's Right Hand Bonetag Pos")
				
				// Grab the default phone hacker ped uses/looks at during minigame
				e_DefaultPlayerPhone = GET_CLOSEST_OBJECT_OF_TYPE(v_TempVector, 0.1, PROP_PLAYER_PHONE_01, FALSE, FALSE, FALSE)
				
				CPRINTLN(DEBUG_COLIN, "[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 3 - Get Nearest Phone Object")
				
				PRINTLN("[RCC MISSION] TASK_FAKE_PHONE_HACKING - Local Player: ",  GET_PLAYER_NAME(NETWORK_GET_PLAYER_INDEX_FROM_PED(LocalPlayerPed)))
				PRINTLN("[RCC MISSION] TASK_FAKE_PHONE_HACKING - Vehicle Local Player ", GET_PLAYER_NAME(NETWORK_GET_PLAYER_INDEX_FROM_PED(LocalPlayerPed)), " is in: ", GET_MODEL_NAME_STRING((GET_ENTITY_MODEL(GET_VEHICLE_PED_IS_IN(LocalPlayerPed)))))
				PRINTLN("[RCC MISSION] TASK_FAKE_PHONE_HACKING - Player Ped in Front Right Seat is: ", GET_PLAYER_NAME(NETWORK_GET_PLAYER_INDEX_FROM_PED(GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT))))
				
				
				PRINTLN("[RCC MISSION] TASK_FAKE_PHONE_HACKING - Player in Front Right Seat, Right Hand Bonetag Coords: ", "<<", v_TempVector.x, ",", v_TempVector.y, ",", v_TempVector.z, ">>")
				
				IF e_DefaultPlayerPhone <> NULL
					PRINTLN("[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 4a - Found & Grabbed Object.")
				ELSE
					PRINTLN("[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 4b - Coundn't Find Object.")
				ENDIF
			ENDIF
			
			IF DOES_ENTITY_EXIST(e_DefaultPlayerPhone)
				CPRINTLN(DEBUG_COLIN, "[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 5 - Phone object exists")
				
				// Check default pohone object is invisible
				IF IS_ENTITY_VISIBLE(e_DefaultPlayerPhone)
					SET_ENTITY_VISIBLE(e_DefaultPlayerPhone, FALSE)
					CPRINTLN(DEBUG_COLIN, "[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 6 - Set Object Invisible 1.")
				ENDIF
				
				PED_INDEX e_HackingPed
				e_HackingPed = GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT)
				
				REQUEST_MODEL(Prop_Phone_ING_03)
				
				IF HAS_MODEL_LOADED(Prop_Phone_ING_03)
					// Create Fake Phone we can render sprite to
					e_FakePlayerPhone = CREATE_OBJECT(Prop_Phone_ING_03, GET_PED_BONE_COORDS(GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT), BONETAG_R_HAND, <<0, 0, 0>>), FALSE, FALSE)
					SET_ENTITY_ROTATION(e_FakePlayerPhone, GET_ENTITY_ROTATION(e_DefaultPlayerPhone))
					FREEZE_ENTITY_POSITION(e_FakePlayerPhone, TRUE)
					SET_ENTITY_COLLISION(e_FakePlayerPhone, FALSE)
					ATTACH_ENTITY_TO_ENTITY(e_FakePlayerPhone, e_HackingPed, GET_PED_BONE_INDEX(e_HackingPed, BONETAG_PH_R_HAND), <<0, 0, 0>>, <<0, 0, 0>>, TRUE)
					SET_ENTITY_INVINCIBLE(e_FakePlayerPhone, TRUE)
					SET_ENTITY_VISIBLE(e_FakePlayerPhone, TRUE)
					SET_MODEL_AS_NO_LONGER_NEEDED(Prop_Phone_ING_03)
					CPRINTLN(DEBUG_COLIN, "TASK_FAKE_PHONE_HACKING - Check 7 - Fake Phone Created")
					
					REQUEST_STREAMED_TEXTURE_DICT("MPCircuitHack2")
					CPRINTLN(DEBUG_COLIN, "TASK_FAKE_PHONE_HACKING - Check 8 - Requesting Streamed Texture Dictionary - MPCircuitHack2")
					
					e_FakePhoneState = FPPS_UPDATE
					CPRINTLN(DEBUG_COLIN, "TASK_FAKE_PHONE_HACKING - Check 9 - Moving to Update State")
				ENDIF
			ENDIF
		BREAK
		
		
		CASE FPPS_UPDATE
			// PHONE GRABBING RANGE DEBUG SPHERE
			//#IF IS_DEBUG_BUILD
			//	IF DOES_ENTITY_EXIST(GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT))
			//		DRAW_DEBUG_SPHERE(GET_PED_BONE_COORDS(GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT), BONETAG_PH_R_HAND, <<0,0,0>>), 0.1, 20, 190, 20, 120)
			//	ENDIF
			//#ENDIF
			
			IF DOES_ENTITY_EXIST(e_DefaultPlayerPhone)
				IF IS_ENTITY_VISIBLE(e_DefaultPlayerPhone)
					SET_ENTITY_VISIBLE(e_DefaultPlayerPhone, FALSE)
					CPRINTLN(DEBUG_COLIN, "[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 10 - Set Object Invisible 2.")
				ENDIF
				
			ELSE
				// REGRAB THE PHONE
				
				CPRINTLN(DEBUG_COLIN, "[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 11 - Phone no longer exists in update state.")
				
				VECTOR v_TempVector
				
				IF DOES_ENTITY_EXIST(GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT))
				AND IS_NET_PLAYER_OK(NETWORK_GET_PLAYER_INDEX_FROM_PED(GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT)))
					v_TempVector = GET_PED_BONE_COORDS(GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT), BONETAG_PH_R_HAND, <<0, 0, 0>>)
				ENDIF
				
				CPRINTLN(DEBUG_COLIN, "[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 12 - Attempt phone object regrab")
				
				IF NOT IS_VECTOR_ZERO(v_TempVector)
					e_DefaultPlayerPhone = GET_CLOSEST_OBJECT_OF_TYPE(v_TempVector, 0.1, PROP_PLAYER_PHONE_01, FALSE, FALSE, FALSE)
				ENDIF
				
				IF e_DefaultPlayerPhone <> NULL
					PRINTLN("[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 13a - Found & Grabbed Object.")
				ELSE
					PRINTLN("[RCC MISSION] TASK_FAKE_PHONE_HACKING - Check 13b - Coundn't Find Object.")
				ENDIF
			ENDIF
			
			
			// RENDER TO FAKE PHONE RENDER TARGET
			IF DOES_ENTITY_EXIST(e_FakePlayerPhone)
				CPRINTLN(DEBUG_COLIN, "TASK_FAKE_PHONE_HACKING - Render to Fake Phone")
				
				IF HAS_STREAMED_TEXTURE_DICT_LOADED("MPCircuitHack2")
					INT iCellphoneTarget
					iCellphoneTarget = -1
					INT iDefaultTarget
					iDefaultTarget = GET_DEFAULT_SCRIPT_RENDERTARGET_RENDER_ID()

					GET_MOBILE_PHONE_RENDER_ID(iCellphoneTarget)

					IF iCellphoneTarget != -1
						//CELL_HORIZONTAL_MODE_TOGGLE(TRUE)
						
						SET_TEXT_RENDER_ID(iCellphoneTarget)
						
						DRAW_SPRITE("MPCircuitHack2", "CBLevel2", 0.5, 0.5, 1, 1, 90.0, 255, 255, 255, 255)
						
						SET_TEXT_RENDER_ID(iDefaultTarget)
					ENDIF
					
				ELSE
					REQUEST_STREAMED_TEXTURE_DICT("MPCircuitHack2")
					CPRINTLN(DEBUG_COLIN, "TASK_FAKE_PHONE_HACKING - Requesting Streamed Texture Dictionary again")
				ENDIF
				
				
				IF DOES_ENTITY_EXIST(GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT))
				AND NOT IS_NET_PLAYER_OK(NETWORK_GET_PLAYER_INDEX_FROM_PED(GET_PED_IN_VEHICLE_SEAT(e_TempVehicle, VS_FRONT_RIGHT)))
					DELETE_OBJECT(e_FakePlayerPhone)
					PRINTLN("[RCC MISSION] TASK_FAKE_PHONE_HACKING - Local Player: ",  GET_PLAYER_NAME(NETWORK_GET_PLAYER_INDEX_FROM_PED(LocalPlayerPed)), " - deleted phone object 2")
					SET_STREAMED_TEXTURE_DICT_AS_NO_LONGER_NEEDED("MPCircuitHack2")
				ENDIF
			ENDIF
		BREAK
	ENDSWITCH
ENDPROC

PROC PROCESS_SERVER_CIRCUIT_HACK_MG_INIT(INT iDialogueCausingHack)
	
	IF iDialogueCausingHack >= 0
	AND iDialogueCausingHack < FMMC_MAX_DIALOGUES
	AND NOT FMMC_IS_LONG_BIT_SET(MC_serverBD_1.iHackDialogueCompletedBS, iDialogueCausingHack)
		
		SET_BIT(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_FIND_PLAYER)
		PRINTLN("[RCC MISSION] [MJM] PROCESS_SERVER_CIRCUIT_HACK_MG_INIT - SET_BIT(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_FIND_PLAYER)")
		
		INT iTeam = g_FMMC_STRUCT.sDialogueTriggers[iDialogueCausingHack].iTeam
		INT iRule = g_FMMC_STRUCT.sDialogueTriggers[iDialogueCausingHack].iRule
		
		IF iRule > -1
		AND iRule < FMMC_MAX_RULES
			IF IS_BIT_SET(g_FMMC_STRUCT.sDialogueTriggers[iDialogueCausingHack].iDialogueBitset, iBS_DialogueBlockProgress)
				IF NOT IS_BIT_SET(MC_serverBD_1.iObjectiveProgressionHeldUpBitset[iTeam], iRule)
					PRINTLN("[RCC MISSION] PROCESS_SERVER_CIRCUIT_HACK_MG_INIT - iObjectiveProgressionHeldUpBitset / objective progression to be held up for team ",iTeam," and rule ",iRule," by circuit hack minigame")
					SET_BIT(MC_serverBD_1.iObjectiveProgressionHeldUpBitset[iTeam], iRule)
				ENDIF
			ENDIF
			
			IF IS_BIT_SET(g_FMMC_STRUCT.sDialogueTriggers[iDialogueCausingHack].iDialogueBitset, iBS_DialogueForceProgress)
				SET_BIT(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_PASSES_RULE)
			ELSE
				CLEAR_BIT(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_PASSES_RULE)
			ENDIF
			
			IF IS_BIT_SET(g_FMMC_STRUCT.sDialogueTriggers[iDialogueCausingHack].iDialogueBitset, iBS_DialogueFailOnMinigame)
				SET_BIT(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_FAIL_ON_FAIL)
			ELSE 
				CLEAR_BIT(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_FAIL_ON_FAIL)
			ENDIF
			
			IF IS_BIT_SET(g_FMMC_STRUCT.sDialogueTriggers[iDialogueCausingHack].iDialogueBitset, iBS_DialogueUseHardMinigame)
				SET_BIT(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD)
			ELSE
				CLEAR_BIT(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD)
			ENDIF
			
			MC_serverBD_1.iVehicleForHackingMG = g_FMMC_STRUCT.sDialogueTriggers[iDialogueCausingHack].iVehMinigameIndex
			
			FMMC_SET_LONG_BIT(MC_serverBD_1.iHackDialogueCompletedBS, iDialogueCausingHack)
			
		ENDIF
	ENDIF
	
ENDPROC

PROC PROCESS_SERVER_CIRCUIT_HACK_MG_END(INT iTeam, BOOL bPass)
	
	IF bPass
		//Force progress
		IF IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_PASSES_RULE)
			SET_TEAM_OBJECTIVE_OUTCOME(iTeam, MC_serverBD_4.iCurrentHighestPriority[iTeam], TRUE)
			INVALIDATE_UP_TO_AND_INCLUDING_OBJECTIVE(iTeam, MC_serverBD_4.iCurrentHighestPriority[iTeam], TRUE)
								
			PRINTLN("[RCC MISSION] Rule: ",MC_serverBD_4.iCurrentHighestPriority[iTeam]," FOR TEAM: ",iteam," Progressed BECAUSE HACK MINIGAME PASSED: ")
		ENDIF
	ELSE
		//Fail mission if creator option set
		IF IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset,SBBOOL_HACK_FAIL_ON_FAIL)
			MC_serverBD.iReasonForObjEnd[iTeam] = OBJ_END_REASON_HACK_OBJ
			REQUEST_SET_TEAM_FAILED(iTeam,mFail_HACK_OBJ)
			CLEAR_BIT(MC_serverBD_1.iServerHackMGBitset,SBBOOL_HACK_FAIL_ON_FAIL)
			PRINTLN("[RCC MISSION] MISSION FAILED FOR TEAM:",iteam," BECAUSE HACK MINIGAME FAILED: ")
		ENDIF
	ENDIF
	
	PRINTLN("[MJM] PROCESS_SERVER_CIRCUIT_HACK_MG_END - MC_serverBD_1.iPlayerForHackingMG = ", MC_serverBD_1.iPlayerForHackingMG)
	MC_serverBD_1.iPlayerForHackingMG = -1
	
ENDPROC

PROC MAINTAIN_PHONE_HACK_MINIGAME()
	
	IF MC_serverBD_1.iPlayerForHackingMG != -1
		IF IS_PED_SITTING_IN_ANY_VEHICLE(LocalPlayerPed) // url:bugstar:2228360
			IF MC_serverBD_1.iPlayerForHackingMG = iLocalPart
				IF NOT IS_BIT_SET(iLocalBoolCheck7, LBOOL7_HACKING_MINIGAME_COMPLETE)
				
					INT iTeam = MC_playerBD[iPartToUse].iteam
					INT iRule = MC_serverBD_4.iCurrentHighestPriority[iTeam]
					
					IF IS_SAFE_TO_RUN_FAKE_PHONE_TASK(hackingMinigameData)
						IF NOT IS_PED_RUNNING_MOBILE_PHONE_TASK(LocalPlayerPed)
							TASK_USE_MOBILE_PHONE(LocalPlayerPed, TRUE, Mode_ToText)
							PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - PHONE TASK GIVEN - TASK_USE_MOBILE_PHONE")
						ELSE
							//SET_PED_CAN_PLAY_GESTURE_ANIMS(LocalPlayerPed, FALSE)
							TASK_LOOK_AT_COORD(LocalPlayerPed, GET_PED_BONE_COORDS(LocalPlayerPed, BONETAG_PH_R_HAND, <<0,0,0>>), -1, SLF_DEFAULT)
						ENDIF
					ELSE
						PRINTLN("[RCC MISSION] NOT IS_SAFE_TO_RUN_FAKE_PHONE_TASK")
					ENDIF

					IF NOT IS_BIT_SET(MC_playerBD[MC_serverBD_1.iPlayerForHackingMG].iClientBitSet2, PBBOOL2_USE_FAKE_PHONE)
						SET_BIT(MC_playerBD[MC_serverBD_1.iPlayerForHackingMG].iClientBitSet2, PBBOOL2_USE_FAKE_PHONE)
						PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - SET USE FAKE PHONE")
					ENDIF
					
					DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_AIM)
					
					IF NOT HAS_MINIGAME_TIMER_BEEN_INITIALISED(0)
						PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
						PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - START MINIGAME TIMER - SLOT 0")							
						INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
						START_MINIGAME_TIMER_FOR_TELEMETRY(0)
					ENDIF
					
					IF NOT IS_BIT_SET(hackingMinigameData.i_CircuitBitSet, BIT_SET_CIRCUIT_START_TIMER)
						REINIT_NET_TIMER(stMGTimer0)
						SET_BIT(hackingMinigameData.i_CircuitBitSet, BIT_SET_CIRCUIT_START_TIMER)
					ENDIF
					
					DISABLE_DPADDOWN_THIS_FRAME()
					
					IF NOT GET_PED_CONFIG_FLAG(LocalPlayerPed, PCF_PreventAutoShuffleToDriversSeat)
						SET_PED_CONFIG_FLAG(LocalPlayerPed, PCF_PreventAutoShuffleToDriversSeat, TRUE)
					ENDIF
					
					BOOL bHard = IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD)
					PRINTLN("[RCC MISSION] MC_PlayerBD[iPartToUse].inumHacks test 0 = ", MC_PlayerBD[iPartToUse].inumHacks)

					RUN_CIRCUIT_HACKING_MINIGAME(hackingMinigameData,bHard)
					
					IF IS_BIT_SET(hackingMinigameData.i_CircuitBitSet, BIT_SET_CIRCUIT_LEVEL_FAILED)
						INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
						PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
					ENDIF
					
					IF HAS_PLAYER_BEAT_CIRCUIT_HACKING(hackingMinigameData)
					OR SHOULD_FORCE_PASS_HACK_MINIGAME()
						BROADCAST_HEIST_END_HACK_MINIGAME(ALL_PLAYERS_ON_SCRIPT(TRUE), TRUE, MC_playerBD[iPartToUse].iTeam)
						CLEANUP_AND_QUIT_CIRCUIT_HACKING_MINIGAME(hackingMinigameData, IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD))
						
						SET_BIT(iLocalBoolCheck7,LBOOL7_HACKING_MINIGAME_COMPLETE)
						
						IF IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD)
							SET_BIT(MC_playerBD[iPartToUse].iClientBitSet2, PBBOOL2_HACKING_MINIGAME_COMPLETED)
						ENDIF
						
						SET_PED_CONFIG_FLAG(LocalPlayerPed, PCF_PreventAutoShuffleToDriversSeat, FALSE)
						
						SET_BIT(MC_playerBD[iPartToUse].iClientBitSet2, PBBOOL2_HACKING_MINIGAME_COMPLETED)
						
						PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - AWARD GIVEN - HAS_PLAYER_BEAT_CIRCUIT_HACKING - TRUE")
						MC_playerBD[iPartToUse].iHackMGDialogue = -1
						
						INCREMENT_MEDAL_OBJECTIVES_COMPLETED(iTeam, iRule)
						
						REQUEST_INCREMENT_LOCAL_PLAYER_SCORE_FOR_CURRENT_OBJECTIVE()
						
						STORE_MINIGAME_TIMER_FOR_TELEMETRY(0)
						STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
						PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - STORE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
						PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - STORE_MINIGAME_TIMER_FOR_TELEMETRY( - SLOT 0")
						
						MC_PlayerBD[iPartToUse].iHackTime = GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(stMGTimer0)
						MC_PlayerBD[iPartToUse].inumHacks++
						PRINTLN("[RCC MISSION] inumHacks HEIST TELEMETRY CIRCUIT BOARD MINIGAME  -", MC_playerBD[iPartToUse].iNumHacks)
						
						#IF IS_DEBUG_BUILD
							bDebugCircuitHack = FALSE
						#ENDIF
						
					ELIF HAS_PLAYER_FAILED_CIRCUIT_HACKING(hackingMinigameData)
					OR SHOULD_FORCE_FAIL_HACK_MINIGAME()
						BROADCAST_HEIST_END_HACK_MINIGAME(ALL_PLAYERS_ON_SCRIPT(TRUE), FALSE, MC_playerBD[iPartToUse].iTeam)
						CLEANUP_AND_QUIT_CIRCUIT_HACKING_MINIGAME(hackingMinigameData, IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD))
						
						SET_BIT(iLocalBoolCheck7, LBOOL7_HACKING_MINIGAME_COMPLETE)
						
						SET_PED_CONFIG_FLAG(LocalPlayerPed, PCF_PreventAutoShuffleToDriversSeat,FALSE)
						
						SET_BIT(MC_playerBD[iPartToUse].iClientBitSet2, PBBOOL2_HACKING_MINIGAME_FAILED)
						MC_playerBD[iPartToUse].iHackMGDialogue = -1
						PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - AWARD GIVEN - HAS_PLAYER_BEAT_CIRCUIT_HACKING - FALSE")
					
						INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY(0)
						PRINTLN("[RCC MISSION] HACKING (CIRCUIT BOARD) - INCREASE_MINIGAME_ATTEMPTS_FOR_TELEMETRY - SLOT 0")
						
						#IF IS_DEBUG_BUILD
							bDebugCircuitHack = FALSE
						#ENDIF
						
					ELSE
						CLEAR_ANY_OBJECTIVE_TEXT()
						PRINTLN("[RCC MISSION] [MB] Clear_Any_Objective_Text() due to Hacking Minigame")
					ENDIF
				ENDIF
				
			ELSE
				IF NOT IS_BIT_SET(MC_playerBD[ MC_serverBD_1.iPlayerForHackingMG ].iClientBitSet2, PBBOOL2_HACKING_MINIGAME_COMPLETED)
					
					IF NOT IS_PHONE_ONSCREEN()
						IF IS_BIT_SET(MC_playerBD[ MC_serverBD_1.iPlayerForHackingMG ].iClientBitSet2, PBBOOL2_USE_FAKE_PHONE)
							PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - Local Player: ",  GET_PLAYER_NAME(NETWORK_GET_PLAYER_INDEX_FROM_PED(LocalPlayerPed)), ", calling TASK_FAKE_PHONE_HACKING")
							TASK_FAKE_PHONE_HACKING()
						ENDIF
					ENDIF
				
				ELSE
					PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - Local Player: ",  GET_PLAYER_NAME(NETWORK_GET_PLAYER_INDEX_FROM_PED(LocalPlayerPed)), ", minigame over - need to clean up phone object")
					
					IF DOES_ENTITY_EXIST(e_FakePlayerPhone)
						DELETE_OBJECT(e_FakePlayerPhone)
						PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - Local Player: ",  GET_PLAYER_NAME(NETWORK_GET_PLAYER_INDEX_FROM_PED(LocalPlayerPed)), " - deleted phone object 1")
						SET_STREAMED_TEXTURE_DICT_AS_NO_LONGER_NEEDED("MPCircuitHack2")
						e_FakePhoneState = FPPS_INIT
					ENDIF
				ENDIF
			ENDIF
			
		ELSE
			IF IS_CIRCUIT_HACKING_MINIGAME_RUNNING(hackingMinigameData) AND NOT IS_BIT_SET(iLocalBoolCheck14, LBOOL14_ALLOW_LESTER_SNAKE_MINIGAME)
				CLEANUP_AND_QUIT_CIRCUIT_HACKING_MINIGAME(hackingMinigameData, IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD))
				
				IF bLocalPlayerPedOk
					SET_PED_CONFIG_FLAG(LocalPlayerPed, PCF_PreventAutoShuffleToDriversSeat, FALSE)
				ENDIF
				PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - Player not in vehicle but mg running, cleaning up")
			ENDIF
		ENDIF
		
	ELSE
		IF DOES_ENTITY_EXIST(e_FakePlayerPhone)
			DELETE_OBJECT(e_FakePlayerPhone)
			PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - Local Player: ",  GET_PLAYER_NAME(NETWORK_GET_PLAYER_INDEX_FROM_PED(LocalPlayerPed)), " - deleted phone object 3")
			SET_STREAMED_TEXTURE_DICT_AS_NO_LONGER_NEEDED("MPCircuitHack2")
			e_FakePhoneState = FPPS_INIT
		ENDIF
					
		IF IS_BIT_SET(iLocalBoolCheck7, LBOOL7_HACKING_MINIGAME_COMPLETE)
			CLEAR_BIT(iLocalBoolCheck7, LBOOL7_HACKING_MINIGAME_COMPLETE)
			PRINTLN("[RCC MISSION] MAINTAIN_PHONE_HACK_MINIGAME - CLEAR_BIT(iLocalBoolCheck7, LBOOL7_HACKING_MINIGAME_COMPLETE)")
		ENDIF
	ENDIF
ENDPROC

PROC CLEAN_UP_PLAYER_FROM_MINIGAME()
	CLEAR_PED_TASKS(LocalPlayerPed)
	NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
	START_MINIGAME_DAMAGE_PROTECTION()
	
	IF eWeaponBeforeMinigame != WEAPONTYPE_UNARMED
	AND HAS_PED_GOT_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
		SET_CURRENT_PED_WEAPON(LocalPlayerPed, eWeaponBeforeMinigame)
	ENDIF
ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Trackify Rally Arrows -------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions that are related to the rally arrow functionality.  ----------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
PROC DISPLAY_ARROWS_HELP()
	//b*2189142
	//CLEAR_HELP()
	
	IF IS_BIT_SET(iLocalBoolCheck,LBOOL_DPAD_HELP_DISP)
		IF NOT HAS_NET_TIMER_EXPIRED(stRallyHelpTimer, ciRALLY_HELP_TIMER)
			IF IS_CELLPHONE_TRACKIFY_IN_USE()
				IF NOT IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("TRACKIFY_OPE")
					PRINT_HELP("TRACKIFY_OPE", ciRALLY_HELP_TIMER)
				ENDIF
			ELSE
				
				IF NOT IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("TRACKIFY_PHO")
					PRINT_HELP("TRACKIFY_PHO", ciRALLY_HELP_TIMER)
					PRINTLN("[RCC MISSION] DISPLAY_ARROWS_HELP - PRINTING TRACKIFY_PHO HELP!")
				ENDIF
			ENDIF
		ENDIF
		
		IF NOT HAS_NET_TIMER_STARTED(stRallyHelpTimer)
			START_NET_TIMER(stRallyHelpTimer)
		ENDIF
	ENDIF
ENDPROC

FUNC BOOL SHOULD_I_GIVE_DIRECTIONS()
	PRINTLN("[MMacK] [Arrows] SHOULD_I_GIVE_DIRECTIONS")
	//disabled the vehicle check as per 2139836
	//IF MC_playerBD[iPartToUse].iVehNear != -1 //are we in the vehicle we need? if not, bail
	IF IS_PED_IN_ANY_VEHICLE(LocalPlayerPed)
		PRINTLN("[MMacK] [Arrows] MC_playerBD[iPartToUse].iVehNear > -1")
		VEHICLE_INDEX tempVeh = GET_VEHICLE_PED_IS_IN(LocalPlayerPed, FALSE)
		
		IF GET_PED_IN_VEHICLE_SEAT(tempVeh, VS_FRONT_RIGHT) = LocalPlayerPed //are we the front right? if not, bail. 
			PRINTLN("[MMacK] [Arrows] VS_FRONT_RIGHT")
			IF IS_NET_PLAYER_OK(LocalPlayer, TRUE)
				IF IS_CELLPHONE_TRACKIFY_IN_USE()
					IF IS_ANY_OTHER_PLAYER_USING_VEHICLE(tempVeh)
						PRINTLN("[MMacK] [Arrows] YES!")
						RETURN TRUE
					ENDIF
				ELSE
					PRINTLN("[MMacK] [Arrows] TRACKIFY ISNT OPEN!")
				ENDIF
			ENDIF
		ELSE
			IF IS_BIT_SET(MC_serverBD.iServerBitSet, SBBOOL_FIRST_UPDATE_DONE)
				IF NOT IS_HELP_MESSAGE_BEING_DISPLAYED()
					IF NOT IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetEight, ciHIDE_DRIVING_ARROW_HELP)
						PRINTLN("ciHIDE_DRIVING_ARROW_HELP is not set?? - here 1")
						DISPLAY_ARROWS_HELP()
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	PRINTLN("[MMacK] [Arrows] NO!")
	RETURN FALSE
ENDFUNC

PROC SET_ARROW_BITS(INT iArrowBit, BOOL bBroadcast, BOOL bButtonHeld = FALSE)
	RESET_NET_TIMER(stRallyArrowTimer)
	
	CLEAR_BIT(iArrowBitset, ciRALLY_ARROW_RIGHT)
	CLEAR_BIT(iArrowBitset, ciRALLY_ARROW_LEFT)
	CLEAR_BIT(iArrowBitset, ciRALLY_ARROW_UP)
	CLEAR_BIT(iArrowBitset, ciRALLY_ARROW_DOWN)
	
	SET_BIT(iArrowBitset, iArrowBit)

//	DO_ARROW_SOUNDS(iArrowBit)

	IF bBroadcast
		BROADCAST_RALLY_ARROW_DIRECTION(iArrowBit, bButtonHeld)
	ENDIF
ENDPROC

PROC SEND_DRIVER_ARROW_DIRECTIONS()	
	PRINTLN("[MMacK] [Arrows] SEND_DRIVER_ARROW_DIRECTIONS")
	IF NOT IS_PAUSE_MENU_ACTIVE()
		IF SHOULD_I_GIVE_DIRECTIONS() 
		
			//Turn of using radio for co-driver
			DISABLE_CONTROL_ACTION(PLAYER_CONTROL, INPUT_VEH_RADIO_WHEEL)
			
			IF IS_BIT_SET(MC_serverBD.iServerBitSet, SBBOOL_FIRST_UPDATE_DONE)
				IF NOT IS_HELP_MESSAGE_BEING_DISPLAYED()
					IF NOT IS_BIT_SET(g_FMMC_STRUCT.iOptionsMenuBitSetEight, ciHIDE_DRIVING_ARROW_HELP)
						PRINTLN("ciHIDE_DRIVING_ARROW_HELP is not set?? - here 1")
						DISPLAY_ARROWS_HELP()
					ENDIF
				ENDIF
			ENDIF
		
			// Pressed
			IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_PAD_LEFT)
			OR IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_PAD_LEFT)
				SET_ARROW_BITS(ciRALLY_ARROW_LEFT, TRUE)
				DO_ARROW_SOUNDS(ciRALLY_ARROW_LEFT)
			ELIF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_PAD_RIGHT)
			OR IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_PAD_RIGHT)
				SET_ARROW_BITS(ciRALLY_ARROW_RIGHT, TRUE)
				DO_ARROW_SOUNDS(ciRALLY_ARROW_RIGHT)
			ELIF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_PAD_DOWN)
			OR IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_PAD_DOWN)
				SET_ARROW_BITS(ciRALLY_ARROW_DOWN, TRUE)
				DO_ARROW_SOUNDS(ciRALLY_ARROW_DOWN)
			ELIF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_PAD_UP)
			OR IS_DISABLED_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_PAD_UP)
				SET_ARROW_BITS(ciRALLY_ARROW_UP, TRUE)
				DO_ARROW_SOUNDS(ciRALLY_ARROW_UP)
			ENDIF
			
		ENDIF
	ENDIF
ENDPROC

PROC DRAW_ARROW_FOR_DURATION(INT iDirection)
	IF NOT HAS_NET_TIMER_STARTED(stRallyArrowTimer)
		PRINTLN("[CS_ARR] START_NET_TIMER ")
		START_NET_TIMER(stRallyArrowTimer)
	ELSE
		IF HAS_NET_TIMER_EXPIRED(stRallyArrowTimer, ciRALLY_ARROW_TIMEOUT)
			RESET_NET_TIMER(stRallyArrowTimer)
			CLEAR_BIT(iArrowBitset, iDirection)
			PRINTLN("[CS_ARR] CLEAR_BIT ")
		ELSE
			PRINTLN("[CS_ARR] DRAW_NEW_RALLY_ARROW ")
			DRAW_NEW_RALLY_ARROW(siRallyArrow, iDirection)
		ENDIF
	ENDIF
ENDPROC

PROC MAINTAIN_ARROW_DRAWING()
	REQUEST_ARROW_MOVIE(siRallyArrow)
	IF IS_BIT_SET(iArrowBitset, ciRALLY_ARROW_LEFT)
		DRAW_ARROW_FOR_DURATION(ciRALLY_ARROW_LEFT)
	ENDIF
	IF IS_BIT_SET(iArrowBitset, ciRALLY_ARROW_RIGHT)
		DRAW_ARROW_FOR_DURATION(ciRALLY_ARROW_RIGHT)
	ENDIF
	IF IS_BIT_SET(iArrowBitset, ciRALLY_ARROW_UP)
		DRAW_ARROW_FOR_DURATION(ciRALLY_ARROW_UP)
	ENDIF
	IF IS_BIT_SET(iArrowBitset, ciRALLY_ARROW_DOWN)
		DRAW_ARROW_FOR_DURATION(ciRALLY_ARROW_DOWN)
	ENDIF
ENDPROC

PROC MAINTAIN_DRIVING_ARROWS()
	IF MC_playerBD[iPartToUse].iteam != -1
		IF MC_serverBD_4.iCurrentHighestPriority[MC_playerBD[iPartToUse].iteam] < FMMC_MAX_RULES
		AND MC_serverBD_4.iCurrentHighestPriority[MC_playerBD[iPartToUse].iteam] > -1
			IF IS_BIT_SET(g_FMMC_STRUCT.sFMMCEndConditions[MC_playerBD[iPartToUse].iteam].iRuleBitsetTwo[MC_serverBD_4.iCurrentHighestPriority[MC_playerBD[iPartToUse].iteam]], ciBS_RULE2_RALLY_MODE_ARROWS)
				PRINTLN("[MMacK] [Arrows] MAINTAIN_DRIVING_ARROWS")
				SEND_DRIVER_ARROW_DIRECTIONS()
				MAINTAIN_ARROW_DRAWING()
			ELIF IS_BIT_SET(g_FMMC_STRUCT.sFMMCEndConditions[MC_playerBD[iPartToUse].iteam].iRuleBitsetThree[MC_serverBD_4.iCurrentHighestPriority[MC_playerBD[iPartToUse].iteam]], ciBS_RULE3_RALLY_MODE_ARROWS_DRIVER)
				IF NOT IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("TRACKIFY_DRI")
				AND NOT bHelpTextArrows
					CLEAR_HELP()
					PRINT_HELP("TRACKIFY_DRI", DEFAULT_HELP_TEXT_TIME)
					bHelpTextArrows = TRUE
				ENDIF
				
				MAINTAIN_ARROW_DRAWING()
			ELSE
				IF IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("TRACKIFY_OPE")
				OR IS_THIS_HELP_MESSAGE_BEING_DISPLAYED("TRACKIFY_PHO")
					IF NOT IS_BIT_SET(g_FMMC_STRUCT.sFMMCEndConditions[MC_playerBD[iPartToUse].iteam].iRuleBitset[MC_serverBD_4.iCurrentHighestPriority[MC_playerBD[iPartToUse].iteam]], ciBS_RULE_ENABLETRACKIFY)
						//CLEAR_HELP()
						PRINTLN("[RCC MISSION] MAINTAIN_DRIVING_ARROWS - HELP BEING CLEARED!")
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDPROC

PROC MANAGE_TRACKIFY_LOGIC(BOOL bEnableTrackify = TRUE)

	VEHICLE_INDEX tempVeh
	OBJECT_INDEX  tempObj
	INT iThisVehLoop
	INT iThisObjLoop
	INT iTargetLoop
	INT iTrackifyTargetsArrayLoop
	
	//Prevent Trackify use while the player is skydiving and set play unarmed
	IF iTrackifyProgress > 0
		IF GET_PED_PARACHUTE_STATE(LocalPlayerPed) = PPS_SKYDIVING 
		OR GET_PED_PARACHUTE_STATE(LocalPlayerPed) = PPS_DEPLOYING
		OR GET_PED_PARACHUTE_STATE(LocalPlayerPed) = PPS_PARACHUTING
			IF !bTrackifyDisabled
				ENABLE_MULTIPLAYER_TRACKIFY_APP(FALSE)
				bTrackifyDisabled = TRUE
			ENDIF
		ELSE
			IF bTrackifyDisabled
				HANG_UP_AND_PUT_AWAY_PHONE(TRUE)
				ENABLE_MULTIPLAYER_TRACKIFY_APP(TRUE)
				SET_NUMBER_OF_MULTIPLE_TRACKIFY_TARGETS(MAX_TRACKIFY_TARGETS)
				bTrackifyDisabled = FALSE
			ENDIF
		ENDIF
	ENDIF
		
	BOOL bContainerBeingInvestigated = FALSE
	IF iThisContainerNumBeingInvestigated > -1
		IF IS_BIT_SET(iBSContainerBeingInvestigated, iThisContainerNumBeingInvestigated)		
			bContainerBeingInvestigated = TRUE
		ENDIF
	ENDIF	
	
	IF IS_CELLPHONE_TRACKIFY_IN_USE()
	OR bContainerBeingInvestigated
		WEAPON_TYPE wtCurrent = WEAPONTYPE_UNARMED
		
		GET_CURRENT_PED_WEAPON(LocalPlayerPed, wtCurrent)
		
		IF wtCurrent != WEAPONTYPE_INVALID	//No weapon cached...
		AND wtCurrent != WEAPONTYPE_UNARMED
		AND wtTrackifyCache != wtCurrent
			wtTrackifyCache = wtCurrent
			
			PRINTLN("[MANAGE_TRACKIFY_LOGIC] Cached weapon ", GET_WEAPON_NAME(wtTrackifyCache))
		ENDIF
		
		SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED)
		
		IF GET_PED_PARACHUTE_STATE(LocalPlayerPed) = PPS_SKYDIVING 
		OR GET_PED_PARACHUTE_STATE(LocalPlayerPed) = PPS_DEPLOYING
		OR GET_PED_PARACHUTE_STATE(LocalPlayerPed) = PPS_PARACHUTING	
		OR GET_PED_PARACHUTE_STATE(LocalPlayerPed) = PPS_LANDING
			ENABLE_MULTIPLAYER_TRACKIFY_APP(FALSE)
			HANG_UP_AND_PUT_AWAY_PHONE(TRUE)
			iTrackifyProgress = 99
		ENDIF
	ELSE
		IF wtTrackifyCache != WEAPONTYPE_INVALID
		AND wtTrackifyCache != WEAPONTYPE_UNARMED
			SET_CURRENT_PED_WEAPON(LocalPlayerPed, wtTrackifyCache)
			
			PRINTLN("[MANAGE_TRACKIFY_LOGIC] Restored weapon ", GET_WEAPON_NAME(wtTrackifyCache))
			
			wtTrackifyCache = WEAPONTYPE_UNARMED
		ENDIF
	ENDIF
	
	//Reset Trackify if the rule has now disabled it.
	IF bEnableTrackify = FALSE
		IF iTrackifyProgress > 0
			iTrackifyProgress = 0
		ENDIF
	ENDIF
	
	SWITCH iTrackifyProgress

		CASE 0
			//Initialise etc.
			IF bEnableTrackify
				PRINTLN("[AW_MISSION] - [RCC MISSION] - Trackify turned on ")
				ENABLE_MULTIPLAYER_TRACKIFY_APP(TRUE)
				
				
				FOR iThisObjLoop = 0 TO FMMC_MAX_NUM_OBJECTS - 1
					IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iThisObjLoop].iObjectBitSet , cibsOBJ_EnableTrackify)
						IF NETWORK_DOES_NETWORK_ID_EXIST(GET_OBJECT_NET_ID(iThisObjLoop))
							iNumberOfTrackifyTargets++
							PRINTLN("[MJL] OBJ iNumberOfTrackifyTargets = ", iNumberOfTrackifyTargets)
						ENDIF
					ENDIF
				ENDFOR
				FOR iThisVehLoop = 0 TO FMMC_MAX_VEHICLES - 1	
					IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[iThisVehLoop].iVehBitsetTwo , ciFMMC_VEHICLE2_TRACKIFY_TARGET)
						IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_1.sFMMC_SBD.niVehicle[iThisVehLoop])
							iNumberOfTrackifyTargets++
							PRINTLN("[MJL] VEH iNumberOfTrackifyTargets = ", iNumberOfTrackifyTargets)
						ENDIF
					ENDIF
				ENDFOR
				
				PRINTLN("[ML] NumberOfTrackifyTargets = ", iNumberOfTrackifyTargets)
				
				SET_NUMBER_OF_MULTIPLE_TRACKIFY_TARGETS(iNumberOfTrackifyTargets)
				
				iAcquiredTargets = 0
				FOR iTrackifyTargetsArrayLoop = 0 TO iNumberOfTrackifyTargets-1
					iTrackifyTargets[iTrackifyTargetsArrayLoop] = -1
				ENDFOR
				
				bTrackObjects = FALSE
				bTrackifyDisabled = FALSE

				iTrackifyProgress ++
			ELSE
				IF IS_BIT_SET(BitSet_CellphoneTU, g_BSTU_ENABLE_MP_TRACKIFY)
					ENABLE_MULTIPLAYER_TRACKIFY_APP(FALSE)
					HANG_UP_AND_PUT_AWAY_PHONE(TRUE)
					PRINTLN("[AW_MISSION] - [RCC MISSION] - Trackify turned off ")
				ENDIF
				
				iTrackifyProgress = 99
			ENDIF
		BREAK
		
		CASE 1

//          For multiple targets
			IF iAcquiredTargets < MAX_TRACKIFY_TARGETS
				FOR iThisVehLoop = 0 TO FMMC_MAX_VEHICLES - 1
					//PRINTLN("[AW_MISSION] - [RCC MISSION] - iAcquiredTargets :",iAcquiredTargets)
					//PRINTLN("[AW_MISSION] - [RCC MISSION] - iThisVehLoop: ", iThisVehLoop)
					IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[iThisVehLoop].iVehBitsetTwo, ciFMMC_VEHICLE2_TRACKIFY_TARGET)
						PRINTLN("[AW_MISSION] - [RCC MISSION] - Adding Vehicle : ",iThisVehLoop," is a trackify target.")
						INT iTeam
						iTeam = MC_playerBD[iLocalPart].iteam
						IF MC_ServerBD_4.iCurrentHighestPriority[iTeam] < FMMC_MAX_RULES
							IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_1.sFMMC_SBD.niVehicle[iThisVehLoop])
								tempVeh = NET_TO_VEH(MC_serverBD_1.sFMMC_SBD.niVehicle[iThisVehLoop])
								IF IS_VEHICLE_DRIVEABLE(tempVeh)
									IF iTrackifyTargets[iAcquiredTargets] = -1 AND iAcquiredTargets < iNumberOfTrackifyTargets
										PRINTLN("[AW_MISSION] - [RCC MISSION] - iTrackifyTargets[ ",iAcquiredTargets, "] has been asigned with vehicle: ", iThisVehLoop ) 
										iTrackifyTargets[iAcquiredTargets] = iThisVehLoop
										iAcquiredTargets ++
									ELSE
										BREAKLOOP
									ENDIF
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				ENDFOR
				
				FOR iThisObjLoop = 0 TO FMMC_MAX_NUM_OBJECTS - 1
					//PRINTLN("[AW_MISSION] - [RCC MISSION] - iAcquiredTargets :",iAcquiredTargets)
					//PRINTLN("[AW_MISSION] - [RCC MISSION] - iThisObjLoop: ", iThisObjLoop)
					IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iThisObjLoop].iObjectBitSet , cibsOBJ_EnableTrackify)
						PRINTLN("[AW_MISSION] - [RCC MISSION] - Adding Object : ",iThisObjLoop," is a trackify target.")
						IF NETWORK_DOES_NETWORK_ID_EXIST(GET_OBJECT_NET_ID(iThisObjLoop))
							tempObj = NET_TO_OBJ(GET_OBJECT_NET_ID(iThisObjLoop))
							IF NOT IS_ENTITY_DEAD(tempObj)
								IF iAcquiredTargets < MAX_TRACKIFY_TARGETS
									IF iTrackifyTargets[iAcquiredTargets] = -1 AND iAcquiredTargets < iNumberOfTrackifyTargets
										PRINTLN("[AW_MISSION] - [RCC MISSION] - iTrackifyTargets[ ",iAcquiredTargets, "] has been asigned with obj: ", iThisObjLoop ) 
										iTrackifyTargets[iAcquiredTargets] = iThisObjLoop
										iAcquiredTargets ++
										//this flag is set
										bTrackObjects = TRUE
									ELSE
										BREAKLOOP
									ENDIF
								ENDIF
							ENDIF
						ENDIF
					ENDIF
				ENDFOR
			ENDIF
	
			IF iAcquiredTargets > 0
				//For vehicle trackify stuff used in Heists
				IF NOT bTrackObjects
					IF iTrackifyTargets[0] >= 0
						IF MC_serverBD_4.iVehPriority[iTrackifyTargets[0]][mc_playerBD[iPartToUse].iteam]  != MC_ServerBD_4.iCurrentHighestPriority[mc_playerBD[iPartToUse].iteam]
							PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",0 ) 
							REMOVE_TRACKIFY_MULTIPLE_TARGET(0)
							iTrackifyTargets[0] = -2
						ENDIF
					ENDIF
					
					IF iTrackifyTargets[1] >= 0
						IF MC_serverBD_4.iVehPriority[iTrackifyTargets[1]][mc_playerBD[iPartToUse].iteam]  != MC_ServerBD_4.iCurrentHighestPriority[mc_playerBD[iPartToUse].iteam]
							PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",1 ) 
							REMOVE_TRACKIFY_MULTIPLE_TARGET(1)
							iTrackifyTargets[1] = -2
						ENDIF
					ENDIF

					IF iTrackifyTargets[2] >= 0
						IF MC_serverBD_4.iVehPriority[iTrackifyTargets[2]][mc_playerBD[iPartToUse].iteam]  != MC_ServerBD_4.iCurrentHighestPriority[mc_playerBD[iPartToUse].iteam]
							PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",2 ) 
							REMOVE_TRACKIFY_MULTIPLE_TARGET(2)
							iTrackifyTargets[2] = -2
						ENDIF
					ENDIF
					
					IF iTrackifyTargets[3] >= 0
						IF MC_serverBD_4.iVehPriority[iTrackifyTargets[3]][mc_playerBD[iPartToUse].iteam]  != MC_ServerBD_4.iCurrentHighestPriority[mc_playerBD[iPartToUse].iteam]
							PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",3 )
							REMOVE_TRACKIFY_MULTIPLE_TARGET(3)
							iTrackifyTargets[3] = -2
						ENDIF
					ENDIF
				ELSE
					IF iTrackifyTargets[0] >= 0
						IF MC_serverBD_4.iObjPriority[iTrackifyTargets[0]][mc_playerBD[iPartToUse].iteam]  != MC_ServerBD_4.iCurrentHighestPriority[mc_playerBD[iPartToUse].iteam]
							PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",0 ) 
							REMOVE_TRACKIFY_MULTIPLE_TARGET(0)
							iTrackifyTargets[0] = -2
						ENDIF
					ENDIF
					
					IF iTrackifyTargets[1] >= 0
						IF MC_serverBD_4.iObjPriority[iTrackifyTargets[1]][mc_playerBD[iPartToUse].iteam]  != MC_ServerBD_4.iCurrentHighestPriority[mc_playerBD[iPartToUse].iteam]
							PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",1 ) 
							REMOVE_TRACKIFY_MULTIPLE_TARGET(1)
							iTrackifyTargets[1] = -2
						ENDIF
					ENDIF

					IF iTrackifyTargets[2] >= 0
						IF MC_serverBD_4.iObjPriority[iTrackifyTargets[2]][mc_playerBD[iPartToUse].iteam]  != MC_ServerBD_4.iCurrentHighestPriority[mc_playerBD[iPartToUse].iteam]
							PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",2 ) 
							REMOVE_TRACKIFY_MULTIPLE_TARGET(2)
							iTrackifyTargets[2] = -2
						ENDIF
					ENDIF
					
					IF iTrackifyTargets[3] >= 0
						IF MC_serverBD_4.iObjPriority[iTrackifyTargets[3]][mc_playerBD[iPartToUse].iteam]  != MC_ServerBD_4.iCurrentHighestPriority[mc_playerBD[iPartToUse].iteam]
							PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",3 )
							REMOVE_TRACKIFY_MULTIPLE_TARGET(3)
							iTrackifyTargets[3] = -2
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		
			IF IS_CELLPHONE_TRACKIFY_IN_USE()
				DISABLE_CINEMATIC_VEHICLE_IDLE_MODE_THIS_UPDATE()
				INVALIDATE_CINEMATIC_VEHICLE_IDLE_MODE()
				
				IF bTrackObjects
					vTrackifyPlayerCoords = GET_ENTITY_COORDS(LocalPlayerPed)
					FOR iTargetLoop = 0 TO MAX_TRACKIFY_TARGETS - 1
						IF iTrackifyTargets[iTargetLoop] >= 0
							IF (vTrackifyPlayerCoords.z - vTrackifyVector[iTargetLoop].z)  <= - 2
								SET_TRACKIFY_MULTIPLE_TARGET_ARROW_TYPE(iTargetLoop, ARROW_UP)
								PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] -iTargetLoop = ", iTargetLoop, " HEIGHT vTrackifyPlayerCoords.z =  ",vTrackifyPlayerCoords.z, "vTrackifyVector[iTargetLoop].z = ", vTrackifyVector[iTargetLoop].z, "USING ARROW_UP")
							ELIF (vTrackifyPlayerCoords.z - vTrackifyVector[iTargetLoop].z) >= 2
								SET_TRACKIFY_MULTIPLE_TARGET_ARROW_TYPE(iTargetLoop, ARROW_DOWN)
								PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] -iTargetLoop = ", iTargetLoop, " HEIGHT vTrackifyPlayerCoords.z =  ",vTrackifyPlayerCoords.z, "vTrackifyVector[iTargetLoop].z = ", vTrackifyVector[iTargetLoop].z, "USING ARROW_DOWN")
							ELSE
								SET_TRACKIFY_MULTIPLE_TARGET_ARROW_TYPE(iTargetLoop, ARROW_OFF)
								PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] -iTargetLoop = ", iTargetLoop, " HEIGHT vTrackifyPlayerCoords.z =  ",vTrackifyPlayerCoords.z, "vTrackifyVector[iTargetLoop].z = ", vTrackifyVector[iTargetLoop].z, "USING ARROW_OFF")
							ENDIF
						ENDIF
					ENDFOR
				ENDIF

				
				IF CHECK_IF_TIME_PASSED_IN_HAS_EXPIRED(iTrackifyUpdateTimer,100)
					FOR iTargetLoop = 0 TO MAX_TRACKIFY_TARGETS - 1
						IF iTrackifyTargets[iTargetLoop] >= 0
						AND NOT IS_BIT_SET(iTrackifyTargetProcessed, iTargetLoop)
							IF bTrackObjects
								IF NETWORK_DOES_NETWORK_ID_EXIST(GET_OBJECT_NET_ID(iTrackifyTargets[iTargetLoop]))
									IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iTrackifyTargets[iTargetLoop]].iObjectBitSet, cibsOBJ_EnableTrackify)
										objTrackifyTarget[iTargetLoop] = NET_TO_OBJ(GET_OBJECT_NET_ID(iTrackifyTargets[iTargetLoop]))
										vTrackifyVector[iTargetLoop] = GET_ENTITY_COORDS(objTrackifyTarget[iTargetLoop])
										IF iTrackifyTargets[iTargetLoop] >= 0
											SET_TRACKIFY_MULTIPLE_TARGET_VECTOR (iTargetLoop, vTrackifyVector[iTargetLoop])
										ENDIF
										PRINTLN("[AW_MISSION] - [RCC MISSION] - Object : ",iTrackifyTargets[iTargetLoop], " is the trackify target. At this VECTOR: ", vTrackifyVector[iTargetLoop] )
										iTrackifyUpdateTimer = GET_GAME_TIMER()
									ENDIF
								ENDIF
							ELSE
								//Vehicles
								IF NETWORK_DOES_NETWORK_ID_EXIST(MC_serverBD_1.sFMMC_SBD.niVehicle[iTrackifyTargets[iTargetLoop]])
									IF IS_BIT_SET(g_FMMC_STRUCT_ENTITIES.sPlacedVehicle[iTrackifyTargets[iTargetLoop]].iVehBitsetTwo, ciFMMC_VEHICLE2_TRACKIFY_TARGET)
										IF MC_serverBD_4.iVehPriority[iTrackifyTargets[iTargetLoop] ][mc_playerBD[iPartToUse].iteam]  = MC_ServerBD_4.iCurrentHighestPriority[mc_playerBD[iPartToUse].iteam]
											vehTrackifyTarget[iTargetLoop] = NET_TO_VEH(MC_serverBD_1.sFMMC_SBD.niVehicle[iTrackifyTargets[iTargetLoop]])
											IF IS_VEHICLE_DRIVEABLE(vehTrackifyTarget[iTargetLoop])
												vTrackifyVector[iTargetLoop] = GET_ENTITY_COORDS(vehTrackifyTarget[iTargetLoop])
												IF iTrackifyTargets[iTargetLoop] >= 0
													SET_TRACKIFY_MULTIPLE_TARGET_VECTOR (iTargetLoop, vTrackifyVector[iTargetLoop])
												ENDIF
												PRINTLN("[AW_MISSION] - [RCC MISSION] - Vehicle : ",iTrackifyTargets[iTargetLoop], " is the trackify target. At this VECTOR: ", vTrackifyVector[iTargetLoop] )
												
												iTrackifyUpdateTimer = GET_GAME_TIMER()
											ELSE
												PRINTLN("[AW_MISSION] - [RCC MISSION] - Vehicle is not drivable " )  
											ENDIF
										ENDIF
									ENDIF
								ENDIF
							ENDIF
						ENDIF
					ENDFOR
				ENDIF
			ENDIF
			
			//Debug Stuff
			#IF IS_DEBUG_BUILD
			IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD0)
				PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",0 ) 
				REMOVE_TRACKIFY_MULTIPLE_TARGET(0)
				iTrackifyTargets[0] = -2
			ENDIF
			
			IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD1)
				PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",1 ) 
				REMOVE_TRACKIFY_MULTIPLE_TARGET(1)
				iTrackifyTargets[1] = -2
			ENDIF
			
			IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD2)
				PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",2 ) 
				REMOVE_TRACKIFY_MULTIPLE_TARGET(2)
				iTrackifyTargets[2] = -2
			ENDIF
			
			IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD3)
				PRINTLN("[AW_MISSION] - [RCC MISSION] [TRACKIFY] - REMOVE_TRACKIFY_MULTIPLE_TARGET ",3 ) 
				REMOVE_TRACKIFY_MULTIPLE_TARGET(3)
				iTrackifyTargets[3] = -2
			ENDIF
			#ENDIF
		
		BREAK
		
		CASE 99
			IF IS_CELLPHONE_TRACKIFY_IN_USE()
				IF GET_PED_PARACHUTE_STATE(LocalPlayerPed) != PPS_SKYDIVING 
				AND GET_PED_PARACHUTE_STATE(LocalPlayerPed) != PPS_DEPLOYING
				AND GET_PED_PARACHUTE_STATE(LocalPlayerPed) != PPS_PARACHUTING	
				AND GET_PED_PARACHUTE_STATE(LocalPlayerPed) != PPS_LANDING
				AND NOT IS_PED_FALLING(LocalPlayerPed)
					iTrackifyProgress = 0
				ELSE
					IF IS_PHONE_ONSCREEN()
						HANG_UP_AND_PUT_AWAY_PHONE(TRUE)
					ENDIF
				ENDIF
			ELSE
				iTrackifyProgress = 0
			ENDIF
		BREAK
		
	ENDSWITCH	
ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Generic Minigame Functions ----------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions that are generic and related to Hacking, but are not helper functions.  -----------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC PROCESS_LEGACY_HACKING_CLEANUPS(FMMC_OBJECT_STATE& sObjState)

	IF NOT sObjState.bObjAlive
		IF MC_playerBD[iLocalPart].iObjHacking = sObjState.iIndex
		AND IS_BIT_SET(MC_playerBD[iLocalPart].iHackFailBitset,MC_playerBD[iLocalPart].iObjHacking)
		AND MC_serverBD.iObjHackPart[MC_playerBD[iLocalPart].iObjHacking] = -1
			RESET_ALL_HACKING_MINIGAMES()
			PRINTLN("[RCC MISSION]  RESET_ALL_HACKING_MINIGAMES 1")
		ENDIF
	ENDIF
	
	IF MC_playerBD[iLocalPart].iObjHacking != sObjState.iIndex
		EXIT
	ENDIF
	
	IF MC_serverBD_4.iObjPriority[sObjState.iIndex][GET_LOCAL_PLAYER_TEAM(TRUE)] >= FMMC_MAX_RULES
		EXIT
	ENDIF
	
	IF MC_serverBD_4.iObjPriority[sObjState.iIndex][GET_LOCAL_PLAYER_TEAM(TRUE)] > MC_serverBD_4.iCurrentHighestPriority[GET_LOCAL_PLAYER_TEAM(TRUE)]
	AND MC_serverBD_4.iObjRule[sObjState.iIndex][GET_LOCAL_PLAYER_TEAM(TRUE)] = FMMC_OBJECTIVE_LOGIC_MINIGAME
		IF IS_BIT_SET(iLocalBoolCheck14, LBOOL14_ALLOW_LESTER_SNAKE_MINIGAME)
			PRINTLN("Cleaning up Lester Hack")
			CLEANUP_AND_QUIT_CIRCUIT_HACKING_MINIGAME(hackingMinigameData, IS_BIT_SET(MC_serverBD_1.iServerHackMGBitset, SBBOOL_HACK_DO_HARD))
			MC_playerBD[iLocalPart].iObjHacked = -1
			CLEAR_OBJECT_HACKING()
			CLEAR_BIT(iLocalBoolCheck14, LBOOL14_ALLOW_LESTER_SNAKE_MINIGAME)
			
		ELIF IS_BIT_SET(iLocalBoolCheck26, LBOOL26_STARTED_HOTWIRE_HACK)
			PRINTLN("[Hotwire] Cleaning up")
			CLEAN_UP_HOTWIRE_MINIGAME(sHotwire[sObjState.iObjHackingStructIndex])
			CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_HOTWIRE_HACK)
			CLEAR_OBJECT_HACKING()
			MC_playerBD[iLocalPart].iObjHacked = -1
			
		ELIF IS_BIT_SET(iLocalBoolCheck32, LBOOL32_STARTED_ORDER_UNLOCK)
			PRINTLN("[OrderUnlock] Cleaning up")
			CLEAN_UP_ORDER_UNLOCK(sOrderUnlockGameplay, sOrderUnlock[sObjState.iObjHackingStructIndex], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
			CLEAR_BIT(iLocalBoolCheck32, LBOOL32_STARTED_ORDER_UNLOCK)
			CLEAR_OBJECT_HACKING()
			MC_playerBD[iLocalPart].iObjHacked = -1
			
		ELIF IS_BIT_SET(iLocalBoolCheck32, LBOOL32_STARTED_FINGERPRINT_CLONE)
			PRINTLN("[FingerprintClone] Cleaning up")
			CLEAN_UP_FINGERPRINT_CLONE(sFingerprintCloneGameplay, sFingerprintClone[sObjState.iObjHackingStructIndex], DEFAULT, HASH("heist"), g_HeistTelemetryData.iHeistPosixTime)
			CLEAR_BIT(iLocalBoolCheck32, LBOOL32_STARTED_FINGERPRINT_CLONE)
			CLEAR_OBJECT_HACKING()
			MC_playerBD[iLocalPart].iObjHacked = -1
			
		ELIF IS_BIT_SET(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
			PRINTLN("[BeamHack] Cleaning up")
			CLEAN_UP_BEAM_HACK_MINIGAME(sBeamhack[sObjState.iObjHackingStructIndex])
			CLEAR_OBJECT_HACKING()
			MC_playerBD[iLocalPart].iObjHacked = -1
			
			IF bhaBeamHackAnimState = BHA_STATE_LOOPING
			OR bhaBeamHackAnimState = BHA_STATE_ENTER
				bhaBeamHackAnimState = BHA_STATE_EXIT
			ENDIF
							
			CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
		ENDIF
	ENDIF
ENDPROC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Underwater Tunnel Grid Welding ----------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions related to the underwater tunnel weld minigame, adapted from the minigame from FBI5A.sc in single player.  ------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC NEW_UNDERWATER_TUNNEL_WELD_TEST()
	CONST_FLOAT MAX_FORCE 			60.0
	CONST_FLOAT MAX_VEL				40.0
	CONST_FLOAT MAX_OFFSET			50.0
	CONST_FLOAT MAX_VEL_MULTIPLIER	3.0
	
	IF iUnderwaterTunnelWeld_ForceChangeTimer = 0
		fUnderwaterTunnelWeld_CurrentAccel = GET_RANDOM_FLOAT_IN_RANGE(-MAX_FORCE, MAX_FORCE) / 2.0
		iUnderwaterTunnelWeld_ForceChangeTimer = GET_GAME_TIMER()
	ELSE
		IF GET_GAME_TIMER() - iUnderwaterTunnelWeld_ForceChangeTimer > 2000
			iUnderwaterTunnelWeld_ForceChangeTimer = 0
		ENDIF
	ENDIF
	
	INT i_left_stick_x, i_left_stick_y, i_right_stick_x, i_right_stick_y

	GET_CONTROL_VALUE_OF_ANALOGUE_STICKS(i_left_stick_x, i_left_stick_y, i_right_stick_x, i_right_stick_y)
	
	FLOAT f_accel = (TO_FLOAT(i_left_stick_x) / 128.0) * MAX_FORCE
	FLOAT fUnderwaterTunnelWeld_OverallAccel = fUnderwaterTunnelWeld_CurrentAccel + f_accel
	
	fUnderwaterTunnelWeld_CurrentVel = fUnderwaterTunnelWeld_CurrentVel +@ fUnderwaterTunnelWeld_OverallAccel
	IF fUnderwaterTunnelWeld_CurrentVel > MAX_VEL
		fUnderwaterTunnelWeld_CurrentVel = MAX_VEL
	ELIF fUnderwaterTunnelWeld_CurrentVel < -MAX_VEL
		fUnderwaterTunnelWeld_CurrentVel = -MAX_VEL
	ENDIF
	
	fUnderwaterTunnelWeld_CurrentOffset = fUnderwaterTunnelWeld_CurrentOffset +@ (fUnderwaterTunnelWeld_CurrentVel * (1.0 + (MAX_VEL_MULTIPLIER - (ABSF(fUnderwaterTunnelWeld_CurrentOffset / MAX_OFFSET) * MAX_VEL_MULTIPLIER))))
	IF fUnderwaterTunnelWeld_CurrentOffset > MAX_OFFSET
		fUnderwaterTunnelWeld_CurrentOffset = MAX_OFFSET
		fUnderwaterTunnelWeld_CurrentVel = 0.0
	ELIF fUnderwaterTunnelWeld_CurrentOffset < -MAX_OFFSET
		fUnderwaterTunnelWeld_CurrentOffset = -MAX_OFFSET
		fUnderwaterTunnelWeld_CurrentVel = 0.0
	ENDIF
	
	SET_WIDESCREEN_FORMAT(WIDESCREEN_FORMAT_CENTRE)
	DRAW_RECT(0.5, 0.25, 0.002, 0.02, 255, 255, 255, 255)
	DRAW_RECT(0.5 + ((fUnderwaterTunnelWeld_CurrentOffset / MAX_OFFSET) * 0.1), 0.25, 0.004, 0.01, 255, 255, 255, 255)
	DRAW_RECT(0.6, 0.25, 0.002, 0.02, 255, 255, 255, 255)
	DRAW_RECT(0.4, 0.25, 0.002, 0.02, 255, 255, 255, 255)
ENDPROC

FUNC VECTOR GET_UNDERWATER_TUNNEL_WELD_OFFSET_WORLD_POS(UNDERWATERTUNNELWELD_DATA &s_weld_data, FLOAT fOffsetX, FLOAT fOffsetY, FLOAT fOffsetZ)
	RETURN GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(s_weld_data.oiGrillObject, <<fOffsetX, fOffsetY, fOffsetZ>>)
ENDFUNC

PROC DRAW_UNDERWATER_TUNNEL_WELD_GRID_LIGHT(UNDERWATERTUNNELWELD_DATA &s_weld_data, UNDERWATERTUNNELWELD_GRID_POINT &grid_point, BOOL b_is_row = FALSE)

	//Work out the position of the light in real terms
	VECTOR vCutPointWorldCoords
	FLOAT fLightOffsetY_Column = 0.07
	FLOAT fLightOffsetY_Row = 0.00
	
	IF b_is_row //Vertical bars are slightly further in
		vCutPointWorldCoords = GET_UNDERWATER_TUNNEL_WELD_OFFSET_WORLD_POS(s_weld_data, grid_point.fOffset_X, fLightOffsetY_Row, grid_point.fOffset_Z)
	ELSE
		vCutPointWorldCoords = GET_UNDERWATER_TUNNEL_WELD_OFFSET_WORLD_POS(s_weld_data, grid_point.fOffset_X, fLightOffsetY_Column, grid_point.fOffset_Z)
	ENDIF
	
	IF NOT grid_point.bFullyWelded
		DRAW_LIGHT_WITH_RANGE(vCutPointWorldCoords, 0, 255, 0, 0.125, 100.0)
	ENDIF

ENDPROC

PROC INITIALISE_GRID_UNDERWATER_TUNNEL_WELD_DATA(UNDERWATERTUNNELWELD_DATA &s_weld_data, OBJECT_INDEX oiGrillObject, VECTOR vGrillPos, FLOAT fWallHeading, FLOAT fWallTilt)
	
	//all grid ptfx are offset using these values
	CONST_FLOAT HEIGHT_BETWEEN_BARS 	0.257 
	CONST_FLOAT WIDTH_BETWEEN_BARS 		0.257 
	CONST_FLOAT BOTTOM_LEFT_CORNER_X	-0.77
	CONST_FLOAT BOTTOM_LEFT_CORNER_Y	-0.9
	
	// Uncomment if you want to tweak the positions of the weld points
	//FLOAT HEIGHT_BETWEEN_BARS 	= vRagRotationVector.y
	//FLOAT WIDTH_BETWEEN_BARS 		= vRagRotationVector.x
	//FLOAT BOTTOM_LEFT_CORNER_X	= vRagPlacementVector.x
	//FLOAT BOTTOM_LEFT_CORNER_Y	= vRagPlacementVector.y

	FLOAT ROWS_START_OFFSET_X			= BOTTOM_LEFT_CORNER_X
	FLOAT ROWS_START_OFFSET_Y			= BOTTOM_LEFT_CORNER_Y + (HEIGHT_BETWEEN_BARS / 2)
	FLOAT COLUMNS_START_OFFSET_X		= BOTTOM_LEFT_CORNER_X + (WIDTH_BETWEEN_BARS / 2)
	FLOAT COLUMNS_START_OFFSET_Y		= BOTTOM_LEFT_CORNER_Y
	
	s_weld_data.oiGrillObject = oiGrillObject
	
	//Store the wall rotation
	s_weld_data.v_wall_rot.x = fWallTilt
	s_weld_data.v_wall_rot.z = fWallHeading
	
	//Pre-calculate sine and cos values for the wall rotation, as we'll be using these a lot.
	s_weld_data.f_sine_root_heading = SIN(fWallHeading)
	s_weld_data.f_cos_root_heading = COS(fWallHeading)
	s_weld_data.f_sine_root_tilt = SIN(fWallTilt)
	
	s_weld_data.v_root_pos = vGrillPos
	
	//Set up all of the offsets for the grid, starting from the bottom left
	INT i = 0, j = 0
	
	REPEAT NUM_COLUMNS i
		REPEAT NUM_NODES_PER_COLUMN j
			sUnderwaterTunnelWeldColumns[i][j].fOffset_X = COLUMNS_START_OFFSET_X + (WIDTH_BETWEEN_BARS * i)
			sUnderwaterTunnelWeldColumns[i][j].fOffset_Z = COLUMNS_START_OFFSET_Y + (HEIGHT_BETWEEN_BARS * j)
			sUnderwaterTunnelWeldColumns[i][j].bFullyWelded = FALSE
		ENDREPEAT
	ENDREPEAT
	
	REPEAT NUM_ROWS i
		REPEAT NUM_NODES_PER_ROW j
			sUnderwaterTunnelWeldRows[i][j].fOffset_X = ROWS_START_OFFSET_X + (WIDTH_BETWEEN_BARS * j)
			sUnderwaterTunnelWeldRows[i][j].fOffset_Z = ROWS_START_OFFSET_Y + (HEIGHT_BETWEEN_BARS * i)
			sUnderwaterTunnelWeldRows[i][j].bFullyWelded = FALSE
		ENDREPEAT
	ENDREPEAT

	//Define the maximum bounds
	s_weld_data.f_min_offset_x = ROWS_START_OFFSET_X
	s_weld_data.f_max_offset_x = ROWS_START_OFFSET_X + (WIDTH_BETWEEN_BARS * (NUM_NODES_PER_ROW - 1))
	s_weld_data.f_min_offset_y = COLUMNS_START_OFFSET_Y
	s_weld_data.f_max_offset_y = COLUMNS_START_OFFSET_Y + (HEIGHT_BETWEEN_BARS * (NUM_NODES_PER_COLUMN - 1))
	
	s_weld_data.s_current_offset.x = -0.59604
	s_weld_data.s_current_offset.y = 0.718505

	//Define the square that will represent the desired route through the grid in order to complete the welding game
	//Currently set to be the maximum square possible
	iUnderwaterTunnelWeld_DesiredWeldRouteTop = 0
	iUnderwaterTunnelWeld_DesiredWeldRouteBottom = NUM_NODES_PER_COLUMN - 1
	iUnderwaterTunnelWeld_DesiredWeldRouteLeft = 0
	iUnderwaterTunnelWeld_DesiredWeldRouteRight = NUM_NODES_PER_ROW - 1
ENDPROC

PROC PROCESS_UNDERWATER_TUNNEL_WELD_CAMERA_POS_AND_ROT()
	
	#IF IS_DEBUG_BUILD
	IF bUnderwaterTunnelWeldDebug
		DRAW_DEBUG_SPHERE(vUnderwaterTunnelWeld_CamOffset_TopLeft, 0.1, 255, 0, 0, 255)
		DRAW_DEBUG_SPHERE(vUnderwaterTunnelWeld_CamOffset_TopRight, 0.1, 255, 0, 0, 255)
		DRAW_DEBUG_SPHERE(vUnderwaterTunnelWeld_CamOffset_BottomLeft, 0.1, 255, 0, 0, 255)
		DRAW_DEBUG_SPHERE(vUnderwaterTunnelWeld_CamOffset_BottomRight, 0.1, 255, 0, 0, 255)
	ENDIF
	#ENDIF
	
	VECTOR vTempCamPos_Top
	VECTOR vTempCamRot_Top
	VECTOR vTempCamPos_Bottom
	VECTOR vTempCamRot_Bottom
	
	// Get the position as if the player is somewhere along the very top edge of the grill
	vTempCamPos_Top = LERP_VECTOR( vUnderwaterTunnelWeld_CamOffset_TopRight, vUnderwaterTunnelWeld_CamOffset_TopLeft,fUnderwaterTunnelWeld_MoveNetworkScaledX) 
	vTempCamRot_Top = LERP_VECTOR( vUnderwaterTunnelWeld_CamRot_TopRight,vUnderwaterTunnelWeld_CamRot_TopLeft, fUnderwaterTunnelWeld_MoveNetworkScaledX)
	
	// Get the position as if the player is somewhere along the very bottom edge of the grill
	vTempCamPos_Bottom = LERP_VECTOR( vUnderwaterTunnelWeld_CamOffset_BottomRight,vUnderwaterTunnelWeld_CamOffset_BottomLeft, fUnderwaterTunnelWeld_MoveNetworkScaledX)
	vTempCamRot_Bottom = LERP_VECTOR(vUnderwaterTunnelWeld_CamRot_BottomRight,vUnderwaterTunnelWeld_CamRot_BottomLeft,  fUnderwaterTunnelWeld_MoveNetworkScaledX)

	// Lerp between the top edge and the bottom edge based on fUnderwaterTunnelWeld_MoveNetworkScaledY to end up somewhere inbetween
	VECTOR vFinalCamPos = LERP_VECTOR(vTempCamPos_Bottom, vTempCamPos_Top, fUnderwaterTunnelWeld_MoveNetworkScaledY)
	VECTOR vFinalCamRot = LERP_VECTOR(vTempCamRot_Bottom, vTempCamRot_Top, fUnderwaterTunnelWeld_MoveNetworkScaledY)
	vFinalCamRot.z += GET_ENTITY_HEADING(LocalPlayerPed)
	
	SET_CAM_COORD(ciUnderwaterTunnelWeld_MainCam, vFinalCamPos)
	SET_CAM_ROT(ciUnderwaterTunnelWeld_MainCam, vFinalCamRot)
	SET_CAM_FOV(ciUnderwaterTunnelWeld_MainCam, 18.7067)
	
ENDPROC

PROC UNDERWATERTUNNELWELD_CAMERA_SYSTEM(OBJECT_INDEX oiMinigameObj)

	IF NOT DOES_CAM_EXIST(ciUnderwaterTunnelWeld_MainCam)
		IF bUnderwaterTunnelWeld_ActivateUnderwaterTunnelWeldCam
		
			//Clean up any cam activity from cutscene
			IF DOES_CAM_EXIST(ciUnderwaterTunnelWeld_CutsceneCam)
				DESTROY_CAM(ciUnderwaterTunnelWeld_CutsceneCam)
			ENDIF
			
			//UnderwaterTunnelWeld camera starts at top left
			ciUnderwaterTunnelWeld_MainCam = CREATE_CAM_WITH_PARAMS("default_scripted_camera", vUnderwaterTunnelWeld_CamOffset_TopLeft, vUnderwaterTunnelWeld_CamRot_TopRight, 18.7067)
			
			// Initialise the top left, top right, bottom left and bottom right positions
			vUnderwaterTunnelWeld_CamOffset_TopLeft = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(oiMinigameObj, vUnderwaterTunnelWeld_CamOffset_TopLeft)
			vUnderwaterTunnelWeld_CamOffset_TopRight = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(oiMinigameObj, vUnderwaterTunnelWeld_CamOffset_TopRight)
			vUnderwaterTunnelWeld_CamOffset_BottomLeft = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(oiMinigameObj, vUnderwaterTunnelWeld_CamOffset_BottomLeft)
			vUnderwaterTunnelWeld_CamOffset_BottomRight = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(oiMinigameObj, vUnderwaterTunnelWeld_CamOffset_BottomRight)
			
			PROCESS_UNDERWATER_TUNNEL_WELD_CAMERA_POS_AND_ROT()
			SET_CAM_ACTIVE(ciUnderwaterTunnelWeld_MainCam, TRUE)
			RENDER_SCRIPT_CAMS(TRUE, TRUE)
		ENDIF 
	ELSE 

		PROCESS_UNDERWATER_TUNNEL_WELD_CAMERA_POS_AND_ROT()
				
		IF NOT IS_CAM_SHAKING(ciUnderwaterTunnelWeld_MainCam)
			SHAKE_CAM(ciUnderwaterTunnelWeld_MainCam, "HAND_SHAKE", 1.0)
		ENDIF
			
	ENDIF 

ENDPROC

PROC MAINTAIN__UNDERWATER_TUNNEL_WELD_CONTEXT(INT iObj)			
	IF erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__RUNNING		
		SHOW_MINIGAME_CONTROLS_HELPTEXT("UT_WELD_HELP", "UT_WELD_HELP_MK", iObj, TRUE)
	ENDIF
ENDPROC

PROC UNDERWATER_TUNNEL_WELD_RESET_CAMERA()
	RENDER_SCRIPT_CAMS(FALSE, TRUE)	
	//Clean up any cam activity 
	IF DOES_CAM_EXIST(ciUnderwaterTunnelWeld_MainCam)
		DESTROY_CAM(ciUnderwaterTunnelWeld_MainCam)
	ENDIF			
	
	IF DOES_CAM_EXIST(ciUnderwaterTunnelWeld_CutsceneCam)
		DESTROY_CAM(ciUnderwaterTunnelWeld_CutsceneCam)
	ENDIF
	
	iUnderwaterTunnelWeld_PlayerMoveProg = 0	
	bUnderwaterTunnelWeld_ActivateUnderwaterTunnelWeldCam = FALSE		
	fUnderwaterTunnelWeld_MoveNetworkScaledY = 0
	fUnderwaterTunnelWeld_MoveNetworkScaledX = 0
	vUnderwaterTunnelWeld_CamOffset_TopLeft  	= <<-1.1095, 4.5, 1.0>>
	vUnderwaterTunnelWeld_CamRot_TopLeft 		= <<-6.091456, -6.360575, 8.0>>
	vUnderwaterTunnelWeld_CamOffset_TopRight 	= <<1.1095, 4.5, 0.75>> 
	vUnderwaterTunnelWeld_CamRot_TopRight		= <<-1.2780, -6.6450, -8.0>>
	vUnderwaterTunnelWeld_CamOffset_BottomLeft 	= <<-1.1095, 4.5, 0.0>>
	vUnderwaterTunnelWeld_CamRot_BottomLeft 	= <<-6.0978, -6.3602, 8.0>>
	vUnderwaterTunnelWeld_CamOffset_BottomRight = <<1.1095, 4.5, -0.25>>
	vUnderwaterTunnelWeld_CamRot_BottomRight 	= <<-1.2780, -6.6450, -8.0>>	
ENDPROC

PROC UNDERWATER_TUNNEL_WELD_CLEANUP(OBJECT_INDEX oiMinigameObj)
	CLEAR_HELP()
	CLEAR_PRINTS()
	KILL_FACE_TO_FACE_CONVERSATION_DO_NOT_FINISH_LAST_LINE()
	
	IF IS_AUDIO_SCENE_ACTIVE("FBI_5_CUT_THROUGH_GRATE")
		STOP_AUDIO_SCENE("FBI_5_CUT_THROUGH_GRATE")
	ENDIF	
	
	IF DOES_ENTITY_EXIST(sUnderwaterTunnelWeldData.obj_cursor)
		DELETE_OBJECT(sUnderwaterTunnelWeldData.obj_cursor)
		RESERVE_NETWORK_MISSION_OBJECTS(GET_NUM_RESERVED_MISSION_OBJECTS()-1)
	ENDIF
	
	IF DOES_ENTITY_EXIST(objUnderwaterTunnelWeld_WeldTool)
		DELETE_OBJECT(objUnderwaterTunnelWeld_WeldTool)
		RESERVE_NETWORK_MISSION_OBJECTS(GET_NUM_RESERVED_MISSION_OBJECTS()-1)
	ENDIF
	
	CLEAR_PED_TASKS(LocalPlayerPed)		
	DISPLAY_RADAR(TRUE)
	DISPLAY_HUD(TRUE)
	SET_WIDESCREEN_BORDERS(FALSE, 0)
	
	//Reset needed s_weld_data info
	sUnderwaterTunnelWeldData.s_current_offset.x = 0
	sUnderwaterTunnelWeldData.s_current_offset.y = 0
	sUnderwaterTunnelWeldData.bUpdatePrompts = TRUE
	
	SET_PED_CURRENT_WEAPON_VISIBLE(LocalPlayerPed, TRUE)
	REPLAY_STOP_EVENT()	
		
	NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)	
	START_MINIGAME_DAMAGE_PROTECTION()
	
	UNDERWATER_TUNNEL_WELD_RESET_CAMERA()
	
	SET_NETWORK_ID_CAN_MIGRATE(NETWORK_GET_NETWORK_ID_FROM_ENTITY(oiMinigameObj), TRUE)
	
	UNDERWATER_TUNNEL_CLEAN_UP_ALL_BREAK_PTFX()
	
	CLEAR_OBJECT_HACKING()	
	
	MC_playerBD[iLocalPart].iSynchSceneID = -1
	
	erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__WAITING_TO_START	
ENDPROC

PROC UNDERWATER_TUNNEL_SET_ALL_PTFX_EVOLUTIONS()
	INT iPTFX
	FOR iPTFX = 0 TO ciUnderwaterTunnelWeld_NumPTFX-1
		IF DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_Break[iPTFX])
			SET_PARTICLE_FX_LOOPED_EVOLUTION(ptUnderwaterTunnelWeldPTFX_Break[iPTFX], "open", 1.0)
			PRINTLN("UNDERWATER_TUNNEL_SET_ALL_PTFX_EVOLUTIONS - Setting evolution for ptfx ", iPTFX)
		ENDIF
	ENDFOR
ENDPROC

PROC UNDERWATER_TUNNEL_WELD_STAGE_START_SUDDEN_EXIT_SYNC(OBJECT_INDEX oiMinigameObj)
	MC_playerBD[iLocalPart].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(oiMinigameObj), GET_ENTITY_ROTATION(oiMinigameObj))
	NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE_WITH_IK(LocalPlayerPed, MC_playerBD[iLocalPart].iSynchSceneID, GET_UNDERWATER_TUNNEL_WELD_ANIM_DICT(), "exit", REALLY_SLOW_BLEND_IN, REALLY_SLOW_BLEND_OUT, SYNCED_SCENE_USE_PHYSICS, RBF_NONE, REALLY_SLOW_BLEND_IN)
	FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)
	
	NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(oiMinigameObj, MC_playerBD[iLocalPart].iSynchSceneID, GET_UNDERWATER_TUNNEL_WELD_ANIM_DICT(), "exit_grill", INSTANT_BLEND_IN, INSTANT_BLEND_OUT, SYNCED_SCENE_USE_PHYSICS)
	FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(oiMinigameObj)
	
	NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iLocalPart].iSynchSceneID)		
ENDPROC

PROC UNDERWATER_TUNNEL_WELD_STAGE_START_FINAL_SYNC(OBJECT_INDEX oiMinigameObj)
	START_AUDIO_SCENE("FBI_5_ENTER_TUNNEL_SYNC_SCENE")	
	INFORM_MISSION_STATS_SYSTEM_OF_TIME_WINDOW_CLOSED()
			
	MC_playerBD[iLocalPart].iSynchSceneID = NETWORK_CREATE_SYNCHRONISED_SCENE(GET_ENTITY_COORDS(oiMinigameObj), GET_ENTITY_ROTATION(oiMinigameObj))
	NETWORK_ADD_PED_TO_SYNCHRONISED_SCENE_WITH_IK(LocalPlayerPed, MC_playerBD[iLocalPart].iSynchSceneID, GET_UNDERWATER_TUNNEL_WELD_ANIM_DICT(), "outro", INSTANT_BLEND_IN, REALLY_SLOW_BLEND_OUT, SYNCED_SCENE_USE_PHYSICS, RBF_NONE, INSTANT_BLEND_IN)
	FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)

	NETWORK_ADD_ENTITY_TO_SYNCHRONISED_SCENE(oiMinigameObj, MC_playerBD[iLocalPart].iSynchSceneID, GET_UNDERWATER_TUNNEL_WELD_ANIM_DICT(), "outro_grill", INSTANT_BLEND_IN, INSTANT_BLEND_OUT)
	FORCE_ENTITY_AI_AND_ANIMATION_UPDATE(oiMinigameObj)
	
	NETWORK_START_SYNCHRONISED_SCENE(MC_playerBD[iLocalPart].iSynchSceneID)	
	
	UNDERWATER_TUNNEL_SET_ALL_PTFX_EVOLUTIONS()
ENDPROC

FUNC BOOL MAINTAIN__UNDERWATER_TUNNEL_WELD_ABORT(UNDERWATERTUNNELWELD_DATA &s_weld_data)	

	IF HAS_PLAYER_PRESSED_BACK_OUT_BUTTON()	
		IF NOT s_weld_data.bAbort		
			s_weld_data.bAbort = TRUE
		ENDIF
	ENDIF
	
	IF s_weld_data.bAbort
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

//PURPOSE: new version of the Underwater Tunnel Welding minigame. Player arm moves the blow torch as you move the stick
FUNC BOOL MANAGE_GRID_UNDERWATER_TUNNEL_WELD_V2(UNDERWATERTUNNELWELD_DATA &s_weld_data, OBJECT_INDEX oiMinigameObj)
	
	FLOAT f_UNDERWATER_TUNNEL_WELD_speed = 1.0
	FLOAT f_mouse_UNDERWATER_TUNNEL_WELD_speed = 0.1
	BOOL b_touching_bar = FALSE
	BOOL b_touching_row = FALSE
	INT i = 0
	INT j = 0
	
	INT i_hit_node_x = -1
	INT i_hit_node_y = -1
	
	FLOAT fBarWidth = 0.05
	FLOAT fWeldDistance = 0.2
	
	ALLOW_ALTERNATIVE_SCRIPT_CONTROLS_LAYOUT(FRONTEND_CONTROL)
	   
	IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_RT)		
		PLAY_SOUND_FROM_ENTITY(-1, "Blowtorch_On", objUnderwaterTunnelWeld_WeldTool, "DLC_H4_Underwater_Blowtorch_Sounds")		
	ENDIF
	
	IF IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_RT)
		IF HAS_SOUND_FINISHED(iUnderwaterTunnelWeldSound_BlowtorchLoop)
			PLAY_SOUND_FROM_ENTITY(iUnderwaterTunnelWeldSound_BlowtorchLoop, "Blowtorch_Loop", objUnderwaterTunnelWeld_WeldTool, "DLC_H4_Underwater_Blowtorch_Sounds")
		ENDIF
		
		VECTOR vUnderwaterTunnelWeldGunOffsetFromGrill = GET_OFFSET_FROM_ENTITY_GIVEN_WORLD_COORDS(oiMinigameObj, GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(objUnderwaterTunnelWeld_WeldTool, <<-0.344, 0.0, 0.093>>))
		
		#IF IS_DEBUG_BUILD
		IF bUnderwaterTunnelWeldDebug
			DRAW_DEBUG_SPHERE(GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(objUnderwaterTunnelWeld_WeldTool, <<-0.344, 0.0, 0.093>>), fWeldDistance, 255, 0, 0, 100)
			
			TEXT_LABEL_63 tlDebugText
			tlDebugText = "vUnderwaterTunnelWeldGunOffsetFromGrill: <<"
			tlDebugText += FLOAT_TO_STRING(vUnderwaterTunnelWeldGunOffsetFromGrill.x)
			tlDebugText += ", "
			tlDebugText += FLOAT_TO_STRING(vUnderwaterTunnelWeldGunOffsetFromGrill.y)
			tlDebugText += ", "
			tlDebugText += FLOAT_TO_STRING(vUnderwaterTunnelWeldGunOffsetFromGrill.z)
			tlDebugText += ">>"
			DRAW_DEBUG_TEXT_2D(tlDebugText, <<0.25, 0.25, 0.5>>)
		ENDIF
		#ENDIF
		
		//Work out if any points on the grid are currently being hit		
		REPEAT NUM_COLUMNS i 
			IF ABSF(vUnderwaterTunnelWeldGunOffsetFromGrill.x - sUnderwaterTunnelWeldColumns[i][0].fOffset_X) < fBarWidth
				b_touching_bar = TRUE

				REPEAT NUM_NODES_PER_COLUMN j
					IF NOT sUnderwaterTunnelWeldColumns[i][j].bFullyWelded
					
						#IF IS_DEBUG_BUILD
						IF bUnderwaterTunnelWeldDebug
							TEXT_LABEL_63 tlColumnDebug
							tlColumnDebug = "C"
							tlColumnDebug += j
							DRAW_DEBUG_TEXT(tlColumnDebug, GET_UNDERWATER_TUNNEL_WELD_OFFSET_WORLD_POS(s_weld_data, sUnderwaterTunnelWeldColumns[i][j].fOffset_X, 0.0, sUnderwaterTunnelWeldColumns[i][j].fOffset_Z))
							DRAW_DEBUG_CROSS(GET_UNDERWATER_TUNNEL_WELD_OFFSET_WORLD_POS(s_weld_data, sUnderwaterTunnelWeldColumns[i][j].fOffset_X, 0.0, sUnderwaterTunnelWeldColumns[i][j].fOffset_Z), 0.1, 0, 255, 0)
							DRAW_DEBUG_SPHERE(GET_UNDERWATER_TUNNEL_WELD_OFFSET_WORLD_POS(s_weld_data, sUnderwaterTunnelWeldColumns[i][j].fOffset_X, 0.0, sUnderwaterTunnelWeldColumns[i][j].fOffset_Z), fWeldDistance, 0, 255, 0, 150)
						ENDIF
						#ENDIF
						
						IF ABSF(vUnderwaterTunnelWeldGunOffsetFromGrill.z - (sUnderwaterTunnelWeldColumns[i][j].fOffset_Z + 0.1)) < fWeldDistance
							sUnderwaterTunnelWeldColumns[i][j].fWeldTime += GET_FRAME_TIME()
							
							IF sUnderwaterTunnelWeldColumns[i][j].fWeldTime >= cfUNDERWATERTUNNELWELD_BAR_CUT_TIME 
								sUnderwaterTunnelWeldColumns[i][j].bFullyWelded = TRUE
								i_hit_node_x = i
								i_hit_node_y = j
								
								if j = iUnderwaterTunnelWeld_DesiredWeldRouteTop
								or j = iUnderwaterTunnelWeld_DesiredWeldRouteBottom
									bUnderwaterTunnelWeld_BarHasBeenCut = TRUE
								ENDIF 
							ENDIF
						ENDIF
					ENDIF
				ENDREPEAT
			ENDIF
		ENDREPEAT

		REPEAT NUM_ROWS i 
			IF ABSF(vUnderwaterTunnelWeldGunOffsetFromGrill.z - (sUnderwaterTunnelWeldRows[i][0].fOffset_Z)) < fBarWidth
				b_touching_bar = TRUE
				b_touching_row = TRUE

				REPEAT NUM_NODES_PER_ROW j
				
					#IF IS_DEBUG_BUILD
					IF bUnderwaterTunnelWeldDebug
						TEXT_LABEL_63 tlRowDebug
						tlRowDebug = "R"
						tlRowDebug += j
						DRAW_DEBUG_TEXT(tlRowDebug, GET_UNDERWATER_TUNNEL_WELD_OFFSET_WORLD_POS(s_weld_data, sUnderwaterTunnelWeldRows[i][j].fOffset_X, 0.0, sUnderwaterTunnelWeldRows[i][j].fOffset_Z))
						DRAW_DEBUG_CROSS(GET_UNDERWATER_TUNNEL_WELD_OFFSET_WORLD_POS(s_weld_data, sUnderwaterTunnelWeldRows[i][j].fOffset_X, 0.0, sUnderwaterTunnelWeldRows[i][j].fOffset_Z), 0.1, 255, 0, 0)
						DRAW_DEBUG_SPHERE(GET_UNDERWATER_TUNNEL_WELD_OFFSET_WORLD_POS(s_weld_data, sUnderwaterTunnelWeldRows[i][j].fOffset_X, 0.0, sUnderwaterTunnelWeldRows[i][j].fOffset_Z), fWeldDistance, 255, 0, 0, 150)
					ENDIF
					#ENDIF
						
					IF NOT sUnderwaterTunnelWeldRows[i][j].bFullyWelded
						IF ABSF(vUnderwaterTunnelWeldGunOffsetFromGrill.x - sUnderwaterTunnelWeldRows[i][j].fOffset_X) < fWeldDistance
							sUnderwaterTunnelWeldRows[i][j].fWeldTime += GET_FRAME_TIME()
							
							IF sUnderwaterTunnelWeldRows[i][j].fWeldTime >= cfUNDERWATERTUNNELWELD_BAR_CUT_TIME 
								sUnderwaterTunnelWeldRows[i][j].bFullyWelded = TRUE
								i_hit_node_x = i
								i_hit_node_y = j
								
								IF j = iUnderwaterTunnelWeld_DesiredWeldRouteLeft
								OR j = iUnderwaterTunnelWeld_DesiredWeldRouteRight
									bUnderwaterTunnelWeld_BarHasBeenCut = TRUE
								ENDIF 
							ENDIF 
						ENDIF
					ENDIF
				ENDREPEAT
			ENDIF
		ENDREPEAT
	ELIF IS_CONTROL_JUST_RELEASED(FRONTEND_CONTROL, INPUT_SCRIPT_RT)		
		IF NOT HAS_SOUND_FINISHED(iUnderwaterTunnelWeldSound_BlowtorchLoop) 
			STOP_SOUND(iUnderwaterTunnelWeldSound_BlowtorchLoop)
		ENDIF			
		
		PLAY_SOUND_FROM_ENTITY(-1, "Blowtorch_Off", objUnderwaterTunnelWeld_WeldTool, "DLC_H4_Underwater_Blowtorch_Sounds")		
	ELSE
		IF NOT HAS_SOUND_FINISHED(iUnderwaterTunnelWeldSound_BlowtorchLoop) 
			STOP_SOUND(iUnderwaterTunnelWeldSound_BlowtorchLoop)
		ENDIF	
	ENDIF
	
	//Handle the cursor
	INT i_left_stick_x, i_left_stick_y, i_right_stick_x, i_right_stick_y
	GET_CONTROL_VALUE_OF_ANALOGUE_STICKS_UNBOUND(i_left_stick_x, i_left_stick_y, i_right_stick_x, i_right_stick_y)
	FLOAT f_vel_x 
	FLOAT f_vel_y 
	
	IF NOT IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL) 
		IF ABSI(i_right_stick_x) > 28 OR ABSI(i_right_stick_y) > 28
			f_vel_x = (i_right_stick_x / 128.0) * f_UNDERWATER_TUNNEL_WELD_speed * GET_FRAME_TIME()
			f_vel_y = (-i_right_stick_y / 128.0) * f_UNDERWATER_TUNNEL_WELD_speed * GET_FRAME_TIME()
		
		ELIF ABSI(i_left_stick_x) > 28 OR ABSI(i_left_stick_y) > 28
			f_vel_x = (i_left_stick_x / 128.0) * f_UNDERWATER_TUNNEL_WELD_speed * GET_FRAME_TIME()
			f_vel_y = (-i_left_stick_y / 128.0) * f_UNDERWATER_TUNNEL_WELD_speed * GET_FRAME_TIME()
			
		ENDIF 
	ELSE 
		// Adding back in support for both mouse and keyboard movement.
		// Keyboard
		if absi(i_left_stick_x) > 28 or absi(i_left_stick_y) > 28
			f_vel_x = (i_left_stick_x / 128.0) * f_UNDERWATER_TUNNEL_WELD_speed * get_frame_time()
			f_vel_y = (-i_left_stick_y / 128.0) * f_UNDERWATER_TUNNEL_WELD_speed * get_frame_time()
		ELSE
		// Mouse
			FLOAT fMouseX, fMouseY
			fMouseX = GET_CONTROL_NORMAL(FRONTEND_CONTROL, INPUT_SCALED_LOOK_LR)
			fMouseY = GET_CONTROL_NORMAL(FRONTEND_CONTROL, INPUT_SCALED_LOOK_UD)
			f_vel_x = fMouseX * f_mouse_UNDERWATER_TUNNEL_WELD_speed
			f_vel_y = (-fMouseY) * f_mouse_UNDERWATER_TUNNEL_WELD_speed
			
			// Clamping this because if the mouse moves too fast it looks unrealistic.
			f_vel_x = CLAMP( f_vel_x, -0.02, 0.02)
			f_vel_y = CLAMP( f_vel_y, -0.02, 0.02)
		ENDIF
	ENDIF 
	
	s_weld_data.s_current_offset.x = CLAMP(s_weld_data.s_current_offset.x + f_vel_x, s_weld_data.f_min_offset_x, s_weld_data.f_max_offset_x)
	s_weld_data.s_current_offset.y = CLAMP(s_weld_data.s_current_offset.y + f_vel_y, s_weld_data.f_min_offset_y, s_weld_data.f_max_offset_y)
	VECTOR vWeldCursorWorldPos = GET_UNDERWATER_TUNNEL_WELD_OFFSET_WORLD_POS(s_weld_data, s_weld_data.s_current_offset.x, 0.0, s_weld_data.s_current_offset.y)

	//--Deal with player Move network
	SWITCH iUnderwaterTunnelWeld_PlayerMoveProg
		CASE 0
			IF IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
				IF IS_TASK_MOVE_NETWORK_READY_FOR_TRANSITION(LocalPlayerPed) 
					IF REQUEST_TASK_MOVE_NETWORK_STATE_TRANSITION(LocalPlayerPed, "Cutting")	
						iUnderwaterTunnelWeld_PlayerMoveProg++
					ENDIF
				ENDIF
			ENDIF 
		BREAK 
		
		CASE 1

			//-- Need to map s_weld_data.s_current_offset.x and s_weld_data.s_current_offset.y to values between (0, 1)
			//-- -0.757 << x << 0.763
			//-- -0.97 << y << 0.815
			FLOAT fXaxisRange
			FLOAT fYaxisRange
			FLOAT fTempX
			FLOAT fTempY
	
			IF IS_TASK_MOVE_NETWORK_READY_FOR_TRANSITION(LocalPlayerPed) 
			
				bUnderwaterTunnelWeld_ActivateUnderwaterTunnelWeldCam = true 

				fXaxisRange = 0.777 + 0.783
				fTempX = s_weld_data.s_current_offset.x + 0.777
				fUnderwaterTunnelWeld_MoveNetworkScaledX = CLAMP((fTempX / fXaxisRange), -1.0, 1.0)					
				SET_TASK_MOVE_NETWORK_SIGNAL_FLOAT(LocalPlayerPed, "x_axis", fUnderwaterTunnelWeld_MoveNetworkScaledX)
				
				//s_weld_data.s_current_offset.x ranges between -0.98 and 0.825
				//1.0 is the top of the y axis 
				fYaxisRange = 0.98 + 0.825 
				fTempY = s_weld_data.s_current_offset.y  + 0.98
				fUnderwaterTunnelWeld_MoveNetworkScaledY = CLAMP((fTempY / fYaxisRange), -1.0, 1.0)			
				SET_TASK_MOVE_NETWORK_SIGNAL_FLOAT(LocalPlayerPed, "y_axis", fUnderwaterTunnelWeld_MoveNetworkScaledY)
				
			ENDIF
		BREAK
	ENDSWITCH
		
	IF DOES_ENTITY_EXIST(s_weld_data.obj_cursor)
		SET_ENTITY_COORDS_NO_OFFSET(s_weld_data.obj_cursor, vWeldCursorWorldPos)
		SET_ENTITY_ROTATION(s_weld_data.obj_cursor, GET_ENTITY_ROTATION(oiMinigameObj))		
	ENDIF
	
	IF IS_CONTROL_PRESSED(FRONTEND_CONTROL, INPUT_SCRIPT_RT)
		
		IF DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_IdleBlueFlame)
			STOP_PARTICLE_FX_LOOPED(ptUnderwaterTunnelWeldPTFX_IdleBlueFlame)
		ENDIF 
		
		IF b_touching_bar
			IF DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_Bubble)
				STOP_PARTICLE_FX_LOOPED(ptUnderwaterTunnelWeldPTFX_Bubble)
			ENDIF 

			IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_Weld)
				USE_PARTICLE_FX_ASSET("scr_ih_fin")
				ptUnderwaterTunnelWeldPTFX_Weld = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_ih_fin_grille_cutting", objUnderwaterTunnelWeld_WeldTool, (<<-0.344, 0.0, 0.093>>), (<<0.0, 0.0, sUnderwaterTunnelWeldData.v_wall_rot.z>>), 1.0, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE)
			ELSE
				
				//Only update the rotation if the tool is moving, otherwise keep it at the last rotation
				IF f_vel_y != 0.0
				OR f_vel_x != 0.0
					sUnderwaterTunnelWeldData.f_current_ptfx_rot = 90.00 + ATAN2(-f_vel_y, f_vel_x)
				ENDIF
				
				IF HAS_SOUND_FINISHED(iUnderwaterTunnelWeldSound_BlowtorchCutLoop)
					PLAY_SOUND_FROM_COORD(iUnderwaterTunnelWeldSound_BlowtorchCutLoop, "Blowtorch_Cut_Loop", vWeldCursorWorldPos, "DLC_H4_Underwater_Blowtorch_Sounds")
				ENDIF
			
				SET_PARTICLE_FX_LOOPED_OFFSETS(ptUnderwaterTunnelWeldPTFX_Weld, <<-0.344, 0.0, 0.093>>, <<0.0, sUnderwaterTunnelWeldData.f_current_ptfx_rot, sUnderwaterTunnelWeldData.v_wall_rot.z>>)
			ENDIF
			
		ELSE 
			//bubble particle effect when not UnderwaterTunnelWeld metal bars
			if DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_Weld)
				STOP_PARTICLE_FX_LOOPED(ptUnderwaterTunnelWeldPTFX_Weld)
			ENDIF 
			
			IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_Bubble)
				USE_PARTICLE_FX_ASSET("scr_ih_fin")
				ptUnderwaterTunnelWeldPTFX_Bubble = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_ih_fin_cutter_nozzle", objUnderwaterTunnelWeld_WeldTool, (<<-0.344, 0.0, 0.093>>), (<<0.0, 0.0, sUnderwaterTunnelWeldData.v_wall_rot.z>>), 1.0, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE)
			ELSE		
				SET_PARTICLE_FX_LOOPED_OFFSETS(ptUnderwaterTunnelWeldPTFX_Bubble, <<-0.344, 0.0, 0.093>>, <<0.0, 0.0, sUnderwaterTunnelWeldData.v_wall_rot.z>>)
			ENDIF 

		ENDIF 
		
	ELSE
		IF DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_Weld)
			STOP_PARTICLE_FX_LOOPED(ptUnderwaterTunnelWeldPTFX_Weld)
		ENDIF
		
		IF DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_Bubble)
			STOP_PARTICLE_FX_LOOPED(ptUnderwaterTunnelWeldPTFX_Bubble)
		ENDIF

		//idle blue particle effect when not using weleding gun
		IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_IdleBlueFlame)
			USE_PARTICLE_FX_ASSET("scr_ih_fin")
			ptUnderwaterTunnelWeldPTFX_IdleBlueFlame = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_ih_fin_cutter_flame", objUnderwaterTunnelWeld_WeldTool, (<<-0.344, 0.0, 0.093>>), (<<0.0, 0.0, sUnderwaterTunnelWeldData.v_wall_rot.z>>), 1.0, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE)
			
		ELSE
			IF f_vel_y != 0.0 OR f_vel_x != 0.0
				sUnderwaterTunnelWeldData.f_current_ptfx_rot = 90.00 + ATAN2(-f_vel_y, f_vel_x)
			ENDIF

			SET_PARTICLE_FX_LOOPED_OFFSETS(ptUnderwaterTunnelWeldPTFX_IdleBlueFlame, <<-0.344, 0.0, 0.093>>, <<0.0, sUnderwaterTunnelWeldData.f_current_ptfx_rot, sUnderwaterTunnelWeldData.v_wall_rot.z>>)
		ENDIF
	ENDIF
	
	IF b_touching_bar
		VECTOR UnderwaterTunnelWeld_gun_end_of_nozzle_pos = GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS(objUnderwaterTunnelWeld_WeldTool, <<-0.344, 0.0, 0.093>>)	
		
		IF NOT DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_Singe)
			IF b_touching_row
				USE_PARTICLE_FX_ASSET("scr_ih_fin")
				ptUnderwaterTunnelWeldPTFX_Singe = START_PARTICLE_FX_LOOPED_AT_COORD("scr_ih_fin_grille_singed", UnderwaterTunnelWeld_gun_end_of_nozzle_pos, <<0.0, 0.0, sUnderwaterTunnelWeldData.v_wall_rot.z>>)
			ELSE
				//If on a column, the singe effect needs to be slightly further forward to match the bars
				USE_PARTICLE_FX_ASSET("scr_ih_fin")
				ptUnderwaterTunnelWeldPTFX_Singe = START_PARTICLE_FX_LOOPED_AT_COORD("scr_ih_fin_grille_singed", UnderwaterTunnelWeld_gun_end_of_nozzle_pos, <<0.0, 0.0, sUnderwaterTunnelWeldData.v_wall_rot.z>>)
			ENDIF
		ELSE				
			IF b_touching_row				
				SET_PARTICLE_FX_LOOPED_OFFSETS(ptUnderwaterTunnelWeldPTFX_Singe, UnderwaterTunnelWeld_gun_end_of_nozzle_pos, <<0.0, 0.0, sUnderwaterTunnelWeldData.v_wall_rot.z>>)
			ELSE				
				SET_PARTICLE_FX_LOOPED_OFFSETS(ptUnderwaterTunnelWeldPTFX_Singe, UnderwaterTunnelWeld_gun_end_of_nozzle_pos, <<0.0, 0.0, sUnderwaterTunnelWeldData.v_wall_rot.z>>)
			ENDIF
		ENDIF
		
		//If a pipe section was cut this frame, and that section is part of the defined route needed to complete the mission, draw a "break" effect on it.
		IF i_hit_node_x != -1
			IF DOES_ENTITY_EXIST(s_weld_data.oiGrillObject)
				IF b_touching_row
					IF i_hit_node_y = iUnderwaterTunnelWeld_DesiredWeldRouteLeft OR i_hit_node_y = iUnderwaterTunnelWeld_DesiredWeldRouteRight
						IF iUnderwaterTunnelWeldPTFX_CurrentBreakPTFX < COUNT_OF(ptUnderwaterTunnelWeldPTFX_Break)
							VECTOR v_ptfx_offset = <<sUnderwaterTunnelWeldRows[i_hit_node_x][i_hit_node_y].fOffset_X, -0.05, sUnderwaterTunnelWeldRows[i_hit_node_x][i_hit_node_y].fOffset_Z + 0.01>>
							USE_PARTICLE_FX_ASSET("scr_ih_fin")
							ptUnderwaterTunnelWeldPTFX_Break[iUnderwaterTunnelWeldPTFX_CurrentBreakPTFX] = START_PARTICLE_FX_LOOPED_ON_ENTITY("scr_ih_fin_grille_break", s_weld_data.oiGrillObject, v_ptfx_offset, <<0.0, 0.0, 0.0>>)
							iUnderwaterTunnelWeldPTFX_CurrentBreakPTFX++
						ENDIF
					ENDIF
				ELSE
					IF i_hit_node_y = iUnderwaterTunnelWeld_DesiredWeldRouteTop OR i_hit_node_y = iUnderwaterTunnelWeld_DesiredWeldRouteBottom
						IF iUnderwaterTunnelWeldPTFX_CurrentBreakPTFX < COUNT_OF(ptUnderwaterTunnelWeldPTFX_Break)
							VECTOR v_ptfx_offset = <<sUnderwaterTunnelWeldColumns[i_hit_node_x][i_hit_node_y].fOffset_X, 0.0, sUnderwaterTunnelWeldColumns[i_hit_node_x][i_hit_node_y].fOffset_Z + 0.01>>
							USE_PARTICLE_FX_ASSET("scr_ih_fin")
							ptUnderwaterTunnelWeldPTFX_Break[iUnderwaterTunnelWeldPTFX_CurrentBreakPTFX] = START_PARTICLE_FX_LOOPED_ON_ENTITY("scr_ih_fin_grille_break", s_weld_data.oiGrillObject, v_ptfx_offset, <<0.0, 90.0, 0.00>>)
							iUnderwaterTunnelWeldPTFX_CurrentBreakPTFX++
						ENDIF
					ENDIF
				ENDIF
			ELSE
				PRINTLN("MANAGE_GRID_UNDERWATER_TUNNEL_WELD_V2 - Grill does not exist!")
			ENDIF
		ENDIF
		
		
	ELSE
		
		IF DOES_PARTICLE_FX_LOOPED_EXIST(ptUnderwaterTunnelWeldPTFX_Break[iUnderwaterTunnelWeldPTFX_CurrentBreakPTFX])
			STOP_PARTICLE_FX_LOOPED(ptUnderwaterTunnelWeldPTFX_Break[iUnderwaterTunnelWeldPTFX_CurrentBreakPTFX])
		ENDIF
		
		if does_particle_fx_looped_exist(ptUnderwaterTunnelWeldPTFX_Singe)
			STOP_PARTICLE_FX_LOOPED(ptUnderwaterTunnelWeldPTFX_Singe)
		ENDIF
		
		IF NOT HAS_SOUND_FINISHED(iUnderwaterTunnelWeldSound_BlowtorchCutLoop)
			STOP_SOUND(iUnderwaterTunnelWeldSound_BlowtorchCutLoop)
		ENDIF
	ENDIF
	
	//Work out how many of the desired nodes have been hit: the 4 ints initialised earlier help to work out
	//which array indices make a square representing the desired route
	
	iUnderwaterTunnelWeld_NumRouteNotHit = 0
	
	REPEAT NUM_COLUMNS i
		IF NOT sUnderwaterTunnelWeldColumns[i][iUnderwaterTunnelWeld_DesiredWeldRouteTop].bFullyWelded
			iUnderwaterTunnelWeld_NumRouteNotHit++
		ENDIF
		
		IF NOT sUnderwaterTunnelWeldColumns[i][iUnderwaterTunnelWeld_DesiredWeldRouteBottom].bFullyWelded
			iUnderwaterTunnelWeld_NumRouteNotHit++
		ENDIF
		
		DRAW_UNDERWATER_TUNNEL_WELD_GRID_LIGHT(s_weld_data, sUnderwaterTunnelWeldColumns[i][iUnderwaterTunnelWeld_DesiredWeldRouteTop])
		DRAW_UNDERWATER_TUNNEL_WELD_GRID_LIGHT(s_weld_data, sUnderwaterTunnelWeldColumns[i][iUnderwaterTunnelWeld_DesiredWeldRouteBottom])
	ENDREPEAT
	
	REPEAT NUM_ROWS i
		IF NOT sUnderwaterTunnelWeldRows[i][iUnderwaterTunnelWeld_DesiredWeldRouteLeft].bFullyWelded
			iUnderwaterTunnelWeld_NumRouteNotHit++
		ENDIF
		
		IF NOT sUnderwaterTunnelWeldRows[i][iUnderwaterTunnelWeld_DesiredWeldRouteRight].bFullyWelded
			iUnderwaterTunnelWeld_NumRouteNotHit++
		ENDIF
		
		DRAW_UNDERWATER_TUNNEL_WELD_GRID_LIGHT(s_weld_data, sUnderwaterTunnelWeldRows[i][iUnderwaterTunnelWeld_DesiredWeldRouteLeft], TRUE)
		DRAW_UNDERWATER_TUNNEL_WELD_GRID_LIGHT(s_weld_data, sUnderwaterTunnelWeldRows[i][iUnderwaterTunnelWeld_DesiredWeldRouteRight], TRUE)
	ENDREPEAT
	
	IF iUnderwaterTunnelWeld_NumRouteNotHit = 0
		// Minigame done!
		IF bUnderwaterTunnelWeld_BarHasBeenCut
			bUnderwaterTunnelWeld_BarHasBeenCut = FALSE
			PLAY_SOUND_FROM_ENTITY(-1, "Cut_Final_Bar", LocalPlayerPed, "DLC_H4_Underwater_Blowtorch_Sounds")
		ENDIF
		RETURN TRUE
	ENDIF
	
	IF bUnderwaterTunnelWeld_BarHasBeenCut
		bUnderwaterTunnelWeld_BarHasBeenCut = FALSE
		PLAY_SOUND_FROM_ENTITY(-1, "Cut_Bar", LocalPlayerPed, "DLC_H4_Underwater_Blowtorch_Sounds")
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL CAN_UNDERWATER_TUNNEL_WELD_OBJECTS_BE_CREATED(MODEL_NAMES model)
	REQUEST_MODEL(model)
	IF HAS_MODEL_LOADED(model)
		IF CAN_REGISTER_MISSION_OBJECTS(1)
			RESERVE_NETWORK_MISSION_OBJECTS(GET_NUM_RESERVED_MISSION_OBJECTS()+1)
			RETURN TRUE
		ELSE
			PRINTLN("CAN_UNDERWATER_TUNNEL_WELD_OBJECTS_BE_CREATED - CAN_REGISTER_MISSION_OBJECTS(1) = FALSE, cannot create prop.")
			RETURN FALSE
		ENDIF
	ELSE
		PRINTLN("CAN_UNDERWATER_TUNNEL_WELD_OBJECTS_BE_CREATED - CAN_REGISTER_MISSION_OBJECTS(1) = FALSE, waiting on model to load.")
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL CREATE_UNDERWATER_TUNNEL_WELD_OBJECTS(MODEL_NAMES& model_Cursor, MODEL_NAMES& model_WeldingTool)	
	REQUEST_MODEL(model_Cursor)
	REQUEST_MODEL(model_WeldingTool)	
	
	IF NOT DOES_ENTITY_EXIST(objUnderwaterTunnelWeld_WeldTool)	
		IF CAN_UNDERWATER_TUNNEL_WELD_OBJECTS_BE_CREATED(model_WeldingTool)
			// Attach UnderwaterTunnelWeld tool to the player
			PRINTLN("CREATE_UNDERWATER_TUNNEL_WELD_OBJECTS - Creating objUnderwaterTunnelWeld_WeldTool now!")
			objUnderwaterTunnelWeld_WeldTool = CREATE_OBJECT(model_WeldingTool, GET_ENTITY_COORDS(LocalPlayerPed), TRUE, FALSE, TRUE)
			SET_NETWORK_ID_CAN_MIGRATE(OBJ_TO_NET(objUnderwaterTunnelWeld_WeldTool), FALSE)
			ATTACH_ENTITY_TO_ENTITY(objUnderwaterTunnelWeld_WeldTool, LocalPlayerPed, GET_PED_BONE_INDEX(LocalPlayerPed, BONETAG_PH_R_HAND), <<0.0, 0.0, 0.0>>, <<0.0, 0.0, 0.0>>)
		ELSE
			RETURN FALSE	
		ENDIF
	ENDIF
	
	IF NOT DOES_ENTITY_EXIST(sUnderwaterTunnelWeldData.obj_cursor)
		IF CAN_UNDERWATER_TUNNEL_WELD_OBJECTS_BE_CREATED(model_Cursor)
			// Create cursor
			sUnderwaterTunnelWeldData.obj_cursor = CREATE_OBJECT_NO_OFFSET(model_Cursor, GET_ENTITY_COORDS(LocalPlayerPed), FALSE, FALSE)
			SET_ENTITY_HEADING(sUnderwaterTunnelWeldData.obj_cursor, sUnderwaterTunnelWeldData.v_wall_rot.z)
			SET_ENTITY_VISIBLE(sUnderwaterTunnelWeldData.obj_cursor, FALSE)
			SET_MODEL_AS_NO_LONGER_NEEDED(model_Cursor)	
		ELSE
			RETURN FALSE	
		ENDIF	
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC BOOL INIT_UNDERWATER_GRID_UNDERWATER_TUNNEL_WELD_MINIGAME(OBJECT_INDEX oiMinigameObj)
	
	SET_CURRENT_PED_WEAPON(LocalPlayerPed, WEAPONTYPE_UNARMED, TRUE)
	
	VECTOR vGrillPos, vGrillForward, vGrillRight, vGrillUp
	FLOAT fGrillHeading = GET_ENTITY_HEADING(oiMinigameObj)
	GET_ENTITY_MATRIX(oiMinigameObj, vGrillForward, vGrillRight, vGrillUp, vGrillPos)
	
	VECTOR vMoveNetworkPos = GET_OFFSET_FROM_COORD_AND_HEADING_IN_WORLD_COORDS(vGrillPos, fGrillHeading, <<0.0, 0.0, -1>>)	
	FLOAT fCamFOV = 40.073723
	
	FLOAT fWallHeading = GET_HEADING_FROM_VECTOR_2D(vGrillForward.x, vGrillForward.y)
	FLOAT fWallTilt = 0.0

	MODEL_NAMES model_Cursor 			= PROP_POOL_BALL_01
	MODEL_NAMES model_WeldingTool		= INT_TO_ENUM(MODEL_NAMES, HASH("h4_Prop_h4_GasCutter_01a"))	
	
	
	REQUEST_ANIM_DICT("missheistchem2")
	REQUEST_ANIM_DICT("SWIMMING@swim")
	REQUEST_ANIM_DICT(GET_UNDERWATER_TUNNEL_WELD_ANIM_DICT())
	REQUEST_NAMED_PTFX_ASSET("scr_ih_fin")  
	
	//MANAGE_GRILL_CREATION(vGrillPos, GET_ENTITY_ROTATION(oiMinigameObj))

	IF HAS_ANIM_DICT_LOADED("SWIMMING@swim")
	AND HAS_ANIM_DICT_LOADED("missheistchem2")
	AND HAS_ANIM_DICT_LOADED(GET_UNDERWATER_TUNNEL_WELD_ANIM_DICT())
	AND CREATE_UNDERWATER_TUNNEL_WELD_OBJECTS(model_Cursor, model_WeldingTool)
	AND PREPARE_MUSIC_EVENT("FBI5A_CUT_PIPE_START")
	AND HAS_NAMED_PTFX_ASSET_LOADED("scr_ih_fin")
		CLEAR_PED_TASKS_IMMEDIATELY(LocalPlayerPed) 
		NET_SET_PLAYER_CONTROL(LocalPlayer, FALSE, NSPC_REENABLE_CONTROL_ON_DEATH)
		VECTOR vInitialOffsetRotation = GET_ANIM_INITIAL_OFFSET_ROTATION(GET_UNDERWATER_TUNNEL_WELD_ANIM_DICT(), "enter", GET_ENTITY_COORDS(oiMinigameObj), GET_ENTITY_ROTATION(oiMinigameObj))
		TASK_MOVE_NETWORK_ADVANCED_BY_NAME(LocalPlayerPed, "minigame_BLOWTORCH", vMoveNetworkPos, vInitialOffsetRotation)	
		FORCE_PED_AI_AND_ANIMATION_UPDATE(LocalPlayerPed)

		// If the minigame has been started beforehand use the existing data for it
		IF sUnderwaterTunnelWeldData.bAbort
			sUnderwaterTunnelWeldData.bAbort = FALSE
		ELSE
			// Initialise UnderwaterTunnelWeld data			
			INITIALISE_GRID_UNDERWATER_TUNNEL_WELD_DATA(sUnderwaterTunnelWeldData, oiMinigameObj, vGrillPos, fWallHeading, fWallTilt)
		ENDIF
		
		// Intro cutscene camera
		ciUnderwaterTunnelWeld_CutsceneCam = CREATE_CAM_WITH_PARAMS("DEFAULT_ANIMATED_CAMERA", vMoveNetworkPos, vInitialOffsetRotation, fCamFOV, TRUE)	
		PLAY_CAM_ANIM(ciUnderwaterTunnelWeld_CutsceneCam, "cam_blowtorch_intro", "mini@biotech@blowtorch_def", vMoveNetworkPos, vInitialOffsetRotation)
		RENDER_SCRIPT_CAMS(TRUE, FALSE)
		
		// Audio
		START_AUDIO_SCENE("FBI_5_CUT_THROUGH_GRATE")
		iUnderwaterTunnelWeldSound_BlowtorchLoop= GET_SOUND_ID()
		iUnderwaterTunnelWeldSound_BlowtorchCutLoop= GET_SOUND_ID()	
		
		DISPLAY_RADAR(FALSE)
		DISPLAY_HUD(FALSE)
		SET_WIDESCREEN_BORDERS(TRUE, 0)

		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC SKIP_UNDERWATER_GRID_UNDERWATER_TUNNEL_WELD_MINIGAME()
	INT i
	INT j
	
	FOR i = 0 to NUM_ROWS - 1
		FOR j = 0 to NUM_NODES_PER_ROW - 1
			sUnderwaterTunnelWeldRows[i][j].bFullyWelded = TRUE
		ENDFOR
	ENDFOR
	FOR i = 0 to NUM_COLUMNS - 1
		FOR j = 0 to NUM_NODES_PER_COLUMN - 1
			sUnderwaterTunnelWeldColumns[i][j].bFullyWelded = TRUE
		ENDFOR
	ENDFOR
	
	erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__CLEANUP
	
ENDPROC
 
FUNC BOOL PROCESS_UNDERWATER_GRID_WELDING_MINIGAME(INT iObj, OBJECT_INDEX oiMinigameObj)
	
	IF NOT IS_LOCAL_PLAYER_ABLE_TO_DO_LEADER_RESTRICTED_INTERACTION()
		RETURN FALSE
	ENDIF
	
	IF erUnderwaterTunnel_WeldStage > UNDERWATER_TUNNEL_WELD_STAGE__WAITING_TO_START
	AND erUnderwaterTunnel_WeldStage < UNDERWATER_TUNNEL_WELD_STAGE__CLEANUP
		SET_PED_RESET_FLAG(LocalPlayerPed, PRF_DisableTakeOffScubaGear, TRUE)
		SET_PED_CAN_LEG_IK(LocalPlayerPed, FALSE)
		SET_PED_CAN_HEAD_IK(LocalPlayerPed, FALSE)
	ENDIF
	
	IF MC_playerBD[iLocalPart].iObjHacking = iObj
		IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(oiMinigameObj)
			//Requesting control of grill before proceeding
			PRINTLN("[UnderwaterTunnelWeld] Requesting control of grill object!")
			NETWORK_REQUEST_CONTROL_OF_ENTITY(oiMinigameObj)
			RETURN FALSE
		ELSE
			SET_NETWORK_ID_CAN_MIGRATE(NETWORK_GET_NETWORK_ID_FROM_ENTITY(oiMinigameObj), FALSE)
		ENDIF
	ENDIF	
	
	SWITCH erUnderwaterTunnel_WeldStage
		CASE UNDERWATER_TUNNEL_WELD_STAGE__WAITING_TO_START
			IF VDIST2(GET_PLAYER_COORDS(LocalPlayer),GET_ENTITY_COORDS(oiMinigameObj)) <= cfUNDERWATERTUNNELWELD_INTERACT_DISTANCE			
			AND MC_playerBD[iLocalPart].iObjHacked = -1
			AND MC_serverBD.iObjHackPart[iObj] = -1
				IF IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_CONTEXT)
					SET_OBJECT_HACKING(iObj)
					erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__INIT		
				ELSE
					DISPLAY_HELP_TEXT_THIS_FRAME("UT_WELD_PROMPT", TRUE)
				ENDIF			
			ENDIF
		BREAK
		
		CASE UNDERWATER_TUNNEL_WELD_STAGE__INIT
			IF INIT_UNDERWATER_GRID_UNDERWATER_TUNNEL_WELD_MINIGAME(oiMinigameObj)		
				SET_BIT(iLocalBoolCheck34, LBOOL34_TUNNEL_WELDING_MINIGAME__STARTED) 
				REQUEST_SCRIPT_AUDIO_BANK("DLC_HEI4/DLCHEI4_GENERIC_01")
				erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__INIT_STARTING_MOVE_NETWORK
			ENDIF
		BREAK
		
		CASE UNDERWATER_TUNNEL_WELD_STAGE__INIT_STARTING_MOVE_NETWORK
			IF IS_TASK_MOVE_NETWORK_ACTIVE(LocalPlayerPed)
				IF GET_TASK_MOVE_NETWORK_EVENT(LocalPlayerPed, "IntroFinished")
					erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__STARTING
				ENDIF
			ENDIF
		BREAK
		
		CASE UNDERWATER_TUNNEL_WELD_STAGE__STARTING
			erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__RUNNING
		BREAK
		
		CASE UNDERWATER_TUNNEL_WELD_STAGE__RUNNING			
			SET_MULTIHEAD_SAFE(FALSE)	//B* 2223734				
			IF MANAGE_GRID_UNDERWATER_TUNNEL_WELD_V2(sUnderwaterTunnelWeldData, oiMinigameObj)
				erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__PASSED
			ENDIF
			
			UNDERWATERTUNNELWELD_CAMERA_SYSTEM(oiMinigameObj)			
			
			// Check to see if we should abort the minigame
			IF MAINTAIN__UNDERWATER_TUNNEL_WELD_ABORT(sUnderwaterTunnelWeldData)
				erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__EARLY_EXIT
			ENDIF 
			// Debug Exit
			#IF IS_DEBUG_BUILD
			IF IS_KEYBOARD_KEY_PRESSED(KEY_J)
				SKIP_UNDERWATER_GRID_UNDERWATER_TUNNEL_WELD_MINIGAME()
			ENDIF
			#ENDIF
			
			// Hide remote Players
			SET_REMOTE_PLAYERS_INVISIBLE_THIS_FRAME()	

			// Maintain minigame UI 
			MAINTAIN__UNDERWATER_TUNNEL_WELD_CONTEXT(iObj)			
		BREAK
		
		CASE UNDERWATER_TUNNEL_WELD_STAGE__EARLY_EXIT			
			UNDERWATER_TUNNEL_WELD_STAGE_START_SUDDEN_EXIT_SYNC(oiMinigameObj)			
			erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__CLEANUP			
		BREAK
		
		CASE UNDERWATER_TUNNEL_WELD_STAGE__PASSED
			IF MC_playerBD[iLocalPart].iObjHacking = iObj	
				SET_BIT(iLocalBoolCheck34, LBOOL34_TUNNEL_WELDING_MINIGAME__PASSED) 
				IF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
					UNDERWATER_TUNNEL_WELD_STAGE_START_FINAL_SYNC(oiMinigameObj)
				ENDIF
				//Set object broken so it doesnt spawn again
				IF IS_BIT_SET(g_FMMC_STRUCT.iContinuityBitset, ciMISSION_CONTINUITY_BS_ObjectDestroyedTracking)
				AND g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iContinuityId > -1
					IF NOT FMMC_IS_LONG_BIT_SET(MC_serverBD_1.sMissionContinuityVars.iObjectDestroyedBitset, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iContinuityId)
						FMMC_SET_LONG_BIT(MC_serverBD_1.sMissionContinuityVars.iObjectDestroyedBitset, g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iContinuityId)
						PRINTLN("[JS][CONTINUITY] - PROCESS_UNDERWATER_GRID_WELDING_MINIGAME - obj ", iObj, " with continuityID ", g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iContinuityId, " was cut")
					ENDIF
				ENDIF				
			ENDIF
			erUnderwaterTunnel_WeldStage = UNDERWATER_TUNNEL_WELD_STAGE__CLEANUP			
		BREAK
				
		CASE UNDERWATER_TUNNEL_WELD_STAGE__CLEANUP
			UNDERWATER_TUNNEL_WELD_CLEANUP_SOUND_AND_EFFECTS()
			IF NOT IS_SYNC_SCENE_RUNNING(MC_playerBD[iLocalPart].iSynchSceneID)
				UNDERWATER_TUNNEL_WELD_CLEANUP(oiMinigameObj)			
				IF NOT sUnderwaterTunnelWeldData.bAbort				
					RETURN TRUE
				ENDIF
			ENDIF
		BREAK
	ENDSWITCH
	
	RETURN FALSE
ENDFUNC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Enter Safe Combination ------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions related to the "Enter Safe Combination" minigame.  -----------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE eNewStage)
	eEnterSafeCombinationStage = eNewStage
	PRINTLN("[SafeCombination] - SET_ENTER_SAFE_COMBINATION_STAGE - New stage: ", GET_ENTER_SAFE_COMBINATION_STAGE_NAME(eNewStage))
ENDPROC

FUNC BOOL HAS_ENTER_SAFE_COMBINATION_SCALEFORM_LOADED()
	sEnterSafeCombinationData.siEnterSafeCombinationScaleformIndex = REQUEST_SCALEFORM_MOVIE("DIGITAL_SAFE_DISPLAY")	
	IF HAS_SCALEFORM_MOVIE_LOADED(sEnterSafeCombinationData.siEnterSafeCombinationScaleformIndex)
		RETURN TRUE
	ENDIF
	RETURN FALSE
ENDFUNC

// Set value that a display has. If value is -1  two dashes will be drawn instead of numbers
PROC SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_VALUE(INT iPosition, INT iValue = -1)
	BEGIN_SCALEFORM_MOVIE_METHOD(sEnterSafeCombinationData.siEnterSafeCombinationScaleformIndex, "SET_VALUE")
		SCALEFORM_MOVIE_METHOD_ADD_PARAM_INT(iPosition)
		SCALEFORM_MOVIE_METHOD_ADD_PARAM_INT(iValue)
		PRINTLN("[SafeCombination] - SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_VALUE - Position: ", iPosition, " has Value: ", iValue )
	END_SCALEFORM_MOVIE_METHOD()
ENDPROC

// Positions the up/down arrows on the apropriate display
PROC SET_ENTER_SAFE_COMBINATION_MINIGAME_SELECTED_DISPLAY(BOOL bInitNumber = TRUE)
	BEGIN_SCALEFORM_MOVIE_METHOD(sEnterSafeCombinationData.siEnterSafeCombinationScaleformIndex, "SET_CURSOR_POSITION")
		SCALEFORM_MOVIE_METHOD_ADD_PARAM_INT(sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel)
		PRINTLN("[SafeCombination] - SET_SELECTED_INPUT - New Selection: ", sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel)
	END_SCALEFORM_MOVIE_METHOD()
	
	IF bInitNumber
		SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_VALUE(sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel, ROUND(sEnterSafeCombinationData.sEnterSafePanels[sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel].fCurrentSafeValue))
	ENDIF
ENDPROC

PROC CLEAR_ENTER_SAFE_COMBINATION_MINIGAME_SELECTED_DISPLAY()
	BEGIN_SCALEFORM_MOVIE_METHOD(sEnterSafeCombinationData.siEnterSafeCombinationScaleformIndex, "SET_CURSOR_POSITION")
		SCALEFORM_MOVIE_METHOD_ADD_PARAM_INT(-1)
		PRINTLN("[SafeCombination] - CLEAR_ENTER_SAFE_COMBINATION_MINIGAME_SELECTED_DISPLAY ")
	END_SCALEFORM_MOVIE_METHOD()
ENDPROC

// Sets the display to be off, on, show numbers or show error
PROC SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_STATE(ENTER_SAFE_COMBINATION_DISPLAY_PANEL_STATE eNewPanelState)

	SWITCH eNewPanelState
		CASE ENTER_SAFE_COMBINATION_DISPLAY_PANEL_STATE__ERROR
			REINIT_NET_TIMER(sEnterSafeCombinationData.stEnterSafeCombinationFailScreenTimer) // Start the reset timer to have the fail screen go away
		BREAK
		
		CASE ENTER_SAFE_COMBINATION_DISPLAY_PANEL_STATE__NORMAL
			RESET_NET_TIMER(sEnterSafeCombinationData.stEnterSafeCombinationFailScreenTimer) // Clear the fail screen's timer if it's running
		BREAK
		CASE ENTER_SAFE_COMBINATION_DISPLAY_PANEL_STATE__OPEN
			RESET_NET_TIMER(sEnterSafeCombinationData.stEnterSafeCombinationFailScreenTimer) // Clear the fail screen's timer if it's running
		BREAK
	ENDSWITCH
	
	BEGIN_SCALEFORM_MOVIE_METHOD(sEnterSafeCombinationData.siEnterSafeCombinationScaleformIndex, "SET_STATE")
		SCALEFORM_MOVIE_METHOD_ADD_PARAM_INT(ENUM_TO_INT(eNewPanelState))
		PRINTLN("[SafeCombination] - SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_STATE - New state: ", ENUM_TO_INT(eNewPanelState))
	END_SCALEFORM_MOVIE_METHOD()
ENDPROC

PROC INIT_ENTER_SAFE_COMBINATION_MINIGAME_VARIABLES()	
	IF sEnterSafeCombinationData.bBackedOutSafeMinigameEarly
		sEnterSafeCombinationData.bBackedOutSafeMinigameEarly = FALSE // Don't reinit the values but clear this
		
	ELSE
		sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel = 0
		SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_VALUE(0, -1)
		SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_VALUE(1, -1)
		SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_VALUE(2, -1)
		GET_RANDOM_SAFE_CRACK_COMBINATION(sEnterSafeCombinationData.sEnterSafePanels[0].iCorrectSafeValue, sEnterSafeCombinationData.sEnterSafePanels[1].iCorrectSafeValue, sEnterSafeCombinationData.sEnterSafePanels[2].iCorrectSafeValue)		
	ENDIF
	
	SET_ENTER_SAFE_COMBINATION_MINIGAME_SELECTED_DISPLAY(TRUE)	
	BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_ShareSafeCombinationProgress, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE, sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel, DEFAULT, DEFAULT, sEnterSafeCombinationData.sEnterSafePanels[sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel].fCurrentSafeValue)
ENDPROC

FUNC BOOL INIT_ENTER_SAFE_COMBINATION_MINIGAME(OBJECT_INDEX oiMinigameObj)	
	IF HAS_ENTER_SAFE_COMBINATION_SCALEFORM_LOADED()
		CLEAR_PED_TASKS_IMMEDIATELY(LocalPlayerPed) 
		
		DISPLAY_RADAR(FALSE)
		DISPLAY_HUD(FALSE)
		SET_WIDESCREEN_BORDERS(TRUE, 0)
		
		FMMC_MODEL_SWAP_CONFIG sEnterSafeCombinationSwapConfig
		sEnterSafeCombinationSwapConfig.iModelSwapHash = HASH("EnterSafeCombinationSafe")
		sEnterSafeCombinationSwapConfig.sEntityToSwapOut.eModelSwapType = MODEL_SWAP_ENTITY_TYPE__NETWORKED_OBJECT
		sEnterSafeCombinationSwapConfig.sEntityToSwapOut.niEntityNetID = OBJ_TO_NET(oiMinigameObj)
		
		sEnterSafeCombinationSwapConfig.sEntityToSwapIn.eModelSwapType = MODEL_SWAP_ENTITY_TYPE__MODEL_SWAP_PROP
		sEnterSafeCombinationSwapConfig.sEntityToSwapIn.mnModelSwapPropModelName = INT_TO_ENUM(MODEL_NAMES, HASH("h4_prop_h4_safe_01b"))
		REGISTER_MODEL_SWAP(sEnterSafeCombinationSwapConfig)
		
		SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_STATE(ENTER_SAFE_COMBINATION_DISPLAY_PANEL_STATE__OFF)			
		INIT_ENTER_SAFE_COMBINATION_MINIGAME_VARIABLES()
		RETURN TRUE		
	ENDIF
	RETURN FALSE
ENDFUNC

FUNC BOOL SAFE_COMBINATION_MINIGAME_CAN_TAKE_PLAYER_INPUT()
	IF HAS_NET_TIMER_STARTED(sEnterSafeCombinationData.stEnterSafeCombinationFailScreenTimer)
	OR IS_PAUSE_MENU_ACTIVE()
		RETURN FALSE
	ENDIF
	
	RETURN TRUE
ENDFUNC

FUNC FLOAT GET_ENTER_SAFE_COMBINATION_CHANGE_VALUE(FLOAT fDeadZone, BOOL& bSingleNumberAdjustment)

	FLOAT fBaseChange = -GET_DISABLED_CONTROL_NORMAL(FRONTEND_CONTROL, INPUT_SCRIPT_LEFT_AXIS_Y)
	
	IF NOT SAFE_COMBINATION_MINIGAME_CAN_TAKE_PLAYER_INPUT()
		RETURN 0.0
	ENDIF
	
	IF ABSF(fBaseChange) <= fDeadZone
		fBaseChange = 0.0
	ENDIF
	
	IF IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_SCRIPT_PAD_UP) // The player should be able to quickly press & release the d-pad to make single-number adjustments
		bSingleNumberAdjustment = TRUE
		RETURN 1.0 
	ELIF IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_SCRIPT_PAD_DOWN) // The player should be able to quickly press & release the d-pad to make single-number adjustments
		bSingleNumberAdjustment = TRUE
		RETURN -1.0
		
	ELIF IS_DISABLED_CONTROL_PRESSED(PLAYER_CONTROL, INPUT_SCRIPT_PAD_UP)
		fBaseChange = 1.0
	ELIF IS_DISABLED_CONTROL_PRESSED(PLAYER_CONTROL, INPUT_SCRIPT_PAD_DOWN)
		fBaseChange = -1.0
	ENDIF
	
	#IF IS_DEBUG_BUILD
	IF bEnterSafeCombinationDebug
		TEXT_LABEL_63 tlVisualDebug = "fBaseChange: "
		tlVisualDebug += FLOAT_TO_STRING(fBaseChange)
		tlVisualDebug += " / "
		tlVisualDebug += FLOAT_TO_STRING(fBaseChange * sEnterSafeCombinationData.fInputAcceleration)
		tlVisualDebug += " / Ac: "
		tlVisualDebug += FLOAT_TO_STRING(sEnterSafeCombinationData.fInputAcceleration)
		DRAW_DEBUG_TEXT_2D(tlVisualDebug, (<<0.25, 0.75, 0.5>>), 255, 255, 255, 255)
	ENDIF
	#ENDIF
	
	RETURN fBaseChange * sEnterSafeCombinationData.fInputAcceleration
ENDFUNC

FUNC BOOL IS_SAFE_COMBINATION_CORRECT()
	INT iPanel
	FOR iPanel = 0 TO ciENTER_SAFE_COMBINATION_DISPLAY_PANELS - 1
		IF ROUND(sEnterSafeCombinationData.sEnterSafePanels[iPanel].fCurrentSafeValue) = sEnterSafeCombinationData.sEnterSafePanels[iPanel].iCorrectSafeValue
			// This one is correct!
		ELSE
			PRINTLN("[SafeCombination] IS_SAFE_COMBINATION_CORRECT | Panel ", iPanel, " is wrong! ", ROUND(sEnterSafeCombinationData.sEnterSafePanels[iPanel].fCurrentSafeValue), " / ", sEnterSafeCombinationData.sEnterSafePanels[iPanel].iCorrectSafeValue)
			RETURN FALSE
		ENDIF
	ENDFOR
	
	RETURN TRUE
ENDFUNC

PROC RESET_SAFE_COMBINATION_PANEL(INT iPanel, BOOL bTurnPanelOff = TRUE)
	sEnterSafeCombinationData.sEnterSafePanels[iPanel].fCurrentSafeValue = 0.0
	
	IF bTurnPanelOff
		SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_VALUE(iPanel, -1)
	ELSE
		SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_VALUE(iPanel, ROUND(sEnterSafeCombinationData.sEnterSafePanels[iPanel].fCurrentSafeValue))
	ENDIF
ENDPROC

PROC SET_ENTER_SAFE_COMBINATION_CURRENT_PANEL(INT iPanel)

	PRINTLN("[SafeCombination] SET_ENTER_SAFE_COMBINATION_CURRENT_PANEL | Moving to panel ", iPanel)
	
	IF sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel > -1
		// Send one last update for this one before we move on
		BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_ShareSafeCombinationProgress, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, FALSE, sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel, DEFAULT, DEFAULT, sEnterSafeCombinationData.sEnterSafePanels[sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel].fCurrentSafeValue)
	ENDIF
	
	sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel = iPanel
	PLAY_SOUND_FRONTEND(-1, "Input_Code_Enter_Correct", "Safe_Minigame_Sounds")
	
	IF sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel > -1
		SET_ENTER_SAFE_COMBINATION_MINIGAME_SELECTED_DISPLAY()
		BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_ShareSafeCombinationProgress, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, FALSE, sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel, DEFAULT, DEFAULT, sEnterSafeCombinationData.sEnterSafePanels[sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel].fCurrentSafeValue)
	ENDIF
	
	sEnterSafeCombinationData.bProgressHasChangedSinceLastShareEvent = TRUE
	
ENDPROC

PROC RESET_ENTER_SAFE_COMBINATION_MINIGAME(BOOL bLeaveFirstPanelActive = FALSE)
	INT iPanel
	FOR iPanel = 0 TO ciENTER_SAFE_COMBINATION_DISPLAY_PANELS - 1
		IF bLeaveFirstPanelActive
			RESET_SAFE_COMBINATION_PANEL(iPanel, iPanel > 0)
		ELSE
			RESET_SAFE_COMBINATION_PANEL(iPanel)
		ENDIF
	ENDFOR
	
	sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel = 0
	CLEAR_ENTER_SAFE_COMBINATION_MINIGAME_SELECTED_DISPLAY()
ENDPROC

FUNC BOOL MANAGE_ENTER_SAFE_COMBINATION_MINIGAME(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	//- Player then can enter the code
	INT iSelected = sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel
	
	FLOAT fDeadZone = 0.1
	BOOL bSingleNumberAdjustment = FALSE
	FLOAT fCurrentChangeValue = GET_ENTER_SAFE_COMBINATION_CHANGE_VALUE(fDeadZone, bSingleNumberAdjustment)
	
		IF ABSF(fCurrentChangeValue) <= fDeadZone
		// Reset all acceleration. The player isn't moving the value up or down this frame
		sEnterSafeCombinationData.fInputAcceleration = cfENTER_SAFE_COMBINATION_ACCELERATION_MIN
		
	ELSE
		INT iCachedSafeValueBeforeInput = ROUND(sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue)
		FLOAT fSafeValueChangeThisFrame
		
		IF bSingleNumberAdjustment
			fSafeValueChangeThisFrame = fCurrentChangeValue // Player just tapped the d-pad - add a solid 1.0 or -1.0 this frame
		ELSE
			fSafeValueChangeThisFrame = fCurrentChangeValue * GET_FRAME_TIME() // The player is holding up or down - add a scaled, accelerated value every frame
		ENDIF
		
		sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue += fSafeValueChangeThisFrame
		
		IF bSingleNumberAdjustment
			sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue = TO_FLOAT(ROUND(sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue))
		ENDIF
		
		// Make the value loop directly to the other end if it's over the maximum or below the minimum
		IF ROUND(sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue) > cfENTER_SAFE_COMBINATION_VALUE_MAX
			sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue = cfENTER_SAFE_COMBINATION_VALUE_MIN
		ELIF ROUND(sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue) < cfENTER_SAFE_COMBINATION_VALUE_MIN
			sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue = cfENTER_SAFE_COMBINATION_VALUE_MAX
		ENDIF
		
		// Increase the acceleration
		FLOAT fAccelerationIncreaseThisFrame = ABSF(fCurrentChangeValue) * cfENTER_SAFE_COMBINATION_ACCELERATION_SPEED * GET_FRAME_TIME()
		sEnterSafeCombinationData.fInputAcceleration += fAccelerationIncreaseThisFrame
		sEnterSafeCombinationData.fInputAcceleration = CLAMP(sEnterSafeCombinationData.fInputAcceleration, cfENTER_SAFE_COMBINATION_ACCELERATION_MIN, cfENTER_SAFE_COMBINATION_ACCELERATION_MAX)
		
		// Play the relevant sub-anim based on the change value
		IF iCachedSafeValueBeforeInput != ROUND(sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue) // Only update the scaleform & play the anim if the value has changed - otherwise it's possible to change the number slightly, see the anim, but have the number visually not change, which looked odd
			
			SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_VALUE(iSelected, ROUND(sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue))
			sEnterSafeCombinationData.bProgressHasChangedSinceLastShareEvent = TRUE
			
			IF fCurrentChangeValue > 0.0
				PLAY_SOUND_FRONTEND(-1, "Input_Code_Up", "Safe_Minigame_Sounds")
				IF sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__SAFECRACK_IDLE
					PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__SAFECRACK_INPUT_SAFE_CODE_RIGHT)
				ENDIF
				
			ELIF fCurrentChangeValue < 0.0
				PLAY_SOUND_FRONTEND(-1, "Input_Code_Down", "Safe_Minigame_Sounds")
				IF sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__SAFECRACK_IDLE
					PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__SAFECRACK_INPUT_SAFE_CODE_LEFT)	
				ENDIF
				
			ENDIF
		ENDIF
	ENDIF
	
	// Process Reseting back to the Idle anim
	IF sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__SAFECRACK_INPUT_SAFE_CODE_LEFT
	OR sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__SAFECRACK_INPUT_SAFE_CODE_RIGHT
		IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_LOOPING_ANIMATION
			PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__SAFECRACK_IDLE)

		ENDIF
	ENDIF
	
	IF HAS_PLAYER_PRESSED_ACCEPT_BUTTON()
	AND SAFE_COMBINATION_MINIGAME_CAN_TAKE_PLAYER_INPUT()
		// If this is the last panel check, we did the right code
		IF iSelected = (ciENTER_SAFE_COMBINATION_DISPLAY_PANELS - 1)
			IF IS_SAFE_COMBINATION_CORRECT()
				// Correct number inputted
				PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_MINIGAME | YOU WIN!", "Safe: ", sEnterSafeCombinationData.sEnterSafePanels[iSelected].iCorrectSafeValue)	
				PLAY_SOUND_FRONTEND(-1, "Input_Code_Enter_Correct_Final", "Safe_Minigame_Sounds")
				BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_SafeCombinationSuccess, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, FALSE, sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel, DEFAULT, DEFAULT, sEnterSafeCombinationData.sEnterSafePanels[sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel].fCurrentSafeValue)

				PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__SAFECRACK_SUCCESS)		
				RETURN TRUE
				
			ELSE
				RESET_ENTER_SAFE_COMBINATION_MINIGAME(TRUE)
				SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_STATE(ENTER_SAFE_COMBINATION_DISPLAY_PANEL_STATE__ERROR)
				BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_SafeCombinationFailed, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, FALSE, sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel, DEFAULT, DEFAULT, sEnterSafeCombinationData.sEnterSafePanels[sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel].fCurrentSafeValue)
				
				PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__SAFECRACK_FAIL, ciIW_SUBANIM__SAFECRACK_IDLE)
				PLAY_SOUND_FRONTEND(-1, "Input_Code_Enter_Wrong", "Safe_Minigame_Sounds")
				PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_MINIGAME | YOU LOSE!", "Safe: ", sEnterSafeCombinationData.sEnterSafePanels[iSelected].iCorrectSafeValue, " doesnt match ", ROUND(sEnterSafeCombinationData.sEnterSafePanels[iSelected].fCurrentSafeValue))
			ENDIF
		ELSE
			// This isn't the last panel - just move on to the next one
			iSelected += 1
			SET_ENTER_SAFE_COMBINATION_CURRENT_PANEL(iSelected)
			
			PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_MINIGAME | Correct.", "Safe: ", sEnterSafeCombinationData.sEnterSafePanels[iSelected].iCorrectSafeValue)
		ENDIF
			
	ENDIF
	
	// Share progress occasionally
	IF NOT HAS_NET_TIMER_STARTED(sEnterSafeCombinationData.stEnterSafeCombinationProgressShareCooldownTimer)
	OR HAS_NET_TIMER_EXPIRED(sEnterSafeCombinationData.stEnterSafeCombinationProgressShareCooldownTimer, ciENTER_SAFE_COMBINATION_PROGRESS_SHARE_COOLDOWN_LENGTH)
		IF sEnterSafeCombinationData.bProgressHasChangedSinceLastShareEvent
			// The timer has expired and progress has changed - send it to the other players!
			BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_ShareSafeCombinationProgress, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, FALSE, sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel, DEFAULT, DEFAULT, sEnterSafeCombinationData.sEnterSafePanels[sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel].fCurrentSafeValue)
			REINIT_NET_TIMER(sEnterSafeCombinationData.stEnterSafeCombinationProgressShareCooldownTimer)
			sEnterSafeCombinationData.bProgressHasChangedSinceLastShareEvent = FALSE
		ELSE
			// Wait for progress to change!
		ENDIF
	ENDIF
	
	#IF IS_DEBUG_BUILD
	IF IS_BIT_SET(MC_playerBD[iPartToUse].iClientBitSet, PBBOOL_PRESSED_J)
		BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_SafeCombinationSuccess, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, FALSE, sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel, DEFAULT, DEFAULT, sEnterSafeCombinationData.sEnterSafePanels[sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel].fCurrentSafeValue)
		PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__SAFECRACK_SUCCESS)
		RETURN TRUE
	ENDIF
	#ENDIF
	
	RETURN FALSE
ENDFUNC

PROC PROCESS_ENTER_SAFE_COMBINATION_RENDER_TARGET_INITIALISATION(OBJECT_INDEX oiMinigameObj)
	IF NOT IS_NAMED_RENDERTARGET_REGISTERED("safe_01a")
		PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_RENDER_TARGET | Registering safe_01a...")
		
		IF REGISTER_NAMED_RENDERTARGET("safe_01a")
			PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_RENDER_TARGET | Registered safe_01a!")
		ENDIF
	ELSE
		
		PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_RENDER_TARGET | Linking render target...")
		LINK_NAMED_RENDERTARGET(GET_ENTITY_MODEL(oiMinigameObj))
		
		IF NOT IS_NAMED_RENDERTARGET_LINKED(GET_ENTITY_MODEL(oiMinigameObj))
			
		ELSE
			sEnterSafeCombinationData.iSafeRenderTargetID = GET_NAMED_RENDERTARGET_RENDER_ID("safe_01a")
			//SET_SCALEFORM_MOVIE_TO_USE_LARGE_RT(sEnterSafeCombinationData.siEnterSafeCombinationScaleformIndex, TRUE)
			PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_RENDER_TARGET | Setting sEnterSafeCombinationData.iSafeRenderTargetID to ", sEnterSafeCombinationData.iSafeRenderTargetID)
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_ENTER_SAFE_COMBINATION_RENDER_TARGET(OBJECT_INDEX oiMinigameObj)
	
	IF sEnterSafeCombinationData.iSafeRenderTargetID = -1
		PROCESS_ENTER_SAFE_COMBINATION_RENDER_TARGET_INITIALISATION(oiMinigameObj)
		EXIT
	ENDIF
	
	IF HAS_NET_TIMER_STARTED(sEnterSafeCombinationData.stEnterSafeCombinationFailScreenTimer)
		IF HAS_NET_TIMER_EXPIRED(sEnterSafeCombinationData.stEnterSafeCombinationFailScreenTimer, ciENTER_SAFE_COMBINATION_FAIL_SCREEN_LENGTH)
			PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_RENDER_TARGET | stEnterSafeCombinationFailScreenTimer expired! Returning to normal now")
			SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_STATE(ENTER_SAFE_COMBINATION_DISPLAY_PANEL_STATE__NORMAL)
			RESET_NET_TIMER(sEnterSafeCombinationData.stEnterSafeCombinationFailScreenTimer)
		ENDIF
	ENDIF
	
	SET_TEXT_RENDER_ID(sEnterSafeCombinationData.iSafeRenderTargetID)
	SET_SCRIPT_GFX_DRAW_ORDER(GFX_ORDER_AFTER_HUD)
	SET_SCRIPT_GFX_DRAW_BEHIND_PAUSEMENU(TRUE)
	DRAW_SCALEFORM_MOVIE(sEnterSafeCombinationData.siEnterSafeCombinationScaleformIndex, 0.205, 0.170, 0.4, 0.4, 255, 255, 255, 255)
	SET_TEXT_RENDER_ID(GET_DEFAULT_SCRIPT_RENDERTARGET_RENDER_ID())
ENDPROC

FUNC BOOL PROCESS_ENTER_SAFE_COMBINATION_MINIGAME(INT iObj, OBJECT_INDEX oiMinigameObj)
	
	INTERACT_WITH_PARAMS sInteractWithParams
	FILL_INTERACT_WITH_PARAMS_FROM_OBJECTIVE_OBJECT(sInteractWithParams,iObj, oiMinigameObj)
	sInteractWithParams.iInteractWith_AnimPreset = ciINTERACT_WITH_PRESET__ENTER_SAFE_COMBINATION_MINIGAME	
	SET_BIT(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsBackgroundAnim)	
	
	SWITCH eEnterSafeCombinationStage
		CASE ENTER_SAFE_COMBINATION_STAGE__WAITING_TO_START
			IF IS_PLAYER_CLOSE_ENOUGH_TO_INTERACT_WITH_OBJECT(sInteractWithParams, GET_ENTITY_COORDS(oiMinigameObj))			
			AND MC_playerBD[iLocalPart].iObjHacked = -1
			AND MC_serverBD.iObjHackPart[iObj] = -1	
				IF IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON(TRUE)
					PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_MINIGAME | Blocked by IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON!")
					
				ELSE
					IF IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_CONTEXT)
						SET_OBJECT_HACKING(iObj)
						SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__INIT)
						PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_MINIGAME | Starting minigame!")
					ELSE
						DISPLAY_HELP_TEXT_THIS_FRAME("ESCMB_PROMPT", TRUE)
					ENDIF
				ENDIF
			ENDIF
		BREAK
		
		CASE ENTER_SAFE_COMBINATION_STAGE__INIT
			IF INIT_ENTER_SAFE_COMBINATION_MINIGAME(oiMinigameObj)				
				SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__STARTING)
				SET_BIT(iLocalBoolCheck34, LBOOL34_ENTER_SAFE_COMBINATION_MINIGAME__STARTED) 
			ENDIF
		
		BREAK

		CASE ENTER_SAFE_COMBINATION_STAGE__STARTING
		
			IF NOT REQUEST_SCRIPT_AUDIO_BANK("DLC_HEI4/DLCHEI4_GENERIC_01")
				PRINTLN("[SafeCombination] Loading audio bank!")
				RETURN FALSE
			ENDIF
			
			// Play Interact-With until the enter anim has completed
			IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_LOOPING_ANIMATION
				PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__SAFECRACK_IDLE)
				
				SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_STATE(ENTER_SAFE_COMBINATION_DISPLAY_PANEL_STATE__NORMAL)
				SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__RUNNING)
				SET_BIT(iLocalBoolCheck34, LBOOL34_ENTER_SAFE_COMBINATION_MINIGAME__ONGOING) 	
			ENDIF
			
			PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
		BREAK
		
		CASE ENTER_SAFE_COMBINATION_STAGE__RUNNING			
			SHOW_MINIGAME_CONTROLS_HELPTEXT("ESCMB_HELP", "ESCMB_HELP_MK", iObj, TRUE)
			
			SUPPRESS_PLAYER_HUD_WHILE_IN_MINIGAME()
			
			IF MANAGE_ENTER_SAFE_COMBINATION_MINIGAME(sInteractWithParams)
				//- Retrieve goods from inside safe
				SET_ENTER_SAFE_COMBINATION_MINIGAME_DISPLAY_STATE(ENTER_SAFE_COMBINATION_DISPLAY_PANEL_STATE__OPEN)
				SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__OPEN_SAFE)
			ENDIF			
			
			// Exit early					
			IF HAS_PLAYER_PRESSED_BACK_OUT_BUTTON()
			
				RESET_SAFE_COMBINATION_PANEL(sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel) // Resets it to display two dashes
				SET_ENTER_SAFE_COMBINATION_CURRENT_PANEL(sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel - 1)
				PRINTLN("[SafeCombination] Going back to panel ", sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel)
				
				IF sEnterSafeCombinationData.iCurrentlySelectedDisplayPanel < 0
					sEnterSafeCombinationData.bBackedOutSafeMinigameEarly = TRUE
					PRINTLN("[SafeCombination] Exiting the minigame early! Setting bBackedOutSafeMinigameEarly")
					
					RESET_ENTER_SAFE_COMBINATION_MINIGAME()
					SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__EXIT)
					PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__SAFECRACK_EXIT)
					PLAY_SOUND_FRONTEND(-1, "Input_Code_Enter_Correct", "Safe_Minigame_Sounds")
					
				ELSE
					SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__RUNNING)
					
				ENDIF
			ENDIF
			
			//Debug commands
			#IF IS_DEBUG_BUILD
				IF IS_DEBUG_KEY_JUST_PRESSED(KEY_V, KEYBOARD_MODIFIER_SHIFT, "")
				OR bEnterSafeCombinationDebug
					//- Display the code needed to be entered
					IF bEnterSafeCombinationDebug
						TEXT_LABEL_63 tlVisualDebug
						tlVisualDebug = "Correct Values: "
						tlVisualDebug += sEnterSafeCombinationData.sEnterSafePanels[0].iCorrectSafeValue
						tlVisualDebug += "|"
						tlVisualDebug += sEnterSafeCombinationData.sEnterSafePanels[1].iCorrectSafeValue
						tlVisualDebug += "|"
						tlVisualDebug += sEnterSafeCombinationData.sEnterSafePanels[2].iCorrectSafeValue
						DRAW_DEBUG_TEXT_2D(tlVisualDebug, (<<0.25, 0.85, 0.5>>), 255, 255, 255, 255)
						
					ELSE
						BEGIN_TEXT_COMMAND_PRINT("ESCMB_CODE")	   
						    ADD_TEXT_COMPONENT_INTEGER(sEnterSafeCombinationData.sEnterSafePanels[0].iCorrectSafeValue)
							ADD_TEXT_COMPONENT_INTEGER(sEnterSafeCombinationData.sEnterSafePanels[1].iCorrectSafeValue)
							ADD_TEXT_COMPONENT_INTEGER(sEnterSafeCombinationData.sEnterSafePanels[2].iCorrectSafeValue)		
						END_TEXT_COMMAND_PRINT(DEFAULT_GOD_TEXT_TIME, FALSE)
					ENDIF
				ENDIF
			#ENDIF
			
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				// This should never happen! Bailing out
				sEnterSafeCombinationData.bBackedOutSafeMinigameEarly = TRUE
				PRINTLN("[SafeCombination] Interact-With ended early! Setting bBackedOutSafeMinigameEarly and heading to cleanup state")
				SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__CLEANUP)
			ENDIF
		BREAK
		
		CASE ENTER_SAFE_COMBINATION_STAGE__OPEN_SAFE
			
			IF NOT IS_BIT_SET(iLocalBoolCheck34, LBOOL34_ENTER_SAFE_COMBINATION_MINIGAME__PASSED)
				IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectToPickUpAfterMinigame > -1
					SET_OBJECT_TO_BE_PICKED_UP_ASAP(g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectToPickUpAfterMinigame) // Set it to be picked up early so we've got it by the time the anim ends
				ENDIF
				
				SET_BIT(iLocalBoolCheck34, LBOOL34_ENTER_SAFE_COMBINATION_MINIGAME__PASSED) 
			ENDIF
			
			SET_BIT(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__StopLoopingASAP)
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				START_MODEL_SWAP(HASH("EnterSafeCombinationSafe"))
				SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__CLEANUP)				
			ENDIF
		BREAK
		
		CASE ENTER_SAFE_COMBINATION_STAGE__FAIL
			// Wait for the anim to finish then clean up
			SET_BIT(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__StopLoopingASAP)
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__CLEANUP)	
			ENDIF
		BREAK
		
		CASE ENTER_SAFE_COMBINATION_STAGE__EXIT
			// Wait for the anim to finish then clean up
			SET_BIT(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__StopLoopingASAP)
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__CLEANUP)	
			ENDIF
		BREAK
		
		CASE ENTER_SAFE_COMBINATION_STAGE__CLEANUP		
			IF CLEANUP_ENTER_SAFE_COMBINATION_MINIGAME(FALSE, oiMinigameObj)			
				IF NOT sEnterSafeCombinationData.bBackedOutSafeMinigameEarly
					PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_MINIGAME | Completing minigame!")
					SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__CLEANED_UP)
					RETURN TRUE
				ELSE
					PRINTLN("[SafeCombination] PROCESS_ENTER_SAFE_COMBINATION_MINIGAME | Resetting safe minigame state due to bBackedOutSafeMinigameEarly!")
					SET_ENTER_SAFE_COMBINATION_STAGE(ENTER_SAFE_COMBINATION_STAGE__WAITING_TO_START)
				ENDIF
			ENDIF
		BREAK
		
		CASE ENTER_SAFE_COMBINATION_STAGE__CLEANED_UP
			// Completed & cleaned up
		BREAK
	ENDSWITCH
	
	IF HAS_ENTER_SAFE_COMBINATION_SCALEFORM_LOADED()
		PROCESS_ENTER_SAFE_COMBINATION_RENDER_TARGET(oiMinigameObj)
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Glass Cutting ------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions related to the "Glass Cutting" minigame.  -----------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

FUNC OBJECT_INDEX GET_GLASS_CUTTER_OBJECT()
	IF NOT NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(sGlassCuttingData.niPlacedGlassCutter)
		RETURN NULL
	ENDIF
	
	OBJECT_INDEX objGlassCutter = NET_TO_OBJ(sGlassCuttingData.niPlacedGlassCutter)
	RETURN objGlassCutter
ENDFUNC

DEBUGONLY FUNC STRING GET_GLASS_CUTTING_STAGE_NAME(GLASS_CUTTING_STAGE eStage)
	SWITCH eStage
		CASE GLASS_CUTTING_STAGE__WAITING_TO_START 	RETURN "WAITING_TO_START"
		CASE GLASS_CUTTING_STAGE__INIT				RETURN "INIT"
		CASE GLASS_CUTTING_STAGE__RUNNING			RETURN "RUNNING"
		CASE GLASS_CUTTING_STAGE__EXIT				RETURN "EXIT"
		CASE GLASS_CUTTING_STAGE__SUCCESS 			RETURN "SUCCESS"
		CASE GLASS_CUTTING_STAGE__CLEANUP 			RETURN "CLEANUP"
	ENDSWITCH
	RETURN ""
ENDFUNC

PROC SET_GLASS_CUTTING_STAGE(GLASS_CUTTING_STAGE eNewStage)
	IF eGlassCuttingStage = eNewStage
		EXIT
	ENDIF
	   
	PRINTLN("[GlassCutting] SET_GLASS_CUTTING_STAGE - From: ", GET_GLASS_CUTTING_STAGE_NAME(eGlassCuttingStage), " to: ", GET_GLASS_CUTTING_STAGE_NAME(eNewStage))
	eGlassCuttingStage = eNewStage
ENDPROC

PROC CLEANUP_GLASS_CUTTING_MINIGAME(OBJECT_INDEX oiMinigameObj)
	PRINTLN("[GlassCutting] CLEANUP_GLASS_CUTTING_MINIGAME - Cleaning up minigame!")
	FREEZE_ENTITY_POSITION(oiMinigameObj, TRUE)
	
	CLEAR_OBJECT_HACKING()
	
	sGlassCuttingData.fGlassCuttingHeat = 0.0
	
	CLEANUP_GLASS_CUTTING_MINIGAME_ASSETS(FALSE)
	SET_GLASS_CUTTING_STAGE(GLASS_CUTTING_STAGE__WAITING_TO_START)
	
	IF NOT IS_BIT_SET(g_FMMC_STRUCT.iIPLOptions, IPL_ISLAND)
		// We loaded this audio bank during the minigame as opposed to it being loaded by default at the start of the mission - clean it up now
		RELEASE_NAMED_SCRIPT_AUDIO_BANK("DLC_HEI4/DLCHEI4_GENERIC_01")
	ENDIF
	
ENDPROC

PROC PROCESS_GLASS_CUTTING_STAGE_WAITING_TO_START(INT iObj, OBJECT_INDEX oiMinigameObj, INTERACT_WITH_PARAMS &sInteractWithParams)

	IF MC_playerBD[iLocalPart].iObjHacked != -1
		EXIT
	ENDIF
	
	IF MC_serverBD.iObjHackPart[iObj] != -1
		// Someone else is hacking this!
		EXIT
	ENDIF
	
	IF NOT IS_PLAYER_CLOSE_ENOUGH_TO_INTERACT_WITH_OBJECT(sInteractWithParams, GET_ENTITY_COORDS(oiMinigameObj))	
		EXIT
	ENDIF
	
	IF IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON(TRUE)
		PRINTLN("[Objects][Object ", iObj, "][GlassCutting] PROCESS_GLASS_CUTTING_STAGE_WAITING_TO_START - Blocked by IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON!")
		EXIT
	ENDIF
	
	IF IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_CONTEXT)
		SET_OBJECT_HACKING(iObj)
		
		IF IS_BIT_SET(sGlassCuttingData.iBitset, ciGLASS_CUTTING_BITSET__STARTED)
			PRINTLN("[Objects][Object ", iObj, "][GlassCutting] PROCESS_GLASS_CUTTING_STAGE_WAITING_TO_START - Starting minigame (again)!")
			PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__GLASSCUT_ENTER_ALT, ciIW_SUBANIM__GLASSCUT_IDLE)
		ELSE
			PRINTLN("[Objects][Object ", iObj, "][GlassCutting] PROCESS_GLASS_CUTTING_STAGE_WAITING_TO_START - Starting minigame!")
			SET_BIT(sGlassCuttingData.iBitset, ciGLASS_CUTTING_BITSET__STARTED)
			PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__GLASSCUT_ENTER, ciIW_SUBANIM__GLASSCUT_IDLE)
		ENDIF
		
		SET_GLASS_CUTTING_STAGE(GLASS_CUTTING_STAGE__INIT)
	ELSE
		DISPLAY_HELP_TEXT_THIS_FRAME("CUTG_PROMPT", TRUE)
	ENDIF
	
ENDPROC

PROC PROCESS_GLASS_CUTTING_MINIGAME_PTFX(FLOAT fDrillPower, OBJECT_INDEX oiMinigameObj)
	
	IF NOT NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(sGlassCuttingData.niPlacedGlassCutter)
		EXIT
	ENDIF
	
	VECTOR vPTFXPos = <<0.005, -0.350, 1.290>>
	VECTOR vPTFXRot = <<0,0,0>>
	BOOL bReadyToCreatePTFX = (sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__GLASSCUT_CUTTING)
	
	#IF IS_DEBUG_BUILD
	IF bGlassCuttingMinigameDebug
		IF IS_KEYBOARD_KEY_JUST_PRESSED(KEY_NUMPAD1)
		OR HAS_RAG_PLACEMENT_VECTOR_CHANGED()
		OR HAS_RAG_ROTATION_VECTOR_CHANGED()
			STOP_PARTICLE_FX_LOOPED(sGlassCuttingData.ptCutPTFX)
			STOP_PARTICLE_FX_LOOPED(sGlassCuttingData.ptOverheatPTFX)
		ENDIF
	ENDIF
	#ENDIF
		
	// Cut PTFX
	IF DOES_PARTICLE_FX_LOOPED_EXIST(sGlassCuttingData.ptCutPTFX)
		SET_PARTICLE_FX_LOOPED_EVOLUTION(sGlassCuttingData.ptCutPTFX, "power", fDrillPower)
	ELSE
		IF bReadyToCreatePTFX
			USE_PARTICLE_FX_ASSET("scr_ih_fin")
			sGlassCuttingData.ptCutPTFX = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_ih_fin_glass_cutter_cut", oiMinigameObj, vPTFXPos, vPTFXRot)
			SET_PARTICLE_FX_LOOPED_EVOLUTION(sGlassCuttingData.ptCutPTFX, "power", 0.0)
		ENDIF
	ENDIF
	
	// Overheat PTFX
	IF DOES_PARTICLE_FX_LOOPED_EXIST(sGlassCuttingData.ptOverheatPTFX)
		SET_PARTICLE_FX_LOOPED_EVOLUTION(sGlassCuttingData.ptOverheatPTFX, "heat", sGlassCuttingData.fGlassCuttingHeat * 0.01)
	ELSE
		IF bReadyToCreatePTFX
			USE_PARTICLE_FX_ASSET("scr_ih_fin")
			sGlassCuttingData.ptOverheatPTFX = START_NETWORKED_PARTICLE_FX_LOOPED_ON_ENTITY("scr_ih_fin_glass_cutter_overheat", oiMinigameObj, vPTFXPos, vPTFXRot)
			SET_PARTICLE_FX_LOOPED_EVOLUTION(sGlassCuttingData.ptOverheatPTFX, "heat", 0.0)
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_GLASS_CUTTING_TIMECYCLE_MODIFIER()
	IF eGlassCuttingStage = GLASS_CUTTING_STAGE__RUNNING
		SET_TIMECYCLE_MODIFIER_STRENGTH(sGlassCuttingData.fGlassCuttingHeat * 0.01)
	ENDIF
ENDPROC

PROC PROCESS_GLASS_CUTTING_STAGE_RUNNING(INTERACT_WITH_PARAMS &sInteractWithParams, INT iObj)
	
	FLOAT fTriggerDeadZone = 0.033
	FLOAT fControl = GET_DISABLED_CONTROL_NORMAL(FRONTEND_CONTROL, INPUT_FRONTEND_RT)
	FLOAT fDrillPower = 0.0
	HUD_COLOURS hcBarColour = HUD_COLOUR_BLUELIGHT
	INT iBarFlashingTime = 0
	
	fDrillPower = CLAMP(fControl, 0.0, 1.0)
	
	BOOL bDrillingThisFrame = fDrillPower > fTriggerDeadZone
	BOOL bPlayerCanChangeState = sInteractWithVars.eInteractWith_CurrentState != IW_STATE_STARTING_ANIMATION
	
	#IF IS_DEBUG_BUILD
	IF bGlassCuttingMinigameDebug
		TEXT_LABEL_63 tlVisualDebug = "fDrillPower: "
		tlVisualDebug += FLOAT_TO_STRING(fDrillPower)
		DRAW_DEBUG_TEXT_2D(tlVisualDebug, (<<0.35, 0.35, 0.5>>), 255, 255, 255, 255)
		tlVisualDebug = "fControl: "
		tlVisualDebug += FLOAT_TO_STRING(fControl)
		DRAW_DEBUG_TEXT_2D(tlVisualDebug, (<<0.35, 0.4, 0.5>>), 255, 255, 255, 255)
		
		tlVisualDebug = "Hold Numpad5 to progress"
		DRAW_DEBUG_TEXT_2D(tlVisualDebug, (<<0.35, 0.5, 0.5>>), 255, 255, 255, 255)
		IF IS_KEYBOARD_KEY_PRESSED(KEY_NUMPAD5)
			sGlassCuttingData.fGlassCuttingProgress += 55 * GET_FRAME_TIME()
		ENDIF
	ENDIF
	#ENDIF
	
	// Load the PTFX asset - done here so that other players don't have to unload it themselves as well
	REQUEST_NAMED_PTFX_ASSET("scr_ih_fin")
	IF NOT HAS_NAMED_PTFX_ASSET_LOADED("scr_ih_fin")
		// Waiting for PTFX to load
		PRINTLN("[GlassCutting] Loading scr_ih_fin...")
		EXIT
	ENDIF
	
	// Core state machine based on the current Interact-With subanim
	SWITCH sInteractWithVars.iInteractWith_SubAnimPreset
		CASE ciIW_SUBANIM__GLASSCUT_IDLE
			IF bDrillingThisFrame
			AND bPlayerCanChangeState
				PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__GLASSCUT_CUTTING)
			ENDIF
		BREAK
		
		CASE ciIW_SUBANIM__GLASSCUT_CUTTING
			IF NOT bDrillingThisFrame
			AND bPlayerCanChangeState
				PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__GLASSCUT_IDLE)
			ELSE
				// Adding Progress
				FLOAT fProgressToAdd
				fProgressToAdd = cfGLASS_CUTTING_PROGRESS_BASE_SPEED
				IF HAS_NET_TIMER_STARTED(sGlassCuttingData.stDrillingTimer)  // Make it progress faster based on how long the trigger has been held
					fProgressToAdd += CLAMP(GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sGlassCuttingData.stDrillingTimer) * fDrillPower * cfGLASS_CUTTING_PROGRESS_SPEED_TIME_HELD_MULTIPLIER, 0.0, cfGLASS_CUTTING_PROGRESS_SPEED_TIME_HELD_MAX)
				ENDIF
				
				fProgressToAdd *= (fDrillPower * cfGLASS_CUTTING_PROGRESS_SPEED_TRIGGER_MULTIPLIER)
				sGlassCuttingData.fGlassCuttingProgress += fProgressToAdd * GET_FRAME_TIME()
				
				// Adding Heat
				FLOAT fHeatToAdd
				fHeatToAdd = cfGLASS_CUTTING_HEAT_BUILDUP_BASE_SPEED // Make it heat up faster based on how much the player is pushing the drill
				fHeatToAdd += sGlassCuttingData.fGlassCuttingHeat * cfGLASS_CUTTING_HEAT_BUILDUP_HEAT_MULTIPLIER // Make it heat up faster based on how hot it already is
				IF HAS_NET_TIMER_STARTED(sGlassCuttingData.stDrillingTimer) // Make it heat up faster based on how long the trigger has been held
					fHeatToAdd += CLAMP(GET_NET_TIMER_DIFFERENCE_WITH_CURRENT_TIME(sGlassCuttingData.stDrillingTimer) * fDrillPower * cfGLASS_CUTTING_HEAT_BUILDUP_BASE_SPEED_TIME_HELD_MULTIPLIER, 0.0, cfGLASS_CUTTING_HEAT_BUILDUP_BASE_SPEED_TIME_HELD_MAX)
				ENDIF
				
				fHeatToAdd *= (fDrillPower * cfGLASS_CUTTING_HEAT_BUILDUP_TRIGGER_MULTIPLIER)
				fHeatToAdd = CLAMP(fHeatToAdd, cfGLASS_CUTTING_HEAT_BUILDUP_SPEED_MIN, cfGLASS_CUTTING_HEAT_BUILDUP_SPEED_MAX)
				sGlassCuttingData.fGlassCuttingHeat += fHeatToAdd * GET_FRAME_TIME()
			ENDIF
		BREAK
		
		CASE ciIW_SUBANIM__GLASSCUT_OVERHEAT
			// Just wait for the anim to end
			fDrillPower = 0.0
			bDrillingThisFrame = FALSE
			sInteractWithParams.iInteractWith_AltAnimSet = GET_RANDOM_INT_IN_RANGE(0, 3) // Set the alt anim set to be random here so that whatever frame the anim starts it'll be using a random one
		BREAK
		
	ENDSWITCH
	
	// Losing Heat & Drilling Timer
	IF NOT bDrillingThisFrame
		RESET_NET_TIMER(sGlassCuttingData.stDrillingTimer)
		FLOAT fHeatToLose = cfGLASS_CUTTING_HEAT_COOLDOWN_SPEED + (sGlassCuttingData.fGlassCuttingHeat * cfGLASS_CUTTING_HEAT_COOLDOWN_SPEED_CURRENT_HEAT_MULTIPLIER) // Make it cool down a bit quicker the hotter it is
		fHeatToLose = CLAMP(fHeatToLose, cfGLASS_CUTTING_HEAT_COOLDOWN_SPEED, cfGLASS_CUTTING_HEAT_COOLDOWN_SPEED_MAX)
		
		IF sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__GLASSCUT_OVERHEAT
			fHeatToLose *= cfGLASS_CUTTING_HEAT_COOLDOWN_SPEED_OVERHEATED_MULTIPLIER
		ENDIF
		
		sGlassCuttingData.fGlassCuttingHeat -= fHeatToLose * GET_FRAME_TIME() // Cool down the bar over time
	ELSE
		IF NOT HAS_NET_TIMER_STARTED(sGlassCuttingData.stDrillingTimer)
			REINIT_NET_TIMER(sGlassCuttingData.stDrillingTimer)
		ENDIF
	ENDIF
	
	sGlassCuttingData.fGlassCuttingHeat = CLAMP(sGlassCuttingData.fGlassCuttingHeat, 0.0, 100.0)
	
	IF sGlassCuttingData.fGlassCuttingHeat > 75.0
		hcBarColour = HUD_COLOUR_RED
	ENDIF
	
	IF sGlassCuttingData.fGlassCuttingHeat >= 100.0
		// Overheated!
		PRINTLN("[GlassCutting] PROCESS_GLASS_CUTTING_STAGE_RUNNING | Player overheated!")
		PLAY_SOUND_FROM_ENTITY(-1, "Overheated", LocalPlayerPed, "DLC_H4_anims_glass_cutter_Sounds", TRUE, 50)
		
		sInteractWithParams.iInteractWith_AltAnimSet = GET_RANDOM_INT_IN_RANGE(0, 3)
		PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__GLASSCUT_OVERHEAT, ciIW_SUBANIM__GLASSCUT_IDLE)
	ENDIF
	
	// Progress
	IF sGlassCuttingData.fGlassCuttingProgress >= 100.0
	#IF IS_DEBUG_BUILD
	OR IS_BIT_SET(MC_playerBD[iPartToUse].iClientBitSet, PBBOOL_PRESSED_J)
	#ENDIF
		// Player has succeeded!
		PRINTLN("[GlassCutting] PROCESS_GLASS_CUTTING_STAGE_RUNNING | Player succeeded!")
		PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__GLASSCUT_SUCCESS)
	 	START_MODEL_SWAP(HASH("GlassCuttingBox"))
		fDrillPower = 0.0
		sGlassCuttingData.fGlassCuttingHeat = 0.0
		SET_BIT(iLocalBoolCheck34, LBOOL34_GLASS_CUTTING_MINIGAME__PASSED)
		SET_GLASS_CUTTING_STAGE(GLASS_CUTTING_STAGE__SUCCESS)
		
		CLEANUP_GLASS_CUTTING_MINIGAME_PTFX(TRUE)
		SET_TRANSITION_OUT_OF_TIMECYCLE_MODIFIER(2.0)
	ENDIF
	
	// HUD
	SHOW_MINIGAME_CONTROLS_HELPTEXT("GLCMB_HELP", "GLCMB_HELP_MK", iObj, TRUE)
	DRAW_GENERIC_METER(ROUND(sGlassCuttingData.fGlassCuttingHeat), 100, "CUTG_HEAT", hcBarColour, iBarFlashingTime, HUDORDER_TENTHBOTTOM)
	#IF IS_DEBUG_BUILD
	IF bGlassCuttingMinigameDebug
		DRAW_GENERIC_METER(ROUND(sGlassCuttingData.fGlassCuttingProgress), 100, "CUTG_PROG", HUD_COLOUR_GREEN, iBarFlashingTime, HUDORDER_TOP)
	ENDIF
	#ENDIF
	
	// Early Exit
	IF HAS_PLAYER_PRESSED_BACK_OUT_BUTTON()	
		SET_GLASS_CUTTING_STAGE(GLASS_CUTTING_STAGE__EXIT)
		SET_TRANSITION_OUT_OF_TIMECYCLE_MODIFIER(2.0)
		PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__GLASSCUT_EXIT)
	ENDIF
	
	// Interact-With
	IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
		SET_GLASS_CUTTING_STAGE(GLASS_CUTTING_STAGE__CLEANUP)
	ENDIF
	
	// PTFX
	IF eGlassCuttingStage = GLASS_CUTTING_STAGE__RUNNING // Don't recreate the PTFX here if we've just now moved on to another state
		PROCESS_GLASS_CUTTING_MINIGAME_PTFX(fDrillPower, sInteractWithParams.oiInteractWithEntity)
	ENDIF
	
	// Timecycle Mod
	PROCESS_GLASS_CUTTING_TIMECYCLE_MODIFIER()
	
ENDPROC

PROC PROCESS_GLASS_CUTTING_MINIGAME_AUDIO()
	
	IF NOT NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(sGlassCuttingData.niPlacedGlassCutter)
		EXIT
	ENDIF
	
	IF eGlassCuttingStage = GLASS_CUTTING_STAGE__WAITING_TO_START
		STOP_GLASS_CUTTING_LOOPING_CUT_SOUND()
		EXIT
	ENDIF
	
	IF NOT REQUEST_SCRIPT_AUDIO_BANK("DLC_HEI4/DLCHEI4_GENERIC_01")
		PRINTLN("[GlassCutting] Loading audio bank!")
		EXIT
	ENDIF
	
	OBJECT_INDEX objGlassCutter = GET_GLASS_CUTTER_OBJECT()
	
	IF sGlassCuttingData.iGlassCutting_HeatLoopSoundID = -1
		sGlassCuttingData.iGlassCutting_HeatLoopSoundID = GET_SOUND_ID()
		PLAY_SOUND_FROM_ENTITY(sGlassCuttingData.iGlassCutting_HeatLoopSoundID, "Overheat_Loop", objGlassCutter, "DLC_H4_anims_glass_cutter_Sounds", TRUE, 80)
		SET_VARIABLE_ON_SOUND(sGlassCuttingData.iGlassCutting_HeatLoopSoundID, "HeatAmount", 0.0)
	ELSE
		SET_VARIABLE_ON_SOUND(sGlassCuttingData.iGlassCutting_HeatLoopSoundID, "HeatAmount", sGlassCuttingData.fGlassCuttingHeat * 0.01)
	ENDIF
		
	IF eGlassCuttingStage = GLASS_CUTTING_STAGE__RUNNING
	AND sInteractWithVars.iInteractWith_SubAnimPreset = ciIW_SUBANIM__GLASSCUT_CUTTING
		IF sGlassCuttingData.iGlassCutting_CuttingLoopSoundID = -1
			sGlassCuttingData.iGlassCutting_CuttingLoopSoundID = GET_SOUND_ID()
			PLAY_SOUND_FROM_ENTITY(sGlassCuttingData.iGlassCutting_CuttingLoopSoundID, "StartCutting", objGlassCutter, "DLC_H4_anims_glass_cutter_Sounds", TRUE, 80)
		ENDIF
	ELSE
		STOP_GLASS_CUTTING_LOOPING_CUT_SOUND()
	ENDIF
	
ENDPROC

PROC PROCESS_GLASS_CUTTING_STAGE_INIT(OBJECT_INDEX oiMinigameObj)
	FMMC_MODEL_SWAP_CONFIG sGlassBoxSwapConfig
	sGlassBoxSwapConfig.iModelSwapHash = HASH("GlassCuttingBox")
	sGlassBoxSwapConfig.sEntityToSwapOut.eModelSwapType = MODEL_SWAP_ENTITY_TYPE__MODEL_SWAP_PROP
	sGlassBoxSwapConfig.sEntityToSwapOut.niEntityNetID = OBJ_TO_NET(oiMinigameObj)
	sGlassBoxSwapConfig.sEntityToSwapOut.mnModelSwapPropModelName = GET_ENTITY_MODEL(oiMinigameObj)
	sGlassBoxSwapConfig.sEntityToSwapIn.eModelSwapType = MODEL_SWAP_ENTITY_TYPE__MODEL_SWAP_PROP
	sGlassBoxSwapConfig.sEntityToSwapIn.mnModelSwapPropModelName = INT_TO_ENUM(MODEL_NAMES, HASH("h4_Prop_h4_Glass_Disp_01b"))
	REGISTER_MODEL_SWAP(sGlassBoxSwapConfig)
	
	SET_TIMECYCLE_MODIFIER("IslandGlassPlinthHeat")
	SET_TIMECYCLE_MODIFIER_STRENGTH(0.0)
	SET_BIT(sGlassCuttingData.iBitset, ciGLASS_CUTTING_BITSET__STARTED_TIMECYCLE_MOD)
	
	SET_GLASS_CUTTING_STAGE(GLASS_CUTTING_STAGE__RUNNING)
ENDPROC

FUNC BOOL PROCESS_GLASS_CUTTING_MINIGAME(INT iObj, OBJECT_INDEX oiMinigameObj)

	INTERACT_WITH_PARAMS sInteractWithParams
	FILL_INTERACT_WITH_PARAMS_FROM_OBJECTIVE_OBJECT(sInteractWithParams,iObj, oiMinigameObj, ciINTERACT_WITH_PRESET__GLASS_CUTTING)
	SET_BIT(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsBackgroundAnim)
	
	#IF IS_DEBUG_BUILD
	IF bGlassCuttingMinigameDebug
		TEXT_LABEL_63 tlVisualDebug = "Stage: "
		tlVisualDebug += GET_GLASS_CUTTING_STAGE_NAME(eGlassCuttingStage)
		DRAW_DEBUG_TEXT_2D(tlVisualDebug, (<<0.15, 0.75, 0.5>>), 255, 255, 255, 255)
	ENDIF
	#ENDIF

	SWITCH eGlassCuttingStage
		CASE GLASS_CUTTING_STAGE__WAITING_TO_START
			PROCESS_GLASS_CUTTING_STAGE_WAITING_TO_START(iObj, oiMinigameObj, sInteractWithParams)
		BREAK
		
		CASE GLASS_CUTTING_STAGE__INIT
			PROCESS_GLASS_CUTTING_STAGE_INIT(oiMinigameObj)
		BREAK
		
		CASE GLASS_CUTTING_STAGE__RUNNING
			SUPPRESS_PLAYER_HUD_WHILE_IN_MINIGAME()
			PROCESS_GLASS_CUTTING_STAGE_RUNNING(sInteractWithParams, iObj)
		BREAK
		
		CASE GLASS_CUTTING_STAGE__SUCCESS
			SET_BIT(sGlassCuttingData.iBitset, ciGLASS_CUTTING_BITSET__SUCCESS)
			
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				#IF FEATURE_HEIST_ISLAND
				SET_ISLAND_HEIST_INTEREST_ITEM_USED(ciContinuityTelemetry_InterestItemBS_GlassCutterUsed)
				#ENDIF
			
				SET_GLASS_CUTTING_STAGE(GLASS_CUTTING_STAGE__CLEANUP)
			ENDIF
		BREAK
		
		CASE GLASS_CUTTING_STAGE__EXIT
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_ShareGlassCutProgress, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, FALSE, ROUND(sGlassCuttingData.fGlassCuttingProgress), DEFAULT, sGlassCuttingData.niPlacedGlassCutter)
				SET_GLASS_CUTTING_STAGE(GLASS_CUTTING_STAGE__CLEANUP)
			ENDIF
		BREAK
		
		CASE GLASS_CUTTING_STAGE__CLEANUP
			CLEANUP_GLASS_CUTTING_MINIGAME(oiMinigameObj)
			
			IF IS_BIT_SET(sGlassCuttingData.iBitset, ciGLASS_CUTTING_BITSET__SUCCESS)
				PRINTLN("[Objects][Object ", iObj, "][GlassCutting] PROCESS_GLASS_CUTTING_MINIGAME - Completing minigame!")
				RETURN TRUE
			ENDIF
		BREAK
	ENDSWITCH
	
	PROCESS_GLASS_CUTTING_MINIGAME_AUDIO()

	RETURN FALSE
	
ENDFUNC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Beamhack (in vehicle)
// ##### Description: Beamhack, but in the back of a vehicle
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

DEBUGONLY FUNC STRING GET_BEAMHACK_IN_VEHICLE_STAGE_NAME(BEAMHACK_IN_VEHICLE_STAGE eStage)
	SWITCH eStage
		CASE BEAMHACK_IN_VEHICLE_STAGE__WAITING_TO_START 	RETURN "WAITING_TO_START"
		CASE BEAMHACK_IN_VEHICLE_STAGE__INIT				RETURN "INIT"
		CASE BEAMHACK_IN_VEHICLE_STAGE__RUNNING				RETURN "RUNNING"
		CASE BEAMHACK_IN_VEHICLE_STAGE__EXIT				RETURN "EXIT"
		CASE BEAMHACK_IN_VEHICLE_STAGE__SUCCESS 			RETURN "SUCCESS"
		CASE BEAMHACK_IN_VEHICLE_STAGE__FAIL 				RETURN "FAIL"
	ENDSWITCH
	RETURN ""
ENDFUNC

PROC SET_BEAMHACK_IN_VEHICLE_STAGE(BEAMHACK_IN_VEHICLE_STAGE eNewStage, INT iHackingStruct)
	IF eBeamhackInVehicleStage[iHackingStruct] = eNewStage
		EXIT
	ENDIF
	   
	PRINTLN("[Beamhack] SET_BEAMHACK_IN_VEHICLE_STAGE - From: ", GET_BEAMHACK_IN_VEHICLE_STAGE_NAME(eBeamhackInVehicleStage[iHackingStruct] ), " to: ", GET_BEAMHACK_IN_VEHICLE_STAGE_NAME(eNewStage))
	eBeamhackInVehicleStage[iHackingStruct]  = eNewStage
ENDPROC

PROC PROCESS_BEAMHACK_IN_VEHICLE_STAGE_WAITING_TO_START(FMMC_OBJECT_STATE &sObjState, INTERACT_WITH_PARAMS &sInteractWithParams, INT iHackingStruct)

	IF MC_playerBD[iLocalPart].iObjHacked != -1
		EXIT
	ENDIF
	
	IF MC_playerBD[iLocalPart].iObjHacking != -1
		EXIT
	ENDIF
	
	IF MC_serverBD.iObjHackPart[sObjState.iIndex] != -1
		// Someone else is hacking this!
		EXIT
	ENDIF
	
	IF IS_BIT_SET(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
		//Doing another beamhack
		EXIT
	ENDIF
	
	IF IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON(TRUE, FALSE)
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_WAITING_TO_START - Blocked by IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON!")
		EXIT
	ENDIF
	
	IF NOT NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(MC_serverBD_1.sFMMC_SBD.niVehicle[sInteractWithParams.iAttachedVehicleIndex])
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_WAITING_TO_START - Vehicle ", sInteractWithParams.iAttachedVehicleIndex, " does not exist.")
		EXIT
	ENDIF
	
	VEHICLE_INDEX viRequiredVeh =  NET_TO_VEH(MC_serverBD_1.sFMMC_SBD.niVehicle[sInteractWithParams.iAttachedVehicleIndex])
	IF IS_ENTITY_DEAD(viRequiredVeh)
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_WAITING_TO_START - Vehicle ", sInteractWithParams.iAttachedVehicleIndex, " is dead.")
		EXIT
	ENDIF
	
	IF NOT IS_PED_SITTING_IN_VEHICLE(LocalPlayerPed, viRequiredVeh)
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_WAITING_TO_START - Player is not in vehicle ", sInteractWithParams.iAttachedVehicleIndex)
		EXIT
	ENDIF
	
	VEHICLE_SEAT eVehSeat = GET_PED_VEHICLE_SEAT(LocalPlayerPed, viRequiredVeh)
	IF eVehSeat = VS_DRIVER
	OR eVehSeat = VS_FRONT_RIGHT
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_WAITING_TO_START - Player is in the front of vehicle ", sInteractWithParams.iAttachedVehicleIndex)
		EXIT
	ENDIF
	
	IF NOT GET_INTERACT_WITH_INFO_AND_LOAD_ANIMS(sInteractWithParams)
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_WAITING_TO_START - Loading anims")
		EXIT
	ENDIF
	
	IF IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_CONTEXT)
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_WAITING_TO_START - Starting minigame!")
		
		SET_OBJECT_HACKING(sObjState.iIndex)
		SET_BIT(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
		
		START_INTERACT_WITH(sInteractWithParams)
		PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
		SET_BEAMHACK_IN_VEHICLE_STAGE(BEAMHACK_IN_VEHICLE_STAGE__INIT, iHackingStruct)
	ELSE
		SET_BIT(iLocalBoolResetCheck1, LBOOL_RESET1_BEAMHACK_IN_VEH_VALID)
		DISPLAY_MINIGAME_PROMPT("HACK_BEAM", sObjState.iIndex)
	ENDIF
	
ENDPROC

PROC PROCESS_BEAMHACK_IN_VEHICLE_STAGE_INIT(INT iHackingStruct)
	SET_BEAMHACK_IN_VEHICLE_STAGE(BEAMHACK_IN_VEHICLE_STAGE__RUNNING, iHackingStruct)
ENDPROC

FUNC INT GET_BEAMHACK_IN_VEHICLE_REQUIRED_HACKS()
	
	IF MC_serverBD.iDifficulty = DIFF_EASY
		RETURN 1
	ELIF MC_serverBD.iDifficulty = DIFF_NORMAL
	AND MC_serverBD.iTotalNumStartingPlayers = 1
		RETURN 1
	ENDIF
	
	RETURN 2
	
ENDFUNC

PROC PROCESS_BEAMHACK_IN_VEHICLE_STAGE_RUNNING(FMMC_OBJECT_STATE &sObjState, INTERACT_WITH_PARAMS &sInteractWithParams, INT iHackingStruct)
	
	UNUSED_PARAMETER(sObjState)
	
	INT iTeam = MC_playerBD[iLocalPart].iTeam
	INT iRule = MC_serverBD_4.iCurrentHighestPriority[iTeam]
	IF iRule >= FMMC_MAX_RULES
		EXIT
	ENDIF
	
	INT iObjectiveTime = GET_OBJECTIVE_TIME_LIMIT_FOR_RULE(iTeam, iRule)
	IF iObjectiveTime != 0
		sBeamHackGameplayData.tdHackTime = MC_serverBD_3.tdObjectiveLimitTimer[iTeam]
	ENDIF
	PROCESS_BEAM_HACK_MINIGAME(sBeamHack[iHackingStruct], GET_MP_INT_CHARACTER_STAT(MP_STAT_CR_BEAMHACK), PICK_INT(iObjectiveTime != 0, iObjectiveTime, -1), GET_BEAMHACK_IN_VEHICLE_REQUIRED_HACKS())
	SUPPRESS_PLAYER_HUD_WHILE_IN_MINIGAME()
	
	IF IS_BIT_SET(sBeamHack[iHackingStruct].iBS, ciGOHACKBS_PASSED)
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_RUNNING - Hack Complete!")
		PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM____BEAMHACK_IN_VEHICLE_SUCCESS_EXIT)
		SET_BEAMHACK_IN_VEHICLE_STAGE(BEAMHACK_IN_VEHICLE_STAGE__SUCCESS, iHackingStruct)
		BEAMHACK_END_LOOPING_SOUNDS()
	ELIF IS_BIT_SET(sBeamHack[iHackingStruct].iBS, ciGOHACKBS_FAILED)
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_RUNNING - Hack Failed!")
		PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM____BEAMHACK_IN_VEHICLE_NORMAL_EXIT)
		SET_BEAMHACK_IN_VEHICLE_STAGE(BEAMHACK_IN_VEHICLE_STAGE__FAIL, iHackingStruct)
		BEAMHACK_END_LOOPING_SOUNDS()
	ELIF IS_BIT_SET(sBeamHack[iHackingStruct].iBS, ciGOHACKBS_QUIT)
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_RUNNING - Hack Quit!")
		PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM____BEAMHACK_IN_VEHICLE_NORMAL_EXIT)
		SET_BEAMHACK_IN_VEHICLE_STAGE(BEAMHACK_IN_VEHICLE_STAGE__EXIT, iHackingStruct)
		BEAMHACK_END_LOOPING_SOUNDS()
	ELIF IS_BIT_SET(sBeamHack[iHackingStruct].iBS, ciGOHACKBS_FIREWALL_HIT)
		PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM____BEAMHACK_IN_VEHICLE_ERROR_REACT, ciIW_SUBANIM____BEAMHACK_IN_VEHICLE_HACKING_LOOP)
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_IN_VEHICLE_STAGE_RUNNING - Life lost")
	ENDIF

ENDPROC

PROC CLEANUP_BEAMHACK_IN_VEHICLE(FMMC_OBJECT_STATE &sObjState, INTERACT_WITH_PARAMS &sInteractWithParams, INT iHackingStruct)
	CLEAN_UP_BEAM_HACK_MINIGAME(sBeamHack[GET_HACKING_STRUCT_INDEX_TO_USE(sObjState.iIndex, ciENTITY_TYPE_OBJECT)])
	CLEAR_BIT(iLocalBoolCheck26, LBOOL26_STARTED_BEAM_HACK)
	SET_BEAMHACK_IN_VEHICLE_STAGE(BEAMHACK_IN_VEHICLE_STAGE__WAITING_TO_START, iHackingStruct)
	CLEAR_OBJECT_HACKING()
	BAIL_INTERACT_WITH(sInteractWithParams)
ENDPROC

FUNC BOOL SHOULD_BEAMHACK_IN_VEHICLE_END_EARLY(FMMC_OBJECT_STATE &sObjState, INTERACT_WITH_PARAMS &sInteractWithParams)
	UNUSED_PARAMETER(sObjState)
	
	IF sInteractWithParams.iAttachedVehicleIndex = -1
		ASSERTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_MINIGAME_IN_VEHICLE - No vehicle set up!")
		PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_MINIGAME_IN_VEHICLE - No vehicle set up!")
		RETURN TRUE
	ENDIF
	
	IF NOT bLocalPlayerPedOk
		RETURN TRUE
	ENDIF
	
	IF NOT NETWORK_DOES_ENTITY_EXIST_WITH_NETWORK_ID(MC_serverBD_1.sFMMC_SBD.niVehicle[sInteractWithParams.iAttachedVehicleIndex])
		RETURN TRUE
	ENDIF
	
	IF IS_VEHICLE_FUCKED_MP(NET_TO_VEH(MC_serverBD_1.sFMMC_SBD.niVehicle[sInteractWithParams.iAttachedVehicleIndex]))
		RETURN TRUE
	ENDIF
	
	IF NOT IS_PED_IN_VEHICLE(LocalPlayerPed, NET_TO_VEH(MC_serverBD_1.sFMMC_SBD.niVehicle[sInteractWithParams.iAttachedVehicleIndex]))
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
	
ENDFUNC

FUNC BOOL PROCESS_BEAMHACK_MINIGAME_IN_VEHICLE(FMMC_OBJECT_STATE &sObjState)
	INTERACT_WITH_PARAMS sInteractWithParams
	FILL_INTERACT_WITH_PARAMS_FROM_OBJECTIVE_OBJECT(sInteractWithParams, sObjState.iIndex, sObjState.objIndex, ciINTERACT_WITH_PRESET__BEAMHACK_IN_VEHICLE)
	
	INT iHackingStruct = GET_HACKING_STRUCT_INDEX_TO_USE(sObjState.iIndex, ciENTITY_TYPE_OBJECT)
	
	IF SHOULD_BEAMHACK_IN_VEHICLE_END_EARLY(sObjState, sInteractWithParams)
		IF eBeamhackInVehicleStage[iHackingStruct] > BEAMHACK_IN_VEHICLE_STAGE__WAITING_TO_START
			SET_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__BailASAP)
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_MINIGAME_IN_VEHICLE - SHOULD_BEAMHACK_IN_VEHICLE_END_EARLY Interact with stopped - bailing")
				CLEANUP_BEAMHACK_IN_VEHICLE(sObjState, sInteractWithParams, iHackingStruct)
			ENDIF
		ENDIF
		RETURN FALSE
	ENDIF
	
	SWITCH eBeamhackInVehicleStage[iHackingStruct]
		CASE BEAMHACK_IN_VEHICLE_STAGE__WAITING_TO_START
			PROCESS_BEAMHACK_IN_VEHICLE_STAGE_WAITING_TO_START(sObjState, sInteractWithParams, iHackingStruct)
		BREAK
		
		CASE BEAMHACK_IN_VEHICLE_STAGE__INIT
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_MINIGAME_IN_VEHICLE - BEAMHACK_IN_VEHICLE_STAGE__INIT Interact with stopped - bailing")
				CLEANUP_BEAMHACK_IN_VEHICLE(sObjState, sInteractWithParams, iHackingStruct)
			ENDIF
			PROCESS_BEAMHACK_IN_VEHICLE_STAGE_INIT(iHackingStruct)
		BREAK
		
		CASE BEAMHACK_IN_VEHICLE_STAGE__RUNNING
			PROCESS_BEAMHACK_IN_VEHICLE_STAGE_RUNNING(sObjState, sInteractWithParams, iHackingStruct)
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_MINIGAME_IN_VEHICLE - BEAMHACK_IN_VEHICLE_STAGE__INIT Interact with stopped - bailing")
				CLEANUP_BEAMHACK_IN_VEHICLE(sObjState, sInteractWithParams, iHackingStruct)
			ENDIF
		BREAK
		
		CASE BEAMHACK_IN_VEHICLE_STAGE__EXIT
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				CLEANUP_BEAMHACK_IN_VEHICLE(sObjState, sInteractWithParams, iHackingStruct)
			ENDIF
		BREAK
		
		CASE BEAMHACK_IN_VEHICLE_STAGE__SUCCESS
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				IF NOT IS_FAKE_MULTIPLAYER_MODE_SET()
					PRINTLN("[Beamhack][Objects][Object ", sObjState.iIndex, "] PROCESS_BEAMHACK_MINIGAME_IN_VEHICLE - Incrementing MP_STAT_CR_BEAMHACK to: ", GET_MP_INT_CHARACTER_STAT(MP_STAT_CR_BEAMHACK) + 1)
					SET_MP_INT_CHARACTER_STAT(MP_STAT_CR_BEAMHACK, GET_MP_INT_CHARACTER_STAT(MP_STAT_CR_BEAMHACK) + 1)
				ENDIF
				CLEANUP_BEAMHACK_IN_VEHICLE(sObjState, sInteractWithParams, iHackingStruct)
				RETURN TRUE
			ENDIF
		BREAK
		
		CASE BEAMHACK_IN_VEHICLE_STAGE__FAIL
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				MC_playerBD[iLocalPart].iHackingFails++
				CLEANUP_BEAMHACK_IN_VEHICLE(sObjState, sInteractWithParams, iHackingStruct)
				BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_HackingFail, DEFAULT, DEFAULT, sObjState.iIndex)
			ENDIF
		BREAK
		
	ENDSWITCH
	
	RETURN FALSE
ENDFUNC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Interrogation ------------------------------------------------------------------------------------------------------------------------------------------
// ##### Description: Functions related to the "Interrogation" minigame.  -----------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

FUNC INT GET_INTERROGATION_PED_INDEX(INT iObj)
	RETURN g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectAttachmentPed
ENDFUNC

FUNC PED_INDEX GET_INTERROGATION_PED(INT iObj)
	IF GET_INTERROGATION_PED_INDEX(iObj) = -1
		ASSERTLN("[Interrogation] GET_INTERROGATION_PED | GET_INTERROGATION_PED_INDEX(", iObj, ") is -1!")
		RETURN NULL
	ENDIF
	
	RETURN GET_FMMC_ENTITY_PED(GET_INTERROGATION_PED_INDEX(iObj))
ENDFUNC

FUNC INT GET_INTERROGATION_PARTNER_PED_INDEX(INT iObj)
	IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectAttachmentPed = -1
		ASSERTLN("[Interrogation] GET_INTERROGATION_PARTNER_PED_INDEX | g_FMMC_STRUCT_ENTITIES.sPlacedObject[", iObj, "].iObjectAttachmentPed is -1!")
		RETURN -1
	ENDIF
	
	RETURN g_FMMC_STRUCT_ENTITIES.sPlacedPed[g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectAttachmentPed].iCustomAnimOptionA
ENDFUNC

FUNC PED_INDEX GET_INTERROGATION_PARTNER_PED(INT iObj)
	IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectAttachmentPed = -1
		RETURN NULL
	ENDIF
	
	RETURN GET_FMMC_ENTITY_PED(GET_INTERROGATION_PARTNER_PED_INDEX(iObj))
ENDFUNC

FUNC BOOL IS_PRE_INTIMIDATION_DIALOGUE_ONGOING(INT iObj)
	RETURN sMissionPedsLocalVars[GET_INTERROGATION_PARTNER_PED_INDEX(iObj)].ePedSyncSceneState < PED_SYNC_SCENE_STATE_PROCESS_PHASE_6
ENDFUNC

FUNC BOOL IS_INTERROGATION_MINIGAME_COMPLETE()

	IF IS_BIT_SET(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_IntimidationPassMinigameASAP)
		RETURN TRUE
	ENDIF
	
	IF sInterrogationVars.iInterrogationSubAnimProgress = ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_A
	OR sInterrogationVars.iInterrogationSubAnimProgress = ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_B
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

#IF IS_DEBUG_BUILD
FUNC STRING GET_INTERROGATION_STAGE_NAME(INTERROGATION_STAGE eStage)
	SWITCH eStage
		CASE INTERROGATION_STAGE__WAITING_TO_START 		RETURN "WAITING_TO_START"
		CASE INTERROGATION_STAGE__INIT					RETURN "INIT"
		CASE INTERROGATION_STAGE__WAITING_IN_POSITION	RETURN "WAITING_IN_POSITION"
		CASE INTERROGATION_STAGE__RUNNING				RETURN "RUNNING"
		CASE INTERROGATION_STAGE__EXIT					RETURN "EXIT"
		CASE INTERROGATION_STAGE__SUCCESS 				RETURN "SUCCESS"
		CASE INTERROGATION_STAGE__CLEANUP 				RETURN "CLEANUP"
	ENDSWITCH
	RETURN ""
ENDFUNC

FUNC STRING GET_INTERROGATION_SUBANIM_NAME(INT iSubAnim)
	SWITCH iSubAnim
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_1 				RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_1"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_ENTER			RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_2_ENTER"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_1			RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_1"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_2			RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_2"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_3			RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_3"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_ENTER			RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_3_ENTER"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_1			RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_1"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_2			RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_2"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_3			RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_3"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_4			RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_4"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_A		RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_A"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_B		RETURN "ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_B"
	ENDSWITCH
	
	RETURN ""
ENDFUNC
#ENDIF

PROC SET_INTERROGATION_STAGE(INTERROGATION_STAGE eNewStage)
	IF eInterrogationStage = eNewStage
		EXIT
	ENDIF
	   
	PRINTLN("[Interrogation] SET_INTERROGATION_STAGE - From: ", GET_INTERROGATION_STAGE_NAME(eInterrogationStage), " to: ", GET_INTERROGATION_STAGE_NAME(eNewStage))
	eInterrogationStage = eNewStage
ENDPROC

PROC SET_INTERROGATION_PROGRESS(INT iProgress, BOOL bSendEvent = FALSE)
	IF sInterrogationVars.iInterrogationSubAnimProgress = iProgress
		EXIT
	ENDIF
	   
	PRINTLN("[Interrogation] SET_INTERROGATION_PROGRESS | From ", GET_INTERROGATION_SUBANIM_NAME(sInterrogationVars.iInterrogationSubAnimProgress), " to ", GET_INTERROGATION_SUBANIM_NAME(iProgress))
	sInterrogationVars.iInterrogationSubAnimProgress = iProgress
	
	IF bSendEvent
		BROADCAST_FMMC_EVENT_FOR_INSTANCED_CONTENT(iLocalPart, g_ciInstancedcontentEventType_ShareInterrogationProgress, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, FALSE, sInterrogationVars.iInterrogationSubAnimProgress)
	ENDIF
ENDPROC

FUNC TEXT_LABEL_63 GET_NO_HIT_DIALOGUE_ANIM_TO_USE(BOOL bForGolfer)
	TEXT_LABEL_63 tlPedAnimToUse_Enter
	
	SWITCH sInteractWithVars.iInteractWith_SubAnimPreset
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_ENTER
			tlPedAnimToUse_Enter = "STAGE_2_NO_HIT_LINE_2" // Line 1 doesn't have a unique one
		BREAK
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_1
			tlPedAnimToUse_Enter = "STAGE_2_NO_HIT_LINE_2"
		BREAK
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_2
			tlPedAnimToUse_Enter = "STAGE_2_NO_HIT_LINE_3"
		BREAK
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_3
			tlPedAnimToUse_Enter = "STAGE_2_NO_HIT_LINE_4"
		BREAK
	ENDSWITCH
	
	IF NOT IS_STRING_NULL_OR_EMPTY(tlPedAnimToUse_Enter)
		IF bForGolfer
			tlPedAnimToUse_Enter += "_golfer"
		ELSE
			tlPedAnimToUse_Enter += "_franklin"
		ENDIF
	ENDIF
	
	RETURN tlPedAnimToUse_Enter
ENDFUNC

FUNC STRING GET_NO_HIT_ANIM_DIALOGUE_CONVERSATION_ROOT_FOR_INTIMIDATION_MINIGAME_HIT()

	SWITCH sInterrogationVars.iInterrogationSubAnimProgress
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_ENTER			RETURN "FXIG_GF2_3A"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_1			RETURN "FXIG_GF2_3B"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_2			RETURN "FXIG_GF2_3C"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_3			RETURN "FXIG_GF2_3D"
	ENDSWITCH
	
	RETURN ""
ENDFUNC

PROC CLEANUP_INTERROGATION_MINIGAME(INTERACT_WITH_PARAMS& sInteractWithParams, OBJECT_INDEX oiMinigameObj)
	PRINTLN("[Interrogation] CLEANUP_INTERROGATION_MINIGAME - Cleaning up minigame!")
	UNUSED_PARAMETER(oiMinigameObj)
	
	CLEAR_OBJECT_HACKING()
	
	IF NOT IS_INTERROGATION_MINIGAME_COMPLETE()
		PRINTLN("[Interrogation] CLEANUP_INTERROGATION_MINIGAME - Cleaning up half-complete minigame. Starting basic looping anims on the two peds to allow migration!")
		TASK_PLAY_ANIM(GET_INTERROGATION_PED(sInteractWithParams.iObjectiveObjectIndex), sInteractWithVars.sIWAnims.sIW_AnimDict, "STAGE_1_BASE_Golfer", NORMAL_BLEND_IN, NORMAL_BLEND_OUT, -1, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
		TASK_PLAY_ANIM(GET_INTERROGATION_PARTNER_PED(sInteractWithParams.iObjectiveObjectIndex), sInteractWithVars.sIWAnims.sIW_AnimDict, "STAGE_1_BASE_Franklin", NORMAL_BLEND_IN, NORMAL_BLEND_OUT, -1, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
		
		BAIL_INTERACT_WITH(sInteractWithParams)
		
		MARK_PLACED_PED_INVOLVED_IN_INTERACT_WITH(GET_INTERROGATION_PED_INDEX(sInteractWithParams.iObjectiveObjectIndex), FALSE)
		MARK_PLACED_PED_INVOLVED_IN_INTERACT_WITH(GET_INTERROGATION_PARTNER_PED_INDEX(sInteractWithParams.iObjectiveObjectIndex), FALSE)
	
		SET_INTERROGATION_STAGE(INTERROGATION_STAGE__WAITING_TO_START)
	ELSE
		// Lead straight into the cutscene - don't clean up
		
	ENDIF
ENDPROC

FUNC BOOL CAN_INTERROGATION_START_NOW(INT iObj)
	
	IF sMissionPedsLocalVars[g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectAttachmentPed].ePedSyncSceneState < PED_SYNC_SCENE_STATE_PROCESS_PHASE_3
		// Franklin & the Golfer haven't started their dialogue yet!
		PRINTLN("[Interrogation_SPAM] CAN_INTERROGATION_START_NOW - Franklin & the Golfer haven't started their dialogue yet!")
		RETURN FALSE
	ENDIF
	
	IF sMissionPedsLocalVars[GET_INTERROGATION_PARTNER_PED_INDEX(iObj)].ePedSyncSceneState < PED_SYNC_SCENE_STATE_PROCESS_PHASE_3
		// Franklin & the Golfer haven't started their dialogue yet!
		PRINTLN("[Interrogation_SPAM] CAN_INTERROGATION_START_NOW - Franklin & the Golfer haven't started their dialogue yet! (2)")
		RETURN FALSE
	ENDIF
	
	IF IS_BIT_SET(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_IntimidationExtraSafeStartChecks)	
		IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(GET_INTERROGATION_PED(iObj))
		OR NOT NETWORK_HAS_CONTROL_OF_ENTITY(GET_INTERROGATION_PARTNER_PED(iObj))
			IF IS_PED_PERFORMING_TASK(GET_INTERROGATION_PED(iObj), SCRIPT_TASK_PERFORM_SEQUENCE)
			OR IS_PED_PERFORMING_TASK(GET_INTERROGATION_PARTNER_PED(iObj), SCRIPT_TASK_PERFORM_SEQUENCE)
				PRINTLN("[Interrogation_SPAM] CAN_INTERROGATION_START_NOW - Not allowing interrogation yet - we wouldn't be able to grab control while they're performing a sequence")
				RETURN FALSE
			ENDIF
		ENDIF
	ENDIF
	
	RETURN TRUE
ENDFUNC

PROC PROCESS_INTERROGATION_STAGE_WAITING_TO_START(INT iObj, OBJECT_INDEX oiMinigameObj, INTERACT_WITH_PARAMS &sInteractWithParams)
	UNUSED_PARAMETER(oiMinigameObj)
	
	IF MC_playerBD[iLocalPart].iObjHacked != -1
		EXIT
	ENDIF
	
	IF MC_serverBD.iObjHackPart[iObj] != -1
	AND MC_serverBD.iObjHackPart[iObj] != iLocalPart
		// Someone else is hacking this!
		PRINTLN("[Objects][Object ", iObj, "][Interrogation_SPAM] PROCESS_INTERROGATION_STAGE_WAITING_TO_START - MC_serverBD.iObjHackPart[", iObj, "] is ", MC_serverBD.iObjHackPart[iObj])
		CLEAR_OBJ_HACKING_IF_NEEDED(iObj)
		EXIT
	ENDIF
	
	IF NOT CAN_INTERROGATION_START_NOW(iObj)
		PRINTLN("[Objects][Object ", iObj, "][Interrogation_SPAM] PROCESS_INTERROGATION_STAGE_WAITING_TO_START - Blocked by CAN_INTERROGATION_START_NOW!")
		CLEAR_OBJ_HACKING_IF_NEEDED(iObj)
		EXIT
	ENDIF
	
	IF IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON(TRUE)
		PRINTLN("[Objects][Object ", iObj, "][Interrogation_SPAM] PROCESS_INTERROGATION_STAGE_WAITING_TO_START - Blocked by IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON!")
		CLEAR_OBJ_HACKING_IF_NEEDED(iObj)
		EXIT
	ENDIF
	
	IF IS_PLAYER_CLOSE_ENOUGH_TO_INTERACT_WITH_OBJECT(sInteractWithParams, GET_ENTITY_COORDS(GET_INTERROGATION_PED(iObj)))
		SET_OBJECT_HACKING(iObj)
		
		IF MC_serverBD.iObjHackPart[iObj] = iLocalPart
			PRINTLN("[Objects][Object ", iObj, "][Interrogation_SPAM] PROCESS_INTERROGATION_STAGE_WAITING_TO_START - Heading to init stage now!")
			SET_INTERROGATION_STAGE(INTERROGATION_STAGE__INIT)
		ELSE
			PRINTLN("[Objects][Object ", iObj, "][Interrogation_SPAM] PROCESS_INTERROGATION_STAGE_WAITING_TO_START - Waiting for iObjHackPart to be me!")
		ENDIF
	ENDIF
ENDPROC

PROC PLAY_NEXT_INTERROGATION_ANIM(INTERACT_WITH_PARAMS &sInteractWithParams)
	
	BOOL bIsFinalStage = (sInterrogationVars.iInterrogationSubAnimProgress + 1) = ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_A
	
	IF bIsFinalStage
		PRINTLN("[Interrogation] PLAY_NEXT_INTERROGATION_ANIM | Exiting because next stage is the apology stage")
		EXIT
	ENDIF
	
	// Play the next stage
	PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, sInterrogationVars.iInterrogationSubAnimProgress + 1)

	// Immediately update iInterrogationSubAnimProgress
	sInterrogationVars.iInterrogationSubAnimProgress = sInteractWithVars.iInteractWith_SubAnimPreset
	
	//TASK_LOOK_AT_ENTITY(LocalPlayerPed, GET_INTERROGATION_PED(sInteractWithParams.iObjectiveObjectIndex), -1, DEFAULT, SLF_LOOKAT_HIGH)
	CLEAR_HELP(TRUE)
	CLEAR_BIT(iLocalBoolCheck32, LBOOL32_INTERRUPTED_INTIMIDATION_DIALOGUE_WITH_REACTION)
	CLEAR_BIT(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_ForceAllowNextIntimidationHit)
	
	PED_INDEX piGolferPed = GET_INTERROGATION_PED(sInteractWithParams.iObjectiveObjectIndex)
	CACHE_ANIM_INFO_FOR_INTERACT_WITH(sInteractWithParams)
	
	IF NETWORK_HAS_CONTROL_OF_ENTITY(piGolferPed)
		TASK_CLEAR_LOOK_AT(piGolferPed)
			
		IF sInterrogationVars.iInterrogationSubAnimProgress >= ciIW_SUBANIM__INTERROGATION_STAGE_2_ENTER
		AND NOT IS_PRE_INTIMIDATION_DIALOGUE_ONGOING(sInteractWithParams.iObjectiveObjectIndex)
		AND NOT bIsFinalStage
			TEXT_LABEL_63 tlGolferPedAnimToUse_Enter = sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Enter
			TEXT_LABEL_63 tlGolferPedAnimToUse_Looping = sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Looping
			
			tlGolferPedAnimToUse_Enter += "_golfer"
			tlGolferPedAnimToUse_Looping += "_golfer"
			
			PRINTLN("[Interrogation] PLAY_NEXT_INTERROGATION_ANIM | Starting 'get hit' sequence on golfer! ", tlGolferPedAnimToUse_Enter, " / ", tlGolferPedAnimToUse_Looping)
			
			CLEAR_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Golfer)
			OPEN_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Golfer)
				TASK_PLAY_ANIM(null, sInteractWithVars.sIWAnims.sIW_AnimDict, tlGolferPedAnimToUse_Enter, NORMAL_BLEND_IN, cfInterrogationSequenceBlendOut, DEFAULT, (AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON | AF_TAG_SYNC_IN | AF_TAG_SYNC_OUT))
				TASK_PLAY_ANIM(null, sInteractWithVars.sIWAnims.sIW_AnimDict, tlGolferPedAnimToUse_Looping, FAST_BLEND_IN, NORMAL_BLEND_OUT, -1, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON | AF_TAG_SYNC_IN))
			CLOSE_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Golfer)
			TASK_PERFORM_SEQUENCE(piGolferPed, sInterrogationVars.siIntimidationSequence_Golfer)
		ENDIF
	ELSE
		PRINTLN("[Interrogation] PLAY_NEXT_INTERROGATION_ANIM | I don't have control of the golfer yet!")
		
	ENDIF
ENDPROC

FUNC BOOL CAN_INTERROGATION_PLAYER_SWING_NOW(INT iObj, PED_INDEX piGolferPed)
	
	IF IS_BIT_SET(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_ForceAllowNextIntimidationHit)
		PRINTLN("[Interrogation_SPAM] CAN_INTERROGATION_PLAYER_SWING_NOW | Returning TRUE due to ciLocalBGScriptBS_ForceAllowNextIntimidationHit")
		RETURN TRUE
	ENDIF
	
	IF IS_PRE_INTIMIDATION_DIALOGUE_ONGOING(iObj)
		// Franklin & the Golfer haven't finished their dialogue yet!
		PRINTLN("[Interrogation_SPAM] CAN_INTERROGATION_PLAYER_SWING_NOW | Franklin & the Golfer haven't finished their dialogue yet")
		RETURN FALSE
	ENDIF
	
	IF IS_PED_PERFORMING_TASK(GET_INTERROGATION_PED(iObj), SCRIPT_TASK_PERFORM_SEQUENCE)
	AND GET_SEQUENCE_PROGRESS(GET_INTERROGATION_PED(iObj)) = 0
		
		BOOL bInterruptableGolferAnim = FALSE
		
		IF IS_PED_PERFORMING_TASK(piGolferPed, SCRIPT_TASK_PLAY_ANIM)
		OR IS_PED_PERFORMING_TASK(piGolferPed, SCRIPT_TASK_PERFORM_SEQUENCE)
			TEXT_LABEL_63 tlInterruptableAnim = GET_NO_HIT_DIALOGUE_ANIM_TO_USE(TRUE)
			IF IS_ENTITY_PLAYING_ANIM(piGolferPed, sInteractWithVars.sIWAnims.sIW_AnimDict, tlInterruptableAnim)
				bInterruptableGolferAnim = TRUE
			ENDIF
		ENDIF
		
		IF NOT bInterruptableGolferAnim
			PRINTLN("[Interrogation_SPAM] CAN_INTERROGATION_PLAYER_SWING_NOW | The Golfer is in the middle of a sequence that can't be interrupted!")
			RETURN FALSE
		ENDIF
	ENDIF
	
	IF IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON(FALSE, FALSE)
		PRINTLN("[Interrogation_SPAM] CAN_INTERROGATION_PLAYER_SWING_NOW | Blocked by IS_INTERACTION_BLOCKED_DUE_TO_GENERIC_REASON!")
		RETURN FALSE
	ENDIF
	
	IF sInterrogationVars.iInterrogationSubAnimProgress = ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_4
		// Player has performed their last hit! After this one, the golfer gives up
		RETURN FALSE
	ENDIF
	
	IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_LOOPING_ANIMATION
		RETURN TRUE
	ENDIF
	
	IF sInteractWithVars.iInteractWith_SubAnimPreset != ciIW_SUBANIM__INTERROGATION_STAGE_2_ENTER
		IF GET_SYNC_SCENE_PHASE(MC_playerBD_1[iLocalPart].iInteractWithSyncedScene) > 0.99
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC BOOL SHOULD_FRANKLIN_REACT_TO_GOLFER_INTIMIDATION_NOW()
	RETURN IS_BIT_SET(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__ReceivedSpecialCaseAnimEventA)
ENDFUNC

FUNC BOOL SHOULD_INTIMIDATION_NO_HIT_LINE_PLAY_NOW(INT iObj, PED_INDEX piGolferPed)

	IF IS_PRE_INTIMIDATION_DIALOGUE_ONGOING(iObj)
		RETURN FALSE
	ENDIF
	
	IF IS_BIT_SET(iLocalBoolCheck32, LBOOL32_PLAYED_INTIMIDATION_NO_HIT_DIALOGUE)
		RETURN FALSE
	ENDIF
	
	IF IS_SCRIPTED_CONVERSATION_ONGOING()
	AND NOT IS_THIS_SCRIPTED_ANIM_CONVERSATION_IN_USE(GET_NO_HIT_ANIM_DIALOGUE_CONVERSATION_ROOT_FOR_INTIMIDATION_MINIGAME_HIT())
		RETURN FALSE
	ENDIF
	
	IF GET_SCRIPT_TASK_STATUS(piGolferPed, SCRIPT_TASK_PLAY_ANIM) = PERFORMING_TASK
	OR IS_PED_PERFORMING_TASK(piGolferPed, SCRIPT_TASK_PERFORM_SEQUENCE)
		IF IS_ENTITY_PLAYING_ANIM(piGolferPed, sInteractWithVars.sIWAnims.sIW_AnimDict, "stage_2_base_golfer")
			IF MC_RUN_NET_TIMER_WITH_TIMESTAMP(sInterrogationVars.iInterrogationNoHitDialogueTimestamp, ciInterrogationNoHitDialogueTimerLength)
				RETURN TRUE
			ELSE
				PRINTLN("[Interrogation] SHOULD_INTIMIDATION_NO_HIT_LINE_PLAY_NOW | Waiting for iInterrogationNoHitDialogueTimestamp")
			ENDIF
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

FUNC TEXT_LABEL_63 GET_FRANKLIN_REACTION_ANIM_TO_USE()
	TEXT_LABEL_63 tlFranklinPedAnimToUse_Enter
	
	SWITCH sInteractWithVars.iInteractWith_SubAnimPreset
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_1
			tlFranklinPedAnimToUse_Enter = "STAGE_2_HIT_LINE_1"
		BREAK
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_2
			tlFranklinPedAnimToUse_Enter = "STAGE_2_HIT_LINE_2"
		BREAK
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_3
			tlFranklinPedAnimToUse_Enter = "STAGE_2_HIT_LINE_3"
		BREAK
		
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_ENTER
			tlFranklinPedAnimToUse_Enter = "STAGE_3_HIT_LINE_1"
		BREAK
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_1
			tlFranklinPedAnimToUse_Enter = "STAGE_3_HIT_LINE_2"
		BREAK
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_2
			tlFranklinPedAnimToUse_Enter = "STAGE_3_HIT_LINE_3"
		BREAK
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_3
			tlFranklinPedAnimToUse_Enter = "STAGE_3_HIT_LINE_4"
		BREAK
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_4
			tlFranklinPedAnimToUse_Enter = "STAGE_3_HIT_LINE_5"
		BREAK
	ENDSWITCH
	
	tlFranklinPedAnimToUse_Enter += "_franklin"
	RETURN tlFranklinPedAnimToUse_Enter
ENDFUNC

FUNC TEXT_LABEL_63 GET_FRANKLIN_LOOP_ANIM_TO_USE()
	TEXT_LABEL_63 tlFranklinPedAnimToUse_Loop = sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Looping
	tlFranklinPedAnimToUse_Loop += "_franklin"
	
	RETURN tlFranklinPedAnimToUse_Loop
ENDFUNC

FUNC STRING GET_REACTION_CONVERSATION_ROOT_FOR_INTIMIDATION_MINIGAME_HIT()

	SWITCH sInterrogationVars.iInterrogationSubAnimProgress
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_1			RETURN "FXIG_GF2_2A"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_2			RETURN "FXIG_GF2_2B"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_2_HIT_3			RETURN "FXIG_GF2_2C"
		
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_ENTER			RETURN "FXIG_GF2_4A"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_1			RETURN "FXIG_GF2_4B"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_2			RETURN "FXIG_GF2_4C"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_3			RETURN "FXIG_GF2_4D"
		CASE ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_4			RETURN "FXIG_GF2_4E"
	ENDSWITCH
	
	RETURN ""
ENDFUNC

FUNC BOOL PLAY_INTERROGATION_CONVERSATION(INTERACT_WITH_PARAMS &sInteractWithParams, STRING sConversationRoot, enumConversationPriority ePriority = CONV_PRIORITY_AMBIENT_MEDIUM)
	FMMC_SET_UP_SCRIPTED_ANIM_CONVERSATION("FXIGAUD", sConversationRoot, ePriority)
	FMMC_ADD_PED_TO_SCRIPTED_ANIM_CONVERSATION(0, GET_INTERROGATION_PARTNER_PED_INDEX(sInteractWithParams.iObjectiveObjectIndex), sConversationRoot, "FIX_FRANKLIN", 2, FALSE)
	FMMC_ADD_PED_TO_SCRIPTED_ANIM_CONVERSATION(1, GET_INTERROGATION_PED_INDEX(sInteractWithParams.iObjectiveObjectIndex), sConversationRoot, "FIX_GOLF1", 3, FALSE)
	
	RETURN FMMC_PLAY_CURRENT_SCRIPTED_ANIM_CONVERSATION(TRUE)
ENDFUNC

FUNC BOOL PLAY_INTERROGATION_NO_HIT_LINE(INTERACT_WITH_PARAMS &sInteractWithParams, PED_INDEX piGolfer, PED_INDEX piFranklin)
	
	STRING sNoHitLineRoot = GET_NO_HIT_ANIM_DIALOGUE_CONVERSATION_ROOT_FOR_INTIMIDATION_MINIGAME_HIT()
	
	IF IS_STRING_NULL_OR_EMPTY(sNoHitLineRoot)
		RETURN TRUE
	ENDIF
	
	IF NOT PLAY_INTERROGATION_CONVERSATION(sInteractWithParams, sNoHitLineRoot, CONV_PRIORITY_VERY_LOW)
		RETURN FALSE
	ENDIF
	
	TEXT_LABEL_63 tlGolferAnimToUse = GET_NO_HIT_DIALOGUE_ANIM_TO_USE(TRUE)
	TEXT_LABEL_63 tlGolferLoopAnimToUse = sInteractWithVars.sIWAnims.sPlayerAnims.sIW_Looping
	tlGolferLoopAnimToUse += "_golfer"
			
	CLEAR_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Golfer)
	OPEN_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Golfer)
		TASK_PLAY_ANIM(null, sInteractWithVars.sIWAnims.sIW_AnimDict, tlGolferAnimToUse, WALK_BLEND_IN, cfInterrogationSequenceBlendOut, DEFAULT, (AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
		TASK_PLAY_ANIM(null, sInteractWithVars.sIWAnims.sIW_AnimDict, tlGolferLoopAnimToUse, INSTANT_BLEND_IN, INSTANT_BLEND_OUT, -1, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
	CLOSE_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Golfer)
	
	PRINTLN("[Interrogation][Peds][Ped ", GET_INTERROGATION_PARTNER_PED_INDEX(sInteractWithParams.iObjectiveObjectIndex), "] PROCESS_INTERROGATION_STAGE_RUNNING | Starting Golfer no-hit dialogue sequence: ", tlGolferAnimToUse, " -> ", tlGolferLoopAnimToUse)
	TASK_PERFORM_SEQUENCE(piGolfer, sInterrogationVars.siIntimidationSequence_Golfer)
	
	
	TEXT_LABEL_63 tlFranklinAnimToUse = GET_NO_HIT_DIALOGUE_ANIM_TO_USE(FALSE)
	TEXT_LABEL_63 tlFranklinLoopAnimToUse = GET_FRANKLIN_LOOP_ANIM_TO_USE()
			
	CLEAR_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Franklin)
	OPEN_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Franklin)
		TASK_PLAY_ANIM(null, sInteractWithVars.sIWAnims.sIW_AnimDict, tlFranklinAnimToUse, NORMAL_BLEND_IN, cfInterrogationSequenceBlendOut, DEFAULT, (AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
		TASK_PLAY_ANIM(null, sInteractWithVars.sIWAnims.sIW_AnimDict, tlFranklinLoopAnimToUse, INSTANT_BLEND_IN, INSTANT_BLEND_OUT, -1, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
	CLOSE_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Franklin)
	
	PRINTLN("[Interrogation][Peds][Ped ", GET_INTERROGATION_PARTNER_PED_INDEX(sInteractWithParams.iObjectiveObjectIndex), "] PROCESS_INTERROGATION_STAGE_RUNNING | Starting Franklin no-hit dialogue sequence: ", tlFranklinAnimToUse, " -> ", tlFranklinLoopAnimToUse)
	TASK_PERFORM_SEQUENCE(piFranklin, sInterrogationVars.siIntimidationSequence_Franklin)
	
	RETURN TRUE
ENDFUNC

FUNC BOOL SHOULD_INTERROGATION_FINISH_NOW()
	IF IS_BIT_SET(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_IntimidationTriggerApologyASAP)
		RETURN TRUE
	ENDIF
	
	IF sInterrogationVars.iInterrogationSubAnimProgress = ciIW_SUBANIM__INTERROGATION_STAGE_3_HIT_4
		IF sInteractWithVars.eInteractWith_CurrentAnimStage = IW_ANIM_STAGE__LOOPING
			RETURN TRUE
		ELSE
			PRINTLN("[Interrogation] SHOULD_INTERROGATION_FINISH_NOW | In correct stage, waiting for player to be looping")
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC

PROC PROCESS_INTERROGATION_STAGE_RUNNING(INT iObj, INTERACT_WITH_PARAMS &sInteractWithParams)
	
	IF sInterrogationVars.iInterrogationSubAnimProgress != sInteractWithVars.iInteractWith_SubAnimPreset
		// Keep iInterrogationSubAnimProgress in sync with the current sub anim
		SET_INTERROGATION_PROGRESS(sInteractWithVars.iInteractWith_SubAnimPreset, TRUE)
	ENDIF
	
	PED_INDEX piGolferPed = GET_INTERROGATION_PED(iObj)
	PED_INDEX piFranklin = GET_INTERROGATION_PARTNER_PED(iObj)
	
	IF DOES_ENTITY_EXIST(piFranklin)
		IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(piFranklin)
			NETWORK_REQUEST_CONTROL_OF_ENTITY(piFranklin)
			PRINTLN("[Interrogation] PROCESS_INTERROGATION_STAGE_RUNNING | Requesting control of Franklin!")
		ENDIF
	ENDIF
	
	IF NETWORK_HAS_CONTROL_OF_ENTITY(piGolferPed)
		SET_PED_CAN_RAGDOLL(piGolferPed, FALSE)
		SET_PED_CONFIG_FLAG(piGolferPed, PCF_UseKinematicModeWhenStationary, TRUE)
		SET_PED_RESET_FLAG(piGolferPed, PRF_UseKinematicPhysics, TRUE)
		
		IF NOT IS_PRE_INTIMIDATION_DIALOGUE_ONGOING(iObj)
			IF GET_SCRIPT_TASK_STATUS(piGolferPed, SCRIPT_TASK_PLAY_ANIM) = PERFORMING_TASK
			AND IS_ENTITY_PLAYING_ANIM(piGolferPed, sInteractWithVars.sIWAnims.sIW_AnimDict, "STAGE_1_BASE_Golfer")
				// The golfer hasn't been tasked into position for the start of the minigame yet! Doing that now
				PRINTLN("[Interrogation] PROCESS_INTERROGATION_STAGE_RUNNING | Transitioning the Golfer from idle into stage 2 now!")
				CLEAR_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Golfer)
				OPEN_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Golfer)
					TASK_PLAY_ANIM(null, sInteractWithVars.sIWAnims.sIW_AnimDict, "STAGE_2_TRANS_Golfer", NORMAL_BLEND_IN, cfInterrogationSequenceBlendOut, DEFAULT, (AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
					TASK_PLAY_ANIM(null, sInteractWithVars.sIWAnims.sIW_AnimDict, "STAGE_2_BASE_Golfer", WALK_BLEND_IN, NORMAL_BLEND_OUT, -1, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
				CLOSE_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Golfer)
				TASK_PERFORM_SEQUENCE(piGolferPed, sInterrogationVars.siIntimidationSequence_Golfer)
				TASK_CLEAR_LOOK_AT(piGolferPed)
			ENDIF
		ENDIF
	ENDIF
	
	IF NETWORK_HAS_CONTROL_OF_ENTITY(piFranklin)
		SET_PED_CAN_RAGDOLL(piFranklin, FALSE)
		SET_PED_CONFIG_FLAG(piFranklin, PCF_UseKinematicModeWhenStationary, TRUE)
		SET_PED_RESET_FLAG(piFranklin, PRF_UseKinematicPhysics, TRUE)
	ENDIF
	
	IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
		IF IS_BIT_SET(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__InteractionCancelled)
			PRINTLN("[Interrogation] PROCESS_INTERROGATION_STAGE_RUNNING | Interrogation Interact-With bailed!")
			SET_INTERROGATION_STAGE(INTERROGATION_STAGE__WAITING_TO_START)
			
			// Play some basic looping anims to assist with network migration - control doesn't seem to shift mid-sequence
			TASK_PLAY_ANIM(GET_INTERROGATION_PED(sInteractWithParams.iObjectiveObjectIndex), sInteractWithVars.sIWAnims.sIW_AnimDict, "stage_2_base_golfer", NORMAL_BLEND_IN, INSTANT_BLEND_OUT, DEFAULT, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
			TASK_PLAY_ANIM(GET_INTERROGATION_PARTNER_PED(sInteractWithParams.iObjectiveObjectIndex), sInteractWithVars.sIWAnims.sIW_AnimDict, "stage_2_base_franklin", NORMAL_BLEND_IN, INSTANT_BLEND_OUT, DEFAULT, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
			
			CLEAR_OBJECT_HACKING()
			EXIT
		ENDIF
	ENDIF
	
	IF SHOULD_INTERROGATION_FINISH_NOW()
	
		PRINTLN("[Interrogation] PROCESS_INTERROGATION_STAGE_RUNNING | Finishing interrogation now due to SHOULD_INTERROGATION_FINISH_NOW!")
				
		BOOL bSuccessConversationStarted = FALSE
		
		IF NOT IS_BIT_SET(iLocalBoolCheck20, LBOOL20_INTERROGATION_USING_ALT_ENDING)
			bSuccessConversationStarted = PLAY_INTERROGATION_CONVERSATION(sInteractWithParams, "FXIG_GF2_5A", CONV_PRIORITY_HIGH)
		ELSE
			bSuccessConversationStarted = PLAY_INTERROGATION_CONVERSATION(sInteractWithParams, "FXIG_GF2_5B", CONV_PRIORITY_HIGH)
		ENDIF
		
		IF bSuccessConversationStarted
			IF MC_RUN_NET_TIMER_WITH_TIMESTAMP(sInterrogationVars.iInterrogationApologyDialogueTimestamp, ciInterrogationApologyDialogueAnimDelay)
				PRINTLN("[Interrogation] PROCESS_INTERROGATION_STAGE_RUNNING | Playing apology anims now!")
				
				TEXT_LABEL_63 tlGolferApologyAnim
				TEXT_LABEL_63 tlFranklinApologyAnim
				
				IF NOT IS_BIT_SET(iLocalBoolCheck20, LBOOL20_INTERROGATION_USING_ALT_ENDING)
					PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_A)
					tlGolferApologyAnim = "stage_4_apology_var1_golfer"
					tlFranklinApologyAnim = "stage_4_apology_var1_franklin"
					SET_INTERROGATION_PROGRESS(ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_A, TRUE)
				ELSE
					PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_B)
					tlGolferApologyAnim = "stage_4_apology_var2_golfer"
					tlFranklinApologyAnim = "stage_4_apology_var2_franklin"
					SET_INTERROGATION_PROGRESS(ciIW_SUBANIM__INTERROGATION_STAGE_APOLOGY_B, TRUE)
				ENDIF
				
				TASK_PLAY_ANIM(GET_INTERROGATION_PED(sInteractWithParams.iObjectiveObjectIndex), sInteractWithVars.sIWAnims.sIW_AnimDict, tlGolferApologyAnim, NORMAL_BLEND_IN, INSTANT_BLEND_OUT, DEFAULT, (AF_HOLD_LAST_FRAME | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
				TASK_LOOK_AT_ENTITY(GET_INTERROGATION_PED(sInteractWithParams.iObjectiveObjectIndex), GET_INTERROGATION_PARTNER_PED(sInteractWithParams.iObjectiveObjectIndex), -1, SLF_WHILE_NOT_IN_FOV, SLF_LOOKAT_HIGH)
				
				TASK_PLAY_ANIM(GET_INTERROGATION_PARTNER_PED(sInteractWithParams.iObjectiveObjectIndex), sInteractWithVars.sIWAnims.sIW_AnimDict, tlFranklinApologyAnim, NORMAL_BLEND_IN, INSTANT_BLEND_OUT, DEFAULT, (AF_HOLD_LAST_FRAME | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON | AF_LOOPING))
				
				SET_INTERROGATION_STAGE(INTERROGATION_STAGE__SUCCESS)
			ELSE
				PRINTLN("[Interrogation] PROCESS_INTERROGATION_STAGE_RUNNING | Waiting for ciInterrogationApologyDialogueAnimDelay!")
				
			ENDIF
		ENDIF
		
		EXIT
	ENDIF
	
	IF CAN_INTERROGATION_PLAYER_SWING_NOW(sInteractWithParams.iObjectiveObjectIndex, piGolferPed)
		IF IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_ATTACK)
		OR IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_MELEE_ATTACK1)
		OR IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_MELEE_ATTACK2)
		OR IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_MELEE_ATTACK_LIGHT)
		OR IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_MELEE_ATTACK_HEAVY)
		OR IS_DISABLED_CONTROL_JUST_PRESSED(PLAYER_CONTROL, INPUT_MELEE_ATTACK_ALTERNATE)
			// Start swinging!
			PLAY_NEXT_INTERROGATION_ANIM(sInteractWithParams)
		ELSE
			IF NOT IS_THIS_PRINT_BEING_DISPLAYED("INTRG_PROMPT")
				PRINT_HELP_NO_SOUND("INTRG_PROMPT", 3000)
			ENDIF
		ENDIF
	ENDIF
	
	IF SHOULD_FRANKLIN_REACT_TO_GOLFER_INTIMIDATION_NOW()
		
		BOOL bFranklinShouldReact = (NOT IS_PED_PERFORMING_TASK(piFranklin, SCRIPT_TASK_PERFORM_SEQUENCE) OR GET_SEQUENCE_PROGRESS(piFranklin) > 0)
		BOOL bNeedToWaitForConversationToStart = FALSE
		
		IF NOT IS_BIT_SET(iLocalBoolCheck32, LBOOL32_INTERRUPTED_INTIMIDATION_DIALOGUE_WITH_REACTION)
		AND bFranklinShouldReact
			// Let the current line be interrupted ready for the "hit" line coming up (if it's low priority)
			IF sCurrentScriptedAnimConversationData.ePriority < CONV_PRIORITY_HIGH
				KILL_FACE_TO_FACE_CONVERSATION_DO_NOT_FINISH_LAST_LINE()
				PRINTLN("[Interrogation][Peds][Ped ", GET_INTERROGATION_PARTNER_PED_INDEX(iObj), "] PROCESS_INTERROGATION_STAGE_RUNNING | Interrupting current conversation for reaction dialogue!")
			ENDIF
			
			SET_BIT(iLocalBoolCheck32, LBOOL32_INTERRUPTED_INTIMIDATION_DIALOGUE_WITH_REACTION)
		ELSE
			
			IF NOT IS_STRING_NULL_OR_EMPTY(GET_REACTION_CONVERSATION_ROOT_FOR_INTIMIDATION_MINIGAME_HIT())
				STRING sRoot = GET_REACTION_CONVERSATION_ROOT_FOR_INTIMIDATION_MINIGAME_HIT()
				bNeedToWaitForConversationToStart = !PLAY_INTERROGATION_CONVERSATION(sInteractWithParams, sRoot, CONV_PRIORITY_HIGH)
			ENDIF
			
			IF NOT bNeedToWaitForConversationToStart
				TEXT_LABEL_63 tlFranklinReactionAnimToUse = GET_FRANKLIN_REACTION_ANIM_TO_USE()
				TEXT_LABEL_63 tlFranklinPostReactionAnimToUse = GET_FRANKLIN_LOOP_ANIM_TO_USE()
				
				IF bFranklinShouldReact
					// Start reacting
					CLEAR_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Franklin)
					OPEN_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Franklin)
						TASK_PLAY_ANIM(null, sInteractWithVars.sIWAnims.sIW_AnimDict, tlFranklinReactionAnimToUse, NORMAL_BLEND_IN, cfInterrogationSequenceBlendOut, DEFAULT, (AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
						TASK_PLAY_ANIM(null, sInteractWithVars.sIWAnims.sIW_AnimDict, tlFranklinPostReactionAnimToUse, INSTANT_BLEND_IN, INSTANT_BLEND_OUT, -1, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
					CLOSE_SEQUENCE_TASK(sInterrogationVars.siIntimidationSequence_Franklin)
					
					PRINTLN("[Interrogation][Peds][Ped ", GET_INTERROGATION_PARTNER_PED_INDEX(iObj), "] PROCESS_INTERROGATION_STAGE_RUNNING | Starting Franklin reaction sequence: ", tlFranklinReactionAnimToUse, " -> ", tlFranklinPostReactionAnimToUse)
					TASK_PERFORM_SEQUENCE(piFranklin, sInterrogationVars.siIntimidationSequence_Franklin)
				ELSE
					PRINTLN("[Interrogation][Peds][Ped ", GET_INTERROGATION_PARTNER_PED_INDEX(iObj), "] PROCESS_INTERROGATION_STAGE_RUNNING | Franklin is still reacting to the previous hit!")
					
				ENDIF
				
				CLEAR_BIT(iLocalBoolCheck32, LBOOL32_PLAYED_INTIMIDATION_NO_HIT_DIALOGUE)
				MC_STOP_NET_TIMER_WITH_TIMESTAMP(sInterrogationVars.iInterrogationNoHitDialogueTimestamp)
				
				CLEAR_BIT(sInteractWithVars.iInteractWith_Bitset, ciInteractWith_Bitset__ReceivedSpecialCaseAnimEventA)
			ENDIF
		ENDIF
	ELSE
		// "No-hit" lines
		IF SHOULD_INTIMIDATION_NO_HIT_LINE_PLAY_NOW(iObj, piGolferPed)
			IF PLAY_INTERROGATION_NO_HIT_LINE(sInteractWithParams, piGolferPed, piFranklin)
				SET_BIT(iLocalBoolCheck32, LBOOL32_PLAYED_INTIMIDATION_NO_HIT_DIALOGUE)
				PRINTLN("[Interrogation][Peds][Ped ", GET_INTERROGATION_PARTNER_PED_INDEX(iObj), "] PROCESS_INTERROGATION_STAGE_RUNNING | Successfully played no-hit line!")
			ELSE
				PRINTLN("[Interrogation][Peds][Ped ", GET_INTERROGATION_PARTNER_PED_INDEX(iObj), "] PROCESS_INTERROGATION_STAGE_RUNNING | PLAY_INTERROGATION_NO_HIT_LINE failed!")
			ENDIF
		ENDIF
	ENDIF
ENDPROC

PROC PROCESS_INTERROGATION_STAGE_INIT(INTERACT_WITH_PARAMS& sInteractWithParams)
	
	IF sInterrogationVars.iInterrogationSubAnimProgress > ciIW_SUBANIM__INTERROGATION_STAGE_1
		PRINTLN("[Objects][Interrogation] PROCESS_INTERROGATION_STAGE_INIT - Starting minigame (again)!")
		PLAY_INTERACT_WITH_PRESET_SUB_ANIM(sInteractWithParams, sInterrogationVars.iInterrogationSubAnimProgress)
	ELSE
		PRINTLN("[Objects][Interrogation] PROCESS_INTERROGATION_STAGE_INIT - Starting minigame!")
		PLAY_NEXT_INTERROGATION_ANIM(sInteractWithParams)
	ENDIF
	
	IF GET_RANDOM_INT_IN_RANGE(0, 100) > 50
		SET_BIT(iLocalBoolCheck20, LBOOL20_INTERROGATION_USING_ALT_ENDING)
		PRINTLN("[Objects][Interrogation] PROCESS_INTERROGATION_STAGE_INIT - Interrogation will use Ending B!")
	ELSE
		CLEAR_BIT(iLocalBoolCheck20, LBOOL20_INTERROGATION_USING_ALT_ENDING)
		PRINTLN("[Objects][Interrogation] PROCESS_INTERROGATION_STAGE_INIT - Interrogation will use Ending A!")
	ENDIF
	
	SET_INTERROGATION_STAGE(INTERROGATION_STAGE__WAITING_IN_POSITION)
ENDPROC

PROC PROCESS_INTERROGATION_STAGE_WAITING_IN_POSITION(INT iObj, INTERACT_WITH_PARAMS& sInteractWithParams)
	
	// Process the Interact-With to have the player in position
	PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
	
	IF NOT IS_BIT_SET(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_IntimidationSkipWaitInPlace)
		IF NOT CAN_INTERROGATION_PLAYER_SWING_NOW(iObj, GET_INTERROGATION_PED(sInteractWithParams.iObjectiveObjectIndex))
			PRINTLN("[Objects_SPAM][Interrogation_SPAM] PROCESS_INTERROGATION_STAGE_WAITING_IN_POSITION - Still waiting to be able to swing!")
			EXIT
		ENDIF
	ELSE
		PRINTLN("[Objects][Interrogation] PROCESS_INTERROGATION_STAGE_WAITING_IN_POSITION - Skipping checks due to ciLocalBGScriptBS_IntimidationSkipWaitInPlace!")
		
	ENDIF
	
	IF NOT MARK_PLACED_PED_INVOLVED_IN_INTERACT_WITH(GET_INTERROGATION_PED_INDEX(iObj), TRUE)
		PRINTLN("[Objects][Interrogation] PROCESS_INTERROGATION_STAGE_WAITING_IN_POSITION - Still marking Golfer as involved in Interact-With!")
		EXIT
	ENDIF
	
	IF NOT MARK_PLACED_PED_INVOLVED_IN_INTERACT_WITH(GET_INTERROGATION_PARTNER_PED_INDEX(iObj), TRUE)
		PRINTLN("[Objects][Interrogation] PROCESS_INTERROGATION_STAGE_WAITING_IN_POSITION - Still marking Franklin as involved in Interact-With!")
		EXIT
	ENDIF
	
	IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(GET_INTERROGATION_PED(iObj))
		NETWORK_REQUEST_CONTROL_OF_ENTITY(GET_INTERROGATION_PED(iObj))
		PRINTLN("[Objects][Interrogation] PROCESS_INTERROGATION_STAGE_WAITING_IN_POSITION - Requesting control of golfer!")
		EXIT
	ENDIF
	
	IF NOT NETWORK_HAS_CONTROL_OF_ENTITY(GET_INTERROGATION_PARTNER_PED(iObj))
		NETWORK_REQUEST_CONTROL_OF_ENTITY(GET_INTERROGATION_PARTNER_PED(iObj))
		PRINTLN("[Objects][Interrogation] PROCESS_INTERROGATION_STAGE_WAITING_IN_POSITION - Requesting control of Franklin!")
		EXIT
	ENDIF
	
	PRINTLN("[Objects][Interrogation] PROCESS_INTERROGATION_STAGE_WAITING_IN_POSITION - Waiting in position complete!")
	SET_INTERROGATION_STAGE(INTERROGATION_STAGE__RUNNING)
ENDPROC

FUNC BOOL PROCESS_INTERROGATION_MINIGAME(INT iObj, OBJECT_INDEX oiMinigameObj)
	
	IF MC_playerBD[iLocalPart].iObjHacking = -1
	AND eInterrogationStage > INTERROGATION_STAGE__WAITING_TO_START
		PRINTLN("[Objects][Object ", iObj, "][Interrogation] PROCESS_INTERROGATION_MINIGAME - No longer hacking an object! Resetting interrogation state now")
		SET_INTERROGATION_STAGE(INTERROGATION_STAGE__CLEANUP)
	
	ELSE
		IF eInterrogationStage > INTERROGATION_STAGE__WAITING_TO_START
		AND MC_serverBD.iObjHackPart[iObj] = -1
			// An interrogation minigame is active elsewhere, but not this object. Exit now
			PRINTLN("[Objects_SPAM][Object_SPAM ", iObj, "][Interrogation_SPAM] PROCESS_INTERROGATION_MINIGAME - This particular Interrogation object isn't relevant right now!")
			RETURN FALSE
		ENDIF
	ENDIF
	
	INTERACT_WITH_PARAMS sInteractWithParams
	FILL_INTERACT_WITH_PARAMS_FROM_OBJECTIVE_OBJECT(sInteractWithParams,iObj, oiMinigameObj, ciINTERACT_WITH_PRESET__INTERROGATION, ciIW_ALTANIMSET__INTERROGATION_GOLFCLUB)
	sInteractWithParams.iAttachedPedIndex = g_FMMC_STRUCT_ENTITIES.sPlacedObject[iObj].iObjectAttachmentPed
	SET_BIT(sInteractWithParams.iInteractWithParamsBS, ciINTERACT_WITH_PARAMS_BS__IsBackgroundAnim)
	
	IF GET_INTERROGATION_PED_INDEX(iObj) > -1
		// Make sure the Golfer is high-priority
		FMMC_SET_LONG_BIT(iFlaggedForHighPriorityProcessingBS, GET_INTERROGATION_PED_INDEX(iObj))
		FMMC_SET_LONG_BIT(iFlaggedForHighPriorityProcessingNextFrameBS, GET_INTERROGATION_PED_INDEX(iObj))
	ENDIF
	IF GET_INTERROGATION_PARTNER_PED_INDEX(iObj) > -1
		// Make sure Franklin is high-priority
		FMMC_SET_LONG_BIT(iFlaggedForHighPriorityProcessingBS, GET_INTERROGATION_PARTNER_PED_INDEX(iObj))
		FMMC_SET_LONG_BIT(iFlaggedForHighPriorityProcessingNextFrameBS, GET_INTERROGATION_PARTNER_PED_INDEX(iObj))
	ENDIF
	
	#IF IS_DEBUG_BUILD
	IF bInterrogationMinigameDebug
		TEXT_LABEL_63 tlVisualDebug = "Stage: "
		tlVisualDebug += GET_INTERROGATION_STAGE_NAME(eInterrogationStage)
		DRAW_DEBUG_TEXT_2D(tlVisualDebug, (<<0.15, 0.75, 0.5>>), 255, 255, 255, 255)
		
		tlVisualDebug = "Subanim: "
		tlVisualDebug += GET_INTERROGATION_SUBANIM_NAME(sInteractWithVars.iInteractWith_SubAnimPreset)
		DRAW_DEBUG_TEXT_2D(tlVisualDebug, (<<0.15, 0.8, 0.5>>), 255, 255, 255, 255)
	ENDIF
	#ENDIF
	
	IF IS_BIT_SET(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_ResetFranklinIntimidationAnims)
		IF NETWORK_HAS_CONTROL_OF_ENTITY(GET_INTERROGATION_PARTNER_PED(iObj))
			PRINTLN("[Interrogation] PROCESS_INTERROGATION_MINIGAME | Resetting Franklin's anim back to the basic loop now!")
			TASK_PLAY_ANIM(GET_INTERROGATION_PARTNER_PED(iObj), sInteractWithVars.sIWAnims.sIW_AnimDict, "STAGE_2_BASE_Franklin", NORMAL_BLEND_IN, NORMAL_BLEND_OUT, -1, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
		ENDIF
		
		CLEAR_BIT(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_ResetFranklinIntimidationAnims)
	ENDIF
	
	IF IS_BIT_SET(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_ResetGolferIntimidationAnims)
		IF NETWORK_HAS_CONTROL_OF_ENTITY(GET_INTERROGATION_PED(iObj))
			PRINTLN("[Interrogation] PROCESS_INTERROGATION_MINIGAME | Resetting Golfer's anim back to the basic loop now!")
			TASK_PLAY_ANIM(GET_INTERROGATION_PED(iObj), sInteractWithVars.sIWAnims.sIW_AnimDict, "STAGE_2_BASE_Golfer", NORMAL_BLEND_IN, NORMAL_BLEND_OUT, -1, (AF_LOOPING | AF_NOT_INTERRUPTABLE | AF_USE_KINEMATIC_PHYSICS | AF_EXPAND_PED_CAPSULE_FROM_SKELETON))
		ENDIF
		
		CLEAR_BIT(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_ResetGolferIntimidationAnims)
	ENDIF
	
	IF NOT IS_BIT_SET(iLocalBoolCheck27, LBOOL27_INTERROGATION_READY_FOR_OBJECTIVE_TEXT)
		IF IS_PRE_INTIMIDATION_DIALOGUE_ONGOING(iObj)
			// Waiting for initial dialogue to end
		ELSE
			SET_BIT(iLocalBoolCheck27, LBOOL27_INTERROGATION_READY_FOR_OBJECTIVE_TEXT)
			PRINTLN("[Objects][Object ", iObj, "][Interrogation_SPAM] PROCESS_INTERROGATION_MINIGAME - Setting LBOOL27_INTERROGATION_READY_FOR_OBJECTIVE_TEXT!")
		ENDIF
	ENDIF
	
	IF NOT IS_LOCAL_PLAYER_ABLE_TO_DO_LEADER_RESTRICTED_INTERACTION()
		PRINTLN("[Objects][Object ", iObj, "][Interrogation_SPAM] PROCESS_INTERROGATION_MINIGAME - Blocked by IS_LOCAL_PLAYER_ABLE_TO_DO_LEADER_RESTRICTED_INTERACTION!")
		CLEAR_OBJ_HACKING_IF_NEEDED(iObj)
		RETURN FALSE
	ENDIF
	
	IF MC_serverBD.iObjHackPart[iObj] != -1
	AND MC_serverBD.iObjHackPart[iObj] != iLocalPart
		// Leave everything else up to the player performing the minigame
		RETURN FALSE
	ENDIF
	
	IF eInterrogationStage >= INTERROGATION_STAGE__WAITING_IN_POSITION
		SET_FOLLOW_PED_CAM_THIS_UPDATE("FOLLOW_PED_INTIMIDATION_CAMERA")
	ENDIF
	
	IF IS_BIT_SET(gMC_LocalVariables_VARS.iLocalBGScriptBS, ciLocalBGScriptBS_IntimidationPassMinigameASAP)
		SET_INTERROGATION_STAGE(INTERROGATION_STAGE__CLEANUP)
	ENDIF
	
	SWITCH eInterrogationStage
		CASE INTERROGATION_STAGE__WAITING_TO_START
			PROCESS_INTERROGATION_STAGE_WAITING_TO_START(iObj, oiMinigameObj, sInteractWithParams)
		BREAK
		
		CASE INTERROGATION_STAGE__INIT
			PROCESS_INTERROGATION_STAGE_INIT(sInteractWithParams)
		BREAK
		
		CASE INTERROGATION_STAGE__WAITING_IN_POSITION
			PROCESS_INTERROGATION_STAGE_WAITING_IN_POSITION(iObj, sInteractWithParams)
		BREAK
		
		CASE INTERROGATION_STAGE__RUNNING
			SUPPRESS_PLAYER_HUD_WHILE_IN_MINIGAME()
			PROCESS_INTERROGATION_STAGE_RUNNING(iObj, sInteractWithParams)
		BREAK
		
		CASE INTERROGATION_STAGE__SUCCESS
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				SET_INTERROGATION_STAGE(INTERROGATION_STAGE__CLEANUP)
			ENDIF
		BREAK
		
		CASE INTERROGATION_STAGE__EXIT
			IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
				SET_INTERROGATION_STAGE(INTERROGATION_STAGE__CLEANUP)
			ENDIF
		BREAK
		
		CASE INTERROGATION_STAGE__CLEANUP
			CLEANUP_INTERROGATION_MINIGAME(sInteractWithParams, oiMinigameObj)
			
			IF IS_INTERROGATION_MINIGAME_COMPLETE()
				PRINTLN("[Objects][Object ", iObj, "][Interrogation] PROCESS_INTERROGATION_MINIGAME - Completing minigame!")
				RETURN TRUE
			ENDIF
		BREAK
	ENDSWITCH
	
	RETURN FALSE
	
ENDFUNC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Brute Force Hacking (ULP)
// ##### Description: Copied from PROCESS_HACKING_MINI_GAME but with new anims and scaleform
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC RUN_BRUTEFORCE_MINIGAME(FMMC_OBJECT_STATE &sObjState, INTERACT_WITH_PARAMS& sInteractWithParams)
	
	UNUSED_PARAMETER(sObjState)
	
	IF NOT LOAD_MENU_ASSETS()
	OR NOT HAVE_HACKING_ASSETS_LOADED()
		PRINTLN("[Bruteforce][Objects][Object ", sObjState.iIndex, "] RUN_BRUTEFORCE_MINIGAME - Loading Assets")
		EXIT
	ENDIF
	
	INT iStartLives = 4
	INT iMaxLives = 4
	INT iSpeed = 50
	INT iDecay = 7
	INT iLocalHackLimitTimer = 0

	IF iHackLimitTimer = 0
		IF IS_LOCAL_PLAYER_OBJECTIVE_TIMER_RUNNING()
			iHackLimitTimer = GET_CURRENT_OBJECTIVE_TIMER_TIME_REMAINING(GET_LOCAL_PLAYER_TEAM())
		ENDIF
	ENDIF
	IF iHackLimitTimer = 0
		iLocalHackLimitTimer = 60000
	ELSE
		iLocalHackLimitTimer = iHackLimitTimer
	ENDIF
	
	REMOVE_MENU_HELP_KEYS()
	INITIALISE_HACKING_WALLPAPER_AND_ICONS(sHackingData, WALL_DUGGAN)
	SUPPRESS_PLAYER_HUD_WHILE_IN_MINIGAME()
	
	IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
		DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_PAUSE)
	ENDIF
	
	//No idea why the above doesn't handle this. Copied from legacy
	IF iThisHacking = 2
	OR iThisHacking = 8
		IF NOT IS_PAUSE_MENU_ACTIVE()
			IF WarningPopup = FALSE
				IF IS_CONTROL_JUST_PRESSED(FRONTEND_CONTROL, INPUT_FRONTEND_CANCEL)
					PRINTLN("[Bruteforce][Objects][Object ", sObjState.iIndex, "] RUN_BRUTEFORCE_MINIGAME - Backing out")
					SET_BIT(sHackingData.bsHacking, BS_QUIT_HACKING)
					iThisHacking--
					CLEAR_HELP()
				ENDIF
			ENDIF
		ENDIF
	ENDIF
	
	IF NOT IS_BIT_SET(sHackingData.bsHacking, BS_QUIT_HACKING)
		RUN_HACKING_MINIGAME_WITH_PARAMETERS(sHackingData, iStartLives, iMaxLives, iSpeed, iDecay, DEFAULT, 0, TRUE, FALSE, TRUE, TRUE, TRUE, FALSE, FALSE, iLocalHackLimitTimer, DEFAULT, DEFAULT, DEFAULT, DEFAULT, DEFAULT, TRUE, TRUE)
	ENDIF
	
	IF IS_BIT_SET(sHackingData.bsHacking, BS_HACKING_SUCCESSFUL)
	OR IS_BIT_SET(sHackingData.bsHacking, BS_QUIT_HACKING)
	OR NOT IS_BIT_SET(sHackingData.bsHacking, BS_IS_HACKING)
		PRINTLN("[Bruteforce][Objects][Object ", sObjState.iIndex, "] RUN_BRUTEFORCE_MINIGAME - Hack Ended, Success: ", BOOL_TO_STRING(IS_BIT_SET(sHackingData.bsHacking, BS_HACKING_SUCCESSFUL)))
		SET_BIT(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__StopLoopingASAP)
	ELSE
		REMOVE_MENU_HELP_KEYS()
		IF IS_USING_KEYBOARD_AND_MOUSE(FRONTEND_CONTROL)
			ADD_MENU_HELP_KEY_INPUT( INPUT_CURSOR_ACCEPT, "HACK_SEL")
			DISABLE_CONTROL_ACTION(FRONTEND_CONTROL, INPUT_FRONTEND_PAUSE)
		ELSE
			ADD_MENU_HELP_KEY_INPUT( INPUT_FRONTEND_ACCEPT, "HACK_SEL")	
		ENDIF
		ADD_MENU_HELP_KEY_INPUT( INPUT_FRONTEND_CANCEL, "HACK_BAC")	
		ADD_MENU_HELP_KEY_GROUP( INPUTGROUP_SCRIPT_LSTICK_ALL, "HACK_MOV")	
		INT iScreenX, iScreenY
		GET_SCREEN_RESOLUTION(iScreenX, iScreenY)
		DRAW_MENU_HELP_SCALEFORM(iScreenX)
	ENDIF
	
ENDPROC

FUNC BOOL PROCESS_BRUTEFORCE_MINIGAME(FMMC_OBJECT_STATE &sObjState)
	
	INTERACT_WITH_PARAMS sInteractWithParams 
	FILL_INTERACT_WITH_PARAMS_FROM_OBJECTIVE_OBJECT(sInteractWithParams, sObjState.iIndex, sObjState.objIndex, ciINTERACT_WITH_PRESET__BRUTEFORCE)

	IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_LOOPING_ANIMATION
		
		IF NOT IS_BIT_SET(iLocalBoolCheck35, LBOOL35_STARTED_BRUTEFORCE)
			REQUEST_HACKING_MINI_GAME()
			CLEANUP_MENU_ASSETS()
			SET_BIT(sHackingData.bsHacking, BS_IS_HACKING)
			SET_BIT(iLocalBoolCheck35, LBOOL35_STARTED_BRUTEFORCE)
			START_AUDIO_SCENE("GTAO_Computer_Screen_Active_Scene")
			PRINTLN("[Bruteforce][Objects][Object ", sObjState.iIndex, "] PROCESS_BRUTEFORCE_MINIGAME - Setting LBOOL35_STARTED_BRUTEFORCE")
		ENDIF

		RUN_BRUTEFORCE_MINIGAME(sObjState, sInteractWithParams)
		
	ENDIF

	IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
		NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
		START_MINIGAME_DAMAGE_PROTECTION()
		CLEAR_OBJECT_HACKING()
		CLEAR_BIT(iLocalBoolCheck35, LBOOL35_STARTED_BRUTEFORCE)
		CLEANUP_MENU_ASSETS()
		CLEAR_HELP()
		CLEAN_UP_NEW_HACKING_GAME_SOUNDS()
		STOP_AUDIO_SCENE("GTAO_Computer_Screen_Active_Scene")
		IF IS_BIT_SET(sHackingData.bsHacking, BS_HACKING_SUCCESSFUL)
			RESET_NEW_HACKING_MINIGAME_DATA(sHackingData)
			RESET_HACKING_DATA(sHackingData)
			RETURN TRUE
		ENDIF
		RESET_NEW_HACKING_MINIGAME_DATA(sHackingData)
		RESET_HACKING_DATA(sHackingData)
	ENDIF	
	
	RETURN FALSE
ENDFUNC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Check Fuse Box
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC ON_INTERACT_WITH_STATE_CHANGE__CHECK_FUSE_BOX_MINIGAME(INTERACT_WITH_PARAMS &sInteractWithParams)
	
	IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_INIT
		FMMC_MODEL_SWAP_CONFIG sModelSwapConfig
		sModelSwapConfig.iModelSwapHash = HASH("CheckFuseBox")
		sModelSwapConfig.sEntityToSwapOut.eModelSwapType = MODEL_SWAP_ENTITY_TYPE__NETWORKED_OBJECT
		sModelSwapConfig.sEntityToSwapOut.niEntityNetID = OBJ_TO_NET(sInteractWithParams.oiInteractWithEntity)
		sModelSwapConfig.sEntityToSwapIn.eModelSwapType = MODEL_SWAP_ENTITY_TYPE__MODEL_SWAP_PROP
		sModelSwapConfig.sEntityToSwapIn.mnModelSwapPropModelName = REH_PROP_REH_B_COMPUTER_04B
		REGISTER_MODEL_SWAP(sModelSwapConfig)
		PRINTLN("[CheckFuseBox][Objects][Object ", sInteractWithParams.iObjectiveObjectIndex, "] ON_INTERACT_WITH_STATE_CHANGE__CHECK_FUSE_BOX_MINIGAME - IW_STATE_INIT - Setting up model swap")
	ELIF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_COMPLETED
		START_MODEL_SWAP(HASH("CheckFuseBox"))
		REMOVE_DECALS_FROM_OBJECT(sInteractWithParams.oiInteractWithEntity)
		PRINTLN("[CheckFuseBox][Objects][Object ", sInteractWithParams.iObjectiveObjectIndex, "] ON_INTERACT_WITH_STATE_CHANGE__CHECK_FUSE_BOX_MINIGAME - IW_STATE_INIT - Starting model swap")
	ENDIF
	
ENDPROC

FUNC BOOL PROCESS_CHECK_FUSE_BOX_MINIGAME(FMMC_OBJECT_STATE &sObjState)
	
	INTERACT_WITH_PARAMS sInteractWithParams 
	FILL_INTERACT_WITH_PARAMS_FROM_OBJECTIVE_OBJECT(sInteractWithParams, sObjState.iIndex, sObjState.objIndex, ciINTERACT_WITH_PRESET__CHECK_FUSE_BOX)
	sInteractWithParams.onStateChange = &ON_INTERACT_WITH_STATE_CHANGE__CHECK_FUSE_BOX_MINIGAME
	sInteractWithParams.iLinkedObjectIDs[0] = iFuseMinigameObjIndexes[ciFUSE_MINIAME_INDEXES__FUSE_1]
	sInteractWithParams.iLinkedObjectIDs[1] = iFuseMinigameObjIndexes[ciFUSE_MINIAME_INDEXES__FUSE_2]
	sInteractWithParams.iLinkedObjectIDs[2] = iFuseMinigameObjIndexes[ciFUSE_MINIAME_INDEXES__FUSE_3]
	sInteractWithParams.iLinkedObjectIDs[3] = iFuseMinigameObjIndexes[ciFUSE_MINIAME_INDEXES__FUSE_4]

	IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
	AND NOT IS_BIT_SET(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__InteractionCancelled)
		START_MINIGAME_DAMAGE_PROTECTION()
		CLEAR_OBJECT_HACKING()
		RETURN TRUE
	ENDIF
	
	RETURN FALSE
ENDFUNC

// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### Section Name: Insert Fuses
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
// ##### -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

PROC ON_INTERACT_WITH_STATE_CHANGE__INSERT_FUSE_MINIGAME(INTERACT_WITH_PARAMS &sInteractWithParams)
	
	UNUSED_PARAMETER(sInteractWithParams)
	
	IF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_INIT
		PREPARE_MODEL_SWAP_REVERSE(HASH("CheckFuseBox"))
		PRINTLN("[InsertFuse][Objects][Object ", sInteractWithParams.iObjectiveObjectIndex, "] ON_INTERACT_WITH_STATE_CHANGE__INSERT_FUSE_MINIGAME - IW_STATE_INIT - Setting up model swap reverse")
	ELIF sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_EXIT_ANIMATION
		START_MODEL_SWAP(HASH("CheckFuseBox"))
		REMOVE_DECALS_FROM_OBJECT(sInteractWithParams.oiInteractWithEntity)
		PRINTLN("[InsertFuse][Objects][Object ", sInteractWithParams.iObjectiveObjectIndex, "] ON_INTERACT_WITH_STATE_CHANGE__INSERT_FUSE_MINIGAME - IW_STATE_PERFORMING_EXIT_ANIMATION - Starting model swap")
	ENDIF
	
ENDPROC

FUNC BOOL PROCESS_INSERT_FUSE_MINIGAME(FMMC_OBJECT_STATE &sObjState)
	
	INTERACT_WITH_PARAMS sInteractWithParams 
	FILL_INTERACT_WITH_PARAMS_FROM_OBJECTIVE_OBJECT(sInteractWithParams, sObjState.iIndex, sObjState.objIndex, ciINTERACT_WITH_PRESET__INSERT_FUSE)
	sInteractWithParams.iLinkedObjectIDs[0] = iFuseMinigameObjIndexes[ciFUSE_MINIAME_INDEXES__FUSEBOX]
	IF g_FMMC_STRUCT_ENTITIES.sPlacedObject[sObjState.iIndex].iObjectInteractionAnim_AltAnimSet = ciIW_ALTANIMSET__INSERT_FUSE_FINAL
		sInteractWithParams.onStateChange = &ON_INTERACT_WITH_STATE_CHANGE__INSERT_FUSE_MINIGAME
	ENDIF
	
	IF PROCESS_INTERACT_WITH_ANIMATION(sInteractWithParams)
	AND NOT IS_BIT_SET(sInteractWithParams.iInteractWithParamsRuntimeBS, ciINTERACT_WITH_PARAMS_RUNTIME_BS__InteractionCancelled)
		NET_SET_PLAYER_CONTROL(LocalPlayer, TRUE)
		START_MINIGAME_DAMAGE_PROTECTION()
		CLEAR_OBJECT_HACKING()
		RETURN TRUE
	ELIF g_FMMC_STRUCT_ENTITIES.sPlacedObject[sObjState.iIndex].iObjectInteractionAnim_AltAnimSet = ciIW_ALTANIMSET__INSERT_FUSE_FINAL
	AND sInteractWithVars.eInteractWith_CurrentState = IW_STATE_PERFORMING_EXIT_ANIMATION
		IF HAS_ANIM_EVENT_FIRED(LocalPlayerPed, HASH("LIGHTS_ON"))
			BROADCAST_FMMC_SET_ARTIFICIAL_LIGHTS(eARTIFICIAL_LIGHTS_STATE__ON)
			PRINTLN("[InsertFuse][Objects][Object ", sInteractWithParams.iObjectiveObjectIndex, "] PROCESS_INSERT_FUSE_MINIGAME - Lights on")
		ENDIF
	ENDIF	
	
	RETURN FALSE
ENDFUNC
