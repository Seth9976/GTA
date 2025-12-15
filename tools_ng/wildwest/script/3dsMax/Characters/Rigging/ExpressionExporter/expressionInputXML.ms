-- Tool to take expression xml and regenerate expressions contained therein
-- Matt Rennie
-- November 2011

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


-- filein (RsConfigGetWildWestDir() + "script/3dsMax/_config_files/Wildwest_header.ms")
-- filein (RsConfigGetWildWestDir() + "script/3dsMax/_common_functions/FN_Rigging.ms")
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

objName = undefined
rolloutName = undefined
attrName = #()
attrMin = #()
attrMax = #()
attrLabel = #()


expObj = undefined
expCont = undefined
expString = undefined
scalarObjects = #()
scalarNames = #()
scalarConts = #()	
facialRollout = #()

rigBones = #()--dynamically populated array of bones which have had expressions on them	

exprObjArray = #(
	#(), --name of object
	#(), --name of parent
	#(), --transform in parent space
	#(), --is controller frozen or not (true / false). True = it is, flase = it isn't
	#() --is this an expression object
	)

	
createdExprObjs = #(
	#(), --name of obj
	#() --bit stating if this has an expression
	) --stores objects created by the expression object creation so we can iterate through and decide what to delete at the end
	
nodesToRemove = #()
exprNodes = #()	
NodesToKeep = #()	
	
parentNodes = #()	
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
fn debugPrint printStr = --this is a little function to replace the debugPrint command. This allows us then to be able to globally turn on and off debugPrint cstatements.
(
	if debugPrintVal == true do
	(
		Print printStr
	)
)	


fn testParent obj = -- adds parent of a specified node to the parent node array
(
	thisParent = obj.parent
	if thisParent != undefined do
	(
		appendIfUnique parentNodes thisParent
		--print ("testParent added "+thisParent.name+" to parentNode array")
		testParent thisParent
	)
)

fn cleanHierarchy = --used to clean out objects which are not needed for expressions
(
	debugprint ("Initialising cleanHierarchy...")
	
	--loop through all of the nodes marked as expression objects
	--find their parent nodes which we will obviously want to keep
	--as they have a child which is an expression	

	for i = 1 to exprObjArray[5].count do
	(
		if exprObjArray[5][i] == "true" do --ok we are marked as an expression
		(
			for p = 1 to createdExprObjs[1].count do
			(
				if createdExprObjs[1][p].name == exprObjArray[1][i] do
				(
					thisNode = createdExprObjs[1][p]
					thisParent = thisNode.parent
					if thisParent != undefined do
					(
						--print ("adding "+thisParent.name+" to parentNodes array")
						appendIfUnique parentNodes thisNode
						appendIfUnique parentNodes thisParent
						testParent thisParent
					)
				)
			)
		)
	)
	
	for i = 1 to nodesToKeep.count do 
	(
		
	)
	
	--now compare the createdObjects array with the parentNodes array
	--remove any nodes in the parentNodes array from the created nodes array
	-- which should leave us with created nodes which we can remove
	
	for i = 1 to createdExprObjs[1].count do
	(
		keepMe = false
		for p = 1 to parentNodes.count do
		(
			if createdExprObjs[1][i] == parentNodes[p] do
			(
				debugprint ("We need to keep "+createdExprObjs[1][i].name)
				keepMe = true
			)
		)
		
		if keepMe == false do
		(
			appendIfUnique nodesToRemove createdExprObjs[1][i]
			--print ("We can remove "+createdExprObjs[1][i].name)
		)
	)
	
	
-- 	print ("-----------------")
-- 	print "\n"
-- 	print "Nodes to remove should be:"
-- 	for i = 1 to nodesToRemove.count do
-- 	(
-- 		print (nodesToRemove[i] as string)
-- 	)
-- 	print "\n"
-- 	print ("-----------------")
	
	delete nodesToRemove
	
	print ("Closing cleanHierarchy.")
)

-- function to generate an expression

fn generateExpressionIM expObj expCont scalarObjects scalarNames scalarConts expString=
(
	--freeze transforms on the object to gain expressions
	
	expNode = getNodeByName expObj
	
	if expNode == undefined do
	(
		--ok try and strip off ' characters
		if substring expObj 1 1 == "'" do
		(
			nameLength = expObj.count
			expTempName = substring expObj 2 (nameLength - 2)
			expNode = getNodeByName expTempName
		)
	)
	
	if expNode == undefined then
	(
		messagebox ("WARNING! Couldn't find "+expObj)
	)
	else
	(
	
		select expNode
		--should i add a float expression node at this point?

		
		expObj = expNode.name
		
		/*
		need to pass in:
			1) expObj =  name of object the expression is for
			2) expCont = controller the expression is on (as a string)
			3) scalarObjects = name of objects used as drivers as an array of string 
			4) scalarNames = name of scalars - do this as an array (of strings) so we cna loop through multiple scalars
			5) scalarConts = controller the scalars point to - do this as array (of strings) with an entry for each item in the scalarNames array
			6) expString = full expression string
		*/	
		
		debugprint ("Expression generating on "+expObj)	
		
		debugprint "----------------------------------------------"
		debugprint "\r\n"
		debugprint ("expObj = "+ (expObj as string))
		debugprint ("expCont = "+ (expCont as string))
		for i = 1 to scalarObjects.count do
		(
			debugprint ("scalarObjects["+(i as string)+"] = "+ (scalarObjects[i] as string))
		)
		for i = 1 to scalarNames.count do
		(
			debugprint ("scalarNames["+(i as string)+"] = "+ (scalarNames[i] as string))
		)	
		for i = 1 to scalarConts.count do
		(
			debugprint ("scalarConts["+(i as string)+"] = "+ (scalarConts[i] as string))
		)		
		
		debugprint ("expString = "+(expString as string))
		debugprint "\r\n"
		debugprint "----------------------------------------------"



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
				debugprint ("Prepping expr for "+scalarNames[i]+" (index:"+(i as string)+")")
				SVN = scalarNames[i]
				debugPrint ("SVN = "+(SVN as string))
				
				scalContStr = (scalarConts[i] as string)
					debugprint "\r\n"
					debugPrint ("scalContStr  = "+scalarConts[i])
					scalCont = execute (scalContStr as string)
								
				newfcStr.AddScalarTarget SVN scalCont --add scalar pointing to the controller of the scalar object
					
				debugprint ("Expr prep for "+scalarNames[i]+" (index:"+(i as string)+") complete")
				debugprint ("-------------------------------------------------------------------------------------"+"\r\n")
			)
		)	
		debugPrint ("setting expression to :\r\n"+expString)

			newfcStr.SetExpression expString
				
				debugPrint ("Expression created on "+expObj+" for "+expCont)
				debugPrint "```````````````````````````````````````````````````````"
		
		appendIfUnique nodesToKeep expNode
		
	)
)

fn prepExpressionString expObj expCont scalarObjects scalarNames scalarConts expString = 
(
	debugprint ("Running prepExpressionString on "+expObj)
	initialString = expString
	
	scalarNamesLength = scalarNames[1].count
	substit = (substring scalarNames[1] (scalarNamesLength - 2) 3) 
	
	if substit == "Rot" do
	(
		stringToReplace = scalarNames[1]
		replaceToString = (" radToDeg ("+stringToReplace+")" )
-- 		print ("Converting \t"+initialString)
		initialString = substituteString initialString stringToReplace replaceToString
-- 		print ("Converted to \t"+initialString)
	)

	formattIngStr = ("\r\n"+" + ")
	replaceString = "+"
	
	
	expString = substituteString initialString replaceString formattingStr

-- 	clearListener()
	debugprint "---------------------------"
	debugprint expString
	debugprint "---------------------------"

		--need to modify the scale expression to have a 1 + at the start.
		controlStr = (filterString expCont "." )
		if controlStr[1] == "Scale" do
		(
-- 			expString = ("1 + ("+expString+")")
-- 			expString = ("("+expString+")")
			

			
		)
		
			
	debugprint ("expCont = "+expCont)
	
	generateExpressionIM expObj expCont scalarObjects scalarNames scalarConts expString	
		
	for i = 1 to createdExprObjs[1].count do
	(
		if createdExprObjs[1][i] == expObj do
		(
			createdExprObjs[2][i] = 1
		)
	)
)

--this function takes the parsed data from the xml and then prepares it so it can be passed to the generateExpressionIM function
fn configSpring spCont spObj springStrengthX springStrengthY springStrengthZ springDampenX springDampenY springDampenZ springLinkParams springXInfluence springYInfluence springZInfluence springXLimitMin springYLimitMin springZLimitMin springXLimitMax springYLimitMax springZLimitMax springPreserveXFormsOnFreeze springGravityX springGravityY springGravityZ springGravityAxisX springGravityAxisY springGravityAxisZ =
(
	springObj = getNodeByName spObj
	
	transType = spCont
	
	if spObj != undefined then
	(
		if (springObj.position.controller as string) != "Controller:Position_List" do
		(
			springObj.position.controller = Position_List ()
			springObj.rotation.controller = Rotation_List ()
			springObj.scale.controller = Scale_List ()
		)

		if transType == "Position" do 
		(
			initCount = springObj.pos.controller.count
			springObj.pos.controller.available.controller = RsSpring()
			rsSpringCont = springObj.pos.controller[(initCount + 1)]
						
			rsSpringCont.strengthX = (springStrengthX as float) 
			rsSpringCont.strengthY = (springStrengthY as float) 
			rsSpringCont.strengthZ = (springStrengthZ as float) 
			rsSpringCont.dampenX = (springDampenX as float) 
			rsSpringCont.dampenY = (springDampenY as float) 
			rsSpringCont.dampenZ = (springDampenZ as float) 
			
			if springLinkParams == "true" then
			(
				springLinkParams = true
			)
			else
			(
				springLinkParams = false
			)			
			
			rsSpringCont.LinkParams = (springLinkParams) 
			rsSpringCont.XInfluence = (springXInfluence as float) 
			rsSpringCont.YInfluence = (springYInfluence as float) 
			rsSpringCont.ZInfluence = (springZInfluence as float) 
			rsSpringCont.XLimitMin = (springXLimitMin as float) 
			rsSpringCont.YLimitMin = (springYLimitMin as float) 
			rsSpringCont.ZLimitMin = (springZLimitMin as float) 
			rsSpringCont.XLimitMax = (springXLimitMax as float) 
			rsSpringCont.YLimitMax = (springYLimitMax as float) 
			rsSpringCont.ZLimitMax = (springZLimitMax as float) 
			
			if springPreserveXFormsOnFreeze == "true" then
			(
				springPreserveXFormsOnFreeze = true
			)
			else
			(
				springPreserveXFormsOnFreeze = false
			)
			
			rsSpringCont.PreserveXFormsOnFreeze = springPreserveXFormsOnFreeze
			rsSpringCont.GravityX = (springGravityX as float)
			rsSpringCont.GravityY = (springGravityY as float)
			rsSpringCont.GravityZ = (springGravityZ as float)
			rsSpringCont.gravity_axisX = (springGravityAxisX as float)
			rsSpringCont.gravity_axisY = (springGravityAxisY as float)
			rsSpringCont.gravity_axisZ = (springGravityAxisZ as float)
			
			appendIfUnique nodesToKeep springObj
		)
		
		if transType == "Rotation" do
		(
			initCount = springObj.rotation.controller.count
			springObj.rotation.controller.Available.controller = RsSpringRotationController ()
			rsSpringCont = springObj.rotation.controller[(initCount + 1)]
			rsSpringCont.strengthX = (springStrengthX as float) 
			rsSpringCont.strengthY = (springStrengthY as float) 
			rsSpringCont.strengthZ = (springStrengthZ as float) 
			rsSpringCont.dampenX = (springDampenX as float) 
			rsSpringCont.dampenY = (springDampenY as float) 
			rsSpringCont.dampenZ = (springDampenZ as float) 
			
			if springLinkParams == "true" then
			(
				springLinkParams = true
			)
			else
			(
				springLinkParams = false
			)	
			
			rsSpringCont.LinkParams = springLinkParams 
			rsSpringCont.XInfluence = (springXInfluence as float) 
			rsSpringCont.YInfluence = (springYInfluence as float) 
			rsSpringCont.ZInfluence = (springZInfluence as float) 
			rsSpringCont.XLimitMin = (springXLimitMin as float) 
			rsSpringCont.YLimitMin = (springYLimitMin as float) 
			rsSpringCont.ZLimitMin = (springZLimitMin as float) 
			rsSpringCont.XLimitMax = (springXLimitMax as float) 
			rsSpringCont.YLimitMax = (springYLimitMax as float) 
			rsSpringCont.ZLimitMax = (springZLimitMax as float) 
			
			if springPreserveXFormsOnFreeze == "true" then
			(
				springPreserveXFormsOnFreeze = true
			)
			else
			(
				springPreserveXFormsOnFreeze = false
			)			
			rsSpringCont.PreserveXFormsOnFreeze = springPreserveXFormsOnFreeze 
			rsSpringCont.GravityX = (springGravityX as float)
			rsSpringCont.GravityY = (springGravityY as float)
			rsSpringCont.GravityZ = (springGravityZ as float)
			rsSpringCont.gravity_axisX = (springGravityAxisX as float)
			rsSpringCont.gravity_axisY = (springGravityAxisY as float)
			rsSpringCont.gravity_axisZ = (springGravityAxisZ as float)
			
			appendIfUnique nodesToKeep springObj
		)
		
		if transType == "Scale" do 
		(
		)
	)
	else
	(
		messagebox ("WARNING! Couldn't find "+spObj) beep:true
	)
)

--this function takes the parsed data from the xml and then prepares it so it can be passed to the generateExpressionIM function
fn prepStringForExpression expObj expCont expString scalarObjects scalarNames scalarConts facialRollout =
(
	
	debugprint ("expObj = "+ expObj as string)
	debugprint ("expCont = "+ expCont as string)
	debugprint ("expString = "+ expString as string)
	debugprint ("scalarObjects = "+ scalarObjects as string)
	debugprint ("scalarNames = "+ scalarNames as string)
	debugprint ("scalarConts = "+ scalarConts as string)
	debugprint ("facialRollout = "+facialRollout as string)
	
	debugprint ("Initialising prepStringForExpression on "+expObj)
	axisToUse = (substring expCont 1 1)
	transType = (substring expCont 3 50)
	
	--firstly need to add a controller to the stack with the name of the first scalarName.
	debugPrint ("trying to get node "+expObj)

-- 	expressionObj = getNodeByName expObj
	expressionObjStr = ("$"+expObj)
	expressionObj = execute expressionObjStr
	
	appendIfUnique rigBones expressionObj
-- 	print ("Appending "+expressionObj.name+" to rigBones array for later")
	
	if expressionObj == undefined then
	(
		print ("SSSSSSSSSSSSSSSSSHHHHHHHHHHHHHHHHHIT. Couldnt find "+expObj)
	)
	else
	(
	
		if (expressionObj.position.controller as string) != "Controller:Position_List" do
		(
			expressionObj.position.controller = Position_List ()
			expressionObj.rotation.controller = Rotation_List ()
			expressionObj.scale.controller = Scale_List ()
		)

		controllerCount = ("$"+expObj+"."+transType+".controller."+"count")
		controllerCount = execute controllerCount 

-- 		myBoneObj = getNodeByName expObj
		myBoneObj = expressionObj
		
		foundCont = false
		
			contName = scalarNames[1]
			ctrlCountStr = ("$"+myBoneObj.name+"."+transType+".controller.count")
			ctrlCount = execute ctrlCountStr

			for i = ctrlCount to 1 by -1 do
			(
				myContStr = ("$"+myBoneObj.name+"."+transType+".controller["+(i as string)+"].name")
				myContName = execute myContStr

				if myContName == (contName) do
				(
					debugPrint ("Found "+transType+" on "+("$"+myBoneObj.name+"."+transType+".controller"))
					foundCont = true
				)
			)	

		controllerCount = ("$"+expObj+"."+transType+".controller."+"count")
		controllerCount = execute controllerCount 			

		if foundCont == false then
		(
			if (transType == "Rotation") or (transType == "rotation") then
			(
				expContForMaxStr = ("$"+expObj+"."+transType+".controller."+"available.controller = Euler_XYZ ()")	
				debugPrint ("executing: "+expContForMaxStr)
					expContForMax = execute expContForMaxStr 
			)
			else
			(
				if (transType == "Position") or (transType == "position") then
				(
					expContForMaxStr = ("$"+expObj+"."+transType+".controller."+"available.controller = Position_XYZ ()")	
					debugPrint ("executing: "+expContForMaxStr)
						expContForMax = execute expContForMaxStr 
				)
				else
				(
					expContForMaxStr = ("$"+expObj+"."+transType+".controller."+"available.controller = ScaleXYZ ()")	
					debugPrint ("executing: "+expContForMaxStr)
						expContForMax = execute expContForMaxStr 			
				)
			)

			expContForMaxStr = ("$"+expObj+"."+transType+".controller.setName "+((controllerCount + 1) as string)+" "+"\""+scalarNames[1]+"\"")

			debugPrint ("executing controller rename : "+expContForMaxStr)	
				execute expContForMaxStr

			expContForMaxStr = ("$"+expObj+"."+transType+".controller["+((controllerCount + 1) as string)+"]."+expCont+".controller = Float_Expression ()")
			debugPrint ("executing: "+expContForMaxStr)	
				execute expContForMaxStr 
			

			expCont = ("."+transType+".controller["+((controllerCount + 1) as string)+"]."+expCont+".controller")
		)
		else
		(
			debugPrint ("scalarNames[1] = "+(scalarNames[1]))
			debugPrint ("transType = "+transType)
			debugPrint ("expCont = "+expCont)
			debugPrint (" fullStr="+ ("."+transType+".controller."+(scalarNames[1])+"."+expCont+".controller"))
	-- 		messageBox ("scalarNames[1] = "+(scalarNames[1])+"transType = "+transType+"expCont = "+expCont+" fullStr="+ ("."+transType+".controller."+(scalarNames[1])+"."+expCont+".controller"))

			expContForMaxStr = ("$"+expObj+"."+transType+".controller."+(scalarNames[1])+"."+expCont+".controller = Float_Expression ()")
			debugPrint ("executing: "+expContForMaxStr)	
				execute expContForMaxStr 
				
			expCont = ("."+transType+".controller."+(scalarNames[1])+"."+expCont+".controller")			
		)
		
		--now for each controller in the scalarConts array we need to build that controller string
		for i = 1 to scalarConts.count do
		(		
			thisNodeNotTrans = false
			
			TransStrings = #(
				"_Position",
				"_position",
				"_Rotation",
				"_rotation",
				"_Scale",
				"_scale"
				)

			for t = 1 to TransStrings.count do
			(
				testStr = scalarConts[i] 
				testLength = testStr.count
				if (substring scalarConts[i] 2 (testLength - 1)) == TransStrings[t] then
				(
					thisNodeNotTrans = true
					--print ("thisNodeNotTrans set to true")
				)
				else
				(
					--print (scalarConts[i]+" != "+TransStrings[t])
				)
			)

			if thisNodeNotTrans == false then
			(
				scalCont = (scalarConts[i])

				debugPrint "====================================================="
				
				debugPrint ("Attempting to use "+facialRollout[i]+" with object "+scalarObjects[i]+" as rollout name")
				tmpScalarCont = ("$"+scalarObjects[i]+".modifiers[#Attribute_Holder]"+facialRollout[i]+"."+scalCont+".controller")
				debugPrint ("---FOUND CUSTOM ATTR: "+tmpScalarCont )
				scalarConts[i] = tmpScalarCont
			)
			else
			(			
				axisToUse = (substring scalarConts[i] 1 1)
				transType = (substring scalarConts[i] 3 50)
				
				debugPrint ("scalarConts["+(i as string)+"] = "+scalarConts[i])
				debugPrint ("transType = "+transType)
				
				cType = undefined
				
				if (transType == "Rotation") or (transType == "rotation") then
				(
					debugPrint "transType = Rotation"
					ctype = "Zero_Euler_XYZ."
				)	
				else
				(
					if (transType == "Position") or (transType == "position") then
					(
						debugPrint "transType = Position"
						cType = "Zero_Pos_XYZ."
					)
					else
					(
						debugPrint "transType = Scale"
						cType = "Zero_Scale_XYZ."
					)
				)
				
				if useZeroControllers == false do
				(
					cType = "" --this will stop us from looking for a frozen controller
				)
				tmpScalarCont = ("$"+scalarObjects[i]+"."+transType+".controller."+cType+scalarConts[i]+".controller")

				
				scalarConts[i] = tmpScalarCont
			)
		)

		debugprint "\r\n"
		
		debugPrint ("NEW scalarConts = "+(scalarConts as string))
			

		prepExpressionString expObj expCont scalarObjects scalarNames scalarConts expString 
			

	)
)

fn createCattRollout objName rolloutName attrName attrMin attrMax attrLabel attrDefault= --function to create attribute holder and custom attributes inisde it
(
	--objName = string of object to receive the attribute holder
	--rolloutName = string for name of rollout
	--attrName = name of the attribute as seen in the UI
	debugprint ("running createCattRollout on "+objName)	

	
	currentJoystick = getNodeByName objName
	debugPrint ("currentJoystick = "+currentJoystick.name)
	
-- 	if currentJoystick.modifiers[#Attribute_Holder] != undefined do
-- 	(
-- 		modIndex = undefined
-- 		for i = 1 to currentJoystick.modifiers.count do
-- 		(
-- 			if (currentJoystick.modifiers[i] as string) == "EmptyModifier:Attribute Holder" do
-- 			(
-- 				modIndex = i
-- 				print ("deleted attribute holder from "+currentJoystick.name)
-- 			)
-- 		)
-- 		deleteModifier currentJoystick modIndex
-- 	)	
-- 	

	-- *** NEED TO FIND A WAY TO CHECK IF CURRENT ATTRIBUTE ALREADY EXISTS
	-- *** THEN ONLY CREATE IT IF IT DOESNT RATHER THAN
	-- *** DELETING ANY THAT ALREADY EXIST AS THIS PREVENTS US FROM CREATING 
	-- *** MULTIPLE ROLLOUTS

	foundStr = undefined
	rolloutPresent = false
	if currentJoystick.modifiers[#Attribute_Holder] == undefined then
	(
		addModifier currentJoystick (EmptyModifier()) 
		debugPrint ("Added Attr holder to "+currentJoystick.name)
	)
	else
	(
		debugprint ("RUNNING: "+"custAttributes.count $"+currentJoystick.name+".modifiers[#Attribute_Holder]")
		select currentJoystick
		attrCount = custAttributes.count $.modifiers[#Attribute_Holder] 
		
		debugprint ("found "+(attrCount as string)+" attr defs")

		for cnt = 1 to attrCount do
		(
			--what we do here is get the ca defintion and search for the rollout name
			--if we find it then we know these attrs have been created so we can skip 
			--otherwise we generate it
			a = custattributes.getDef currentJoystick.modifiers[#Attribute_Holder] cnt
			defStr = custAttributes.getDefSource a

			
			foundRollout = false
-- 			rolloutName = "L_Brow_out"
			strToFind = ("attributes "+rolloutName)
			--ok now we need to search the string for rolloutName
			foundStr = findString defStr strToFind
			--print ("foundStr:"+(foundStr as string))
			if foundStr != undefined do 
			(
				rolloutPresent = true
			)
		)
	)
	
	if rolloutPresent == false do
	(
		--messagebox ("Creating "+rolloutName+" attributes as it couldnt be found.")
		debugprint ("Creating "+rolloutName+" attributes.")
		facialMultipliersCA = (currentJoystick.name)

			posVal = "1"
			negval = "-1"		
			defaultVal = "0"		
		------------------------------------------------
		rolloutCreateStr1 = (facialMultipliersCA +" = attributes "+rolloutName +"\n" +"(" +"\n" +"\t" +"parameters main rollout:params"+"\n" +"\t"+"(" )
			
		rolloutCreateStr2 = "" --start as empty string
		
		for i = 1 to attrName.count do
		(
			codeTrackName= (attrName[i]) --name as seen inside the code and track view
			
			cAttrName = attrLabel[i]--name as seen in the ui
		
			rolloutCreateStr2 = (rolloutCreateStr2 +( "\n" +"\t" +"\t" +codeTrackName+" type:#float ui:" +codeTrackName+" default:" +defaultVal ))
		)

		rolloutCreateStr3 = ("\n"+"\t"+")"+"\n" +"\t"  +"rollout params "+" \"" +rolloutName+"\"" +"\n" +"\t" +"(" 	)
			
		rolloutCreateStr4 = ""
			
		for i = 1 to attrName.count do
		(
			posVal = attrMax[i]
			negVal = attrMin[i]

			codeTrackName= (attrName[i]) --name as seen inside the code and track view
				
-- 				cAttrName = attrName[i]--name as seen in the ui
			cAttrName = attrLabel[i]--name as seen in the ui
			
			rolloutCreateStr4 = (rolloutCreateStr4 +"\n" +"\t"+"\t"  +"spinner "+codeTrackName+" \"" +cAttrName+"\"" +" "+"fieldwidth:40 range:["+(negVal as string)+","+(posVal as string)+","+(defaultVal as string)+"] type:#float" )
		)

		rolloutCreateStr5 = ("\n" +"\t" +")" +"\n" +")"+"\n" +"\n" +"\t" +"custAttributes.add $" +currentJoystick.name+".modifiers[#'Attribute holder'] "+facialMultipliersCA)

		rolloutCreation = (rolloutCreateStr1 + rolloutCreateStr2 + rolloutCreateStr3 +rolloutCreateStr4 +rolloutCreateStr5)
	-- 	clearListener()
		debugprint ("rolloutCreation should do:")
	--*** NEED TO FIND A WAY HERE TO TEST IF THESE ATTRIBUTES ALREADY EXIST (THEY MAY BECAUSE OF MULTIPLE JOINTS SHARING SAME ATTRS I.E. AMBIENT FACES
		debugprint rolloutCreation
			execute rolloutCreation		
		
		--now add bezier floats controllers to these attributes

		for i = 1 to attrName.count do
		(
			codeTrackName= (attrName[i]) --name as seen inside the code and track view
			
			cont1 = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+rolloutName+"."+codeTrackName+".controller = bezier_float ()")
			debugprint ("TRYING: "+cont1)
			doneCont1 = execute cont1
			--now try and set the attribute to its default value
			defVal = attrDefault[i]
			cont1 = ("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+rolloutName+"."+codeTrackName+" = "+defVal)
			execute cont1
			
			if doneCont1 != undefined then
			(
				debugprint ("Custom Attribute created: "+("$"+currentJoystick.name+".modifiers[#Attribute_Holder]."+rolloutName+"."+codeTrackName+".controller")) 
			)
			else
			(
				messagebox "FUCK SAKE! Couldnt make it" beep:true
			)
		)	
	)
)




fn parseXML facialXmlFile = 
(
-- 	facialXmlFile = undefined
	
	rigBones = #()
	
-- 	if mjrBodyXferFile != undefined do --this is for passing files from other scripts such as the body transfer tool
-- 	(
-- 		facialXmlFile = mjrBodyXferFile 
-- 	)
-- 	
-- 	if facialXmlFile == undefined do
-- 	(
-- 		facialXmlFile = getOpenFileName caption:"XML File" types:"XML Data (*.xml)|*.xml|All Files (*.*)|*.*|"
-- 	)

	debugPrint ("Picked "+facialXmlFile)

	--now using the path to the xml file find the path to the expression object data file
	
	filePath = getFilenamePath facialXMLFile
	fileName = ( filterstring (getFilenameFile facialXMLFile) ".")
	
	fileNameLength = fileName[1].count
	fileName = (substring fileName[1] 1 (fileNameLength - 7))
	
	exprObjDataFile = (filePath+"/"+fileName+"_EXPRObjs.dat")	
	
	debugprint ("Looking for "+exprObjDataFile )
		
-- 	foundExprObjFile = doesFileExist  exprObjDataFile
-- 		
-- 	if foundExprObjFile == false then
-- 	(
-- 		messagebox ("WARNING! Couldn't find "+exprObjDataFile) beep:true
-- 	)
-- 	else
-- 	(
-- 		readExprObjData exprObjDataFile --this will create any missing expression joints/helpers
-- 	)
	
	mappingXmlFile = facialXmlFile
	xmlDoc = XmlDocument()	
	xmlDoc.init()
	xmlDoc.load mappingXmlFile
	xmlRoot = xmlDoc.document.DocumentElement	
-- 	
	if facialXmlFile != undefined then
	(
		-- Parse the XML
		dataElems = xmlRoot.childnodes
		print "Beginning XML Parse..."
		
		if ((progBar != undefined) and (progBar.isDisplayed)) do
			(destroyDialog progBar)	

		createDialog progBar width:400 Height:30
		
		
		--bit hacky way of ensuring that attribute holders and their attributes do not get regenerated.
		for i = 0 to (dataElems.Count - 1 ) do
		(
			a = ((dataElems.count as float) / 100) 
			progBar.prog.value = (1.*i/a)

			objName = undefined
			rolloutName = undefined
			attrName = #()
			attrMin = #()
			attrMax = #()
			
			expObj = undefined
			expCont = undefined
			expString = undefined
			scalarObjects = #()
			scalarNames = #()
			scalarConts = #()
			facialRollout = ""
			
			dataElement = dataElems.itemof(i)
			debugPrint ("i = "+(i as string))
				
			--need to do a pre-process here for all cAtt objects and delete existing attribute holders
			
			if dataElement.name == "cAtt" do
			(
				elementAttrs = dataElement.attributes
				debugPrint ("Found "+(elementAttrs.count as string)+" attributes")
				
				for ea = 0 to (elementAttrs.count - 1 ) do
				(
					debugPrint (ea as string)
					currentElem = elementAttrs.itemOf(ea)
					
					debugPrint ("currentElem = "+(currentElem.name as string))
						
					--now we can test for the values						
					if (currentElem.Name as string) == "objName" do
					(
						debugPrint (currentElem.Name+" matched "+"objName")					
						objName = (currentElem.value as string)
					)
					if (currentElem.Name as string) == "rolloutName" do
					(
						debugPrint (currentElem.Name+" matched "+"expCont")
						rolloutName= (currentElem.value as string)
					)						
				)
				
				--now delete any old attribute modifiers and create a new one
				
-- 				currObj = getNodeByName objName
-- 				if currObj != undefined do
-- 				(
-- 					m = currObj.modifiers[#Attribute_Holder] 
-- 					if m != undefined do
-- 					(
-- 						deleteModifier currObj m
-- 					)
-- 					
-- 					addModifier currObj (EmptyModifier()) 
-- 				)
			)	
		)
		
		
		--now do the real stuff
		for i = 0 to (dataElems.Count - 1 ) do
		(
			a = ((dataElems.count as float) / 100) 
			progBar.prog.value = (1.*i/a)

			objName = undefined
			rolloutName = undefined
			attrName = #()
			attrMin = #()
			attrMax = #()
			attrDefault = #()
			
			expObj = undefined
			expCont = undefined
			scalarObjects = #()
			scalarNames = #()
			scalarConts = #()
			facialRollout = #()
			
-- 			expString = undefined
			
			spObj = undefined
			spCont = undefined
			spString = undefined
			springStrengthX = undefined
			springStrengthY = undefined
			springStrengthZ = undefined
			springDampenX = undefined
			springDampenY = undefined
			springDampenZ = undefined
			
			springLinkParams = undefined
			springXInfluence = undefined
			springYInfluence = undefined
			springZInfluence = undefined
			springXLimitMin = undefined
			springYLimitMin = undefined
			springZLimitMin = undefined
			springXLimitMax = undefined
			springYLimitMax = undefined
			springZLimitMax = undefined
			springPreserveXFormsOnFreeze = undefined
			springGravityX = undefined
			springGravityY = undefined
			springGravityZ = undefined
			springGravityAxisX = undefined
			springGravityAxisY = undefined
			springGravityAxisZ = undefined
			
			dataElement = dataElems.itemof(i)
			debugPrint ("i = "+(i as string))
				
			--need to do a pre-process here for all cAtt objects and delete existing attribute holders
		
			if dataElement.name == "cAtt" do
			(
				elementAttrs = dataElement.attributes
				debugPrint ("Found "+(elementAttrs.count as string)+" attributes")
				
				for ea = 0 to (elementAttrs.count - 1 ) do
				(
					debugPrint (ea as string)
					currentElem = elementAttrs.itemOf(ea)
					
					debugPrint ("currentElem = "+(currentElem.name as string))
						
					--now we can test for the values						
					if (currentElem.Name as string) == "objName" do
					(
						debugPrint (currentElem.Name+" matched "+"objName")					
						objName = (currentElem.value as string)
					)
					if (currentElem.Name as string) == "rolloutName" do
					(
						debugPrint (currentElem.Name+" matched "+"expCont")
						rolloutName= (currentElem.value as string)
					)						
				)
			)				
			
			debugPrint ("dataElementName = "+(dataElement.name))

			if dataElement.name == "cAtt" do
			(
				elementAttrs = dataElement.attributes
				debugPrint ("Found "+(elementAttrs.count as string)+" attributes")
				
				for ea = 0 to (elementAttrs.count - 1 ) do
				(
					debugPrint (ea as string)
					currentElem = elementAttrs.itemOf(ea)
					
					debugPrint ("currentElem = "+(currentElem.name as string))
						
					--now we can test for the values						
					if (currentElem.Name as string) == "objName" do
					(
						debugPrint (currentElem.Name+" matched "+"objName")					
						objName = (currentElem.value as string)
					)
					if (currentElem.Name as string) == "rolloutName" do
					(
						debugPrint (currentElem.Name+" matched "+"expCont")
						rolloutName = (currentElem.value as string)
					)						
				)
				
				--now we look at the children
				dataElemChildren = dataElement.childNodes
				debugPrint ("Found "+(dataElemChildren.count as string)+" attributes.")
				
				for c = 0 to (dataElemChildren.count - 1) do
				(
					--ok we're now looking at the driven for this node
					childElement = dataElemChildren.itemOf[c]
					childAttrs = childElement.attributes
					
					for cA = 0 to (childAttrs.count - 1) do
					(
						currentChildElem = childAttrs.itemOf(cA)
						debugPrint ("currentChildElem = "+(currentChildElem.name))
						
						debugPrint ("found "+currentChildElem.name )
							
						if currentChildElem.name == "attrName" do
						(
							--**** NEED TO STRIP OFF THE c_ ON THE START OF THE STRING
							valToAppend = (substring currentChildElem.value 1 50)							
							append attrName (valToAppend as string)
							debugprint "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
							debugprint "\r"
							debugPrint ("adding "+valToAppend+" to attrName array...")
							debugPrint ("attrName count = "+(attrName.count as string))
							debugprint "\r"
							debugprint "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
						)
						
						if currentChildElem.name == "attrMin" do
						(
							append attrMin currentChildElem.value
						)
						
						if currentChildElem.name == "attrMax" do
						(
							append attrMax currentChildElem.value
						)						
						
						if currentChildElem.name == "attrLabel" do
						(
							append attrLabel currentChildElem.value
						)	

						if currentChildElem.name == "attrDefualt" do
						(
							append attrDefault currentChildElem.value
						)	
					)
				)	
				
				debugprint ("count A = "+(attrName.count as string))
				--run the create rollout here
				debugprint ("objName = "+objName)
				debugprint ("rolloutName = "+rolloutName)
				debugprint ("attrName = "+(attrName as string))
				clearSelection()
					debugprint ("\R\N")
					debugprint ("--BUILD CUSTOM ATTRIBUTES--...")
					debugprint ("\r\n")
					
				createCattRollout objName rolloutName attrName attrMin attrMax attrLabel attrDefault								
			)
				
			
			
			
			if dataElement.name == "driven" do
			(
				--ok now we need to query the attributes of this node
				elementAttrs = dataElement.attributes
				debugPrint ("Found "+(elementAttrs.count as string)+" attributes")
				
				for ea = 0 to (elementAttrs.count - 1 ) do
				(
					debugPrint (ea as string)
					currentElem = elementAttrs.itemOf(ea)
					
					debugPrint ("currentElem = "+(currentElem.name as string))
						
					--now we can test for the values						
					if (currentElem.Name as string) == "expObj" do
					(
						debugPrint (currentElem.Name+" matched "+"expObj")					
						expObj = currentElem.value
					)
					if (currentElem.Name as string) == "expCont" do
					(
						debugPrint (currentElem.Name+" matched "+"expCont")
						expCont = currentElem.value
					)						
					if (currentElem.Name as string) == "expString" do
					(
						debugPrint (currentElem.Name+" matched "+"expString")
						expString = currentElem.value
					)
					if (currentElem.Name as string) == "spCont" do
					(
						debugPrint (currentElem.Name+" matched "+"spCont")
						spCont = currentElem.value
					)	
					if (currentElem.Name as string) == "spObj" do
					(
						debugPrint (currentElem.Name+" matched "+"spObj")
						spObj = currentElem.value
					)							
				)
-- debugPrintVal = true			
				
				--------------------------------------------------------------------------------------------------------
				--------------------------------------------------------------------------------------------------------
				--now we look at the children
				dataElemChildren = dataElement.childNodes
				debugPrint ("\r\n"+"Found "+(dataElemChildren.count as string)+" attributes.")
				
				for c = 0 to (dataElemChildren.count - 1) do
				(	
					--ok we're now looking at the driven for this node
					childElement = dataElemChildren.itemOf[c]
					childAttrs = childElement.attributes
					
					if childAttrs == undefined then
					(
-- 						print ("WARNING! ELEMENTS NOT FOUND")
					)
					else
					(
						debugPrint ("c = "+(c as string))
						for cA = 0 to (childAttrs.count - 1) do
						(
							foundRollout = false
							
							debugPrint ("cA = "+(cA as string))
							currentChildElem = childAttrs.itemOf(cA)
							debugPrint "-------------------------------------------------------------------------------------"
							debugPrint ("****  currentChildElem = "+(currentChildElem.name))
							
							if currentChildElem.name == "scalarObjects" do
							(
								append scalarObjects currentChildElem.value
								debugPrint ("adding "+currentChildElem.value+" to scalarObjects array...")
								debugPrint ("scalarObjects count = "+(scalarObjects.count as string))
							)

							if currentChildElem.name == "scalarNames" do
							(
								append scalarNames currentChildElem.value
								debugPrint ("adding "+currentChildElem.value+" to scalarNames array...")
								debugPrint ("scalarNames count = "+(scalarNames.count as string))
							)

							if currentChildElem.name == "scalarConts" do
							(
								append scalarConts currentChildElem.value
								debugPrint ("adding "+currentChildElem.value+" to scalarConts array...")
								debugPrint ("scalarConts count = "+(scalarConts.count as string))
							)				

							if currentChildElem.name == "rolloutName" do
							(
								append facialRollout ("."+currentChildElem.value)
								debugPrint ("facialRollout = "+(currentChildElem.value as string))
							)
													
							if currentChildElem.name == "springStrengthX" do
							(
								springStrengthX = (currentChildElem.value)
								debugPrint ("springStrengthX = "+(currentChildElem.value as string))
							)						
							
							if currentChildElem.name == "springStrengthY" do
							(
								springStrengthY = (currentChildElem.value)
								debugPrint ("springStrengthY = "+(currentChildElem.value as string))
							)						

							if currentChildElem.name == "springStrengthZ" do
							(
								springStrengthZ = (currentChildElem.value)
								debugPrint ("springStrengthZ = "+(currentChildElem.value as string))
							)									
							
							if currentChildElem.name == "springDampenX" do
							(
								springDampenX = (currentChildElem.value)
								debugPrint ("springDampenX = "+(currentChildElem.value as string))
							)	

							if currentChildElem.name == "springDampenY" do
							(
								springDampenY = (currentChildElem.value)
								debugPrint ("springDampenY = "+(currentChildElem.value as string))
							)	

							if currentChildElem.name == "springDampenZ" do
							(
								springDampenZ = (currentChildElem.value)
								debugPrint ("springDampenZ = "+(currentChildElem.value as string))
							)								
							
							if currentChildElem.name == "springLinkParams" do
							(
								springLinkParams = (currentChildElem.value)
								debugPrint ("springLinkParams = "+(currentChildElem.value as string))
							)		

							if currentChildElem.name == "springXInfluence" do
							(
								springXInfluence = (currentChildElem.value)
								debugPrint ("springXInfluence = "+(currentChildElem.value as string))
							)	

							if currentChildElem.name == "springYInfluence" do
							(
								springYInfluence = (currentChildElem.value)
								debugPrint ("springYInfluence = "+(currentChildElem.value as string))
							)							

							if currentChildElem.name == "springZInfluence" do
							(
								springZInfluence = (currentChildElem.value)
								debugPrint ("springZInfluence = "+(currentChildElem.value as string))
							)		

							if currentChildElem.name == "springXLimitMin" do
							(
								springXLimitMin = (currentChildElem.value)
								debugPrint ("springXLimitMin = "+(currentChildElem.value as string))
							)	
							if currentChildElem.name == "springYLimitMin" do
							(
								springYLimitMin = (currentChildElem.value)
								debugPrint ("springYLimitMin = "+(currentChildElem.value as string))
							)
							if currentChildElem.name == "springZLimitMin" do
							(
								springZLimitMin = (currentChildElem.value)
								debugPrint ("springZLimitMin = "+(currentChildElem.value as string))
							)
							if currentChildElem.name == "springXLimitMax" do
							(
								springXLimitMax = (currentChildElem.value)
								debugPrint ("springXLimitMax = "+(currentChildElem.value as string))
							)						
							if currentChildElem.name == "springYLimitMax" do
							(
								springYLimitMax = (currentChildElem.value)
								debugPrint ("springYLimitMax = "+(currentChildElem.value as string))
							)
							if currentChildElem.name == "springZLimitMax" do
							(
								springZLimitMax = (currentChildElem.value)
								debugPrint ("springZLimitMax = "+(currentChildElem.value as string))
							)						
							if currentChildElem.name == "springPreserveXFormsOnFreeze" do
							(
								springPreserveXFormsOnFreeze = (currentChildElem.value)
								debugPrint ("springPreserveXFormsOnFreeze = "+(currentChildElem.value as string))
							)
							if currentChildElem.name == "springGravityX" do
							(
								springGravityX = (currentChildElem.value)
								debugPrint ("springGravityX = "+(currentChildElem.value as string))
							)						
							
							if currentChildElem.name == "springGravityY" do
							(
								springGravityY = (currentChildElem.value)
								debugPrint ("springGravityY = "+(currentChildElem.value as string))
							)						

							if currentChildElem.name == "springGravityZ" do
							(
								springGravityZ = (currentChildElem.value)
								debugPrint ("springGravityZ = "+(currentChildElem.value as string))
							)	

							if currentChildElem.name == "springGravityAxisX" do
							(
								springGravityAxisX = (currentChildElem.value)
								debugPrint ("springGravityAxisX = "+(currentChildElem.value as string))
							)	

							if currentChildElem.name == "springGravityAxisY" do
							(
								springGravityAxisY = (currentChildElem.value)
								debugPrint ("springGravityAxisY = "+(currentChildElem.value as string))
							)	

							if currentChildElem.name == "springGravityAxisZ" do
							(
								springGravityAxisZ = (currentChildElem.value)
								debugPrint ("springGravityAxisZ = "+(currentChildElem.value as string))
							)								
						)
					)
				)


				if springStrengthX != undefined then --ok this one was a spring
				(
					debugPrint "-----------------------------------------------------------------------"
						             
						debugPrint ("spCont = "+(spCont AS STRING))
						debugPrint ("spObj = "+(spObj as string))
						debugPrint ("springStrengthX = "+(springStrengthX as string))
						debugPrint ("springStrengthY = "+(springStrengthY as string))
						debugPrint ("springStrengthZ = "+(springStrengthZ as string))							
						debugPrint ("springDampenX = "+(springDampenX as string))
						debugPrint ("springDampenY = "+(springDampenY as string))
						debugPrint ("springDampenZ = "+(springDampenZ as string))
						debugPrint ("springLinkParams = "+(springLinkParams as string))
						debugPrint ("springXInfluence = "+(springXInfluence as string))
						debugPrint ("springYInfluence = "+(springYInfluence as string))
						debugPrint ("springZInfluence = "+(springZInfluence as string))
						debugPrint ("springXLimitMin = "+(springXLimitMin as string))
						debugPrint ("springYLimitMin = "+(springYLimitMin as string))
						debugPrint ("springZLimitMin = "+(springZLimitMin as string))
						debugPrint ("springXLimitMax = "+(springXLimitMax as string))
						debugPrint ("springYLimitMax = "+(springYLimitMax as string))
						debugPrint ("springZLimitMax = "+(springZLimitMax as string))							
						debugPrint ("springPreserveXFormsOnFreeze = "+(springPreserveXFormsOnFreeze as string))
						debugPrint ("springGravityX = "+(springGravityX as string))
						debugPrint ("springGravityY = "+(springGravityY as string))
						debugPrint ("springGravityZ = "+(springGravityZ as string))		
						debugPrint ("springGravityAxisX = "+(springGravityAxisX as string))							
						debugPrint ("springGravityAxisY = "+(springGravityAxisY as string))							
						debugPrint ("springGravityAxisZ = "+(springGravityAxisZ as string))														
					debugPrint "-----------------------------------------------------------------------"						
					
					configSpring spCont spObj springStrengthX springStrengthY springStrengthZ springDampenX springDampenY springDampenZ springLinkParams springXInfluence springYInfluence springZInfluence springXLimitMin springYLimitMin springZLimitMin springXLimitMax springYLimitMax springZLimitMax springPreserveXFormsOnFreeze springGravityX springGravityY springGravityZ springGravityAxisX springGravityAxisY springGravityAxisZ
				)
				else
				(
					debugPrint "-----------------------------------------------------------------------"
						debugPrint ("expObj = "+(expObj AS STRING))
						debugPrint ("expCont = "+(expCont as string))
						debugPrint ("expStr = "+(expString as string))
						debugPrint ("scalarObjects = "+(scalarObjects as string))
						debugPrint ("scalarNames = "+(scalarNames as string))
						debugPrint ("scalarConts = "+(scalarConts as string))
						debugPrint ("facialRollout = "+(facialRollout as string))
					debugPrint "-----------------------------------------------------------------------"						

					prepStringForExpression expObj expCont expString scalarObjects scalarNames scalarConts facialRollout
				)
			)
		)
		
-- 		messagebox ("REMINDER! Reactivate prepStringforExpressions")

		if ((progBar != undefined) and (progBar.isDisplayed)) do
		(destroyDialog progBar)	

		--now clean the skeleton of all none essential nodes we created
-- 		cleanHierarchy()
	)
	else
	(
		messagebox "Please select a valid xml file." Beep:true
	)
)

clearListener()

debugPrintVal = false

fn cleanAndRun facialXmlFile = 
(
	if facialXmlFile != undefined then
	(
		setCommandPanelTaskMode #Create
		parseXML facialXmlFile
	)
	else
	(
		messagebox ("WARNING! facialXmlFile=="+(facialXmlFile as string))
	)
)


cleanAndRun facialXmlFile