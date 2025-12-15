--
-- File:: pipeline/util/selector.ms
-- Description:: Object Selector Mk2
-- 
-- Author:: David Muir <david.muir@rockstarnorth.com>
-- Date:: 10 July 2007
--

-- Greg Smith
-- Rockstar North
-- 25/5/2004

-- a whole lot of stuff for selecting objects based on specific attributes such as by
-- txd, collision group etc.

filein "pipeline/util/UtilityFunc.ms"
filein "pipeline/util/IdeUtils.ms"
filein "rockstar\\util\\material.ms"
filein "pipeline\util\string.ms"
filein "rockstar\util\lod.ms"

-- Rs Asset Size utilites
filein "Rockstar\\util\\assetsizes.ms"
filein "rockstar\\util\\collutil.ms"

GtaSelectaSelectedOnly = false

fn GtaGetEverything setToAdd parent = (

	if parent == undefined then (
		return 0
	)

	for childobj in parent.children do (
		append setToAdd childobj
		GtaGetEverything setToAdd childobj
	)
)

fn GtaGetConsideredSet setToAdd = (
	if GtaSelectaSelectedOnly == false then (
		GtaGetEverything setToAdd rootnode
	) else (
		for selobj in selection do (
			append setToAdd selobj
		)
	)
)

fn AppendToValueString fieldname appendtext = (

	idxObjectField = GetAttrIndex "Gta Object" fieldname
	idxAnimHierField = GetAttrIndex "GtaAnimHierarchy" fieldname

	for obj in selection do (
		idxField = -1

		if GetAttrClass obj == "Gta Object" then (
			idxField = idxObjectField
		)

		if GetAttrClass obj == "GtaAnimHierarchy" then (
			idxField = idxAnimHierField
		)
		
		if idxField != -1 then (
			fieldString =  GetAttr obj idxField
		
			fieldString = fieldString + appendtext
			
			if fieldString.count < 30 then (
				SetAttr obj idxField fieldString
			)
		)

	)
)

fn SelectByFieldValueString fieldname fieldvalue = (

	if fieldvalue == undefined then (
		return 0
	)

	selset = #()

	idxObjectField = GetAttrIndex "Gta Object" fieldname
	idxAnimHierField = GetAttrIndex "GtaAnimHierarchy" fieldname

	considerSet = #()
	GtaGetConsideredSet considerSet

	for obj in considerSet do (
		idxField = -1

		if classof obj == XRefObject then (
			continue
		)

		if GetAttrClass obj == "Gta Object" then (
			idxField = idxObjectField
		)

		if GetAttrClass obj == "GtaAnimHierarchy" then (
			idxField = idxAnimHierField
		)
		
		if idxField != -1 then (
			fieldString =  GTAlowercase(GetAttr obj idxField)
		
			if fieldString == fieldvalue then (
				append selset obj
			)
		)
	)
	
	clearselection()
	select selset
)

fn SelectByFieldValueNumber fieldname fieldvalue = (

	if fieldvalue == undefined then (
		return 0
	)

	selset = #()

	idxObjectField = GetAttrIndex "Gta Object" fieldname
	idxAnimHierField = GetAttrIndex "GtaAnimHierarchy" fieldname

	considerSet = #()
	GtaGetConsideredSet considerSet

	for obj in considerSet do (
		idxField = -1

		if GetAttrClass obj == "Gta Object" then (
			idxField = idxObjectField
		)

		if GetAttrClass obj == "GtaAnimHierarchy" then (
			idxField = idxAnimHierField
		)
		
		if idxField != -1 then (
			fieldCompare = GetAttr obj idxField
		
			if fieldCompare == fieldvalue then (
				append selset obj
			)
		)
	)
	
	clearselection()
	select selset
)

fn CreateAreaCodeList areacodelist = (
	append areacodelist "Main map"
	
	for i = 1 to 12 do (
		append areacodelist ("Interior" + (i as string))
	)
	
	append areacodelist "Always Drawn"
	
	for i = 13 to 17 do (
		append areacodelist ("Interior" + (i as string))
	)
)

fn GtaGetAllCollAttributes collAttrList = (
	
	attFileName = "x:\\tools_release\\gta_bin\\gta3.att"
	attFile = openfile attFileName mode:"r"
	
	if attFile == undefined then (
		return 0
	)
	
	attLine = readLine attFile
	found = false
	
	while(eof attFile == false) do (
				
		if findstring attLine "intspin 169 0 15" != undefined then (
			found = true
			exit
		)
		
		attLine = readLine attFile 	
	)
	
	if found == true then (
		
		attLine = readLine attFile 	
				
		speachIndex = findstring attLine "\""
		attLine = substring attLine (speachIndex + 1) (attLine.count - speachIndex - 1)
		surfaceTokens = filterstring attLine ","
		
		for surfaceTok in surfaceTokens do (		
			append collAttrList surfaceTok
		)
	)

	close attFile
)

allIPLGroups = #()
allTXDGroups = #()
allCollGroups = #()
allAreaCodes = #()
allCollAttr = #()
allInternalRefdObjs = #()

GtaAddUniqueNames allIPLGroups "IPL Group"
GetTxdList allTXDGroups
GtaAddUniqueNames allCollGroups "Collision Group"
CreateAreaCodeList allAreaCodes
GtaGetAllCollAttributes allCollAttr

fn ColourByFieldValueString fieldname groups = (
	colourlist = #((color 255 255 255),(color 255 0 0),(color 255 0 255),(color 0 0 255),(color 255 255 0),(color 0 255 255),(color 0 255 0))
	
	idxObjectField = GetAttrIndex "Gta Object" fieldname
	idxAnimHierField = GetAttrIndex "GtaAnimHierarchy" fieldname
		
	for obj in $objects do (
		
		idxField = -1

		if GetAttrClass obj == "Gta Object" then (
			idxField = idxObjectField
		)

		if GetAttrClass obj == "GtaAnimHierarchy" then (
			idxField = idxAnimHierField
		)
				
		if idxField != -1 then (
		
			alreadyAdded = false
			fieldString =  GTAlowercase(GetAttr obj idxField)
		
			for i = 1 to groups.count do (
			
				selItem = groups[i]
				
				if fieldString == selItem then (
				
					rounded = mod (i - 1) colourlist.count
					division = abs((i - 1) / colourlist.count)
				
					subtraction = (10 * division)
					subtraction = mod subtraction 255
					subtraction = subtraction / 255.0
				
					obj.wirecolor = (1 - subtraction) * colourlist[rounded + 1]
				)
			)
		)		
	)	
)

fn ColourByFieldValueNumber fieldname groups = (
	colourlist = #((color 255 255 255),(color 255 0 0),(color 0 255 0),(color 0 0 255),(color 255 255 0),(color 0 255 255),(color 255 0 255))
	
	idxObjectField = GetAttrIndex "Gta Object" fieldname
	idxAnimHierField = GetAttrIndex "GtaAnimHierarchy" fieldname
	
	for obj in $objects do (
		
		idxField = -1

		if GetAttrClass obj == "Gta Object" then (
			idxField = idxObjectField
		)

		if GetAttrClass obj == "GtaAnimHierarchy" then (
			idxField = idxAnimHierField
		)
				
		if idxField != -1 then (
		
			alreadyAdded = false
			fieldString =  GetAttr obj idxField
		
			for i = 1 to groups.count do (
			
				selItem = i - 1
				
				if fieldString == selItem then (
				
					rounded = mod (i - 1) colourlist.count
					
					division = abs((i - 1) / colourlist.count)
					subtraction = (10 * division)
					subtraction = mod subtraction 255
					subtraction = subtraction / 255.0
				
					obj.wirecolor = (1 - subtraction) * colourlist[rounded + 1]
				)
			)
		)		
	)	
)

rollout GtaSelectionChooseIPLRoll "IPL Selection"
(
	dropdownlist listIplGroup items:allIPLGroups
	button buttonIplGroup "Select by" offset:[-50,0]
	button buttonColourIplGroup "Colour wire by" offset:[30,-27]
	edittext appendVal "" fieldWidth:50 offset:[-5,0]
	button buttonAppend "Append To Selected" offset:[30,-23]
	button buttonRefresh "Refresh"
	
	fn refresh = (
		allIPLGroups = #()
		GtaAddUniqueNames allIPLGroups "IPL Group"		
		listIplGroup.items = allIPLGroups
	)
	
	on buttonColourIplGroup pressed do (
		ColourByFieldValueString "IPL Group" allIPLGroups
	)
	
	on buttonIplGroup pressed do (
		SelectByFieldValueString "IPL Group" listIplGroup.selected
	)
	
	on buttonAppend pressed do (
		AppendToValueString "IPL Group" appendVal.text
		refresh()
	)
	
	on buttonRefresh pressed do (
		refresh()
	)
)

rollout GtaSelectionChooseTXDRoll "TXD Selection"
(
	dropdownlist listTxdGroup items:allTXDGroups
	button buttonTxdGroup "Select by" offset:[-50,0]
	button buttonColourTxdGroup "Colour wire by" offset:[30,-27]
	edittext appendVal "" fieldWidth:50 offset:[-5,0]
	button buttonAppend "Append To Selected" offset:[30,-23]
	button buttonRefresh "Refresh"
	
	fn refresh = (
		allTXDGroups = #()
		GetTxdList allTXDGroups
		listTxdGroup.items = allTXDGroups
	)
	
	on buttonColourTxdGroup pressed do (
		ColourByFieldValueString "TXD" allTXDGroups
	)	

	on buttonTxdGroup pressed do (
		SelectByFieldValueString "TXD" listTxdGroup.selected
	)
	
	on buttonAppend pressed do (
		AppendToValueString "TXD" appendVal.text
		refresh()
	)
	
	on buttonRefresh pressed do (
		refresh()
	)
)

rollout GtaSelectionChooseCollRoll "Collision Selection"
(
	dropdownlist listCollGroup items:allCollGroups
	button buttonCollGroup "Select by" offset:[-50,0]
	button buttonColourCollGroup "Colour Wire by" offset:[30,-27]
	edittext appendVal "" fieldWidth:50 offset:[-5,0]
	button buttonAppend "Append To Selected" offset:[30,-23]
	button buttonRefresh "Refresh"
	
	fn refresh = (
		allCollGroups = #()
		GtaAddUniqueNames allCollGroups "Collision Group"
		listCollGroup.items = allCollGroups
	)
	
	on buttonColourCollGroup pressed do (
		ColourByFieldValueString "Collision Group" allCollGroups
	)	
	
	on buttonCollGroup pressed do (
		SelectByFieldValueString "Collision Group" listCollGroup.selected
	)
	
	on buttonAppend pressed do (
		AppendToValueString "Collision Group" appendVal.text
		refresh()
	)
	
	on buttonRefresh pressed do (
		refresh()
	)
)

rollout GtaSelectionChooseAreaCodeRoll "Area Code"
(
	dropdownlist listAreaCodes items:allAreaCodes
	button buttonAreaCode "Select by" offset:[-50,0]
	button buttonColourAreaCode "Colour wire by" offset:[30,-27]
	
	on buttonColourAreaCode pressed do (
		ColourByFieldValueNumber "Area Code" allAreaCodes
	)	
	
	on buttonAreaCode pressed do (
		SelectByFieldValueNumber "Area Code" (listAreaCodes.selection - 1)
	)
)

rollout GtaSelectionChooseByLodValue "LOD Value"
(
	spinner minlod "Minimum" range:[0,4000,0]
	spinner maxlod "Maximum" range:[0,4000,4000]
	button buttonLODValue "Select by" offset:[-50,0]
	button buttonColourLODHierarchy "Colour Wire by" offset:[30,-27]
	button buttonSelectNoChildren "Select With No Children"
	button buttonSelectUnlodded "Select Unlodded"
	
	fn colourlodchildren parent level colmultiple = (
	
		parent.wirecolor = (color 255 0 0) + (level * (color 0 colmultiple colmultiple))
		
		childnodes = getLODChildren parent
		
		for child in childnodes do (
			colourlodchildren child (level + 1) colmultiple 
		)
	)
	
	on buttonColourLODHierarchy pressed do (
		for obj in $objects do (
			parentnode = getlodattrparent obj
			childnodes = getLODChildren obj
			
			if parentnode == undefined then (
			
				if childnodes.count == 0 then (
					obj.wirecolor = (color 0 0 255)
				) else (
					
					maxlevels = getMaxLODLevels obj
				
					maxlevels = maxlevels - 1
				
					colmultiple = 255 / maxlevels
				
					colourlodchildren obj 0 colmultiple
				)
			)
		)
	)
	
	on buttonSelectNoChildren pressed do (
		selset = #()
	
		for obj in $objects do (
			childnodes = getLODChildren obj
			
			if childnodes.count == 0 then (
				append selset obj
			)
		)	
		
		select selset
	)
	
	on buttonSelectUnlodded pressed do (
	
		selset = #()
	
		for obj in $objects do (
			childnodes = getLODChildren obj
			
			if childnodes.count == 0 and (getlodattrparent obj == undefined) then (
				append selset obj
			)
		)	
		
		select selset		
	)
	
	on buttonLODValue pressed do (

		selset = #()

		considerSet = #()
		GtaGetConsideredSet considerSet

		for obj in considerSet do (
			
			fieldValue = RsGetObjLodDistance obj

			if fieldValue > minlod.value and fieldValue < maxlod.value then (

				append selset obj
			)
		)

		select selset
	)
)

fn RecGetUseFullMatrix objs objlist = (

	for obj in objs do (

		if getattrclass obj == "Gta Object" then (
		
			if getattr obj (getattrindex "Gta Object" "Use Full Matrix") then (
			
				append objlist obj
			)
		)

		RecGetUseFullMatrix obj.children objlist
	)	
)

rollout GtaSelectionChooseObjectsRoll "Selection"
(
	button buttonSelectEverything "Select All" across:2 align:#right
	checkbox checkIncremental "selected only" align:#left

	spinner spinBoundBox "Bounding Box Size:" range:[0,1000,0]
	button buttonSelectBBLarger "Select Larger" across:2 align:#right
	button buttonSelectBBSmaller "Select Smaller" align:#left
	spinner spinPolyCount "Poly Count:" range:[0,100000,0] scale:1.0 
	button buttonSelectPolyLarger "Select Larger" across:2 align:#right
	button buttonSelectPolySmaller "Select Smaller" align:#left
	
	spinner spinPriority "Priority:" range:[0,3,3] scale:1 type:#integer
	button buttonSelectPriorityLarger "Select >=" across:3 align:#right
	button buttonSelectPrioritySmaller "Select <=" align:#left	
	button buttonSelectPriorityExact "Select Exact" align:#left	
	
	button buttonSelectFromFile "Select From File"
	button buttonSelectRotated "Select Rotated"
	button buttonSelectUseFullMatrix "Select Use Full Matrix"
	
	on buttonSelectUseFullMatrix pressed do (
	
		objsel = #()
		
		RecGetUseFullMatrix $objects objsel
		
		clearselection() 
		select objsel
	)
	
	on buttonSelectRotated pressed do (
	
		objsel = #()
	
		for obj in $objects do (
		
			if getattrclass obj == "Gta Object" then (
			
				if obj.rotation != (quat 0 0 0 1) then (
				
					append objsel obj
				)
			)
		)
		
		clearselection()
		select objsel
	)
	
	on checkIncremental changed newstate do (
		GtaSelectaSelectedOnly = newstate
	)
	
	on buttonSelectEverything pressed do (
		selset = #()
		GtaGetEverything selset rootnode
		select selset
	)
	
	on buttonSelectBBLarger pressed do (
	
		selset = #()
	
		considerSet = #()
		GtaGetConsideredSet considerSet
	
		for obj in considerSet do (
			boundbox = obj.max - obj.min
			boundbox = boundbox / 2.0
			volume = length boundbox
			--volume = boundbox.x * boundbox.y * boundbox.z
			
			if volume > spinBoundBox.value then (
				append selset obj
			)
		)
		
		select selset
	)
	
	on buttonSelectBBSmaller pressed do (
		selset = #()
		
		considerSet = #()
		GtaGetConsideredSet considerSet	
		
		for obj in considerSet do (
			boundbox = obj.max - obj.min
			boundbox = boundbox / 2.0
			volume = length boundbox
			--volume = boundbox.x * boundbox.y * boundbox.z
			
			if volume < spinBoundBox.value then (
				append selset obj
			)
		)
		
		select selset	
	)
	
	on buttonSelectPriorityLarger pressed do (

		idxPriority = GetAttrIndex "Gta Object" "Priority"
	
		selset = #()
	
		considerSet = #()
		GtaGetConsideredSet considerSet
	
		for obj in considerSet do (
		
			if getattrclass obj == "Gta Object" then (
			
				if getattr obj idxPriority >= spinPriority.value then (
				
					append selset obj
				)
			)		
		)
		
		select selset		
	)
	
	on buttonSelectPrioritySmaller pressed do (

		idxPriority = GetAttrIndex "Gta Object" "Priority"
	
		selset = #()
	
		considerSet = #()
		GtaGetConsideredSet considerSet
	
		for obj in considerSet do (
		
			if getattrclass obj == "Gta Object" then (

				if getattr obj idxPriority <= spinPriority.value then (
				
					append selset obj
				)
			)		
		)
		
		select selset	
	)
	
	on buttonSelectPriorityExact pressed do (
	
		idxPriority = GetAttrIndex "Gta Object" "Priority"
	
		selset = #()
	
		considerSet = #()
		GtaGetConsideredSet considerSet
	
		for obj in considerSet do (
		
			if getattrclass obj == "Gta Object" then (

				if getattr obj idxPriority == spinPriority.value then (
				
					append selset obj
				)
			)		
		)
		
		select selset		
	)
	
	on buttonSelectPolyLarger pressed do (
		selset = #()
	
		considerSet = #()
		GtaGetConsideredSet considerSet
	
		for obj in considerSet do (
		
			if classof obj == Editable_mesh then (
				numFaces = getnumfaces obj
			
				if numFaces > spinPolyCount.value then (
					append selset obj
				)
			)		
		)
		
		select selset
	)
	
	on buttonSelectPolySmaller pressed do (
		selset = #()
	
		considerSet = #()
		GtaGetConsideredSet considerSet
	
		for obj in considerSet do (
		
			if classof obj == Editable_mesh then (
				numFaces = getnumfaces obj
			
				if numFaces < spinPolyCount.value then (
					append selset obj
				)
			)		
		)
		
		select selset
	)
	
	on buttonSelectFromFile pressed do (
		file = getopenfilename caption:"list file" types:"Txt (*.txt)|*.txt|"
		
		fileHandle = openfile file
		if fileHandle == undefined then (
			messagebox "Could not open file"
		)
		else
		(
			clearSelection()
			
			sceneNodes = #()
			GtaGetEverything sceneNodes rootnode
			while eof fileHandle == false do (
				currLine = readline fileHandle
				currLineNoSpaces = RsRemoveSpacesFromString currLine
				for obj in sceneNodes do (
					if GTAlowercase(currLineNoSpaces) == GTAlowercase(obj.name) then selectmore obj
				)
			)
			
		)
	)
)

rollout GtaSelectionChooseCollAttrRoll "Collision Attribute"
(
	dropdownlist listCollisionAttr items:allCollAttr
	button buttonCollAttr "Select by"
	
	fn selectChildrenBySurfaceType childList surfType addList = (

		if childList == undefined then (
			return 0
		)
		
		for obj in childList do (
	
			if getattrclass obj == "Gta Collision" then (
			
				objSurfType = getattr obj (getattrindex "Gta Collision" "Coll Type")
			
				if objSurfType == surfType then (
					append addList obj
				)
			)
		
			selectChildrenBySurfaceType obj.children surfType addList 
		)
	)
	
	on buttonCollAttr pressed do (
	
		clearSelection()
	
		if listCollisionAttr.selection == 0 then (
			return 0
		)
	
		selectList = #()
	
		selectChildrenBySurfaceType $objects (listCollisionAttr.items[listCollisionAttr.selection]) selectList
		
		select selectList 
	)
)

rollout GtaSelectionChooseProcAttrRoll "Procedural Attribute"
(
	button btnSelAllWithProc "Select Procedurals"
	button btnSelProceduralFaces "Select Procedural Faces"
	
	fn SearchRec searchlist outlist = (
	
		for obj in searchlist do (
	
			if classof obj == Col_Mesh then (
			
				col2mesh obj
				
				if RsGetDoesObjUseProcedurals obj obj.material then (
				
					append outlist obj
				)
				
				mesh2col obj
			)
	
			SearchRec obj.children outlist
		)
	)
	
	on btnSelProceduralFaces pressed do (
	
		if selection.count != 1 then (
		
			messagebox "please select just one object"
			return false
		)
		
		obj = selection[1]
	
		if classof obj != Col_Mesh then (
		
			messagebox "only works on a collision mesh"
			return false
		)
		
		col2mesh obj
		
		facesout = #()
		RsGetProceduralFaces obj obj.material facesout		
		select obj
		
--		mesh2col obj
		setCommandPanelTaskMode mode:#modify
		subobjectlevel = 4
		setfaceselection obj facesout
	)
	
	on btnSelAllWithProc pressed do (
	
		outlist = #()
	
		SearchRec $objects outlist
		
		select outlist
	)
)

rollout GtaSelectionInternalRefsRoll "Internal Refs"
(
	dropdownlist lstRefdObjects 
	button btnSelRefs "Select Refs"
	button btnRefresh "Populate Refs"
	button btnSelUnused "Select Unused"	
		
	fn PopulateRefdObjList obj = (
		refset = #()
		for kid in obj.children do (
			
			if classof kid == InternalRef then (
				ixRef = ixref_gettarget kid
				if ixRef != undefined then (
					duplicate = false
					for ref in refset do (
						if ixRef.name == ref then (
							duplicate = true
							continue
						)
							
						
					)
					if duplicate == false then append refset ixRef.name
						
				)
			)
			if kid.children.count > 0 then (
				PopulateRefdObjList kid
			)
		)
		return refset
		
	)
	
	fn SelectInternalRefs obj = (
		for kid in obj.children do (
			if classof kid == InternalRef then (
				
				ixRef = ixref_gettarget kid
				print "ixr name"
				print ixRef.name 
				print "sel"
				print lstRefdObjects.selected
				if ixRef.name == lstRefdObjects.selected then (
					selectMore kid
				)
			)
			if kid.children.count > 0 then (
				SelectInternalRefs kid
			)
		)
	)
	
	on btnSelUnused pressed do (
	
		refset = #()
	
		for kid in $objects do (
		
			if classof kid == InternalRef then (
			
				if ixref_gettarget kid == undefined then (
				
					append refset kid
				)
			)
		)
		
		select refset
	)
	
	
	on btnRefresh pressed do (
		
		lstRefdObjects.items = PopulateRefdObjList rootnode
	)
	
	on btnSelRefs pressed do (
		clearSelection()
		SelectInternalRefs rootnode 
	)
	
	

)

-------------------------------------------------------------------------------------------
-- XRefs Rollout
-------------------------------------------------------------------------------------------

-- XRefs List by Volume Rollout (for dialog floater)
rollout GtaSelectionXRefsVolumeRoll "XRefs List by Volume"
(

	-------------------------------------------------------------------------------
	-- Data
	-------------------------------------------------------------------------------
	local						XRefObjs = #()

	-------------------------------------------------------------------------------
	-- User Interface
	-------------------------------------------------------------------------------
	/* ActiveX Version:
	activeXControl 	lvXRefs "MSComctlLib.ListViewCtrl" height:(400-35)
	*/
	dotNetControl lvXRefs "System.Windows.Forms.ListView" height:(400-35) align:#center 
	button					btnSelect "Select" width:100 align:#left across:3
	progressBar			barStatus
	button 					btnClose "Close" width:100 align:#right

	-------------------------------------------------------------------------------
	-- Functions
	-------------------------------------------------------------------------------	
	
	-- Return volume of object (must be a better way of doing this?)
	fn CalcVolume obj = (
		if ( not isIdentity obj.transform.rotationPart ) then
		(
			local rot = obj.transform.rotationPart
			local inv = ( inverse rot )
			rotate obj inv
			local bounds = obj.max - obj.min
			rotate obj rot

			return ( bounds.x * bounds.y * bounds.z )
		)
		else
		(
			local bounds = obj.max - obj.min
			return ( bounds.x * bounds.y * bounds.z )
		)
	)

	-- QSort compare function
	fn compare o1 o2 = (
	
		local vol1 = CalcVolume o1
		local vol2 = CalcVolume o2
		
		case of
		(
		( vol1 > vol2 ): -1
		( vol1 < vol2 ): 1
		default: 0
		)
	
	)

	-------------------------------------------------------------------------------
	-- Event Handlers
	-------------------------------------------------------------------------------

	on btnSelect pressed do
	(
		clearSelection()

		/* ActiveX Version
		for item in lvXRefs.ListItems do
		(
			
			if ( not item.Selected ) then
				continue
		
			selectMore XRefObjs[item.Index]
		)
		*/
		for i = 0 to (lvXRefs.SelectedItems.Count - 1) do
		(
			selectMore lvXRefs.SelectedItems.Item[i].Tag.value
		)
	)

	on btnClose pressed do
	(
		DestroyDialog GtaSelectionXRefsVolumeRoll
	)

	on GtaSelectionXRefsVolumeRoll open do
	(
		lvXRefs.MultiSelect = true
		/* ActiveX Version
		lvXRefs.GridLines = true
		lvXRefs.View = #lvwReport
		lvXRefs.FullRowSelect = true
		*/
		lvXRefs.View = (dotNetClass "System.Windows.Forms.View").Details
		lvXRefs.fullRowSelect = true
		
		-- Set columns
		/* ActiveX Version
		layout_def = #( #( "Volume (m^3)", 100 ), #( "Object Name", 280 ) )
		for i in layout_def do
		(	
			column = lvXRefs.ColumnHeaders.add() 
			column.text = i[1]
		)
		LV_FIRST = 0x1000
		LV_SETCOLUMNWIDTH = (LV_FIRST + 30) 
		for i = 0 to layout_def.count-1 do 
			windows.sendMessage lvXRefs.hwnd LV_SETCOLUMNWIDTH i layout_def[1+i][2]
		*/
		lvXRefs.Columns.add "Volume (m^3)" 100
		lvXRefs.Columns.add "Object Name" 280

	
		with undo "List XRefs by Volume" off
		(
			barStatus.Value = 0
			local nTotal = 2 * $objects.count
			local nObj = 0

			-- Construct list of XRef objects
			for o in $objects do
			(			
				nObj += 1
				barStatus.Value = 100.0 * nObj / nTotal

				if ( XRefObject != classof( o ) ) then
					continue

				append XRefObjs o
			)

			-- Quick sort list
			qsort XRefObjs compare

			-- Adjust nTotal
			nTotal = $objects.count + XRefObjs.count

			-- Populate our ListView
			theRange = #() --array to collect the list items
			for o in XRefObjs do
			(
				nObj += 1
				barStatus.Value = 100.0 * nObj / nTotal

				/* ActiveX Version
				li = lvXRefs.ListItems.Add()
				li.Text = ( CalcVolume o ) as string
				sub_li = li.ListSubItems.Add()
				sub_li.Text = o.name
				*/
				 --First we create a ListViewItem object with the object's name:
				newItem = dotNetObject "System.Windows.Forms.ListViewItem" (  ( CalcVolume o ) as string )
				newItem.tag = dotNetMXSValue o
				--Then we add all the sub-items with the desired string values:
				sub_li = newItem.SubItems.add (o.name)
				append theRange newItem --we add the list item to the array
			)
			lvXRefs.Items.AddRange theRange --when done, we populate the ListView
		)
	)

)

-- XRefs Selection Rollout
rollout GtaSelectionXRefsRoll "XRefs"
(

	-------------------------------------------------------------------------------
	-- User Interface
	-------------------------------------------------------------------------------
	button  btnSelectGT "Select > Volume"
	button  btnSelectLT "Select < Volume"
	spinner spnVolume "Volume (m^3):"
	button  btnListByVolume "List by Volume"
	
	-------------------------------------------------------------------------------
	-- Functions
	-------------------------------------------------------------------------------	

	-- Return volume of object (must be a better way of doing this?)
	fn CalcVolume obj = (
		if ( not isIdentity obj.transform.rotationPart ) then
		(
			local rot = obj.transform.rotationPart
			local inv = ( inverse rot )
			rotate obj inv
			local bounds = obj.max - obj.min
			rotate obj rot

			return ( bounds.x * bounds.y * bounds.z )
		)
		else
		(
			local bounds = obj.max - obj.min
			return ( bounds.x * bounds.y * bounds.z )
		)
	)
	
	-------------------------------------------------------------------------------
	-- Event Handlers
	-------------------------------------------------------------------------------
	
	-- Select XRefs >= volume specified
	on btnSelectGT pressed do
	(
		-- Select none
		clearSelection()
	
		-- Loop through all objects in scene
		for o in $objects do
		(
		
			if ( XRefObject != classof( o ) ) then
				continue
				
			vol = CalcVolume o
			
			if ( vol >= spnVolume.value ) then
			(
				format "Selecting % as volume is %\n" o.name vol
				selectMore o
			)
			
		)
	
	) -- End of btnSelectGT pressed

	-- Select XRefs <= volume specified
	on btnSelectLT pressed do
	(
		-- Select none
		clearSelection()	
	
		-- Loop through all objects in scene
		for o in $objects do
		(
		
			if ( XRefObject != classof( o ) ) then
				continue
				
			vol = CalcVolume o
			if ( vol <= spnVolume.value ) then
			(
				format "Selecting % as volume is %\n" o.name vol
				selectMore o
			)
		
		)
	
	) -- End of btnSelectGT pressed

	--
	on btnListByVolume pressed do
	(
		CreateDialog GtaSelectionXRefsVolumeRoll width:600 height:400 \
												style:#(#style_toolwindow, #style_sysmenu)
	)

)

-------------------------------------------------------------------------------------------
-- Lights Rollout
-------------------------------------------------------------------------------------------

fn RecGetLights rootobj objList = (

	for childobj in rootobj.children do (
		
		if getattrclass childobj == "Gta Light" then (
		
			append objList childobj 
		)
		
		RecGetLights childobj objList
	)
)

rollout GtaSelectionLightsRoll "Lights"
(
	button btnSelectDay "Select Day Lights"
	button btnSelectNight "Select Night Lights"
	button btnSelectShadows "Select Lights With Shadows"
	button btnSelectSun "Select Lights From Sun"
	spinner spnMultiplier "Multiplier" range:[0,1000,0]
	button btnSelectVolume "Select Volume Lights Above Multiplier"
	spinner spnAttenuation "Attenuation" range:[0,1000,0]
	button btnSelectAttenLess "Select With Attenuation <"
	button btnSelectAttenMore "Select With Attenuation >"
	button btnRename "Rename Lights"
	
	on btnSelectDay pressed do (
	
		idxDay = getattrindex "Gta Light" "Day"
		objList = #()
		
		lightList = #()
		RecGetLights rootnode  lightList
	
		for obj in lightList do (
		
			if getattrclass obj == "Gta Light" then (
			
				if getattr obj idxDay == true then (
				
					append objList obj
				)
			)
		)
		
		select objList
	)
	
	on btnSelectNight pressed do (
	
		idxNight = getattrindex "Gta Light" "Night"
		objList = #()
	
		lightList = #()
		RecGetLights rootnode  lightList
	
		for obj in lightList do (
		
			if getattrclass obj == "Gta Light" then (
			
				if getattr obj idxNight == true then (
				
					append objList obj
				)
			)
		)
		
		select objList
	)
	
	on btnSelectShadows pressed do (
	
		idxA = getattrindex "Gta Light" "Cast Static Object Shadow"
		idxB = getattrindex "Gta Light" "Cast Dynamic Object Shadow"
		objList = #()
	
		lightList = #()
		RecGetLights rootnode  lightList
	
		for obj in lightList do (
		
			if getattrclass obj == "Gta Light" then (
			
				if getattr obj idxA == true or getattr obj idxB == true then (
				
					append objList obj
				)
			)
		)
		
		select objList
	)
	
	on btnSelectSun pressed do (
	
		
	)
	
	on btnSelectVolume pressed do (
	
		idxA = getattrindex "Gta Light" "Volume Drawing"
		idxB = getattrindex "Gta Light" "Volume Size"

		objList = #()
	
		lightList = #()
		RecGetLights rootnode  lightList
	
		for obj in lightList do (
		
			if getattrclass obj == "Gta Light" then (
			
				if getattr obj idxA == true and getattr obj idxB > spnMultiplier.value then (
				
					append objList obj
				)
			)
		)
		
		select objList		
	)
	
	on btnSelectAttenLess pressed do (
	
		objList = #()
	
		lightList = #()
		RecGetLights rootnode  lightList
	
		for obj in lightList do (
		
			if hasproperty obj "farattenend" then (
			
				if obj.farattenend < spnAttenuation.value then (
				
					append objList obj	
				)
			)
		)
		
		select objList
	)
	
	on btnSelectAttenMore pressed do (
	
		objList = #()
	
		lightList = #()
		RecGetLights rootnode  lightList
	
		for obj in lightList do (
		
			if hasproperty obj "farattenend" then (
			
				if obj.farattenend > spnAttenuation.value then (
				
					append objList obj	
				)
			)
		)
		
		select objList
	)
	
	on btnRename pressed do (
	
		foundIdx = 0
		idxDay = getattrindex "Gta Light" "Day"
		idxNight = getattrindex "Gta Light" "Night"
		idxA = getattrindex "Gta Light" "Cast Static Object Shadow"
		idxB = getattrindex "Gta Light" "Cast Dynamic Object Shadow"
	
		lightList = #()
		RecGetLights rootnode  lightList
	
		for obj in lightList do (
		
			if getattrclass obj == "Gta Light" then (
			
				objName = "Light" + (foundIdx as string)
				
				if getattr obj idxDay then objName = objName + "_day"
				if getattr obj idxNight then objName = objName + "_night"
				if getattr obj idxA or getattr obj idxB then objName = objName + "_shadow"
				
				obj.name = objName
			)
		)
	)
)

rollout GtaSelectionShaderRoll "Shaders"
(
	-------------------------------------------------------------------------------
	-- UI
	-------------------------------------------------------------------------------
	dropdownlist lstAvailableShaders "Available Shaders:" items:#()
	button btnSelect "Select" width:100
	button btnRefresh "Refresh" width:100

	-------------------------------------------------------------------------------
	-- Event Handlers
	-------------------------------------------------------------------------------
	on GtaSelectionShaderRoll open do
	(
		local mapShaders = RsGetSceneShaderList()
		lstAvailableShaders.items = mapShaders
	)

	on btnSelect pressed do
	(
		local shaderName = lstAvailableShaders.selected
	
		clearSelection()
	
		-- For each object find objects that use selected shader
		for o in $objects do
		(
			if ( Rage_Shader == classof o.material ) then
			(
				local tmpShaderName = ( RstGetShaderName o.material )
				if ( tmpShaderName == shaderName ) then
					selectMore o
			)
			else if ( Multimaterial == classof o.material ) then
			(
				for mat in o.material.materialList do
				(
				
					if ( Rage_Shader == classof mat ) then
					(
						local tmpShaderName = ( RstGetShaderName mat )
						if ( tmpShaderName == shaderName ) then
							selectMore o
					)
				
				) -- End of for each submaterial
			)
			
		) -- End of for each object
	
	) -- End btnSelect pressed

	on btnRefresh pressed do
	(
		local mapShaders = RsGetSceneShaderList()
		lstAvailableShaders.items = mapShaders	
	)
)

rollout GtaSelectionMemoryRoll "Memory"
(
	-------------------------------------------------------------------------------
	-- Data
	-------------------------------------------------------------------------------
	
	-------------------------------------------------------------------------------
	-- UI
	-------------------------------------------------------------------------------
	checkbox chkVisibleOnly 	"Visible Objects Only" checked:false
	checkbox chkXRefsIncl 		"Include XRefs" checked:false
	
	edittext edtMemorySize 		"Memory (KB):"
	button btnSelectMemGTEQ 	"Select Objects >= Mem"
	button btnSelectMemLTEQ 	"Select Objects <= Mem"
	
	edittext edtTXDSize 		"TXD (KB):"
	button btnSelectTxdGTEQ 	"Select Objects >= Txd"
	button btnSelectTxdLTEQ 	"Select Objects <= Txd"
	
	button btnSelectGTEQ 		"Select Objects >= Mem + Txd"
	button btnSelectLTEQ 		"Select Objects <= Mem + Txd"
	
	progressbar barProgress
	
	button btnReloadIDEData 	"Reload IDE Data"
	button btnPrintTxdNames 	"Print TXD of Selected Objects"
	
	-------------------------------------------------------------------------------
	-- Functions
	-------------------------------------------------------------------------------		
	
	-- Get mem size from edit UI controls
	fn getMemSize = (
		
		memSize = 0
		try
		(
			if ( edtMemorySize.text as integer != undefined ) then
				memSize = ( edtMemorySize.text as integer ) * 1024
		)
		catch ()
		
		memSize
	)
	
	-- Get txd sizes from edit UI controls
	fn getTxdSize = (

		txdSize = 0
		try
		(
			if ( edtTXDSize.text as integer != undefined ) then
				txdSize = ( edtTXDSize.text as integer ) * 1024
		)
		catch ()
		
		txdSize
	)
	
	-- PrintErrorList
	fn PrintErrorList errorList = (
		
		for e in errorList do
			print e
	)

	
	-------------------------------------------------------------------------------
	-- Event Handlers
	-------------------------------------------------------------------------------
	
	-------------------------------------------------------------------------------
	-- Drawable
	-------------------------------------------------------------------------------	
	on btnSelectMemGTEQ pressed do
	(
		local memSize = getMemSize()
		if ( undefined == memSize or 0 == memSize ) then
		(
			format "Invalid memory size of %.  Enter a value in the memory edit box.\n" memSize
			return false
		)
		
		idrNameList = #()
		idrSizeList = #()
		idrFileList = #()
		RsAssetDrawableMemSize $objects chkVisibleOnly.checked chkXRefsIncl.checked barProgress &idrNameList &idrSizeList &idrFileList
		
		format "memSize: % kilobytes (% bytes)\n" ( memSize / 1024 ) memSize
		format "--------------------------------------------------------------------------------\n"
		for i = 1 to idrNameList.count do
		(
			format "%: % (% bytes)\n" idrNameList[i] idrFileList[i]	idrSizeList[i]
		)
		format "--------------------------------------------------------------------------------\n"
		
		
		clearSelection()
		for i = 1 to $objects.count do
		(		
			barProgress.value = 100.0 * i / $objects.count
		
			-- Skip this object if its hidden and we are only processing
			-- visible objects
			if ( chkVisibleOnly.checked and $objects[i].isHidden ) then
				continue		
		
			local idrName = undefined
			
			if ( ( XRefObject == classof $objects[i] ) and ( "Gta Object" == GetAttrClass $objects[i] ) and ( chkXRefsIncl.checked ) ) then
			(
				idrName = $objects[i].objectName
				
				idx = findItem idrNameList idrName

				if ( 0 == idx ) then
					format "Error with XRefObject % (IDR: %), name and IDR memory size not found.\n" $objects[i] idrName

				else if ( idrSizeList[idx] >= memSize ) then
				selectMore $objects[i]
			)
			else if ( ( XRefObject != classof $objects[i] ) and "Gta Object" == ( GetAttrClass $objects[i] ) ) then
			(	
				idrName = $objects[i].name
				
				idx = findItem idrNameList idrName

				if ( 0 == idx ) then
					format "Error with object % (IDR: %), name and IDR memory size not found.\n" $objects[i] idrName

				else if ( idrSizeList[idx] >= memSize ) then
					selectMore $objects[i]
			)
		
		)
		format "Number of objects selected: %\n" selection.count
		
	) -- End btnSelectMemGTEQ pressed

	on btnSelectMemLTEQ pressed do
	(
		local memSize = getMemSize()
		if ( undefined == memSize or 0 == memSize ) then
		(
			format "Invalid memory size of %.  Enter a value in the memory edit box.\n" memSize
			return false
		)
		
		idrNameList = #()
		idrSizeList = #()
		idrFileList = #()
		RsAssetDrawableMemSize $objects chkVisibleOnly.checked chkXRefsIncl.checked barProgress &idrNameList &idrSizeList &idrFileList
		
		format "memSize: % kilobytes (% bytes)\n" ( memSize / 1024 ) memSize
		format "--------------------------------------------------------------------------------\n"
		for i = 1 to idrNameList.count do
		(
			format "%: % (% bytes)\n" idrNameList[i] idrFileList[i]	idrSizeList[i]
		)
		format "--------------------------------------------------------------------------------\n"
		
		
		clearSelection()
		for i = 1 to $objects.count do
		(		
			barProgress.value = 100.0 * i / $objects.count
		
			-- Skip this object if its hidden and we are only processing
			-- visible objects
			if ( chkVisibleOnly.checked and $objects[i].isHidden ) then
				continue		
		
			local idrName = undefined
			
			if ( ( XRefObject == classof $objects[i] ) and ( "Gta Object" == GetAttrClass $objects[i] ) and ( chkXRefsIncl.checked ) ) then
			(
				idrName = $objects[i].objectName
				
				idx = findItem idrNameList idrName

				if ( 0 == idx ) then
					format "Error with XRefObject % (IDR: %), name and IDR memory size not found.\n" $objects[i] idrName

				else if ( idrSizeList[idx] <= memSize ) then
					selectMore $objects[i]
			)
			else if ( ( XRefObject != classof $objects[i] ) and "Gta Object" == ( GetAttrClass $objects[i] ) ) then
			(	
				idrName = $objects[i].name
				
				idx = findItem idrNameList idrName

				if ( 0 == idx ) then
					format "Error with object % (IDR: %), name and IDR memory size not found.\n" $objects[i] idrName

				else if ( idrSizeList[idx] <= memSize ) then
					selectMore $objects[i]
			)
		
		)
		format "Number of objects selected: %\n" selection.count
		
	) -- End btnSelectMemLTEQ pressed
	
	
	-------------------------------------------------------------------------------
	-- TXD
	-------------------------------------------------------------------------------
	
	on btnSelectTxdGTEQ pressed do
	(

		local TxdSize = getTxdSize()
		if ( undefined == TxdSize or 0 == TxdSize ) then
		(
			format "Invalid texture size of %.  Enter a value in the memory edit box.\n" memSize
			return false
		)
		
		local txdAttrIndex = GetAttrIndex "Gta Object" "TXD"
		
		txdNameList = #()
		txdSizeList = #()
		txdFileList = #()
		txdErrorList = #()
		RsAssetTXDMemSize $objects chkVisibleOnly.checked chkXRefsIncl.checked barProgress &txdNameList &txdSizeList &txdFileList &txdErrorList
		
		format "txdSize: % kilobytes (% bytes)\n" ( txdSize / 1024 ) txdSize
		format "--------------------------------------------------------------------------------\n"
		for i = 1 to txdNameList.count do
		(
			format "%: % (% bytes)\n" txdNameList[i] txdFileList[i]	txdSizeList[i]
		)
		format "--------------------------------------------------------------------------------\n"
		format "\n"
		format "TXD Collection Error List:\n"
		PrintErrorList txdErrorList
		
		clearSelection()
		for i = 1 to $objects.count do
		(		
			barProgress.value = 100.0 * i / $objects.count
		
			-- Skip this object if its hidden and we are only processing
			-- visible objects
			if ( chkVisibleOnly.checked and $objects[i].isHidden ) then
				continue			
		
			local txdName = undefined
			
			if ( ( XRefObject == classof $objects[i] ) and ( "Gta Object" == GetAttrClass $objects[i] ) and ( chkXRefsIncl.checked ) ) then
			(
				-- Get TXD name attribute, comes from IDE file instead of using GetAttr
				local ideObject = GtaFindIDEObject ideObjectList $objects[i].objectName
				if ( undefined == ideObject or "null" == ideObject.txd ) then
				(
					-- Error caught earlier
					continue
				)
				
				local txdName = ideObject.txd
				
				idx = findItem txdNameList txdName

				if ( 0 == idx ) then
					format "Error with XRefObject % (ITD: %), name and ITD memory size not found.\n" $objects[i] txdName

				else if ( txdSizeList[idx] >= txdSize ) then
				selectMore $objects[i]
			)
			else if ( ( XRefObject != classof $objects[i] ) and "Gta Object" == ( GetAttrClass $objects[i] ) ) then
			(	
				txdName = GetAttr $objects[i] txdAttrIndex
				
				idx = findItem txdNameList txdName

				if ( 0 == idx ) then
					format "Error with object % (ITD: %), name and ITD memory size not found.\n" $objects[i] txdName

				else if ( txdSizeList[idx] >= txdSize ) then
					selectMore $objects[i]
			)
		
		)
		format "Number of objects selected: %\n" selection.count
		
	) -- End btnSelectMemGTEQ pressed

	on btnSelectTxdLTEQ pressed do
	(

		local TxdSize = getTxdSize()
		if ( undefined == TxdSize or 0 == TxdSize ) then
		(
			format "Invalid texture size of %.  Enter a value in the memory edit box.\n" memSize
			return false
		)
		
		local txdAttrIndex = GetAttrIndex "Gta Object" "TXD"
		
		txdNameList = #()
		txdSizeList = #()
		txdFileList = #()
		txdErrorList = #()
		RsAssetTXDMemSize $objects chkVisibleOnly.checked chkXRefsIncl.checked barProgress &txdNameList &txdSizeList &txdFileList &txdErrorList
		
		format "txdSize: % kilobytes (% bytes)\n" ( txdSize / 1024 ) txdSize
		format "--------------------------------------------------------------------------------\n"
		for i = 1 to txdNameList.count do
		(
			format "%: % (% bytes)\n" txdNameList[i] txdFileList[i]	txdSizeList[i]
		)
		format "--------------------------------------------------------------------------------\n"
		format "\n"
		format "TXD Collection Error List:\n"
		PrintErrorList txdErrorList
				
		clearSelection()
		for i = 1 to $objects.count do
		(		
			barProgress.value = 100.0 * i / $objects.count
		
			local txdName = undefined
			
			-- Skip this object if its hidden and we are only processing
			-- visible objects
			if ( chkVisibleOnly.checked and $objects[i].isHidden ) then
				continue	
			
			if ( ( XRefObject == classof $objects[i] ) and ( "Gta Object" == GetAttrClass $objects[i] ) and ( chkXRefsIncl.checked ) ) then
			(
				-- Get TXD name attribute, comes from IDE file instead of using GetAttr
				local ideObject = GtaFindIDEObject ideObjectList $objects[i].objectName
				if ( undefined == ideObject or "null" == ideObject.txd ) then
				(
					-- Error caught earlier
					continue
				)
				
				local txdName = ideObject.txd
				idx = findItem txdNameList txdName

				if ( 0 == idx ) then
					format "Error with XRefObject % (ITD: %), name and ITD memory size not found.\n" $objects[i] txdName

				else if ( txdSizeList[idx] <= txdSize ) then
					selectMore $objects[i]
			)
			else if ( ( XRefObject != classof $objects[i] ) and "Gta Object" == ( GetAttrClass $objects[i] ) ) then
			(	
				txdName = GetAttr $objects[i] txdAttrIndex
				
				idx = findItem txdNameList txdName

				if ( 0 == idx ) then
					format "Error with object % (ITD: %), name and ITD memory size not found.\n" $objects[i] txdName

				else if ( txdSizeList[idx] <= txdSize ) then
					selectMore $objects[i]
			)
		
		)
		format "Number of objects selected: %\n" selection.count
		
	) -- End btnSelectMemLTEQ pressed

	
	-------------------------------------------------------------------------------
	-- Drawable + Txd
	-------------------------------------------------------------------------------
	
	
	on btnSelectGTEQ pressed do
	(
	
		local memSize = getMemSize()
		local txdSize = getTxdSize()
		if ( undefined == memSize or 0 == memSize ) then
		(
			format "Invalid memory size of %.  Enter a value in the memory edit box.\n" memSize
			return false
		)
		if ( undefined == txdSize or 0 == txdSize ) then
		(
			format "Invalid TXD size of %.  Enter a value in the TXD edit box.\n" txdSize
			return false
		)
		
		local txdAttrIndex = GetAttrIndex "Gta Object" "TXD"

		idrNameList = #()
		idrSizeList = #()
		idrFileList = #()
		RsAssetDrawableMemSize $objects chkVisibleOnly.checked chkXRefsIncl.checked barProgress &idrNameList &idrSizeList &idrFileList

		txdNameList = #()
		txdSizeList = #()
		txdFileList = #()
		txdErrorList = #()
		RsAssetTXDMemSize $objects chkVisibleOnly.checked chkXRefsIncl.checked barProgress &txdNameLIst &txdSizeList &txdFileList &txdErrorList

		clearSelection()
		for i = 1 to $objects.count do
		(		
			barProgress.value = 100.0 * i / $objects.count

			-- Skip this object if its hidden and we are only processing
			-- visible objects
			if ( chkVisibleOnly.checked and $objects[i].isHidden ) then
				continue		

			local idrName = undefined
			local txdName = undefined

			if ( ( XRefObject == classof $objects[i] ) and ( "Gta Object" == GetAttrClass $objects[i] ) and ( chkXRefsIncl.checked ) ) then
			(
				-- Get TXD name attribute, comes from IDE file instead of using GetAttr
				local ideObject = GtaFindIDEObject ideObjectList $objects[i].objectName
				if ( undefined == ideObject or "null" == ideObject.txd ) then
				(
					-- Error caught earlier
					continue
				)
					
				idrName = $objects[i].objectName
				txdName = ideObject.txd		
				
				idrIdx = findItem idrNameList idrName
				txdIdx = findItem txdNameList txdName

				-- Check indices are in range
				if ( 0 == idrIdx ) then
					format "Error with XRefObject % (IDR: %), name and IDR memory size not found.\n" $objects[i] idrName
				else if ( 0 == txdIdx ) then
					format "Error with XRefObject % (ITD: %), name and ITD memory size not found.\n" $objects[i] txdName
				
				else if ( ( idrSizeList[idrIdx] + txdSizeList[txdIdx] ) >= ( memSize + txdSize ) ) then
					selectMore $objects[i]			
				
			)
			else if ( ( XRefObject != classof $objects[i] ) and "Gta Object" == ( GetAttrClass $objects[i] ) ) then
			(	
				idrName = $objects[i].name
				txdName = GetAttr $objects[i] txdAttrIndex

				idrIdx = findItem idrNameList idrName
				txdIdx = findItem txdNameList txdName

				-- Check indices are in range
				if ( 0 == idrIdx ) then
					format "Error with object % (IDR: %), name and IDR memory size not found.\n" $objects[i] idrName
				else if ( 0 == txdIdx ) then
					format "Error with object % (ITD: %), name and ITD memory size not found.\n" $objects[i] txdName

				else if ( ( idrSizeList[idrIdx] + txdSizeList[txdIdx] ) >= ( memSize + txdSize ) ) then
					selectMore $objects[i]	
			)

		)
		format "Number of objects selected: %\n" selection.count
	
	)
	
	
	on btnSelectLTEQ pressed do
	(
	
		local memSize = getMemSize()
		local txdSize = getTxdSize()
		if ( undefined == memSize or 0 == memSize ) then
		(
			format "Invalid memory size of %.  Enter a value in the memory edit box.\n" memSize
			return false
		)
		if ( undefined == txdSize or 0 == txdSize ) then
		(
			format "Invalid TXD size of %.  Enter a value in the TXD edit box.\n" txdSize
			return false
		)
		
		local txdAttrIndex = GetAttrIndex "Gta Object" "TXD"

		idrNameList = #()
		idrSizeList = #()
		idrFileList = #()
		RsAssetDrawableMemSize $objects chkVisibleOnly.checked chkXRefsIncl.checked barProgress &idrNameList &idrSizeList &idrFileList

		txdNameList = #()
		txdSizeList = #()
		txdFileList = #()
		txdErrorList = #()
		RsAssetTXDMemSize $objects chkVisibleOnly.checked chkXRefsIncl.checked barProgress &txdNameLIst &txdSizeList &txdFileList &txdErrorList

		clearSelection()
		for i = 1 to $objects.count do
		(		
			barProgress.value = 100.0 * i / $objects.count

			-- Skip this object if its hidden and we are only processing
			-- visible objects
			if ( chkVisibleOnly.checked and $objects[i].isHidden ) then
				continue		

			local idrName = undefined
			local txdName = undefined

			if ( ( XRefObject == classof $objects[i] ) and ( "Gta Object" == GetAttrClass $objects[i] ) and ( chkXRefsIncl.checked ) ) then
			(
				-- Get TXD name attribute, comes from IDE file instead of using GetAttr
				local ideObject = GtaFindIDEObject ideObjectList $objects[i].objectName
				if ( undefined == ideObject or "null" == ideObject.txd ) then
				(
					-- Error caught earlier
					continue
				)
					
				idrName = $objects[i].objectName
				txdName = ideObject.txd

				idrIdx = findItem idrNameList idrName
				txdIdx = findItem txdNameList txdName

				-- Check indices are in range
				if ( 0 == idrIdx ) then
					format "Error with XRefObject % (IDR: %), name and IDR memory size not found.\n" $objects[i] idrName
				else if ( 0 == txdIdx ) then
					format "Error with XRefObject % (ITD: %), name and ITD memory size not found.\n" $objects[i] txdName
				
				else if ( ( idrSizeList[idrIdx] + txdSizeList[txdIdx] ) >= ( memSize + txdSize ) ) then
					selectMore $objects[i]			
				
			)
			else if ( ( XRefObject != classof $objects[i] ) and "Gta Object" == ( GetAttrClass $objects[i] ) ) then
			(	
				idrName = $objects[i].name
				txdName = GetAttr $objects[i] txdAttrIndex

				idrIdx = findItem idrNameList idrName
				txdIdx = findItem txdNameList txdName

				-- Check indices are in range
				if ( 0 == idrIdx ) then
					format "Error with object % (IDR: %), name and IDR memory size not found.\n" $objects[i] idrName
				else if ( 0 == txdIdx ) then
					format "Error with object % (ITD: %), name and ITD memory size not found.\n" $objects[i] txdName

				else if ( ( idrSizeList[idrIdx] + txdSizeList[txdIdx] ) <= ( memSize + txdSize ) ) then
					selectMore $objects[i]	
			)

		)
		format "Number of objects selected: %\n" selection.count	
	
	)	
	
	-- Reload IDE data
	on btnReloadIDEData pressed do
	(
		GtaLoadIDEFiles GTA_MapsRoot &ideFileList &ideObjectList
	)
	
	-------------------------------------------------------------------------------
	-- Debug Tool Event Handlers
	-------------------------------------------------------------------------------
	on btnPrintTxdNames pressed do
	(
		local txdAttrIndex = GetAttrIndex "Gta Object" "TXD"
	
		for i = 1 to selection.count do 
		(
			format "% : TXD %\n" selection[i].name ( GetAttr selection[i] txdAttrIndex )
		)
		
	) -- End btnPrintTxdNames pressed
	
	-- On rollout open event
	on GtaSelectionMemoryRoll open do
	(
		-- IDE data is now loaded when assetsizes.ms is included
	)
)

-- Collision Mesh Selection Utility
rollout GtaSelectionCollMeshRoll "Collision Meshes"
(
	-------------------------------------------------------------------------------
	-- UI
	-------------------------------------------------------------------------------
	button	btnSelectAll	"Select All Collision Meshes" width:200
	
	-------------------------------------------------------------------------------
	-- Event Handlers
	-------------------------------------------------------------------------------	
	on btnSelectAll pressed do
	(
		clearSelection()
		for o in $objects do
		(
			if ( ( Col_Mesh == classof o ) and 
				 ( "Gta Collision" == GetAttrClass o ) ) then
				selectMore o
		)
	)
)

rollout GtaSelectionCollFlagRoll "Collision Flags"
(
	-------------------------------------------------------------------------------
	-- Constants
	-------------------------------------------------------------------------------

	checkbox chkStairs "Stairs"
	checkbox chkNonClimable "Non Climable"
	checkbox chkSeeThrough "See Through"
	checkbox chkShootThrough "Shoot Through"

	checkbox chkWet "Wet" offset:[200,-80]
	checkbox chkPath "Path" offset:[200,0]
	checkbox chkNonCameraCollidable "Non Camera Collidable" offset:[200,0]

	button btnSelectObjects "Select Objects With Flags"  offset:[0,30]
	button btnSelectFaces "Select Faces With All Flags"
	
	-------------------------------------------------------------------------------
	-- Functions
	-------------------------------------------------------------------------------	
	fn RecSelectCollision rootobj objlist flag = (
	
		for obj in rootobj.children do (
		
			if classof obj == Col_Mesh then (
			
				if RsDoesObjectUseFlag obj flag then (
				
					if finditem objlist obj == 0 then append objlist obj
				)
			)
		
			RecSelectCollision obj objlist flag
		)
	)
	
	-------------------------------------------------------------------------------
	-- Events
	-------------------------------------------------------------------------------		
	on btnSelectObjects pressed do (
		
		selectlist = #()
	
		if chkStairs.checked then RecSelectCollision rootnode selectlist 1
		if chkNonClimable.checked then RecSelectCollision rootnode selectlist 2
		if chkSeeThrough.checked then RecSelectCollision rootnode selectlist 4
		if chkShootThrough.checked then RecSelectCollision rootnode selectlist 8		
		if chkWet.checked then RecSelectCollision rootnode selectlist 16
		if chkPath.checked then RecSelectCollision rootnode selectlist 32
		if chkNonCameraCollidable.checked then RecSelectCollision rootnode selectlist 64
		
		clearselection()
		select selectlist
	)
	
	--
	on btnSelectFaces pressed do (

		if selection.count != 1 then (
		
			messagebox "can only be run on one object"
		)
		
		obj = selection[1]
		
		if classof obj != Col_Mesh then (
		
			messagebox "object must be a collision mesh"
		)
		
		if querybox "object will be converted to an editable mesh. carry on?" then (

			flagval = 0
		
			if chkStairs.checked then flagval = flagval + 1
			if chkNonClimable.checked then flagval = flagval + 2
			if chkSeeThrough.checked then flagval = flagval + 4
			if chkShootThrough.checked then flagval = flagval + 8		
			if chkWet.checked then flagval = flagval + 16
			if chkPath.checked then flagval = flagval + 32
			if chkNonCameraCollidable.checked then flagval = flagval + 64
			
			RsSetFacesByFlag obj flagval
		)
	)
)

-- Collision Faces Selection Utility
rollout GtaSelectionCollVolRoll "Collision Faces"
(
	-------------------------------------------------------------------------------
	-- Constants
	-------------------------------------------------------------------------------
	
	local fEPSILON = 0.0001
	
	-------------------------------------------------------------------------------
	-- UI
	-------------------------------------------------------------------------------
	spinner	spnRatio	"Ratio:" range:[0.01, 200.0, 40.0] type:#float
	button	btnGT		"Select Faces >= Ratio" width:200
	button	btnLT		"Select Faces <= Ratio" width:200
	
	-------------------------------------------------------------------------------
	-- Functions
	-------------------------------------------------------------------------------	

	-- 
	-- name: localMatrix
	-- desc: Returns the transformation matrix which will transform a point from 
	-- 		 world into the coordinate system derived from p1-p2 and p1-p3
	--
	fn localMatrix p1 p2 p3 = (
	
		local v1 = normalize (p2 - p1)
		local v3 = normalize (cross v1 (normalize (p3 - p1)))
		local v2 = normalize (cross v3 v1)
		
		return matrix3 v1 v2 v3 p1
	)
	
	--
	-- name: RoundVecZero
	-- desc: Round float vector's components to zero if they are almost zero - as
	--       defined by fEPSILON constant above.
	--
	fn RoundVecZero v = (
		
		local p = v
		
		if ( p.x < fEPSILON ) and ( p.x > -fEPSILON ) then
			p.x = 0.0
		if ( p.y < fEPSILON ) and ( p.y > -fEPSILON ) then
			p.y = 0.0
		if ( p.z < fEPSILON ) and ( p.z > -fEPSILON ) then
			p.z = 0.0
		
		return p
	)

	-------------------------------------------------------------------------------
	-- Events
	-------------------------------------------------------------------------------	
	
	on btnGT pressed do
	(
		clearSelection()
		selObjects = #()
		
		undo "GtaSelecta Select Collision based on >= Ratio" on
		(		
			for o in $objects do
			(

				-- Only process collision meshes
				if ( ( Col_Mesh == classof o ) and 
					 ( "Gta Collision" == GetAttrClass o ) ) then
				(
					col2mesh o
				
					local facesel = #{}
					local numFaces = getNumFaces o
					local selectObj = false
					
					for i = 1 to numFaces do
					(
						local face = getFace o i
						local r = ( getVert o face.x )
						local g = ( getVert o face.y )
						local b = ( getVert o face.z )

						local p3mat = localMatrix r g b
						local p3inv = inverse p3mat
						
						-- Transform points onto a horizontal plane to easily find 
						-- bounds.  Only need to consider x and y from now on.
						local v1 = ( RoundVecZero ( r * p3inv ) )
						local v2 = ( RoundVecZero ( g * p3inv ) )
						local v3 = ( RoundVecZero ( b * p3inv ) )
						
						-- Get bounds
						local minx = amin v1.x v2.x v3.x
						local maxx = amax v1.x v2.x v3.x
						local miny = amin v1.y v2.y v3.y
						local maxy = amax v1.y v2.y v3.y
						local xsize = maxx - minx
						local ysize = maxy - miny
						
						-- Create face selection
						if ( ( xsize / ysize ) >= spnRatio.value ) or
						   ( ( ysize / xsize ) >= spnRatio.value ) then
						(
							facesel[i] = true
							selectObj = true
						)							
					)
					
					-- Set face selection
					setFaceSelection o facesel
					if ( selectObj ) then
						append selObjects o
				)
			
			) -- End of for each object		
		) -- End of Undo context
		
		-- Undo all collision mesh conversions
		max undo
		
		-- Select objects
		selectMore selObjects
		
	) -- End of btnGT pressed
	
	on btnLT pressed do
	(
		clearSelection()
		selObjects = #()
		
		undo "GtaSelecta Select Collision based on <= Ratio" on
		(		
			for o in $objects do
			(

				-- Only process collision meshes
				if ( ( Col_Mesh == classof o ) and 
					 ( "Gta Collision" == GetAttrClass o ) ) then
				(
					col2mesh o
				
					local facesel = #{}
					local numFaces = getNumFaces o
					local selectObj = false
					
					for i = 1 to numFaces do
					(
						local face = getFace o i
						local r = ( getVert o face.x )
						local g = ( getVert o face.y )
						local b = ( getVert o face.z )

						local p3mat = localMatrix r g b
						local p3inv = inverse p3mat
						
						-- Transform points onto a horizontal plane to easily find 
						-- bounds.  Only need to consider x and y from now on.
						local v1 = ( RoundVecZero ( r * p3inv ) )
						local v2 = ( RoundVecZero ( g * p3inv ) )
						local v3 = ( RoundVecZero ( b * p3inv ) )
						
						-- Get bounds
						local minx = amin v1.x v2.x v3.x
						local maxx = amax v1.x v2.x v3.x
						local miny = amin v1.y v2.y v3.y
						local maxy = amax v1.y v2.y v3.y
						local xsize = maxx - minx
						local ysize = maxy - miny
						
						-- Create face selection
						if ( ( xsize / ysize ) <= spnRatio.value ) or
						   ( ( ysize / xsize ) <= spnRatio.value ) then
						(
							facesel[i] = true
							selectObj = true
						)							
					)
					
					-- Set face selection
					setFaceSelection o facesel
					if ( selectObj ) then
						append selObjects o
				)
			
			) -- End of for each object		
		) -- End of Undo context
				
		-- Undo all collision mesh conversions
		max undo
		
		-- Select objects
		selectMore selObjects
		
	) -- End of btnLT pressed
)

-- Collision Volume Selection Utility
rollout GtaSelectionTexMapRoll "Texture Map"
(

	-------------------------------------------------------------------------------
	-- UI
	-------------------------------------------------------------------------------
	edittext		txtTexMap	"Texture Map:" labelOnTop:true
	checkbox		chkExact	"Exact Match"
	button			btnSelect	"Select" width:100
	edittext 		txtInfo		text:"Enter part of the texture map name to find.  The file path nor\n\rextension is searched." readonly:true height:48
	
	-------------------------------------------------------------------------------
	-- Functions
	-------------------------------------------------------------------------------	

	-------------------------------------------------------------------------------
	-- Events
	-------------------------------------------------------------------------------	

	on btnSelect pressed do
	(
	
		clearSelection()
		for o in $objects do
		(
			local texmaplist = #()
			local maxsizelist = #()
			local isbumplist = #()
			
			RsGetTexMapsFromObj o texmaplist maxsizelist isbumplist
			
			for map in texmaplist do
			(
				if ( chkExact.checked ) then
				(
					-- Exact matching
					if ( txtTexMap.text == map ) then
						selectMore o
				)
				else
				(
					-- Non-exact matching
					if ( undefined != findString map txtTexMap.text ) then
						selectMore o
				)
			)
		)
	) -- End of btnSelect pressed
	
)

-- Object Class Type or Attribute Class Selection
rollout GtaSelectionClassRoll "By Class"
(
	-------------------------------------------------------------------------------
	-- UI
	-------------------------------------------------------------------------------
	edittext txtClassName "Class Name:"
	button	btnSelectMax "Select All Max Classes" width:200
	button	btnSelectAttr "Select All Attr Classes" width:200
	
	-------------------------------------------------------------------------------
	-- Event Handlers
	-------------------------------------------------------------------------------	
	on btnSelectMax pressed do
	(
		clearSelection()
		for o in $objects do
		(
			local classname = ( classof o ) as string
			format "Classname: %\n" classname
			if ( 0 == ( stricmp classname txtClassName.text ) ) then
			(
				selectMore o
			)
		)
	)
	
	on btnSelectAttr pressed do
	(
		clearSelection()
		for o in $objects do
		(
			local classname = ( GetAttrClass o )
			format "Classname: %\n" classname
			if ( 0 == ( stricmp classname txtClassName.text ) ) then
			(
				selectMore o
			)
		)		
	)
)

rollout GtaSelectionChooseUtil "Object Selector" 
(
	dotNetControl ax_tabs "system.windows.forms.tabControl"  width:(GtaSelectionChooseUtil.width) height:25 
	subRollout 		theSubRollout height:250
	button 				btnClose "Close" width:100 align:#right

	local rolloutPages = #(
							-- General
							#( GtaSelectionChooseObjectsRoll, GtaSelectionChooseIPLRoll, GtaSelectionChooseAreaCodeRoll, GtaSelectionChooseProcAttrRoll ), 
							-- Memory
							#( GtaSelectionMemoryRoll ),
							-- LOD
							#( GtaSelectionChooseByLodValue ),
							-- Refs
							#( GtaSelectionInternalRefsRoll, GtaSelectionXRefsRoll ),
							-- Materials
							#( GtaSelectionChooseTXDRoll, GtaSelectionShaderRoll, GtaSelectionTexMapRoll ),
							-- Collision
							#( GtaSelectionChooseCollRoll, GtaSelectionChooseCollAttrRoll, GtaSelectionCollMeshRoll, GtaSelectionCollVolRoll,GtaSelectionCollFlagRoll ),
							-- Lights
							#( GtaSelectionLightsRoll ),
							-- Class
							#( GtaSelectionClassRoll )
						   )
	local rolloutCurrentPages = #()

	fn SetPage idx = (
		
		if ( idx <= rolloutPages.count ) then
		(
			
			for roll in rolloutCurrentPages do
			(
				removeSubRollout theSubRollout roll
			)
			rolloutCurrentPages = #()
	
			for roll in rolloutPages[idx] do
			(
				addSubRollout theSubRollout roll
				append rolloutCurrentPages roll
			)
		)
		else
		(
			MessageBox "Internal Error.  Tabs misconfigured.  Contact tools."
		)
	)

	on ax_tabs Click do
	(
		SetPage (ax_tabs.SelectedIndex + 1)
	)

	on GtaSelectionChooseUtil open do
	(
		ax_tabs.tabPages.clear()
		ax_tabs.tabPages.add "General"
		ax_tabs.tabPages.add "Memory"
		ax_tabs.tabPages.add "LOD"
		ax_tabs.tabPages.add "Refs"
		ax_tabs.tabPages.add "Materials"
		ax_tabs.tabPages.add "Collision"
		ax_tabs.tabPages.add "Lights"
		ax_tabs.tabPages.add "By Class"
		
		SetPage 1
	)

	on btnClose pressed do
	(
		destroyDialog GtaSelectionChooseUtil
	)

) -- End rollout


try destroyDialog GtaSelectionChooseUtil catch ( ) 
createDialog GtaSelectionChooseUtil 400 315 style:#( #style_border, #style_titlebar, #style_sysmenu ) escapeEnable:true
addSubRollout GtaSelectionChooseUtil.theSubRollout GtaSelectionChooseObjectsRoll 

-- pipeline/util/selector.ms
