global xPos
global yPos
global zPos
global lineNum
global startFilePos

rollout CleanScene "Scene Cleaner" (
	
	fn CleanObjects toClean= (
		cleanLayer = layermanager.newLayerFromName ".Cleaned Objects"
		if cleanLayer == undefined do(
			cleanLayer = layermanager.GetLayerFromName ".Cleaned Objects"
		)		
		for obj in toClean do(
			if classof obj == xrefobject or classof obj == editable_poly or classof obj == editable_mesh then (  
			
				local bound = distance obj.max obj.min
				local height = (abs (obj.max.z - obj.min.z))
				
				if bound < 1 or height < 0 then
				(
					print "Deleting small object"
					delete obj
				) else (
					convertToMesh obj
					
					obj.parent = undefined
					obj.isHidden = false
					obj.isFrozen = false
					obj.xray = false
					obj.boxMode = false
					obj.backFaceCull = true
					obj.showFrozenInGray = false
					
					obj.material = standardmaterial()
					obj.material.diffuse = color 20 50 80
					obj.wireColor = color 200 200 200
					obj.showVertexColors = false
					
					cleanLayer.addNode obj
				)
			) else (
				delete obj
			)
		)
	)
	
	fn ImportMLO toClean= (
		
		max select all
		allObj = selection as array
		max select none

		for obj in toClean do(
			if classof obj == xrefobject do (  
				
				if matchPattern obj.objectname pattern:"*_milo_*" do (
				
					local filename = project.root + "\\Payne_Art\\Maps\\" + "s_stad" + "\\interiors\\" + (filenameFromPath obj.filename)
					mergeMAXFile filename #select #mergeDups #useSceneMtlDups quiet:true
					
					local MILO = getNodeByName (substituteString obj.objectname "_milo_" "")
					
					if(MILO != undefined) then move MILO obj.pos
				
				)
			)
		)
	)
		
	button btnImportMILO "Import MILO" 
	across: 2
	button btnCleanScene "CleanScene" 
	
	on btnCleanScene pressed do(
		max select all
		allObj = selection as array
		max select none
		CleanObjects allObj
	)
	
	
	
	on btnImportMILO pressed do(
		max select all
		allObj = selection as array
		max select none
		ImportMLO allObj
	)
)
	

fn roundFloat pFloat = (
	pFloat = (formattedPrint pFloat format:".2f") as Float
)

fn roundFloatThreePoints pFloat = (
	pFloat = (formattedPrint pFloat format:".3f") as Float
)

fn roundPoint pPoint = (		
	pPoint.x = roundFloat pPoint.x
	pPoint.y = roundFloat pPoint.y
	pPoint.z = roundFloat pPoint.z
)

fn getFileName in_stream = (
	in_fileName = in_stream as stringStream
	str = readDelimitedString in_fileName "\\"
	while matchPattern str pattern:"*.sc*" ignoreCase:true == false do(
		namePos = filePos in_fileName
		str = readDelimitedString in_fileName "\\"									
	)
	seek in_fileName namePos
	fileName = readLine in_fileName
	return fileName
)

fn NextIsNum in_stream = (
	orgPos = filePos in_stream
	nextChar = readChar in_stream
	while nextChar == " " or nextChar == "	" do (nextChar = readChar in_stream)						
	if nextChar == "(" do (nextChar = readChar in_stream)
	if nextChar == "<" do (nextChar = readChar in_stream)
	if nextChar == "<" do (nextChar = readChar in_stream)
	while nextChar == " " or nextChar == "	" do (nextChar = readChar in_stream)				
	if nextChar == "-" do (nextChar = readChar in_stream)
	if nextChar == "-" do (nextChar = readChar in_stream)

	if nextChar == "0" or nextChar == "1" or nextChar == "2" or nextChar == "3" or nextChar == "4" or nextChar == "5" or nextChar == "6" or nextChar == "7" or nextChar == "8" or nextChar == "9" then (
		seek in_stream orgPos
		return true		
	) else (
		return false
	)
)

fn SpecialCase in_line = (
	if matchPattern in_line pattern:"*P_CreateTriggerBox(*" ignoreCase:true or matchPattern in_line pattern:"*P_CreateTetherBox(*" ignoreCase:true or matchPattern in_line pattern:"*P_CreateTriggerArea(*" ignoreCase:true or matchPattern in_line pattern:"*P_CreatePedStruct(*" ignoreCase:true or matchPattern in_line pattern:"*P_CreatePedStructWithName(*" or matchPattern in_line pattern:"*VECTOR *" ignoreCase:false then (
		return true
	) else (
		return false
	)
)

fn CreateScriptLayers = (
	--triggerBoxesLayer = LayerManager.getLayerFromName ".sc Trigger Boxes"
	
	--if triggerBoxesLayer == undefined do (
		triggerBoxesLayer LayerManager.newLayerFromName ".sc Trigger Boxes"
	--)
)

fn getFirstVectorInLine in_line = (
	vectorStart = (readDelimitedString in_line "<<")
	if NextIsNum(in_line) do (
		seek in_line 0
		skipToString in_line "<<"
		xPos = (readValue in_line)
	)
	if NextIsNum(in_line) do (
		yPos = (readValue in_line)
	)
	if NextIsNum(in_line) do (
		zPos = (readValue in_line)
	)
)

fn SeekTypeInLine in_curLine typeToFine = (
	startFilePos = 0
	xPos = undefined
	yPos = undefined
	zPos = undefined
	lineNum = lineNum + 1
	
	seek in_curLine 0
	if skipToString in_curLine typeToFine == undefined do (
		return false
	)
	
	seek in_curLine 0
	if skipToString in_curLine "<<" == undefined do (
		return false
	)
	
	seek in_curLine 0
	nextChar = readChar in_curLine
	while nextChar == " " or nextChar == "	" do (nextChar = readChar in_curLine)		
	
	if readChar in_curLine == "/" or readChar in_curLine == "/" do(
		return false
	)
	
	seek in_curLine 0
	startFilePos = filePos in_curLine
	nextChar = readChar in_curLine
	while nextChar == " " or nextChar == "	" do (
		startFilePos = filePos in_curLine
		nextChar = readChar in_curLine
	)	
	seek in_curLine startFilePos
	return true
)

fn roundFloatToInt pFloat = (
	pFloat = (formattedPrint pFloat format:".0f")
)

fn IsObjectDoor obj= (
	--	if matchPattern obj.name pattern:"P_DR*" ignoreCase:true or matchPattern obj.name pattern:"*DOOR*" ignoreCase:true do (
		if matchPattern obj.name pattern:"P_DR*" ignoreCase:true do (
			return true
		)
		return false
)

rollout DoorGravWellPlacer "Door Helper" (
	group "Set Door Attributes" (
		button btnSetToDouble "Set Selected to Double Doors" 
		across: 2
		button btnSetToSingle "Set Selected to Single Doors" 
		
		button btnSetLocked "Set Selected Locked"	
		across: 2
		button btnSetUnlocked "Set Selected Unlocked"
	
		button btnSetOneWayPos "Set One Way Positive"	
		across: 3
		button btnSetOneWayNeg "Set One Way Negative"	
		button btnSetTwoWays "Set Two Way"
		button btnSetDoorStruct "Set Door Struct Name"
		across: 2
		editText doorStruct "Enter DS Name:" width:200 height:17 align:#left 
	)
	
	group "Door Gravity Wells"(		
		spinner offset "Gravity Well Offset" range:[-1,1,0] type:#float
		across:2
		checkbox onlySelected "Only place on selected doors" checked: false 
		button btnCreateBoxes "Place Gravity Wells"
	)
	editText msgBox "Select a door:" width:450 height:20 align:#left offset:[0, 10]
	timer tmr_time interval:250
	button btnSelectAllDoors "Select All Doors" 	
		across: 2
	checkbox freezeUnselected "Freeze non Doors (when Select doors is used)" checked: false
	
	fn clearFields = (
		msgBox.text = ""
	)
	
	fn updateFields = (
		selset = selection as array
		if selset.count != 1 then (
			
			msgBox.text = "Select a single object"
			--lblObjectName.Caption = "No box selected"
			clearFields()
			
		) else (
			obj = selection[1]
			if IsObjectDoor obj do(
				if getUserProp obj "blockedAtStart" == true then (
					locked = " is locked"
				) else(
					locked = " is not locked"
				)
				
				if getUserProp obj "OneWay" == "Positive" then (
					oneWay = ", one way positive"
				) else if getUserProp obj "OneWay" == "Negative" then (
					oneWay = ", one way negative"
				) else (
					oneWay = ", two ways"
				)
				
				if getUserProp obj "doubleDoors" == "negDoor" or getUserProp obj "doubleDoors" == "posDoor" then (
					doorSize = ", and is a double door"
				) else (
					doorSize = ", and is a single door"
				)
				
				strOut = "Selected Door" + locked + oneWay + doorSize
				msgBox.text = strOut
			)
		)
	)
	
	on tmr_time tick do (
		if selection != undefined do(
			updateFields()
		)
	)
	
	fn SetDoorStruct = (
		counter = 0
		for obj in selection do (
			if IsObjectDoor obj do(
				dsName = doorStruct.text + (formattedPrint counter format:"#2.2i")
				setUserProp obj "dsName" dsName
				counter = counter + 1
			)
		)
	)
	
	fn SelectAllDoors = (
		all = selection as array
		max select none
		for obj in all do (
			if IsObjectDoor obj do (
				selectMore obj
			)
		)
		
		if freezeUnselected.checked = true do(
			doors = selection as array
			max select invert
			max freeze selection
			select doors
		)		
	)
	
	fn SetDoorDirection direction = (
		for obj in selection do (
			if IsObjectDoor obj do (
				if direction == -1 then (
					setUserProp obj "OneWay" "Negative"
				) else if direction == 1 then (
					setUserProp obj "OneWay" "Positive"
				) else (
					setUserProp obj "OneWay" false
				)
			)
		)
	)
	
	fn SetSelectedToDoubles = (
		i = 1
		door1 = undefined
		door2 = undefined
		for obj in selection do (
			if IsObjectDoor obj do (
				if i == 1 then(
					door1 = obj
				) else (
					door2 = obj
				)				
				i = i + 1
			)
		)
		if door1 != undefined and door2 != undefined do(
			xl = abs (door1.min.x - door1.max.x)
			yl = abs (door1.min.y - door1.max.y)
			
			if xl > yl then(
				bHoriz = TRUE
			) else (
				bHoriz = FALSE
			)
			
			if bHoriz then (
				if door1.position.x > door2.position.x then (
					setUserProp door1 "doubleDoors" "posDoor"
					setUserProp door2 "doubleDoors" "negDoor"
				) else (
					setUserProp door2 "doubleDoors" "posDoor"
					setUserProp door1 "doubleDoors" "negDoor"
				)
			) else (
				if door1.position.y > door2.position.y then (
					setUserProp door1 "doubleDoors" "posDoor"
					setUserProp door2 "doubleDoors" "negDoor"
				) else (
					setUserProp door2 "doubleDoors" "posDoor"
					setUserProp door1 "doubleDoors" "negDoor"
				)
			)	
		)			
	)
	
	fn SetSelectedToSingles = (
		for obj in selection do (
			if IsObjectDoor obj do (
				setUserProp obj "doubleDoors" FALSE
			)
		)
	)
	
	fn SetSelectedToLocked = (
		for obj in selection do (		
			if IsObjectDoor obj do (
				setUserProp obj "blockedAtStart" TRUE
			)
		)
	)
	
	fn SetSelectedToUnlocked = (
		for obj in selection do (		
			if IsObjectDoor obj do (
				setUserProp obj "blockedAtStart" FALSE
			)
		)
	)
	
	fn IsDoorYFacing obj = (
			orgRot = obj.rotation
			rotAmt = eulerangles 0 0 0			
			obj.rotation = rotAmt
			xl = (abs(in coordsys local obj.max.x) + abs(in coordsys local obj.min.x))
			yl = (abs(in coordsys local obj.max.y) + abs(in coordsys local obj.min.y))
			obj.rotation =  orgRot
			if xl > yl then (
				return true
			) else (
				return false
			)
		)
	fn placeDoorGravWells = (
	
		doorLayer = layermanager.newLayerFromName ".gravWells At Doors"
		if doorLayer == undefined do(
			doorLayer = layermanager.GetLayerFromName ".gravWells At Doors"
		)		
		
		for obj in selection do (
			
			if IsObjectDoor obj do (
				if getUserProp obj "doubleDoors" == "negDoor" or getUserProp obj "blockedAtStart" == true then (
						yFacingDoor = IsDoorYFacing obj
						if yFacingDoor == FALSE then (
							suffix = "xF"
						) else(
							suffix = "yF"
						)
						--Set base gravwell name
						xPosN = roundFloat obj.position.x
						yPosN = roundFloat obj.position.y
						zPosN = roundFloat obj.position.z
						strNameBase = "DoorGravWell_" + (xPosN as string)+ (yPosN  as string) + (zPosN as string) + "_" + suffix
						
						--Set gravwell B's name, delete it if one already exists
						strNameA = strNameBase + "_A"						
						gravExists = getnodebyname strNameA exact:true ignoreCase:false
						if gravExists != undefined do (delete gravExists)	
						
						--Set gravwell A's name, delete it if one already exists
						strNameB = strNameBase + "_B"									
						gravExists = getnodebyname strNameB exact:true ignoreCase:false
						if gravExists != undefined do (delete gravExists)	
				) else (
					--Check if the door has a y or x facing
					yFacingDoor = IsDoorYFacing obj
					
					--The doors are double set xPosDRo and yPosDRo as the offsets for the double door, otherwise no offset is used
					xPosDRo = 0.0
					yPosDRo = 0.0
					
					if getUserProp obj "doubleDoors" != undefined and getUserProp obj "doubleDoors" != FALSE then (
						xPosDRo = roundFloat (in coordsys local obj.center.x)
						yPosDRo = roundFloat (in coordsys local obj.center.y)
						if yFacing == TRUE and xPosDRo > -0.2 and xPosDRo < 0.2 then(
							xPosDRo = roundFloat (in coordsys local obj.max.x)
						) else if xPosDRo > -0.2 and xPosDRo < 0.2 then(
							xPosDRo = roundFloat (in coordsys local obj.max.y)
						)							
					)
					
					--The base x and y positions are set to the center of the door
					xPosDR = roundFloat (obj.center.x)
					yPosDR = roundFloat (obj.center.y)
					
					--Set the zPos to be the bottom of the door
					zPos = roundFloat obj.min.z
					
					--Set the gravity well direction based on the door's rotation and base direction
					zRot = obj.rotation.z_rotation
					if yFacingDoor == FALSE then (
						zRot = zRot + 90
						suffix = "xF"
					) else(
						suffix = "yF"
					)
					
					--Set base gravwell name
					xPosN = roundFloat obj.position.x
					yPosN = roundFloat obj.position.y
					zPosN = roundFloat obj.position.z
					strNameBase = "DoorGravWell_" + (xPosN as string)+ (yPosN  as string) + (zPosN as string) + "_" + suffix
					
					--Set gravwell B's name, delete it if one already exists
					strNameA = strNameBase + "_A"						
					gravExists = getnodebyname strNameA exact:true ignoreCase:false
					if gravExists != undefined do (delete gravExists)	
					
					--Set gravwell A's name, delete it if one already exists
					strNameB = strNameBase + "_B"									
					gravExists = getnodebyname strNameB exact:true ignoreCase:false
					if gravExists != undefined do (delete gravExists)							
					
					xPos = xPosDR
					yPos = yPosDR	
					
					--Create gravwell A
					if getUserProp obj "OneWay" == "Positive" or getUserProp obj "OneWay" == false or getUserProp obj "OneWay" == undefined do(	
						
						newGravWell = PayneGravityWell pos:[xPos,yPos,zPos] name: strNameA
						rotAmt = eulerangles 0 0 zRot
						rotate newGravWell rotAmt 		
						
						if yFacing == true then (							
							in coordsys local move newGravWell [xPosDRo,offset.value + yPosDRo,0]
						) else (
							in coordsys local move newGravWell [xPosDRo,offset.value + yPosDRo,0]
						)
						
						doorLayer.addNode newGravWell
					)
					
					--Create gravwell B
					if getUserProp obj "OneWay" == "Negative" or getUserProp obj "OneWay" == false or getUserProp obj "OneWay" == undefined do(
											
						zRot = zRot + 180	
						
						newGravWell = PayneGravityWell pos:[xPos,yPos,zPos] name: strNameB
						rotAmt = eulerangles 0 0 zRot
						rotate newGravWell rotAmt 
						
						if yFacing == true then (							
							in coordsys local move newGravWell [0,offset.value - yPosDRo,0]
						) else (
							in coordsys local move newGravWell [-xPosDRo,offset.value,0]
						)
						
						doorLayer.addNode newGravWell
											
					)
				)
			)		
		)
	)
	on btnSetOneWayPos pressed do (
		SetDoorDirection 1
	)
	
	on btnSetOneWayNeg pressed do (
		SetDoorDirection -1
	)
	
	on btnSetTwoWays pressed do (
		SetDoorDirection 0
	)
	
	on btnSetDoorStruct pressed do (
		SetDoorStruct()
	)
	
	on btnSelectAllDoors pressed do (
		max select all
		SelectAllDoors()
	)
	
	on btnSetToSingle pressed do (
		SetSelectedToSingles()
	)
	on btnSetLocked pressed do (
		SetSelectedToLocked()
	)
	
	on btnSetToDouble pressed do (
		SetSelectedToDoubles()
	)
	
	on btnSetUnlocked pressed do (
		SetSelectedToUnlocked()
	)
	
	on btnCreateBoxes pressed do (
		if onlySelected.checked == false then (
			max select all
		)
		placeDoorGravWells()
		if onlySelected.checked == false then (
			max select none
		)
	)
)

--Allows designers to create trigger boxes in max by reading P_CreateTriggerBox(... from text/script files--
rollout TriggerBoxCreator "Object Importer" (
	label lab1 "Select a script to import objects from. (Trigger Areas are imported as Trigger Boxes)"
	button btnCreateBoxes "Create Objects from File"	
	checkbox inTriggerBox "Trigger Boxes" checked: true
	across: 3
	checkbox inTetherBox "Tether Boxes" checked:true
	checkbox inPedSpawn "Ped Spawn Points" checked:true
	checkbox inVectorVars "Vector Variables" checked:true
	across: 3
	checkbox inVectors "Misc Vectors" checked:false
	
	--Import trigger boxes
	on btnCreateBoxes pressed do
	(		
		triggerBoxLayer = layermanager.newLayerFromName ".imported TriggerBoxes"
		tetherBoxLayer = layermanager.newLayerFromName ".imported TetherBoxes"
		pedSpawnLayer = layermanager.newLayerFromName ".imported Ped Spawns"
		vectorsLayer = layermanager.newLayerFromName ".imported Vectors"
		
		if triggerBoxLayer == undefined do(
			triggerBoxLayer = layermanager.GetLayerFromName ".imported TriggerBoxes"
		)
		if tetherBoxLayer == undefined do(
			tetherBoxLayer = layermanager.GetLayerFromName ".imported TetherBoxes"
		)
		if pedSpawnLayer == undefined do(
			pedSpawnLayer = layermanager.GetLayerFromName ".imported Ped Spawns"
		)
		if vectorsLayer == undefined do(
			vectorsLayer = layermanager.GetLayerFromName ".imported Vectors"
		)
		
		in_name = getOpenFileName()
		if in_name != undefined then
		(
			in_file = openFile in_name
			bAllCreated = false
			startPos = filePos in_file
			
			--Create trigger boxes from file
			if inTriggerBox.checked == true then (
				bAllCreated = false
				seek in_file startPos
				lineNum = 0
				while not bAllCreated do		
				(	
					curLine = readLine in_file					
					in_curLine = curLine as stringStream
					if SeekTypeInLine in_curLine "P_CreateTriggerBox(" or SeekTypeInLine in_curLine "P_CreateForcedBehaviourVolume(" do (	

						seek in_curLine 0
												
						if SeekTypeInLine in_curLine "P_CreateForcedBehaviourVolume(" then (
							seek in_curLine 0
							skipToString in_curLine "("	
								
							dispString = (readDelimitedString in_curLine ",")
						
							objName = (readDelimitedString in_curLine ",")	
						) else (
							seek in_curLine 0
							skipToString in_curLine "("	
							
							objName = (readDelimitedString in_curLine ",")
						
							dispString = (readDelimitedString in_curLine ",")	
						)
						
						seek in_curLine 0							
						getFirstVectorInLine(in_curLine)
						
						seek in_curLine 0
						skipToString in_curLine ">>"
						skipToString in_curLine ","
						boxWidth = (readValue in_curLine)
						boxLength = (readValue in_curLine)
						boxHeight = (readValue in_curLine)
						skipToString in_curLine "<<"
						xRot = (readValue in_curLine)	
						yRot = (readValue in_curLine)
						zRot = (readValue in_curLine)
						
						doesExist = getnodebyname dispString exact:true ignoreCase:false
						if doesExist != undefined do (delete doesExist)			
						
						newObj = TriggerBox length:boxLength width:boxWidth height:boxHeight pos:[xPos,yPos,zPos] name:dispString

						rotBox = eulerangles xRot yRot zRot
						rotate newObj rotBox 
						
						fileName = getFileName(in_name)
						setUserProp newObj "tbName" objName
						setUserProp newObj "lineNumber" (lineNum as string) 
						setUserProp newObj "fromFile" fileName
						if SeekTypeInLine in_curLine "P_CreateForcedBehaviourVolume(" do (
							setUserProp newObj "behaveVolume" true
						)

						
						triggerBoxLayer.addNode newObj
					)						
					if eof in_file do (bAllCreated = true)
				)
			)
			
			--Create tether boxes from file
			if inTetherBox.checked == true then (
				bAllCreated = false
				seek in_file startPos
				lineNum = 0
				while not bAllCreated do		
				(	
					curLine = readLine in_file					
					in_curLine = curLine as stringStream
					if SeekTypeInLine in_curLine "P_CreateTetherBox(" do (	
						
						seek in_curLine 0							
						getFirstVectorInLine(in_curLine)
		
						seek in_curLine 0
						skipToString in_curLine "("	
						objName = (readDelimitedString in_curLine ",")
						
						dispString = (readDelimitedString in_curLine ",")	
					
						seek in_curLine 0
						skipToString in_curLine ">>"
						skipToString in_curLine ","
						boxWidth = (readValue in_curLine)
						boxLength = (readValue in_curLine)
						boxHeight = (readValue in_curLine)
						skipToString in_curLine "<<"
						xRot = (readValue in_curLine)	
						yRot = (readValue in_curLine)
						zRot = (readValue in_curLine)
						
						doesExist = getnodebyname dispString exact:true ignoreCase:false
						if doesExist != undefined do (delete doesExist)			
						
						newObj = TetherBox length:boxLength width:boxWidth height:boxHeight pos:[xPos,yPos,zPos] name:dispString
						
						rotBox = eulerangles xRot yRot zRot
						rotate newObj rotBox 
						
						fileName = getFileName(in_name)
						setUserProp newObj "tbName" objName
						setUserProp newObj "lineNumber" (lineNum as string) 
						setUserProp newObj "fromFile" fileName
						
						tetherBoxLayer.addNode newObj
						
					)						
					if eof in_file do (bAllCreated = true)
				)
			)
			
			--Import trigger areas and convert to trigger boxes
			if inTriggerBox.checked == true then (	
				bAllCreated = false
				seek in_file startPos
				if skipToString in_file "P_CreateTriggerArea(" != undefined do 
				(
					while not bAllCreated do		
					(			
						boxName = (readDelimitedString in_file ",")
						skipToString in_file "<<"
						xPos1 = (readValue in_file)
						yPos1 = (readValue in_file)
						zPos1 = (readValue in_file)
						skipToString in_file "<<"
						xPos2 = (readValue in_file)	
						yPos2 = (readValue in_file)
						zPos2 = (readValue in_file)
						
						
						boxWidth = abs(xPos1 - xPos2)
						boxLength = abs(yPos1 - yPos2)
						boxHeight = abs(zPos1 - zPos2)
						
						if xPos1 < xPos2 then (
							xPos = boxWidth/2 + xPos1
						) else (
							xPos = boxWidth/2 + xPos2
						)
						if yPos1 < yPos2 then (
							yPos = boxLength/2 + yPos1
						) else (
							yPos = boxLength/2 + yPos2
						)
						if zPos1 < zPos2 then (
							zPos = zPos1
						) else (
							zPos = zPos2
						)
						
						boxExists = getnodebyname boxName exact:true ignoreCase:false
						if boxExists != undefined do (delete boxExists)			
						
						newbox = TriggerBox length:boxLength width:boxWidth height:boxHeight pos:[xPos,yPos,zPos] name:boxName
						setUserPropBuffer newBox boxName
						
						triggerBoxLayer.addNode newbox
						
						if skipToString in_file "P_CreateTriggerArea(" == undefined do (bAllCreated = true)
					)
				)
			)
			
			--Import PedStructs
			if inPedSpawn.checked == true then (	
				bAllCreated = false
				seek in_file startPos
				lineNum = 0
				while not bAllCreated do		
				(	
					curLine = readLine in_file					
					in_curLine = curLine as stringStream
					if SeekTypeInLine in_curLine "P_CreatePedStruct("  or SeekTypeInLine in_curLine "P_CreatePedStructWithName(" do (	
			
						seek in_curLine startFilePos							
						getFirstVectorInLine(in_curLine)
						
						skipToString in_curLine ","
						if NextIsNum(in_curLine) then (zRot = (readValue in_curLine)) else (zRot = undefined)
						
						seek in_curLine startFilePos
						skipToString in_curLine "("			
						psName = (readDelimitedString in_curLine ",")				
						
						skipToString in_curLine ">>"
						skipToString in_curLine ","
						if zRot != undefined do(
							skipToString in_curLine ","
						)
						lineEnd = readLine in_curLine
						if xPos != undefined and yPos != undefined and zPos != undefined do (
							objExists = getnodebyname (psName as string) exact:true ignoreCase:false
							if objExists != undefined do (delete objExists)	
							
							fileName = getFileName(in_name)
							
							newObj = gtaSpawnPoint pos:[xPos,yPos,zPos] name:psName spawnType:"HangOut_Street"
	
							setUserProp newObj "EndCode" lineEnd
							setUserProp newObj "lineNumber" (lineNum as string) 
							setUserProp newObj "fromFile" fileName
							
							pedSpawnLayer.addNode newObj
							
							if zRot != undefined then(
								rotObjc = eulerangles 0 0 zRot
								rotate newObj rotObjc 
							) else (
								setUserProp newObj "varRot" true
							)
							
						)
					)
					if eof in_file do (bAllCreated = true)
				)
			)
			
			--Create vectors vars from file
			if inVectorVars.checked == true then (
				bAllCreated = false
				seek in_file 0
				lineNum = 0
				while not bAllCreated do		
				(	
					curLine = readLine in_file					
					in_curLine = curLine as stringStream
					if SeekTypeInLine in_curLine "VECTOR " do (							
						if skipToString in_curLine "=" != undefined do (

							seek in_curLine startFilePos							
							getFirstVectorInLine(in_curLine)
							
							seek in_curLine startFilePos		
							skipToString in_curLine "VECTOR"
							nextChar = readChar in_curLine 
							do (namePos = filePos in_curLine; nextChar = readChar in_curLine)	
							while nextChar == " " or nextChar == "	"
							seek in_curLine namePos							
							vectorName = (readDelimitedString in_curLine " =")						
									
							if xPos != undefined and yPos != undefined and zPos != undefined do (
								pointExists = getnodebyname vectorName exact:true ignoreCase:false
								if pointExists != undefined do (delete pointExists)		
								
								newPoint = point size: 1.0 pos:[xPos,yPos,zPos] name:vectorName
								fileName = getFileName(in_name)
								setUserProp newPoint "fromFile" fileName
								setUserProp newPoint "lineNumber" (lineNum as string)
								vectorsLayer.addNode newPoint
							)
						)	
					)
					if eof in_file do (bAllCreated = true)
				)
			)
		
			
			--Create vector from file
			if inVectors.checked == true then (
				bAllCreated = false
				seek in_file startPos
				lineNum = 0				
				while not bAllCreated do		
				(	
					vectorLine = readLine in_file					
					in_VectorLine = vectorLine as stringStream
					if SeekTypeInLine in_VectorLine "<<" and SpecialCase(vectorLine) == false do (	
						
						seek in_VectorLine startFilePos							
						getFirstVectorInLine(in_VectorLine)
						seek in_VectorLine startFilePos
						vectorStart = (readDelimitedString in_VectorLine "<<")
						seek in_VectorLine startFilePos
						vectorEnd = undefined
						skipToString in_VectorLine ">>"
						if eof  in_VectorLine then (
							vectorEnd = ">>"
						) else (
							vectorEnd = ">>" + readLine in_VectorLine							
						)					
						
						if xPos != undefined and yPos != undefined and zPos != undefined do (
							pointExists = getnodebyname (lineNum as string) exact:true ignoreCase:false
							if pointExists != undefined do (delete pointExists)	
							
							fileName = getFileName(in_name)
							
							pointName = fileName + " VectAtLine " + (lineNum as string) 
							newPoint = point size: 1.0 pos:[xPos,yPos,zPos] name:pointName
							setUserProp newPoint "isVar" false
							setUserProp newPoint "StartCode" (vectorStart + " <<")
							setUserProp newPoint "EndCode" vectorEnd
							setUserProp newPoint "lineNumber" (lineNum as string) 
							setUserProp newPoint "fromFile" fileName
							vectorsLayer.addNode newPoint
						)
					)									
					if eof in_file do (bAllCreated = true)
				)
			)
			
			close in_file
		)
	)
)

--Allows designers to export the code for selected trigger boxes from max to a text file--
rollout TriggerBoxExporter "Script Exporter" (
	label lab3 "Export code for selected objects to an external text file."
	button btnSetFile "Export to File" 
	across: 2
	checkbox outLineNumb "Output Line Number and File Name" checked:false height:25
	group "Types to Export:" (
	checkbox outTriggerBox "Trigger Boxes" checked:true
	across: 4
	checkbox outTetherBox "Tether Boxes" checked:true
	checkbox outPedSpawn "Ped Spawn Points" checked:true
	checkbox outVector "Vector Points" checked:true
	checkbox outDoor "Doors" checked:false
	)
			
	fn ExportTriggerToScript = (
		out_name = GetSaveFileName types: "Text(*.txt)|"
		if out_name != undefined do (
			if matchPattern out_name pattern:"*.sc" ignoreCase:false or matchPattern out_name pattern:"*.sch" ignoreCase:false  then (
				messageBox "Can not export to script files! You will destroy them!" title: "Error: Cannot export to .sc or .sch" beep: false
				ExportTriggerToScript()
			)	else if out_name != undefined do (
				out_file = createfile out_name
				if outTriggerBox.checked == true then 
				(
					for obj in selection do
					(
						if classOf obj == Box or classOf obj == TriggerBox then (
							
							temp = obj
							temp.position.x = roundFloat temp.position.x 
							temp.position.y = roundFloat temp.position.y 
							temp.position.z = roundFloat temp.position.z
							temp.width = roundFloat temp.width
							temp.length = roundFloat temp.length
							temp.height = roundFloat temp.height
							temp.rotation.z_rotation = roundFloat temp.rotation.z_rotation
							
							dispString = obj.name 
							if getUserProp obj "tbName" != undefined then(
								strName = getUserProp obj "tbName"
							)else(
								strName = getUserPropBuffer obj
							)
							
							if getUserProp obj "lineNumber" != undefined and outLineNumb.checked == true then(
								lineNum = "   //from line " + ((getUserProp obj "lineNumber") as string)
							)else(
								lineNum = " "
							)
							
							if getUserProp obj "fromFile" != undefined  and outLineNumb.checked == true then(
								fileName = " in " + (getUserProp obj "fromFile")
							)else(
								fileName = " "
							)
							
							strCenter = "(<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>)"
							strOtherParams = (temp.width as string)  + ", " + (temp.length as string)  + ", " + (temp.height as string)
							strRotation = "(<<" + (temp.rotation.x_rotation as string) + ", " + (temp.rotation.y_rotation as string) + ", " + (temp.rotation.z_rotation as string)  + ">>)"
							
							if getUserProp obj "behaveVolume" != undefined then(
								strOutput = "P_CreateForcedBehaviourVolume(" + dispString + "," + strName + ", " + strCenter + ", " + strOtherParams + ", " + strRotation + ")" +  lineNum + fileName
							) else (
								strOutput = "P_CreateTriggerBox(" + strName + "," + dispString + ", " + strCenter + ", " + strOtherParams + ", " + strRotation + ")" +  lineNum + fileName
							)
							
							format  strOutput to: out_file
							format "\n" to: out_file					
						)
					)
				)
			)
			
			--Output Tehter Box code to file
			if outTetherBox.checked == true then 
			(
				for obj in selection do
				(
					if classOf obj == TetherBox then (
						
						temp = obj
						temp.position.x = roundFloat temp.position.x 
						temp.position.y = roundFloat temp.position.y 
						temp.position.z = roundFloat temp.position.z
						temp.width = roundFloat temp.width
						temp.length = roundFloat temp.length
						temp.height = roundFloat temp.height
						temp.rotation.z_rotation = roundFloat temp.rotation.z_rotation
						dispString = obj.name 
						if getUserProp obj "tbName" != undefined then(
							strName = getUserProp obj "tbName"
						)else(
							strName = getUserPropBuffer obj
						)
						
						if getUserProp obj "lineNumber" != undefined   and outLineNumb.checked == true then(
							lineNum = "   //from line " + ((getUserProp obj "lineNumber") as string)
						)else(
							lineNum = " "
						)
						
						if getUserProp obj "fromFile" != undefined   and outLineNumb.checked == true then(
							fileName = " in " + (getUserProp obj "fromFile")
						)else(
							fileName = " "
						)
						
						strCenter = "(<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>)"
						strOtherParams = (temp.width as string)  + ", " + (temp.length as string)  + ", " + (temp.height as string)
						strRotation = "(<<" + (temp.rotation.x_rotation as string) + ", " + (temp.rotation.y_rotation as string) + ", " + (temp.rotation.z_rotation as string)  + ">>)"

						strOutput = "P_CreateTetherBox(" + strName + ", " + dispString + ", " + strCenter + ", " + strOtherParams + ", " + strRotation + ")" + lineNum + fileName
									
						format  strOutput to: out_file
						format "\n" to: out_file					
					)
				)
			)
			
			--Output P_CreatePedStruct code to file
			if outPedSpawn.checked == true then 
			(
				for obj in selection do
				(
					if classOf obj == gtaSpawnPoint and outPedSpawn.checked == true then
					(
						temp = obj
						temp.position.x = roundFloat temp.position.x 
						temp.position.y = roundFloat temp.position.y 
						temp.position.z = roundFloat temp.position.z
						temp.rotation.z_rotation = roundFloat temp.rotation.z_rotation
						
						if getUserProp obj "lineNumber" != undefined and outLineNumb.checked == true then(
							lineNum = "   //from line " + ((getUserProp obj "lineNumber") as string)
						)else(
							lineNum = " "
						)
						
						if getUserProp obj "fromFile" != undefined  and outLineNumb.checked == true then(
							fileName = " in " + (getUserProp obj "fromFile")
						)else(
							fileName = " "
						)
						
						strName = obj.name 
						if getUserProp temp "EndCode" != undefined then(
							strOtherParams = getUserProp obj "EndCode"
						)else(
							strOtherParams = getUserPropBuffer obj
						)
						strCenter = "<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>"
						if getUserProp temp "varRot" != undefined then (
							strRotation = ""
						) else (
							strRotation = (temp.rotation.z_rotation as string) + ", "
						)
						strOutput = "P_CreatePedStruct(" + strName + ", " + strCenter + ", " + strRotation + strOtherParams + lineNum + fileName
									
						format  strOutput to: out_file
						format "\n" to: out_file
					)
				)
			)
			
			--Output Vector values to file
			if outVector.checked == true then 
			(
				for obj in selection do
				(
					if classOf obj == point then (
						temp = obj
						temp.position.x = roundFloat temp.position.x 
						temp.position.y = roundFloat temp.position.y 
						temp.position.z = roundFloat temp.position.z
						
						if getUserProp obj "lineNumber" != undefined and outLineNumb.checked == true then(
							lineNum = "   //from line " + ((getUserProp obj "lineNumber") as string)
						)else(
							lineNum = " "
						)
						
						if getUserProp obj "fromFile" != undefined  and outLineNumb.checked == true then(
							fileName = " in " + (getUserProp obj "fromFile")
						)else(
							fileName = " "
						)
						
						if getUserProp temp "isVar" == undefined then (									
							strName = obj.name 
							strCenter = "<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>" + lineNum + fileName
							strOutput = "VECTOR " + strName + "= " + strCenter
						) else (
							strStart = getUserProp temp "StartCode"
							strEnd = getUserProp temp "EndCode"
							strOutput = strStart + (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string) +strEnd + lineNum + fileName
						)
									
						format  strOutput to: out_file
						format "\n" to: out_file	
					)
				)
			)
			
			if outDoor.checked == true then 
			(				
				for obj in selection do
				(
					if IsObjectDoor obj do(
						temp = obj
							
						dsName = getUserProp obj "dsName"
			
						strOutput = "DOOR_STRUCT " + dsName
									
						format  strOutput to: out_file
						format "\n" to: out_file
					)
					
				)
				format "\n" to: out_file
				for obj in selection do
				(
					if IsObjectDoor obj do(
						temp = obj
						temp.position.x = roundFloatThreePoints temp.position.x 
						temp.position.y = roundFloatThreePoints temp.position.y 
						temp.position.z = roundFloatThreePoints temp.position.z
						temp.rotation.z_rotation = roundFloatThreePoints temp.rotation.z_rotation
						
						modelName = temp.name 
						dsName = getUserProp obj "dsName"

						strCenter = "(<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>)"
						strRotation = "(<<" + (temp.rotation.x_rotation as string) + ", " + (temp.rotation.y_rotation as string) + ", " + (temp.rotation.z_rotation as string)  + ">>)"
						
						strOutput = "P_CreateDoorStruct(" + dsName + ", " + modelName + ", " + strCenter + ", " + strRotation + ")"
						strOutput2 = " "
						if getUserProp obj "blockedAtStart" == true do (
							strOutput2 = "P_SetDoorLocked(" + dsName + ", TRUE) \n"
						)
						
						if getUserProp obj "OneWay" == "Positive" then (
							strOutput2 = "P_SetDoorMinMaxLimit(" + dsName + ", 0, 100)\n"
						) else if getUserProp obj "OneWay" =="Negative" then(
							strOutput2 = "P_SetDoorMinMaxLimit(" + dsName + ", -100, 0)\n"
						)
									
						format  strOutput to: out_file
						format "\n" to: out_file
						format  strOutput2 to: out_file
						format "\n" to: out_file					
					
					)
				)				
			)
			
			
		close out_file
		edit out_name	
		)			
	)

	on btnSetFile pressed do
	(
		ExportTriggerToScript()
	)
	
)

--Displays the line of code for the currently selected object
rollout TriggerHelper2 "Object Helper" (

	edittext tbTrigParams width:460 align:#left
	label msgBox "Select an object." width:400 height:20 align:#left offset:[0, 10]
	checkbox outCode "Output full Code" checked:true
	timer tmr_time interval:250
	local bCheckChanged = false
	--button btnResetValues "Get Values" width:100 align:#right
	
	local OldSelectionName = ""
	
	fn clearFields = (
		
		tbTrigParams.text = ""
		OldSelectionName = ""
	)
	
	fn updateFields = (
		
		selset = selection as array
		if selset.count != 1 then (
			
			msgBox.Caption = "Select a single object"
			--lblObjectName.Caption = "No box selected"
			clearFields()
			
		) else (
			
			obj = selection[1]
			if OldSelectionName != obj.name or bCheckChanged do (
				
				if classOf obj == TriggerBox or classOf obj == Box then (
					
					temp = obj
					
					if getUserProp temp "lineNumber" != undefined then (			
						lineNum = getUserProp temp "lineNumber"
						msgBox.Caption =  "Trigger Box Selected. From line " + (lineNum as string) + " in " + getUserProp temp "fromFile"
					) else (
						msgBox.Caption =  "Trigger Box Selected."
					)
					
					temp.position.x = roundFloat temp.position.x 
					temp.position.y = roundFloat temp.position.y 
					temp.position.z = roundFloat temp.position.z
					temp.width = roundFloat temp.width
					temp.length = roundFloat temp.length
					temp.height = roundFloat temp.height
					temp.rotation.z_rotation = roundFloat temp.rotation.z_rotation
					 
					dispString = obj.name 
						if getUserProp obj "tbName" != undefined then(
							strName = getUserProp obj "tbName"
						)else(
							strName = getUserPropBuffer obj
						)
						
						if getUserProp obj "lineNumber" != undefined then(
							lineNum = ((getUserProp obj "lineNumber") as string)
						)else(
							lineNum = " "
						)
						strCenter = "(<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>)"
						strOtherParams = (temp.width as string)  + ", " + (temp.length as string)  + ", " + (temp.height as string)
						strRotation = "(<<" + (temp.rotation.x_rotation as string) + ", " + (temp.rotation.y_rotation as string) + ", " + (temp.rotation.z_rotation as string)  + ">>)"
					
					if outCode.checked == true then (
						if getUserProp obj "behaveVolume" != undefined then(
							strOutput = "P_CreateForcedBehaviourVolume(" + dispString + ", " + strName + ", " + strCenter + ", " + strOtherParams + ", " + strRotation + ")"
						) else (
							strOutput = "P_CreateTriggerBox(" + strName + ", " + dispString + ", " + strCenter + ", " + strOtherParams + ", " + strRotation + ")"
						)
					) else (
						if getUserProp obj "behaveVolume" != undefined then(
							strOutput =  strName + ", " + strCenter + ", " + strOtherParams + ", " + strRotation
						) else (
							strOutput =  "\"" + dispString + "\", " + strCenter + ", " + strOtherParams + ", " + strRotation
						)
					)
					--lblObjectName.Caption = obj.name
					tbTrigParams.text = strOutput
					bCheckChanged = false
					
					
				) else if classOf obj == gtaSpawnPoint then (
				
					temp = obj
					
					if getUserProp temp "fromFile" != undefined then (			
						lineNum = getUserProp temp "lineNumber"
						msgBox.Caption = "Ped Spawn Selected. From line " + (lineNum as string) + " in " + getUserProp temp "fromFile"
					) else (
						msgBox.Caption =  "Ped Spawn Selected."
					)
					
					temp.position.x = roundFloat temp.position.x 
					temp.position.y = roundFloat temp.position.y 
					temp.position.z = roundFloat temp.position.z
					temp.rotation.z_rotation = roundFloat temp.rotation.z_rotation
					
					strName = obj.name 
					if getUserProp temp "EndCode" != undefined then(
						strOtherParams = getUserProp temp "EndCode"
					)else(
						strOtherParams = getUserPropBuffer obj
					)
					strCenter = "<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>"
					if getUserProp temp "varRot" != undefined then (
						strRotation = ""
					) else (
						strRotation = (temp.rotation.z_rotation as string) + ", "
					)
					
					if outCode.checked == true then (
						strOutput = "P_CreatePedStruct(" + strName + ", " + strCenter + ", " + strRotation + strOtherParams
					) else (
						strOutput =  strName + ", " + strCenter + ", " + strRotation + ", " + strOtherParams
					)
				
					tbTrigParams.text = strOutput
					bCheckChanged = false
					
				) else if classOf obj == TetherBox then (
				
					temp = obj
					
					if getUserProp temp "lineNumber" != undefined then (			
						lineNum = getUserProp temp "lineNumber"
						msgBox.Caption = "Tether Box Selected. From line " + (lineNum as string) + " in " + getUserProp temp "fromFile"
					) else (
						msgBox.Caption = "Tether Box Selected."
					)
					
					temp.position.x = roundFloat temp.position.x 
					temp.position.y = roundFloat temp.position.y 
					temp.position.z = roundFloat temp.position.z
					temp.width = roundFloat temp.width
					temp.length = roundFloat temp.length
					temp.height = roundFloat temp.height
					temp.rotation.z_rotation = roundFloat temp.rotation.z_rotation
					 
					dispString = obj.name 
						if getUserProp obj "tbName" != undefined then(
							strName = getUserProp obj "tbName"
						)else(
							strName = getUserPropBuffer obj
						)
						
						if getUserProp obj "lineNumber" != undefined then(
							lineNum = ((getUserProp obj "lineNumber") as string)
						)else(
							lineNum = " "
						)
						strCenter = "(<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>)"
						strOtherParams = (temp.width as string)  + ", " + (temp.length as string)  + ", " + (temp.height as string)
						strRotation = "(<<" + (temp.rotation.x_rotation as string) + ", " + (temp.rotation.y_rotation as string) + ", " + (temp.rotation.z_rotation as string)  + ">>)"
						strOutput = "P_CreateTriggerBox(" + strName + "," + dispString + ", " + strCenter + ", " + strOtherParams + ", " + strRotation + ")"
						
					if outCode.checked == true then (
						strOutput = "P_CreateTetherBox(" + strName + "," + dispString + ", " + strCenter + ", " + strOtherParams + ", " + strRotation + ")"
					) else (
						strOutput =  "\"" + dispString + "\", " + strCenter + ", " + strOtherParams + ", " + strRotation
					)
				
					tbTrigParams.text = strOutput
					bCheckChanged = false
				
				) else if classOf obj == Point then (
					
					temp = obj
					temp.position.x = roundFloat temp.position.x 
					temp.position.y = roundFloat temp.position.y 
					temp.position.z = roundFloat temp.position.z
					
					if getUserProp temp "lineNumber" != undefined then (			
						lineNum = getUserProp temp "lineNumber"
						msgBox.Caption = "Vector Selected. From line " + (lineNum as string) + " in " + getUserProp temp "fromFile"
					) else (
						msgBox.Caption = "Vector Selected."
					)
					
					if getUserProp temp "isVar" == undefined then (									
						strName = obj.name 
						strCenter = "<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>"
						strOutput = "VECTOR " + strName + "= " + strCenter
						if outCode.checked == true then (
							strOutput = "VECTOR " + strName + " = " + strCenter
						) else (
							strOutput =  strCenter 
						)
					) else (
						strStart = getUserProp temp "StartCode"
						strEnd = getUserProp temp "EndCode"
						strCenter = "<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>"
						strWithCode = strStart + (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string) +strEnd
						if outCode.checked == true then (
							strOutput = strWithCode
						) else (
							strOutput =  strCenter 
						)
					)
					
					
					tbTrigParams.text = strOutput
					bCheckChanged = false
					
				) else (
					
					
					temp = obj

					msgBox.Caption = "Unsupported object type selected"

					
					temp.position.x = roundFloat temp.position.x 
					temp.position.y = roundFloat temp.position.y 
					temp.position.z = roundFloat temp.position.z
					temp.rotation.x_rotation = roundFloat temp.rotation.x_rotation
					temp.rotation.y_rotation = roundFloat temp.rotation.y_rotation
					temp.rotation.z_rotation = roundFloat temp.rotation.z_rotation
					
					strName = obj.name 
					if getUserProp temp "EndCode" != undefined then(
						strOtherParams = getUserProp temp "EndCode"
					)else(
						strOtherParams = getUserPropBuffer obj
					)
					strCenter = "<<" +  (temp.position.x as string) + ", " + (temp.position.y as string) + ", " + (temp.position.z as string)  + ">>"
					if getUserProp temp "varRot" != undefined then (
						strRotation = ""
					) else (
						strRotation = "<<" +  (temp.rotation.x_rotation as string) + ", " + (temp.rotation.y_rotation as string) + ", " + (temp.rotation.z_rotation as string)  + ">>"
						
						--strRotation = (temp.rotation.z_rotation as string)
					)
					
					if outCode.checked == true then (
						strOutput = strName + ", " + strCenter + ", " + strRotation
					) else (
						strOutput =  strCenter + ", " + strRotation
					)
				
					tbTrigParams.text = strOutput
					bCheckChanged = false
					
				)
				OldSelectionName = obj.name
			)
		)
	)
	
	on btnResetValues pressed do (
		updateFields()
	)

	on tmr_time tick do (
		updateFields()
	)
	
	on outCode changed state do (
		bCheckChanged = true
		updateFields()
	)
)

rollout ObjectHelper "Object Helper" (

	label lblObject "Object Name:" width:200 height:25 align:#left offset:[0, 2] across:2 style_sunkenedge:false
	label lblObjectName width:390 height:17 offset:[-160, 0] align:#left style_sunkenedge:true color:blue
	edittext tbPosition "Position:" width:307 align:#right
	edittext tbRotation "Rotation:" width:310 align:#right
	label msgBox "Select an object." width:200 height:20 align:#left offset:[0, 10]
	timer tmr_time interval:250
	
	local OldSelectionName = ""
	
	fn updateFields = (
		
		selset = selection as array
		if selset.count != 1 then (
			
			msgBox.Caption = "Select one and one object only."
			lblObjectName.Caption = "No object selected"
			tbPosition.text = ""
			tbRotation.text = ""
			OldSelectionName = ""
			
		) else (
			
			msgBox.Caption = "Object selected."
			
			obj = selection[1]
			if OldSelectionName != obj.name do (
				
				pointA = point3 obj.position.x obj.position.y obj.position.z
				roundPoint pointA
				
				pointB = point3 obj.rotation.x_rotation obj.rotation.y_rotation obj.rotation.z_rotation
				roundPoint pointB
				
				strPos = "<<" +  (pointA.x as string) + ", " + (pointA.y as string) + ", " + (pointA.z as string)  + ">>"
				strRot = "<<" +  (pointB.x as string) + ", " + (pointB.y as string) + ", " + (pointB.z as string)  + ">>"
				OldSelectionName = obj.name
				
				lblObjectName.Caption = obj.name
				tbPosition.text = strPos
				tbRotation.text = strRot
			)
		)
	)
	
	fn test = (
		local params = callbacks.notificationParam()
		print "test"
	)
	on ObjectHelper open do (
		--callbacks.addscript #postNodeGeneralPropChanged "ObjectHelper.updateFields()" id:#ObjectHelperUpdate true
		callbacks.addscript #postNodeGeneralPropChanged "ObjectHelper.test()" id:#ObjectHelperUpdate true
	)
	
	on ObjectHelper close do (
		callbacks.removeScripts id:#ObjectHelperUpdate
	)
	
	on btnResetValues pressed do (
		updateFields()
	)
	
	on tmr_time tick do (
		updateFields()
	)
	
)

rollout TriggerHelper "Trigger Helper" (

	label lblObject "Box Name:" width:100 height:25 align:#left offset:[0, 2] across:2 style_sunkenedge:false
	label lblObjectName width:390 height:17 offset:[-160, 0] align:#left style_sunkenedge:true color:blue
	label lblNonRotateTrig "Non rotated trigger" align:#left 
	edittext tbTrigPoint "Points:" width:311 align:#right
	label lblRotateTrig "Rotated trigger" align:#left
	edittext tbRotatedPoint "Points:" width:312 align:#right
	edittext tbRotatedWidth "Width:" width:312 align:#right
	label msgBox "Select an object." width:200 height:20 align:#left offset:[0, 10]
	timer tmr_time interval:250
	--button btnResetValues "Get Values" width:100 align:#right
	
	local OldSelectionName = ""
	
	fn clearFields = (
		
		tbTrigPoint.text = ""
		tbRotatedPoint.text = ""
		tbRotatedWidth.text = ""
		OldSelectionName = ""
	)
	
	fn updateFields = (
		
		selset = selection as array
		if selset.count != 1 then (
			
			msgBox.Caption = "Select a single box"
			lblObjectName.Caption = "No box selected"
			clearFields()
			
		) else (
			
			obj = selection[1]
			if OldSelectionName != obj.name do (
				
				if classOf obj == Box then (
					
					msgBox.Caption = "Box Selected."
					
					pointA = point3 (obj.width / 2) (obj.length / 2) (0.0)
					pointA = pointA * obj.transform
					roundPoint pointA
					
					pointB = point3 -(obj.width / 2) -(obj.length / 2) (obj.height)
					pointB = pointB * obj.transform
					roundPoint pointB
					
					strPointA = "<<" +  (pointA.x as string) + ", " + (pointA.y as string) + ", " + (pointA.z as string)  + ">>"
					strPointB = "<<" +  (pointB.x as string) + ", " + (pointB.y as string) + ", " + (pointB.z as string)  + ">>"
					
					rPointA = point3 (0.0) (obj.length / 2) (0.0)
					rPointA = rPointA * obj.transform
					roundPoint rPointA
					
					rPointB = point3 (0.0) -(obj.length / 2)  (obj.height)
					rPointB = rPointB * obj.transform
					roundPoint rPointB
					
					strRPointA = "<<" +  (rPointA.x as string) + ", " + (rPointA.y as string) + ", " + (rPointA.z as string)  + ">>"
					strRPointB = "<<" +  (rPointB.x as string) + ", " + (rPointB.y as string) + ", " + (rPointB.z as string)  + ">>"
					
					strRWidth = obj.width as string
					
					lblObjectName.Caption = obj.name
					tbTrigPoint.text = strPointA + ", " + strPointB
					tbRotatedPoint.text = strRPointA + ", " + strRPointB
					tbRotatedWidth.text = strRWidth
				) else (
					
					msgBox.Caption = "This object is not a box."
					lblObjectName.Caption = "No box selected"
					clearFields()
				)
				OldSelectionName = obj.name
			)
		)
	)
	
	on btnResetValues pressed do (
		updateFields()
	)

	on tmr_time tick do (
		updateFields()
	)
)

try CloseRolloutFloater RSVScriptHelper catch()
RSVScriptHelper= newRolloutFloater "Rockstar Script Helper" 500 370 730 100 
addRollout TriggerBoxCreator RSVScriptHelper --rolledup:true
addRollout TriggerBoxExporter RSVScriptHelper --rolledup:true
addRollout TriggerHelper2 RSVScriptHelper --rolledup:true
--addRollout DoorGravWellPlacer RSVScriptHelper --rolledup:true
--addRollout CleanScene RSVScriptHelper 
--addRollout ObjectHelper RSVScriptHelper --rolledup:true
--addRollout TriggerHelper RSVScriptHelper rolledup:true