---
---
/*
Update Dat Files/ IPL Files
|_ run COnversion - same as waht prop viewer does currently

DO we use PropVIewer?

Export and start Rag - use command line args
|_ if Fails, notify. Load game manually


Rag Connect - different script - filein?

-- RAG

Taken from Build button

StartRAGandRFS.bat
runxbox360bankrelease.bat

*/


clearlistener()

try (destroyDialog rollout_AnimPreviewer) catch ()

rollout rollout_DecalPlanter "Decal Planter" width:160 height:320
(

	----------------------------------------------------------------------------------------------
	--								Main Functions
	----------------------------------------------------------------------------------------------
	--------------------------------------------------------------
	-- NAME		:
	-- PURPOSE	:
	--------------------------------------------------------------
	fn startGame commandline=
	(
		workingpath =  "X:/tools/bin/"
		DOSCommand (workingpath+"gamestarter.exe "+commandline)

	)

	--------------------------------------------------------------
	-- NAME		:
	-- PURPOSE	:
	--------------------------------------------------------------
	fn buildCommandLine levelname:undefined =
	(
		args = "-rag -playerignore"
		build = "bank"

		if levelname != undefined then (args += (" -level="+ levelname))
		commandline =  build+ " "+args
	)


	--------------------------------------------------------------
	-- NAME		:
	-- PURPOSE	:Adds the selected animated Prop to the Level for Previewing
	--------------------------------------------------------------
	fn addPropstoLevel =
	(
		
		
	)
	

	--------------------------------------------------------------
	-- NAME		:
	-- PURPOSE	:Write out the main script file for the level
	--------------------------------------------------------------
	fn writeOutScriptFile =
	(
		
	)
	
	--------------------------------------------------------------
	-- NAME		:
	-- PURPOSE	:
	--------------------------------------------------------------
	fn BuildScripts =
	(
		commandline = "
		@echo off
X:\payne\script\dev\sc.exe \"%1\" -include xenon_buildtype.sch -ipath x:\payne\script\dev\shared\buildtype;x:\payne\script\dev\shared\xenon_buildtype;x:\payne\script\dev\shared\include\native;x:\payne\script\dev\code\include -output \"X:\payne\script\dev\Code\t_vehicle\xenon_debug\%~nx1"
\""
	)

	--------------------------------------------------------------
	-- NAME		:
	-- PURPOSE	:Compile the Script FIle
	--------------------------------------------------------------
	fn compileScripts =
	(
		postfile ="\"USING \"rage_builtins.sch\"
USING \"commands_camera.sch\"
USING \"commands_clock.sch\"
USING \"commands_debug.sch\"
USING \"commands_hud.sch\"
USING \"commands_object.sch\"
USING \"commands_ped.sch\"
USING \"commands_player.sch\"
USING \"commands_streaming.sch\"
USING \"commands_script.sch\"
USING \"stack_sizes.sch\"
USING \"gen.sch\"
USING \"DebugTools.sch\"
USING \"t_vehicle_globals.sch\"
GLOBALS TRUE

TriggerBox tbRayfire
		PROC P_CREATE_PLAYER()
	Write_STRING(\"[SP]### P_CREATE_PLAYER ###\")
	
	VECTOR vPos = vPlayerStartPosition
	FLOAT fHeading = fPlayerStartHeading
	LOAD_SCENE(vPos)
	pStruct.player1 = F_GetMeMax(eS_Tutorial, vPos, 0)
	pStruct.scplayer = GET_PLAYER_PED(pStruct.player1)
	
	IF IS_PED_DEAD(pStruct.scplayer) = FALSE
		SET_PED_COORDS(pStruct.scplayer, vPos)
		LoadCollisionForPed(pStruct.scplayer)
	ENDIF
	IF IS_PED_DEAD(pStruct.scplayer) = FALSE
		SET_PED_COORDS(pStruct.scplayer, vPos)
		SET_PED_HEADING(pStruct.scplayer, fHeading)
	ENDIF
ENDPROC"

	
	)
	
	
	----------------------------------------------------------------------------------------------
	--								Event Handlers
	----------------------------------------------------------------------------------------------
	
	on rollout_DecalPlanter open do
	(
		print (compileScripts())
	)
)

createDialog rollout_DecalPlanter






