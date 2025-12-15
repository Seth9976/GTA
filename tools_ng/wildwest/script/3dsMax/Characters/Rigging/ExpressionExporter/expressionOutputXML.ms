--Tool to export expressions from selected Joints on a character to an xml file
--Matt Rennie
--Nov 2011
escapeEnable = true
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------



filein (RsConfigGetWildWestDir() + "script/3dsMax/_config_files/Wildwest_header.ms")
filein (RsConfigGetWildWestDir() + "script/3dsMax/_common_functions/FN_Rigging.ms")

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


--first of we need to be clean so we'll ensure all our controllers are named properly to get rid of bad legacy data

filein (RsConfigGetWildWestDir() + "/script/3dsMax/Characters/Rigging/usefulScripts/renameFloatListRotationControllerToZEROEULERXYZ.ms")

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------


controllersToInclude = #(
	"Float_Expression",
-- 	"Controller:Float_Expression" --,
	"SubAnim:RsSpring"	
	)

scalarMin = undefined
scalarMax = undefined
scalarDefault = undefined
attrLabel = undefined
	
ncaName = undefined
springName = undefined
	
cattFile = undefined
ncaFile = undefined
springFile = undefined

driverXML = (maxFilePath+"driverXML.xml") 
cAttXML = (maxfilepath+"cAttXML.xml")
springXML = (maxfilepath+"springXML.xml")
lookATXML = (maxfilepath+"lookAtXML.xml")
	
	springName = springXML
	lookAtName = lookATXML 
	ncaName = driverXML
	cattName = cAttXML

-- global startedSpringFile = false --used to track if the spring file has been opened previously

--*** GOING TO TRY AND JUST FORCE CREATION OF THE PSRING FILE HERE
-- springFile = createfile springName	

global startedNcaFile = false --used to track if the ncafile has been opened previously
-- global startedCattFile = false --used to track if the cvatt file has been opened previously

addedDriven = false --used to check if the opening section of a driven has been added
-- addedCattStart = false --used to check if the opening section of a driven has been added

-- foundCAObject  = #() --used to track if we have queried an attr from this object already

caDataArray = #(
	#(), --start of catt section (we can then look for duplicates of this in element 2 to know they go tohether
	#() --name of ca and its params
	)
	
exprObjArray = #(
	#(), --name of object
	#(), --name of parent
	#(), --transform in parent space
	#(), --is controller frozen or not (true / false). True = it is, flase = it isn't
	#() --is this an expression object
	)
	
sprDataArray = #(
	#(),--driven section
	#()--param section
	)	

specialCharacters = #( --character as string, character in xml
	#("&","&amp;"),	--**** THIS MUST BE THE FIRST ITEM OTHERWISE THE & SIGNS ON OTHER TAGS GET FUCKED
	#("<","&lt;"),
	#(">","&gt;"),
	#("\"","&quot;"),
	#("'","&apos;")
	)
	
invalidObjects = #( --this gets populated by comparing data in the exprObj xml so we can test if scalars are going to be regenerated.
	)	

global output_NameXml= undefined
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

fn debugPrint printStr = --this is a little function to replace the debugPrint command. This allows us then to be able to globally turn on and off debugPrint cstatements.
(
	if debugPrintVal == true do
	(
		Print printStr
	)
)	



fn conCatXML = --concats the driver and custom attribute & spring xml files into one final xml
(
	thisPath = maxFilePath
	thisMaxFile = (filterstring (maxFileName as string) ".")
		thisMaxFile = thisMaxFile[1]
	output_nameXML = (thisPath+thisMaxFile+"_RSNXML.xml")
	
	needToDel = doesFileExist output_nameXML
	if needToDel == true do 
	(
		readOnly = getFileAttribute output_nameXML #readOnly

		if readOnly == true do --this is in case its accidentally been perforced.
		(
			setFileAttribute output_nameXML #readOnly false 
		)

		deleteFile output_nameXML
-- 		print ("Deleted "+output_nameXML)
	)	
	
	debugPrint ("Trying to concat to "+output_nameXML)
	
	--first read in the caat data 
	cattXmlData = #()	

	
	foundCattXml = doesfileExist cAttXML
	if foundCattXml == true do
	(
		f = openfile cattName
		while not eof f do
		(
			append cattXmlData (filterstring (readLine f) "¬")
		)
		close f
	)	  
	--now read in driver data
	driverxmlData = #()

	foundDriverXML = doesfileexist driverXML
	if foundDriverXML == true do
	(
		f = openfile ncaName
		while not eof f do
		(
			thisLine = (readLine f)
			thisValue = (filterstring (thisLine) "¬")

			append driverxmlData thisValue
		)
		close f	
	)
		
	springXMLData = #()
	foundSpringXML = doesFileExist springXML
	if foundSpringXML == true do 
	(
		f = openfile springName
		while not eof f do
		(
			thisLine = (readLine f)
			thisValue = (filterstring (thisLine) "¬")

			append springXMLData thisValue
		)
		close f			
	)
	
	
	if output_nameXML != undefined then 
	(
		output_file = createfile output_nameXML		
		
		format ("<?xml version="+"\""+"1.0"+"\""+"?>"+"\n"+"<drivers>"+"\n") to:output_file
		
		if foundCattXml == true do
		(
			for ca = 1 to cattXMLData.count do
			(
				format (cattXMLData[ca][1]+"\n") to:output_file
			)
		)

		if foundDriverXML == true do
		(
			for dr = 1 to driverXMLData.count do
			(
				format (driverXMLData[dr][1]+"\n") to:output_file
			)		
		)
		
		if foundSpringXML == true do 
		(
			for sp = 1 to springXMLData.count do 
			(
				format (springXMLData[sp][1]+"\n") to:output_file
			)
		)
		
		format ("</drivers>") to:output_file
		
		close output_file
	)		
	
	
	Print ("Expressions exported to: "+output_nameXML)
	--messagebox ("Expressions exported to: "+output_nameXML)
	
	--now we want to delete the associated files for cleanliness sake
	foundCattXml = doesfileExist cAttXML
	if foundCattXml ==true do 
	(
		deleteFile cAttXML
	)

	foundDriverXML = doesfileexist driverXML	
	if foundDriverXML == true do 
	(
		deleteFile driverXML
	)
	
	foundSpringXML = doesFileExist springXML
	if foundSpringXML == true do 
	(
		deletefile springXML
	)
	
)

fn prepCattXML = --takes data from the custom attribute data array filled during readExpression to build custom attribute xml file
(
	cattFile = createfile cattName
	
	usedItems = #()
	
	for i = 1 to caDataArray[1].count do
	(
		masterLine = caDataArray[1][i]
		if masterLine != "USED" do 
		(
			format (masterLine+"\n") to:cattFile
			
			for c = 1 to caDataArray[1].count do	
			(
				if caDataArray[1][c] == masterLine do
				(
					debugprint (caDataArray[1][c]+" == "+masterLine )
					--ok we cann take 2nd element and add is a a child of this stub thing
					
					if caDataArray[2][c] != "USED" do
					(

						preUsedSub = false
						for Ui = 1 to usedItems.count do 
						(
							if caDataArray[2][c] == usedItems[ui] do 
							(
								preUsedSub = true
							)
						)
						
						if preUsedSub != true do 
						(
							--now need to re-format the string to remove the tmpTag value (which is objName+rolloutName surrounded by the ? character
							tstStr = caDataArray[2][c] 

							filteredStr = (filterString tstStr "?")

								
							replaceMe = filteredStr[2]
							newStr = filteredStr[1]

							for nS = 3 to filteredStr.count do 
							(

								newStr = (newStr + filteredStr[ns])
							)

							format (newStr+"\n") to:cattFile
						)

						append usedItems caDataArray[2][c]
						--we now invalidate this from the array so we dont duplicate?
						caDataArray[1][c] = "USED"
						caDataArray[2][c] = "USED"
						debugprint ("Deleting "+(c as string)+" index from arrays")
					)
				)
			)	
			format (("\t"+"</cAtt>"+"\n")) to:cattFile	
		)
	)

	close cattFile
	
-- 	print ("CA data output to "+(cattFile as string))
)

fn queryCALabel obj animTrackName = --custom attribute query
(
	caString = ("CustAttributes.getdefs $"+obj+".modifiers[#Attribute_Holder]")
	caDefs = execute caString

	for def in caDefs do
	(
		debugPrint ("def.name = "+(def.name as string))
		debugPrint ("attrToSearchFor = "+animTrackName)

			defSourceString = def.source
			
			stringToSearch1 = "spinner"
			stringToSearch2 = " fieldwidth" --"float"


			nextStringToSearch = defSourceString
					myCnt = 0
			validFind = 2		

			myAttrNames = #()

			--going to try and split the string into just the rollout params block

			PCount = (findString nextStringToSearch "rollout params")
			
			if PCount != undefined do			
			(	
				--print (nextStringToSearch+" = (substring "+nextStringToSearch +(PCount as string)+"  ("+(nextStringToSearch.count as string)+" - "+(PCount as string))
				
				--print "//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////"		
				--print ("nextStringToSearch = "+nextStringToSearch)
				--print ("PCount = "+(PCount as string))
				--print "//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////"	
					
				nextStringToSearch = (substring nextStringToSearch PCount (nextStringToSearch.count - PCount))
				debugprint "---------------------------------------------------"
				debugprint nextStringToSearch

				--NOW WE HAVE SPLIT nextStringToSearch INTO JUST THE PARAM SECTION WE CAN TRY AND SPLIT BASED OFF CARRIAGE RETURNS	

				PCount = (filterString nextStringToSearch "\n" )
					
				for i = 1 to PCount.count do 
				(
					--now we test if this line contains the string "spinner"
					if (findString PCount[i] stringToSearch1) != undefined do
					(
						if (findString PCount[i] animTrackName) != undefined do 
						(
							debugprint ("********************* SEARCHING FOR "+animTrackName)
							debugprint ("FOUND IN : "+PCount[i])
						
							thisStr = PCount[i]
							
							--first we need to strip off any "\t" from the string
							
							subst = (filterString thisStr "\t")

							thisStr = subst[1]
							--ok now we need to shorten this string to the point of "fieldwidth"
							subst = (findString thisStr stringToSearch2)
							
							if subst == undefined do 
							(
								subst = (findString thisStr "Width")
							)
							
							thisStr = (substring thisStr 1 (subst - 1))
							debugprint ("no fieldwidth:"+thisStr)
							
							--now we need to strip off spinner
							subst = (findString thisStr stringToSearch1)
							
							thisStr = (substring thisStr (2 + stringToSearch1.count) (thisStr.count - stringToSearch1.count))
								
							debugprint ("no spinner:"+thisStr)
								
							--now the last thing is to strip the animTrackName from this parameter
							subst =	(findString thisStr animTrackName)
							
							thisStr = (substring thisStr (2 + animTrackName.count) (thisStr.count - animTrackName.count))
							debugprint ("thisStr:"+thisStr)
							--print ("attrName:"+subst[2])
								
								--need to do a test on thisStr to make sure it doesnt have a ' character in it
							foundApostrophe = findstring thisStr "'"	
								
								if foundApostrophe != 0 do 
								(
									--messagebox thisStr
									if foundApostrophe != undefined do 
									(
										thisStr = substring thisStr (foundApostrophe + 1) -1
									)
								)
							attrLabel = thisStr	
							debugprint ("AttrLabel = "+attrLabel)
						)
					)
				)
			)
	)
)

fn queryCARanges obj attrToSearchFor = --queries custom attribute spinner ranges
(
	--attrToSearchFor is a string such as jawBackFwd_A
	--which is the name of the attribute we're looking for
		
	caString = ("CustAttributes.getdefs $"+obj+".modifiers[#Attribute_Holder]")
	caDefs = execute caString

	for def in caDefs do
	(
		debugPrint ("def.name = "+(def.name as string))
		debugPrint ("attrToSearchFor = "+attrToSearchFor)
		if (def.name as string) == (attrToSearchFor) do
		(
			debugPrint def.name --will debugPrint #jawBackFwd_A
			defSourceString = def.source
			
			debugPrint ("----------------"+"\r\n")
			debugPrint (defSourceString as string)
			debugPrint ("\r\n")
			debugPrint ("-----------------")
			
			stringToSearch = "Range:["
			foundString = findString defSourceString stringToSearch
			debugPrint ("FoundString = "+(foundstring as string))
			--foundString will be the character at which Range:[ starts. 
			--We then need to search on from there until we find 
			--a closing ] then we can query inside that
			
			foundString = (foundString  + (stringToSearch.count))
				
			nextStringChunk = (substring defSourceString foundString 40) --using 60 as arbitrary character count
			closingSquare = (findString nextStringChunk "]")
			closingSquare = (closingSquare - 1)
			bracketedChunk = (substring nextStringChunk 1 closingSquare)
			debugPrint ("BC: "+(bracketedChunk as string))
			
			filteredBC= (filterString bracketedChunk ",")
			minVal = filteredBC[1]
			maxVal = filteredBC[2]
			defaultVal = filteredBC[3]

			debugPrint ("min:"+minVal+". max:"+maxVal+". Default:"+defaultVal)
				debugPrint "----------"
				
			scalarMin = minVal
			scalarMax = maxVal
			scalarDefault = defaultVal
				
			--queryCALabel defSourceString attrToSearchFor
		)
	)
)

fn removeCarriageReturnsInExpr theexpr = -- does formatting on the expression strings to remove carriage returns
(

	debugPrint "----------------------"
	debugPrint ("Initial Expression String: "+"\n"+theexpr)
	debugPrint "----------------------"

	thisExprFilt = (filterString theexpr "\n" )

	strCount = thisExprFilt.count
	
	if strCount >0 do
	(
		thisExpr = ""
		for i = 1 to strCount do
		(
			--theexpr = (thisExpr+thisExprFilt[i])
			thisExpr = (thisExpr+thisExprFilt[i])
			debugprint ("newEXPR = "+theExpr)
		)
	)
	theexpr = thisExpr	
	debugPrint ("Final string = "+theexpr)
	
	theexpr
)

fn reformatSpecialExprCharacters expString expChar xmlChar = --converts special characters to xml friendly ones
(
	--need to do some testing on the expString to ensure we conert < and > signs

	filteredExprString = (filterstring expString expChar)
	if filteredExprString.count > 0 do
	(
-- 		thisStr = (filteredExprString[1])
-- 		for i = 2 to filteredExprString.count do
		thisStr = ""
		for i = 1 to filteredExprString.count do		
		(
			xmlSubstituteString = xmlChar
			if i == 1 do (xmlSubstituteString = "")
			thisStr = (thisStr+xmlSubstituteString+filteredExprString[i])
			expString = thisStr
		)
-- 		expString = thisStr
	)

	return expString
)

fn buildInvalidObjFile = 
(
	thisPath = maxFilePath
	thisMaxFile = (filterstring (maxFileName as string) ".")
	thisMaxFile = thisMaxFile[1]
	output_nam = (thisPath+thisMaxFile+"_Invalids.txt")	
	
	if (doesFileExist output_nam) == true do
	(
		debugPrint ("deleting old "+output_nam)
		deleteFile output_nam
	)
	
	output_fil = createfile output_nam
	
	for i = 1 to invalidObjects.count do 
	(
		format (invalidObjects[i].name+"\n") to:output_fil
	)
	
	close output_fil
	
	print ("Invalid object data output to "+output_nam)	
	
)
--query scalar driver nodes used in an expression and if they are not found in the expression object xml output them to a 'missingObject xml'
--this is useful for nodes we cannot reliable export such as joysticks
fn queryExpressionInput scalarTargets = 
(
	--we will use the hierArray array generated in a previous stage here
	obName = filterstring scalarTargets "."
	obName = obName[1]
	obName = (substring obName 2 -1)
	ob = getNodeByName obName
	
	foundObj = false
	for i in hierArray do 
	(
		if ob == i do 
		(
			foundObj = true
		)
	)
	
	if foundObj == false do 
	(
		--ok this object has not been output to the hierarchy regeneration file so we need to add it to the missing nodes file
		--so the import will fail and prompt the user to manually merge them
		appendIfUnique invalidObjects ob		
	)
	
)

fn readExpression controller = 
(
	if startedNcaFile  == false do --set wether we have opened the ncaFile
	(
		startedNcaFile = true
		--first we prep the driver file
		
		ncaFile = createfile ncaName	
	)
	

	
	exprScalarNames=#()
	scalarTargets=#()
	expressionStrings=#()
	
	theExprStr = (controller+".getExpression()")
	
	theexpr = execute theExprStr

	theexpr = removeCarriageReturnsInExpr theexpr 
	
	if theexpr  == "0" then --check to see if the expression actually has shit in it.
	(
		debugPrint ("Expression on "+controller+" is a "+"\""+"0"+"\"")
	)
	else
	(
		theScalarStr = (controller+".NumScalars()")
		theScalarCount = execute theScalarStr
			
		debugPrint ("Found "+(theScalarCount  as string)+" scalar controllers")
		
		if theScalarCount != 4 do --need to remember there are always 4 for ticks, frames, secs and normalised-time
		(
			for i = 5 to theScalarCount do
			(
				--get scalar names
				thisScalarNameStr = (controller+".GetScalarName "+(i as string))
				thisScalarName = execute thisScalarNameStr
					debugPrint ("ScalarName: "+thisScalarName )
				appendIfUnique exprScalarNames thisScalarName
				
				--get scalar targets
				thisScalarTgtStr = (controller+".GetScalarTarget "+"\""+thisScalarName+"\""+" asController:true")	
					
				debugPrint ("trying to execute "+thisScalarTgtStr )
				thisScalarTgt = execute thisScalarTgtStr
					
				if thisScalarTgt == undefined  do
				(
					debugPrint ("WARNING! "+thisScalarTgtStr+" does not appear to have a valid controller.") beep:true
					messagebox ("WARNING! "+thisScalarTgtStr+" does not appear to have a valid controller.") beep:true
				)
					
				debugPrint ("Scalar value = "+(thisScalarTgt as string))	

				thisScalarTgtCont = exprformaxobject thisScalarTgt
				appendIfUnique scalarTargets (thisScalarTgtCont as string)	
print (thisScalarTgtCont as string)	
				queryExpressionInput (thisScalarTgtCont as string)
					
				debugPrint ("appending "+(thisScalarTgtCont as string)+" to controller array...")	
			)
		)	
		
		if addedDriven == false do
		(
			addedDriven = true
			--now we need to find the parameters for the expression object
			filteredController = (filterString controller ".")

	-- 		expCont = filteredController[6]

	--*************************************************		
	--have to find a better way of finding the Z_Rotation / Translation charactersfor expCont as filteredController[x] is not working well
	--*************************************************	

			controllerToFindArray = #(
				"_Position",
				"_position",
				"_Translation",
				"_translation",
				"_Rotation",
				"_rotation",
				"_Scale",
				"_scale"
				)
			
			expCont = undefined 			
				
			for i = 1 to filteredController.count do
			(
				for c = 1 to controllerToFindArray.count do
				(
					ctf = controllerToFindArray[c]
					ctfLength = ctf.count
					
	-- 							print ("Testing "+filteredController[i]+" against "+ctf)
					
					if (substring filteredController[i] 2 (filteredController[i].count - 1)) == controllerToFindArray[c] then
					(
	-- 					print ("YYYYYYYAAAAAAAAYYYYYYY "+(substring filteredController[i] 2 (filteredController[i].count - 1))+" == "+controllerToFindArray[c] )
						expCont = filteredController[i]
					)
					else
					(
	-- 					print ("poo "+(substring filteredController[i] 2 (filteredController[i].count - 1))+" != "+controllerToFindArray[c] )
					)
				)
			)

			expObj = filteredController[1]
			
			if (substring expObj 1 1) == "$" do
			(
				expObj = (substring expObj 2 100)
			)
			
			expString = theexpr
			
			for i = 1 to specialCharacters.count do
			(
				expChar = specialCharacters[i][1]
				xmlChar = specialCharacters[i][2]
				expString = reformatSpecialExprCharacters expString expChar xmlChar 
				expCont = reformatSpecialExprCharacters expCont expChar xmlChar 
				expObj = reformatSpecialExprCharacters expObj expChar xmlChar 
			)
			
			
				
			driven = (("\t"+"<driven expCont="+"\""+(expCont)+"\""+" expObj="+"\""+(expObj)+"\""+" expString="+"\""+(expString)+"\""+">")+"¬")
			format (driven+"\n") to:ncaFile	
		)			
		
		for i = 1 to scalartargets.count do --have to do this twice so we can first of all set the headers up above
		(
			thisScalar = scalarTargets[i]
			filteredScalar = (filterString thisScalar ".")
			if filteredScalar[2] == "modifiers[#Attribute_Holder]" then
			(
	
				--ok we have found a attribute we need to prep its data to go into the line of the catt file as follows:
				--<rolloutParams attrMax="1.0" attrMin="0.0" attrName="c_squintInnerUL"/>
				--this means we have to firstly query the ranges of the attribute
				
-- 				print ("****     filtered: "+thisScalar+"    *****")
				
				thisObj = undefined
				if filteredScalar[1] == "$" then
				(
					thisObj = $.name
					--messageBox ("using $.name for filteredScalar[1]. ie "+thisObj)
				)
				else
				(
					thisObj = (substring filteredScalar[1] 2 50)
					--messageBox ("using filteredScalar[1]. ie "+thisObj)
				)
				
				attrToFind = filteredScalar[3]
				
				queryCARanges thisObj attrToFind
				attrName = (filteredScalar[4])
				--now we prep the line to format in the cattFile

				rolloutName = (filteredScalar[3])
				scalarCont = (filteredScalar[4])

				
				scalarName = exprScalarNames[i]
						
				scalarObj = thisObj

				caData1 = (("\t"+"<cAtt objName="+"\""+thisObj+"\""+" rolloutName="+"\""+rolloutName+"\""+">"))
				
				animTrackName = attrName

				--print ("Searching for "+animTrackName+" on "+thisObj)
				queryCALabel thisObj animTrackName
				
				currentSpinnerVal = execute ("$"+thisObj+".modifiers[#Attribute_Holder]."+rolloutName+"."+attrName)
				currentSpinnerVal = (currentSpinnerVal as string)
				
				debugPrint ("scalarMax = "+(scalarMax as string))
				debugPrint ("scalarMin = "+(scalarMin as string))
				debugPrint ("attrName = "+(attrName as string))
								
				--ok need to add a tag of rolloutname onto this
				tmpTag = ("?"+thisObj+rolloutName+"?")	
					
				if attrLabel != undefined then
				(
					rolloutLine = (("\t"+"\t"+tmpTag+"<rolloutParams attrMax="+"\""+scalarMax+"\""+" attrMin="+"\""+scalarMin+"\""+" attrName="+"\""+attrName+"\""+" attrLabel="+attrLabel+" attrDefault="+"\""+currentSpinnerVal+"\""+"/>"))					
				)
				else
				(
					rolloutLine = (("\t"+"\t"+tmpTag+"<rolloutParams attrMax="+"\""+scalarMax+"\""+" attrMin="+"\""+scalarMin+"\""+" attrName="+"\""+attrName+"\""+"/>"))					
				)
					
				attrLabel = undefined --reset label
				append caDataArray[1] caData1
				append caDataArray[2] rolloutLine

				--we also need to output this catt as a driver in the driver file as follows:
				--<driver rolloutName="eye_C_CTRL_A" scalarConts="c_squintInnerUL" scalarNames="c_eye_C_CTRL_squintInnerUL" scalarObjects="eye_C_CTRL"/>				
				driver = (("\t"+"\t"+"<driver rolloutName="+"\""+rolloutName+"\""+" scalarConts="+"\""+scalarCont+"\""+" scalarNames="+"\""+scalarName+"\""+" scalarObjects="+"\""+scalarObj+"\""+"/"+">"))
				format (driver+"\n") to:ncaFile
			)
			else
			(
				--ok this is not a custom attribute scalar
				
				--<driver scalarConts="Y_Position" scalarNames="outerBrow_L_CTRL_YPos" scalarObjects="outerBrow_L_CTRL"/>
				
				rolloutName = filteredScalar[3]
				
				scalarCont = undefined
				
				controllerToFindArray = #(
					"_Pos",
					"_pos",
					"_Position",
					"_position",
					"_Translation",
					"_translation",
					"_Rotation",
					"_rotation",
					"_Scale",
					"_scale"
					)				
				
				for d = 1 to filteredScalar.count do
				(
-- 					print ("Testing "+filteredScalar[d])
					for c = 1 to controllerToFindArray.count do
					(
-- 						print (controllerToFindArray[c])
						ctf = controllerToFindArray[c]
						ctfLength = ctf.count
						
-- 						if (substring filteredScalar[d] 2 (filteredScalar[d].count - 1)) == controllerToFindArray[c] then
						if (substring filteredScalar[d] 2 (filteredScalar[d].count - 1)) == controllerToFindArray[c] do
						(
-- 							print ("yay"+(substring filteredScalar[d] 2 (filteredScalar[d].count - 1))+" == "+controllerToFindArray[c] )
-- 								print ("setting scalarCont to "+filteredScalar[d])
								
							scalarCont = filteredScalar[d]
						)
-- 						else
-- 						(
-- 							print ("shit "+(substring filteredScalar[d] 2 (filteredScalar[d].count - 1))+" != "+controllerToFindArray[c] )
-- 						)
-- 						print "============"
					)
-- 					print "-------------"
				)				
				
				

				
				scalarName = exprScalarNames[i]
				scalarObj = (substring filteredScalar[1] 2 200)
				
				
				rolloutName = "noRollout"
				
-- 				driver = (("\t"+"\t"+"<driver scalarConts="+"\""+scalarCont+"\""+" scalarNames="+"\""+scalarName+"\""+" scalarObjects="+"\""+scalarObj+"\""+"/>"))
				driver = (("\t"+"\t"+"<driver rolloutName="+"\""+rolloutName+"\""+" scalarConts="+"\""+scalarCont+"\""+" scalarNames="+"\""+scalarName+"\""+" scalarObjects="+"\""+scalarObj+"\""+"/>"))
				format (driver+"\n") to:ncaFile
			)
			
			if i == scalarTargets.count do
			(
				if addedDriven == true do
				(
					--ok we need to close this driver section and reset the open section to false
					format ("\t"+"</driven>"+"\n") to:ncaFile
					addedDriven = false
				)
			)
		)
	)
)


fn outPutSpringData = 
(
	springFile = undefined
	
	existingSpringFile = doesFileExist springName
	
	if existingSpringFile == true then
	(
		print ("springName = "+springName)
		springFile = openFile springName mode:"r+"
	)
	else
	(
		springFile = createfile springName
		print ("Created "+springName)
	)	
	
	for i = 1 to sprDataArray[1].count do 
	(
		driven = sprDataArray[1][i]
		driver = sprDataArray[2][i]
		print ("Driven: "+driven)
		print ("Driver: "+driver)

		format ("\t"+driven+"\n") to:springFile
		format ("\t\t"+driver+"\n") to:springFile
		format ("\t"+"</driven>"+"\n") to:springFile
	)
	
	close springFile	
	print ("Spring data output to "+(springfile as string))
)

fn readLookAt obj cont = 
(
-- 	lookAt_weight = cont.weight 	
-- 	lookAt_relative = cont.relative 
-- 	lookAt_lookat_vector_length = cont.lookat_vector_length 
-- 	lookAt_set_orientation = cont.set_orientation 
-- 	lookAt_target_axis = cont.target_axis 
-- 	lookAt_target_axisFlip = cont.target_axisFlip 
-- 	lookAt_upnode_axis = cont.upnode_axis 
-- 	lookAt_upnode_world = cont.upnode_world 
-- 	lookAt_pickUpNode = cont.pickUpNode 
-- 	lookAt_StoUP_axis = cont.StoUP_axis 
-- 	lookAt_StoUP_axisFlip = cont.StoUP_axisFlip 
-- 	lookAt_viewline_length_abs = cont.viewline_length_abs 
-- 	lookAt_upnode_ctrl = cont.upnode_ctrl 
-- 	
-- 	lookAtTargets = #()

-- 	for i = 1 to cont.getNumTargets() do 
-- 	(
-- 		tgt = cont.getNode i
-- 		append lookAtTargets tgt
-- 	)
-- 	
-- 	lookAtTargets = lookAtTargets as string
-- 	
-- 	--now we'll prep this data for writing to file
-- 	
-- 	-- 	<driven expCont="X_Position" expObj="'MH_L_Knee'" expString="LCalfZ * -0.035">¬
-- 	-- 		<driver rolloutName="noRollout" scalarConts="Z_Rotation" scalarNames="LCalfZ" scalarObjects="SKEL_L_Calf"/>
-- 	-- 	</driven>	
-- 	
-- 	driven = ("<Looker lookAtObj="+"\""+obj.name+"\""+">¬"+"\n")
-- 	
-- 	line1 = ("<LookParams lookAt_weight="+"\""+lookAt_weight+"\""+" lookAt_relative="+"\""+lookAt_relative+"\"")
-- 	line2 = (" lookAt_lookat_vector_length="+"\""+lookAt_lookat_vector_length+"\""+" lookAt_set_orientation="+"\""+lookAt_set_orientation+"\"")
-- 	line2 = (" lookAt_target_axis="+"\""+lookAt_target_axis+"\""+" lookAt_target_axisFlip="+"\""+lookAt_target_axisFlip+"\"")
-- 	line3 = (" lookAt_upnode_axis="+"\""+lookAt_upnode_axis+"\""+" lookAt_upnode_world="+"\""+lookAt_upnode_world+"\"")
-- 	line4 = (" lookAt_pickUpNode="+"\""+lookAt_pickUpNode+"\""+" lookAt_StoUP_axis="+"\""+lookAt_StoUP_axis+"\"")
-- 	line5 = (" lookAt_StoUP_axisFlip="+"\""+lookAt_StoUP_axisFlip+"\""+" lookAt_viewline_length_abs="+"\""+lookAt_viewline_length_abs+"\"")
-- 	line6 = (" lookAt_upnode_ctrl="+"\""+lookAt_upnode_ctrl+"\"")
-- 	line7 = (+" />"+"\n")
-- 	line8 = 
-- 	
-- 	driver = (line1+line2+line3+line4+line5+line6+line7)
)

fn readSpring obj controller transType = --read spring off controller and also pass in if this is pos or rot
(
		
	springStrengthX = controller.StrengthX 
	springStrengthY = controller.StrengthY
	springStrengthZ = controller.StrengthZ
	
	springDampenX = controller.DampenX
	springDampenY = controller.DampenY
	springDampenZ = controller.DampenZ
	
	springLinkParams = controller.linkParams 
	springXInfluence = controller.xInfluence 
	springYInfluence = controller.yInfluence 
	springZInfluence = controller.zInfluence 
	springXLimitMin = controller.xLimitMin 
	springYLimitMin = controller.yLimitMin 
	springZLimitMin = controller.zLimitMin 
	springXLimitMax = controller.xLimitMax 
	springYLimitMax = controller.yLimitMax 
	springZLimitMax = controller.zLimitMax 
	springPreserveXFormsOnFreeze = controller.preserveXFormsOnFreeze 
	
	springGravityX = controller.gravityX
	springGravityY = controller.gravityY
	springGravityZ = controller.gravityZ
	springGravityAxisX = controller.gravity_axisX
	springGravityAxisY = controller.gravity_axisY
	springGravityAxisZ = controller.gravity_axisZ
	

	driven = ("<driven spCont="+"\""+transType+"\""+" spObj="+"\""+obj.name+"\""+">¬")
	driver = ("<driver springStrengthX= "+"\""+(springStrengthX as string)+"\""+" springStrengthY= "+"\""+(springStrengthY as string)+"\""+" springStrengthZ= "+"\""+(springStrengthZ as string)+"\""+" springDampenX= "+"\""+(springDampenX as string)+"\""+" springDampenY= "+"\""+(springDampenY as string)+"\""+" springDampenZ= "+"\""+(springDampenZ as string)+"\""+" springLinkParams= "+"\""+(springLinkParams as string)+"\""+" springXInfluence= "+"\""+(springXInfluence as string)+"\""+" springYInfluence= "+"\""+(springYInfluence as string)+"\""+" springZInfluence= "+"\""+(springZInfluence as string)+"\""+" springXLimitMin= "+"\""+(springXLimitMin as string)+"\""+" springYLimitMin= "+"\""+(springYLimitMin as string)+"\""+" springZLimitMin= "+"\""+(springZLimitMin as string)+"\""+" springXLimitMax= "+"\""+(springXLimitMax as string)+"\""+" springYLimitMax= "+"\""+(springYLimitMax as string)+"\""+" springZLimitMax= "+"\""+(springZLimitMax as string)+"\""+" springPreserveXFormsOnFreeze = "+"\""+(springPreserveXFormsOnFreeze as string)+"\""+" springGravityX= "+"\""+(springGravityX as string)+"\""+" springGravityY= "+"\""+(springGravityY as string)+"\""+" springGravityZ= "+"\""+(springGravityZ as string)+"\""+" springGravityAxisX= "+"\""+(springGravityAxisX as string)+"\""+" springGravityAxisY= "+"\""+(springGravityAxisY as string)+"\""+" springGravityAxisZ= "+"\""+(springGravityAxisZ as string)+"\""+" />")+"\""

	--we append the data to an array so that it can all be added to the spring file in one go
	append sprDataArray[1] driven
	append sprDataArray[2] driver
	

)








-------------------------------------------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------------------------------------------

fn posXYZ obj = 
(
	if (classof obj.position.controller as string) == "RsSpring" do
	(

		readSpring obj obj.position.controller "Position" 
	)
	if (classof obj.position.controller as string) == "Position_XYZ" do
	(	
		cont = "Float_Expression"			
		if (classof obj.position.controller.X_Position.controller as string) == cont do
		(
			controller  = ("$'"+obj.name+"'.position.controller.X_Position.controller" as string)
				debugPrint ("Querying expression on "+controller)
			readExpression controller
			
			trType = "false"

		)
		if (classof obj.position.controller.Y_Position.controller as string) == cont do
		(
			controller  = ("$'"+obj.name+"'.position.controller.Y_Position.controller" as string)
				debugPrint ("Querying expression on "+controller)
			readExpression controller
			
			trType = "false"
		)	
		if (classof obj.position.controller.Z_Position.controller as string) == cont do
		(
			controller  = ("$'"+obj.name+"'.position.controller.Z_Position.controller" as string)
				debugPrint ("Querying expression on "+controller)
			readExpression controller
			
				trType = "false"

		)
	)
)

fn posList obj = 
(
	for i = 2 to obj.position.controller.count do --skip 1st controller as thats the frozen one
	(
		if (classof obj.position.controller[i].controller as string) == "RsSpring" do
		(
			print ("Controller: "+(obj.position.controller[i]  as string))
			readSpring obj obj.position.controller[i] "Position" 
		)
		if (classof obj.position.controller[i].controller as string) == "Position_XYZ" do
		(
			cont = "Float_Expression"
			
			if (classof obj.position.controller[i].X_Position.controller as string) == cont do
			(
				controller  = ("$'"+obj.name+"'.position.controller["+(i as string)+"].X_Position.controller" as string)
					debugPrint ("Querying expression on "+controller)
				readExpression controller
				
				trType = "true"
			)
			if (classof obj.position.controller[i].Y_Position.controller as string) == cont do
			(
				controller  = ("$'"+obj.name+"'.position.controller["+(i as string)+"].Y_Position.controller" as string)
					debugPrint ("Querying expression on "+controller)
				readExpression controller
				
				trType = "true"

			)
			if (classof obj.position.controller[i].Z_Position.controller as string) == cont do
			(
				controller  = ("$'"+obj.name+"'.position.controller["+(i as string)+"].Z_Position.controller" as string)
					debugPrint ("Querying expression on "+controller)
				readExpression controller
				
				trType = "true"
			)		
		)
	)	
)

fn rotEulerXYZ obj = 
(
	if (classof obj.rotation.controller as string) == "RsSpring" do
	(
		readSpring obj obj.rotation.controller "Rotation"
	)
	if (classof obj.rotation.controller as string) == "Euler_XYZ" do
	(
		cont = "Float_Expression"
		if (classof obj.Rotation.controller.X_Rotation.controller as string) == cont do
		(
			controller  = ("$'"+obj.name+"'.Rotation.controller.X_Rotation.controller" as string)
				debugPrint ("Querying expression on "+controller)
			readExpression controller
			
			trType = "false"
			
		)
		if (classof obj.Rotation.controller.Y_Rotation.controller as string) == cont do
		(
			controller  = ("$'"+obj.name+"'.Rotation.controller.Y_Rotation.controller" as string)
				debugPrint ("Querying expression on "+controller)
			readExpression controller
			
			trType = "false"
			
		)	
		if (classof obj.Rotation.controller.Z_Rotation.controller as string) == cont do
		(
			controller  = ("$'"+obj.name+"'.Rotation.controller.Z_Rotation.controller" as string)
				debugPrint ("Querying expression on "+controller)
			readExpression controller
			
			trType = "false"

		)	
	)
)

fn rotList obj = 
(
	for i = 2 to obj.rotation.controller.count do --skip 1st controller as thats the frozen one
	(
		if (classof obj.rotation.controller[i].controller as string) == "RsSpring" do
		(
			readSpring obj obj.rotation.controller[i] "Rotation"
		)

		if (obj.rotation.controller[i].controller as string) == "SubAnim:LookAt_Constraint" do
		(
			readLookAt obj obj.rotation.controller[i] 
		)		
		
		if (classof obj.rotation.controller[i].controller as string) == "Euler_XYZ" do
		(
			cont = "Float_Expression"
			if (classof obj.rotation.controller[i].X_rotation.controller as string) == cont do
			(
				controller  = ("$'"+obj.name+"'.rotation.controller["+(i as string)+"].X_rotation.controller" as string)
					debugPrint ("Querying expression on "+controller)
				readExpression controller		

				trType = "true"
				
			)
			if (classof obj.rotation.controller[i].Y_rotation.controller as string) == cont do
			(
				controller  = ("$'"+obj.name+"'.rotation.controller["+(i as string)+"].Y_rotation.controller" as string)
					debugPrint ("Querying expression on "+controller)
				readExpression controller		

				trType = "true"

			)
			if (classof obj.rotation.controller[i].Z_rotation.controller as string) == cont do
			(
				controller  = ("$'"+obj.name+"'.rotation.controller["+(i as string)+"].Z_rotation.controller" as string)
					debugPrint ("Querying expression on "+controller)
				readExpression controller		

				trType = "true"

			)		
		)
	)		
)
	
fn sclXYZ obj = 
(
	if (classof obj.scale.controller as string) == "RsSpring" do
	(
		readSpring obj obj.scale.controller "Scale"
	)
	if (classof obj.scale.controller as string) == "ScaleXYZ" do
	(		
		cont = "Float_Expression"
		if (classof obj.Scale.controller.X_Scale.controller as string) == cont do
		(
			controller  = ("$'"+obj.name+"'.Scale.controller.X_Scale.controller" as string)
				debugPrint ("Querying expression on "+controller)
			readExpression controller
			
			trType = "false"
			
		)
		if (classof obj.Scale.controller.Y_Scale.controller as string) == cont do
		(
			controller  = ("$'"+obj.name+"'.Scale.controller.Y_Scale.controller" as string)
				debugPrint ("Querying expression on "+controller)
			readExpression controller
			
			trType = "false"

		)	
		if (classof obj.Scale.controller.Z_Scale.controller as string) == cont do
		(
			controller  = ("$'"+obj.name+"'.Scale.controller.Z_Scale.controller" as string)
				debugPrint ("Querying expression on "+controller)
			readExpression controller
			
			trType = "false"
			
		)		
	)
)

fn sclList obj = 
(
	for i = 2 to obj.scale.controller.count do --skip 1st controller as thats the frozen one
	(

		if (classof obj.scale.controller[i].controller as string) == "RsSpring" do
		(
			readSpring obj obj.scale.controller[i] "Scale"
		)
		if (classof obj.scale.controller[i].controller as string) == "ScaleXYZ" do
		(	
			cont = "Float_Expression"				
			if (classof obj.scale.controller[i].X_scale.controller as string) == cont do
			(
				controller  = ("$'"+obj.name+"'.scale.controller["+(i as string)+"].X_scale.controller" as string)
					debugPrint ("Querying expression on "+controller)
				readExpression controller	
				
				trType = "true"

			)
			if (classof obj.scale.controller[i].Y_scale.controller as string) == cont do
			(
				controller  = ("$'"+obj.name+"'.scale.controller["+(i as string)+"].Y_scale.controller" as string)
					debugPrint ("Querying expression on "+controller)
				readExpression controller	
				
				trType = "true"
				
			)
			if (classof obj.scale.controller[i].Z_scale.controller as string) == cont do
			(
				controller  = ("$'"+obj.name+"'.scale.controller["+(i as string)+"].Z_scale.controller" as string)
					debugPrint ("Querying expression on "+controller)
				readExpression controller	
				
				trType = "true"

			)		
		)
	)		
)







fn queryFloatExpression obj = 
(
	debugPrint ("Testing "+obj.name)
	if (classof obj.position.controller as string) == "position_list" then
	(
		debugPrint ("Position List found on "+obj.name)
		posList obj
	)
	else
	(
		if (classof obj.position.controller as string) == "Position_XYZ" do
		(
			debugPrint ("Position XYZ found on "+obj.name)
			posXYZ obj
		)
	)

	if (classof obj.rotation.controller as string) == "rotation_list" then
	(
		debugPrint ("Rotation List found on "+obj.name)
		rotList obj
	)
	else
	(
		if (classof obj.rotation.controller as string) == "Euler_XYZ" do
		(
			debugPrint ("Euler XYZ found on "+obj.name)
			rotEulerXYZ obj
		)
	)

	if (classof obj.scale.controller as string) == "scale_list" then
	(
		debugPrint ("Scale List found on "+obj.name)
		sclList obj
	)
	else
	(
		if (classof obj.scale.controller as string) == "Controller:ScaleXYZ" do
		(
			debugPrint ("Scale XYZ found on "+obj.name)
			sclXYZ obj
		)
	)
)

fn findExpressionObjects selectedArray = 
(
	if (doesFileExist driverXML) == true do
	(

		debugPrint ("deleting old "+driverXML)
		deleteFile driverXML
	)

	if (doesFileExist cAttXML) == true do
	(
		debugPrint ("deleting old "+cAttXML)
		deletefile cAttXML
	)
	
	if (doesFileExist springXML) == true do
	(
		Print ("deleting old "+springXML)
		deletefile springXML
	)

	if (doesFileExist lookATXML) == true do
	(
		Print ("deleting old "+lookATXML)
		deletefile lookATXML
	)
	
	for o in selectedArray do 
	(
		queryFloatExpression o --this will fire off the queries for expressions and springs
	)
		
	if ncaFile != undefined do
	(
		debugPrint ("closing ncafile")
		--add the end driver section and close
 		
		close ncaFile
	)
	
	--now prep the catt file
print "running outputSpringData"	
	outPutSpringData()
print "running PrepCattXML"	
	prepCattXML()
print "running concatXML"	
	concatXML()
print "running buildInvalidObjFile"	
	buildInvalidObjFile()

)


-- clearListener()

selectedArray = selection as array
findExpressionObjects selectedArray
