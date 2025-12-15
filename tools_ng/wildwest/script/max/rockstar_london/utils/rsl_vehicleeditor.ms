-- 
-- Rockstar Vehicle Editor
-- Rockstar North
--
-- 14 September 2009
-- Mark Harrison-Ball <mark.harrison-ball@rockstarnorth.com>
--

-- Features
-- Extract elments/group elements by model parts
-- Store this under custom attributes under the root node
-- Template Models setups
-- Test Model

-- Element Test
-- Test for no joined vertices

-- Shader Templates
-- Named List

-- Hide options

-- Will return the element array from a mesh

filein "pipeline/util/xml.ms"


clearlistener()

--------------------------------------------------------------------------------------------------------------------------------
--													 Bone Index List 
--------------------------------------------------------------------------------------------------------------------------------

boneIDs = #(
	
	
	#("Generic Vehicle Components",#(
													"chassis",
													"bodyshell",
													"door_dside_f",
													"door_dside_r",
													"door_pside_f",
													"door_pside_r",
													"windscreen",
													"windscreen_r",
													"window_lf",
													"window_rf",
													"window_lr",
													"window_rr",
													"bumper_f",
													"bumper_r",
													"wing_rf",
													"bonnet",
													"boot"
													)),
	
	#("Generic Car/Vehicle Nodes",#(
													"seat_dside_f",							
													"seat_dside_r",
													"seat_pside_f",
													"seat_pside_r",
													"exhaust",
													"exhaust_2",
													"engine",
													"petrolcap",
													"petroltank"		
													)),
													
	#("Wheel/Suspension",#(
													"wheel_rf",							
													"wheel_rm",
													"wheel_rr",
													"wheel_lf",
													"wheel_lm",
													"wheel_lr",
													"tyre_rf",
													"tyre_rm",
													"tyre_rr",
													"tyre_lf",
													"tyre_lm",
													"tyre_lr",
													"suspension_lf",
													"suspension_rf",
													"suspension_lm",
													"suspension_rm",
													"suspension_lr",
													"suspension_rr",
													"transmission_f",
													"transmission_m",
													"transmission_r",
													"hub_lf",
													"hub_rf"		
													)),
													
	#("Standard Vehicle Lights",#(
													"headlight_l",							
													"headlight_r",
													"taillight_l",
													"taillight_r",
													"indicator_lf",
													"indicator_rf",
													"indicator_lr",
													"indicator_rr",
													"brakelight_l",
													"brakelight_r",
													"brakelight_m",
													"reversinglight_l",
													"reversinglight_r",
													"numberplate",
													"interiorlight"	
													)),
													
	#("Emergency Vehicle Lights",#(
													"siren1",							
													"siren2",
													"siren3",
													"siren4",
													"siren5",
													"siren6",
													"siren7",
													"siren8",
													"siren_glass1",
													"siren_glass2",
													"siren_glass3",
													"siren_glass4",
													"siren_glass5",
													"siren_glass6",
													"siren_glass7",
													"siren_glass8"
													)),
													
	#("Breakable Components",#(
													"misc_a",							
													"misc_b",
													"misc_c",
													"misc_d",
													"misc_e",
													"misc_f",
													"misc_g",
													"misc_h"
													)),
	#("Standard Vehicle Extras",#(
													"extra_1",							
													"extra_2",
													"extra_3",
													"extra_4",
													"extra_5",
													"extra_6",
													"extra_7",
													"extra_8",
													"extra_9"
													)),
	#("Bike Specifc",#(
													"chassis",							
													"seat_f",
													"seat_r",
													"forks_u",
													"forks_l",
													"handlebars",
													"wheel_f",
													"hbgrip_l",
													"hbgrip_r",
													"swingarm",
													"wheel_r"
													)),
	#("Helicopter Specifc",#(
													"static_rotor",							
													"moving_rotor",
													"static_rotor2",
													"moving_rotor2",
													"rudder",
													"elevators"
													)),
	/*#("Aeroplane Specifc",#(
													"static_prop",							
													"moving_prop",
													"static_prop2",
													"moving_prop2",
													"rudder",
													"elevator_l",
													"elevator_r",
													"aileron_l",
													"aileron_r"
												)),*/	
	#("Boat Specifc",#(
													"static_prop",							
													"moving_prop",
													"static_prop2",
													"moving_prop2",
													"rudder2",
													"rudder"
													
													))
	
	
)

shaderListID = #(	#("Paint1",(color 152 244 163)),
						#("Paint2",(color 151 238 246)),
						#("Rubber",(color 57 51 45)),
						#("Chrome",(color 185 194 211)),
						#("Generic",(color 208 86 86)),
						#("vehglass",(color 187 179 134)),
						#("Tire",(color 0 0 0)),
						#("Interior",(color 187 179 134)),
						#("Rims1",(color 206 134 168)),
						#("Rims2",(color 158 134 205)),
						#("Shuts",(color 43 131 0)),
						#("Lights Emissive",(color 255 157 0)),
						#("Disc",(color 134 193 249)),
						#("Badges",(color 249 134 234)),
						#("Mesh",(color 188 248 134)),
						#("Paint3",(color 0 175 233)),
						#("Rims alpha",(color 143 68 142))	
	
)












--print boneIDs




the_templateData = attributes templateData
attribID:#(0xe211539, 0x35e61296)
(
	parameters main
        (			
			u32ntypeID type:#integer
			u32UserId type:#string
			u32X86Id type:#string
			
        )
)







-- CHECKS

-- check for duplciate names




--filein "rockstar/util/skin.ms"


ElementList =#()	-- used for selection 
vehicleTemplates = ""			-- temp palce
bodyparts = #()
isolatemode = false


xml = XmlDocument()	


-- I hate Call backs but htis is the only method I can find to do this --
unRegisterRedrawViewsCallback drawConnections

-----------------------------------
-----------------------------------



fn findValidBone boneName=
(
	rtn = false
	for inc = 1 to boneIDs.count do
	(
		for eachBone in (boneIDs[inc][2]) do
		(
			if (tolower eachBone) == (tolower boneName) then rtn = true
		)
	)
	rtn
)


fn testscene =
(
	local invalidbones = #()
	local invalidcollision = #()
	for i in geometry do
	(
		try ( i.u32ntypeID != 317) catch 
		(
		if (findValidBone i.name) == false then append invalidbones i
		)
		/*
		if (matchpattern i.name pattern:"*_col" ) then
		(
			
		)
		*/
	)
	
	
	
	
	
	invalidbones
)




fn addcustdata obj  = 
(
	custAttributes.add obj the_templateData		
	obj.u32ntypeID = 317
	obj.u32UserId = sysInfo.username
	obj.u32X86Id = sysInfo.computername
	
	
)





fn getElementList obj =
(
	elementSel = #()
	if classof obj == Editable_mesh then
	(
		faceCount = getNumFaces $
		local x= 0
		while x < faceCount do
		(
			x +=1
			element = meshop.getElementsUsingFace obj x as array
			appendifunique ElementList #(obj,element as array)
			appendifunique elementSel ((element as Bitarray) as string)		-- used for UI will do this bettter later
			x = element[element.count]			
		)

	)
	else if classof obj == Editable_Poly then
	(
		faceCount = polyop.getNumFaces obj
				local x= 0
		while x < faceCount do
		(
			x +=1
			element = polyop.getElementsUsingFace obj x as array
			appendifunique ElementList #(obj,element as array)
			appendifunique elementSel ((element as Bitarray) as string)		-- used for UI will do this bettter later
			x = element[element.count]
		)
	)
	--ElementList = elementSel
	elementSel
)

--------------------------------------------------------------------------------------------------------------------------------
--													 Selection Methods 
--------------------------------------------------------------------------------------------------------------------------------
fn validselection obj =
(
	if obj != undefined then 
		if superclassof obj == GeometryClass then true
			else false
	else
		false

)

fn getvaliddummynodes =
(
	list = for i in getClassInstances dummy asTrackViewPick:true collect (i.client)		
)

fn clearSceneBones = 
(
	delete (getvaliddummynodes())
)	
	



fn getTemplateObjs =
(
	tempList = #()
	local list = getvaliddummynodes()
	
	for obj in list do
	(
		if (custAttributes.count obj) > 0 then
		(
			if obj.u32ntypeID == 317 then append tempList obj
		)
	)
	for obj in geometry do
		(
		if (custAttributes.count obj) > 0 then
		(
			if obj.u32ntypeID == 317 then append tempList obj
		)
	)	
	tempList

)

fn getValidBones =
(
	tempList = #()
	local list = getvaliddummynodes()
	for obj in list do
	(
		if (custAttributes.count obj) > 0 then
		(
			if obj.u32ntypeID == 317 then append tempList obj
		)
	)
	templist
)

fn returnBoneCatagory boneName =
(
	catagory = undefined
	for index = 1 to boneIDs.count do
	(
		result = finditem (boneIDs[index][2]) boneName
		if result > 0 then catagory = index
		 
	)
	catagory
)

fn createItemList list =
(
	local nameList = #()
	for i in list do
	(			
		append nameList (i.name)
	)
	nameList
)

fn getVisibleTemplateBones = 
(
	local visibleList = #()
	local catList = #()
	for b in (createItemList(getValidBones())) do
	(
		print b
		if (getnodebyname b).ishidden == false then append visibleList b
		else
		(
			catN = (returnBoneCatagory b)
			if  catN != undefined then 
			(
				--print catN
				--TurnoffCatButtons catN
				append catList catN
			)
		)
		
	)
	#(visibleList,catList)
)

fn buildShaderList =
(
	local shaderList = #()
	for i in shaderListID do
	(
		print i
		append shaderList i[1]
	)
	shaderList
)


--------------------------------------------------------------------------------------------------------------------------------
--													Display Methods 
--------------------------------------------------------------------------------------------------------------------------------
fn drawConnections =
(
	gw.setColor #line blue
	gw.setTransform (matrix3 1)  
	for i in getvaliddummynodes() do
	(
		if i.parent != undefined and i.ishidden == false then
		(		
		PointA =i.pos
		PointB = i.parent.pos
		gw.polyline #(PointA, PointB) false			
		)
	)
	gw.enlargeUpdateRect #whole	
	gw.updateScreen()
)
	


--------------------------------------------------------------------------------------------------------------------------------
--										SKIN FUNCTION
--------------------------------------------------------------------------------------------------------------------------------


fn RsNodeGetSkinModifier node =
(

	for modi in node.modifiers do (
	
		if classof(modi) == Skin then (
		
			return modi
		)
	)
	
	return undefined
)

fn RsRemoveAllBones obj =
(
	skinModifier = RsNodeGetSkinModifier obj
	
	local nBone = skinOps.GetNumberBones skinModifier
	
	print ("nBone = "+nBone as string)
	
	for n = 1 to nBone do
	(
		-- Note evertime we reomve a bone the index is resorted so we alwasy need to remove bone 1. 
		skinOps.removebone skinModifier 1
	)
)


-- Return a array of all the boneNames in the specified skin Modifier
fn RsNodeGetBoneList skinModifier = 
(
	local boneList =  #()
	local nBone = skinOps.GetNumberBones skinModifier
	for n = 1 to nBone do
	(
		boneName = skinOps.GetBoneName skinModifier n 1
		append boneList boneName
	)
	boneList

)

fn RsResetBoneWeights obj =
(
	
	--skinOps.SetWeight <Skin> <weight_float>
	--skinOps.GetNumberVertices <Skin>
	--skinOps.SelectVertices <Skin> \
	--( <vertex_integer> | <vertex_array > | <<vertex_bitarray> )
	--skinOps.SetWeight <Skin> <weight_float>
	
	local skinModifier = RsNodeGetSkinModifier obj
	
	
	print skinModifier
	
	local nBone = skinOps.GetNumberBones skinModifier
	--boneArray = #(0,1,2,3,4,5)
	
	local nVertices = skinOps.GetNumberVertices skinModifier
	print nVertices
	for n = 1 to nVertices do
	(
		skinops.setVertexWeights skinModifier n 1 1.0
	)
	print "done"

)


fn RsAssignVerticestoBone obj boneID vertex_array =
(
	-- find bone id
	
	setCommandPanelTaskMode #modify
	
	subobjectlevel = 0
	
	local skinModifier = RsNodeGetSkinModifier obj
	
	print skinModifier
	
	
	-- might have to remove selection from mesh object
	modPanel.setCurrentObject skinModifier
	
	print "pigg"
	
	
	
)

--------------------------------------------------------------------------------------------------------------------------------
--													Export Mesh Data																
--------------------------------------------------------------------------------------------------------------------------------


-----------------------------------------------------------------
-- 					Get Mesh Data
-----------------------------------------------------------------
fn getVertList mesh=
(
	local vertlist = #()
	--format "local vertArray = #(\n"
	for i = 1 to ( getNumVerts mesh ) do
	(
		append Vertlist ( getVert  mesh i)
	)
	vertlist
)


fn getFaceList mesh=
(
	local faceList = #()
	--format "local faceList = #(\n"
	for i = 1 to ( getNumFaces mesh ) do
	(
		append faceList ( getFace  mesh i)
	)
	faceList
)

fn collectMeshData obj =
(
	converttomesh obj
	local meshinfo = #(obj,(getVertList obj),(getFaceList obj))	
)

-----------------------------------------------------------------
-- 					Build Mesh Data
-----------------------------------------------------------------

fn buildmesh obj pos vertArray faceList =
(
	maxOps.hideFrozenObjects = false
	temp = mesh vertices:vertArray faces:faceList
	temp.name = obj
	temp.wirecolor = green
	temp.visibility = 0.2
	temp.showFrozenInGray = false
	temp.isfrozen = true
	-- Tag our object as a custom template
	addcustdata temp
	
	
)



--------------------------------------------------------------------------------------------------------------------------------
--													Export XML Template Data																
--------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------
--										Write to XML
--------------------------------------------------------------------------------------------------------------------------------
	
	fn positionData obj ele =
	(
		newElement = xml.createElement "position"		
			
		newElement.setAttribute "x" (obj.pos.x as string)
		newElement.setAttribute "y" (obj.pos.y as string)
		newElement.setAttribute "z" (obj.pos.z as string)
		ele.appendChild newElement
	)
	
	
	fn transformData obj ele =
	(
		newElement = xml.createElement "transform"
		ele.appendChild newElement
		
		-- Add the position data to the element
		positionData obj newElement			
	)
	
		
	--Recurse hierarchy and add xml elements
	fn recurseHierarchy obj ele =
	(
		for i = 1 to obj.children.count do		--Loop through each of the children
		(
			--Create a new element for the object.
			newElement=xml.createElement "object"
			--Set attributes on the new elements for the name of the object and the class of it.
			newElement.setAttribute "name" obj.children[i].name
			newElement.setAttribute "class" (classOf obj.children[i] as string)
			newElement.setAttribute "parent" ((obj.children[i].parent).name as string)
			
			--Append the new element to the root element. 
			ele.appendChild newElement
			
			-- Add the transform and position data to the element
			transformData (obj.children[i]) newElement					
			
			-- Recurs again
			recurseHierarchy (obj.children[i]) newElement
		)
	)


fn exportXML dummyList meshlist filename =
	(
		parentList = #()
		-- Get the parent node --
		for i in dummyList do
		(
			if i.parent == undefined then append parentList i
		)
		
		-- check that there is one dummy object in the scene
		if parentList.count > 1 then
		(
			messagebox "There is more than one dummy parent node in the scene" 
		)
		else
		(	
			
			xml = XmlDocument()			
			xmlFileName = (scriptspath+"templates\\"+filename+".xml")
			makeDir (scriptspath+"templates\\") all:true
			xml.init()
			
			-----------------------
			
			animXmlRoot = Xml.createelement("scene")
			xml.document.AppendChild animXmlRoot				
	
			attr = Xml.createattribute "template"
			attr.value = "custom"							--- Pass in a defined name here
			animXmlRoot.Attributes.append(attr)

			----------------------	Export Dummy Bones List  -------------------
			
			for x in dummyList do
			(
				if x.parent==undefined then
				(
					
					--Create a new element for the object.
					newElement=xml.createElement "object"
					--Set attributes on the new elements for the name of the object and the class of it.
					newElement.setAttribute "name" x.name
					newElement.setAttribute "class" (classOf x as string)
					
					--Append the new element to the root element. 
					animXmlRoot.appendChild newElement					
					
					-- Add the transform and position data to the element
					transformData x newElement	
					
					--Call the recursive function and pass the object and element to it.
					recurseHierarchy x newElement	 
					
					
				)
			)
			
			----------------------	Export Mesh Tempalte List  -------------------
			
			
			print (meshlist.count)
			for eachMesh in meshList do
			(
				newElement=xml.createElement "mesh"
				newElement.setAttribute "name" (eachMesh[1].name as string)
				newElement.setAttribute "position" (eachMesh[1].pos as string)
				animXmlRoot.appendChild newElement
				
			
				vertElement=xml.createElement "Vertices"
				newElement.appendChild vertElement				
				
				for eachVert in eachMesh[2] do
				(
					posElement=xml.createElement "vertex"
					--Set attributes on the new elements for the name of the object and the class of it.
					posElement.setAttribute "xyz" (eachVert as string)
					vertElement.appendChild posElement	
				)
				
				faceElement=xml.createElement "Faces"
				newElement.appendChild faceElement
				
				for eachFace in eachMesh[3] do
				(
					posElement=xml.createElement "face"
					--Set attributes on the new elements for the name of the object and the class of it.
					posElement.setAttribute "xyz" (eachFace as string)
					faceElement.appendChild posElement	
				)
					
			)
			
			result = xml.save xmlFileName
		)
	)
	
	
--------------------------------------------------------------------------------------------------------------------------------
--										Shader Functions
--------------------------------------------------------------------------------------------------------------------------------	
fn setshader obj shaderName shaderCol =
(
	obj.material = standard()
	obj.material.name = shaderName
	obj.material.diffuse = shaderCol
	
)
	
fn assignshader index =
(
	print ("index = "+index as string)
	shaderCol = shaderListID[index][2]
	shaderName = shaderListID[index][1]
	if selection != undefined then
	(
		for obj in selection do
		(
			if superclassof obj == GeometryClass then
			(
				setshader obj shaderName shaderCol
			)
		)
	)
)

--------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------------------------------------------------
--													ROLLOUT	Componemets															
--------------------------------------------------------------------------------------------------------------------------------
rollout RsComponets "Componenets"
(
	fn selectelement obj facelist = 
	(
		
		if selection[1] != obj then select obj
			
		-- When in mesh selectio mode we need to test if the current modofer is a mesh/poly
		setCommandPanelTaskMode #modify
		modPanel.setCurrentObject obj.baseObject
		
		
		subobjectLevel = 5
		setFaceSelection obj facelist 
	)
	
	fn addSkinBones obj bonelist=
	(
		--skinOps.addbone <Skin> <Bone_node> <Update_integer> 
		--skinOps.GetNumberBones <Skin>
		--skinOps.SetVertexWeights <Skin> <vertex_integer> \
		--	( <vertex_bone_integer> | <vertex_bone_array> ) \
		--	( <weight_float> | <weight_array> )

		-- Add the modifier
		-- Check if skin modifer exists first
		
		-- When doing any skin operations we need to be in the modeify panal and have the skin selected
		setCommandPanelTaskMode #modify
		
		select obj
		
		if (RsNodeGetSkinModifier obj) == undefined then
		(
		collapseStack  obj
		addModifier obj (skin())
		)
	
		local skinMod = RsNodeGetSkinModifier obj
	
		
		-- Get current list of bones or clear the list of bones
		
		--		RsNodeGetBoneList
		
		RsRemoveAllBones(obj)

		format ("Adding Bones....\n")
		
		for ebone in bonelist do
		(
			skinops.addbone skinMod ebone 0
			--print result
			--format (eachbone as string+"\n")
		)
		RsResetBoneWeights obj
	)
	
	
	MultiListBox selElements "Components:"  width:140  --items:elementList
	checkbutton isolateSel "Isolate Sel" width:80 pos:[154,40] 
	checkbutton xraySel "Xray" width:80 pos:[154,70]
	
	button btn_getElementlist "get vehicle components from selection" height:40 width:230 pos:[2,160]
	button btn_InitialiseMesh "Initialize Skin for Mesh" width:230
	button btn_skintoBoneFromGroup "Skin Selection to Bone" width:200 pos:[10,450]
	
	--------------------------------------------------------------------------------------
	--							Event Handlers															
	--------------------------------------------------------------------------------------
	
	on xraySel changed theState do
	(
		if selection[1] != undefined then
		(
			if xraySel.checked then
			(
				selection[1].xray = on
			)
			else
			(
				selection[1].xray = off
			)
		)
	)
	
	on isolateSel changed theState do
	(
		if selection[1] != undefined then
		(
			if isolateSel.checked then
			(
				isolatemode = true
				--print (selElements.selection)
				
			)
			else
			(
				isolatemode = false
				polyop.unHideAllFaces selection[1]
			)
			
		)
	)
	
	on btn_InitialiseMesh pressed do
	(
		obj = selection[1] 
		if obj != undefined and validselection obj then
		(
			-- Add the skin modifer
			-- add all the bones defined in the group parts
			
			-- Have we got any bones in our current list
			if lb_groupBones.items.count > 0 then
			(
			
			local validBones = convertNamestoNodes (lb_groupBones.items)
			print (validBones.count)
			--print validBones
			addSkinBones obj validBones
			)
			else
			(
				messagebox ("There are no template bones loaded!")
			)
			

			
		)
		else
		(
			messagebox "Please select the High Lod vehicle Mesh!"
		)
	)
	
	

	
	
	on btn_skintoBoneFromGroup pressed do
	(
		-- adds the selection or object to the bone
		
		-- get our current face selection
		-- convert to vertices selection
		
		--modPanel.getCurrentObject()
		
		
		-- get the selected Compents object
		print (lb_groupBones.selected)
		
		print (getFacesFromListBox())
		
			
			
		
		RsAssignVerticestoBone (ElementList[1][1]) (lb_groupBones.selected) (getFacesFromListBox())
		
		-- Get the current skin Modifier
--		skinMod = RsNodeGetSkinModifier obj

		-- skin, vertex_index, bone_index,  weight
--		skinops.setVertexWeights  RsSkinMod 1 1 0.2	
		
	)
	
	
)	




rollout RsHideCategory "Hide by Category"
(
	
	
	checkbox chk_bone "Geometry Bone Dummys" across:2
	button btn_all "All" align:#right width:60
	checkbox chk_CollBone "Collision Bone Dummys" across:2
	button btn_None "None" align:#right width:60
	checkbox chk_TemplateMesh "Template Mesh"
	
	fn displayBones =
	(
		for i in getvaliddummynodes() do
		(
			if matchPattern (i.name) pattern:"*_col" or matchPattern (i.name) pattern:"*_coll" then
			(
			)
			else
			(
				i.isHidden = chk_bone.State
			)
		)
	)
	
	fn displayCollision =
	(
		for i in getvaliddummynodes() do
		(
			if matchPattern (i.name) pattern:"*_col" or matchPattern (i.name) pattern:"*_coll" then
			(
				i.isHidden = chk_CollBone.State
			)
		)
	)
	
	fn displayTemplateMesh =
	(
		for i in geometry do
		(
			try 
			(
				if i.u32ntypeID == 317 then
				(
					i.isHidden = chk_TemplateMesh.state
				)		
			) catch ()
		)
	)
	
	
	on chk_bone changed theState do
	(
		displayBones()
	)
	
	on chk_CollBone changed theState do
	(
		displayCollision()
	)
	
	on chk_TemplateMesh changed theState do
	(
		displayTemplateMesh()
	)
	
	on btn_all pressed do
	(
		chk_bone.state = true
		chk_CollBone.state = true
		chk_TemplateMesh.state = true
		displayBones()
		displayCollision()
		displayTemplateMesh()
	)
	
	on btn_None pressed do
	(
		chk_bone.state = false
		chk_CollBone.state = false
		chk_TemplateMesh.state = false
		displayBones()
		displayCollision()
		displayTemplateMesh()
	)
	
	
)

rollout RSAddShaders "Add Vehicle Shaders" 
(
	listbox lbx_shaderList "Vehicle Shaders" height:20
	button btn_assignShader "Asign Selected Shader" 
	
	on RSAddShaders open do
	(
		print "poo"
		lbx_shaderList.items = buildShaderList()
	)
	
	on btn_assignShader pressed do
	(
		print (lbx_shaderList.selection)
		assignshader (lbx_shaderList.selection)
	)
		
)


rollout RsAddBoneNodes "Add Additional Bone Nodes"
(
	fn getBonesFromCatogry =
	(
		
	)
	
	fn removeUsedBones list=
	(
		for part in (getValidBones()) do
		(
			result = findItem list (part.name)
			if result > 0 then
			(
			deleteItem list result
			)
		)
		list
	)
	

	
	fn buildBoneList =
	(
		local list =#()
		for x = 1 to BoneIDs.count do
		(
			append list ("---------------------------------------------------------------------")
			append list ("---      "+BoneIDs[x][1]+"       ---")
			append list ("----------------------------------------------------------------------")
			for eachbone in (BoneIDs[x][2]) do
			(
			append list eachbone
			)
		)
		list
	)
	
	listbox lbx_bonelist "Avaliable Bones" height:30 width:210
	button btn_Addbone "Add Bone"
	
	fn checkselection index =
	(

		local bonename =(lbx_bonelist.items[index])
		result = substring bonename 1 1
		if result == "-" then 
			(btn_Addbone.enabled = false)
		else 
			(btn_Addbone.enabled = true)
		
	)
	
	
	on lbx_bonelist selected index do
	(
		checkselection index
	)
	
	
	on RsAddBoneNodes open do
	(
		-- Create the avaliable bonelist --
		--lbx_bonelist.items = (buildBoneList())
		
		lbx_bonelist.items =(removeUsedBones (buildBoneList()))
		checkselection 1
			
			
		--lbx_bonelist.selection = 4
	)
	
	on btn_Addbone pressed do
	(
		if (lbx_bonelist.selection) <= lbx_bonelist.items.count then
		(
		
		NewBone = lbx_bonelist.selected
		print NewBone
		newNode = dummy()
		newNode.Name = NewBone
		newNode.boxsize = [0.2,0.2,0.2]
		-- Add custom atrtibute to our new tempalte node
		addcustdata newNode
		try(newNode.parent = (getnodebyname "chassis"))catch()
		select newNode
		lbx_bonelist.items =(removeUsedBones (buildBoneList()))
		checkselection (lbx_bonelist.selection)
		local visiblebones = getVisibleTemplateBones()
		RsVehicleSel.lb_groupBones.items = (visiblebones[1])
		)
		
		
	)
	
	
)

rollout RsValidateScene "Validate Scene"
(
	button btn_Vehicle "Test Vehicle" width: 240 height:40
	
	on btn_Vehicle pressed do
	(
		local invalidbones = testscene()
		errorlist = ""
		for error in invalidbones do
		(
			errorlist += (error.name+"\n")
		)
		
		if invalidbones.count == 0 then messagebox "Vehicle is ok" else
		(
			messagebox ("the below geometry has not been assigned to a valid bone\n"+errorlist as string)
		)
	)
	
)

rollout RsVehicleSel "Vehcile Selection" 
(
	
--------------------------------------------------------------------------------------------------------------------------------
--													Face Selection Methods															
--------------------------------------------------------------------------------------------------------------------------------

	
	
	
	-- TEMPLATE FUNCTIONS --
	
--------------------------------------------------------------------------------------------------------------------------------
--										Read XML Template File
--------------------------------------------------------------------------------------------------------------------------------

	
	fn createMeshArray elem =
	(
		local temparray = #()
		local childNodeList = elem.ChildNodes
		for nChild = 0 to ( childNodeList.Count - 1 ) do
		(
			local elem = childNodeList.ItemOf( nChild )
			if ( elem.name ==  "vertex") or ( elem.name ==  "face") then
				(
					local attr = elem.Attributes.ItemOf( "xyz" )
					
					--print (attr.value)
					append temparray (execute attr.value)
				)
			)
		temparray
	)
	
	fn recurseHierarchy2 elem =
	(
		local childNodeList = elem.ChildNodes
		--local parentName = elem.name
		for nChild = 0 to ( childNodeList.Count - 1 ) do
		(
			local elem = childNodeList.ItemOf( nChild )
			if ( elem.name ==  "object") then
				(
					local attr = elem.Attributes.ItemOf( "name" )
					local attrP = elem.Attributes.ItemOf( "parent" )
					

					-- Create a Dummy Node with the founddn Name --
					boneNode = dummy()
					boneNode.name = (attr.value)
					-- Tag our dummy as a tempalte file
					addcustdata boneNode
					
					
					
					
					--boneNode.parent = parentName
					
					-- We use this to populate the list box
					append bodyparts boneNode
					
					-- Lets get the position of our found Bone Object
					transNodeList = elem.ChildNodes
					local trans = transNodeList.ItemOf( 0 )
					if (trans.name == "transform") then
					(					
					posNodeList =trans.ChildNodes
					local pos = posNodeList.ItemOf( 0 )
						if (pos.name == "position") then
						(					
							local attrX = pos.Attributes.ItemOf( "x" )
							local attrY = pos.Attributes.ItemOf( "y" )
							local attrZ = pos.Attributes.ItemOf( "z" )
							local pos = [(attrX.value as float), (attrY.value as float), (attrZ.value as float)]
						--	print pos
						--	print (attr.value)
						--	print ("parnet name = "+(attrp.value))
							
							-- Move our Dummy Node to the correct position --
							boneNode.pos = pos
							boneNode.boxsize = [0.2,0.2,0.2]	-- scale to a set size for now
							
							
							
							--print (attrP.value)
							parentobj = Getnodebyname (attrP.value) exact:true 
						--	print (parentobj)
							
							
							boneNode.parent = parentobj
						)
					)
					---------------------------------------------------
					
				)

			recurseHierarchy2 elem 
		)
	)
	
	fn ReadXML filename =
	(
		xml = XmlDocument()
		xml.init()
		xml.load( filename)
		
		xmlRoot = xml.document.DocumentElement
		
		print (xmlRoot.name)
		
		local childNodeList = xmlRoot.ChildNodes
		
		-- Get the Root Object
		for nChild = 0 to ( childNodeList.Count - 1 ) do
			(
				local elem = childNodeList.ItemOf( nChild )
				print elem.name
				if ( elem.name ==  "object") then
				(
					local attr = elem.Attributes.ItemOf( "name" )
					--print (attr.value)					
					boneNode = dummy()
					boneNode.name = (attr.value)
					boneNode.boxsize = [0.2,0.2,0.2]
					-- Tag our dummy as a tempalte file
					addcustdata boneNode
					--print "----------------------------------"
					
					recurseHierarchy2 elem 					
				)
				
				if ( elem.name ==  "mesh") then
				(
					local attr = elem.Attributes.ItemOf( "name" )
					local posattr = elem.Attributes.ItemOf( "position" )
					
					print attr.value
					print posAttr.value
					
					local vertlist = #()
					local facelist = #()
					
					local meshelem = elem.ChildNodes
					print (meshelem.count)
					for nChild = 0 to ( meshelem.Count - 1 ) do
						(
						local elemVert = meshelem.ItemOf( nChild )
						if ( elemVert.name ==  "Vertices") then
							(
								vertlist = createMeshArray elemVert
							)
						
						if ( elemVert.name ==  "Faces") then
							(
								facelist = createMeshArray elemVert
							)
						)
					
					buildmesh (attr.value) (posAttr.value) vertlist facelist
					
					
					
					
				)
				
			)
		
		
	)
	
	
--------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------
	

--------------------------------------------------------------------------------------------------------------------------------
--													LAYOUT																
--------------------------------------------------------------------------------------------------------------------------------	
	
	--listbox selElements "Component:" --items:elementList
	
	
	dropdownlist dd_templates "Vehicle Templates" items:#("car","boat","helicopter") across:2 
	button btn_loadTempalte "Load Skeleton" height:40 width:120 pos:[140,12]
	--button btn_saveGroup "Save Template" 	
	ListBox lb_groupBones "Geometry Nodes:" width:120 height:40	 	-- read from XML file
	
	--label lb_filter "Test" pos:[140,60]
	
	groupBox group1 "Filter Display" pos:[136,62] width:128 height:244 
	
	
	
	checkbutton btn_GenVehComponents "Generic Vehicle" width:120 pos:[140,80]
	checkbutton btn_GenVehNodesComponents "Generic Vehicle Nodes" width:120 pos:[140,102]
	checkbutton btn_WheelSuspensionComponents "Wheel / Suspension" width:120 pos:[140,124]
	checkbutton btn_StandardLightsComponents "Standard Lights" width:120 pos:[140,146]
	checkbutton btn_EmergencyLightComponents "Emergency Lights" width:120 pos:[140,168]
	checkbutton btn_breakablesComponents "Additional breakables" width:120 pos:[140,190]
	checkbutton btn_ExtrasComponents "Standard Extras" width:120 pos:[140,212]
	checkbutton btn_BikeComponents "Bike Specific" width:120 pos:[140,234]
	checkbutton btn_HelicopterComponents "Helicopter Specific" width:120 pos:[140,256]
	checkbutton btn_BoatComponents "Boat Specific" width:120 pos:[140,278]
	
	groupBox group2 "Display" pos:[136,380] width:128 height:48 
	
	checkbutton btn_showConnections "Display Connections " width:120 pos:[140,400]
	
	
	groupBox group4 "Apply Shaders" pos:[136,440] width:128 height:50 
	button btn_shaderList "Assign a Shader" width:120 pos:[140,460] 
	

	groupBox group3 "Bones" pos:[136,506] width:128 height:88 	
	
	button btn_addGroup "Add part" width:120 pos:[140,530] 
	button btn_deleteGroup "Delete part" width:120 pos:[140,560] 
	
	
	
	
	

--------------------------------------------------------------------------------------------------------------------------------
--											List Box Functions
--------------------------------------------------------------------------------------------------------------------------------
	fn getFacesFromListBox =
	(
		faceSel = #()		
		for index in selElements.selection do
		(			
			join faceSel (ElementList[index][2])
		)
		faceSel
	)
	
	fn convertNamestoNodes nameList =
	(
		nodeList = #()
		for nName in nameList do
		(
			append nodeList (getNodeByName nName)
		)
		nodeList
	)
	

	
--------------------------------------------------------------------------------------------------------------------------------
--											List Filer Functions
--------------------------------------------------------------------------------------------------------------------------------	
	fn TurnoffCatButtons index =
	(

		if index == 1 then (btn_GenVehComponents.checked = true)
		if index == 2 then (btn_GenVehNodesComponents.checked = true)
		if index == 3 then (btn_WheelSuspensionComponents.checked = true)
		if index == 4 then (btn_StandardLightsComponents.checked = true)
		if index == 5 then (btn_EmergencyLightComponents.checked = true)
		if index == 6 then (btn_breakablesComponents.checked = true)
		if iindex == 7 then (btn_ExtrasComponents.checked = true)
		if index == 8 then (btn_BikeComponents.checked = true)
		if index == 9 then (btn_HelicopterComponents.checked = true)
		if index == 10 then (btn_BoatComponents.checked = true)


	)
	
	fn filterBonesList =
	(
		catogorylist = #()
		
		-- Need to make sure that these numbers match the deinfined arrays at the top of the script
		if btn_GenVehComponents.checked then (append catogorylist 1)
		if btn_GenVehNodesComponents.checked then (append catogorylist 2)
		if btn_WheelSuspensionComponents.checked then (append catogorylist 3)
		if btn_StandardLightsComponents.checked then (append catogorylist 4)
		if btn_EmergencyLightComponents.checked then (append catogorylist 5)
		if btn_breakablesComponents.checked then (append catogorylist 6)
		if btn_ExtrasComponents.checked then (append catogorylist 7)
		if btn_BikeComponents.checked then (append catogorylist 8)
		if btn_HelicopterComponents.checked then (append catogorylist 9)
		if btn_BoatComponents.checked then (append catogorylist 10)
		
		local staticlist =createItemList(getValidBones())
			
		
		local deletelist = #()
		
		--print staticlist
			
		--print "-----------------------------------------"
			
		--print (boneIDs[10][2])
		--print currentlist
		for index in catogorylist do
		(
			--print index
			for eachbone in staticlist do
			(
				--print eachbone
				local result = finditem (boneIDs[index][2]) eachbone
				--print (boneIDs[index][2])
				if result > 0 then
				(
					--print result
					local result = finditem staticlist eachbone					
					append deletelist result
				)
				--print "----------------------------"
			)
			
		)
		local newlist = #()
		for i = 1 to staticlist.count do
		(
			if (finditem deletelist i) == 0 then
			(
				append newlist (staticlist[i])				
				unhide (getnodebyname (staticlist[i]))
			)
			else
			(
				hide (getnodebyname (staticlist[i]))
			)
			
		)
		
		
		
		--print staticlist
		lb_groupBones.items = newlist
	)
	
--------------------------------------------------------------------------------------------------------------------------------
--												EVENT HANDLERS
--------------------------------------------------------------------------------------------------------------------------------
	
	on btn_shaderList pressed do
	(
		-- Load up List Box --
		try (destroyDialog RSAddShaders) catch ()
		try (destroyDialog RsAddBoneNodes) catch ()
		
		currentFloaterPos = [RsVehicleUtils.pos.x+RsVehicleUtils.size.x+12,RsVehicleUtils.pos.y]		

		createDialog RSAddShaders pos:currentFloaterPos width:180 #style_resizing
	)
	
	
	on RsVehicleSel open do
	(
		local templateList=#()
		local templatePath = (scriptspath+"templates\\")
		local xmlfiles = getFiles (templatePath+"*.xml")
		
		for i in xmlfiles do
		(
			append templateList (getFilenameFile i )
		)
		
		dd_templates.items = templateList
		

		local visiblebones = getVisibleTemplateBones()
		for i in visiblebones[2] do
		(
			TurnoffCatButtons i
		)
		
		
		lb_groupBones.items = visiblebones[1]
			
		)
		
	on btn_showConnections changed theState do
	(
		if btn_showConnections.checked then
		(
			registerRedrawViewsCallback drawConnections
			completeRedraw()
		)	
		else
		(
			unRegisterRedrawViewsCallback drawConnections
			completeRedraw()
		)
		
	)
		
	on RsVehicleSel close do
	(
		-- close any ioen dialog windows we have open
		try (destroyDialog RsAddBoneNodes) catch ()
		try (destroyDialog RSAddShaders) catch ()
	)
	
	on lb_groupBones selected nameIndex do
	(
		select (getNodeByName lb_groupBones.items[nameIndex]) 				
	)	
	
	-----------------------------------------------------------------------------
	
	on btn_GenVehComponents changed state  do
	(
		filterBonesList()
	)
	on btn_GenVehNodesComponents changed state  do
	(
		filterBonesList()
	)
	on btn_WheelSuspensionComponents changed state  do
	(
		filterBonesList()
	)
	on btn_StandardLightsComponents changed state  do
	(
		filterBonesList()
	)	
	on btn_EmergencyLightComponents changed state  do
	(
		filterBonesList()
	)
	on btn_breakablesComponents changed state  do
	(
		filterBonesList()
	)
	on btn_ExtrasComponents changed state  do
	(
		filterBonesList()
	)
	on btn_HelicopterComponents changed state  do
	(
		filterBonesList()
	)
	on btn_BoatComponents changed state  do
	(
		filterBonesList()
	)
	
	-----------------------------------------------------------------------------
	
	on btn_loadTempalte pressed do
	(
		-- Clear the current bones in the scene
		--clearSceneBones()
		-- Get the item list to defien the xml to load
		filename = (scriptspath+"templates\\"+dd_templates.selected+".xml")
			
		
		-- Delete onld template Objects
		delete (getTemplateObjs())
		
		templateLayer = LayerManager.getLayerFromName "Template" 
		if templateLayer == undefined then 
		(
			templateLayer = layermanager.newLayerFromName "Template" 
		)
		
		
		
		
		
		-- Clear the current list of body Parts
		bodyparts = #()	
		ReadXML filename
		
		-- Update the Group parts List box
		lb_groupBones.items = createItemList(bodyparts)
		
		
		for eachnode in getTemplateObjs() do 
		(
			templateLayer.addnode eachnode
		)
		

		
		
	)

	
	on btn_addGroup pressed do
	(
		local currentTemplates = dd_templates.items
		appendifunique currentTemplates "custom"
		dd_templates.items = currentTemplates
		dd_templates.selection = dd_templates.items.count
		
		-- Load up List Box --
		try (destroyDialog RsAddBoneNodes) catch ()
		
		currentFloaterPos = [RsVehicleUtils.pos.x+RsVehicleUtils.size.x+12,RsVehicleUtils.pos.y]		


		createDialog RsAddBoneNodes pos:currentFloaterPos width:240 #style_resizing

		
		
	)
	
	on btn_deleteGroup pressed do
	(
		local currentTemplates = dd_templates.items
		appendifunique currentTemplates "custom"
		dd_templates.items = currentTemplates
		dd_templates.selection = dd_templates.items.count
		
		
		nodeToDelete = getnodebyname lb_groupBones.selected
		delete nodeToDelete
		local visiblebones = getVisibleTemplateBones()
		
		
		RsVehicleSel.lb_groupBones.items = visiblebones[1]
		
	)
	

	
	on btn_getElementlist pressed do
	(
		ElementList = #()
		obj = selection[1] 
		-- Need to add here mulipile object to be added
		
		
		if validselection obj then 
		(
			--convertToPoly obj -- HACK
			selElements.items = (getElementList obj)			
			
		)
	)
	
	--on selElements selectionEnd do format "selectionEnd: %\n" selElements.selection
	
	on selElements selectionEnd do -- index do
	(
	
	
		
		selectelement (ElementList[1][1]) (getFacesFromListBox())
		
		--selectelement (ElementList[index][1]) (ElementList[index][2])
		
		if isolatemode == true then
		(
			/*
			
			nFaces = polyop.getNumFaces obj
			FaceSet = #{1..(nFaces)}
			polyop.setHiddenFaces obj FaceSet
			
			obj (ElementList[index])
			
			
			*/
			
		)
		
		
	)
)


rollout RsCustomObjects "Add Custom Objects"
(
	
	listbox lb_customObj ""
	button btn_AddCustObj "Add Custom Object"
	label lbl_name "Template Name" align:#left
	edittext edt_text ""
	button btn_createTemplate "Export Vehicle Template"
	
	
	on btn_AddCustObj pressed do
	(
		objSel = selection
		lbxItems = lb_customObj.items
		for eachObj in objSel do
		(
			--print eachObj
			--print (validselection eachObj )
			if validselection eachObj then
			(				
				appendifunique lbxItems (eachObj.name as string)
			)
		)
		lb_customObj.items = lbxItems
	)
	
	on btn_createTemplate pressed do
	(
		if edt_text.text == "" then messagebox "Please enter a template Name"
			else
		(
		
		
		local meshlist = #()
		
		for eachObj in lb_customObj.items do
		(
			objNode = getnodebyname  eachObj
			append meshlist (collectMeshData objNode)
		)

		exportXML (getvaliddummynodes()) meshlist (edt_text.text)
			
		try (destroyDialog RsCustomObjects) catch ()
		)
		
	)
	
	
	
	
	
)

rollout RsVehicleUtil "Vehicle Utility" 
(
	

	--------------------------------------------------------------------------------------------------------------------------------
	--------------------------------------------------------------------------------------------------------------------------------
	
	button btn_exportToXML "Create new template" 
	
	
	-----------------------------------------------------
	

	
	
	
	on btn_exportToXML pressed do
	(
		try (destroyDialog RsCustomObjects) catch ()
		createDialog RsCustomObjects --style:#(#style_toolwindow)
		
		
		--meshlist = #()
		--exportXML (getvaliddummynodes()) meshlist
	)

	
)

try 
(
	CloseRolloutFloater RsVehicleUtils
	
)
catch()

RsVehicleUtils = newRolloutFloater ("Rockstar Vehicle Utils") 280 900 50 126

addRollout RsVehicleSel RsVehicleUtils rolledup:false
addRollout RsValidateScene RsVehicleUtils rolledup:false
addRollout RsHideCategory RsVehicleUtils rolledup:false
addRollout RsVehicleUtil RsVehicleUtils rolledup:false









