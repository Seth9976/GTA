--
-- File:: rockstar/helpers/pedaudiotag.ms
-- Description:: Rockstar Ped Audio Tagger Tool: Tag ped components with audio tags
--
-- Author:: Luke Openshaw <luke.openshaw@rockstarnorth.com>
-- Date:: 02/03/2007
--

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------
filein "pipeline/util/string.ms"

-----------------------------------------------------------------------------
-- Rollout
-----------------------------------------------------------------------------
rollout RsAudioTaggerRoll "Ped Component Audio Tagger" width:720 height:250
(
	-- pedVariations.dat data is loaded into these structures
	struct pedVarEntry (compName, geom, hot, cold, work, casual, mat1=0, res1a=-1, res1b=-1, res2a=-1, res2b=-1, audioid)
	struct pedEntry (pedName, pedNo, entryArr=#(), comment)
	local pedArr = #() --List of all pedEntrys ripped from the pedVariations file	
		
	-- Scene specific data
	struct pedComponent (componentObjs=#(), componentNames=#())
	local headsStrct -- List of all head objects in max scene
	local uppersStrct
	local lowersStrct
	local feetStrct
	local susesStrct
	local sus2sStrct
	local hairStrct
	local headPropsStrct
	
	-- Tag data as per audio document 
	struct tagMapper (audioTags=#(), audioTagsIds=#())
	local headTagStrct -- List of all available head tags and their ids.  Hardcoded in fn InitialiseTagStruct()
	local upperTagStrct
	local lowerTagStrct
	local feetTagStrct
	local suseTagStrct
	local sus2TagStrct
	local hairTagStrct
	local headPropsTagStrct
	
	-- updated this enum to match https://devstar.rockstargames.com/wiki/index.php/Ped_Components, suse is not used anymore so value is irrelevant
	local compEnums =#(#("head", "uppr", "lowr", "suse", "feet", "hair", "teef", "p_head", "p_eyes", "p_ears"), #(0, 3, 4, 3, 6, 2, 7, 100, 101, 102))
	--local currentEntry
	
	local footLess = false

	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	hyperlink lnkHelp		"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Ped_Audio_Tag" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)

	label lblHead "Heads" pos:[11, 6]
	label lblUpper "Upper" pos:[151, 6]
	label lblLower "Lower" pos:[291, 6]
	label lblFeet "Feet" pos:[431, 6]
	label lblSuse "Special Use" pos:[571, 6]
	label lblSus2 "Special Use 2" pos:[711, 6]
	label lblHair "Hair" pos:[851, 6]
	label lblHeadProps "Head Props" pos:[991, 6]
	
	dropdownlist lstHeads pos:[10,25] width:135 height:94
	dropdownlist lstUppers pos:[150,25] width:135 height:94
	dropdownlist lstLowers pos:[290,25] width:135 height:94
	dropdownlist lstFeet pos:[430,25] width:135 height:94
	dropdownlist lstSuses pos:[570,25] width:135 height:94
	dropdownlist lstSus2s pos:[710,25] width:135 height:94
	dropdownlist lstHair pos:[850,25] width:135 height:94
	dropdownlist lstHeadProps pos:[990,25] width:135 height:94
	
	checkbox chkHeadBulk "Bulking" pos:[10,50]
	checkbox chkHeadJob "Job" pos:[80,50]
	checkbox chkUppersBulk "Bulking" pos:[150,50]
	checkbox chkUppersJob "Job" pos:[220,50]
	checkbox chkLowersBulk "Bulking" pos:[290,50]
	checkbox chkLowersJob "Job" pos:[360,50]
	checkbox chkFeetBulk "Bulking" pos:[430,50]
	checkbox chkFeetJob "Job" pos:[500,50]
	checkbox chkSusesBulk "Bulking" pos:[570,50]
	checkbox chkSusesJob "Job" pos:[640,50]
	checkbox chkSus2sBulk "Bulking" pos:[710,50]
	checkbox chkSus2sJob "Job" pos:[780,50]
	checkbox chkHairBulk "Bulking" pos:[850,50]
	checkbox chkHairJob "Job" pos:[920,50]
	checkbox chkHeadPropsBulk "Bulking" pos:[990,50]
	checkbox chkHeadPropsJob "Job" pos:[1060,50]
	
	checkbox chkHeadSunny "Sunny" pos:[10,75]
	checkbox chkHeadWet "Wet" pos:[80,75]
	checkbox chkUppersSunny "Sunny" pos:[150,75]
	checkbox chkUppersWet "Wet" pos:[220,75]
	checkbox chkLowersSunny "Sunny" pos:[290,75]
	checkbox chkLowersWet "Wet" pos:[360,75]
	checkbox chkFeetSunny "Sunny" pos:[430,75]
	checkbox chkFeetWet "Wet" pos:[500,75]
	checkbox chkSusesSunny "Sunny" pos:[570,75]
	checkbox chkSusesWet "Wet" pos:[640,75]
	checkbox chkSus2sSunny "Sunny" pos:[710,75]
	checkbox chkSus2sWet "Wet" pos:[780,75]
	checkbox chkHairSunny "Sunny" pos:[850,75]
	checkbox chkHairWet "Wet" pos:[920,75]
	checkbox chkHeadPropsSunny "Sunny" pos:[990,75]
	checkbox chkHeadPropsWet "Wet" pos:[1060,75]
	
	dropdownlist lstHeadTags pos:[10,100] width:135 height:94 
	dropdownlist lstUpperTags pos:[150,100] width:135 height:94 
	dropdownlist lstLowerTags pos:[290,100] width:135 height:94 
	dropdownlist lstFeetTags pos:[430,100] width:135 height:94 
	dropdownlist lstSuseTags pos:[570,100] width:135 height:94
	dropdownlist lstSus2Tags pos:[710,100] width:135 height:94
	dropdownlist lstHairTags pos:[850,100] width:135 height:94 
	dropdownlist lstHeadPropsTags pos:[990,100] width:135 height:94
	
	button btnSave "Save settings" pos:[187,135] width:168 height:48
	button btnReload "Reload from File" pos:[387,135] width:168 height:48
	button btnReset "Reset to Defaults" pos:[587,135] width:168 height:48
	
	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////
	
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	fn QSortFunction value1 value2 = (
		
		if value1.pedName < value2.pedName then
			return -1
		else if value2.pedName < value1.pedName then
			return 1
		else if value1.pedName == value2.pedName then
			return 0
		else 
			messagebox "An error has occured during sorting of the ped vars"

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------			
	fn GetTargetPed = (
		modelname = substring maxfilename 1 (maxfilename.count - 4)   

		for ped in pedArr do (
			if RsLowercase modelname == RsLowercase ped.pedName then (
				return ped

			)
		)

		newPedEntry = pedEntry pedName:modelname pedNo:1
		append pedArr newPedEntry

		return newPedEntry
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------			
	fn GetPedEntry compType compGeomIdx = (
		targetPed = GetTargetPed()
		for entry in targetPed.entryArr do (
			if entry.compName == compType and entry.geom == compGeomIdx then return entry
		)
		
		return undefined
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	fn GetComponentGeomIdx2 lstComponent = (
		if lstComponent.selection > 0 then (
			compIdx = (substring lstComponent.items[lstComponent.selection] 8 3) as integer
			return compIdx
		)
		return -1
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	fn GetComponentGeomIdx lstComponent = (
		if lstComponent.selection > 0 then (
			compIdx = (substring lstComponent.items[lstComponent.selection] 6 3) as integer
			return compIdx
		)
		return -1
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------			
	fn SetTagsForCurrentPed lstComponent lstComponentTags tagStrct compType chkBulk chkJob chkSunny chkWet= (
		
		if lstComponent.selection > 0 then (
			if compType == "p_head" then ( 
				compIdx = (substring lstComponent.items[lstComponent.selection] 8 3) as integer
			)
			else (
				compIdx = (substring lstComponent.items[lstComponent.selection] 6 3) as integer
			)
		)
		
		if compIdx != undefined then (
		
			targetPed = GetTargetPed()


			if targetPed != undefined then (
				for entry in targetPed.entryArr do (

					if entry.compname == compType then (
						
						for i=1 to tagStrct.audioTagsIds.count do (
							
							if tagStrct.audioTagsIds[i] == entry.audioid as integer and compIdx == entry.geom as integer then (		
								lstComponentTags.selection = i
								chkBulk.tristate = (entry.hot as integer)
								chkJob.tristate = (entry.cold as integer)
								chkSunny.tristate = (entry.work as integer)
								chkWet.tristate = (entry.casual as integer)
								return true
							)
						)
					)
				)
			)
		)
		lstComponentTags.selection = 1
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------			
	fn UpdateStructureWithRestriction compType compGeomIdx restrictedObjGeomIdx restrictedObjEnum restrictionName = (
		targetPed = GetTargetPed()

		tempEntry = undefined

		i = 1
		for entry in targetPed.entryArr do (
			if entry.compName == compType and entry.geom as integer == compGeomIdx then (
				tempEntry = entry
				deleteItem targetPed.entryArr i
			)
		i = i + 1
		)

		if tempEntry != undefined then (
			if RsLowercase restrictionName == "prohibit1" then (
				tempEntry.res1a = restrictedObjEnum
				tempEntry.res1b = restrictedObjGeomIdx
			)
			else if RsLowercase restrictionName == "prohibit2" then (
				tempEntry.res2a = restrictedObjEnum
				tempEntry.res2b = restrictedObjGeomIdx
			)
		)
		else (
			if RsLowercase restrictionName == "prohibit1" then tempEntry = pedVarEntry compName:compType geom:compGeomIdx hot:"0" cold:"0" work:"0" casual:"0" mat1:"0" res1a:restrictedObjEnum res1b:restrictedObjGeomIdx res2a:"-1" res2b:"-1" audioid:"0"
			if RsLowercase restrictionName == "prohibit2" then tempEntry = pedVarEntry compName:compType geom:compGeomIdx hot:"0" cold:"0" work:"0" casual:"0" mat1:"0" res1a:"-1" res1b:"-1" res2a:restrictedObjEnum res2b:restrictedObjGeomIdx audioid:"0"
			
		)

		append targetPed.entryArr tempEntry
				
	)
	
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------			
	fn UpdateStructureWithTag compType compGeomIdx idxNewSel compTagStruct bulk job sunny wet = (
		targetPed = GetTargetPed()

		tempEntry = undefined

		i = 1
		for entry in targetPed.entryArr do (
			if entry.compName == compType and entry.geom as integer == compGeomIdx then (
				tempEntry = entry
				deleteItem targetPed.entryArr i
			)
		i = i + 1
		)
		
		if tempEntry != undefined then (
			tempEntry.audioid = compTagStruct.audioTagsIds[idxNewSel] --as string
			tempEntry.hot = bulk
			tempEntry.cold = job
			tempEntry.work = sunny
			tempEntry.casual = wet
			
		)
		else (
			tempEntry = pedVarEntry compName:compType geom:compGeomIdx hot:bulk  cold:job   work:"0" casual:"0" mat1:"0" res1a:"-1" res1b:"-1" res2a:"-1" res2b:"-1" audioid:compTagStruct.audioTagsIds[idxNewSel] 
			
		)
		
		append targetPed.entryArr tempEntry
			
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------			
	fn SetComponentRestriction compObj restrictionName = (
		
		restrictedObjName = getUserProp compObj restrictionName

		if restrictedObjName != undefined then (
			
			if RsLowercase(substring restrictedObjName  1 6) == "p_head" or RsLowercase(substring restrictedObjName  1 6) == "p_ears" or RsLowercase(substring restrictedObjName  1 6) == "p_eyes" then (
				restrictedObjType = RsLowercase (substring restrictedObjName 1 6)
				restrictedObjGeomIdx = (substring restrictedObjName 8 3) as integer
			) else (
				restrictedObjType = RsLowercase (substring restrictedObjName 1 4)
				restrictedObjGeomIdx = (substring restrictedObjName 6 3) as integer
			)
			
			if GetPedEntry restrictedObjType restrictedObjGeomIdx == undefined then (
				targetPed = GetTargetPed()
				tempEntry = pedVarEntry compName:restrictedObjType geom:restrictedObjGeomIdx hot:"0" cold:"0" work:"0" casual:"0" mat1:"0" res1a:"-1" res1b:"-1" res2a:"-1" res2b:"-1" audioid:"0"
				append targetPed.entryArr tempEntry
			)
			
			restrictedObjEnum = undefined
			selString = ("select $" + (substring restrictedObjName 1 (restrictedObjName.count - 2)) + "*")
			
			execute selString

			if selection[1] == undefined then (
				messagebox ("Restricted object " + restrictedObjName + " on " + compObj.name + " does not exist.  Restriction ignored.")
				return false
			)
			else (

				--currentPed = GetTargePed()
				--Make sure restricted object exists in pedEntry.  Add if not

				for i=1 to compEnums[1].count do (
					if restrictedObjType == compEnums[1][i] then (
						restrictedObjEnum = compEnums[2][i]
					)
					i = i + 1
				)
				
				
				if RsLowercase(substring compObj.name 1 6) == "p_head" or RsLowercase(substring compObj.name 1 6) == "p_ears"  or RsLowercase(substring compObj.name 1 6) == "p_eyes" then (
					compObjType = RsLowercase (substring compObj.name 1 6)
					compObjGeomIndex = (substring compObj.name 8 3) as integer
				) else (
					compObjType = RsLowercase (substring compObj.name 1 4)
					compObjGeomIndex = (substring compObj.name 6 3) as integer
				)
				
				
				UpdateStructureWithRestriction compObjType compObjGeomIndex restrictedObjGeomIdx restrictedObjEnum restrictionName  
				

				-- Update struct record with restriction
			)

		)
		else
		(
			
			if RsLowercase(substring compObj.name 1 6) == "p_head" or RsLowercase(substring compObj.name 1 6) == "p_ears" or RsLowercase(substring compObj.name 1 6) == "p_eyes" then (
				compObjType = RsLowercase (substring compObj.name 1 6)
				compObjGeomIndex = (substring compObj.name 8 3) as integer
			) else (
				compObjType = RsLowercase (substring compObj.name 1 4)
				compObjGeomIndex = (substring compObj.name 6 3) as integer
			)
							
			UpdateStructureWithRestriction compObjType compObjGeomIndex -1 -1 restrictionName 
		)
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------			
	fn SetComponentRestrictions = (
		for head in headsStrct.componentObjs do (
			SetComponentRestriction head "prohibit1" geoNameLen:4
			SetComponentRestriction head "prohibit2" geoNameLen:4
		)
		for uppr in uppersStrct.componentObjs do (
			SetComponentRestriction uppr "prohibit1"
			SetComponentRestriction uppr "prohibit2"
		)
		for lowr in lowersStrct.componentObjs do (
			SetComponentRestriction lowr "prohibit1"
			SetComponentRestriction lowr "prohibit2"
		)
		for feet in feetStrct.componentObjs do (
			SetComponentRestriction feet "prohibit1"
			SetComponentRestriction feet "prohibit2"
		)
		for suse in susesStrct.componentObjs do (
			SetComponentRestriction suse "prohibit1"
			SetComponentRestriction suse "prohibit2"
		)
		for sus2 in sus2sStrct.componentObjs do (
			SetComponentRestriction sus2 "prohibit1"
			SetComponentRestriction sus2 "prohibit2"
		)
		for hair in hairStrct.componentObjs do (
			SetComponentRestriction hair "prohibit1"
			SetComponentRestriction hair "prohibit2"
		)
		for headProp in headPropsStrct.componentObjs do (
			SetComponentRestriction headProp "prohibit1" geoNameLen:6
			SetComponentRestriction headProp "prohibit2" geoNameLen:6
		)		
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	fn InitialiseTagStruct = (
		-- Data pulled from GTA/Docs/Audio/Ped Clothing audio tags.doc
		headTagStrct = tagMapper audioTags:#("Unmarked", "Crash Helmet", "Hard Hat", "Hard Hat + Head Phones", "Head Phones", "Soft Hat", "Bald", "Bald + Headphones", "Long Hair", "Long Hair + Headphones", "Short Hair", "Short Hair + headphones") audioTagsIds:#(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11)
		upperTagStrct = tagMapper audioTags:#("Unmarked", "Cotton/Wool/Suit", "Polyester/Shell Suit", "Canvas/Denim", "Puffer Jacket", "Water Proof", "Leather", "Bare") audioTagsIds:#(0, 1, 2, 3, 4, 5, 6, 15)
		lowerTagStrct = tagMapper audioTags:#("Unmarked", "Cotton/Wool/Suit", "Cotton/Wool/Suit + Pocket", "Polyester/Shell Suit", "Polyester/Shell Suit + Pocket", "Water Proof", "Water Proof + Pocket", "Leather", "Leather + Pocket", "Skirt Short Soft", "Skirt Long Soft", "Canvas Denim", "Canvas Denim + Pocket", "Bare Legs") audioTagsIds:#(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 15)
		feetTagStrct = tagMapper audioTags:#("Unmarked", "Casual Shoes/Boots", "Trainers", "Smart Leater Soled Shoes", "High Heels", "Flip Flops", "Heavy Boots", "Bare Feet") audioTagsIds:#(0, 1, 2, 3, 4, 5, 6, 15)
		suseTagStrct = tagMapper audioTags:#("Unmarked", "Gym Bag", "Crash Helmet") audioTagsIds:#(0, 1, 2)
		sus2TagStrct = tagMapper audioTags:#("Unmarked", "Gym Bag") audioTagsIds:#(0, 1)
		hairTagStrct = tagMapper audioTags:#("Unmarked") audioTagsIds:#(0)
		headPropsTagStrct = tagMapper audioTags:#("Unmarked", "Crash Helmet") audioTagsIds:#(0, 1)
		
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	fn StreamInPedVarFile = (
		fname = "x:\\" + RsConfigGetProjectName() + "\\build\\dev\\common\\data\\pedVariations.dat"
		fiStream = openfile fname mode:"r+"
		
		currentLine = ""
		
		if fiStream == undefined then (
			messagebox "Failed to open pedVariations.dat for writing.  Check that is exists and is writeable"
			return false
		)
		while eof fiStream == false do (
			currentLine = readline fiStream
			currComment = undefined
			
			if currentLine [1] == "#"  then (
				currComment = currentLine
				currentLine = readline fiStream
			)
			
			lineTokens = filterstring currentLine ","
			if currentLine != "" then (
				currPed = pedEntry pedName:lineTokens[1]
				currPed.pedNo = lineTokens[2]
				currPed.comment = currComment
				

				while currentLine != "end" and eof fiStream == false do (

					currentLine = readline fiStream

					if currentLine [1] == "#"  then currentLine = readline fiStream

					if currentLine != "end" then (
						--print currentLine
						lineTokens = filterstring currentLine ","
						if lineTokens.count != 0 then (

							if lineTokens.count == 11 then insertItem 0 lineTokens 7
							currEntry = pedVarEntry compName:lineTokens[1] geom:(lineTokens[2] as integer) hot:(lineTokens[3] as integer) cold:(lineTokens[4] as integer) work:(lineTokens[5] as integer) casual:(lineTokens[6] as integer) mat1:(lineTokens[7] as integer) res1a:(lineTokens[8] as integer) res1b:(lineTokens[9] as integer) res2a:(lineTokens[10] as integer) res2b:(lineTokens[11] as integer) audioid:(lineTokens[12] as integer)
							append currPed.entryArr currEntry
						)
					)


				)
				append pedArr currPed
			)
			
		)
		close fiStream 
		
		return true
		
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	fn WritePedVarFile = (
		
		
		fiStream = createfile ("x:\\" + RsConfigGetProjectName() + "\\build\\dev\\common\\data\\pedVariations.dat")
		headStream = "#slot		geometry	BULK	JOB	SUNNY	WET	MAT1	RES1A	RES1B	RES2A	RES2B		AUDIO ID\n"
		
		qsort pedArr QSortFunction
		
		
		for ped in pedArr do (
			if ped.comment != undefined then format (ped.comment + "\n") to: fiStream

			pedEntryStr = (ped.pedName as string) + ",\t\t" + (ped.entryArr.count as string) + "\n"
			
			
			format pedEntryStr to: fiStream
			format headStream to: fiStream
			
			for entry in ped.entryArr do (
				
				builtEntry = entry.compName + ",\t\t" + (entry.geom as string) + ",\t\t" + (entry.hot as string) + ",\t" + (entry.cold as string) + ",\t" + (entry.work as string) + ",\t" + (entry.casual as string) + ",\t" + (entry.mat1 as string) + ",\t" + (entry.res1a as string) + ",\t" + (entry.res1b as string) + ",\t" + (entry.res2a as string)  + ",\t" + (entry.res2b as string) + ",\t\t" + (entry.audioid as string)
				format (builtEntry + "\n") to: fiStream
			)
			format "end\n" to: fiStream
		)
		close fiStream
		
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	fn InitialiseListBoxes = (
		modelName = substring maxfilename 1 (maxfilename.count - 4)
				
		if execute ("$" + modelName) == undefined then (
			messagebox "This model can't be tagged as it is an incomplete asset.  Speak to a character artist"
			
			return false
		)
		execute ("select $" + modelName)
		
		
		sceneObj = selection[1]
		
		if sceneObj == undefined then return false
		
		
		headsArr = #()
		uppersArr = #()
		lowersArr = #()
		feetArr = #()
		susesArr = #()
		sus2sArr = #()
		hairArr = #()
		headPropsArr = #()
		
		headsNameArr = #()
		uppersNameArr = #()
		lowersNameArr = #()
		feetNameArr = #()
		susesNameArr = #()
		sus2sNameArr = #()
		hairNameArr = #()
		headPropsNameArr = #()
		
		
		
		for sceneObjChild in sceneObj.children do (
			sceneObjChildName = RsLowercase sceneObjChild.name
			
			if (substring sceneObjChildName 1 4) == "head" then (
				append headsArr sceneObjChild
				append headsNameArr sceneObjChild.name
			)
			else if (substring sceneObjChildName 1 4) == "lowr" then (
				append lowersArr sceneObjChild
				append lowersNameArr sceneObjChild.name
			)
			else if (substring sceneObjChildName 1 4) == "uppr" then (
				append uppersArr sceneObjChild
				append uppersNameArr sceneObjChild.name
			)
			else if (substring sceneObjChildName 1 4) == "feet" then (
				append feetArr sceneObjChild
				append feetNameArr sceneObjChild.name
			)
			else if (substring sceneObjChildName 1 4) == "suse" then (
				append susesArr sceneObjChild
				append susesNameArr sceneObjChild.name
			)
			else if (substring sceneObjChildName 1 4) == "sus2" then (
				append sus2sArr sceneObjChild
				append sus2sNameArr sceneObjChild.name
			)
			else if (substring sceneObjChildName 1 6) == "p_head" then (
				append headPropsArr sceneObjChild
				append headPropsNameArr sceneObjChild.name
			)
			else if (substring sceneObjChildName 1 4) == "hair" then (
				append hairArr sceneObjChild
				append hairNameArr sceneObjChild.name
			)
			
		)
		
		headsStrct = pedComponent headsArr headsNameArr
		lowersStrct = pedComponent lowersArr lowersNameArr
		uppersStrct = pedComponent uppersArr uppersNameArr
		feetStrct = pedComponent feetArr feetNameArr
		susesStrct = pedComponent susesArr susesNameArr
		sus2sStrct = pedComponent sus2sArr sus2sNameArr
		hairStrct = pedComponent hairArr hairNameArr
		headPropsStrct = pedComponent headPropsArr headPropsNameArr
		
		lstHeads.items = headsStrct.componentNames
		lstHeadTags.items = headTagStrct.audioTags
		
		lstLowers.items = lowersStrct.componentNames
		lstLowerTags.items = lowerTagStrct.audioTags
		
		lstUppers.items = uppersStrct.componentNames
		lstUpperTags.items = upperTagStrct.audioTags
		
		if hairStrct.componentNames.count > 0 then ( 
			lstHair.enabled  = true
			lstHairTags.enabled  = true
			chkHairBulk.enabled = true
			chkHairJob.enabled = true
			chkHairSunny.enabled = true
			chkHairWet.enabled = true
			lstHair.items = hairStrct.componentNames
			lstHairTags.items = hairTagStrct.audioTags
		)
		else (
			lstHair.enabled = false
			lstHairTags.enabled = false
			chkHairBulk.enabled = false
			chkHairJob.enabled = false
			chkHairSunny.enabled = false
			chkHairWet.enabled = false
		)
		
		if headPropsStrct.componentNames.count > 0 then ( 
			lstHeadProps.enabled  = true
			lstHeadPropsTags.enabled  = true
			chkHeadPropsBulk.enabled = true
			chkHeadPropsJob.enabled = true
			chkHeadPropsSunny.enabled = true
			chkHeadPropsWet.enabled = true
			lstHeadProps.items = headPropsStrct.componentNames
			lstHeadPropsTags.items = headPropsTagStrct.audioTags
		)
		else (
			lstHeadProps.enabled  = false
			lstHeadPropsTags.enabled  = false
			chkHeadPropsBulk.enabled = false
			chkHeadPropsJob.enabled = false
			chkHeadPropsSunny.enabled = false
			chkHeadPropsWet.enabled = false
		)

		if feetStrct.componentNames.count > 0 then (
			lstFeet.visible = true
			lstFeetTags.visible = true
			lstFeet.items = feetStrct.componentNames
			lstFeetTags.items = feetTagStrct.audioTags
		)
		else (
			lstFeet.items = lowersStrct.componentNames
			lstFeetTags.items = feetTagStrct.audioTags
			footLess = true
			--lstFeet.visible = false
			--lstFeetTags.visible = false
		)
		
		if susesStrct.componentNames.count > 0 then (
			lstSuses.enabled = true
			lstSuseTags.enabled = true
			chkSusesBulk.enabled = true
			chkSusesJob.enabled = true
			chkSusesSunny.enabled = true
			chkSusesWet.enabled = true
			lstSuses.items = susesStrct.componentNames
			lstSuseTags.items = susetagStrct.audioTags
		)
		else (
			lstSuses.enabled = false
			lstSuseTags.enabled = false
			chkSusesBulk.enabled = false
			chkSusesJob.enabled = false
			chkSusesSunny.enabled = false
			chkSusesWet.enabled = false
		)
		
		if sus2sStrct.componentNames.count > 0 then (
			lstSus2s.enabled = true
			lstSus2Tags.enabled = true
			chkSus2sBulk.enabled = true
			chkSus2sJob.enabled = true
			chkSus2sSunny.enabled = true
			chkSus2sWet.enabled = true
			lstSus2s.items = sus2sStrct.componentNames
			lstSus2Tags.items = sus2tagStrct.audioTags
		)
		else (
			lstSus2s.enabled = false
			lstSus2Tags.enabled = false
			chkSus2sBulk.enabled = false
			chkSus2sJob.enabled = false
			chkSus2sSunny.enabled = false
			chkSus2sWet.enabled = false
		)
		return true
			
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------			
	fn LoadFormData = (
		if StreamInPedVarFile() == false then try CloseRolloutFloater RsAudioTagger catch()
		InitialiseTagStruct()
		if InitialiseListBoxes() == true then (
			SetTagsForCurrentPed lstHeads lstHeadTags headTagStrct "head" chkHeadBulk chkHeadJob chkHeadSunny chkHeadWet
			SetTagsForCurrentPed lstUppers lstUpperTags upperTagStrct "uppr" chkUppersBulk chkUppersJob chkUppersSunny chkUppersWet
			SetTagsForCurrentPed lstLowers lstLowerTags lowerTagStrct "lowr" chkLowersBulk chkLowersJob chkLowersSunny chkLowersWet
			SetTagsForCurrentPed lstFeet lstFeetTags feetTagStrct "feet" chkFeetBulk chkFeetJob chkFeetSunny chkFeetWet
			SetTagsForCurrentPed lstSuses lstSuseTags suseTagStrct "suse" chkSusesBulk chkSusesJob chkSusesSunny chkSusesWet
			SetTagsForCurrentPed lstSus2s lstSus2Tags sus2TagStrct "sus2" chkSus2sBulk chkSus2sJob chkSus2sSunny chkSus2sWet
			SetTagsForCurrentPed lstHair lstHairTags hairTagStrct "hair" chkHairBulk chkHairJob chkHairSunny chkHairWet
			SetTagsForCurrentPed lstHeadProps lstHeadPropsTags headPropsTagStrct "p_head" chkHeadPropsBulk chkHeadPropsJob chkHeadPropsSunny chkHeadPropsWet
		)
		else CloseRolloutFloater RsAudioTagger
	)
	
	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	on RsAudioTaggerRoll open do (
		LoadFormData()
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on lstHeads selected newsel do (
		SetTagsForCurrentPed lstHeads lstHeadTags headTagStrct "head" chkHeadBulk chkHeadJob chkHeadSunny chkHeadWet
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on lstUppers selected newsel do (
		SetTagsForCurrentPed lstUppers lstUpperTags upperTagStrct "uppr" chkUppersBulk chkUppersJob chkUppersSunny chkUppersWet	
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on lstLowers selected newsel do (
		SetTagsForCurrentPed lstLowers lstLowerTags lowerTagStrct "lowr" chkLowersBulk chkLowersJob chkLowersSunny chkLowersWet
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on lstFeet selected newsel do (
		SetTagsForCurrentPed lstFeet lstFeetTags feetTagStrct "feet" chkFeetBulk chkFeetJob chkFeetSunny chkFeetWet	
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on lstSuses selected newsel do (
		SetTagsForCurrentPed lstSuses lstSuseTags suseTagStrct "suse" chkSusesBulk chkSusesJob chkSusesSunny chkSusesWet
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on lstSus2s selected newsel do (
		SetTagsForCurrentPed lstSus2s lstSus2Tags sus2TagStrct "sus2" chkSus2sBulk chkSus2sJob chkSus2sSunny chkSus2sWet
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on lstHair selected newsel do (
		SetTagsForCurrentPed lstHair lstHairTags HairTagStrct "hair" chkHairBulk chkHairJob chkHairSunny chkHairWet
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on lstHeadProps selected newsel do (
		SetTagsForCurrentPed lstHeadProps lstHeadPropsTags HeadPropsTagStrct "p_head" chkHeadPropsBulk chkHeadPropsJob chkHeadPropsSunny chkHeadPropsWet
	)
	

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on lstHeadTags selected newsel do (
		compGeomIdx = GetComponentGeomIdx lstHeads
		if compGeomIdx >= 0 then UpdateStructureWithTag "head" compGeomIdx newsel headTagStrct chkHeadBulk.tristate chkHeadJob.tristate chkHeadSunny.tristate chkHeadWet.tristate
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	on lstUpperTags selected newsel do (
		compGeomIdx = GetComponentGeomIdx lstUppers
		if compGeomIdx >= 0 then UpdateStructureWithTag "uppr" compGeomIdx newsel upperTagStrct chkUppersBulk.tristate chkUppersJob.tristate chkUppersSunny.tristate chkUppersWet.tristate
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	on lstLowerTags selected newsel do (
		compGeomIdx = GetComponentGeomIdx lstLowers
		if compGeomIdx >= 0 then UpdateStructureWithTag "lowr" compGeomIdx newsel lowerTagStrct  chkLowersBulk.tristate chkLowersJob.tristate chkLowersSunny.tristate chkLowersWet.tristate
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	on lstFeetTags selected newsel do (
		compGeomIdx = GetComponentGeomIdx lstFeet
		if compGeomIdx >= 0 then UpdateStructureWithTag "feet" compGeomIdx newsel feetTagStrct  chkFeetBulk.tristate chkFeetJob.tristate chkFeetSunny.tristate chkFeetWet.tristate
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	on lstSuseTags selected newsel do (
		compGeomIdx = GetComponentGeomIdx lstSuses
		if compGeomIdx >= 0 then UpdateStructureWithTag "suse" compGeomIdx newsel suseTagStrct chkSusesBulk.tristate chkSusesJob.tristate chkSusesSunny.tristate chkSusesWet.tristate
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	on lstSus2Tags selected newsel do (
		compGeomIdx = GetComponentGeomIdx lstSus2s
		if compGeomIdx >= 0 then UpdateStructureWithTag "sus2" compGeomIdx newsel sus2TagStrct chkSus2sBulk.tristate chkSus2sJob.tristate chkSus2sSunny.tristate chkSus2sWet.tristate
	)
	

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	on lstHairTags selected newsel do (
		compGeomIdx = GetComponentGeomIdx lstHair
		if compGeomIdx >= 0 then UpdateStructureWithTag "hair" compGeomIdx newsel hairTagStrct chkHairBulk.tristate chkHairJob.tristate chkHairSunny.tristate chkHairWet.tristate
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------	
	on lstHeadPropsTags selected newsel do (
		compGeomIdx = GetComponentGeomIdx2 lstHeadProps
		if compGeomIdx >= 0 then UpdateStructureWithTag "p_head" compGeomIdx newsel headPropsTagStrct chkHeadPropsBulk.tristate chkHeadPropsJob.tristate chkHeadPropsSunny.tristate chkHeadPropsWet.tristate
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHeadBulk changed theState do (
		compGeomIdx = GetComponentGeomIdx lstHeads
		if compGeomIdx >= 0 then UpdateStructureWithTag "head" compGeomIdx lstHeadTags.selection headTagStrct chkHeadBulk.tristate chkHeadJob.tristate chkHeadSunny.tristate chkHeadWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHeadJob changed theState do (
		compGeomIdx = GetComponentGeomIdx lstHeads
		if compGeomIdx >= 0 then UpdateStructureWithTag "head" compGeomIdx lstHeadTags.selection headTagStrct chkHeadBulk.tristate chkHeadJob.tristate chkHeadSunny.tristate chkHeadWet.tristate
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHeadSunny changed theState do (
		compGeomIdx = GetComponentGeomIdx lstHeads
		if compGeomIdx >= 0 then UpdateStructureWithTag "head" compGeomIdx lstHeadTags.selection headTagStrct chkHeadBulk.tristate chkHeadJob.tristate chkHeadSunny.tristate chkHeadWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHeadWet changed theState do (
		compGeomIdx = GetComponentGeomIdx lstHeads
		if compGeomIdx >= 0 then UpdateStructureWithTag "head" compGeomIdx lstHeadTags.selection headTagStrct chkHeadBulk.tristate chkHeadJob.tristate chkHeadSunny.tristate chkHeadWet.tristate
	)	
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkUppersBulk changed theState do (
		compGeomIdx = GetComponentGeomIdx lstUppers
		if compGeomIdx >= 0 then UpdateStructureWithTag "uppr" compGeomIdx lstUpperTags.selection upperTagStrct chkUppersBulk.tristate chkUppersJob.tristate chkUppersSunny.tristate chkUppersWet.tristate
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkUppersJob changed theState do (
		compGeomIdx = GetComponentGeomIdx lstUppers
		if compGeomIdx >= 0 then UpdateStructureWithTag "uppr" compGeomIdx lstUpperTags.selection upperTagStrct chkUppersBulk.tristate chkUppersJob.tristate chkUppersSunny.tristate chkUppersWet.tristate
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkUppersSunny changed theState do (
		compGeomIdx = GetComponentGeomIdx lstUppers
		if compGeomIdx >= 0 then UpdateStructureWithTag "uppr" compGeomIdx lstUpperTags.selection upperTagStrct chkUppersBulk.tristate chkUppersJob.tristate chkUppersSunny.tristate chkUppersWet.tristate
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkUppersWet changed theState do (
		compGeomIdx = GetComponentGeomIdx lstUppers
		if compGeomIdx >= 0 then UpdateStructureWithTag "uppr" compGeomIdx lstUpperTags.selection upperTagStrct chkUppersBulk.tristate chkUppersJob.tristate chkUppersSunny.tristate chkUppersWet.tristate
	)
	

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkLowersBulk changed theState do (
		compGeomIdx = GetComponentGeomIdx lstLowers
		if compGeomIdx >= 0 then UpdateStructureWithTag "lowr" compGeomIdx lstLowerTags.selection lowerTagStrct  chkLowersBulk.tristate chkLowersJob.tristate chkLowersSunny.tristate chkLowersWet.tristate	

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkLowersJob changed theState do (
		compGeomIdx = GetComponentGeomIdx lstLowers
		if compGeomIdx >= 0 then UpdateStructureWithTag "lowr" compGeomIdx lstLowerTags.selection lowerTagStrct  chkLowersBulk.tristate chkLowersJob.tristate chkLowersSunny.tristate chkLowersWet.tristate		

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkLowersSunny changed theState do (
		compGeomIdx = GetComponentGeomIdx lstLowers
		if compGeomIdx >= 0 then UpdateStructureWithTag "lowr" compGeomIdx lstLowerTags.selection lowerTagStrct  chkLowersBulk.tristate chkLowersJob.tristate chkLowersSunny.tristate chkLowersWet.tristate		

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkLowersWet changed theState do (
		compGeomIdx = GetComponentGeomIdx lstLowers
		if compGeomIdx >= 0 then UpdateStructureWithTag "lowr" compGeomIdx lstLowerTags.selection lowerTagStrct  chkLowersBulk.tristate chkLowersJob.tristate chkLowersSunny.tristate chkLowersWet.tristate		

	)
	

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkFeetBulk changed theState do (
		compGeomIdx = GetComponentGeomIdx lstFeet
		if compGeomIdx >= 0 then UpdateStructureWithTag "feet" compGeomIdx lstFeetTags.selection feetTagStrct  chkFeetBulk.tristate chkFeetJob.tristate chkFeetSunny.tristate chkFeetWet.tristate
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkFeetJob changed theState do (
		compGeomIdx = GetComponentGeomIdx lstFeet
		if compGeomIdx >= 0 then UpdateStructureWithTag "feet" compGeomIdx lstFeetTags.selection feetTagStrct  chkFeetBulk.tristate chkFeetJob.tristate chkFeetSunny.tristate chkFeetWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkFeetSunny changed theState do (
		compGeomIdx = GetComponentGeomIdx lstFeet
		if compGeomIdx >= 0 then UpdateStructureWithTag "feet" compGeomIdx lstFeetTags.selection feetTagStrct  chkFeetBulk.tristate chkFeetJob.tristate chkFeetSunny.tristate chkFeetWet.tristate
	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkFeetWet changed theState do (
		compGeomIdx = GetComponentGeomIdx lstFeet
		if compGeomIdx >= 0 then UpdateStructureWithTag "feet" compGeomIdx lstFeetTags.selection feetTagStrct  chkFeetBulk.tristate chkFeetJob.tristate chkFeetSunny.tristate chkFeetWet.tristate

	)
	

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkSusesBulk changed theState do (
		compGeomIdx = GetComponentGeomIdx lstSuses
		if compGeomIdx >= 0 then UpdateStructureWithTag "suse" compGeomIdx lstSuseTags.selection suseTagStrct chkSusesBulk.tristate chkSusesJob.tristate chkSusesSunny.tristate chkSusesWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkSusesJob changed theState do (
		compGeomIdx = GetComponentGeomIdx lstSuses
		if compGeomIdx >= 0 then UpdateStructureWithTag "suse" compGeomIdx lstSuseTags.selection suseTagStrct chkSusesBulk.tristate chkSusesJob.tristate chkSusesSunny.tristate chkSusesWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkSusesSunny changed theState do (
		compGeomIdx = GetComponentGeomIdx lstSuses
		if compGeomIdx >= 0 then UpdateStructureWithTag "suse" compGeomIdx lstSuseTags.selection suseTagStrct chkSusesBulk.tristate chkSusesJob.tristate chkSusesSunny.tristate chkSusesWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkSusesWet changed theState do (
		compGeomIdx = GetComponentGeomIdx lstSuses
		if compGeomIdx >= 0 then UpdateStructureWithTag "suse" compGeomIdx lstSuseTags.selection suseTagStrct chkSusesBulk.tristate chkSusesJob.tristate chkSusesSunny.tristate chkSusesWet.tristate

	)
		
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkSus2sBulk changed theState do (
		compGeomIdx = GetComponentGeomIdx lstSus2s
		if compGeomIdx >= 0 then UpdateStructureWithTag "sus2" compGeomIdx lstSus2Tags.selection sus2TagStrct chkSus2sBulk.tristate chkSus2sJob.tristate chkSus2sSunny.tristate chkSus2sWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkSus2sJob changed theState do (
		compGeomIdx = GetComponentGeomIdx lstSus2s
		if compGeomIdx >= 0 then UpdateStructureWithTag "sus2" compGeomIdx lstSus2Tags.selection sus2TagStrct chkSus2sBulk.tristate chkSus2sJob.tristate chkSus2sSunny.tristate chkSus2sWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkSus2sSunny changed theState do (
		compGeomIdx = GetComponentGeomIdx lstSus2s
		if compGeomIdx >= 0 then UpdateStructureWithTag "sus2" compGeomIdx lstSus2Tags.selection sus2TagStrct chkSus2sBulk.tristate chkSus2sJob.tristate chkSus2sSunny.tristate chkSus2sWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkSus2sWet changed theState do (
		compGeomIdx = GetComponentGeomIdx lstSus2s
		if compGeomIdx >= 0 then UpdateStructureWithTag "sus2" compGeomIdx lstSus2Tags.selection sus2TagStrct chkSus2sBulk.tristate chkSus2sJob.tristate chkSus2sSunny.tristate chkSus2sWet.tristate

	)
		
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHairBulk changed theState do (
		compGeomIdx = GetComponentGeomIdx lstHair
		if compGeomIdx >= 0 then UpdateStructureWithTag "hair" compGeomIdx lstHairTags.selection hairTagStrct chkHairBulk.tristate chkHairJob.tristate chkHairSunny.tristate chkHairWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHairJob changed theState do (
		compGeomIdx = GetComponentGeomIdx lstHair
		if compGeomIdx >= 0 then UpdateStructureWithTag "hair" compGeomIdx lstHairTags.selection hairTagStrct chkHairBulk.tristate chkHairJob.tristate chkHairSunny.tristate chkHairWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHairSunny changed theState do (
		compGeomIdx = GetComponentGeomIdx lstHair
		if compGeomIdx >= 0 then UpdateStructureWithTag "hair" compGeomIdx lstHairTags.selection hairTagStrct chkHairBulk.tristate chkHairJob.tristate chkHairSunny.tristate chkHairWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHairWet changed theState do (
		compGeomIdx = GetComponentGeomIdx lstHair
		if compGeomIdx >= 0 then UpdateStructureWithTag "hair" compGeomIdx lstHairTags.selection hairTagStrct chkHairBulk.tristate chkHairJob.tristate chkHairSunny.tristate chkHairWet.tristate

	)
		
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHeadPropsBulk changed theState do (
		compGeomIdx = GetComponentGeomIdx2 lstHeadProps
		if compGeomIdx >= 0 then UpdateStructureWithTag "p_head" compGeomIdx lstHeadPropsTags.selection headPropsTagStrct chkHeadPropsBulk.tristate chkHeadPropsJob.tristate chkHeadPropsSunny.tristate chkHeadPropsWet.tristate

	)	
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHeadPropsJob changed theState do (
		compGeomIdx = GetComponentGeomIdx2 lstHeadProps
		if compGeomIdx >= 0 then UpdateStructureWithTag "p_head" compGeomIdx lstHeadPropsTags.selection headPropsTagStrct chkHeadPropsBulk.tristate chkHeadPropsJob.tristate chkHeadPropsSunny.tristate chkHeadPropsWet.tristate

	)
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHeadPropsSunny changed theState do (
		compGeomIdx = GetComponentGeomIdx2 lstHeadProps
		if compGeomIdx >= 0 then UpdateStructureWithTag "p_head" compGeomIdx lstHeadPropsTags.selection headPropsTagStrct chkHeadPropsBulk.tristate chkHeadPropsJob.tristate chkHeadPropsSunny.tristate chkHeadPropsWet.tristate

	)	
	
	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on chkHeadPropsWet changed theState do (
		compGeomIdx = GetComponentGeomIdx2 lstHeadProps
		if compGeomIdx >= 0 then UpdateStructureWithTag "p_head" compGeomIdx lstHeadPropsTags.selection headPropsTagStrct chkHeadPropsBulk.tristate chkHeadPropsJob.tristate chkHeadPropsSunny.tristate chkHeadPropsWet.tristate

	)	
	

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on btnSave pressed do (
		SetComponentRestrictions()
		WritePedVarFile()
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on btnReload pressed do (
		fileIn "rockstar/helpers/pedaudiotag.ms" 
	)

	--------------------------------------------------------------
	-- 
	--------------------------------------------------------------		
	on btnReset pressed do (
		ped = GetTargetPed()
		for entry in ped.entryArr do (
			entry.audioid = 0 as string
		)
		
	
		SetTagsForCurrentPed lstHeads lstHeadTags headTagStrct "head"
		SetTagsForCurrentPed lstUppers lstUpperTags upperTagStrct "uppr"
		SetTagsForCurrentPed lstLowers lstLowerTags lowerTagStrct "lowr"
		SetTagsForCurrentPed lstFeet lstFeetTags feetTagStrct "feet"
		SetTagsForCurrentPed lstSuses lstSuseTags suseTagStrct "suse"
		SetTagsForCurrentPed lstSus2s lstSus2Tags sus2TagStrct "sus2"
	)


)

try CloseRolloutFloater RsAudioTagger catch()
RsAudioTagger = newRollOutFloater "Ped Audio Tagger" 1150 230
addRollout RsAudioTaggerRoll RsAudioTagger 
