filein "rockstar/export/settings.ms" -- This is fast

-- Figure out the project
theProjectRoot = RsConfigGetProjRootDir()
theProject = RSConfigGetProjectName()
theWildWest = RsConfigGetWildWestDir()
theProjectConfig = RsConfigGetProjBinConfigDir()

-- filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_North\\character\\Includes\\FN_Rigging.ms")	
filein (theWildWest + "script/3dsMax/_config_files/Wildwest_header.ms")

filein (theWildWest + "script/3dsMax/_common_functions/FN_RSTA_Rigging.ms")

filein (theWildWest + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_functions.ms")

------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

global nodeParentArray = #(#(),#(), #())
global jsSurrScale = undefined
global expLength  = #(
	#(),
	#()
	)
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

fn RSTA_exprScalarNameReplace exprStr initScalar NewScalar = 
(
	fnd = findString exprStr initScalar
	
	newExprStr = exprStr
	if fnd != undefined do 
	(
		newExprStr = replace exprStr fnd initScalar.count NewScalar
	
-- 		format ("changing "+initScalar+" to "+newScalar+"\n")
-- 		format ("initial: "+(exprStr)+"\n"+"new    : "+newExprStr+"\n")
		
		newExprStr = RSTA_exprScalarNameReplace newExprStr initScalar NewScalar
	)
	return newExprStr
)	
	
fn RSTA_parseFatExpressionSkeletonXML fatXmlFile = 
(
	/** 
	THIS WILL PARSE THE SUPPLIED XML FILE
	AND THEN PLACE ALL OF THE DATA INTO A STRUCT
	
	**/
	
	struct boneCreationData (bnGuid, bnId, bnName, bnClass, bnSuperClass, bnPosX, bnPosY, bnPosZ, bnEulerX, bnEulerY, bnEulerZ, bnScaleX, bnScaleY, bnScaleZ, bnParent, bnObType, bnWidth, bnHeight, bnTaper, bnLength, bnSidefins, bnSidefinssize, bnSidefinsstarttaper, bnSidefinsendtaper, bnFrontfin, bnFrontfinsize, bnFrontfinstarttaper, bnFrontfinendtaper, bnBackfin, bnBackfinsize, bnBackfinstarttaper, bnBackfinendtaper, bnGenmap, bnBoxSize, bnColor, bnSize, bnCenterMarker, bnAxisTripod, bnCross, bnBox, bnConstantScreenSize, bnDrawOnTop, bnDoftX, bnDoftY, bnDoftZ, bnDofrX, bnDofrY, bnDofrZ, bnDofsX, bnDofsY, bnDofsZ, bnBoundingBox, bnShowLinks, bnShowLinksOnly, bnUdp, bnJsType)
	
	local boneDataArray = #()	
	
	if fatXmlFile != undefined then
	(
		
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load fatXmlFile
		xmlRoot = xmlDoc.document.DocumentElement	

		-- Parse the XML
		rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
	
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			rootElement = rootNodeElement.itemof(i)
			
			if rootElement.name == "skeletonobjects" do
			(	
				--ok we now need to find a child called Object
				childNodeElement = rootElement.childNodes
				
				format ("Parsing "+(childNodeElement.count as string)+" skeletonobjects nodes..."+"\n")
				
				for obj = 0 to (childNodeElement.count - 1) do 
				(
					childElement = childNodeElement.itemof(obj)

					local thisData = boneCreationData()
					
					if childElement.name == "object" do 
					(
						
						--ok we found the object so from this we need to derive all the data
						elementAttrs = childElement.attributes
-- 						Print ("Found "+(elementAttrs.count as string)+" attributes")
						

						for eachAttr = 0 to (elementAttrs.count - 1 ) do
						(
							currentElem = elementAttrs.itemOf(eachAttr)
							
							--now we can test for the values						
							if (currentElem.Name as string) == "guid" do
							(
								thisData.bnGuid = (currentElem.value as string)
							)
							if (currentElem.Name as string) == "id" do
							(
								thisData.bnId = (currentElem.value as string)

							)							
							if (currentElem.Name as string) == "name" do
							(
								thisData.bnName = (currentElem.value as string)
							)	
							if (currentElem.Name as string) == "class" do
							(
								thisData.bnClass = (currentElem.value as string)
							)						
							if (currentElem.Name as string) == "superclass" do
							(
								thisData.bnSuperClass = (currentElem.value as string)
							)								
						)
						
						local childElementChild = childElement.childNodes
						for obj2 = 0 to (childElementChild.count - 1) do 
						(
							local childElement2 = childElementChild.itemof(obj2)						
						
							--now we need to look for the transform child then query its children
							if (childElement2.Name as string) == "transform" do
							(
								local testFor = #(
									#("offset", #bnPosX, #bnPosY, #bnPosZ),
									#("euler", #bnEulerX, #bnEulerY, #bnEulerZ ),						
									#("scale", #bnScaleX, #bnScaleY, #bnScaleZ )	
									)
								
								for lf = 1 to testFor.count do 
								(	
									local trfChild = childElement2.childNodes									

									
									for tc = 0 to (trfChild.count - 1) do 
									(
										thisCHild = trfChild.itemof(tc)
										
										if (thisChild.name as string) == testFor[lf][1] do 
										(
											local thisChildAttrs = thisChild.attributes

											local pX = undefined
											local pY = undefined
											local pZ = undefined
											
											for cAttr = 0 to (thisChildAttrs.count - 1) do 
											(
												local thisAttr = thisChildAttrs.itemof(cAttr)
												
												if (thisAttr.name as string) == "x" do 
												(
													setProperty thisData testFor[lf][2] (thisAttr.value as float)
												)
												if (thisAttr.name as string) == "y" do 
												(
													setProperty thisData testFor[lf][3] (thisAttr.value as float)
												)
												if (thisAttr.name as string) == "z" do 
												(
													setProperty thisData testFor[lf][4] (thisAttr.value as float)
												)											
											)
										)
									)
								)
							)
							
							--now we need to query the degreesoffreedom & its chidlren
							if (childElement2.Name as string) == "degreesoffreedom" do
							(
								local testFor = #(
									#("translation", #bnDoftX, #bnDoftY, #bnDoftZ),
									#("rotation", #bnDofrX, #bnDofrY, #bnDofrZ),
									#("scale", #bnDofsX, #bnDofsY, #bnDofsZ)
									)
								
								for lf = 1 to testFor.count do 
								(	
									local transformChild = childElement2.childNodes
									
									for tcO = 0 to (transformChild.count - 1) do 
									(
										local thisCHild = transformChild.itemof(tco)
										
										if (thisChild.name as string) == testFor[lf][1] do 
										(
											local thisChildAttrs = thisChild.attributes
											
											for cAttr = 0 to (thisChildAttrs.count - 1) do 
											(
												local thisAttr = thisChildAttrs.itemof(cAttr)
												
												dofArr = #(
													#(),--x
													#(), --y
													#()--z
													)
												
												if (thisAttr.name as string) == "x" do 
												(
													setProperty thisData testFor[lf][2] ((formattedPrint (thisAttr.value) format:".6f") as float)
												)
												if (thisAttr.name as string) == "y" do 
												(
													setProperty thisData testFor[lf][3] ((formattedPrint (thisAttr.value) format:".6f") as float)	
												)
												if (thisAttr.name as string) == "z" do 
												(
													setProperty thisData testFor[lf][4] ((formattedPrint (thisAttr.value) format:".6f") as float)	
												)											

											)
										)
										
									)
								)
							)							
							
							if (childElement2.Name as string) == "attributes" do
							(	
-- 								format ("BOOM! Found attributes\n")
								
								local testFor = #(
									#("userDefinedProperties", #udpProperty, #udpValue),
									#("joystickType", #value)
									)
									
								local udpData = #(
									#(),
									#()
									)									
								
								for lf = 1 to testFor.count do 
								(	
-- 									format ("BOOM! lf:"+(lf as string)+"\n")
									local transformChild = childElement2.childNodes
									
									isUdp = false
-- format ("transformChild: "+(transformChild as string)+"\n")
									
									if lf == 1 then
									(
										for tcO = 0 to (transformChild.count - 1) do 
										(
	-- 										format ("tco: "+(tco as string)+"\n")
											local thisCHild = transformChild.itemof(tco)
											
	-- 										format ("*** Found "+(thisChild.name as string)+"\n")
											
											if (thisChild.name as string) == testFor[lf][1] do 
											(
												
												local thisChildAttrs = thisChild.attributes		
												
												for cAttr = 0 to (thisChildAttrs.count - 1) do 
												(
													local thisAttr = thisChildAttrs.itemof(cAttr)
														
													if (thisAttr.name as string) == "udpProperty" do 
													(
														udpP = (thisAttr.value as string)
														append udpData[1] udpP
														
	-- 													format ("Setting udpProperty to "+(udpP as string)+"\n")
													)																						
													if (thisAttr.name as string) == "udpValue" do 
													(
														udpV = (thisAttr.value as string)
														append udpData[2] udpV
														
	-- 													format ("Setting udpValue to "+(udpV as string)+"\n")
													)
												)												
											)	
										)
										setProperty thisData #bnUdp udpData
									)
									else
									(
										joystickType = undefined
										for tcO = 0 to (transformChild.count - 1) do 
										(
-- 	 										format ("tco: "+(tco as string)+"\n")
											local thisCHild = transformChild.itemof(tco)
											
-- 	 										format ("*** Found "+(thisChild.name as string)+"\n")
											
											if (thisChild.name as string) == testFor[lf][1] do 
											(
												
												local thisChildAttrs = thisChild.attributes		
												
												for cAttr = 0 to (thisChildAttrs.count - 1) do 
												(
													local thisAttr = thisChildAttrs.itemof(cAttr)
-- 	format ("thisAttr.name: "+thisAttr.name+"\n")
										
-- 													if (thisAttr.name as string) == "value" do 
-- 													(
														joystickType = (thisAttr.value as string)
														setProperty thisData #bnJsType joystickType
-- 														format ("Set bnJsType to "+joystickType+"\n")	
-- break()														
-- 													)																						
												)												
											)	
										)
-- 										setProperty thisData #bnJsType joystickType
-- 										format ("Set bnJsType to "+joystickType+"\n")
									)
								)
-- 								setProperty thisData #bnUdp udpData
							)								
							--now we need to query the object properties
							if (childElement2.Name as string) == "objectProperties" do
							(
								local tmpStructObj = boneCreationData bnName:"TMP"
								
								local testFor = #(
										#("obType", #bnObType),
										#("boneWidth",#bnWidth),
										#("boneHeight", #bnHeight),
										#("boneTaper", #bnTaper),
										#("boneLength", #bnLength),
										#("boneSideFins", #bnSidefins),
										#("boneSideFinSize", #bnSidefinssize),
										#("boneSideFinStartTaper", #bnSidefinsstarttaper),
										#("boneSideFinEndTaper", #bnSidefinsendtaper),
										#("boneFrontFin", #bnFrontfin),
										#("boneFrontFinSize", #bnFrontfinsize),
										#("boneFrontFinStartTaper", #bnFrontfinstarttaper),
										#("boneFrontFinEndTaper", #bnFrontfinendtaper),
										#("boneBackFin", #bnBackfin),
										#("boneBackFinSize", #bnBackfinsize),
										#("boneBackFinStartTaper", #bnBackfinstarttaper),
										#("boneBackFinEndTaper", #bnBackfinendtaper),
										#("boneGenmap", #bnGenmap),
										#("boxsize", #bnBoxSize),
										#("size", #bnSize),
										#("centermarker", #bnCenterMarker),
										#("axistripod", #bnAxisTripod),
										#("cross", #bnCross),
										#("box", #bnBox),
										#("constantscreensize", #bnConstantScreenSize),
										#("drawontop", #bnDrawOnTop),
										#("color", #bnColor),
										#("boundingBox", #bnBoundingBox),
										#("showLinks", #bnShowLinks),
										#("showLinksOnly", #bnShowLinksOnly)
									)
								
								for lf = 1 to testFor.count do 
								(	
									local transformChild = childElement2.childNodes
									
									for tcO = 0 to (transformChild.count - 1) do 
									(
										local thisCHild = transformChild.itemof(tco)
										
										if (thisChild.name as string) == testFor[lf][1] do 
										(
											if (thisChild.name as string) == "boxsize" then
											(
-- 												messagebox ("Found a boxsize property")
												local thisChildAttrs = thisChild.attributes
												
												local boxX = undefined
												local boxY = undefined
												local boxZ = undefined
												
												for cAttr = 0 to (thisChildAttrs.count - 1) do 
												(
													local thisAttr = thisChildAttrs.itemof(cAttr)
-- 													if lf == testFor.count then 
-- 													(
														--ok we're color so we need to get the r g and b
														if (thisAttr.name as string) == "x" do 
														(
															boxX = (thisAttr.value as float)
														)											
														if (thisAttr.name as string) == "y" do 
														(
															boxY = (thisAttr.value as float)
														)											
														if (thisAttr.name as string) == "z" do 
														(
															boxZ = (thisAttr.value as float)
														)											
														
														if boxX != undefined do
														(
															if boxY != undefined do
															(
																if boxZ != undefined do
																(
																	bnBoxsiz = [boxX,boxY,boxZ]
																	
-- 																	messagebox "Setting a boxsize param..."
																	setProperty thisData testFor[lf][2] bnBoxSiz
																)
															)
														)
														
-- 													)
-- 													else
-- 													(
-- 														if (thisAttr.name as string) == "value" do 
-- 														(												
-- 															setProperty thisData testFor[lf][2] thisAttr.value
-- 														)											
-- 													)
												)												
											)
											else
											(
												if (thisChild.name as string) == "boundingBox" then
												(

													local thisChildAttrs = thisChild.attributes
													
													local bbMinX = undefined
													local bbMinY = undefined
													local bbMinZ = undefined
													local bbmaxX = undefined
													local bbmaxY = undefined
													local bbmaxZ = undefined	

													for cAttr = 0 to (thisChildAttrs.count - 1) do 
													(
														local thisAttr = thisChildAttrs.itemof(cAttr)
														--ok we're color so we need to get the r g and b
														if (thisAttr.name as string) == "minX" do 
														(
															bbMinX = (thisAttr.value as float)
														)											
														if (thisAttr.name as string) == "minY" do 
														(
															bbMinY = (thisAttr.value as float)
														)											
														if (thisAttr.name as string) == "minZ" do 
														(
															bbMinZ = (thisAttr.value as float)
														)											
														if (thisAttr.name as string) == "maxX" do 
														(
															bbMaxX = (thisAttr.value as float)
														)											
														if (thisAttr.name as string) == "maxY" do 
														(
															bbMaxY = (thisAttr.value as float)
														)											
														if (thisAttr.name as string) == "maxZ" do 
														(
															bbMaxZ = (thisAttr.value as float)
														)											
														
														if bbMinX != undefined do
														(
															if bbMinY != undefined do
															(
																if bbMinZ != undefined do
																(
																	if bbMaxX != undefined do
																	(
																		if bbMaxY != undefined do
																		(
																			if bbMaxZ != undefined do
																			(																		
																				bnboundingBox = #([bbMinX,bbMinY,bbMinZ],[bbMaxX,bbMaxY,bbMaxZ])
-- 																				format ("bnboundingBox: "+(bnboundingBox as string)+"\n")
-- 																				break()
																				setProperty thisData testFor[lf][2] bnboundingBox
																			)
																		)
																	)
																)
															)
														)
													)
												)
												else
												(
													local thisChildAttrs = thisChild.attributes
													
													local colR = undefined
													local colG = undefined
													local colB = undefined
													
-- 													format ("Arg: "+(thisChild.name as string)+"\n")
													
													if (thisChild.name as string) == "color" then
													(
														for cAttr = 0 to (thisChildAttrs.count - 1) do 
														(
															local thisAttr = thisChildAttrs.itemof(cAttr)

															--ok we're color so we need to get the r g and b
															if (thisAttr.name as string) == "r" do 
															(
																colR = (thisAttr.value as float)
															)											
															if (thisAttr.name as string) == "g" do 
															(
																colG = (thisAttr.value as float)
															)											
															if (thisAttr.name as string) == "b" do 
															(
																colB = (thisAttr.value as float)
															)											
															
															if colR != undefined do
															(
																if colG != undefined do
																(
																	if colB != undefined do
																	(
																		bnColor = [colR,colG,colB]
-- 																		format ("Setting colour on "+(thisData.bnName as string)+"\n")
-- 																		break()
																		setProperty thisData testFor[lf][2] bnColor
																	)
																)
															)
														)
													)
													else
													(
-- 														if (thisChild.name as string) == "showLinksOnly" do
-- 														(
-- 															format ("ShowLinksOnly found\n")
-- 														)														
														
														for cAttr = 0 to (thisChildAttrs.count - 1) do 
														(
															local thisAttr = thisChildAttrs.itemof(cAttr)

															if (thisAttr.name as string) == "value" do 
															(												
																setProperty thisData testFor[lf][2] thisAttr.value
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

					)
-- format ("----------------------------------------------------------------------------"+"\n")					
-- format ("bnGuid:"+(thisData.bnGuid as string)+"\n")
-- format ("bnId:"+(thisData.bnId as string)+"\n")
-- format ("bnName:"+(thisData.bnName as string)+"\n")
-- format ("bnClass:"+(thisData.bnClass as string)+"\n")
-- format ("bnSuperClass:"+(thisData.bnSuperClass as string)+"\n")
-- format ("bnPos:"+(thisData.bnPos as string)+"\n")
-- format ("bnEuler:"+(thisData.bnEuler as string)+"\n")
-- format ("bnParent:"+(thisData.bnParent as string)+"\n")
-- format ("bnObType:"+(thisData.bnObType as string)+"\n")
-- format ("bnWidth:"+(thisData.bnWidth as string)+"\n")
-- format ("bnHeight:"+(thisData.bnHeight as string)+"\n")
-- format ("bnTaper:"+(thisData.bnTaper as string)+"\n")
-- format ("bnLength:"+(thisData.bnLength as string)+"\n")
-- format ("bnSidefins:"+(thisData.bnSidefins as string)+"\n")
-- format ("bnSidefinssize:"+(thisData.bnSidefinssize as string)+"\n")
-- format ("bnSidefinsstarttaper:"+(thisData.bnSidefinsstarttaper as string)+"\n")
-- format ("bnSidefinsendtaper:"+(thisData.bnSidefinsendtaper as string)+"\n")
-- format ("bnFrontfin:"+(thisData.bnFrontfin as string)+"\n")
-- format ("bnFrontfinsize:"+(thisData.bnFrontfinsize as string)+"\n")
-- format ("bnFrontfinstarttaper:"+(thisData.bnFrontfinstarttaper as string)+"\n")
-- format ("bnFrontfinendtaper:"+(thisData.bnFrontfinendtaper as string)+"\n")
-- format ("bnBackfin:"+(thisData.bnBackfin as string)+"\n")
-- format ("bnBackfinsize:"+(thisData.bnBackfinsize as string)+"\n")
-- format ("bnBackfinstarttaper:"+(thisData.bnBackfinstarttaper as string)+"\n")
-- format ("bnBackfinendtaper:"+(thisData.bnBackfinendtaper as string)+"\n")
-- format ("bnGenmap:"+(thisData.bnGenmap as string)+"\n")
-- format ("bnBoxSize:"+(thisData.bnBoxSize as string)+"\n")
-- format ("bnColor:"+(thisData.bnColor as string)+"\n")
-- format ("bnSize:"+(thisData.bnSize as string)+"\n")
-- format ("bnCenterMarker:"+(thisData.bnCenterMarker as string)+"\n")
-- format ("bnAxisTripod:"+(thisData.bnAxisTripod as string)+"\n")
-- format ("bnCross:"+(thisData.bnCross as string)+"\n")
-- format ("bnBox:"+(thisData.bnBox as string)+"\n")
-- format ("bnConstantScreenSize:"+(thisData.bnConstantScreenSize as string)+"\n")
-- format ("bnDrawOnTop:"+(thisData.bnDrawOnTop as string)+"\n")
-- format ("bnDoftX:"+(thisData.bnDoftX as string)+"\n")
-- format ("bnDoftY:"+(thisData.bnDoftY as string)+"\n")
-- format ("bnDoftZ:"+(thisData.bnDoftZ as string)+"\n")
-- format ("bnDofrX:"+(thisData.bnDofrX as string)+"\n")
-- format ("bnDofrY:"+(thisData.bnDofrY as string)+"\n")
-- format ("bnDofrZ:"+(thisData.bnDofrZ as string)+"\n")
-- format ("bnDofsX:"+(thisData.bnDofsX as string)+"\n")
-- format ("bnDofsY:"+(thisData.bnDofsY as string)+"\n")
-- format ("bnDofsZ:"+(thisData.bnDofsZ as string)+"\n")					
-- format ("----------------------------------------------------------------------------"+"\n")										
-- 					local thisData = boneCreationData bnGuid:bnGuid bnId:bnId bnName:bnName bnClass:bnClass bnSuperClass:bnSuperClass bnPos:bnPos bnEuler:bnEuler bnParent:bnParent bnObType:bnObType bnWidth:bnWidth bnHeight:bnHeight bnTaper:bnTaper bnLength:bnLength bnSidefins:bnSidefins bnSidefinssize:bnSidefinssize bnSidefinsstarttaper:bnSidefinsstarttaper bnSidefinsendtaper:bnSidefinsendtaper bnFrontfin:bnFrontfin bnFrontfinsize:bnFrontfinsize bnFrontfinstarttaper:bnFrontfinstarttaper bnFrontfinendtaper:bnFrontfinendtaper bnBackfin:bnBackfin bnBackfinsize:bnBackfinsize bnBackfinstarttaper:bnBackfinstarttaper bnBackfinendtaper:bnBackfinendtaper bnGenmap:bnGenmap bnBoxSize:bnBoxSize bnColor:bnColor bnSize:bnSize bnCenterMarker:bnCenterMarker bnAxisTripod:bnAxisTripod bnCross:bnCross bnBox:bnBox bnConstantScreenSize:bnConstantScreenSize bnDrawOnTop:bnDrawOnTop bnDoftX:bnDoftX bnDoftY:bnDoftY bnDoftZ:bnDoftZ bnDofrX:bnDofrX bnDofrY:bnDofrY bnDofrZ:bnDofrZ bnDofsX:bnDofsX bnDofsY:bnDofsY bnDofsZ:bnDofsZ

					appendIfUnique boneDataArray thisData						
				)								
			)				

			if rootElement.name == "skeletonHierarchy" do
			(	
				--now we need to parse the skeletonHierarchy section
				--then for each node we find there, we find it in the boneDataArray by querying the bnName property
				--then we update that items bnParent
				
				childNodeElement = rootElement.childNodes
				
				for obj = 0 to (childNodeElement.count - 1) do 
				(
					local childElement = childNodeElement.itemof(obj)
					
					if childElement.name == "object" do 
					(
						local bName = undefined
						local bParent = undefined
						
						--now we need to find the name attribute
						local elementAttrs = childElement.attributes
						
						for eachAttr = 0 to (elementAttrs.count - 1 ) do
						(
							currentElemAttrs = elementAttrs.itemof(eachAttr)
							
							if (currentElemAttrs.Name as string) == "name" do
							(
								bName = (currentElemAttrs.value as string)
							)
						)	
						
						--now we find the children of this & look for Parent
						
						local objectChildren = childElement.childNodes
						
						for cn = 0 to (objectChildren.count - 1) do
						(
							local objElement = objectChildren.itemof(cn)
							
							if objElement.name == "Parent" do 
							(
								local objElementAttrs = objElement.attributes
								
								for cAttr = 0 to (objElementAttrs.count - 1) do
								(
									local childElement = objElementAttrs.itemof(cAttr)
									
									if childElement.name == "value" do 
									(
										bParent = (childElement.value as string)
									)
								)
							)
						)
						
						--now we parse the boneDataArray to find a matching bnName property for bName
						
						for bdata = 1 to boneDataArray.count do 
						(
							if boneDataArray[bdata].bnName == bName do 
							(
								boneDataArray[bdata].bnParent = bParent
							)
						)
					)
				)					
			)			
		)
	)
	
	format ("Finished parsing "+fatXmlFile +"\n")
-- 	format ((boneDataArray.count as string)+" total nodes added to boneDataArray."+"\n")
	
	return boneDataArray
)	
	
fn buildBoneObject bName startPos endPos = 
(
	local zaxis = [0,-1,0]
	
	local newBone = BoneSys.createBone startPos endPos zaxis

	newBone.name = bName
	
	return newBone
)

fn RSTA_buildPointObject bName = 
(
	marker = Point pos:[0,0,0] name:bname isSelected:off size:0.05 centermarker:off axistripod:off cross:off Box:on constantscreensize:off drawontop:off wirecolor:(color 0 255 0) 	
	return marker
)

fn RSTA_buildDummyObject bName = 
(
	marker = Dummy pos:[0,0,0] name:bname isSelected:off boxsize:[1,1,1] wirecolor:(color 0 255 0) 
	return marker
)

fn RSTA_parseFatData fatSkelData = 
(
	local propertyArray = #(
		--#(), --name
		--#(), --property names
		--#() --property value
	)
	
	
	for i in fatSkelData do 
	(
		properties = #(
			#(), -- object
			#(), --property
			#() --value
			)
		
		--format ((i as string)+"\n\n\n")
		
		local propNames = getPropNames i
		
		append properties[1] i.bnName

		for pName in propNames do 
		(
			local propValue = getProperty i pName
						
			if propValue == "true" do 
			(
				propValue = propValue as booleanClass
			)
			if propValue == "false" do 
			(
				propValue = propValue as booleanClass
			)			
			
			append properties[2] (substring (pName as string) 3 -1) --this strips off the bn prefix from the property name 
			append properties[3] propValue			
		)
		
		append propertyArray properties
	)
	
	return propertyArray
)

fn RSTA_buildSpring obj contType propertyData = 
(
	
	springCont = undefined
	
	if contType == "position" do
	(
		format ("Adding position spring to "+obj.name+"\n")
		springCont = obj.position.controller.available.controller = RsSpring()
	)
	if contType == "rotation" do 
	(
		--format ("Adding rotation spring to "+obj.name+"\n")
		springCont = obj.rotation.controller.available.controller = RsSpringRotationController()
	)
	
	local propNames = getPropNames propertyData
	
	for prop in propNames do 
	(
		hasThis = hasProperty springCont prop
		
		if hasThis == true then
		(
			--format ("prop:"+(prop as string)+"\n")
			propVal = getProperty propertyData prop
			--format ("propVal:"+(propVal as string)+"\n")			
			dataType = (classof (getProperty springCont prop))
				
			setProperty springCont prop (propVal as dataType)
		)
	)
)

fn RSTA_shortenScalarTargetNames expCont expStr = 
(
	
	
	--get the number of  scalarTargets in expCont
	--rename the scalarTarget
	--rename the target inside the expression string
	newScalarNames = #()

	numVals = #(
	#(0, "a"), --1
	#(1, "b"), --2
	#(2, "c"), --3
	#(3, "d"), -- 4
	#(4, "e"), --5
	#(5, "f"), --6
	#(6, "g"), --7
	#(7, "h"), --8
	#(8, "i"), --9
	#(9, "j") --0
	)
	
	
	local theScalarCount = expCont.numScalars()
	--first off build a list so we can order the scalars
-- 	for i = theScalarCount to 5 by -1 do
-- 	(
-- 		--get scalar names

-- 		thisScalarType = expCont.GetScalarType i
-- 		
-- 		if thisScalarType == #scalarTarget do
-- 		(
-- 		)
-- 	)		
	
	
	for i = theScalarCount to 5 by -1 do
	(
		--get scalar names

		thisScalarType = expCont.GetScalarType i
		
		if thisScalarType == #scalarTarget do
		(
			local thisScalarName = expCont.GetScalarName i
			
-- 			local sclrCnt = theScalarCount
			
-- 			local sclrCountString = (sclrCnt as string)
-- 				
-- 			for iG = 1 to sclrCountString.count do 	
-- 			(
-- 				--format ("i: "+(i as string)+"\n")
-- 				for nn = 1 to numVals.count do 
-- 				(
-- 					--format ("n: "+(n as string)+"\n")
-- 					if numVals[nn][1] == (sclrCountString[iG] as integer) then
-- 					(
-- 						sclrCountString[iG] = numVals[nn][2]
-- 					)
-- 				)
-- 			)
			
-- 			driverScalarName = ("d_"+sclrCountString)
			
			newStr = ""
			iStr = (i as string)
			for nn = 1 to iStr.count do
			(
				nChar = iStr[nn]
				for cc = 1 to NumVals.count do 
				(
					if numVals[cc][1] == (nChar as integer) then
					(
						newStr = newStr+numVals[cc][2]
					)
				)
			)
			
			driverScalarName = ("d_"+(newStr)+"_d")
				
			append newScalarNames driverScalarName	

			--now need to make a new scalar with this new name
			--get the target of the old one and point to the new one
			--then delete the old one
					
			local thisScalarTgt = undefined
						
						try ( --this will stop crashes for scalars which are broken/constants
						thisScalarTgt = expCont.GetScalarTarget thisScalarName asController:true
							)catch()
								
			expCont.AddScalarTarget driverScalarName thisScalarTgt
-- 			format ("Added "+driverScalarName+"\n")
			--now we need to delete the old sclar target
								
			expCont.DeleteVariable thisScalarName
-- 			format ("Deleted "+thisScalarName+"\n")					
			--now we'll replace the scalar in the string
-- 			format ("Initial String:     :\n"+expStr+"\n")
			expStr = RSTA_exprScalarNameReplace expStr thisScalarName driverScalarName	
-- 			format ("Resultant exprString:\n"+expStr+"\n")				
		)								
	)	
-- 	
-- 	for nam in newScalarNames do 
-- 	(
-- 	)
	
	return expStr
)

fn RSTA_convertNumbersToScalarConstants expStr =
(
	--local regExprStr = @"(-?[0-9]?\.?\.?[0-9]+\.?)"
-- 	local regExprStr = @"([0-9]?\.?\.?[0-9]+\.?)"
	local regExprStr = "([0-9]+\.\[0-9-+/*]|[0-9]+\.[0-9]+|[0-9]+\D|\D\.[0-9]+)"

	
	local rgx = dotNetObject "System.Text.RegularExpressions.Regex" regExprStr
	
-- 	testVal = rgx.IsMatch expStr
	local matches = rgx.matches expStr
	
	local scalarData = #()
	
	if matches.count > 0 then
	(
-- 		format ((matches.count as string)+" total matches found\n")
		
		for i = 0 to (matches.count - 1) do 
		(
			local thisMatch = matches.item[i]
			
			local index = (thisMatch.Index + 1)
			local thisLength = thisMatch.Length
			
-- 			showProperties thisMatch
			
			local thisVal = thisMatch.Value 
			
			thisValCount = thisVal.count
			if thisVal[thisValCount] == "." do
			(
				thisVal = thisVal+"0"
			)
			
-- 			format ((i as string)+": "+(thisVal as string)+" index: "+(index as string)+" thisLength:"+(thisLength as string)+"\n")
			
			local scalarName = ("c_"+(i as string))
				
			append scalarData #(scalarName,thisVal, index, thisLength)
		)
	)
	else
	(
		format ("Zero matches found\n")
	)
	
	return scalarData
)

fn RSTA_buildExpression obj contType driverData caDataArray loadAsThreeLateral = 
(
	expCont = undefined
	
	contType = toLower contType
	
	--now we'll loop through and create the scalar variables
	
	local propNames = getPropNames driverData	

	for prop in propNames do 
	(		
		driverInfoArray = getProperty driverData prop
		
		if (prop as string) == "drivingObj" do 
		(
			local setExp = false

			initialExprStr = driverData.ExpressionString													
			
			if driverInfoArray != undefined then
			(		
				--format ("driverInfoArray: "+(driverInfoArray as string)+"\n")
				
				for drv = 1 to driverInfoArray[1].count do 
				(
					drivingName = driverInfoArray[1][drv] --name of the scalar target object ie the name of the bone we use as a driver
					
					drivingObject = (getNodeByName drivingName)
					
					if (toLower drivingName) != ("springnode") do 
					(
						
						
						--create the scalars
						if drivingObject != undefined then
						(
							setExp = true --used to track if we should actually build the expression
							
							drivingObjControllerName = driverInfoArray[4][drv]
							
							expCont = undefined

							if (substring contType 3 -1) == "position" then
							(
								foundCont = false
								--format (obj.name+"\n")
								for c = 1 to obj.position.controller.count do 
								(
									thisCn = (obj.position.controller.getName c)
									
									if thisCn == drivingObjControllerName then
									(
										expCont = obj.position.controller[c]
										foundCont = true
										
										--format ("foundCont is true for "+obj.name+" "+drivingObjControllerName+"\n")
									)
								)
								
								if foundCont == false do
								(
									--format ("foundCont is false for "+obj.name+" "+drivingObjControllerName+"\n")
									obUdp = getUserProp obj "knownObjectType"
									
									if obUdp == "joystick" then
									(
										expCont = obj.position.controller[2].controller = Position_XYZ()
										contCount = obj.position.controller.count
										obj.position.controller.setName (2) drivingObjControllerName --if we dont set the name here then we end up with instancd controllers. Christ knows why!										
									)
									else
									(
										expCont = obj.position.controller.available.controller = Position_XYZ()
										contCount = obj.position.controller.count
										obj.position.controller.setName (contCount) drivingObjControllerName --strip 1 off so we dont count 'available
										--format ("Set controller name on "+obj.name+" to "+(drivingObjControllerName as string)+"\n")
									)
								)

								if contType == ("x_position") then
								(
									if classof expCont.X_Position.controller != Float_Expression then
									(
										expCont = expCont.X_Position.controller = Float_Expression()
									)
									else
									(
										expCont = expCont.X_Position.controller
									)
								)
								else
								(
									if contType == ("y_position") then
									(
										if classof expCont.Y_Position.controller != Float_Expression then 
										(
											expCont = expCont.Y_Position.controller = Float_Expression()
										)
										else
										(
											expCont = expCont.Y_Position.controller 
										)
									)
									else
									(
										if contType == ("z_position") then
										(
											if classof expCont.Z_Position.controller != Float_Expression then
											(
												expCont = expCont.Z_Position.controller = Float_Expression()
											)
											else
											(
												expCont = expCont.Z_Position.controller 
											)
										)
									)	
								)
							)
							else
							(
								if (substring contType 3 -1) == "rotation" then
								(
									foundCont = false
/*
****************************************************************************************************************************************************************************************
NEED TO DO A HUGE HACK HERE FOR 3 LATERAL HEADS TO TAKE FLOAT_LISTS OUT OF THE EQUATION FOR ACCURACY REASONS
****************************************************************************************************************************************************************************************									
*/									
									expCont = undefined
									
-- 									if loadAsThreeLateral == true then
-- 									(
-- 										expCont = obj.Rotation.controller = Euler_XYZ()
-- 									)
-- 									else									
-- 									(
										for c = 1 to obj.Rotation.controller.count do 
										(
											thisCn = (obj.Rotation.controller.getName c)
											if thisCn == drivingObjControllerName then
											(
												expCont = obj.Rotation.controller[c]
												foundCont = true
											)
										)
											
										if foundCont == false do
										(
											expCont = obj.Rotation.controller.available.controller = Euler_XYZ()

											local contCount = obj.Rotation.controller.count
											
											obj.Rotation.controller.setName (contCount) drivingObjControllerName --strip 1 off so we dont count 'available
										)	
-- 									)
									
									if contType == "x_rotation" then
									(
										if classof expCont.X_Rotation.controller != Float_Expression then 
										(
											expCont = expCont.X_Rotation.controller = Float_Expression()
										)
										else
										(
											expCont = expCont.X_Rotation.controller 
										)
									)
									else
									(
										if contType == "y_rotation" then
										(
											if classof expCont.Y_Rotation.controller != Float_Expression then
											(
												expCont = expCont.Y_Rotation.controller = Float_Expression()
											)
											else
											(
												expCont = expCont.Y_Rotation.controller
											)
										)
										else
										(
											if contType == "z_rotation" then
											(
												if classof expCont.Z_Rotation.controller != Float_Expression then
												(
													expCont = expCont.Z_Rotation.controller = Float_Expression()
												)
												else
												(
													expCont = expCont.Z_Rotation.controller
												)
											)
										)
									)
								)
								else
								(
									if (substring contType 3 -1) == "scale" then
									(
										foundCont = false
										for c = 1 to obj.Scale.controller.count do 
										(
											thisCn = (obj.Scale.controller.getName c)
											
											if thisCn == drivingObjControllerName do
											(
												expCont = obj.Scale.controller[c]
												foundCont = true
											)
										)
										
										if foundCont == false do
										(
											expCont = obj.Scale.controller.available.controller = ScaleXYZ()
											local contCount = obj.Scale.controller.count
											obj.Scale.controller.setName (contCount) drivingObjControllerName --strip 1 off so we dont count 'available										
										)
											
										if contType == "x_scale" then
										(
											if classof expCont.X_Scale.controller != Float_Expression then
											(
												expCont = expCont.X_Scale.controller = Float_Expression()
											)
											else
											(
												expCont = expCont.X_Scale.controller
											)
										)
										else
										(
											if contType == "y_scale" then
											(
												if classof expCont.Y_Scale.controller != Float_Expression then
												(
													expCont = expCont.Y_Scale.controller = Float_Expression()
												)
												else
												(
													expCont = expCont.Y_Scale.controller
												)
											)
											else
											(
												if contType == "z_scale" then
												(
													if classof expCont.Z_Scale.controller != Float_Expression then
													(
														expCont = expCont.Z_Scale.controller = Float_Expression()
													)
													else
													(
														expCont = expCont.Z_Scale.controller 
													)
												)
											)
										)
									)								
								)
							)
							
							if expCont == undefined do 
							(
								messagebox ("expCont not created via "+(contType as string)+" on "+obj.name+"\n")
							)	


														
							
							--think we dont need to loop thru no of scalars cos we know we want to use the same index as we do for drivingName
							sclrCount = drv
-- 							for sclrCount = 1 to driverInfoArray[2].count do
-- 							(	
								driverScalarName = driverInfoArray[2][sclrCount] --name of the scalar
						
								
-- 								format ("Renamed "+(newScalarNames.count as string)+" scalars.\n")
							
								driverController = driverInfoArray[3][sclrCount] --if we are AXIS_ position/rotation/scale
								drivingObjRolloutName = driverInfoArray[5][sclrCount]

								--now what we can do is parse through the scalarName
								--if it doesnt contain _Position, _Rotation or _Scale 
								--then we know its a custom attr
								
								isCustAttr = true
								tType = undefined
								
								if (matchpattern driverController pattern:"*_Position" ) == true then
								(
									isCustAttr = false
									tType = "Position"
								)
								else
								(
									if (matchpattern driverController pattern:"*_Rotation" ) == true then
									(
										isCustAttr = false
										tType = "Rotation"
									)
									else
									(
										if (matchpattern driverController pattern:"*_Scale" ) == true then
										(
											isCustAttr = false
											tType = "Scale"
										)
										else
										(
										)
									)
								)
								
								if isCustAttr == false then
								(
									driverControllerStr = ("$"+drivingObject.name+"."+tType+".controller[2]"+"."+driverController+".controller")

									driverController = execute driverControllerStr
																		
									expCont.AddScalarTarget driverScalarName driverController
-- 									format ("None CA scalar "+driverScalarName+" added for "+driverControllerStr+"\n")
								)
								else
								(			
									--ok this is a customAttr so we need to find the relevant custAttr object
									foundRightNode = false
									
									for ca = 1 to caDataArray.count do 
									(
										caDataNode = caDataArray[ca]
										if (toLower caDataNode.holderObj) == (toLower drivingObject.name) then
										(
											pbuiArr = caDataNode.pb_ui
											for pbui = 1 to pbuiArr.count do 
											(
												pbuiNode = pbuiArr[pbui]
	 											if (toLower (pbuiNode as string) ) == (toLower (driverController as string)) then 
	 											(
													driverControllerStr =  ("$"+drivingObject.name+".modifiers[#Attribute_Holder]."+drivingObjRolloutName+"."+driverController+".controller")

													driverController  = execute driverControllerStr

													expCont.AddScalarTarget driverScalarName driverController
-- 													format ("CA scalar "+driverScalarName+" added for "+driverControllerStr+"\n")
	 											)
											)
										)
										else
										(

										)
									)
								)
-- 							)					
						)
						else
						(
							format ("FUCKSTICKS! We couldn't find drivingObject "+drivingName+" item for index "+(drv as string)+": "+(driverInfoArray[1][drv] as string)+"\n")
						)
					)
				)
				
-- 				initialExprStr = driverData.ExpressionString
				
				
				if setExp == true do 
				(
					exprString = initialExprStr

					
					--format ("Testing "+exprString+"\n")
					
					if loadAsThreeLateral == true do 
					(
						--ESSENTIALLY THIS BIT TRIES TO MAKE THE EXPRESSION STRING AS SHORT AS POSSIBLE SO IT FITS INSIDE THE CONTROLLER.
						scalarConstants = RSTA_convertNumbersToScalarConstants exprString
						
						--have to do this backwards otherwise we fuck up the string index
						for scal = scalarConstants.count to 1 by -1 do 
						(
							scalName = scalarConstants[scal][1]
							scalVal = scalarConstants[scal][2]
							scalIndex = scalarConstants[scal][3]
							scalLength = scalarConstants[scal][4]
							
							expCont.AddScalarConstant scalName (scalVal as float)
							
	-- 						exprString = replace exprString scalIndex scalLength (" "+scalName)
							exprString = replace exprString scalIndex scalLength (scalName)
						)
						
	-- 					RSTA_exprScalarNameReplace exprString initScalar NewScalar
						
						expCont.SetDescription exprString
						exprString = RSTA_shortenScalarTargetNames expCont exprString
												
						exprString = RSTA_exprScalarNameReplace exprString ") + (" ")+(" --trying to strip even more whitespace out
						exprString = RSTA_exprScalarNameReplace exprString ", " ","
						exprString = RSTA_exprScalarNameReplace exprString " < " "<"
						
	-- 					if exprString.count > expLength[2] do
						if exprString.count > 4000 do
						(
							append expLength[1] expCont
							append expLength[2] exprString.count
						)						
					)
					
					
					expCont.SetExpression (exprString)
					
-- 						try(
-- 	-- 						expCont.SetExpression ("degToRad("+exprString+")")) catch(
-- 							expCont.SetExpression (exprString)) catch(
-- 							
-- 							format ("----------------------\nExpression Fail on "+obj.name+"\n"+"initial expstring: "+initialExprStr+"\nfinal expString: "+exprString+"\n")
-- 						)
						
				)			
			)
			else
			(
				format ("WARNING! Error encountered when building expressions for "+obj.name+" "+contType+" Is your XML valid?\n")
			)
		)
	)
)

fn RSTA_buildLookAt obj paramArray = 
(
	--first off ad the lookAt controller
	format ("Building lookat controller on "+obj.name+"\n")
	local laCont = obj.rotation.controller.available.controller = LookAt_Constraint ()
	
	--now we'll parse the properies in paramArray
	
	local propNames = getPropNames paramArray
	
	for prop in propNames do 
	(		
		propVal = getProperty paramArray prop
		
		if (prop as string) == "targetArray" do 
		(			
			for tgtW = 1 to propVal[1].count do 
			(
				targetObj = getNodeByName propVal[1][tgtw]
				targetWeight = (propVal[2][tgtw] as float)
				
				laCont.appendTarget targetObj targetWeight
			)
		)
		
		hasThis = hasProperty laCont prop
		
		if hasThis == true then
		(
			--now i need to find what data type the actual object property is
			--then i need to convert the actualProp value to that type
			
			dataType = (classof (getProperty laCont prop))
			
			if dataType != UndefinedClass then
			(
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

fn applyXmlPropertyToStruct propertyName xmlNode structNode =
(
	structProperty = getProperty structNode (propertyName as string)
	dataNode = #()
	attrVal = xmlNode.getAttribute "value"
	append dataNode attrVal
	
	if structProperty == undefined then
	(
		setProperty structNode propertyName dataNode
	)
	else
	(
		newData = #()
		
		if ((classof structProperty) as string) == "Array" then
		(
			join structProperty dataNode
		)
		else
		(
-- 			setProperty structNode propertyName dataNode
		)		
	)
)

fn RSTA_createCustomAttribute obj modif caData = 
(
	/**
	THIS FUNCTION WILL CREATE CUSTOM ATTRIBUTES WITHIN THE
	MODIFIER 'modif', ON OBJECT obj USING THE PARAMETERS STORED IN
	THE STRUCT caData
	**/
	
	
	/**
******************************
	SHOULD I CHANGE THIS INTO A LARGE EXECUTE FROM THE OTHER CA DATA?
	THIS WAY I COULD POTENTIALLY APPEND AN ATTRIBUTE TO AN EXISTING 
	ROLLOUT ALREADY PRESENT ON THE OBJECT, RATHER THAN JUS BLATTING AND
	CREATING A NEW ONE.
*******************************	
	**/
	
	for cd = 1 to caData.attrDef.count do
	(
		newCaDefinition = caData.attrDef[cd]
		
		charToChange = #(
			#("@apos", "'"),
			#("Redefine:CAT_CurrentDef", "")
			)
		
		newCaDefinition	= RSTA_removeIllegalCharacterFromXmlString newCaDefinition charToChange
		newCaDefinition = execute newCaDefinition
		custAttributes.add modif newCaDefinition	

		--now we need to add a controller to the modifier	
			
	)
	
	modif = exprForMaxObject modif
	for ca = 1 to caData.pb_ui.count do 
	(
-- 		format ("caData.pb_default: "+(caData.pb_default as string)+"\n")
		defaultVal = caData.pb_default[ca]
-- 			format ("defaultVal: "+(defaultVal as string)+"\n")		
		
		local newCaName = caData.pb_ui[ca]

		local newCaRollout = caData.rolloutName[ca]
		
		if newCaRollout != undefined do 
		(
			local exStr = ((modif as string)+"."+(newCaRollout as string)+"."+(newCaName as string)+".controller = bezier_float ()")

			local newCa = execute exStr	

				valStr = ((modif as string)+"."+(newCaRollout as string)+"."+(newCaName as string)+" = "+(defaultVal as string))
				format ("valStr: "+valStr+"\n")
					execute valStr
		)
	)	
)

fn RSTA_parseExprXML exprXmlFile loadAsThreeLateral = 
(
	--now we need to parse dataArray and then we can derive what kind of expression we need to do
	--struct exprDrivenObjectData ( lookAtKey, drivenObjectName, drivenAxis, drivingObj, driverScalar, driverScalarName, ExpressionString )
	struct exprDrivenObjectData ( lookAtKey, drivenObjectName, drivenAxis, drivingObj, ExpressionString )
	struct drivingObjectData (drivingObjName, drivingObjScalarName, drivingObjController, drivingObjControllerName , drivingObjRolloutName )
	struct custAttrData (holderObj, AttrName, pb_name, pb_default, pb_OrigName, pb_ownerObject, pb_ui, pb_type, orient, String, enabled, alpha, name, default, align, ticks, color, checked, labelOnTop, ownerObject, height, array, width, offset, range, highlightColor, ui, type, items, rolloutName, attrDef)
	
	struct lookAtTargets (targetObj, weight)
	struct lookAtData (lookAtKey, weight, RELATIVE, lookat_vector_length, set_orientation, target_axis, target_axisFlip, upnode_axis, upnode_world, pickUpNode, StoUP_axis, StoUP_axisFlip, viewline_length_abs, upnode_ctrl, targetArray)
	
	struct springData (holderObj, transType, strengthX, strengthY, strengthZ, dampenX, dampenY, dampenZ, linkParams, xLimitMin, yLimitMin, zLimitMin, xLimitMax, yLimitMax, zLimitMax, preserveXFormsOnFreeze, gravityX, gravityY, gravityZ, gravity_axisX, gravity_axisY, gravity_axisZ)

	local exprDrivenObjectDataArray = #() --array used to contain the exprDrivenObj structs
	local drivingObjDataArray = #()
	local custAttrDataArray = #()
	local lookAtTargetArray = #()
	local lookAtDataArray = #()
	local springDataArray = #()
	
	if exprXmlFile != undefined then
	(		
		xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load exprXmlFile
		xmlRoot = xmlDoc.document.DocumentElement	

		-- Parse the XML
		rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
	
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			rootElement = rootNodeElement.itemof(i)
			
			if rootElement.name == "expressionDrivenObjects" do
			(	
				--ok we now need to find a child called Object
				childNodeElement = rootElement.childNodes
				
				format ("Parsing "+(childNodeElement.count as string)+" expressionData nodes..."+"\n")
				
				for obj = 0 to (childNodeElement.count - 1) do 
				(
					childElement = childNodeElement.itemof(obj)
					
					if childElement.name == "drivenObject" do 
					(	
						local thisData = exprDrivenObjectData()

						setProperty thisData #drivingObj driverData	
						drivenObjectData = #()
						
						local childElementChild = childElement.childNodes
						
						for obj2 = 0 to (childElementChild.count - 1) do 
						(
							local childElement2 = childElementChild.itemof(obj2)						
						
							local drvObjectName = undefined
							
							--now we need to look for the transform child then query its children
							if (childElement2.Name as string) == "drivenObjectName" do
							(
								attrVal = childElement2.getAttribute "value"
								
								setProperty thisData #drivenObjectName attrVal
								
								drvObjectName  = attrVal
								
							)
							
							if (childElement2.Name as string) == "drivenAxis" do 
							(
								attrVal = childElement2.getAttribute "value"
								
								setProperty thisData #drivenAxis attrVal
							)
							
							if (childElement2.Name as string) == "drivingObj" do 
							(								
								attrObjName = childElement2.getAttribute "objName"
								attrObjScalarName = childElement2.getAttribute "objScalarName"
								attrObjDriverController = childElement2.getAttribute "objDriverController"
								attrObjControllerName = childElement2.getAttribute "objControllerName"
								attrObjRolloutName = childElement2.getAttribute "objRolloutName"
								--format ("attrObjName: "+(attrObjName as string)+" attrObjScalarName: "+(attrObjScalarName as string)+" attrObjDriverController: "+(attrObjDriverController as string)+"\n")
								
								--THIS IS THE NAMES OF THE PROPERTIES IN THE STRUCT:
								--( lookAtKey, drivenObjectName, drivenAxis, drivingObj, ExpressionString ) 
								
								--check to see if the drivingObj part of the struct already has data in it.
								--if not then we canjust set the property to be the driverData array
								--otherwise we join the data already in that parametr with the new driverData
								dataNode = getProperty thisData "drivingObj"
	
								--driverData = #(
									--#(), --objName
									--#(), --objScalarName
									--#() --objDriverController
									--)								

								driverData = #(#(), #(),#(), #(), #() )								
									
								if dataNode == undefined then
								(
									append driverData[1] attrObjName
									append driverData[2] attrObjScalarName
									append driverData[3] attrObjDriverController 
									append driverData[4] attrObjControllerName
									append driverData[5] attrObjRolloutName
									setProperty thisData #drivingObj driverData	
								)
								else
								(
									append driverData[1] attrObjName
									append driverData[2] attrObjScalarName
									append driverData[3] attrObjDriverController 
									append driverData[4] attrObjControllerName
									append driverData[5] attrObjRolloutName

									newData1 = join dataNode[1] driverData[1]
									newData2 = join dataNode[2] driverData[2]
									newData3 = join dataNode[3] driverData[3]
									newData4 = join dataNode[4] driverData[4]
									newData5 = join dataNode[5] driverData[5]
									
									
									newData = #(newData1, newData2,newData3, newData4, newData5)
									
									setProperty thisData #drivingObj newData	
								)	
								
-- 								for dd = 1 to driverData.count do
-- 								(
-- 									format ("dd:"+(dd as string)+" "+(driverData[dd] as string)+"\n")
-- 								)
								
							)	

							if (childElement2.Name as string) == "ExpressionString" do 
							(
								attrVal = childElement2.getAttribute "value"
								
								setProperty thisData #ExpressionString attrVal
							)	
							
							if (childElement2.Name as string) == "lookAtKey" do 
							(
								attrVal = childElement2.getAttribute "value"
								
								setProperty thisData #lookAtKey attrVal
							)	

							appendIfUnique exprDrivenObjectDataArray thisData	

						)
					)
				)
			)
			
			if rootElement.name == "customAttributeData" do 
			(
				
				
				childNodeElement = rootElement.childNodes
				
				format ("Parsing "+(childNodeElement.count as string)+" customAttributeData nodes..."+"\n")
				
				for obj = 0 to (childNodeElement.count - 1) do 
				(
					local thisData = custAttrData()
					
					rollouts = #()
					
					holderElement = childNodeElement.itemof(obj)
					
					--need to set holderObject to this Element
					thisData.holderObj = holderElement.name

					holderElementChildren = holderElement.childNodes
					
					for obj2 = 0 to (holderElementChildren.count - 1) do 
					(
						rolloutNameElement = holderElementChildren.itemof(obj2)
						
						--this is the name of the rollout
						thisData.rolloutName = rolloutNameElement.name
						
						setProperty thisData #rolloutName rolloutNameElement.name
												
						rolloutNameChildren = rolloutNameElement.childNodes
						
						for obj3 = 0 to (rolloutNameChildren.count - 1) do 
						(
							local rollChild = rolloutNameChildren.itemof(obj3)
							
							if rollChild.name == "attributeDefinition" then 
							(
								local pbTypeChild = rollChild.childNodes
						
								for obj4 = 0 to (pbTypeChild.count - 1) do 
								(
									thisChildNode = pbTypeChild.itemof(obj4)
																	
									if thisChildNode.name == "attrDef" do 
									(
										attrVal = thisChildNode.getAttribute "value"	
										applyXmlPropertyToStruct #attrDef thisChildNode thisData												
									)
								)
							)
							else
							(	
								attrNameNode = getProperty thisData "AttrName"
								
								attrNameData = #()
															
								AttrNameElement = rollChild
								
								if attrNameNode == undefined then
								(
									append attrNameData attrNameElement.name
									setProperty thisData #AttrName attrNameData
								)
								else
								(
									append attrNameData attrNameElement.name
									newData = join attrNameNode attrNameData
									setProperty thisData #AttrName newData
								)
								
								attrElementChildren = attrNameElement.childNodes
								for obj5 = 0 to (attrElementChildren.count - 1) do
								(
									pbType = attrElementChildren.itemof(obj5)
									
									if pBType.name == "paramBlockDefinition" do
									(														
										local pbTypeChild = pBType.childNodes
								
										for obj4 = 0 to (pbTypeChild.count - 1) do 
										(
											thisChildNode = pbTypeChild.itemof(obj4)
															
											if thisChildNode.name == "name" do 
											(	
												applyXmlPropertyToStruct #pb_name thisChildNode thisData												
											)
											
											if thisChildNode.name == "default" do 
											(
												applyXmlPropertyToStruct #pb_default thisChildNode thisData
											)

											if thisChildNode.name == "OrigName" do 
											(
												applyXmlPropertyToStruct #pb_OrigName thisChildNode thisData
											)	

											if thisChildNode.name == "ownerObject" do 
											(
												applyXmlPropertyToStruct #pb_ownerObject thisChildNode thisData
											)	

											if thisChildNode.name == "ui" do 
											(
												applyXmlPropertyToStruct #pb_ui thisChildNode thisData
											)	
											
											if thisChildNode.name == "type" do 
											(
												applyXmlPropertyToStruct #pb_type thisChildNode thisData
											)									
										)
									)
									
									if pBType.name == "uiItemDefinition" do
									(
										local pbTypeChild = pBType.childNodes
								
										for obj4 = 0 to (pbTypeChild.count - 1) do 
										(
											thisChildNode = pbTypeChild.itemof(obj4)
																			
											if thisChildNode.name == "orient" do 
											(
												applyXmlPropertyToStruct #orient thisChildNode thisData
											)
											
											if thisChildNode.name == "String" do 
											(
												applyXmlPropertyToStruct #String thisChildNode thisData
											)	

											if thisChildNode.name == "enabled" do 
											(
												applyXmlPropertyToStruct #enabled thisChildNode thisData
											)	

											if thisChildNode.name == "alpha" do 
											(
												applyXmlPropertyToStruct #alpha thisChildNode thisData
											)		

											if thisChildNode.name == "name" do 
											(
												applyXmlPropertyToStruct #name thisChildNode thisData
											)	

											if thisChildNode.name == "default" do 
											(
												applyXmlPropertyToStruct #default thisChildNode thisData
											)		

											if thisChildNode.name == "align" do 
											(
												applyXmlPropertyToStruct #align thisChildNode thisData
											)		

											if thisChildNode.name == "ticks" do 
											(
												applyXmlPropertyToStruct #ticks thisChildNode thisData
											)		

											if thisChildNode.name == "color" do 
											(
												applyXmlPropertyToStruct #color thisChildNode thisData
											)	

											if thisChildNode.name == "checked" do 
											(
												applyXmlPropertyToStruct #checked thisChildNode thisData
											)	

											if thisChildNode.name == "labelOnTop" do 
											(
												applyXmlPropertyToStruct #labelOnTop thisChildNode thisData
											)		

											if thisChildNode.name == "ownerObject" do 
											(
												applyXmlPropertyToStruct #ownerObject thisChildNode thisData
											)	

											if thisChildNode.name == "height" do 
											(
												applyXmlPropertyToStruct #height thisChildNode thisData
											)	

											if thisChildNode.name == "Array" do 
											(
												applyXmlPropertyToStruct #Array thisChildNode thisData
											)	

											if thisChildNode.name == "width" do 
											(
												applyXmlPropertyToStruct #width thisChildNode thisData
											)		

											if thisChildNode.name == "offset" do 
											(
												applyXmlPropertyToStruct #offset thisChildNode thisData
											)	

											if thisChildNode.name == "range" do 
											(
												applyXmlPropertyToStruct #range thisChildNode thisData
											)	

											if thisChildNode.name == "highlightColor" do 
											(
												applyXmlPropertyToStruct #highlightColor thisChildNode thisData
											)		

											if thisChildNode.name == "ui" do 
											(
												applyXmlPropertyToStruct #ui thisChildNode thisData
											)	

											if thisChildNode.name == "type" do 
											(
												applyXmlPropertyToStruct #type thisChildNode thisData
											)	

											if thisChildNode.name == "items" do 
											(
												applyXmlPropertyToStruct #items thisChildNode thisData
											)	
										
											if thisChildNode.name == "rolloutName" do 
											(
												--have to handle rollouts slightly differently as we have huge trouble not getting them overwriting each other
												aVal = thisChildNode.getAttribute "value"
												append rollouts aVal
											)									
										)
									)	
								)
							)
						)
					)
					thisData.rolloutName = rollouts
					append custAttrDataArray thisData
				)


			)
			
			if rootElement.name == "lookAtControllers" do 
			(
				
				
				childNodeElement = rootElement.childNodes
				
				format ("Parsing "+(childNodeElement.count as string)+" lookAtControllers nodes..."+"\n")
				
				for obj = 0 to (childNodeElement.count - 1) do 
				(
					local thisData = lookAtData()
					
					childElement = childNodeElement.itemof(obj)
					
					thisData.lookAtKey = childElement.name
					
					childElementChildren = childElement.childNodes
					
					for obj2 = 0 to (childElementChildren.count - 1) do 
					(
						thisChildNode = childElementChildren.itemof(obj2)
						
						if thisChildNode.name == "weight" do 
						(
							attrVal = thisChildNode.getAttribute "value"							
							setProperty thisData #weight attrVal
						)
						
						if thisChildNode.name == "RELATIVE" do 
						(
							attrVal = thisChildNode.getAttribute "value"							
							setProperty thisData #RELATIVE attrVal
						)	

						if thisChildNode.name == "lookat_vector_length" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #lookat_vector_length attrVal
						)	

						if thisChildNode.name == "set_orientation" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #set_orientation attrVal
						)	

						if thisChildNode.name == "target_axis" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #target_axis attrVal
						)	

						if thisChildNode.name == "target_axisFlip" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #target_axisFlip attrVal
						)

						if thisChildNode.name == "upnode_axis" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #upnode_axis attrVal
						)	

						if thisChildNode.name == "upnode_world" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #upnode_world attrVal
						)		

						if thisChildNode.name == "pickUpNode" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #pickUpNode attrVal
						)	

						if thisChildNode.name == "StoUP_axis" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #StoUP_axis attrVal
						)	

						if thisChildNode.name == "StoUP_axisFlip" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #StoUP_axisFlip attrVal
						)	

						if thisChildNode.name == "viewline_length_abs" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #viewline_length_abs attrVal
						)	

						if thisChildNode.name == "upnode_ctrl" do 
						(
							attrVal = thisChildNode.getAttribute "value"
							setProperty thisData #upnode_ctrl attrVal
						)	

						if thisChildNode.name == "targetObject" do 
						(
							attrtargetObjName = thisChildNode.getAttribute "targetObjName"
							attrtargetWeight = thisChildNode.getAttribute "targetWeight"
							
							dataNode = getProperty thisData "targetArray"
							
							targetObjArray = #(
									#(), --targetObj
									#() --targetWeight
								)
									
							if dataNode == undefined then
							(
								
								append targetObjArray[1] attrtargetObjName
								append targetObjArray[2] attrtargetWeight	
								setProperty thisData #targetArray targetObjArray
							)
							else
							(
								targetObjArray = thisData.targetArray
								append targetObjArray[1] attrtargetObjName
								append targetObjArray[2] attrtargetWeight	
								
								newData1 = join dataNode[1] targetObjArray[1]
								newData2 = join dataNode[2] targetObjArray[2]
								
								newData = #(
									newData1,
									newData2--,
									)

								setProperty thisData #targetArray newData		
							)
						)												
					)
					append lookAtDataArray thisData
				)
				
			)
			
			if rootElement.name == "springDrivenObjects" do 
			(
				childNodeElement = rootElement.childNodes
				
				format ("Parsing "+(childNodeElement.count as string)+" customAttributeData nodes..."+"\n")
				
				for obj = 0 to (childNodeElement.count - 1) do 
				(
					local thisData = springData()
					
					childElement = childNodeElement.itemof(obj)
					
					thisData.holderObj = childElement.name
					
					childElementChildren = childElement.childNodes
					
					for obj2 = 0 to (childElementChildren.count - 1) do 
					(	
						transElement = childElementChildren.itemof(obj2)
						
						thisData.transType = transElement.name
						
						transElementChildren = transElement.childNodes
						
						for obj3 = 0 to (transElementChildren.count - 1) do
						(
							thisChildNode = transElementChildren.itemof(obj3)
							
							if thisChildNode.name == "strengthX" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #strengthX attrVal
							)
							
							if thisChildNode.name == "strengthY" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #strengthY attrVal
							)

							if thisChildNode.name == "strengthZ" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #strengthZ attrVal
							)	

							if thisChildNode.name == "dampenX" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #dampenX attrVal
							)	

							if thisChildNode.name == "dampenY" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #dampenY attrVal
							)	

							if thisChildNode.name == "dampenZ" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #dampenZ attrVal
							)	

							if thisChildNode.name == "linkParams" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #linkParams attrVal
							)	

							if thisChildNode.name == "xLimitMin" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #xLimitMin attrVal
							)	

							if thisChildNode.name == "yLimitMin" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #yLimitMin attrVal
							)	

							if thisChildNode.name == "zLimitMin" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #zLimitMin attrVal
							)	

							if thisChildNode.name == "xLimitMax" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #xLimitMax attrVal
							)	

							if thisChildNode.name == "yLimitMax" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #yLimitMax attrVal
							)	

							if thisChildNode.name == "zLimitMax" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #zLimitMax attrVal
							)	

							if thisChildNode.name == "preserveXFormsOnFreeze" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #preserveXFormsOnFreeze attrVal
							)	

							if thisChildNode.name == "gravityX" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #gravityX attrVal
							)	

							if thisChildNode.name == "gravityY" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #gravityY attrVal
							)	

							if thisChildNode.name == "gravityZ" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #gravityZ attrVal
							)	

							if thisChildNode.name == "gravity_axisX" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #gravity_axisX attrVal
							)	

							if thisChildNode.name == "gravity_axisY" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #gravity_axisY attrVal
							)	

							if thisChildNode.name == "gravity_axisZ" do 
							(
								attrVal = thisChildNode.getAttribute "value"
								setProperty thisData #gravity_axisZ attrVal
							)							
						)
					)

					append springDataArray thisData					
				)
			)
		)
		
		--now we have all the data from the xml file parsed we now need to check if there are any custom attributes which need generating
		
		if custAttrDataArray.count != 0 do 
		(
			for cd = 1 to custAttrDataArray.count do 
			(
				caData = custAttrDataArray[cd]
				holderObj = getNodeByName caData.holderObj
				
				if holderObj != undefined then
				(
					--first off test if the custom attrbiute is there
					if holderObj.modifiers[#Attribute_Holder] == undefined then
					(
						--ok we need to make a new attr holder
						addModifier holderObj (EmptyModifier()) 					
						modif = holderObj.modifiers[#Attribute_Holder]
							
						RSTA_createCustomAttribute holderObj modif caData
					)
					else
					(
						format ("Found existing attribute holder on "+holderObj.name+"\n")
						--there is an attribute holder already present.
						--we need to see if it has the attribute we are wanting to add.
						
						attrToCreate = caData.AttrName
						attrDef = caData.attrDef
						
						attrAlreadyExists = false
						
						storedAttrData = #(
						#(), --paramblock Data
						#(), -- uiItem data
						#(),
						#()
						)	
						
						storedAttrData = RSTA_getAttrDataFromCustomAttrDefinition holderObj storedAttrData
						
						for ad = 1 to attrDef.count do
						(
							for sa = 1 to storedAttrData.count do 
							(
								if storedAttrData[sa][5] != undefined then 
								(
									if storedAttrData[sa][5][1] == attrDef[ad] then
									(
										attrAlreadyExists = true
									)
									else
									(
									)
								)
								else
								(
								)
							)
							
							for pbData in storedAttrData[1] do 
							(
								if pbData.attrDef == attrDef[ad] do 
								(
									attrAlreadyExists = true
								)
								
								if pbData.name == attrToCreate do 
								(
									attrAlreadyExists = true
								)
							)
						)
						
						if attrAlreadyExists == false then
						(
							format("creating new attribute within existing attribute holder on "+holderObj.name+"\n")
							--ok the attribute wasnt found so we can go ahead and create it
							
							modif = holderObj.modifiers[#Attribute_Holder] 
							
							RSTA_createCustomAttribute holderObj modif caData
							format("Attribute within existing attribute holder on "+holderObj.name+" generated."+"\n")
						)						
					)
				)
				else
				(
					messagebox ("Could not find "+(caData.holderObj as string)+" which needs a custom attribute adding. QUITING OUT.")
					format ("Could not find "+(caData.holderObj as string)+" which needs a custom attribute adding"+"\n")
					break()
				)
			)
		)
		
		--now we need to build any expression controllers
		if exprDrivenObjectDataArray.count != 0 do 
		(
			rollout mrExpProgBar "Expressions..."
			(
				progressbar prog pos:[10,10] color:green
			)
			
			createDialog mrExpProgBar width:300 Height:30
			
			local exprStrt = timestamp()
			format ("Generating "+(exprDrivenObjectDataArray.count as string)+ " expressions...\n")
			format ("This will likely take "+((0.8 * exprDrivenObjectDataArray.count ) as string)+" seconds...\n")
			
			totalExprTime = 0.0
			
			--ok we will try and do a prerot here
			if loadAsThreeLateral == true then
			(
-- 				messagebox("loadAsThreeLateral: "+(loadAsThreeLateral as string)+"\n")
				filein (theWildWest + "script/3dsMax/Characters/Rigging/3Lateral_Gen2_Rigs/applyPreRotation.ms")
			)
			
			
			for ed = 1 to exprDrivenObjectDataArray.count do 
			(
				exprGenStart = timestamp()
				thisData = exprDrivenObjectDataArray[ed]
				
				obName = thisData.drivenObjectName
				
				
				if thisData.drivenObjectName[1] == "'" do 
				(
					nameCount = thisData.drivenObjectName.count
					
					obName = (substring thisData.drivenObjectName 2 (nameCount - 2))
				)
				
				obj = getNodeByName obName
				
				if obj != undefined then 
				(
					if (thisData.drivenAxis as string) != "LookAt" do 
					(
						if thisData.drivingObj != "SpringNode" do
						(	
							--format ("Passing "+obj.name+" to RSTA_buildExpression\n")
							--format ("Using expr data: "+(thisData as string)+"\n")
							RSTA_buildExpression obj thisData.drivenAxis thisData custAttrDataArray loadAsThreeLateral

							mrExpProgBar.prog.value = (100.*ed/exprDrivenObjectDataArray.count)							
						)
					)
				)
				else
				(
					format ("Couldn't find expression driven object "+obName+"\n")
				)
				
				exprGenStop = timeStamp()
				
				totalExprTime = totalExprTime + (exprGenStop - exprGenStart)
			)
			destroyDialog mrExpProgBar
			
			totalExprTime = ((totalExprTime / exprDrivenObjectDataArray.count) / 1000)
			
			format ("Average expression generation took "+(totalExprTime as string)+" seconds\n" )
			exprEnd = timestamp()
			format "Processing expression generation took % minutes\n" (((exprEnd - exprStrt) / 1000.0)	/ 60)
			
-- 			if loadAsThreeLateral == True do 
-- 			(
-- 				format "Averaging Scales....\n"
-- 				filein (theWildWest + "script/3dsMax/Characters/Rigging/3Lateral_Gen2_Rigs/scaleAveraging.ms")
-- 			)
		)
		
		
		format ("lookAtDataArray.count: "+(lookAtDataArray.count as string)+"\n")
		--now we need to build any LookAt controllers
		if lookAtDataArray.count != 0 do 
		(
			--first we will get the lookAtKey from the lookat Data then find the matching key
			-- in the exprDrivenObjectDataArray to find the node this needs to be added to
			
			for ld = 1 to lookAtDataArray.count do
			(
				thisData = lookAtDataArray[ld]
				
				laDataKey = thisData.lookAtKey

--** THE LOOKATKEY IN THIS exprDrivenObjectDataArray IS UNDEFINED. WE MUST NOT BE READING IT RIGHT FROM THE XML				
				for ed = 1 to exprDrivenObjectDataArray.count do 
				(
					if exprDrivenObjectDataArray[ed].lookAtKey == laDataKey then 
					(
-- 						format ("found matching key for "+(laDataKey)+"\n")
						thisEdData = exprDrivenObjectDataArray[ed]
						
						lookAtObject = getNodeByName thisEdData.drivenObjectName
						
						if lookAtObject != undefined do 
						(
							format ("Building lookat controller for "+lookAtObject.name+"\n")
							RSTA_buildLookAt lookAtObject thisData
						)
					)
					else
					(
						--format ((exprDrivenObjectDataArray[ed].lookAtKey as string)+" != "+(laDataKey as string)+"\n")
					)
				)
				
			)
			
		)
		
		--now we need to build any Spring controllers

		-- (holderObj, 
		-- transType, 
		-- strengthX, 
		-- strengthY, 
		-- strengthZ, 
		-- dampenX, 
		-- dampenY, 
		-- dampenZ, 
		-- linkParams, 
		-- xLimitMin, 
		-- yLimitMin, 
		-- zLimitMin, 
		-- xLimitMax, 
		-- yLimitMax, 
		-- zLimitMax, 
		-- preserveXFormsOnFreeze, 
		-- gravityX, 
		-- gravityY, 
		-- gravityZ, 
		-- gravity_axisX, 
		-- gravity_axisY, 
		-- gravity_axisZ)	

		if springDataArray.count != 0 do 
		(
			--first we need to find the object named via the holderObj
			for spr = 1 to springDataArray.count do 
			(
				springData = springDataArray[spr]
				sprungObject = getNodeByName springData.holderObj
				
				if sprungObject != undefined do 
				(
					RSTA_buildSpring sprungObject springData.transType springData
				)
			)
		)

		
		if loadAsThreeLateral == true do 
		(
			format "Averaging Scales....\n"
			filein (theWildWest + "script/3dsMax/Characters/Rigging/3Lateral_Gen2_Rigs/scaleAveraging.ms")
		)		
		
	)
	
)

fn RSTA_buildPartialSkeleton skelDataArray expressionXmlFile preserveExistingBonesVal mergeMissingFiles missingObjectPath = 
(
	--first we need to build all the nodes.
	--once they are all built then we can loop through again adn parent etc
	
	local createdNodeArray = #() --used to store nodes we build
	local allNodeArray = #()
	
	unableToCreateNodes = #()
	
	local mergedNodes = #(#(),#())

	rollout mrExpProgBar "Node Generation..."
	(
		progressbar prog pos:[10,10] color:yellow
	)
	
	jsSurroundArray = #( --used so we can set joystick surrounds to correct sizes once generated
		#(), --jsSurround obj
		#() --jsSurround scale
	)	
	
	
	if mergeMissingFiles == true do 
	(
		--first of we'll merge in the missingObjects
		files = getFiles (missingObjectPath+"*.max")
						
		for f in files do 
		(
			format ("Merging "+f+"\n")
			--loadMAXFile f; print objects
			mergeMAXFile f #noRedraw #skipDups #useSceneMtlDups #alwaysReparent quiet:true 
			--deleteFile f
		)	
	)
	
	createDialog mrExpProgBar width:300 Height:30
		
	for fd = 1 to skelDataArray.count do 
	(
		local currsel = selection as array
		
		thisItem = skelDataArray[fd]
		
		append nodeParentArray[1] thisItem.bnName
		append nodeParentArray[2] thisItem.bnParent
		local bScaleX = ((formattedPrint (thisItem.bnScaleX ) format:".6f") as float)
		local bScaleY = ((formattedPrint (thisItem.bnScaleY ) format:".6f") as float)
		local bScaleZ = ((formattedPrint (thisItem.bnScaleZ ) format:".6f") as float)		
		append nodeParentArray[3] [bScaleX,bScaleY,bScaleZ]
		
		local tmpScale = [bScaleX,bScaleY,bScaleZ]
		
		--format ("thisItem: "+(thisItem as string)+"\n")
		
		local createdNode = undefined
		
		alreadyFoundNode = false

-- 		createdNode = undefined		
		
		if thisItem.bnObType == "Point" then
		(			
			bName = thisItem.bnName

			if preserveExistingBonesVal == false then
			(
				createdNode = getNodeByName bName
				
				if createdNode != undefined do 
				(
					gInd = findItem currSel createdNode
					if gInd != 0 do 
					(
						deleteItem currsel gInd
					)
					delete createdNode
					createdNode = undefined
				)
			)
			else
			(
				createdNode = getNodeByName bName
			)
			
			if createdNode == undefined then
			(
				format ("Creating: "+bName+" as Point"+"\n")
				
				createdNode = RSTA_buildPointObject bName
				appendIfUnique createdNodeArray createdNode
				appendIfUnique allNodeArray createdNode
			)
			else
			(
-- 				format ("Skipping creation of Point "+bName+" as it already exists."+"\n")
				appendIfUnique allNodeArray createdNode
				alreadyFoundNode = true
			)			
		)
		else --ok not a point
		(		
			if (thisItem.bnClass == "BoneGeometry") or (thisItem.bnObType == "BoneGeometry") or (thisItem.bnObType == "Bone") then
			(
				--ok build a bone
				
				bName = thisItem.bnName
				
				createdNode = getNodeByName bName
				if preserveExistingBonesVal == false then
				(
					createdNode = getNodeByName bName
					
					if createdNode != undefined do 
					(
						gInd = findItem currSel createdNode
						if gInd != 0 do 
						(
							deleteItem currsel gInd
						)
						delete createdNode
						createdNode = undefined
					)
				)
				else
				(
					createdNode = getNodeByName bName
				)				
				
				if createdNode == undefined then
				(
					format ("Creating "+bName+" as Bone"+"\n")						
					posX = (thisItem.bnPosX as float)
					posY = (thisItem.bnPosY as float)
					posZ = (thisItem.bnPosZ as float)
					
					startPos = [posX,posY,posZ]
					endPos = [(posX +0.1),(posY+0.1),(posZ+0.1)] --hack as this will get set by bone length property later
					
					createdNode = buildBoneObject bName startPos endPos
					appendIfUnique createdNodeArray createdNode
					appendIfUnique allNodeArray createdNode
				)
				else
				(
-- 					format ("Skipping creation of Bone "+bName+" as it already exists."+"\n")
					appendIfUnique allNodeArray createdNode
					alreadyFoundNode = true					
				)
			)
			else --not point or bone
			(
				if thisItem.bnObType == "Dummy" then
				(
					bName = thisItem.bnName
			
-- 					createdNode = getNodeByName bName
					if preserveExistingBonesVal == false then
					(
						createdNode = getNodeByName bName
						
						if createdNode != undefined do 
						(
							gInd = findItem currSel createdNode
							if gInd != 0 do 
							(
								deleteItem currsel gInd
							)
							delete createdNode
							createdNode = undefined
						)
					)
					else
					(
						createdNode = getNodeByName bName
					)					
					
					if createdNode == undefined then
					(
						format ("Creating "+bName+" as Dummy"+"\n")
						createdNode = RSTA_buildDummyObject bName
						
						--now we need to set the bounding box shit cos dummy objects are fucking rubbish.
						dummySize = thisItem.bnboundingBox
						
						RSTA_scaleDummytoBoundingBox createdNode dummySize
						
						appendIfUnique createdNodeArray createdNode
						appendIfUnique allNodeArray createdNode
					)
					else
					(
-- 						format ("Skipping creation of Dummy "+bName+" as it already exists."+"\n")
						appendIfUnique allNodeArray createdNode
						alreadyFoundNode = true
					)								
				)
				else -- not point, bone or dummy
				(
					--now we need to see if there are nodes for this in the missing objects folder

					exprFileFilter = filterstring expressionXmlFile "."
					missingObjectsFolder = (exprFileFilter[1]+"_MissingObjects\\")
					bName = thisItem.bnName
					
					gotObject = getNodeByName bName
					
					if preserveExistingBonesVal == false then
					(
						gotObject = getNodeByName bName
						
						if gotObject != undefined do 
						(
							gInd = findItem currSel gotObject
							if gInd != 0 do 
							(
								deleteItem currsel gInd
							)							
							delete gotObject
							gotObject = undefined
						)
					)
					else
					(
						gotObject = getNodeByName bName
					)					

					if gotObject == undefined then
					(
						if thisItem.bnClass == "joystick" then
						(
-- 							jstyle = 2
							createdNode = getNodeByName thisItem.bnName
							if createdNode == undefined then 
							(
								jstyle = (thisItem.bnJsType as integer)
								jpos = [thisItem.bnPosX, thisItem.bnPosY, thisItem.bnPosZ]
								--scaleit = 1
								scaleit = [thisItem.bnScaleX,thisItem.bnScaleY,thisItem.bnScaleZ]
								createdNode = RSTA_createJoystick bName jstyle jpos scaleit
								
								format ("Created joystick: "+createdNode.name+"\n")
								
								appendIfUnique createdNodeArray createdNode
								appendIfUnique allNodeArray createdNode
							)
							else
							(
								appendIfUnique createdNodeArray createdNode
								appendIfUnique allNodeArray createdNode								
							)
						)
						else 
						(
							if thisItem.bnClass == "joystickSurround" then
							(
								append jsSurroundArray[1] thisItem.bnName 
								append jsSurroundArray[2] tmpScale
								
								surrObj = getNodeByName thisItem.bnName
								
								if surrObj == undefined then
								(
									--format ("WARNING joystick surround "+(thisItem.bnName as string)+" not found!\n"+"Attempting to force generation.\n")
									--we'll try to make via name logic
									local js_name = substring thisItem.bnName 6 -1
									jStyle = (thisItem.bnJsType as integer)
									jpos = [thisItem.bnPosX, thisItem.bnPosY, thisItem.bnPosZ]
									
									--do we need to position the surround at [0,0,0] maybe?
									scaleit = [thisItem.bnScaleX,thisItem.bnScaleY,thisItem.bnScaleZ]
									
									createdNode = RSTA_createJoystick js_Name jstyle jpos scaleit
									
									createdNode = getNodeByName thisItem.bnName
									
									jsObj = getNodeByName js_Name
									textObj = getNodeByName ("TEXT_"+js_Name)
									
									appendIfUnique createdNodeArray createdNode
									appendIfUnique allNodeArray createdNode
									
									appendIfUnique createdNodeArray jsObj
									appendIfUnique allNodeArray jsObj
									
									appendIfUnique createdNodeArray textObj
									appendIfUnique allNodeArray textObj
								)
								else
								(
									format ("Found & using existing "+thisItem.bnName+": "+(tmpScale as string)+"\n" )
								)
							)
							else
							(
								if thisItem.bnClass != "joystickText" then
								(
									if thisItem.bnClass == "BoneGeometry" then
									(
										format ("NEED TO BUILD BONE FOR "+BnAME+"\n")
									)
									else 
									(
										if thisItem.bnClass == "Editable_Poly" then
										(
											if toLower(thisItem.bnName) == "mover" then
											(
												createdNode = RSTA_buildPropMover()
												jpos = [thisItem.bnPosX, thisItem.bnPosY, thisItem.bnPosZ]
												createdNode.position = jPos
												createdNode.name = thisItem.bnName
												
												parObj = getNodeByName thisItem.bnParent
												
												if parObj != undefined do 
												(
													createdNode.parent = parObj
												)
												
												appendIfUnique createdNodeArray createdNode
												appendIfUnique allNodeArray createdNode												
											)
										)
										else
										(
											foundMissingObjectFile = doesFileExist (missingObjectsFolder+bName+".max")
											
											missObjFile = (missingObjectsFolder+bName+".max")
											
-- 											format ("thisItem: "+(thisItem as string)+"\n")
											
											if foundMissingObjectFile == true then
											(
												format ("Merging missing object "+bName+"\n")
												mergeMAXFile missObjFile #noRedraw #skipDups #useSceneMtlDups #alwaysReparent quiet:true 
											
												objName = getMAXFileObjectNames missObjFile quiet:true
												
												newObj = getNodeByName bName
												appendIfUnique allNodeArray newObj
												
												--FUCK IT. i'M GOING TO RESET XFORM SO IMPORTED NODES ARE SCALED AT 100%
												--THIS MAY HOPEFULLY RESOLVE JOYSTICK SCALING ISSUES WHICH ARE A TOTAL CUNT!
-- 												resetXform newObj
												
												local csel = selection as array
												select newObj
												RSTA_FreezeTransform()
												select cSel
												free csel
											)
											else
											(
												format ("Bollox: "+missObjFile+" not found for "+bName+"\n")
												break()
											)											
										)
									)

								)
							)
						)
					)
					else
					(
						if thisItem.bnClass == "joystickSurround" then
						(
							append jsSurroundArray[1] thisItem.bnName 
							append jsSurroundArray[2] tmpScale
							
							createdNode = getNodeByName thisItem.bnName 
							if createdNode != undefined then
							(
								appendIfUnique createdNodeArray createdNode
							)
							else
							(
								format ("**** MASSIVE BALLS UP CANNOT FIND: "+thisItem.bnName+"\n")
							)
							--format ("SURROUND "+thisItem.bnName+": "+(tmpScale as string)+"\n" )
						)						
					)
					append unableToCreateNodes bName
				)
			)
		)	

	
		if thisItem.bnUdp != undefined then
		(
			
			local bName = thisItem.bnName
			--format ("thisObject: "+bName+"\n")
			local createdNode = getNodeByName bName			
			--format ("createdNode: "+(createdNode as string)+"\n")
			local udpProp = execute thisItem.bnUdp[1][1]
			--format ("udpProp: "+(udpProp as string)+"\n")
				--format ("thisItem.bnUdp[2][1]: "+(thisItem.bnUdp[2][1] as string)+"\n")
			local udpVal = execute thisItem.bnUdp[2][1]
			--format ("udpVal: "+(udpVal as string)+"\n")
			for i = 1 to udpProp.count do 
			(
				--format (bName+" "+(udpProp[i] as string)+" = "+(udpVal[i] as string)+"\n")				
				setUserProp createdNode udpProp[i] udpVal[i]
			)
		)
		else
		(
			messagebox ("bnUdp undefined for "+thisItem.bnName+"\n")
		)
		

-- 		if jsSurrScale == undefined do
-- 		(
-- 			--this will set the scales of all joystickSurround object types.
-- 			--this needs to be done as a special pass otherwise it can fuck up 
-- 			--the relationship between the joystick setups
-- 			for jSind = 1 to jsSurroundArray[1].count do 
-- 			(
-- 				jsSurr = getNodeByName jsSurroundArray[1][jSind]
-- 				jsScale = jsSurroundArray[2][jSind]

-- 				in coordsys parent jsSurr.scale = jsScale
-- 				format ("Setting joystick surround scale to "+(jsScale as string)+" in space of "+(jsSurr.parent.name as string)+"\n")
-- 			)
-- 		)			
		
		if createdNode != undefined do 
		(
			--IF WE FREEZE TRANSFORMS ON JOYSTICKS THEN WE LOSE THEIR CLAMPS
			obUdp = getUserProp createdNode "knownObjectType"
			
			if obUdp != "joystick" then 
			(
				if obUdp != "joystickSurround" then
				(
					select createdNode
					RSTA_FreezeTransform()
					if createdNode.name == "RECT_WM_Upper_000" do
					(
						format "FUCKING HELL WE FROZE RECT_WM_Upper_000\n"
					)
				)
			)
			else
			(
-- 				format ("Skipping freeze on "+createdNode.name+"\n")
			)
		)
		
		select currSel
		mrExpProgBar.prog.value = (100.*fd/skelDataArray.count)
	)
		
	
-- break()	
	destroyDialog mrExpProgBar
	--not sure if i need to do this linking now. Think it gets respected from the source file

-- 	format ("createdNodeArray.count: "+(createdNodeArray.count as string)+"\n")
	
	--configure object properties 
	 
	rollout mrExpProgBar "Node Configuration..."
	(
		progressbar prog pos:[10,10] color:blue
	)
	createDialog mrExpProgBar width:300 Height:30
	
	for createdNode in createdNodeArray do 
	(
-- 		format ("createdNode: "+createdNode.name+"\n")
		if substring createdNode.name 1 8 == "FaceRoot" do 
		(
			format ("*** Testing "+createdNode.name+"\n")
		)
		
		skelDataArrayCount = skelDataArray.count

		for fd = 1 to skelDataArrayCount do 
		(
			local thisItem = skelDataArray[fd]
				
			local thisItemName = thisItem.bnName
			
-- 			format ("thisItemName: "+thisItemName+"\n")
			
			if thisItemName == createdNode.name do 
			(				
				local parentNode = getNodeByName (thisItem.bnParent)
				
				--*** we cannot parent here as the joints get built with inbuilt orientation so parenting fucks up the final orientations
-- 				createdNode.parent = parentNode
				
				local bRotX = radToDeg(thisItem.bnEulerX)
					
				local bRotY = radToDeg(thisItem.bnEulerY)
					
				local bRotZ = radToDeg(thisItem.bnEulerZ)

				if thisItemName == "FaceRoot_Head_000_R" do
				(
					format ("FaceRoot_Head_000_R file rot: "+(bRotX as string)+","+(bRotY as string)+","+(bRotZ as string)+"\n")
				)
				
				local eAng = eulerAngles bRotX bRotY bRotZ
				local quatRot = eAng as quat
				in coordsys world createdNode.rotation = quatRot					

				if parentNode != undefined do 
				(
					in coordsys parentNode createdNode.position = [thisItem.bnPosX, thisItem.bnPosY, thisItem.bnPosZ]				
				)
			
				
				--SCALING JOYSTICKS USUALLY FUCKS THEM UP TOTALLY SO WE WILL SKIP THIS FOR THEM.
				
				if thisItem.bnClass != "joystickText" then
				(
					if thisItem.bnClass != "joystick" then
					(
						
						local bScaleX = ((formattedPrint (thisItem.bnScaleX ) format:".6f") as float)
						local bScaleY = ((formattedPrint (thisItem.bnScaleY ) format:".6f") as float)
						local bScaleZ = ((formattedPrint (thisItem.bnScaleZ ) format:".6f") as float)
						
						in coordsys world createdNode.scale = [bScaleX, bScaleY, bScaleZ]
					)
					else
					(
						if thisItem.bnClass == "joystickSurround" then
						(
							local bScaleX = ((formattedPrint (thisItem.bnScaleX ) format:".6f") as float)
							local bScaleY = ((formattedPrint (thisItem.bnScaleY ) format:".6f") as float)
							local bScaleZ = ((formattedPrint (thisItem.bnScaleZ ) format:".6f") as float)		
							
							in coordsys parentNode createdNode.scale = [bScaleX,bScaleY,bScaleZ]
						)
					)
				)

				--now set the dofs
						local tfFlagsArray = #(
							thisItem.bnDoftX, --tx
							thisItem.bnDoftY, --ty
							thisItem.bnDoftZ, --tz
							thisItem.bnDofrX, --rx
							thisItem.bnDofrY, --ry
							thisItem.bnDofrZ, --rz
							thisItem.bnDofsX, --sx
							thisItem.bnDofsY, --sy
							thisItem.bnDofsZ--sz
						)	
						local flagBitArray = #{}
						
						for i = 1 to tfFlagsArray.count do 
						(
							if tfFlagsArray[i] == true do 
							(
								flagBitArray[i] = true
							)
						)
						
						setTransformLockFlags createdNode flagBitArray

						createdNode.wirecolor = thisItem.bnColor
						createdNode.showlinks = (thisItem.bnShowLinks as booleanclass)
						createdNode.showLinksOnly = (thisItem.bnShowLinksOnly as booleanClass)
						
						--now we can do all the object properties (this will set helper specific / bone specific properties			
						
						local propNames = getPropNames thisItem

						for prop in propNames do 
						(
							actualProp = getProperty thisItem prop
							
							if actualProp != undefined then
							(
								realPropName = (substring (prop as string) 3 -1)
								
								hasThis = hasProperty createdNode realPropName
								
								if hasThis == true then
								(
									--now i need to find what data type the actual object property is
									--then i need to convert the actualProp value to that type
									
									dataType = (classof (getProperty createdNode realPropName))
									
									setProperty createdNode realPropName (actualProp as dataType)
								)
								else
								(
									--debugFormat ("** realPropertyName "+realPropName+" derived from "+propNames[prop]+" NOT found."+"\n")
								)
							)
							else
							(
								--format ((prop as string)+" not found on "+createdNode.name+"\n")
							)
						)
			)
		)
		fd = findItem createdNodeArray createdNode
		mrExpProgBar.prog.value = (100.*fd/createdNodeArray.count)
	)
	destroyDialog mrExpProgBar
-- break()	
	return allNodeArray
)

fn RSTA_generateEmptyDataFile dataFileName = 
(
	--MAKE AN EMPTY HIERARCHY XML FILE 
	--FOR USE WHEN BUILDING ASSETS FROM 3LATERAL
	--WHO ONLY SUPPLY US WITH THE EXPRESSION XML
	
	local xmlFormatter = dotnetobject "System.Xml.XmlWriterSettings"
	xmlFormatter.IndentChars = "\t"
	xmlFormatter.Indent = true
 
	/*Instantiate our xml writer class */
	local XMLWriter = dotnetclass "System.Xml.XmlWriter"
	
	XMLWriter = XMLWriter.Create dataFileName xmlFormatter
 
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
		)
		XmlWriter.WriteEndElement() --end scene objects		
		
		XmlWriter.WriteStartElement("skeletonHierarchy") --start skelton objects
		(		

		)	
		XmlWriter.WriteEndElement() --end object		
	)
	XmlWriter.WriteEndElement() --end scene
	XmlWriter.WriteEndDocument()

	/* close the file. finalizes the write and puts the data to the target */
	XmlWriter.Close()
	format ("Saved fake "+dataFileName+"\n")			
)

fn RSTA_LoadExpressions usePresetPath forceDeleteSprings preserveExistingExpressionsVal preserveExistingBonesVal loadAsThreeLateral = 
(
	startTime = timestamp()
	
	expressionXmlFile = undefined 
	jsSurrScale = undefined
-- 	if usePreset != undefined then
-- 	(
-- 		expressionXmlFile = getOpenFileName filename:usePresetPath caption:"ExpressionXML File" types:"XML Data (*.xml)|*.xml|All Files (*.*)|*.*|"
-- 	)
-- 	else
-- 	(
-- 		expressionXmlFile = getOpenFileName caption:"ExpressionXML File" types:"XML Data (*.xml)|*.xml|All Files (*.*)|*.*|"
-- 	)
	
	if usePresetPath == true then
	(
		expressionXmlFile = getOpenFileName filename:usePresetPath caption:"ExpressionXML File" types:"XML Data (*.xml)|*.xml|All Files (*.*)|*.*|"
	)
	else
	(
		if usePresetPath == undefined then
		(
			expressionXmlFile = getOpenFileName caption:"ExpressionXML File" types:"XML Data (*.xml)|*.xml|All Files (*.*)|*.*|"
		)
		else
		(
			if forcePresetPath != undefined then
			(
				expressionXmlFile = getOpenFileName filename:usePresetPath caption:"ExpressionXML File" types:"XML Data (*.xml)|*.xml|All Files (*.*)|*.*|"
			)
			else
			(
				expressionXmlFile = usePresetPath
			)
		)
	)
	
	if expressionXmlFile != undefined then
	(
		local inititalObjects = objects as array
		
		setCommandPanelTaskMode #create
		--now we can get the name of the skel file which is used to build the none SKEL_ hierarchy data
		exprFileFilter = filterstring expressionXmlFile "."
			format ("exprFile: "+(expressionXmlFile as string)+"\n")
		
		--and we can also get the _noneHierarchy data ie the driving objects which arent off the dummy object
		
		--we have to do some special handling on the path here as if the user saves on desktop the . symbols can fuck this up
		pathStr = exprFileFilter[1] 
		
		if exprFileFilter.count > 2 then
		(
			noneHierarchyDriverFile = ""
			
			for i = 1 to (exprFileFilter.count - 1) do
			(
				endStr = "."
				if i == (exprFileFilter.count - 1) do
				(
					endStr = ""
				)
				pathStr = (noneHierarchyDriverFile+exprFileFilter[i]+endStr)
			)
		)	

		if loadAsThreeLateral == true do  --this will force generation of a noneSkelXmlFile & noneHierarchyDriverFile
		(
			--WE JUST MAKE FAKE _Skel and _NoneHierarchyDriver XML FILES
			--THE LOAD EXPRESSIONS WILL THEN JUST SKIP PAST REGENERATING NODES
			--AS THESE GET SUPPLIED BY THE VENDOR
			
			local exprFilePath = getFilenamePath expressionXmlFile
				format ("Path: "+exprFilePath+"\n")
			local exprFileName = getFilenameFile expressionXmlFile
			format ("FileName: "+exprFileName+"\n")
			local missingObjFileSkel = RSMakeSafeSlashes(exprFilePath+"\\"+exprFileName+"_Skel.rsxml")
			format ("missingObjFile: "+missingObjFileSkel+"\n")	
			local missingObjFileNHD = RSMakeSafeSlashes(exprFilePath+"\\"+exprFileName+"_NoneHierarchyDrivers.rsxml")
			format ("missingObjFile: "+missingObjFileNHD+"\n")		
				
			RSTA_generateEmptyDataFile missingObjFileSkel
			RSTA_generateEmptyDataFile missingObjFileNHD
		)
		
		noneSkelXmlFile = (pathStr+"_Skel"+".rsxml")
			format ("noneSkelXmlFile:"+noneSkelXmlFile+"\n")
		
		noneHierarchyDriverFile = (pathStr+"_NoneHierarchyDrivers.rsxml")
			format ("noneHierarchyDriverFile:"+noneHierarchyDriverFile+"\n")	
		
		if (doesFileExist noneSkelXmlFile) == true then
		(
			if (doesFileExist noneHierarchyDriverFile) == true then
			(
				--first off we need to know if we need to remove existing spring controllers
				if forceDeleteSprings == true do 
				(
					format ("Deactivating springs...\n")
					for obj in objects do 
					(
-- 						RSTA_queryControllerTypeForSprings obj
					)
					format ("Springs deactivated.\n")
				)	

				nodeParentArray = #(#(),#(),#()) --ensure its empty
				
				--ok what we need to do first is build all the nodes from the noneSkelXmlFile
				format (noneSkelXmlFile +"\n")
				format ("\n\n"+"Beginning hierachy node generation"+"\n")
-- 				local fatSkelData = RSTA_parseFatSkeletonXML noneSkelXmlFile 
			
-- 				exprXmlFile = (exprFilePath + (mfName))
				
				local strToSearch = toLower(noneSkelXmlFile)

				local strToMatch = toLower("Skel.rsxml")

				local fP = findString  strToSearch strToMatch

				local pathStart = substring noneSkelXmlFile 1 (fp - 2)

				local missingObjectPath = (pathStart+"_MissingObjects\\")
				format ("missingObjectPath: "+(missingObjectPath as string)+"\n")
				

-- 				local test1 = RSTA_parseFatExpressionSkeletonXML noneSkelXmlFile 
-- 				for fd = 1 to test1.count do 
-- 				(
-- 					thisItem = test1[fd]
-- 					
-- 					format ("TEST1: "+(preserveExistingBonesVal as string)+"\n")
-- 					if substring thisItem.bnName 1 4 == "RECT" do
-- 					(
-- 						format (thisItem.bnName+" pos:["+(thisItem.bnPosX as string)+","+(thisItem.bnPosY as string)+","+(thisItem.bnPosZ as string)+"]\n" )
-- 					)
-- 					
-- 				)

-- 				testCheckSwapper = true
-- 				if preserveExistingBonesVal == true then
-- 				(
-- 					testCheckSwapper = true
-- 					preserveExistingBonesVal = false
-- 				)
-- 				else
-- 				(
-- 					testCheckSwapper = false
-- 					preserveExistingBonesVal = true
-- 				)
-- 				local test2 = RSTA_parseFatExpressionSkeletonXML noneSkelXmlFile 
-- 				
-- 				preserveExistingBonesVal = testCheckSwapper 

-- 				for fd = 1 to test2.count do 
-- 				(
-- 					thisItem = test2[fd]
-- 					
-- 					format ("TEST1: "+(preserveExistingBonesVal as string)+"\n")
-- 					if substring thisItem.bnName 1 4 == "RECT" do
-- 					(
-- 						format (thisItem.bnName+" pos:["+(thisItem.bnPosX as string)+","+(thisItem.bnPosY as string)+","+(thisItem.bnPosZ as string)+"]\n" )
-- 					)
-- 					
-- 				)
-- 				
-- 				format "-------------------------------------------------------------------------------------------\n"
		
				
-- fn isEqualArrays ar1 ar2 = (  
--     with printAllElements on (ar1 as string == ar2 as string)  
-- )  

-- 				arraysMatch = isEqualArrays test1 test2
-- 				
-- 				if arraysMatch != true do
-- 				(
-- 					format "Arrays different!"
-- 					break()
-- 				)

				
				local fatSkelData = RSTA_parseFatExpressionSkeletonXML noneSkelXmlFile 
				


				--now we have this data we can now construct the bones and parent them
				local createdArray = RSTA_buildPartialSkeleton fatSkelData expressionXmlFile preserveExistingBonesVal false missingObjectPath
			
				jsSurrScale = 1		--set to one so we dont rescale the joystick surround boxes
-- break()
				--now we need to build all of the none hierarchy nodes
				format ("\n\n"+"Beginning noneHierarchy node generation"+"\n")				
-- 				local noneHierarchyData = RSTA_parseFatSkeletonXML noneHierarchyDriverFile 
				local noneHierarchyData = RSTA_parseFatExpressionSkeletonXML noneHierarchyDriverFile 
				
				format ("noneHierarchyData.count: "+(noneHierarchyData.count as string)+"\n")
				format ("Generating none hierarchy nodes"+"\n")

				local noneHierNodes = RSTA_buildPartialSkeleton noneHierarchyData expressionXmlFile true true missingObjectPath --we set the preserveExistingBonesVal to true here as we only want to use that option on the noneSkelXMLFile
				
				--now all nodes have been generated we can do the transformations and parenting

				fatSkelDataArrayCount = fatSkelData.count				
				
				for i = 1 to nodeParentArray[1].count do 
				(
					obj = getNodeByName nodeParentArray[1][i]
					parNode = getNodeByName nodeParentArray[2][i]

					if parNode != undefined then
					(
						if obj.parent == undefined do 
						(
-- 							obj.parent = parNode
-- 							format ("Parented "+obj.name+" to "+parNode.name+"\n")
							
							isCreated = finditem createdArray obj
							
							if isCreated != 0 then --see if this is one of the items in the createdArray (sometimes if we preserve existing objects these have to be put in this aray so test against initialObjects
							(
								isInitial = finditem inititalObjects obj
								
								if isInitial == 0 then --ok we're definitely new as we weent in initialObjects
								(
									--this next fd if is only for if we are setting position in parent space
									for fd = 1 to fatSkelDataArrayCount do 
									(
										local thisItem = fatSkelData[fd]
											
										local thisItemName = thisItem.bnName
											
										if thisItemName == obj.name do 
										(
											--cant just set in parent space as we sometimes get weird transforms - have to parent after we do this instead.
											in coordsys parNode obj.position = [thisItem.bnPosX, thisItem.bnPosY, thisItem.bnPosZ]					
										)
									)	
									
									obUdp = getUserProp obj "knownObjectType"
									
									if obUdp != "joystickSurround" do
									(
										select obj
										RSTA_FreezeTransform()
										--format ("Freezing newly generated obj: "+obj.name+"\n")
									)
								)
							)
							
							obj.parent = parNode
						)
					)
					else
					(
-- 						format ("Couldnt find parent for "+obj.name+"\n")
					)
				)

				free inititalObjects
				format ("Finished generating none hierarchy nodes"+"\n")	

				--once we've created everything we get the current selection as an array
				local previousSelection = selection as array
				
				--then we select the createdNode and noneHierNodes arrays freeze transforms
				clearSelection()

				select createdArray
				selectMore noneHierNodes
				
				local tmpArr = #()
				for obj in selection do 
				(
					obUdp = getUserProp obj "knownObjectType"
									
					if obUdp != "joystick" then
					(
						append tmpArr obj
					)
				)
				
				select tmpArr
				
				if preserveExistingExpressionsVal != true do
				(
					for obj in tmpArr do 
					(
						obUdp = getUserProp obj "knownObjectType"
						if obUdp != "joystickSurround" do 
						(
							RSTA_FreezeTransform()
						)
					)
				)
				
				free tmpArr
				--then reselect the previousSelection
				select previousSelection
								
				--ok now we can actually do the expression generation.
				
				RSTA_parseExprXML expressionXmlFile loadAsThreeLateral
				
				format ("We have "+(expLength[1].count as string)+" expressions over 4k\n")
				local biggest = 0
				for texp = 1 to expLength[1].count do 
				(
					tExprNode= exprForMaxObject expLength[1][texp]
					tExprCount = expLength[2][texp]
					
					format ((tExprNode as string)+": "+(tExprCount as string)+"\n")
					if tExprCount > biggest do
					(
						biggest = texp
					)
				)
				
				if biggest > 0 do
				(
					tExprNode = exprForMaxObject expLength[1][biggest]
					tExprCount = expLength[2][biggest]
					format ((tExprNode as string)+" has longest expression: "+(tExprCount as string)+"\n")
				)
			)
			else
			(
-- 				format (("Cannot continue. We could not find "+(exprFileFilter[1]+"_NoneHierarchyDrivers.xml")+"_Skel"+".xml")+"\n")
				format (("Cannot continue. We could not find "+(pathStr+"_NoneHierarchyDrivers.xml")+"_Skel"+".xml")+"\n")
				messagebox "Aborting." beep:true
			)
		)
		else
		(
-- 			format ("Cannot continue. We could not find "+(exprFileFilter[1]+"_Skel"+".rsxml")+"\n")
			format ("Cannot continue. We could not find "+(pathStr+"_Skel"+".rsxml")+"\n")
			messagebox "Aborting." beep:true
		)
		
		endTime = timestamp()
		format "Processing expression input took % minutes\n" (((endTime - startTime) / 1000.0)	/ 60)
	)
)

