escapeEnable = true

filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()
theProjectConfig = RsConfigGetProjBinConfigDir()

-- filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_North\\character\\Includes\\FN_Rigging.ms")	
filein (theWildWest + "script/3dsMax/_config_files/Wildwest_header.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_Rigging.ms")

filein (RsConfigGetWildWestDir() + "script/3dsMax/_common_functions/FN_RSTA_string.ms")

--formatStringVal = false --used to control if debug--format fires

global missingDriverObjects = #() --used to store missing objects required in the expressions
global exprXmlFile = undefined -- used to store the name of the file the expressions will be saved to
global expressionObjects = #() --used to store which objects are epression driven
global ancilliaryLookAtNodes = #() --used to store look at targets / up vector nodes
global caDriverObjects = #()
global final_expressionData = #()--used to store all expression data
global final_springData = #()--used to store all spring data
global final_lookAtData = #() --used to store all lookAtData
global final_customAttrData = #() --used to store all custom attribute info
global controllersToZero = #() --used to store all expression controllers. We use this to zero their weights on export and then set back to 100%

global invalidScalarTargets = #()

global gOverRideRootFind = undefined
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------



fn RSTA_makeControllerNoneInstanced obj cont = 
(
	/**
	wILL ENSURE THAN NOINE OF THE CONTROLLERS ARE INSTANCED
	**/
	--first off get all the instances of this controller
	--<DWORD>InstanceMgr.GetInstances <node>source <&node array>instances  
-- 	InstanceMgr.GetInstances (exprForMaxObject cont) &instances
-- 	InstanceMgr.GetInstances obj &instances

-- 	for i in instances do
-- 	(
-- 		if (InstanceMgr.CanMakeControllersUnique obj i) == true then 
		if (InstanceMgr.CanMakeControllersUnique obj cont) == true then 
		(
			format ("Attempting to make "+obj.name+" controller "+(cont as string)+" none instanced.\n")
			w = InstanceMgr.MakeControllersUnique obj i #individual
-- 			print w
		)
-- 	)
	
	--if we have any instances then we will make unique
-- 	if instances.count > 0 do 
-- 	(		
-- 		MakeControllersUnique instances 
-- 	)
	
	--tried thie following but doesnt de-instance :(
-- 	cont = copy cont
)

fn RSTA_traverseThreeLatFacialGuiForTextObjects startingObj arrayToReturn = 
(
	if startingobj.parent != undefined then
	(
		appendIfUnique arrayToReturn startingObj.parent 
		RSTA_traverseThreeLatFacialGuiForTextObjects startingObj.parent arrayToReturn
	)
	else
	(
-- 			RSTA_traverseFacialGui startingObj.parent arrayToReturn 1
		--now we need to go down through all children
		
		--format ("Gui Master node: "+startingObj.name+"\n")
-- 		arrayToReturn = RSTA_getAllChildren startingObj arr:arrayToReturn#() 
		arrayToReturn = RSTA_getAllChildren startingObj arr:arrayToReturn#() 
	)
	
	
	for m = arrayToReturn.count to 1 by -1 do 
	(
		--THIS IS A HUGE HACK FOR THE TEXT NODES ON 3L RIGS
		--format ("arrayToReturn["+(m as string)+"]: "+(arrayToReturn[m] as string)+"\n")
		obj = arrayToReturn[m]
		
		if obj != undefined then
		(
			objName = obj.name
			objNameLength = objName.count
			
			if objNameLength > 4 do 
			(
				if (substring obj.name (objNameLength - 3) -1) != "TEXT" do
				(
					deleteItem arrayToReturn m
				)
			)
		)
		else
		(
			deleteItem arrayToReturn m
		)
	)
	return arrayToReturn 	
)	

fn RSTA_exportExpressionRigToFatXML boneObjectArray xmlFileName =
(
 /* get all of our properties and methods*/
		
-- 	first off we'll see if the xmlFile exists and delete if it does
	exists = doesFileExist xmlFileName
	if exists == true do 
	(
		format ("Deleting old "+xmlFileName+"\n")
		deleteFile xmlFileName
	)
		fn fixScientificNotation strVal = 
		(
			newStrVal = strVal as string
			
			foundE = findString newStrVal "e"
			
			if foundE != undefined do 
			(
				strVal = 0.0
			)
			
			return strVal
		)
	
		/*build a format class so we indent out output. makes it readable */
		local xmlFormatter = dotnetobject "System.Xml.XmlWriterSettings"
		xmlFormatter.IndentChars = "\t"
		xmlFormatter.Indent = true
	 
		/*Instantiate our xml writer class */
		local XMLWriter = dotnetclass "System.Xml.XmlWriter"
		
		XMLWriter = XMLWriter.Create xmlFileName xmlFormatter
	 
		/*write the start of our document*/
		XmlWriter.WriteStartDocument()

		XmlWriter.WriteStartElement("scene") --start scene objects
		(
			XmlWriter.WriteAttributeString "version" ("DUNNOHOWTOGENTHIS" as string)
			XmlWriter.WriteAttributeString "filename"  (maxFilePath + maxFileName)
			XmlWriter.WriteAttributeString "timestamp"  (localTime)	
			XmlWriter.WriteAttributeString "user"  (RsUserGetUserName())	

			XmlWriter.WriteStartElement("skeletonobjects") --start skelton objects
			(
				for bd = 1 to boneObjectArray.count do 
				(
					local boneObject = boneObjectArray[bd]
					
					--format ("bd: "+(bd as string)+" boneObjectArray["+(bd as string)+"]: "+(boneObjectArray[bd] as string)+"\n")
					
					XmlWriter.WriteStartElement("object") --start object
					(
						guid = genGuid()
						guidLength = guid.count
						--need to strip off the {} 
						guid = (substring guid 2 (guidLength - 2))
					
						XmlWriter.WriteAttributeString "guid" (guid)
						local boneId = ((atHash16U boneObject.name) as string)
						--the hashes always get a L on the end so we need to strip that off
						local boneIdLength = boneId.count
						local boneId = substring boneId 1 (boneIdLength - 1)
						boneIdLength = undefined 						
						XmlWriter.WriteAttributeString "id" (boneId)
						XmlWriter.WriteAttributeString "name"  (boneObject.name)

						local classStr = undefined
						local superClassStr = undefined
					
						knownObjUdp = getUserProp boneObject "knownObjectType"
						
--******************************************************************************************************************************************
--should probably setup a knownobjecttype data file so we can just add to then iterate through
--******************************************************************************************************************************************
						
						if knownObjUdp != undefined then 
						(
							if knownObjUdp == "joystick" do
							(
								classStr = "joystick"
								superClassStr = "joystick"
							)
							if knownObjUdp == "joystickText" do
							(
								classStr = "joystickText"
								superClassStr = "joystickText"
							)
							if knownObjUdp == "joystickSurround" do
							(
								classStr = "joystickSurround"
								superClassStr = "joystickSurround"
							)					
						)
						else
						(
							if classOf boneObject == BoneGeometry do
							(
								classStr = "BoneGeometry"
								superClassStr = "skeleton"
							)
							
							if classOf boneObject == Dummy do
							(
								classStr = "Dummy"
								superClassStr = "Dummy"							
							)
							
							if classOf boneObject == Point do
							(
								classStr = "Point"
								superClassStr = "Point"							
							)
							
							if classOf boneObject == Editable_Poly do
							(
								classStr = "Editable_Poly"
								superClassStr = "GeometryClass"							
							)

							if (boneObject.baseObject as string) == "Bone" do
							(
								classStr = "BoneGeometry"
								superClassStr = "skeleton"								
							)
							
							if (boneObject.baseObject as string) == "text" do
							(
								classStr = "text"
								superClassStr = "shape"								
							)							
						)
					
						XmlWriter.WriteAttributeString "class"  (classStr as string)
						XmlWriter.WriteAttributeString "superclass"  (superClassStr as string)
					
						--THE TRAHSFORM SECTION ALL MAKE USE OF FORMATTED PRINT
						--AS THIS HAS 2 BENEFITS - FIRST IS WE DONT GET SCIENTIFIC NOTATION VALUES
						--SECONDLY WE CAN FORCE THE NUMBER OF DECIMAL PLACE TO OUTPUT VIA THE '.6f'
						XmlWriter.WriteStartElement("transform")
						(
							XmlWriter.WriteStartElement("offset")
							(
								XmlWriter.WriteAttributeString "x" (formattedPrint (in coordsys parent boneObject.position[1]) format:".6f")
								XmlWriter.WriteAttributeString "y" (formattedPrint (in coordsys parent boneObject.position[2]) format:".6f")
								XmlWriter.WriteAttributeString "z" (formattedPrint (in coordsys parent boneObject.position[3]) format:".6f")
-- 								XmlWriter.WriteAttributeString "x" (formattedPrint (in coordsys world boneObject.position[1]) format:".6f")
-- 								XmlWriter.WriteAttributeString "y" (formattedPrint (in coordsys world boneObject.position[2]) format:".6f")
-- 								XmlWriter.WriteAttributeString "z" (formattedPrint (in coordsys world boneObject.position[3]) format:".6f")								
							)
							XmlWriter.WriteEndElement() --end offset
							XmlWriter.WriteStartElement("euler")
							(
-- 								boneRot = (in coordsys parent boneObject.rotation as eulerAngles)
								boneRot = (in coordsys world boneObject.rotation as eulerAngles)
																
								XmlWriter.WriteAttributeString "x" (formattedPrint (degToRad(boneRot.x)) format:".6f")
								XmlWriter.WriteAttributeString "y" (formattedPrint (degToRad(boneRot.y)) format:".6f")
								XmlWriter.WriteAttributeString "z" (formattedPrint (degToRad(boneRot.z)) format:".6f")
							)
							XmlWriter.WriteEndElement() --end offset
							XmlWriter.WriteStartElement("orient")
							(
								--THESE ARE APPARENTLY NO LONGER NEEDED SO WE CAN JUST SET TO 0.0
								XmlWriter.WriteAttributeString "x" (formattedPrint (0.0) format:".6f")
								XmlWriter.WriteAttributeString "y" (formattedPrint (0.0) format:".6f")
								XmlWriter.WriteAttributeString "z" (formattedPrint (0.0) format:".6f")
							)
							XmlWriter.WriteEndElement() --end offset
							XmlWriter.WriteStartElement("sorient")
							(
								--THESE ARE APPARENTLY NO LONGER NEEDED SO WE CAN JUST SET TO 0.0
								XmlWriter.WriteAttributeString "x" (formattedPrint (0.0) format:".6f")
								XmlWriter.WriteAttributeString "y" (formattedPrint (0.0) format:".6f")
								XmlWriter.WriteAttributeString "z" (formattedPrint (0.0) format:".6f")
							)
							XmlWriter.WriteEndElement() --end offset
							
							XmlWriter.WriteStartElement("scale")
							(
								--THESE ARE APPARENTLY NO LONGER NEEDED SO WE CAN JUST SET TO 0.0
								XmlWriter.WriteAttributeString "x" (formattedPrint (in coordsys world boneObject.scale[1]) format:".6f")
								XmlWriter.WriteAttributeString "y" (formattedPrint (in coordsys world boneObject.scale[2]) format:".6f")
								XmlWriter.WriteAttributeString "z" (formattedPrint (in coordsys world boneObject.scale[3]) format:".6f")
								
								--GOING TO TRY AND SET TO PARENT TO GET AROUND JOYSTICK ISSUES. THINK THIS MAY CAUSE PROBLEMS HOWEVER
-- 								XmlWriter.WriteAttributeString "x" (formattedPrint (in coordsys parent boneObject.scale[1]) format:".6f")
-- 								XmlWriter.WriteAttributeString "y" (formattedPrint (in coordsys parent boneObject.scale[2]) format:".6f")
-- 								XmlWriter.WriteAttributeString "z" (formattedPrint (in coordsys parent boneObject.scale[3]) format:".6f")								
							)
							XmlWriter.WriteEndElement() --end offset							
						)
						XmlWriter.WriteEndElement() --end transform
						
						XmlWriter.WriteStartElement("degreesoffreedom") --start degreesoffreedom
						(
							local tfLockFlags = getTransformLockFlags boneObject
							
							local tfFlagsArray = #(
								false, --tx
								false, --ty
								false, --tz
								false, --rx
								false, --ry
								false, --rz
								false, --sx
								false, --sy
								false --sz
								)
							for i in tfLockFLags do 
							(
								for tf = 1 to tfFlagsArray.count do 
								(
									if i == tf then 
									(
										tfFlagsArray[tf] = true
									)
								)
							)							
							
							XmlWriter.WriteStartElement("translation")
							(
								XmlWriter.WriteAttributeString "x" (tfFlagsArray[1] as string)
								XmlWriter.WriteAttributeString "y" (tfFlagsArray[2] as string)
								XmlWriter.WriteAttributeString "z" (tfFlagsArray[3] as string)
							)
							XmlWriter.WriteEndElement() --end translation							
							XmlWriter.WriteStartElement("rotation")
							(
								XmlWriter.WriteAttributeString "x" (tfFlagsArray[4] as string)
								XmlWriter.WriteAttributeString "y" (tfFlagsArray[5] as string)
								XmlWriter.WriteAttributeString "z" (tfFlagsArray[6] as string)
							)
							XmlWriter.WriteEndElement() --end rotation
							XmlWriter.WriteStartElement("scale")
							(
								XmlWriter.WriteAttributeString "x" (tfFlagsArray[7] as string)
								XmlWriter.WriteAttributeString "y" (tfFlagsArray[8] as string)
								XmlWriter.WriteAttributeString "z" (tfFlagsArray[9] as string)
							)
							XmlWriter.WriteEndElement() --end scale
						)
						XmlWriter.WriteEndElement() --end degreesoffreedom
						
						XmlWriter.WriteStartElement("attributes") --start attributes
						(
							XmlWriter.WriteStartElement("userDefinedProperties") --start udpProperties
							(
								udp = getUserPropBuffer boneObject
								
								udpData = RSTA_parseUDP boneObject
								
-- 								for udC = 1 to udpData[1].count do 
-- 								(
-- 									XmlWriter.WriteAttributeString "udpProperty" (udpData[1][udc] as string)
-- 									XmlWriter.WriteAttributeString "udpValue" (udpData[2][udc] as string)
-- 								)

-- 								if udpData.count == 2 then
								if udpData != undefined then
								(
									if udpData[1] != undefined then
									(
										XmlWriter.WriteAttributeString "udpProperty" (udpData[1] as string)
										XmlWriter.WriteAttributeString "udpValue" (udpData[2] as string)
									)								
									else									
									(
										XmlWriter.WriteAttributeString "udpProperty" ("#()")
										XmlWriter.WriteAttributeString "udpValue" ("#()")
									)
								)
								else
								(
									XmlWriter.WriteAttributeString "udpProperty" ("#()")
									XmlWriter.WriteAttributeString "udpValue" ("#()")									
								)
								
							)
							XmlWriter.WriteEndElement() --end udpProperties	

							XmlWriter.WriteStartElement("joystickType") --start joystickType
							(
								obType = undefined
								thisUdp = getUserProp boneObject "knownObjectType"
								if thisUdp == "joystickSurround" then
								(													
									--Square =1, Vertical=2, Horizontal=3									
									obType = 1
									if boneObject.width == boneObject.Length then
									(
										obType = 1
									)
									else
									(
										if boneObject.width < boneObject.Length then
										(
											obType = 2
										)
										else
										(
											obType = 3
										)
									)	
-- 									format ("JSDATA "+boneObject.name+": "+(obType as string)+"\n")
-- 									XmlWriter.WriteAttributeString "value" (obType as string)
								)
								else
								(
									if thisUdp == "joystick" then 
									(
										bonePar = boneObject.parent
										thisUdp = getUserProp bonePar "knownObjectType"
										if thisUdp == "joystickSurround" do
										(													
											--Square =1, Vertical=2, Horizontal=3									
											obType = 1
											if bonePar.width == bonePar.Length then
											(
												obType = 1
											)
											else
											(
												if bonePar.width < bonePar.Length then
												(
													obType = 2
												)
												else
												(
													obType = 3
												)
											)	
										)
									)
									else
									(
										if thisUdp == "joystickText" then 
										(
											bonePar = boneObject.parent
											thisUdp = getUserProp bonePar "knownObjectType"
											if thisUdp == "joystickSurround" do
											(													
												--Square =1, Vertical=2, Horizontal=3									
												obType = 1
												if bonePar.width == bonePar.Length then
												(
													obType = 1
												)
												else
												(
													if bonePar.width < bonePar.Length then
													(
														obType = 2
													)
													else
													(
														obType = 3
													)
												)	
											)
										)
									)
								)
								
								--format ("JSDATA obType "+boneObject.name+": "+(obType as string)+"\n")
								XmlWriter.WriteAttributeString "value" (obType as string)								
							)
							XmlWriter.WriteEndElement() --end joystickType								
						)
						XmlWriter.WriteEndElement() --end attributes
						
						knownObClass = undefined
						
						XmlWriter.WriteStartElement("objectProperties") --start objectProperties
						(
							XmlWriter.WriteStartElement("obType")
							(
								if classof boneObject == BoneGeometry then
								(								
									XmlWriter.WriteAttributeString "value" ("Bone")
								)
								else
								(
									if classOf boneObject == Dummy then
									(
										XmlWriter.WriteAttributeString "value" ("Dummy")
									)
									else
									(
										if classOf boneObject == Point then
										(
											XmlWriter.WriteAttributeString "value" ("Point")								
										)
										else
										(
											--ok we need to see if the object has a known object type flag
											thisUdp = getUserProp boneObject "knownObjectType"
											if thisUdp != undefined then
											(
												XmlWriter.WriteAttributeString "value" (thisUdp)	
												knownObClass = thisUdp
											)											
										)
									)
								)
							)
							XmlWriter.WriteEndElement() --end 
							
							XmlWriter.WriteStartElement("showLinks")
							(								
								showLinkVal = (boneObject.showLinks)
								XmlWriter.WriteAttributeString "value" (showLinkVal as string)								
							)
							XmlWriter.WriteEndElement() --end showLinks
							XmlWriter.WriteStartElement("showLinksOnly")
							(								
								showLinksOnlyVal = (boneObject.showLinksOnly)
								XmlWriter.WriteAttributeString "value" (showLinksOnlyVal as string)								
							)
							XmlWriter.WriteEndElement() --end showLinksOnly		
							
							if classof boneObject == BoneGeometry do
							(
-- 								XmlWriter.WriteStartElement("obType")
-- 								(
-- 									XmlWriter.WriteAttributeString "value" ("Bone")
-- 								)
-- 								XmlWriter.WriteEndElement() --end 
-- 								
-- 								XmlWriter.WriteStartElement("showLinks")
-- 								(								
-- 									showLinkVal = (boneObject.showLinks)
-- 									XmlWriter.WriteAttributeString "value" (showLinkVal as string)								
-- 								)
-- 								XmlWriter.WriteEndElement() --end showLinks
-- 								XmlWriter.WriteStartElement("showLinksOnly")
-- 								(								
-- 									showLinksOnlyVal = (boneObject.showLinksOnly)
-- 									XmlWriter.WriteAttributeString "value" (showLinksOnlyVal as string)								
-- 								)
-- 								XmlWriter.WriteEndElement() --end showLinksOnly
								
								XmlWriter.WriteStartElement("boneWidth")
								(								
									XmlWriter.WriteAttributeString "value" (boneObject.width as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneHeight")
								(									
									XmlWriter.WriteAttributeString "value" (boneObject.height as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneTaper")
								(									
									XmlWriter.WriteAttributeString "value" (boneObject.taper as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneLength")
								(									
									XmlWriter.WriteAttributeString "value" (boneObject.length as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneSideFins")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.sidefins as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneSideFinSize")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.sidefinssize as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneSideFinStartTaper")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.sidefinsstarttaper as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneSideFinEndTaper")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.sidefinsendtaper as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneFrontFin")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.frontfin as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneFrontFinSize")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.frontfinsize as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneFrontFinStartTaper")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.frontfinstarttaper as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneFrontFinEndTaper")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.frontfinendtaper as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneBackFin")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.backfin as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneBackFinSize")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.backfinsize as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneBackFinStartTaper")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.backfinstarttaper as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneBackFinEndTaper")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.backfinendtaper as string)
								)
								XmlWriter.WriteEndElement() --end 									
								XmlWriter.WriteStartElement("boneGenmap")
								(																		
									XmlWriter.WriteAttributeString "value" (boneObject.genmap as string)
								)
								XmlWriter.WriteEndElement() --end 																		

-- 								XmlWriter.WriteStartElement("color")
-- 								(
-- 									boneObjectColor = (boneObject.wirecolor as point3)
-- 									XmlWriter.WriteAttributeString "r" (boneObjectColor[1]as string)
-- 									XmlWriter.WriteAttributeString "g" (boneObjectColor[2] as string)
-- 									XmlWriter.WriteAttributeString "b" (boneObjectColor[3] as string)
-- 								)
-- 								XmlWriter.WriteEndElement() --end color
							)

							if classOf boneObject == Dummy then
							(
-- 								XmlWriter.WriteStartElement("obType")
-- 								(
-- 									XmlWriter.WriteAttributeString "value" ("Dummy")
-- 								)
-- 								XmlWriter.WriteEndElement() --end obtype
-- 								
-- 								XmlWriter.WriteStartElement("showLinks")
-- 								(								
-- 									showLinkVal = (boneObject.showLinks)
-- 									XmlWriter.WriteAttributeString "value" (showLinkVal as string)								
-- 								)
-- 								XmlWriter.WriteEndElement() --end showLinks
-- 								XmlWriter.WriteStartElement("showLinksOnly")
-- 								(								
-- 									showLinksOnlyVal = (boneObject.showLinksOnly)
-- 									XmlWriter.WriteAttributeString "value" (showLinksOnlyVal as string)								
-- 								)
-- 								XmlWriter.WriteEndElement() --end showLinksOnly
								
								XmlWriter.WriteStartElement("boxsize")
								(
-- 									XmlWriter.WriteAttributeString "value" (boneObject.boxsize as string)
									
									boneObjectSize = (boneObject.boxsize as point3)
									XmlWriter.WriteAttributeString "x" (boneObjectSize[1]as string)
									XmlWriter.WriteAttributeString "y" (boneObjectSize[2] as string)
									XmlWriter.WriteAttributeString "z" (boneObjectSize[3] as string)									
								)
								XmlWriter.WriteEndElement() --end boxsize

-- 								XmlWriter.WriteStartElement("color")
-- 								(
-- 									local boneObjectColor = (boneObject.wirecolor as point3)
-- 									XmlWriter.WriteAttributeString "r" (boneObjectColor[1]as string)
-- 									XmlWriter.WriteAttributeString "g" (boneObjectColor[2] as string)
-- 									XmlWriter.WriteAttributeString "b" (boneObjectColor[3] as string)
-- 								)
-- 								XmlWriter.WriteEndElement() --end color			

								XmlWriter.WriteStartElement("boundingBox")
								(
-- 									local boneObjectColor = (boneObject.wirecolor as point3)
									local nodeBBox = nodeGetBoundingBox boneObject (matrix3 1)
									XmlWriter.WriteAttributeString "minX" (nodeBBox[1][1] as string)
									XmlWriter.WriteAttributeString "minY" (nodeBBox[1][2] as string)
									XmlWriter.WriteAttributeString "minZ" (nodeBBox[1][3] as string)
									XmlWriter.WriteAttributeString "maxX" (nodeBBox[2][1]as string)
									XmlWriter.WriteAttributeString "maxY" (nodeBBox[2][2] as string)
									XmlWriter.WriteAttributeString "maxZ" (nodeBBox[2][3] as string)									
								)
								XmlWriter.WriteEndElement() --end boundingBox										
							) --end dummy
							
							if classOf boneObject == Point then
							(
-- 								XmlWriter.WriteStartElement("obType")
-- 								(
-- 									XmlWriter.WriteAttributeString "value" ("Point")
-- 								)
-- 								XmlWriter.WriteEndElement() --end obType
-- 								
-- 								XmlWriter.WriteStartElement("showLinks")
-- 								(								
-- 									showLinkVal = (boneObject.showLinks)
-- 									XmlWriter.WriteAttributeString "value" (showLinkVal as string)								
-- 								)
-- 								XmlWriter.WriteEndElement() --end showLinks
-- 								XmlWriter.WriteStartElement("showLinksOnly")
-- 								(								
-- 									showLinksOnlyVal = (boneObject.showLinksOnly)
-- 									XmlWriter.WriteAttributeString "value" (showLinksOnlyVal as string)								
-- 								)
-- 								XmlWriter.WriteEndElement() --end showLinksOnly
								
								XmlWriter.WriteStartElement("size")
								(
									XmlWriter.WriteAttributeString "value" (boneObject.size as string)
								)
								XmlWriter.WriteEndElement() --end size								

								XmlWriter.WriteStartElement("centermarker")
								(
									XmlWriter.WriteAttributeString "value" (boneObject.centermarker as string)
								)
								XmlWriter.WriteEndElement() --end centermarker	

								XmlWriter.WriteStartElement("axistripod")
								(
									XmlWriter.WriteAttributeString "value" (boneObject.axistripod as string)
								)
								XmlWriter.WriteEndElement() --end axistripod

								XmlWriter.WriteStartElement("cross")
								(
									XmlWriter.WriteAttributeString "value" (boneObject.cross as string)
								)
								XmlWriter.WriteEndElement() --end cross	
								
								XmlWriter.WriteStartElement("box")
								(
									XmlWriter.WriteAttributeString "value" (boneObject.box as string)
								)
								XmlWriter.WriteEndElement() --end box

								XmlWriter.WriteStartElement("constantscreensize")
								(
									XmlWriter.WriteAttributeString "value" (boneObject.constantscreensize as string)
								)
								XmlWriter.WriteEndElement() --end constantscreensize	

								XmlWriter.WriteStartElement("drawontop")
								(
									XmlWriter.WriteAttributeString "value" (boneObject.drawontop as string)
								)
								XmlWriter.WriteEndElement() --end drawontop								
							
-- 								XmlWriter.WriteStartElement("color")
-- 								(
-- 									boneObjectColor = (boneObject.wirecolor as point3)
-- 									XmlWriter.WriteAttributeString "r" (boneObjectColor[1]as string)
-- 									XmlWriter.WriteAttributeString "g" (boneObjectColor[2] as string)
-- 									XmlWriter.WriteAttributeString "b" (boneObjectColor[3] as string)
-- 								)
-- 								XmlWriter.WriteEndElement() --end color									
							)	

							XmlWriter.WriteStartElement("color")
							(
								boneObjectColor = (boneObject.wirecolor as point3)
								XmlWriter.WriteAttributeString "r" (boneObjectColor[1]as string)
								XmlWriter.WriteAttributeString "g" (boneObjectColor[2] as string)
								XmlWriter.WriteAttributeString "b" (boneObjectColor[3] as string)
							)
							XmlWriter.WriteEndElement() --end color							
						)
						XmlWriter.WriteEndElement() --end objectProperties						
-- 					XmlWriter.WriteEndElement()	--end object							
					)
					XmlWriter.WriteEndElement()	--end object	
				)
			)
			/* write the tail of the xml document */
			XmlWriter.WriteEndElement() --end scene objects
			
			--now we need to save out the hierarchy data			
			XmlWriter.WriteStartElement("skeletonHierarchy") --start skelton objects
			(
				for bd = 1 to boneObjectArray.count do 
				(
					local boneObject = boneObjectArray[bd]				
				
					XmlWriter.WriteStartElement("object") --start objectProperties
					(
						XmlWriter.WriteAttributeString "name" (boneObject.name as string)

						XmlWriter.WriteStartElement("Children") --start objectProperties
						(
							local childrenArray = #()
							
							for i in boneObject.children do 
							(
								append childrenArray i
							)
							
							for chld in childrenArray do 
							(
								XmlWriter.WriteStartElement("object") --start objectProperties
								(			
									XmlWriter.WriteAttributeString "name" (chld.name as string)
								)
								XmlWriter.WriteEndElement() --end children
							)
						)						
						XmlWriter.WriteEndElement() --end children
						
						XmlWriter.WriteStartElement("Parent") --start objectProperties
						(
							local bonePar = "undefined"
							if boneObject.parent != undefined do 
							(
								bonePar = boneObject.parent.name
							)
							XmlWriter.WriteAttributeString "value" (bonePar as string)
						)
						XmlWriter.WriteEndElement() --end skeletonHierarchy
					)						
					XmlWriter.WriteEndElement() --end skeletonHierarchy
				)
			)
			XmlWriter.WriteEndElement() --end object
		)	
		XmlWriter.WriteEndElement() --end scene
		XmlWriter.WriteEndDocument()
	 

		
		
		/* close the file. finalizes the write and puts the data to the target */
		XmlWriter.Close()
		format ("Saved "+xmlFileName+"\n")
)

fn RSTA_exportMissingObjectType obj missingObjectPath udpList = 
(
	/**
	FUNCTION TO TEST IF obj IS OF A KNOWN OBJECT TYPE
	PASSED IN VIA udpList WHICH IS A SET OF USER DEFINED PROPERTY TAGS.
	IF THIS obj IS NOT CONTAINING THAT TAG THEN THE OBJECT GET SAVED OUT TO
	missingObjectPath/obj.name SO IT CAN BE RE-MERGED DURING EXPRESSION RECREATION
	**/
	
	local knownObjectsList = #(
		Point,
		Dummy,
		Bone,
		BoneGeometry
		)
		
	
-- 	local currentUdp = getUserPropBuffer obj
	
-- 	local udpFilter = (filterString currentUdp "\n")
	
	local objectTypeIsKnown = false
	
	for ob = 1 to knownObjectsList.count do 
	(
		if classof obj == knownObjectsList[ob] do
		(
			objectTypeIsKnown = true
		)
	)
	
	if (obj.baseObject as string) == "Bone" do --have to do this due to bones which may have their bone property turned off which turns them into editable_mesh under the hood
	(
		objectTypeIsKnown = true
		--format ("Setting objectTypeIsKnown to true for "+obj.name+"\n")
	)
	
-- 	for udp = 1 to udpFilter.count do 
-- 	(
-- 		if (readline (udpFilter[udp] as stringstream) "\n") != "\n" do 
-- 		(			
-- 			for knownTag = 1 to udpList.count do 
-- 			(
-- 				if (findString udpFilter[udp] udpList[knownTag]) != undefined do 
-- 				(
-- 					--messagebox ("Found known udp: "+udpList[knownTag])
-- 					
-- 					objectTypeIsKnown = true
-- 				)
-- 			)
-- 		)
-- 	)
	
	udp = getUserProp obj "knownObjectType"
	
	for i in udpList do 
	(
		if i == udp do
		(
			objectTypeIsKnown = true
		)
	)
	
	if objectTypeIsKnown == false do
	(
		missingCount = missingCount + 1
		local exist = doesFileExist (missingObjectPath+obj.name+".max")
			
		if exist == true do 
		(
			deleteFile (missingObjectPath+obj.name+".max")
		)
		
		exist = doesFileExist (missingObjectPath+obj.name+".max")
		
		if exist == false do 
		(		
			--format (obj.name+" is not a known object type so saving out to "+missingObjectPath+"\n")
			--*** WE CANT DO UNPARENTING ON NODES AS IT WILL FUCK UP IF THEY HAVE LIMIT CONTROLLERS ETC
			--*** AND LEAVES THE SCENE/RIG IN A DIFFERENT STATE TO PRE EXPORT
-- 			currPar = obj.parent
-- 			obj.parent = undefined
		
-- 			exisitngNode = doesFileExist (missingObjectPath+obj.name+".max")
-- 			
-- 			if existingNode == true do 
-- 			(
-- 				deleteFile (missingObjectPath+obj.name+".max")
-- 			)
			
			
			nodesToSave = #(obj)
			
-- 			if substring obj.name 1 4 == "CTRL" do 
-- 			(
-- 				rectNode = getNodeByName ("RECT"+(substring obj.name 5 -1))
-- 					if rectNode != undefined do 
-- 					(
-- 						append nodesToSave rectNode
-- 					)
-- 				textNode = getNodeByName ("TEXT"+(substring obj.name 5 -1))
-- 					if textNode != undefined do 
-- 					(
-- 						append nodesToSave textNode
-- 					)					
-- 			)
-- 			saveNodes obj (missingObjectPath+obj.name+".max")

			format ("Saving object "+obj.name+" to "+missingObjectPath+obj.name+".max"+" due to it being an unknown object type."+"\n")
			
			/*******************
			SAVENODES IS UTTER SHITE. IT ALWAYS SAVES THE NODE AND ITS PARENT
			GONNA HAVE TO DO A MERGE BY NAME ON IMPORT DUE TO THIS :(
			*******************/
			saveNodes nodesToSave (missingObjectPath+obj.name+".max")
		
-- 			obj.parent = currPar
		)
	)
)

fn RSTA_recurseHierForSkel obj noneSkelArray = 
(
	/**
	THIS FUNCTION WILL RECURSE UP THE SKELETAL HIERARCHY
	FROM obj  (STORING EACH OBJECT IT HITS) UNTIL IT FINDS A NODE
	THAT STARTS WITH THE SKEL_ PREFIX.
	
	This is so that we can store a selection of a hierarchy which is required to build an expression node
	**/
	
	--what we will do is recursively trace up the hierarchy from obj
	--until we find a SKEL_ node and then stop there.
	
-- 	noneSkelArray = #() --use this to store each of the parents of obj which arent skel_
	
	if obj.parent != undefined do 
	(
		if tolower (substring obj.parent.name 1 5) != "skel_" do 
		(
-- 			append noneSkelArray obj.parent 
			a = appendIfUnique noneSkelArray obj.parent 
			if a == true do 
			(
				--format ("Added "+obj.name+" to noneHierarchy parents\n")
			)
			RSTA_recurseHierForSkel obj.parent noneSkelArray
		)
	)
	return noneSkelArray
)


fn RSTA_doesXmlElementExist elementToSearch tagName = 
(
	/**
	FUNCTION TO SEARCH WITHIN 'elementToSearch' FOR AN ELEMENT NAMED tagName
	pass in the element to look wihtin as an xml element
	pass in the elementName to look for as a string
	**/
	local doesAttrNameElementExistList = elementToSearch.getElementsByTagName tagName
	local foundElement = doesAttrNameElementExistList.itemOf(0)
	return foundElement
)


fn RSTA_debugformat fmtString = 
(
	/**
	FUNCTION TO ONLY DO --formatTED PRINTS
	IF THE --formatStringVal IS SET TO TRUE
	**/
	
	if formatStringVal == true do 
	(
		format (fmtString)
	)
)






fn RSTA_insertLookAtDataToXml xmlFileToParse elementToInsertTo dataArray = 
(
	--format ("Inserting Look At data to : "+(xmlFileToParse as string)+"\n")
	
	local xmlDoc = XMlDocument()
	xmlDoc.init()
	xmlDoc.load ( xmlFileToParse )
	local xmlRoot = xmlDoc.document.DocumentElement	
	
	local lookAtRoot = RSTA_doesXmlElementExist xmlRoot elementToInsertTo
	
	if lookAtRoot == undefined then
	(
		--ok we need to make the lookat root
		lookAtRoot = xmlDoc.createElement (elementToInsertTo as string) --ie the element name
		
		/**
	lookAtProperties = #(
		#(), --property Name
		#(), --property value
		#() --targetObj
		#() -- weights
		#() --lookAtKey
		)		
		***/
		
		lookAtKey = dataArray[5][1]
		
			local lookAtKeyElem = xmlDoc.createElement lookAtKey
			
				for prop = 1 to dataArray[1].count do 
				(
					local propName = dataArray[1][prop]
					local propVal = dataArray[2][prop]
					
					local propElem = xmlDoc.createElement propName
					local propAttr = xmlDoc.createAttribute ("value")
					propAttr.value = propVal
					propElem.setAttributeNode propAttr
					
					lookAtKeyElem.appendChild propElem
				)
				
-- 					local targetRootElem = xmlDoc.createElement "targets"
-- 					
-- 					for tgt = 1 to dataArray[3].count do 
-- 					(
-- 						local targetElem = xmlDoc.createElement "targetObject"
-- 						local targetAttr = xmlDoc.createAttribute "value"
-- 						targetAttr.value = dataArray[3][tgt]
-- 						targetElem.setAttributeNode targetAttr
-- 						
-- 						targetRootElem.appendChild targetElem
-- 						
-- 						local weightElem = xmlDoc.createElement "weight"
-- 						local weightAttr = xmlDoc.createAttribute "value"
-- 						weightAttr.value = dataArray[4][tgt]
-- 						weightElem.setAttributeNode weightAttr
-- 						
-- 						targetRootElem.appendChild weightElem
-- 					)
-- 					
-- 					lookAtKeyElem.appendChild targetRootElem

			for tgt = 1 to dataArray[3].count do 
			(
				local targetElem = xmlDoc.createElement "targetObject"
				
				local targetAttr = xmlDoc.createAttribute "targetObjName"
				targetAttr.value = dataArray[3][tgt]
				targetElem.setAttributeNode targetAttr	

				local weightAttr = xmlDoc.createAttribute "targetWeight"
				weightAttr.value = dataArray[4][tgt]
				targetElem.setAttributeNode weightAttr	

				lookAtKeyElem.appendChild targetElem				
			)
					
			lookAtRoot.appendChild lookAtKeyElem
					
		xmlRoot.appendChild lookAtRoot
		
	)
	else
	(
		--ok the lookAt root element is there so we need to append to it
	--format ("In the else")	
-- 		lookAtKey =	RSTA_doesXmlElementExist lookAtRoot (dataArray[5][1] as string)
	)
	
	xmlDoc.save(xmlFileToParse)	
)

fn RSTA_insertCADataToXml xmlFileToParse elementToInsertTo dataToAdd = 
(
	--old one
		/**	local dataToAdd = #(
	1	#(), --element name to insertTo
	2	#(), --attrName
	3	#(), --atrValue
	4	#(), --this is the new subElement name if required
	5	#() --this is the subSubelementType - this is used for custom attributes so we can defined paramblockdata and uiItemData under the subElement element
		)								
	**/
	
	----format ("inserting Custom Attribute Data to: "+(xmlFileToParse as string)+"\n")
	
	local xmlDoc = XMlDocument()
	xmlDoc.init()
	xmlDoc.load ( xmlFileToParse )
	local xmlRoot = xmlDoc.document.DocumentElement
		
	local custAttrElement = RSTA_doesXmlElementExist xmlRoot elementToInsertTo
	
	--ok we need to add the elementToInsertTo if we cant find it already
	
	if custAttrElement == undefined then
	(
		--ok there is no customAttributes element		
		custAttrElement = xmlDoc.createElement (elementToInsertTo)
			
		for i = 1 to dataToAdd[1].count do 
		(
			local attrName = (dataToAdd[2][i] as string)
			local attrValue = (dataToAdd[3][i] as string)
			local holderObj = ( toLower (dataToAdd[4][i] as string))
			local pblockType = (dataToAdd[5][i]	as string)
			local attrNameParam = (dataToAdd[6][i] as string)
			local rolloutNameParam = (dataToAdd[7][i] as string)
				
-- 			--format ("\n"+"attrName: "+attrName+"\n")
-- 			--format ("attrValue: "+attrValue+"\n")
-- 			--format ("holderObj: "+holderObj+"\n")
-- 			--format ("pblockType: "+pblockType+"\n\n")				
-- 			--format ("attrNameParam: "+attrNameParam+"\n")

			holderObjElem = RSTA_doesXmlElementExist custAttrElement holderObj
			
			if holderObjElem == undefined then
			(				
				--holder object not found so we need to create
				--we also know now that as this holderObj isnt present none of the children will be
				holderObjElem = xmlDoc.createElement (holderObj)
				
				--NOW WE NEED TO make THE ROLLOUT ELEMENT 
				
				rolloutNameParamElem = xmlDoc.createElement rolloutNameParam
					--now we need to add the attrNameParamElem exists
					
					attrNameParamElem = xmlDoc.createElement attrNameParam
					
						--now we need to make the pblock type definition
						if pBlockType != undefined then
						(
								pBlockTypeElem = xmlDoc.createElement pBlockType
								
									--now we create the sub elements and values
									--we can  just add the first one here because the else loop will pick up the rest
									attrNameElem = xmlDoc.createElement attrName
									
									local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
									theAttr.value = (attrValue as string) --value of the attribute
									attrNameElem.setAttributeNode theAttr	

								pBlockTypeElem.appendChild attrNameElem

							attrNameParamElem.appendChild pBlockTypeElem
						)
						rolloutNameParamElem.appendChild attrNameParamElem
					holderObjElem.appendChild rolloutNameParamElem
				custAttrElement.appendChild holderObjElem
			)
			else
			(
				--holderObj found so we need to append to it
			
				--now see if the rollout element exists
				rolloutNameParamElem = RSTA_doesXmlElementExist holderObjElem rolloutNameParam
				
				if rolloutNameParamElem == undefined then
				(
					--now we need to see if the attrNameParam element exists. If not we need to append to it
					attrNameParamElem = RSTA_doesXmlElementExist rolloutNameParamElem attrNameParam
					
					if attrNameParamElem == undefined then
					(
						--ok attrNameParamElem wasnt found so we need to go ahead and make it
						
						attrNameParamElem = xmlDoc.createElement attrNameParam
					
						--now we need to make the pblock type definition. as the Attrname element wasnt there we can safely assume this wasnt either	
						
						if pBlockType != undefined do 
						(
							pBlockTypeElem = RSTA_doesXmlElementExist attrNameParamElem pBlockType
							
							if pBlockTypeElem == undefined then
							(
								--ok we need to make the paramBlockData
								pBlockTypeElem = xmlDoc.createElement pBlockType
								
								--now we need to look for the sub elements
								attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
								
								if attrNameElem == undefined do
								(
									--ok we need to add it
									attrNameElem = xmlDoc.createElement attrName
									local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
									theAttr.value = (attrValue as string) --value of the attribute
									attrNameElem.setAttributeNode theAttr	

									--now we need to append this
									pBlockTypeElem.appendChild attrNameElem
								)
								attrNameParamElem.appendChild pBlockTypeElem
							)
							else
							(
								--ok we found the paramBlockElement so we need to append to it
								--do the sub elements exist
								
								attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
								
								if attrNameElem == undefined do
								(
									--ok we need to add it
									attrNameElem = xmlDoc.createElement attrName
									local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
									theAttr.value = (attrValue as string) --value of the attribute
									attrNameElem.setAttributeNode theAttr	

									--now we need to append this
									pBlockTypeElem.appendChild attrNameElem
								)
							)
						)
						rolloutNameParamElem.appendChild attrNameParamElem		
					)
					else
					(
						--ok attrNameParamElem found so we need to append to it
						pBlockTypeElem = RSTA_doesXmlElementExist attrNameParamElem pBlockType
						
						if pBlockTypeElem == undefined then
						(
							--ok we need to make the paramBlockData
							pBlockTypeElem = xmlDoc.createElement pBlockType
							
							--now we need to look for the sub elements
							
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)
							attrNameParamElem.appendChild pBlockTypeElem
						)
						else
						(
							--ok we found the paramBlockElement so we need to append to it
							
							--do the sub elements exist
							
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)
						)
					)
				)
				else
				(
					--ok it rollout elem exists so we append to 
					--now we need to see if the attrNameParam element exists. If not we need to append to it
					attrNameParamElem = RSTA_doesXmlElementExist rolloutNameParamElem attrNameParam
					
					if attrNameParamElem == undefined then
					(
						--ok attrNameParamElem wasnt found so we need to go ahead and make it
						
						attrNameParamElem = xmlDoc.createElement attrNameParam
					
						--now we need to make the pblock type definition. as the Attrname element wasnt there we can safely assume this wasnt either	
						
						if pBlockType != undefined do 
						(
							pBlockTypeElem = RSTA_doesXmlElementExist attrNameParamElem pBlockType
							
							if pBlockTypeElem == undefined then
							(
								--ok we need to make the paramBlockData
								pBlockTypeElem = xmlDoc.createElement pBlockType
								
								--now we need to look for the sub elements
								attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
								
								if attrNameElem == undefined do
								(
									--ok we need to add it
									attrNameElem = xmlDoc.createElement attrName
									local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
									theAttr.value = (attrValue as string) --value of the attribute
									attrNameElem.setAttributeNode theAttr	

									--now we need to append this
									pBlockTypeElem.appendChild attrNameElem
								)
								attrNameParamElem.appendChild pBlockTypeElem
							)
							else
							(
								--ok we found the paramBlockElement so we need to append to it
								--do the sub elements exist
								
								attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
								
								if attrNameElem == undefined do
								(
									--ok we need to add it
									attrNameElem = xmlDoc.createElement attrName
									local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
									theAttr.value = (attrValue as string) --value of the attribute
									attrNameElem.setAttributeNode theAttr	

									--now we need to append this
									pBlockTypeElem.appendChild attrNameElem
								)
							)
						)
						rolloutNameParamElem.appendChild attrNameParamElem		
					)
					else
					(
						--ok attrNameParamElem found so we need to append to it
						pBlockTypeElem = RSTA_doesXmlElementExist attrNameParamElem pBlockType
						
						if pBlockTypeElem == undefined then
						(
							--ok we need to make the paramBlockData
							pBlockTypeElem = xmlDoc.createElement pBlockType
							
							--now we need to look for the sub elements
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)
							attrNameParamElem.appendChild pBlockTypeElem
						)
						else
						(
							--ok we found the paramBlockElement so we need to append to it
							
							--do the sub elements exist
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)
						)
					)					
				)
			)
		)
		
		local foundExprElement = RSTA_doesXmlElementExist xmlRoot "expressionDrivenObjects"
		
		if foundExprElement == undefined then
		(
			--we didnt find the expressionDrivenObjects section
			--so we need to make it
			
			
			--does the spring section exist?
			--if not we can just append to the root
			
			foundSpringElement = RSTA_doesXmlElementExist xmlRoot "springDrivenObjects"
			
			if foundSpringElement == undefined then
			(
				--ok we can just append to root
				xmlRoot.appendChild custAttrElement
			)
			else
			(
				--ok insert bfore the spring section
				xmlRoot.InsertBefore custAttrElement foundSpringElement
			)
			
		)
		else
		(
			--expressionDriven found so we want to see if the 
			--spring section exists. 
			--if it does then we add after that, otherwise we
			--add below expressionDriven
			
			foundSpringElement = RSTA_doesXmlElementExist xmlRoot "springDrivenObjects"
			
			if foundSpringElement == undefined then
			(
				--append after foundExprElement
				xmlRoot.InsertAfter custAttrElement foundExprElement
			)
			else
			(
				--append before spring section
				xmlRoot.InsertBefore custAttrElement foundSpringElement
			)
		)
	)
	else	
	(
		--ok the custAttrElement was found so we need to append to that
		
		holderObj = dataToAdd[4][1] -- we can alwys be sure that we can index this directly as we always get clean data
		
		holderObjElem = RSTA_doesXmlElementExist custAttrElement holderObj
		
		for i = 1 to dataToAdd[1].count do 
		(
			local attrName = (dataToAdd[2][i] as string)
			local attrValue = (dataToAdd[3][i] as string)
			local holderObj = ( toLower (dataToAdd[4][i] as string))
			local pblockType = (dataToAdd[5][i]	as string)
			local attrNameParam = (dataToAdd[6][i] as string)
			local rolloutNameParam = (dataToAdd[7][i] as string)

-- 			--format ("\n"+"attrName: "+attrName+"\n")
-- 			--format ("attrValue: "+attrValue+"\n")
-- 			--format ("holderObj: "+holderObj+"\n")
-- 			--format ("pblockType: "+pblockType+"\n\n")				
-- 			--format ("attrNameParam: "+attrNameParam+"\n")
			holderObjElem = RSTA_doesXmlElementExist custAttrElement holderObj
			
			if holderObjElem == undefined then
			(
				--holder object not found so we need to create
				--we also know now that as this holderObj isnt present none of the children will be
				holderObjElem = xmlDoc.createElement (holderObj)

				rolloutNameParamElem = xmlDoc.createElement rolloutNameParam
						--now we need to add the attrNameParamElem exists
						
						attrNameParamElem = xmlDoc.createElement attrNameParam
						
							--now we need to make the pblock type definition
							
							pBlockTypeElem = xmlDoc.createElement pBlockType
							
								--now we create the sub elements and values
								--we can  just add the first one here because the else loop will pick up the rest
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

							pBlockTypeElem.appendChild attrNameElem
						attrNameParamElem.appendChild pBlockTypeElem
					rolloutNameParamElem.appendChild attrNameParamElem
				holderObjElem.appendChild rolloutNameParamElem
			custAttrElement.appendChild holderObjElem
			)
			else
			(
				--holderObj found so we need to append to it
				
				--now we need to see if the rolloutElem is present
				rolloutNameParamElem = RSTA_doesXmlElementExist holderObjElem rolloutNameParam
				
				if rolloutNameParamElem == undefined then
				(
					--ok rollout not found so we need to make
					rolloutNameParamElem= xmlDoc.createElement attrNameParam
					
					--now we need to see if the attrNameParam element exists. If not we need to append to it
					
					attrNameParamElem = RSTA_doesXmlElementExist rolloutNameParamElem attrNameParam
					
					if attrNameParamElem == undefined then
					(
						--ok attrNameParam wasnt found so we need to go ahead and make it
						
						attrNameParamElem = xmlDoc.createElement attrNameParam
					
						--now we need to make the pblock type definition. as the Attrname element wasnt there we can safely assume this wasnt either	
						
						pBlockTypeElem = RSTA_doesXmlElementExist attrNameParamElem pBlockType
						
						if pBlockTypeElem == undefined then
						(
							--ok we need to make the paramBlockData
							pBlockTypeElem = xmlDoc.createElement pBlockType
							
							--now we need to look for the sub elements
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)						
							attrNameParamElem.appendChild pBlockTypeElem
						)
						else
						(
							--ok we found the paramBlockElement so we need to append to it
							
							--do the sub elements exist
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)
						)
						rolloutNameParamElem.appendChild attrNameParamElem
					)
					else
					(
						--ok it attrNameParam was found so we need to test if the pblock data was there
						pBlockTypeElem = RSTA_doesXmlElementExist attrNameParamElem pBlockType
						
						if pBlockTypeElem == undefined then
						(
							--ok we need to make the paramBlockData
							pBlockTypeElem = xmlDoc.createElement pBlockType
							
							--now we need to look for the sub elements
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)
							attrNameParamElem.appendChild pBlockTypeElem
						)
						else
						(
							--ok we found the paramBlockElement so we need to append to it
							--do the sub elements exist
							
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)
						)
					)
				)
				else
				(					
					--now we need to see if the attrNameParam element exists. If not we need to append to it
					
					attrNameParamElem = RSTA_doesXmlElementExist rolloutNameParamElem attrNameParam
					
					if attrNameParamElem == undefined then
					(
						--ok attrNameParam wasnt found so we need to go ahead and make it
						
						attrNameParamElem = xmlDoc.createElement attrNameParam
					
						--now we need to make the pblock type definition. as the Attrname element wasnt there we can safely assume this wasnt either	
						
						pBlockTypeElem = RSTA_doesXmlElementExist attrNameParamElem pBlockType
						
						if pBlockTypeElem == undefined then
						(
							--ok we need to make the paramBlockData
							pBlockTypeElem = xmlDoc.createElement pBlockType
							
							--now we need to look for the sub elements
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)						
							attrNameParamElem.appendChild pBlockTypeElem
						)
						else
						(
							--ok we found the paramBlockElement so we need to append to it
							
							--do the sub elements exist
							
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)
						)
						rolloutNameParamElem.appendChild attrNameParamElem
					)
					else
					(
						--ok it attrNameParam was found so we need to test if the pblock data was there
						pBlockTypeElem = RSTA_doesXmlElementExist attrNameParamElem pBlockType
						
						if pBlockTypeElem == undefined then
						(
							--ok we need to make the paramBlockData
							pBlockTypeElem = xmlDoc.createElement pBlockType
							
							--now we need to look for the sub elements
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)
							attrNameParamElem.appendChild pBlockTypeElem
						)
						else
						(
							--ok we found the paramBlockElement so we need to append to it
							--do the sub elements exist
							
							attrNameElem = RSTA_doesXmlElementExist pBlockTypeElem attrName
							
							if attrNameElem == undefined do
							(
								--ok we need to add it
								attrNameElem = xmlDoc.createElement attrName
								
								local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
								theAttr.value = (attrValue as string) --value of the attribute
								attrNameElem.setAttributeNode theAttr	

								--now we need to append this
								pBlockTypeElem.appendChild attrNameElem
							)
						)
					)					
				)
			)
		)		
	)
	
	xmlDoc.save(xmlFileToParse)
)

fn old_RSTA_outputCustomAttrData xmlFileToParse xmlDoc xmlRoot custAttrArray = 
(	
	format ("Inserting Custom Attribute data to : "+(xmlFileToParse as string)+"\n")
	
	custAttrElement = xmlDoc.createElement "customAttributeData"

-- 	newCaData = #(
-- 		#(), -- holder object
-- 		#(), -- rolloutName
-- 		#(), --array of paramblocks
-- 		#(), -- array of uiData
-- 		#() --array of definition
-- 		)
		
	
	--newCaData = #(#(holderObj, #(rolloutName), #(paramBlocks), #(uiBlocks), definiton))
	
-- 	for storedCa = 1 to custAttrArray[1].count do 
	
	--format "poop\n"
	
	--format (custAttrArray as string+"\n")
	
	for storedCa = 1 to custAttrArray.count do 
	(
-- 		pbDataArray = custAttrArray[1][1][storedCa]
-- 		uiDataArray = custAttrArray[1][2][storedCa]
-- 		attrDataArray = custAttrArray[1][3][storedCa]
		
-- 		dataArray = custAttrArray[storedca]
		
		--format "goody\n"
		
-- 		for da = 1 to dataArray.count do 
-- 		(
-- 			--format ((da as string)+": "+(dataArray[da] as string)+"\n")
-- 		)
		
-- 		holderObj = pbDataArray.ownerObject
-- 		holderObj = dataArray[1]		
		holderObj = custAttrArray[storedca][1][1]
-- 		format ("holderObj: "+(holderObj as string)+"\n")
		holderObjElem = xmlDoc.createElement (holderObj) --i.e point001
		
-- 			thisRolloutName = uiDataArray.rolloutName
-- 			thisRolloutName = dataArray[2]

		for rollInd = 1 to custAttrArray[storedCa][2].count do 
		(
			format ("\n\n\n\///////////////////////////////////////\n")					
			
			format ("holderObj: "+(holderObj as string)+"\n")
		
			format ("custAttrArray["+(storedCa as string)+"][1]["+(rollInd as string)+"]"+(custAttrArray[storedCa][1][rollInd] as string)+"\n")
			format ("custAttrArray["+(storedCa as string)+"][2]["+(rollInd as string)+"]"+(custAttrArray[storedCa][2][rollInd] as string)+"\n")
			format ("custAttrArray["+(storedCa as string)+"][3]["+(rollInd as string)+"]"+(custAttrArray[storedCa][3][rollInd] as string)+"\n")
			format ("custAttrArray["+(storedCa as string)+"][4]["+(rollInd as string)+"]"+(custAttrArray[storedCa][4][rollInd] as string)+"\n")
			format ("custAttrArray["+(storedCa as string)+"][5]["+(rollInd as string)+"]"+(custAttrArray[storedCa][5][rollInd] as string)+"\n")	
			
-- 			thisRolloutName = custAttrArray[storedCa][2][1]
			thisRolloutName = custAttrArray[storedCa][2][rollInd]
-- 			format ("rollout: custAttrArray["+(storedCa as string)+"][2].count: "+(custAttrArray[storedCa][2].count as string)+"\n")
-- 			format ("rollInd: "+(rollInd as string)+" thisRolloutName: "+(thisRolloutName as string)+"\n")
			format ("thisRolloutName: "+(thisRolloutName as string)+"\n")
			rolloutNameParamElem = xmlDoc.createElement (thisRolloutName as string)--i.e the name of the rollout i.e L_Lid_Upper

				pBlockTypeElem = xmlDoc.createElement "attributeDefinition"
				--format ("attributeDefinition made"+"\n")	
					local attrNameElem = xmlDoc.createElement "attrDef"
					--format ("attrDef made"+"\n")
					local propValue = thisDefinition
					
					--huge hack!
				
				format ("def: custAttrArray["+(storedCa as string)+"][5].count: "+(custAttrArray[storedCa][5].count as string)+"\n")
		
-- 				for pv = 1 to custAttrArray[storedCa][5].count  do 
-- 				(
-- 					propValue = undefined
					if (propValue as string) == "undefined" do
					(
-- 						propValue = dataArray[5][1]
-- 						propValue = dataArray[5]
						
-- 						propValue = custAttrArray[storedCa][5][1]
						
						propValue = custAttrArray[storedCa][5][rollInd]
						
						format ("rollInd: "+(rollInd as string)+"\n")
-- 						propValue = custAttrArray[storedCa][5][pv]
-- 						format ("pv: "+(pv as string)+" definition propValue: "+(propValue as string)+"\n")
						format ("definition propValue: "+(propValue as string)+"\n")
-- 						propValue = attrDataArray
					)

					local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
					theAttr.value = (propValue as string) --value of the attribute
					attrNameElem.setAttributeNode theAttr							
					
				pBlockTypeElem.appendChild attrNameElem
-- 				)
			rolloutNameParamElem.appendChild pBlockTypeElem
		
		--format ("custAttrArray[3].count:"+(custAttrArray[3].count as string)+"\n")
		
		--format ("custAttrArray[3]: "+(custAttrArray[3] as string)+"\n")
		--format ("custAttrArray[3]["+(storedca as string)+"]: "+(custAttrArray[3][storedCa] as string)+"\n")
					
		--format ("custAttrArray[3]["+(storedCa as string)+"].count:"+(custAttrArray[3][storedCa].count as string)+"\n")
		
			for pbd = 1 to custAttrArray[storedca][3].count do 
-- 			for pbd = 1 to dataArray[3][storedca].count do 
			(
				thisParamBlock = custAttrArray[storedca][3][pbd]
-- 				thisParamBlock = dataArray[3][storedCa][pbd]
-- 				format ("thisParamBlock "+(thisParamBlock  as string)+"\n")
				local theseProperties = getPropNames thisParamBlock

				attrNameParamElem = xmlDoc.createElement thisParamBlock.name --ie name of attribute ie L_Lid_Upper_YNeg_R
-- 				format ("attrNameParamElem "+(thisParamBlock.name as string)+" Made"+"\n")	
					pBlockTypeElem = xmlDoc.createElement "paramBlockDefinition"
					--format ("paramBlockDefinition made"+"\n")			
						for attrName in theseProperties do 
						(
							local propValue = getProperty thisParamBlock attrName
												
							attrNameElem = xmlDoc.createElement (attrName as string)
-- 								format ("AttrNameElem "+(attrName as string)+" made"+"\n")
							local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
							theAttr.value = (propValue as string) --value of the attribute
							attrNameElem.setAttributeNode theAttr

					pBlockTypeElem.appendChild attrNameElem
						)
			
				attrNameParamElem.appendChild pBlockTypeElem				
			
				thisUiBlock = custAttrArray[storedca][4][pbd]
			
					pBlockTypeElem = xmlDoc.createElement "uiItemDefinition"
					--format ("uiItemDefinition made"+"\n")			
					local uiProperties = getPropNames thisUiBlock
							
						for attrName in uiProperties do
						(
							local propValue = getProperty thisUiBlock attrName
												
							attrNameElem = xmlDoc.createElement (attrName as string)
							--format ("attrNameElem "+(attrName AS STRING)+" made"+"\n")
							local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
							theAttr.value = (propValue as string) --value of the attribute
							attrNameElem.setAttributeNode theAttr
					pBlockTypeElem.appendChild attrNameElem
						)
				
-- 				thisDefinition = custAttrArray[5][storedca][pbd]
				attrNameParamElem.appendChild pBlockTypeElem
					
-- 						pBlockTypeElem = xmlDoc.createElement "attributeDefinition"
-- 						----format ("attributeDefinition made"+"\n")	
-- 							local attrNameElem = xmlDoc.createElement "attrDef"
-- 							----format ("attrDef made"+"\n")
-- 							local propValue = thisDefinition
-- 							
-- 							--huge hack!
-- 						
-- 							if (propValue as string) == "undefined" do
-- 							(
-- 								propValue = dataArray[5][1]
-- 							)

-- 							local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
-- 							theAttr.value = (propValue as string) --value of the attribute
-- 							attrNameElem.setAttributeNode theAttr							
-- 							
-- 						pBlockTypeElem.appendChild attrNameElem
							
					attrNameParamElem.appendChild pBlockTypeElem

				rolloutNameParamElem.appendChild attrNameParamElem			
						
			)
			holderObjElem.appendChild rolloutNameParamElem
		)
		custAttrElement.appendChild holderObjElem				
	)
	xmlRoot.appendChild custAttrElement
)

fn RSTA_outputCustomAttrData xmlFileToParse xmlDoc xmlRoot custAttrArray = 
(	
	format ("Inserting Custom Attribute data to : "+(xmlFileToParse as string)+"\n")
	
	custAttrElement = xmlDoc.createElement "customAttributeData"

-- 	newCaData = #(
-- 		#(), -- holder object
-- 		#(), -- rolloutName
-- 		#(), --array of paramblocks
-- 		#(), -- array of uiData
-- 		#() --array of definition
-- 		)
	
	holderObj = undefined
	holderObjElem = undefined
	
	for storedCa = 1 to custAttrArray.count do 
	(
		thisData = custAttrArray[storedca]
		
		if thisData[1][1] != holderObj do --BY DOING THIS WE ENSURE WE ONLY GET ONE HOLDEROBJ ELEMENT RATHER THAN 1 PER ATTRIBUTE DEFINITION
		(
			holderObj = thisData[1][1]

			holderObjElem = xmlDoc.createElement (holderObj) --i.e point001
		)
-- 			thisRolloutName = uiDataArray.rolloutName
-- 			thisRolloutName = dataArray[2]

		for rollInd = 1 to thisData[2].count do 
		(
-- 			format "----s-------------------------------------------\n"

-- 			format ("thisData[1].count: "+(thisData[1].count as string)+"\n")

-- 			format ("holderObj: "+(thisData[1][rollInd] as string)+"\n")

-- 			format ("thisData[2].count: "+(thisData[2].count as string)+"\n")			

-- 			format ("rollout: "+(thisData[2][rollInd] as string)+"\n")
-- 			format ("pb: "+(thisData[3][rollInd] as string)+"\n")
-- 			format ("ui: "+(thisData[4][rollInd] as string)+"\n")
-- 			format ("def: "+(thisData[5][rollInd] as string)+"\n")

-- 			format "nnnnnnnnnnnnnnnnnnnnnnnnnn\n"

			thisRolloutName = thisData[2][rollInd]
			rolloutNameParamElem = xmlDoc.createElement (thisRolloutName as string)--i.e the name of the rollout i.e L_Lid_Upper
-- 			format ("rolloutElement made\n")
				pBlockTypeElem = xmlDoc.createElement "attributeDefinition"
			--format ("attributeDefinition made"+"\n")	
				local attrNameElem = xmlDoc.createElement "attrDef"
-- 				format ("attrDef made"+"\n")
				local propValue = thisDefinition

				--huge hack!

				if (propValue as string) == "undefined" do
				(
					propValue = thisData[5][rollInd]
				)

				local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
				theAttr.value = (propValue as string) --value of the attribute
				attrNameElem.setAttributeNode theAttr		
				--format "Attribute set\n"

				pBlockTypeElem.appendChild attrNameElem

			rolloutNameParamElem.appendChild pBlockTypeElem

			for pbd = 1 to thisData[3].count do 
			(
				thisParamBlock = thisData[3][pbd]
				--format ("thisParamBlock "+(thisParamBlock  as string)+"\n")
				local theseProperties = getPropNames thisParamBlock

				attrNameParamElem = xmlDoc.createElement thisParamBlock.name --ie name of attribute ie L_Lid_Upper_YNeg_R
				--format ("attrNameParamElem "+(thisParamBlock.name as string)+" Made"+"\n")	
					pBlockTypeElem = xmlDoc.createElement "paramBlockDefinition"
					--format ("paramBlockDefinition made"+"\n")			
						for attrName in theseProperties do 
						(
							local propValue = getProperty thisParamBlock attrName

							attrNameElem = xmlDoc.createElement (attrName as string)
								--format ("AttrNameElem "+(attrName as string)+" made"+"\n")
							local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
							theAttr.value = (propValue as string) --value of the attribute
							attrNameElem.setAttributeNode theAttr

					pBlockTypeElem.appendChild attrNameElem
						)

				attrNameParamElem.appendChild pBlockTypeElem				

				thisUiBlock = thisData[4][pbd]

					pBlockTypeElem = xmlDoc.createElement "uiItemDefinition"
					--format ("uiItemDefinition made"+"\n")			
					local uiProperties = getPropNames thisUiBlock

					for attrName in uiProperties do
					(
						local propValue = getProperty thisUiBlock attrName

						attrNameElem = xmlDoc.createElement (attrName as string)
						--format ("attrNameElem "+(attrName AS STRING)+" made"+"\n")
						local theAttr = xmlDoc.createAttribute "value" --name of the attribute	
						
						if (attrName as string) == "rolloutName" then
						(
							theAttr.value = (thisRolloutName as string)
						)
						else
						(
							if (attrName as string) == "ownerObject" then
							(
								theAttr.value = (holderObj as string)
							)
							else
							(
								theAttr.value = (propValue as string) --value of the attribute
							)
						)
						attrNameElem.setAttributeNode theAttr
					pBlockTypeElem.appendChild attrNameElem
					)

				attrNameParamElem.appendChild pBlockTypeElem

					attrNameParamElem.appendChild pBlockTypeElem

				rolloutNameParamElem.appendChild attrNameParamElem			

			)
			holderObjElem.appendChild rolloutNameParamElem
		)
		custAttrElement.appendChild holderObjElem				
-- 		format "---e--------------------------------------------\n"
	)
	xmlRoot.appendChild custAttrElement
)


fn RSTA_outputLookAtData xmlFileToParse xmlDoc xmlRoot= 
(
	--format ("Inserting Look At data to : "+(xmlFileToParse as string)+"\n")
	

	--ok we need to make the lookat root
	lookAtRoot = xmlDoc.createElement "lookAtControllers" --ie the element name
	
	/**
lookAtProperties = #(
	#(), --property Name
	#(), --property value
	#() --targetObj
	#() -- weights
	#() --lookAtKey
	)		
	***/
	
	for la = 1 to final_lookAtData.count do 
	(
	
		dataArray = final_lookAtData[la]
		
		lookAtKey = dataArray[5][1]	
	
		local lookAtKeyElem = xmlDoc.createElement lookAtKey
		
			for prop = 1 to dataArray[1].count do 
			(
				local propName = dataArray[1][prop]
				local propVal = dataArray[2][prop]
				
				local propElem = xmlDoc.createElement propName
				local propAttr = xmlDoc.createAttribute ("value")
				propAttr.value = propVal
				propElem.setAttributeNode propAttr
				
				lookAtKeyElem.appendChild propElem
			)
			
-- 					local targetRootElem = xmlDoc.createElement "targets"
-- 					
-- 					for tgt = 1 to dataArray[3].count do 
-- 					(
-- 						local targetElem = xmlDoc.createElement "targetObject"
-- 						local targetAttr = xmlDoc.createAttribute "value"
-- 						targetAttr.value = dataArray[3][tgt]
-- 						targetElem.setAttributeNode targetAttr
-- 						
-- 						targetRootElem.appendChild targetElem
-- 						
-- 						local weightElem = xmlDoc.createElement "weight"
-- 						local weightAttr = xmlDoc.createAttribute "value"
-- 						weightAttr.value = dataArray[4][tgt]
-- 						weightElem.setAttributeNode weightAttr
-- 						
-- 						targetRootElem.appendChild weightElem
-- 					)
-- 					
-- 					lookAtKeyElem.appendChild targetRootElem

		for tgt = 1 to dataArray[3].count do 
		(
			local targetElem = xmlDoc.createElement "targetObject"
			
			local targetAttr = xmlDoc.createAttribute "targetObjName"
			targetAttr.value = dataArray[3][tgt]
			targetElem.setAttributeNode targetAttr	

			local weightAttr = xmlDoc.createAttribute "targetWeight"
			weightAttr.value = dataArray[4][tgt]
			targetElem.setAttributeNode weightAttr	

			lookAtKeyElem.appendChild targetElem				
		)
				
		lookAtRoot.appendChild lookAtKeyElem
				
		xmlRoot.appendChild lookAtRoot
	
	)
)

fn RSTA_outputSpringData xmlFileToParse xmlDoc xmlRoot = 
(
	--format ("Inserting spring data to : "+(xmlFileToParse as string)+"\n")

	foundSpringRootElement = xmlDoc.createElement "springDrivenObjects" --ie the element name

	for spr = 1 to final_springData.count do 
	(
		springDataArray = final_springData[spr]
	
		--now we need to add the holderObj
		--format ("holderObjElement: "+(springDataArray[1][1])+"\n")
		holderObjElement = xmlDoc.createElement ( toLower (springDataArray[1][1]))
		
		transTypeElement = xmlDoc.createElement ( toLower (springDataArray[2][1]))

		for spd = 1 to springDataArray[3].count do 
		(
			
			paramName = springDataArray[3][spd]
				--format ("paramName: "+(paramName)+"\n")
			paramValue = springDataArray[4][spd]
				--format ("paramValue: "+(paramValue as string)+"\n")
			
			local paramNameElem = xmlDoc.createElement (paramName as string) --name of the attribute
				--format ("paramNameElem "+paramName+"\n")
			
			local paramValueAttr = xmlDoc.createAttribute ("value") --name of the attribute
				--format ("paramValueAttr "+"value"+"\n")
			paramValueAttr.value = (paramValue) --value of the attribute
				--format ("value set to "+paramValue+"\n")
			
			paramNameElem.setAttributeNode paramValueAttr
				--format ("\t\t"+"appended "+paramName+" to "+springDataArray[1][1]+"\n")
			transTypeElement.appendChild paramNameElem			
		)
		
		holderObjElement.appendChild transTypeElement
		
		--format ("\t"+"appended "+springDataArray[1][1]+" to "+(holderObjElement as string)+"\n")
		foundSpringRootElement.appendChild holderObjElement
				
		xmlRoot.appendChild foundSpringRootElement
	)
)


fn RSTA_outputExpressionData xmlFileToParse xmlDoc xmlRoot = 
(
	format ("Inserting expression data to : "+(xmlFileToParse as string)+"\n")
	
	dataToAddElement = xmlDoc.createElement "expressionDrivenObjects" --ie the element name

	expressionDrivers = #()
	
	--format ("final_expressionData.count: "+(final_expressionData.count as string)+"\n" )
	
	for expr = 1 to final_expressionData.count do 
	(	
		try
		(
			--format ("Expression number "+(expr as string)+"\n")		
			dataArray = final_expressionData[expr]
			
			--format ("dataArray: "+(dataArray as string)+"\n")
			
			local drivenObj = xmlDoc.createElement "drivenObject"
			--format ("Created "+"drivenObject"+"\n")
			
			local drivenObjNameElem = xmlDoc.createElement ("drivenObjectName") --name of the attribute
			--format ("Created "+"drivenObjectName"+"\n")
			local drivenObjName = xmlDoc.createAttribute ("value") --name of the attribute
			--format ("Created "+"value"+"\n")
				--RSTA_debug--format ("Added attribute: "+(attrName)+"\n")
				drivenObjName.value = (dataArray[1][1]) --value of the attribute
				--format ("set drivenObjName.value to "+(dataArray[1][1] as string)+"\n")
			
	-- 			format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
				drivenObjNameElem.setAttributeNode drivenObjName	
				--format ("Set attribute on drivenObjectName to : "+( (dataArray[1][1])  as string)+"\n")
				drivenObj.appendChild drivenObjNameElem
			
			
			local drivenAxisElem = xmlDoc.createElement ("drivenAxis") --name of the attribute
			local drivenAxis = xmlDoc.createAttribute ("value") --name of the attribute
				--RSTA_debug--format ("Added attribute: "+(attrName)+"\n")
				drivenAxis.value = (dataArray[2][1]) --value of the attribute
				----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
				drivenAxisElem.setAttributeNode drivenAxis
				drivenObj.appendChild drivenAxisElem
			
				if dataArray[2][1] == "LookAt" do
				(
					local lookAtKey = dataArray[7][1]
					local lookAtKeyElem = xmlDoc.createElement ("lookAtKey")
					local lookAtKeyAttr = xmlDoc.createAttribute ("value")
					--format ("Setting lookatKey to "+(lookAtKey as string)+"\n")
					lookAtKeyAttr.value = (lookAtKey as string)
					lookAtKeyElem.setAttributeNode lookAtKeyAttr
					
					drivenObj.appendChild lookAtKeyElem
				)	

			for i = 1 to dataArray[3].count do 
			(
				local drivingObjNameElem = xmlDoc.createElement ("drivingObj")
				----format "\n----------------------\n"
				----format ("B"+(i as string)+"\n")
				drivingObjNameStr = dataArray[3][i]
					----format ("drivingObjNameStr: "+(drivingObjNameStr as string)+"\n")
				drivingAxisStr = dataArray[4][i]
					----format ("drivingAxisStr: "+(drivingAxisStr as string)+"\n")
				drivingNameStr = dataArray[5][i]
					----format ("drivingNameStr: "+(drivingNameStr as string)+"\n")
				
				if (dataArray[6][i] as string) != "undefined" do 
				(
					drivingRolloutNameStr = (dataArray[6][i] as string)
						----format ("drivingRolloutNameStr: "+(drivingRolloutNameStr as string)+"\n")
				)
				
				if (dataArray[8][i] as string) != "undefined" do 
				(
					drivingControllerNameStr = (dataArray[8][i] as string)
						----format ("drivingControllerNameStr: "+(drivingControllerNameStr as string)+"\n")
				)
				
				local drivingObjName = xmlDoc.createAttribute ("objName") --name of the attribute
				drivingObjName.value = (drivingObjNameStr) --value of the attribute
				
				local drvOb = getNodeByName drivingObjNameStr
				
				appendIfUnique expressionDrivers drvOb
				
				----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
				drivingObjNameElem.setAttributeNode drivingObjName
							
				if drivingAxisStr != undefined do 
				(
					local driverScalar = xmlDoc.createAttribute ("objDriverController") --name of the attribute
					driverScalar.value = (drivingAxisStr) --value of the attribute
					----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
					drivingObjNameElem.setAttributeNode driverScalar	
				)
				
				if drivingNameStr != undefined do
				(
					local driverScalarName = xmlDoc.createAttribute ("objScalarName")
					driverScalarName.value = drivingNameStr

					drivingObjNameElem.setAttributeNode driverScalarName
				)
				
				if drivingRolloutNameStr != undefined do
				(
					local rolloutName = xmlDoc.createAttribute ("objRolloutName")
					rolloutName.value = drivingRolloutNameStr

					drivingObjNameElem.setAttributeNode rolloutName
				)	

				if drivingControllerNameStr != undefined do
				(
					local contrName = xmlDoc.createAttribute ("objControllerName")
					contrName.value = drivingControllerNameStr

					drivingObjNameElem.setAttributeNode contrName
				)

				drivenObj.appendChild drivingObjNameElem
			)
			
			if dataArray[7][1] != undefined do 
			(
				--<ExpressionString  package = “3dsmax” value="1+20" />
				local expStringElem = xmlDoc.createElement ("ExpressionString")
				
				local packageAttr = xmlDoc.createAttribute ("package")
				local packageVal = ""
				if dataArray[9][1] != undefined do 
				(
					packageVal = (dataArray[9][1] as string)
				)
				packageAttr.value = packageVal
				
				expStringElem.setAttributeNode packageAttr
				
				local expString = xmlDoc.createAttribute ("value") --name of the attribute
				expString.value = dataArray[7][1]			
					
				expStringElem.setAttributeNode expString
				
				drivenObj.appendChild expStringElem
			)
			
			
			
			dataToAddElement.appendChild drivenObj		
		)		
		catch
		(
			format ("Something failed during expression writing. Possibly LookAts.\n")
		)
	)
	
	xmlRoot.appendChild dataToAddElement
	
	format ("Returning "+(expressionDrivers as string)+"\n")
	
	return expressionDrivers
)

fn RSTA_insertObjDataToXml xmlFileToParse elementToInsertTo dataArray = 
(
	/**
	FUNCTION TO INSERT OBJECT DATA
	TO THE expressionDrivenObjects SECTION
	OF THE EXPRESSION XML
	**/
	
	/**this will take an array of data of the form:
	DrivenObjName
	DrivenAxis
	DrivingObjectName
	DriverScalars
	ExpString
	**/
	
-- 	--format ("xmlFileToParse: "+(xmlFileToParse as string)+"\n\n\n\n\n\n")
	--format ("Inserting object data to : "+(xmlFileToParse as string)+"\n")
	
-- 	local xmlDoc = XMlDocument()
-- 	xmlDoc.init()
-- 	xmlDoc.load ( xmlFileToParse )
-- 	local xmlRoot = xmlDoc.document.DocumentElement
	

-- 	local foundElementList = xmlRoot.getElementsByTagName ( elementToInsertTo )
-- 	local foundElement = foundElementList.itemof(0)
	
	local foundElement = RSTA_doesXmlElementExist xmlRoot elementToInsertTo
	----format ("elementToInsertTo "+elementToInsertTo+" found: "+(foundElement as string)+"\n")
	
	local dataToAddElement = undefined
	
	if foundElement == undefined then
	(
		----format ("A"+"\n")
		--ok we need to make the element
		--if this element doesnt exist then we can make everything from scratch
		local dataToAddElement = xmlDoc.createElement (elementToInsertTo as string) --ie the element name
		
		local drivenObj = xmlDoc.createElement "drivenObject"
		
		local drivenObjNameElem = xmlDoc.createElement ("drivenObjectName") --name of the attribute
		local drivenObjName = xmlDoc.createAttribute ("value") --name of the attribute
			--RSTA_debug--format ("Added attribute: "+(attrName)+"\n")
			drivenObjName.value = (dataArray[1][1]) --value of the attribute
			----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
			drivenObjNameElem.setAttributeNode drivenObjName	
			drivenObj.appendChild drivenObjNameElem
		
		
		local drivenAxisElem = xmlDoc.createElement ("drivenAxis") --name of the attribute
		local drivenAxis = xmlDoc.createAttribute ("value") --name of the attribute
			--RSTA_debug--format ("Added attribute: "+(attrName)+"\n")
			drivenAxis.value = (dataArray[2][1]) --value of the attribute
			----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
			drivenAxisElem.setAttributeNode drivenAxis
			drivenObj.appendChild drivenAxisElem
		
			if dataArray[2][1] == "LookAt" do
			(
				local lookAtKey = dataArray[7][1]
				local lookAtKeyElem = xmlDoc.createElement ("lookAtKey")
				local lookAtKeyAttr = xmlDoc.createAttribute ("value")
				lookAtKeyAttr.value = (lookAtKey as string)
				lookAtKeyElem.setAttributeNode lookAtKeyAttr
				
				drivenObj.appendChild lookAtKeyElem
			)

-- 		local drivingObjNameElem = xmlDoc.createElement ("drivingObj")
-- 		local driverScalarElem = xmlDoc.createElement ("driverScalar")
-- 		local driverScalarNameElem = xmlDoc.createElement ("driverScalarName")
		for i = 1 to dataArray[3].count do 
		(
			local drivingObjNameElem = xmlDoc.createElement ("drivingObj")
			
			----format ("B"+(i as string)+"\n")
			drivingObjNameStr = dataArray[3][i]
-- 				--format ("drivingObjNameStr: "+(drivingObjNameStr as string)+"\n")
			drivingAxisStr = dataArray[4][i]
-- 				--format ("drivingAxisStr: "+(drivingAxisStr as string)+"\n")
			drivingNameStr = dataArray[5][i]
-- 				--format ("drivingNameStr: "+(drivingNameStr as string)+"\n")
			
			
			local drivingObjName = xmlDoc.createAttribute ("objName") --name of the attribute
			drivingObjName.value = (drivingObjNameStr) --value of the attribute
			----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
			drivingObjNameElem.setAttributeNode drivingObjName
						
			if drivingAxisStr != undefined do 
			(
				local driverScalar = xmlDoc.createAttribute ("objDriverController") --name of the attribute
				driverScalar.value = (drivingAxisStr) --value of the attribute
				----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
				drivingObjNameElem.setAttributeNode driverScalar	
			)
			
			if drivingNameStr != undefined do
			(
				local driverScalarName = xmlDoc.createAttribute ("objScalarName")
				driverScalarName.value = drivingNameStr

				drivingObjNameElem.setAttributeNode driverScalarName
			)
			
			drivenObj.appendChild drivingObjNameElem
		)
		
		if dataArray[6][1] != undefined do 
		(
			local expStringElem = xmlDoc.createElement ("ExpressionString")
			local expString = xmlDoc.createAttribute ("value") --name of the attribute
			expString.value = dataArray[6][1]
			expStringElem.setAttributeNode expString
			
			drivenObj.appendChild expStringElem
		)
		
		dataToAddElement.appendChild drivenObj
	)
	else
	(
		--ok we need to append to the element
		
		--this means we have to check for sub items
		
		local dataToAddElement = foundElement
		
		--we always want to add new driven object elements
		
		--now we need to see if we can find a driven object present.
-- 		local drivenObj = RSTA_doesXmlElementExist dataToAddElement "drivenObject"
		
			----format ("C"+"\n")
			local drivenObj = xmlDoc.createElement "drivenObject"
			
			--if the drivenObj doesnt exist then none of the other bits will exist either
			
			local drivenObjNameElem = xmlDoc.createElement ("drivenObjectName") --name of the attribute
			local drivenObjName = xmlDoc.createAttribute ("value") --name of the attribute
					--RSTA_debug--format ("Added attribute: "+(attrName)+"\n")
					drivenObjName.value = (dataArray[1][1]) --value of the attribute
					----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
					drivenObjNameElem.setAttributeNode drivenObjName	
					drivenObj.appendChild drivenObjNameElem
				
				
				local drivenAxisElem = xmlDoc.createElement ("drivenAxis") --name of the attribute
				local drivenAxis = xmlDoc.createAttribute ("value") --name of the attribute
					--RSTA_debug--format ("Added attribute: "+(attrName)+"\n")
					drivenAxis.value = (dataArray[2][1]) --value of the attribute
					----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
					drivenAxisElem.setAttributeNode drivenAxis
					drivenObj.appendChild drivenAxisElem
				
				if dataArray[2][1] == "LookAt" do
				(
					local lookAtKey = dataArray[7][1]
					local lookAtKeyElem = xmlDoc.createElement ("lookAtKey")
					local lookAtKeyAttr = xmlDoc.createAttribute ("value")
					lookAtKeyAttr.value = (lookAtKey as string)
					lookAtKeyElem.setAttributeNode lookAtKeyAttr
					
					drivenObj.appendChild lookAtKeyElem
				)


				for i = 1 to dataArray[3].count do 
				(
					local drivingObjNameElem = xmlDoc.createElement ("drivingObj")
					
					drivingObjNameStr = dataArray[3][i]
-- 						--format ("drivingObjNameStr: "+(drivingObjNameStr as string)+"\n")
					drivingAxisStr = dataArray[4][i]
-- 						--format ("drivingAxisStr: "+(drivingAxisStr as string)+"\n")
					drivingNameStr = dataArray[5][i]
-- 						--format ("drivingNameStr: "+(drivingNameStr as string)+"\n")
					
					local drivingObjName = xmlDoc.createAttribute ("objName") --name of the attribute
					drivingObjName.value = (drivingObjNameStr) --value of the attribute
					----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
					drivingObjNameElem.setAttributeNode drivingObjName
								
					if drivingAxisStr != undefined do 
					(
						local driverScalar = xmlDoc.createAttribute ("objDriverController") --name of the attribute
						driverScalar.value = (drivingAxisStr) --value of the attribute
						----format ("Set attribute to: "+(dataToAdd[3][i] as string)+"\n")
						drivingObjNameElem.setAttributeNode driverScalar	
					)
					
					if drivingNameStr != undefined do
					(
						local driverScalarName = xmlDoc.createAttribute ("objScalarName")
						driverScalarName.value = drivingNameStr

						drivingObjNameElem.setAttributeNode driverScalarName
					)
					
					drivenObj.appendChild drivingObjNameElem
				)
		
				if dataArray[6][1] != undefined do 
				(
					local expStringElem = xmlDoc.createElement ("ExpressionString")
					local expString = xmlDoc.createAttribute ("value") --name of the attribute
					expString.value = dataArray[6][1]
					expStringElem.setAttributeNode expString
					
					drivenObj.appendChild expStringElem
				)
				
				dataToAddElement.appendChild drivenObj

		
	)
	
	--now we'll see if theres already a CustomAttributeData element.
	--if so we want to add before it.
-- 	local foundCaElement = RSTA_doesXmlElementExist xmlRoot "customAttributeData"
-- 	
-- 	if foundCaElement == undefined then
-- 	(

-- 		xmlRoot.appendChild dataToAddElement
-- 	)
-- 	else
-- 	(
-- 		xmlRoot.InsertBefore dataToAddElement foundCaElement
-- 	)
-- 	
	local foundCaElement = RSTA_doesXmlElementExist xmlRoot "customAttributeData"
	
	if foundCaElement == undefined then
	(
		--if ca section cant be found
		--then we see if spring section is there
-- 		if spring section is, then we insert before that
-- 			otherwise we append to root
		
		
		local foundSpringElement = RSTA_doesXmlElementExist xmlRoot "springDrivenObjects"
		
		if foundSpringElement == undefined then
		(
			--ok no ca or psring found so append to root
			
			----format (("Expression driven. Adding to root as we cant find SpringDriven or Custom Attrbutes")+"\n")
			xmlRoot.appendChild dataToAddElement
		)
		else
		(
			--springs found so insert before
			----format (("Expression driven. Iniserting before springs as we could find them but no custom attrbiutes.")+"\n")
			xmlRoot.InsertBefore dataToAddElement foundSpringElement
		)
	)
	else
	(
		--i think we can just insert before the ca element here....
		
		----format (("ExpressionDriven. Inserting before custom attributes as we found that but no springs")+"\n")		
		xmlRoot.InsertBefore dataToAddElement foundCaElement
	)	
	
-- 	xmlDoc.save(xmlFileToParse)	
)



fn RSTA_queryExpressionInput scalarTargets = 
(
	/** this function queries the object hierarchy to see if any of the scalar targets are not
	part of the character hierarchy. If they are not part of this hierarchy then we need to add 
	these scalar taregts to the missingDriverObjects array, which we can then use to build a list
	of objects which need regenerating on import.
	**/

	----format ("Querying expression input for "+(scalarTargets as string)+"\n")
	
	local obName = filterstring (scalarTargets as string) "."
	obName = obName[1]
	obName = (substring obName 2 -1)
	
-- 	format ("Testing for "+(obName)+"."+"\n")
	
	local ob = getNodeByName obName

	----format ("obName: "+(obName as string)+"\n")
	
	local foundObj = false

	--first off we need to generate the hierArray

	local rootObj = getNodeByName "Dummy01"

	if gOverRideRootFind != undefined do
	(
		rootObj = gOverRideRootFind
	)

	if rootObj != undefined then
	(
		local hierArray = #() --array of all chidlren of root Obj

		append hierArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren		

		hierArray = RSTA_getAllChildren rootObj arr:hierArray#()	

		for i in hierArray do 
		(
			if ob == i do 
			(
				foundObj = true
			)
		)
		
		--print ("foundObj: "+(foundObj as string))
		
		if foundObj == false do 
		(
			--ok this object has not been output to the hierarchy regeneration file so we need to add it to the missing nodes file
			--so the import will fail and prompt the user to manually merge them
			
	 		--format ("Adding "+ob.name+" to missingDriverObjects array"+"\n")
			appendIfUnique missingDriverObjects ob		
		)
	)
	else
	(
		format ("QUITTING OUT! Dummy01 not found, we cannot continue"+"\n")
		messagebox ("QUITTING OUT! Dummy01 not found, we cannot continue") beep:true title:"WARNING!"
		break()
	)
)




fn RSTA_queryCustomAttr attrObjArray = 
(
-- 		local storedAttrData = #(
-- 			#(), --paramblock Data
-- 			#(), -- uiItem data
-- 			#(), --attribute definition
-- 			#() --definition name i.e. rollout name
-- 		)	
		local storedAttrData = #(	
-- 			#(), -- holder object
-- 			#(), -- rolloutName
-- 			#(), --array of paramblocks
-- 			#(), -- array of uiData
-- 			#() --array of definition
		)
	for attrObj in attrObjArray do 
	(
		--format ("Parsing custom attributes on "+attrObj.name+"....\n")
		--OK WE NEED TO ADD THIS CUSTOM ATTRIBUTE DATA 
-- 		local storedAttrData = #(
-- 			#(), --paramblock Data
-- 			#(), -- uiItem data
-- 			#(), --attribute definition
-- 			#() --definition name i.e. rollout name
-- 		)				

		bTime = timestamp()
		
		storedAttrData = RSTA_getAttrDataFromCustomAttrDefinition attrObj storedAttrData
		beTime = timestamp()

		format ("Parsing custom attributes on "+attrObj.name+" took % seconds\n") ((beTime - bTime) / 1000.0)		

-- 		for i = 1 to storedAttrData[1].count do 
-- 		(
-- 			format (("storedAttrData[1]["+(i as string)+"]: ")+(storedAttrData[1][i] as string)+"\n")
-- 		)

-- 		final_customAttrData = storedAttrData
	)
-- 	for i = 1 to storedAttrData[1].count do 
-- 	(
-- 		format (("storedAttrData[1]["+(i as string)+"]: ")+(storedAttrData[1][i] as string)+"\n")
-- 	)

	final_customAttrData = storedAttrData
		
	return final_customAttrData
)

-- 	fn parseAllCustomAttributes scalarTargets = 
-- 	(
-- 		--NOT USED
-- 		for i in scalarTargets do 
-- 		(
-- 			--format (i.name+"\n")
-- 		)
-- 		
-- 		objectsToIgnore = #( --this is a list of objects which due to legacy data we have to force ignore attribute collection
-- 			"Ambient_UI"		
-- 			)
-- 		
-- 		stCount = scalarTargets.count 
-- 		
-- 	-- 		for st = 1 to stCount do 
-- 	-- 		(
-- 	-- 			local storedAttrData = #(
-- 	-- 				#(), --paramblock Data
-- 	-- 				#(), -- uiItem data
-- 	-- 				#(), --attribute definition
-- 	-- 				#()--, --definition name i.e. rollout name
-- 	-- 	-- 			#() --attrObj
-- 	-- 				)				
-- 	-- 			
-- 	-- 			local attrObj = scalarTargets[st]
-- 	-- 			
-- 	-- 			ignoreThisNode = false
-- 	-- 				
-- 	-- 			for ignore = 1 to objectsToIgnore.count do 
-- 	-- 			(
-- 	-- 				if attrObj.name == objectsToIgnore[ignore] then
-- 	-- 				(
-- 	-- 					ignoreThisNode = true
-- 	-- 				)
-- 	-- 			)
-- 	-- 			
-- 	-- 			if ignoreThisNode != true then 
-- 	-- 			(
-- 	-- 				
-- 	-- 				bTime = timestamp()
-- 	-- 	-- 			append storedAttrData[5] attrObj
-- 	-- 				
-- 	-- 				local storedAttrData = RSTA_getAttrDataFromCustomAttrDefinition attrObj storedAttrData
-- 	-- 				beTime = timestamp()
-- 	-- 				--format "RSTA_getAttrDataFromCustomAttrDefinition took % seconds\n" ((beTime - bTime) / 1000.0)		
-- 	-- 				
-- 	-- 			)
-- 	-- 			else
-- 	-- 			(
-- 	-- 				--messagebox ("Skipping "+attrObj.name) beep:true
-- 	-- 			)
-- 	-- 		)				
-- 		
-- 			--try and find which is the biggest definition so we can write it first
-- 			--this is because the more data in the xml we need to parse through before adding to the xml the slower!
-- 	-- 		storedAttrData = sortAttrArrayBySizeOfIndex3 storedAttrData	
-- 		
-- 		for st = 1 to stCount do 
-- 	-- 	(
-- 		
-- 	-- 	for st = 1 to storedAttrData[3].count do 
-- 		(
-- 			local sTime = timestamp()

-- 			local attrObj = scalarTargets[st]
-- 			--local attrObj = storedAttrData[5][st]
-- 	-- 		
-- 			--format ((st as string)+" / "+(stCount as string)+": "+attrObj.name+"\n")
-- 			
-- 			local ignoreThisNode = false
-- 			
-- 			for ignore = 1 to objectsToIgnore.count do 
-- 			(
-- 				if attrObj.name == objectsToIgnore[ignore] then
-- 				(
-- 					ignoreThisNode = true
-- 				)
-- 			)
-- 	-- 		
-- 			if ignoreThisNode != true then 
-- 			(
-- 				local storedAttrData = #(
-- 					#(), --paramblock Data
-- 					#(), -- uiItem data
-- 					#(), --attribute definition
-- 					#() --definition name i.e. rollout name
-- 					)				
-- 				
-- 				bTime = timestamp()
-- 				local storedAttrData = RSTA_getAttrDataFromCustomAttrDefinition attrObj storedAttrData
-- 				beTime = timestamp()
-- 				--format "RSTA_getAttrDataFromCustomAttrDefinition took % seconds\n" ((beTime - bTime) / 1000.0)		
-- 				
-- 				appendIfUnique final_customAttrData storedAttrData
-- 				
-- 	-- 			

-- 	-- 						
-- 	-- 					)
-- 	-- 					else
-- 	-- 					(
-- 	-- 						--format ("FOUND A RESET SO SKIPPING"+"\N")
-- 	-- 					)
-- 	-- 				)
-- 	-- 			)
-- 	-- 			beTime = timestamp()
-- 	-- 			--format "Writing to xml took % seconds\n" ((beTime - bTime) / 1000.0)			
-- 			
-- 			)
-- 			else
-- 			(
-- 				--format ("Skipping attribute collection on "+attrObj.name+"\n")
-- 			)
-- 			
-- 			eTime = timeStamp()
-- 			
-- 			--format "Parsing Attributes took % seconds\n" ((eTime - sTime) / 1000.0)		
-- 			--format "\n"
-- 		)
-- 		--)	
-- 	)

fn RSTA_readExpression controller contIndex contType = 
(
	/**
	FUNCTION TO PARSE DATA FROM AN EXPRESSION
	CONTROLLER
	**/
-- format ("Expression found on "+(controller as string)+"\n")	
	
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
	#(), -- 5 the scalar Names	
	#(), --6 rollout Name
	#(), --7 Expression String
	#(), --8 name of controller in ui
	#() --9 package
	)
	
-- 		format ("theExprStr: "+(theExprStr as string)+"END"+"\n")
	
	if ((theExprStr as string) == "0\n") or ((theExprStr as string) == "0")  then --check to see if the expression actually has shit in it.
	(
		format ("Expression on "+((exprForMaxObject controller explicitNames:true) as string)+" is a "+"\""+"0"+"\""+". Skipping..."+"\n")
	)
	else
	(
		--format ("ExprString: "+theExprStr+"\n")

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
		
-- format ("Read Expression may need controllerName incrementation reworking...\n")		
--		cnControllerName = (cnControllerName+"_"+(contIndex as string)) 
					
		----format ("controllerName: "+(cNcontrollerName as string)+"\n")				

		
		local theScalarCount = controller.numScalars()
		
		if specificDriverNode == undefined then
		(
			--RSTA_debug format ("Found "+(theScalarCount  as string)+" scalar controllers"+"\n")
			
			if theScalarCount != 4 then --need to remember there are always 4 for ticks, frames, secs and normalised-time
			(
				for i = 5 to theScalarCount do
				(
					--get scalar names

					local thisScalarName = controller.GetScalarName i
					--format ("thisScalarName: "+thisScalarName+"\n")
					appendIfUnique exprScalarNames thisScalarName
										
					append scalarData[1] thisScalarName
					--get scalar targets
					local thisScalarTgt = undefined
					
					try ( --this will stop crashes for scalars which are broken/constants
					thisScalarTgt = controller.GetScalarTarget thisScalarName asController:true
						)catch(
						thisData = #(
							obj,
							thisScalarName,
							fullCont
							)
						appendIfUnique invalidScalarTargets thisData
	-- 					break()
					)

					--if we get caught here on custom attributes it is usally because they havent had an actual controller added on them.
					
					if thisScalarTgt == undefined  do
					(
						--format ("WARNING! "+thisScalarTgtStr+" does not appear to have a valid controller."+"\n") 
						messagebox ("WARNING! "+thisScalarTgtStr+" does not appear to have a valid controller.") beep:true
					)

					local thisScalarTgtCont = exprformaxobject thisScalarTgt explicitNames:true

					if thisScalarTgtCont == "<<Float Limit instance>>" do 
					(
						thisData = #(
							obj,
							thisScalarName,
							fullCont
							)
						appendIfUnique invalidScalarTargets thisData					
					)
						
					appendIfUnique scalarTargets thisScalarTgtCont
					
					append ScalarData[2] thisScalarTgtCont

					RSTA_queryExpressionInput thisScalarTgtCont			
					
					tgFlt = filterString (thisScalarTgtCont as string) "."
					
					if (substring tgFlt[1] 2 -1) == "Head_WA-000" do 
					(
						messagebox ("Found Head_WA-000"+"\n"+"via:\n"+(thisScalarTgtCont as string)) beep:true
					)
				)
			)	
			else
			(
				----format ("only 4 scalars\n")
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
						--RSTA_debugformat ("WOO -   "+((substring filteredController[i] 2 (filteredController[i].count - 1))+" == "+controllerToFindArray[c] )+"\n")
						expCont = filteredController[i]
						--RSTA_debugformat ("Set expCont to "+(expCont)+"\n")
						
						append dataArray[2] expCont
					)
				)
			)

			local expObj = filteredController[1]
			
			if (substring expObj 1 1) == "$" do
			(
				expObj = (substring expObj 2 -1)
				append dataArray[1] expObj
			)
			
			for sct = 1 to ScalarData[2].count do
			(
				local actualController = ScalarData[2][sct]
				
				local filteredController = (filterString (actualController as string) ".")				
				
				local drvObj = filteredController[1]
							
				if (substring drvObj 1 1) == "$" do
				(
					drvObj = (substring drvObj 2 -1)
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
			append dataArray[7] theExprStr
		
			append dataArray[9] "3dsMax"
			--now we're gonna try and just add this dataArray into a global array which we can later poll and write all at once

			if theExprStr != "0" then
			(
				if theExprStr != "0.0" then
				(
					append final_expressionData dataArray
				)
			)
		)
		else
		(
			--RSTA_debug format ("Found "+(theScalarCount  as string)+" scalar controllers"+"\n")
			
			if theScalarCount != 4 then --need to remember there are always 4 for ticks, frames, secs and normalised-time
			(
				for i = 5 to theScalarCount do
				(
					--get scalar names

					local thisScalarName = controller.GetScalarName i
					
					scTarget = exprForMaxObject (controller.GetScalarTarget thisScalarName asController:False) explicitNames:true
					
					scTargetNameStr = filterString scTarget "."
					scTargetName = substring scTargetNameStr[1] 2 -1
					if scTargetName == specificDriverNode.name do
					(
						--format ("thisScalarName: "+thisScalarName+"\n")
						appendIfUnique exprScalarNames thisScalarName
											
						append scalarData[1] thisScalarName
						--get scalar targets
						local thisScalarTgt = undefined
						
						try ( --this will stop crashes for scalars which are broken/constants
						thisScalarTgt = controller.GetScalarTarget thisScalarName asController:true
							)catch(
							thisData = #(
								obj,
								thisScalarName,
								fullCont
								)
							appendIfUnique invalidScalarTargets thisData
		-- 					break()
						)

						--if we get caught here on custom attributes it is usally because they havent had an actual controller added on them.
						
						if thisScalarTgt == undefined  do
						(
							--format ("WARNING! "+thisScalarTgtStr+" does not appear to have a valid controller."+"\n") 
							messagebox ("WARNING! "+thisScalarTgtStr+" does not appear to have a valid controller.") beep:true
						)

						local thisScalarTgtCont = exprformaxobject thisScalarTgt explicitNames:true

						if thisScalarTgtCont == "<<Float Limit instance>>" do 
						(
							thisData = #(
								obj,
								thisScalarName,
								fullCont
								)
							appendIfUnique invalidScalarTargets thisData					
						)
							
						appendIfUnique scalarTargets thisScalarTgtCont
						
						append ScalarData[2] thisScalarTgtCont

						--RSTA_queryExpressionInput thisScalarTgtCont			
						
						tgFlt = filterString (thisScalarTgtCont as string) "."
						
						if (substring tgFlt[1] 2 -1) == "Head_WA-000" do 
						(
							messagebox ("Found Head_WA-000"+"\n"+"via:\n"+(thisScalarTgtCont as string)) beep:true
						)
					)
				)
			)	
			else
			(
				----format ("only 4 scalars\n")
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
						--RSTA_debugformat ("WOO -   "+((substring filteredController[i] 2 (filteredController[i].count - 1))+" == "+controllerToFindArray[c] )+"\n")
						expCont = filteredController[i]
						--RSTA_debugformat ("Set expCont to "+(expCont)+"\n")
						
						append dataArray[2] expCont
					)
				)
			)

			local expObj = filteredController[1]
			
			if (substring expObj 1 1) == "$" do
			(
				expObj = (substring expObj 2 -1)
				append dataArray[1] expObj
			)
			
			for sct = 1 to ScalarData[2].count do
			(
				local actualController = ScalarData[2][sct]
				
				local filteredController = (filterString (actualController as string) ".")				
				
				local drvObj = filteredController[1]
							
				if (substring drvObj 1 1) == "$" do
				(
					drvObj = (substring drvObj 2 -1)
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
			append dataArray[7] theExprStr
		
			append dataArray[9] "3dsMax"
			--now we're gonna try and just add this dataArray into a global array which we can later poll and write all at once

			if theExprStr != "0" then
			(
				if theExprStr != "0.0" then
				(
					append final_expressionData dataArray
				)
			)
			
		)
	)
)



fn RSTA_readLookAt obj controller = 
(
	/**
	FUNCTION TO PARSE LOOKAT DATA ON A CONTROLLER
	**/
format ("Lookat found on "+obj.name+"\n")
	
	--print ""
	
	--first of we'll get the number of lookats
	
	lookAtTargets = #(
		#(), --target node
		#() -- target weight
		)
		
-- 	local dataArray = #(
-- 	#(), --DrivenObject name
-- 	#(), --Driven Axis
-- 	#(), --Driving ObjectName - as an array
-- 	#(), --DriverScalars - as an array (this must match with the same index for driving object ie index 4 of this must be a scalar pointing to something on index 4 of dataArray[3]
-- 	#(), -- the scalar Names	
-- 	#(), --ExpString		
-- 	#() --lookat key
-- 	)
	
		local dataArray = #(
		#(), --DrivenObject name 1
		#(), --Driven Axis 2
		#(), --Driving ObjectName - as an array 3
		#(), --DriverScalars - as an array (this must match with the same index for driving object ie index 4 of this must be a scalar pointing to something on index 4 of dataArray[3] 4
		#(), -- the scalar Names	 5
		#(), --rollout Name 6
		#(), --Expression String 7
		#() --name of controller in ui 8
		
		)	
	
	lookAtProperties = #(
		#(), --property Name
		#(), --property value
		#(), --targetObj
		#(), -- weights
		#() --lookAtKey
		)
	
		
	append dataArray[1] obj.name
	append dataArray[2] "LookAt"		
		
	totalTargets = controller.getNumTargets()
		
	lookAtControllerKey = ((athash16U obj.name) as string) --this is used so we can match lookat expression driven data with the relevant section off attributes

	lookAtControllerKey = ("key_"+lookAtControllerKey)
-- 	append dataArray[7] lookAtControllerKey
	
--format ("Adding lookatKey: "+(lookAtControllerKey as string)+"\n")
	
	for tgt = 1 to totalTargets do 
	(
		targetObj = controller.getNode tgt
		targetWeight = controller.getWeight tgt
		
		append dataArray[3] targetObj.name
		append dataArray[4] undefined
		append dataArray[5] undefined
		append dataArray[6] undefined
-- 		append dataArray[7] undefined
		append dataArray[7] lookAtControllerKey		
		append dataArray[8] undefined
		
		append lookAtProperties[3] targetObj.name
		append ancilliaryLookAtNodes targetObj
		append lookAtProperties[4] (targetWeight as string)
		
		hashNew = ((atHash16U targetObj.name) as string)
-- 		lookAtControllerKey = ((lookAtControllerKey+hashNew) as string)
	)
	

	
	append lookAtProperties[5] lookAtControllerKey
	
	--now we'll get the constraint properties
	
	local lookProperties = getPropNames controller
	
	for p = 1 to lookProperties.count do 
	(
		local pName = lookProperties[p]
		local propValue = getProperty controller pName

		--format ("propValue: "+(propValue as string)+"\n")
		
		if (pName as string) == "weight" do 
		(
-- 			messagebox ("Adjusting "+(propValue as string)+" to "+(propValue[1] as string))
				--format ("Adjusting "+(propValue as string)+" to "+(propValue[1] as string)+"\n")
			propValue = propValue[1]
		)
		
		if (pName as string) == "pickUpNode" do 
		(
			if propValue != undefined then
			(
				propValue = propValue.name
-- 				messagebox ("appending "+(propValue as string))
					thisNode = getNodeByName propValue
				appendIfUnique ancilliaryLookAtNodes thisNode
			)
			else
			(
				propValue = "undefined"
			)
		)
		append lookAtProperties[1] (pName as string)
		append lookAtProperties[2] (propValue as string)
	)	
	
-- 	append lookAtProperties[3] lookAtTargets
	
	--now we'll pass data to write the expressionDrivenObjects section
-- 	append expressionData dataArray
	append final_expressionData dataArray
-- 	RSTA_insertObjDataToXml exprXmlFile "expressionDrivenObjects" dataArray


-- 	append lookAtData lookAtProperties
	append final_lookAtData lookAtProperties
-- 	RSTA_insertLookAtDataToXml exprXmlFile "lookAtControllers" lookAtProperties
	return final_lookAtData
)

fn RSTA_readSpring obj cont transType = 
(
	/**
	THIS WILL PARSE THE CONTROLLER CONT AND DERIVE ALL OF ITS PARAMS
	**/
format ("Spring found on "+obj.name+"\n")
	--obj = name of the object
	--cont = the controller this is on
	--transtype tells us if this is pos/rot/scale
	
	local springDataArray = #(
	#(), --holderObj name
	#(), --translation type
	#(), --parameter names
	#() --parameter values
	)
	
-- 	local dataArray = #(
-- 	#(), --DrivenObject name
-- 	#(), --Driven Axis
-- 	#(), --Driving ObjectName - as an array
-- 	#(), --DriverScalars - as an array (this must match with the same index for driving object ie index 4 of this must be a scalar pointing to something on index 4 of dataArray[3]
-- 	#(), -- the scalar Names	
-- 	#() --ExpString
-- 	
-- 	)	
	
		local dataArray = #(
		#(), --DrivenObject name 1
		#(), --Driven Axis 2
		#(), --Driving ObjectName - as an array 3
		#(), --DriverScalars - as an array (this must match with the same index for driving object ie index 4 of this must be a scalar pointing to something on index 4 of dataArray[3] 4
		#(), -- the scalar Names	 5
		#(), --rollout Name 6
		#(), --Expression String 7
		#() --name of controller in ui 8
		
		)		
	/**
	FOR SPRINGS WE NEED TO ADD DATA INTO THE EXPRESSIONDRIVEN OBJECT
	WE ALSO THEN NEED TO ADD DATA TO THE SPRING ELEMENT BELOW expressionDrivenObjects
	
	THIS SHOULD CONTAIN THE NAME OF THE SPRING (WHICH WILL MATCH WITH THE DATA
	IN THE EXPRESSIONDRIVEN OBJECT SECTION) IF IT IS POS ROT OR SCALE
	**/
	
	
	append springDataArray[1] obj.name
	
	append springDataArray[2] transtype
		
	
	append dataArray[1] obj.name
	append dataArray[2] transType
	append dataArray[3] "SpringNode"
	append dataArray[4] undefined
	append dataArray[5] undefined
	append dataArray[6] undefined
	append dataArray[7] undefined
	append dataArray[8] undefined
	
	local springProperties = getPropNames cont
	
	for p = 1 to springProperties.count do 
	(
		pName = springProperties[p]
		local propValue = getProperty cont pName
	
		--there is some weird .null property as the last property on these controllers so need to skip that one
		if p != ((springProperties.count)) do
		(
			append springDataArray[3] (pName as string)
			append springDataArray[4] (propValue as string)
		)
	)
	
	--now we pass to the RSTA_insertObjDataToXml function
	append final_expressionData dataArray
-- 	RSTA_insertObjDataToXml exprXmlFile "expressionDrivenObjects" dataArray

	--now we pass to the RSTA_insertSpringDataToXml function
	
	append final_springData springDataArray
-- 	RSTA_insertSpringDataToXml exprXmlFile "springDrivenObjects" springDataArray
	
	return final_springData
)

fn RSTA_posXYZ obj = 
(
-- format ("PosXYZ found on "+obj.name+"\n")	
	if classof obj.position.controller as string == RsSpring do
	(

		RSTA_readSpring obj obj.position.controller "Position" 
		appendIfUnique expressionObjects obj
		--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller)
	)
	if classof obj.position.controller as string == Position_XYZ do
	(	
		cont = Float_Expression
		if classof obj.position.controller.X_Position.controller == cont do
		(
			--controller  = ("$'"+obj.name+"'.position.controller.X_Position.controller" as string)
			controller  = obj.position.controller.X_Position.controller
-- 				debugPrint ("Querying expression on "+controller)
			RSTA_readExpression controller undefined 1
			
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller)

		)
		if classof obj.position.controller.Y_Position.controller == cont do
		(
-- 			controller  = ("$'"+obj.name+"'.position.controller.Y_Position.controller" as string)
			controller = obj.position.controller.Y_Position.controller
-- 				debugPrint ("Querying expression on "+controller)
			RSTA_readExpression controller undefined 1
			
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller)
		)	
		if classof obj.position.controller.Z_Position.controller == cont do
		(
-- 			controller  = ("$'"+obj.name+"'.position.controller.Z_Position.controller" as string)
			controller  = obj.position.controller.Z_Position.controller 
-- 				debugPrint ("Querying expression on "+controller)
			RSTA_readExpression controller undefined 1
			
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller)
		)
	)
)

fn RSTA_posList obj = 
(
-- format ("PosList found on "+obj.name+"\n")	
-- 	for i = 2 to obj.position.controller.count do --skip 1st controller as thats the frozen one
	for i = 1 to obj.position.controller.count do 
	(
		cont = obj.position.controller[i].controller 
		if classof obj.position.controller[i].controller == RsSpring do
		(
			--print ("Controller: "+(obj.position.controller[i]  as string))
			
			--RSTA_makeControllerNoneInstanced obj cont 
			RSTA_readSpring obj obj.position.controller[i] "Position" 
				appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller[i])
		)
		if classof obj.position.controller[i].controller == Position_XYZ do
		(
			cont = Float_Expression
			
			if classof obj.position.controller[i].X_Position.controller == cont do
			(
-- 				controller  = ("$'"+obj.name+"'.position.controller["+(i as string)+"].X_Position.controller" as string)
				controller  = obj.position.controller[i].X_Position.controller
				
				--RSTA_makeControllerNoneInstanced obj controller
-- 					debugPrint ("Querying expression on "+controller)
				RSTA_readExpression controller i 1

				appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller[i])
			)
			if classof obj.position.controller[i].Y_Position.controller == cont do
			(
-- 				controller  = ("$'"+obj.name+"'.position.controller["+(i as string)+"].Y_Position.controller" as string)
				controller = obj.position.controller[i].Y_Position.controller 
				
				--RSTA_makeControllerNoneInstanced obj controller
-- 					debugPrint ("Querying expression on "+controller)
				RSTA_readExpression controller i 1
				
				appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller[i])
			)
			if classof obj.position.controller[i].Z_Position.controller == cont do
			(
-- 				controller  = ("$'"+obj.name+"'.position.controller["+(i as string)+"].Z_Position.controller" as string)
				controller = obj.position.controller[i].Z_Position.controller 
				
				--RSTA_makeControllerNoneInstanced obj controller
-- 					debugPrint ("Querying expression on "+controller)
				RSTA_readExpression controller i 1
				
				appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.position.controller[i])
			)		
		)
	)	
)

fn RSTA_rotEulerXYZ obj = 
(
	/**
	FUNCTION TO TEST IF obj HAS A STANDARD EULER XYZ
	ROTATION CONTROLLER AND THEN SEND THAT TO BE PARSED
	**/
-- format ("RotXYZ found on "+obj.name+"\n")	
	if classof obj.rotation.controller == RsSpringRotationController do
	(
		--RSTA_makeControllerNoneInstanced obj obj.rotation.controller
		RSTA_readSpring obj obj.rotation.controller "Rotation"
		appendIfUnique expressionObjects obj
		--appendIfUnique controllersToZero (exprForMaxObject  obj.rotation.controller)
	)
	
	if classof obj.rotation.controller == LookAt_Constraint do
	(
		--RSTA_makeControllerNoneInstanced obj obj.rotation.controller
		RSTA_readLookAt obj obj.rotation.controller
		appendIfUnique expressionObjects obj
		--appendIfUnique controllersToZero (exprForMaxObject  obj.rotation.controller)
	)	
	
	if classof obj.rotation.controller == Euler_XYZ do
	(
		cont = Float_Expression
		if classof obj.Rotation.controller.X_Rotation.controller == cont do
		(
-- 			controller  = ("$'"+obj.name+"'.Rotation.controller.X_Rotation.controller" as string)
			controller  = (obj.Rotation.controller.X_Rotation.controller)
			--RSTA_makeControllerNoneInstanced obj controller
			RSTA_readExpression controller undefined 2
			
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.rotation.controller)
		)
		if classof obj.Rotation.controller.Y_Rotation.controller == cont do
		(
-- 			controller  = ("$'"+obj.name+"'.Rotation.controller.Y_Rotation.controller" as string)
			controller  = (obj.Rotation.controller.Y_Rotation.controller)
			--RSTA_makeControllerNoneInstanced obj controller
			RSTA_readExpression controller undefined 2
			
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.rotation.controller)
		)	
		if classof obj.Rotation.controller.Z_Rotation.controller == cont do
		(
-- 			controller  = ("$'"+obj.name+"'.Rotation.controller.Z_Rotation.controller" as string)
			controller  = (obj.Rotation.controller.Z_Rotation.controller)
			--RSTA_makeControllerNoneInstanced obj controller
			RSTA_readExpression controller undefined 2
			
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.rotation.controller)
		)	
	)
)

fn RSTA_rotList obj = 
(
	/**
	FUNCTION TO TEST IF obj HAS A ROTATION LIST
	ROTATION CONTROLLER AND THEN SEND THAT TO BE PARSED
	**/	
-- format ("RotList found on "+obj.name+" controller count:"+(obj.rotation.controller.count as string)+"\n")	
	
	for i = 1 to obj.rotation.controller.count do --skip 1st controller as thats the frozen one
	(
		if classof obj.rotation.controller[i].controller == RsSpringRotationController do
		(
			--RSTA_makeControllerNoneInstanced obj obj.rotation.controller[i]
			RSTA_readSpring obj obj.rotation.controller[i] "Rotation"
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.rotation.controller[i])
		)

		if classof obj.rotation.controller[i].controller == LookAt_Constraint do
		(
			--RSTA_makeControllerNoneInstanced obj obj.rotation.controller[i]
			RSTA_readLookAt obj obj.rotation.controller[i] 
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.rotation.controller[i])
		)		
		
		if classof obj.rotation.controller[i].controller == Euler_XYZ do
		(
			cont = Float_Expression
			if classof obj.rotation.controller[i].X_rotation.controller == cont then
			(
-- 				format ("Float Expression Found. Needs testing for X index "+(i as string)+" on "+obj.name+"\n")
				
-- 				controller  = ("$'"+obj.name+"'.rotation.controller["+(i as string)+"].X_rotation.controller" as string)
				controller  = (obj.rotation.controller[i].X_rotation.controller)
				--RSTA_makeControllerNoneInstanced obj controller
				RSTA_readExpression controller i 2

				appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.rotation.controller[i])
			)
else
(
-- 	format ("obj.rotation.controller["+(i as string)+"].X_rotation.controller ("+(obj.rotation.controller[i].X_rotation.controller as string)+") != "+(cont as string)+"\n")
)			
			if classof obj.rotation.controller[i].Y_rotation.controller == cont do
			(
-- 				format ("Float Expression Found. Needs testing for Y index "+(i as string)+" on "+obj.name+"\n")
-- 				controller  = ("$'"+obj.name+"'.rotation.controller["+(i as string)+"].Y_rotation.controller" as string)
				controller  = (obj.rotation.controller[i].Y_rotation.controller)
				--RSTA_makeControllerNoneInstanced obj controller
				RSTA_readExpression controller i 2

				appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.rotation.controller[i])
			)
			if classof obj.rotation.controller[i].Z_rotation.controller == cont do
			(
-- 				format ("Float Expression Found. Needs testing for Z index "+(i as string)+" on "+obj.name+"\n")				
-- 				--format ("Sending z rot to RSTA_readExpression"+"\n")
-- 				--format ("------------------------------------------------------------------------------"+"\n")
-- 				controller  = ("$'"+obj.name+"'.rotation.controller["+(i as string)+"].Z_rotation.controller" as string)
				controller  = (obj.rotation.controller[i].Z_rotation.controller)
				--RSTA_makeControllerNoneInstanced obj controller
				RSTA_readExpression controller i 2
				
				appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.rotation.controller[i])
			)		
		)
	)		
)

fn RSTA_sclXYZ obj = 
(
	/**
	FUNCTION TO TEST IF obj HAS A STANDARD SCALE XYZ
	CONTROLLER AND THEN SEND THAT TO BE PARSED
	**/

-- format ("ScaleXYZ found on "+obj.name+"\n")
	
	if classof obj.scale.controller == RsSpring do
	(
		--RSTA_makeControllerNoneInstanced obj obj.scale.controller
		RSTA_readSpring obj obj.scale.controller "Scale"
		append expressionObjects obj
		--appendIfUnique controllersToZero (exprForMaxObject  obj.scale.controller)
	)
	if classof obj.scale.controller == ScaleXYZ do
	(		
		cont = Float_Expression
		if classof obj.Scale.controller.X_Scale.controller == cont do
		(
-- 			controller  = ("$'"+obj.name+"'.Scale.controller.X_Scale.controller" as string)
			controller  = (obj.Scale.controller.X_Scale.controller)
			
			--RSTA_makeControllerNoneInstanced obj controller
			RSTA_readExpression controller undefined 3
			
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.scale.controller)
		)
		if classof obj.Scale.controller.Y_Scale.controller == cont do
		(
-- 			controller  = ("$'"+obj.name+"'.Scale.controller.Y_Scale.controller" as string)
			controller  = (obj.Scale.controller.Y_Scale.controller)
			--RSTA_makeControllerNoneInstanced obj controller
			RSTA_readExpression controller undefined 3
			
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.scale.controller)
		)	
		if classof obj.Scale.controller.Z_Scale.controller == cont do
		(
-- 			controller  = ("$'"+obj.name+"'.Scale.controller.Z_Scale.controller" as string)
			controller  = (obj.Scale.controller.Z_Scale.controller)
			--RSTA_makeControllerNoneInstanced obj controller
			RSTA_readExpression controller undefined 3
			
			appendIfUnique expressionObjects obj
			--appendIfUnique controllersToZero (exprForMaxObject  obj.scale.controller)
		)		
	)
)

fn RSTA_sclList obj = 
(
	/**
	FUNCTION TO TEST IF obj HAS A SCALE LIST
	CONTROLLER AND THEN SEND THAT TO BE PARSED
	**/
	
-- 	format ("ScaleList found on "+obj.name+"\n")
	
	for i = 1 to obj.scale.controller.count do --skip 1st controller as thats the frozen one
	(

		if classof obj.scale.controller[i].controller == RsSpring do
		(
			--RSTA_makeControllerNoneInstanced obj obj.scale.controller[i]
			RSTA_readSpring obj obj.scale.controller[i] "Scale"
			append expressionObjects obj
			
			--appendIfUnique controllersToZero (exprForMaxObject  obj.scale.controller[i])
		)
		if classof obj.scale.controller[i].controller == ScaleXYZ do
		(	
			cont = Float_Expression
			if classof obj.scale.controller[i].X_scale.controller == cont do
			(
-- 				controller  = ("$'"+obj.name+"'.scale.controller["+(i as string)+"].X_scale.controller" as string)
				controller  = (obj.scale.controller[i].X_scale.controller)
				--RSTA_makeControllerNoneInstanced obj controller
				RSTA_readExpression controller undefined 3
				
				appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.scale.controller[i])
			)
			if classof obj.scale.controller[i].Y_scale.controller == cont do
			(
-- 				controller  = ("$'"+obj.name+"'.scale.controller["+(i as string)+"].Y_scale.controller" as string)
				controller  = (obj.scale.controller[i].Y_scale.controller)
				--RSTA_makeControllerNoneInstanced obj controller
				RSTA_readExpression controller undefined 3
				
				appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.scale.controller[i])
			)
			if classof obj.scale.controller[i].Z_scale.controller == cont do
			(
-- 				controller  = ("$'"+obj.name+"'.scale.controller["+(i as string)+"].Z_scale.controller" as string)
				controller  = (obj.scale.controller[i].Z_scale.controller)
				--RSTA_makeControllerNoneInstanced obj controller
				RSTA_readExpression controller undefined 3
				
				appendIfUnique expressionObjects obj
				--appendIfUnique controllersToZero (exprForMaxObject  obj.scale.controller[i])
			)		
		)
	)		
)

fn RSTA_listControllerCheck obj = 
(
	/**
	THIS FUNCTION WILL SWITCH THE WEIGHT OF CONTROLLERS IN 
	A LIST CONTROLLERON OBJ. THIS IS USED SO WE CAN QUERY THE 'REST'
	POSE OF A NODE DURING SKEL EXPORT SO IT ISNT AFFECTED BY THE EXPRESSION
	**/
	
	controllerINvalid = false
	
	if classof obj != IES_Sky do
	(
		if classof obj.position.controller == position_list then
		(
			if classof obj.position.controller[2].controller != Position_XYZ then
			(
	-- 			controllerINvalid = true
	-- 			format ("Cleaning none Position_XYZ\n")
				
				subAnimIndex = 2
				contToParse = obj.position.controller[2].controller
				
				controllerToCopy  = RSTA_convertTrackToPickedTrack obj contToParse subAnimIndex
	-- 			RSTA_CopyController presCont undefined		
				cType = "Position_XYZ"
				

				
				contToParse = RSTA_addCleanController obj controllerToCopy cType subAnimIndex
	-- 			controllerToPasteTo = RSTA_convertTrackToPickedTrack obj controllerToCopy cType undefined
				
				controllerToPasteTo = RSTA_convertTrackToPickedTrack obj contToParse subAnimIndex
				
				prsvCont = false
				RSTA_CopyController prsvCont addNewCont controllerToCopy controllerToPasteTo			
			)
			else
			(
				for i = 1 to 3 do 
				(
					if classof obj.position.controller[2].controller[i].controller != bezier_float then
					(
						if classof obj.position.controller[2].controller[i].controller != float_limit then
						(
	-- 						controllerINvalid = true
							
							--do the cleanup here
	-- 						format ("Cleaning none Pos float_limit\n")
							
							subAnimIndex = i
							contToParse = obj.position.controller[2].controller[i].controller
							controllerToCopy = RSTA_convertTrackToPickedTrack obj contToParse subAnimIndex
	-- 						RSTA_CopyController presCont undefined
							cType = "POS_bezier_float"
							
							contToParse = RSTA_addCleanController obj controllerToCopy cType subAnimIndex
	-- 						controllerToPasteTo = RSTA_convertTrackToPickedTrack obj controllerToCopy cType subAnimIndex
							controllerToPasteTo = RSTA_convertTrackToPickedTrack obj contToParse subAnimIndex
							
							prsvCont = false
							RSTA_CopyController prsvCont addNewCont controllerToCopy controllerToPasteTo
						)
					)
				)
			)
		)

		if classof obj.rotation.controller == rotation_list then
		(
			if classof obj.rotation.controller[2].controller != Euler_XYZ then
			(
	-- 			controllerINvalid = true
	-- 			format ("Cleaning none Euler_XYZ\n")
				subAnimIndex = 2
				
				contToParse = obj.rotation.controller[2].controller
				controllerToCopy = RSTA_convertTrackToPickedTrack obj contToParse subAnimIndex
	-- 			RSTA_CopyController presCont undefined		
				cType = "Euler_XYZ"
				
				
				RSTA_addCleanController obj controllerToCopy cType subAnimIndex
				controllerToPasteTo = RSTA_convertTrackToPickedTrack obj controllerToCopy cType	undefined	
				
				prsvCont = false
				RSTA_CopyController prsvCont addNewCont controllerToCopy controllerToPasteTo			
			)
			else
			(
				for i = 1 to 3 do 
				(
					if classof obj.rotation.controller[2].controller[i].controller != bezier_float then
					(
						if classof obj.rotation.controller[2].controller[i].controller != float_limit then
						(
	-- 						controllerINvalid = true
							
							--do the cleanup here
	-- 						format ("Cleaning none Rot float_limit\n")
							
							subAnimIndex = i
							
							contToParse = obj.rotation.controller[2].controller[i].controller
							controllerToCopy = RSTA_convertTrackToPickedTrack obj contToParse subAnimIndex
	-- 						RSTA_CopyController presCont undefined			
							cType = "ROT_bezier_float"
							
	-- 						format "b\n"
							
							
							contToParse = RSTA_addCleanController obj controllerToCopy cType subAnimIndex
							controllerToPasteTo = RSTA_convertTrackToPickedTrack obj contToParse subAnimIndex					
	-- 						controllerToPasteTo = RSTA_convertTrackToPickedTrack obj controllerToCopy cType	subAnimIndex		

							prsvCont = false
							RSTA_CopyController prsvCont addNewCont controllerToCopy controllerToPasteTo			
							
						)
					)
				)
			)
		)	
		
	-- 	if classof obj.scale.controller == scale_list then
	-- 	(
	-- 		for cont = startingController to obj.scale.controller.count do 
	-- 		(
	-- 			obj.scale.controller.weight[cont] = switchVal
	-- 		)
	-- 	)	
	)	
	return controllerINvalid
)

fn RSTA_controllerWeightSwitch obj switchVal = 
(
	/**
	THIS FUNCTION WILL SWITCH THE WEIGHT OF CONTROLLERS IN 
	A LIST CONTROLLERON OBJ. THIS IS USED SO WE CAN QUERY THE 'REST'
	POSE OF A NODE DURING SKEL EXPORT SO IT ISNT AFFECTED BY THE EXPRESSION
	**/
	
	startingController = 3
	if classof obj.position.controller == position_list then
	(
		--*** HAVE SOMETIMES HAD CRASHES HERE DUE TO CONTROLLERS WHICH HAVE SOMEHOW BECOME CORRUPTED
		cn = undefined
		try(
			for cont = startingController to obj.position.controller.count do 
			(
				cn = cont
				obj.pos.controller.weight[cont] = switchVal
			)
		)catch(format ("WARNING!!! Had to skip weight switch for "+obj.name+" pos controller "+(cn as string)+" due to potentital system exception."+"\n"))
	)

	if classof obj.rotation.controller == rotation_list then
	(
-- 		for cont = startingController to obj.rotation.controller.count do 
-- 		(
-- 			obj.rotation.controller.weight[cont] = switchVal
-- 		)
		cn = undefined
		try(
			for cont = startingController to  obj.rotation.controller.count do 
			(
				cn = cont
				obj.rotation.controller.weight[cont] = switchVal
			)
		)catch(format ("WARNING!!! Had to skip weight switch for "+obj.name+" rot controller "+(cn as string)+" due to potentital system exception."+"\n"))		
		
	)	
	
	if classof obj.scale.controller == scale_list then
	(
-- 		for cont = startingController to obj.scale.controller.count do 
-- 		(
-- 			obj.scale.controller.weight[cont] = switchVal
-- 		)
		
		cn = undefined
		try(
			for cont = startingController to obj.scale.controller.count do 
			(
				cn = cont
				obj.scale.controller.weight[cont] = switchVal
			)
		)catch(format ("WARNING!!! Had to skip weight switch for "+obj.name+" scale controller "+(cn as string)+" due to potentital system exception."+"\n"))				
	)	
)

fn RSTA_queryControllerType obj = 
(
-- 	format ("Querying controllers on "+obj.name+"\n")
	
	if classof obj != IES_Sky do
	(
		if classof obj.position.controller == position_list then
		(
			RSTA_posList obj
		)
		else
		(
			if classof obj.position.controller == Position_XYZ do
			(
				RSTA_posXYZ obj
			)
		)
		
		if classof obj.rotation.controller == rotation_list then
		(
			----format ("Rotation List found on "+obj.name+"\n")
			RSTA_rotList obj
		)
		else
		(
			if classof obj.rotation.controller == Euler_XYZ do
			(
				----format ("Euler XYZ found on "+obj.name+"\n")
				RSTA_rotEulerXYZ obj
			)
		)

		if classof obj.scale.controller == scale_list then
		(
			debugPrint ("Scale List found on "+obj.name)
			RSTA_sclList obj
		)
		else
		(
			if classof obj.scale.controller == ScaleXYZ do
			(
				debugPrint ("Scale XYZ found on "+obj.name)
				RSTA_sclXYZ obj
			)
		)
	)
)

fn RSTA_SaveExpressions saveFile driverNode receiverNode = 
(
	sela = undefined
	sela = selection as array

	global specificDriverNode = driverNode
	
	expressionObjects = #()
	
	exprSaveFile = undefined
	
	if sela.count != 0 then
	(
		local startTime = timestamp()
		
		if saveFile != undefined do
		(
			exprSaveFile = saveFile
		)
		
		if exprSaveFile == undefined then
		(
			local exprSaveFile = getSaveFileName caption:"ExpressionXML File" types:"XML Data (*.xml)|*.xml|All Files (*.*)|*.*|"
		)
		
		if exprSaveFile != undefined then
		(
			
			--initially we need to ensure that none of the controllers are illegal ie have something in the zeroed controllers - if they do this will fuck shit up
			
			invalidObjects = #()
			
			if driverNode != undefined then
			(
				isInvalid = RSTA_listControllerCheck receiverNode
					
				if isInvalid == true do 
				(
					append invalidObjects receiverNode
				)				
			)
			else
			(
				for obj in sela do 
				(
					isInvalid = RSTA_listControllerCheck obj
					
					if isInvalid == true do 
					(
						append invalidObjects obj
					)
				)
			)
			
			if invalidObjects.count != 0 then
			(
				for obj in invalidObjects do 
				(
					format (obj.name+" has a none clean zero controller. Please use the Cut and Paste Controller functionality to rectify."+"\n")
				)
				messagebox ("Illegal controllers found in selection.\nWe cannot continue.\nPlease see the listener for info.") beep: true title:"WARNING!"
			)
			else
			(				
				--first off we need to ensure missingDriverObjects is reset to empty
				
				missingDriverObjects = #()
				
				--now we need to derive the expression data file
								
				local filterName = filterString exprSaveFile "\\"
				local fnCnt = filterName.count
				local mfName = (filterName[fnCnt])
				local exprFilePath = ""

				for fno = 1 to (fnCnt - 1) do
				(
					exprFilePath = (exprFilePath+filterName[fno]+"\\")
				)

				exprXmlFile = (exprFilePath + (mfName))
				
				mfNameSub = filterString mfName "."
				mfNameSub = mfNameSub[1]
					
				local missingObjectPath = (exprFilePath+(mfNameSub)+"_MissingObjects\\")
				
				makeDir missingObjectPath
				--now we need to open the exprXmlFile so it can be written to
					 
					local exists = doesFileExist exprXmlFile
					if exists == true do 
					(
						deleteFile exprXmlFile
					)			
					
					/*build a --format class so we indent out output. makes it readable */
					local xmlformatter = dotnetobject "System.Xml.XmlWriterSettings"
					xml--formatter.IndentChars = "\t"
					xml--formatter.Indent = true
				 
					/*Instantiate our xml writer class */
					local XMLWriter = dotnetclass "System.Xml.XmlWriter"
					
					XMLWriter = XMLWriter.Create exprXmlFile xmlformatter			
					/*write the start of our document*/
					XmlWriter.WriteStartDocument()	

					XmlWriter.WriteStartElement("expressionData") --start expressionData objects
					(			
					)
					XmlWriter.WriteEndElement() --end expressionData objects		

					--now we've created our initial template wqe will close so we can then access written data later
					/* close the file. finalizes the write and puts the data to the target */
					XmlWriter.WriteEndDocument()	
					XmlWriter.Close()					

				if receiverNode != undefined then
				(
					format ("Using specific driver object "+driverNode.name+"\n")
					RSTA_queryControllerType receiverNode
				)
				else
				(
					for obj in sela do
					(
						--messagebox ("Querying "+obj.name+"\n")
						RSTA_queryControllerType obj
					)
				)
				
				if invalidScalarTargets.count > 0 then
				(
					format ("Stopping Expression Export due to Asset issues...\n")
					messagebox ("Stopping Expression Export due to Asset issues...") beep:true title:"WARNING!"
					
					for i = 1 to invalidScalarTargets.count do 
					(
						istObj = invalidScalarTargets[i][1]
						istThisScalarName = invalidScalarTargets[i][2]
						istFullCont = invalidScalarTargets[i][3]
												
						format (istThisScalarName+" scalar invalid on "+istFullCont+"\n")
					)
					
					format ("Please correct these and try again.\n")
				)
				else
				(
					
					final_customAttrData = RSTA_queryCustomAttr caDriverObjects

					--ok now we've filled the 'final_' arrays we can blat that data out to xml
					xmlDoc = XMlDocument()
					xmlDoc.init()
					xmlDoc.load ( exprXmlFile )
					xmlRoot = xmlDoc.document.DocumentElement		
					
					format ("final_expressionData.count: "+(final_expressionData.count as string)+"\n")
					format ("final_springData.count: "+(final_springData.count as string)+"\n")
					format ("final_lookAtData.count: "+(final_lookAtData.count as string)+"\n")
					format ("final_customAttrData.count: "+(final_customAttrData.count as string)+"\n")		
					
					files = getFiles (missingObjectPath+"*.max")
						
					format ("Deleting files from "+missingObjectPath+"\n")				
					for f in files do 
					(
						deleteFile f
					)				
					format ("File deletion completed.\n")										
					expressionDrivingObjects = RSTA_outputExpressionData exprXmlFile xmlDoc xmlRoot
					
					format ("Expression controllers exported.\n")
					if final_springData.count > 0 do 
					(
						RSTA_outputSpringData exprXmlFile xmlDoc xmlRoot
						format ("Spring controllers exported.\n")
					)
					if final_lookAtData.count > 0 do 
					(
						RSTA_outputLookAtData exprXmlFile xmlDoc xmlRoot
						format ("LookAt controllers exported.\n")
					)
					
					if final_customAttrData.count > 0 do 
					(		
						RSTA_outputCustomAttrData exprXmlFile xmlDoc xmlRoot final_customAttrData
						format ("Custom Attributes exported.\n")
					)
					
					xmlDoc.save(exprXmlFile)			
					
					--now empty those arrays
					final_expressionData = #()--used to store all expression data
					final_springData = #()--used to store all spring data
					final_lookAtData = #() --used to store all lookAtData
					final_customAttrData = #() --used to store all custom attribute info		
					
					
					--now we need to store out the hierarchy data for the expression driven objects
					--we also need to include in this any lookat Targets or upnodes used by lookat controllers
					noneSkelArray = #()		
					--ancilliaryLookAtNodes
					
					format ("expressionObjects.count = "+(expressionObjects.count as string)+"\n") --expressionObjects array gets filled by the controller type queries
					for obj in expressionObjects do
					(
						--messagebox ("expression obj: "+obj.name)
						--format ("Adding "+obj.name+" to noneSkelArray\n")
						appendIfUnique noneSkelArray obj
						noneSkelArray = RSTA_recurseHierForSkel obj noneSkelArray
						
						--now we can get the last item in the array and add that in also which should be the SKEL_ node
						if noneSkelArray.count != 0 do
						(
							--need to parse the noneSkelArray and only append the final node parent if its not already there				
							finalNode = noneSkelArray[noneSkelArray.count]
						
							foundFinalNode = false
							for nsa = 1 to noneSkelArray.count do 
							(
								if noneSkelArray[nsa] == finalNode do
								(
									foundFinalNode = true
								)
							)
							
							if foundFinalNode == false do 
							(
								if finalNode.parent != undefined do
								(
									appendIfUnique noneSkelArray finalNode.parent 
								)
							)
							
							if finalNode.parent != undefined do
							(
								appendIfUnique noneSkelArray finalNode.parent 
							)						
						)			
					)
					
					for obj in ancilliaryLookAtNodes do 
					(
						appendIfUnique noneSkelArray obj
					)
	
					for obj in expressionObjects do 
					(
						RSTA_controllerWeightSwitch obj 0.0
					)
	
					local xmlFileToSaveTo = (exprFilePath + (mfNameSub)+"_Skel"+".rsxml")

					format ("starting noneSkelArray xml export...\n")
					RSTA_exportExpressionRigToFatXML noneSkelArray xmlFileToSaveTo		
					format ("noneSkelArray xml exported.\n")

					for obj in expressionObjects do 
					(
						RSTA_controllerWeightSwitch obj 100.0
					)		
					--now we need to pass out the missing object data
					--this essentially allows us to rebuild any nodes which are used as drivers in
					--expressions, which are not a child of the Dummy01 object
					
					missingObjArray = #()
					
						knownObjectTypeFlags = #( --this is a list of udp flags we set on known objects which we can parse to tell if we have code to regenerate these objects
						"joystick",
						"joystickText",
						"joystickSurround"
					)
					
					for obj in noneSkelArray do 
					(
						appendIfUnique missingObjArray obj
					)
					
					for obj in missingDriverObjects do 
					(
						if obj != undefined do 
						(
							appendIfUnique missingObjArray obj
	-- 						format ("Testing hierarchy for "+(obj as string)+"\n")
								
							--maybe what we should do with the missing object array is also store what missingObjectType flag they have so we can rebuild correctly?
							missingObjArray = RSTA_recurseHierForSkel obj missingObjArray
						)
						
					)
					
					for obj in expressionDrivingObjects do
					(
						appendIfUnique missingObjArray obj
					)

					moCount = 0

					for m = missingObjArray.count to 1 by -1 do 
					(
						if missingObjArray[m] == undefined then 
						(
							deleteItem missingObjArray m
						)
						else
						(
							tmpArr = #()
							tmpArr = RSTA_traverseThreeLatFacialGuiForTextObjects missingObjArray[m] tmpArr
							
							for obj in tmpArr do 
							(
								appendIfUnique missingObjArray obj
							)
						)
					)
					
					materialArray = #()
					
					--store out current material editor stuff and change to standard
					--this is so that missingObjects dont get loads of shit they dont need
					for m = 1 to 24 do 
					(
						append materialArray meditMaterials[m]
						meditMaterials[m] = standardMaterial()
					)					
					
					--now what we'll do is go through each of these missing objects and if they don't have a missingObjectTypeFlag set we will save them off individually
					global missingCount = 0				
					for obj in missingObjArray do 
					(
						if obj != undefined do
						(
							RSTA_exportMissingObjectType obj missingObjectPath knownObjectTypeFlags
						)
					)
					
					--now set materials back
					for m = 1 to materialArray.count do 
					(					
						meditMaterials[m] = materialArray[m]
					)					
					
					format ("Exported "+(missingCount as string)+" missing object files to "+missingObjectPath+"\n")
	
					local missingObjFile = (exprFilePath + (mfNameSub)+"_NoneHierarchyDrivers.rsxml") --this will be a file seperate to the expression xml		

					RSTA_exportExpressionRigToFatXML missingObjArray missingObjFile
					format ("missingObjArray xml exported\n")				
					format ("Saved "+exprXmlFile+"\n")	
					
					local endTime = timestamp()

					format "Processing expression output took % seconds\n" ((endTime - startTime) / 1000.0)	
			)
		)
		)
		else
		(
			format ("No expression file selected. Exiting.\n")
		)
	)
	else
	(
		messagebox ("Please select something to parse...") beep:true
	)			
)



-- 		fn RSTA_convertOldJoystickToNew obj = 
-- 		(
-- 			--first off we will go through the whole scene and apply knownObjectType flags to all objects
-- 			objArray = objects as array
-- 			joystickArray = RSTA_addKnownObjectTagsToJoysticks objArray 
-- 			
-- 			--now we will ensure we have clean expressions
-- 			filein (theWildWest + "script/3dsMax/Characters/Rigging/usefulScripts/removeEmptyScalarTargets.ms")	
-- 			
-- 			--we will use mrExpressions to save out all expressions from the scene then once they are made, we'll remake the joystick then reload the expressions
-- 			
-- 			saveFile = "c:/skins/tmpExpr.Xml"
-- 			
-- 			gOverRideRootFind = joystickArray[1][1]
-- 			
-- 			max select all
-- 			
-- 			RSTA_SaveExpressions saveFile 
-- 			
-- 		-- 	joystickNames = #(
-- 		-- 		#(), --name
-- 		-- 		#(), --pos
-- 		-- 		#() -- (Square =1, Vertical=2, Horizontal=3)
-- 		-- 		)
-- 		-- 	for obj = 1 to joystickArray[1].count do
-- 		-- 	(
-- 		-- 		append joystickNames[1] joystickArray[1][obj].name
-- 		-- 		append joystickNames[2] in coordsys world joystickArray[1][obj].position
-- 		-- 		--now we need to query the bounding box of the rect
-- 		-- 		
-- 		-- 		bbox = nodeLocalBoundingBox joystickArray[2][obj]
-- 		-- 		
-- 		-- 		xDist = distance bBox[1][1] bBox[2][1]
-- 		-- 		yDist = distance bBox[1][2] bBox[2][2]
-- 		-- 		zDist = distance bBox[1][3] bBox[2][3]
-- 		-- 		
-- 		-- 		jsType = undefined
-- 		-- 		if xDist > yDist then
-- 		-- 		(
-- 		-- 			--x bigger than y so horizontal
-- 		-- 			jsType  = 3
-- 		-- 		)
-- 		-- 		else
-- 		-- 		(
-- 		-- 			if xDist == yDist then
-- 		-- 			(
-- 		-- 				--both the same so square
-- 		-- 				jsType = 1
-- 		-- 			)
-- 		-- 			else
-- 		-- 			(
-- 		-- 				--y bigger than x so vertical
-- 		-- 				jsType = 2
-- 		-- 			)
-- 		-- 		)
-- 		-- 		
-- 		-- 		append joystickNames[3] jsType
-- 		-- 	)
-- 		-- 	
-- 		-- 	delete joystickArray
-- 		-- 	
-- 		-- 	for obj = 1 to joystickNames[1] do
-- 		-- 	(
-- 		-- 		--now we replace obj with a new one
-- 		-- 		jsn = joystickNames[1][obj]
-- 		-- 		jPos = joystickNames[2][obj]
-- 		-- 		jStyle = joystickNames[3][obj]
-- 		-- 		
-- 		-- 		RSTA_createJoystickNEW jsn jstyle jpos scaleit

-- 		-- 	)
-- 		-- 	
-- 		-- 	--now we'll reload the expressions
-- 		-- 	forceDeleteSprings = true
-- 		-- 	preserveExistingExpressionsVal = false
-- 		-- 	preserveExistingBonesVal = true
-- 		-- 	
-- 		-- 	RSTA_LoadExpressions saveFile forceDeleteSprings preserveExistingExpressionsVal preserveExistingBonesVal 
-- 		)

-- 		-- clearListener()

-- 		-- onButtonPushedDo()


