//+-----------------------------------------------------------------------------+
//¦						FBI2 - Trigger Scene Data								¦
//¦																				¦
//¦								Date: 27/11/12									¦
//¦-----------------------------------------------------------------------------¦
//¦			//Keep a key of what the global indexes are used for here.
//+-----------------------------------------------------------------------------+

USING "rage_builtins.sch"
USING "globals.sch"
USING "trigger_scene_private.sch"
USING "script_heist.sch"
USING "locates_public.sch"
USING "flow_mission_trigger_public.sch"

CONST_FLOAT 	TS_FBI2_STREAM_IN_DIST		50.0	// Distance at which the scene loads and is created.
CONST_FLOAT		TS_FBI2_STREAM_OUT_DIST		75.0	// Distance at which the scene is deleted and unloaded.	
CONST_FLOAT		TS_FBI2_TRIGGER_DIST		2.5		// Distance from trigger's blip at which the scene triggers.

CONST_FLOAT		TS_FBI2_FRIEND_REJECT_DIST	TS_DEFAULT_FRIEND_REJECT_DISTANCE	//Distance friends will bail from player group.
CONST_INT		TS_FBI2_FRIEND_ACCEPT_BITS	BIT_NOBODY							//Friends who can trigger the mission with the player.

STREAMVOL_ID towerStreamingVolume
//INTERIOR_INSTANCE_INDEX towerInterior

FUNC VECTOR CONVERT_ROTATION_TO_DIRECTION_VECTOR(VECTOR vRot)
	RETURN <<-SIN(vRot.z) * COS(vRot.x), COS(vRot.z) * COS(vRot.x), SIN(vRot.x)>>
ENDFUNC

/// PURPOSE: 	Use to set any variables declared in this header to the state they should
///    			be in the first time the trigger scene logic is run in the gameflow.
PROC TS_FBI2_RESET()
ENDPROC


/// PURPOSE: 	Loads the assets required to create the scene. Runs when the player
/// 			enters the load range of the scene.
PROC TS_FBI2_REQUEST_ASSETS()
ENDPROC

/// PURPOSE: 	Releases the scenes loaded assets from memory. Runs when the player leaves
///    			the unload range of the scene or when the flow tells the scene to cleanup.
PROC TS_FBI2_RELEASE_ASSETS()
ENDPROC

/// PURPOSE: 	Checks that assets required to create the scene are in memory. Runs while the
/// 			player is in load range of the scene and assets haven't loaded yet.
FUNC BOOL TS_FBI2_HAVE_ASSETS_LOADED()
	RETURN TRUE
ENDFUNC

/// PURPOSE: 	Creates entities for the scene. Runs while the player is in load range of the
///    			scene as soon as all required assets have loaded.
PROC TS_FBI2_CREATE()
	IF STREAMVOL_IS_VALID(towerStreamingVolume)
		STREAMVOL_DELETE(towerStreamingVolume)
	ENDIF	
	towerStreamingVolume = STREAMVOL_CREATE_FRUSTUM(<<60.9, -753.7, 46.0>>, CONVERT_ROTATION_TO_DIRECTION_VECTOR(<<5.8, 0.0, -75.0>>), 300, FLAG_MAPDATA)

	//towerInterior = GET_INTERIOR_AT_COORDS_WITH_TYPE(<<111, -747, 47>>, "v_office_lobby") 
	//IF IS_VALID_INTERIOR(towerInterior)
	//	PIN_INTERIOR_IN_MEMORY(towerInterior)
	//ENDIF
ENDPROC


/// PURPOSE:	Set created entities in the scene as no longer needed and set them to disperse
/// 			in a natural manner. Used to clean up a scene while it is visible to the player. 
///    			Runs when the player distrupts a scene before triggering it.
PROC TS_FBI2_RELEASE()
	IF STREAMVOL_IS_VALID(towerStreamingVolume)
		STREAMVOL_DELETE(towerStreamingVolume)
	ENDIF	
	
	//UNPIN_INTERIOR(towerInterior)
ENDPROC


/// PURPOSE:	Delete created entities in the scene from the world. Runs when the player leaves
///    			the unload range of the scene.
PROC TS_FBI2_DELETE()
	IF STREAMVOL_IS_VALID(towerStreamingVolume)
		IF GET_NUMBER_OF_THREADS_RUNNING_THE_SCRIPT_WITH_THIS_HASH(GET_HASH_KEY("FBI2")) = 0
			STREAMVOL_DELETE(towerStreamingVolume)
		ENDIF	
	ENDIF	
	
	//UNPIN_INTERIOR(towerInterior)
ENDPROC


/// PURPOSE:	Custom logic to decide whether or not conditions have been met to trigger the 
///    			mission linked to the trigger. By default runs every frame that a scene 
///    			is created. Once this returns TRUE the mission script will launch next frame.
FUNC BOOL TS_FBI2_HAS_BEEN_TRIGGERED()
	VECTOR vTriggerPosition = GET_STATIC_BLIP_POSITION(STATIC_BLIP_MISSION_FBI_OFFICERS2)

	IF NOT IS_PED_INJURED(PLAYER_PED_ID())
		//Render trigger zone debug.
		#IF IS_DEBUG_BUILD
			DEBUG_DRAW_TRIGGER_SCENE_TRIGGER(vTriggerPosition, TS_FBI2_TRIGGER_DIST)
		#ENDIF
	
		FLOAT fDistanceSquaredFromTrigger = VDIST2(GET_ENTITY_COORDS(PLAYER_PED_ID()), vTriggerPosition)
		IF fDistanceSquaredFromTrigger < (TS_FBI2_TRIGGER_DIST*TS_FBI2_TRIGGER_DIST)
			IF STREAMVOL_IS_VALID(towerStreamingVolume)
				STREAMVOL_DELETE(towerStreamingVolume)
			ENDIF			
			RETURN TRUE
		ENDIF
	ENDIF
	
	RETURN FALSE
ENDFUNC


/// PURPOSE:	Custom logic to decide whether or not the player has disrupted entites in
///    			the scene enough to cause the trigger to deactivate. This check is run every
///    			frame the scene is created. If it returns TRUE the RELEASE function will run
///    			and the player must leave the area for the trigger to reactivate.
FUNC BOOL TS_FBI2_HAS_BEEN_DISRUPTED()
	RETURN FALSE
ENDFUNC


/// PURPOSE:	Custom logic to decide whether loading, creation of, and triggering of the
///    			scene should be blocked this frame. Useful if the mission trigger needs to
///    			be disabled for periods of time determined by logic within this trigger
///    			script.
FUNC BOOL TS_FBI2_IS_BLOCKED()
	RETURN FALSE
ENDFUNC


/// PURPOSE:	General update procedure for the scene. Runs every frame that the scene
///    			is created. Can be used to manage behaviour of entites in the scene.   
///    
PROC TS_FBI2_UPDATE()
ENDPROC


/// PURPOSE:	General update procedure for the trigger that runs every frame that the
///    			scene hasn't been created. Useful if we want custom behvaiour on the scene's
///    			position or blip.
PROC TS_FBI2_AMBIENT_UPDATE()
ENDPROC
