--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- HOLDER FOR DYNAMIC LISTS
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
struct rsta_iln_dynamicList 
(
	name,
	guid,
	group,
	rsRefs = #()
)

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- HOLDER FOR LAYOUTNODE TYPES
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
struct rsta_iln_ntx
(
	node,
	treeview,
	xml
)
g_iln_thisNode =  rsta_iln_ntx()

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- PROP LAYOUT FILES
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
struct rsta_iln_filePaths
(
	------------------------------------------------
	-- LOCALS 
	------------------------------------------------
	interior = #(),
	components = #(),
	dynamicLists = #(),	
	layoutFolder = @"X:\gta5_dlc\mpPacks\mpApartment\assets\interiors\layout\",
	------------------------------------------------
	-- EVENTS 
	------------------------------------------------
	on create do 
	(
		local xml_io = RSTA_xml_IO xmlFile:@"X:\gta5_dlc\mpPacks\mpApartment\assets\interiors\layout\propLayoutFiles.xml"	
		xml_io.load()
		interior = for file in (rsta_xml.getChildren xml_io.root name:"interior/file") collect file.innerText
		components = for file in (rsta_xml.getChildren xml_io.root name:"components/file") collect file.innerText
		dynamicLists = for file in (rsta_xml.getChildren xml_io.root name:"dynamicLists/file") collect file.innerText
	)
)
iln_files = rsta_iln_filePaths()


--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- XML IO MANAGER 
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
struct rsta_iln_xml_io_manager
(
	rsRef = rsta_xml_io(),
	dynamicList = rsta_xml_io(),
	layout = rsta_xml_io(),
	-------------------------------------------------------------------------------------
	fn set_up_layout sync:true edit:true =
	(
		local xmlFilePath  = iln_files.components[1] 
		if (rsta_isInterior()) do xmlFilePath = iln_files.layoutFolder + (substring  maxFileName 1 (maxFileName.count-4)) + ".xml"
			
		-- GRAB IT ON P4
		if (sync) do gRSperforce.sync xmlFilePath
		if (edit) do gRSperforce.edit xmlFilePath
		if (doesFileExist xmlFilePath) then 
		(
			layout.xmlFile = xmlFilePath		
			layout.load()
		)
		else if (rsta_isInterior()) do 
		(			
			layout = RSTA_xml_IO()
			layout.new "interior"
			layout.xmlFile = xmlFilePath
			layout.save()
		)
	),
	-------------------------------------------------------------------------------------
	on create do 
	(
		-- GRAB IT ON P4
		gRSperforce.sync iln_files.components[1]
		gRSperforce.edit iln_files.components[1]
		
		rsRef.xmlFile = iln_files.components[1]
		rsRef.load()
		
		-- DYNAMIC LISTS
		gRSperforce.sync iln_files.dynamicLists[1]
		gRSperforce.edit iln_files.dynamicLists[1]
		
		dynamicList.xmlFile = iln_files.dynamicLists[1]
		dynamicList.load()
		set_up_layout()
	)	
)

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- GENERAL FUNCTIONS
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
struct rsta_iln_general_functions
(
	---------------------------------------------------------------------------------------------------------------------------
	-- SHOW THE FOLDERS IN WINDOWS
	---------------------------------------------------------------------------------------------------------------------------
	fn showFiles type =
	(
		case type of 
		(
			#compactor : shellLaunch "explorer.exe" @"X:\gta5_dlc\mpPacks\mpApartment\build\dev\common\data\"
			#Layout : shellLaunch "explorer.exe" iln_files.layoutFolder
		)
	),
	---------------------------------------------------------------------------------------------------------------------------
	-- GET BIGGEST BOX FROM 2 OBJECTS
	---------------------------------------------------------------------------------------------------------------------------
	fn math_biggest a b arg =
	(	
		for i=1 to 3 do 
		(
			if (arg == #min) then if a[i]<b[i] do b[i] = a[i]
			if (arg == #max) then if a[i]>b[i] do b[i] = a[i]
		)
		return b
	),
	---------------------------------------------------------------
	-- RENAME SELECTION
	---------------------------------------------------------------
	fn rename_selection_A =
	(
		local selectedNode = iln_fn.tree.get_selectedNode()
		if (selectedNode != undefined) do
		(
			iln_fn.tempName = undefined
			iln_fn.tempName_type = iln_fn.tree.get_node_type selectedNode
			iln_fn.set_name()
		)
	),
	----------------------------------------------------------------
	fn rename_selection_B =
	(
		local has_error = true
		case (iln_fn.tree.tv_mode) of
		(
			#dynamicList : has_error = rsta_xml.doesNodeExist iln_fn.io.dynamicList.root "DynamicList" attr:"name" value:iln_fn.tempName recursive:true
			#layoutNode : has_error = rsta_xml.doesNodeExist g_iln_thisNode.xml "Group" attr:"name" value:iln_fn.tempName recursive:true
		)		
		if (has_error) then
		(
			messageBox "Sorry that name is already taken, please choose another."
			iln_fn.tempName = undefined
			iln_fn.set_name()		
		)		
		else -- IS VALID
		(
			local xml_io = iln_fn.io.dynamicList
			if (iln_fn.tree.tv_mode == #layoutNode) do xml_io = iln_fn.io.layout		
			local xmlNode = iln_fn.xml.get_node_by_guid xml_io.root ((iln_fn.tree.get_selectedNode()).tag)
			if (xmlNode != undefined) do
			(
				xmlNode.setAttribute "name" iln_fn.tempName
				xml_io.save saveWarning:false			
				-- RENAME TREEVIEW
				(iln_fn.tree.get_selectedNode()).Text = iln_fn.tempName
			)				
		)	
	),
	
	--==================================================================================================================================================
	--  RSREF FUNCTIONS 
	--==================================================================================================================================================
	---------------------------------------------------------------------------------------------------------------------
	-- REMOVE RSREF 
	----------------------------------------------------------------------------------------------------------------------
	fn remove_rsRef =
	(		
		local delete_node = ::iln_fn.tree.get_selectedNode()
		if (queryBox ("Are you sure you want to delete \"" + delete_node.text + "\" ?")) do
		(
			case iln_fn.tree.tv_mode of
			(
				#dynamicList : 
				(
					local xmlNode = iln_fn.io.dynamicList.root.SelectSingleNode("DynamicList[@guid=\"" + delete_node.parent.tag + "\"]/RsRef[@name=\"" + delete_node.text + "\"]")
					iln_fn.xml.remove_xmlNode iln_fn.io.dynamicList xmlNode
				)					
				#layoutNode : 
				(
					local xmlNode = rOut.g_iln_thisNode.xml.SelectSingleNode("GroupList/DynamicList[@guid=\"" + delete_node.tag + "\"]")	
					iln_fn.xml.remove_xmlNode iln_fn.io.layout xmlNode
				)
			)	
			iln_fn.tree.treeView.Nodes.Remove(delete_node)
		)		
	),
	--==================================================================================================================================================
	--  DYNAMIC LIST FUNCTIONS 
	--==================================================================================================================================================
	---------------------------------------------------------------
	-- ADD  DYNAMIC LIST
	---------------------------------------------------------------
	fn add_dynamciList =
	(
		case iln_fn.tree.tv_mode of
		(
			#dynamicList : 
			(
				local guid = genGUID()					
				iln_fn.xml.add_dynamicList "" guid		
				local treeNode = (::iln_fn.tree.make_treeNode #dynamicList "" tag:guid expand:true)
				iln_fn.tree.treeview.selectedNode = treeNode
				this.rename_selection_A()
			)
		)
	),
	---------------------------------------------------------------
	-- REMOVE DYNAMIC LIST
	---------------------------------------------------------------
	fn remove_dynamicList =
	(
		local delete_node = iln_fn.tree.get_selectedNode()	
		if (queryBox ("Are you sure you want to delete \"" + delete_node.text + "\" ?")) do
		(
			iln_fn.xml.remove_dynamicList delete_node.tag			
			iln_fn.tree.treeView.Nodes.Remove(delete_node)
		)
	),
	---------------------------------------------------------------
	-- ADD SELECTED RSREFS TO DLIST 
	---------------------------------------------------------------
	fn add_selection_to_dynamicList =
	(
		if (selection.count != 0) do 
		(
			local sel_node = iln_fn.tree.get_selectedNode()
			for obj in selection where (classof_array #(Editable_Poly, Editable_Mesh, RSrefObject) obj) do
			(					
				if (iln_fn.xml.add_mesh_to_dynamicList obj sel_node.tag) do	iln_fn.tree.make_treeNode  #rsRef obj.name parent:sel_node				
			)
		)		
	),
	--==================================================================================================================================================
	-- NODE FUNCTIONS 
	--==================================================================================================================================================
	----------------------------------------------------------------------------------------------------------------------
	-- SET THE BOUNDS OF THE LAYOUTNODE FROM THE D LIST
	----------------------------------------------------------------------------------------------------------------------
	fn setBoundsFromDList =
	(
		rsRef_list = iln_fn.xml.get_rsref_xn_list_from_dList iln_fn.tree.treeview.selectedNode.tag
		if (rsRef_list != undefined) do
		(
			local bounds_min = [0,0,0]
			local bounds_max = [0,0,0]
			
			-- LOOP OVER ALL THE RSREFS IN THE LIST AND GET THE MIN AND MAX BOUNDS
			for dl_rsRef_xn in rsRef_list do
			(
				for rsRef_xn in (rsta_xml.getChildren iln_fn.io.rsRef.root name:"File/RsRef" attr:"name" value:(dl_rsRef_xn.getAttribute "name")) do
				(
					local this_bounds_min = rsta_xml.get_point3 (rsRef_xn.selectSingleNode("Bounds/Min"))
					local this_bounds_max = rsta_xml.get_point3 (rsRef_xn.selectSingleNode("Bounds/Max"))
					-- IS IT BIGGER?
					bounds_min = math_biggest bounds_min this_bounds_min #min
					bounds_max = math_biggest bounds_max this_bounds_max #max
				)			
			)
			
			-- SET THE VALUES ON THE NODE
			g_iln_thisNode.Node.bb_min = bounds_min
			g_iln_thisNode.Node.bb_max = bounds_max
			g_iln_thisNode.Node.update_boundingBox()
		)
	),	
	---------------------------------------------------------------------------------------------------------------------------
	-- NEW LAYOUT NODE
	---------------------------------------------------------------------------------------------------------------------------
	fn newLayoutNode =
	(
		local ln = RsInteriorLayoutNode()
		if (selection.count != 0) do 
		(
			ln.pos = selection[1].pos	
			ln.parent = selection[1]
		)			
		select ln
	),
	---------------------------------------------------------------------------------------------------------------------------
	-- SNAP BOUNDS OF LAYOUTNODE
	---------------------------------------------------------------------------------------------------------------------------
	fn node_snap_bounds switch = 
	(
		if selection.count != 0 AND classof selection[1] == RsInteriorLayoutNode do
		(
			local layoutNode = selection[1]
			local size = layoutNode.bb_max+(layoutNode.bb_min/-1)	
			case switch of 
			(
				#snapTop : 
				(		
					local value = layoutNode.rlo_boundingBox.spn_off_z.value = (size.z/2)*-1
					layoutNode.bb_min.z = value - size.z/2
					layoutNode.bb_max.z = value + size.z/2	
					layoutNode.update_boundingBox()
				)
				#snapMiddle : 
				(		
					local value = layoutNode.rlo_boundingBox.spn_off_z.value = 0
					layoutNode.bb_min.z = value - size.z/2
					layoutNode.bb_max.z = value + size.z/2	
					layoutNode.update_boundingBox()
				)
				#snapBottom : 
				(		
					local value = layoutNode.rlo_boundingBox.spn_off_z.value = size.z/2
					layoutNode.bb_min.z = value - size.z/2
					layoutNode.bb_max.z = value + size.z/2	
					layoutNode.update_boundingBox()
				)
			)
		)
	),	
	--==================================================================================================================================================
	-- PREVIEW FUNCTIONS 
	--==================================================================================================================================================
	----------------------------------------------------------------------------------------------------------------------
	-- PREVIEW DYNAMIC LIST 
	----------------------------------------------------------------------------------------------------------------------
	fn preview_dList skip:0 = 
	(
		-- GET PREVIEW NUMBER 
		local rsRef_list_xn =  iln_fn.xml.get_rsref_xn_list_from_dList iln_fn.tree.treeview.selectedNode.tag
		local rsRef_list = for i in rsRef_list_xn collect i.getAttribute "name"
			
		idx = 1
		if (g_iln_thisNode.node.children.count != 0) do
		(
			local find_idx = findItem rsRef_list g_iln_thisNode.node.children[1].objectName
			if find_idx != 0 do
			(
				idx = find_idx + skip
				if idx > rsRef_list.count do idx = 1
				if idx < 1 do idx = rsRef_list.count
			)
		)		
		-- SHOW PREVIEW 
		for c in g_iln_thisNode.node.children do delete c
		local rsRef = rsRefObject objectName:rsRef_list[idx]
		rsRef.parent = g_iln_thisNode.node
		rsRef.rotation = g_iln_thisNode.node.rotation
		rsRef.pos =  g_iln_thisNode.node.pos		 
	),
	----------------------------------------------------------------------------------------------------------------------
	-- PREVIEW GROUP 
	----------------------------------------------------------------------------------------------------------------------
	fn preview_group =
	(
		for c in g_iln_thisNode.node.children do delete c
		local group_xn = g_iln_thisNode.xml.SelectSingleNode("GroupList/Group[@guid=\"" + (iln_fn.tree.get_selectedNode()).tag + "\"]")
		if (group_xn != undefined) do
		(
			for rsRef_xn in rsta_xml.getChildren group_xn name:"RsRef" do
			(				
				local rsRef = rsRefObject objectName:(rsRef_xn.getAttribute "name") 
				rsRef.parent = g_iln_thisNode.node

				-- NODE ROTATION 
				local node_rtm = g_iln_thisNode.node.transform.rotation as matrix3
				local node_ttm = transMatrix  g_iln_thisNode.node.pos 
				local prop_rtm = point3ToQuat (rsta_xml.get_point3 (rsRef_xn.selectSingleNode("Rotation"))) as matrix3
				local prop_ttm = transMatrix (rsta_xml.get_point3 (rsRef_xn.selectSingleNode("Translation")))
				
				rsRef.transform = prop_ttm * prop_rtm * node_rtm * node_ttm  
			)
		)
	),
	
	--==================================================================================================================================================
	-- GROUP FUNCTIONS 
	--==================================================================================================================================================
	---------------------------------------------------------------
	-- ADD GROUP
	---------------------------------------------------------------
	fn add_group =
	(
		case iln_fn.tree.tv_mode of
		(
			#dynamicList:
			(
				local treeNode = (iln_fn.tree.make_treeNode #group "" expand:true)
				iln_fn.tree.treeview.selectedNode = treeNode
				this.rename_selection_A()
			)
			#layoutNode : 
			(
				local guid = genGUID()					
				iln_fn.xml.add_group "" guid 	
				local treeNode = (::iln_fn.tree.make_treeNode #group "" parent:(iln_fn.tree.get_selectedNode()) tag:guid expand:true)
				iln_fn.tree.treeview.selectedNode = treeNode
				this.rename_selection_A()
			)
		)
	),
	----------------------------------------------------------------------------------------------------------------------
	-- REMOVE GROUP 
	----------------------------------------------------------------------------------------------------------------------
	fn remove_group =
	(		
		local delete_node = iln_fn.tree.get_selectedNode()
		if (queryBox ("Are you sure you want to delete \"" + delete_node.text + "\" ?")) do
		(
			case (iln_fn.tree.tv_mode) of
			(					
				#layoutNode : 
				(
					xmlNode = g_iln_thisNode.xml.SelectSingleNode("GroupList/Group[@guid=\"" + delete_node.tag + "\"]")	
					iln_fn.xml.remove_xmlNode iln_fn.io.layout xmlNode
				)
			)	
			iln_fn.tree.treeview.Nodes.Remove(delete_node)
		)	
	),
	---------------------------------------------------------------
	-- ADD SELECTON AS GROUP 
	---------------------------------------------------------------
	fn add_selection_as_group =
	(
		local rsRefs = for rsRef in selection where classof rsRef == RSrefObject collect rsRef
		if (rsRefs.count != 0) do
		(
			local guid = genGUID()					
			local group_xn = iln_fn.xml.add_group "" guid 	
			local treeNode = (::iln_fn.tree.make_treeNode #group "" parent:(iln_fn.tree.get_selectedNode()) tag:guid expand:true)
			iln_fn.tree.treeview.selectedNode = treeNode			
			for rsRef in rsRefs do
			(
				iln_fn.xml.add_rsRef rsRef group_xn 
				iln_fn.tree.make_treeNode  #rsRef rsRef.objectName parent:treeNode tag:""
			)	
			this.rename_selection_A()
		)
	),
	---------------------------------------------------------------
	-- REPLACE GROUP WITH SELECTION
	---------------------------------------------------------------
	fn replace_group_with_selection = 
	(
		local rsRefs = for rsRef in selection where classof rsRef == RSrefObject collect rsRef
		if (rsRefs.count != 0) do
		(		
			local groupGuid = (iln_fn.tree.get_selectedNode()).Tag
			local group_xn = g_iln_thisNode.xml.SelectSingleNode("GroupList/Group[@guid=\"" + groupGuid + "\"]")
			-- CLEAR CHILDREN
			for child_xn in rsta_xml.getChildren group_xn do child_xn.ParentNode.RemoveChild(child_xn)
			for i=(iln_fn.tree.get_selectedNode()).Nodes.count-1 to 0 by -1 do (iln_fn.tree.get_selectedNode()).Nodes.Item[i].Remove()

			for rsRef in rsRefs do
			(
				iln_fn.xml.add_rsRef rsRef group_xn 
				iln_fn.tree.make_treeNode  #rsRef rsRef.objectName parent:(iln_fn.tree.get_selectedNode()) tag:""
			)
			
			iln_fn.io.layout.save saveWarning:true 
		)		
	)
)

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- EXPORT FUNCTIONS
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
struct rsta_iln_export_functions
(
	fn export_interior =
	(		
		for milo in helpers where (classof milo == Gta_MILO) do
		(
			Milo_xn = rsta_xml.makeNode "Milo" ::iln_fn.io.layout.root attr:"name" value:milo.name unique:true  

			for mRoom in milo.children where (classof mRoom == GtaMloRoom) do
			(
				mRoom_xn = rsta_xml.makeNode "MloRoom" Milo_xn attr:"name" value:mRoom.name unique:true
				layoutNodeList_xn = rsta_xml.makeNode "LayoutNodeList" mRoom_xn unique:true				
				-- MAKE HOLDING NODE
				layoutHolder_xn = rsta_xml.makeNode "LayoutNodeList" ::iln_fn.io.layout.root unique:true  
				-- MOVE ALL LAYOUT NODES OUT OF STACK					
				for layoutNode_xn in rsta_xml.getChildren layoutNodeList_xn do layoutHolder_xn.AppendChild layoutNode_xn
				-- LOOP ALL THE NODES THAT ARE CHILDREN OF ROOM
				for layoutNode in mRoom.children where classof layoutNode == RsInteriorLayoutNode do
				(	
					local layoutNode_xn = ::iln_fn.xml.get_make_layoutNode_xn layoutNode.guid
					-- PARENT UNDER CORRECT ROOM					
					layoutNodeList_xn.AppendChild layoutNode_xn					
					-- TRANSFORMATIONS 	
					rsta_xml.makeNode_point3 "Translation" (layoutNode.pos - layoutNode.parent.parent.pos) layoutNode_xn
					rsta_xml.makeNode_point3 "Rotation" (quatToPoint3 layoutNode.transform.rotation) layoutNode_xn		
					-- NODE NAME/ATTRIBUTES
					temp_xn = rsta_xml.makeNode "Name" layoutNode_xn unique:true innerText:layoutNode.name
					rsta_xml.makeNode_bool "Purchasable" layoutNode.purchasable layoutNode_xn
					rsta_xml.makeNode_bool "AllowEmpty" layoutNode.allowEmpty layoutNode_xn
					rsta_xml.makeNode_bool "AllowGrandchildren" layoutNode.allowGrandchildren layoutNode_xn				
					--BOUNDS 
					bounds_xn = rsta_xml.makeNode "Bounds" layoutNode_xn unique:true
					rsta_xml.makeNode_point3 "Min" layoutNode.bb_min bounds_xn
					rsta_xml.makeNode_point3 "Max" layoutNode.bb_max bounds_xn						
				)
			)
		)
		::iln_fn.io.layout.save()
		messageBox "Export Complete"
	),
	-------------------------------------------------------------------------------------
	fn is_valid obj =
	(
		if (classOf_Array #(Editable_Poly, Editable_Mesh) obj) do
		(
			if not(readAttribute obj "Dont Export" "") do return true
		)
		return false
	),
	-------------------------------------------------------------------------------------
	fn export_props =
	(
		-- GET THE LIST OF OBJECTS TO EXPORT -------------------------
		validObjs = for obj in geometry where (is_valid obj) collect obj
		file_xn = rsta_xml.makeNode "File" ::iln_fn.io.layout.root attr:"name" value:maxfilename unique:true 
		-- LOOP THOUGH THEM ------------------------------------------------------
		for obj in validObjs do
		(
			format "XML Export >> %\n" obj.name	
			rsRef_xn = rsta_xml.makeNode "RsRef" file_xn attr:"name" value:obj.name unique:true 
			-- TRANSFORMATIONS
			rsta_xml.makeNode_point3 "Translation" [0,0,0] rsRef_xn
			rsta_xml.makeNode_point3 "Rotation" [0,0,0]	rsRef_xn			
			-- BOUNDS 
			local bounds_xn = rsta_xml.makeNode "Bounds" rsRef_xn unique:true 
			rsta_xml.makeNode_point3 "Min" (obj.min-obj.pivot) bounds_xn
			rsta_xml.makeNode_point3 "Max" (obj.max-obj.pivot) bounds_xn
			-- SHOP DATA
			shopData_xn = rsta_xml.makeNode "ShopData" rsRef_xn unique:true   
			rsta_xml.makeNode "Name" shopData_xn unique:true
			rsta_xml.makeNode "Price" shopData_xn unique:true			
			rsta_xml.makeNode "Description" shopData_xn unique:true  				
			
			-- LAYOUT NODE LIST
			rs_layoutNodeList_xn = rsta_xml.makeNode "LayoutNodeList" rsRef_xn unique:true  
			-- MOVE ALL LAYOUT NODES OUT OF STACK
			layoutHolder_xn = rsta_xml.makeNode "LayoutNodeList" ::iln_fn.io.layout.root unique:true  				
			for layoutNode_xn in rsta_xml.getChildren rs_layoutNodeList_xn do layoutHolder_xn.AppendChild layoutNode_xn
							
			-- RE-SETUP CHILDREN
			for layoutNode in obj.children where classOf layoutNode == RsInteriorLayoutNode do
			(					
				local guid = layoutNode.guid
				local layoutNode_xn = ::iln_fn.io.layout.root.SelectSingleNode ("File/RsRef/LayoutNodeList/LayoutNode[@guid=\"" + guid + "\"]")
				if (layoutNode_xn == undefined) do layoutNode_xn = ::iln_fn.io.layout.root.SelectSingleNode ("LayoutNodeList/LayoutNode[@guid=\"" + guid + "\"]")
				
				-- IF ONE DOESN'T EXIST MAKE ONE
				if (layoutNode_xn == undefined) do 
				(
					local layoutNodeList_xn =  rsta_xml.makeNode "LayoutNodeList" ::iln_fn.io.layout.root unique:true								
					layoutNode_xn = rsta_xml.makeNode "LayoutNode" layoutNodeList_xn attr:"guid" value:guid unique:true
					rsta_xml.makeNode "Name" layoutNode_xn unique:true innerText:layoutNode.name
				)										
				-- PARENT UNDER CORRECT ROOM					
				rs_layoutNodeList_xn.AppendChild layoutNode_xn	
				
				local temp_xn = rsta_xml.makeNode "Name" layoutNode_xn unique:true innerText:layoutNode.name
				
				rsta_xml.makeNode_point3 "Translation" (layoutNode.pos-layoutNode.parent.pos) layoutNode_xn
				rsta_xml.makeNode_point3 "Rotation" (quatToPoint3 layoutNode.rotation) layoutNode_xn
				
				rsta_xml.makeNode_bool "Purchasable" layoutNode.purchasable layoutNode_xn 
				rsta_xml.makeNode_bool "AllowEmpty" layoutNode.allowEmpty layoutNode_xn
				rsta_xml.makeNode_bool "AllowGrandchildren" layoutNode.allowGrandchildren layoutNode_xn				
				--BOUNDS 
				bounds_xn = rsta_xml.makeNode "Bounds" layoutNode_xn unique:true
				rsta_xml.makeNode_point3 "Min" layoutNode.bb_min bounds_xn
				rsta_xml.makeNode_point3 "Max" layoutNode.bb_max bounds_xn

				-- LAYOUT NODE GROUPS
				groups_xn = rsta_xml.makeNode "GroupList" layoutNode_xn unique:true 					
			)	
		)			
		::iln_fn.io.layout.save()
		messageBox "Export Complete"
	),	
	-------------------------------------------------------------------------------------
	fn export =
	(
		if (rsta_isInterior()) then export_interior()
		else export_props()
	)
)

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- XML FUNCTIONS
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
struct rsta_iln_xml_functions
(
	----------------------------------------------------------------------------------------------------------------------
	-- REMOVE XML NODE
	----------------------------------------------------------------------------------------------------------------------
	fn remove_xmlNode xml_io xml_node =
	(	
		if (xml_node != undefined) do
		(
			xml_node.ParentNode.RemoveChild(xml_node)
			xml_io.save saveWarning:false
		)
	),
	---------------------------------------------------------------------------------------------------------------------------
	-- GET RSREF XN LIST FROM DYNAMIC LIST 
	---------------------------------------------------------------------------------------------------------------------------
	fn get_rsref_xn_list_from_dList guid =
	(
		local dList_xn = iln_fn.io.dynamicList.root.SelectSingleNode("DynamicList[@guid=\"" + guid + "\"]")
		if (dList_xn != undefined) do
		(
			return (for rsRef_xn in rsta_xml.getChildren dList_xn name:"RsRef" collect rsRef_xn)			
		)
	),
	----------------------------------------------------------------------------------------------------------------------
	-- SORTING FUNCTION 
	----------------------------------------------------------------------------------------------------------------------
	fn sortByName a b = stricmp a.name b.name,
	----------------------------------------------------------------------------------------------------------------------
	-- GET DLIST ARRAY 
	----------------------------------------------------------------------------------------------------------------------
	fn get_dynamicList_array =
	(		
		dList_array = #()
		for dynamicList_xn in rsta_xml.getChildren ::iln_fn.io.dynamicList.root do
		(
			local dList = rsta_iln_dynamicList()
			dList.name = dynamicList_xn.getAttribute "name"
			dList.guid = dynamicList_xn.getAttribute "guid"
			for rsRef in rsta_xml.getChildren dynamicList_xn do append dList.rsRefs (rsRef.getAttribute "name")	
			sort dList.rsRefs			
			append dList_array dList
		)
		qsort dList_array sortByName
		return dList_array
	),
	----------------------------------------------------------------------------------------------------------------------
	-- ADD MESH  TO DYNAMIC LIST
	----------------------------------------------------------------------------------------------------------------------
	fn add_mesh_to_dynamicList obj guid =
	(
		case (iln_fn.tree.tv_mode) of
		(
			#dynamicList :
			(
				local dList_xmlNode = iln_fn.io.dynamicList.root.SelectSingleNode("DynamicList[@guid=\"" + guid + "\"]")
				if (dList_xmlNode != undefined) do
				(	
					if (rsta_xml.doesNodeExist dList_xmlNode "RsRef" attr:"name" value:obj.name) then
					(
						return false
					)
					else 
					(
						rsta_xml.makeNode "RsRef" dList_xmlNode attr:"name" value:obj.name unique:true					
						iln_fn.io.dynamicList.save saveWarning:false
						return true
					)
				)
				return false
			)
		)
	),
	----------------------------------------------------------------------------------------------------------------------
	-- GET NODE BY GUID
	----------------------------------------------------------------------------------------------------------------------
	fn get_node_by_guid root guid =
	(
		local xmlNode = root.selectSingleNode ("//node()[@guid=\"" + guid + "\"]")
		if xmlNode != undefined do return xmlNode
		for child_xn in rsta_xml.getChildren root do
		(
			xmlNode = get_node_by_guid root guid
			if xmlNode != undefined do return xmlNode 
		)		
		return undefined
	),
	----------------------------------------------------------------------------------------------------------------------
	-- GET LAYOUT XML NODE
	----------------------------------------------------------------------------------------------------------------------
	fn get_make_layoutNode_xn guid =
	(
		-- SEARCH FOR NODE
		local layoutNode_xn = ::iln_fn.io.layout.root.SelectSingleNode ("LayoutNodeList/LayoutNode[@guid=\"" + guid  + "\"]")
		if (layoutNode_xn == undefined) do 
		(
			if (rsta_isInterior()) then 
			(
				layoutNode_xn = ::iln_fn.io.layout.root.SelectSingleNode ("Milo/MloRoom/LayoutNodeList/LayoutNode[@guid=\"" + guid + "\"]")
			)		
			else 
			(
				layoutNode_xn = ::iln_fn.io.layout.root.SelectSingleNode ("File/RsRef/LayoutNodeList/LayoutNode[@guid=\"" + guid + "\"]")
			)
		)
		-- IF YOU CAN'T FIND OUT MAKE NEW ONE
		if (layoutNode_xn == undefined) do 
		(
			local layoutNodeList_xn = rsta_xml.makeNode "LayoutNodeList" ::iln_fn.io.layout.root unique:true
			layoutNode_xn = rsta_xml.makeNode "LayoutNode" layoutNodeList_xn attr:"guid" value:guid  unique:true
			rsta_xml.makeNode "Name" layoutNode_xn unique:true innerText:g_iln_thisNode.node.name
			::iln_fn.io.layout.save saveWarning:false
		)
		----------------------------------------------------------------------
		return layoutNode_xn	
	),
	----------------------------------------------------------------------------------------------------------------------
	-- ADD DYNAMIC LIST TO XML
	----------------------------------------------------------------------------------------------------------------------
	fn add_dynamicList itemName guid =
	(		
		case ::iln_fn.tree.tv_mode of
		(
			#dynamicList :
			(
				local dList_node = rsta_xml.makeNode "DynamicList" iln_fn.io.dynamicList.root 
				dList_node.setAttribute "name" itemName
				dList_node.setAttribute "guid" guid
				iln_fn.io.dynamicList.save saveWarning:false 
			)
			#layoutNode :
			(	
				local groups_xn = rsta_xml.makeNode "GroupList" g_iln_thisNode.xml unique:true
				local dList_xn = rsta_xml.makeNode "DynamicList" groups_xn attr:"guid" value:guid unique:true
				dList_xn.SetAttribute "name" itemName
				iln_fn.io.layout.save saveWarning:false 
				-- TREE VIEW 
				if not(iln_fn.tree.treeMan.doesNodeExist itemName g_iln_thisNode.treeview) do iln_fn.tree.make_treeNode #dynamicList itemName parent:g_iln_thisNode.treeview tag:guid
			)
		)
	),
	----------------------------------------------------------------------------------------------------------------------
	-- REMOVE DYNAMIC LIST  FROM XML
	----------------------------------------------------------------------------------------------------------------------
	fn remove_dynamicList guid =
	(
		case (::iln_fn.tree.tv_mode) of
		(
			#dynamicList : 
			(
				local xmlNode = iln_fn.io.dynamicList.root.SelectSingleNode("DynamicList[@guid=\"" + guid + "\"]")	
				remove_xmlNode iln_fn.io.dynamicList xmlNode
			)					
			#layoutNode : 
			(
				local xmlNode = g_iln_thisNode.xml.SelectSingleNode("GroupList/DynamicList[@guid=\"" + guid + "\"]")	
				remove_xmlNode iln_fn.io.layout xmlNode
			)
		)	
	),
	----------------------------------------------------------------------------------------------------------------------
	-- ADD GROUP  TO XML
	----------------------------------------------------------------------------------------------------------------------
	fn add_group group_name guid  =
	(		
		case (iln_fn.tree.tv_mode) of
		(
			#layoutNode :
			(	
				local groups_xn = rsta_xml.makeNode "GroupList" g_iln_thisNode.xml unique:true
				local group_xn = rsta_xml.makeNode "Group" groups_xn attr:"guid" value:guid unique:true
				group_xn.SetAttribute "name" group_name
				iln_fn.io.layout.save saveWarning:false 
				return group_xn
			)
		)
	),
	----------------------------------------------------------------------------------------------------------------------
	-- ADD RSREF 
	----------------------------------------------------------------------------------------------------------------------
	fn add_rsRef rsRef parent_xn =
	(		
		case iln_fn.tree.tv_mode of
		(		
			#layoutNode :
			(
				rsRef_xn = rsta_xml.makeNode "RsRef" parent_xn attr:"name" value:rsRef.objectName unique:false
				rsta_xml.makeNode_point3 "Translation" (rsRef.pos - g_iln_thisNode.node.pos) rsRef_xn
				rsta_xml.makeNode_point3 "Rotation" (quatToPoint3 (rsRef.rotation - g_iln_thisNode.node.rotation)) rsRef_xn
				return rsRef_xn				
			)
		)
	)
)


--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- TREEVIEW FUNCTIONS
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
struct rsta_iln_treeview_functions
(
	treeMan = RSTA_ui_treeviewManager(),
	treeview = undefined,
	tv_mode = undefined,	
	-------------------------------------------------------------------------------
	-- MENU MAKER 
	-------------------------------------------------------------------------------
	fn makeMenu menuType=
	(	
		local showMenu = true
		case menuType of
		(
			#none : 
			(				
				case tv_mode of 
				(
					#layoutNode : showMenu = false
					#dynamicList :
					(
						rcMenu inl_rightClickMenu 
						(		
							menuItem mi_addNewList "Add New List"		
							--menuItem mi_add_group "Add New Group"							
							on mi_addNewList picked do iln_fn.general.add_dynamciList()
							on mi_add_group picked do iln_fn.general.add_group()

						)						
					)
				)
			)	
			#layoutNode : 
			(
				case tv_mode of 
				(
					#layoutNode :
					(
						rcMenu inl_rightClickMenu 
						(	
							menuItem mi_addNewList "Add Dynamic List To Node"
							menuItem mi_addNewGroup "Add New Group" 
							separator sep1
							menuitem mi_add_selectionAsGroup "Set Selection As New Group" 
							on mi_addNewList picked do iln_fn.make_dList_picker() 
							on mi_addNewGroup picked do iln_fn.general.add_group()				
							on mi_add_selectionAsGroup picked do iln_fn.general.add_selection_as_group()
						)
					)
					#dynamicList : showMenu = false					
				)
			)	
			#dynamicList :
			(
				case tv_mode of 
				(
					#layoutNode :
					(
						rcMenu inl_rightClickMenu 
						(	
							menuItem mi_previewShow "Show Preview"
							menuItem mi_previewNext "Next Preview" 
							menuItem mi_previewPrevious "Previous Preview" 
							separator sep1
							menuItem mi_setBounds "Set Bounds from list"
							separator sep2
							menuItem mi_deleteList "Delete List"				
							on mi_previewShow picked do iln_fn.general.preview_dList()
							on mi_previewNext picked do iln_fn.general.preview_dList skip:1
							on mi_previewPrevious picked do iln_fn.general.preview_dList skip:-1
							on mi_setBounds picked do iln_fn.general.setBoundsFromDList()
							on mi_deleteList picked do iln_fn.general.remove_dynamicList()						
						)
					)
					#dynamicList :
					(
						rcMenu inl_rightClickMenu 
						(	
							menuItem mi_addPropToList "Add Prop To List"
							separator sep1
							menuItem mi_renameList "Rename List"
							separator sep2
							menuItem mi_deleteList "Delete List"					
							on mi_addPropToList picked do iln_fn.general.add_selection_to_dynamicList()
							on mi_renameList picked do iln_fn.general.rename_selection_A()
							on mi_deleteList picked do iln_fn.general.remove_dynamicList()
						)
					)
				)
			)
			#rsRef :
			(
				case tv_mode of 
				(
					#layoutNode : showMenu = false		
					#dynamicList :
					(
						rcMenu inl_rightClickMenu 
						(		
							menuItem mi_removedRsRef "Remove RsRef"						
							on mi_removedRsRef picked do iln_fn.general.remove_rsRef()
						)
					)
				)	
			)
			#group :
			(
				case tv_mode of 
				(
					#layoutNode :
					(
						rcMenu inl_rightClickMenu 
						(	
							menuItem mi_previewGroup "Preview Group" 
							separator sep1
							menuItem mi_replaceGroupContense "Replace Group With Selection"
							separator sep2		
							menuItem mi_renameGroup "Rename Group"	
							separator sep3						
							menuItem mi_removedGroup "Delete Group"								
							on mi_previewGroup picked do iln_fn.general.preview_group()
							on mi_renameGroup picked do iln_fn.general.rename_selection_A()
							on mi_removedGroup picked do iln_fn.general.remove_group()
							on mi_replaceGroupContense picked do iln_fn.general.replace_group_with_selection()
						)
					)
					#dynamicList : showMenu = false		
				)	
			)
			default: showMenu = false
		)		
		if showMenu do popUpMenu inl_rightClickMenu 
	),
	-----------------------------------------------------------------------
	fn get_node_type treeNode =
	(
		if (treeNode == undefined) do return #none
		if (treeNode.imageIndex == 1) do return #layoutNode
		if (treeNode.imageIndex == 2) do return #dynamicList
		if (treeNode.imageIndex == 3) do return #rsRef
		if (treeNode.imageIndex == 4) do return #group
	),
	------------------------------------------------------------------------
	fn get_selectedNode =
	(
		return treeview.SelectedNode
	),
	------------------------------------------------------------------------
	fn make_treeNode type itemName tag:"" parent:undefined expand:true =
	(		
		if (parent == undefined) do parent = this.treeview
		local newNode
		case type of
		(
			#layoutNode : newNode = (this.treeMan.addNode itemName parent tag:tag img:1)
			#dynamicList : newNode = (this.treeMan.addNode itemName parent tag:tag img:2)
			#rsRef : newNode = (this.treeMan.addNode itemName parent tag:tag img:3 unique:false)
			#group : newNode = (this.treeMan.addNode itemName parent tag:tag img:4)			
		)		
		if (expand) AND (newNode.Parent != undefined) do newNode.Parent.Expand()
		return newNode
	),
	------------------------------------------------------------------------
	fn populate_tree switch =
	(			
		case switch of 
		(
			#dynamicList :
			(
				tv_mode = #dynamicList
				treeMan.clear()					
				------------------------------------------------------------------------	
				-- POPULATE FROM DLIST
				for dList in iln_fn.xml.get_dynamicList_array() do 
				(
					dlist_tv = make_treeNode  #dynamicList dList.name tag:dList.guid parent:group_tv
					for rsRef in dList.rsRefs do make_treeNode  #rsRef rsRef parent:dlist_tv expand:false
				) 
-- 				for group_xn in rsta_xml.getChildren iln_fn.io.dynamicList.root name:"Group" do
-- 				(
-- 					local group_tv = make_treeNode #group (group_xn.getAttribute "name")					
-- 					
-- 					-- GET ALL THE LISTS IN THIS GROUP AND SORT THEM 
-- 					local dList_array = #()
-- 					for dynamicList_xn in rsta_xml.getChildren group_xn name:"DynamicList" do
-- 					(
-- 						local dList = rsta_iln_dynamicList()
-- 						dList.name = dynamicList_xn.getAttribute "name"
-- 						dList.guid = dynamicList_xn.getAttribute "guid"
-- 						for rsRef in rsta_xml.getChildren dynamicList_xn do append dList.rsRefs (rsRef.getAttribute "name")	
-- 						sort dList.rsRefs			
-- 						append dList_array dList
-- 					)
-- 					qsort dList_array iln_fn.xml.sortByName
-- 					
-- 					-- POPULATE FROM DLIST
-- 					for dList in dList_array do 
-- 					(
-- 						dlist_tv = make_treeNode  #dynamicList dList.name tag:dList.guid parent:group_tv
-- 						for rsRef in dList.rsRefs do make_treeNode  #rsRef rsRef parent:dlist_tv expand:false
-- 					) 
-- 				)
			)
			#layoutNode :
			(
				if (selection.count != 0 AND classof selection[1] == RsInteriorLayoutNode) then
				(
					tv_mode = #layoutNode
					treeMan.clear()	
					------------------------------------------------------------------------					
					g_iln_thisNode.node = selection[1]
					g_iln_thisNode.treeview = make_treeNode #layoutNode g_iln_thisNode.node.name tag:g_iln_thisNode.node.guid			
					g_iln_thisNode.xml = ::iln_fn.xml.get_make_layoutNode_xn (g_iln_thisNode.node.guid)		
					------------------------------------------------------------------------					
					-- ADD DYNAMIC LISTS
					for dList_xn in rsta_xml.getChildren g_iln_thisNode.xml name:"GroupList/DynamicList" do
					(
						make_treeNode  #dynamicList (dList_xn.getAttribute "name") parent:g_iln_thisNode.treeview tag:(dList_xn.getAttribute "guid")
					)
					-- ADD GROUPS 
					for group_xn in rsta_xml.getChildren g_iln_thisNode.xml name:"GroupList/Group" do
					(
						local group_tn = make_treeNode  #group (group_xn.getAttribute "name")  parent:g_iln_thisNode.treeview tag:(group_xn.getAttribute "guid")
						-- RSREFS
						for rsRef_xn in rsta_xml.getChildren group_xn name:"RsRef" do make_treeNode  #rsRef (rsRef_xn.getAttribute "name") parent:group_tn 
					)
				)
				else messageBox "Please Select a Layout Node"
			)
		)
	),
	------------------------------------------------------------------------
	on create do 
	(
		-- SET ICONS ------------------------------------------------
		local iconDir = theWildWest + "script/3dsMax/UI/icons_treeview/" 
		local iconFileNames = #(iconDir + "icon_error.bmp", iconDir + "icon_pyramid_red.bmp", iconDir + "icon_list.bmp", iconDir + "icon_cube_green.bmp", iconDir + "icon_bracket.bmp")		
		-----------------------------------------------------------------------		
		treeMan.iconFiles = iconFileNames	
	)
)

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- FUNCTION HOLDER
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
struct rsta_iln_function
(
	tempName = undefined,
	tempName_type = undefined,
	hasChanged = false,
	io =  rsta_iln_xml_io_manager(),
	xml = rsta_iln_xml_functions(),
	tree = rsta_iln_treeview_functions(),
	export = rsta_iln_export_functions(),
	general = rsta_iln_general_functions(),
	----------------------------------------------------------------------------------------------------------------------
	-- MAKE NAME SETTER
	----------------------------------------------------------------------------------------------------------------------	
	fn set_name = 
	(
		try(destroyDialog iln_toolkit_name)catch()
		rollout iln_toolkit_name "Set Name..." width:250
		(
			edittext edt_name "Name:" width:235 offset:[-5,0]

			on edt_name entered arg do
			(
				if edt_name.text != "" do
				(
					::iln_fn.tempName =  edt_name.text 
					destroyDialog iln_toolkit_name
					::iln_fn.general.rename_selection_B()									
				)
			)
			
			on iln_toolkit_name open do 
			(
				SetDialogPos iln_toolkit_name ((GetDialogPos  iln_manager_ui) + [0,-60])
				setFocus edt_name
			)
		)
		createDialog iln_toolkit_name style:#(#style_border,#style_toolwindow,#style_sysmenu)
	),
	----------------------------------------------------------------------------------------------------------------------
	-- MAKE DYNAMIC LIST PICKER 
	----------------------------------------------------------------------------------------------------------------------
	fn make_dList_picker =
	(		
		try (destroyDialog  iln_toolkit_dList_picker) catch()
		rollout iln_toolkit_dList_picker "Dynamic List Picker" width:200 
		(
			local dList_array 
			listbox lbx_dList "" width:190 height:10 offset:[-8,0]
			-- EVENTS -----------------------------------
			on iln_toolkit_dList_picker open do
			(
				dList_array = ::iln_fn.xml.get_dynamicList_array()
				lbx_dList.items = for i in dList_array collect i.name
				SetDialogPos iln_toolkit_dList_picker [mouse.pos.x, mouse.pos.y+50] 
			)
			on lbx_dList doubleClicked arg do
			(
				iln_fn.xml.add_dynamicList dList_array[arg].name dList_array[arg].guid 
				destroyDialog  iln_toolkit_dList_picker	
			)
		)
		createDialog iln_toolkit_dList_picker modal:true style:#(#style_titlebar, #style_border, #style_sysmenu,#style_toolwindow)
	)
)

iln_fn = rsta_iln_function()
