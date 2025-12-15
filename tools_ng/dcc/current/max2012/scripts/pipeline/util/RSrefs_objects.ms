--
-- RSref objects
-- Defines objects used by the RSref system
--
-- Neal D Corbett
-- Rockstar Leeds
-- 08/06/2011
--

-- Reset some bits on re-run:
if (RsRefData != undefined) do 
(
	deleteAllChangeHandlers id:#RsIrefSourceChange
	RsRefData.handledIrefSources = #()
	RsRefData.irefSourceHandlers = #()
)

global idxTint = GetAttrIndex "Gta Object" "Tint"

-----------------------------------------------------------------------------
-- ADD-TO-CONTAINER ROLLOUT:
-- Rollout added to RSrefObject on creation, giving a choice of open 
-- containers that new object may be automatically added to
-----------------------------------------------------------------------------
try (removeRollout RSrefAddToContRoll) catch ()
rollout RSrefAddToContRoll "Add new object to container:"
(
	listBox contListCtrl "" height:4
	local openConts

	on contListCtrl selected num do 
	(
		if (num == 1) then 
		(
			RSrefData.addToCont = False
		)
		else 
		(
			RSrefData.addToCont = openConts[num - 1]
		)
	)

	on RSrefAddToContRoll open do 
	(
		local newList = #("[NONE]")
		openConts = for cont in helpers where 
		(
			(isKindOf cont Container) and 
			not cont.unloaded and 
			(cont.IsOpen()) and 
			((cont.sourceDefinitionFilename == "") or (cont.sourceDefinitionFilename == undefined))
		) collect cont
		join newList (for obj in openConts collect obj.name)
		contListCtrl.items = newList

		-- Set list-selection to whatever the last-set selection was (set in RSrefData.addToCont)
		listSel = (findItem openConts RSrefData.addToCont) + 1

		-- Use selection's container by default, if adding an RsInternalRef
		if (isCreatingObject RsInternalRef) then 
		(
			if (selection.count == 1) then 
			(
				listSel = (findItem openConts (RsGetObjContainer selection[1])) + 1
			)
			else 
			(
				-- Set the list-selection to the first non-Props container, if found:
				for contNum = 2 to contListCtrl.items.count while (listSel == 1) 
					where not (matchPattern contListCtrl.items[contNum] pattern:"*_Props") do 
				(
					listSel = contNum
				)
			)
		)
		else 
		(
			-- If [NONE] was explicitly chosen, RSrefData.addToCont will be False
			-- If RSrefData.addToCont is invalid or not False, choose the most appropriate default container:
			if (openConts.count != 0) and (listSel == 1) and (RSrefData.addToCont != False) do 
			(
				-- Set the list-selection to the first Props container:
				for contNum = 2 to contListCtrl.items.count while (listSel == 1) 
					where (matchPattern contListCtrl.items[contNum] pattern:"*_Props") do 
				(
					listSel = contNum
				)
				
				-- If no Props container was found, select the first other container:
				if (listSel == 1) do 
				(
					listSel = 2
				)
			)
		)

		contListCtrl.selection = listSel
	)
) -- END: RSrefAddToContRoll


-----------------------------------------------------------------------------
-- RSREFOBJECT:
-- Homegrown equivalent of XrefObject
-----------------------------------------------------------------------------
plugin simpleObject RSrefObject
	name:"RSrefObject"
	category:"RS Objects"
	classID:#(0x7bdf1d68, 0x710da295)
	version:RSrefVersion
(
	local refDef							-- Points to the reference-definition structure matching this object's objectName
	local boundBoxDrawn = False	-- Set to True if object has bounding-box mesh drawn from metafile; used by a displaymode-watching callback
	local isProperRSrefObj				-- Set to False if this object's top-level node isn't an RSrefObject (if it's referenced, or something weird I've not thought of)
	
	local slavesNeedUpdate = True	-- Set to True if this object's slave-objects need to be checked
	
	local isIRefDelegate					-- Set to True is this object-definition is being extended into an RsInternalRef object
	local isContLodDelegate			-- Set to True is this object-definition is being extended into an RsContainerLodRef object
	
	local lastMeshObj = createInstance Editable_Mesh
	local irefChanged = true
	local irefHandled = false
	local redBoxed = false
	
	local badTintIdx = false
	
	parameters main rollout:params
	(
		objectName	type:#string default:""
		filename			type:#string default:""	-- Not read by RSref system, used only for export
		
		meshObj			type:#maxObject animatable:false
		
		meshTime		type:#integer default:0 animatable:false	-- These are used to store mesh and mat change-times on saving,
		matTime			type:#integer default:0 animatable:false	-- only used when merging in RSref objects or loading in a container.
		rebuildMesh		type:#boolean animatable:false default:True -- Changing this causes buildMesh to be triggered (it serves no other purpose)
		
		showAltMesh	type:#boolean animatable:false default:False ui:showAltBtn -- Shows the object with its damage-model

		nodeDebugPrint	type:#boolean animatable:false default:False -- Object with this set will print debug info to listener during buildMesh
		
		irefSourceObj	type:#node -- Used by RsInternalRefs
		
		showLights			type:#boolean animatable:false default:False -- Should this object show its RageLightInstances?
		showBakeLights	type:#boolean animatable:false default:False -- Should this object show its RsPhotoLightInstances?
		showSpawns		type:#boolean animatable:false default:False -- Should this object show its RsSpawnPointInstances?
	)

	fn setMaterial mat = 
	(
		local objDeps = refs.dependentNodes This
		
		for obj in objDeps where (obj.material != mat) do 
		(
			obj.material = mat
		)
	)
	
	-- Update all object-instance objectnames, etc:
	fn updateAllInstances clearNames:false colour: debugFuncSrc:"[undefined]" debugTabs:"" = 
	(
		local debugString = "[RsRefObject[" + objectName + "].updateAllInstances]"
		
		local objDeps = refs.dependentNodes This
		
		if RSrefNodeCallbackDebugPrint do 
		(
			debugTabs += "\t"
			format "%[%] => % (% dependants)\n" debugTabs debugFuncSrc debugString (objDeps.count as string)
		)
		
		if clearNames do 
		(
			RSrefFuncs.clearObjRememberNames objDeps
		)

		RSrefFuncs.setObjNames objDeps prefiltered:true debugFuncSrc:debugString debugTabs:debugTabs
		
		-- Recalculate warnings-list at next redraw:
		RsRefData.objWarnings = undefined

		case of 
		(
			(isContLodDelegate == true):
			(
				for obj in objDeps do 
				(
					-- Make sure that object is in the source-object's position:
					if (refDef != undefined) and not (RsCompareMatrix obj.transform refDef.sourceXform) do 
					(
						obj.transform = refDef.sourceXform
					)
					
					-- Stop the object from being shifted by user:
					if (getTransformLockFlags obj).numberSet != 9 do 
					(
						setTransformLockFlags obj #{1..9}
					)
				)
			)
			(isIRefDelegate == true):()
			default:
			(
				-- Updated slave-objects on normal-flavour RsRefs:
				if slavesNeedUpdate do 
				(
					RsRefSlaveTypeStruct.updateSlaves objDeps prefiltered:true debugFuncSrc:debugString debugTabs:debugTabs
				)
			)
		)
	)
	
	rollout params "Parameters" category:4
	(
		local btnWidth = 150
		
		hyperlink lnkHelp "Help?" address:"https://devstar.rockstargames.com/wiki/index.php/RSref" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
		
		editText objectNameUI "Objectname:" labelOnTop:true width:btnWidth offset:[-8,-20] align:#left enabled:(not RSrefData.notLoaded)
		button btnInitRsRefs "Init RSref Database" width:(btnWidth - 2) height:15 pos:(objectNameUI.pos + [1,1]) visible:(RSrefData.notLoaded)
		
		checkbutton showAltBtn "Show End State" width:btnWidth height:16 offset:[-1,0] tooltip:"Toggle start/end states for Stated Anim object" enabled:false
		
		button btnLodDraws "Drawable LODs" width:btnWidth height:16 offset:[-2,-3]
		label lblDummyA offset:[0,-26]
		
		group ""
		(
			label showSlavesLabel "Show Slave Objects:" align:#left across:2 offset:[-3,-9]
			hyperlink lnkSlavesHelp "Help?" address:"https://devstar.rockstargames.com/wiki/index.php/RSref_Slave_Objects" align:#right offset:[0,-9] color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
			
			checkbutton showLightsUI "Lights" width:86 height:16 offset:[-4,-3] align:#left tooltip:"Add/remove RSref lights" across:4 enabled:false
			label lblShowAllLights "All:" pos:(showLightsUI.pos + [94, 1])
			button btnShowAllLights "+" width:16 height:16 pos:(lblShowAllLights.pos + [18,-1]) tooltip:"Show lights for all RSrefs in scene"
			button btnRemAllLights "-" width:16 height:16 pos:(btnShowAllLights.pos + [16,0]) tooltip:"Remove lights from all RSrefs in scene"
			
			checkbutton showBakeLightsUI "Bake-Lights" width:86 height:16 offset:[-4,-3] align:#left tooltip:"Add/remove RSref photometric lights" across:4 enabled:false
			label lblShowAllBakeLights "All:" pos:(showBakeLightsUI.pos + [94, 1])
			button btnShowAllBakeLights "+" width:16 height:16 pos:(lblShowAllBakeLights.pos + [18,-1]) tooltip:"Show bake-lights lights for all RSrefs in scene"
			button btnRemAllBakeLights "-" width:16 height:16 pos:(btnShowAllBakeLights.pos + [16,0]) tooltip:"Remove bake-lights from all RSrefs in scene"

			checkbutton showSpawnsUI "Spawns" width:86 height:16 offset:[-4,-3] align:#left tooltip:"Add/remove RSref spawnpoints" across:4 enabled:false
			label lblShowAllSpawns "All:" pos:(showSpawnsUI.pos + [94, 1])
			button btnShowAllSpawns "+" width:16 height:16 pos:(lblShowAllSpawns.pos + [18,-1]) tooltip:"Show spawnpoints for all RSrefs in scene"
			button btnRemAllSpawns "-" width:16 height:16 pos:(btnShowAllSpawns.pos + [16,0]) tooltip:"Remove spawnpoints from all RSrefs in scene"
			
			button btnTurnOnLights "Lights ON" width:((btnWidth / 2) - 4) height:16 offset:[-1,-3] tooltip:"Turn on prop-instance's lights" enabled:false align:#right across:2
			button btnTurnOffLights "Lights OFF" width:((btnWidth / 2) - 4) height:16 offset:[1,-3] tooltip:"Turn off prop-instance's lights" align:#left enabled:false
		)
		
		spinner tintSpn "Tint Palette Num:" range:[0,31,0] type:#integer width:(btnWidth - 50) align:#left across:2 offset:[-6, 0] 
		button rndTintBtn "RND" width:30 align:#right height:16 tooltip:"Set random tint-palette index" offset:[6, 0]
		
		local tintChkSize = 28
		button selSimilarBtn "Select Similar" width:(btnWidth - tintChkSize) offset:[-3,0] tooltip:"Select all objects with the same Objectname as this one" across:2
		checkButton selSimilarTintChk "Tint" width:tintChkSize pos:(selSimilarBtn.pos + [btnWidth - tintChkSize, 0]) checked:true tooltip:"Filter Select Similar to objects with same Tint Palette"
		
		local tintCtrls = #(tintSpn, rndTintBtn, selSimilarTintChk)
		
		button swapObsBtn "Swap Obsolete Objs" width:btnWidth offset:[-2,-5] tooltip:"Swap obsolete objects for new versions" enabled:false
		button fileBrowseBtn "RSref Browser" width:btnWidth offset:[-2,0] tooltip:"Open the RSref Browser"
		button openToolkitBtn "Ref Toolkit" width:btnWidth offset:[-2,-5] tooltip:"Open the Ref Toolkit"
		button settingsBtn "RSref System Settings" width:btnWidth offset:[-2,-5] tooltip:"View/Edit the RSref System's settings"
		
		-- These controls don't require the RSref database to be active, so can always be enabled:
		local utilCtrls = #(fileBrowseBtn, openToolkitBtn, settingsBtn)
		
		local listWidth = 158
		listbox shortInfoList "" width:listWidth height:9 items:#("XXXXXX") readonly:true offset:[-11,2]
		
		group "Debug:" 
		(
			button refDefInfoPrint "Show ref-def data" width:(btnWidth - 6) offset:[0,-3] tooltip:"Show object's reference-definition data in text-window"
		)

		on btnInitRsRefs pressed do 
		(
			local retVal = RsRefFuncs.databaseActive ask:False debugFuncSrc:"btnInitRsRefs"
			
			if retVal do 
			(
				objectNameUI.enabled = true
				btnInitRsRefs.visible = false
			)
		)
		
		on settingsBtn pressed do 
		(
			RSrefSettingFuncs.showRSrefSettings()
		)
		
		local shortInfoText, infoText
		
		on refDefInfoPrint pressed do 
		(
			RScreateTextWindow title:("RSref: " + objectName) text:(shortInfoText + infoText)
		)
		
		fn updateSlaveCtrls = 
		(
			if ((refDef != undefined) and refDef.hasLights and ((refDef.bakeLights != undefined) and (refDef.lights.count != 0))) then 
			(
				showLightsUI.enabled = true
				showLightsUI.checked = showLights
			)
			else 
			(
				showLightsUI.enabled = false
				showLightsUI.checked = false
			)
			
			if ((refDef != undefined) and refDef.hasLights and ((refDef.bakeLights != undefined) and (refDef.bakeLights.count != 0))) then 
			(
				showBakeLightsUI.enabled = true
				showBakeLightsUI.checked = showBakeLights
			)
			else 
			(
				showBakeLightsUI.enabled = false
				showBakeLightsUI.checked = false
			)
			
			if ((refDef != undefined) and refDef.hasScenario) then 
			(
				showSpawnsUI.enabled = true
				showSpawnsUI.checked = showSpawns
			)
			else 
			(
				showSpawnsUI.enabled = false
				showSpawnsUI.checked = false
			)
			
			btnTurnOnLights.enabled = (showLightsUI.enabled or showBakeLightsUI.enabled)
			btnTurnOffLights.enabled = btnTurnOnLights.enabled
		)
		
		-- Prints object's reference-definition data to infoText:
		fn updateCtrls objectName:objectName refDef:refDef = 
		(
			local selObj = $selection[1]
			local errorFound = false

			ObjectNameUI.text = objectName
			
			if (not isRsRef selObj) then 
			(
				params.controls.enabled = false
				utilCtrls.enabled = true
			)
			else 
			(
				-- Set up tint-controls:
				tintSpn.value = GetAttr selObj idxTint
				
				local enableTintCtrls = (tintSpn.value != 0) or ((refDef != undefined) and (refDef.paletteCount > 1))
				tintCtrls.enabled = enableTintCtrls
				
				-- Unset this button if it's disabled:
				if not enableTintCtrls do 
				(
					selSimilarTintChk.checked = false
				)
			)
			
			local hasRefDef = (refDef != undefined)

			if hasRefDef and (refDef.altMeshObj != undefined) then 
			(
				showAltBtn.enabled = true
			)
			else 
			(
				showAltBtn.enabled = false

				if showAltMesh do 
				(
					showAltBtn.checked = false
				)
			)
			
			if hasRefDef do 
			(
				swapObsBtn.enabled = refDef.obsolete
			)
			
			updateSlaveCtrls()
			
			local shortLabelText = stringstream ""
			local labelText = stringstream ""
			
			local showWrapWidth = listWidth - 24
			
			case of 
			(
				(objectName == ""):
				(
					format "\n\n\n\n       [No objectName set]" to:shortLabelText
				)
				(not RSrefAllowUpdate):
				(
					format "\n\n\n\n     [RSref system disabled]" to:shortLabelText
				)
				(RSrefData.notLoaded):
				(
					format "\n\n\n\n     [RSref system inactive]" to:shortLabelText
				)
				(refDef == undefined):
				(
					showAltBtn.checked = false
					
					format "Object not found in metafiles!\n\n" to:shortLabelText

					for filename in RSrefData.maxFiles do 
					(
						format "  %.xml\n" (getFilenameFile filename) to:shortLabelText
					)
				)
				Default:
				(
					case of 
					(
						(refDef.notFoundInMaxfile):
						(
							format "(model not found)\n" to:shortLabelText
						)
						(refDef.meshOutOfDate):
						(
							format "(out-of-date model)\n" to:shortLabelText
						)
					)
					
					format "Source:  %\n" (filenameFromPath (RefDef.GetMaxFilename() as string)) to:shortLabelText
					
					if (selObj != undefined) and (selobj.parent != undefined) do 
					(
						format "Parent:  %\n" selobj.parent.name to:shortLabelText
					)
					
					if (refDef.badXform.numberSet != 0) do 
					(
						errorFound = true
						format "\n[WARNING:]\nSource has pivot xforms:\n" to:shortLabelText
						if refDef.badXform[1] do format "* Position "		to:shortLabelText
						if refDef.badXform[2] do format "* Rotation "	to:shortLabelText
						if refDef.badXform[3] do format "* Scale\n"		to:shortLabelText
						format "\n\n" to:shortLabelText
					)
					
					if badTintIdx do 
					(
						local tintIdx = getAttr selObj idxTint
						local maxTintIdx = (refDef.paletteCount - 1)
						
						errorFound = true
						format "\n[WARNING:]\nTint-index is too high (%)\nMax allowed: (%)\n" tintIdx maxTintIdx to:shortLabelText
					)
					
					case of 
					(
						(refDef.notFoundInMaxfile):
						(
							errorFound = true
							
							local msg = "\nObjectname was found in metafile, but not in Maxfile.\n"
							
							if refDef.isFragment do 
							(
								append msg "Has its fragment-proxy been generated?\n"
							)
							
							format (RsWordWrap msg showWrapWidth) to:shortLabelText
						)
						(refDef.obsolete):
						(
							errorFound = true
							
							local obsText = "\n[Obsolete object:]\nTo fix, press button:\n\"Swap Obsolete Objs\"\n\n"
							
							if refDef.swapData.deleteMe then 
							(
								obsText += "This object should be deleted.\n"
							) else 
							(
								obsText += ("This object should be: " + refDef.swapData.newName + "\n")
							)
							
							format "%" (RsWordWrap obsText showWrapWidth) to:shortLabelText							
							format "Specific PropSwap.txt line:\n%\n" refDef.swapData.string to:shortLabelText							
						)
						(refDef.badRef):
						(
							errorFound = true
							format "\nThis object-definition has \nbeen marked as bad for \nsome reason.  Mysterious!\n" to:shortLabelText
						)
					)
					
					if (refDef.meshObj != undefined) do 
					(
						local vertCount = refDef.meshObj.mesh.numVerts
						local faceCount = refDef.meshObj.mesh.numFaces
						format "\n(% verts, % faces)\n" vertCount faceCount to:shortLabelText
					)

					local detailsString = RSrefFuncs.refDetailsString refDef
					if (detailsString != "") do 
					(
						format "%\n" (RsWordWrap detailsString showWrapWidth) to:shortLabelText
					)
					
					format "\nDrawable LODs:\n%\n" (RsRefFuncs.getDrawablesText refDef) to:shortLabelText
					
					labelText = copy shortLabelText

					format "[-------- RSref info --------]\n" to:labelText

					local propVal
					local printLength = 100
					
					local propNames = getpropnames RSrefDef
					sort propNames
					
					for propName in propNames do 
					(
						propVal = ((getProperty refDef propName) as string)
						if (propVal.count >= printLength) do (propVal = (substring propVal 1 printLength) + "...")
						
						format "%:\n   %\n" (propName as string) propVal to:labelText
					)
				)
			)
			
			shortInfoText = shortLabelText as string
			infoText = labelText as string
			
			shortInfoList.items = filterString (shortLabelText as string) "\n" splitEmptyTokens:true
--			refDefInfoList.items = filterString infoText "\n" splitEmptyTokens:true
		)
		
		on ObjectNameUI entered NewText do 
		(
			-- Stops nodes from spazzing out when instanceMgr does its thing:
			local allowAttachWas = RSrefData.allowAttachToNode
			RSrefData.allowAttachToNode = false
			
			-- Make selected object unique, to stop this spreading to other instances:
			local selObj = selection[1]
			instanceMgr.MakeObjectsUnique selObj #group
			
			-- Set refDef to point to the new object, if found
			selObj.refDef = undefined
			
			if not RSrefAllowUpdate then 
			(
				meshObj = undefined
				
				if (queryBox "\"Allow model updates\" must be turned on for this model to be shown.\nDo you want to turn it on?" title:"Activate RSref system?") do 
				(
					RSrefSettingFuncs.systemActive true
				)
			)				
			else 
			(
				local refName = newText
				
				-- Find ref-definition for this objectname, loading metafiles if required:
				local RefDef = (RsRefFuncs.GetRefDefByName refName)
				
				-- Set object-parameters for edited ref:
				if (RefDef != undefined) do 
				(
					selObj.refDef = refDef
					selObj.filename = RefDef.GetMaxFilename()
					selObj.meshObj = refDef.meshObj
					selObj.showAltMesh = false
					refName = refDef.name -- Sets name to use the same capitalisation as the rest
					RSrefFuncs.loadModels #(refDef) debugFuncSrc:"[RSrefObject.params.ObjectNameUI entered]"
				)
				
				selObj.slavesNeedUpdate = true
				
				-- Setting objectName will trigger buildMesh
				selObj.objectName = refName
				updateCtrls objectName:selObj.objectName refDef:selObj.refDef
				setFocus ObjectNameUI
				
				selObj.updateAllInstances clearNames:true debugFuncSrc:("[ObjectNameUI: " + refName + "]")
			)
			
			RSrefData.allowAttachToNode = allowAttachWas
		)

		-- Shows this ref in the RSref Browser window:
		on fileBrowseBtn pressed do 
		(
			if ::RSrefBrowserRoll.open then 
			(
				RSrefBrowserRoll.PickItemFromSelected()
			)
			else 
			(
				RSrefCreateBrowser()
			)
		)

		-- Opens the Ref Toolkit window
		on openToolkitBtn pressed do 
		(
			filein "pipeline/helpers/maps/xref_toolkit.ms"
		)
		
		-- Events for rage-light show/hide controls:
		on showLightsUI changed newVal do 
		(
			::RsRefSlaveLights.setShowSlaves newVal all:false ctrl:showLightsUI
			updateSlaveCtrls()
		)
		on btnShowAllLights pressed do 
		(
			::RsRefSlaveLights.setShowSlaves true all:true ctrl:showLightsUI
			updateSlaveCtrls()
		)
		on btnRemAllLights pressed do 
		(
			::RsRefSlaveLights.setShowSlaves false all:true ctrl:showLightsUI
			updateSlaveCtrls()
		)
		
		-- Events for bake-light show/hide controls:
		on showBakeLightsUI changed newVal do 
		(
			::RsRefSlaveBakeLights.setShowSlaves newVal all:false ctrl:showBakeLightsUI
			updateSlaveCtrls()
		)
		on btnShowAllBakeLights pressed do 
		(
			::RsRefSlaveBakeLights.setShowSlaves true all:true ctrl:showBakeLightsUI
			updateSlaveCtrls()
		)
		on btnRemAllBakeLights pressed do 
		(
			::RsRefSlaveBakeLights.setShowSlaves false all:true ctrl:showBakeLightsUI
			updateSlaveCtrls()
		)
		
		-- Events for spawnpoint show/hide controls:
		on showSpawnsUI changed newVal do 
		(
			::RsRefSlaveSpawns.setShowSlaves newVal all:false ctrl:showSpawnsUI
			updateSlaveCtrls()
		)
		on btnShowAllSpawns pressed do 
		(
			::RsRefSlaveSpawns.setShowSlaves true all:true ctrl:showSpawnsUI
			updateSlaveCtrls()
		)
		on btnRemAllSpawns pressed do 
		(
			::RsRefSlaveSpawns.setShowSlaves false all:true ctrl:showSpawnsUI
			updateSlaveCtrls()
		)
		
		fn turnLightsOnOff state = 
		(
			-- Activate all available slave-lights: (don't bother activating bake-lights)
			if showLightsUI.enabled do 
			(
				::RsRefSlaveLights.setShowSlaves True all:false ctrl:showLightsUI
			)
			updateSlaveCtrls()
			
			local lightChilds = for childObj in (selection[1].children) where (isKindOf childObj ::RageLightInstance) do 
			(
				childObj.lightenabled = state
				
				-- Light's change-handler normally only works when light is selected...
				childObj.handleAttributeChange "lightEnabled"
			)
			completeRedraw()
			
			return OK
		)
		
		-- Activate light slave-objects, and turn them on/off:
		on btnTurnOnLights pressed do (turnLightsOnOff On)
		on btnTurnOffLights pressed do (turnLightsOnOff Off)
		
		fn getPalCount = 
		(
			local paletteCount = 1
			if (refDef != undefined) do 
			(
				-- Update palette-count for object:
				RsRefFuncs.getPaletteCounts refDefs:#(refDef)
				
				paletteCount = refDef.paletteCount
			)
			
			return paletteCount
		)
		
		fn setTintAttr obj newVal = 
		(
			setAttr obj idxTint newVal
			
			if ((refs.dependentNodes obj.this).count > 1) then 
			(
				RSrefData.allowAttachToNode = false
				instanceMgr.MakeObjectsUnique obj #individual
				RSrefData.allowAttachToNode = true
			)
			else 
			(
				obj.rebuildMesh = True
			)			
		)
		
		on tintSpn changed newVal do 
		(
			local paletteCount = getPalCount()
			
			if newVal >= paletteCount do 
			(
				newVal = paletteCount - 1
				tintSpn.value = newVal
			)
			
			for obj in selection do 
			(
				setTintAttr obj newVal
			)
			
			updateCtrls()
		)
		
		on rndTintBtn pressed do 
		(
			local paletteCount = getPalCount()
			
			for obj in selection do 
			(
				local newVal = random 0 (paletteCount - 1)
				tintSpn.value = newVal
				setTintAttr obj newVal
			)
			
			updateCtrls()
		)
		
		-- Selects all objects with the same Objectname as this one
		on selSimilarBtn pressed do 
		(
			undo "select similar RSrefs" on 
			(
				local similarObjs = RSrefFuncs.getThisRefObjs objectname
				
				-- Filter by tint-value:
				if selSimilarTintChk.checked do 
				(
					local selTint = getAttr $selection[1] idxTint
					
					similarObjs = for obj in similarObjs where (getAttr obj idxTint == selTint) collect obj
				)
				
				select similarObjs
			)
		)
		
		on btnLodDraws pressed do 
		(
			createDialog RsRefLodDrawRoll
		)
		
		on swapObsBtn pressed do 
		(
			RSrefFuncs.swapObsoleteObjects()
		)
		
		on params rolledUp Rolled do
		(
			updateCtrls()
		)
		
		on params open do 
		(
			if isCreatingObject RsInternalRef then 
			(
				removeRollout params
			)
			else 
			(
				updateCtrls()
				RSrefData.createNode = This

				if isCreatingObject RSrefObject do 
				(
					addRollout RSrefAddToContRoll
				)
				
				-- Move focus to a safe control
				-- By default, it can put focus of the Objectname, which can be accidentally changed if user is pressing hotkeys
				setFocus params.lnkHelp
			)
		)
		
		on params close do 
		(
			if not isCreatingObject RsInternalRef do 
			(
				removeRollout RSrefAddToContRoll
			)
		)
	)
	
	on create do 
	(
		-- Set object to item shown in Browser:
		--	(the 'isCreatingObject RSrefObject' clause stops this from being done for InternalRefs)
		if ::RSrefBrowserRoll.open and (isCreatingObject RSrefObject) do 
		(
			local browserItem = ::RSrefBrowserRoll.selObjItem
			local browserItemClass = if (browserItem == undefined) then undefined else browserItem.Class
			
			if (browserItemClass == #rsrefs) or (browserItemClass == #prefabs) do 
			(
				refDef = browserItem.Data
				objectName = refDef.name
				
				-- Don't bother updating these bits if we're placing a prefab mesh:
				if (browserItemClass != #prefabs) do 
				(
					filename = RefDef.GetMaxFilename()
					params.updateCtrls()
				)
			)
		)
	)

	on attachedToNode theNode do 
	(
		if not RSrefData.allowAttachToNode do return False
		
		-- If RSref-updating has been turned off, turn all new objects red by default
		if RSrefAllowUpdate do 
		(
			-- Skip model-load during create: this will have already been done, and can cause create to fail
			-- also skip if meshObj is defined, as this will be a clone
			if not ((meshObj != undefined) or (isCreatingObject RSrefObject)) do 
			(
				-- Load RSref data for this object if its refDef or objectname has been set in its initial paramaters:
				local loadFor = case of 
				(
					(refdef != undefined):refDef
					(objectname != ""):objectName
					default:undefined
				)
				
				if (loadFor != undefined) do 
				(
					RSrefFuncs.loadModels #(loadFor) debugFuncSrc:"RSrefObject, on attachedToNode"
				)
			)
		)
	)
	
	fn resetIrefCallbacks = 
	(
		irefChanged = true
		irefHandled = false
	)
	
	fn setupIrefCallbacks = 
	(
		if isValidNode irefSourceObj do 
		(
			if (appendIfUnique RsRefData.handledIrefSources irefSourceObj) do 
			(
				if RSrefFunctionDebug do 
				(
					format "Setting up Iref source-object callbacks: %\n" (irefSourceObj as string)
				)
				
				local newCallbacks = 
				#(
					--when geometry irefSourceObj changes id:#RsIrefSourceChange do (this.irefChanged = true)
					when parameters irefSourceObj changes id:#RsIrefSourceChange do (RsIrefSourceChanged irefSourceObj),
					when irefSourceObj deleted id:#RsIrefSourceChange do (RsIrefSourceChanged irefSourceObj deleted:true)
				)
				
				append RsRefData.irefSourceHandlers newCallbacks
			)
		)
		
		irefHandled = true
	)

	on update do
	(
		if not RSmaxfilingNow do 
		(
			-- Renew internalref node-connection:
			local dep = (refs.dependentNodes This)[1]
			if (isRsInternalRef dep) do 
			(
				dep.setSourceName objectname
			)

			resetIrefCallbacks()
			lastMeshObj = createInstance Editable_Mesh

			-- Slave-objects may need to be updated:
			slavesNeedUpdate = True
			rebuildMesh = true
		)
		
		-- Bad refs are no longer coloured red - give them a non-red colour:
		if (version < 24) do 
		(
			local deps = refs.dependentNodes This
			
			local magenta = color 255 0 255
			
			for obj in deps where (obj.wireColor == red) or (obj.wireColor == magenta) do 
			(
				obj.wireColor = case of 
				(
					((isProperty obj #userColour) and (isKindOf obj.userColour color)):obj.userColour
					(isValidNode obj.parent):(obj.parent.wireColor)
					defaullt:(RsGetRandomColour())
				)
			)
		)
		
		if (version > RSrefVersion) do (RSrefScriptsOutOfDate = True)
	)

	on buildMesh do 
	(
		if nodeDebugPrint and RSrefBuildMeshDebug do 
		(
			format "\t[BUILDMESH]\n\t\trefDef:%\n" (refDef as string)
			format "\t\tRSrefMidFileEvent:%\n" RSrefMidFileEvent
			format "\t\tslavesNeedUpdate:%\n" slavesNeedUpdate
		)
		
		if redBoxed and (isValidNode irefSourceObj) do 
		(
			resetIrefCallbacks()
			setupIrefCallbacks()
		)

		-- (irefChanged is only ever set to False for irefs)		
		if irefChanged and not RSrefShuttingDown do 
		(
			local objDeps = refs.dependentNodes This

			if (isIRefDelegate == undefined) do 
			(
				isIRefDelegate = isRsInternalRef objDeps[1]
			)
			
			if (isContLodDelegate == undefined) do 
			(
				isContLodDelegate = isKindOf objDeps[1] RsContainerLodRef
			)

			if (isProperRSrefObj == undefined) do 
			(
				if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\tDependents:%\n" (objDeps as string)

				-- This is false if the node is xreffed or whatever
				isProperRSrefObj = isRSrefSuperClass objDeps[1]
				
				-- Clear meshObj if this RSref has been xreffed
				if not isProperRSrefObj do (meshObj = undefined)
			)
			if nodeDebugPrint and RSrefBuildMeshDebug and (not isProperRSrefObj) do format "\t\tObject is referenced or somesuch\n"

			if nodeDebugPrint and RSrefBuildMeshDebug do 
			(
				if meshobj != undefined do 
				(
					format "\t\tmeshobj.mesh numverts: % numfaces: %\n" meshobj.mesh.numverts meshobj.mesh.numFaces
				)
			)

			if RSrefMidFileEvent or RsRefsWaitingForRedrawLoad then 
			(
				-- If we're in the middle of an open/merge, don't do anything fancy
				case of 
				(
					((irefSourceObj != undefined) and (objDeps[1].hasValidSource())):
					(
						if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\t[mesh] = [internalRef source] (% faces)\n" irefSourceObj.mesh.numfaces
							
						lastMeshObj.mesh = irefSourceObj.mesh
						redBoxed = false
						
						if (RSrefData.showMaterials) then 
						(
							setMaterial irefSourceObj.material
						)
						else 
						(
							setMaterial undefined
						)
						
						setupIrefCallbacks()
						
						irefChanged = false
					)
					(meshObj != undefined):
					(
						if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\t[mesh] = [meshObj.mesh] (file-event in progress) (% faces)\n" meshObj.mesh.numfaces
						lastMeshObj.mesh = meshObj.mesh
						redBoxed = false
					) 
					default: 
					(
						if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\t[mesh] = [default-box] (file-event in progress)\n"
						lastMeshObj.mesh = RSrefData.defaultMeshBox.mesh
						redBoxed = true
					)
				)
			)
			else 
			(
				case of 
				(
					isIRefDelegate:
					(
						local matchParent = objDeps[1].parent

						if (not isValidNode irefSourceObj) or (irefSourceObj.parent != matchParent) or (irefSourceObj.name != objectname) do 
						(
							local newSourceObj 
							
							if matchParent == undefined then 
							(
								newSourceObj = getNodeByName objectname
							)
							else 
							(
								-- If iref is parented, get its source from the parent's child-list instead:
								local keepLooking = true
								for obj in matchParent.children while keepLooking do 
								(
									if matchPattern obj.name pattern:objectname do 
									(
										newSourceObj = obj
										keepLooking = false
									)
								)
							)

							if ((not irefHandled) or ((irefSourceObj != newSourceObj) and (newSourceObj != objDeps[1]))) do 
							(
								resetIrefCallbacks()
								irefSourceObj = newSourceObj
								
								setupIrefCallbacks()
							)
						)

						if (isProperty irefSourceObj "mesh") and ((RsGetObjContainer irefSourceObj) == (RsGetObjContainer objDeps[1])) then 
						(
							lastMeshObj.mesh = copy irefSourceObj.mesh
							redBoxed = false
							
							if (RSrefData.showMaterials) then 
							(
								setMaterial irefSourceObj.material
							)
							else 
							(
								setMaterial undefined
							)
						)
						else 
						(
							lastMeshObj.mesh = RSrefData.defaultMeshBox.mesh
							redBoxed = true							
							setMaterial undefined
						)
						
						if irefHandled do 
						(
							irefChanged = false
						)
					)
					(RSrefData.notLoaded or RSmaxfilingNow or (not RSrefAllowUpdate) or (not isProperRSrefObj)):
					(
						if (not RSrefData.showMaterials) do 
						(
							setMaterial undefined
						)
						
						if (meshObj == undefined) then 
						(
							updateAllInstances debugFuncSrc:("[buildMesh, (meshObj == undefined)]")
							
							if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\t[mesh] = [default-box] (meshObj and refDef are undefined)\n"
							lastMeshObj.mesh = RSrefData.defaultMeshBox.mesh
							redBoxed = true
						)
						else 
						(
							if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\t[mesh] = [meshObj.mesh] (not checked for updates yet)\n"
							lastMeshObj.mesh = meshObj.mesh
							redBoxed = false
						)
					)
					default:
					(
						if RSrefData.notLoaded do 
						(
							RSrefFuncs.loadRefDefData  debugFuncSrc:("buildMesh: " + (objDeps[1] as string))
						)
						
						if (refDef == undefined) do 
						(
							refDef = RSrefFuncs.getRefDefByName objectName
						)
						if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\trefDef: %\n" (refDef as string)

						if (refDef == undefined) and (meshObj != undefined) do 
						(
							if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\t[meshObj] = [undefined]\n"
							meshObj = undefined
							filename = ""
						)
						
						-- Set model to show this mesh:
						local showMeshObj
						local drawRef
						if (refDef != undefined) do 
						(
							if (refDef.drawRef == undefined) do 
							(
								RsRefFuncs.setDrawRefs #(refDef)
							)
							
							drawRef = if (refDef.drawRef == undefined) then refDef else refDef.drawRef
							
							showMeshObj = case of 
							(
								-- Show animation-end mesh:
								showAltMesh:refDef.altMeshObj
								
								-- Show tint-mesh:
								((drawRef.paletteCount != 0) and (drawRef.tintMeshObjs != undefined)):
								(
									local userPalFile = drawRef.userPalFile
									local paletteNum = if userPalFile then ((getAttr objDeps[1] idxTint) + 1) else 1
									
									badTintIdx = drawRef.userPalFile and (paletteNum > drawRef.paletteCount)
									
									-- Set to use default palette if Tint index is too high:
									if badTintIdx do 
									(
										paletteNum = 1
									)

									drawRef.tintMeshObjs[paletteNum]
								)
								
								default:
								(
									badTintIdx = False
									drawRef.meshObj
								)
							)
							
							if (meshObj != showMeshObj) do 
							(
								meshObj = showMeshObj
							)
						)

						if (drawRef != undefined) and (meshObj != showMeshObj) and not RSrefData.dontLoadData then 
						(
							if RSrefAllowUpdate and (drawRef.meshOutOfDate or drawRef.meshOutOfDate) do 
							(
								RSrefFuncs.loadRSrefDataOnRedraw debugFuncSrc:"buildMesh-mesh/mat out of date"
							)

							if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\t[meshObj] = [showMeshObj]\n"
							meshObj = showMeshObj
						) else 
						(
							if not ((drawRef != undefined) and refDef.isPrefab) do 
							(
								updateAllInstances debugFuncSrc:("[buildMesh, valid refDef]")

								-- Correct object's source-filename if wrong:
								local refFilename = if (refDef == undefined) then undefined else (RefDef.GetMaxFilename())
								if (refFilename != undefined) and (filename != refFilename) do 
								(
									filename = refFilename
								)
								
								-- If we're not using RSref materials, turn them off for this object:
								local setMat = if RSrefData.showMaterials and (drawRef != undefined) then drawRef.material else undefined
								setMaterial setMat
								
								-- Ensure that all RSrefs are set to box-mode if RSrefData.showAsBoxes is active
								if RSrefData.showAsBoxes do 
								(
									for obj in objDeps where not obj.boxMode do 
									(
										obj.boxMode = true
									)
								)
							)
							
							case of 
							(
								(
									-- Is this object, and all its instances, set to use boxMode?
									(refDef != undefined) and 
									(not refDef.badRef) and 
									(
										RSrefData.showAsBoxes or 
										(
											local setToBox = false
											for obj in objDeps where obj.boxMode while not setToBox do 
											(
												setToBox = true
											)
											setToBox
										)
									)
								):
								(
									-- If this object has the Box Mode display-property set, we don't need to draw the full mesh, just a bounding-box
									
									if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\t[mesh] = [boundary-box]\n"
									boundBoxDrawn = True

									local drawMesh = TriMesh()
									
									-- Load bounding-boxes from sceneXML if required:
									if (refDef.volume == undefined) do 
									(
										local sceneRefs = makeUniqueArray (for obj in geometry where (isProperty obj #refDef) collect obj.refDef)
										RsRefFuncs.loadBoundingBoxes refDefs:sceneRefs
									)
									local bounds = refDef.boundingBox
									
									setMesh drawMesh verts:#([bounds[1],bounds[2],bounds[3]], \
															[bounds[4],bounds[2],bounds[3]], \
															[bounds[4],bounds[5],bounds[3]], \
															[bounds[1],bounds[5],bounds[3]]) \
															faces:#([1,2,3], [3,4,1])
									setEdgeVis drawMesh 1 3 False
									setEdgeVis drawMesh 2 3 False

									local Height = (bounds[6] - bounds[3])
									if (Height > 0.001) do (extrudeFace drawMesh #(1,2) Height 100 dir:#common)
									lastMeshObj.mesh = drawMesh
									redBoxed = false
								)
								((refDef != undefined) and (isValidObj meshObj) and (not refDef.badRef)): 
								(
									if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\t[mesh] = [meshObj.mesh] (% faces)\n" meshObj.mesh.numfaces
									boundBoxDrawn = False

									-- Draw RSrefs with empty meshes as boxes:
									if (meshObj.mesh.numVerts ==0) then
									(
										lastMeshObj.mesh = RSrefData.defaultMeshBox.mesh
										redBoxed = true
									)
									else 
									(
										if isProperRSrefObj and RSrefData.showMaterials do 
										(
											setMaterial drawRef.material
										)

										lastMeshObj.mesh = meshObj.mesh
										redBoxed = false
									)
								)
								-- Red box is drawn for refs that aren't working for whatever reason
								Default: 
								(
									if nodeDebugPrint and RSrefBuildMeshDebug do format "\t\t[mesh] = [default-box]\n"
									boundBoxDrawn = False

									-- Don't do these things to the node if the object is an xref or similar
									if isProperRSrefObj do 
									(
										updateAllInstances debugFuncSrc:("[buildMesh, default box]")
										setMaterial undefined
									)

									lastMeshObj.mesh = RSrefData.defaultMeshBox.mesh
									redBoxed = true
								)
							)
						)
					)
				)
			)
		)
		
		mesh = lastMeshObj.mesh
	)

	tool create
	(
		local preCreateSel
		
		on start do 
		(
			if RSrefFunctionDebug do 
				format "CREATE RSrefObject: START\n"
			
			-- Store link to the currently-selected object, before selection is cleared by the incoming created object:
			--	(this is used when creating InternalRefs
			preCreateSel = undefined
			if (isCreatingObject RsInternalRef) do 
			(
				local currentSel = GetCurrentSelection()
				if (currentSel.count == 1) do 
				(
					preCreateSel = currentSel[1]
				)
			)
		)
		
		on mousePoint click do
		(
			if RSrefFunctionDebug do 
				format "CREATE RSrefObject: CLICK\n"
			
			local setRebuild = false

			local placeObj = (refs.dependentNodes This)[1]
			local placeXform = matrix3 1
			placeXform.translation = gridPoint
			
			if (isCreatingObject RsInternalRef) and (preCreateSel != undefined) do 
			(
				placeObj.setSourceObj preCreateSel
				setRebuild = true
			)

			local placingPrefab = false
			local placeRefDef = undefined
			
			if (not isCreatingObject RsInternalRef) do 
			(
				-- Apply values and jittering from Browser:
				--	Does nothing if tool is closed, or isn't in matching object-mode.
				::RSrefBrowserRoll.SetupNewObj placeObj nodeXform:placeXform
				
				placeRefDef = placeObj.RefDef
				if (placeRefDef != undefined) do 
				(
					placingPrefab = placeRefDef.isPrefab
				)
			)
			
			if setRebuild do 
			(
				-- Created object's mesh-rebuild will be triggered again after creation:
				rebuildMesh = true
			)
			
			-- Set node transform:
			nodeTM = placeXform

			-- Add object to container, if one has been selected
			local selContNum = RSrefAddToContRoll.contListCtrl.selection - 1
			if (selContNum > 0) do 
			(
				local selCont = RSrefAddToContRoll.openConts[selContNum]
				if (isValidNode selCont) do 
				(
					-- If RSrefData.addToCont wasn't explicitly set, make it so now
					RSrefData.addToCont = selCont
					
					selCont.addNodesToContent placeObj
				)
			)
			
			-- Prefab meshes: Convert RsRef object to editable poly, then restart the creation-tool:
			if placingPrefab do 
			(
				-- Node-translation has to be manually applied, as the convertToPoly stops that from happening automatically:
				local objXform = nodeTM
				if (activeGrid != undefined) do 
				(
					objXform *= activeGrid.transform
				)
				placeObj.transform = objXform
				
				convertToPoly placeObj
				placeObj.name = uniqueName (placeRefDef.name + "_")
				
				startObjectCreation RSrefObject
			)
			
			#stop
		)
	)
) -- END: RSrefObject

-----------------------------------------------------------------------------
-- RSINTERNALREF:
-- Version of RSrefObject that references objects in current scene:
-----------------------------------------------------------------------------
plugin Geometry RsInternalRef
	name:"RsInternalRef"
	category:"RS Objects"
	classID:#(0x6d7b7163, 0x34306414)
	extends:RSrefObject
	replaceUI:true
	autoPromoteDelegateProps:true
	version:RSrefVersion
(
	parameters main
	(

	)
	
	fn getSourceStatus = 
	(
		case of 
		(
			((isCreatingObject RsInternalRef) and (selection.count == 1) and ((isEditPolyMesh selection[1]) or (isInternalRef selection[1]))):#OK
			((isCreatingObject RsInternalRef) and (selection.count != 1) and (not isEditPolyMesh selection[1] and not isInternalRef selection[1])):#createNotSel
			(delegate == undefined):#noDelegate
			(delegate.objectName == ""):#notSet
			(not isValidNode delegate.irefSourceObj):#notFound
			(not isproperty delegate.irefSourceObj "mesh"):#notMesh
			((RsGetObjContainer delegate.irefSourceObj) != (RsGetObjContainer (refs.dependentNodes this)[1])):#diffCont
			default:#OK
		)
	)
	
	fn hasValidSource = 
	(
		getSourceStatus() == #OK
	)
	
	-- Get this object's source-object:
	fn getSourceObj = 
	(
		if hasValidSource() then delegate.irefSourceObj else undefined
	)
	
	-- Set the source-object:
	fn setSourceName newName = 
	(
		this.params.objectNameUI.text = newName
		delegate.objectName = newName
		delegate.irefChanged = true
		delegate.updateAllInstances clearNames:true debugFuncSrc:("[setSourceName]")
		
		this.params.setText()
	)
	
	fn setSourceObj obj = 
	(
		local newName = ""
		
		if (isValidNode obj) do 
		(
			if (isInternalRef obj) then 
			(
				local srcNode = getIRefSource obj
				newName = if (srcNode == undefined) then "" else srcNode.name
			)
			else 
			(
				newName = obj.name
			)
		)
		
		setSourceName newName
	)
	
	-- True if obj is a suitable source-object:
	fn isValidSource obj = 
	(
		local currentCont = if RSrefAddToContRoll.open then 
		(
			-- If this object is still being created...
			local contSel = RSrefAddToContRoll.contListCtrl.selection - 1
			
			if (contSel < 1) then undefined else
			(
				RSrefAddToContRoll.openConts[contSel]
			)
		)
		else 
		(
			RsGetObjContainer (refs.dependentNodes this)[1]
		)
		
		-- Picks valid source-objects in same container:
		((isEditPolyMesh obj) or (isInternalRef obj)) and (RsGetObjContainer obj == currentCont)
	)
	
	rollout params "InternalRef"
	(		
		hyperlink lnkHelp "Help?" address:"https://devstar.rockstargames.com/wiki/index.php/InternalRef" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
		editText objectNameUI "Source object:" labelOnTop:true align:#left offset:[0,-6]
		pickButton srcObjPicker "Pick source-object" filter:isValidSource width:objectNameUI.width offset:[-1,0]
		button selectSrcBtn "Select source-object" width:objectNameUI.width offset:[0,-3]
		button openToolkitBtn "Ref Toolkit" width:objectNameUI.width offset:[-1,-3] tooltip:"Open the Ref Toolkit"
		label statusLbl "" width:objectNameUI.width height:32 align:#left
		
		fn setText = 
		(
			if params.open do 
			(
				-- Get name from selected object on object-create:
				if (isCreatingObject RsInternalRef) then 
				(
					if (selection.count == 1) do 
					(
						local selObj = selection[1]

						if (isEditPolyMesh selObj) then (objectNameUI.text = selObj.name)
						else 
						(
							if (isInternalRef selObj) do 
							(
								local irefSrc = getIRefSource selObj
								if (irefSrc != undefined) do 
								(
									objectNameUI.text = irefSrc.name
								)
							)
						)
					)						
				)
				else 
				(
					objectNameUI.text = delegate.objectName
				)
				
				local status = getSourceStatus()
				
				statusLbl.text = case status of 
				(
					#createNotSel:"Source has not been set\n(no object selected)"
					#notSet:"Source has not been set"
					#notFound:"Error: Valid source not found"
					#notMesh:"Error: Source is non-mesh object!"
					#diffCont:"Error: Source is in a\ndifferent container!"
					#OK:""
					default:(status as string)
				)
				
				-- Allow source-selection if source is valid or just in another container:
				selectSrcBtn.enabled = ((status == #OK) or (status == #diffCont))
				
				-- Don't allow picking during create, as it cancels the creation:
				srcObjPicker.enabled = (not isCreatingObject RsInternalRef)
			)
		)
		
		on objectNameUI entered newName do 
		(
			-- Stops nodes from spazzing out when instanceMgr does its thing:
			local allowAttachWas = RSrefData.allowAttachToNode
			RSrefData.allowAttachToNode = false
			
			-- Make selected object unique, to stop this spreading to other instances:
			local selObj = selection[1]
			instanceMgr.MakeObjectsUnique selObj #group
			
			selObj.setSourceName newName
			setFocus ObjectNameUI
			
			RSrefData.allowAttachToNode = allowAttachWas
		)
		
		on srcObjPicker picked pickNode do 
		(
			-- Stops nodes from spazzing out when instanceMgr does its thing:
			local allowAttachWas = RSrefData.allowAttachToNode
			RSrefData.allowAttachToNode = false
			
			-- Make selected object unique, to stop this spreading to other instances:
			local selObj = selection[1]
			instanceMgr.MakeObjectsUnique selObj #group
			
			selObj.setSourceObj pickNode
			
			RSrefData.allowAttachToNode = allowAttachWas
		)
		
		on selectSrcBtn pressed do 
		(
			clearSelection()
			select delegate.irefSourceObj
		)
		
		-- Opens the Ref Toolkit window
		on openToolkitBtn pressed do 
		(
			filein "pipeline/helpers/maps/xref_toolkit.ms"
		)
		
		on params open do 
		(
			-- Don't show the RSrefObject rollout in Create mode:
			removeRollout delegate.params

			setText()

			if isCreatingObject RsInternalRef do 
			(
				addRollout RSrefAddToContRoll
			)
			
			-- Move focus to a safe control
			-- By default, it can put focus of the Objectname, which can be accidentally changed if user is pressing hotkeys
			setFocus params.lnkHelp
		)
		
		on params close do 
		(
			removeRollout RSrefAddToContRoll
		)
	)
) -- END: RsInternalRef

-----------------------------------------------------------------------------
-- RSCONTAINERLODREF:
-- Version of RSrefObject that references Container LOD objects:
-----------------------------------------------------------------------------
plugin Geometry RsContainerLodRef
	name:"RsContainerLodRef"
	category:"RS Objects"
	classID:#(0x4a36edd4, 0x72e58e4e)
	extends:RSrefObject
	replaceUI:true
	autoPromoteDelegateProps:true
	invisible:true
	version:RSrefVersion
(
	parameters main
	(

	)

	rollout params "ContainerLodRef"
	(		
		hyperlink lnkHelp "Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Container_LOD_Workflow" align:#right color:(color 0 0 255) hoverColor:(color 0 0 255) visitedColor:(color 0 0 255)
		
		editText txtObjectName "ObjectName:" labelOnTop:true readOnly:true align:#left width:150 offset:[-8,-20]
		
		button btnInitRsRefs "Init RSref Database" width:txtObjectName.width offset:[-2,0]
		button btnSlodImporter "SLOD2 Ref Importer" width:txtObjectName.width offset:[-2,-2]
		
		on btnInitRsRefs pressed do 
		(
			RsRefFuncs.databaseActive ask:False debugFuncSrc:"btnInitRsRefs"
			btnInitRsRefs.enabled = RSrefData.notLoaded
		)
		
		on btnSlodImporter pressed do 
		(
			filein "pipeline/ui/slod2refimporter.ms"
		)
		
		on params open do 
		(
			txtObjectName.text = delegate.objectName
			
			btnInitRsRefs.enabled = RSrefData.notLoaded
		)
	)
) -- END: RsContainerLodRef
