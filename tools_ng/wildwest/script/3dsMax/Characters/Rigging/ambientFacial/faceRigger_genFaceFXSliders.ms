--tool to query animations and then generate face fx 1d sliders


-- Load the common maxscript functions 
--include "rockstar/export/settings.ms" -- This is SLOW! 
-- filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()
theProjectConfig = RsConfigGetProjBinConfigDir()


--Load common functions	
-- filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_common.ms")
-- filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_bone_tagger.ms")
-- filein (theWildWest + "script/max/Rockstar_North/character/includes/FN_Rigging.ms")
-- -- filein (theProjectRoot + "tools/dcc/current/max2010/scripts/pipeline/util/xml.ms")

-- This line loads the custom header
filein (RsConfigGetWildWestDir() + "script/3dsMax/_config_files/Wildwest_header.ms")
RsCollectToolUsageData (getThisScriptFilename())
	

selectedAnim = (theProjectRoot+"art/peds/Skeletons/Animations/FaceFX_AmbientRigPoses.xaf")
facePoseTextFile = (theProjectRoot+"art/peds/FaceFX/ambientFaceRigPoses.txt")
	
	
existingFaceFXNode = undefined
	
-- jsPrefix = "FFX_"	
jsPrefix = ""		
createdJoysticks = #() --used to store the joysticks we make	
boneList = #()

	
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

facialBoneArray = #( --joints names without their numerical suffix
)

ambientArray = #( --array of ambient joysticks
	"Tongue",
	"L_Blink",
	"LookAT_Activator",
	"L_Cheek",
	"LowerLip",
	"UpperLip_Curl",
	"LowerLip_Curl",
	"UpperLip",
	"L_Mouth",
	"Jaw",
	"Mouth",
	"R_Eye",
	"L_Eye",
	"R_Mouth",
	"C_Brow",
	"Tongue_In_Out",
	"R_Cheek",
	"R_Brow",
	"L_Brow",
	"R_Blink",
	"MouthPinch"
	)
	
poseArray= #( --facefx 1d slider joystick Name and frame at which pose is derived and position for joystick
)	


dupJoystickArray = #( --array of ambient joysticks which we need to disconnect after facefx joystick creation
	--first is the ambient node, id 2 is the corresponding facefx duplicate

	)
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
fn removeScaleOffsets expString removeStr replacementStr = 
(
	
	val = findString expString removeStr
	
	newStr = undefined
	if val != undefined then
	(
-- 		print ("Found "+removeStr+" in "+expString+" val:"+(val as string))
		removalStrCount = removeStr.count
-- 		print ("removalStrCount: "+(removalStrCount as string))

		fromVal = (val+(removalStrCount - 1))
		if fromVal > removalStrCount do 
		(
			fromVal = removalStrCount
		)			
			
-- 		print ("fromVal: "+(FromVal	as string))
		if removeStr != ("(1 1") then
		(
			if replacementStr == undefined then
			(
				newStr = replace expString val fromVal "1"
			)
			else
			(
				newStr = replace expString val fromVal replacementStr
			)
		)
		else
		(
				newStr = replace expString val fromVal "(1 "
		)
	)
	else
	(
-- 		print "Leaving alone."
		newStr = expString
	)
	return newStr
)

fn postConcatCleanup expObj = 
(
	cont = expObj.scale.controller
	
	for i = cont.count to 2 by -1 do
	(
		contName = cont.getName i
		
		if contName != "ConcatScale" do 
		(
			cont.delete i
		)
	)
)
	
fn generateExpressionIM expObj expCont scalarObjects scalarNames scalarConts expString=
(
	--TEMPHACK
	findSoff = "ScaleOffset"




		
		
		/*
		need to pass in:
			1) expObj =  name of object the expression is for
			2) expCont = controller the expression is on (as a string)
			3) scalarObjects = name of objects used as drivers as an array of string 
			4) scalarNames = name of scalars - do this as an array (of strings) so we cna loop through multiple scalars
			5) scalarConts = controller the scalars point to - do this as array (of strings) with an entry for each item in the scalarNames array
			6) expString = full expression string
		*/
		

		if generateScaleOffsetNode == false then
		(
			expString = ("("+expString+")")
			
			debugPrint "----------------------------------------------------------------------------"
			debugPrint "\r\n"
			debugPrint ("Creating expression on "+expObj+". Scalar of "+(scalarObjects as string))
			debugPrint ("Using expression:")
			debugPrint expString
			debugPrint "\r\n"
			debugPrint "----------------------------------------------------------------------------"
				
			fcStr = ( "$"+expObj+expCont) --rebuild the string so it can be used below	
				local newfcStr = execute fcStr
			debugPrint ("newfcStr = "+(fcStr as string))
			
			if scalarNames.count != 0 do
			(
				for i = 1 to scalarNames.count do --this should loop through the array of scalars and their controllers and create a scalar for each
				(
					
					SVN = scalarNames[i]
					debugPrint ("SVN = "+(SVN as string))
					
					scalContStr = (scalarConts[i] as string)
						debugPrint ("scalCont  = "+scalContStr)
						scalCont = execute scalContStr
						
					
					newfcStr.AddScalarTarget SVN scalCont --add scalar pointing to the controller of the scalar object
				)
			)	
			debugPrint ("setting expression to :\r\n"+expString)

				newfcStr.SetExpression expString
					
					debugPrint ("Expression created on "+expObj+" for "+expCont)
					debugPrint "```````````````````````````````````````````````````````"
		)
		else	
		(
			--first test if theres a scaleOffsetJoystick and if not merge it in
			
			offsetJS = getNodeByName "ScaleOffset"
			
			if offsetJS == undefined do 
			(
				mergeMaxFile rsOffsetJSFile
-- 				messagebox "Merged Scale Offset Joystick."
			)
			
			offsetJS = getNodeByName "ScaleOffset"
			if offsetJS != undefined then
			(
				setUserPropBuffer offsetJS "exportTrans = true"
				
				--in coordsys parent offsetJS.position.controller[2].Y_position = -1
				in coordsys parent offsetJS.position.controller[2].Y_position = 0.0
			)
			
			expString = ("("+expString+")")
			
			debugPrint "----------------------------------------------------------------------------"
			debugPrint "\r\n"
			debugPrint ("Creating expression on "+expObj+". Scalar of "+(scalarObjects as string))
			debugPrint ("Using expression:")
			debugPrint expString
			debugPrint "\r\n"
			debugPrint "----------------------------------------------------------------------------"
				
			fcStr = ( "$"+expObj+expCont) --rebuild the string so it can be used below	
				local newfcStr = execute fcStr
			debugPrint ("newfcStr = "+(fcStr as string))
-- clearListener()			
			if scalarNames.count != 0 do
			(
				for i = 1 to scalarNames.count do --this should loop through the array of scalars and their controllers and create a scalar for each
				(
					
					SVN = scalarNames[i]
					debugPrint ("SVN = "+(SVN as string))
					
					scalContStr = (scalarConts[i] as string)
						debugPrint ("scalCont  = "+scalContStr)
						scalCont = execute scalContStr
						
					
					newfcStr.AddScalarTarget SVN scalCont --add scalar pointing to the controller of the scalar object
						
-- 						if SVN == "scaleOffset" do 
-- 						(
-- 							messagebox (SVN+" added") beep:true
-- 							break()
-- 						)
						
-- 					format ("created "+SVN+" scalar"+"\n")
				)
			)	


	--SCALEOFFSETTEMPDISABLED			
	SVN2 = "ScaleOffset"
			
	 		SVN2Cont = $ScaleOffset.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller.Limited_Controller__Bezier_Float.Controller
				SVN2Cont = $ScaleOffset.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller
			
				newFcStr.AddScalarTarget SVN2 SVN2Cont
-- 			clearListener()
			format ("geo = $"+geo.name+"\n")
-- 			Format ("Initial expression :\r\n"+expString+"\n")

			if expString == "()" do 
			(
				expString = "1"
			)

			if expString == "( )" do 
			(
				expString = "1"
			)
			
			Format ("Initial expression is :\r\n"+expString+"\n")

			foundCack = findString expString ("(1 1")
			
			if foundCack != undefined do 
			(
				expStringA = substring expString 6 -1
				expString = ("(1 +"+expStringA)
			)
			
			removeStr = "(1  ("
			replacementStr = "(1 + ("
			expString = removeScaleOffsets expString removeStr replacementStr
			
			if expString == "(1 +" do 
			(
				expString = "1"
			)
			
			Format ("Final expression is :\r\n"+expString+"\n")

				newfcStr.SetDescription expString
--HACK			
-- expString = "1"				
				newfcStr.SetExpression expString
					
					debugPrint ("Expression created on "+expObj+" for "+expCont)
					debugPrint "```````````````````````````````````````````````````````"
			
			
	)
)



fn concatScale thisBone scaleAxis spclCaseConCat = 
(
	generateScaleOffsetNode = false
	--need to put a test in here for if we are a concat-able facial joint
	
	--if spclCaseConCat == true then we dont want to add a +1 to the concatenation
	
	debugprint ("Concatting "+scaleAxis+" on "+thisBone.name)
	contCount = thisBone.scale.controller.count
	
	sclrName = #()
	sclrObjs = #()
	sclrCont = #()
	expStr = #()
	driverValue = #()
	
	for c = 2 to contCount do
	(
		contStr = ("$"+thisBone.name+".scale.controller["+(c as string)+"]."+scaleAxis+".controller")

		cont = execute contStr
		if (cont as string) == "Controller:Float_Expression" do
		(
			--need to get all the scalars 
			totalScalars = cont.NumScalars()
			
			for numScal = 5 to totalScalars do 
			(
	-- 			myScalarName = cont.GetScalarName 5 --index of 5 thanks to the ticks, secs, nt and f variables always present
				myScalarName = cont.GetScalarName numScal --index of 5 thanks to the ticks, secs, nt and f variables always present
				myScalarObj = cont.getScalarTarget myScalarName asController:false
				
				myScalarObj = exprForMAXObject myScalarObj
				filteredStr = filterString myScalarObj "."
				myScalarObj = filteredStr[1]
				
				myScalarCont = cont.getScalarTarget myScalarName asController:true
				myScalarCont = exprForMAXObject myScalarCont
				
				myDriverValStr = (filterstring myScalarCont ".controller")
				myDriverVal = (myDriverValStr[1])

				toRemoveStr = ".controller"
				toRemoveCount = toRemoveStr.count
				contCharCount = myScalarCont.count
				finalDriv = substring myScalarCont 1 (contCharCount - toRemoveCount)
				myDriverVal = execute finalDriv
				debugprint ("myDriverVal = "+(myDriverVal as string))
				
				appendIfUnique SclrName (myScalarName as string)
-- 					format ("\n"+"ScalarNAme: "+(myScalarName as string)+"\n")
				appendIfUnique sclrObjs (myScalarObj as string)
-- 					format ("ScalarObjs: "+(myScalarObj as string)+"\n")
				appendIfUnique sclrCont (myScalarCont as string)
-- 					format ("ScalarcONT: "+(myScalarCont as string)+"\n")
				
				appendIfUnique driverValue (myDriverVal as string)				
-- 					format ("driverValue: "+(myDriverVal as string)+"\n")
					
				myExpression = cont.GetExpression()

				if scaleAxis == "Y_Scale" do 
				(
					if thisBone.name == "FB_L_Lip_Top_001" do 
					(
						print ("Scale Y expression currently: "+myExpression)
					)
				)
				
				print ("myExpression PRE: "+"\n"+myExpression)
					
				removeStrArr = #(
					("(ScaleOffset + 1)  + (if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1)) + "),
					("( 0)  + (if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1)) + "),
					("(if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1)) +")--,
-- 					("(ScaleOffset + 1)  +"),
-- 					("if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1)")
				)
				
				for removeStr in removeStrArr do 
				(
					myExpression = removeScaleOffsets myExpression removeStr ""
				)
		
				print ("myExpression POST: "+"\n"+myExpression)
-- 				break()
				
				appendIfUnique expStr (myExpression as string)	
-- 					format ("myExpression: "+(myExpression as string)+"\n\n")
				
				if scaleAxis == "Y_Scale" do 
				(
					if thisBone.name == "FB_L_Lip_Top_001" do 
					(
						print ("Scale Y expression now: "+myExpression+"\n\n")
					)
				)
			)

		)
	)

	--now need to see if the scalar driver value is a 0 or not. If its a zero then we need to add the +1 otherwise we dont
	
	expString = undefined
	offsetContIndex = undefined
	foundOffset = false
		
	expString = ""
-- 	for c = 1 to SclrName.count do 
	for c = 1 to expStr.count do 
	(
-- 		print ("expString: "+(expString as string))
-- 		print ("(expStr["+(c as string)+"]):"+((expStr[c]) as string))
		expString = (expString + (" + "+(expStr[c])))
			--print ("Mid con: "+expString)
	)
	
	if spclCaseConCat == true then
	(
		--expString = ("0 "+expString)
-- 		expString = ("ScaleOffset + "+expString)
-- 		expString = ("ScaleOffset "+expString)
		
-- 		expString = ("(ScaleOffset + 1) "+expString)
		
-- 		print "Special case concatting...."
		
		expString = ("(ScaleOffset + 1) "+expString)

		if expString == ("(ScaleOffset + 1) "+"( + if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1))") do 
		(
			expString = "1"
		)
		generateScaleOffsetNode = true
	)
	else
	(
		expString = ("1 "+expString)
		
		generateScaleOffsetNode = false
	)
	
-- 	print ("\t"+"Finished concatting expression to:"+"\r\n"+expString)
	
	for a = 1 to contCount do
	(
		if thisBone.scale.controller[a].name == "ConcatScale" do
		(
			foundOffset = true
			offsetContIndex = a
			--now add a float expression
			concatCtrlStr = ("$"+thisBone.name+".scale.controller["+(offsetContIndex as string)+"]."+scaleAxis+".controller = Float_Expression ()")
			execute concatCtrlStr

		)
	)
	
	if  foundOffset == false do
	(
		thisBone.scale.controller.available.controller = ScaleXYZ ()
		thisBone.scale.controller.setName (contCount + 1) ("ConcatScale")
		offsetContIndex = (contCount + 1)
		concatCtrlStr = ("$"+thisBone.name+".scale.controller["+(offsetContIndex as string)+"]."+scaleAxis+".controller = Float_Expression ()")
		execute concatCtrlStr			
	)
	
		/*
	need to pass in:
		1) expObj =  name of object the expression is for
		2) expCont = controller the expression is on (as a string)
		3) scalarObjects = name of objects used as drivers as an array of string 
		4) scalarNames = name of scalars - do this as an array (of strings) so we cna loop through multiple scalars
		5) scalarConts = controller the scalars point to - do this as array (of strings) with an entry for each item in the scalarNames array
		6) expString = full expression string
	*/
	
	--need to do a test here for if spclCaseConCat is true and if so we need to create the ScaleOffset joystick if not already present and then 
	-- add that as the factor to the begingging of the expString and add as a scalar
	
	
	
		expObj  = thisBone.name

		expCont = (".scale.controller["+((offsetContIndex) as string)+"]."+scaleAxis+".controller")

		scalarObjects = sclrObjs
		scalarNames = sclrName
		scalarConts = sclrCont
		
		--now modify the expString to remove any (if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1))
-- 		removeStr = "(if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1)) + "
-- 		expString = removeScaleOffsets expString removeStr 
		
		
		removeStrArr = #(
			("(ScaleOffset + 1)  + (if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1)) + "),
			("( 0)  + (if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1)) + "),
			("(ScaleOffset + 1)  +"),
			("if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1)"),
			("(1 1")
		)
		
		for removeStr in removeStrArr do 
		(
			expString = removeScaleOffsets expString removeStr undefined
		)
		
		
		
		generateExpressionIM expObj expCont scalarObjects scalarNames scalarConts expString
	
	--print ("Scale concatted on "+expObj)
	--print "------------------------------------------"
	
)

fn runConcatScale = 
(
	faceBoneIterations = #()
	
	--i think i would be better to get the specific faceroot
	faceRootNode = getNodeByName ("FaceRoot_"+geo.name)
	
	if faceRootNode != undefined then
	(
		rigNumber = (substring FaceRootNode.name 14 4)
		
		appendIfUnique faceBoneIterations rigNumber
		
		--start the clever stuff!
		
		for fNo = 1 to faceBoneIterations.count do 
		(
			--boneNumber is the suffix numbers on the bones
			--thisBoneNumber = "_000"

			thisBoneNumber = faceBoneIterations[fNo]
			
			for f in facialBoneArray do 
			(
				thisBone = getNodeByName (f+thisBoneNumber)
				
				--now we need to see which axis we need to operate on
				
				
				concatScale thisBone "X_Scale" true
				
				concatScale thisBone "Y_Scale" true
				
				concatScale thisBone "Z_Scale" true
				
				--now cleanup the scales on this bone
				
				postConcatCleanup thisBone
			)				
		)
	)
	else
	(
		messageBox ("WARNING! Couldn't find "+("FaceRoot_"+geo.name))
	)
	

)

fn parsePoseFile input_name = 
(
	fileData = #(
		)
		
	inputData = #()	
	
	if input_name != undefined then
	(
		f = openfile input_name
-- 		inputData = #() -- define as array
		  while not eof f do
		  (
		   append inputData (filterstring (readLine f) "\n")
		  )
		  close f
	)
	print "File parsed."

	
	print ("FD Count = "+(fileData.count as string))
	
	for i = 1 to inputData.count do 
	(
		tmpArr = #(1,2,3)
		
		--ok now we need to filterstring based on the " " and split into two arrays
		
		--#("open", 10, [0.1,0,0]),
		
		flt = filterString inputData[i][1] " "
		
		if flt[1] != "CTRL_L_Blink" do
		(
			if flt[1] != "CTRL_R_Blink" do
			(
				i1 = (((flt[2] as integer) * 0.01) as float)
				jsPos = ([i1,0,0])
				
				tmpArr[1] = flt[1]
				tmpArr[2] = (flt[2] as float)
				tmpArr[3] = (jsPos as point3)
				
				append poseArray tmpArr
			)
		)
		
	)

-- 	return fileData
)
	
	
fn removeAllKeys skeltype = 
(
	for fb in boneList do 
	(
		deleteKeys fb.controller 
	)
)

fn getKeys skelType = --this finds the furthest key along the timeline on objects to allow setting of timeline range
(
	lastFrame = 0
	furthestKey = 0f --this is the variable used to find the furthest key along the timeline

	if skelType == 1 then --if skeltype is 1 then its a body skeleton
	(
		clearselection()
		
		selectByWildcard ped_skeleton_prefix
		allBones = selection as array
		
		for fb in allBones do
		(
			posCont = (fb.position.controller as string)
			rotCont = (fb.rotation.controller as string)
			
			if posCont == "Controller:Position_List" do
			(
				maxControllersPos = fb.position.controller.count 
				
				for c in maxControllersPos to 2 by -1 do
				(
					totalPKeys = fb.position.controller[c].keys
							
					if totalPKeys != -1 do
					(
						tPKCount = totalPKeys.count
						if tPKCount != 0 do
						(
							totalPString = (totalPKeys[tPKCount] as string)
							filtered = filterstring totalPString "@" --split the string by @ symbol
							filteredChunk = filtered.count
							filteredOutput = (filtered[filteredChunk] )
							fC = (filteredOutput.count - 2)
							filteredOutput = (substring filteredOutput 1 fC ) --should strip off the ")" from the end
							anim_loader_frameNumber = filteredOutput as integer
							
							if anim_loader_frameNumber >= lastframe do	(lastFrame = anim_loader_frameNumber)
						)
					)
				)
			)
		
			if posCont == "Controller:Position_XYZ" do
			(
				totalPKeys = fb.position.controller.keys
							
				if totalPKeys != -1 do
				(
					tPKCount = totalPKeys.count
					if tPKCount != 0 do
					(
						totalPString = (totalPKeys[tPKCount] as string)
						filtered = filterstring totalPString "@" --split the string by @ symbol
						filteredChunk = filtered.count
						filteredOutput = (filtered[filteredChunk] )
						fC = (filteredOutput.count - 2)
						filteredOutput = (substring filteredOutput 1 fC ) --should strip off the ")" from the end
						anim_loader_frameNumber = filteredOutput as integer
						
						if anim_loader_frameNumber >= lastframe do	(lastFrame = anim_loader_frameNumber)
					)
				)
	-- 			messageBox ("POS XYZ last key on "+fb.name+" = "+(anim_loader_frameNumber as string))
			)
		
			if rotCont == "Controller:Rotation_List" do
			(
				maxControllersRot = fb.rotation.controller.count 
				
				for c in maxControllersRot to 2 by -1 do
				(
					totalRKeys = fb.rotation.controller[c].keys				
					
					if totalRKeys != -1 do
					(
						tRKCount = totalRKeys.count
						if tRKCount != 0 do
						(
							totalRString = (totalRKeys[tRKCount] as string)
							filtered = filterstring totalRString "@" --split the string by @ symbol
							filteredChunk = filtered.count
							filteredOutput = (filtered[filteredChunk] )
							fC = (filteredOutput.count - 2)
							filteredOutput = (substring filteredOutput 1 fC ) --should strip off the ")" from the end
							anim_loader_frameNumber = filteredOutput as integer

							if anim_loader_frameNumber >= lastframe do	(lastFrame = anim_loader_frameNumber)	
						)
					)			
				)
	-- 			messageBox ("ROT list last key on "+fb.name+" = "+(anim_loader_frameNumber as string))
			)
			
			if rotCont == "Controller:Euler_XYZ" do
			(
				totalRKeys = fb.rotation.controller.keys
							
				if totalRKeys != -1 do
				(
					tRKCount = totalRKeys.count
					if tRKCount != 0 do
					(
						totalRString = (totalRKeys[tRKCount] as string)
						filtered = filterstring totalRString "@" --split the string by @ symbol
						filteredChunk = filtered.count
						filteredOutput = (filtered[filteredChunk] )
						fC = (filteredOutput.count - 2)
						filteredOutput = (substring filteredOutput 1 fC ) --should strip off the ")" from the end
						anim_loader_frameNumber = filteredOutput as integer

						if anim_loader_frameNumber >= lastframe do	(lastFrame = anim_loader_frameNumber)	
					)
				)
	-- 			messageBox ("Rot XYZ last key on "+fb.name+" = "+(anim_loader_frameNumber as string))
			)
		)

	debugprint ("lastFrame = "+(lastFrame as string))
	furthestKey = (lastFrame as time)
		if furthestKey <= 0f do 
			(furthestKey = 0f +1f)
			
-- 		messageBox ("Setting final key to "+(furthestKey as string))
	animationRange = interval 0f furthestKey
			--now set frame to 0f
			sliderTime = 0f
	)
	else --if skeltype is not a 1 then it must be a facialskeleton
	(
-- 		messagebox "Setting key range for Joysticks"
		clearselection()	
		select $CTRL_*
		selectmore ped_FaceRoot
-- 		selectMore $CTRL_L_Mouth
		allBones = selection as array		
			--clearListener()
	
		for fb in allBones do --THIS IS A MEGA HACKY FIX
		(
			foundEar = findString fb.name "_Ear"
			if foundEar == undefined do 
			(
-- 			if (substring fb.name 1 8) != "FB_L_Ear" do 
-- 			(
-- 				if (substring fb.name 1 8) != "FB_R_Ear" do 
-- 				(
					posCont = (fb.position.controller as string)
						debugprint ("posCont on "+fb.name+" = "+posCont)
					rotCont = (fb.rotation.controller as string)
			-- 			print ("rotCont on "+fb.name+" = "+rotCont)
					
					if posCont == "Controller:Position_List" do
					(
						print ("*** RUNNING ON "+fb.name)
						
			-- 			messageBox ("posCont = Pos list")
						maxControllersPos = fb.position.controller.count 
						
						kX = fb.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller.Limited_Controller__Bezier_Float.controller.keys
						kY = fb.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller.Limited_Controller__Bezier_Float.controller.keys
						kZ = fb.pos.controller.Zero_Pos_XYZ.controller.Z_Position.controller.Limited_Controller__Bezier_Float.controller.keys
						
						tPKCount = kX.count
							if tPKCount != 0 do
							(
								totalPKeys = kX
								--clearListener()
								totalPString = (totalPKeys[tPKCount] as string)
									debugprint ("totalPString = "+totalPString)
								filtered = filterstring totalPString "f)" --split the string by @ symbol
									--print ("filtered = "+filtered)
			-- 					filtered2 = filterstring filtered "f)"
								filteredChunk = filtered.count
									debugprint ("filteredChunk = "+(filteredChunk as string) )
								filteredOutput = (filtered[filteredChunk] )
									debugprint ("filteredOutput = " +filteredOutput )
								if (substring filteredOutput 1 2) == "@" then
								(
									filteredOutput = (substring filteredOutput 2 30)
									fromCount = (filteredOutput.count - 3)
									debugprint ("fromCount = "+(fromCount as string))
								)
								else
								(
									fromCount = (filteredOutput.count - 3)
									debugprint ("fromCount = "+(fromCount as string))
								)
								totalCount = (filteredOutput.count)
									debugprint ("totalCount = "+(totalCount as string))
								finalNumber = (substring filteredOutput fromCount 600)
										if (substring finalNumber 1 1) == "@" do
										(
											finalNumber = (substring finalNumber 2 30)
										)
										
								anim_loader_frameNumber = finalNumber as integer
									debugprint ("anim_loader_frameNumber  = "+(anim_loader_frameNumber as string))
									
									debugprint ("anim_loader_frameNumber = "+(anim_loader_frameNumber  as string))
									debugprint ("lastFrame = "+(lastFrame as string))
										
									if anim_loader_frameNumber >= lastframe do	
										(
											debugprint ("Key on "+fb.name+" Position_List greater than "+(lastframe as string))
												debugprint ("**** Setting last frame to "+(anim_loader_frameNumber as string)+"from "+(lastframe as string))
											lastFrame = anim_loader_frameNumber
										)
							)
						tPKCount = kY.count
							if tPKCount != 0 do
							(
								totalPKeys = kY
								--clearListener()
								totalPString = (totalPKeys[tPKCount] as string)
									debugprint ("totalPString = "+totalPString)
								filtered = filterstring totalPString "f)" --split the string by @ symbol
									--print ("filtered = "+filtered)
			-- 					filtered2 = filterstring filtered "f)"
								filteredChunk = filtered.count
									debugprint ("filteredChunk = "+(filteredChunk as string) )
								filteredOutput = (filtered[filteredChunk] )
									debugprint ("filteredOutput = " +filteredOutput )
								if (substring filteredOutput 1 2) == "@" then
								(
									filteredOutput = (substring filteredOutput 2 30)
									fromCount = (filteredOutput.count - 3)
									debugprint ("fromCount = "+(fromCount as string))
								)
								else
								(
									fromCount = (filteredOutput.count - 3)
									debugprint ("fromCount = "+(fromCount as string))
								)
								totalCount = (filteredOutput.count)
									debugprint ("totalCount = "+(totalCount as string))
								finalNumber = (substring filteredOutput fromCount 600)
										if (substring finalNumber 1 1) == "@" do
										(
											finalNumber = (substring finalNumber 2 30)
										)
										
								anim_loader_frameNumber = finalNumber as integer
									debugprint ("anim_loader_frameNumber  = "+(anim_loader_frameNumber as string))
									
									debugprint ("anim_loader_frameNumber = "+(anim_loader_frameNumber  as string))
									debugprint ("lastFrame = "+(lastFrame as string))
										
									if anim_loader_frameNumber >= lastframe do	
										(
											debugprint ("Key on "+fb.name+" Position_List greater than "+(lastframe as string))
												debugprint ("**** Setting last frame to "+(anim_loader_frameNumber as string)+"from "+(lastframe as string))
											lastFrame = anim_loader_frameNumber
										)
							)
						tPKCount = kZ.count
							if tPKCount != 0 do
							(
								totalPKeys = kZ
								--clearListener()
								totalPString = (totalPKeys[tPKCount] as string)
									debugprint ("totalPString = "+totalPString)
								filtered = filterstring totalPString "f)" --split the string by @ symbol
									--print ("filtered = "+filtered)
			-- 					filtered2 = filterstring filtered "f)"
								filteredChunk = filtered.count
									debugprint ("filteredChunk = "+(filteredChunk as string) )
								filteredOutput = (filtered[filteredChunk] )
									debugprint ("filteredOutput = " +filteredOutput )
								if (substring filteredOutput 1 2) == "@" then
								(
									filteredOutput = (substring filteredOutput 2 30)
									fromCount = (filteredOutput.count - 3)
									debugprint ("fromCount = "+(fromCount as string))
								)
								else
								(
									fromCount = (filteredOutput.count - 3)
									debugprint ("fromCount = "+(fromCount as string))
								)
								totalCount = (filteredOutput.count)
									debugprint ("totalCount = "+(totalCount as string))
								finalNumber = (substring filteredOutput fromCount 600)
										if (substring finalNumber 1 1) == "@" do
										(
											finalNumber = (substring finalNumber 2 30)
										)
										
								anim_loader_frameNumber = finalNumber as integer
									debugprint ("anim_loader_frameNumber  = "+(anim_loader_frameNumber as string))
									
									debugprint ("anim_loader_frameNumber = "+(anim_loader_frameNumber  as string))
									debugprint ("lastFrame = "+(lastFrame as string))
										
									if anim_loader_frameNumber >= lastframe do	
										(
											debugprint ("Key on "+fb.name+" Position_List greater than "+(lastframe as string))
												debugprint ("**** Setting last frame to "+(anim_loader_frameNumber as string)+"from "+(lastframe as string))
											lastFrame = anim_loader_frameNumber
										)
							)
					)
-- 				)					
			)
		)

		debugprint ("lastFrame = "+(lastFrame as string))
		furthestKey = (lastFrame as time)
			if furthestKey <= 0f do 
				(furthestKey = 0f +1f)
				
	-- 		messageBox ("Setting final key to "+(furthestKey as string))
		animationRange = interval 0f furthestKey
			--now set frame to 0f
			sliderTime = 0f
	)



)

fn disconnectAmbientExpr joystickName arrInd = --this will disconnect expressions for specified joystickName
(
	for o in boneList do 
	(
		if (substring o.name 1 3 ) == "FB_" do 
		(
			if classOf o.position.controller == position_list do 
			(
				for p = 1 to o.position.controller.count do 
				(
					if o.position.controller[p].name == joystickName do 
					(
						o.position.controller.delete p
						debugprint ("Disconnected "+joystickName+" position from "+o.name)
					)
				)
			)
				
			if classOf o.rotation.controller == rotation_list do 
			(	
				for r = 1 to o.rotation.controller.count do 
				(
					if o.rotation.controller[r].name == joystickName do 
					(
						o.rotation.controller.delete r
						debugprint ("Disconnected "+joystickName+" rotation from "+o.name)
					)
				)	
			)

			if classOf o.scale.controller == scale_list do 
			(
				for s = 1 to o.scale.controller.count do 
				(
					if o.scale.controller[s].name == joystickName do 
					(
						o.scale.controller.delete s
						debugprint ("Disconnected "+joystickName+" scale from "+o.name)
					)
				)			
			)
		)
	)	
)

fn loadFaceFXAnim = 
(
	ped_FaceRoot = getNodeByName "Ambient_UI"
	if ped_FaceRoot == undefined do 
	(
		ped_FaceRoot = getNodeByName "Facial_UI" --this is for the old rigs
	)
	
	faceanimmappingfile = (theProjectRoot+"art/peds/Skeletons/Animations/FACEJOYSTICK_MAPPING.xmm")
	
	clearSelection()
	try (select ped_FaceRoot) catch()
	if $ == ped_FaceRoot then (
	
		
		--NOW NEED TO DELETE EXISTING KEYS
		removeAllKeys 0 			

		joysticks = #() 
		
		for o in objects do 
		(
			if (substring o.name 1 5) == "CTRL_" do 
			(
				appendIfUnique joysticks o
			)
		)
		
		for obj in joySticks do
		(
			selectmore obj
		)
		

			debugprint ("attempting to load facial "+selectedAnim)
			debugprint ("Mapping file facial = "+faceanimmappingfile )
		
		LoadSaveAnimation.loadAnimation selectedanim $ relative:false insertTime:0f --useMapFile:true mapFileName:faceanimmappingfile  
		getKeys 2
					
	)			
)

fn create1DSlider sliderCount mySliderName sliderPos = 
(
	-- call the joystick creation function with the UI data
	jstemp = mySliderName as string
-- 	jstemp = edtSliderName.text as string
	jsname = replacespace jstemp
	jstyle = 2
	jpos = sliderPos -- the default position on screen. This can overridden later, perhaps by mouse click.

	-- Create a joystick slider and select it
		
-- 	seljoy = createJoystick ("FFX_CTRL_"+jsname) jstyle jpos 1  -- This can also be copied and pasted to a script to auto build a controller
	seljoy = createJoystick (jsPrefix+jsname) jstyle jpos 1  -- This can also be copied and pasted to a script to auto build a controller
	
	--now we need to tag shit
	thisJsNode = getNodeByName (jsPrefix+jsname)

	thisJsNodeParent = thisJsNode.parent --get the rectangle
	appendIfUnique createdJoysticks thisJsNodeParent --store the joystick so we can use it later	
	
	tagName = jsName
-- 	setUserPropbuffer thisJsNode ("tag= "+(tagName)+"\r\n"+"translateTrackType=TRACK_FACIAL_TRANSLATION"+"\r\n"+"exportTrans = true")
-- 	setUserPropbuffer thisJsNode ("tag= JS_"+(thisJsNode.name)+"\r\n"+"translateTrackType=TRACK_VISEMES"+"\r\n"+"exportTrans = true")
	setUserPropbuffer thisJsNode ("tag= "+(jsname)+"\r\n"+"translateTrackType=TRACK_VISEMES"+"\r\n"+"exportTrans = true")	
)


fn create1DExpr facialBone contType fbAxis poseName ambientName scalarNames scalarTargets jsMultiplier scalarToChangeIndex theexpr lyrCont =
(
	if contType == "Position" then
	(
		contTypeB = "Position_"
	)
	else
	(
		if contType == "Rotation" then
		(
			contTypeB = "Euler_"
		)
		else
		(
			contTypeB = "Scale"
		)
	)
	
	ambientJoystickName = (substring ambientName 6 30 )
	--first off add a new controller to the face bone and name it to match the pose
		contCount = ("$"+facialBone.name+"."+contType+".controller.count" )
		contCount = execute contCount
-- 		print ("contCount = "+(contCount as string))	
	
		newCont = ("$"+facialBone.name+"."+contType+".Available.controller = "+contTypeB+"XYZ ()")
		newCnt = execute newCont
	
	newControllerNameStr = undefined
	
		--now see if there is already a controller with this name and if so increment the name
		newControllerNameStr = (jsPrefix+poseName+"_"+ambientName)
		foundExistingCont = undefined
		lst = ("$"+facialBone.name+"."+contType+".controller")
		lst = execute lst
		
		for c = 1 to contCount do 
		(
			myCOntName = lst.getName c
			
			if myContName == newControllerNameStr do 
			(
				newControllerNameStr = (newControllerNameStr+"_"+((c + 1) as string))
			)
		)
		
		newCont = ("$"+facialBone.name+"."+contType+".controller"+".setName "+((contCount + 1) as string)+" "+"\""+newControllerNameStr +"\"")

		newCont = execute newCont
		
	--now we can add a float expression to the relevant controller axis
		
	fcStr = ( "$"+facialBone.name+"."+contType+".controller."+newControllerNameStr+"."+fbAxis+"_"+contType+".controller = Float_Expression() ")
	newFcStr = execute fcStr
	throwStr = ( "$"+facialBone.name+"."+contType+".controller."+newControllerNameStr+"."+fbAxis+"_"+contType+".controller.throwOnError = true ")
		execute throwStr

	--now we can start to edit that expression 

	--first need to find the original driving scalar and then swap that to be the faceFX joystick with its multiplier
	originalScalarName = undefined
	replaceMentScalarName = undefined
		
	for i = 1 to scalarNames.count do --this should loop through the array of scalars and their controllers and create a scalar for each
	(
		if i == scalarToChangeIndex then
		(
			originalScalarName = scalarNames[i]
			replaceMentScalarName =( "("+"("+poseName+" / "+(jsMultiplier as string)+")"+" * 1)")

			--ok we're going to point this scalar at the Y movement of the appropriate faceFX joystick
			ffxJoystick = getNodeByName (jsPrefix+poseName)
		
			if ffxJoystick == undefined do 
			(
				--print ("Couldn't find "+("FFX_CTRL_"+poseName))
					ffxJoystick = getNodeByName (poseName)
					
					if ffxJoystick == undefined do 
					(
						print ("Couldn't find "+(poseName)+" joystick.")
						break()
					)
					
			)
			
			SVN = poseName --name of the scalar

			scalContStr = ("$"+ffxJoystick.name+".position.controller.Zero_Pos_XYZ.controller.Y_Position.controller") --actually controller the scale points to

			scalCont = execute scalContStr			
		)
		else
		(
			SVN = scalarNames[i] --name of the scalar

			scalContStr = (scalarTargets[i] as string) --actually controller the scale points to

			scalCont = execute scalContStr
		)		
		
		newfcStr.AddScalarTarget SVN scalCont --add scalar pointing to the controller of the scalar object
	)
	
	--now we need to edit 'theexpr' and replace the scalarNames[i] with the new 'scalarNames[i]' plus the jsMultiplier
	--so we need to test the 'theExpr' string and replace originalScalarName with newScalarName
	originalScalarNameLength = originalScalarName.count
	
	replaceThisString = theExpr
	for r = 1 to 3 do --need to loop through the expression string 3 times because the original scalar name is in the expression 3 times
	(
		newExprStrStart = findString replaceThisString originalScalarName
		replaceThisString = replace replaceThisString newExprStrStart originalScalarNameLength replaceMentScalarName
	)
	
-- 	print "--------------------------"
-- 	print "--------------------------"
-- 	print ("origninal expression:\r\n")
-- 	print theExpr
-- 	print "--------------------------"
-- 	print ("new expression:\r\n")
-- 	print replaceThisString 
-- 	print "--------------------------"
-- 	print "--------------------------"
	
		newfcStr.SetExpression replaceThisString
)

-- fn readExpression controller joystickAxis facialBone poseName axisUsed transType =
fn readExpression controller joystickAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont =
(
	
	joystickAxis = exprformaxobject joystickAxis
	scalarNames=#()
	scalarTargets=#()
	
-- 	print ("Controller = "+controller)
	theExprStr = ((controller as string)+".getExpression()")
	
	theexpr = execute theExprStr
	
	theScalarStr = ((controller as string)+".NumScalars()")
	theScalarCount = execute theScalarStr
	
	if theScalarCount != 4 do --need to remember there are always 4 for ticks, frames, secs and normalised-time
	(
		for i = 5 to theScalarCount do
		(
			thisScalarNameStr = ((controller as string)+".GetScalarName "+(i as string))
			thisScalarName = execute thisScalarNameStr
			appendIfUnique scalarNames thisScalarName
		)
	)
	
	for i = 1 to scalarNames.count do
	(
		thisScalarTgtStr = ((controller as string)+".GetScalarTarget "+"\""+scalarNames[i]+"\""+" asController:true")
		thisScalarTgt = execute thisScalarTgtStr
-- 		print ("Scalar value = "+(thisScalarTgt.value as string))

			thisScalarTgtCont = exprformaxobject thisScalarTgt
			appendIfUnique scalarTargets (thisScalarTgtCont as string)
-- 			print ("appending "+(thisScalarTgtCont as string)+" to controller array...")
	)
	
	--now we need to check if any of the scalaras match the joystick axis.
	--if they do then we can do a create expression.
	for i = 1 to scalarTargets.count do
	(
-- 		print ("testing "+(scalarTargets[i] as string)+" against "+(joystickAxis as string))
		if scalarTargets[i] == joystickAxis do
		(
-- 			print ("WOOHOO "+(scalarTargets[i] as string)+" matched "+(joystickAxis as string)+"!")
			--ok we now know that this jsAxis matches this expression.
			--so we need to tell the expression creator what axis to add a controller to on what bone
-- 			print "\r\n"
-- 			print ("*****************   Running create1dExpr on "+facialBone.name+", faceboneAxis "+fbax+", controller type "+conttype+", for pose "+poseName+" *******************")
-- 			print "\r\n"
			
			scalarToChangeIndex = i
			
-- 			if lyrCont != undefined do 
-- 			(
-- 				print ("Changing pose name from "+poseName+"to "+poseName+lyrCont+" due to layered controller on "+(facialBone as string))
-- 				poseName = poseName+lyrCont
-- 				
-- 				
-- 			)	

-- 			foundScalOffset = findString theexpr "scaleOffset"
-- 			
-- 			if foundScalOffset != undefined do 
-- 			(
-- 				removeStr = "(if (scaleOffset < 0,scaleOffset + 2,scaleOffset + 1)) + "
-- 				
-- 				print ("theExpr count = "+(theExpr.count as string))
-- 					theexpr = removeScaleOffsets theexpr removeStr 
-- 			)
-- 			
-- 			format ("Theexpr: "+"\n")
-- 			format (theexpr as string+"\n")
-- 			format ("...................."+"\n")
			create1DExpr facialBone contType fbAx poseName ambientName scalarNames scalarTargets jsMultiplier scalarToChangeIndex theexpr lyrCont
			
		)
	)
)



fn passDataToReadExpr ambientName jsAxis boneNumber jsAx poseName jsMultiplier = 
(
	
	for fb = 1 to facialBoneArray.count do
	(
		facialBone = getNodeByName (facialBoneArray[fb]+boneNumber)

		posCount = facialBone.position.controller.count
		for cC = 1 to posCount do
		(
			contType = "Position"

			lyrCont = undefined
			
			contName = facialBone.position.controller.getName cC
			if contName == (ambientName) do
			(
-- 				print ("found a "+ambientName+" Position controller on "+facialBone.name)
				--ok so now we need to query if the x y or z pos controller are float expressions
				--ok so now we need to query if the x y or z pos controller are float expressions
				
				if (facialBone.position.controller[cC].X_position.controller as string) == "Controller:Float_Expression" do
				(
					--now we need to query if the jsAxis is the driver in the expression
-- 					print ("X ROT was an EXPR")
					controller = ("$"+facialBone.name+".position.controller["+(cC as string)+"].X_position.controller")
					fbAx = "X"

-- 					print ("readExpression " +controller+" "+jsAxis+" "+facialBone+" "+jsAx+" "+fbAx+" "+contType+" "+poseName+" "+ambientName+" "+jsMultiplier)
					readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
				)

				if (facialBone.position.controller[cC].Y_position.controller as string) == "Controller:Float_Expression" do
				(
-- 					print ("Y ROT was an EXPR")
-- 					controller = facialBone.position.controller[cC].Y_position.controller
					controller = ("$"+facialBone.name+".position.controller["+(cC as string)+"].Y_position.controller")
					fbAx = "Y"

					readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
				)
		
				if (facialBone.position.controller[cC].Z_position.controller as string) == "Controller:Float_Expression" do
				(
-- 					print ("Z ROT was an EXPR")
-- 					controller = facialBone.position.controller[cC].Z_position.controller
					controller = ("$"+facialBone.name+".position.controller["+(cC as string)+"].Z_position.controller")
					fbAx = "Z"

					readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont	
				)	

				--need to do a check for if this controller is a float list and then handle that
				
				if (facialBone.position.controller[cC].X_position.controller as string) == "Controller:Float_List" do
				(
					--now we need to loop through all the children of this float control
					totalContCount = facialBone.position.controller[cC].X_position.controller.count
					
					for tc = 1 to totalContCount do 
					(
						if (facialBone.position.controller[cC].X_position.controller[tc].controller as string) == "Controller:Float_Expression" do
						(
							controller = ("$"+facialBone.name+".position.controller["+(cC as string)+"].X_position.controller["+(tc as string)+"].controller")
							fbAx = "X"

							lyrCont = (tc as string)
							
							readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont	
						)
					)
				)					

				if (facialBone.position.controller[cC].Y_position.controller as string) == "Controller:Float_List" do
				(
					--now we need to loop through all the children of this float control
					totalContCount = facialBone.position.controller[cC].Y_position.controller.count
					
					for tc = 1 to totalContCount do 
					(
						if (facialBone.position.controller[cC].Y_position.controller[tc].controller as string) == "Controller:Float_Expression" do
						(
							controller = ("$"+facialBone.name+".position.controller["+(cC as string)+"].Y_position.controller["+(tc as string)+"].controller")
							fbAx = "Y"

							lyrCont = (tc as string)
							readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
						)
					)
				)					

				if (facialBone.position.controller[cC].Z_position.controller as string) == "Controller:Float_List" do
				(
					--now we need to loop through all the children of this float control
					totalContCount = facialBone.position.controller[cC].Z_position.controller.count
					
					for tc = 1 to totalContCount do 
					(
						if (facialBone.position.controller[cC].Z_position.controller[tc].controller as string) == "Controller:Float_Expression" do
						(
							controller = ("$"+facialBone.name+".position.controller["+(cC as string)+"].Z_position.controller["+(tc as string)+"].controller")
							fbAx = "Z"

							lyrCont = (tc as string)
							readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
						)
					)
				)									
				
			)
		)
		
		rotCount = facialBone.rotation.controller.count
		for cC = 1 to rotCount do
		(
			contType = "Rotation"

			contName = facialBone.rotation.controller.getName cC
			if contName == (ambientName) do
			(
-- 				print ("found a "+ambientName+" Rotation controller on "+facialBone.name)
				--ok so now we need to query if the x y or z pos controller are float expressions
		
				if (facialBone.rotation.controller[cC].X_rotation.controller as string) == "Controller:Float_Expression" do
				(
					--now we need to query if the jsAxis is the driver in the expression
-- 					print ("X ROT was an EXPR")
					controller = ("$"+facialBone.name+".rotation.controller["+(cC as string)+"].X_Rotation.controller")
					fbAx = "X"

					readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
				)

				if (facialBone.rotation.controller[cC].Y_rotation.controller as string) == "Controller:Float_Expression" do
				(
-- 					print ("Y ROT was an EXPR")
-- 					controller = facialBone.rotation.controller[cC].Y_Rotation.controller
					controller = ("$"+facialBone.name+".rotation.controller["+(cC as string)+"].Y_Rotation.controller")
					fbAx = "Y"

					readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
				)

				if (facialBone.rotation.controller[cC].Z_rotation.controller as string) == "Controller:Float_Expression" do
				(
-- 					print ("Z ROT was an EXPR")
-- 					controller = facialBone.rotation.controller[cC].Z_Rotation.controller
					controller = ("$"+facialBone.name+".rotation.controller["+(cC as string)+"].Z_Rotation.controller")
					fbAx = "Z"

					readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
				)
				
				--need to do a check for if this controller is a float list and then handle that
				if (facialBone.rotation.controller[cC].X_rotation.controller as string) == "Controller:Float_List" do
				(
					--now we need to loop through all the children of this float control
					totalContCount = facialBone.rotation.controller[cC].X_rotation.controller.count
					
					for tc = 1 to totalContCount do 
					(
						if (facialBone.rotation.controller[cC].X_rotation.controller[tc].controller as string) == "Controller:Float_Expression" do
						(
							controller = ("$"+facialBone.name+".rotation.controller["+(cC as string)+"].X_rotation.controller["+(tc as string)+"].controller")
							fbAx = "X"

							lyrCont = (tc as string)
							readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
						)
					)
				)	

				if (facialBone.rotation.controller[cC].Y_rotation.controller as string) == "Controller:Float_List" do
				(
					--now we need to loop through all the children of this float control
					totalContCount = facialBone.rotation.controller[cC].Y_rotation.controller.count
					
					for tc = 1 to totalContCount do 
					(
						if (facialBone.rotation.controller[cC].Y_rotation.controller[tc].controller as string) == "Controller:Float_Expression" do
						(
							controller = ("$"+facialBone.name+".rotation.controller["+(cC as string)+"].Y_rotation.controller["+(tc as string)+"].controller")
							fbAx = "Y"
							
							lyrCont = (tc as string)
							readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
						)
					)
				)	

				if (facialBone.rotation.controller[cC].Z_rotation.controller as string) == "Controller:Float_List" do
				(
					--now we need to loop through all the children of this float control
					totalContCount = facialBone.rotation.controller[cC].Z_rotation.controller.count
					
					for tc = 1 to totalContCount do 
					(
						if (facialBone.rotation.controller[cC].Z_rotation.controller[tc].controller as string) == "Controller:Float_Expression" do
						(
							controller = ("$"+facialBone.name+".rotation.controller["+(cC as string)+"].Z_rotation.controller["+(tc as string)+"].controller")
							fbAx = "Z"

							lyrCont = (tc as string)
							readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
						)
					)
				)					
			)
		)
		
		scaleCount = facialBone.scale.controller.count
		for cC = 1 to scaleCount do
		(
			contType = "scale"

			contName = facialBone.scale.controller.getName cC
			if contName == (ambientName) do
			(
-- 				print ("found a "+ambientName+" scale controller on "+facialBone.name)
				--ok so now we need to query if the x y or z pos controller are float expressions
		
				if (facialBone.scale.controller[cC].X_scale.controller as string) == "Controller:Float_Expression" do
				(
					--now we need to query if the jsAxis is the driver in the expression
-- 					print ("X ROT was an EXPR")
					controller = ("$"+facialBone.name+".scale.controller["+(cC as string)+"].X_scale.controller")
					fbAx = "X"

					readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
				)

				if (facialBone.scale.controller[cC].Y_scale.controller as string) == "Controller:Float_Expression" do
				(
-- 					print ("Y ROT was an EXPR")
-- 					controller = facialBone.scale.controller[cC].Y_scale.controller
					controller = ("$"+facialBone.name+".scale.controller["+(cC as string)+"].Y_scale.controller")
					fbAx = "Y"

					readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
				)

				if (facialBone.scale.controller[cC].Z_scale.controller as string) == "Controller:Float_Expression" do
				(
-- 					print ("Z ROT was an EXPR")
-- 					controller = facialBone.scale.controller[cC].Z_scale.controller
					controller = ("$"+facialBone.name+".scale.controller["+(cC as string)+"].Z_scale.controller")
					fbAx = "Z"

					readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
				)
				
				--need to do a check for if this controller is a float list and then handle that
				if (facialBone.scale.controller[cC].X_scale.controller as string) == "Controller:Float_List" do
				(
					--now we need to loop through all the children of this float control
					totalContCount = facialBone.scale.controller[cC].X_scale.controller.count
					
					for tc = 1 to totalContCount do 
					(
						if (facialBone.scale.controller[cC].X_scale.controller[tc].controller as string) == "Controller:Float_Expression" do
						(
							controller = ("$"+facialBone.name+".scale.controller["+(cC as string)+"].X_scale.controller["+(tc as string)+"].controller")
							fbAx = "X"

							lyrCont = (tc as string)
							readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
						)
					)
				)	

				if (facialBone.scale.controller[cC].Y_scale.controller as string) == "Controller:Float_List" do
				(
					--now we need to loop through all the children of this float control
					totalContCount = facialBone.scale.controller[cC].Y_scale.controller.count
					
					for tc = 1 to totalContCount do 
					(
						if (facialBone.scale.controller[cC].Y_scale.controller[tc].controller as string) == "Controller:Float_Expression" do
						(
							controller = ("$"+facialBone.name+".scale.controller["+(cC as string)+"].Y_scale.controller["+(tc as string)+"].controller")
							fbAx = "Y"
							
							lyrCont = (tc as string)
							readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
						)
					)
				)	

				if (facialBone.scale.controller[cC].Z_scale.controller as string) == "Controller:Float_List" do
				(
					--now we need to loop through all the children of this float control
					totalContCount = facialBone.scale.controller[cC].Z_scale.controller.count
					
					for tc = 1 to totalContCount do 
					(
						if (facialBone.scale.controller[cC].Z_scale.controller[tc].controller as string) == "Controller:Float_Expression" do
						(
							controller = ("$"+facialBone.name+".scale.controller["+(cC as string)+"].Z_scale.controller["+(tc as string)+"].controller")
							fbAx = "Z"

							lyrCont = (tc as string)
							readExpression controller jsAxis facialBone jsAx fbAx contType poseName ambientName jsMultiplier lyrCont
						)
					)
				)					
			)
		)		
	)	
)

fn parsePoses boneNumber = 
(
	--clearListener()
	
	if ((progBar != undefined) and (progBar.isDisplayed)) do
	(destroyDialog progBar)
	CreateDialog progBar width:300 Height:30
	progBar.prog.color = [255,255,255] --white
	
	for i = 1 to poseArray.count do
	(
		--first set frame to the 2nd element of this item ie frame number
		poseFrame = posearray[i][2]
		poseName = poseArray[i][1]
		sliderTime = poseFrame
		
		--now for each joystick query their x and y positions
		for js = 1 to ambientArray.count do
		(
			thisJoystick = getNodeByName ("CTRL_"+ambientArray[js])

			if thisJoystick == undefined then 
			(
				--Print ("***WARNING!*** Couldn't find "+("CTRL_"+ambientArray[js]))
			)
			else
			(
				jsPos = in coordsys parent thisJoystick.position
				
				myX = jsPos[1]
				newX = ( 1 / myX )
				jsXMultiplier = newX as float

				
				myY = jsPos[2]
				newY = ( 1 / myY )
				jsYMultiplier = newY as float

				
					if myX != 0 do
					(
						--ok the joystick has moved in the x position
	-- 					print ("Need to create X expr on "+ambientArray[js]+" for pose "+poseName)

						jsAxis = thisJoystick.position.controller.zero_pos_xyz.x_position.controller
						jsAx = "X"

						passDataToReadExpr ambientArray[js] jsAxis boneNumber jsAx poseName jsXMultiplier
					)
					
					if myY != 0 do
					(
	-- 					print ("Need to create Y expr on "+ambientArray[js]+" for pose "+poseName)

						jsAxis = thisJoystick.position.controller.zero_pos_xyz.Y_position.controller
						jsAx = "Y"

						passDataToReadExpr ambientArray[js] jsAxis boneNumber jsAx poseName jsYMultiplier
					)
			)
		)
		
		progBar.prog.value = (100.*i/poseArray.count)
		
-- 		sliderTime = 0f
	)
	DestroyDialog progbar
)


fn connect1dToAmbientJoysticks = 
(
	--firstly make the 1d joysticks
	
	existingFaceFXNode = getNodeByName "FaceFX"

	layer = layermanager.getLayerFromName "FacialUI_Visuals" 

	if existingFaceFXNode != undefined do 
	(
		layer.addNode existingFaceFXNode 
	)

	
	
	if existingFaceFXNode == undefined do 
	(
		if ((progBar != undefined) and (progBar.isDisplayed)) do
		(destroyDialog progBar)
		CreateDialog progBar width:300 Height:30
		progBar.prog.color = [050,200,050] 
		
		for sl = 1 to poseArray.count do
	-- 	for sl = 1 to 2 do
		(
-- 			print "000000000000000000000000000000000000000000000000000000000000000000000000000000000000000"			
-- 			print ("poseArray["+(sl as string)+"] = "+(poseArray[sl] as string))
			
			
			create1DSlider 1 poseArray[sl][1] poseArray[sl][3]
			
			layer = layermanager.getLayerFromName "FacialUI_Visuals" 
			rectJs = getNodeByName ("RECT_"+poseArray[sl][1])
			textJs = getNodeByName ("TEXT_"+poseArray[sl][1])
			layer.Addnode rectJS
-- 				print ("Added "+rectJS.name+" to "+"FacialUI_Visuals")
			layer.Addnode textJS
-- 				print ("Added "+textJs.name+" to "+"FacialUI_Visuals")
			
			controlJs = getNodeByName poseArray[sl][1]
			layer = layermanager.getLayerFromName "FacialUI_Controls" 
			layer.addNode controlJS
-- 				print ("Added "+textJs.name+" to "+"FacialUI_Controls")		

			progBar.prog.value = (100.*sl/poseArray.count)
		)
		
		--now create the facefx text parent obj
		faceFXText = text size:0.25 kerning:0 leading:0 transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0.215069,0,-0.0633061]) isSelected:on
		faceFXText.text = "FaceFX"
		faceFXText.render_displayRenderMesh = true
		faceFXText.thickness = 0.01
		faceFXText.sides = 3
		faceFXText.name = "FaceFX"	
		in coordsys world faceFXText.pos = [0.45,0,0.1]
		
		--now link all the ffx rectangles to the faceFX object

		for o in createdJoysticks do
		(
			o.parent = faceFXText
		)	
		
		faceFXText.scale = [0.3,0.3,0.3]
		in coordsys world faceFXText.pos = [0.6,0.0,1.8]
		
		layer = layermanager.getLayerFromName "FacialUI_Visuals" 
		layer.addNode faceFXText 		
		
		
	)
	--setup done.
	
	--now we need to find all the facial bones in the scene
	faceBoneIterations = #()
	
	--i think i would be better to get the specific faceroot
	faceRootNode = getNodeByName ("FaceRoot_"+geo.name)
	
	if faceRootNode != undefined then
	(
		rigNumber = (substring FaceRootNode.name 14 4)
		
		appendIfUnique faceBoneIterations rigNumber
		
		--start the clever stuff!
		
		for fNo = 1 to faceBoneIterations.count do 
		(
			--boneNumber is the suffix numbers on the bones
			--thisBoneNumber = "_000"
-- 			iVal = fNo
			thisBoneNumber = faceBoneIterations[fNo]
			parsePoses thisBoneNumber
			
-- 			progBar.prog.value = (100.*iVal/faceBoneIterations.count)
		)
		
-- 		destroyDialog progBar
	)
	else
	(
		messageBox ("WARNING! Couldn't find "+("FaceRoot_"+geo.name))
	)
)

fn cleanFloatLists obj =
(
	posCount = obj.position.controller.count
	
	for p = posCount to 3 by -1 do
	(
		cont = obj.position.controller[p]
		
		conType = "Controller:Bezier_Float"  
		
		if(((obj.position.controller[p].X_Position.controller as string) == conType) and
		((obj.position.controller[p].Y_Position.controller as string) == conType) and
		((obj.position.controller[p].Z_Position.controller as string) == conType) ) then
		(		
			--ok we can delete this controller as its empty
			
			obj.pos.controller.delete p
		)
		
	)
		
	rotCont = obj.rotation.controller.count
	for p = rotCont to 3 by -1 do
	(
		cont = obj.rotation.controller[p]
		
		conType = "Controller:Bezier_Float"  
		
		if(((obj.rotation.controller[p].X_rotation.controller as string) == conType) and
		((obj.rotation.controller[p].Y_rotation.controller as string) == conType) and
		((obj.rotation.controller[p].Z_rotation.controller as string) == conType) ) then
		(		
			--ok we can delete this controller as its empty
			
			obj.rotation.controller.delete p
		)
		
	)
	
	sclCont = obj.scale.controller.count
	for p = sclCont to 3 by -1 do
	(
		cont = obj.scale.controller[p]
		
		conType = "Controller:Bezier_Float"  
		
		if(((obj.scale.controller[p].X_scale.controller as string) == conType) and
		((obj.scale.controller[p].Y_scale.controller as string) == conType) and
		((obj.scale.controller[p].Z_scale.controller as string) == conType) ) then
		(		
			--ok we can delete this controller as its empty
			
			obj.scale.controller.delete p
		)
		
	)
	
)

fn buildBoneList = --builds an array of all the bones so we can loop thru when required rather than looping through all objects
(
	for o in objects do 
	(
		if classof o == BoneGeometry do 
		(
			appendIfUnique boneList o
		)
	)
)

fn runfaceFxGen =
(
-- 	poseArray = parsePoseFile facePoseTextFile
	
	--first off we need to ensure we are on latest of the pose and anim Files
	
	fileToSync = getFiles selectedAnim
	WWP4vSync fileToSync
	
	fileToSync = getFiles facePoseTextFile
	WWP4vSync fileToSync 

	parsePoseFile facePoseTextFile
	
	--clearListener()
	
	for f in faceBoneList[1] do 
	(
		append facialBoneArray f
	)

	loadFaceFXAnim() --first we need to load the facefx anim

	existingFaceFXNode = getNodeByName "FaceFX"
	
	buildBoneList()
		
	connect1dToAmbientJoysticks()
	
	runConcatScale()
	
	--need to clean the expressions afterwards
	for o in boneList do 
	(
		if substring o.name 1 3 == "FB_" do 
		(
			cleanFloatLists o
		)
	)

	print ("FaceFx creation complete.")
)

if geo != undefined then
(
	with Redraw off
	trashNodes = #(
		"RECT_LookAT_Activator",
		"CTRL_LookAT_Activator",
		"TEXT_LookAT_Activator"
		)
	for t in trashNodes do 
	(		
		trash = getNodeByName t
		if trash != undefined do 
		(
			delete trash
		)
	)
	
	runfaceFxGen()
	
	--now bring in the image plane
	
	--fileIn (theWildWest+"script/3dsMax/Characters/Rigging/ambientFacial/addFaceFxImagePlane.ms")		
	
	--we will bring in the full 3d template head instead.
	fileIn (theWildWest+"script/3dsMax/Characters/Rigging/ambientFacial/mergeGuideHead.ms")		

)
else
(
	format ("Cannot continue. geo == undefined")
)