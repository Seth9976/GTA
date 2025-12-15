-- filein "X:/wildwest/script/3dsMax/_common_functions/FN_RSTA_Rigging.ms"

---------------
toolsRoot = RsConfigGetToolsRootDir()
-- filein (RsConfigGetWildWestDir() + "script/3dsMax/_common_functions/FN_RSTA_string.ms")
filein (RsConfigGetWildWestDir() + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_2_functions.ms") --used for prop root building - included by than

if theProject == "gta5" then
(
	filein (toolsRoot + "/dcc/current/max2012/scripts/pipeline/export/peds/pedExport.ms")
)
else
(
	filein (toolsroot + "/dcc/current/max2015/scripts/pipeline/export/peds/pedExport.ms")
)

gRsPedExport = RsPedExport()

global trackTypeDataFile = (toolsroot + "/etc/config/anim/expressions/TrackOverrides.xml")

global trackOverrideArray = undefined
filein (toolsroot + "/etc/config/anim/expressions/TrackOverridesPredefArray.ms")

fn rsta_removeUnusedBonesFromSkin obj doNotDeleteBones: =
(
	local bonesToKeep = #()
	if obj.modifiers[#Skin] != undefined do 
	(
-- 		try (
			skinMod = obj.modifiers[#Skin]
			select obj
			max modify mode
			setCommandPanelTaskMode #modify
			modPanel.setCurrentObject skinMod ui:true			
			totalBones = skinOps.getNumberBones skinMod
			totalVerts = skinOps.getNumberVertices skinMod
			
			skinModBones = #()
			
			for i = 1 to totalBones do 
			(
				thisBone = skinOps.GetBoneName skinMod i 1
				append skinModBones thisBone
			)
			
			for b = skinModBones.count to 1 by -1 do 
			(
				thisBoneName = skinModBones[b]
				thisBoneNode = GetNodeByName thisBoneName
				keepThisBone = false
				
				if( IsValidNode thisBoneNode ) then
				(
					for child in thisBoneNode.children do
					(
						if( GetAttrClass child == "Gta Collision" ) then
						(
							if( GetAttr child idxIsClothCollision ) then
							(	
								keepThisBone = false
							)
						)
					)
				)

				foundVert = undefined 
				for v = 1 to totalVerts do --now we test each vert and see if this bones is weighted to it
				(
					if( keepThisBone == true ) then exit
					
					weightCount = skinOps.GetVertexWeightCount skinMod v --first get the no of influences on this vert
					
					for vB = 1 to weightCount do 
					(
						tB = skinOps.getVertexWeightBoneID skinMod v vB
						
						if tB == b do --this means we have found the match to the skinModBones bones we are on
						(
							vtWeight = skinOps.getVertexWeight skinMod v vB
							
							if vtWeight != undefined do 
							(
								if vtWeight >= 0.0 do 
								(
									appendIfUnique bonesToKeep thisBoneName
									keepThisBone = true
									continue
								)
							)
						)
					)
				)
				
				if doNotDeleteBones != true do 
				(
					if keepThisBone == false then 
					(
	-- 					print ("Removing "+thisBoneName+" from "+obj.name)
						skinOps.SelectBone skinMod b
						skinOps.removebone skinMod			
					)
					else
					(
	-- 					print ("Keeping "+thisBoneName+" from "+obj.name)
					)
				)					
			)

			try(
				skinOps.addBone skinMod $SKEL_ROOT 1
			)catch("Failed to add SKEL_Root into Skin.\n")
-- 		) catch (Print (obj.name+" has a prob!"))
	)
	return bonesToKeep
)

fn rsta_unHideUnFreezeLayers = 
(
	--FOR USE GLOBALLY WHEN HIDING AND UNHIDING - THIS WILL STOP THE POPUP FROM APPEARING ASKING ABOUT LAYERS
	for i = 0 to layerManager.count-1 do
	(
		ilayer = layerManager.getLayer i
		
		ilayer.isHidden = false
		iLayer.isfrozen = false
	)
)

fn RSTA_correctDecimalNumericInString str = 
(
	--will pasre str and find any values such as .9 that arent preceded by a number and turn them into 0.9
	--format ("initial Str:\n"+str+"\n")
	strLength = str.count
	
	numericChars = #(
		"0",
		"1",
		"2",
		"3",
		"4",
		"5",
		"6",
		"7",
		"8",
		"9"
		)
	
	--loop through and insert a 0 before any . character if the preceding character is not a number
		
	for sInd = strLength to 2 by -1 do 
	(
		if str[sInd] == "." do
		(
			isValidNumber = false
			
			for nInd = 1 to numericChars.count do
			(
				if str[sInd - 1] == numericChars[nInd] do 
				(
					isValidNumber = true
				)
			)
			
			if isValidNumber == false do 
			(
				preStr = substring str 1 (sInd - 1)
				postStr = substring str sInd -1
				
				str = (preStr+"0"+postStr)
			)
		)
		
		if str[1] == "." do 
		(
			str = ("0"+str)
		)
	)
	
	--format ("final str:\n"+str+"\n")
	
	return str
)


fn setTransformLocksFromExpressionEnabledDofs obj =
(
	--this will parse all controllers on obj that fall under the category of expressions
	--it will then lock the transforms on the axis which dont have one of these controller types

	fn RSTA_PosQuery obj expressionDataArray = 
	(
		if classof obj.position.controller == position_list then
		(
			for i = 1 to obj.position.controller.count do 
			(
				cont = obj.position.controller[i].controller 
				if classof obj.position.controller[i].controller == RsSpring do
				(
					expressionDataArray[1] = false
				)
				
				if classof obj.position.controller[i].controller == Position_Constraint do
				(			
					expressionDataArray[1] = false
				)
					
				
				if classof obj.position.controller[i].controller == Position_XYZ do
				(
					if classof obj.position.controller[i].X_Position.controller == Float_Expression do
					(
						expressionDataArray[1] = false
					)
					if classof obj.position.controller[i].Y_Position.controller == Float_Expression do
					(
						expressionDataArray[1] = false
					)
					if classof obj.position.controller[i].Z_Position.controller == Float_Expression do
					(
						expressionDataArray[1] = false
					)		
				)
			)	
		)
		else
		(
			if classof obj.position.controller == Position_XYZ then
			(
-- 				expressionDataArray = RSTA_posXYZ obj expressionDataArray
				
				if classof obj.position.controller as string == RsSpring do
				(
					expressionDataArray[1] = false
				)
				
				if classof obj.position.controller as string == Position_Constraint do
				(
					expressionDataArray[1] = false
				)	
				if classof obj.position.controller as string == Position_XYZ do
				(	
					if classof obj.position.controller.X_Position.controller == Float_Expression do
					(
						expressionDataArray[1] = false
					)
					if classof obj.position.controller.Y_Position.controller == Float_Expression do
					(
						expressionDataArray[1] = false
					)	
					if classof obj.position.controller.Z_Position.controller == Float_Expression do
					(
						expressionDataArray[1] = false
					)
				)				
			)
		)
		return expressionDataArray
	)


	fn RSTA_RotQuery obj expressionDataArray = 
	(
		/**
		FUNCTION TO TEST IF obj HAS A ROTATION LIST
		ROTATION CONTROLLER AND THEN SEND THAT TO BE PARSED
		**/	
		
		expressionDataArray = expressionDataArray
		
		if classof obj.rotation.controller == rotation_list then
		(
			for i = 1 to obj.rotation.controller.count do --skip 1st controller as thats the frozen one
			(
				if classof obj.rotation.controller[i].controller == RsSpringRotationController do
				(
					expressionDataArray[2] = false
				)

				if classof obj.rotation.controller[i].controller == LookAt_Constraint do
				(
					expressionDataArray[2] = false
				)		
				
				if classof obj.rotation.controller[i].controller == Euler_XYZ do
				(
					if classof obj.rotation.controller[i].X_rotation.controller == Float_Expression then
					(
						expressionDataArray[2] = false
					)
					else
					(
					)			
					
					if classof obj.rotation.controller[i].Y_rotation.controller == Float_Expression do
					(
						expressionDataArray[2] = false
					)
					if classof obj.rotation.controller[i].Z_rotation.controller == Float_Expression do
					(
						expressionDataArray[2] = false
					)		
				)
			)	
		)
		else
		(
			if classof obj.rotation.controller == Euler_XYZ then
			(
-- 				expressionDataArray = RSTA_rotEulerXYZ obj expressionDataArray
				if classof obj.rotation.controller == RsSpringRotationController do
				(
					expressionDataArray[2] = false
				)
				
				if classof obj.rotation.controller == LookAt_Constraint do
				(
					expressionDataArray[2] = false
				)	
				
				if classof obj.rotation.controller == Euler_XYZ do
				(
					if classof obj.Rotation.controller.X_Rotation.controller == Float_Expression do
					(
						expressionDataArray[2] = false
					)
					if classof obj.Rotation.controller.Y_Rotation.controller == Float_Expression do
					(
						expressionDataArray[2] = false
					)	
					if classof obj.Rotation.controller.Z_Rotation.controller == Float_Expression do
					(
						expressionDataArray[2] = false
					)	
				)				
			)
		)
		return expressionDataArray	
	)

	fn RSTA_ScaleQuery obj expressionDataArray = 
	(
		/**
		FUNCTION TO TEST IF obj HAS A SCALE LIST
		CONTROLLER AND THEN SEND THAT TO BE PARSED
		**/
		expressionDataArray = expressionDataArray
		if classof obj.scale.controller == scale_list then
		(
			for i = 1 to obj.scale.controller.count do --skip 1st controller as thats the frozen one
			(

				if classof obj.scale.controller[i].controller == RsSpring do
				(
					expressionDataArray[3] = false
					
				)
				if classof obj.scale.controller[i].controller == ScaleXYZ do
				(	

					if classof obj.scale.controller[i].X_scale.controller == Float_Expression do
					(			
						expressionDataArray[3] = false
					)
					if classof obj.scale.controller[i].Y_scale.controller == Float_Expression do
					(
						expressionDataArray[3] = false
					)
					if classof obj.scale.controller[i].Z_scale.controller == Float_Expression do
					(
						expressionDataArray[3] = false
					)		
				)
			)
		)
		else
		(
			if classof obj.scale.controller == scaleXYZ do
			(
-- 				expressionDataArray = RSTA_sclXYZ obj expressionDataArray 
				if classof obj.scale.controller == RsSpring do
				(
					expressionDataArray[3] = false
				)
				if classof obj.scale.controller == ScaleXYZ do
				(		
					if classof obj.Scale.controller.X_Scale.controller == Float_Expression do
					(
						expressionDataArray[3] = false
					)
					if classof obj.Scale.controller.Y_Scale.controller == Float_Expression do
					(
						expressionDataArray[3] = false
					)	
					if classof obj.Scale.controller.Z_Scale.controller == Float_Expression do
					(
						expressionDataArray[3] = false
					)		
				)				
			)
		)
		return expressionDataArray	
	)



	local expressionDataArray = #(true,true,true)
	
	expressionDataArray = RSTA_ScaleQuery obj expressionDataArray
	expressionDataArray = RSTA_RotQuery obj expressionDataArray
	expressionDataArray = RSTA_PosQuery obj expressionDataArray
	
	local tFlagArray = #(
		true,
		true,
		true,
		true,
		true,
		true,
		true,
		true,
		true		
		)
		
	if expressionDataArray[1] == true do
	(
		for i = 1 to 3 do 
		(
			tFlagArray[i] = true
		)
	)
	
	if expressionDataArray[2] == true do
	(
		for i = 4 to 6 do 
		(
			tFlagArray[i] = true
		)
	)

	if expressionDataArray[3] == true do
	(
		for i = 7 to 9 do 
		(
			tFlagArray[i] = true
		)
	)	
	
	local flagBitArray = tFlagArray as bitarray		
	setTransformLockFlags obj flagBitArray	
)

fn rsta_ParsePedsMetaForScale pedMetaFile pedName = 
(
	--look for <Scale value="1.000000" />
	
	local scaleValue = undefined		
	if pedMetaFile != undefined then
	(		
		local xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load pedMetaFile
		local xmlRoot = xmlDoc.document.DocumentElement	

		-- Parse the XML
		local rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
	
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			if scaleValue == undefined do 
			(
				local rootElement = rootNodeElement.itemof(i)
							
				if rootElement.name == "InitDatas" do
				(					
					local childNodeElement = rootElement.childNodes
									
					for obj = 0 to (childNodeElement.count - 1) do 
					(
						local childElement = childNodeElement.itemof(obj)
						
						if childElement.name == "Item" do 
						(
							local itemElem = childElement.childNodes						
							
							for nI = 0 to (itemElem.count - 1) do 
							(
								local nextElem = itemElem.itemOf(nI)
								
								if nextElem.name == "Name" do
								(
									local thisName = nextElem.innerText 								
									if (toLower(thisName as string)) == (toLower(pedName)) do
									(
										if scaleValue == undefined do 
										(
											for sI = 0 to (itemElem.count - 1) do 
											(
												local scaleElem = itemElem.itemOf(sI)
												
												--if scaleElem.name == "Scale" do
												if toLower(scaleElem.name) == "cutscenescale" do
-- 												if toLower(scaleElem.name) == "Scale" do
												(
													scaleValue = ((scaleElem.getAttribute "value") as float)
													
													format ("Scale value for "+pedName+" is "+(scaleValue as string)+"\n")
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
	)
	
	if scaleValue == undefined do 
	(
		format ("Unable to derive scale value for "+pedName+". Defaulting to 1.0. This may mean the ped has no CutsceneScale entry in the meta file."+"\n")
		scaleValue = 1.0
	)
	
	--format ("Returning "+(scaleValue as string)+"\n")
	return scaleValue
)

fn rsta_setTransfromOverrideTag obj type tag tagStruct physicallyLimitNode = --this should probs go in fn rigging
(
	--tagStruct is of the form:
	--trackTypeData TrackName:"TRACK_BONE_TRANSLATION" TrackID:"0" trackTransformType:1
	
	format ("type: "+(type as string)+"\n")
	format ("tag: "+(tag)+"\n")
	
	local overRideTagTitle = undefined
	local enableDof = undefined
	if type == "Translation" then
	(
		overRideTagTitle = "translateTrackType"
		enableDof = "exportTrans" --this gets used to ensure that if we set a traslate track that translation is enabled on the object.
	)
	else
	(
		if type == "Rotation" then
		(
			overRideTagTitle = "rotateTrackType"
			enableDof = "exportRot"
		)
		else
		(
			if type == "Scale" then
			(
				overRideTagTitle = "scaleTrackType"
				enableDof = "exportScale"
			)	
		)
	)
	
	--now we have to see if the tag was passed through as a number string. If so then we need to map that number back into a text track.
	local tagConversion = tag as integer
	
	local finalTag = undefined
	
	if tagConversion != undefined then
	(
		for i = 1 to tagStruct.count do 
		(
			--format ((tagStruct[i] as string)+"\n")
			
			if tagStruct[i].TrackId == tag do
			(
				finalTag = tagStruct[i].TrackName
			)
		)
	)
	else
	(
		finalTag = tag
	)
	
	setUserProp obj overRideTagTitle finalTag
	
	if enableDof != undefined do 
	(
		setUserProp obj enableDof "true"
	)
	
	if physicallyLimitNode == true do 
	(		
		local trVal = getUserProp obj "exportTrans"
		local rotVal = getUserProp obj "exportRot"
		local scaVal = getUserProp obj "exportScale"
		
		local lockFlags = #()
		if trVal == true then 
		(
			format ("translation is Enabled on "+obj.name+"\n")
-- 			lockTrans = true
			append lockFlags 1
			append lockflags 2
			append lockFlags 3
		)
		
		if rotVal == true then
		(
			format ("rotation is Enabled on "+obj.name+"\n")
-- 			lockRot = true
			append lockFlags 4
			append lockFlags 5
			append lockFlags 6
		)
		
		if scaVal == true then
		(
			format ("scale is Enabled on "+obj.name+"\n")
-- 			lockScale = true
			append lockFlags 7
			append lockFlags 8
			append lockFlags 9
		)
		
		lockFlags = lockFlags as bitarray
		
		setTransformLockFlags obj lockFlags
	)
)

fn RSTA_parseTrackXmlFile trackXmlFile = 
(
	--this will parse the track type xml file
	local parsedTrackData = #()
	struct trackTypeData (trackName, trackId, trackTransformType)
	
	if trackXmlFile != undefined then
	(
		
		local xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load trackXmlFile
		xmlRoot = xmlDoc.document.DocumentElement	

		-- Parse the XML
		local rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
	
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			local rootElement = rootNodeElement.itemof(i)
			
			--format ("rootElement.name: "+rootElement.name +"\n")
			--ok we now need to find a child called Object
			local childNodeElement = rootElement.childNodes
			
			--format ("Parsing "+(childNodeElement.count as string)+" Translation nodes..."+"\n")
			
			for obj = 0 to (childNodeElement.count - 1) do 
			(
				local thisTrackInfo = trackTypeData()
								
				if rootElement.name == "Translation" then
				(	
					thisTrackInfo.trackTransformType = 1
				)
				else
				(
					if rootElement.name == "Rotation" then
					(	
						thisTrackInfo.trackTransformType = 2
					)
					else
					(
						if rootElement.name == "Scale" then
						(	
							thisTrackInfo.trackTransformType = 3
						)
						else
						(
							if rootElement.name == "Other" then
							(	
								thisTrackInfo.trackTransformType = 4
							)
						)					
					)				
				)				
				
				local childElement = childNodeElement.itemof(obj)
				
				if childElement.name == "Track" do 
				(						
					--ok we found the object so from this we need to derive all the data
					local elementAttrs = childElement.attributes
					
					for eachAttr = 0 to (elementAttrs.count - 1 ) do
					(
						local currentElem = elementAttrs.itemOf(eachAttr)
						
						--now we can test for the values						
						if (currentElem.Name as string) == "name" do
						(
							thisTrackInfo.trackName = (currentElem.value as string)
						)
						if (currentElem.Name as string) == "enumid" do
						(
							thisTrackInfo.trackId = (currentElem.value as string)
						)							
					)

				)
				append parsedTrackData thisTrackInfo
			)
		)				
	)
	return parsedTrackData
)	

fn rsta_buildTrackTypeDataSet trackStruct type = 
(
	--this will build an array of data to be used in the menus
	--can probably also be used to set the properties.
	
	--if type is passed in as 1 then we store trackname
	--if type is passed in as 2 then we store id
	
	format ("type:"+(type as string)+"\n")
	
	local arrayToPopulate = #( 
	#(), --translation
	#(), --rotattion
	#(), --Scale
	#()
	)

	for i = 1 to trackStruct.count do 
	(
		local index = trackStruct[i].trackTransformType 

		if type == false then 
		(
			append arrayToPopulate[index] #(trackStruct[i].TrackName)
		)
		else
		(
			append arrayToPopulate[index] #(trackStruct[i].TrackId)
		)
	)			
	return arrayToPopulate
)		

fn rsta_buildTrackTypeListFrom dataSet otherList = 
(
	--this will take the parsed struct data and turn it into valid content for dropdown lists / general use.
	
	local thisList = #()
	
	for i = 1 to dataSet.count do 
	(
		format ((i as string)+" "+(dataSet[i] as string)+"\n")
		append thisList dataSet[i][1]
	)
				
	for i = 1 to otherList.count do 
	(
		format ((i as string)+" "+(otherList[i] as string)+"\n")
		append thisList otherList[i][1]
	)

	--format ("thisList:\n"+(thisList as string)+"\n")
	
	return thisList
)


fn RSTA_cleanuSceneBloat = 
(
	--clears erroneous max scene data which can massively bloat scene sizes.
	while AnimLayerManager.getLayerCount() > 1 do AnimLayerManager.deleteLayer 2
)

fn RSTA_addKnownObjectTagsToJoysticks objArray =
(
	knownObjectFlags = #(
		#("CTRL_", "joystick"),
		#("TEXT_", "joystickText"),
		#("RECT_", "joystickSurround")
		)

	knownObjectFlagsB = #(
		#("TEMPLATE_CTRL_", "joystick"),
		#("TEMPLATE_TEXT_", "joystickText"),
		#("TEMPLATE_RECT_", "joystickSurround")
		)
		
	joystickArray = #(
		#(), --ctrl objects
		#(), -- text objs
		#() --rect objects
		)
		
	for obj in objArray do 
	(
		for i = 1 to knownObjectFlags.count do 
		(
			type = knownObjectFlags[i][1]
			typeLength = type.count
			
			if toLower(substring obj.name 1 typeLength) == toLower(type) then 
			(
				exist = getUserProp obj "knownObjectType"
				
				if exist == undefined do 
				(
					udp = getUserPropBuffer obj
					udp = udp+"\r\n"
					setUserPropBuffer obj udp
					
					setUserProp obj "knownObjectType" knownObjectFlags[i][2]
					--format ("Set "+obj.name+" to "+knownObjectFlags[i][2]+"\n")
					
					append joystickArray[i] obj
				)
			)
		)
		
		for i = 1 to knownObjectFlagsB.count do 
		(
			type = knownObjectFlagsB[i][1]
			typeLength = type.count
			
			if toLower(substring obj.name 1 typeLength) == toLower(type) then 
			(
				exist = getUserProp obj "knownObjectType"
				
				if exist == undefined do 
				(
					udp = getUserPropBuffer obj
					udp = udp+"\r\n"
					setUserPropBuffer obj udp
					
					setUserProp obj "knownObjectType" knownObjectFlagsB[i][2]
					--format ("Set "+obj.name+" to "+knownObjectFlagsB[i][2]+"\n")
					
					append joystickArray[i] obj
				)
			)
		)		
	)
	return joystickArray
)

fn rsta_buildPropRoot_v2 obj = 
(
	--messagebox ("Firing v 2")
	--obj should be Marker_Dummy
	
	DummyMarker = obj
	MoverMarker = DummyMarker.Children[1]
	RootMarker = MoverMarker.children[1]
	MainMarker = RootMarker.Children[1]
	
	dummyObj = RSTA_buildDummyNubObj (substring dummyMarker.name 8 -1) [0,0,0]
-- 	moverObj = RSTA_buildMarkerObj (substring moverMarker.name 8 -1) [0,0,0]
	moverObj = RSTA_buildPropMover()
	moverObj.name = (substring moverMarker.name 8 -1) 
	moverObj.position = [0,0,0]
	
	dummyObj.boxsize = [1.30293,1.30293,1.30293]	
	
	rootObj = RSTA_buildMarkerObj (substring rootMarker.name 8 -1) [0,0,0]
	mainObj = RSTA_buildMarkerObj (substring mainMarker.name 8 -1) [0,0,0]
	
	dummyObj.transform = dummyMarker.transform
	moverObj.transform = moverMarker.transform
		moverObj.parent = dummyObj
	rootObj.transform = rootMarker.transform
		rootObj.parent = moverObj
	mainObj.transform = mainMarker.transform
		mainObj.parent = rootObj	
	
	rootObj.size = 1.0
	rootObj.centermarker = off
	rootObj.axistripod = off
	rootObj.cross = off
	rootObj.box = on
	rootObj.constantscreensize = off
	rootObj.drawontop = off
	
	mainObj.size = 0.5
	mainObj.centermarker = off
	mainObj.axistripod = off
	mainObj.cross = on
	mainObj.box = on
	mainObj.constantscreensize = off
	mainObj.drawontop = off	
	
	--now lock the transform flags on all but the dummy
	setTransformLockFlags mainObj #all
		setTransformLockFlags rootObj #all
			setTransformLockFlags moverObj #all
		
-- 	dummyNode.position = obj.position
		

	rootObj.wirecolor = (color 255 128 0)
	mainObj.wirecolor = (color 255 128 255)				

	--now set mover proerties
	
	setAttribute moverObj "Dont Add To IPL" true
		format ("Dont Add To IPL attribute set.\n" )
	setAttribute moverObj "Dont Export" true
		format ("Dont Export attribute set.\n")
	
	format ("Prop Dummy: "+(dummyObj.name)+"\n")
	format ("Prop Mover: "+(moverObj.name)+"\n")
	format ("Prop Root: "+(rootObj.name)+"\n")
	format ("Prop Main: "+(mainObj.name)+"\n")
	
	format ("rsta_buildPropRoot_v2 via "+obj.name+" complete.\n")
	
	local builtBones = #(rootObj, mainObj)
	local builtHelpers = #(dummyObj, moverObj)
	
	return #(builtBones, builtHelpers)		
)

fn RSTA_buildPropRoot obj usePrefix useCsPropNaming = 
(
	--RSTA_buildPropRoot $ false true
	
	/**
	obj =  root object of the object the prop root is for 
	usePrefix = will add MARKER_ as prefix if set to true
	useCsPropNaming = if true will add "_P_S" as suffix
	**/

	--first we enable the Authored Orients Rockstar attribute.
	try(
		setAttribute obj "Authored Orients" true)catch("Format failed to set Authored Orient Attr.\n")
	
	matchName = obj.name
	--format ("matchName: "+matchName+"\n")
	if (substring matchName 1 7) == "Marker_" do
	(
		matchName = substring matchName 8 -1
		format ("changing matchName from "+obj.name+" to "+matchName+"\n")		
	)	
		
	dummyNode = undefined
	mover = undefined
	
	if usePrefix == false then
	(
		dummyNode = undefined
		moverName = undefined
		if useCsPropNaming == true then
		(
--*** SHOULD THERE BE AN UNDERSCORE BETWEEN DUMMY AND MATCHNAME?
			
			dumName = ("Dummy_"+matchName+"_P_S")
			moverName = ("Mover_"+matchName+"_P_S")
			dummyNode  = getnodeByName dumName
			
			if dummyNode == undefined do 
			(
				dummyNode = RSTA_buildDummyNubObj dumName [0,0,0]
			)
		)
		else
		(
			dumName = ("Dummy_"+matchName)
			dummyNode = getNodeByName dumName
			moverName = ("Mover_"+matchName)
			if dummyNode == undefined do 
			(
				dummyNode = RSTA_buildDummyNubObj dumName [0,0,0]
			)
		)
		dummyNode.boxsize = [1.30293,1.30293,1.30293]		
		
		mover = getNodeByName moverName
		if mover == undefined do 
		(
			mover = RSTA_buildPropMover()
				mover.name = moverName
		)
	)
	else
	(
		dummyNode = undefined
		moverName = undefined
		if useCsPropNaming == true then
		(
			dumName = ("Dummy_"+matchName+"_P_S")
			dummyNode = getNodeByName dumName
			if dummyNode == undefined do 
			(
				dummyNode = RSTA_buildMarkerObj dumName [0,0,0]
			)
		)
		else
		(
			dumName = ("Dummy_"+matchName) 
			dummyNode = getNodeByName dumName
			if dummyNode == undefined do 
			(
				dummyNode = RSTA_buildMarkerObj dumName [0,0,0]
			)
		)
			dummyNode.size = 1.45
			dummyNode.centermarker = off
			dummyNode.axistripod = off
			dummyNode.cross = off
			dummyNode.box = on
			dummyNode.constantscreensize = off
			dummyNode.drawontop = off		
		
		mover = undefined
		if useCsPropNaming == true then
		(
			moveName = ("Mover_"+matchName+"_P_S")
			mover = getNodeByName moveName
			if mover == undefined do 
			(
				mover = RSTA_buildMarkerObj moveName [0,0,0]
			)
		)
		else
		(
			moveName = ("Mover_"+matchName)
			mover = getNodeByName moveName
			if mover == undefined do 
			(
				mover = RSTA_buildMarkerObj moveName [0,0,0]
			)
		)
			mover.size = 1.25
			mover.centermarker = off
			mover.axistripod = off
			mover.cross = off
			mover.box = on
			mover.constantscreensize = off
			mover.drawontop = off
	)
	
	root = undefined
	if useCsPropNaming == true then
	(
		rootName = ("Root_"+matchName+"_P_S")
		root = getNodeByName rootName
		if root == undefined do 
		(
			root = RSTA_buildMarkerObj rootName [0,0,0]
		)
	)
	else
	(
		rootName = ("Root_"+matchName)
		root = getNodeByName rootName
		if root == undefined do 
		(
			root = RSTA_buildMarkerObj rootName [0,0,0]
		)
	)
		root.size = 1.0
		root.centermarker = off
		root.axistripod = off
		root.cross = off
		root.box = on
		root.constantscreensize = off
		root.drawontop = off
	
	main = undefined
	if useCsPropNaming == true then
	(
		mainName = ("Main_"+matchName+"_P_S")
		main = getNodeByName mainName
		if main == undefined do 
		(
			main = RSTA_buildMarkerObj mainName [0,0,0]
		)
	)
	else
	(
		mainName = ("Main_"+matchName)
		main = getNodeByName mainName
		if main == undefined do 
		(
			main = RSTA_buildMarkerObj mainName [0,0,0]
		)
	)
		main.size = 0.5
		main.centermarker = off
		main.axistripod = off
		main.cross = on
		main.box = on
		main.constantscreensize = off
		main.drawontop = off
		
	main.parent = root
		root.parent = mover
			mover.parent = dummyNode
		
	--now lock the transform flags on all but the dummy
	setTransformLockFlags main #all
		setTransformLockFlags root #all
			setTransformLockFlags mover #all
		
	dummyNode.position = obj.position
		
	if usePrefix == true then
	(
		dummyNode.name = ("Marker_"+dummyNode.name)
			RSTA_buildMarkerAttributes dummyNode
				dummyNode.modifiers[#MrSkelAttrs].AlignWithMarker = false
					dummyNode.modifiers[#MrSkelAttrs].CreateAsPoint = false
					dummyNode.modifiers[#MrSkelAttrs].CreateAsDummy = true
		mover.name = ("Marker_"+mover.name)
			RSTA_buildMarkerAttributes mover
				mover.modifiers[#MrSkelAttrs].AlignWithMarker = false
					mover.modifiers[#MrSkelAttrs].CreateAsPoint = true						
						mover.modifiers[#MrSkelAttrs].CreateAsDummy = false
		root.name = ("Marker_"+root.name)
			RSTA_buildMarkerAttributes root
				root.modifiers[#MrSkelAttrs].AlignWithMarker = false
					root.modifiers[#MrSkelAttrs].CreateAsPoint = true						
						root.modifiers[#MrSkelAttrs].CreateAsDummy = false
		main.name = ("Marker_"+main.name)
			RSTA_buildMarkerAttributes main
				main.modifiers[#MrSkelAttrs].AlignWithMarker = false
					main.modifiers[#MrSkelAttrs].CreateAsPoint = true						
						main.modifiers[#MrSkelAttrs].CreateAsDummy = false
	)
	else
	(
		root.wirecolor = (color 255 128 0)
		main.wirecolor = (color 255 128 255)				
	)
	
	--format ("Prop Dummy: "+(dummyNode.name)+"\n")
	--format ("Prop Mover: "+(mover.name)+"\n")
	--format ("Prop Root: "+(root.name)+"\n")
	--format ("Prop Main: "+(main.name)+"\n")
	
	local builtBones = #(root, main)
	local builtHelpers = #(dummyNode, mover)
	
	return #(builtBones, builtHelpers)		
)

fn RSTA_DumpXForms obj =
(
	-- output node transform properties
	format "%:\t%\n" "transform" obj.transform
	format "%:\t%\n" "position " obj.pos
	format "%:\t%\n" "rotation " obj.rotation
	-- output node's pivot point location
	format "%:\t%\n" "pivot " obj.pivot
	-- output object offsets
	format "%:\t%\n" "objectoffsetpos" obj.objectoffsetpos
	format "%:\t%\n" "objectoffsetrot" obj.objectoffsetrot
	format "%:\t%\n" "objectoffsetscale" obj.objectoffsetscale
	-- output object transform
	format "%:\t%\n" "objecttransform " obj.objecttransform
	-- output vertex position in local and world coordinates
	if superclassof obj.baseObject == GeometryClass do 
	(
		if classof obj.baseObject != BoneGeometry do
		(
			format "%:\t%\n" "vert 1 (local) "(in coordsys local getvert obj 1)
			format "%:\t%\n" "vert 1 (world1) "(in coordsys world getvert obj 1)
			-- calculate and output vertex position in world coordinates
			localv_pos=(in coordsys local getvert obj 1)* obj.objecttransform
			format"%:\t%\n" "vert 1 (world2) "v_pos
		)
	)
)

fn RSTA_updateFreezeMacro =
(
	/**
	THIS WILL UPDATE THE ALT RIGHT CLICK MENU TO HAVE THE SCALES FROZEN ALSO
	**/

	local sourceMacroPath = (theWildWest + "script/3dsMax/Characters/Rigging/freezeTransfrom/Macro_FreezeTransform.mcr")

	local maxRoot = rsMakeSafeSlashes(getDir #maxroot) 
-- 	local destinationMacroPath = "C:/3dsMax2012/3ds Max 2012/UI/MacroScripts"
	local destinationMacroPath = (maxRoot+"/UI/MacroScripts")
	
	maxVer = maxVersion()
	
	if maxVer[1] == 17000 do
	(
-- 		destinationMacroPath = "C:/3dsMax2015/3ds Max 2015/MacroScripts"
		destinationMacroPath = (maxRoot+"/MacroScripts")
	)
	
	local renamedFile = (destinationMacroPath+"/Macro_FreezeTransform.mcr")
	
	local exists = doesFileExist (renamedFile+".bak")
	
-- 	if exists == true then
-- 	(
-- 		deleteFile renamedFile
-- 	)
-- 	else
-- 	(		
-- 		dexists = doesFileExist sourceMacroPath
-- 		
-- 		if dexists == true then
-- 		(
-- 			format ("Updating "+renamedFile+" from "+sourceMacroPath+"\n")
-- 			renameFile (destinationMacroPath+"/Macro_FreezeTransform.mcr") (destinationMacroPath+"/Macro_FreezeTransform.mcr.bak")
-- 		
-- 			copyFile sourceMacroPath renamedFile
-- 		)
-- 		else
-- 		(
-- 			format ("Couldn't update. Please sync "+sourceMacroPath+"\n")
-- 		)
-- 	)

	if exists == false then
	(
		dexists = doesFileExist sourceMacroPath
		
		if dexists == true then
		(
			format ("Updating "+renamedFile+" from "+sourceMacroPath+"\n")
			renameFile (destinationMacroPath+"/Macro_FreezeTransform.mcr") (destinationMacroPath+"/Macro_FreezeTransform.mcr.bak")
		
			copyFile sourceMacroPath renamedFile
			
			messagebox "Freeze Transform Macro updated. Please retsart max." title:"Freeze Transform"
		)
		else
		(
			format ("Couldn't update. Please sync "+sourceMacroPath+"\n")
		)
	)
	else
	(
		format ("Skipping freeze macro updating as it has already been done.\n")
	)
)

RSTA_updateFreezeMacro()

fn RSTA_FreezeTransform = 	--freezes transforms. Copied from the max macroscript as this does not like being run from other scripts.
( 	
	RSTA_cleanuSceneBloat()
	--format ("Scene bloat cleaned.\n")
	local Obj = Selection as array 	
	suspendEditing which:#motion
	for i = 1 to Obj.count do 		
	( 
		Try
		(	
			local CurObj = Obj[i] 	
			
-- 			format ("Freezing "+curObj.name+"\n")
			
			--this is a workaround for some funky shit occuring because of ufc
			CurObj.controller = Link_Constraint ()
			CurObj.controller = prs ()			
			
			if classof CurObj.rotation.controller != Rotation_Layer do
			(

				-- freeze rotation		
				CurObj.rotation.controller = Euler_Xyz() 		
				CurObj.rotation.controller = Rotation_list() 			
				CurObj.rotation.controller.available.controller = Euler_xyz() 		
				
				/* "Localization on" */  
			
				CurObj.rotation.controller.setname 1 "Frozen Rotation" 		
				CurObj.rotation.controller.setname 2 "Zero Euler XYZ" 		
			
				/* "Localization off" */  
				
				CurObj.rotation.controller.SetActive 2 		
			)
			if classof CurObj.position.controller != Position_Layer do
			(

				-- freeze position
				CurObj.position.controller = Bezier_Position() 			
				CurObj.position.controller = position_list() 			
				CurObj.position.controller.available.controller = Position_XYZ() 	
	
				/* "Localization on" */  
						
				CurObj.position.controller.setname 1 "Frozen Position" 	
				CurObj.position.controller.setname 2 "Zero Pos XYZ" 			
				
				/* "Localization off" */  
				
				CurObj.position.controller.SetActive 2 		
	
				-- position to zero
				CurObj.Position.controller[2].x_Position = 0
				CurObj.Position.controller[2].y_Position = 0
				CurObj.Position.controller[2].z_Position = 0
			)
			if classof CurObj.scale.controller != Scale_Layer do
			(

				-- freeze scale
				CurObj.scale.controller = Bezier_Scale() 			
				CurObj.scale.controller = scale_list() 			
				CurObj.scale.controller.available.controller = ScaleXYZ() 	
	
				/* "Localization on" */  
						
				CurObj.scale.controller.setname 1 "Frozen Scale" 	
				CurObj.scale.controller.setname 2 "Zero Scale XYZ" 			
				
				/* "Localization off" */  
				
				CurObj.scale.controller.SetActive 2 		
	
				-- scale to zero
				CurObj.scale.controller[2].x_Scale = 100
-- 					CurObj.scale.controller[2].x_Scale.controller = Float_Limit()
-- 					CurObj.scale.controller[2].x_Scale.controller.UpperLimit = 1
-- 					CurObj.scale.controller[2].x_Scale.controller.LowerLimit = 1
				CurObj.scale.controller[2].y_Scale = 100
-- 					CurObj.scale.controller[2].y_Scale.controller = Float_Limit()
-- 					CurObj.scale.controller[2].y_Scale.controller.UpperLimit = 1
-- 					CurObj.scale.controller[2].y_Scale.controller.LowerLimit = 1					
				CurObj.scale.controller[2].z_Scale = 100
-- 					CurObj.scale.controller[2].z_Scale.controller = Float_Limit()
-- 					CurObj.scale.controller[2].z_Scale.controller.UpperLimit = 1
-- 					CurObj.scale.controller[2].z_Scale.controller.LowerLimit = 1
			)				
			
		)	
		/* "Localization on" */  
				
		Catch( --messagebox ("A failure occurred while freezing "+CurObj.name+"'s transform." title:"Freeze Transform")
			print ("A failure occurred while freezing "+CurObj.name+"'s transform." )
			)
				
		/* "Localization off" */  	
	)
	resumeEditing which:#motion
)

fn RSTA_RotationToZero =
(
	local Obj = Selection as array
	for i = 1 to Obj.count do
	(
		Try
		(
			local CurObj = Obj[i]
			if classof CurObj.rotation.controller == Rotation_Layer then
			(
				local active = CurObj.rotation.controller.active
				CurObj.rotation.controller[active].value = (quat 0 0 0 1)
			)
			else
			(
				CurObj.rotation.controller[2].x_rotation = 0
				CurObj.rotation.controller[2].y_rotation = 0
				CurObj.rotation.controller[2].z_rotation = 0
			)	
			format ("Rotation reset on "+CurObj.name+"\n")
		)
		
		/* "Localization on" */  

		Catch( format ("Rotation were never frozen on "+$.name+"\n")) --title:"MSGBOX_ONE_OF_THE_OBJ_ROTATIONS_NEVER_FROZEN_TITLE")
	
		/* "Localization off" */  
	)
	
-- break()
	select Obj
)

fn RSTA_ConvertStrToPoint3 str = 
(
	local newVal = undefined
	if classof str == string then
	(
		format "Converting string to point3\n"
		filtSt = filterString str ","
		num1 = (substring filtSt[1] 2 -1)
		num2 = filtSt[2]
		num3Count = filtSt[3].count
		num3 = (substring filtSt[3] 1 (num3Count - 1))
			
		--format (num1+"\n"+num2+"\n"+num3+"\n")
		newVal = [(num1 as float),(num2 as float),(num3 as float)]
	)
	else
	(
		--format ("String wasnt a string\n")
		newVal = str
	)
	--format ("Returning "+(newVal as string)+" as class: "+((classof newVal) as string)+"\n")
	return newVal
)
		
		
fn RSTA_makeSafeSpace str = 
(
	fnd = findString str " "
	if fnd != undefined do 
	(
		str = substring str 1 (fnd - 1)
	)
	return str
)

fn RSTA_parseUDP obj = 
(
	/**
	PARSES THE USER DEFINED PROPERTY ON OBJ
	THEN SPLITS THIS BASED UPON THE = TOKEN
	RETURNING AN ARRAY OF UDP TYPES AND THEIR VALUES
	**/
	fn RSTA_stripSpaces str = --this will remove any space characters
	(
		/**
		STRIPS OUT ANY SPACE CHARACTERS FROM THE STRING STR
		**/
		if str != undefined do 
		(
			for i = str.count to 1 by -1 do
			(
				if str[i] == " " do
				(
					str = replace str i 1 ""
				)	
			)
		)
		return str
	)
	
	udp = getUserPropBuffer obj

	--now we'll split it up based on line returns
	
	splitUdp = filterString udp "\r\n"
	
	--format ("splitUdp: "+(splitUdp as string)+"\n")
	
	udpSettings = #(#(),#())
	
	for i = 1 to splitUdp.count do 
	(
		thisUdp = splitUdp[i]
		
		--no we want to split this based on the '=' symbol
		
		splitThis = filterString thisUdp "="
		
		propName = RSTA_stripSpaces splitThis[1]
				
		propVal = RSTA_stripSpaces splitThis[2]

		
		append udpSettings[1] propName
		append udpSettings[2] propVal
		
		--format ("propName: "+propName+" propval: "+propVal+"\n")
	)
	
	finalUdpSettings = undefined
	if udpSettings[1].count > 0 do 
	(
		finalUdpSettings = udpSettings
	)
	
	return finalUdpSettings
)

fn RSTA_ResetScaleOfSelectedBones convertNegativeStretch dummyToScale =
(
	/**
	------- function to reset scale of selected bones ------
		--modified from "C:\3dsMax2012\3ds Max 2012\UI\MacroScripts\Macro_BoneAdjustmentsTools.mcr"
	**/
	
	fn correctNegativeStretch bone ask =
	(
		/**
		------- function to correct for the negative stretch -------
			--modified from "C:\3dsMax2012\3ds Max 2012\UI\MacroScripts\Macro_BoneAdjustmentsTools.mcr"
		**/
		local axisIndex, ooscale
        case bone.boneAxis of
		(
			#X: axisIndex = 1
			#Y: axisIndex = 2
			#Z: axisIndex = 3
		)
		
		ooscale = bone.objectOffsetScale
-- 		if (ooscale[axisIndex] < 0) and ((not ask) or (queryBox ~QUERYBOX_CORRECT_NEGATIVE_STRETCH_CAPTION~ title:bone.Name)) do
		if (ooscale[axisIndex] < 0) do
		(
			ooscale[axisIndex] = -ooscale[axisIndex]
			axisIndex = axisIndex+2
			if axisIndex > 3 do axisIndex = axisIndex-3
			ooscale[axisIndex] = -ooscale[axisIndex]
			bone.objectOffsetScale = ooscale
		)
	)	
	
	local currsel = selection as array
	
	select dummyToScale
	
	-- define the bone structure that contains the bone and its level in the hierarchy
	struct BoneLevel (index, level)
	local bones     = #()

	-- fill the array of bone structures. intialize the hierarchy level with 0
	for i = 1 to selection.count do
	(
		bones[i] = BoneLevel i 0		
	)

	-- calculate the hierarchy level for each bone in bones array. the hierarchy level
	-- is the number of ancestors between the current bone and the root node
	for i = 1 to bones.count do
	(
	  local node = selection[bones[i].index]
	  local n    = 0
	  do
	  (
		n    = n + 1
		node = node.parent
	  ) while (node != undefined)
	  bones[i].level = n
	)

	-- sort the bones array by the hierarchy level
	qsort bones (fn myLevel v1 v2 = (v1.level - v2.level))

	-- reset scale for all bones in the bones array
	--print "***resetting***"
	for i = 1 to bones.count do
	(
		--print "----"
		--print bones[i]
		--print selection[bones[i].index]
		ResetScale selection[bones[i].index]
		if convertNegativeStretch do correctNegativeStretch selection[bones[i].index] false
	)

	select currsel
)

fn RSTA_scaleDummytoBoundingBox dummyToScale dummyToMatchData = 
(
	/**
	FUNCTION TO COMPARE BOUNDING BOXES OF DUMMY OBJECTS AND MAKE ONE MATCH THE OTHER
	DUE TO THE FACT THEY ARE ABLE TO HAVE XFORMS FROZEN BUT MAINTAIN SAME BOXSIZE PARAMS.
	**/
	local currSel = selection as array
	
-- 	local dtsPos = dummyToScale.position
-- 	local dtsRot = dummyToScale.rotation
-- 	local dtsParent = dummyToScale.parent
	
	local dtsChildren = #()
	
	for obj in dummyToScale.children do 
	(
		append dtsChildren obj
	)
	
	local tmpDummy = point pos:[0,0,0] isSelected:off name:"tmpDummy"
	tmpDummy.transform = dummyToScale.transform
	dtsChildren.parent = tmpDummy
	
-- 	local dtmBound = nodeGetBoundingBox dummyToMatch (matrix3 1)
	local dtmBound = dummyToMatchData
	
	--format ("bound to match = "+(dtmBound as string)+"\n")
	
	local dtsBound = nodeGetBoundingBox dummyToScale (matrix3 1)
	
-- 		format (dummyToScale.name+" bound = "+(dtsBound as string)+"\n")
	
	local dtmBoundX = dtmBound[2][1] - dtmBound[1][1]
	local dtmBoundY = dtmBound[2][2] - dtmBound[1][2]
	local dtmBoundZ = dtmBound[2][3] - dtmBound[1][3]	
	
	local dtsBoundX = dtsBound[2][1] - dtsBound[1][1]
	local dtsBoundY = dtsBound[2][2] - dtsBound[1][2]
	local dtsBoundZ = dtsBound[2][3] - dtsBound[1][3]

	local multVx = dtmBoundX / 100
		local pcX = dtmBoundX * multvX --convert it into a %age
			local diffX = abs (dtmBoundX / dtsBoundX) --get the difference between the bound sizes
-- 				format ("diffX: "+(diffX as string)+"\n")
	local multvY = dtmBoundY / 100.0
		local pcY = dtmBoundY * multVy --convert it into a %age
			local diffy = abs (dtmBoundy / dtsBoundY) --get the difference between the bound sizes
-- 				format ("diffY: "+(diffY as string)+"\n")				
	local multvz = dtmBoundz / 100
		local pcz = dtmBoundz * multVz --convert it into a %age
			local diffz = abs (dtmBoundz / dtsBoundz )--get the difference between the bound sizes
-- 				format ("diffZ: "+(diffZ as string)+"\n")
	--now we'll scale the dummytoScale
	
	dummyToScale.scale = ([(dummyToScale.scale[1] * (diffX * 100)) , (dummyToScale.scale[2] * (diffy * 100)), (dummyToScale.scale[3] * (diffz * 100))] / 100)
	
	--now we need to reset the scale
	
	convertNegativeStretch = true
	RSTA_ResetScaleOfSelectedBones convertNegativeStretch dummyToScale
	
	dtsChildren.parent = dummyToScale
	
	delete tmpDummy
	
	select currSel 
)

fn RSTA_joystickClamp obj cont limitVal axis mult=
(
	/**
	BUILDS A FLOAT EXPRESSION WHICH CLAMPS.
	**/
	--print ("obj = "+(obj as string))
	--print ("cont = "+(cont as string))
	--print ("limitVal = "+(limitVal as string))

		local newfcStrA = undefined
		local SVN = undefined
-- 	format ("Adding joystick clamp to "+obj.name+" "+cont+" axis: "+axis+" limitVal: "+(limitVal.value as string)+" mult:"+(mult as string)+"\n")		
---------------------------------------------------------------------------------------------	
		local fcStra = ("$'"+obj.name+"'.pos.controller.Zero_Pos_XYZ.controller."+axis+"_Position.controller."+cont+".controller = Float_Expression ()")
			execute fcStra
-- 		format ("fcStra: "+fcStra+"\n")
	
		local fcStr =  ("$'"+obj.name+"'.pos.controller.Zero_Pos_XYZ.controller."+axis+"_Position.controller."+cont+".controller ")
		--print ("fcStr = "+fcStr)
			newfcStrA = execute fcStr
	
-- 		format 
-- 			showProperties newfcStr
			
		SVN = "LimitValue"
		
-- 		if axis == "Y" do
-- 		(

-- 		if axis == "Z" then
-- 		(
-- 			newfcStr.SetExpression	("("+"0.0"+" /2)"+mult)--set the expression here
-- 		)
-- 		else
-- 		(
			if (limitVal.value /2) == obj.radius then
			(
				newfcStrA.SetExpression	("("+"0.0"+" /2)"+mult)--set the expression here
			)
			else
			(
				newfcStrA.AddScalarTarget SVN limitVal --add scalar pointing to the translation of the joystick object
				expr = newfcStrA.SetExpression	("("+SVN+" /2)"+mult)--set the expression here
				if obj.name == "WM_Upper_001" do
				(
-- 					format ("Setting "+obj.name+" "+axis+" to a NONE ZERO\n")
-- 					messagebox ("Setting "+obj.name+" to a NONE ZERO")
				)
			)			
-- 		)
			

		
		
		
-- 			if axis != "Z" then
-- 			(
-- 				
-- 			--TURN THIS INTO AN IF EXPRESSION SO WE CAN CLAMP WIDTH BELOW A CERTAIN THRESHOLD.
-- 				if (limitVal.value /2) == obj.radius then
-- 				(
-- 					if obj.name == "WM_Upper_001" do
-- 					(
-- 						format ("Setting "+obj.name+" "+axis+" to a zero\n")
-- 						format ("Expression: "+("("+"0.0"+" /2)"+mult)+"\n")--set the expression here)
-- 	-- 					messagebox ("Setting "+obj.name+" to a zero")
-- 					)
-- 					newfcStr.SetExpression	("("+"0.0"+" /2)"+mult)--set the expression here
-- 				)
-- 				else
-- 				(
-- 					newfcStr.AddScalarTarget SVN limitVal --add scalar pointing to the translation of the joystick object
-- 					expr = newfcStr.SetExpression	("("+SVN+" /2)"+mult)--set the expression here
-- 					if obj.name == "WM_Upper_001" do
-- 					(
-- 						format ("Setting "+obj.name+" "+axis+" to a NONE ZERO\n")
-- 	-- 					messagebox ("Setting "+obj.name+" to a NONE ZERO")
-- 					)				
-- 					
-- 					if expr != true do
-- 					(
-- 						format ("Expression setting failed on "+obj.name+"\n")
-- 						messagebox ("Expression setting failed on "+obj.name)
-- 					)
-- 					
-- 	-- 				if obj.name == "ScaleOffset" do
-- 	-- 				(
-- 	-- 					format ("Adding joystick clamp to "+obj.name+" "+cont+" axis: "+axis+" limitVal: "+(limitVal.value as string)+" mult:"+(mult as string)+"\n")		
-- 						format ("fcStra: "+fcStra+"\n")
-- 					
-- 						format ("Adding "+SVN+" to "+obj.name+" "+axis+"\n")
-- 						format ("Expression: "+("("+SVN+" /2)"+mult)+"\n")--set the expression here)
-- 						
-- 	-- 					break()
-- 	-- 				)
-- 				)
-- 				format "\n\n"
-- 			)
-- 			else
-- 			(
-- 				format ("Setting "+obj.name+" "+axis+" to a zero\n")
-- 				newfcStr.SetExpression	("("+"0.0"+" /2)"+mult)--set the expression here
-- 				format ("Expression: "+("("+"0.0"+" /2)"+mult)+"\n")--set the expression here)
-- 			)

	--break()
)



fn RSTA_createJoystick jsn jstyle jpos scaleit  =
(
	/**
	--THIS VERSION DOESNT MAKE USE OF THE SCALEIT PARAM AS THIS CAUSES MASSIVE PROBLEMS!
	-- fn that builds a joystick - Rick Stirling
	-- Takes the name, style (Square =1, Vertical=2, Horizontal=3), screen position and the eventual scale
	--   createJoystick "TestJoy"  2 jpos 1	
	**/
	
-- 	format ("JSDATA Setting "+jsn+" to type: "+(jStyle as string)+"\n\n")
	
	--QUICK dirty way to ensure we dont have selection locked
	jsCircle = undefined
-- 	testObj = Circle radius: 1 name: "testCir" wirecolor:(color 20 20 255) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0]) 
	testObj = rsJoystickCtrl name:"testCir" radius:0.2 wirecolor:(color 20 20 255) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0]) 
	select testObj
	selArr = selection as array
	if selArr[1] == testObj then
	(
		
		-- Be sensible and make sure that there are no spaces in the joystick name
		--local jsn = replacespace jsn -- change any spaces to underbars
		
		-- Setup our default sizes
		-- These are the ones that work on our character scale.
		local jsl = conjsl = 2 as float		-- bounding box length
		local jsw = conjsw = 2 as float		-- bounding box width
		local jscor = 0.15 as float 				-- rounded corners
		local jscir = 0.2  as float				-- and the circle size
		local jscap = 0.4 as float				-- caption text size
		--local jstxsp = jsl - 0.3 as float		-- caption text offset
		local jstxsp = jsl - 3.4 as float		-- caption text offset

		
		-- The size of the bounding box will depend on the style chosen, so adjust variables now
		-- Vertical style stick
		if jstyle == 2 then 
		(
			jsw = 0.4 as float
			conjsw=0
		)
		
		-- Horizontal style stick	
		else if jstyle == 3 then 
		(
			jsl = 0.4 as float
			conjsl=0
			jstxsp = jsl + 0.5 as float		-- caption text offset
		)
		
		--lets define the substring values
		--if the jsn begins with ctrl_ then we'll ignore that part of the name
		tempJSN = substring jsn 1 5
		--tempJSN = uppercase tempJSN
		tempJSN = toUpper tempJSN
		if tempJSN == "CTRL_" then
		(
			ss1 = 6
			ss2 = 200
		)
		else
		(
			ss1 = 1
			ss2 = 200
		)
		
		if jsw == (0.4) then
		(
			jsw = 1
		)
		else
		(
			jsw = 2
		)
		
		-- Create bounding box for the joystick, keep it selected		 
		
		local jsSurrName = ("RECT_"+( substring (jsn) ss1 ss2))
		local jsbox = getNodeByName jsSurrName	
-- 		if jsbox != undefined do 
-- 		(
-- 			delete jsbox
-- 		)
		if jsbox == undefined then 		
		(
-- 			local jsbox = Rectangle length:jsl width:jsw cornerRadius:jscor position:jpos name: jsSurrName wirecolor:(color 250 230 100) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0]) isselected:on
			
			
			local jsbox = rsJoystickRect name:jsSurrName dimension:jsw wirecolor:(color 250 230 100) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0]) isselected:on
-- 			jsBox.render_displayRenderMesh = true
-- 			jsBox.thickness = 0.1
-- 			jsBox.sides = 3
			setUserProp jsBox "knownObjectType" "joystickSurround"
			--format ("Made "+jsBox.name+"\n")
		)
		else
		(
		)
		
		-- Add the caption, parent it to the bounding box  
		local jsCaptionName = ("TEXT_" +( substring (jsn) ss1 ss2))
		local jscaption = getNodeByName jsCaptionName
-- 		if jscaption != undefined do
-- 		(
-- 			delete jscaption
-- 		)
		if jsCaption == undefined then			
		(
			local jsCaption = Text text: ( substring (jsn) ss1 ss2) size: jscap wirecolor:(color 20 20 255) name:jsCaptionName transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0])
			jsCaption.render_displayRenderMesh = true
			jsCaption.thickness = 0.025
			jsCaption.sides = 3
			setUserProp jsCaption "knownObjectType" "joystickText"

			jsCaption.parent = jsbox
			in coordsys parent jsCaption.position = [0,jstxsp,0] 
-- 			)
		
			--	freeze jscaption -- I freeze it
			jsCaption.showFrozenInGray = off
		)
		else
		(
			jsCaption.parent = jsbox
			in coordsys parent jsCaption.position = [0,jstxsp,0] 			
		)
		
		
		-- Create the circle controller, parent it to the bounding box 
		local jsCircle = getNodeByName jsn
-- 		if jsCircle != undefined do 
-- 		(
-- 			delete jsCircle
-- 		)
		if jsCircle == undefined then 
		(
-- 			local jsCircle = Circle radius: (jscir) name: (jsn) wirecolor:(color 20 20 255) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0]) 
			format ("Making "+jsn+" radius:"+(jsCir as string)+"\n")
			local jsCircle = rsJoystickCtrl name:jsn radius:jscir wirecolor:(color 20 20 255) transform:(matrix3 [1,0,0] [0,0,1] [0,-1,0] [0,0,0]) 
-- 			jsCircle.render_displayRenderMesh = true
-- 			jsCircle.thickness = 0.1
-- 			jsCircle.sides = 3
			setUserProp jsCircle "knownObjectType" "joystick"

			jsCircle.parent = jsbox
			in coordsys parent jsCircle.position = [0,0,0]
		)
		else
		(
			jsCircle.parent = jsbox
			in coordsys parent jsCircle.position = [0,0,0]			
		)
		
		in coordsys parent jsCircle.scale = [1,1,1]
		in coordsys parent jsCaption.scale = [1,1,1]			
		
			--NOW FREEZE THE CIRCLE
		select jsCircle
		RSTA_FreezeTransform()
		
		-- I need to limit the controller circle to the bounding box edges. 
		-- Use float limits based on cgtalk ideas
		
		--****************************************************************************
		--need to modify this to use a clamp inside a float expression so we use no wires
		--****************************************************************************
		
-- 		jsCircle.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller = float_limit()
-- 			RSTA_joystickClamp jsCircle ((#upper_limit) as string) jsbox.baseObject[#width] "X" " * 1"
-- 			RSTA_joystickClamp jsCircle ((#lower_limit) as string) jsbox.baseObject[#width] "X" " * -1"
-- 			
-- 		jsCircle.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller = float_limit()
-- 			RSTA_joystickClamp jsCircle ((#upper_limit) as string) jsbox.baseObject[#length] "Y" " * 1"
-- 			RSTA_joystickClamp jsCircle ((#lower_limit) as string) jsbox.baseObject[#length] "Y" " * -1"
-- 			
-- 		jsCircle.pos.controller.Zero_Pos_XYZ.controller.Z_Position.controller = float_limit()
-- 			RSTA_joystickClamp jsCircle ((#upper_limit) as string) jsbox.baseObject[#length] "Z" " * 1"
-- 			RSTA_joystickClamp jsCircle ((#lower_limit) as string) jsbox.baseObject[#length] "Z" " * -1"
			
		jsCircle.pos.controller.Zero_Pos_XYZ.controller.X_Position.controller = float_limit()
			RSTA_joystickClamp jsCircle ((#upper_limit) as string) jsbox.Rectangle[#width] "X" " * 1"
			RSTA_joystickClamp jsCircle ((#lower_limit) as string) jsbox.Rectangle[#width] "X" " * -1"
			
		jsCircle.pos.controller.Zero_Pos_XYZ.controller.Y_Position.controller = float_limit()
			RSTA_joystickClamp jsCircle ((#upper_limit) as string) jsbox.Rectangle[#length] "Y" " * 1"
			RSTA_joystickClamp jsCircle ((#lower_limit) as string) jsbox.Rectangle[#length] "Y" " * -1"
			
		jsCircle.pos.controller.Zero_Pos_XYZ.controller.Z_Position.controller = float_limit()
			RSTA_joystickClamp jsCircle ((#upper_limit) as string) jsbox.Rectangle[#length] "Z" " * 1"
			RSTA_joystickClamp jsCircle ((#lower_limit) as string) jsbox.Rectangle[#length] "Z" " * -1"			
			
		-- Box is too big for peds by default, scale down by a factor 20, also take in scaleit factor.
		defaultsize = 0.05
-- 		scale jsbox ([defaultsize,defaultsize,defaultsize] )
		--scale jsbox ([defaultsize,defaultsize,defaultsize] * scaleit)

-- 		jsBox.scale = [1,1,1]
-- 		jsBox.scale = [0.01,0.01,0.01]
		jsBox.scale = scaleit
		

		--format ("Set "+jsBox.name+" scale to "+(jsBox.scale as string)+"\n")
			
		jsbox
			
			--break()
	)
	else
	(
		messageBox ("Please ensure you do NOT have selection locked.") beep:true
	)
	
	delete testObj
	
	return jsCircle
)

fn RSTA_alignBoneToPlane bonelist axisOrder = 
(
	/***
	Take 3 bones and create a plane between them 
	Use cross products to align the bones to that plane
	This should make the z axis of the bone face in the direction of the planes normal
	***/
	
	theProjPlaneCoords = #(bonelist[1].pos, bonelist[2].pos, bonelist[3].pos)
	initialTransforms = #(bonelist[1].transform, bonelist[2].transform, bonelist[3].transform)
	
	-- Create a visible trimesh for this 
	-- Might be a nice option?
	(
		vismesh = mesh vertices:theProjPlaneCoords faces:#([1,2,3]) materialIDS:#(1)
		vismesh.name = "VISMESH"
	)	
	
	-- Get alignment of first bone. 
	-- ASSUMING X, Y, Z FOR NOW!
	-- X DOWN!
	-- Y INTO THE PLANE!
	
	
	-- Get a vector from bone 1 to bone 2. 
	xVector =  bonelist[2].pos - bonelist[1].pos
	
	-- Get a temp plane vector from bone 1 to bone 3. 
	-- Use this to find a cross vector that we'll discard
	-- With that temp vector we find a proper 3rd vector, plus the correct second vector
	tempVector =  bonelist[3].pos - bonelist[1].pos
	zVector = normalize (cross xVector tempVector)
	yVector = normalize (cross xVector zVector)
	
	finalTransform = matrix3 xVector yVector zVector bonelist[1].pos
	
	--*** DON'T JUST SET THE TRANSFORM DIRECTLY AS THIS WILL FUCK THE SCALE MATRIX
	bonelist[1].transform.rotation = finalTransform.rotation
	bonelist[1].transform.position = finalTransform.position
	
	bonelist[2].transform.rotation = initialTransforms[2].rotation
	bonelist[2].transform.position = initialTransforms[2].position
	
		-- Get a vector from bone 2 to bone 3. 
	xVector =  bonelist[3].pos - bonelist[2].pos
	
	-- Get a temp plane vector from bone 1 to bone 3 - I only reallly need to do this once?
	-- Use this to find a cross vector that we'll discard
	-- With that temp vector we find a proper 3rd vector, plus the correct second vector
	tempVector =  bonelist[3].pos - bonelist[1].pos
	zVector = normalize (cross xVector tempVector)
	yVector = normalize (cross xVector zVector)
	
	finalTransform = matrix3 xVector yVector zVector bonelist[2].pos

	bonelist[2].transform.rotation = finalTransform.rotation
	bonelist[2].transform.position = finalTransform.position
		
	bonelist[3].transform.rotation = initialTransforms[3].rotation
	bonelist[3].transform.position = initialTransforms[3].position
)

fn RSTA_createFriendlyTransform objTrans parentTrans = 
(
	--does the opposite of what the pargen plugin does when storing matrices
	--pargen does this: rel = $.transform * (inverse $.parent.transform)
	parentTransform = parentTrans
	obTransform = objTrans
	if parentTrans == "undefined" then
	(
		--format ("ParentNode undefined for "+thisData.bnName+"\n")
		parentTransform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
	)
	
	if (objTrans as string) == "undefined" then
	(
		obTransform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
	)
	
	local friendlyTransform = obTransform * parentTransform
-- 	local friendlyTransform = parentTransform * objTrans 
	
	return friendlyTransform
)

fn rsta_boneListFromPedTypeList pedTypeListFile boneListNameToFind =
(
	--will parse the ped type list file for boneListNameToFind
	-- if a line in ped type list file is of this form (when boneListNameToFind was IG_WesGreen:
	
	--<file asset_name="IG_WesGreen">Ped_Models/CS_WesGreen/IG_WesGreen.max</file>
	
	--then it will return undefined. If the line in the ped type list is of this form:
	
	--<file asset_name="IG_WesGreen" modulariseSkel="true" skeletonSet="metaped_female" boneList="metaped_female" >Ped_Models/META_Base_Female/META_Base_Female.max</file>	
	--then it will return the bonelist name used i.e metaped_female
	
	local boneList = undefined
	if pedTypeListFile != undefined then
	(		
		local xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load pedTypeListFile
		local xmlRoot = xmlDoc.document.DocumentElement	

		--format ("Loading markers from "+(markerFile)+"\n")
		
		-- Parse the XML
		local rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
		
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			if boneList == undefined do 
			(
				local rootElement = rootNodeElement.itemof(i)
				
				format ("rootElement.name: "+(rootElement.name)+"\n")
				
				local tempData = #()

				local childNodeElement = rootElement.childNodes
								
				for obj = 0 to (childNodeElement.count - 1) do 
				(
					local childElement = childNodeElement.itemof(obj)

					local propName = childElement.name
					
					local pedNameValue = childElement.getAttribute "asset_name"
										
					if toLower(pedNameValue) == toLower(boneListNameToFind) do 
					(
						format ("pedNameValue: "+(pedNameValue as string)+"\n")
						
						thisBoneList = childElement.getAttribute "boneList"
						
						local tbl = (thisBoneList as string)
						if tbl != "undefined" then 
						(							
							if tbl.count > 0 do
							(							
								boneList = thisBoneList
								format ("Found boneList item: "+(boneList)+"\n")
							)
						)
					)
				)
			)
		)					
	)
	return boneList 
)

-- 	fn rsta_buildHierarchyByGuidFromSkelFile fromNodeGuid boneHierarchy = 
-- 	(
-- 		struct hierData (parentNode, childNode, parentGuid, childGuid )
-- 		
-- 		local fromNodeName = Skeleton_GetBoneNameByGuid fromNodeGuid
-- 		
-- 		local noKids = Skeleton_GetNumberOfChildrenByGuid fromNodeGuid
-- 		
-- 		if noKids != undefined do 
-- 		(
-- 			if noKids > 0 then
-- 			(
-- 	-- 			for k = 1 to noKids do 
-- 				for k = 0 to (noKids - 1) do 
-- 				(
-- 	-- 				if toUpper(fromNodeName) == "SKEL_ROOT" do 
-- 	-- 				(
-- 	-- 					messagebox ("Found "+fromNodeName+"\n")
-- 	-- 				)
-- 	-- 				local kidGuid = Skeleton_GetChildGuid fromNodeGuid (k - 1)
-- 					local kidGuid = Skeleton_GetChildGuid fromNodeGuid k
-- 					local kidName = Skeleton_GetBoneNameByGuid kidGuid
-- 					
-- 					local thisData = hierData()
-- 					
-- 					thisData.parentNode = fromNodeName
-- 					thisData.childNode = kidName
-- 					thisData.parentGuid = fromNodeGuid
-- 					thisData.childGuid = kidGuid
-- 					append boneHierarchy thisData
-- 					
-- 					boneHierarchy = rsta_buildHierarchyByGuidFromSkelFile kidGuid boneHierarchy
-- 				)
-- 			)
-- 		)
-- 		return boneHierarchy
-- 	)


-- 	fn rsta_buildHierarchyByGuidFromSkelFile fromNodeGuid boneHierarchy fatPropFileName = 
-- 	(
-- 		struct hierData (parentNode, parentGuid, childNode, childGuid, parentFatIndex, childFatIndex)
-- 		
-- 		local fromNodeName = Skeleton_GetBoneNameByGuid fromNodeGuid
-- 		
-- 		local noKids = Skeleton_GetNumberOfChildrenByGuid fromNodeGuid
-- 			
-- 		local noOfAttrs = SkeletonAttributes_GetNumBones()
-- 		
-- 		if noKids != undefined do 
-- 		(
-- 			if noKids > 0 then
-- 			(
-- 				for k = 1 to noKids do 
-- 				(
-- 					local kidGuid = Skeleton_GetChildGuid fromNodeGuid (k - 1)
-- 					local kidName = Skeleton_GetBoneNameByGuid kidGuid
-- 					local parentFatIndex = undefined
-- 					local childFatIndex = undefined
-- 					
-- 					for nIndex = 0 to noOfAttrs do 
-- 					(
-- 						thisBone = SkeletonAttributes_GetBoneNameByIndex nIndex
-- 						if thisBone == fromNodeName do
-- 						(
-- 							parentFatIndex = nIndex
-- 						)
-- 						
-- 						if thisBone == kidName do
-- 						(
-- 							childFatIndex = nIndex
-- 						)
-- 					)
-- 										
-- 					local thisData = hierData()
-- 					
-- 					thisData.parentNode = fromNodeName
-- 					thisData.childNode = kidName
-- 					thisData.parentGuid = fromNodeGuid
-- 					thisData.childGuid = kidGuid
-- 					thisData.parentFatIndex = parentFatIndex
-- 					thisData.childFatIndex = childFatIndex
-- 					
-- 					append boneHierarchy thisData
-- 					
-- 					boneHierarchy = rsta_buildHierarchyByGuidFromSkelFile kidGuid boneHierarchy fatPropFileName
-- 				)
-- 			)
-- 		)

-- 		return boneHierarchy
-- 	)	

-- 	fn RSTA_parseFatSkeletonXML skelFile fatPropFile: = 
-- 	(	
-- 		local fatPropFileName = undefined
-- 		if fatPropFile != unsupplied then
-- 		(
-- 			fatPropFileName = fatPropFile
-- 		)	
-- 		else
-- 		(
-- 			local fnPath = getFilenamePath skelFile
-- 			local xmlfn1 = getfilenameFile skelFile
-- 			format ("xmlfn1: "+(xmlfn1 as string)+"\n")
-- 			xmlfn = filterstring xmlfn1 "."
-- 			xmlfn = xmlfn[1]
-- 	-- 		xmlfn = filenameFromPath xmlfn1 --fucking multiple extensions!
-- 			format ("xmlfn: "+(xmlfn as string)+"\n")
-- 			fatPropFileName = (fnPath+xmlFn+".fatProperty")	
-- 		)
-- 		
-- 		local fatPropExists = doesFileExist fatPropFileName
-- 		
-- 		local boneArrayData = #()
-- 		
-- 		struct boneCreationData (bnGuid, bnId, bnName, bnClass, bnSuperClass, bnParent, bnObType, bnPosX, bnPosY, bnPosZ, bnEulerX, bnEulerY, bnEulerZ, bnScaleX, bnScaleY, bnScaleZ, bnWidth, bnHeight, bnTaper, bnLength, bnSidefins, bnSidefinssize, bnSidefinsstarttaper, bnSidefinsendtaper, bnFrontfin, bnFrontfinsize, bnFrontfinstarttaper, bnFrontfinendtaper, bnBackfin, bnBackfinsize, bnBackfinstarttaper, bnBackfinendtaper, bnGenmap, bnBoxSize, bnColor, bnSize, bnCenterMarker, bnAxisTripod, bnCross, bnBox, bnConstantScreenSize, bnDrawOnTop, bnDoftX, bnDoftY, bnDoftZ, bnDofrX, bnDofrY, bnDofrZ, bnDofsX, bnDofsY, bnDofsZ, bnBoundingBoxMin, bnBoundingBoxMax, bnShowLinks, bnShowLinksOnly, bnChildren, bnUdp, bnJsType, bnSourcePos,bnSourceRot,bnSourceScl, bnTransform, bnSourceTransform, bnWorldSpaceTransform, bnFriendlyTransform)
-- 		
-- 		if fatPropExists == true then
-- 		(			
-- 			format ("Attempting to load attributes from "+fatPropFileName+"\n")
-- 			SkeletonAttributes_Load fatPropFileName
-- 			format ("Attributes loaded sucessfully.\n")
-- 				
-- 			Skeleton_Load skelFile
-- 			
-- 			local skelRootGuid = Skeleton_GetRootGuid()		
-- 			local boneHierarchy = #()
-- 			--need to manually make the first entry
-- 			local thisNode = Skeleton_GetBoneNameByGuid skelRootGuid
-- 			
-- 			format ("thisNode "+thisNode+"\n")		
-- 			struct hierData (parentNode, parentGuid, childNode, childGuid, parentFatIndex, childFatIndex)
-- 			local tmpData = hierData()
-- 			tmpData.parentNode = undefined
-- 			tmpData.childNode = thisNode
-- 			tmpData.parentGuid = undefined
-- 			tmpData.childGuid = skelRootGuid
-- 			SkeletonAttributes_Load fatPropFileName
-- 			
-- 			local noOfAttrs = SkeletonAttributes_GetNumBones()
-- 			for nIndex = 0 to noOfAttrs do 
-- 			(
-- 				thisBone = SkeletonAttributes_GetBoneNameByIndex nIndex
-- 				if thisBone == thisNode do
-- 				(
-- 					tmpData.childFatIndex = nIndex
-- 				)
-- 			)		
-- 			tmpData.parentFatIndex = undefined
-- 			append boneHierarchy tmpData

-- 			boneHierarchy = rsta_buildHierarchyByGuidFromSkelFile skelRootGuid boneHierarchy fatPropFileName
-- 					
-- 			--now once the hierarchy is cpomplete we can then start the work!
-- 					
-- 			--first off because the skel file etc doesnt store the dummy or mover we need to construct the data for these to get around it
-- 			hierarchyBaseObjects = #(
-- 				"Dummy01",
-- 				"mover"
-- 				)
-- 			
-- 			for hBo = 1 to hierarchyBaseObjects.count do 
-- 			(					
-- 				local thisData = boneCreationData()
-- 				
-- 				if hBo == 1 then --Dummy01
-- 				(
-- 					thisData.bnGuid = "02E3B614-9168-490A-AF42-CCE90FE20585"
-- 					thisData.bnId = 9361
-- 					thisData.bnName = "Dummy01"
-- 					thisData.bnClass = "Dummy"
-- 					thisData.bnSuperClass = false
-- 					thisData.bnParent = "undefined"
-- 					thisData.bnObType = Dummy 
-- 					thisData.bnBoxSize = [0.585146,0.585146,0.585146]
-- 					thisData.bnColor = [27.000002,177.000000,27.000002]
-- 					thisData.bnDoftX = false
-- 					thisData.bnDoftY = false
-- 					thisData.bnDoftZ = false
-- 					thisData.bnDofrX = false
-- 					thisData.bnDofrY = false
-- 					thisData.bnDofrZ = false
-- 					thisData.bnDofsX = false
-- 					thisData.bnDofsY = false
-- 					thisData.bnDofsZ = false
-- 					thisData.bnBoundingBoxMin = [-0.292573,-0.292573,-0.292573]
-- 					thisData.bnBoundingBoxMax = [0.292573,0.292573,0.292573]
-- 					thisData.bnShowLinks = false
-- 					thisData.bnShowLinksOnly = false
-- 					thisData.bnSourcePos = [0.000000,0.000000,0.000000]
-- 					thisData.bnSourceRot = [0.000000,-0.000000,0.000000]
-- 					thisData.bnSourceScl = [1.000000,1.000000,1.000000]
-- 					
-- 					thisData.bnPosX = 0.0
-- 					thisData.bnPosY = 0.0 
-- 					thisData.bnPosZ = 0.0
-- 					thisData.bnEulerX = 0.0
-- 					thisData.bnEulerY = 0.0
-- 					thisData.bnEulerZ = 0.0
-- 					thisData.bnScaleX = 1.0
-- 					thisData.bnScaleY = 1.0
-- 					thisData.bnScaleZ = 1.0		

-- 					thisData.bnTransform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
-- 					thisData.bnWorldSpaceTransform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
-- 					
-- 					thisData.bnFriendlyTransform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
-- 					
-- 		-- 			format ("skelFileTransform    : "+(thisData.bnTransform as string)+" (transform from skel file)\n")
-- 		-- 			FORMAT ("ParentTrans          : "+((matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0]) as string)+" (transform of nodes parent in world space)\n")

-- 		-- 			format ("SourceTransform      : "+((matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0]) as string)+" (nodes transform in world space from original skeletal object)\n")
-- 		-- 			format ("Xform wilsonTransform: "+((matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0]) as string)+"  (transform derived mathematically from skel file and parent (should match SourceTransform))\n")
-- 								
-- 					append boneArrayData thisData
-- 					--format ("Fake Dummy01 data generated\n")
-- 				)
-- 				else --mover
-- 				(
-- 					--we get the mover position by finding the transforms of the first bone in the skel file as mover and skel root are always coincident
-- 					thisData.bnGuid = "A9EAD6E2-4E90-45D1-815F-4C1D203568CE"
-- 					thisData.bnId = 49732
-- 					thisData.bnName = "mover"
-- 					thisData.bnClass = "Editable_Poly"
-- 					thisData.bnSuperClass = "GeometryClass"
-- 					thisData.bnParent = "Dummy01"
-- 					thisData.bnObType = "mover" 
-- 					thisData.bnColor = [87.000000,225.000015,87.000000]
-- 					thisData.bnDoftX = false
-- 					thisData.bnDoftY = false 
-- 					thisData.bnDoftZ = false
-- 					thisData.bnDofrX = false
-- 					thisData.bnDofrY = false
-- 					thisData.bnDofrZ = false
-- 					thisData.bnDofsX = false
-- 					thisData.bnDofsY = false
-- 					thisData.bnDofsZ = false
-- 					thisData.bnShowLinks = false
-- 					thisData.bnShowLinksOnly = false

-- 					thisData.bnSourcePos = [0.000000,0.000000,1.000000]
-- 					thisData.bnSourceRot = [0.000000,-0.000000,0.000000]
-- 					thisData.bnSourceScl = [1.000000,1.000000,1.000000]		
-- 					
-- 	-- 				local skelRootGuid = (SkeletonBoneList_GetBoneGuidByIndex 0)
-- 					local skelRootGuid = Skeleton_GetRootGuid()
-- 					--format ("skelRootGuid: "+(skelRootGuid as string)+"\n")

-- 					local skelRootTransform = Skeleton_GetTransformByGuid skelRootGuid
-- 					
-- 					local skelFileTrans = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
-- 					
-- 					parentTrans = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,1])
-- 					
-- 					local friendlyTransform = RSTA_createFriendlyTransform skelFileTrans parentTrans
-- 					
-- 					--format ("friendlyTransform for mover: "+(friendlyTransform as string)+"\n")
-- 					
-- 					thisData.bnPosX = friendlyTransform[4][1] 
-- 					thisData.bnPosY = friendlyTransform[4][2]
-- 					thisData.bnPosZ = friendlyTransform[4][3]
-- 					
-- 					local nodeRot = friendlyTransform.rotation as eulerAngles
-- 					
-- 					thisData.bnEulerX = nodeRot.X_Rotation
-- 					thisData.bnEulerY = nodeRot.Y_Rotation
-- 					thisData.bnEulerZ = nodeRot.Z_Rotation			

-- 					local nodeScale = friendlyTransform.scale
-- 					
-- 					thisData.bnScaleX = nodeScale[1]
-- 					thisData.bnScaleY = nodeScale[2]
-- 					thisData.bnScaleZ = nodeScale[3]		
-- 					
-- 					
-- 					
-- 		-- 			thisData.bnTransform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,1])
-- 					thisData.bnTransform = objTrans
-- 					thisData.bnWorldSpaceTransform = friendlyTransform
-- 					
-- 					thisData.bnFriendlyTransform = friendlyTransform
-- 					
-- 		-- 			format ("skelFileTransform    : "+(skelFileTrans as string)+" (transform from skel file)\n")
-- 		-- 			FORMAT ("ParentTrans          : "+(parentTrans as string)+" (transform of nodes parent in world space)\n")

-- 		-- 			format ("SourceTransform      : "+(((matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,1])) as string)+" (nodes transform in world space from original skeletal object)\n")
-- 		-- 			format ("Xform wilsonTransform: "+((friendlyTransform) as string)+"  (transform derived mathematically from skel file and parent (should match SourceTransform))\n")

-- 					append boneArrayData thisData
-- 					format ("Fake mover data generated\n")
-- 					
-- 		-- 			format "==============================================================================\n"
-- 				)
-- 			)		
-- 			
-- 			for ind = 1 to boneHierarchy.count do 
-- 			(
-- 				local thisData = boneCreationData()
-- 				--(parentNode, childNode, parentGuid, childGuid, parentFatIndex, childFatIndex)
-- 				local bh = boneHierarchy[ind]
-- 				
-- 				--format ("ind("+(ind as string)+"): "+(bh as string)+"\n")
-- 				local thisBoneName = bh.childNode
-- 				thisData.bnName = thisBoneName 
-- 				local bone_Guid = bh.childGuid	
-- 				thisData.bnId = (bone_Guid as string)
-- 				--format ("\n\nBone name: "+thisData.bnName+" ~ bone guid: "+((bone_Guid as string))+" boneIndex: "+(boneIndex as string)+"\n")

-- 				local boneIndex = bh.childFatIndex
-- 				local noChildren = Skeleton_GetNumberOfChildrenByGuid (bone_Guid)
-- 				--local noChildren = Skeleton_GetNumberOfChildrenByGuid "3e5ba82d-e673-43bd-bc84-9dc86a3c0e0f"
-- 				if noChildren == undefined do (noChildren = 0)
-- 				--format ("noChildren: "+(noChildren as string)+"\n")
-- 				
-- 				local propNameArray = getPropNames thisData
-- 				--first we'll get the transform data from the skel file
-- 				local guidChild = #()
-- 				
-- 				if noChildren > 0 do
-- 				(
-- 					for ch = 1 to (noChildren - 1) do 
-- 					(
-- 						childNode = Skeleton_GetChildGuid bone_Guid ch
-- 						
-- 						append guidChild childNode
-- 					)
-- 				)
-- 				thisData.bnChildren = guidChild

-- 				local nodeTransDof = Skeleton_GetDOFTranslationByGuid bone_Guid
-- 				
-- 				--format ("nodeTransDof: "+(nodeTransDof as string)+"\n")
-- 				
-- 				if nodeTransDof == false then
-- 				(
-- 					thisData.bnDoftX = false
-- 					thisData.bnDoftY = false
-- 					thisData.bnDoftZ = false	
-- 				)
-- 				else
-- 				(
-- 					thisData.bnDoftX = true
-- 					thisData.bnDoftY = true
-- 					thisData.bnDoftZ = true
-- 				)
-- 				local nodeRotDof = Skeleton_GetDOFRotationByGuid bone_Guid		
-- 				
-- 				if nodeRotDof == false then
-- 				(
-- 					thisData.bnDofrX = false
-- 					thisData.bnDofrY = false
-- 					thisData.bnDofrZ = false	
-- 				)
-- 				else
-- 				(
-- 					thisData.bnDofrX = true
-- 					thisData.bnDofrY = true
-- 					thisData.bnDofrZ = true			
-- 				)
-- 				
-- 				local nodeScaleDof = Skeleton_GetDOFScaleByGuid bone_Guid

-- 				if nodeScaleDof == false then
-- 				(
-- 					thisData.bnDofsX = false
-- 					thisData.bnDofsY = false
-- 					thisData.bnDofsZ = false		
-- 				)
-- 				else
-- 				(
-- 					thisData.bnDofsX = true
-- 					thisData.bnDofsY = true
-- 					thisData.bnDofsZ = true			
-- 				)
-- 				
-- 				--now we'll get all the fat data
-- 	-- 			local indexToUse = SkeletonAttributes_GetBoneIndexByName thisBoneName
-- 	-- 			local indexToUse = SkeletonAttributes_GetBoneIndexByName thisBoneName
-- 	-- 			
-- 				local indexToUse = bh.childFatIndex
-- 				--format ("indexToUse: "+(indexToUse as string)+" : "+((classof indexToUse) as string)+"\n")
-- 				if indexToUse == undefined then
-- 				(
-- 					format ("Couldn't find indexToUse via bone name "+thisBoneName+" via "+(bh as string)+"\n")
-- 				)
-- 							
-- 				local attrCountFromFile = SkeletonAttributes_GetNumAttributesOnBone indexToUse
-- 				--format ("attrCountFromFile: "+(attrCountFromFile as string)+" : "+((classof attrCountFromFile) as string)+"\n")
-- 				
-- 	-- 			local attrCountFromFile = SkeletonAttributes_GetNumAttributesOnBone indexToUse
-- 				local parentNode = undefined
-- 				--format ("attrCountFromFile: "+(attrCountFromFile as string)+" thisBoneName: "+(thisBoneName as string)+"\n")
-- 				for attrIndex = 0 to (attrCountFromFile) do
-- 				(
-- 					local attrName = SkeletonAttributes_GetAttributeNameByIndex boneIndex attrIndex --this will get the names such as boneWidth
-- 					
-- 					if attrName != undefined do 
-- 					(
-- 						--format ("AttrName: "+attrName+"\n")
-- 						local customProps = #(
-- 							#("boneWidth", #bnWidth),
-- 							#("boneHeight", #bnHeight),
-- 							#("boneTaper", #bnTaper),
-- 							#("boneLength", #bnLength),
-- 							#("boneSideFins", #bnSidefins),
-- 							#("boneSideFinSize", #bnSidefinssize),
-- 							#("boneSideFinStartTaper", #bnSidefinsstarttaper),
-- 							#("boneSideFinEndTaper", #bnSidefinsendtaper),
-- 							#("boneFrontFin", #bnFrontfin),
-- 							#("boneFrontFinSize", #bnFrontfinsize),
-- 							#("boneFrontFinStartTaper", #bnFrontfinstarttaper),
-- 							#("boneFrontFinEndTaper", #bnFrontfinendtaper),
-- 							#("boneBackFin", #bnBackfin),
-- 							#("boneBackFinSize", #bnBackfinsize),
-- 							#("boneBackFinStartTaper", #bnBackfinstarttaper),
-- 							#("boneBackFinEndTaper", #bnBackfinendtaper),
-- 							#("boneGenmap", #bnGenmap)
-- 						)
-- 						
-- 						local attrNameTmp = attrName
-- 												
-- 						--this allows us to map the attrName style names located in the first index in customProps to the struct style naming stored in index 2
-- 						for cP = 1 to customProps.count do 
-- 						(
-- 							thisProp = customProps[cP]
-- 							if thisProp[1] == attrName then
-- 							(
-- 								attrNameTmp = (substring (thisProp[2] as string) 3 -1)
-- 							)
-- 						)	
-- 						
-- 						for pn = 1 to propNameArray.count do --propNameArray contains the struct names such as bnWidth
-- 						(
-- 							local propName = propNameArray[pn]
-- 							
-- 							if toLower(substring (propName as string) 3 -1) == toLower(attrNameTmp as string) then 
-- 							(									
-- 								local pValue = SkeletonAttributes_GetAttributeValueByName boneIndex attrName
-- 								--format ("attrName "+(attrName as string)+" pValue:"+(pValue as string)+"\n")								
-- 								
-- 								if (toLower(substring (propName as string) 3 -1)) == "parent" do
-- 								(
-- 									parentNode = pValue
-- 	-- 								format ("parentNode: "+(parentNode as string)+" for "+(thisBoneName)+" boneIndex:"+(boneIndex as string)+" attrName:"+(attrName as string)+"\n")
-- 								)
-- 								
-- 								if pValue != undefined do
-- 								(
-- 									setProperty thisData propname pValue
-- 								)
-- 							)
-- 							else
-- 							(
-- 							)
-- 						)
-- 					)
-- 				)
-- 				
-- 				--have to do the transforms as last step so we can find the parent node

-- 				local objTransform = Skeleton_GetTransformByGuid bone_Guid
-- 				
-- 				if objTransform == undefined do 
-- 				(
-- 					--see if we can get it from the fatProperty file
-- 					objTransform = SkeletonAttributes_GetAttributeValueByName boneIndex "SourceTransform"
-- 					
-- 					--format ("Parsed "+thisBoneName+" SourceTransform from fatData file.\n")
-- 				)
-- 				
-- 				
-- 				thisData.bnTransform = objTransform
-- 				
-- 				--NOW WE NEED TO CONVERT THIS XML TRANSFORM IUNTO A MAX FRIENDLY ONE
-- 				--TO CONVERT THE TRANSFORM IN THE XML INTO A MAX FRIENDLY ONE
-- 				-- WE TAKE THE TRANSFORM FROM THE SKEL XML
-- 				--THEN GET THE TRANSFORM OF THE NODES PARENT IN WORLD SPACE FROM THE SCENE -- cannot do this directly so need to figure it out and store as we go through and store in a property
-- 				--THEN WE MULTIPLY THE XML TRANSFORM BY THE PARENT TRANSFORM
-- 				
-- 				local parentTransform = undefined

-- 				local parentTrans = undefined
-- 				
-- 				for i = 1 to boneArrayData.count do 
-- 				(
-- 					if boneArrayData[i].bnName == parentNode do 
-- 					(
-- 						--format ("using "+(parentNode as string)+" transform as parentTrans\n")
-- 						parentTrans = boneArrayData[i].bnWorldSpaceTransform
-- 					)
-- 				)
-- 				
-- 				if parentTrans == undefined do 
-- 				(
-- 					--format "parentTrans undefined setting to world zero...\n"
-- 					--break()
-- 					parentTrans = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0]) --a zero world space transform - may need to turn this into a friendly transform.
-- 				)
-- 				
-- 				
-- 				local wilsonTransform = RSTA_createFriendlyTransform objTransform parentTrans

-- 				local nodeRot = wilsonTransform.rotation as eulerAngles
-- 									
-- 				thisData.bnFriendlyTransform = wilsonTransform
-- 				
-- 				local nodeScale = wilsonTransform.scale		
-- 				
-- 				local useMathematicalTransform = true
-- 				
-- 				if useMathematicalTransform != true then --use the positions from the attr file
-- 				(		
-- 					thisData.bnPosX = thisData.bnSourcePos[1]
-- 					thisData.bnPosY = thisData.bnSourcePos[2]
-- 					thisData.bnPosZ = thisData.bnSourcePos[3]
-- 					
-- 					thisData.bnEulerX = thisData.bnSourceRot[1]
-- 					thisData.bnEulerY = thisData.bnSourceRot[2]
-- 					thisData.bnEulerZ = thisData.bnSourceRot[3]
-- 							
-- 					thisData.bnScaleX = thisData.bnSourceScl[1]
-- 					thisData.bnScaleY = thisData.bnSourceScl[2]
-- 					thisData.bnScaleZ = thisData.bnSourceScl[3]		

-- 					--format (thisData.bnName+"\n"+"Friendly Pos: "+(thisData.bnSourcePos as string)+"\n"+"Friendly Rot: "+(thisData.bnSourceRot as string)+"\n"+"Friendly Scale: "+(thisData.bnSourceScl as string)+"\n")
-- 				)
-- 				else -- use the transform from the skel file via some maths
-- 				(
-- 					thisData.bnPosX = wilsonTransform[4][1]
-- 					thisData.bnPosY = wilsonTransform[4][2]
-- 					thisData.bnPosZ = wilsonTransform[4][3]
-- 					
-- 					thisData.bnEulerX = radToDeg(nodeRot.X_Rotation)
-- 					thisData.bnEulerY = radToDeg(nodeRot.Y_Rotation)
-- 					thisData.bnEulerZ = radToDeg(nodeRot.Z_Rotation)
-- 							
-- 					thisData.bnScaleX = nodeScale[1]
-- 					thisData.bnScaleY = nodeScale[2]
-- 					thisData.bnScaleZ = nodeScale[3]
-- 				)
-- 			
-- 				thisData.bnWorldSpaceTransform = wilsonTransform
-- 				append boneArrayData thisData
-- 				
-- 			)
-- 			
-- 		)
-- 		else
-- 		(
-- 			format ("The .fatProperty file "+(fatPropFileName as string)+" could not be found. We cannot continue.\n")
-- 		)
-- 		
-- 		SkeletonAttributes_Reset()
-- 		
-- 		return boneArrayData 
-- 	)

fn rsta_buildHierarchyByGuidFromSkelFile_MrSkel fromNodeGuid boneHierarchy fatPropFileName = 
(
	struct hierData (parentNode, parentGuid, childNode, childGuid, parentFatIndex, childFatIndex)
	
	local fromNodeName = Skeleton_GetBoneNameByGuid fromNodeGuid
	
	local noKids = Skeleton_GetNumberOfChildrenByGuid fromNodeGuid
		
	local noOfAttrs = SkeletonAttributes_GetNumBones()
	
	if noKids != undefined do 
	(
		if noKids > 0 then
		(
			for k = 1 to noKids do 
			(
				local kidGuid = Skeleton_GetChildGuid fromNodeGuid (k - 1)
				local kidName = Skeleton_GetBoneNameByGuid kidGuid
				local parentFatIndex = undefined
				local childFatIndex = undefined
				
				for nIndex = 0 to noOfAttrs do 
				(
					thisBone = SkeletonAttributes_GetBoneNameByIndex nIndex
					if thisBone == fromNodeName do
					(
						parentFatIndex = nIndex
					)
					
					if thisBone == kidName do
					(
						childFatIndex = nIndex
					)
				)
									
				local thisData = hierData()
				
				thisData.parentNode = fromNodeName
				thisData.childNode = kidName
				thisData.parentGuid = fromNodeGuid
				thisData.childGuid = kidGuid
				thisData.parentFatIndex = parentFatIndex
				thisData.childFatIndex = childFatIndex
				
				append boneHierarchy thisData
				
				boneHierarchy = rsta_buildHierarchyByGuidFromSkelFile_MrSkel kidGuid boneHierarchy fatPropFileName
			)
		)
	)

	return boneHierarchy
)	

fn RSTA_parseFatSkeletonXML skelFile fatPropFile: = 
(	
	local fatPropFileName = undefined
	if fatPropFile != unsupplied then
	(
		fatPropFileName = fatPropFile
	)	
	else
	(
		local fnPath = getFilenamePath skelFile
		local xmlfn1 = getfilenameFile skelFile
		format ("xmlfn1: "+(xmlfn1 as string)+"\n")
		xmlfn = filterstring xmlfn1 "."
		xmlfn = xmlfn[1]
-- 		xmlfn = filenameFromPath xmlfn1 --fucking multiple extensions!
		format ("xmlfn: "+(xmlfn as string)+"\n")
		fatPropFileName = (fnPath+xmlFn+".fatProperty")	
	)
	
	local fatPropExists = doesFileExist fatPropFileName
	
	gRsPerforce.sync skelFile silent:true 
	gRsPerforce.sync fatPropFileName silent:true 
	local boneArrayData = #()
	
	struct boneCreationData (bnGuid, bnId, bnName, bnClass, bnSuperClass, bnParent, bnChildren, bnObType, bnPosX, bnPosY, bnPosZ, bnEulerX, bnEulerY, bnEulerZ, bnScaleX, bnScaleY, bnScaleZ, bnWidth, bnHeight, bnTaper, bnLength, bnSidefins, bnSidefinssize, bnSidefinsstarttaper, bnSidefinsendtaper, bnFrontfin, bnFrontfinsize, bnFrontfinstarttaper, bnFrontfinendtaper, bnBackfin, bnBackfinsize, bnBackfinstarttaper, bnBackfinendtaper, bnGenmap, bnBoxSize, bnColor, bnSize, bnCenterMarker, bnAxisTripod, bnCross, bnBox, bnConstantScreenSize, bnDrawOnTop, bnDoftX, bnDoftY, bnDoftZ, bnDofrX, bnDofrY, bnDofrZ, bnDofsX, bnDofsY, bnDofsZ, bnBoundingBoxMin, bnBoundingBoxMax, bnShowLinks, bnShowLinksOnly, bnUdp, bnJsType, bnSourcePos,bnSourceRot,bnSourceScl, bnTransform, bnSourceTransform, bnWorldSpaceTransform, bnFriendlyTransform)
	
	if fatPropExists == true then
	(			
		format ("Attempting to load attributes from "+fatPropFileName+"\n")
		SkeletonAttributes_Load fatPropFileName
		format ("Attributes loaded sucessfully.\n")
			
		Skeleton_Load skelFile
		
		local skelRootGuid = Skeleton_GetRootGuid()		
		local boneHierarchy = #()
		--need to manually make the first entry
		local thisNode = Skeleton_GetBoneNameByGuid skelRootGuid
		
		format ("thisNode "+thisNode+"\n")		
		struct hierData (parentNode, parentGuid, childNode, childGuid, parentFatIndex, childFatIndex)
		local tmpData = hierData()
		tmpData.parentNode = undefined
		tmpData.childNode = thisNode
		tmpData.parentGuid = undefined
		tmpData.childGuid = skelRootGuid
		SkeletonAttributes_Load fatPropFileName
		
		local noOfAttrs = SkeletonAttributes_GetNumBones()
		for nIndex = 0 to noOfAttrs do 
		(
			thisBone = SkeletonAttributes_GetBoneNameByIndex nIndex
			if thisBone == thisNode do
			(
				tmpData.childFatIndex = nIndex
			)
		)		
		tmpData.parentFatIndex = undefined
		append boneHierarchy tmpData

		boneHierarchy = rsta_buildHierarchyByGuidFromSkelFile_MrSkel skelRootGuid boneHierarchy fatPropFileName
				
		--now once the hierarchy is cpomplete we can then start the work!
				
		--first off because the skel file etc doesnt store the dummy or mover we need to construct the data for these to get around it
		hierarchyBaseObjects = #(
			"Dummy01",
			"mover"
			)
		
		for hBo = 1 to hierarchyBaseObjects.count do 
		(					
			local thisData = boneCreationData()
			
			if hBo == 1 then --Dummy01
			(
				thisData.bnGuid = "02E3B614-9168-490A-AF42-CCE90FE20585"
				thisData.bnId = 9361
				thisData.bnName = "Dummy01"
				thisData.bnClass = "Dummy"
				thisData.bnSuperClass = false
				thisData.bnParent = "undefined"
				thisData.bnObType = Dummy 
				thisData.bnBoxSize = [0.585146,0.585146,0.585146]
				thisData.bnColor = [27.000002,177.000000,27.000002]
				thisData.bnDoftX = false
				thisData.bnDoftY = false
				thisData.bnDoftZ = false
				thisData.bnDofrX = false
				thisData.bnDofrY = false
				thisData.bnDofrZ = false
				thisData.bnDofsX = false
				thisData.bnDofsY = false
				thisData.bnDofsZ = false
				thisData.bnBoundingBoxMin = [-0.292573,-0.292573,-0.292573]
				thisData.bnBoundingBoxMax = [0.292573,0.292573,0.292573]
				thisData.bnShowLinks = false
				thisData.bnShowLinksOnly = false
				thisData.bnSourcePos = [0.000000,0.000000,0.000000]
				thisData.bnSourceRot = [0.000000,-0.000000,0.000000]
				thisData.bnSourceScl = [1.000000,1.000000,1.000000]
				
				thisData.bnPosX = 0.0
				thisData.bnPosY = 0.0 
				thisData.bnPosZ = 0.0
				thisData.bnEulerX = 0.0
				thisData.bnEulerY = 0.0
				thisData.bnEulerZ = 0.0
				thisData.bnScaleX = 1.0
				thisData.bnScaleY = 1.0
				thisData.bnScaleZ = 1.0		

				thisData.bnChildren = #("mover")

				thisData.bnTransform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
				thisData.bnWorldSpaceTransform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
				
				thisData.bnFriendlyTransform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
				
	-- 			format ("skelFileTransform    : "+(thisData.bnTransform as string)+" (transform from skel file)\n")
	-- 			FORMAT ("ParentTrans          : "+((matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0]) as string)+" (transform of nodes parent in world space)\n")

	-- 			format ("SourceTransform      : "+((matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0]) as string)+" (nodes transform in world space from original skeletal object)\n")
	-- 			format ("Xform wilsonTransform: "+((matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0]) as string)+"  (transform derived mathematically from skel file and parent (should match SourceTransform))\n")
							
				append boneArrayData thisData
				--format ("Fake Dummy01 data generated\n")
			)
			else --mover
			(
				--we get the mover position by finding the transforms of the first bone in the skel file as mover and skel root are always coincident
				thisData.bnGuid = "A9EAD6E2-4E90-45D1-815F-4C1D203568CE"
				thisData.bnId = 49732
				thisData.bnName = "mover"
				thisData.bnClass = "Editable_Poly"
				thisData.bnSuperClass = "GeometryClass"
				thisData.bnParent = "Dummy01"
				thisData.bnChildren = #("SKEL_Root")
				thisData.bnObType = "mover" 
				thisData.bnColor = [87.000000,225.000015,87.000000]
				thisData.bnDoftX = false
				thisData.bnDoftY = false 
				thisData.bnDoftZ = false
				thisData.bnDofrX = false
				thisData.bnDofrY = false
				thisData.bnDofrZ = false
				thisData.bnDofsX = false
				thisData.bnDofsY = false
				thisData.bnDofsZ = false
				thisData.bnShowLinks = false
				thisData.bnShowLinksOnly = false

				thisData.bnSourcePos = [0.000000,0.000000,1.000000]
				thisData.bnSourceRot = [0.000000,-0.000000,0.000000]
				thisData.bnSourceScl = [1.000000,1.000000,1.000000]		
				
-- 				local skelRootGuid = (SkeletonBoneList_GetBoneGuidByIndex 0)
				local skelRootGuid = Skeleton_GetRootGuid()
				--format ("skelRootGuid: "+(skelRootGuid as string)+"\n")

				local skelRootTransform = Skeleton_GetTransformByGuid skelRootGuid
				
				local skelFileTrans = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0])
				
				parentTrans = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,1])
				
				local friendlyTransform = RSTA_createFriendlyTransform skelFileTrans parentTrans
				
				--format ("friendlyTransform for mover: "+(friendlyTransform as string)+"\n")
				
				thisData.bnPosX = friendlyTransform[4][1] 
				thisData.bnPosY = friendlyTransform[4][2]
				thisData.bnPosZ = friendlyTransform[4][3]
				
				local nodeRot = friendlyTransform.rotation as eulerAngles
				
				thisData.bnEulerX = nodeRot.X_Rotation
				thisData.bnEulerY = nodeRot.Y_Rotation
				thisData.bnEulerZ = nodeRot.Z_Rotation			

				local nodeScale = friendlyTransform.scale
				
				thisData.bnScaleX = nodeScale[1]
				thisData.bnScaleY = nodeScale[2]
				thisData.bnScaleZ = nodeScale[3]		
				
				
				
	-- 			thisData.bnTransform = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,1])
				thisData.bnTransform = objTrans
				thisData.bnWorldSpaceTransform = friendlyTransform
				
				thisData.bnFriendlyTransform = friendlyTransform
				
	-- 			format ("skelFileTransform    : "+(skelFileTrans as string)+" (transform from skel file)\n")
	-- 			FORMAT ("ParentTrans          : "+(parentTrans as string)+" (transform of nodes parent in world space)\n")

	-- 			format ("SourceTransform      : "+(((matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,1])) as string)+" (nodes transform in world space from original skeletal object)\n")
	-- 			format ("Xform wilsonTransform: "+((friendlyTransform) as string)+"  (transform derived mathematically from skel file and parent (should match SourceTransform))\n")

				append boneArrayData thisData
				format ("Fake mover data generated\n")
				
	-- 			format "==============================================================================\n"
			)
		)		
		
		for ind = 1 to boneHierarchy.count do 
		(
			local thisData = boneCreationData()
			--(parentNode, childNode, parentGuid, childGuid, parentFatIndex, childFatIndex)
			local bh = boneHierarchy[ind]
			
			--format ("ind("+(ind as string)+"): "+(bh as string)+"\n")
			local thisBoneName = bh.childNode
			thisData.bnName = thisBoneName 
			local bone_Guid = bh.childGuid	
			thisData.bnId = (bone_Guid as string)
			--format ("\n\nBone name: "+thisData.bnName+" ~ bone guid: "+((bone_Guid as string))+" boneIndex: "+(boneIndex as string)+"\n")

			local boneIndex = bh.childFatIndex
			local noChildren = Skeleton_GetNumberOfChildrenByGuid (bone_Guid)
			--local noChildren = Skeleton_GetNumberOfChildrenByGuid "3e5ba82d-e673-43bd-bc84-9dc86a3c0e0f"
			if noChildren == undefined do (noChildren = 0)
			--format ("noChildren: "+(noChildren as string)+"\n")
			
			local propNameArray = getPropNames thisData
			--first we'll get the transform data from the skel file
			local guidChild = #()
			
			if noChildren > 0 do
			(
				for ch = 1 to (noChildren - 1) do 
				(
					childNode = Skeleton_GetChildGuid bone_Guid ch
					
					append guidChild childNode
				)
			)
			thisData.bnChildren = guidChild

			local nodeTransDof = Skeleton_GetDOFTranslationByGuid bone_Guid
			
			--format ("nodeTransDof: "+(nodeTransDof as string)+"\n")
			
			if nodeTransDof == false then
			(
				thisData.bnDoftX = false
				thisData.bnDoftY = false
				thisData.bnDoftZ = false	
			)
			else
			(
				thisData.bnDoftX = true
				thisData.bnDoftY = true
				thisData.bnDoftZ = true
			)
			local nodeRotDof = Skeleton_GetDOFRotationByGuid bone_Guid		
			
			if nodeRotDof == false then
			(
				thisData.bnDofrX = false
				thisData.bnDofrY = false
				thisData.bnDofrZ = false	
			)
			else
			(
				thisData.bnDofrX = true
				thisData.bnDofrY = true
				thisData.bnDofrZ = true			
			)
			
			local nodeScaleDof = Skeleton_GetDOFScaleByGuid bone_Guid

			if nodeScaleDof == false then
			(
				thisData.bnDofsX = false
				thisData.bnDofsY = false
				thisData.bnDofsZ = false		
			)
			else
			(
				thisData.bnDofsX = true
				thisData.bnDofsY = true
				thisData.bnDofsZ = true			
			)
			
			--now we'll get all the fat data
-- 			local indexToUse = SkeletonAttributes_GetBoneIndexByName thisBoneName
-- 			local indexToUse = SkeletonAttributes_GetBoneIndexByName thisBoneName
-- 			
			local indexToUse = bh.childFatIndex
			--format ("indexToUse: "+(indexToUse as string)+" : "+((classof indexToUse) as string)+"\n")
			if indexToUse == undefined then
			(
				format ("Couldn't find indexToUse via bone name "+thisBoneName+" via "+(bh as string)+"\n")
			)
						
			local attrCountFromFile = SkeletonAttributes_GetNumAttributesOnBone indexToUse
			--format ("attrCountFromFile: "+(attrCountFromFile as string)+" : "+((classof attrCountFromFile) as string)+"\n")
			
-- 			local attrCountFromFile = SkeletonAttributes_GetNumAttributesOnBone indexToUse
			local parentNode = undefined
			--format ("attrCountFromFile: "+(attrCountFromFile as string)+" thisBoneName: "+(thisBoneName as string)+"\n")
			for attrIndex = 0 to (attrCountFromFile) do
			(
				local attrName = SkeletonAttributes_GetAttributeNameByIndex boneIndex attrIndex --this will get the names such as boneWidth
				
				if attrName != undefined do 
				(
					--format ("AttrName: "+attrName+"\n")
					local customProps = #(
						#("boneWidth", #bnWidth),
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
						#("boneGenmap", #bnGenmap)
					)
					
					local attrNameTmp = attrName
											
					--this allows us to map the attrName style names located in the first index in customProps to the struct style naming stored in index 2
					for cP = 1 to customProps.count do 
					(
						thisProp = customProps[cP]
						if thisProp[1] == attrName then
						(
							attrNameTmp = (substring (thisProp[2] as string) 3 -1)
						)
					)	
					
					for pn = 1 to propNameArray.count do --propNameArray contains the struct names such as bnWidth
					(
						local propName = propNameArray[pn]
						
						if toLower(substring (propName as string) 3 -1) == toLower(attrNameTmp as string) then 
						(									
							local pValue = SkeletonAttributes_GetAttributeValueByName boneIndex attrName
							--format ("attrName "+(attrName as string)+" pValue:"+(pValue as string)+"\n")								
							
							if (toLower(substring (propName as string) 3 -1)) == "parent" do
							(
								parentNode = pValue
-- 								format ("parentNode: "+(parentNode as string)+" for "+(thisBoneName)+" boneIndex:"+(boneIndex as string)+" attrName:"+(attrName as string)+"\n")
							)
							
							local fnd = findstring (propName as string) "SourceTransform"
							
-- 							if fnd != undefined do 
-- 							(
-- 								format (thisBoneName+" sourceTransform: "+(pValue as string)+" for property "+(propName as string)+"\n")
-- 							)
							
							if pValue != undefined do
							(
								setProperty thisData propname pValue
							)
						)
						else
						(
						)
					)
				)
			)
			
			--have to do the transforms as last step so we can find the parent node

			local objTransform = Skeleton_GetTransformByGuid bone_Guid
			
			if objTransform == undefined do 
			(
				--see if we can get it from the fatProperty file
				objTransform = SkeletonAttributes_GetAttributeValueByName boneIndex "SourceTransform"
				
				--format ("Parsed "+thisBoneName+" SourceTransform from fatData file.\n")
			)
			
			
			thisData.bnTransform = objTransform
			
			--NOW WE NEED TO CONVERT THIS XML TRANSFORM IUNTO A MAX FRIENDLY ONE
			--TO CONVERT THE TRANSFORM IN THE XML INTO A MAX FRIENDLY ONE
			-- WE TAKE THE TRANSFORM FROM THE SKEL XML
			--THEN GET THE TRANSFORM OF THE NODES PARENT IN WORLD SPACE FROM THE SCENE -- cannot do this directly so need to figure it out and store as we go through and store in a property
			--THEN WE MULTIPLY THE XML TRANSFORM BY THE PARENT TRANSFORM
			
			local parentTransform = undefined

			local parentTrans = undefined
			
			for i = 1 to boneArrayData.count do 
			(
				if boneArrayData[i].bnName == parentNode do 
				(
					--format ("using "+(parentNode as string)+" transform as parentTrans\n")
					parentTrans = boneArrayData[i].bnWorldSpaceTransform
				)
			)
			
			if parentTrans == undefined do 
			(
				--format "parentTrans undefined setting to world zero...\n"
				--break()
				parentTrans = (matrix3 [1,0,0] [0,1,0] [0,0,1] [0,0,0]) --a zero world space transform - may need to turn this into a friendly transform.
			)
			
			
			local wilsonTransform = RSTA_createFriendlyTransform objTransform parentTrans

			local nodeRot = wilsonTransform.rotation as eulerAngles
								
			thisData.bnFriendlyTransform = wilsonTransform
			
			local nodeScale = wilsonTransform.scale		
			
			local useMathematicalTransform = true
			
			if useMathematicalTransform != true then --use the positions from the attr file
			(		
				thisData.bnPosX = thisData.bnSourcePos[1]
				thisData.bnPosY = thisData.bnSourcePos[2]
				thisData.bnPosZ = thisData.bnSourcePos[3]
				
				thisData.bnEulerX = thisData.bnSourceRot[1]
				thisData.bnEulerY = thisData.bnSourceRot[2]
				thisData.bnEulerZ = thisData.bnSourceRot[3]
						
				thisData.bnScaleX = thisData.bnSourceScl[1]
				thisData.bnScaleY = thisData.bnSourceScl[2]
				thisData.bnScaleZ = thisData.bnSourceScl[3]		

				--format (thisData.bnName+"\n"+"Friendly Pos: "+(thisData.bnSourcePos as string)+"\n"+"Friendly Rot: "+(thisData.bnSourceRot as string)+"\n"+"Friendly Scale: "+(thisData.bnSourceScl as string)+"\n")
			)
			else -- use the transform from the skel file via some maths
			(
				thisData.bnPosX = wilsonTransform[4][1]
				thisData.bnPosY = wilsonTransform[4][2]
				thisData.bnPosZ = wilsonTransform[4][3]
				
				thisData.bnEulerX = radToDeg(nodeRot.X_Rotation)
				thisData.bnEulerY = radToDeg(nodeRot.Y_Rotation)
				thisData.bnEulerZ = radToDeg(nodeRot.Z_Rotation)
						
				thisData.bnScaleX = nodeScale[1]
				thisData.bnScaleY = nodeScale[2]
				thisData.bnScaleZ = nodeScale[3]
			)
		
			thisData.bnWorldSpaceTransform = wilsonTransform
			append boneArrayData thisData
			
		)
		
	)
	else
	(
		format ("The .fatProperty file "+(fatPropFileName as string)+" could not be found. We cannot continue.\n")
	)
	
	SkeletonAttributes_Reset()
	
	return boneArrayData 
)




fn RSTA_populateFatDataStruct boneArray = 
(
	
	boneArrayData = #()
-- 	struct boneCreationData (bnGuid, bnId, bnName, bnClass, bnSuperClass, bnPosX, bnPosY, bnPosZ, bnEulerX, bnEulerY, bnEulerZ, bnScaleX, bnScaleY, bnScaleZ, bnParent, bnObType, bnWidth, bnHeight, bnTaper, bnLength, bnSidefins, bnSidefinssize, bnSidefinsstarttaper, bnSidefinsendtaper, bnFrontfin, bnFrontfinsize, bnFrontfinstarttaper, bnFrontfinendtaper, bnBackfin, bnBackfinsize, bnBackfinstarttaper, bnBackfinendtaper, bnGenmap, bnBoxSize, bnColor, bnSize, bnCenterMarker, bnAxisTripod, bnCross, bnBox, bnConstantScreenSize, bnDrawOnTop, bnDoftX, bnDoftY, bnDoftZ, bnDofrX, bnDofrY, bnDofrZ, bnDofsX, bnDofsY, bnDofsZ, bnBoundingBox, bnShowLinks, bnShowLinksOnly, bnChildren)
	struct boneCreationData (bnGuid, bnId, bnName, bnClass, bnSuperClass, bnPosX, bnPosY, bnPosZ, bnEulerX, bnEulerY, bnEulerZ, bnScaleX, bnScaleY, bnScaleZ, bnParent, bnObType, bnWidth, bnHeight, bnTaper, bnLength, bnSidefins, bnSidefinssize, bnSidefinsstarttaper, bnSidefinsendtaper, bnFrontfin, bnFrontfinsize, bnFrontfinstarttaper, bnFrontfinendtaper, bnBackfin, bnBackfinsize, bnBackfinstarttaper, bnBackfinendtaper, bnGenmap, bnBoxSize, bnColor, bnSize, bnCenterMarker, bnAxisTripod, bnCross, bnBox, bnConstantScreenSize, bnDrawOnTop, bnDoftX, bnDoftY, bnDoftZ, bnDofrX, bnDofrY, bnDofrZ, bnDofsX, bnDofsY, bnDofsZ, bnBoundingBox, bnShowLinks, bnShowLinksOnly, bnChildren, bnUdp, bnJsType, bnWorldSpaceTransform)
	
	format ("Parsing "+(boneArray.count as string)+" nodes...\n")
	for boneObject in boneArray do
	(
		thisData = boneCreationData()

-- 		guid = genGuid()
		guid = "undefined"
-- 		guidLength = guid.count
		--need to strip off the {} 
-- 		guid = (substring guid 2 (guidLength - 2))

		thisData.bnGuid = guid

-- 		break() --put break in here as a stop gap cos with the new skel pargen stuff boneId is now a guid not a hash
			
-- 		local boneId = ((atHash16U boneObject.name) as string)
		local boneId = ((atHash16U boneObject.name) as string)
		--the hashes always get a L on the end so we need to strip that off
		local boneIdLength = boneId.count
		local boneId = substring boneId 1 (boneIdLength - 1)
		boneIdLength = undefined 						
		
		thisData.bnId = boneId
		thisData.bnname = (boneObject.name)

		local classStr = undefined
		local superClassStr = undefined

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
		
		if classOf boneObject == Editable_Poly do
		(
			classStr = "Editable_Poly"
			superClassStr = "GeometryClass"							
		)						

		thisData.bnClass = classStr as string
		thisData.bnSuperClass = superClassStr as string

		--THE TRAHSFORM SECTION ALL MAKE USE OF FORMATTED PRINT
		--AS THIS HAS 2 BENEFITS - FIRST IS WE DONT GET SCIENTIFIC NOTATION VALUES
		--SECONDLY WE CAN FORCE THE NUMBER OF DECIMAL PLACE TO OUTPUT VIA THE '.6f'
				
		thisData.bnPosX = (formattedPrint (in coordsys world boneObject.position[1]) format:".6f")
		thisData.bnPosY = (formattedPrint (in coordsys world boneObject.position[2]) format:".6f")
		thisData.bnPosZ = (formattedPrint (in coordsys world boneObject.position[3]) format:".6f")								

		boneRot = (in coordsys world boneObject.rotation as eulerAngles)
		thisData.bnEulerX = (formattedPrint (degToRad(boneRot.x)) format:".6f")
		thisData.bnEulerY = (formattedPrint (degToRad(boneRot.y)) format:".6f")
		thisData.bnEulerZ = (formattedPrint (degToRad(boneRot.z)) format:".6f")

		--THESE ARE APPARENTLY NO LONGER NEEDED SO WE CAN JUST SET TO 0.0
		thisData.bnScaleX = (formattedPrint (in coordsys world boneObject.scale[1]) format:".6f")
		thisData.bnScaleY = (formattedPrint (in coordsys world boneObject.scale[2]) format:".6f")
		thisData.bnScaleZ = (formattedPrint (in coordsys world boneObject.scale[3]) format:".6f")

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

		thisData.bnDoftX = (tfFlagsArray[1] as string)
		thisData.bnDoftY = (tfFlagsArray[2] as string)
		thisData.bnDoftZ = (tfFlagsArray[3] as string)
									
		thisData.bnDofrX = (tfFlagsArray[4] as string)
		thisData.bnDofrY = (tfFlagsArray[5] as string)
		thisData.bnDofrZ = (tfFlagsArray[6] as string)

		thisData.bnDofsX = (tfFlagsArray[7] as string)
		thisData.bnDofsY = (tfFlagsArray[8] as string)
		thisData.bnDofsZ = (tfFlagsArray[9] as string)

		showLinkVal = (boneObject.showLinks)
		thisData.bnShowLinks = (showLinkVal as string)

		showLinksOnlyVal = (boneObject.showLinksOnly)
		thisData.bnShowLinksOnly= (showLinksOnlyVal as string)		
		
		if classof boneObject == BoneGeometry do
		(
			thisData.bnObType = "Bone"									

			thisData.bnWidth = (boneObject.width as string)

			thisData.bnHeight = (boneObject.height as string)

			thisData.bnTaper = (boneObject.taper as string)

			thisData.bnLength = (boneObject.length as string)

			thisData.bnSidefins = (boneObject.sidefins as string)

			thisData.bnSidefinssize = (boneObject.sidefinssize as string)

			thisData.bnSidefinsstarttaper = (boneObject.sidefinsstarttaper as string)

			thisData.bnSidefinsendtaper = (boneObject.sidefinsendtaper as string)

			thisData.bnFrontfin = (boneObject.frontfin as string)

			thisData.bnFrontfinsize = (boneObject.frontfinsize as string)

			thisData.bnFrontfinstarttaper = (boneObject.frontfinstarttaper as string)

			thisData.bnFrontfinendtaper = (boneObject.frontfinendtaper as string)

			thisData.bnBackfin = (boneObject.backfin as string)

			thisData.bnBackfinsize = (boneObject.backfinsize as string)

			thisData.bnBackfinstarttaper = (boneObject.backfinstarttaper as string)

			thisData.bnBackfinendtaper = (boneObject.backfinendtaper as string)

			thisData.bnGenmap = (boneObject.genmap as string)
-- 			boneObjectColor = (boneObject.wirecolor as point3)
-- 			thisData.bnColor = boneObjectColor 				
		)

		if classOf boneObject == Dummy then
		(
			thisData.bnObType = "Dummy"									
			thisData.bnBoxSize = boneObjectSize 					
					
		) --end dummy
		
		if classOf boneObject == Point then
		(
			thisData.bnObType = "Point"									
						
			thisData.bnParent = 

			thisData.bnSize = (boneObject.size as string)

			thisData.bnCenterMarker = (boneObject.centermarker as string)

			thisData.bnAxisTripod = (boneObject.axistripod as string)

			thisData.bnCross = (boneObject.cross as string)
											
			thisData.bnBox = (boneObject.box as string)
											
			thisData.bnConstantScreenSize = (boneObject.constantscreensize as string)

			thisData.bnDrawOnTop = (boneObject.drawontop as string)
		
		)
		
		boneObjectColor = (boneObject.wirecolor as point3)
		thisData.bnColor = boneObjectColor 			
		
		local nodeBBox = nodeGetBoundingBox boneObject (matrix3 1)
		thisData.bnBoundingBox = nodeBBox 
		if boneObject.parent != undefined do 
		(
			bPar = boneObject.parent
			thisData.bnParent = bPar.name	
		)
		local childrenArray = #()
		
		for i in boneObject.children do 
		(
			append childrenArray i.name
		)							
		thisData.bnChildren = childrenArray as string							
		
-- 		format ("appending: "+(thisData as string)+"\n")
		append boneArrayData thisData
	)
	return boneArrayData
)

fn RSTA_exportRigToFatXML boneObjectArray skelFileName boneListFile fatPropFileName structArray useExistingBoneList updateExistingBoneList = 
(
	--SkeletonBoneList_Serialise
	--fatAlias file
	
	--call by:
	--SkeletonBoneList_Serialise root path 

	local skelRootNode = boneObjectArray[1]
	
	format ("skelRootNode set to "+(skelRootNode as string)+"\n")
	
	local boneListName = (RsMakeSafeSlashes boneListFile)
	boneListName = filterString boneListName "."
	boneListName = boneListName[1]
	
	
	--we need to ensure the bonelist goes in the masterlist folder
	
	boneListName = rsMakeSafeSlashes(boneListName)
	
	format ("boneListName made safe to "+(boneListName as string)+"\n")
	
	boneListName = filterstring boneListName "/"
	bnlCount = boneListName.count
	boneListName = boneListName[bnlCount]
	
	if masterBoneListFolder != undefined then
	(
		boneListName = (masterBoneListFolder+boneListName+".boneList")
	)
	else
	(
		masterBoneListFolder = getFilenamePath boneListName
		boneListName = (masterBoneListFolder+boneListName+".boneList")
	)
	
	local useSkelMeta = true

	local skelNameFile = skelFileName
	local skelNameFile = rsMakeSafeSlashes(skelNameFile)
	
	format ("skelNameFile made safe to: "+(skelNameFile as string)+"\n")
	
	skelNameFilt = filterString skelNameFile "/"
	
	local skelNameFiltCount = skelNameFilt.count
	
	snf = filterstring skelNameFilt[skelNameFiltCount] "."
	local skelName = snf[1]
	
	local skelDirectory = (skelNameFilt[1]+"/")
	for i = 2 to (skelNameFiltCOunt - 1) do
	(
		skelDirectory = (skelDirectory+skelNameFilt[i]+"/")
	)
	
	masterBoneListName = undefined
-- 	boneListName = undefined
-- 	'x:/rdr3/assets/metadata/characters/skeleton/masterlists/CS_ThomasDown.bonelist'
	mblPath = "x:/rdr3/assets/metadata/characters/skeleton/masterlists/"
	
	if useExistingBoneList == true  then
	(
-- 		masterBoneListName = getSaveFileName caption:"BoneList File" fileName:masterBoneListFolder types:"BoneList File (*.Bonelist)|*.boneList|All Files (*.*)|*.*|"		
		masterBoneListName = getOpenFileName caption:"BoneList File" fileName:masterBoneListFolder types:"BoneList File (*.Bonelist)|*.boneList|All Files (*.*)|*.*|"		
		local mblFolder = (getFilenamePath masterBoneListName)
		masterBoneListName = (filenameFromPath masterBoneListName)
		masterBoneListName = filterstring masterBoneListName "."
		masterBoneListName = masterBoneListName[1]
		
		boneListName = (mblFolder+masterBoneListName+".boneList")
		format ("Set masterBoneListName to "+(masterBoneListName as string)+"\n")
		
		if mblFolder != mblPath do 
		(
			copyFile (boneListName) (mblPath+masterBoneListName+".boneList")
			format ("copied "+(boneListName as string)+" to "+(mblPath+masterBoneListName+".boneList")+"\n")
		)
	)
	else
	(
		masterBoneListName = (filenameFromPath boneListName)
		masterBoneListName = filterstring masterBoneListName "."
		masterBoneListName = masterBoneListName[1]
					
-- 		local updateBoneListInPerforce = true --need to change this eventually
		
		local updateBoneListInPerforce = chk_updateExistingBoneListVal
		
		if updateBoneListInPerforce == true then 
		(
			local fileName = (masterBoneListFolder+masterBoneListName+".boneList")
			try(
			gRsPerforce.sync fileName silent:true 
			)catch()
			local fileFound = doesFileExist fileName
			
			if fileFound != true do 
			(				
				fileFound = doesFileExist fileName
				
				if fileFound != true do 
				(
					gRsPedExport.ExportBoneList fileName --this simply builds based off the hierarchy below SKEL_Root
					
					RSTA_addEditFileInPerforce fileName
					
					format ("Made "+fileName+"\n")
				)
			)
			
			boneListName = fileName
			
			if masterBoneListFolder != mblPath do 
			(
				copyFile (boneListName) (masterBoneListFolder+masterBoneListName+".boneList")
				
				format ("copied "+(boneListName as string)+" to "+(masterBoneListFolder+masterBoneListName+".boneList")+"\n")
			)			
		)
		else
		(
-- 			local fileName = (masterBoneListFolder+masterBoneListName+".boneList")	
			local fileName = (masterBoneListFolder+masterBoneListName)
			format ("\n\n\n"+"fileName: "+(fileName)+"\n")
			
-- 			
-- 			local fileName = boneListFile
			
			gRsPedExport.ExportBoneList fileName --this simply builds based off the hierarchy below SKEL_Root
			
			if masterBoneListFolder != mblPath do 
			(
-- 				destFileFolder = (mblPath+masterBoneListName+".boneList")
				destFileFolder = boneListFile
				format ("destFileFolder: "+destFileFolder+"\n")
				
				toolsDefaultPath = (mblPath+masterBoneListName+".boneList")
				
				format ("toolsDefaultPath: "+toolsDefaultPath+"\n")
				format ("destFileFolder  : "+destFileFolder+"\n")
				format ("actual file path: "+fileName+"\n")
				
				local fileFound = doesFileExist destFileFolder
				
				if fileFound == true do 
				(
					RSTA_addEditFileInPerforce (destFileFolder)
				)
				
-- 				copyFile (fileName) destFileFolder
				copyFile toolsDefaultPath destFileFolder
				
				format ("copied "+(fileName as string)+" to "+destFileFolder+"\n")
				
				boneListName = destFileFolder
			)						
		)
	)
	
	local sfn = (skelDirectory+skelName+".skel.meta")
	
	if masterBoneListName != undefined then
	(
-- 		sfn = (skelDirectory+skelName+".skel.meta")
		format ("\nOutputting "+(structArray.count as string)+" nodes to "+(sfn as string)+"\n")

-- 		format ("Attempting to save bonelist to "+boneListName+"\n")
-- 		SkeletonBoneList_Serialise skelRootNode boneListName

-- 		format ("Skeleton Bone List Saved to "+boneListName+".\n")					
		
		local specFileName = sysInfo.tempdir + "spec.xml"
		
		--now test if we need to change the updateBoneListInPerforce value based off the updateExistingBoneList checkbox. This is only relevant if we're using an existing bone list.
		if useExistingBoneList == true then
		(
			if updateExistingBoneList == true then
			(
-- 				updateBoneListInPerforce = true
				local updateBoneListInPerforce = chk_updateExistingBoneListVal
				format ("We are going to update the existing bonelist.\n")
				
				format ("Attempting to update exiting bonelist in "+boneListName+"\n")
-- 				SkeletonBoneList_Serialise skelRootNode boneListName				
				local cSel = selection as array
				select skelRootNode
				SkeletonBoneList_Serialise skelRootNode specFileName boneListName
				select cSel
				
				format ("Skeleton Bone List updated in "+boneListName+".\n")					
			)
			else
			(
				updateBoneListInPerforce = false
				format ("We are NOT going to update the existing bonelist.\n")
			)
		)
		else
		(
clearListener()			
			format ("Attempting to save bonelist to "+boneListName+"\n")
-- 			SkeletonBoneList_Serialise skelRootNode boneListName
			local cSel = selection as array
			select skelRootNode
			
			
			format ("Serialising via "+(skelRootNode as string)+"\n")
			format ("specFileName: "+(specFileName)+"\n")
			format ("boneListName: "+(boneListName as string)+"\n")
			
-- 			try(
-- 				deleteFile boneListName
-- 				)catch()
			
			SkeletonBoneList_Serialise skelRootNode specFileName boneListName
			select cSel
			format ("Skeleton Bone List Saved to "+boneListName+"\n\n")								
		)
		
		
-- 		--format ("gRsPedExport.ExportSkeleton useMeta:"+(useSkelMeta as string)+" skelDir:"+(skelDirectory as string)+" skelName:"+(skelName as string)+" masterBoneList:"+(masterBoneListName as string)+" addInP4:"+(updateBoneListInPerforce as string)+"\n")
		
-- 		gRsPedExport.ExportSkeleton useSkelMeta skelDirectory skelName masterBoneListName updateBoneListInPerforce
		
		select skelRootNode
		
		useSkeletonXml = undefined
		pedDir = getFilenamePath boneListFile
		pedName = getFilenameFile boneListFile
		boneList = getFilenameFile boneListFile
		updateBoneList = false
		
		gRsPedExport.ExportSkeleton useSkeletonXml pedDir pedName boneList updateBoneList 
		
		format ("Skeleton Serialised to "+sfn+"\n")
	

-- 		
-- 			
-- 		--fatProperty file
-- 		
		
-- 		for thisData in structArray do
-- 		(
-- 			local ind = findItem structArray thisData

-- 			if (thisData.bnName != "Dummy01") and (thisData.bnName != "mover") then
-- 			(
-- 				local boneIndex = skeletonAttributes_addBone (getNodeByName thisData.bnName)
-- 							
-- 				local boneObject = getNodeByName thisData.bnName
-- 				
-- 				local guid = undefined
-- 				for bInd = 1 to numBones do 
-- 				(
-- 					local bNameByInd = SkeletonBoneList_GetBoneNameByIndex boneIndex
-- 					if bNameByInd == thisData.bnName do 
-- 					(
-- 						guid = (SkeletonBoneList_GetBoneGuidByIndex bInd)
-- 						thisData.bnGuid = guid
-- 					)
-- 				)
-- 			)
-- 		)
		
-- 		format ("boneListFile: "+(boneListFile as string)+"\n")
		format ("fatPropFileName: "+(fatPropFileName as string)+"\n")
		format ("boneListName: "+(boneListName as string)+"\n")
		
		thisBoneDataList = #()
		for thisData in structArray do
		(
			thisObj = (getNodeByName thisData.bnName)
			append thisBoneDataList thisObj
		)
		
		filein (RsConfigGetWildWestDir() + "script/3dsMax/Characters/Rigging/mrSkeleton_v2/mrSkeleton_saveFatPropertyFile.ms")
-- 		rsta_saveFatPropertyFile fatPropFileName boneListFile boneListName thisBoneDataList
		rsta_saveFatPropertyFile fatPropFileName boneListName thisBoneDataList
	)
	else
	(
		format "MasterBoneList was undefined. We cannot continue."
	)
	
	SkeletonAttributes_Reset()	
	
	return sfn
)


fn RSTA_findRootObj rootName findFromObj = 
(
	/**
	WILL TRY TO FIND AN OBJECT WITH THE rootName STRING IN
	IF IT CANNOT FIND IT DIRECTLY IT LOOKS THROUGH THE SELECTION
	IF IT CANNOT FIND IT THERE THEN IT LOOPS THROUGH ALL OBJECTS.
	THIS IS A MORE ROBUST VERSION OF getNodeByName
	**/
	
	local rootObj = undefined
	
	if findFromObj != undefined then
	(
		if findFromObj.parent != undefined then
		(
			--format ("Testing parenting of "+findFromObj.parent.name+"\n")
			rootObj = RSTA_findRootObj "" findFromObj.parent
		)
		else
		(
			--format ("Parent of "+findFromObj.name+" is undefined. This is a root!\n")
			rootObj = findFromObj
		)
	)
	else
	(
		rootObj = getNodeByName rootName
		if rootObj == undefined do 
		(
			sela = selection as array
			
			for obj in sela do 
			(
				found = matchPattern obj.name pattern:(rootName+"*")
				if found == true then
				(
					format ("Found "+obj.name+"\n")
					rootObj = obj
				)
			)
			
			if rootObj == undefined do 
			(
				for obj in objects do
				(
					found = matchPattern obj.name pattern:(rootName+"*")
					if found == true then
					(
						format ("Found "+obj.name+"\n")
						rootObj = obj
					)
				)
			)
		)
	)
	return rootObj
)

fn rsta_getRigRoot startingObj = 
(
	/*
	WILL WALK UP THE HIERARCHY TO FIND THE NODE AT THE TOP OF THE HIERARCHY FORM startingObj
	*/
	local rootObj = undefined
	
	if startingObj.parent != undefined then
	(
		--format (startingObj.name+" has a parent...\n")
		rootObj = rsta_getRigRoot startingObj.parent		
	)
	else
	(
		--format ("Set rootObj to "+startingObj.name+"\n")
		rootObj = startingObj
	)
	
-- 	rootObj = startingObj
	--format ("Returning "+rootObj.name+"\n")
	return rootObj
)

fn RSTA_getAllChildren obj &arr:#() =
(
	/**
	--this will find all objects that are branched from obj and will return an array of all these children.
	-- example usage:
	--DataArray = RSTA_getAllChildren rootObj arr:rootHierarchyArray#()
	**/
	
	--this will populate the array DataArray
	--we pass in an object stored in the rootObj variable
	--we can also pass in an array of  data which we want to append to if so desired, 
	--as long as this array (passed via the arr: parameter) is the same as the array to be returned
	
	
	--got this from onmline very VERY fast hierarchy selector
	--http://forums.cgsociety.org/archive/index.php/t-734159.html	
	
	for c in obj.children do
	(
		append arr c
		RSTA_getAllChildren c arr:arr
	)
	
	--format ("Found "+obj.name+" has "+(arr.count as string)+" total children."+"\n")
	arr
)

fn RSTA_removeIllegalCharacterFromXmlString xmlString charToChange = 
(
	stringLength = xmlString.count
		
	for char = stringLength to 1 by -1 do 
	(
		for ctc = 1 to charToChange.count do 
		(
			foundIndex = findString xmlString charToChange[ctc][1]
			
			if foundIndex != undefined do
			(
				startStr = substring xmlString 1 (foundIndex - 1)
				endStr = substring xmlString (foundIndex + charToChange[ctc][1].count) -1
				xmlString = (startStr+charToChange[ctc][2]+endStr)
			)
		)
	)
	
-- 	format ("NEW STRING:"+"\n\n"+xmlString+"\n\n\n")
	
	
	return xmlString
)


fn RSTA_queryBadCADef defSource defName obj defTypeCount storedAttrData =
(
	--format ("fired badQA query for "+obj.name+" "+defName+"\n")
	struct paramBlockStruct (name, Default, OrigName, Ui, Type, ownerObject) --struct for storing paramblock info
	struct uiItemStruct (rolloutName, Orient, String, Enabled, Alpha, Name, Default, Align, Ticks, Color, Checked, LabelOnTop, Height, Array, Width, Offset, Range, HighlightColor, uI, Type, Items, ownerObject)

	local paramBlockData = paramBlockStruct
	local uiItemData = uiItemStruct

format ("defSource:\n"+(defSource as string)+"\n"+"//defSDource\n")	
	
	--what we will try and do is split the string into its 2 sections.
	
	pBlock = RSTA_stringFind "parameters" ")" defSource
	
	uiBlock = RSTA_stringFind pBlock -1 defSource
	
	--ok now we have these two strings we can parse them and then find the approprite sections
	
	
	caBlockData = #(
		#(
			#(), --pb_Name
			#(), --pb_default
			#(), --pb_type
			#(), --pb_OrigName
			#(), --pb_ui
			#() --pb_ownerObject
		), -- paramsBlock
		#(
			#(), --ui_String
			#(), --ui_Name
			#(), --ui_Range
			#(), --ui_ownerObject
			#(), --ui_ui
			#() --ui_rolloutName
		) -- uiBlock
	)
	
		tmp_storedAttrData = #(
-- 			#(), -- holder object
-- 			#(), -- rolloutName
-- 			#(), --array of paramblocks
-- 			#(), -- array of uiData
-- 			#() --array of definition			
			)
		
		
	pBlockFilter = (filterString pBlock "\n")
	uiBlockFilter = (filterString uiBlock "\n")

	for pb = 3 to pBlockFilter.count do 
	(
		sourceStringStream = (readline (pBlockFilter[pb] as stringstream) "\n")
				
		if sourceStringStream != "\n" do --ignore single carriage returns
		(
			gg = (pb - 2)
			
			sourceString = (sourceStringStream as string)
			--format ("sourceString: "+sourceString+"\n")		
			local pb_Name = RSTA_stringFind 1 "type:" sourceString		
				append caBlockData[1][1] (trimLeft pb_Name "\t")
			local pb_default = RSTA_stringFind "default:" -1 sourceString
			
			if pb_default == undefined then 
			(
				format ("default not found in "+sourceString+"\n")
			)
			else
			(
				format ("default == "+(pb_default as string)+" from "+sourceString+"\n")
			)
				append caBlockData[1][2] pb_default
			local pb_type = RSTA_stringFind "type:" "ui:" sourceString
				append caBlockData[1][3] pb_type
			local pb_OrigName = undefined
				append caBlockData[1][4] pb_OrigName
			local pb_ui = RSTA_stringFind "ui:" "default:" sourceString		
				append caBlockData[1][5] pb_ui
			local pb_ownerObject = obj.name
				append caBlockData[1][6] pb_ownerObject


			--format ("-----------------------------------------------------"+"\n")
			-- format ("pb_Name:"+caBlockData[1][1][gg]+"\n")
			-- format ("pb_default:"+caBlockData[1][2][gg]+"\n")
			-- format ("pb_type:"+caBlockData[1][3][gg]+"\n")
			-- format ("pb_OrigName:"+(caBlockData[1][4][gg] as string)+"\n")
			-- format ("pb_ui:"+caBlockData[1][5][gg]+"\n")
			-- format ("pb_ownerObject:"+caBlockData[1][6][gg]+"\n")
			-- format ("-----------------------------------------------------"+"\n")
			
			pbStructToUse = paramBlockData()
			
			setProperty pbStructToUse #name (trimLeft pb_Name "\t")
			setProperty pbStructToUse #default pb_default
			setProperty pbStructToUse #type pb_type
			setProperty pbStructToUse #OrigName pb_OrigName
			setProperty pbStructToUse #ui pb_ui
			setProperty pbStructToUse #ownerObject pb_ownerObject		
			
-- 			append tmp_storedAttrData[1] pbStructToUse
			append tmp_storedAttrData pbStructToUse
		)	
	)	

	local success = false
	
	for ui = 4 to (uiBlockFilter.count - 2) do 
	(
		sourceStringStream = (readline (uiBlockFilter[ui] as stringstream) "\n")
-- format ("sourceStringStream:\n"+sourceStringStream+"\n")		
		if sourceStringStream != "\n" do --ignore single carriage returns
		(
			gg = (ui - 3)
			
			sourceString = (sourceStringStream as string)
-- format ("sourceString: \n"+sourceString+"\n")			
-- format "----------------------------------------------------------------------\n"			
-- with printAllElements on ((caBlockData as string)+"\n")
-- format "----------------------------------------------------------------------\n"			
			-- format ("sourceString: "+sourceString+"\n")
			local ui_String = caBlockData[1][1][gg]

			if ui_String != undefined do 
			(
					--append caBlockData[2][1] ui_String
				local ui_Name = caBlockData[1][1][gg]
					--append caBlockData[2][2] ui_Name
				local ui_Range = RSTA_stringFind "range:" "type:" sourceString
					--append caBlockData[2][3] ui_Range
				local ui_ownerObject = obj.name
					--append caBlockData[2][4] ui_ownerObject
				local ui_ui = RSTA_stringFind 1 ui_String (trimLeft sourceString "\t")
					--append caBlockData[2][5] ui_ui
				local ui_rolloutName = defName
					--append caBlockData[2][6] ui_RolloutName
				
				-- ********* THIS TYPE SETTING IS WRONG			
				local ui_type = (substring caBlockData[1][3][gg] 2 -1)

				-- format ("//////////////////////////////////////////////"+"\n")
				-- format ("sourceString: "+sourceString+"\n")
				-- format ("ui_String:"+(ui_String as string)+"\n")
				-- format ("ui_Name: "+(ui_Name as string)+"\n")
				-- format ("ui_Range:"+(ui_Range as string)+"\n")
				-- format ("ui_ownerObject:"+(ui_ownerObject as string)+"\n")
				-- format ("ui_ui:"+(ui_ui as string)+"\n")
				-- format ("ui_rolloutName:"+(ui_rolloutName as string)+"\n")
				-- format ("//////////////////////////////////////////////"+"\n")

				uiStructToUse = uiItemData()
				
				setProperty uiStructToUse #String ui_String
				setProperty uiStructToUse #name ui_Name
				setProperty uiStructToUse #Range ui_Range
				setProperty uiStructToUse #ownerObject ui_ownerObject
				setProperty uiStructToUse #ui ui_ui
				setProperty uiStructToUse #rolloutName ui_rolloutName
				setProperty uiStructToUse #type ui_type
				setProperty uiStructToUse #default pb_default		
				
				--setProperty uiStructToUse #rolloutName rolloutName					

				append tmp_storedAttrData[2] uiStructToUse 
				append tmp_storedAttrData[3] defSource
				append tmp_storedAttrData[4] defName	
				
				success = true
			)
		)
	)
	--format ("populating via bad ca for "+obj.name+"\n")	

	if success == true do
	(
		append storedAttrData tmp_storedAttrData
	)
	
	return storedAttrData
)

fn old_RSTA_getAttrDataFromCustomAttrDefinition obj storedAttrData =
(
	struct paramBlockStruct (name, Default, OrigName, Ui, Type, ownerObject) --struct for storing paramblock info
	struct uiItemStruct (rolloutName, Orient, String, Enabled, Alpha, Name, Default, Align, Ticks, Color, Checked, LabelOnTop, Height, Array, Width, Offset, Range, HighlightColor, uI, Type, Items, ownerObject)
	
	local paramBlockData = paramBlockStruct
	local uiItemData = uiItemStruct	

	-- 	tmpAttrData = #(	
	-- 			#(), -- holder object
	-- 			#(), -- rolloutName
	-- 			#(), --array of paramblocks
	-- 			#(), -- array of uiData
	-- 			#() --array of definition
	-- 		)
	
	cAttr = undefined
	for m = 1 to obj.modifiers.count do 
	(
		if classof obj.modifiers[m] == EmptyModifier do
		(
			--format ($.modifiers[m].name+" is a attr holder")
			cAttr = obj.modifiers[m]
		)
	)	
	
	
	local attrDefs = custAttributes.getDefs cAttr

	for i = 1 to attrdefs.count do 
	(
		tmpAttrData = #(	
			#(), -- holder object
			#(), -- rolloutName
			#(), --array of paramblocks
			#(), -- array of uiData
			#() --array of definition
		)
		
		local attr = custAttributes.getDef cAttr i
		local attrDef = custAttributes.getPBlockDefs attr
				
		if attrDef[1].count > 4 then
		(
			append tmpAttrData[1] obj.name --holder object
			
			local caname =  attr.name
			-- format ("caName: "+caName+"\n")
			
			local rolloutname =  (attrDef[1][4][2]  as string)
				--format ("rolloutname: "+rolloutname+"\n")
			defSource = (custAttributes.getDefSource attr)
			
			--format ("defSource: "+(defSource)+"\n")
			--format ("rolloutname: "+rolloutname +"\n\n\n")

			try(
			
				append tmpAttrData[2] caName
							
				max create mode

				defaultVal = undefined
				
				with Redraw off 
				(
					for j = 5 to attrDef[1].count do 
					(	
	format ("atratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratr\n")				
	format (with printAllElements on(attrDef as string)+"\n")
	format ("atratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratratr\n")					
						local attrName = attrDef[1][j][2][4][1] as string
						
						
						attrName = (trimRight (trimLeft (attrName as string) "'") "'")
						
						local rangeStr = ( "$"+obj.name+".modifiers[1]."+caname+"."+rolloutname+"."+attrName+".range")
						--format ("rangeStr: "+(rangeStr)+"\n")
						local range = execute(rangeStr)
						
						local aTypeB = attrDef[1][j][1]
						
	-- 					local typeStr = ( "classof $"+obj.name+".modifiers[1]."+caname+"."+attrName)
						local typeStr = ( "classof $"+obj.name+".modifiers[1]."+caname+"."+aTypeB)

						local type = execute( typeStr)		

						local defaultValStr = ("$"+obj.name+".modifiers[1]."+caname+"."+rolloutname+"."+attrName)
						local defaultVal = execute defaultValStr

						uiName = undefined
						if attrDef[1][j][2][5] == #default do 
						(
							--need to modify this so we actually query the 'current' value
							defaultVal = attrDef[1][j][2][6]
													
							--*** fOR SOME REASON THIS BIT IS A BIT FLAKY AND SOMETIMES GIVES ZERO'S AS THE VALUE
							defaultValStr = ( "$"+obj.name+".modifiers[1]."+caname+"."+rolloutname+"."+attrName+".value")
								--format ("***  "+defaultValStr+"\n")
							defaultVal = execute defaultValStr

							--format ("defaultVal: "+(defaultVal as string)+"\n")
							uiName = (attrDef[1][j][2][4][1] as string)
							--format ("uiName: "+uiName+"\n")

						)
						
						if defaultVal == 0 then
						(
							--local defaultValStr = ("$"+obj.name+".modifiers[1]."+rolloutname+"."+attrName)
							local defaultValStr = ("$"+obj.name+".modifiers[1]."+caname+"."+attrName)
							
							local tmpDefaultVal = execute defaultValStr						
							
							if tmpDefaultVal != defaultVal then
							(
								defaultVal = tmpDefaultVal
							)
						)
						
						pbStructToUse = paramBlockData()
						
						setProperty pbStructToUse #name attrName
						setProperty pbStructToUse #default defaultVal
						setProperty pbStructToUse #type (type as string)
						setProperty pbStructToUse #OrigName "undefined"
						setProperty pbStructToUse #ui uiName
						setProperty pbStructToUse #ownerObject obj.name		
						
						append tmpAttrData[3] pbStructToUse
						
						--now we'll do the ui sectionusing rollName
						pBlock = RSTA_stringFind "parameters" ")" defSource
				
						uiBlock = RSTA_stringFind pBlock -1 defSource
						uiBlockFilter = (filterString uiBlock "\n")	

						/****************************************************
						THE COUNTING THROUGH THE INDEX HERE COULD BE PROBLEMATIC
						****************************************************/

						for ui = 3 to (uiBlockFilter.count - 2) do 
						(
							sourceStringStream = (readline (uiBlockFilter[ui] as stringstream) "\n")
							
							if sourceStringStream != "\n" do --ignore single carriage returns
							(
								gg = (ui - 3)
								
								sourceString = (trimLeft (sourceStringStream as string) "\t")

								local uiType = RSTA_stringFind 1 " " sourceString
								
								local filtSrc = (filterstring sourceString " ")
								local bgName = filtSrc[2]
								
									bgName = trimRight bgName " "
									bgName = trimRight bgName "\""
									bgName = trimRight bgName " "
									bgName = (trimRight (trimLeft (bgName as string) "'") "'")
								
								if (attrName) == bgName then 
								(
									
									uiStructToUse = uiItemData()	
									--got to do somethign funky with uiName
										local initQuote = findstring sourceString "\""
										local substr = substring sourceString initQuote -1
										local subQuote = findString ( substring substr 2 -1) "\""
										local uiName = substring sourceString initQuote subQuote
									
									
									uiName= (trimRight (trimLeft (uiName as string) "\"") "\"")
									setProperty uiStructToUse #Name uiName
									
									setProperty uiStructToUse #rolloutName rollName
									
									local width = undefined
									local range = undefined
									local height= undefined
									local align = undefined
									local type = undefined
									
									local Orient = undefined
									local Enabled = undefined
									local uAlpha = undefined
									local Default = undefined
									local Ticks = undefined
									local uColor = undefined
									local Checked = undefined
									local LabelOnTop = undefined
									local uArray = undefined
									local Offset = undefined
									local HighlightColor = undefined
									local Items = undefined
				
				
									fnd = findString (toLower sourceString) "width:" 
									if fnd != undefined do 
									(
										--this has to be lowercase so we can find fieldwidth OR width with the same thing
										--format "Searching for width...\n"
										width = RSTA_stringFind "width:" " " (toLower sourceString) --we treat fieldwidth and width
										width = (trimRight (trimLeft (width as string) "\"") "\"")
										--format ("Width:"+(Width as string)+"--END\n" )
										setProperty uiStructToUse #Width width
									)						
									fnd = findString sourceString "Range:" 
									if fnd != undefined do 
									(						
										range = RSTA_stringFind "Range:" "]" sourceString
										range = (trimRight (trimLeft (range as string) "\"") "\"")
										--format ("Range:"+(Range as string)+"\n" )
										setProperty uiStructToUse #Range range
									)						
									fnd = findString sourceString "Height:" 
									if fnd != undefined do 
									(						
										height= RSTA_stringFind "Height:" " " sourceString
										height = (trimRight (trimLeft (height as string) "\"") "\"")
										--format ("Height:"+(Height as string)+"\n" )
										setProperty uiStructToUse #Height height
									)						
									fnd = findString sourceString "Align:" 
									if fnd != undefined do 
									(							
										align = RSTA_stringFind "Align" " " sourceString
										align = (trimRight (trimLeft (align as string) "\"") "\"")
										--format ("Align:"+(Align as string)+"\n" )
										setProperty uiStructToUse #Align align
									)						
									fnd = findString sourceString "Type:" 
									if fnd != undefined do 
									(							
										type = RSTA_stringFind (toLower "Type:") " " (toLower sourceString)
										type = (trimRight (trimLeft (type as string) "\"") "\"")
										--format ("Type:"+(Type as string)+"\n" )
										setProperty uiStructToUse #Type type
									)						
									fnd = findString sourceString "Orient:" 
									if fnd != undefined do 
									(						
										Orient = RSTA_stringFind "Orient:" " " sourceString
										Orient = (trimRight (trimLeft (Orient as string) "\"") "\"")
										--format ("Orient:"+(Orient as string)+"\n" )
										setProperty uiStructToUse #Orient Orient
									)						
									fnd = findString sourceString "Enabled:" 
									if fnd != undefined do 
									(							
										Enabled = RSTA_stringFind "Enabled:" " " sourceString
										Enabled = (trimRight (trimLeft (Enabled as string) "\"") "\"")
										--format ("Enabled:"+(Enabled as string)+"\n" )
										setProperty uiStructToUse #Enabled Enabled
									)						
									fnd = findString sourceString "Alpha:" 
									if fnd != undefined do 
									(							
										uAlpha = RSTA_stringFind "Alpha:" " " sourceString 
										uAlpha = (trimRight (trimLeft (uAlpha as string) "\"") "\"")
										--format ("Alpha:"+(uAlpha as string)+"\n" )
										setProperty uiStructToUse #Alpha uAlpha
									)						
									fnd = findString sourceString "Default:" 
									if fnd != undefined do 
									(							
										Default = RSTA_stringFind "Default:" " " sourceString
										Default = (trimRight (trimLeft (Default as string) "\"") "\"")
										--format ("Default:"+(Default as string)+"\n" )
										setProperty uiStructToUse #Default Default
									)						
									fnd = findString sourceString "Ticks:" 
									if fnd != undefined do 
									(							
										Ticks = RSTA_stringFind "Ticks:" " " sourceString
										Ticks = (trimRight (trimLeft (Ticks as string) "\"") "\"")
										--format ("Ticks:"+(Ticks as string)+"\n" )
										setProperty uiStructToUse #Ticks Ticks
									)						
									fnd = findString sourceString "Color:" 
									if fnd != undefined do 
									(							
										uColor = RSTA_stringFind "Color:" " " sourceString
										uColor = (trimRight (trimLeft (uColor as string) "\"") "\"")
										--format ("Color:"+(uColor as string)+"\n" )
										setProperty uiStructToUse #Color uColor
									)						
									fnd = findString sourceString "Checked:" 
									if fnd != undefined do 
									(							
										Checked = RSTA_stringFind "Checked:" " " sourceString
										Checked = (trimRight (trimLeft (Checked as string) "\"") "\"")
										--format ("Checked:"+(Checked as string)+"\n" )
										setProperty uiStructToUse #Checked Checked
									)						
									fnd = findString sourceString "LabelOnTop:" 
									if fnd != undefined do 
									(							
										LabelOnTop = RSTA_stringFind "LabelOnTop:" " " sourceString
										LabelOnTop = (trimRight (trimLeft (LabelOnTop as string) "\"") "\"")
										--format ("LabelOnTop:"+(LabelOnTop as string)+"\n" )
										setProperty uiStructToUse #LabelOnTop LabelOnTop
									)						
									fnd = findString sourceString "Array:" 
									if fnd != undefined do 
									(							
										uArray = RSTA_stringFind "Array:" " " sourceString
										uArray = (trimRight (trimLeft (uArray as string) "\"") "\"")
										--format ("Array:"+(uArray as string)+"\n" )
										setProperty uiStructToUse #Array uArray
									)						
									fnd = findString sourceString "Offset:" 
									if fnd != undefined do 
									(							
										Offset = RSTA_stringFind "Offset:" " " sourceString
										Offset = (trimRight (trimLeft (Offset as string) "\"") "\"")
										--format ("Offset:"+(Offset as string)+"\n" )
										setProperty uiStructToUse #Offset Offset
									)						
									fnd = findString sourceString "HighlightColor:" 
									if fnd != undefined do 
									(							
										HighlightColor = RSTA_stringFind "HighlightColor:" " " sourceString
										HighlightColor = (trimRight (trimLeft (HighlightColor as string) "\"") "\"")
										--format ("HighlightColor:"+(HighlightColor as string)+"\n" )
										setProperty uiStructToUse #HighlightColor HighlightColor
									)						
									fnd = findString sourceString "Items:" 
									if fnd != undefined do 
									(							
										Items = RSTA_stringFind "Items:" " " sourceString
										Items = (trimRight (trimLeft (Items as string) "\"") "\"")
										--format ("Items:"+(Items as string)+"\n" )
										setProperty uiStructToUse #Items Items
									)							
										
									append tmpAttrData[4] uiStructToUse

								)
								else
								(
									--format ("bawbag. "+(attrName)+" != "+bgName+"\n" )
								)
							)
						)
					)
				)
				append tmpAttrData[5] defSource		
				append storedAttrData tmpAttrData				
			)catch(
					format ("RSTA_getAttrDataFromCustomAttrDefinition failed. Trying RSTA_queryBadCADef...\n")
					defName = rolloutname
					defTypeCount = undefined
					storedAttrData = RSTA_queryBadCADef defSource defName obj defTypeCount storedAttrData					
			)
		)
		--append storedAttrData tmpAttrData
	)	
	
	--format ("final tmpAttrData[5].count: "+(tmpAttrData[5].count as string)+"\n")
	--append storedAttrData tmpAttrData
	return storedAttrData
)

fn RSTA_getAttrDataFromCustomAttrDefinition obj storedAttrData =
(
	struct paramBlockStruct (name, Default, OrigName, Ui, Type, ownerObject, modifierName, currentVal) --struct for storing paramblock info
	struct uiItemStruct (rolloutName, Orient, String, Enabled, Alpha, Name, Default, Align, Ticks, Color, Checked, LabelOnTop, Height, Array, Width, Offset, Range, HighlightColor, uI, Type, Items, ownerObject)
	
	local paramBlockData = paramBlockStruct
	local uiItemData = uiItemStruct		
	
	local modIndex = undefined
	for md = 1 to obj.modifiers.count do 
	(
		if classof obj.modifiers[md] == EmptyModifier do
		(
			modIndex = md
		)
	)
	
	local cAttr = obj.modifiers[modIndex]

	local attrDefs = custAttributes.getDefs cAttr

	for i = 1 to attrdefs.count do 
	(		
		tmpAttrData = #(	
			#(), -- holder object
			#(), -- rolloutName
			#(), --array of paramblocks
			#(), -- array of uiData
			#() --array of definition
		)		
		
		local attr = custAttributes.getDef cAttr i
-- 		format ("attr:\n"+(attr as string)+"\n"+"-------------------------\n")
		
		local paramBlockDef = custAttributes.getPBlockDefs attr
-- 		format ("paramBlockDef:\n"+(paramBlockDef as string)+"\n"+"------------------------------\n")
		
		local defSource = (custAttributes.getDefSource attr)
-- 		format ("defSource:\n"+(defSource)+"\n")
		
-- 		format ("count: "+(paramBlockDef[1].count as string)+"\n")

		local caName =  attr.name
-- 		format ("caName: "+caName+"\n")

		append tmpAttrData[2] caName
		
		local rolloutname =  (paramBlockDef[1][4][2]  as string)
-- 		format ("rolloutname: "+(rolloutname as string)+"\n")

		if paramBlockDef[1].count > 4 do 
		(
			append tmpAttrData[1] obj.name --holder object
			
			for f = 5 to paramBlockDef[1].count do 
			(
	-- 			clearListener()				
-- 				local attrName = (attrDefs[1][f][2][4][1] as string)
				local attrName = (paramBlockDef[1][f][2][4][1] as string)
-- format ("attrName: "+(attrName)+"\n")
				attrName = (trimRight (trimLeft (attrName as string) "'") "'")			
				
				
				local iname = paramBlockDef[1][f][1]
-- 				format ("iname: "+(iname as string)+"\n")
				local iType = paramBlockDef[1][f][2][2]
-- 				format ("iType: "+(iType as string)+"\n")
				
				local controlName = undefined
				local defaultVal = undefined
				local rangeStr = undefined
				local currentVal = undefined
				
				if iType == #float then
				(
					controlName = paramBlockDef[1][f][2][4][1]
-- 					format ("controlName: "+(controlName as string)+"\n")
					defaultVal = paramBlockDef[1][f][2][6]
-- 					format ("defaultVal: "+(defaultVal as string)+"\n")
					
					currentVal = execute ("$"+obj.name+".modifiers["+(modIndex as string)+"]."+caName+"."+iName)
					
-- 					format ("currentVal: "+(currentVal as string)+"\n")
					
-- 	 				rangeStr = execute ( "$"+obj.name+".modifiers[1]."+rolloutName+"."+controlName+".range")
					
					
					
	-- 				format ("rangeStr: "+(rangeStr as string)+"\n")
				)
				
				if iType == #BOOLEAN then
				(
					controlName = paramBlockDef[1][f][2][4][1]
-- 					format ("controlName: "+(controlName as string)+"\n")
-- 					defaultVal = paramBlockDef[1][f][2][6]
-- 					format ("defaultVal: "+(defaultVal as string)+"\n")
					
					currentVal = execute ("$"+obj.name+".modifiers["+(modIndex as string)+"]."+caName+"."+iName)
					defaultVal = currentVal
-- 					messagebox ("currentVal: "+(currentVal as string)+"\n")
				)
				
				pbStructToUse = paramBlockData()
				
				setProperty pbStructToUse #modifierName cAttr.name
				setProperty pbStructToUse #currentVal currentVal
				
				setProperty pbStructToUse #name caName
				setProperty pbStructToUse #default defaultVal
				setProperty pbStructToUse #type (iType as string)
				setProperty pbStructToUse #OrigName "undefined"
-- 				setProperty pbStructToUse #ui controlName
				setProperty pbStructToUse #ui iName
				setProperty pbStructToUse #ownerObject obj.name		
				
				append tmpAttrData[3] pbStructToUse		
				
	--now we'll do the ui sectionusing rollName
				pBlock = RSTA_stringFind "parameters" ")" defSource
		
				uiBlock = RSTA_stringFind pBlock -1 defSource
			
-- 	 			format ("uiBlock: "+(uiBlock as string)+"\n")
				uiBlockFilter = (filterString uiBlock "\n")	
-- 	 			format ("uiBlockFilter: "+(uiBlockFilter as string)+"\n")
			
				/****************************************************
				THE COUNTING THROUGH THE INDEX HERE COULD BE PROBLEMATIC
				****************************************************/

				for ui = 3 to (uiBlockFilter.count - 2) do 
				(
					sourceStringStream = (readline (uiBlockFilter[ui] as stringstream) "\n")
					
					if sourceStringStream != "\n" do --ignore single carriage returns
					(
						gg = (ui - 3)
						
						sourceString = (trimLeft (sourceStringStream as string) "\t")
-- 	 format ("sourceString: "+(sourceString as string)+"\n")
						
						local uiType = RSTA_stringFind 1 " " sourceString
-- 						format ("uiType: "+(uiType as string)+"\n")		

						if (uiType as string) != "undefined" do 
						(
							local filtSrc = (filterstring sourceString " ")
							local bgName = filtSrc[2]
-- 	 						format ("bgName: "+(bgName as string)+"\n")
								bgName = trimRight bgName " "
								bgName = trimRight bgName "\""
								bgName = trimRight bgName " "
								bgName = (trimRight (trimLeft (bgName as string) "'") "'")
							
							if (attrName) == bgName then 
							(
-- 								format (attrName+" == "+bgName+"\n")
								uiStructToUse = uiItemData()	
								--got to do somethign funky with uiName
	-- 								local initQuote = findstring sourceString "\""
	-- 								local substr = substring sourceString initQuote -1
	-- 								local subQuote = findString ( substring substr 2 -1) "\""
	-- 								local uiName = substring sourceString initQuote subQuote
								uiName = controlName
								
								uiName= (trimRight (trimLeft (uiName as string) "\"") "\"")
								setProperty uiStructToUse #Name uiName
								
								setProperty uiStructToUse #rolloutName rollName
								
								local width = undefined
								local range = undefined
								local height= undefined
								local align = undefined
								local type = undefined
								
								local Orient = undefined
								local Enabled = undefined
								local uAlpha = undefined
								local Default = undefined
								local Ticks = undefined
								local uColor = undefined
								local Checked = undefined
								local LabelOnTop = undefined
								local uArray = undefined
								local Offset = undefined
								local HighlightColor = undefined
								local Items = undefined
			
			
								local fnd = findString (toLower sourceString) " width:" 
								--format ("Looking for '"+" width:" +"' in "+sourceString+"\n")
								if fnd != undefined do 
								(
									--this has to be lowercase so we can find fieldwidth OR width with the same thing
									--format "Searching for width...\n"
									width = RSTA_stringFind " width:" " " (toLower sourceString) --we treat fieldwidth and width
									width = (trimRight (trimLeft (width as string) "\"") "\"")
									--format (" Width:"+(Width as string)+"--END\n" )
									setProperty uiStructToUse #Width width
								)	

								--format ("Looking for '"+" range:" +"' in "+sourceString+"\n")								
								fnd = findString (toLower sourceString) "range:" 
								if fnd != undefined do 
								(						
									range = RSTA_stringFind "range:" "]" sourceString
									range = (trimRight (trimLeft (range as string) "\"") "\"")
									--format ("Range:"+(Range as string)+"\n" )
									setProperty uiStructToUse #Range range
								)						
								
								--format ("Looking for '"+" height:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "height:" 
								if fnd != undefined do 
								(						
									height= RSTA_stringFind "height:" " " sourceString
									height = (trimRight (trimLeft (height as string) "\"") "\"")
									--format ("Height:"+(Height as string)+"\n" )
									setProperty uiStructToUse #Height height
								)						
								
								--format ("Looking for '"+" align:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "align:" 
								if fnd != undefined do 
								(							
									align = RSTA_stringFind "align" " " sourceString
									align = (trimRight (trimLeft (align as string) "\"") "\"")
									--format ("Align:"+(Align as string)+"\n" )
									setProperty uiStructToUse #Align align
								)						

								--format ("Looking for '"+" type:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "type:" 
								if fnd != undefined do 
								(							
									setProperty uiStructToUse #Type iType
									
									--format ("Type:"+(iType as string)+"\n" )
								)
								
								--format ("Looking for '"+" orient:" +"' in "+sourceString+"\n")								
								fnd = findString (toLower sourceString) "orient:" 
								if fnd != undefined do 
								(						
									Orient = RSTA_stringFind "orient:" " " sourceString
									Orient = (trimRight (trimLeft (Orient as string) "\"") "\"")
									--format ("Orient:"+(Orient as string)+"\n" )
									setProperty uiStructToUse #Orient Orient
								)						
								
								--format ("Looking for '"+" enabled:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "enabled:" 
								if fnd != undefined do 
								(							
									Enabled = RSTA_stringFind "enabled:" " " sourceString
									Enabled = (trimRight (trimLeft (Enabled as string) "\"") "\"")
									--format ("Enabled:"+(Enabled as string)+"\n" )
									setProperty uiStructToUse #Enabled Enabled
								)						
								
								--format ("Looking for '"+" alpha:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "alpha:" 
								if fnd != undefined do 
								(							
									uAlpha = RSTA_stringFind "alpha:" " " sourceString 
									uAlpha = (trimRight (trimLeft (uAlpha as string) "\"") "\"")
									--format ("Alpha:"+(uAlpha as string)+"\n" )
									setProperty uiStructToUse #Alpha uAlpha
								)		

								if defaultVal != undefined do
								(
									setProperty uiStructToUse #Default defaultVal
								)						
								
								--format ("Looking for '"+" ticks:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "ticks:" 
								if fnd != undefined do 
								(							
									Ticks = RSTA_stringFind "ticks:" " " sourceString
									Ticks = (trimRight (trimLeft (Ticks as string) "\"") "\"")
									--format ("Ticks:"+(Ticks as string)+"\n" )
									setProperty uiStructToUse #Ticks Ticks
								)						
								
								--format ("Looking for '"+" color:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "color:" 
								if fnd != undefined do 
								(							
									uColor = RSTA_stringFind "color:" " " sourceString
									uColor = (trimRight (trimLeft (uColor as string) "\"") "\"")
									--format ("Color:"+(uColor as string)+"\n" )
									setProperty uiStructToUse #Color uColor
								)						
								
								--format ("Looking for '"+" checked:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "checked:" 
								if fnd != undefined do 
								(							
									Checked = RSTA_stringFind "checked:" " " sourceString
									Checked = (trimRight (trimLeft (Checked as string) "\"") "\"")
									--format ("Checked:"+(Checked as string)+"\n" )
									setProperty uiStructToUse #Checked Checked
								)						
								
								--format ("Looking for '"+" labelOnTop:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "labelOnTop:" 
								if fnd != undefined do 
								(							
									LabelOnTop = RSTA_stringFind "labelOnTop:" " " sourceString
									LabelOnTop = (trimRight (trimLeft (LabelOnTop as string) "\"") "\"")
									--format ("LabelOnTop:"+(LabelOnTop as string)+"\n" )
									setProperty uiStructToUse #LabelOnTop LabelOnTop
								)		

								--format ("Looking for '"+" array:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "array:" 
								if fnd != undefined do 
								(							
									uArray = RSTA_stringFind "array:" " " sourceString
									uArray = (trimRight (trimLeft (uArray as string) "\"") "\"")
									--format ("Array:"+(uArray as string)+"\n" )
									setProperty uiStructToUse #Array uArray
								)						
								
								--format ("Looking for '"+" offset:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "offset:" 
								if fnd != undefined do 
								(							
									Offset = RSTA_stringFind "offset:" " " sourceString
									Offset = (trimRight (trimLeft (Offset as string) "\"") "\"")
									--format ("Offset:"+(Offset as string)+"\n" )
									setProperty uiStructToUse #Offset Offset
								)						
								
								--format ("Looking for '"+" highlightColor:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "highlightColor:" 
								if fnd != undefined do 
								(							
									HighlightColor = RSTA_stringFind "highlightColor:" " " sourceString
									HighlightColor = (trimRight (trimLeft (HighlightColor as string) "\"") "\"")
									--format ("HighlightColor:"+(HighlightColor as string)+"\n" )
									setProperty uiStructToUse #HighlightColor HighlightColor
								)						
								
								--format ("Looking for '"+" items:" +"' in "+sourceString+"\n")																
								fnd = findString (toLower sourceString) "items:" 
								if fnd != undefined do 
								(							
									Items = RSTA_stringFind "items:" " " sourceString
									Items = (trimRight (trimLeft (Items as string) "\"") "\"")
									--format ("Items:"+(Items as string)+"\n" )
									setProperty uiStructToUse #Items Items
								)							
									
								append tmpAttrData[4] uiStructToUse

							)
							else
							(
-- 								format ("bawbag. "+(attrName)+" != "+bgName+"\n" )
							)
						)
					)
				)
				append tmpAttrData[5] defSource		
-- 				append storedAttrData tmpAttrData
				appendIfUnique storedAttrData tmpAttrData
			)
		)
	)
-- break()	
	return storedAttrData
)

fn RSTA_createAimConstraint sourceObj targetObj upNode = 
(
	/**
	--function to create an aim constraint on sourceObj looking at targetObj
	**/
	
	if classof sourceObj.rotation.controller == Euler_XYZ then
	(
		rotCtrl = sourceObj.rotation.controller = LookAt_Constraint ()
		
		rotConstraintInterface = rotCtrl.constraints
		rotConstraintInterface.appendTarget targetObj 100			

		rotCtrl.viewline_length_abs = false
		
		if upNode != undefined do
		(
			rotCtrl.pickUpNode = upNode
		)
	)
	else
	(
		if classof sourceObj.rotation.controller == rotation_list then
		(
			rotCtrl = sourceObj.rotation.controller.available.controller = LookAt_Constraint ()
			
			rotConstraintInterface = rotCtrl.constraints
			rotConstraintInterface.appendTarget targetObj 100			

			rotCtrl.viewline_length_abs = false			
			
			if upNode != undefined do
			(
				rotCtrl.pickUpNode = upNode
			)			
		)
		else
		(
			format ("Aim constraining failed - source controller not Euler_XYZ or Rotation_List on "+sourceObj.name+".\n")
		)
	)
	--format ("Rot constrained "+sourceObj.name+" to "+targetObj.name+"\n")	
)

fn RSTA_createPosConstraint_v2 sourceObj targetObjArray weightArray relativeFlag = 
(
	/**
	--function to create an position constraint on sourceObj constrained to targetObj
	**/
	posCtrl = undefined
	if classof sourceObj.pos.controller != position_list then
	(
		sourceObj.pos.controller = Position_Constraint ()
		posCtrl = sourceObj.pos.controller 
	)
	else
	(
		sourceObj.pos.controller.Available.controller = Position_Constraint ()
		cntCount = sourceObj.pos.controller.count
		posCtrl = sourceObj.pos.controller[cntCount]
	)
	
	posConstraintInterface = posCtrl.constraints
	
	for i = 1 to targetObjArray.count do 
	(
		targetObj = targetObjArray[i]
		
		format ("targetObj: "+(targetObj as string)+"\n")
		
		weight = (weightArray[i] as float)
		posConstraintInterface.appendTarget targetObj weight
	)
	
	if relativeFlag == true do 
	(
-- 		posConstraintInterface.relative = true
		posCtrl.controller.relative = true
	)
	--format ("POS constrained "+sourceObj.name+" to "+targetObj.name+"\n")	
)

fn RSTA_createOrientationConstraint_v2 sourceObj targetObjArray weightArray relativeFlag lclWorld = 
(
	/**
	--function to create an position constraint on sourceObj constrained to targetObj
	**/
	rotCtrl = undefined
	if classof sourceObj.rotation.controller != rotation_list then
	(
		sourceObj.rotation.controller = Orientation_Constraint ()
		rotCtrl = sourceObj.rotation.controller 
	)
	else
	(
		sourceObj.rotation.controller.Available.controller = Orientation_Constraint ()
		cntCount = sourceObj.rotation.controller.count
		rotCtrl = sourceObj.rotation.controller[cntCount]
	)
	
	rotConstraintInterface = rotCtrl.constraints
	
	for i = 1 to targetObjArray.count do 
	(
		targetObj = targetObjArray[i]
		
		format ("targetObj: "+(targetObj as string)+"\n")
		
		weight = (weightArray[i] as float)
		rotConstraintInterface.appendTarget targetObj weight
	)
	
	if relativeFlag == true do 
	(
-- 		posConstraintInterface.relative = true
		rotCtrl.controller.relative = true
	)
	
	rotCtrl.controller.local_world = lclWorld
	--format ("POS constrained "+sourceObj.name+" to "+targetObj.name+"\n")	
)

fn RSTA_createPosConstraint sourceObj targetObjArray weightArray = 
(
	/**
	--function to create an position constraint on sourceObj constrained to targetObj
	**/
	posCtrl = undefined
	if classof sourceObj.pos.controller != position_list then
	(
		sourceObj.pos.controller = Position_Constraint ()
		posCtrl = sourceObj.pos.controller 
	)
	else
	(
		sourceObj.pos.controller.Available.controller = Position_Constraint ()
		cntCount = sourceObj.pos.controller.count
		posCtrl = sourceObj.pos.controller[cntCount]
	)
	
	posConstraintInterface = posCtrl.constraints
	
	for i = 1 to targetObjArray.count do 
	(
		targetObj = targetObjArray[i]
		weight = (weightArray[i] as float)
		posConstraintInterface.appendTarget targetObj weight
	)
	
	--format ("POS constrained "+sourceObj.name+" to "+targetObj.name+"\n")	
)

fn RSTA_generateHashInfoForSkinnedBones = 
(
	local thebonedata = RSTA_collectRiggingObjects()
	if (thebonedata == undefined) do 
	(
		format ("RSTA_collectRiggingObjects returned undefined")
		return False
	)
	
	if theBoneData[2].count == 0 do 
	(
		boneList = RSTA_outputSkinBoneData theBoneData[1] undefined
		
		for i = 1 to boneList.count do 
		(
			boneNode = getNodeByName boneList[i]
			append theBoneData[2] boneNode
		)
	)
	
	local outstring = ""
	
	local bonenamearray = for boneindex = 1 to thebonedata[2].count collect (thebonedata[2][boneindex].name)
	
	sort bonenamearray
	
	for boneindex = 1 to  bonenamearray.count do
	(
		thebonename = bonenamearray[boneindex]
		bonehash = (athash16u thebonename) as string
		outstring = outstring + "Bone: " + thebonename + " hashed name is: " + bonehash + "\n"
	)	
	
	if outString == "" do 
	(
		outString = "undefined"
	)
	
	return outstring
)

fn RSTA_GetSkinModifier obj = 
(
	local skinMod = undefined
	
	for thisMod in obj.modifiers while (skinMod == undefined) do 
	(
		if (isKindOf thisMod skin) do 
		(
			skinMod = thisMod
		)
	)
	
	return skinMod
)

fn rsta_importSkinDataFromXml xmlFile obj skipUnfoundBones: = 
(	
	local boneList = #()
	local skinParams = #()
	local skinModIndex = undefined
	
	if xmlFile != undefined then
	(		
		local xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load xmlFile
		local xmlRoot = xmlDoc.document.DocumentElement	

		-- Parse the XML
		local rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
		
		for i = 0 to (rootNodeElement.Count - 1 ) do
		(
			local rootElement = rootNodeElement.itemof(i)
			
			if rootElement.name == "skinnedBones" do
			(	
				--format "Parsing skinnedBones...\n"
				local childNodeElement = rootElement.childNodes
				
				for obj = 0 to (childNodeElement.count - 1) do 
				(
					local childElement = childNodeElement.itemof(obj)
					
					local boneNameValue = childElement.getAttribute "value"
					
					append boneList boneNameValue
				)
			)		

			if rootElement.name == "skinModifierIndex" do
			(	
				skinModIndex = rootElement.getAttribute "value"
				format ("setting skinModIndex to: "+(skinModIndex as string)+"\n")
			)

			if rootElement.name == "skinParameters" do
			(					
				--format "Parsing skinParameters...\n"
				local childNodeElement = rootElement.childNodes
				
				for obj = 0 to (childNodeElement.count - 1) do 
				(
					local childElement = childNodeElement.itemof(obj)
					
					local propertyName = (childElement.name as string)
					
					local propertyValue = childElement.getAttribute "value"

					local propertyType = childElement.getAttribute "type"
					
					local thisData = #(propertyName,propertyValue, propertyType)

					append skinParams thisData

				)
			)
		)					
	)	
		
	--format (xmlFile+" parsed. Loading data onto "+obj.name+"\n")
	
	local skinMod = obj.modifiers[#Skin]
	
	if skinMod == undefined do 
	(
		if (skinModIndex as string) == "undefined" then
		(
			addMOdifier obj (Skin())
			
			skinMod = obj.modifiers[#Skin] 
		)
		else
		(
			format ("Setting skin modifier index to "+(skinModIndex as string)+"\n")
			
			addMOdifier obj (Skin()) before:(skinModIndex as integer)
			
			skinMod = obj.modifiers[#Skin] 
		)
	)
	
	boneObjects = #()
	
	for b in boneList do 
	(
		thisBone = getNodeByName b
		
		if thisBone != undefined then
		(
			append boneObjects thisBone
		)
		else
		(
			format ("Couldn't find "+b+"\n")
		)
	)
	
	select obj
	SetCommandPanelTaskMode mode:#modify			
	modPanel.setCurrentObject $.modifiers[#Skin]
	
	for i = 1 to boneObjects.count do --add the bones into the skin modifier
	(				
		boneToAdd = boneObjects[i]
		
		boneUpdateInt = undefined
		if i != boneObjects.count then
		(
			boneUpdateInt = 0
		)
		else
		(
			--ok we're at the count so we need to refresh
			boneUpdateInt = 1
		)
		
		if boneToAdd != undefined do
		(
			skinOps.addbone skinMod boneToAdd boneUpdateInt
		)
	)	
	
	--now we need to set the properties
	
	for propData in skinParams do 
	(
		pName = propData[1]
		pType = propData[3]
		
		pVal = undefined 
		if pType == ArrayParameter then
		(
			pVal = propData[2] 
			tmpArr = #()
			pVal = substring pVal 3 -1
			
			if pVal[1] == "[" do
			(
				pVal = substring pVal 2 -1
			)
			
			pLength = pVal.count
			
			pVal = substring pVal 1 (pLength - 1)
			
			splits = filterString pVal ","
			
			for sp = 1 to splits.count do 
			(
				thisSPlit = execute splits[sp]
				
				append tmpArrthisSplit
			)
			
			pVal = tmpArr
		)
		else
		(
			try(
				pVal = execute propData[2] 
			)catch(
				format ("Failed to execute: "+(propData[2] as string)+"\n")
				)
		)
		
		if isProperty skinMod pName == true then 
		(	
			try(
			local thisPropValue = setProperty skinMod pName	pVal
			)catch(
				format ("Failed to set "+pName+"\n")
				)
			--format ("Set "+pName+"\n")
		)
		else
		(
			format ("Couldn't set "+pName+"\n")
		)
	)
)

fn RSTA_inputBonesData geo input_name = 
(
	/**
	FUNCTION TO SAVE OUT AN INHOUSE TEXT FILE WHICH SIMPLY
	CONTAINS ALL BONES USED IN A SKIN MODIFIER ON geo
	**/
		thisSkinMod = RSTA_GetSkinModifier geo
		if thisSkinMod != undefined then
		(
	-- 		skinMod = geo.modifiers[#Skin]
			skinMod = thisSkinMod

			boneList = #() --reinitialise to empty
			
			if input_name != undefined then
			(
				f = openfile input_name
				inputData = #() -- define as array
				
				while not eof f do
				(
				append inputData (filterstring (readLine f) ",")
				)
				close f

				for i in inputData do --read in all the bone name data to an array
				(
					currBonename = (i as string)
					currBoneLength = currBonename.count
					currBone = ((substring currBonename 4 (currBonelength - 5)))
						
						currentBone = getNodeByName currBone
						if currentBone != undefined then	
						(
							appendIfUnique boneList currentBone
						)
						else
						(
							print ("Couldn't find "+currBone+" in this scene.")
						)
				)
				
				select geo
				SetCommandPanelTaskMode mode:#modify			
				modPanel.setCurrentObject $.modifiers[#Skin]
				
				for i = 1 to boneList.count do --add the bones into the skin modifier
				(				
					boneToAdd = bonelist[i]
					
					boneUpdateInt = undefined
					if i != bonelist.count then
					(
						boneUpdateInt = 0
					)
					else
					(
						--ok we're at the count so we need to refresh
						boneUpdateInt = 1
					)
					
					if boneToAdd != undefined do
					(
						skinOps.addbone skinMod boneToAdd boneUpdateInt
					)
					
				)
			)
	-- 		print ("Loaded Bones:"+input_name+" on to "+geo.name)
		)
		else
	(
		format ("Couldnt find skin modfier on "+geo.name+"\n")
	)
-- 	rsta_importSkinDataFromXml input_name geo
)

-- fn rsta_loadSkinEnvelopes skinMod skinFile= 
fn rsta_loadSkinEnvelopes geo skinFile = 
(
	skinMod = geo.modifiers[#Skin]
	
	fn RSTA_EnvelopeCallbackFunction =
	(
		/**
		THIS AUTO PRESSES THE LOAD BUTTONS ON THE SKIN ENVELOPE LOADING DIALOG
		**/
		WindowHandle = DialogMonitorOPS.GetWindowHandle()
		theDialogName = UIAccessor.GetWindowText WindowHandle

		if theDialogName != undefined and matchpattern theDialogName pattern:"*Load Envelopes*" do
			UIAccessor.PressButtonByName WindowHandle "Match by Name"	
			
		if theDialogName != undefined and matchpattern theDialogName pattern:"*Load Envelopes*" do
			UIAccessor.PressButtonByName WindowHandle "OK"

		true
	)	
	
-- 	skinFile = undefined
-- 	for i = 1 to skinFiles.count do --ok input the skin data
-- 	(
-- 		if skinFiles[i] == skinFileName do 
-- 		(
			max modify mode
			modPanel.setCurrentObject skinMod
			--print ("Found skin: "+skinFileName)
-- 			envFile = skinFiles[i]
			--applySkinning geo skinFile
			DialogMonitorOPS.RegisterNotification RSTA_EnvelopeCallbackFunction  ID:#ANoon_Envelopes
			DialogMonitorOPS.Enabled = true
			
			completeRedraw()
			skinOps.loadEnvelope skinMod skinFile

			completeRedraw()

			DialogMonitorOPS.Enabled = false
			DialogMonitorOPS.UnRegisterNotification ID:#ANoon_Envelopes	
			
			
-- 			print ("Loaded Skin: "+envFile+" onto "+geo.name)			
-- 		)
-- 	)	
)

fn rsta_addBonesToCharacter skinMesh rigNodes = 
(
	--will find the root most node of contents of rignodes array or will find by the skel_ prefix
	--then it will build a hierarchy off that and add all those nodes to the skinMod
	
	local skinMod = skinMesh.modifiers[#Skin]
	
	local skelObj = #()
	
	if rigNode == undefined then
	(
		for obj in objects do 
		(
			if (toLower(substring obj.name 1 5 )) == "skel_" do 
			(
				obName = obj.name
				nameLength = obName.count
				
				if (toLower(substring obName (nameLength - 3) -1)) != "_nub" do 
				(
					appendIfUnique skelObj obj
				)
			)
		)
	)
	else
	(
		skelObj = rigNodes
	)
	
	--first we will see if there are nodes we have setup in the skintoMe selection set
	selCount = getNumNamedSelSets()

	skinToMeNodes = #()
	doNotSkinToMeNodes = #()

	for i = selCount to 1 by -1 do 
	(
		local selName = getNamedSelSetName i 
		if toLower(selName) == toLower("SKINTOME") then
		(
			--now record what items already exist in that set
			setItems = getNamedSelSetItemCount i
			
			for a = 1 to setItems do
			(
				thisItem = getNamedSelSetItem i a 
				appendIfUnique skinToMeNodes thisItem
			)

		)
		else
		(
			if toLower(selName) == toLower("DONOTSKINTOME") then
			(
				
				setItems = getNamedSelSetItemCount i
				
				for a = 1 to setItems do
				(
					thisItem = getNamedSelSetItem i a 
					appendIfUnique doNotSkinToMeNodes thisItem
				)	
			)
		)
	)	
	
	skelObj = undefined
	
	if skinToMeNodes.count > 0 then
	(
		skelObj = skinToMeNodes
		format ("SKINTOME selection found. Using that for skinning.\n")
	)
	else
	(
		--format ("skelObj[1]:"+(skelObj[1] as string)+"\n")
				
		local rootObj = rsta_getRigRoot $SKEL_ROOT --may need to find a more elegant way of doing this if we want to use on none ped based skeletons
		
		--format ("rootObj: "+(rootObj as string)+"\n")
		skelObj = #(rootObj)

		skelObj = RSTA_getAllChildren rootObj arr:skelObj#()
		
		if doNotSkinToMeNodes.count > 0 then
		(
			for obj in doNotSkinToMeNodes do 
			(
-- 				format ("testing "+obj.name+"\n")
				ind = findItem skelObj obj
				
				if ind != 0 do 
				(
					format ("Removing "+skelObj[ind].name+" form nodes to skin to as it's specified in the doNotSkinToMe selection set."+"\n")
					deleteItem skelObj ind
				)
			)			
		)
	)		
	--now we can add all these skelObj nodes into the skin modifier
	select skinMesh
	SetCommandPanelTaskMode mode:#modify			
	modPanel.setCurrentObject $.modifiers[#Skin]
	
	for i = 1 to skelObj.count do --add the bones into the skin modifier
	(				
		boneToAdd = skelObj[i]
		
-- 		if toLower(boneToAdd.name) != "dummy01" then
-- 		(
-- 			if toLower(boneToAdd.name) != "mover" then
-- 			(
-- 				if toLower(boneToAdd.name) != "skel_root" then
-- 				(
		
					boneUpdateInt = undefined
					if i != skelObj.count then
					(
						boneUpdateInt = 0
					)
					else
					(
						--ok we're at the count so we need to refresh
						boneUpdateInt = 1
					)
					
					if boneToAdd != undefined do
					(
						skinOps.addbone skinMod boneToAdd boneUpdateInt
					)
-- 				)
-- 			)
-- 		)
		
	)	
)

fn RSTA_inputSkinData geo =
(
	/**
	FUNTION TO LOAD BONE AND ENVELOPE FILES FOR SKINNED MESHES
	**/
	skinMod = RSTA_GetSkinModifier geo
	
	if skinMod != undefined then
	(
		thisSkinFolder = "c:\\skins"
		maxName = (filterString maxfileName ".")
		maxName = maxName[1]
		thisSkinSubFolder = (geo.name)
		
		slashChar = "\\"
		
		boneFileName = (thisSkinFolder+slashChar+maxName+slashChar+thisSkinSubFolder+".bon")
		skinFileName = (thisSkinFolder+slashChar+maxName+slashChar+thisSkinSubFolder+".env")
		
		bonFiles = getFiles (thisSkinFolder+slashChar+maxName+slashChar+"*.bon")
		skinFiles = getFiles (thisSkinFolder+slashChar+maxName+slashChar+"*.env")
		
		--first clear off existing mod
		if geo.modifiers[#Skin] != undefined do 
		(
			for i = geo.modifiers.count to 1 by -1 do
			(
				if classOf geo.modifiers[i] as string == "Skin" do 
				(
					deleteModifier geo geo.modifiers[i]
				)
			)
		)
		
		--now add a new skin modifier
		addModifier geo (Skin ())
		skinMod.bone_Limit = 4
		skinMod.showNoEnvelopes = on		
		
		--now we'll see if we can find the relevant bon file
		boneFile = undefined 
		for i = 1 to bonFiles.count do 
		(
			if bonFiles[i] == boneFileName do --ok inut the bone data
			(
				--print ("Found bone: "+boneFileName)
				boneFile = bonFiles[i]
				RSTA_inputBonesData geo boneFile
			)
		)
		
		fn RSTA_EnvelopeCallbackFunction =
		(
			/**
			THIS AUTO PRESSES THE LOAD BUTTONS ON THE SKIN ENVELOPE LOADING DIALOG
			**/
			WindowHandle = DialogMonitorOPS.GetWindowHandle()
			theDialogName = UIAccessor.GetWindowText WindowHandle

			if theDialogName != undefined and matchpattern theDialogName pattern:"*Load Envelopes*" do
				UIAccessor.PressButtonByName WindowHandle "Match by Name"	
				
			if theDialogName != undefined and matchpattern theDialogName pattern:"*Load Envelopes*" do
				UIAccessor.PressButtonByName WindowHandle "OK"

			true
		)	
		
		skinFile = undefined
		for i = 1 to skinFiles.count do --ok input the skin data
		(
			if skinFiles[i] == skinFileName do 
			(
				max modify mode
				modPanel.setCurrentObject $.modifiers[#Skin]
				--print ("Found skin: "+skinFileName)
				envFile = skinFiles[i]
				--applySkinning geo skinFile
				DialogMonitorOPS.RegisterNotification RSTA_EnvelopeCallbackFunction  ID:#ANoon_Envelopes
				DialogMonitorOPS.Enabled = true
				
				completeRedraw()
				skinOps.loadEnvelope geo.modifiers[#Skin] envFile

				completeRedraw()

				DialogMonitorOPS.Enabled = false
				DialogMonitorOPS.UnRegisterNotification ID:#ANoon_Envelopes	
				
				
	-- 			print ("Loaded Skin: "+envFile+" onto "+geo.name)			
			)
		)
	)
	else
	(
		format ("Skin modifier not found on "+geo.name+"\n")
	)
)

-- 	fn rsta_saveSkinDataToXml skinMod xmlFile boneListToKeep: = 
-- 	(
-- 		--replace via rsta_saveSkinWeightsToXml?
-- 		thisObj = $
-- 		skinModIndex = 1
-- 		for m = 1 to thisObj.modifiers.count do 
-- 		(
-- 			if thisObj.modifiers[m] == Skin() do 
-- 			(
-- 				skinModIndex = m
-- 			)
-- 		)
-- 		
-- 		boneList = rsta_saveSkinWeightsToXml skinMod xmlFile skinModIndex boneListToKeep:boneListToKeep
-- 		
-- 	-- 			--first we query all the settings
-- 	-- 			local arrayTypes = #()
-- 	-- 			local skinPropValues = #()
-- 	-- 			
-- 	-- 			local propNames = #()
-- 	-- 			
-- 	-- 			for pName in getPropNames skinMod do
-- 	-- 			(
-- 	-- 				if isProperty skinMod pname == true do 
-- 	-- 				(
-- 	-- 					local thisPropValue = getProperty skinMod pName
-- 	-- 					local thisPropClass = classof thisPropValue
-- 	-- 					
-- 	-- 					appendIfUnique arrayTypes thisPropClass
-- 	-- 					--have to do a bit of mucking about here as for some reason theres a max bug where certain properties get returned twice which later fucks the xml writing
-- 	-- 					local propExists = findItem propNames pName
-- 	-- 					
-- 	-- 					if propExists == 0 do 
-- 	-- 					(
-- 	-- 						local thisData = #(pName, thisPropValue, thisPropClass)
-- 	-- 						--format ((thisData as string)+"\n")		
-- 	-- 						appendIfUnique skinPropValues thisData
-- 	-- 					)
-- 	-- 								
-- 	-- 					appendIfUnique propNames pName
-- 	-- 				)
-- 	-- 			)

-- 	-- 			--now get all the bone names
-- 	-- 			local boneList = #()
-- 	-- 			max modify mode
-- 	-- 			
-- 	-- 			modPanel.setCurrentObject skinMod
-- 	-- 			local totalSkinModBones = skinOps.getNumberBones skinMod

-- 	-- 			if totalSkinModBones > 0 then
-- 	-- 			(	
-- 	-- 				for i = 1 to totalSkinModBones do
-- 	-- 				(
-- 	-- 					local thebonename = skinOps.getBoneName skinMod  i 1
-- 	-- 					append boneList theBoneName

-- 	-- 				)
-- 	-- 			)--end if
-- 	-- 				
-- 	-- 			--we dont need to keep an existing version so we'll just blanke delete it.
-- 	-- 			fileExists = doesFileExist xmlFile
-- 	-- 			if fileExists == true do
-- 	-- 			(
-- 	-- 				deleteFile xmlFile
-- 	-- 			)
-- 	-- 			
-- 	-- 			/*build a format class so we indent out output. makes it readable */
-- 	-- 			local xmlFormatter = dotnetobject "System.Xml.XmlWriterSettings"
-- 	-- 			xmlFormatter.IndentChars = "\t"
-- 	-- 			xmlFormatter.Indent = true
-- 	-- 		 
-- 	-- 			/*Instantiate our xml writer class */
-- 	-- 			local XMLWriter = dotnetclass "System.Xml.XmlWriter"
-- 	-- 			
-- 	-- 			XMLWriter = XMLWriter.Create xmlFile xmlFormatter
-- 	-- 		 
-- 	-- 			/*write the start of our document*/
-- 	-- 			XmlWriter.WriteStartDocument()

-- 	-- 			XmlWriter.WriteStartElement("skinInfo") --start scene objects
-- 	-- 			(
-- 	-- 				--now we need to save out the hierarchy data			
-- 	-- 				XmlWriter.WriteStartElement("skinnedBones") --start skelton objects
-- 	-- 				(
-- 	-- 					for sB = 1 to boneList.count do 
-- 	-- 					(
-- 	-- 						if boneListToKeep != unsupplied then
-- 	-- 						(
-- 	-- 							sBone = boneList[sB]
-- 	-- 							if findItem boneListToKeep sBone != 0 do
-- 	-- 							(
-- 	-- 								XMLWriter.WriteStartElement("BoneName")
-- 	-- 									
-- 	-- 									XmlWriter.WriteAttributeString ("value") sBone
-- 	-- 								XmlWriter.WriteEndElement() 
-- 	-- 							)
-- 	-- 						)
-- 	-- 						else
-- 	-- 						(
-- 	-- 							XMLWriter.WriteStartElement("BoneName")
-- 	-- 								sBone = boneList[sB]
-- 	-- 								XmlWriter.WriteAttributeString ("value") sBone
-- 	-- 							XmlWriter.WriteEndElement() 					
-- 	-- 						)
-- 	-- 					)
-- 	-- 				)
-- 	-- 				XmlWriter.WriteEndElement() --end object		
-- 	-- 				
-- 	-- 				XmlWriter.WriteStartElement("skinParameters") --start skin objects
-- 	-- 				(
-- 	-- 					for sP = 1 to skinPropValues.count do 
-- 	-- 					(
-- 	-- 						skinProp = skinPropValues[sP]
-- 	-- 						elemName = (skinProp[1] as string)
-- 	-- 						XMLWriter.WriteStartElement(elemName)
-- 	-- 							
-- 	-- 							valueName = "value"
-- 	-- 							valueValue = (with printAllElements on skinProp[2] as string)
-- 	-- 		-- 				valueValue = skinProp[2]
-- 	-- 							XmlWriter.WriteAttributeString valueName valueValue
-- 	-- 						
-- 	-- 							typeName = "type"
-- 	-- 							typeValue = (skinProp[3] as string)
-- 	-- 							XmlWriter.WriteAttributeString typeName typeValue
-- 	-- 						XmlWriter.WriteEndElement() 
-- 	-- 					)
-- 	-- 						
-- 	-- 				)
-- 	-- 				/* write the tail of the xml document */
-- 	-- 				XmlWriter.WriteEndElement() --end skinParameters
-- 	-- 				

-- 	-- 			)	
-- 	-- 			XmlWriter.WriteEndElement() --end scene
-- 	-- 			XmlWriter.WriteEndDocument()
-- 	-- 			XmlWriter.Close()
-- 	-- 			format ("Saved "+xmlFile+"\n")	
-- 	-- 			
-- 	-- 		-- 	for Art in arrayTypes do 
-- 	-- 		-- 	(
-- 	-- 		-- 		format ("type: "+(art as string)+"\n")
-- 	-- 		-- 	)
-- 	-- 			return boneList
-- 	)	

fn RSTA_outputSkinBoneData geo output_Name = 
(
	/**
	FUNCTION TO SAVE A CUSTOM BON FILE WHICH SIMPLY LISTS ALL BONES USED IN SKIN MODIFIER ON geo
	**/
	
	local currSel = selection as array

	local skinMod = geo.modifiers[#Skin]
	
	modPanel.setCurrentObject skinMod
	
	xmlFile = output_Name

	boneList = rsta_saveSkinDataToXml skinMod xmlFile
	
	select currSel
	
	return boneList
)


FN RSTA_outputSkinWeightData geo =
(
	/**
	FUNCTION WHICH TRIGGERS SAVING OF ENVELOPES AND BON FILES FOR geo
	**/
	
	--messagebox ("Firing RSTA_outputSkinWeightData")
	
-- 	local skinMod = geo.modifiers[#Skin]
	local skinMod = RSTA_GetSkinModifier geo
	if skinMod != undefined then
	(

		local skinModFolder = "c:\\skins\\"
		local skinModSubFolder = (filterstring maxfilename ".")
		local skinModSubFolder = (skinModSubFolder[1]+"\\")
		makeDir (skinModFolder+skinModSubFolder)
		max modify mode
		select geo
		modPanel.setCurrentObject $.modifiers[#Skin]

		local skinFileName = (skinModFolder+skinModSubFolder+geo.name+".env")
		--now we'll try and delete the existing env file first
		local skinFiles = getFiles (skinModFolder+skinModSubFolder+"*.env")
		for i = skinFiles.count to 1 by -1 do 
		(
			if skinFiles[i] == skinFileName do
			(
				--ok we delete the existing file
				deleteFile skinFiles[i]
			)
		)
		
		skinOps.saveEnvelope skinMod skinFileName
		local output_name = ("c:/skins/"+skinModSubFolder+geo.name+".bon")
		RSTA_outputSkinBoneData geo output_name 
-- 		print ("Bone data output for "+geo.name+". Saved in "+output_Name)
-- 		print ("Skin data output for "+geo.name+". Saved in "+(skinModFolder+skinModSubFolder+geo.name+".env"))
	)
	else
	(
		format ("Skin modifier not found on "+geo.name+"\n")
	)	
)

fn RSTA_buildMoverNode = 
(
	/**
	FUNCTION TO BUILD THE MOVER GEO
	**/
	
	moverNode = Circle name:"mover" radius:0.4 pos:[0,0,0] isSelected:on
	moverNode.render_displayRenderMesh  = false
	moverNode.rotation = (quat 0 0 0.0993197 0.995056)
	moverNode.steps = 3


	modPanel.addModToSelection (Edit_Poly ()) ui:on
	toolMode.coordsys #view
	subobjectLevel = 4
		
	moverNode.modifiers[#Edit_Poly].SetSelection #Face #{}
	moverNode.modifiers[#Edit_Poly].Select #Face #{1}
	moverNode.modifiers[#Edit_Poly].SetOperation #ExtrudeFace
	moverNode.modifiers[#Edit_Poly].extrudeFaceHeight = 0.101689
	moverNode.modifiers[#Edit_Poly].Commit ()
		
	moverNode.modifiers[#Edit_Poly].SetSelection #Face #{}
	moverNode.modifiers[#Edit_Poly].Select #Face #{10}
	moverNode.modifiers[#Edit_Poly].SetOperation #ExtrudeFace
	moverNode.modifiers[#Edit_Poly].extrudeFaceHeight = 0.120776
	moverNode.modifiers[#Edit_Poly].Commit ()

	moverNode.modifiers[#Edit_Poly].SetSelection #Face #{}	
	moverNode.modifiers[#Edit_Poly].Select #Face #{1}
	moverNode.modifiers[#Edit_Poly].SetOperation #ExtrudeFace
	moverNode.modifiers[#Edit_Poly].extrudeFaceHeight = 1.89768
	moverNode.modifiers[#Edit_Poly].Commit ()
	subobjectLevel = 0	

	moverNode.boxmode = on

	moverNode.pivot = [0,0,1]
	
	resetXform moverNode
	
	collapseStack moverNode	
	
	return moverNode
)

fn RSTA_addSkinToMesh meshToSkin =
(
	local rootObj = getNodeByName "Dummy01"
	
	if rootObj == undefined then 
	(
		format ("Dummy01 not present. We cannot skin this mesh."+"\n")
		messagebox ("Dummy01 not present. We cannot skin this mesh.") beep:true
	)
	else
	(
		local rootHierarchyArray = #() --array of all chidlren of root Obj

		rootHierarchyArray = RSTA_getAllChildren rootObj arr:rootHierarchyArray#()

-- 		append rootHierarchyArray rootObj --need to add in rootObj as this doesnt get picked up by the RSTA_getAllChildren		
		
		nodesToNotSkinTo = #( --array of bones we never want to skin to
			"mover"
			)
		
		
		node_bonelist = #()
		
		for obj in rootHierarchyArray do 
		(
			skinThis = true
			obNameLength = obj.name.count
			
			if (substring obj.name (obNameLength - 2) 3) != "NUB" do 
			(
				for dontSkin in nodesToNotSkinTo do 
				(
					if (toLower obj.name) == dontSkin do 
					(
						skinThis == false
					)
				)
				
				if skinThis == true do
				(
					append node_bonelist obj
				)
			)
		)	
		
		
		if node_bonelist.count > 0 do 
		(		
			modPanel.addModToSelection (Skin ()) ui:on
			meshToSkin.modifiers[#Skin].bone_Limit = 4
			meshToSkin.modifiers[#Skin].showNoEnvelopes = on
					
			for wbone = 1 to node_bonelist.count do
			(
				--print wbone
				try (skinOps.addBone meshToSkin.modifiers[#Skin] node_bonelist[wbone] 1) catch ()
			)	

			format ("Added "+(node_bonelist.count as string)+" bones to "+meshToSkin.name+"\n")
			
			-- Set the Attributes:
			indexIsDynamic = GetAttrIndex "Gta Object" "Is Dynamic"
			DynamicGet = GetAttr meshToSkin indexIsDynamic
			DynamicGet = SetAttr meshToSkin indexIsDynamic true
		)
	)
)

fn RSTA_GetFaceTransform obj faceNo = 
(
	/*** 
		Function to get the centre of a face 
		Takes an object and a face index
		Returns the position of each face and the face normal as transform
	***/	
	returnFaceData = undefined
	
	theNormal = undefined
	
	if classOf obj == Editable_Poly then
	(	
		thePosition = polyop.getFaceCenter obj faceNo
		theNormal = polyop.getFaceNormal obj faceNo
	-- 		theNormalTransform = matrixFromNormal theNormal
	-- 		theNormalTransform.row4 = thePosition
	-- 		returnFaceData = theNormalTransform
	)

	if classOf obj == Editable_Mesh then
	(	
		thePosition = meshop.getFaceCenter obj faceNo
		theNormal = getFaceNormal obj faceNo
	-- 		theNormalTransform = matrixFromNormal theNormal
	-- 		theNormalTransform.row4 = thePosition
	-- 		returnFaceData = theNormalTransform
	)
		
		theNormalTransform = matrixFromNormal theNormal
		theNormalTransform.row4 = thePosition
		returnFaceData = theNormalTransform
	
	
	return returnFaceData
)	

fn RSTA_addDummyData = 
(
	
	-- WILL ADD USER DEFINED PROPERTY DATA TO THE DUMMY NODE
	-- USEFUL FOR TRACKING THE SOURCE OF AN EXPORTED FBX
	-- I.E. THE FULL FILE PATH, USER AND TIMEDATE
	
	format ("Adding max data to dummy node")
	
	obj = getNodeByName "Dummy01"
	
	if obj == undefined do 
	(
		format "We are about to crash. We could not find Dummy01. Please check the top most node of your skeletal hierarchy is named correctly.\n"
		messagebox "We are about to crash. We could not find Dummy01. Please check the top most node of your skeletal hierarchy is named correctly." beep:true title:"ERROR!"
		
		break()
	)
	
	fileNameStr = ("filename = "+ (maxFilePath + maxFileName)+"\r\n")
	timeStampStr = ("timestamp = " +((localTime) as string)+"\r\n")
	userStr = ("user = " +(RsUserGetUserName())+"\r\n")
	
	addFileName = false
	addtimeStamp = false
	addUserStr = false
		
	existingUdp = getUserProp obj "filename"

	if existingUdp != undefined then
	(
		format ("Found udp for filename: "+existingUdp+"\n")
		setUserProp obj "filename" (maxFilePath + maxFileName)
	)
	else
	(
		addFileName = true
	)
	
	existingUdp = getUserProp obj "timestamp"

	if existingUdp != undefined then
	(
		format ("Found udp for timestamp: "+existingUdp+"\n")
		setUserProp obj "timestamp" ((localTime) as string)
	)
	else
	(
		addtimeStamp = true
	)
	
	existingUdp = getUserProp obj "user"

	if existingUdp != undefined then
	(
		format ("Found udp for user: "+existingUdp+"\n")
		setUserProp obj "user" (RsUserGetUserName())
	)
	else
	(
		addUserStr = true
	)
	
	currentudp = getUserPropBuffer obj
		
	if addFileName == true do
	(
		newUdp = (currentUdp+"\r\n"+fileNameStr)
		setUserPropBuffer obj newUdp
	)
	
	currentudp = getUserPropBuffer obj
		
	if addtimeStamp == true do
	(
		newUdp = (currentUdp+"\r\n"+timeStampStr)
		setUserPropBuffer obj newUdp
	)	

	currentudp = getUserPropBuffer obj
		
	if addUserStr == true do
	(
		newUdp = (currentUdp+"\r\n"+userStr)
		setUserPropBuffer obj newUdp
	)			
)

fn RSTA_ResetScaleOfSelectedBones convertNegativeStretch dummyToScale =
(
	/**
	------- function to reset scale of selected bones ------
		--modified from "C:\3dsMax2012\3ds Max 2012\UI\MacroScripts\Macro_BoneAdjustmentsTools.mcr"
	**/
	
	fn correctNegativeStretch bone ask =
	(
		/**
		------- function to correct for the negative stretch -------
			--modified from "C:\3dsMax2012\3ds Max 2012\UI\MacroScripts\Macro_BoneAdjustmentsTools.mcr"
		**/
		local axisIndex, ooscale
		case bone.boneAxis of
		(
			#X: axisIndex = 1
			#Y: axisIndex = 2
			#Z: axisIndex = 3
		)
		
		ooscale = bone.objectOffsetScale
-- 		if (ooscale[axisIndex] < 0) and ((not ask) or (queryBox ~QUERYBOX_CORRECT_NEGATIVE_STRETCH_CAPTION~ title:bone.Name)) do
		if (ooscale[axisIndex] < 0) do
		(
			ooscale[axisIndex] = -ooscale[axisIndex]
			axisIndex = axisIndex+2
			if axisIndex > 3 do axisIndex = axisIndex-3
			ooscale[axisIndex] = -ooscale[axisIndex]
			bone.objectOffsetScale = ooscale
		)
	)	
	
	local currsel = selection as array
	
	select dummyToScale
	
	-- define the bone structure that contains the bone and its level in the hierarchy
	struct BoneLevel (index, level)
	local bones     = #()

	-- fill the array of bone structures. intialize the hierarchy level with 0
	for i = 1 to selection.count do
	(
		bones[i] = BoneLevel i 0		
	)

	-- calculate the hierarchy level for each bone in bones array. the hierarchy level
	-- is the number of ancestors between the current bone and the root node
	for i = 1 to bones.count do
	(
	  local node = selection[bones[i].index]
	  local n    = 0
	  do
	  (
		n    = n + 1
		node = node.parent
	  ) while (node != undefined)
	  bones[i].level = n
	)

	-- sort the bones array by the hierarchy level
	qsort bones (fn myLevel v1 v2 = (v1.level - v2.level))

	-- reset scale for all bones in the bones array
	--print "***resetting***"
	for i = 1 to bones.count do
	(
		--print "----"
		--print bones[i]
		--print selection[bones[i].index]
		ResetScale selection[bones[i].index]
		if convertNegativeStretch do correctNegativeStretch selection[bones[i].index] false
	)

	select currsel
)

fn RSTA_scaleDummytoBoundingBox dummyToScale dummyToMatchData = 
(
	/**
	FUNCTION TO COMPARE BOUNDING BOXES OF DUMMY OBJECTS AND MAKE ONE MATCH THE OTHER
	DUE TO THE FACT THEY ARE ABLE TO HAVE XFORMS FROZEN BUT MAINTAIN SAME BOXSIZE PARAMS.
	**/
	local currSel = selection as array
	
-- 	local dtsPos = dummyToScale.position
-- 	local dtsRot = dummyToScale.rotation
-- 	local dtsParent = dummyToScale.parent
	
	local dtsChildren = #()
	
	if dummyToScale.children.count != 0 do
	(
		for obj in dummyToScale.children do 
		(
			append dtsChildren obj
		)
	)
	
	local tmpDummy = point pos:[0,0,0] isSelected:off name:"tmpDummy"
	tmpDummy.transform = dummyToScale.transform
	dtsChildren.parent = tmpDummy
	
-- 	local dtmBound = nodeGetBoundingBox dummyToMatch (matrix3 1)
	dtmBound = dummyToMatchData
	
	--format ("bound to match = "+(dtmBound as string)+"\n")
	
	local dtsBound = nodeGetBoundingBox dummyToScale (matrix3 1)
	
-- 		format (dummyToScale.name+" bound = "+(dtsBound as string)+"\n")
	
	local dtmBoundX = dtmBound[2][1] - dtmBound[1][1]
	local dtmBoundY = dtmBound[2][2] - dtmBound[1][2]
	local dtmBoundZ = dtmBound[2][3] - dtmBound[1][3]	
	
	local dtsBoundX = dtsBound[2][1] - dtsBound[1][1]
	local dtsBoundY = dtsBound[2][2] - dtsBound[1][2]
	local dtsBoundZ = dtsBound[2][3] - dtsBound[1][3]

	local multVx = dtmBoundX / 100
		local pcX = dtmBoundX * multvX --convert it into a %age
			local diffX = abs (dtmBoundX / dtsBoundX) --get the difference between the bound sizes
-- 				format ("diffX: "+(diffX as string)+"\n")
	local multvY = dtmBoundY / 100.0
		local pcY = dtmBoundY * multVy --convert it into a %age
			local diffy = abs (dtmBoundy / dtsBoundY) --get the difference between the bound sizes
-- 				format ("diffY: "+(diffY as string)+"\n")				
	local multvz = dtmBoundz / 100
		local pcz = dtmBoundz * multVz --convert it into a %age
			local diffz = abs (dtmBoundz / dtsBoundz )--get the difference between the bound sizes
-- 				format ("diffZ: "+(diffZ as string)+"\n")
	--now we'll scale the dummytoScale
	
	dummyToScale.scale = ([(dummyToScale.scale[1] * (diffX * 100)) , (dummyToScale.scale[2] * (diffy * 100)), (dummyToScale.scale[3] * (diffz * 100))] / 100)
	
	--now we need to reset the scale
	
	convertNegativeStretch = true
	RSTA_ResetScaleOfSelectedBones convertNegativeStretch dummyToScale
	
	dtsChildren.parent = dummyToScale
	
	delete tmpDummy
	
	select currSel 
)

fn RSTA_populateBoneTagMappingArray mappingXmlFile = 
(
	-- Populate mapping lookup arrays from a project specific XML file	
	
	-- Make sure the predefined arrays are empty
	tagDataArray = #(
	#(), --boneTagArray 
	#() --BoneNameArray
	)
	
	-- boneMapList =#() -- safe to delete?
	
	
	-- Define the XML file
	xmlDoc = XmlDocument()	
	xmlDoc.init()
	xmlDoc.load mappingXmlFile
	xmlRoot = xmlDoc.document.DocumentElement
	
	format ("Parsing bone tags from "+(mappingXmlFile as string)+"\n")
	-- Parse the XML
	-- This could be looped I suspect
	if xmlRoot != undefined then 
	(		
		dataElems = xmlRoot.childnodes
	
		for i = 0 to (dataElems.Count - 1 ) do 
		(
			dataElement = dataElems.itemof(i)
			
			-- Look for ped bones
			if dataelement.name == "peds" then 
			(
				-- Look for the bones ids
				boneElems = dataelement.childnodes
				
				for b = 0 to (boneElems.Count - 1 ) do 
				(
					boneElement = boneElems.itemof(b)
					
					-- If we've found the bone ids, populate the struct
					if boneElement.name == "boneids" then 
					(
						boneTagElems = boneElement.childnodes
						
						for bt = 0 to (BoneTagElems.Count - 1 ) do 
						(						
							boneTagElement = boneTagElems.itemof(bt)
							
							nameattr = boneTagElement.Attributes.ItemOf("name")
							tagattr = boneTagElement.Attributes.ItemOf("id")
							
							append tagDataArray[1] tagattr.value	
							append tagDataArray[2] nameattr.value
							
-- 							format ("name: "+nameAttr.value+" tag: "+tagAttr.value+"\n")
							
						)
					) -- end bone elements
				)
			)-- end ped data elements
		)		
	)-- end xmlfound
	return tagDataArray
)

fn RSTA_findBoneTag bonename tagDataArray = 
(
	-- Given a bone name string, perform a lookup to find the bonetag.
	-- This lets us assign sensible project specific bone tags
	
	boneNameArray = tagDataArray[2]
	boneTagArray = tagDataArray[1]
	foundtag ="UNKNOWN" -- Set the default bonetag to be unknown. This is useful for bug tracking
	
	for bonecount = 1 to boneTagArray.count do 
	(
		if boneNameArray[bonecount] == bonename then 
		(
			foundtag=boneTagArray[bonecount]
		)
	)	
	
-- 		if foundTag == "UNKNOWN" do
-- 		(
-- 	-- 		foundTag = boneName
-- 			format ("Tag for "+boneName+" is UNKNOWN\n")
-- 		)
-- 	
-- 	format ("Tag for "+boneName+" == "+foundTag+"\n")
	return foundtag -- return the tag.
)	

fn RSTA_getNodeByNameWildcard nameString = 
(
	thisNode = undefined
	for o in objects do
	(
		nameLength = nameString.count

		thisName = nameString as Name

			ObjectName = ((substring (o.name) 1 nameLength) as Name)

			if objectName == thisName do
			(
				thisNode = o
			)
	)
	
	return thisNode
)	

fn removeAllKeys objArray = 
(
	/*
	WILL REMOVE ALL KEYFRAMES FROM OBJECTS CONTAINED IN THE ARRAY objArray
	*/
	createDialog progBar width:300 height:30
	
	for fb in objArray do
	(
-- 		print ("deleting keys from "+fb.name)
		deleteKeys fb.controller 
		iVal = finditem objArray fb
		progBar.prog.value = (100.*iVal/objArray.count)
	)
	
	destroyDialog progBar	
)

fn AlignPivotTo Obj Trgt =
(
	--will align the pivot of obj to match that on tgt
	--will also set the orientation of the pivot too
	
	-- Get matrix from object
	if classOf Trgt != matrix3 then Trgt = Trgt.transform

	-- Store child transforms
	local ChldTms = in coordSys Trgt ( for Chld in Obj.children collect Chld.transform )

	-- Current offset transform matrix
	local TmScale = scaleMatrix Obj.objectOffsetScale
	local TmRot = Obj.objectOffsetRot as matrix3
	local TmPos = transMatrix Obj.objectOffsetPos
	local TmOffset = TmScale * TmRot * TmPos

	-- New offset transform matrix
	TmOffset *= obj.transform * inverse Trgt

	-- Apply matrix
	Obj.transform = Trgt

	-- Restore offsets
	Obj.objectOffsetPos = TmOffset.translation
	Obj.objectOffsetRot = TmOffset.rotation
	Obj.objectOffsetScale = TmOffset.scale

	-- Restore child transforms
	for i = 1 to Obj.children.count do Obj.children[i].transform = ChldTms[i] * inverse Trgt * Obj.transform
)

fn RSTA_createBoneAtFaceCentre obj faceNo boneName isFace alignToNormal createAsBone buildOneBone = 
(
	
	--THIS WILL LOOK FOR POLYGONE SPECIFIED BY faceNo
	--ON OBJECT obj AND ALIGN THE X (LENGTH) ALONG THE FACE NORMAL
	--AND FORCE THE y TO BE AS CLOSE TO WORLD UP AS POSSIBLE
	--BONE WILL BE NAMED BY THE SUPPLIED boneName STRING
	

	--if isFace == true then its a face so we do all this, otherwise we align to vertex normal
	--need to also figure out how to get an average normal if faceNo.count > 1
		
	fn rsta_getNormalFromEpolyVert obj vert =
	(
		local vertFaces = polyOp.getFacesUsingVert obj vert
		local tNormal = [0,0,0]; for i in vertFaces do tNormal += polyOp.getFaceNormal obj i
		tNormal / vertFaces.numberSet
		
		return normalize (tNormal)
	)
	
	if buildOneBone == true then
	(		
		local nodesToDelete = #() --used to store the ancillary objects we make to make the transormations easier to visualize which we can later delete
		local pointPos = undefined
		local theNormal = undefined		
		
		if isFace == true then
		(		
			--need to loop thru the faceNo array then we can get the average position and the average normal

			local lcl_pointpos = #()
			local lcl_theNormal = #()
			
			for f = 1 to faceNo.count do 
			(
				if classof obj == Editable_Poly then
				(
					local l_pointPos = polyOp.getFaceCenter obj faceNo[f]
					local l_theNormal = polyop.getFaceNormal obj faceNo[f]
					
					append lcl_pointpos l_pointpos
					append lcl_theNormal l_theNormal
				)
				else
				(
					if classOf obj == Editable_Mesh then
					(
						local l_pointPos = meshop.getFaceCenter obj faceNo[f]
						local l_theNormal = getFaceNormal obj faceNo[f]
						
						append lcl_pointpos l_pointpos
						append lcl_theNormal l_theNormal					
					)
				)
			)
			
			pointPos = 0
			thenormal = [0,0,0]
			for f = 1 to lcl_Pointpos.count do 
			(
				pointPos = pointpos + lcl_Pointpos[f] 
				theNormal = theNormal + lcl_theNormal[f]
			)
			
			pointpos = pointpos / lcl_Pointpos.count
			
			theNormal[1] = (theNormal[1] / lcl_theNormal.count)
			theNormal[2] = (theNormal[2] / lcl_theNormal.count)
			theNormal[3] = (theNormal[3] / lcl_theNormal.count)
		)
		else
		(
			--ok its a vertex
			local lcl_pointpos = #()
			local lcl_theNormal = #()
			
			for f = 1 to faceNo.count do 
			(
				if classof obj == Editable_Poly then
				(
					local l_pointPos = polyop.getVert obj faceNo[f]
					local l_theNormal = rsta_getNormalFromEpolyVert obj faceNo[f]
					
					append lcl_pointpos l_pointpos
					append lcl_theNormal l_theNormal
				)
				else
				(
					if classOf obj == Editable_Mesh then
					(
						local l_pointPos = getVert obj faceNo[f]
						local l_theNormal = getNormal obj faceNo[f]
						
						append lcl_pointpos l_pointpos
						append lcl_theNormal l_theNormal					
					)
				)
			)
			
			pointPos = 0
			thenormal = [0,0,0]
			for f = 1 to lcl_Pointpos.count do 
			(
				pointPos = pointpos + lcl_Pointpos[f] 
				theNormal = theNormal + lcl_theNormal[f]
			)
			
			pointpos = pointpos / lcl_Pointpos.count
			
			theNormal[1] = (theNormal[1] / lcl_theNormal.count)
			theNormal[2] = (theNormal[2] / lcl_theNormal.count)
			theNormal[3] = (theNormal[3] / lcl_theNormal.count)
		)			
		
		if alignToNormal == true then
		(
			centreNodeTransform = matrixFromNormal theNormal
			
			centreNode = point pos:pointPos name:"centreNode"
				append nodesToDelete centreNode
			centreNode.transform = centreNodeTransform
			centreNode.position = pointPos --reset the position back to the centre
				centreNodeChild = point name:"centreNodeChild"
					append nodesToDelete centreNodeChild
				centreNodeChild.transform = centreNode.transform
				centreNodeChild.parent = centreNode
				in coordsys parent centreNodeChild.position = [0,0,1]
			
			local down = getNodeByName ("down")
			if down == undefined do 
			(
				down = point name:("down")
			)	
			append nodesToDelete down
			--1) CREATE A NODE THAT IS OFFSET FROM ORIGIN AT PARENTS X POSITION AND ZERO IN OTHERS
			down.position = [0,0,0]
			down.position = [centreNode.position[1],0,0]
			
			--2) GET WORLD OFFSET CHILD POSITION BY SUBTRACTING THE POSITION OF THE DOWN NODE FROM THE PARENT POSITION
			local childPos 	= normalize (centreNodeChild.position - down.position)	

			--3) GET THE PARENT POSITION RELATIVE TO WORLD BY ALSO SUBTRACTING DOWN FROM THE PARENT POSITION
			local parentPos = normalize (centreNode.position - down.position)

			--4) GET THE X VECTOR BY NORMALIZING THE DIFFERENCE OF  PARENTPOS FROM CHILDPOS
			local xVect 	= normalize ( (centreNodeChild.position - down.position) - (centreNode.position - down.position)) --vector along length of bone
				
			--5) GET THE Z VECTOR BY DOING A CROSS PRODUCT OF CHILDPOS AND PARENTPOS 
			--(IE THE NORMAL FROM THE PLANE OF THE PARENTPOS, CHILDPOS AND THE ORIGIN)
			local zVect 	= normalize ( cross childPos parentPos ) --vector out to sides	

			--6)GET THE YVECTOR BY DOING A CROSS PRODUCT OF ZVECT AND XVECT
			--IE THE NORMAL OF THE PLANE COMPRISED FROM ZVECT XVECT AND ORIGIN
			local yVect = normalize ( cross zVect xVect   ) --vector above/below bone
				
			--7) GET THE Z VECTOR AGAIN BY DOING A CROSS PRODUCT OF XVECTOR ND YECTOR 
			-- IE THE NORMAL OF THE PLANE MADE BY XVECT YVECT AND ORIGIN
			-- THIS HAS TO BE DONE TO REMOVE ANY TWIST WHICH MAY HAVE BEEN INTRODUCED BY EARLIER CHANGES TO YVECT
			zVect = (cross xVect yVect ) --redo this again to remove any squint introduced by the opposite node 		
			
			xVectNode = getNodeByName ("xVect")
			if xVectNode == undefined do 
			(
				xVectNode = point name:("xVect")
			)
			append nodesToDelete xVectNode
			
			yVectNode = getNodeByName ("yVect")
			if yVectNode == undefined do 
			(
				yVectNode = point name:("yVect")
			)
			append nodesToDelete yVectNode
			
			zVectNode = getNodeByName ("zVect")
			if zVectNode == undefined do 
			(
				zVectNode = point name:("zVect")
			)	
			append nodesToDelete zVectNode
			
			xVectNode.position = xVect

			yVectNode.position = -yVect

			zVectNode.position = zVect

			zaxis = [0,-1,0]

			local newBone = undefined
			if createAsBone == true then
			(
				newBone = BoneSys.createBone [0,0,0] [1,0,0] zaxis
				
				newBone.length = distance xVect down.position
			)
			else
			(
				newBone = Point pos:[0,0,0] size:0.1 centermarker:false axistripod:false cross:true box:false constantscreensize:false drawontop:false
			)
			newBone.name = boneName
			
			newBone.position = pointPos

			newBone.transform = matrix3 xVectNode.position yVectNode.position -zVectNode.position centreNode.position	

		)
		else
		(		
			zaxis = [0,-1,0]
			
			local newBone = undefined
			if createAsBone == true then
			(
				newBone = BoneSys.createBone [0,0,0] [1,0,0] zaxis
			)
			else
			(
				newBone = Point pos:[0,0,0] size:0.1 centermarker:false axistripod:false cross:true box:false constantscreensize:false drawontop:false
			)

			newBone.name = boneName
			
			newBone.rotation = (quat 0 0 0 1)		
			newBone.position = pointPos		
		)
		
		delete nodesToDelete
	)
	else
	(
		--ok we need to build a bone per selected item
		
		for fNo = 1 to FaceNo.count do 
		(
			local nodesToDelete = #() --used to store the ancillary objects we make to make the transormations easier to visualize which we can later delete
			local pointPos = undefined
			local theNormal = undefined			
			
			indivFaceNo = #(FaceNo[fNo] )
		
			if isFace == true then
			(		
				--need to loop thru the faceNo array then we can get the average position and the average normal

				local lcl_pointpos = #()
				local lcl_theNormal = #()
				
				for f = 1 to indivFaceNo.count do 
				(
					if classof obj == Editable_Poly then
					(
						local l_pointPos = polyOp.getFaceCenter obj indivFaceNo[f]
						local l_theNormal = polyop.getFaceNormal obj indivFaceNo[f]
						
						append lcl_pointpos l_pointpos
						append lcl_theNormal l_theNormal
					)
					else
					(
						if classOf obj == Editable_Mesh then
						(
							local l_pointPos = meshop.getFaceCenter obj indivFaceNo[f]
							local l_theNormal = getFaceNormal obj indivFaceNo[f]
							
							append lcl_pointpos l_pointpos
							append lcl_theNormal l_theNormal					
						)
					)
				)
				
				pointPos = 0
				thenormal = [0,0,0]
				for f = 1 to lcl_Pointpos.count do 
				(
					pointPos = pointpos + lcl_Pointpos[f] 
					theNormal = theNormal + lcl_theNormal[f]
				)
				
				pointpos = pointpos / lcl_Pointpos.count
				
				theNormal[1] = (theNormal[1] / lcl_theNormal.count)
				theNormal[2] = (theNormal[2] / lcl_theNormal.count)
				theNormal[3] = (theNormal[3] / lcl_theNormal.count)
			)
			else
			(
				--ok its a vertex
				local lcl_pointpos = #()
				local lcl_theNormal = #()
				
				for f = 1 to indivFaceNo.count do 
				(
					if classof obj == Editable_Poly then
					(
						local l_pointPos = polyop.getVert obj indivFaceNo[f]
						local l_theNormal = rsta_getNormalFromEpolyVert obj indivFaceNo[f]
						
						append lcl_pointpos l_pointpos
						append lcl_theNormal l_theNormal
					)
					else
					(
						if classOf obj == Editable_Mesh then
						(
							local l_pointPos = getVert obj indivFaceNo[f]
							local l_theNormal = getNormal obj indivFaceNo[f]
							
							append lcl_pointpos l_pointpos
							append lcl_theNormal l_theNormal					
						)
					)
				)
				
				pointPos = 0
				thenormal = [0,0,0]
				for f = 1 to lcl_Pointpos.count do 
				(
					pointPos = pointpos + lcl_Pointpos[f] 
					theNormal = theNormal + lcl_theNormal[f]
				)
				
				pointpos = pointpos / lcl_Pointpos.count
				
				theNormal[1] = (theNormal[1] / lcl_theNormal.count)
				theNormal[2] = (theNormal[2] / lcl_theNormal.count)
				theNormal[3] = (theNormal[3] / lcl_theNormal.count)
			)			
			
			if alignToNormal == true then
			(
				centreNodeTransform = matrixFromNormal theNormal
				
				centreNode = point pos:pointPos name:"centreNode"
					append nodesToDelete centreNode
				centreNode.transform = centreNodeTransform
				centreNode.position = pointPos --reset the position back to the centre
					centreNodeChild = point name:"centreNodeChild"
						append nodesToDelete centreNodeChild
					centreNodeChild.transform = centreNode.transform
					centreNodeChild.parent = centreNode
					in coordsys parent centreNodeChild.position = [0,0,1]
				
				local down = getNodeByName ("down")
				if down == undefined do 
				(
					down = point name:("down")
				)	
				append nodesToDelete down
				--1) CREATE A NODE THAT IS OFFSET FROM ORIGIN AT PARENTS X POSITION AND ZERO IN OTHERS
				down.position = [0,0,0]
				down.position = [centreNode.position[1],0,0]
				
				--2) GET WORLD OFFSET CHILD POSITION BY SUBTRACTING THE POSITION OF THE DOWN NODE FROM THE PARENT POSITION
				local childPos 	= normalize (centreNodeChild.position - down.position)	
				
				--3) GET THE PARENT POSITION RELATIVE TO WORLD BY ALSO SUBTRACTING DOWN FROM THE PARENT POSITION
				local parentPos = normalize (centreNode.position - down.position)
				
				--4) GET THE X VECTOR BY NORMALIZING THE DIFFERENCE OF  PARENTPOS FROM CHILDPOS
				local xVect 	= normalize ( (centreNodeChild.position - down.position) - (centreNode.position - down.position)) --vector along length of bone
					
				--5) GET THE Z VECTOR BY DOING A CROSS PRODUCT OF CHILDPOS AND PARENTPOS 
				--(IE THE NORMAL FROM THE PLANE OF THE PARENTPOS, CHILDPOS AND THE ORIGIN)
				local zVect 	= normalize ( cross childPos parentPos ) --vector out to sides	
					
				--6)GET THE YVECTOR BY DOING A CROSS PRODUCT OF ZVECT AND XVECT
				--IE THE NORMAL OF THE PLANE COMPRISED FROM ZVECT XVECT AND ORIGIN
				local yVect = normalize ( cross zVect xVect   ) --vector above/below bone
					
				--7) GET THE Z VECTOR AGAIN BY DOING A CROSS PRODUCT OF XVECTOR ND YECTOR 
				-- IE THE NORMAL OF THE PLANE MADE BY XVECT YVECT AND ORIGIN
				-- THIS HAS TO BE DONE TO REMOVE ANY TWIST WHICH MAY HAVE BEEN INTRODUCED BY EARLIER CHANGES TO YVECT
				zVect = (cross xVect yVect ) --redo this again to remove any squint introduced by the opposite node 		
				
				xVectNode = getNodeByName ("xVect")
				if xVectNode == undefined do 
				(
					xVectNode = point name:("xVect")
				)
				append nodesToDelete xVectNode
				
				yVectNode = getNodeByName ("yVect")
				if yVectNode == undefined do 
				(
					yVectNode = point name:("yVect")
				)
				append nodesToDelete yVectNode
				
				zVectNode = getNodeByName ("zVect")
				if zVectNode == undefined do 
				(
					zVectNode = point name:("zVect")
				)	
				append nodesToDelete zVectNode
				
				xVectNode.position = xVect
				
				yVectNode.position = -yVect
				
				zVectNode.position = zVect
				
				zaxis = [0,-1,0]
				
				local newBone = undefined
				if createAsBone == true then
				(
					newBone = BoneSys.createBone [0,0,0] [1,0,0] zaxis
					
					newBone.length = distance xVect down.position
				)
				else
				(
					newBone = Point pos:[0,0,0] size:0.1 centermarker:false axistripod:false cross:true box:false constantscreensize:false drawontop:false
				)
				newBone.name = boneName
				
				newBone.position = pointPos
				
				newBone.transform = matrix3 xVectNode.position yVectNode.position -zVectNode.position centreNode.position	
			)
			else
			(		
				zaxis = [0,-1,0]
				
				local newBone = undefined
				if createAsBone == true then
				(
					newBone = BoneSys.createBone [0,0,0] [1,0,0] zaxis
				)
				else
				(
					newBone = Point pos:[0,0,0] size:0.1 centermarker:false axistripod:false cross:true box:false constantscreensize:false drawontop:false
				)

				newBone.name = boneName
				
				newBone.rotation = (quat 0 0 0 1)		
				newBone.position = pointPos		
				
			)
			delete nodesToDelete		
		)
	)
)

fn rsta_addRandomAttribute obj = 
(	
	--will build a custom attribute on obj that will have a random number between 0 and 1
	
	randomMainDef = attributes randomAttr
	(
		parameters markerP rollout:markerR
		(
			randomNumber type:#float ui:spn_randomNumber default:1
		)

		rollout markerR "Marker Attributes"
		(
			spinner spn_randomNumber "Random" align:#right fieldWidth:30 range:[ 0, 1, 1 ]
		)
	)
	
	local aHMod = EmptyModifier()
	aHMod.name = "Randomise"
	addModifier obj aHMod
	custAttributes.add aHMod randomMainDef	
	
	--now we need to add a bezier controller to the squash attr
	obj.modifiers[#Randomise].randomAttr.RandomNumber.controller = float_script ()
	
	obj.modifiers[#Randomise].randomAttr.RandomNumber.controller.script ="random 0.0 1.0"--set the expression
)

fn rsta_saveSkinWeightsToXml skinMod xmlFile skinModIndex boneListToKeep: = 
(
	--*** DO NOT CALL THIS DIRECTLY!!!
	--*** THIS MUST BE CALLED VIA rsta_savePerComponentSkinning
	--*** OTHERWISE YOU WONT GET THE VERT DATA SAVED OUT
	
	format ("xmlFile: "+(xmlFile as string)+"\n")
	
-- 	format ("Received skin mod index as: "+(skinModIndex as string)+"\n")
	--first we query all the settings
	local arrayTypes = #()
	local skinPropValues = #()
	
	local propNames = #()
-- 	local skinModIndex = undefined


	
	for pName in getPropNames skinMod do
	(
		if isProperty skinMod pname == true do 
		(
			local thisPropValue = getProperty skinMod pName
			local thisPropClass = classof thisPropValue
			
			appendIfUnique arrayTypes thisPropClass
			--have to do a bit of mucking about here as for some reason theres a max bug where certain properties get returned twice which later fucks the xml writing
			local propExists = findItem propNames pName
			
			if propExists == 0 do 
			(
				local thisData = #(pName, thisPropValue, thisPropClass)
				--format ((thisData as string)+"\n")		
				appendIfUnique skinPropValues thisData
			)
						
			appendIfUnique propNames pName
		)
	)
	
-- 	for i = 1 to skinPropValues.count do 
-- 	(
-- 		format ((i as string)+" "+(skinPropValues[i] as string)+"\n")
-- 	)
	boneList = undefined
	if boneListToKeep != unsupplied then
	(
		boneList = boneListToKeep 
	)
	else
	(
		obj = $
		boneList = rsta_removeUnusedBonesFromSkin obj doNotDeleteBones:true
	)
	--now get all the bone names
-- 	local boneList = #()
-- 	max modify mode
-- 	local totalSkinModBones = skinOps.getNumberBones skinMod

-- 	if totalSkinModBones > 0 then
-- 	(	
-- 		for i = 1 to totalSkinModBones do
-- 		(
-- 			local thebonename = skinOps.getBoneName skinMod  i 1
-- 			append boneList theBoneName
-- 		
-- 		)
-- 	)--end if
	
	--now get all the vertex weights
	
	local fullSkinData = #()
	local vertCount = totalVerts = skinOps.GetNumberVertices skinMod
	for v = 1 to vertCount do 
	(
		local skinWeightCount = skinOps.GetVertexWeightCount skinMod v
		local tmpData = #()
		
		for w = 1 to skinWeightCount do 
		(			
			--get the id of the current bone influence
			local affectedBones = skinOps.GetVertexWeightBoneID skinMod v w
							
			--get the bone name of the current bone influence
			local currentBonename = skinOps.getBoneName skinMod affectedBones 0
						
			local currentBoneIndex = findItem boneList currentBoneName
			
			--get the influence of the current bone influence
			--might be worth doing this as a formatted print
			local infForCurrBone = skinOps.getvertexWeight skinMod v w		

			infForCurrBone = (formattedPrint (infForCurrBone) format:".6f")			
			
			td = #(currentBoneIndex, infForCurrBone)
			append tmpData td
		)
		
		append fullSkinData tmpData
	)
	
	
	
	--we dont need to keep an existing version so we'll just blanke delete it.
	fileExists = doesFileExist xmlFile
	if fileExists == true do
	(
		deleteFile xmlFile
	)
	
	/*build a format class so we indent out output. makes it readable */
	local xmlFormatter = dotnetobject "System.Xml.XmlWriterSettings"
	xmlFormatter.IndentChars = "\t"
	xmlFormatter.Indent = true
 
	/*Instantiate our xml writer class */
	local XMLWriter = dotnetclass "System.Xml.XmlWriter"
	
	XMLWriter = XMLWriter.Create xmlFile xmlFormatter
 
	/*write the start of our document*/
	XmlWriter.WriteStartDocument()

	struct remapBoneIndexes (originalIndex, strippedIndex)
	
	XmlWriter.WriteStartElement("skinInfo") --start scene objects
	(
		local boneIndex = #()
		--now we need to save out the hierarchy data			
		XmlWriter.WriteStartElement("skinnedBones") --start skelton objects
		(
			for sB = 1 to boneList.count do 
			(
				thisData = remapBoneIndexes()
				sBone = boneList[sB]
				thisData.originalIndex = sB
				
				fndIndex = findItem boneList sBone 
				if fndIndex != 0 do 
				(
					XMLWriter.WriteStartElement("BoneName")
					thisData.strippedIndex	= fndIndex
						XmlWriter.WriteAttributeString ("value") sBone
					XmlWriter.WriteEndElement() 
				)
				
				append boneIndex thisData
			)
		)
		XmlWriter.WriteEndElement() --end object		
		
		XmlWriter.WriteStartElement("vertices") --start vert data
			for vert = 1 to fullSkinData.count do 
			(
				
				XmlWriter.WriteStartElement("vertNo") --start vert no
					XmlWriter.WriteAttributeString ("value") (vert as string)
					
					for inf = 1 to fullSkinData[vert].count do 
					(
						thisData = fullSkinData[vert][inf]
						if ((thisData[2] as float) * 10) > 0.0 then
						(
-- 							XmlWriter.WriteStartElement("boneData") --start bone data
-- 								XmlWriter.WriteAttributeString ("index") (thisData[1] as string)							
-- 								XmlWriter.WriteAttributeString ("weight") (thisData[2] as string)							
								for i = 1 to boneIndex.count do 
								(
									if boneIndex[i].originalIndex == thisData[1] do 
									(
										newIndex = boneIndex[i].strippedIndex
											XmlWriter.WriteStartElement("boneData") --start bone data
											XmlWriter.WriteAttributeString ("index") (newIndex as string)
											XmlWriter.WriteAttributeString ("weight") (thisData[2] as string)
										XmlWriter.WriteEndElement()  --end boneData
									)
-- 							XmlWriter.WriteEndElement()  --end boneData
								)
						)
					)
				XmlWriter.WriteEndElement() --end vertNo
			)
				
		XmlWriter.WriteEndElement() --end vertices
		
		XmlWriter.WriteStartElement("skinModifierIndex") --start skelton objects
			xmlWriter.WriteAttributeString ("value") (skinModIndex as string)
-- 			format ("Set skin modifier index to "+(skinModIndex as string)+"\n")
		XmlWriter.WriteEndElement() --end object			
			
		XmlWriter.WriteStartElement("skinParameters") --start skin objects
		(
			for sP = 1 to skinPropValues.count do 
			(
				skinProp = skinPropValues[sP]
				elemName = (skinProp[1] as string)
				XMLWriter.WriteStartElement(elemName)
					
					valueName = "value"
					valueValue = (with printAllElements on skinProp[2] as string)
-- 				valueValue = skinProp[2]
					XmlWriter.WriteAttributeString valueName valueValue
				
					typeName = "type"
					typeValue = (skinProp[3] as string)
					XmlWriter.WriteAttributeString typeName typeValue
				XmlWriter.WriteEndElement() 
			)
				
		)
		
		
		/* write the tail of the xml document */
		XmlWriter.WriteEndElement() --end skinParameters
		

	)	
	XmlWriter.WriteEndElement() --end scene
	XmlWriter.WriteEndDocument()
	XmlWriter.Close()
-- 	format ("Saved "+xmlFile+"\n")	
	
-- 	for Art in arrayTypes do 
-- 	(
-- 		format ("type: "+(art as string)+"\n")
-- 	)
	return boneList
)

FN rsta_savePerComponentSkinning geo skinSaveFileName: =
(
	thisSkin = geo.modifiers[#Skin]
	
	if thisSkin != undefined do
	(
		skinModIndex = undefined
		
		for m = 1 to geo.modifiers.count do 
		(
			if classof geo.modifiers[m] == Skin do 
			(
				skinModIndex = m
-- 				format ("Set skin mod index to "+(m as string)+"\n")
			)
		)
		
-- 		geo.modifiers[#Skin].enabled = false
		max modify mode
		select geo
		modPanel.setCurrentObject geo.modifiers[#Skin]		
		
		local totalSkinModBones = skinOps.getNumberBones thisSkin
		
-- 		geo.modifiers[#Skin].enabled = true
		
		if totalSkinModBones > 0 then
		(
			local vmlFile = undefined 
			
			if (skinSaveFileName == unsupplied) and (skinSaveFileName != undefined) then
			(
				thisSkinFolder = "c:\\skins\\"
				thisSkinSubFolder = (filterstring maxfilename ".")
				thisSkinSubFolder = (thisSkinSubFolder[1]+"\\")
				makeDir (thisSkinFolder+thisSkinSubFolder)

				vmlFileName = (thisSkinFolder+thisSkinSubFolder+geo.name+".vml")
				
				vmlFiles = getFiles (thisSkinFolder+thisSkinSubFolder+"*.vml")
				for i = vmlFiles.count to 1 by -1 do 
				(
					if vmlFiles[i] == vmlFileName do
					(
						--ok we delete the existing file
						deleteFile vmlFiles[i]
					)
				)	
			)
			else			
			(
				vmlFileName = skinSaveFileName
			)
			
-- 			format ("Passing skin modifier index as: "+(skinModIndex as string)+"\n")
			rsta_saveSkinWeightsToXml thisSkin vmlFileName skinModIndex
		)
		else
		(
			format ("Skipping weight saving on "+geo.name+" as no bones found in the modifier.\n")
		)
	)
)

fn rsta_importSkinWeightsFromXml xmlFile obj = 
(	
	fn reNomalize vertexId skinMod =
	(
		skinOps.unNormalizeVertex skinMod vertexID false
	)

	--if the vert has already been weighted then the denormalizing will nacker up so we have to be a bit funky here!
	fn deNormalize vertexID skinMod = 
	(
		skinOps.unNormalizeVertex skinMod vertexID false
		skinOps.SetVertexWeights skinMod vertexID 1 1.0
		skinOps.unNormalizeVertex skinMod vertexID true
		skinOps.SetVertexWeights skinMod vertexID 1 0.0	
	)	
	
	local boneList = #()
	local fullSkinData = #()
	local skinParams = #()
	
	if xmlFile != undefined then
	(		
		local xmlDoc = XmlDocument()	
		xmlDoc.init()
		xmlDoc.load xmlFile
		local xmlRoot = xmlDoc.document.DocumentElement	

		-- Parse the XML
		local rootNodeElement = xmlRoot.childnodes
		--print "Beginning Normal XML Parse..."
		
		local rnC = (rootNodeElement.Count - 1 ) 
		for i = 0 to rnC do
		(
			local rootElement = rootNodeElement.itemof(i)
			
			if rootElement.name == "skinnedBones" do
			(	
-- 				format "Parsing skinnedBones...\n"
				local childNodeElement = rootElement.childNodes
				
				local cnC = (childNodeElement.count - 1) 
				
				for obj = 0 to cnC do 
				(
					local childElement = childNodeElement.itemof(obj)
					
					local boneNameValue = childElement.getAttribute "value"
					
					append boneList boneNameValue
				)
			)				

			if rootElement.name == "vertices" do
			(					
-- 				format "Parsing vertices...\n"
				local childNodeElement = rootElement.childNodes
				
				local obC = (childNodeElement.count - 1)
				for obj = 0 to obC do 
				(
					local thisData = #()
					local childElement = childNodeElement.itemof(obj)
										
					local propertyValue = childElement.getAttribute "value"				
				
					local vertKidsElement = childElement.childNodes
					
					local vkC = (vertKidsElement.count - 1) 
					for bon = 0 to vkC do 
					(
						thisBoneElement = vertKidsElement.itemof(bon)
						
						local index = thisBoneElement.getAttribute "index"				
						local weight= thisBoneElement.getAttribute "weight"				
						
						tb = #(index,weight)
						append thisData tb
					)
					
					append fullSkinData thisData
				)
			)			
			
			if rootElement.name == "skinParameters" do
			(					
-- 				format "Parsing skinParameters...\n"
				local childNodeElement = rootElement.childNodes
				
				local ocC = (childNodeElement.count - 1) 
				for obj = 0 to ocC do 
				(
					local childElement = childNodeElement.itemof(obj)
					
					local propertyName = (childElement.name as string)
					
					local propertyValue = childElement.getAttribute "value"

					local propertyType = childElement.getAttribute "type"
					
					local thisData = #(propertyName,propertyValue, propertyType)

					append skinParams thisData

				)
			)
		)					
	)	
		
	format (xmlFile+" parsed. Loading data onto "+obj.name+"\n")
	
	local skinMod = obj.modifiers[#Skin]
	
	if skinMod != undefined do 
	(
		local omCount = obj.modifiers.count 
		for m = omCount to 1 by -1 do 
		(
			if classof obj.modifiers[m] == Skin do
			(
				--format "Deleting existing Skin modifier\n"
				deleteModifier obj m
			)
		)
	)
	
	addMOdifier obj (Skin())
	skinMod = obj.modifiers[#Skin]	
	
	boneObjects = #()
	local validBones = true
		
	for b in boneList do 
	(
		thisBone = getNodeByName b
		
		if thisBone != undefined then
		(
			append boneObjects thisBone
		)
		else
		(		
			
			format ("Couldn't find "+b+"\n")
			validBones = false
		)
	)


-- 	format ("validBones: "+(validBones as string)+"\n")
	
-- 	if validBones != true then
-- 	(
-- 		format ("Skinning cannot load correctly as some nodes were missing.\n")
-- 		--messagebox ("Skinning cannot load correctly as some nodes were missing.Please check the listener\n") beep:true title:"Skin Load Error."
-- 	)
-- 	else
-- 	(
		select obj
		SetCommandPanelTaskMode mode:#modify			
		modPanel.setCurrentObject $.modifiers[#Skin]
		
		local bCount = boneObjects.count 
		for i = 1 to bCount do --add the bones into the skin modifier
		(				
			boneToAdd = boneObjects[i]
			
			boneUpdateInt = undefined
			if i != bCount then
			(
				boneUpdateInt = 0
			)
			else
			(
				--ok we're at the count so we need to refresh
				boneUpdateInt = 1
			)
			
			if boneToAdd != undefined then
			(
				skinOps.addbone skinMod boneToAdd boneUpdateInt
			)
		)	
		
		postAddBoneCount = skinOps.GetNumberBones skinmod
-- 		format ("Post bone add bone count: "+(postAddBoneCount as string)+"\n")		
		
		--now we need to set the properties
		
		for propData in skinParams do 
		(
			local pName = propData[1]
			local pType = propData[3]
			
			local pVal = undefined 
			if pType == ArrayParameter then
			(
				pVal = propData[2] 
				local tmpArr = #()
				pVal = substring pVal 3 -1
				
				if pVal[1] == "[" do
				(
					pVal = substring pVal 2 -1
				)
				
				local pLength = pVal.count
				
				pVal = substring pVal 1 (pLength - 1)
				
				local splits = filterString pVal ","
				
				for sp = 1 to splits.count do 
				(
					thisSPlit = execute splits[sp]
					
					append tmpArrthisSplit
				)
				
				pVal = tmpArr
			)
			else
			(
				pVal = execute propData[2] 
			)
			
			if isProperty skinMod pName == true then 
			(	
				try(
				local thisPropValue = setProperty skinMod pName	pVal
				)catch(
					format ("Failed to set "+pName+"\n")
					)
				--format ("Set "+pName+"\n")
			)
			else
			(
				format ("Couldn't set "+pName+"\n")
			)
		)
		
		completeRedraw()
-- 		format "redraw forced...\n"
		--now we set the weights...
		local fdCount = fullSkinData.count 
		
		if fdCount != 0 then
		(
-- 			format ("fullSkinData.count: "+(fdCount as string)+"\n")
			for vert = 1 to fdCount do 
			(
				deNormalize vert skinMod
				
				local data = fullSkinData[vert]
				
				local dc = data.count
				for inf = 1 to dc do 
				(
					local index = (data[inf][1] as integer)
					
					local weight = (data[inf][2] as float)
													
					--get the bone name of the current bone influence
					local currentBonename = skinOps.getBoneName skinMod index 0
					
					skinOps.SetVertexWeights skinMod vert index weight
				)		
				reNomalize vert skinMod
			)
		)
-- 	)
)


fn rsta_loadPerComponentSkinning geo vmlFile: =
(
	local thisSkinFolder = "c:\\skins"
	local maxName = (filterString maxfileName ".")
	local maxName = maxName[1]
	local thisSkinSubFolder = (geo.name)
	
	local slashChar = "\\"
		
	local vmlFileName = undefined
	local oldBoneFileName = undefined
	local boneFileName = undefined
	local skinFileName = undefined

	local vmlFiles = undefined
	local boneFiles = undefined
	local bmlFiles = undefined
	local skinFiles = undefined	
	
	if vmlFile != unsupplied then
	(
		vmlFileName = vmlFile
	)
	else
	(
		vmlFileName = (thisSkinFolder+slashChar+maxName+slashChar+thisSkinSubFolder+".vml")
		
		oldBoneFileName = (thisSkinFolder+slashChar+maxName+slashChar+thisSkinSubFolder+".bon")
		boneFileName = (thisSkinFolder+slashChar+maxName+slashChar+thisSkinSubFolder+".bML")
		skinFileName = (thisSkinFolder+slashChar+maxName+slashChar+thisSkinSubFolder+".env")

		vmlFiles = getFiles (thisSkinFolder+slashChar+maxName+slashChar+"*.vml")
		boneFiles = getFiles (thisSkinFolder+slashChar+maxName+slashChar+"*.bon")
		bmlFiles = getFiles (thisSkinFolder+slashChar+maxName+slashChar+"*.bML")
		skinFiles = getFiles (thisSkinFolder+slashChar+maxName+slashChar+"*.env")			
		
		format ((bmlFiles.count as string)+" bML files found.\n")
		format ((skinFiles.count as string)+" env files found.\n")
	)
			
	--first clear off existing mod
	if geo.modifiers[#Skin] != undefined do 
	(
		for i = geo.modifiers.count to 1 by -1 do
		(
			if classOf geo.modifiers[i] as string == "Skin" do 
			(
				deleteModifier geo geo.modifiers[i]
			)
		)
	)
	
	if (doesFileExist vmlFileName) == true then
	(
		format ("Found .vml: "+vmlFileName+"\n")
		
		rsta_importSkinWeightsFromXml vmlFileName geo
	)
	else
	(		
		if (doesFileExist skinFileName) == true then
		(
			format ("Found .env: "+skinFileName+"\n")
			if (doesFileExist boneFileName) == true then
			(
				format ("Found .bml: "+boneFileName+"\n")
				rsta_importSkinDataFromXml boneFileName geo
				
				rsta_loadSkinEnvelopes geo skinFileName
			)
			else
			(
				if (doesFileExist oldBoneFileName) == true then
				(
					format ("Found .bon:"+oldBoneFileName+"\n")
	-- 					rsta_importSkinDataFromXml oldBoneFileName geo
					
					if geo.modifiers[#Skin] == undefined do 
					(
						addModifier geo (Skin ())
					)
					
					RSTA_inputBonesData geo oldBoneFileName
					rsta_loadSkinEnvelopes geo skinFileName		

					--now because we didnt have a bml file we will save one for in future.		

-- 					rsta_saveSkinDataToXml geo.modifiers[#Skin] boneFileName					
					rsta_savePerComponentSkinning geo 
				)
			)
		)
		else
		(
			format ("Didnt find "+skinFileName+"\n")
		)
	)
)

fn RSTA_makeControllerNoneInstanced obj cont = 
(
	/**
	wILL ENSURE THAN NOINE OF THE CONTROLLERS ARE INSTANCED
	**/
	--first off get all the instances of this controller
	--<DWORD>InstanceMgr.GetInstances <node>source <&node array>instances  
-- 	InstanceMgr.GetInstances (exprForMaxObject cont) &instances
-- 	InstanceMgr.GetInstances obj &instances

		if (InstanceMgr.CanMakeControllersUnique obj cont) == true then 
		(
			format ("Attempting to make "+obj.name+" controller "+(cont as string)+" none instanced.\n")
			w = InstanceMgr.MakeControllersUnique obj cont #individual
-- 			print w
		)
		else
		(
			format ("Cannot make "+obj.name+" controller index "+(cont as string)+" none instanced.\n")
		)
)

fn RSTA_hardSkinMeshToClosestBones skinMesh useBoneCentre = 
(
	/*
	WILL TRY TO DERIVE A 1 INFLUECNE PER VERTEX WEIGHT BASED ON VERT DISTANCE TO BONE
	
	useBoneCentre is true/false - this will derive position from centre point of bone rather than pivot if true
	
	*/
	skinMod = skinMesh.modifiers[#Skin]
-- 	
-- 	sucess = false
	
	if skinMod != undefined then
	(
		select skinMesh
		max modify mode
		modPanel.setCurrentObject skinMesh.modifiers[#Skin]
		--build an array of all bones in the skin modifier
		local boneArray = #()
		
		local totalSkinModBones = skinOps.getNumberBones skinMod
		local vertCount = totalVerts = skinOps.GetNumberVertices skinMod
		
		local loopIterations = 0 --used with progress bars
		
		local totalLoopOperations = (totalSkinModBones + vertCount * 2) --used with progress bar
		
		createDialog progBar width:300 height:30
		
		if totalSkinModBones > 0 then
		(	
			for i = 1 to totalSkinModBones do
			(
				local thebonename = skinOps.getBoneName skinMod  i 1
							
				boneNode = getNodeByName thebonename
				if boneNode != undefined do
				(
					
					append boneArray boneNode
				)
			
				
				loopIterations = loopIterations + 1
				progBar.prog.value = (100.*loopIterations/totalLoopOperations)
			)
		)--end if		
				
		--iterate across each vert and make a data pair of the vert and its closest bone
		--should i maybe make a volume for each bone so its not based off the bone pivot?
		--maybe we use bones geo centre rather than pivot?
	
		local vertBoneData = #() --index == vert no, data = closest bone
		vertTestPoint = point pos:[0,0,0] name:"vertTestPoint"
		boneCentrePoint = point pos:[0,0,0] name:"boneCentrePoint"
		
		for v = 1 to vertCount do 
		(	
			local dist = 100000 -- start with a ridiculous number to come down from

			vertTestPoint.position = skinMesh.verts[v].position
			local boneToUse = undefined
			for b = 1 to boneArray.count do
			(
				local thisBone = boneArray[b]
				
				if toLower(thisBone.name) != "dummy01" then
				(
					if toLower(thisBone.name) != "mover" then
					(
						if toLower(thisBone.name) != "skel_root" then
						(				
				
							if useBoneCentre == true then
							(
								boneCentrePoint.position = thisBone.center
							)
							else
							(
								boneCentrePoint.position = thisBone.position
							)
							
							local thisDist = (distance boneCentrePoint vertTestPoint) 
							if thisDist < dist do 
							(
								dist = thisDist
								boneToUse = thisBone
							)
						)
					)
				)
			)
			
			append vertBoneData boneToUse
			
			loopIterations = loopIterations + 1
			progBar.prog.value = (100.*loopIterations/totalLoopOperations)			
		)
		
		delete vertTestPoint
		delete boneCentrePoint
		
		local weight = 1.0
		skinMod.bone_Limit = 1

		for vertexID = 1 to vertBoneData.count do 
		(
			skinOps.unNormalizeVertex skinMod vertexID false
			skinOps.SetVertexWeights skinMod vertexID 1 1.0
			skinOps.unNormalizeVertex skinMod vertexID true
			skinOps.SetVertexWeights skinMod vertexID 1 0.0				
		
			for boneIndex = 1 to boneArray.count do 
			(			
				if  boneArray[boneIndex] == vertBoneData[vertexId] do 
				(
					skinOps.SetVertexWeights skinMod vertexId boneIndex weight		
				)
			)
			
			skinOps.unNormalizeVertex skinMod vertexID false
			
			loopIterations = loopIterations + 1
			progBar.prog.value = (100.*loopIterations/totalLoopOperations)
			sucess = true
		)
		
		destroydialog progBar
		format ("Hard skinning complete! We hard skinned "+(vertBoneData.count as string)+" vertices on "+skinMesh.name+" \n")
	)
	else
	(
		format ("No skin modifier found on "+skinMesh.name+" we cannot continue skinMeshToClosestBones\n")
	)
	return sucess
)

fn findJoystickBounds obj = 
(
	centrePoint = point pos:obj.pivot name:"centrePoint"
	
	obj.pivot = obj.center
	
	local bbox = nodeLocalBoundingBox obj
	
	obj.pivot = centrePoint.position
	
	delete centrePoint
	
	local depth = abs(abs(bBox[1][1]) - (abs(bBox[2][1])))
	local width = abs(abs(bBox[1][2]) - (abs(bBox[2][2])))
	local height = abs(abs(bBox[1][3]) - (abs(bBox[2][3])))
			
	local joystickData = undefined --width, height
	--now we need to lose the smallest of those 3
	if depth > width then
	(
		if width > height then
		(
			--discard height			
			--format ("1) depth:"+(depth as string)+" and width:"+(width as string)+" are bigger than height:"+(height as string)+"\n")
			joystickData = #(depth, width)
		)
		else
		(
			--discard width
			--format ("2) depth:"+(depth as string)+" and height:"+(height as string)+" are bigger than width:"+(width as string)+"\n")
			joystickData = #(depth, height)
		)
	)
	else
	(
		--depth < width
		
		if depth > height then
		(
			--discard height
			--format ("3) width:"+(width as string)+" and depth:"+(depth as string)+" are bigger than height:"+(height as string)+"\n")
			joystickData = #(depth, height)
		)
		else
		(		
			-- width and height
			--format ("4) width:"+(width as string)+" and height:"+(height as string)+" are bigger than depth:"+(depth as string)+"\n")
			joystickData = #(width, height)
		)
	)
	
		
	return joystickData
)

fn rsta_removeControllers dataArray =
(
	for obj in dataArray do 
	(
		obj.Transform.controller = transform_script ()
		obj.Transform.controller = prs()	
	)
)

fn rsta_MakePresetBaseFile presetFileName dataFiles = 
(
	--this will make an emptry preset file which we can later add data to
-- 		local dataFiles = #(
-- 		markerFileName,
-- 		attributeOverRideFile,
-- 		expressionFileName
-- 		)
	
	
	fileExists = doesFileExist presetFileName
	if fileExists == true do
	(
		deleteFile presetFileName
	)
	
	local xmlFormatter = dotnetobject "System.Xml.XmlWriterSettings"
	xmlFormatter.IndentChars = "\t"
	xmlFormatter.Indent = true
	 
	/*Instantiate our xml writer class */
	local XMLWriter = dotnetclass "System.Xml.XmlWriter"
	format ("Trying to create "+presetFileName+"\n")
	XMLWriter = XMLWriter.Create presetFileName xmlFormatter
	
	presetHeadings = #(
		"markerFileData",
		"attributeOverrideData",
		"expressionFileData"
		)
	
	attributeNames = #(
		"markerFile",
		"attributeOverrideFile",
		"expressionFile"
		)
		
	/*write the start of our document*/
	XmlWriter.WriteStartDocument()

		XmlWriter.WriteStartElement("skelPresetData") --start scene objects
		(
			for md = 1 to presetHeadings.count do
			(
				local headingName = presetHeadings[md]
				XmlWriter.WriteStartElement(headingName) --start skelton objects
				(
					if dataFiles[md] != undefined do 
					(
						XMLWriter.WriteStartElement("markerFile")
							markerFilePath = dataFiles[md]
							XmlWriter.WriteAttributeString ("value") markerFilePath
						XmlWriter.WriteEndElement() 						
					)
				)				
				XmlWriter.WriteEndElement() 

			)
		)	
		XmlWriter.WriteEndElement() --end scene
	XmlWriter.WriteEndDocument()
	XmlWriter.Close()
		
	format ("Saved "+presetFileName+"\n")		
)


fn rsta_removeMeshAids sourceMeshes = 
(
	newMeshes = #()
	
	for sourceMesh in sourceMeshes do
	(
		sourceMeshName = sourceMesh.name
		sourceMeshParent = sourceMesh.parent
		
		newMesh = sphere segments:4
		
		convertToPoly newMesh
		
		nmFaces = polyop.getNumFaces newMesh
				
		for f = nmFaces to 1 by -1 do
		(
			polyop.deleteFaces newMesh f
		)
				
		polyop.attach newMesh sourceMesh
		
		newMesh.name = sourceMeshName
		
		newMesh.parent = sourceMeshParent
		
		append newMeshes newMesh
	)
	
	return newMeshes
)

fn rsta_testSkinHasNoOffset obj = 
(
	--will turn a skin modifier on and off and test if verts move.
	--this is an easy way of testing if the skin modifier has introduced a transform
	select obj
	modPanel.setCurrentObject $.modifiers[#Skin]
	local skiNmodIsOk = true
	local skinMod = obj.modifiers[#Skin]
	
	local vertNo = 1
	
	skinMod.enabled = true
	local skinModOnPos = polyop.getVert obj vertNo --node:space
	
	skinMod.enabled = false
	local skinModOffPos = polyop.getVert obj vertNo --node:space
		
	dist = distance skinModOnPos skinModOffPos 
	if dist > 0.000001 do 
	(
		skiNmodIsOk = false
		format (obj.name+" has a skin modifier transform.\n On val:"+(skinModOnPos as string)+" versus \nOff val:"+(skinModOffPos as string)+"\ndist:"+(dist as string)+"\n")
	)
	
	skinMod.enabled = true
	
	return skiNmodIsOk
)

fn rsta_animBake bakeNodes startFrame endFrame = 
(
-- 	bakeNodes is a 2 d array of node to bake vs node to bake to
	
	
	
	with redraw off (
		with animate on 
		(				
-- 			for frame = 0 to endFrame do
			for frame = startFrame to endFrame do
			(	
				at time frame 
				(
					for i = 1 to bakeNodes.count do 
					(
						local bakeNode = bakeNodes[i][1]
						local bakeToNode = bakeNodes[i][2]
						bakeNode.transform = bakeToNode.transform
-- 								flyRigRoot.transform = flyRigRootClone.transform
-- 								FlyBoneB.transform = FlyBoneBClone.transform
-- 								flyLine.transform = flyLineClone.transform
-- 								flyWingL.transform = flyWingLClone.transform
-- 								flyWingR.transform = flyWingRClone.transform
					)
				)
			)
		)
	)
)

fn rsta_killAllKeys objArray = 
(
	createDialog progBar width:300 height:30
	
	for fb in objArray do
	(
		--print ("deleting keys from "+fb.name)
		deleteKeys fb.controller 
		iVal = finditem objArray fb
		progBar.prog.value = (100.*iVal/objArray.count)
	)
	
	destroyDialog progBar	
)

fn rsta_linearAttach objArr =
(
	converttopoly objArr[1]
	undo off
	(
		for q in 2 to objArr.count do
		(
			polyop.attach objArr[1] objArr[q]				
		)
	)
	return objArr[1]
)

fn rsta_getFilesRecursive root pattern =
(
	--get all .ms files from the folder c:/temp --and all its subfolders:
	--rsta_getFilesRecursive "c:/temp" "*.ms"
	
	local dir_array = GetDirectories (root+"/*")
	for d in dir_array do
	(
		join dir_array (GetDirectories (d+"/*"))
	)
	local my_files = #()
	for f in dir_array do
	(
		join my_files (getFiles (f + pattern))
	)
	
	return my_files
)

