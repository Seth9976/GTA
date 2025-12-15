-- Facial Rig Tools UI
-- Rockstar North
-- Initial UI Stewart Wright September 2010
--Main body and hookup to other shit Matt Rennie Sep 2010
-------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------

gc()
clearListener()
global faceRiggerDialogPos = undefined

global faceType = undefined --declaring so can be used elsewhere.

faceRiggerPosFile = "c:/skins/faceriggerPos.txt"

global geo = undefined
global riggingStageLabel = undefined
global rigginPointTab = 1	
global boneCount = 0
global ThreeLateralGuiFile = undefined
global LastSubRollout = 1	
global jsCount = undefined
global sex = undefined
global guiCnt = 0

ThreeLatJSNaming = undefined 
threeLatJSFrmaes = undefined
customTongueArray  = undefined --used for making custom tongue joystick such as on dogs
enabledState = false
frigifyState = false
selectedArcGuiItem = undefined
runCleanUpFN = undefined
filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()
theProjectConfig = RsConfigGetProjBinConfigDir()

-- filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_North\\character\\Includes\\FN_Rigging.ms")	
filein (RsConfigGetWildWestDir() + "script/3dsMax/_config_files/Wildwest_header.ms")


varFilePath = undefined

-- filein (RsConfigGetWildWestDir() + varFilePath)

filein (theWildWest+"script\3dsMax\_common_functions\FN_RSTA_UI.ms")

filein (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables.ms") --will merge this in to sort scope then let it get overwritten later
filein (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_arcGuiCreation.ms")
filein (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_faceRigCreation.ms")
filein (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_faceJoysticks.ms")
filein (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_joystickMultipliers.ms")
filein (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_joystickHookup.ms")
filein (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_attrStripper.ms")

toolFileNameArray = #(
(RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables.ms"), --will merge this in to sort scope then let it get overwritten later
(RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_arcGuiCreation.ms"),
(RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_faceRigCreation.ms"),
(RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_faceJoysticks.ms"),
(RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_joystickMultipliers.ms"),
(RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_joystickHookup.ms"),
-- (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_attrStripper.ms")
(theWildWest+"script/3dsMax/Characters/Rigging/ambientFacial/faceRigger_genFaceFXSliders.ms")			
	

)

debugPrintVal = false

obToArcNameMapping = undefined
obList = undefined

faceTypes = #(
-- 	"----",
	"Human",
	"Dog",
	"Cat",
	"Horse",
	"Jaw Only",
	"Porcine",
	"Jaw Eyes Ears"
	--"Human B-Rig"
	)
	
faceType = undefined 	

nodesToKill = #()
	
createFaceFX = true	
	
global exprDataX = #(
	#(), --scalarNames
	#(), --scalarTargets
	#() --expressionStrings
	)
	
global exprDataY = #(
	#(), --scalarNames
	#(), --scalarTargets
	#() --expressionStrings
	)

global exprDataZ = #(
	#(), --scalarNames
	#(), --scalarTargets
	#() --expressionStrings
	)	
-------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------
-- TODO


-- GET ARC GUIS SAVED OFF AS MAXSCRIPT RATHER THAN MAX FILES
-- add functionality to regenerate arcGuis from bones

-- SETUP SLIDERS FOR FACEFX POSES




-------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------

global selectedArcGuiItem = 1

	fn killKeys = 
	(
		objArray = objects as array
		
		for fb in objArray do
		(
			print ("deleting keys from "+fb.name)
			deleteKeys fb.controller 
		)		
	)
	
	fn rootPosition nodeA nodeB tgtObj YpercVal = 
	(
		--WE CANT DO A Z PLACEMENT AS WE HAVE NO IDEA IF THE LIP JOINTS WILL EVER BE HIGHER OR LOWER THAN THE JAW
		--UNLIKE ON THE FRONT TO BACK WHERE WE KNOW THE LIP IS ALWAYS SIGNIFICANTLY FURTHER FORWARDS OF THE JAW
		
		nodeAPos = in coordsys world nodeA.position.controller.Y_Position
		nodeBPos = in coordsys world nodeB.position.controller.Y_Position
			
		distVal = nodeBPos - nodeAPos 

		tgtObj.position.controller.Y_Position = (nodeAPos + (distval * YpercVal))
	)
	
	fn getToolRevision toolFileName = 
	(
		--toolFileName = (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_arcGuiCreation.ms")

-- 		if runFromRigToolsPallette == true do
-- 		(
-- 			if rigToolsFileName != undefined do 
-- 			(
-- 				toolFileName = rigToolsFileName
-- 			)
-- 		)
		
		fileLength = toolFileName.count 
		subst = (substring toolFileName (fileLength - 2) -1)
		
		if subst == ".ms" then
		(
			testSync = true
		) 
		else
		(
			testSync = false
		)
		
		versionNumber = undefined 
		if testSync == true then 
		(
			local fstats = ( gRsPerforce.getFileStats toolFileName )[ 1 ]
			local haveRev = fstats.Item[ "haveRev" ] as integer
			local headRev = fstats.Item[ "headRev" ] as integer
			
			versionNumber = haveRev
		)
		else
		(
			messagebox ("WARNING! Could not version rig as could not deduct which version of this tool you are running from p4") beep:true title:"Versioning"
		)
		--messagebox ("version # :"+(versionNumber as string))
		print ("version # of "+toolfileName+": "+(versionNumber as string))
			return versionNumber
	)

fn faceRiggerDialogPosLoad =
(

	input_name = faceRiggerPosFile

	
	
-- 	if input_name != undefined then
	if (doesFileExist input_name) == true then
	(
		f = openfile input_name
		inputData = #() -- define as array

		while not eof f do
		(
			append inputData (filterstring (readLine f) ",")
		)
		close f

		faceRiggerDialogPos = [(inputData[1][1] as float),(inputData[1][2] as float)]
		
		--print ("faceRiggerDialogPos = "+(faceRiggerDialogPos  as string))
	)
	else
	(
		faceRiggerDialogPos = [1250, 100] --set to default position
	)
	
)

fn faceRiggerDialogPosRec = 
(
	output_name = faceRiggerPosFile
	
	if facerigger != undefined do 
	(
		
		faceRiggerDialogPos = getDialogPos faceRigger
		
		if output_name != undefined then 
		(
			output_file = createfile output_name		

			fX = (faceRiggerDialogPos[1] as string)
			fY = (faceRiggerDialogPos[2] as string)
			
			format (fX+","+fY) to:output_file
			
			--print ("faceRiggerDialogPos = "+(faceRiggerDialogPos  as string))
			
			close output_file
		)
	)
)

fn debugdebugPrint debugPrintStr = --this is a little function to replace the debugdebugPrint command. This allows us then to be able to globally turn on and off debugdebugPrint cstatements.
(
	if debugdebugPrintVal == true do
	(
		debugPrint debugPrintStr
	)
)	

fn cleanUpFn = 
(
	for i = 1 to nodesToKill.count do 
	(
		ctr = getNodeByName ("CTRL_"+nodesToKill[i])
		rec = getNodeByName ("RECT_"+nodesToKill[i])
		txt = getNodeByName ("TEXT_"+nodesToKill[i])
		if ctr != undefined do 
		(
			delete ctr
		)
		if rec != undefined do 
		(
			delete rec
		)
		if txt != undefined do 
		(
			delete txt
		)		
	)
)		

fn countGuis = 
(
	--print "Counting guis"
	guiCnt = 0			
	for obj in objects do
	(
		if (substring obj.name 1 6) == "arcGUI" do
		(
			guiCnt = guiCnt + 1
		)
	)
	debugPrint ((guicnt as string)+" guis in scene")
	--Print ((guicnt as string)+" guis in scene")
)

fn rePickMesh = 
(
	geo = $

	if geo != undefined then
	(
		selSize = selection as array
		if selSize.count != 1 then
		(
			messageBox "Please pick only one object and try again."
		)
		else
		(
			if (classof geo.baseObject == Editable_Poly )then
			(
				headValid = false
				headPrefix = (substring geo.name 1 5 ) --should give "head_"
				afterNumber = (substring geo.name 9 1 ) --should give "_"
				lowerName = (toLower(headPrefix)) 
					format ("lowercase name: "+lowerName+"\n")
				if lowerName == "head_" do (headValid = true)
-- 				if headPrefix == "Head_" do (headValid = true)
				
				if headValid != true then
				(
					messageBox "Geometry naming pattern is incorrect - first 4 character should be head "
				)
				else
				(
					if geo.name.count <= 9 then
					(
						messageBox "Geometry naming pattern is incorrect."
					)
					else
					(
						if $SKEL_Head != undefined then
						(
							--geo is good
							--facialToolUI()
						)
						else
						(
							messageBox "Please ensure there is a SKEL_Head bone in the scene."
						)
					)
				)
			)
			else
			(
				messageBox "Please pick the head geo and try again (Must be edit poly)."
			)
		)
	)
	else
	(
		messageBox "Please pick the head geo and try again."
	)	
)

fn guiDisplay guiToShow = 
(
	for i in arcNameArray do 
	(
		thisArc = getNodeByName i
		
		if thisArc != undefined do 
		(
			if thisArc.name != guiToShow then
			(
				hide thisArc
				print ("Hid "+thisArc.name)
			)
			else
			(
				unHide thisArc
				select thisArc
				print ("unHID "+thisArc.name)
			)
		)
	)

)



fn facialToolUI =
(
-- 	riggingStageEvaluator()
	--setup some stuff for the dotNet tabs magic
	global faceRigger
	
	try (cui.UnRegisterDialogBar faceRigger)catch()
	try (destroyDialog faceRigger)catch()

-------------------------------------------------------------------------------------------------------------------------	
	boneCount = 0
	numberOfGuis = 0
	
	if (substring maxfilename 3 1) == "M" then --decide from scene name if this is a male or female
	(
		sex = "Male"
		debugPrint "Male"
	)
	else
	(
		sex = "Female"
		debugPrint "Female"
	)
	
	--if we can't find an object in the scene matching the list of names in the arcNameList[1][...] array then we set the value in the arcNameList[4][...] array to be '[**NO_itemname**]'
	--otherwise we use the name from the arcNameList[1][...] but strip the arcGui_ prefix off so its nice and neat.
	--This is then used to populate the arcGui selection listbox
--***********************************************************************************************************************************************************	
--	MAYBE INSTEAD OF HARDCODING 14 WE CAN TAKE THE ITEM FROM THE ARCLISTARRAY AND IF IT DOESNT HAVE THE _R_ CHARACTER THEN WE USE IT
--***********************************************************************************************************************************************************	
	--for i = 1 to 14 do
	
	obList = #()
	obToArcNameMapping = #(
		#(), --oblist index
		#() --arcNamelist[1]
		) --we will use this to map the oblist to the arcNameList count
	
	
		
	for i = 1 to arcNameList[1].count do
	(
		if (substring arcNameList[1][i] 10 3) != "_R_" do 
		(
			append obList arcNameList[1][i]
		)
	)
	
	for i = 1 to obList.count do --build a mapping between the arcNameList and the obList
	(
		for p = 1 to arcNameList[1].count do 
		(
			if arcNameList[1][p] == obList[i] do 
			(
				append obToArcNameMapping[1] i
				append obToArcNameMapping[2] p
			)
		)
	)
	

	for i = 1 to obList.count do
	(
			--ob = getNodeByName arcNameList[1][i]
			ob = getNodeByName obList[i]
			if ob == undefined then
			(
				--itemName = substring arcNameList[1][i] 11 50	
				itemName = substring obList[i] 11 -1
				prefix = "[**NO_"
				suffix = "**]"
				arcBit = (prefix+itemName+suffix)
				thisIndex = undefined
				for a = 1 to arcNameList[1].count do 
				(
						if arcNameList[1][a] == obList[i] do 
						(
							thisIndex = a
							--print (obList[i]+" index "+(a as string))
						)
				)
				
				--arcNameList[4][i] = arcBit
				
				arcNameList[4][thisIndex] = arcBit
				--now we need to rename the obList version
				
				obList[i] = arcBit
			)
			else
			(
				numberOfGuis = (numberOfGuis + 1)
				obName = substring ob.name 11 50
				thisIndex = undefined
				for a = 1 to arcNameList[1].count do 
				(
						if arcNameList[1][a] == obList[i] do 
						(
							thisIndex = a
							--print (obList[i]+" index "+(a as string))
						)
				)
				
				--arcNameList[4][i] = obName
				arcNameList[4][thisIndex] = obName
			
				obList[i] = obName
			)
	)
	
	--print ("arcNameList[4].count: "+(arcNameList[4].count as string))
-- DO I NEED THIS NOW?	
for i = 1 to arcNameList[4].count do 
(
	--print arcNameList[4][i]
	if arcNameList[4][i] == undefined do
	(
		arcNameList[4][i] = "undefined"
	)
)
		
	debugPrint ("numberOfGuis = "+(numberOfGuis as string))
--The ArcGUI tab rollout
	rollout arcGuiRoll "ArcGUI" 
	(											
		hyperlink lnkHelp "Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Build_Facial_Rig" align:#right color:(color 20 20 255) hoverColor:(color 255 255 255) visitedColor:(color 0 0 255)

		checkBox chkDebugPrnt "DebugPrint" pos:[165, 07] checked:false tooltip:"Check to enable debug print output."
		
-- 		label riggingStage "Next step" style_sunkenedge:false pos:[8,5] width:230 height:17 

-- 		listbox lbxArcList "ArcGUIs:" pos:[10, 11] width:140 items:arcNameList[4] height:16 selection:selectedArcGuiItem
		listbox lbxArcList "ArcGUIs:" pos:[10, 11] width:140 height:obList.count items:obList height:16 selection:selectedArcGuiItem

		button btnArcGen "<--Create Selected Gui " pos:[165,27] width:120 height:25
		button btnArcMirror "Mirror ArcGuis" pos:[165,59] width:120 height:25 tooltip:"Create a mirrored version of the currently selected Gui"
		
		groupbox grpLib "GUI - Library" pos:[160,85] width:130 height:50
		button btnArcLoadLib "Load" pos:[170,101] width:50 height:25 tooltip:"Load a predefined set of ArcGui objects with default transforms."
		button btnArcSaveLib "Save" pos:[230,101] width:50 height:25 tooltip:"Save the current ArcGui's to the library for use as defaults in future."
		
		groupbox grpLcl "GUI - Local" pos:[160,137] width:130 height:50
		button btnArcLoadLcl "Load" pos:[170,153] width:50 height:25 tooltip:"Load ArcGui's previously saved from the current scenes folder."
		button btnArcSaveLcl "Save" pos:[230,153] width:50 height:25 tooltip:"Save the current ArcGui's to the current scenes folder."
		
		groupBox grpReposition "Match Positions" pos:[160, 190] width:130 height:50 
		button btnAutoPos "Auto position GUI" pos:[170,207] width:110 height:25 tooltip:"Attempt to align eyelid to eye or eye to eyelid"
				
		-- by using selectedArcItem as the index for the image to use we should in theory get the image to change when the user changes selection
		--bitmap guideBmp fileName:arcNameList[5][1] pos:[18, 260] width:256 height:256 
		
-- 		bitmap guideBmp fileName:arcNameList[5][1] pos:[18, (lbxArcList.pos[2] + lbxArcList.Height +30 )] width:256 height:256 
		bitmap guideBmp fileName:arcNameList[5][1] pos:[18, (lbxArcList.pos[2] + (if lbxArcList.Height < 200 then (200 + 30) else (lbxArcList.Height + 30)) )] width:256 height:256 
		
		--button btnHelpCurrentGUI "Help for GUI" pos:[20,518] width:120 height:25 tooltip:"Open wiki page related to current gui."
		button btnHelpCurrentGUI "Help for GUI" pos:[20, (guideBmp.pos[2] + 260)] width:120 height:25 tooltip:"Open wiki page related to current gui."

		--button btnRePick "Pick Geo" pos:[165,518] width:120 height:25 tooltip:"Initialise the tool to use the currently selected head mesh"
		button btnRePick "Pick Geo" pos:[165, (guideBmp.pos[2] + 260)] width:120 height:25 tooltip:"Initialise the tool to use the currently selected head mesh"
		
		--button btnRigAll "Generate all Rigging" pos:[18,548] width:267 height:25 tooltip:"Generate FaceFX sliders and disconnect duplicate ambient joysticks"
		button btnRigAll "Generate all Rigging" pos:[18, (guideBmp.pos[2] + 290)] width:267 height:25 tooltip:"Generate FaceFX sliders and disconnect duplicate ambient joysticks"
		
			
		groupBox grpCleanup "Cleanup" pos:[10, (btnRigAll.pos[2] + 27)] width:280 height:80 
		button btnRemoveTemplate "Remove Template Data" pos:[18, (grpCleanup.pos[2] + 18)] width:267 height:25 tooltip:"Remove Template Head data"
	
		button btnRemoveExistingRig "Remove Existing Rig" pos:[18, (btnRemoveTemplate.pos[2] + 30)] width:267 height:25 tooltip:"Remove Existing Rig"
		
			
		on arcGuiRoll open do --this forces the bitmap to update to the correct image rather than keeping the last displayed one
		(
			
			faceRiggerDialogPosLoad()
-- 			faceRiggerDialogPosRec()
			countGuis()

			print ("guiCnt = "+(guiCnt as String))
				
				if selectedArcGuiItem == undefined do 
				(
					selectedArcGuiItem = 1
				)
-- 				guideBmpFileName = arcNameList[5][selectedArcGuiItem] 
-- 				
-- 				btnGuideBmp.images = #(guideBmpFileName, undefined, 1,1,1,1,1 )
				
			guideBmp.fileName = arcNameList[5][selectedArcGuiItem] 
			
			allGuiPresent = false
			if guiCnt == arcNameArray.count do
			(
				allGuiPresent = true
				
				faceRiggerDialogPosRec()
			)
			
		
			--set states for buttons if geo is undefined
			btnArcGen.enabled = enabledState
			btnArcMirror.enabled = enabledState
			btnArcLoadLib.enabled = enabledState
			btnArcSaveLib.enabled = enabledState
			btnArcLoadLcl.enabled = enabledState
			btnArcSaveLcl.enabled = enabledState
			btnAutoPos.enabled = enabledState
			btnRigAll.enabled = allGuiPresent
			lbxArcList.enabled = enabledState
		)
		
		
		on chkDebugPrnt changed theState do
		(
			faceRiggerDialogPosRec()
			if chkDebugPrnt.state == false then
			(
				debugPrintVal = false
				print "Debug printing disabled."
			)
			else
			(
				debugPrintVal = true
				print "Debug printing enabled."
			)
		)
	
		on btnAutoPos pressed do
		(
			faceRiggerDialogPosRec()
			selectedItem = lbxArcList.selection
			
-- 			thisGui = getNodeByName (arcNamelist[1][selectedArcGuiItem])
			thisGui = $
			
			if (thisGui.name == "arcGUI_FB_UpperLipRoot" ) then
			(
				nodeA = getNodeByName "arcGUI_FB_Jaw"
				if nodeA != undefined then
				(
					nodeB = getNodeByName "arcGUI_FB_UpperLip"
					if nodeB != undefined then
					(
						tgtObj = thisGui
						YpercVal = 0.36

						rootPosition nodeA nodeB tgtObj YpercVal 
					)
					else
					(
						messagebox ("arcGUI_FB_UpperLip is required.") beep:true
					)
				)
				else
				(
					messagebox ("arcGui_FB_Jaw is required.") beep:true
				)
			)
			else
			(
				if (thisGui.name == "arcGUI_FB_LowerLipRoot" ) then
				(
					nodeA = getNodeByName "arcGUI_FB_Jaw"
					if nodeA != undefined then
					(
						nodeB = getNodeByName "arcGUI_FB_LowerLip"
						if nodeB != undefined then
						(
							tgtObj = thisGui
							YpercVal = 0.44
							
							rootPosition nodeA nodeB tgtObj YpercVal 
						)
						else
						(
							messagebox ("arcGUI_FB_LowerLip is required.") beep:true
						)
					)
					else
					(
						messagebox ("arcGui_FB_Jaw is required.") beep:true
					)
				)
				else
				(
					--ok first we need to find the current gui
		-- 			arcGuiIndex = lbxArcList.selection
					selectedItem = lbxArcList.selection
					arcGuiIndex = undefined
					for i = 1 to obToArcNameMapping[2].count do 
					(
						if selectedItem == obToArcNameMapping[1][i] do 
						(
							arcGuiIndex = obToArcNameMapping[2][i]
						)
					)
					currentGui = getNodeByName (arcNamelist[1][arcGuiIndex]) 
					--print ("Current gui = "+currentGui.name)
					if (substring currentGui.name 11 1) == "L" then
					(
						--were left
						side = "L"
						--now we need to find if its an eye 
						if (substring currentGui.Name 13 3) == "Eye" then
						(
							--ok we want to position to the eye lid
							lidNode = getNodeByName ("arcGUI_FB_"+side+"_Lid_Upper")
							if lidNode == undefined then
							(
								messagebox ("Please ensure your "+side+"_Lid_Upper node has been created.")
							)
							else
							(
								currentGui.transform = lidNode.transform
								print ("Matching "+currentGui.name+" with "+lidNode.name)
							)
						)
						else
						(
							if (substring currentGui.Name 13 3) == "Lid" then
							(
								--ok we want to position
								eyeNode = getNodeByName ("arcGUI_FB_"+side+"_Eye")
								if eyeNode == undefined then
								(
									messagebox ("Please ensure your "+side+"_Eye node has been created.")
								)
								else
								(
									currentGui.transform = eyeNode.transform
									print ("Matching "+currentGui.name+" with "+eyeNode.name)
								)						
							)
							else
							(
								messagebox ("WARNING! This can only be run on left or right eye or lid nodes.") beep:true
							)
						)
					)
					else
					(
						if (substring currentGui.name 11 1) == "R" then
						(
							--we're right
		-- 					side = "Right"
							side = "R"
							
							if (substring currentGui.Name 13 3) == "Eye" then
							(
								--ok we want to position to the eye lid
								lidNode = getNodeByName ("arcGUI_FB_"+side+"_Lid_Upper")
								if lidNode == undefined then
								(
									messagebox ("Please ensure your "+side+"_Lid_Upper node has been created.")
								)
								else
								(
									currentGui.transform = lidNode.transform
									print ("Matching "+currentGui.name+" with "+lidNode.name)
								)
							)
							else
							(
								if (substring currentGui.Name 13 3) == "Lid" then
								(
									--ok we want to position
									eyeNode = getNodeByName ("arcGUI_FB_"+side+"_Eye")
									if eyeNode == undefined then
									(
										messagebox ("Please ensure your "+side+"_Eye node has been created.")
									)
									else
									(
										currentGui.transform = eyeNode.transform
										print ("Matching "+currentGui.name+" with "+eyeNode.name)
									)						
								)
								else
								(
									messagebox ("WARNING! This can only be run on left or right eye or lid nodes.") beep:true
								)
							)					
						)
						else
						(
							messagebox ("WARNING! This can only be run on left or right eye or lid nodes.") beep:true
						)
					)
				)
			)
		)
		
		on lbxArcList selected selectedItem do
		(
			faceRiggerDialogPosRec()
			print ("Oblist: "+(obList as string))
			
 			debugPrint ("selected index ="+(selectedItem as string))
-- 			thisPan = GetCommandPanelTaskMode()
				
-- 			setCommandPanelTaskMode #create -- Create Panel
			
			arcGuiIndex = undefined
			for i = 1 to obToArcNameMapping[2].count do 
			(
-- 				print ("obToArcNameMapping[1]["+(i as string)+"] :"+(obToArcNameMapping[1][i] as string))
-- 				print ("obToArcNameMapping[2]["+(i as string)+"] :"+(obToArcNameMapping[2][i] as string))
				if selectedItem == obToArcNameMapping[1][i] do 
				(
					selectedItem = obToArcNameMapping[2][i]
				)
			)

			guideBmp.fileName = arcNameList[5][selectedItem]

			selectedArcGuiItem = selectedItem
-- 			guiToShow = getNodeByName arcNameList[1][selectedItem]
-- 			guiDisplay guiToShow 
			
			print ("guiToShow = "+arcNameList[1][selectedItem])
			guiDisplay arcNameList[1][selectedItem]
			
-- 			setCommandPanelTaskMode thisPan
		)
		
		on btnArcGen pressed do
		(
			faceRiggerDialogPosRec()
			guiRad = 0.0215 --set default gui radius
-- 			arcGuiIndex = lbxArcList.selection
			selectedItem = lbxArcList.selection
			arcGuiIndex = undefined
			for i = 1 to obToArcNameMapping[2].count do 
			(
				if selectedItem == obToArcNameMapping[1][i] do 
				(
					arcGuiIndex = obToArcNameMapping[2][i]
				)
			)			
			debugPrint (arcNamelist[1][arcGuiIndex]) 
			
			isArcExistingObj = getNodeByName (arcNamelist[1][arcGuiIndex]) 
			debugPrint ("isArcExistingObj = "+(isArcExistingObj as string)) 
				
			if isArcExistingObj != undefined then
			(
				if queryBox ("Do you want to regenerate "+arcNamelist[1][arcGuiIndex]+"?") beep:true do
				(
					--run the generator
					delete isArcExistingObj
					thisGui = arcGuiCreation arcNamelist[1][arcGuiIndex] arcGuiIndex guiRad
					
-- 					limitGui thisGui --add float limits to the gui
					
-- 					riggingStageEvaluator()
					facialToolUI()
				)
			)	
			else
			(
				debugPrint ("Attempting arcGuiCreation with "+(arcNamelist[1][arcGuiIndex]  as string)+" and "+(arcGuiIndex as string ))
				thisGui = arcGuiCreation arcNamelist[1][arcGuiIndex] arcGuiIndex guiRad
-- 				limitGui thisGui --add float limits to the gui					
-- 				riggingStageEvaluator()
				facialToolUI()
			)
			
		)
		
		on btnArcMirror pressed do
		(
			faceRiggerDialogPosRec()
			thisGui = undefined 
			--we need to first test that all guis have been made. We will do this by testing the count of all guis in scene and if they match the no of items in the listbox
			local aObjects = #()
					
			for obj in objects do
			(
				if substring obj.name 1 6 == "arcGUI" do
				(
					append aObjects obj
				)
			)
			
			local arcCount = aObjects.count
			
-- 			format ("arcCount: "+(arcCount as string)+"\n"+"arcNameList[4].count: "+(arcNameList[4].count as string)+"\n")

-- 		
-- 			format ("obToArcNameMapping[1].count: "+(obToArcNameMapping[1].count as string)+"\n"+"obToArcNameMapping[2].count: "+(obToArcNameMapping[2].count as string)+"\n")
-- 			
-- 			if arcCount == obToArcNameMapping[1].count then
			if arcCount >= obToArcNameMapping[1].count then
-- 			if (substring arcNameList[4][14] 1 6) != "[**NO_" then
			(
				countGuis()
-- 				if guiCnt != arcNameList[1].count then
-- 				if guiCnt != obList.count then
-- 				(
					--this basically means all left and centre guis are here so we need to mirror them
					if queryBox "Click Yes to mirror all or No to mirror selected." beep:true then
					(
						--run mirror on EVERYTHING
-- 						for index = 1 to 14 do
						print ("oblist.count:"+(obList.count as string))
						for index = 1 to obList.count do
						(							
							thisGui = undefined
							--use the mapping array to take index then find the corresponding arcnamelist version index
						
							arcGuiIndex = undefined
							for i = 1 to obToArcNameMapping[2].count do 
							(
								if index == obToArcNameMapping[1][i] do 
								(
									arcGuiIndex = obToArcNameMapping[2][i]
								)
							)	
											
							
							if (substring arcNamelist[1][arcGuiIndex] 10 3) == "_L_" do 
							(
								print ("Mirroring "+arcNamelist[1][arcGuiIndex])
								
								mirrorGui geo arcNamelist[1][arcGuiIndex] arcGuiIndex --do the actual mirroring
								
								origGuiName = arcNamelist[1][arcGuiIndex]
								mirrorNameA = (substring origGuiName 1 10)
								mirrorNameB = (substring origGuiName 12 -1)
								mirrorName = (mirrorNameA+"R"+mirrorNameB)
								
								print ("MirrorName = "+mirrorName)
								thisGui = getNodeByName mirrorName
								
								if thisGui != undefined then 
								(
									--messagebox ("limiting mirror: "+thisGui.name)
-- 									limitGui thisGui
								)
								else
								(
									print ("Couldn't find Node "+mirrorName)
									messagebox ("Couldn't find Node "+mirrorName)
								)
							)
						)
						debugPrint "Mirroring complete."
					)
					else
					(
						--we obviously wanna mirror manually
-- 						arcGuiIndex = lbxArcList.selection
						selectedItem = lbxArcList.selection
						arcGuiIndex = undefined
						for i = 1 to obToArcNameMapping[2].count do 
						(
							if selectedItem == obToArcNameMapping[1][i] do 
							(
								arcGuiIndex = obToArcNameMapping[2][i]
							)
						)							
						
-- 						print ("Mirroring "+arcNamelist[1][arcGuiIndex])
						
						mirrorGui geo arcNamelist[1][arcGuiIndex] arcGuiIndex

						origGuiName = arcNamelist[1][arcGuiIndex]
						mirrorNameA = (substring origGuiName 1 10)
						mirrorNameB = (substring origGuiName 12 -1)
						mirrorName = (mirrorNameA+"R"+mirrorNameB)
						thisGui = getNodeByName mirrorName
						
-- 						limitGui thisGui						
					)
-- 				)
-- 				else
-- 				(
-- 					messageBox "It seems all guis are present so skipping mirror."
-- 				)
			)
			else
			(
				messagebox ("Mirroring can only be performed once all initial gui's have been created.") beep:true
			)
			facialToolUI()			
		)
		
		on btnArcLoadLib pressed do
		(
			faceRiggerDialogPosRec()
			if maxfilename == "" then
			(
				messageBox "This scene is not saved. Cannot find matching Gui file." title:"WARNING!" beep:true
			)
			else
			(
				loadArcGuisLib geo
				facialToolUI()
			)
		)
		
		on btnArcSaveLib pressed do
		(
			faceRiggerDialogPosRec()
			countGuis()
			if guiCnt != arcNameList[1].count then--check to see if all guis are present
			(
				debugPrint ("guiCnt = "+(guicnt as string))
				messageBox "Please ensure all guis have been generated (and mirrored) before saving."
			)
			else
			(
				if maxfilename =="" then
				(
					messageBox "Please save your scene before saving Gui to library." title:"WARNING!" beep:true
				)
				else
				(
					saveArcGuisLib geo headRoot
				)
			)
		)
		
		on btnArcLoadLcl pressed do
		(
			faceRiggerDialogPosRec()
			if maxfilename == "" then
			(
				messageBox "This scene is not saved. Cannot find matching Gui file." title:"WARNING!" beep:true
			)
			else
			(
				loadArcGuisLcl geo
				facialToolUI()
			)
		)
		
		on btnArcSaveLcl pressed do
		(
			faceRiggerDialogPosRec()
			countGuis()
			if guiCnt != arcNameList[1].count then--check to see if all guis are present
			(
				debugPrint ("guiCnt = "+(guicnt as string))
				messageBox "Please ensure all guis have been generated (and mirrored) before saving."
			)
			else
			(
				if maxfilename =="" then
				(
					messageBox "Please save your scene before saving Gui to library." title:"WARNING!" beep:true
				)
				else
				(
					saveArcGuisLcl geo headRoot
				)
			)
		)		
				
		
		on btnRePick pressed do
		(
			faceRiggerDialogPosRec()
-- 			debugPrint "refresh"
			
			geo = pickObject  message:"Pick head geo..." prompt:"Pick head geo" select:true 
			print ("Picked "+(geo as string))
-- 				geo = $

			if geo != undefined then
			(
				lbxArcList.enabled = true		
				selSize = selection as array
				if selSize.count != 1 then
				(
					messageBox "Please pick only one object and try again."
				)
				else
				(
					if (classof geo.baseObject == Editable_Poly )then
					(
						headValid = false
						headPrefix = (substring geo.name 1 5 ) --should give "head_"
						afterNumber = (substring geo.name 9 1 ) --should give "_"
						if headPrefix == "head_" do (headValid = true)
						if headPrefix == "Head_" do (headValid = true)
						
						lowerName = (toLower(headPrefix)) 
							format ("lowercase name: "+lowerName+"\n")
						if lowerName == "head_" do (headValid = true)						
						
						if headValid != true then
						(
							messageBox "Geometry naming pattern is incorrect - first 4 character should be head "
						)
						else
						(
							if geo.name.count <= 9 then
							(
								messageBox "Geometry naming pattern is incorrect."
							)
							else
							(
								if $SKEL_Head != undefined then
								(
									--facialToolUI()
									enabledState = true
									
									--ok we want to hide the none selected meshes now
									for o in objects do 
									(
										if o != geo do 
										(
											hide o
										)
									)
									
									--now we want to freeze the geo
									
									freeze geo
								)
								else
								(
									messageBox "Please ensure there is a SKEL_Head bone in the scene."
								)
							)
						)
					)
					else
					(
						messageBox "Please pick the head geo and try again (Must be edit poly)."
					)
				)
			)
			else
			(
				messageBox "Please pick the head geo and try again."
			) 
-- 					filein (RsConfigGetWildWestDir() + "script/3dsMax/Characters/Rigging/ambientFacial/faceRigger_facialArraysAndVariables.ms")
					filein (RsConfigGetWildWestDir() + varFilePath)
-- 					filein varFilePath

					facialToolUI()

				)	
		
		on btnHelpCurrentGUI  pressed do 
		(
			faceRiggerDialogPosRec()
-- 			lbxItem = lbxArcList.selection
			selectedItem = lbxArcList.selection
			lbxItem = undefined
			for i = 1 to obToArcNameMapping[2].count do 
			(
				if selectedItem == obToArcNameMapping[1][i] do 
				(
					lbxItem = obToArcNameMapping[2][i]
				)
			)				
			
			currentGui = arcNameList[5][lbxItem] 
			
			print ("CurrentGui = "+(currentGui as string))
			guiName = (filterString currentGui "/")
			guiNameCount = guiname.count
			subName = guiName[guiNameCount]
			subName2 = (filterstring subName ".")
			subName = subName2[1]
			
			address = ("https://devstar.rockstargames.com/wiki/index.php/Ambient_Facial_"+(subName) )
				print ("Address = "+address)
				
			ShellLaunch address ""

-- 			messagebox (address)
			
-- 			hyperlink lnkHelp "Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Character_Quick_Skin_Tool" align:#right color:(color 20 20 255) hoverColor:(color 255 255 255) visitedColor:(color 0 0 255)
		)
				
		on btnRigAll pressed do 
		(
			
			faceRiggerDialogPosRec()
			
			--first off set slider to 0 and remove keys
			slidertime = 0f
			killKeys()
			
			callbacks.removeScripts id:#RsGlobalCallbacks --turn off the do you want to save this p4 shit commands
			
			saveArcGuisLcl geo headRoot 
			
			faceRiggerDialogPosRec()
			masterStart = timestamp()
			
			parentGuis headRoot
			countGuis()
			if guiCnt != arcNameList[1].count then--check to see if all guis are present
			(
				debugPrint ("guiCnt = "+(guiCnt as string))
				messageBox "Please ensure all guis have been generated (and mirrored) before frigging."
			)
			else
			(
				unfreeze geo
				
				--facial bones
				createFacialBones geo
				--facial joysticks
					if jsCount != facialJoysticks.count then
					(
						uiName = undefined
						if faceType != "Human B-Rig" then
						(
							uIName = "Ambient_UI"
						)
						else
						(
							uIName = "faceControls_FRAME"
						)
						
						existingFaceUI = (getNodebyName uIName)
						if existingFaceUI == undefined do
						(
							debugPrint "bloop"
							createFaceUI()
						)
						
						existingFaceUI = (getNodebyName uIName)
						
						--toolFileName is used to find the file revision to version with
-- 						toolFileName = getThisScriptFilename()
						
						versionTag = ("Generated with tool revisions:"+"\r\n")
						versionNo = undefined
						
						for toolfileName in toolFileNameArray do 
						(
						
							versionTagNumber = getToolRevision toolFileName
							
							if versionNo == undefined then
							(
								versionNo = ((versionTagNumber as string))
							)
							else
							(
								versionNo = (versionNo + "."+(versionTagNumber as string))
							)
							versionTag = (versionTag+(toolFileName+" revision: "+(versionTagNumber as string)+"\r\n"))
						)
						
						versionTag = (versionTag+("Master revision: "+(versionNo as string)+"\r\n"))
						setUserPropBuffer existingFaceUI versionTag
					)
					else
					(
						if controlNames[1] == undefined do
						(
							debugPrint "bleep"
							for i = 1 to controlNames.count do --this repopulates the controlnames array if joysticks are already present
							(
								jsControl = facialJoysticks[i].jsName
								if jsControl != undefined do
								(
									controlNames[i] = jsControl
									debugPrint ("adding "+facialJoysticks[i].jsName+" to controlNames with index of "+(i as string))
								)
							)
						)
					)
				--multipliers
					for i = 1 to controlNames.count do
					(
-- 						if controlNames[1] == undefined then
						if controlNames[i] == undefined then
						(
							messagebox ("controlNames[1] == undefined")
-- 							for i = 1 to controlNames.count do --this repopulates the controlnames array if joysticks are already present
-- 							(
								jsControl = facialJoysticks[i].jsName
								if jsControl != undefined then
								(
									controlNames[i] = jsControl
									Print ("adding "+facialJoysticks[i].jsName+" to controlNames with index of "+(i as string))
								)
								else
								(
									Print ("Failed adding "+facialJoysticks[i].jsName+" to controlNames with index of "+(i as string)+" as this could not be found")	
								)
-- 							)
						)				
						else
						(
-- 							print ("controlNames["+(i as string)+"] == "+(controlNames[i] as string))
-- 								break()
						)
					)
					controlNameCount = controlNames.count
					
					if controlNames[controlNameCount] != undefined then
					(
						--query if the current joystick has custom attributes and if it doesnt then we need to add the multipliers
						--we only query the first, as the createMultipliers fn generates multipliers for all joysticks.
						
-- print ("Looking for js "+(controlNames[controlNameCount]))						
						jsObject = (getNodeByName controlNames[controlNameCount])
													
		-- 				if controlNames[controlNameCount].modifiers[#Attribute_Holder] == undefined do
						if jsObject.modifiers[#Attribute_Holder] == undefined do
						(
							createMultipliers geo 
						)
					)
					else
					(
						messageBox "Cannot create multipliers as Joysticks do not appear to be present." title:"WARNING!" beep:true
					)
				--createExpression
					start = timestamp()					
					joystickHookup()
					end = timeStamp()
					format "Processing joystickHookup took % seconds\n" ((end - start) / 1000.0)
					ng = ((end - start) / 1000.0)
					procTime1 =  ("Processing joystickHookup took "+(ng as string)+" seconds\n")
					
					start = timestamp()					
					cleanControllers()	
					end = timeStamp()
					format "Processing cleanControllers took % seconds\n" ((end - start) / 1000.0)
					ng = ((end - start) / 1000.0)
					procTime2 =  ("Processing cleanControllers took "+(ng as string)+" seconds\n")
					
					start = timestamp()
					createFacialLayers()
					end = timeStamp()
					format "Processing createFacialLayers took % seconds\n" ((end - start) / 1000.0)
					ng = ((end - start) / 1000.0)
					proctime3 =  ("Processing createFacialLayers took "+(ng as string)+" seconds\n")
					
					start = timestamp()
				--addBones
					if faceBoneList[2].count == faceBoneList[1].count then
					(
						addBonesToGeo geo
					)
					else
					(
						messagebox "Warning! Not all bones found..."
						print "---------------------------------"
						for i = 1 to faceBoneList[1].count do 
						(
							print faceboneList[1][i]
						)
						print "================================================="
						for i = 1 to faceBoneList[2].count do 
						(
							print faceboneList[2][i]
						)
						
						print "---------------------------------"
						
						break()
					)
					
					end = timeStamp()
					format "Processing addBonesToGeo took % seconds\n" ((end - start) / 1000.0)
					ng = ((end - start) / 1000.0)
					proctime4 =  ("Processing addBonesToGeo took "+(ng as string)+" seconds\n")
					
				--setDefAttr
					start = timestamp()
					
					if sex == undefined do 
					(
						guessSkelFolder = (theProjectRoot + "tools/wildwest/script/3dsMax/Characters/Rigging/ambientFacial/")
				
						cattFile = getOpenFileName caption:"Choose your attribute file" filename:(guessSkelFolder) types:"Atr file (*.atr)|*.atr|All Files (*.*)|*.*|"
						if cattFile != undefined then
						(
							setAttributes cattFile
							facialToolUI()				
						)
						else
						(
							MessageBox "Warning couldn't find the specified file..."
						)						
					)
					
					--now rename 3lateral gui names back
					if faceType == "Human B-Rig" then
					(
						for i = 1 to ThreeLatJSNaming.count do 
						(
							jsNode = getNodeByName ThreeLatJSNaming[i][2]
							jsNode.name = ThreeLatJSNaming[i][1]
						)
					)
					
					if sex == "Male" then
					(
						debugPrint "Setting Male defaults"
						setAttributes defaultAttrFileM
					)
					else
					(
						debugPrint "Setting Female defaults"
						setAttributes defaultAttrFileF
					)
					
					--now we'll run the cleanup fn which gets brought in cvia variables file which remove unneeded joysticks for horse
					if runCleanUpFN == true do
					(
						cleanUpFn()
					)
					
					end = timeStamp()
					format "Processing setAttributes took % seconds\n" ((end - start) / 1000.0)
					ng = ((end - start) / 1000.0)
					proctime5 =  ("Processing setAttributes took "+(ng as string)+" seconds\n")
			)			
			
			start = timestamp()
			
--			if queryBox ("Do you want to generate FaceFX sliders?") beep:true title:"FaceFX Gen" then
--			(
-- 				createFaceFX = true
--			)
--			else
--			(
--				createFaceFX = false
--			)
			
			if createFaceFX == true do 
			(
				with redraw off  
				(
					fileIn (theWildWest+"script/3dsMax/Characters/Rigging/ambientFacial/faceRigger_genFaceFXSliders.ms")		
				)
			)
			end = timeStamp()
					format "Processing genFaceFx took % seconds\n" ((end - start) / 1000.0)
					ng = ((end - start) / 1000.0)
					proctime6 =  ("Processing genFaceFx took "+(ng as string)+" seconds\n")
-- messagebox ("Remember to turn alpha gui generation back on!") beep:true
					start = timestamp()
-- 			filein (theWildWest+"script/3dsMax/Characters/Rigging/ambientFacial/faceRigger_convertStandardGuiToAlphaPlanes.ms")
					end = timeStamp()
					format "Processing alphaGui took % seconds\n" ((end - start) / 1000.0)
					ng = ((end - start) / 1000.0)
					proctime7 =  ("Processing alphaGui took "+(ng as string)+" seconds\n")
					
					print proctime1
					print proctime2
					print proctime3
					print proctime4
					print proctime5
					print proctime6
					print proctime7
			
			currObj = selection as array		
			clearSelection()		
			for o in objects do 
			(
				if (substring o.name 1 3) == "FB_" do 
				(
					selectmore o
				)
			)
			
			--this will resolve bone tagging
			fileIn (RsConfigGetWildWestDir() + "script/3dsMax/Characters/Rigging/usefulScripts/addExportTransformUDPTags.ms")
			
			sliderTime = 0
			
						
			--now add in the FACIAL_facialRoot node
			fileIn (theWildWest+"script/3dsMax/Characters/Rigging/ambientFacial/faceRigger_addFacialFaceRootNode.ms")	
			
			select currObj
			masterEnd = timestamp()
			format "Total Processing  took % seconds\n" ((masterend - masterstart) / 1000.0)
					ng = ((masterend - masterstart) / 1000.0)
					print ("Total Processing took "+(ng as string)+" seconds\n")					
					messagebox ("Total Processing took "+(ng as string)+" seconds\n")

			try (destroyDialog faceRigger)catch()	

			filein (theProjectRoot +"/tools_ng/dcc/current/max2012/scripts/pipeline/util/global_callbacks.ms") --turn callbacks back on
		)
		
		on btnRemoveTemplate pressed do
		(
			filein (RsConfigGetWildWestDir() +"script\\3dsMax\\Characters\\Rigging\\ambientFacial\\removeGuideHead.ms")
		)
		
		on btnRemoveExistingRig  pressed do 
		(
				filein (RsConfigGetWildWestDir() +"script\\3dsMax\\Characters\\Rigging\\ambientFacial\\removeOldRigData.ms")
		)		
	)--end arcGuiRoll	

-------------------------------------------------------------------------------------------------------------------------	
-- 			--The Facial Rig tab rollout
-- 				rollout facialRigRoll "Debug: Facial Rig"
-- 				(
-- 					hyperlink lnkHelp "Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Build_Facial_Rig" align:#right color:(color 20 20 255) hoverColor:(color 255 255 255) visitedColor:(color 0 0 255)

-- 			-- 		label riggingStage "Next step" style_sunkenedge:false pos:[8,5] width:230 height:17 
-- 					
-- 					
-- 					button btnFacialBones "Create Facial Bones" width:170 height:25
-- 					button btnFacialJoysticks "Create Joysticks" width:170 height:25
-- 					button btnMultipliers "Create Multipliers" width:170 height:25

-- 					on facialRigRoll open do --this forces the label to update
-- 					(
-- 						faceRiggerDialogPosRec()
-- 			-- 			riggingStage.text = riggingStageLabel
-- 					)
-- 					
-- 					on btnFacialBones pressed do
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						createFacialBones geo
-- 						LastSubRollout = 2 --this forces the reload of the ui to bring us back to tab 2
-- 						facialToolUI()
-- 					)
-- 					on btnFacialJoysticks pressed do
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						LastSubRollout = 2 --this forces the reload of the ui to bring us back to tab 2
-- 						if jsCount != facialJoysticks.count then
-- 						(
-- 							createFaceUI()
-- 						)
-- 						else
-- 						(
-- 							if controlNames[1] == undefined do
-- 							(
-- 								for i = 1 to controlNames.count do --this repopulates the controlnames array if joysticks are already present
-- 								(
-- 			-- 						jsControl = (getNodeByName facialJoysticks[i].jsName)
-- 									jsControl = facialJoysticks[i].jsName
-- 									if jsControl != undefined do
-- 									(
-- 										controlNames[i] = jsControl
-- 										debugPrint ("adding "+facialJoysticks[i].jsName+" to controlNames with index of "+(i as string))
-- 									)
-- 								)
-- 							)
-- 						)
-- 						facialToolUI()
-- 					)
-- 					on btnMultipliers pressed do
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						LastSubRollout = 2 --this forces the reload of the ui to bring us back to tab 2
-- 						for i = 1 to controlNames.count do
-- 						(
-- 							if controlNames[1] == undefined do
-- 							(
-- 								for i = 1 to controlNames.count do --this repopulates the controlnames array if joysticks are already present
-- 								(
-- 			-- 						jsControl = (getNodeByName facialJoysticks[i].jsName)
-- 									jsControl = facialJoysticks[i].jsName
-- 									if jsControl != undefined then
-- 									(
-- 										controlNames[i] = jsControl
-- 										debugPrint ("adding "+facialJoysticks[i].jsName+" to controlNames with index of "+(i as string))
-- 									)
-- 									else
-- 									(
-- 										debugPrint ("Failed adding "+facialJoysticks[i].jsName+" to controlNames with index of "+(i as string)+" as this could not be found")	
-- 									)
-- 								)
-- 							)				
-- 							
-- 						)
-- 						controlNameCount = controlNames.count
-- 						if controlNames[controlNameCount] != undefined then
-- 						(
-- 							--query if the current joystick has custom attributes and if it doesnt then we need to add the multipliers
-- 							jsObject = (getNodeByName controlNames[controlNameCount])
-- 			-- 				if controlNames[controlNameCount].modifiers[#Attribute_Holder] == undefined do
-- 							if jsObject.modifiers[#Attribute_Holder] == undefined do
-- 							(
-- 								createMultipliers geo 
-- 							)
-- 						)
-- 						else
-- 						(
-- 							messageBox "Cannot create multipliers as Joysticks do not appear to be present." title:"WARNING!" beep:true
-- 						)
-- 						facialToolUI()
-- 					)
-- 				)--end facialRigRoll	

-- 			-------------------------------------------------------------------------------------------------------------------------	
-- 			--The Hookup tab rollout
-- 				rollout hookupRoll "Debug: Hookup"
-- 				(
-- 					hyperlink lnkHelp "Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Build_Facial_Rig" align:#right color:(color 20 20 255) hoverColor:(color 255 255 255) visitedColor:(color 0 0 255)

-- 			-- 		label riggingStage "Next step" style_sunkenedge:false pos:[8,5] width:230 height:17 
-- 					
-- 					button btnCrExpr "Create Expressions" width:170 height:25
-- 					button btnAddBones "Add Bones to mesh" width:170 height:25
-- 					button btnSetDefAttr "Set default attributes" width:170 height:25
-- 					button btnSaveAttr "Save attributes" width:170 height:25
-- 					button btnLoadAttr "Load attributes" width:170 height:25
-- 			-- 		button btnHook6 "Cleanup" width:170 height:25
-- 					
-- 					button btnfRig "f-Rig-ify" width:170 height:25 tooltip:"Perform the actual skeleton and rig generation, following user positioning of ArcGui's"		
-- 					button btnFaceFX "Gen FaceFX Sliders" width:170 height:25 tooltip:"Generate FaceFX sliders and disconnect duplicate ambient joysticks"
-- 					button btnAlpha "Convert gui to alpha" width:170 height:25 tooltip:"Convert gui to alpha'd planes"
-- 					
-- 					
-- 					button btnGenGuiFromSkel "Guis from Skel" pos:[20,512] width:120 height:25 tooltip:"ReGenerate ArcGuis from the current meshes skeleton."
-- 					
-- 					on hookupRoll open do --this forces the label to update
-- 					(
-- 						faceRiggerDialogPosRec()
-- 			-- 			riggingStage.text = riggingStageLabel
-- 					)
-- 					
-- 					on btnCrExpr pressed do
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						LastSubRollout = 3 --this forces the reload of the ui to bring us back to tab 3
-- 						joystickHookup()
-- 						cleanControllers()	
-- 						createFacialLayers()			
-- 						facialToolUI()
-- 					)
-- 					on btnAddBones pressed do
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						LastSubRollout = 3 --this forces the reload of the ui to bring us back to tab 3
-- 						if faceBoneList[2].count == faceBoneList[1].count then
-- 						(
-- 							addBonesToGeo geo
-- 						)
-- 						else
-- 						(
-- 							messagebox "Warning! Not all bones found..."
-- 						)
-- 						facialToolUI()
-- 					)
-- 					on btnSetDefAttr pressed do
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						LastSubRollout = 3 --this forces the reload of the ui to bring us back to tab 3
-- 						if sex == "Male" then
-- 						(
-- 							debugPrint "Setting Male defaults"
-- 							setAttributes defaultAttrFileM
-- 						)
-- 						else
-- 						(
-- 							debugPrint "Setting Female defaults"
-- 							setAttributes defaultAttrFileF
-- 						)
-- 						facialToolUI()
-- 					)
-- 					
-- 					on btnSaveAttr pressed do
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						LastSubRollout = 3 --this forces the reload of the ui to bring us back to tab 3
-- 						getAttributes()
-- 					)
-- 					on btnLoadAttr pressed do
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						LastSubRollout = 3 --this forces the reload of the ui to bring us back to tab 3
-- 						guessSkelFolder = (theProjectRoot + "art/peds/")
-- 				
-- 						cattFile = getOpenFileName caption:"Choose your attribute file" filename:(guessSkelFolder)
-- 						if cattFile != undefined then
-- 						(
-- 							setAttributes cattFile
-- 							facialToolUI()				
-- 						)
-- 						else
-- 						(
-- 							MessageBox "Warning couldn't find the specified file..."
-- 						)
-- 						facialToolUI()
-- 					)
-- 					
-- 					on btnfRig pressed do
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						
-- 						--first off set slider to 0 and remove keys
-- 						slidertime = 0f
-- 						killKeys()
-- 						
-- 						parentGuis headRoot
-- 						countGuis()
-- 						if guiCnt != arcNameList[1].count then--check to see if all guis are present
-- 						(
-- 							debugPrint ("guiCnt = "+(guiCnt as string))
-- 							messageBox "Please ensure all guis have been generated (and mirrored) before frigging."
-- 						)
-- 						else
-- 						(
-- 							--facial bones
-- 							createFacialBones geo
-- 							--facial joysticks
-- 								if jsCount != facialJoysticks.count then
-- 								(
-- 									existingFaceUI = (getNodebyName "Facial_UI")
-- 									if existingFaceUI == undefined do
-- 									(
-- 										debugPrint "bloop"
-- 										createFaceUI()
-- 									)
-- 								)
-- 								else
-- 								(
-- 									if controlNames[1] == undefined do
-- 									(
-- 										debugPrint "bleep"
-- 										for i = 1 to controlNames.count do --this repopulates the controlnames array if joysticks are already present
-- 										(
-- 											jsControl = facialJoysticks[i].jsName
-- 											if jsControl != undefined do
-- 											(
-- 												controlNames[i] = jsControl
-- 												debugPrint ("adding "+facialJoysticks[i].jsName+" to controlNames with index of "+(i as string))
-- 											)
-- 										)
-- 									)
-- 								)
-- 							--multipliers
-- 								for i = 1 to controlNames.count do
-- 								(
-- 									if controlNames[1] == undefined do
-- 									(
-- 										for i = 1 to controlNames.count do --this repopulates the controlnames array if joysticks are already present
-- 										(
-- 											jsControl = facialJoysticks[i].jsName
-- 											if jsControl != undefined then
-- 											(
-- 												controlNames[i] = jsControl
-- 												debugPrint ("adding "+facialJoysticks[i].jsName+" to controlNames with index of "+(i as string))
-- 											)
-- 											else
-- 											(
-- 												debugPrint ("Failed adding "+facialJoysticks[i].jsName+" to controlNames with index of "+(i as string)+" as this could not be found")	
-- 											)
-- 										)
-- 									)				
-- 									
-- 								)
-- 								controlNameCount = controlNames.count
-- 								if controlNames[controlNameCount] != undefined then
-- 								(
-- 									--query if the current joystick has custom attributes and if it doesnt then we need to add the multipliers
-- 									jsObject = (getNodeByName controlNames[controlNameCount])
-- 					-- 				if controlNames[controlNameCount].modifiers[#Attribute_Holder] == undefined do
-- 									if jsObject.modifiers[#Attribute_Holder] == undefined do
-- 									(
-- 										createMultipliers geo 
-- 									)
-- 								)
-- 								else
-- 								(
-- 									messageBox "Cannot create multipliers as Joysticks do not appear to be present." title:"WARNING!" beep:true
-- 								)
-- 							--createExpression
-- 								joystickHookup()
-- 								cleanControllers()	
-- 								createFacialLayers()
-- 							--addBones
-- 								if faceBoneList[2].count == faceBoneList[1].count then
-- 								(
-- 									addBonesToGeo geo
-- 								)
-- 								else
-- 								(
-- 									messagebox "Warning! Not all bones found..."
-- 								)
-- 							--setDefAttr
-- 								if sex == "Male" then
-- 								(
-- 									debugPrint "Setting Male defaults"
-- 									setAttributes defaultAttrFileM
-- 								)
-- 								else
-- 								(
-- 									debugPrint "Setting Female defaults"
-- 									setAttributes defaultAttrFileF
-- 								)
-- 						)
-- 					)
-- 					
-- 					on btnFaceFX pressed do 
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						start = timestamp()
-- 						fileIn (theWildWest+"script/3dsMax/Characters/Rigging/ambientFacial/faceRigger_genFaceFXSliders.ms")
-- 			-- 	messagebox ("Remember to reactivate convert to alpha gui")
-- 			-- 			filein (theWildWest+"script/3dsMax/Characters/Rigging/ambientFacial/faceRigger_convertStandardGuiToAlphaPlanes.ms")
-- 						end = timeStamp()
-- 						format "Total Processing  took % seconds\n" ((end - start) / 1000.0)
-- 					)
-- 					
-- 					on btnAlpha pressed do 
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						filein (theWildWest+"script/3dsMax/Characters/Rigging/ambientFacial/faceRigger_convertStandardGuiToAlphaPlanes.ms")
-- 					)
-- 					
-- 					on btnGenGuiFromSkel pressed do
-- 					(
-- 						faceRiggerDialogPosRec()
-- 						headRoot = (getNodeByName ("FaceRoot_"+geo.name))
-- 						if headRoot != undefined then
-- 						(
-- 							print ("Regenerating ArcGuis from "+headRoot.name)				
-- 							genArcGuiFromSkel headRoot 

-- 							facialToolUI()
-- 						)
-- 						else
-- 						(
-- 							messagebox ("WARNING! Couldn't find a FaceRoot node for "+geo.name) beep:true
-- 						)
-- 					)		
-- 				)--end hookupRoll	

-------------------------------------------------------------------------------------------------------------------------
--The Main event.  The stuff that adds tabs	
	global faceRigger_Rollouts = #(#("ArcGUI",#(arcGuiRoll))/**, #("Debug: Facial Rig",#(facialRigRoll)), #("Debug: Hookup",#(hookupRoll)) **/)       

	rollout faceRigger "Facial Rig Tools" 
	(
		dotNetControl dn_tabs "System.Windows.Forms.TabControl" height:20 width:310 align:#center
		subRollout theSubRollout width:310 height:700 align:#center
		
		on dn_tabs Selected itm do
		(
			faceRiggerDialogPosRec()
			if LastSubRollout != (itm.TabPageIndex+1) do --do not update if the same tab clicked twice
			(
				for subroll in faceRigger_Rollouts[LastSubRollout][2] do
					removeSubRollout theSubRollout subroll
				for subroll in faceRigger_Rollouts[LastSubRollout = itm.TabPageIndex+1][2] do 
				(
					addSubRollout theSubRollout subroll				
				)
			) 
		)--end tabs clicked
		on faceRigger open do
		(
			faceRiggerDialogPosRec()
			for aTab in faceRigger_Rollouts do
				(dn_tabs.TabPages.add aTab[1])
			if LastSubRollout == 1 do
			(
				for subroll in faceRigger_Rollouts[1][2] do
				(
					addSubRollout theSubRollout subroll
				)
			)
			if LastSubRollout == 2 do
			(
				for subroll in faceRigger_Rollouts[2][2] do
				(
					addSubRollout theSubRollout subroll
				)
			)			
			if LastSubRollout == 3 do
			(
				for subroll in faceRigger_Rollouts[3][2] do
				(
					addSubRollout theSubRollout subroll
				)
			)						
		)--end faceRigger open
		
-- 		on faceRigger changed position do 
-- 		(
-- 			print ("WHOA POSITION CHANGED!")
-- 			cui.unRegisterDialogBar faceRigger
-- 			
-- 			cui.RegisterDialogBar faceRigger minSize:[180,700] style:#(#cui_dock_all, #cui_floatable)
-- 		)
	)
-------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------
	
	dPos = [1250, 100]
	if faceRiggerDialogPos != undefined do 
	(
		dPos = faceRiggerDialogPos 
		
	)
	
	--createDialog faceRigger 330 700 pos:[1250, 100] --main window size
	createDialog faceRigger width:330 pos:dPos --main window size
	
	faceRiggerDialogPos = getDialogPos faceRigger
	
-- 	cui.RegisterDialogBar faceRigger minSize:[180,700] style:#(#cui_dock_all, #cui_floatable)
-- 	cui.RegisterDialogBar faceRigger minSize:[180,700] 

)

fn initialiseFaceBuilder =
(
	
	geo = $

	if geo != undefined then
	(
		selSize = selection as array
		if selSize.count != 1 then
		(
			messageBox "Please pick only one object and try again."
		)
		else
		(
			if (classof geo.baseObject == Editable_Poly )then
			(
				headValid = false
				headPrefix = (substring geo.name 1 5 ) --should give "head_"
				afterNumber = (substring geo.name 9 1 ) --should give "_"
				if headPrefix == "head_" do (headValid = true)
				if headPrefix == "Head_" do (headValid = true)
				
				if headValid != true then
				(
					messageBox "Geometry naming pattern is incorrect - first 4 character should be head "
				)
				else
				(
					if geo.name.count <= 9 then
					(
						messageBox "Geometry naming pattern is incorrect."
					)
					else
					(
						if $SKEL_Head != undefined then
						(
							--facialToolUI()
							
						)
						else
						(
							messageBox "Please ensure there is a SKEL_Head bone in the scene."
						)
					)
				)
			)
			else
			(
				messageBox "Please pick the head geo and try again (Must be edit poly)."
			)
		)
	)
	else
	(
		messageBox "Please pick the head geo and try again."
	)
)

fn startup = 
(
-- 	faceTypes = #(
-- 	"----",
-- 	"Human",
-- 	"Dog",
-- 	"Horse"
-- 	)

-- 	faceType = undefined 
		
	rollout faceTypeSelRoll "Face Type" 
	(

		dropdownlist ddlFaceType "Face type" items:faceTypes

		button btnAmbientFacialUI "Begin Facial Rigging"

		on faceTypeSelRoll open do 
		(
-- 			btnAmbientFacialUI.enabled = false
			faceType = ddlFaceType.items[1]
		)
		
		on ddlFaceType selected item do
		(
			if ddlFaceType.items[item] != faceTypes[1] then
			(
				print ("Picked "+ddlFaceType.items[item])
				faceType = ddlFaceType.items[item]
				btnAmbientFacialUI.enabled = true
-- faceTypes = #(
-- 	"----",
-- 	"Human",
-- 	"Dog",
-- 	"Cat",
-- 	"Horse"
-- 	)				
				if faceType == faceTypes[3] then
				(
					print "Woof!"
				)
				else
				(
					if faceType == faceTypes[4] then
					(
						print "Mmmmmmmeeeeeeeeeooooooowwwwwwww!"
					)
					else
					(
						if faceType == faceTypes[5] then
						(
							print "Nnnnnnneeeeeeiiiiiiggggghhhhh!"
						)
					)
				)
			)
			else
			(
-- 				btnAmbientFacialUI.enabled = false
			)
		)
		
		on btnAmbientFacialUI pressed do
		(
			print ("Selected "+faceType)
			(destroyDialog faceTypeSelRoll)
	-- 		filein (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facial_tools_ui.ms")
			if faceType == "Human" then
			(
				--filein (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables.ms")
				varFilePath = "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables.ms"
-- 				varFilePath = "X:/gta5/tools/wildwest/script/3dsMax/Characters/Rigging/ambientFacial/faceRigger_facialArraysAndVariables.ms"
				print ("Loaded Human setup configuration")
			)
			else
			(
				if faceType == "Dog" then
				(
				-- 	filein (RsConfigGetWildWestDir() + "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables_Animals.ms")
					varFilePath = "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables_Dog.ms"
-- 					varFilePath = "X:/gta5/tools/wildwest/script/3dsMax/Characters/Rigging/ambientFacial/faceRigger_facialArraysAndVariables_Dog.ms"
					print ("Loaded Dog setup configuration")
				)
				else
				(
					if faceType == "Cat" then
					(
						varFilePath = "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables_Cat.ms"
						print ("Loaded Cat setup configuration")						
					)
					else
					(
						if faceType == "Horse" then
						(
							varFilePath = "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables_Horse.ms"
							print ("Loaded Horse setup configuration")						
						)
						else
						(
							if faceType == "Jaw Only" then
							(
								varFilePath = "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables_JawOnly.ms"
								print ("Loaded Jaw Only setup configuration")
								
								createFaceFX = false								
							)
							else
							(
								if faceType == "Porcine" then
								(
										varFilePath = "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables_Porcine.ms"
										print ("Loaded Porcine setup configuration")									
								)									
								else
								(
									if faceType == "Jaw Eyes Ears" then
									(
										varFilePath = "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables_JawEyesEars.ms"
										print ("Loaded "+faceType+" configuration")
										
										createFaceFX = false
									)									
									
-- 									if faceType == "Human B-Rig" then
-- 									(
-- 										varFilePath = "script\\3dsMax\\Characters\\Rigging\\ambientFacial\\faceRigger_facialArraysAndVariables_BRig.ms"
-- 										print ("Loaded Human B-Rig setup configuration")
-- 										
-- 										createFaceFX = false
-- 									)
								)
							)
						)
					)
				)
			)

			format ("using variables: "+(RsConfigGetWildWestDir() + varFilePath)+"\n")
			
			--filein (theWildWest + varFilePath)			
			filein (RsConfigGetWildWestDir() + varFilePath)
-- 			fileIn varFilePath
			
			facialToolUI()
		)
		
	)
		
		
	CreateDialog faceTypeSelRoll width:200 pos:[500, 500] 	
)

-- facialToolUI()

startup()