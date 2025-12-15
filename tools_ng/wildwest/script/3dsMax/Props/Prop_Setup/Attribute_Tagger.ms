-- Tag Props with some standard attributes
-- Rockstar North
-- Stewart Wright June 2010
-- Update July 2010 - adding triState values and checks to allow reading off multiple objects
-- Updated August 2010 - added particle, explosion, collision and audio emitter sections.  Tabbed interface added.

-- May 2011, moved to new Wildwest by Rick Stirling

-------------------------------------------------------------------------------------------------------------------------
-- This line loads the custom header
filein (RsConfigGetWildWestDir() + "script/3dsMax/_config_files/Wildwest_header.ms")


-- This script uses a bunch of attribute tagger functions
filein (pathToCommonFunctions + "FN_P_Attributes.ms")

-------------------------------------------------------------------------------------------------------------------------
(
	global PropTagger
	try (cui.UnRegisterDialogBar PropTagger)catch()
	try(destroyDialog PropTagger)catch()
	local LastSubRollout = 1
-------------------------------------------------------------------------------------------------------------------------
	rollout propGeoTagger "Geometry Attribute Tagger"
	(
		spinner spnGLODVal "LOD Distance" width:100 height:22 type:#float scale: 0.25
		edittext edtGTXDName "TXD Name" text:"type" fieldWidth:150 labelOnTop:true
		radiobuttons radGTXDName labels:#("Use Prop Name", "Override", "Ignore")
		checkbox chkGExpVertCol "Export Vertex Colours"
		checkbox chkGBackfaceCull "Backface Cull"
		checkbox chkGMiloPreview "Milo Preview"
		checkbox chkGAmbientMulti "Enable Ambient Multiplier"
		checkbox chkGIsDynamic "Is Dynamic"
		checkbox chkGIsFrag "Is Fragment"
		checkbox chkGLevDesObj "Level Design Object"
		checkbox chkGIsFixed "Is Fixed"
		checkbox chkGIsFixedForNav "Is Fixed For Navigation"
		checkbox chkGProvideAICover "Does Not Provide Cover"
		checkbox chkGIsClothState "Is Cloth"
		checkbox chkGIsBreakGlassState "Is Breakable Glass"
		dropdownlist ddlGGlassType "Glass Type" items:#()
		checkbox chkGDoorPhys "Has Door Physics"
		checkbox chkGStaticShadows "Static Shadows"
		checkbox chkGDynamicShadows "Dynamic Shadows"
		checkbox chkGCastShadows "Don't Cast Shadows"
		checkbox chkGPackTex "Pack Textures"
		checkbox chkGHasAnim "Has Anim"
		checkbox chkGHasUVAnim "Has UvAnim"
		checkbox chkGAddToIPL "Don't Add To IPL"
		checkbox chkGExport "Don't Export"
		checkbox chkGDamageTag "Damage"

		button btnGTagSelected "Tag Selected Geo" width:170 height:25
		button btnGReadSelected "Read Selected Geo" width:170 height:25
-------------------------------------------------------------------------------------------------------------------------
	-- populate the button with default settings
		on propGeoTagger open do
		(
			--work out what to put in the drop down list
			tempddlGGlassTypeItems = GetControlData "Gta Object" "Glass type"
			ddlGGlassTypeItems = filterString tempddlGGlassTypeItems ","
			-- populate the button with default settings
			popTagSettings propGeoTagger
		)
-------------------------------------------------------------------------------------------------------------------------
	--monitor the spinner
		on spnGLODVal changed val do
			(
				comboGeoVarOrder[1][stateMSAP] = val
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[1][attrMSAP] comboGeoVarOrder[1][stateMSAP])
			)
	--monitor txdname field
		on radGTXDName changed theState do
			(comboGeoVarOrder[25][stateMSAP] = theState)
	--monitor the edit text field
		on edtGTXDName changed txt do
			(
				comboGeoVarOrder[24][stateMSAP] = txt
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
				(
					if comboGeoVarOrder[25][stateMSAP] != 3 then
					(
						if ((tagOne[t1] != undefined) and (GetAttrClass tagOne[t1] == "Gta Object")) then
						(
							if comboGeoVarOrder[24][stateMSAP] != "" and comboGeoVarOrder[25][stateMSAP] == 2 then
								(setAttribute tagOne[t1] comboGeoVarOrder[24][attrMSAP] comboGeoVarOrder[24][stateMSAP])
							else
							(
								if comboGeoVarOrder[24][stateMSAP] != "Mismatch!" and comboGeoVarOrder[25][stateMSAP] == 2 then
								(setAttribute tagOne[t1] comboGeoVarOrder[24][attrMSAP] comboGeoVarOrder[24][stateMSAP])
								else (setAttribute tagOne[t1] comboGeoVarOrder[24][attrMSAP] tagOne[t1].name)
							)
						)
					)
				)
			)
	--monitor the checkbox states and alter their globals
		on chkGExpVertCol changed theState do
			(
				comboGeoVarOrder[2][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[2][attrMSAP] comboGeoVarOrder[2][stateMSAP])
			)
		on chkGLevDesObj changed theState do
			(
				comboGeoVarOrder[3][stateMSAP]= theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[3][attrMSAP] comboGeoVarOrder[3][stateMSAP])
			)
		on chkGAddToIPL changed theState do
			(
				comboGeoVarOrder[4][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[4][attrMSAP] comboGeoVarOrder[4][stateMSAP])
			)
		on chkGExport changed theState do
			(
				comboGeoVarOrder[5][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[5][attrMSAP] comboGeoVarOrder[5][stateMSAP])
			)
		on chkGIsFixed changed theState do
			(
				comboGeoVarOrder[6][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[6][attrMSAP] comboGeoVarOrder[6][stateMSAP])
			)
		on chkGIsDynamic changed theState do
			(
				comboGeoVarOrder[7][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[7][attrMSAP] comboGeoVarOrder[7][stateMSAP])
			)
		on chkGBackfaceCull changed theState do
			(
				comboGeoVarOrder[8][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[8][attrMSAP] comboGeoVarOrder[8][stateMSAP])
			)
		on chkGProvideAICover changed theState do
			(
				comboGeoVarOrder[9][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[9][attrMSAP] comboGeoVarOrder[9][stateMSAP])
			)
		on chkGMiloPreview changed theState do
			(
				comboGeoVarOrder[10][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[10][attrMSAP] comboGeoVarOrder[10][stateMSAP])
			)
		on chkGIsFrag changed theState do
			(
				comboGeoVarOrder[11][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[11][attrMSAP] comboGeoVarOrder[11][stateMSAP])
			)
		on chkGCastShadows changed theState do
			(
				comboGeoVarOrder[12][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[12][attrMSAP] comboGeoVarOrder[12][stateMSAP])
			)
		on chkGDoorPhys changed theState do
			(
				comboGeoVarOrder[13][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[13][attrMSAP] comboGeoVarOrder[13][stateMSAP])
			)
		on chkGPackTex changed theState do
			(
				comboGeoVarOrder[14][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[14][attrMSAP] comboGeoVarOrder[14][stateMSAP])
			)
		on chkGIsFixedForNav changed theState do
			(
				comboGeoVarOrder[15][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[15][attrMSAP] comboGeoVarOrder[15][stateMSAP])
			)
		on chkGHasAnim changed theState do
			(
				comboGeoVarOrder[16][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[16][attrMSAP] comboGeoVarOrder[16][stateMSAP])
			)
		on chkGHasUVAnim changed theState do
			(
				comboGeoVarOrder[17][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[17][attrMSAP] comboGeoVarOrder[17][stateMSAP])
			)
		on chkGAmbientMulti changed theState do
			(
				comboGeoVarOrder[18][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[18][attrMSAP] comboGeoVarOrder[18][stateMSAP])
			)
		on chkGStaticShadows changed theState do
			(
				comboGeoVarOrder[19][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[19][attrMSAP] comboGeoVarOrder[19][stateMSAP])
			)
		on chkGDynamicShadows changed theState do
			(
				comboGeoVarOrder[20][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[20][attrMSAP] comboGeoVarOrder[20][stateMSAP])
			)
		on chkGIsClothState changed theState do
			(
				comboGeoVarOrder[21][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[21][attrMSAP] comboGeoVarOrder[21][stateMSAP])
			)
		on chkGIsBreakGlassState changed theState do
			(
				comboGeoVarOrder[22][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[22][attrMSAP] comboGeoVarOrder[22][stateMSAP])
			)
		on chkGDamageTag changed theState do
			(
				comboGeoVarOrder[26][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(tagDamage tagOne[t1] comboGeoVarOrder[26][attrMSAP] comboGeoVarOrder[26][stateMSAP])
			)
	--monitor the drop down list
		on ddlGGlassType selected sel do
			(
				comboGeoVarOrder[23][stateMSAP] = ddlGGlassType.selected
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboGeoVarOrder[23][attrMSAP] comboGeoVarOrder[23][stateMSAP])	
			)
-------------------------------------------------------------------------------------------------------------------------
		on btnGReadSelected pressed do
		(
			tempSel = #()
			
			if selection.count < 1 then
			(
				messagebox "Nothing Selected!"
				return 0
			)
			else
			(
				-- check that the objects selected can be tagged with the settings we're sending through
				for sa = 1 to selection.count do
				(
					if GetAttrClass selection[sa] == "Gta Object" then
						(append tempSel selection[sa]) else()
				)
				print "reading attributes"
				for s = 1 to tempSel.count do
				(
					obj = tempSel[s]
					if ((obj != undefined) and (GetAttrClass obj == "Gta Object")) then
					(
						for ao = 1 to (comboGeoVarOrder.count - 2) do
						(
							readAttribute obj comboGeoVarOrder[ao][attrMSAP] comboGeoVarOrder[ao][stateMSAP]
							comboGeoVarOrder[ao][stateMSAP] = readAttr
						)
						readDamage obj comboGeoVarOrder[26][attrMSAP]
						comboGeoVarOrder[26][stateMSAP] = readDamageTag
						if s == 1 then
						(
							for ss = 1 to (comboGeoVarOrder.count) do
							(
								if ss == 1 then
									(comboGeoVarOrder[ss][triMSAP] = comboGeoVarOrder[ss][stateMSAP])
								else
								(
									if ss == 24 then
										(comboGeoVarOrder[ss][triMSAP] = comboGeoVarOrder[ss][stateMSAP])
									else
									(
										if comboGeoVarOrder[ss][stateMSAP] == false then
											(comboGeoVarOrder[ss][triMSAP] = 0)
										else 
										(
											if comboGeoVarOrder[ss][stateMSAP] == true then
												(comboGeoVarOrder[ss][triMSAP] = 1)
											else (comboGeoVarOrder[ss][triMSAP] = 2)
										)
									)
								)
							)
						)
						else
						(
							for ss = 1 to (comboGeoVarOrder.count) do
							(
								if ss == 1 then
								(
									tempTri = comboGeoVarOrder[ss][stateMSAP]
									if tempTri == comboGeoVarOrder[ss][triMSAP] then
										(comboGeoVarOrder[ss][triMSAP] = comboGeoVarOrder[ss][stateMSAP])
									else (comboGeoVarOrder[ss][triMSAP] = true)
								)
								else
								(
									if ss == 24 then
									(
										tempTri = comboGeoVarOrder[ss][stateMSAP]
										if tempTri == comboGeoVarOrder[ss][triMSAP] then
											(comboGeoVarOrder[ss][triMSAP] = comboGeoVarOrder[ss][stateMSAP])
										else (comboGeoVarOrder[ss][triMSAP] = true)
									)
									else
									(
										if comboGeoVarOrder[ss][stateMSAP] == false then
										(
											tempTri = 0
											if tempTri == comboGeoVarOrder[ss][triMSAP] then
												(comboGeoVarOrder[ss][triMSAP] = 0)
											else (comboGeoVarOrder[ss][triMSAP] = 2)
										)
										else 
										(
											if comboGeoVarOrder[ss][stateMSAP] == true then
											(
												tempTri = 1
												if tempTri == comboGeoVarOrder[ss][triMSAP] then
													(comboGeoVarOrder[ss][triMSAP] = 1)
												else (comboGeoVarOrder[ss][triMSAP] = 2)
											)
											else (comboGeoVarOrder[ss][triMSAP] = 2)
										)
									)
								)
							)
						)
					) else(print "something went wrong")
				)
			)
			print "filling checkboxes"
			popTagSettings propGeoTagger
		)--end btnGReadSelected pressed
-------------------------------------------------------------------------------------------------------------------------
		on btnGTagSelected pressed do
		(
			tempSel = #()
			--check that there is somethign selected
			if selection.count < 1 then
			(
				messagebox "Nothing Selected!"
				return 0
			)
			else
			(	
				-- check that the objects selected can be tagged with the settings we're sending through
				for sa = 1 to selection.count do
				(
					if GetAttrClass selection[sa] == "Gta Object" then
						(append tempSel selection[sa]) else()
				)
				print "tagging attributes"
				--for each object in the selection
				for s = 1 to selection.count do
				(	
					obj = tempSel[s]
					if ((obj != undefined) and (GetAttrClass obj == "Gta Object")) then
					(
						--go through our attribute array and match it to our settings
						for ao = 1 to (comboGeoVarOrder.count - 3) do
							(setAttribute obj comboGeoVarOrder[ao][attrMSAP] comboGeoVarOrder[ao][stateMSAP])
					) else()	
					-- a 'special' part to cope with the txd options
					--if the TXD name field isn't empty AND the override is on then use the TXD Name text
					if comboGeoVarOrder[25][stateMSAP] != 3 then
					(
						if ((obj != undefined) and (GetAttrClass obj == "Gta Object")) then
						(
							if comboGeoVarOrder[24][stateMSAP] != "" and comboGeoVarOrder[25][stateMSAP] == 2 then
								(setAttribute obj comboGeoVarOrder[24][attrMSAP] comboGeoVarOrder[24][stateMSAP])
							else
							(
							if comboGeoVarOrder[24][stateMSAP] != "Mismatch!" and comboGeoVarOrder[25][stateMSAP] == 2 then
								(setAttribute obj comboGeoVarOrder[24][attrMSAP] comboGeoVarOrder[24][stateMSAP])
							else (setAttribute obj comboGeoVarOrder[24][attrMSAP] obj.name)
							)
						)
					) else()
					--apply damage tag in UDP
					tagDamage obj comboGeoVarOrder[26][attrMSAP] comboGeoVarOrder[26][stateMSAP]
				)
			)
		)--end btnGTagSelected pressed
	)--end propGeoTagger
-------------------------------------------------------------------------------------------------------------------------
	rollout propCollTagger "Collision Attribute Tagger"
	(
		dropdownlist ddlCCollType "Coll Type" items:#()
		edittext edtCAudioMat "Audio Material" text:"type" fieldWidth:150 labelOnTop:true
		radiobuttons radCAudioMatState labels:#("Use Collision Name", "Override", "Ignore")
		checkbox chkCNonClimb "Non Climbable"
		checkbox chkCSeeThrough "See Through"
		checkbox chkCShootThrough "Shoot Through"
		checkbox chkCNonCamCollide "Non Camera Collidable"

		button btnCTagSelected "Tag Selected Collision" width:170 height:25
		button btnCReadSelected "Read Selected Collision" width:170 height:25
-------------------------------------------------------------------------------------------------------------------------
	-- populate the button with default settings
		on propCollTagger open do
		(
			--work out what to put in the drop down list
			tempCCollTypeItems = GetControlData "Gta Collision" "Coll Type"
			ddlCCollTypeItems = filterString tempCCollTypeItems ","
			-- populate the button with default settings
			popTagSettings propCollTagger
		)
-------------------------------------------------------------------------------------------------------------------------
	--monitor the drop down list
		on ddlCCollType selected sel do
			(
				comboCollVarOrder[1][stateMSAP] = ddlCCollType.selected
				--tag the selected objects with the current checkbox value
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboCollVarOrder[1][attrMSAP] comboCollVarOrder[1][stateMSAP])		
			)
	--monitor txdname field
		on radCAudioMatState changed theState do
			(comboCollVarOrder[7][stateMSAP] = theState)
	--monitor the edit text field
		on edtCAudioMat changed txt do
			(
				comboCollVarOrder[2][stateMSAP] = txt
				--tag the selected objects with the current text value if override radio button is selected
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
				(
				if comboCollVarOrder[7][stateMSAP] != 3 then
					(
						if ((tagOne[t1] != undefined) and (GetAttrClass tagOne[t1] == "Gta Collision")) then
						(
						if comboCollVarOrder[2][stateMSAP] != "" and comboCollVarOrder[7][stateMSAP] == 2 then
							(setAttribute tagOne[t1] comboCollVarOrder[2][attrMSAP] comboCollVarOrder[2][stateMSAP])
						else
							(
							if comboCollVarOrder[2][stateMSAP] != "Mismatch!" and comboCollVarOrder[7][stateMSAP] == 2 then
								(setAttribute tagOne[t1] comboCollVarOrder[2][attrMSAP] comboCollVarOrder[2][stateMSAP])
							else (setAttribute tagOne[t1] comboCollVarOrder[2][attrMSAP] tagOne[t1].name)
							)
						)
					) else()
				)
			)
	--monitor the checkbox states and alter their globals
		on chkCNonClimb changed theState do
			(
				comboCollVarOrder[3][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboCollVarOrder[3][attrMSAP] comboCollVarOrder[3][stateMSAP])		
			)
		on chkCSeeThrough changed theState do
			(
				comboCollVarOrder[4][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboCollVarOrder[4][attrMSAP] comboCollVarOrder[4][stateMSAP])		
			)
		on chkCShootThrough changed theState do
			(
				comboCollVarOrder[5][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboCollVarOrder[5][attrMSAP] comboCollVarOrder[5][stateMSAP])		
			)
		on chkCNonCamCollide changed theState do
			(
				comboCollVarOrder[6][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboCollVarOrder[6][attrMSAP] comboCollVarOrder[6][stateMSAP])		
			)
-------------------------------------------------------------------------------------------------------------------------
		on btnCReadSelected pressed do
		(
			tempSel = #()
			if selection.count < 1 then
			(
				messagebox "Nothing Selected!"
				return 0
			)
			else
			(
				-- check that the objects selected can be tagged with the settings we're sending through
				for sa = 1 to selection.count do
				(
					if GetAttrClass selection[sa] == "Gta Collision" then
						(append tempSel selection[sa]) else()
				)
				print "reading attributes"
				for s = 1 to selection.count do
				(
					obj = tempSel[s]
					if ((obj != undefined) and (GetAttrClass obj == "Gta Collision")) then
					(
						for ao = 1 to (comboCollVarOrder.count - 1) do
						(
							readAttribute obj comboCollVarOrder[ao][attrMSAP] comboCollVarOrder[ao][stateMSAP]
							comboCollVarOrder[ao][stateMSAP] = readAttr
						)
						if s == 1 then
						(
							for ss = 1 to (comboCollVarOrder.count) do
							(
								if ss == 2 then
								(comboCollVarOrder[ss][triMSAP] = comboCollVarOrder[ss][stateMSAP])
								else
								(
									if comboCollVarOrder[ss][stateMSAP] == false then
										(comboCollVarOrder[ss][triMSAP] = 0)
									else 
									(
										if comboCollVarOrder[ss][stateMSAP] == true then
											(comboCollVarOrder[ss][triMSAP] = 1)
										else (comboCollVarOrder[ss][triMSAP] = 2)
									)
								)
							)
						)
						else
						(
							for ss = 1 to (comboCollVarOrder.count - 1) do
							(
								if ss == 2 then
								(
									tempTri = comboCollVarOrder[ss][stateMSAP]
									if tempTri == comboCollVarOrder[ss][triMSAP] then
										(comboCollVarOrder[ss][triMSAP] = comboCollVarOrder[ss][stateMSAP])
									else (comboCollVarOrder[ss][triMSAP] = true)
								)
								else
								(
									if comboCollVarOrder[ss][stateMSAP] == false then
									(
										tempTri = 0
										if tempTri == comboCollVarOrder[ss][triMSAP] then
											(comboCollVarOrder[ss][triMSAP] = 0)
										else (comboCollVarOrder[ss][triMSAP] = 2)
									)
									else 
									(
										if comboCollVarOrder[ss][stateMSAP] == true then
										(
											tempTri = 1
											if tempTri == comboCollVarOrder[ss][triMSAP] then
												(comboCollVarOrder[ss][triMSAP] = 1)
											else (comboCollVarOrder[ss][triMSAP] = 2)
										)
										else (comboCollVarOrder[ss][triMSAP] = 2)
									)
								)
							)
						)
					) else(print "something went wrong")
				)
			)
			print "filling checkboxes"
			popTagSettings propCollTagger
		)--end btnCReadSelected pressed
-------------------------------------------------------------------------------------------------------------------------
		on btnCTagSelected pressed do
		(
			tempSel = #()
			--check that there is somethign selected
			if selection.count < 1 then
			(
				messagebox "Nothing Selected!"
				return 0
			)
			else
			(	
				-- check that the objects selected can be tagged with the settings we're sending through
				for sa = 1 to selection.count do
				(
					if GetAttrClass selection[sa] == "Gta Collision" then
						(append tempSel selection[sa]) else()
				)
				print "tagging attributes"
				--for each object in the selection
				for s = 1 to selection.count do
				(	
					obj = tempSel[s]
					if ((obj != undefined) and (GetAttrClass obj == "Gta Collision")) then
					(
						--go through our attribute array and match it to our settings
						for ao = 1 to (comboCollVarOrder.count - 1) do
							(setAttribute obj comboCollVarOrder[ao][attrMSAP] comboCollVarOrder[ao][stateMSAP])
					) else()	
					-- a 'special' part to cope with the audio material options
					--if the TXD name field isn't empty AND the override is on then use the TXD Name text
					if comboCollVarOrder[7][stateMSAP] != 3 then
					(
						if ((obj != undefined) and (GetAttrClass obj == "Gta Collision")) then
						(
							if comboCollVarOrder[2][stateMSAP] != "" and comboCollVarOrder[7][stateMSAP] == 2 then
								(setAttribute obj comboCollVarOrder[2][attrMSAP] comboCollVarOrder[2][stateMSAP])
							else
							(
								if comboCollVarOrder[2][stateMSAP] != "Mismatch!" and comboCollVarOrder[7][stateMSAP] == 2 then
									(setAttribute obj comboCollVarOrder[2][attrMSAP] comboCollVarOrder[2][stateMSAP])
								else (setAttribute obj comboCollVarOrder[2][attrMSAP] obj.name)
							)
						)
					) else()
				)
			)
		)--end btnCTagSelected pressed
	)--end propCollTagger
-------------------------------------------------------------------------------------------------------------------------
	rollout propExpTagger "Explosion Attribute Tagger"
	(
		checkbox chkEAttachToAll "Attach to All"
		dropdownlist ddlEExplosionType "Explosion" items:#()
		dropdownlist ddlETriggerType "Trigger" items:#()
		checkbox chkEIgnoreDamageModel "Ignore Damage Model"
		checkbox chkEPlayOnParent "Play On Parent"
		checkbox chkEOnlyonDamageModel "Only on Damage Model"

		button btnETagSelected "Tag Selected Explosion" width:170 height:25
		button btnEReadSelected "Read Selected Explosion" width:170 height:25
-------------------------------------------------------------------------------------------------------------------------
	-- populate the button with default settings
		on propExpTagger open do
		(
			--work out what to put in the drop down list
			tempEExplosionType = GetControlData "Gta Explosion" "Explosion Tag"
			ddlEExplosionTypeItems = filterString tempEExplosionType ","
			tempETriggerType = GetControlData "Gta Explosion" "Trigger"
			ddlETriggerTypeItems = filterString tempETriggerType ","
			-- populate the button with default settings
			popTagSettings propExpTagger
		)
-------------------------------------------------------------------------------------------------------------------------
	--monitor the drop down list
		on ddlEExplosionType selected sel do
			(
				comboExpVarOrder[2][stateMSAP] = ddlEExplosionType.selected
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
				(--i think i need to do this so that the object gets tagged with what is displayed in the script window.  not sure why
					tagThis = findItem ddlEExplosionTypeItems comboExpVarOrder[2][stateMSAP]
					tagThis = tagThis - 1
					setAttribute tagOne[t1] comboExpVarOrder[2][attrMSAP] tagThis
				)
			)
		on ddlETriggerType selected sel do
			(
				comboExpVarOrder[3][stateMSAP] = ddlETriggerType.selected
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
				(--i think i need to do this so that the object gets tagged with what is displayed in the script window.  not sure why
					tagThis = findItem ddlETriggerTypeItems comboExpVarOrder[3][stateMSAP]
					tagThis = tagThis - 1
					setAttribute tagOne[t1] comboExpVarOrder[3][attrMSAP] tagThis
				)
			)
	--monitor the checkbox states and alter their globals
		on chkEAttachToAll changed theState do
			(
				comboExpVarOrder[1][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboExpVarOrder[1][attrMSAP] comboExpVarOrder[1][stateMSAP])	
			)
		on chkEIgnoreDamageModel changed theState do
			(
				comboExpVarOrder[4][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboExpVarOrder[4][attrMSAP] comboExpVarOrder[4][stateMSAP])
			)
		on chkEPlayOnParent changed theState do
			(
				comboExpVarOrder[5][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboExpVarOrder[5][attrMSAP] comboExpVarOrder[5][stateMSAP])	
			)
		on chkEOnlyonDamageModel changed theState do
			(
				comboExpVarOrder[6][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboExpVarOrder[6][attrMSAP] comboExpVarOrder[6][stateMSAP])	
			)
-------------------------------------------------------------------------------------------------------------------------
		on btnEReadSelected pressed do
		(
			tempSel = #()
			if selection.count < 1 then
			(
				messagebox "Nothing Selected!"
				return 0
			)
			else
			(
				-- check that the objects selected can be tagged with the settings we're sending through
				for sa = 1 to selection.count do
				(
					if GetAttrClass selection[sa] == "Gta Explosion" then
						(append tempSel selection[sa]) else()
				)
				print "reading attributes"
				for s = 1 to selection.count do
				(
					obj = tempSel[s]
					if ((obj != undefined) and (GetAttrClass obj == "Gta Explosion")) then
					(
						for ao = 1 to (comboExpVarOrder.count) do
						(
						readAttribute obj comboExpVarOrder[ao][attrMSAP] comboExpVarOrder[ao][stateMSAP]
						comboExpVarOrder[ao][stateMSAP] = readAttr
						)
						-- it seems like i need to +1 on the read values for the drop down lists to get a correct reading?
						comboExpVarOrder[2][stateMSAP] = ddlEExplosionTypeItems[comboExpVarOrder[2][stateMSAP]+1]
						comboExpVarOrder[3][stateMSAP] = ddlETriggerTypeItems[comboExpVarOrder[3][stateMSAP]+1]
						
						if s == 1 then
						(
							for ss = 1 to (comboExpVarOrder.count) do
							(
								if comboExpVarOrder[ss][stateMSAP] == false then
									(comboExpVarOrder[ss][triMSAP] = 0)
								else 
								(
									if comboExpVarOrder[ss][stateMSAP] == true then
										(comboExpVarOrder[ss][triMSAP] = 1)
									else (comboExpVarOrder[ss][triMSAP] = 2)
								)
							)
						)
						else
						(
							for ss = 1 to (comboExpVarOrder.count) do
							(
								if comboExpVarOrder[ss][stateMSAP] == false then
								(
									tempTri = 0
									if tempTri == comboExpVarOrder[ss][triMSAP] then
										(comboExpVarOrder[ss][triMSAP] = 0)
									else (comboExpVarOrder[ss][triMSAP] = 2)
								)
								else 
								(
									if comboExpVarOrder[ss][stateMSAP] == true then
									(
										tempTri = 1
										if tempTri == comboExpVarOrder[ss][triMSAP] then
											(comboExpVarOrder[ss][triMSAP] = 1)
										else (comboExpVarOrder[ss][triMSAP] = 2)
									)
									else (comboExpVarOrder[ss][triMSAP] = 2)
								)
							)
						)
					) else(print "something went wrong")
				)
			)
			print "filling checkboxes"
			popTagSettings propExpTagger
		)--end btnEReadSelected pressed
-------------------------------------------------------------------------------------------------------------------------
		on btnETagSelected pressed do
		(
			tempSel = #()
			--check that there is somethign selected
			if selection.count < 1 then
			(
				messagebox "Nothing Selected!"
				return 0
			)
			else
			(	
				-- check that the objects selected can be tagged with the settings we're sending through
				for sa = 1 to selection.count do
				(
					if GetAttrClass selection[sa] == "Gta Explosion" then
						(append tempSel selection[sa]) else()
				)
				print "tagging attributes"
				--for each object in the selection
				for s = 1 to selection.count do
				(	
					obj = tempSel[s]
					
					if ((obj != undefined) and (GetAttrClass obj == "Gta Explosion")) then
					(
						--go through our attribute array and match it to our settings
						for ao = 1 to (comboExpVarOrder.count) do
						(
							if ao == 2 then
							(--i think i need to do this so that the object gets tagged with what is displayed in the script window.  not sure why
								tagThis = findItem ddlEExplosionTypeItems comboExpVarOrder[ao][stateMSAP]
								tagThis = tagThis - 1
								setAttribute obj comboExpVarOrder[ao][attrMSAP] tagThis
							)
							else
							(
								if ao ==3 then
								(--i think i need to do this so that the object gets tagged with what is displayed in the script window.  not sure why
									tagThis = findItem ddlETriggerTypeItems comboExpVarOrder[ao][stateMSAP]
									tagThis = tagThis - 1
									setAttribute obj comboExpVarOrder[ao][attrMSAP] tagThis
								)
								else (setAttribute obj comboExpVarOrder[ao][attrMSAP] comboExpVarOrder[ao][stateMSAP])
							)
						)
					) else()	
				)
			)
		)--end btnETagSelected pressed
	)--end propExpTagger
-------------------------------------------------------------------------------------------------------------------------
	rollout propParTagger "Particle Attribute Tagger"
	(
		edittext edtPName "Name" text:"type" fieldWidth:150 labelOnTop:true
		radiobuttons radPNameState labels:#("Use Particle Name", "Override", "Ignore")
		dropdownlist ddlPTriggerType "Trigger" items:#()
		checkbox chkPAttachToAll "Attach to All"
		spinner spnPScaleVal "Scale" width:100 height:22 type:#float scale: 0.25
		spinner spnPProbVal "Probability" width:100 height:22 type:#float scale: 1
		checkbox chkPHasTint "Has Tint"
		spinner spnPRedVal "R" width:100 height:22 type:#float scale: 1
		spinner spnPGreenVal "G" width:100 height:22 type:#float scale: 1
		spinner spnPBlueVal "B" width:100 height:22 type:#float scale: 1
		spinner spnPSizeXVal "Emitter Size X" width:100 height:22 type:#float scale: 0.001
		spinner spnPSizeYVal "Emitter Size Y" width:100 height:22 type:#float scale: 0.001
		spinner spnPSizeZVal "Emitter Size Z" width:100 height:22 type:#float scale: 0.001
		checkbox chkPIgnoreDamageModel "Ignore Damage Model"
		checkbox chkPPlayOnParent "Play On Parent"
		checkbox chkPOnlyonDamageModel "Only on Damage Model"
		
		button btnPTagSelected "Tag Selected Particle" width:170 height:25
		button btnPReadSelected "Read Selected Particle" width:170 height:25
-------------------------------------------------------------------------------------------------------------------------
	-- populate the button with default settings
		on propParTagger open do
		(
			--work out what to put in the drop down list
			tempPTriggerType = GetControlData "RAGE Particle" "Trigger"
			ddlPTriggerTypeItems = filterString tempPTriggerType ","
			-- populate the button with default settings
			popTagSettings propParTagger
		)
-------------------------------------------------------------------------------------------------------------------------
	--monitor the edit text field
		on edtPName changed txt do
			(
				comboParVarOrder[1][stateMSAP] = txt
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
				(
					if comboParVarOrder[16][stateMSAP] != 3 then
					(
						if ((tagOne[t1] != undefined) and (GetAttrClass tagOne[t1] == "RAGE Particle")) then
						(
							if comboParVarOrder[1][stateMSAP] != "" and comboParVarOrder[16][stateMSAP] == 2 then
								(setAttribute tagOne[t1] comboParVarOrder[1][attrMSAP] comboParVarOrder[1][stateMSAP])
						else
							(
							if comboCollVarOrder[1][stateMSAP] != "Mismatch!" and comboParVarOrder[16][stateMSAP] == 2 then
								(setAttribute tagOne[t1] comboParVarOrder[1][attrMSAP] comboParVarOrder[1][stateMSAP])
							else (setAttribute tagOne[t1] comboParVarOrder[1][attrMSAP] tagOne[t1].name)
							)
						)
					)
				)
			)
	--monitor the drop down list
		on ddlPTriggerType selected sel do
			(
				comboParVarOrder[2][stateMSAP] = ddlPTriggerType.selected
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[2][attrMSAP] comboParVarOrder[2][stateMSAP])	
			)
	--monitor the checkbox states and alter their globals
		on chkPAttachToAll changed theState do
			(
				comboParVarOrder[3][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[3][attrMSAP] comboParVarOrder[3][stateMSAP])	
			)
	--monitor the spinner
		on spnPScaleVal changed val do
			(
				comboParVarOrder[4][stateMSAP] = val
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[4][attrMSAP] comboParVarOrder[4][stateMSAP])	
			)
		on spnPProbVal changed val do
			(
				comboParVarOrder[5][stateMSAP] = val
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[5][attrMSAP] comboParVarOrder[5][stateMSAP])	
			)
	--monitor the checkbox states and alter their globals
		on chkPHasTint changed theState do
			(
				comboParVarOrder[6][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[6][attrMSAP] comboParVarOrder[6][stateMSAP])	
			)
	--monitor the spinner
		on spnPRedVal changed val do
			(
				comboParVarOrder[7][stateMSAP] = val
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[7][attrMSAP] comboParVarOrder[7][stateMSAP])	
			)
		on spnPGreenVal changed val do
			(
				comboParVarOrder[8][stateMSAP] = val
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[8][attrMSAP] comboParVarOrder[8][stateMSAP])	
			)
		on spnPBlueVal changed val do
			(
				comboParVarOrder[9][stateMSAP] = val
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[9][attrMSAP] comboParVarOrder[9][stateMSAP])	
			)
		on spnPSizeXVal changed val do
			(
				comboParVarOrder[10][stateMSAP] = val
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[10][attrMSAP] comboParVarOrder[10][stateMSAP])	
			)
		on spnPSizeYVal changed val do
			(
				comboParVarOrder[11][stateMSAP] = val
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[11][attrMSAP] comboParVarOrder[11][stateMSAP])	
			)
		on spnPSizeZVal changed val do
			(
				comboParVarOrder[12][stateMSAP] = val
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[12][attrMSAP] comboParVarOrder[12][stateMSAP])	
			)
	--monitor the checkbox states and alter their globals
		on chkPIgnoreDamageModel changed theState do
			(
				comboParVarOrder[13][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[13][attrMSAP] comboParVarOrder[13][stateMSAP])	
			)
		on chkPPlayOnParent changed theState do
			(
				comboParVarOrder[14][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[14][attrMSAP] comboParVarOrder[14][stateMSAP])	
			)
		on chkPOnlyonDamageModel changed theState do
			(
				comboParVarOrder[15][stateMSAP] = theState
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
					(setAttribute tagOne[t1] comboParVarOrder[15][attrMSAP] comboParVarOrder[15][stateMSAP])	
			)
	--monitoroverride field
		on radPNameState changed theState do (comboParVarOrder[16][stateMSAP] = theState)
-------------------------------------------------------------------------------------------------------------------------
		on btnPReadSelected pressed do
		(
			tempSel = #()
			if selection.count < 1 then
			(
				messagebox "Nothing Selected!"
				return 0
			)
			else
			(
				-- check that the objects selected can be tagged with the settings we're sending through
				for sa = 1 to selection.count do
				(
					if GetAttrClass selection[sa] == "RAGE Particle" then
					(append tempSel selection[sa]) else()
				)
				print "reading attributes"
				for s = 1 to tempSel.count do
				(
					obj = tempSel[s]
					if ((obj != undefined) and (GetAttrClass obj == "RAGE Particle")) then
					(
						for ao = 1 to (comboParVarOrder.count - 1) do
						(
						readAttribute obj comboParVarOrder[ao][attrMSAP] comboParVarOrder[ao][stateMSAP]
						comboParVarOrder[ao][stateMSAP] = readAttr
						)
						-- it seems like i need to +1 on the read values for the drop down lists to get a correct reading?
						comboParVarOrder[2][stateMSAP] = ddlPTriggerTypeItems[comboParVarOrder[2][stateMSAP]+1]
						if s == 1 then
						(
							for ss = 1 to (comboParVarOrder.count) do
							(
								if ss == 1 then
									(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
								else
								(
									if ss == 4 then
										(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
									else
									(
										if ss == 5 then
											(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
										else
										(
											if ss == 7 then
												(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
											else
											(
												if ss == 8 then
													(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
												else
												(
													if ss == 9 then
														(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
													else
													(
														if ss == 10 then
															(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
														else
														(
															if ss == 11 then
																(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
															else
															(
																if ss == 12 then
																	(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
																else
																(
																	if comboParVarOrder[ss][stateMSAP] == false then
																		(comboParVarOrder[ss][triMSAP] = 0)
																	else 
																	(
																		if comboParVarOrder[ss][stateMSAP] == true then
																			(comboParVarOrder[ss][triMSAP] = 1)
																		else (comboParVarOrder[ss][triMSAP] = 2)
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
						else
						(
							for ss = 1 to (comboParVarOrder.count) do
							(
								if ss == 1 then
								(
									tempTri = comboParVarOrder[ss][stateMSAP]
									if tempTri == comboParVarOrder[ss][triMSAP] then
										(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
									else (comboGeoVarOrder[ss][triMSAP] = true)
								)
								else
								(
									if ss == 4 then
									(
										tempTri = comboParVarOrder[ss][stateMSAP]
										if tempTri == comboParVarOrder[ss][triMSAP] then
											(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
										else (comboParVarOrder[ss][triMSAP] = true)
									)
									else
									(
										if ss == 5 then
										(
											tempTri = comboParVarOrder[ss][stateMSAP]
											if tempTri == comboParVarOrder[ss][triMSAP] then
												(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
											else (comboParVarOrder[ss][triMSAP] = true)
										)
										else
										(
											if ss == 7 then
											(
												tempTri = comboParVarOrder[ss][stateMSAP]
												if tempTri == comboParVarOrder[ss][triMSAP] then
													(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
												else (comboParVarOrder[ss][triMSAP] = true)
											)
											else
											(
												if ss == 8 then
												(
													tempTri = comboParVarOrder[ss][stateMSAP]
													if tempTri == comboParVarOrder[ss][triMSAP] then
														(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
													else (comboParVarOrder[ss][triMSAP] = true)
												)
												else
												(
													if ss == 9 then
													(
														tempTri = comboParVarOrder[ss][stateMSAP]
														if tempTri == comboParVarOrder[ss][triMSAP] then
															(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
														else (comboParVarOrder[ss][triMSAP] = true)
													)
													else
													(
														if ss == 10 then
														(
															tempTri = comboParVarOrder[ss][stateMSAP]
															if tempTri == comboParVarOrder[ss][triMSAP] then
																(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
															else (comboParVarOrder[ss][triMSAP] = true)
														)
														else
														(
															if ss == 11 then
															(
																tempTri = comboParVarOrder[ss][stateMSAP]
																if tempTri == comboParVarOrder[ss][triMSAP] then
																	(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
																else (comboParVarOrder[ss][triMSAP] = true)
															)
															else
															(
																if ss == 12 then
																(
																	tempTri = comboParVarOrder[ss][stateMSAP]
																	if tempTri == comboParVarOrder[ss][triMSAP] then
																		(comboParVarOrder[ss][triMSAP] = comboParVarOrder[ss][stateMSAP])
																	else (comboParVarOrder[ss][triMSAP] = true)
																)
																else
																(
																	if comboParVarOrder[ss][stateMSAP] == false then
																	(
																		tempTri = 0
																		if tempTri == comboParVarOrder[ss][triMSAP] then
																			(comboParVarOrder[ss][triMSAP] = 0)
																		else (comboParVarOrder[ss][triMSAP] = 2)
																	)
																	else 
																	(
																		if comboParVarOrder[ss][stateMSAP] == true then
																		(
																			tempTri = 1
																			if tempTri == comboParVarOrder[ss][triMSAP] then
																				(comboParVarOrder[ss][triMSAP] = 1)
																			else (comboParVarOrder[ss][triMSAP] = 2)
																		)
																		else (comboParVarOrder[ss][triMSAP] = 2)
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
					)else(print "something went wrong")
				)
			)
			print "filling checkboxes"
			popTagSettings propParTagger
		)--end btnPReadSelected pressed
-------------------------------------------------------------------------------------------------------------------------
		on btnPTagSelected pressed do
		(
			tempSel = #()
			--check that there is somethign selected
			if selection.count < 1 then
			(
				messagebox "Nothing Selected!"
				return 0
			)
			else
			(	
				-- check that the objects selected can be tagged with the settings we're sending through
				for sa = 1 to selection.count do
				(
					if GetAttrClass selection[sa] == "RAGE Particle" then
					(append tempSel selection[sa]) else()
				)
				print "tagging attributes"
				--for each object in the selection
				for s = 1 to selection.count do
				(	
					obj = tempSel[s]
					if ((obj != undefined) and (GetAttrClass obj == "RAGE Particle")) then
					(
						--go through our attribute array and match it to our settings
						for ao = 1 to (comboParVarOrder.count - 1) do
						(
							if ao == 1 then
							(
								-- a 'special' part to cope with the audio material options
								--if the TXD name field isn't empty AND the override is on then use the TXD Name text
								if comboParVarOrder[16][stateMSAP] != 3 then
								(
									if ((obj != undefined) and (GetAttrClass obj == "RAGE Particle")) then
									(
										if comboParVarOrder[ao][stateMSAP] != "" and comboParVarOrder[16][stateMSAP] == 2 then
											(setAttribute obj comboParVarOrder[ao][attrMSAP] comboParVarOrder[ao][stateMSAP])
										else
										(
											if comboCollVarOrder[ao][stateMSAP] != "Mismatch!" and comboParVarOrder[16][stateMSAP] == 2 then
												(setAttribute obj comboParVarOrder[ao][attrMSAP] comboParVarOrder[ao][stateMSAP])
											else (setAttribute obj comboParVarOrder[ao][attrMSAP] obj.name)
										)
									)
								)
							)
							else
							(
								if ao == 2 then
								(--i think i need to do this so that the object gets tagged with what is displayed in the script window.  not sure why
									tagThis = findItem ddlPTriggerTypeItems comboParVarOrder[ao][stateMSAP]
									tagThis = tagThis - 1
									setAttribute obj comboParVarOrder[ao][attrMSAP] tagThis
								)
								else (setAttribute obj comboParVarOrder[ao][attrMSAP] comboParVarOrder[ao][stateMSAP])
							)
						)
					) else()	
				)
			)
		)--end btnPTagSelected pressed		
	)--end propParTagger
-------------------------------------------------------------------------------------------------------------------------	
	rollout propAudioEmitTagger "Audio Emitter Attribute Tagger"
	(
		edittext edtAEffect "Effect" text:"type" fieldWidth:150 labelOnTop:true
		radiobuttons radAEffectState labels:#("Use Emmiter Name", "Override", "Ignore")

		button btnATagSelected "Tag Selected Audio Emitter" width:170 height:25
		button btnAReadSelected "Read Selected Audio Emitter" width:170 height:25
-------------------------------------------------------------------------------------------------------------------------
	-- populate the button with default settings
		on propAudioEmitTagger open do
		(
			-- populate the button with default settings
			popTagSettings propAudioEmitTagger
		)
-------------------------------------------------------------------------------------------------------------------------
		--monitor the edit text field
		on edtAEffect changed txt do
			(
				comboAudioVarOrder[1][stateMSAP] = txt
				--tag the selected objects with the current text value if override radio button is selected
				tagOne = getCurrentSelection()
				for t1 = 1 to tagOne.count do
				(
					if comboAudioVarOrder[2][stateMSAP] != 3 then
					(
						if ((tagOne[t1] != undefined) and (GetAttrClass tagOne[t1] == "Gta AudioEmit")) then
						(
							if comboAudioVarOrder[1][stateMSAP] != "" and comboAudioVarOrder[2][stateMSAP] == 2 then
								(setAttribute tagOne[t1] comboAudioVarOrder[1][attrMSAP] comboAudioVarOrder[1][stateMSAP])
						else
							(
							if comboAudioVarOrder[1][stateMSAP] != "Mismatch!" and comboAudioVarOrder[2][stateMSAP] == 2 then
								(setAttribute tagOne[t1] comboAudioVarOrder[1][attrMSAP] comboAudioVarOrder[1][stateMSAP])
							else (setAttribute tagOne[t1] comboAudioVarOrder[1][attrMSAP] tagOne[t1].name)
							)
						)
					)
				)
			)
		--monitoroverride field
		on radAEffectState changed theState do
			(comboAudioVarOrder[2][stateMSAP] = theState)
-------------------------------------------------------------------------------------------------------------------------
		on btnAReadSelected pressed do
		(
			tempSel = #()
			if selection.count < 1 then
			(
				messagebox "Nothing Selected!"
				return 0
			)
			else
			(
				-- check that the objects selected can be tagged with the settings we're sending through
				for sa = 1 to selection.count do
				(
					if GetAttrClass selection[sa] == "Gta AudioEmit" then
					(append tempSel selection[sa]) else()
				)
				print "reading attributes"
				for s = 1 to tempSel.count do
				(
					obj = tempSel[s]
					if ((obj != undefined) and (GetAttrClass obj == "Gta AudioEmit")) then
					(
						readAttribute obj comboAudioVarOrder[1][attrMSAP] comboAudioVarOrder[1][stateMSAP]
						comboAudioVarOrder[1][stateMSAP] = readAttr

						if s == 1 then
							(comboAudioVarOrder[1][triMSAP] = comboAudioVarOrder[1][stateMSAP])
						else
						(
							tempTri = comboAudioVarOrder[ss][stateMSAP]
							if tempTri == comboAudioVarOrder[ss][triMSAP] then
								(comboAudioVarOrder[ss][triMSAP] = comboAudioVarOrder[ss][stateMSAP])
							else (comboAudioVarOrder[ss][triMSAP] = true)
						)
					) else(print "something went wrong")
				)
			)
			print "filling checkboxes"
			popTagSettings propAudioEmitTagger
		)--end btnAReadSelected pressed
-------------------------------------------------------------------------------------------------------------------------
		on btnATagSelected pressed do
		(
			tempSel = #()
			--check that there is somethign selected
			if selection.count < 1 then
			(
				messagebox "Nothing Selected!"
				return 0
			)
			else
			(	
				-- check that the objects selected can be tagged with the settings we're sending through
				for sa = 1 to selection.count do
				(
					if GetAttrClass selection[sa] == "Gta AudioEmit" then
					(append tempSel selection[sa]) else()
				)
				print "tagging attributes"
				--for each object in the selection
				for s = 1 to selection.count do
				(	
					obj = tempSel[s]
					if comboAudioVarOrder[2][stateMSAP] != 3 then
					(
						if ((obj != undefined) and (GetAttrClass obj == "Gta AudioEmit")) then
						(
							if comboAudioVarOrder[1][stateMSAP] != "" and comboAudioVarOrder[2][stateMSAP] == 2 then
								(setAttribute obj comboAudioVarOrder[1][attrMSAP] comboAudioVarOrder[1][stateMSAP])
							else
							(
							if comboAudioVarOrder[1][stateMSAP] != "Mismatch!" and comboAudioVarOrder[2][stateMSAP] == 2 then
								(setAttribute obj comboAudioVarOrder[1][attrMSAP] comboAudioVarOrder[1][stateMSAP])
							else (setAttribute obj comboAudioVarOrder[1][attrMSAP] obj.name)
							)
						)
					)else()
				)
			)
		)--end btnATagSelected pressed
	)--end propAudioEmitTagger
-------------------------------------------------------------------------------------------------------------------------	
	rollout propCreate "Create"
	(
		button btnCrAudio "GTA Audio Emitter" width:170 height:25
		button btnCrExpl "GTA Explosion" width:170 height:25
		group "RSN Particle"
		(
			dropdownlist ddlListEffects "Particle Effect Type:"
			button btnCrParticle "Create RSN Particle" width:170 height:25
		)
-------------------------------------------------------------------------------------------------------------------------
		-- populate the button with default settings
		on propCreate open do
		(
			--work out what to put in the drop down list
			loadParticleEntries()
			ddlListEffects.items = effectNames
		)
		on btnCrAudio pressed do
		(
			p = PickPoint()
			GtaAudioEmit pos:p
		)
		on btnCrExpl pressed do
		(
			p = PickPoint()
			GtaExplosion pos:p
		)
		on btnCrParticle pressed do
		(
			p = PickPoint()
			RsRageParticleHelper myType:ddlListEffects.selected pos:p
		)
	)--end propCreate	
-------------------------------------------------------------------------------------------------------------------------
	PropTagger_Rollouts = #(#("Geometry",#(propGeoTagger)), #("Collision",#(propCollTagger)), #("Create",#(propCreate)), #("Particles",#(propParTagger)), #("Explosions",#(propExpTagger)), #("Audio Emitter",#(propAudioEmitTagger)))       
-------------------------------------------------------------------------------------------------------------------------
	rollout PropTagger "Prop Attribute Tagger"
	(
		dotNetControl dn_tabs "System.Windows.Forms.TabControl" height:20 width:350 align:#center
		subRollout theSubRollout width:350 height:680 align:#center
		
		on dn_tabs Selected itm do
		(
			if LastSubRollout != (itm.TabPageIndex+1) do --do not update if the same tab clicked twice
			(
				for subroll in PropTagger_Rollouts[LastSubRollout][2] do
					removeSubRollout theSubRollout subroll
				for subroll in PropTagger_Rollouts[LastSubRollout = itm.TabPageIndex+1][2] do     
					addSubRollout theSubRollout subroll
			) 
		)--end tabs clicked
-------------------------------------------------------------------------------------------------------------------------
		on PropTagger open do
		(
			for aTab in PropTagger_Rollouts do
				(dn_tabs.TabPages.add aTab[1])
			for subroll in PropTagger_Rollouts[1][2] do
				addSubRollout theSubRollout subroll
		)
	)
-------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------
	createDialog PropTagger 370 700
	
	cui.RegisterDialogBar PropTagger minSize:[180,200] style:#(#cui_dock_all, #cui_floatable)
)