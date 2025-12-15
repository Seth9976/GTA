//+-----------------------------------------------------------------------------+
//¦						Family 5 - Trigger Scene Data							¦
//¦																				¦
//¦								Date: 08/01/13									¦
//¦-----------------------------------------------------------------------------¦
//¦			Keep a key of what the global indexes are used for here.			¦	
//+-----------------------------------------------------------------------------+

// Create entities using the global entity indexes found in g_sTriggerSceneAssets
// This means your mission script will be able to reference the indexes and grab
// ownership later.

USING "rage_builtins.sch"
USING "globals.sch"
USING "trigger_scene_private.sch"
USING "script_heist.sch"


CONST_FLOAT 	TS_FAMILY5_STREAM_IN_DIST		50.0	// Distance at which the scene loads and is created.
CONST_FLOAT		TS_FAMILY5_STREAM_OUT_DIST		75.0	// Distance at which the scene is deleted and unloaded.	
CONST_FLOAT		TS_FAMILY5_TRIGGER_DIST			2.5		// Distance from trigger's blip at which the scene triggers.

CONST_FLOAT		TS_FAMILY5_FRIEND_REJECT_DIST	TS_DEFAULT_FRIEND_REJECT_DISTANCE	//Distance friends will bail from player group.
CONST_INT		TS_FAMILY5_FRIEND_ACCEPT_BITS	BIT_NOBODY							//Friends who can trigger the mission with the player.

/// PURPOSE: 	Use to set any variables declared in this header to the state they should
///    			be in the first time the trigger scene logic is run in the gameflow.
PROC TS_FAMILY5_RESET()

ENDPROC


/// PURPOSE: 	Loads the assets required to create the scene. Runs when the player
/// 			enters the load range of the scene.
PROC TS_FAMILY5_REQUEST_ASSETS()
ENDPROC


/// PURPOSE: 	Releases the scenes loaded assets from memory. Runs when the player leaves
///    			the unload range of the scene or when the flow tells the scene to cleanup.
PROC TS_FAMILY5_RELEASE_ASSETS()
ENDPROC


/// PURPOSE: 	Checks that assets required to create the scene are in memory. Runs while the
/// 			player is in load range of the scene and assets haven't loaded yet.
FUNC BOOL TS_FAMILY5_HAVE_ASSETS_LOADED()
	RETURN TRUE
ENDFUNC


/// PURPOSE: 	Creates entities for the scene. Runs while the player is in load range of the
///    			scene as soon as all required assets have loaded.
PROC TS_FAMILY5_CREATE()
	
	//Start preloading intro cutscene for this mission.
	//MISSION_FLOW_REQUEST_MISSION_INTRO_CUTSCENE(SP_MISSION_FAMILY_5, "FAMILY_5_INT", CS_ALL, CS_NONE, CS_NONE)
												
	//request Michael's yoga variations.
	//MISSION_FLOW_SET_INTRO_CUTSCENE_VARIATIONS_FROM_OUTFIT(SP_MISSION_FAMILY_5, "Michael", PLAYER_ZERO, OUTFIT_P0_YOGA)
		
	//request Amanda's yoga variations.
	//MISSION_FLOW_SET_INTRO_CUTSCENE_VARIATION(SP_MISSION_FAMILY_5, "Amanda", PED_COMP_HAIR,		4, 0) 
	//MISSION_FLOW_SET_INTRO_CUTSCENE_VARIATION(SP_MISSION_FAMILY_5, "Amanda", PED_COMP_TORSO,	1, 0)
	//MISSION_FLOW_SET_INTRO_CUTSCENE_VARIATION(SP_MISSION_FAMILY_5, "Amanda", PED_COMP_LEG,		1, 0)
	//MISSION_FLOW_SET_INTRO_CUTSCENE_VARIATION(SP_MISSION_FAMILY_5, "Amanda", PED_COMP_DECL,		1, 0)
	
	//request Fabien's yoga variations.
	//MISSION_FLOW_SET_INTRO_CUTSCENE_VARIATION(SP_MISSION_FAMILY_5, "Fabien", PED_COMP_HEAD,		0, 0)
	//MISSION_FLOW_SET_INTRO_CUTSCENE_VARIATION(SP_MISSION_FAMILY_5, "Fabien", PED_COMP_TORSO,	0, 0)
	//MISSION_FLOW_SET_INTRO_CUTSCENE_VARIATION(SP_MISSION_FAMILY_5, "Fabien", PED_COMP_LEG,		0, 0)
ENDPROC


/// PURPOSE:	Set created entities in the scene as no longer needed and set them to disperse
/// 			in a natural manner. Used to clean up a scene while it is visible to the player. 
///    			Runs when the player distrupts a scene before triggering it.
PROC TS_FAMILY5_RELEASE()
	MISSION_FLOW_CLEANUP_MISSION_INTRO_CUTSCENE()
ENDPROC


/// PURPOSE:	Delete created entities in the scene from the world. Runs when the player leaves
///    			the unload range of the scene.
PROC TS_FAMILY5_DELETE()
	MISSION_FLOW_CLEANUP_MISSION_INTRO_CUTSCENE()
ENDPROC


/// PURPOSE:	Custom logic to decide whether or not conditions have been met to trigger the 
///    			mission linked to the trigger. By default runs every frame that a scene 
///    			is created. Once this returns TRUE the mission script will launch next frame.
FUNC BOOL TS_FAMILY5_HAS_BEEN_TRIGGERED()
	VECTOR vTriggerPosition = GET_STATIC_BLIP_POSITION(STATIC_BLIP_MISSION_FAMILY_5)
	
	IF NOT IS_PED_INJURED(PLAYER_PED_ID())
		//Render trigger zone debug.
		#IF IS_DEBUG_BUILD
			DEBUG_DRAW_TRIGGER_SCENE_TRIGGER(vTriggerPosition, TS_FAMILY5_TRIGGER_DIST)
		#ENDIF
	
		FLOAT fDistanceSquaredFromTrigger = VDIST2(GET_ENTITY_COORDS(PLAYER_PED_ID()), vTriggerPosition)
		
		IF ( fDistanceSquaredFromTrigger < (TS_FAMILY5_TRIGGER_DIST*TS_FAMILY5_TRIGGER_DIST))
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC


/// PURPOSE:	Custom logic to decide whether or not the player has disrupted entites in
///    			the scene enough to cause the trigger to deactivate. This check is run every
///    			frame the scene is created. If it returns TRUE the RELEASE function will run
///    			and the player must leave the area for the trigger to reactivate.
FUNC BOOL TS_FAMILY5_HAS_BEEN_DISRUPTED()
	RETURN FALSE
ENDFUNC


/// PURPOSE:	Custom logic to decide whether loading, creation of, and triggering of the
///    			scene should be blocked this frame. Useful if the mission trigger needs to
///    			be disabled for periods of time determined by logic within this trigger
///    			script.
FUNC BOOL TS_FAMILY5_IS_BLOCKED()
	RETURN FALSE
ENDFUNC


/// PURPOSE:	General update procedure for the scene. Runs every frame that the scene
///    			is created. Can be used to manage behaviour of entites in the scene.   
PROC TS_FAMILY5_UPDATE()	
ENDPROC


/// PURPOSE:	General update procedure for the trigger that runs every frame that the
///    			scene hasn't been created. Useful if we want custom behvaiour on the scene's
///    			position or blip.
PROC TS_FAMILY5_AMBIENT_UPDATE()
ENDPROC
