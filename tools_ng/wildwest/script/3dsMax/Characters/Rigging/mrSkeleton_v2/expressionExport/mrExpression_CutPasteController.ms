filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()
theProjectConfig = RsConfigGetProjBinConfigDir()

-- filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_North\\character\\Includes\\FN_Rigging.ms")	
filein (theWildWest + "script/3dsMax/_config_files/Wildwest_header.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_Rigging.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/expressionExport/mrExpression_Export.ms")

global final_springData = #()--used to store all spring data

if RSTA_CopyControllerRoll != undefined then destroyDialog RSTA_CopyControllerRoll
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

fn RSTA_getUiPosFile = 
(
	--THIS HAS TO BE DECLARED FROM  WITHIN THIS SCRIPT 
	
	uiPosFile = ((getThisScriptFilename()))
-- 	format (uiPosFile+"\n")

	filePath = filterString uiPosFile "."
		
	uiPosFile = (filePath[1]+"_UIPOSFILE.TXT")
		
	format ("final "+uiPosFile+"\n")
		
	return uiPosFile
)

fn RSTA_pasteLookAt obj paramArray destCont = 
(
	--first off ad the lookAt controller
-- 	messagebox ("Adding lookat controller to "+obj.name)
	format ("Building lookat controller on "+obj.name+"\n")
-- 	local laCont = obj.rotation.controller.available.controller = LookAt_Constraint ()
	
	local laCont = destCont.controller = Euler_XYZ() --have to set this first otherwise we go a bit mental!
	laCont = destCont.controller = LookAt_Constraint()
-- 	format ("\n"+obj.name+"\n")
	
-- 	format ("paramArray: "+(paramArray as string)+"\n")
	--now we'll parse the properies in paramArray
	
-- 	local propNames = getPropNames paramArray
	
	for obj = 1 to paramArray[1][3].count do 
	(
		targetObj = getNodeByName paramArray[1][3][obj]
		targetWeight = (paramArray[1][4][obj] as float)
				
		--format ("targetObj: "+(targetObj.name)+"\n")
		--format ("targetWeight: "+(targetWeight as string)+"\n")
		laCont.appendTarget targetObj targetWeight		
	)

	for prp = 1 to paramArray[1][1].count do 
	(		
		prop = paramArray[1][1][prp]
		--format ("prop: "+(prop as string)+"\n")

		propVal = paramArray[1][2][prp]
		--format ("propVal: "+(propVal as string)+"\n")
		
		if (prop as string) == "targetArray" do 
		(			
			--format ("ta: propval: "+(propval as string)+"\n")

			for tgtW = 1 to propVal[1].count do 
			(
				targetObj = getNodeByName propVal[1][tgtw]
				targetWeight = (propVal[2][tgtw] as float)
				
				--format ("targetObj: "+(targetObj.name)+"\n")
				--format ("targetWeight: "+(targetWeight as string)+"\n")
				laCont.appendTarget targetObj targetWeight
			)
		)
		
		hasThis = hasProperty laCont prop
		
		if hasThis == true then
		(
			--format ("Found "+prop+"..\n")
			--now i need to find what data type the actual object property is
			--then i need to convert the actualProp value to that type
			
			dataType = (classof (getProperty laCont prop))

			--format ((prop as string)+" dataType"+": "+(dataType as string)+"\n")
			
			if dataType != UndefinedClass then
			(
				--format ("Set property "+(prop as string)+" on "+(laCont as string)+"\n")
				--format ((prop as string)+" dataType"+": "+(dataType as string)+"\n")
				
				if dataType == ArrayParameter then
				(
					--NEED TO FIGURE OUT IF / HOW I ST ARRAYAPARAMETER PROPERTIES
					
					pv = (propval as float)
					propVal = #()
					append propVal pv
				)
				else
				(
					if (prop as string) == "pickUpNode" do 
					(

					)
					
					setProperty laCont prop (propVal as dataType)
				)
			)
			else
			(
				if (prop as string) == "pickUpNode" then 
				(				
					if propVal != undefined do 
					(
						propVal = getNodeByName propVal
						setProperty laCont prop (propVal)
					)
				)					
				else
				(
					--format ((prop as string)+" dataType"+": "+(dataType as string)+"\n")
				)
			)
		)
		else
		(
	
			format ("** realPropertyName "+(prop as string)+" NOT found on "+"LookAt_Controller"+"."+"\n")
		)
	)
)

fn RSTA_pasteSpring obj contType propertyData controllerToPasteTo = 
(
	
	springCont = undefined
	
	contType = propertyData[2][1]
	format ("Set contType to: "+contType+"\n")
	
	format ("controllerToPasteTo: "+(controllerToPasteTo as string)+"\n")
	
	if contType == "pos" do
	(
		--format ("Adding position spring to "+obj.name+"\n")
-- 		springCont = obj.position.controller.available.controller = RsSpring()
		springCont = controllerToPasteTo.controller = RsSpring()
		
		format ("Added position spring to "+obj.name+"\n")
	)
	if contType == "rotation" do 
	(
		--format ("Adding rotation spring to "+obj.name+"\n")
-- 		springCont = obj.rotation.controller.available.controller = RsSpringRotationController()
		springCont = controllerToPasteTo.controller = RsSpringRotationController()
		format ("Added rotation spring to "+obj.name+"\n")
	)
	
-- 	local propNames = getPropNames propertyData
-- 	local propNames = propertyData[3]
	
	for prop = 1 to propertyData[3].count  do 
	(
		hasThis = hasProperty springCont propertyData[3][prop]
		
		if hasThis == true then
		(
			--format ("property:"+(propertyData[3][prop] as string)+"\n")
			propVal =  propertyData[4][prop]
			--format ("propVal:"+(propVal as string)+"\n")			
			dataType = (classof (getProperty springCont propertyData[3][prop]))
				
			setProperty springCont propertyData[3][prop] (propVal as dataType)
		)
	)
)

fn RSTA_pasteExpression obj contType driverData caDataArray controllerToPasteToData = 
(
	format ("\n\n\n\n"+"Building Expression on "+obj.name+" "+contType+"\n")

		indexTypes = #(
		"DrivenObject",
		"Driven Axis",
		"Driving ObjectName", -- as an array
		"DriverScalars", -- as an array (this must match with the same index for driving object ie index 4 of this must be a scalar pointing to something on index 4 of dataArray[3]
		"the scalar Names",
		"rollout Name",
		"Expression String",
		"name of controller in ui",
		"Scalar Target controllers"
			)
			
-- 	for i = 1 to driverData[1].count do 
-- 	(
-- 		format ((i as string)+": "+(driverData[1][i] as string)+ " -- "+(indexTypes[i])+"\n")
-- 	)


	
	expCont = undefined
			
	expCont = controllerToPasteToData[4]
	--now we'll loop through and create the scalar variables

-- 	if (toLower contType) == ("x_position") then
	if (toLower contType) == ("x position") then
	(
		if classof expCont.X_Position.controller != Float_Expression then
		(
			expCont = expCont.X_Position.controller = Float_Expression()
-- 									format (contType+" expCont set to: "+(expCont as string)+"\n")
		)
		else
		(
			expCont = expCont.X_Position.controller
-- 									format (contType+" expCont set to existing: "+(expCont as string)+"\n")
		)
	)
	else
	(
-- 		if (toLower contType) == ("y_position") then
		if (toLower contType) == ("y position") then
		(
			if classof expCont.Y_Position.controller != Float_Expression then 
			(
				expCont = expCont.Y_Position.controller = Float_Expression()
-- 										format (contType+" expCont set to: "+(expCont as string)+"\n")
			)
			else
			(
				expCont = expCont.Y_Position.controller 
-- 										format (contType+" expCont set to existing: "+(expCont as string)+"\n")
			)
		)
		else
		(
-- 			if (toLower contType) == ("z_position") then
			if (toLower contType) == ("z position") then
			(
				if classof expCont.Z_Position.controller != Float_Expression then
				(
					expCont = expCont.Z_Position.controller = Float_Expression()
-- 											format (contType+" expCont set to: "+(expCont as string)+"\n")
				)
				else
				(
					expCont = expCont.Z_Position.controller 
-- 											format (contType+" expCont set to existing: "+(expCont as string)+"\n")
				)
			)
			else
			(
-- 				if toLower contType == "x_rotation" then
				if toLower contType == "x rotation" then
				(
					if classof expCont.X_Rotation.controller != Float_Expression then 
					(
						expCont = expCont.X_Rotation.controller = Float_Expression()
										format (contType+" expCont set to: "+(expCont as string)+"\n")
					)
					else
					(
						expCont = expCont.X_Rotation.controller 
										format (contType+" expCont set to existing: "+(expCont as string)+"\n")
					)
				)
				else
				(
-- 					if toLower contType == "y_rotation" then
					if toLower contType == "y rotation" then
					(
						if classof expCont.Y_Rotation.controller != Float_Expression then
						(
							expCont = expCont.Y_Rotation.controller = Float_Expression()
											format (contType+" expCont set to: "+(expCont as string)+"\n")
						)
						else
						(
							expCont = expCont.Y_Rotation.controller
											format (contType+" expCont set to existing: "+(expCont as string)+"\n")
						)
					)
					else
					(
-- 						if toLower contType == "z_rotation" then
						if toLower contType == "z rotation" then
						(
							if classof expCont.Z_Rotation.controller != Float_Expression then
							(
								expCont = expCont.Z_Rotation.controller = Float_Expression()
												format (contType+" expCont set to: "+(expCont as string)+"\n")
							)
							else
							(
								expCont = expCont.Z_Rotation.controller
												format (contType+" expCont set to existing: "+(expCont as string)+"\n")
							)
						)
						else
						(
-- 							if toLower contType == "x_scale" then
							if toLower contType == "x scale" then
							(
								if classof expCont.X_Scale.controller != Float_Expression then
								(
									expCont = expCont.X_Scale.controller = Float_Expression()
-- 											format (contType+" expCont set to: "+(expCont as string)+"\n")
								)
								else
								(
									expCont = expCont.X_Scale.controller
-- 											format (contType+" expCont set to existing: "+(expCont as string)+"\n")
								)
							)
							else
							(
-- 								if toLower contType == "y_scale" then
								if toLower contType == "y scale" then
								(
									if classof expCont.Y_Scale.controller != Float_Expression then
									(
										expCont = expCont.Y_Scale.controller = Float_Expression()
-- 												format (contType+" expCont set to: "+(expCont as string)+"\n")
									)
									else
									(
										expCont = expCont.Y_Scale.controller
-- 												format (contType+" expCont set to existing: "+(expCont as string)+"\n")
									)
								)
								else
								(
-- 									if toLower contType == "z_scale" then
									if toLower contType == "z scale" then
									(
										if classof expCont.Z_Scale.controller != Float_Expression then
										(
											expCont = expCont.Z_Scale.controller = Float_Expression()
-- 													format (contType+" expCont set to: "+(expCont as string)+"\n")
										)
										else
										(
											expCont = expCont.Z_Scale.controller 
-- 													format (contType+" expCont set to existing: "+(expCont as string)+"\n")
										)
									)
								)													
							)
						)
					)	
				)
			)
		)
	)
	
-- 						for sclrCount = 1 to driverInfoArray[2].count do
	for sclrCount = 1 to driverData[1][5].count do	
	(	
-- 			format ("drivingObject: "+(drivingObject as string)+"\n")
		driverScalarName = driverData[1][5][sclrCount]
-- 			format ("driverScalarName: "+(driverScalarName as string)+"\n")
		driverController = driverData[1][9][sclrCount]
-- 			format ("driverController: "+(driverController as string)+"\n\n")
		
		driverController  = execute driverController 
		
		
		expCont.AddScalarTarget driverScalarName driverController							
	)

				exprString = driverData[1][7][1]
	-- 			format ("exprString: "+(exprString as string)+"\n")
				expCont.SetExpression exprString
	 			format ("Expression added to "+(exprForMaxObject expCont)+"...\n\n\n")		

)

fn applyQueriedPropertyToStruct propertyName attrVal structNode =
(
	structProperty = getProperty structNode (propertyName as string)
	dataNode = #()
	attrVal = xmlNode.getAttribute "value"
	append dataNode attrVal
	
	if structProperty == undefined then
	(
		setProperty structNode propertyName dataNode
-- 		format ("New data. Set "+(propertyName as string)+" to "+(dataNode as string)+"\n")
-- 		messagebox ("A set "+(propertyName as string)+" to "+(dataNode as string)+"\n")
	)
	else
	(
		newData = join structProperty dataNode
		setProperty structNode propertyName newData
-- 		format ("Existing Data. Set "+(propertyName as string)+" to "+(newData as string)+"\n")
-- 		messagebox ("B set "+(propertyName as string)+" to "+(dataNode as string)+"\n")
	)
)

fn RSTA_CopyExpression controller contIndex contType = 
(
	/**
	FUNCTION TO PARSE DATA FROM AN EXPRESSION
	CONTROLLER.
	
	THIS IS A MODIFIED VERSION OF READ EXPRESSIONS FROM MR EXPRESSION
	**/
-- 	try 
-- 	(
	
-- 	append controllersToZero controller
	
		fullCont = copy (exprformaxobject controller explicitNames:true)
		----format ("Querying Expression on "+((exprformaxobject controller explicitNames:true) as string)+"\n")
	
		local exprScalarNames=#()
		local scalarTargets=#()
		local expressionStrings=#()

		local theExprStr = controller.getExpression()

		local ScalarData = #(
			#(), -- Scalar Name
			#(), -- scalar Target i.e. $point01.Position.controller.X_Position.controller
			#() -- 
			)
		
		local dataArray = #(
		#(), --1 DrivenObject name
		#(), --2 Driven Axis
		#(), --3 Driving ObjectName - as an array
		#(), --4 DriverScalars - as an array (this must match with the same index for driving object ie index 4 of this must be a scalar pointing to something on index 4 of dataArray[3]
		#(), --5 the scalar Names	
		#(), --6 rollout Name
		#(), --7 Expression String
		#(), --8 name of controller in ui
		#() -- 9 driving controllers as array
		
		)
		
		if theExprStr  == "0" then --check to see if the expression actually has shit in it.
		(
			format ("Expression on "+((exprForMaxObject controller explicitNames:true) as string)+" is a "+"\""+"0"+"\""+"\n")
		)
		else
		(
			
	
			local cnThisCnt = (filterString fullCont ".")
			
			cnThisCnt = (cnThisCnt[1]+"."+cnThisCnt[2]+"."+cnThisCnt[3])
			
-- 			--format ("---------------------------------------------------------\n")
			----format ("cnThisCnt : "+cnThisCnt+"\n")					
			cnThisCnt = execute cnThisCnt
			----format ("cnThisCnt: "+(cnThisCnt as string)+"\n")		

			local cnControllerName = undefined
			if contIndex != undefined then
			(
				----format ("contIndex: "+(contIndex as string)+"\n")
				cnControllerName = cnThisCnt.getName contIndex	
			)
			else
			(
				if contType == 1 then
				(
					cnControllerName = "Pos_NoneList"
				)
				else
				(
					if contType == 2 then
					(
						cnControllerName = "Rot_NoneList"
					)
					else
					(
						if contType == 3 do 
						(
							cnControllerName = "Scale_NoneList"
						)
					)
				)
			)
			
			--we have to add this number on the end for safeties sake in case we have multiple 
			--controllers with the same name this hsould make it easier when regenerating.
			
			cnControllerName = (cnControllerName+"_"+(contIndex as string)) 
						
			----format ("controllerName: "+(cNcontrollerName as string)+"\n")				

			
			local theScalarCount = controller.numScalars()
			
-- 			format ("Found "+(theScalarCount  as string)+" scalar controllers"+"\n")
			
			if theScalarCount != 4 then --need to remember there are always 4 for ticks, frames, secs and normalised-time
			(
				for i = 5 to theScalarCount do
				(
					--get scalar names

					local thisScalarName = controller.GetScalarName i
					----format ("thisScalarName: "+thisScalarName+"\n")
					appendIfUnique exprScalarNames thisScalarName
										
					append scalarData[1] thisScalarName
					--get scalar targets
					local thisScalarTgt = controller.GetScalarTarget thisScalarName asController:true

					--if we get caught here on custom attributes it is usally because they havent had an actual controller added on them.
					
					if thisScalarTgt == undefined  do
					(
						--format ("WARNING! "+thisScalarTgtStr+" does not appear to have a valid controller."+"\n") 
						messagebox ("WARNING! "+thisScalarTgtStr+" does not appear to have a valid controller.") beep:true
					)
						
					----format ("Initial Scalar value = "+(thisScalarTgt as string)+"\n")	

					local thisScalarTgtCont = exprformaxobject thisScalarTgt explicitNames:true

-- 					format ("Real Scalar value = "+(thisScalarTgtCont as string)+"\n")	
					
					append dataArray[9] thisScalarTgtCont
					appendIfUnique scalarTargets thisScalarTgtCont
					
					append ScalarData[2] thisScalarTgtCont

					RSTA_queryExpressionInput thisScalarTgtCont			
					
					----format ("appending "+(thisScalarTgtCont as string)+" to controller array..."+"\n")	
				)
			)	
	 		else
			(
-- 				format ("only 4 scalars\n")
			)

							
			local addedDriven = true
			--now we need to find the parameters for the expression object
		
			local actualController = exprForMaxObject controller explicitNames:true
		
			local filteredController = (filterString (actualController as string) ".")

			----format ("actualController: "+(actualController as string)+"\n")
			
			--we now need to find what translation type this current controller is

			local controllerToFindArray = #(
				"_Position",
				"_position",
				"_Translation",
				"_translation",
				"_Rotation",
				"_rotation",
				"_Scale",
				"_scale"
				)
			
			local expCont = undefined 			
				
			for i = 1 to filteredController.count do
			(
				for c = 1 to controllerToFindArray.count do
				(
					local ctf = controllerToFindArray[c]
					local ctfLength = ctf.count
					
					if (substring filteredController[i] 2 (filteredController[i].count - 1)) == controllerToFindArray[c] then
					(
						RSTA_debug--format ("WOO -   "+((substring filteredController[i] 2 (filteredController[i].count - 1))+" == "+controllerToFindArray[c] )+"\n")
						expCont = filteredController[i]
						RSTA_debug--format ("Set expCont to "+(expCont)+"\n")
						
						append dataArray[2] expCont
					)
				)
			)

			local expObj = filteredController[1]
			
			if (substring expObj 1 1) == "$" do
			(
				expObj = (substring expObj 2 -1)
				----format ("set expObj to "+expObj+"\n")
				
				append dataArray[1] expObj
			)
			
				----------------------------
			
				
			
-- 			for sct = 1 to ScalarData[2].count do
			for sct = 1 to ScalarData[2].count do
			(
-- 				--format ("scalarData[2].count: "+(scalarData[2].count as string)+"\n")
				local actualController = ScalarData[2][sct]
				
				local filteredController = (filterString (actualController as string) ".")				
				
				local drvObj = filteredController[1]
				
-- 				--format ("drvObj: "+drvObj+"\n")
				
				if (substring drvObj 1 1) == "$" do
				(
					drvObj = (substring drvObj 2 -1)
					----format ("set drvObj to "+drvObj+"\n")
					
					append dataArray[3] drvObj
				)					
				
				if filteredController[2] == "modifiers[#Attribute_Holder]" then
				(
					--ok we need to put in data pointing to the custom attribute instead
					filterCount = filteredController.count
					
					drvCont = filteredController[filterCount - 1]
					
					append dataArray[4] drvCont
					append dataArray[5] scalarData[1][sct] --this will pass scalar name
					append dataArray[6] filteredController[(filteredController.count - 2)]
					append dataArray[8] cnControllerName
					
					attrObj = getNodeByName drvObj
					appendIfUnique caDriverObjects attrObj
					
				)
				
				for i = 1 to filteredController.count do
				(
					if filteredController[2] != "modifiers[#Attribute_Holder]" do
					(
						--this is for if it isnt a custom attr
						for c = 1 to controllerToFindArray.count do
						(
							local ctf = controllerToFindArray[c]
							local ctfLength = ctf.count
							
							if (substring filteredController[i] 2 (filteredController[i].count - 1)) == controllerToFindArray[c] then
							(
								RSTA_debug--format ("WOO -   "+((substring filteredController[i] 2 (filteredController[i].count - 1))+" == "+controllerToFindArray[c] )+"\n")
								drvCont = filteredController[i]
								
								append dataArray[4] drvCont
								append dataArray[5] scalarData[1][sct] --this will pass scalar name
								append dataArray[6] "undefined"
								append dataArray[8] cnControllerName
							)
						)
					)
				)
			)
			
			-- now we need to add the expression string to index 5
			----format ("ExprStr: "+theExprStr+"\n")			
			append dataArray[7] theExprStr
		
			--now we're gonna try and just add this dataArray into a global array which we can later poll and write all at once

			append final_expressionData dataArray
		)
	return final_expressionData
)

fn RSTA_addCleanController obj controllerToCopy cType subAnimIndex = 
(
	/**
	ADDS A CLEAN CONTROLLER TO MOVE EXPRESSIONS TO
	cType is passed in as a string and is the controller style to convert to
	**/
	format ("Attempting to add a clean controller to "+obj.name+" for "+cType+"..."+"\n")


	returnCont = undefined
	
	if cType == "Position_XYZ" then
	(
		local lookForContName = "Zero Pos XYZ Cleaned"
		local foundCleaned = false
		
		for cnt = 1 to obj.position.controller.count do
		(
			local thisName = (obj.position.controller.getName cnt)
			if thisName == lookForContName do 
			(
				foundCleaned = true
				returnCont = obj.position.controller[cnt]
-- 				format ("Found existing position controller "+lookForContName+"\n")
			)
		)
		
		if foundCleaned == false do 
		(
			obj.position.controller.available.controller = Position_XYZ()
			
			--now we set the name
			local cCount = obj.position.controller.count
			obj.position.controller.setName (cCount) lookForContName
			
			returnCont = obj.position.controller[(cCount)]
			
-- 			format ("Added new position controller "+lookForContName+"\n")
		)
-- 		format ("returnCont: "+(returnCont as string)+"\n")
	)
	
	if cType == "POS_bezier_float" then
	(
		local lookForContName = "Zero Pos XYZ Cleaned"
		local foundCleaned = false
		local masterCont = undefined
		
		for cnt = 1 to obj.position.controller.count do
		(
			local thisName = (obj.position.controller.getName cnt)
			if thisName == lookForContName do 
			(
				foundCleaned = true
				masterCont = obj.position.controller[cnt]
-- 				format ("Found existing position controller "+lookForContName+"\n")
			)
		)
		
		if foundCleaned == false do 
		(
			obj.position.controller.available.controller = Position_XYZ()
			
			--now we set the name
			local cCount = obj.position.controller.count
			obj.position.controller.setName (cCount) lookForContName
			
			masterCont = obj.position.controller[(cCount)]
-- 			format ("Added new position controller "+lookForContName+"\n")
		)
		
		returnCont = masterCont.controller[subAnimIndex].controller
-- 		format ("returnCont: "+(returnCont as string)+"\n")
	)
	
	if cType == "Euler_XYZ" then
	(
		local lookForContName = "Zero Euler XYZ Cleaned"
		local foundCleaned = false
		
		for cnt = 1 to obj.rotation.controller.count do
		(
			local thisName = (obj.rotation.controller.getName cnt)
			if thisName == lookForContName do 
			(
				foundCleaned = true
				returnCont = obj.rotation.controller[cnt]
-- 				format ("Found existing rotation controller "+lookForContName+"\n")
			)
		)
		
		if foundCleaned == false do 
		(
			obj.rotation.controller.available.controller = Euler_XYZ()
			
			--now we set the name
			local cCount = obj.rotation.controller.count
			obj.position.rotation.setName (cCount) lookForContName
			
			returnCont = obj.rotation.controller[(cCount)]
-- 			format ("Added new rotation controller "+lookForContName+"\n")
		)		
-- 		format ("returnCont: "+(returnCont as string)+"\n")		
	)
	
	if cType == "ROT_bezier_float" then
	(
		local lookForContName = "Zero Euler XYZ Cleaned"
		local foundCleaned = false
		local masterCont = undefined
		
		for cnt = 1 to obj.rotation.controller.count do
		(
			local thisName = (obj.rotation.controller.getName cnt)
			if thisName == lookForContName do 
			(
				foundCleaned = true
				masterCont = obj.rotation.controller[cnt]
-- 				format ("Found existing rotation controller "+lookForContName+"\n")
			)
		)
		
		if foundCleaned == false do 
		(
			obj.rotation.controller.available.controller = Euler_XYZ()
			
			--now we set the name
			local cCount = obj.rotation.controller.count
			obj.rotation.controller.setName (cCount) lookForContName
			
			masterCont = obj.rotation.controller[(cCount)]
-- 			format ("Added new rotation controller "+lookForContName+"\n")
		)
		
		returnCont = masterCont.controller[subAnimIndex].controller
-- 		format ("returnCont: "+(returnCont as string)+"\n")
	)	
-- 	
	return returnCont
)

fn RSTA_convertTrackToPickedTrack obj contToParse subAnimIndex /** cType subAnimIndex isSourceCont **/=
(
	format ("RSTA_convertTrackToPickedTrack -ing on "+obj.name+"\n")
	fn findMasterCont stringArray contToHaltAt =
	(
		result = (stringArray[1])
				continueLoop = false		
		for i = 2 to stringArray.count while (continueLoop == false) do 
		(
			if stringArray[i] != contToHaltAt then
			(
				--format (i as string+"\n")
				result = (result + "."+stringArray[i])
				
				if i == stringArray.count do 
				(
					continueLoop = true --exit the loop
				)
			)
			else
			(
				continueLoop = true
			)
		)
		return result
	)
	
		returnData = #(
		--index1 = the name of the contrtoller
		--index2 = the direct controller
		--index3 = the actual controller track
		--index4 = classof controller
		--index 5 = the index inside the controller 
		--index 6 = object of controller
		--7 translation type
		)	
	
	contFilt = filterString (exprForMaxObject contToParse explicitNames:true) "."
	contFiltCOunt = contFilt.count
		
	cName = contFilt[contFiltCount - 1]	
	cNameMapping = #(
		#("X_Position", "X Position"),
		#("Y_Position", "Y Position"),
		#("Z_Position", "Z Position"),
		#("X_Rotation", "X Rotation"),
		#("Y_Rotation", "Y Rotation"),
		#("Z_Rotation", "Z Rotation"),		
		#("X_Scale", "X Scale"),
		#("Y_Scale", "Y Scale"),
		#("Z_Scale", "Z Scale")		
		)
	oldCname = cName	
	for cn = 1 to cNameMapping.count do 
	(
		if cNameMapping[cn][1] == cName do 
		(
			cName = cNameMapping[cn][2]
		)
	)
		append returnData cName --1
-- 	format ("cName: "+(cName as string)+"\n")

-- 	anim = classof contToParse
	anim = contToParse
-- 	format ("anim: "+(anim as string)+"\n")
		append returnData anim --2
		
	masterControl = findMasterCont contFilt oldCname
	clientCont = execute masterControl
	client = classof clientCont
-- 		format ("client: "+(client as string)+"\n")
-- 		append returnData client --3
		append returnData masterControl --3
	
--  	classOfController = execute ("classOf "+masterControl)
	classOfController = execute (masterControl)
		append returnData classOfController

	--index will either be the index of the master control or the index of the x y or z
	
	index = subAnimIndex
-- 		format ("index: "+(index as string)+"\n")
		append returnData index
	obj = obj
		append returnData obj
-- 	tType = "position"
	tType = contFilt[2]
		append returnData tType				
-- 				controllerToPasteTo = obj.position.contr

-- 		format ("1 .name: "+(returnData[1] as string)+"\n")
-- 		format ("2 .anim: "+(returnData[2] as string)+"\n")
-- 		format ("3 : "+(returnData[3] as string)+"\n")
-- 		format ("4 classofController : "+(returnData[4] as string)+"\n")	
-- 		format ("5 Index: "+(returnData[5] as string)+"\n")
-- 		format ("6 obj: "+(returnData[6] as string)+"\n")
-- 		format ("7 tType: "+(returnData[7] as string)+"\n")	

	return returnData
)


fn RSTA_pickAnimTrack = 
(
	--SHOULD MAYBE ADD A PICK MULTIPLE? If we did though how would we pick destinations? Should we just force those to be 'new'?
	
	local returnData = undefined
		
	/**
		HOW DO WE FIGURE OUT THE CORRECT INDEX?
		I.E. IF WE PICK A X_POSITION THEN THAT WILL RETURN INDEX 1
		AS ITS THE FIRST CONTROLLER INSIDE THE POSITION_XYZ
		BUT IF WE PICK A RsSpring THEN IT MAY RETURN n AS ITS 
		THE nTH CONTROLLER IN THE LIST CONTROLLER
		
		maybe get the parent controller and check if its a list?
		
		**DONT NEED TO FIND THE INDEX AS WE KNOW THIS ANYWAY BY THE 
		returnData[3] ITEM. 
	**/
-- 	local pickedTrack = theTrack = trackView.pickTrackDlg options:0 --don't think we need to pass options as this may prevent the user from picking things they may want
	local pickedTrack = trackView.pickTrackDlg options:0 --don't think we need to pass options as this may prevent the user from picking things they may want

	if pickedTrack != undefined do
	(
		returnData = #(
		--index1 = the name of the contrtoller
		--index2 = the direct controller
		--index3 = the actual controller track
		--index4 = classof controller
		--index 5 = the index inside the controller 
		--index 6 = object of controller
		--7 translation type
		)		
		
		append returnData pickedTrack.name --1
		append returnData pickedTrack.anim --2
		
		local client = pickedTrack.client 
			
		append returnData (exprForMaxObject client explicitNames:true ) --3
		
		append returnData client --4
	-- 	append returnData (execute (exprForMaxObject client explicitNames:true ))	 --4
		append returnData (pickedTrack.subNum) --5
			
		local filterCont = filterString (returnData[3] as string) "."
		
		--format ("LOOKING FOR "+filterCont[1]+"\n")
		
		obName = (substring filterCont[1] 2 -1)
-- 		format ("trying to find: "+(obName)+"\n")
		if obName[1] == "'" do 
		(
			obName = substring obName 2 -1
			obNameLength = obName.count
			obName = substring obName 1 (obNameLength - 1)
-- 			format ("new ObName: "+obName+"\n")
		)
		
		obj = getNodeByName obName --have to substring to get rid of the $ sign
		append returnData obj --6
		tType = filterCont[2]	
		append returnData tType --7
			
-- 		format ("1 .name: "+(returnData[1] as string)+"\n")
-- 		format ("2 .anim: "+(returnData[2] as string)+"\n")
-- 		format ("client: "+(client as string)+"\n")	
-- 		format ("3 : "+(returnData[3] as string)+"\n")
-- 		format ("4 classofController : "+(returnData[4] as string)+"\n")	
-- 		format ("5 Index: "+(returnData[5] as string)+"\n")
-- 		format ("6 obj: "+(returnData[6] as string)+"\n")
-- 		format ("7 tType: "+(returnData[7] as string)+"\n")		
-- 			
-- 		format ("classof controller: "+((classof returnData[4]) as string)+"\n\n")
	)			
	return returnData 
)



fn RSTA_CopyController prsvCont addNewCont controllerToCopy controllerToPasteTo = 
(
	final_expressionData = #()
	
-- 	final_expressionData = #()
	
	final_springData = #()
	final_lookAtData = #()
	
	if controllerToCopy == undefined do 
	(
		controllerToCopy = RSTA_pickAnimTrack()
	)
	
	if controllerToCopy != undefined then
	(
		if controllerToPasteTo == undefined do 
		(
			controllerToPasteTo = RSTA_pickAnimTrack()
		)
		
		if controllerToCopy != undefined then 
		(
			--now we know which controller to copy we will call some of mrExpression to do the heavy lifting
			cont = controllerToCopy[3]		
			obj = controllerToCopy[6]
			
	-- 		format ("cc: "+(classof controllerToCopy[4] as string) +"\n")
			
			if (controllerToCopy[2] as string) == "Controller:RsSpring" then --"RsSpring"
			(
				contIndex = controllerToCopy[5]
				cont = controllerToCopy[4][contIndex]
	-- 			RSTA_readSpring obj cont controllerToCopy[7]
				final_springData = RSTA_readSpring obj cont controllerToCopy[7]
				
				format ("returned final_springData.count: "+(final_springData.count as string)+"\n")
	-- 			appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller)
			)
			else
			(
				if (controllerToCopy[2] as string) == "Controller:RsSpringRotationController" then 
				(
					contIndex = controllerToCopy[5]
					cont = controllerToCopy[4][contIndex]
		-- 			RSTA_readSpring obj cont controllerToCopy[7]
					final_springData = RSTA_readSpring obj cont controllerToCopy[7]
					
					format ("returned final_springData.count: "+(final_springData.count as string)+"\n")
		-- 			appendIfUnique expressionObjects obj
					--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller)
				)
				else --lookats
				(		
					if (controllerToCopy[2] as string) == "Controller:LookAt_Constraint" then 
					(
						contIndex = controllerToCopy[5]
						cont = controllerToCopy[4][contIndex]
			-- 			RSTA_readSpring obj cont controllerToCopy[7]
						final_lookAtData = RSTA_readLookAt obj cont
						
						format ("returned final_lookAtData.count: "+(final_lookAtData.count as string)+"\n")
			-- 			appendIfUnique expressionObjects obj
						--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller)
					)
					else --expressions
					(
						cont = controllerToCopy[3]		
						if (classof controllerToCopy[4] as string) == "Position_XYZ" do
						(	
							fExp = Float_Expression
							if classof controllerToCopy[4][controllerToCopy[5]].controller == fExp then
							(
								controller = controllerToCopy[4][controllerToCopy[5]].controller
								contIndex = controllerToCopy[5]
				-- 				contIndex = controllerToPasteTo[5]
								final_expressionData = RSTA_CopyExpression controller contIndex 1 
							)
							else
							(
								format ((controllerToCopy[4][controllerToCopy[5]].controller as string)+" != FloatExpression"+"\n")
							)
						)
						
						if (classof controllerToCopy[4] as string) == "Euler_XYZ" do
						(	
							fExp = Float_Expression
							if classof controllerToCopy[4][controllerToCopy[5]].controller == fExp then
							(
								controller = controllerToCopy[4][controllerToCopy[5]].controller
								contIndex = controllerToCopy[5]
				-- 				contIndex = controllerToPasteTo[5]
							
								final_expressionData = RSTA_CopyExpression controller contIndex 2
							)
							else
							(
								format ((controllerToCopy[4][controllerToCopy[5]].controller as string)+" != FloatExpression"+"\n")
							)
						)	
							
						if (classof controllerToCopy[4] as string) == "ScaleXYZ" do
						(	
							fExp = Float_Expression
							if classof controllerToCopy[4][controllerToCopy[5]].controller == fExp then
							(
								controller = controllerToCopy[4][controllerToCopy[5]].controller
								contIndex = controllerToCopy[5]
				-- 				contIndex = controllerToPasteTo[5]
								final_expressionData = RSTA_CopyExpression controller contIndex 3
							)
							else
							(
								format ((controllerToCopy[4][controllerToCopy[5]].controller as string)+" != FloatExpression"+"\n")
							)
						)
					)
				)
			)
			-- NOW PASTE THE CONTROLLER
			
			if controllerToPasteTo != undefined do 
			(
	-- 			contType =  final_expressionData[1][2][1]
				contType = controllerToPasteTo[1]
				
				if (controllerToCopy[2] as string) == "Controller:Float_Expression" do 
				(
					format ("Pasting expression\n")
					
					if final_expressionData[1] != undefined do 
					(
-- 						for feD = 1 to final_expressionData[1].count do 
-- 						(
-- 							format ("index:"+(feD as string)+" = "+(final_expressionData[1][fed] as string)+"\n")
-- 						)
	 					RSTA_pasteExpression obj contType final_expressionData undefined controllerToPasteTo
					)
				)
				
				if (controllerToCopy[2] as string) == "Controller:RsSpring" do 
				(
					format ("Pasting spring\n")
					contIndex = controllerToPasteTo[5]
					destCont = controllerToPasteTo[4][contIndex]
	-- 				destCont = controllerToPasteTo[4]
					
					format ("final_springData.count: "+(final_springData.count as string)+"\n")
					
	-- 				for i = 1 to final_springData[1].count do 
	-- 				(
	-- 					format ("spr "+(i as string)+": "+(final_springData[1][i] as string)+"\n")
	-- 				)
					RSTA_pasteSpring obj contType final_springData[1] destCont
				)
				
				if (controllerToCopy[2] as string) == "Controller:LookAt_Constraint" do
				(
					format ("Pasting LookAt\n")
					
					contIndex = controllerToPasteTo[5]
					destCont = controllerToPasteTo[4][contIndex]
					
					for i = 1 to final_lookAtData[1].count do 
					(
						format ("la "+(i as string)+": "+(final_lookAtData[1][i] as string)+"\n")
					)				
					RSTA_pasteLookAt obj final_lookAtData destCont
				)
			)
			
			--NOW REMOVE THE ORIGINAL CONTROLLER
			if prsvCont != true then 
			(
				--format ("Preserve source controller is not ticked so removing source controller.\n")
				
				--NEED TO FIGURE OUT HOW TO ADD A BEZIER FLOAT OR A POSITIONXYZ/EULER/SCALE 
				--IF ITS A SPRING/LOOKAT IE SOMETHING WITHOUT XYZ SUBANIMS
				if (controllerToCopy[2] as string) == "Controller:RsSpring" then
				(
					contIndex = controllerToCopy[5]
					if (controllerToCopy[7] as string) == "rotation" then
					(
						format ("Trying to reset "+(controllerToCopy[4][contIndex].controller  as string)+" to Euler_XYZ"+"\n")
						controllerToCopy[4][contIndex].controller = Euler_XYZ()
					)
					else
					(
						format ("Tring to reset "+(controllerToCopy[4][contIndex].controller  as string)+" to Position_XYZ"+"\n")
						controllerToCopy[4][contIndex].controller = Position_XYZ()
					)
				)
				else
				(
					if (controllerToCopy[2] as string) == "Controller:LookAt_Constraint" then
					(
						contIndex = controllerToCopy[5]
						format ("Trying to reset "+(controllerToCopy[4][contIndex].controller as string)+ " to Euler_XYZ"+"\n")
	-- 					format ("contIndex: "+(contIndex as string)+"\n")
	-- 					format ("copy: "+(controllerToCopy[5] as string)+"\n")
	-- 					format ("paste: "+(controllerToPasteTo[5] as string)+"\n")
						controllerToCopy[4][contIndex].controller = Euler_XYZ()
					)
					else
					(
						format ("Trying to reset "+(controllerToCopy[4][contIndex].controller as string)+" to bezier_float"+"\n")
						controllerToCopy[4][contIndex].controller = bezier_float()
					)
				)
			)
			else
			(
				format ("Preserve source controller is ticked so preserving source controller.\n")
			)
		)
		else
		(
			format ("Exiting as no destination track picked\n")
		)
	)
	else
	(
		format ("Exiting as no source track picked\n")
	)
		

)

-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

rollout RSTA_CopyControllerRoll "CopyController" 
(
	
	checkbox chkPreserveCont "Preserve source controller" checked:false tooltip:"Don't remove the source controller."
-- 	checkbox chkAddNewController "Add destination controller" checked:true tooltip:"Tick to paste to a new controller."
	
	/**
	AUTO ADDING A NEW CONTROLLER ISNT GOING TO BE EASY.
	WE DONT KNOW WHERE WE WANT TO ADD IT. WE ALSO CANT USE 
	THE TRACKVIEW INTERFACE IF WE AUTO ADD SO ALL THE PARSING
	OF DATA WONT WORK. COME BACK TO THIS IF ASKED FOR A LOT!
	**/
	
	button btnCutAndPaste "Cut and Paste Controller" width:150 height:25 --pos:[10,50]
	
	local prsvCont = undefined
	local addNewCont = undefined
	
	on RSTA_CopyControllerRoll open do
	(
		presCont = chkPreserveCont.state
-- 		addNewCont = chkAddNewController.state
		
		uiPosFile = RSTA_getUiPosFile() --get the dialogPos file
		dialogPos = RSTA_DialogPosLoad uiPosFile --get the position form the dialog pos file
		format ("Attempting to set dialog pos to "+(dialogPos as string)+"\n")
		SetDialogPos RSTA_CopyControllerRoll dialogPos		
	)	
	
	on chkPreserveCont changed theState do 
	(
		if chkPreserveCont.state == false then
		(
			prsvCont = false
			format ("presCont = "+(presCont as string)+"\n")
		)
		else
		(
			prsvCont = true
			format ("presCont = "+(presCont as string)+"\n")
		)
	)
	
-- 	on chkAddNewController changed theState do 
-- 	(
-- 		if chkAddNewController.state == false then
-- 		(
-- 			addNewCont = false
-- 			format ("addNewCont = "+(addNewCont as string)+"\n")
-- 		)
-- 		else
-- 		(
-- 			presCont = true
-- 			format ("addNewCont = "+(addNewCont as string)+"\n")
-- 		)
-- 	)	
	
	on btnCutAndPaste pressed do 
	(		
		undo on
		(
			RSTA_CopyController prsvCont addNewCont undefined undefined
		)
	)
)

-- createDialog RSTA_CopyControllerRoll --pos:[1150, 100] --main window size