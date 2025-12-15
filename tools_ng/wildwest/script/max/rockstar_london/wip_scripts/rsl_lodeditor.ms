--RSL_LODEditor version 1.3
--Andy Davis

--version 1.1
--introduction of tabbed section to distinguish between scene lods and drawable lods

--version 1.2
--ammendment of the original code to account for the variation of scene LOD occurences in interior scenes

--version 1.3
--ammendment to include MILO LOD occurences for interior scenes

----------------------------------------------------------------------------------------------------------------
--HEADER INFO
----------------------------------------------------------------------------------------------------------------

/*
DEVELOPMENT STATUS:

bug.... UpdateTreeList doesn't work if you open a new scene file

FUTURE IMPLEMENTATIONS:
drag and drop for LOD parenting
highlighting for the current tab
change cursor to crosshair when in pick parent mode - setSysCur #select
implement the new ValidateSelection() function into other functions to simplify the code
possible introduction of an UpdateFormHeight() function??
highlight objects that are both scene and drawable lods

MILO integration for interior maps

NOTES:

The main difference between Scene LODs and Drawable LODs with reference to this script is that a Scene LOD can have multiple children
A drawable LOD can only have one child.
This is reflected in the branching loops
The branches are distinguished using the variable, currentMode, which is set to either "scene" or "drawable" by the tabPanel eventHandler, TabClicked
The two LOD systems use similar functions to manage LODs:

Scene LODs			Drawable LODs
getlodattrparent		RsLodDrawable_GetLowerDetailModel
setlodattrparent		RsLodDrawable_SetLowerDetailModel
getLODChildren			RsLodDrawable_GetHigherDetailModel
dellodattr				LodDrawable_Delete

The LOD parenting script error checks the prospective new Scene LOD hierarchy for 3 cases that would result in a bad hierarchy.
There is an extra case for Drawable LODs.
These cases are as follows:

--VALIDATION ALGORITHMS

--Case																						Solution
--CASE 1: parentObject is in selectedObjects										warning message and abort
--CASE 2: parentObject is a child of selectedObjects								orphan the parent
--CASE 3:	parentObject has a grandparent											orphan the parent's parent
--CASE 4:	selectedObjects have grandchildren										orphan the grandchildren
--CASE 5:	parentObject has a parent AND selectedObjects  have children		orphan the parent
--CASE 6:	parentObject has other children resulting in an illegal sibling			orphan the illegal sibling (drawable LOD only)

*/

----------------------------------------------------------------------------------------------------------------
--FILE INs
----------------------------------------------------------------------------------------------------------------
filein "gta\\utils\\gtautilityfunc.ms"
filein "rockstar\\util\\file.ms"
filein "rockstar\\export\\settings.ms"
filein "rockstar\\export\\mapsetup.ms"
filein "pipeline\\util\\drawablelod.ms"

----------------------------------------------------------------------------------------------------------------
--GLOBAL INSTANCE
----------------------------------------------------------------------------------------------------------------

global lodListInstance

----------------------------------------------------------------------------------------------------------------
--MAIN STRUCTURE
----------------------------------------------------------------------------------------------------------------

struct LodListStruct
(
	----------------------------------------------------------------------------------------------------------------
	--VARIABLES
	----------------------------------------------------------------------------------------------------------------
	
	--scene variables
	objectList,							--all gta objects in the scene
	selectedObjects,					--selected objects from the scene
	nodeList,								--the tree list nodes in the order they appear in the tree list
	selectedNodes,					--selected nodes within the tree list
	daddyList,							--tree list nodes at the root of the list
	parentObject,						--buffer for selecting LOD parent
	pickLodParentMode = false,	--flag set to true when picking a LOD parent
	showNonLODObjects = true,	--set to false to show only LOD objects in the tree list
	
	--UI variables
	lodListForm,
	borderHeight = 98,				--don't modify... this is the fixed height of form border elements
	formHeight,
	formWidth = 470,
	lodListTable,
	tabPanel,
	tab1, tab2,
	treeListPanel,
	treeListRowHeight = 19,
	buttonPanel,
	buttonHeight = 20,
	numButtonColumns = 4,
	numRows = 3,
	buttonPanelHeight = 150,
	buttonWidth = (formWidth - 38)/numButtonColumns,
	listPanel,
	parentingPanel,
	attributePanel,
	splayPanel,
	infoPanel,
	infoPanelHeight = 35,
	actionPanel,							--table container used for lod and txd panels
	lodDistanceLabel,				--label to provide info regarding applying lod distances
	lodDistanceInput,				--control used to set new lod values
	txdLabel,
	txdInput,
	MILOHelpForm,
	
	--choose the starting LOD mode as being "scene" or "drawable":
-- 	currentMode = "scene",
	currentMode = "scene",
	
	----------------------------------------------------------------------------------------------------------------
	--PRESETS
	----------------------------------------------------------------------------------------------------------------
	
	DS_Fill = (dotNetClass "System.Windows.Forms.DockStyle").Fill,
	Font_Small = dotNetObject "System.Drawing.Font" "Microsoft sans serif" 7,
	Button_Flat = (dotNetClass "System.Windows.Forms.FlatStyle").Flat,
	CA_Center =  (dotNetClass "System.Drawing.ContentAlignment").MiddleCenter,
	RGB_NeonGreen = (dotNetClass "System.Drawing.Color").FromARGB 204 255 0,
	RGB_MidGrey = (dotNetClass "System.Drawing.Color").fromARGB 153 153 153,
	RGB_LightGrey = (dotNetClass "System.Drawing.Color").fromARGB 204 204 204,
	RGB_OffWhite = (dotNetClass "System.Drawing.Color").fromARGB 232 232 232,
	RGB_Gainsboro = (dotNetClass "System.Drawing.Color").Gainsboro,
	RGB_GhostWhite = (dotNetClass "System.Drawing.Color").GhostWhite,
	RGB_WhiteSmoke = (dotNetClass "System.Drawing.Color").WhiteSmoke,
	RGB_White = (dotNetClass "System.Drawing.Color").White,
	RGB_PaleOrange  = (dotNetClass "System.Drawing.Color").fromARGB 255 245 225,
	RGB_PaleBlue = (dotNetClass "System.Drawing.Color").fromARGB 235 245 255,
	RGB_YellowOrange = (dotNetClass "System.Drawing.Color").fromARGB 255 204 0,
	RGB_Pink = (dotNetClass "System.Drawing.Color").fromARGB 255 216 216,
	RGB_BabyBlue = (dotNetClass "System.Drawing.Color").fromARGB 204 224 255,
	RGB_Green = (dotNetClass "System.Drawing.Color").fromARGB 64 255 64,
	RGB_Red = (dotNetClass "System.Drawing.Color").fromARGB 255 32 32,
	
	----------------------------------------------------------------------------------------------------------------
	--UI FUNCTIONS
	----------------------------------------------------------------------------------------------------------------
	
	fn UpdateObjectList =
	--function updates the objectList array based on valid Gta objects in the scene
	(
		objectList = for this in objects where (getAttrClass this == "Gta Object") and (classOf this != XrefObject) collect this
		MILOObjects =  for this in objects where (getAttrClass this == "Gta MILO") and (classOfThis != XrefObject) collect this
		join objectList MILOObjects
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	fn UpdateSelectedObjects =
	--function updates the selectedObjects array from objects selected in the scene as opposed to objects selected in the nodeList
	(
		selectedObjects = for this in selection where (getAttrClass this == "Gta Object") and (classOf this != XrefObject) collect this
		MILOObjects = for this in selection where (getAttrClass this == "Gta MILO") and (classOf this != XrefObject) collect this
		join selectedObjects MILOObjects
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	fn UpdateSelectedObjectsFromSelectedNodes =
	--function updates the selectedObjects array from nodes selected in the treelist
	(
		selectedObjects = for this in nodeList where (this.Selected == true) and (IsValidNode this.Tag.Value == true) collect this.Tag.Value
		if (selectedObjects.Count > 0) then
		(
			select selectedObjects
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	fn UpdateSelectedNodes =
	--function updates the selectedNodes array from objects selected in the treelist
	(
		selectedNodes = for this in nodeList where (this.Selected == true) and (IsValidNode this.Tag.Value == true) collect this
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	fn DeselectMILOObjects =
	-- function removes MILO objects from selectedNodes and objects
	(
		--remove from nodes
		for this in nodeList where (this.Selected == true) do
		(
			if (getAttrClass this.Tag.Value == "Gta MILO") then
			(
				messagebox ("Removing MILO object " + (this.Tag.Value.name) as string + " from selection")
				this.Selected = false
			)
		)
		
		--remove from scene selection
		buffer = for this in selection where (getattrclass this != "Gta MILO") collect this
		clearSelection()	-- for some weird reason, MILO objects do not deselect unless I clearSelection first
		selection = buffer
	),
	
	fn CheckForMILONodes =
	-- function checks selection for MILO nodes
	(
		nodeFound = false
		UpdateSelectedNodes()
		--check nodes
		if (selectedNodes.Count > 0) then
		(
			for this in selectedNodes do
			(
				if (getAttrClass this.Tag.Value == "Gta MILO") then
				(
					nodeFound = true
				)
			)
		)
		else -- no nodes selected, so check objects
		(
			for this in selection do
			(
				if (getAttrClass this == "Gta MILO") then
				(
					nodeFound = true
				)
			)
		)
		return nodeFound
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	fn UpdateSelectedNodesFromSelection =
	--selects nodes in the treelist based on the selection
	(
		selectedNodes = #()
		for this in nodeList do
		(
			for thisObject in selection do
			(
				if (this.Tag.Value == thisObject) then
				(
					this.Selected = true
					append selectedNodes this
				)
			)
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	--nb: there is no UpdateNodeList function as this operation is carried out in the function, UpdateTreeList()
	
	----------------------------------------------------------------------------------------------------------------
	
	fn ValidateSelection =
	--function checks whether the user has any list nodes selected, and if not, checks for selected scene objects
	(
		UpdateSelectedNodes()
		if (selectedNodes.Count == 0) then
		(
			--no nodes selected so check for objects instead
			UpdateSelectedObjects()
			if (selectedObjects.Count == 0) then
			(
				--no selected objects either
				return false
			)
			else
			(
				--no selected nodes, but selected objects
				UpdateSelectedNodesFromSelection()
				return true
			)
		)
		else
		(
			--we have selected nodes
			UpdateSelectedObjectsFromSelectedNodes()
			return true
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
		
	fn GetBiggestDimension thisObject =
	--function returns the largest dimension of the object passed to it
	-- as used in the splay functions
	(
		if (thisObject != undefined) then
		(
			local xdim = thisObject.max.x - thisObject.min.x
			local ydim = thisObject.max.y - thisObject.min.y
			local zdim = thisObject.max.z - thisObject.min.z
			if (xdim > ydim) then
			(
				if (xdim > zdim) then
				(
					biggestDimension = xdim
				)
				else
				(
					biggestDimension = zdim
				)
			)
			else
			(
				if (ydim > zdim) then
				(
					biggestDimension = ydim
				)
				else
				(
					biggestDimension = zdim
				)
			)
			return biggestDimension
		)
		else
		(
			return undefined
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	fn UpdateInfoPanel =
	--function sets up the info panel at the bottom with the latest information
	(		
		if lodListTable.Controls.Item[2].Name != "infoPanel" then
		(
			lodListTable.Controls.Remove lodListTable.Controls.Item[2]
			lodListInstance.InitInfoPanel()
		)
		
		if (currentMode == "scene") then
		(
			modeText = "Scene LOD Mode"
		)
		else --currentMode == "drawable"
		(
			modeText = "Drawable LOD Mode"
		)
		
		if (showNonLODObjects == false) then
		(
			modeText = modeText + " (non-LODs hidden)"
		)
		
		if (objectList.count > 1) then
		(
			objectPlural = "s"
		)
		else objectPlural = ""
		
		if (selectedObjects.Count > 1) then
		(
			selPlural = "s"
		)
		else selPlural = ""
		
		infoPanel.Text = modeText +  "\n" + (nodeList.Count as string) + " object" + objectPlural + " in list, "
		infoPanel.Text = infoPanel.Text + (selectedObjects.Count as string) + " object" + selPlural + " selected"
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	fn UpdateTreeList =
	--function picks up all the objects in the scene, reads the LOD hierarchy and then places puts the data into the treelist
	--this function is the main function for managing the data in the xtratreelist
	--selected objects highlighted are those whose scene objects are selected
	--objectList updated
	--nodeList updated
	--selectedObjects  updated from their state in the scene
	--selected nodes updated as from the selectedObjects
	(
		UpdateObjectList()
		LODObjectList = #()
		
		--init the daddyList according to the currentMode (scene lod or drawable lod modes)
		if (currentMode == "scene") then
		(
			daddyList = for this in objectList where (getlodattrparent this == undefined) collect this
			--if we are on drawable tab, need different search pattern
			if (showNonLODObjects == false) then
			(
				LODOnly = for this in daddyList where (getLODChildren this).Count > 0 collect this
				daddyList = LODOnly
			)
		)
		else --currentMode == "drawable"
		(
			daddyList = for this in objectList where (RsLodDrawable_GetLowerDetailModel this == undefined) collect this
			if (showNonLODObjects == false) then
			(
				LODOnly = for this in daddyList where (RsLodDrawable_GetHigherDetailModel this != undefined) collect this
				daddyList = LODOnly
			)
		)
		
		nodeList = #()	--clear node array for updated nodes
		treeListPanel.ClearNodes()	--clear the nodes from the tree list, should they exist
		
		--add the root objects
		treeListPanel.BeginUnboundLoad()
		
		for this in daddyList do
		(
			if (getattrclass this == "Gta MILO") then	--no LOD distance or txd values for MILO object
			(
				distanceValue = txdValue = "MILO"
			)
			else
			(
				distanceValue = getattr this (getattrindex "Gta Object" "LOD distance")
				txdValue = getattr this (getattrindex "Gta Object" "TXD")
			)
			gdaddyNode = treeListPanel.AppendNode #(this.name, distanceValue, txdValue) -1		-- value of -1 sets root object
			gdaddyNode.tag = dotNetMXSValue this
			append nodeList gdaddyNode
			
			--init childList according to currentMode
			if (currentMode == "scene") then
			(
				childList = getLODChildren this
				
				if (childList.count > 0) then
				(
					for thisChild in childList do
					(
						if (getattrclass thisChild == "Gta MILO") then
						(
							distanceValue = txdValue = "MILO"
						)
						else
						(
							distanceValue = getattr thisChild (getattrindex "Gta Object" "LOD distance")
							txdValue = getattr thisChild (getattrindex "Gta Object" "TXD")
						)
						daddyNode = treeListPanel.AppendNode #(thisChild.name, distanceValue, txdvalue) gdaddyNode
						daddyNode.tag = dotNetMXSValue thisChild
						append nodeList daddyNode
						gchildList = getLODChildren thisChild						
						if gchildList.count > 0 then
						(
							for thisgchild in gchildlist do
							(
								if (getattrclass thisgchild == "Gta MILO") then
								(
									distanceValue = txdValue = "MILO"
								)
								else
								(
									distanceValue = getattr thisgchild (getattrindex "Gta Object" "LOD distance")
									txdValue = getattr thisgchild (getattrindex "Gta Object" "TXD")
								)
								childNode = treeListPanel.AppendNode #(thisgchild.name, distanceValue, txdvalue) daddyNode
								childNode.tag = dotNetMXSValue thisgchild
								append nodeList childNode
							)
						)
					)
				)
			)
			
			if (currentMode == "drawable") then
			(
				child = RsLodDrawable_GetHigherDetailModel this --we only have one child for Drawable LOD
				--so we don't loop through like we did for Scene Lod
				if (child != undefined) then
				(
					distanceValue = getattr child (getattrindex "Gta Object" "LOD distance")
					txdValue = getattr child (getattrindex "Gta Object" "TXD")
					daddyNode = treeListPanel.AppendNode #(child.name, distanceValue, txdvalue) gdaddyNode
					daddynode.tag = dotNetMXSValue child
					append nodeList daddyNode
					gchild = RsLodDrawable_GetHigherDetailModel child
					if (gchild != undefined) then
					(
						distanceValue = getattr gchild (getattrindex "Gta Object" "LOD distance")
						txdValue = getattr gchild (getattrindex "Gta Object" "TXD")
						childNode = treeListPanel.AppendNode #(gchild.name, distanceValue, txdvalue) daddyNode
						childNode.tag = dotNetMXSValue gchild
						append nodeList childNode
					)
				)
			)				
		)
		
		treeListPanel.EndUnboundLoad()
		
		--when the table inits, one node is incorrectly selected, so need to deselect all the nodes
		for this in nodeList do
		(
			this.Selected = false
			this.Expanded = true
		)
		
		--select all nodes whose scene objects are selected
		UpdateSelectedObjects()
		selectedNodes = #()
		for this in nodeList do
		(
			for thisObject in selectedObjects do
			(
				if this.Tag.Value == thisObject then
				(
					this.Selected = true
					append selectedNodes this
				)
			)
		)
		
		--resize form to match new treelist size
		formHeight = borderHeight + (objectList.count * treeListRowHeight) + buttonPanelHeight + infoPanelHeight
		lodListForm.height = formHeight - 14	--nb: this is a hack, don't know why I have to adjust the figure by 14... but it works...
	),
	
	----------------------------------------------------------------------------------------------------------------
	--EVENT HANDLERS
	----------------------------------------------------------------------------------------------------------------
	--TAB CONTROL
	----------------------------------------------------------------------------------------------------------------
		
	fn DispatchTabClicked s e =
	(
		lodListInstance.TabClicked s e
	),
	
	fn TabClicked s  e =
	--this function is triggered on a .SelectedIndexChanged event
	(		
		if (tabPanel.selectedIndex == 0) then
		--if we have switched to the scene lod panel
		(
			currentMode = "scene"
			lodListForm.text = "RS LOD Editor - Scene LODs"
			tab1.Controls.Add treeListPanel
			infoPanel.BackColor = RGB_Pink
			
			UpdateSelectedObjectsFromSelectedNodes()			
			UpdateTreeList()
		)
		else
		--otherwise, we have switched to the drawable lod panel
		(
			currentMode = "drawable"
			lodListForm.text = "RS LOD Editor - Drawable LODs"
			tab2.Controls.Add treeListPanel
			infoPanel.BackColor = RGB_BabyBlue
			
			UpdateSelectedObjectsFromSelectedNodes()			
			UpdateTreeList()
		)
		UpdateInfoPanel()
	),
	
	----------------------------------------------------------------------------------------------------------------
	--BUTTON PANEL
	----------------------------------------------------------------------------------------------------------------
	--LIST COMMANDS
	----------------------------------------------------------------------------------------------------------------
	--CLEAR LIST
	----------------------------------------------------------------------------------------------------------------
	
	fn DispatchClearList s e =
	(
		lodListInstance.ClearList s e
	),
	
	fn ClearList s e =
	(
		ClearSelection()
		UpdateTreeList()
		UpdateInfoPanel()
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	fn DispatchSelectAll s e =
	(
		lodListInstance.SelectAll s e
	),
	
	fn SelectAll s e =
	(
		select objects
		UpdateTreeList()
		UpdateInfoPanel()
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	--function updates list based on scene objects and scene selection
	fn DispatchSceneToList s e =
	(
		lodListInstance.SceneToList s e
	),
	
	fn SceneToList s e =
	(
		UpdateTreeList()
		UpdateInfoPanel()
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	--function selects scene objects based on list selection
	fn DispatchListToScene s e =
	(
		lodListInstance.ListToScene s e
	),
	
	fn ListToScene s e =
	(
		UpdateSelectedObjectsFromSelectedNodes()
		UpdateTreeList()
		UpdateInfoPanel()
	),
	
	----------------------------------------------------------------------------------------------------------------
	--LIST EXPANSION/CONTRACTION
	----------------------------------------------------------------------------------------------------------------
	
	--exapand all
	fn DispatchExpand s e =
	(
		lodListInstance.Expand s e
	),
	
	fn Expand s e =
	(
		for this in nodeList do
		(
			this.expanded = true
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	--contract all
	fn DispatchContract s e =
	(
		lodListInstance.Contract s e
	),
	
	fn Contract s e =
	(
		for this in nodeList do
		(
			this.expanded = false
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	--SET ATTRIBUTES PANEL
	----------------------------------------------------------------------------------------------------------------
	--LOD DISTANCE
	----------------------------------------------------------------------------------------------------------------
	
	--set lod distance
	fn DispatchSetLodDistance s e =
	(
		lodListInstance.SetLodDistance s e
	),
	
	fn SetLodDistance s e =
	(
		DeselectMILOObjects()
		UpdateSelectedNodes()
		
		if selectedNodes.count == 0 then
		(
			--there are no nodes selected, so check to see if objects are selected instead
			UpdateSelectedObjects()
			if (selectedObjects.count == 0) then
			(
				--there are no objects selected either, so provide feedback
				case (lodListTable.Controls.Item[2].Name) of
				(
					"txdPanel": lodDistanceLabel.text = "no nodes selected"
					"infoPanel": infoPanel.text = "no nodes selected"
					default: messagebox "error - unknown control"
				)
			)
			else
			(
				if (lodListTable.Controls.Item[2].Name != "lodDistancePanel") then
				(
					lodListTable.Controls.Remove lodListTable.Controls.Item[2]
					lodListInstance.InitLodDistancePanel()				
				)				
			)
			UpdateTreeList()
		)
		else
		(
			selectedObjects = for this in selectedNodes collect this.Tag.value
			select selectedObjects
			if (lodListTable.Controls.Item[2].Name != "lodDistancePanel") then
			(
				lodListTable.Controls.Remove lodListTable.Controls.Item[2]
				lodListInstance.InitLodDistancePanel()				
			)
			UpdateTreeList()
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	--apply LOD distance
	fn DispatchApplyLD s e =
	(
		lodListInstance.ApplyLD s e
		
	),
	
	--function applies the lod distance stored in the variable newLodDistanceValue to any selected nodes
	fn ApplyLD s e =
	(
		--find selected nodes and select their objects
		UpdateSelectedNodes()
		UpdateSelectedObjectsFromSelectedNodes()
		
		if selectedNodes.count == 0 then
		(
			lodDistanceLabel.text = "no nodes selected"
		)
		else
		(			
			--apply new value
			newLodDistance = lodDistanceInput.Value
			for this in selectedNodes do
			(
				setAttr this.Tag.value (getattrindex "Gta Object" "LOD distance") newLodDistance
			)
			
			--update treelist
			UpdateTreeList()
			formHeight = borderHeight + (objectList.count * treeListRowHeight) + buttonPanelHeight + infoPanelHeight
			lodListForm.height = formHeight - 14 --hack
			for this in selectedNodes do
			(
				this.Selected = true
			)
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	--TEXTURE DICTIONARY
	----------------------------------------------------------------------------------------------------------------
	
	fn DispatchSetTxd s e =
	(
		lodListInstance.SetTxd s e
	),
	
	fn SetTxd s e =
	(
		DeselectMILOObjects()
		UpdateSelectedNodes()
		
		if selectedNodes.count == 0 then
		(
			--there are no nodes selected, so check to see if objects are selected instead
			UpdateSelectedObjects()
			if (selectedObjects.count == 0) then
			(
				--there are no objects selected either, so provide feedback
				case (lodListTable.Controls.Item[2].Name) of
				(
					"txdPanel": lodDistanceLabel.text = "no nodes selected"
					"infoPanel": infoPanel.text = "no nodes selected"
					default: messagebox "error - unknown control"
				)
			)
			else
			(
				if (lodListTable.Controls.Item[2].Name != "txdPanel") then
				(
					lodListTable.Controls.Remove lodListTable.Controls.Item[2]
					lodListInstance.InitTxdPanel()				
				)				
			)
			UpdateTreeList()
		)
		else
		(
			selectedObjects = for this in selectedNodes collect this.Tag.Value
			select selectedObjects
			if (lodListTable.Controls.Item[2].Name != "txdPanel") then
			(
				lodListTable.Controls.Remove lodListTable.Controls.Item[2]
				lodListInstance.InitTxdPanel()				
			)
			UpdateTreeList()
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	--apply txd
	fn DispatchApplyTxd s e =
	(
		lodListInstance.ApplyTxd s e
	),
	
	--function applies the txd stored in the variable newTxd to any selected nodes
	fn ApplyTxd s e =
	(
		--find selected nodes and select their objects
		UpdateSelectedNodes()
		UpdateSelectedObjectsFromSelectedNodes()
		
		if selectedNodes.count == 0 then
		(
			txdLabel.text = "no nodes selected"
		)
		else
		(		
			--apply new value
			newTxd = txdInput.Text
			for this in selectedNodes do
			(
				setAttr this.Tag.Value (getattrindex "Gta Object" "TXD") newTxd
			)
			
			--update treelist
			UpdateTreeList()
			UpdateObjectList()
			formHeight = borderHeight + (objectList.count * treeListRowHeight) + buttonPanelHeight + infoPanelHeight
			lodListForm.height = formHeight - 14 --hack
			for this in selectedNodes do
			(
				this.Selected = true
			)
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	--LOD PARENTING
	----------------------------------------------------------------------------------------------------------------
	
	fn DispatchSetLodParent s e =
	(
		lodListInstance.SetLodParent s e
	),
	
	fn SetLodParent s e =
	--note: this handler only activates if pickLodParentMode is set to true
	(		
		if pickLodParentMode == true then
		(
			parentObject = treeListPanel.FocusedNode.Tag.Value			
			infoPanel.text =(parentObject.name as string) + " picked as LOD parent"
			
			----------------------------------------------------------------------------------------------------------------
			
			--VALIDATION ALGORITHMS
			
-- 			Case																						Solution
-- 			CASE 1:	parentObject is in selectedObjects										warning message and abort
-- 			CASE 2:	parentObject is a child of selectedObjects								orphan the parent
-- 			CASE 3:	parentObject has a grandparent												orphan the parent's parent
-- 			CASE 4:	selectedObjects have grandchildren											orphan the grandchildren
-- 			CASE 5:	parentObject has a parent AND selectedObjects  have children			orphan the parent
-- 			CASE 6:	parentObject has other children resulting in an illegal sibling			orphan the illegal sibling (drawable LOD only)

-- 			MILO CASES:
-- 			
-- 			MILOCASE A:	parentObject is a MILO object													warn and abort
--			MILOCASE B:	selectedObjects cannot be linked to different MILO rooms	warn and abort (scene LOD only)
-- 			MILOCASE C:	MILO objects cannot be linked as drawable LOD parents						warn and abort (drawable LOD only)
			
			----------------------------------------------------------------------------------------------------------------
			
			--CASE 1: the parentObject is in selectedObjects									warning message and abort
			validParent = true
			for this in selectedObjects do
			(
				if (this == parentObject) then
				(
					validParent = false
				)
			) --end of CASE 1
			
			if (validParent == false) then --abort
			(
				--infoPanel.text = "CASE 1: parentObject is in selectedObjects\nObject cannot be it's own LOD"
				mesagebox "The parent is in the selected objects; object cannot be it's own LOD."
			)
			
			else --run the remaining validation algorithms and apply parenting
			(
-- 				MILOCASE A:	parentObject is a MILO object										warn and abort
				if (getAttrClass parentObject == "Gta MILO") then
				(
					--dialog box: cannot LOD parent to this MILO object because connected to room, break connection to room?
					messagebox (parentObject.Name as string + " selected as LOD parent: aborting LOD setup")
				) --end of MILOCASE A
				
				else
				(
					
					----------------------------------------------------------------------------------------------------------------
					
					--BRANCHING FOR LOD MODES STARTS HERE
					
					--start of Scene LOD branch
					if (currentMode == "scene") then
					(
						infoPanel.BackColor = RGB_Pink
						--note that the case code algorithms are different depending on currentMode
						
						--CASE 2: parentObject is a child of selectedObjects								orphan the parent
						for this in selectedObjects do
						(
							childrenBuffer = getLODChildren this
							if (childrenBuffer.Count > 0) then
							(
								for thisChild in childrenBuffer do
								(
									if (thisChild == parentObject) then
									(
										dellodattr parentObject
										infoPanel.Text = "Warning: LOD parent is a child of a selected object, orphaning to maintain valid LOD hierarchy"
									)
								)
							)
						) --end of CASE 2
						
						--CASE 3:	parentObject has a grandparent											orphan the parent's parent
						parentObjectParent = getlodattrparent parentObject
						if (parentObjectParent != undefined) then
						(
							if (getlodattrparent parentObjectParent != undefined) then
							(
								dellodattr parentObjectParent
								infoPanel.Text = "Warning: LOD parent has parent, orphaning to maintain valid LOD hierarchy"
							)
						) -- end of CASE 3
						
						--CASE 4:	selectedObjects have grandchildren										orphan the grandchildren
						for this in selectedObjects do
						(
							childrenBuffer = getLODChildren this
							if (childrenBuffer.Count > 0) then
							(
								for thisChild in childrenBuffer do
								(
									gchildrenBuffer = getLODChildren thisChild
									if (gchildrenBuffer.Count > 0) then
									(
										for thisGchild in gchildrenBuffer do
										(
											dellodattr thisGchild
										)
										infoPanel.Text = "Warning: LOD children of selected objects orphaned to maintain valid LOD hierarchy"
									)
								)
							)
						) -- end of CASE 4
						
						--CASE 5:	parentObject has a parent AND selectedObjects  have children		orphan the parent
						parentObjectParent = getlodattrparent parentObject
						if (parentObjectParent != undefined) then
						(
							for this in selectedObjects do
							(
								childrenBuffer = getLODChildren this
								if (childrenBuffer.Count > 0) then
								(
									dellodattr parentObject
									infoPanel.text = "Warning: LOD parent orphaned to maintain valid LOD hierarchy"
								)
							)
						)--end of CASE 5	
						
--						MILOCASE B:	selectedObjects cannot be linked to different MILO rooms	warn and abort (scene LOD only)
						local roomBuffer
						local newRoom
						local validSetup = true
						if (parentObject.Parent != undefined) then
						(
							if (getAttrClass parentObject.Parent == "Gta MloRoom") then
							(
								roomBuffer = parentObject.Parent
							)
						)
						
						for this in selectedObjects do
						(
							if (this.parent != undefined) then
							(
								if (getAttrClass this.parent == "Gta MloRoom") then
								(
									newRoom = this.Parent
									if (roomBuffer != undefined and roomBuffer != newRoom) then
									(
										validSetup = false
									)
									else roomBuffer = newRoom
								)
							)
							--also: selected object's LOD children can't be in different rooms
						)
						
						if (validSetup == false) then
						(
							messagebox "Warning: selected objects belong to different MILO rooms: aborting"
						) --end of MILOCASE B
						
						else --valid candidates for LOD setup
						(
							for this in selectedObjects do
							(
								dellodattr this
								addlodattr this
								setlodattrparent this parentObject
							)
						)
					) --end of Scene LOD branch
					
					----------------------------------------------------------------------------------------------------------------
					
					--start of Drawable LOD branch
					
					else --currentMode == "drawable"
					(
						infoPanel.BackColor = RGB_BabyBlue
						
	-- 					MILOCASE C:	MILO objects cannot be linked as drawable LOD parents			warn and abort (drawable LOD only)						
						if (getAttrClass parentObject == "Gta MILO" or getAttrClass selectedObjects[1] == "Gta MILO") then
						(
							messagebox "MILO objects cannot be set up as drawable LODs"
						)
						
						else	--valid non-MILO parent so can procede
						(
							child = selectedObjects[1]
							
	-- 						CASE 2: parentObject is a child of selectedObjects								orphan the parent
							if (parentObject == RsLodDrawable_GetHigherDetailModel child) then
							(
								LodDrawable_Delete parentObject
								--infoPanel.text = "CASE 2: parentObject is a child of selectedObjects"
							)
							
	-- 						CASE 3:	parentObject has a grandparent											orphan the parent's parent
							parentObjectParent = RsLodDrawable_GetLowerDetailModel parentObject
							if (parentObjectParent != undefined) then
							(
								if (RsLodDrawable_GetLowerDetailModel parentObjectParent != undefined) then
								(
									LodDrawable_Delete parentObjectParent
									--infoPanel.text = "CASE 3:	parentObject has a grandparent"
								)
							)
							
							--CASE 4:	selectedObjects have grandchildren										orphan the grandchildren
							childChild = RsLodDrawable_GetHigherDetailModel child
							if (childChild != undefined) then
							(
								gChild = RsLodDrawable_GetHigherDetailModel childChild
								if (gChild != undefined) then
								(
									LodDrawable_Delete gChild
									infoPanel.Text = "Warning: selected objects base models orphaned to maintain valid LOD hierarchy"
								)
							)					
							
							--CASE 5:	parentObject has a parent AND selectedObjects  have children		orphan the parent
							parentObjectParent = RsLodDrawable_GetLowerDetailModel parentObject
							if (parentObjectParent != undefined) then
							(
								if (RsLodDrawable_GetHigherDetailModel child != undefined) then
								(
									LodDrawable_Delete parentObject
									infoPanel.text = "Warning: parent orphaned to maintain valid LOD hierarchy"
								)
							)
							
							--CASE 6:	parentObject has other children resulting in an illegal sibling			orphan the illegal sibling (drawable LOD only)
							parentObjectChild = RsLodDrawable_GetHigherDetailModel parentObject
							if (parentObjectChild != undefined and parentObjectChild != child) then
							(
								LodDrawable_Delete parentObjectChild
								infoPanel.text = "Warning: parent LOD's other base model orphaned to maintain valid LOD hierarchy"
							)
							
							--hook up the selected object to the parent
							RsLodDrawable_SetLowerDetailModel child parentObject
						)
					) --end of LOD drawable mode branch
				) --end of else after MILOCASE A
			) --end of else after CASE 1
			
			pickLodParentMode = false
			UpdateTreeList()
		)
	),
	
	--pick parent mode
	
	fn EnterPickParentMode =
	(
		pickLodParentMode = true
		infoPanel.BackColor = infoPanel.BackColor.WhiteSmoke
		--cursor change to cross hair
		if (currentMode == "scene") then
		(
			infoPanel.text = "Pick the Scene LOD parent"
		)
		else --currentMode == "drawable"
		(
			infoPanel.text = "Pick the Drawable LOD parent"
		)
	),
	
	
	--parent lod
	fn DispatchParentLod s e =
	(
		lodListInstance.ParentLod s e
	),
	
	fn ParentLod s e =
	(
		--init info panel if not there
		if lodListTable.Controls.Item[2].Name != "infoPanel" then
		(
			lodListTable.Controls.Remove lodListTable.Controls.Item[2]
			lodListInstance.InitInfoPanel()
		)
		
		--check for selected nodes
		UpdateSelectedNodes()	
		
		if (selectedNodes.Count == 0) then --we have no selected nodes, so check for selected objects
		(
			UpdateSelectedObjects()
			
			if (selectedObjects.Count == 0) then
			(
				infoPanel.Text = "no nodes selected"
			)
			
			else	--we have objects selected but no nodes
			(
				UpdateSelectedNodesFromSelection()
				if (currentMode == "drawable") then
				(
					if (SelectedNodes.Count > 1) then
					(
						infoPanel.Text = "Drawable LOD Mode: please select one node only"
						UpdateTreeList()
					)
					else
					(
						EnterPickParentMode()
					)
				)
				
				else	--currentMode == "scene"
				(
					EnterPickParentMode()
				)
			)
		)
		
		else	--we have selected nodes
		(
			UpdateSelectedObjectsFromSelectedNodes()
			if (currentMode == "drawable") then
			(
				if (selectedNodes.Count > 1) then
				(
					infoPanel.Text = "Drawable LOD Mode: please select one node only"
					UpdateTreeList()
				)
				else
				(
					EnterPickParentMode()
				)
			)
			
			else	--currentMode == "scene"
			(
				EnterPickParentMode()
			)
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	
	--unparent lod
	fn DispatchUnparentLod s e =
	(
		lodListInstance.UnparentLod s e
	),
	
	fn UnparentLod s e =
	(
		--init info panel if not there
		if lodListTable.Controls.Item[2].Name != "infoPanel" then
		(
			lodListTable.Controls.Remove lodListTable.Controls.Item[2]
			lodListInstance.InitInfoPanel()
		)
		
		--check for selection
		UpdateSelectedNodes()
		if (selectedNodes.Count == 0) then
		(
			UpdateSelectedObjects()
			if (selectedObjects.Count ==0) then
			(
				infoPanel.Text = "no nodes selected"
			)
			else
			-- we have selected objects, so update the nodes
			(
				UpdateSelectedNodesFromSelection()
				for this in selectedObjects do
				(
					if (currentMode == "scene") then
					(
						DelLodAttr this
					)
					else --currentMode == "drawable"
					(
						LodDrawable_Delete this
					)
				)
				infoPanel.Text = "LOD parents disconnected"
			)
		)
		else --we have selected nodes
		(
			UpdateSelectedObjectsFromSelectedNodes()
			for this in selectedObjects do
			(
				if (currentMode == "scene") then
				(
					DelLodAttr this
				)
				else --currentMode == "drawable"
				(
					LodDrawable_Delete this
				)
			)
			infoPanel.Text = "LOD parents disconnected"
		)
		UpdateTreeList()
	),
	
	----------------------------------------------------------------------------------------------------------------
	--SPLAY FUNCTIONS
	----------------------------------------------------------------------------------------------------------------	
	
	fn GetLODDaddyListFromSelection =
	(
		daddyList = #()
		UpdateSelectedObjects()
		if (selectedObjects.Count > 0) then
		(
			for this in selectedObjects do
			(
				--if LOD hierarchy present...add root to daddyList
				if (getlodattrparent this != undefined) then
				(
					parentBuffer =  getlodattrparent this
					if (getlodattrparent parentBuffer != undefined) then
					(
						--grandparent is the daddy
						appendIfUnique daddyList (getlodattrparent parentBuffer)
					)
					else
					(
						--parent is the daddy
						appendIfUnique daddyList parentBuffer
					)
				)
				else --this has no LOD parent... check for LOD children
				(
					if ((getLODChildren this).Count > 0) then --for some reason (getLODChildren $ != undefined) is always true!!
					(
						--this must be the daddy... it has no parent but has children
						appendIfUnique daddyList this
					)
					--otherwise, no parent no children, therefore no valid LOD hierarchy
				)
			)
			if (daddyList.Count > 0) then
			(
				return daddyList
			)
			else
			(
				return undefined
			)
		)
		else
		(
			--no objects in selection
			return undefined
		)
	),	
		
	fn SplayAlongAxis axis =
	--expands LOD objects along the axis member given by the argument, axis
	--currently the axis values are x and y, but could be extended to include z axis too
	(
		--init info panel if not there
		if lodListTable.Controls.Item[2].Name != "infoPanel" then
		(
			lodListTable.Controls.Remove lodListTable.Controls.Item[2]
			lodListInstance.InitInfoPanel()
		)
		
		--check for selection
		if (ValidateSelection() == true) then
		(
			local LODDaddyList = #()
			infoPanel.Text = "Expanding selected objects"
			LODDaddyList = GetLODDaddyListFromSelection()
			if (LODDaddyList != undefined) then
			(
				--mode split
				if (currentMode == "scene") then
				(
					local children
					local gchildren
					
					--for loop to run through daddyList
					for this in LODDaddyList do
					(
						--work out largest xyz dimension of daddy: expansionValue
						expansionValue = GetBiggestDimension this
						children = getLODChildren this
						for thisChild in children do	--loop through children
						(
							--expand children by expansionValue
							if (axis == "x") then
							(
								thisChild.pos.x += (1.2 * expansionValue) -1.2 --used to make a slight gap between models
							)
							else	--axis == "y"
							(
								thisChild.pos.y += (1.2 * expansionValue)
							)
							--expand grandchildren by 2 * expansionValue
							gchildren = getLODChildren thisChild
							if (gchildren.Count > 0) then
							(
								for thisgchild in gchildren do
								(
									if (axis == "x") then
									(
										thisgchild.pos.x += (2.4 * expansionValue)
									)
									else	--axis == "y"
									(
										thisgchild.pos.y += (2.4 * expansionValue)
									)
								)
							)
						)
					)
				) --end of scene mode split
				else --currentMode == "drawable"
				(
					local child
					local gchild
					
					--for loop to run through daddyList
					for this in LODDaddyList do
					(
						--work out largest xyz dimension of daddy: expansionValue
						expansionValue = GetBiggestDimension this
						child = RsLodDrawable_GetHigherDetailModel this
						--expand child by expansionValue
						if (axis == "x") then
						(
							child.pos.x += expansionValue
						)
						else	--axis == "y"
						(
							child.pos.y += expansionValue
						)
						--expand grandchild by 2 * expansionValue
						gchild = RsLodDrawable_GetHigherDetailModel child
						if (gchild != undefined) then
						(
							if (axis == "x") then
							(
								gchild.pos.x += (2 * expansionValue)
							)
							else	--axis == "y"
							(
								gchild.pos.y += (2 * expansionValue)
							)
						)
					)
				)
			)
			else
			(
				infoPanel.Text = "no valid LOD hierarchies selected"
			)
		)
		else --nothing selected
		(
			infoPanel.Text = "no valid nodes/objects selected"
		)
		
		UpdateTreeList()
	),
	
	fn DispatchSplayX s e =
	(
		lodListInstance.SplayX s e
	),
	
	fn SplayX s e =
	(
		SplayAlongAxis "x"
	),
	
	fn DispatchSplayY s e =
	(
		lodListInstance.SplayY s e
	),
	
	fn SplayY s e =
	(
		SplayAlongAxis "y"
	),
	
	fn DispatchSplayCollapse s e =
	(
		lodListInstance.SplayCollapse s e
	),
	
	fn SplayCollapse s e =
	(
		--init info panel if not there
		if lodListTable.Controls.Item[2].Name != "infoPanel" then
		(
			lodListTable.Controls.Remove lodListTable.Controls.Item[2]
			lodListInstance.InitInfoPanel()
		)
		if (ValidateSelection() == true) then
		(
			local LODDaddyList = #()
			infoPanel.Text = "Collapsing selected LOD objects"
			LODDaddyList = GetLODDaddyListFromSelection()
			
			--for loop to run through each selected object
			
			if (LODDaddyList != undefined) then
			(
				--mode split
				if (currentMode == "scene") then
				(
					local children
					local gchildren
					--for loop to run through daddyList
					for thisDaddy in LODDaddyList do
					(
						children = getLODChildren thisDaddy
						for thisChild in children do
						(
							thisChild.pos = thisDaddy.pos
							gchildren = getLODChildren thisChild
							if (gchildren.Count > 0) then
							(
								for thisGchild in gchildren do
								(
									thisGchild.pos = thisDaddy.pos
								)
							)
						)
					)
				)
				else --currentMode == "drawable"
				(
					local child
					local gchild
					--for loop to run through daddyList
					for thisDaddy in LODDaddyList do
					(
						child = RsLodDrawable_GetHigherDetailModel thisDaddy
						child.pos = thisDaddy.pos
						gchild = RsLodDrawable_GetHigherDetailModel child
						if (gchild != undefined) then
						(
							gchild.pos = thisDaddy.pos
						)
					)
				)
			)
			else
			(
				infoPanel.Text = "no valid LOD hierarchies selected"
			)
		)		
	),
	
	----------------------------------------------------------------------------------------------------------------
	--SHOW NON LODS TOGGLE
	----------------------------------------------------------------------------------------------------------------
	
	fn DispatchToggleShowNonLODs s e =
	(
		lodListInstance.ToggleShowNonLODs s e
	),
	
	fn ToggleShowNonLODs s e =
	(
		if showNonLODObjects == true then
		(
			showNonLODObjects = false
		)
		else
		(
			showNonLODObjects = true
		)
		UpdateTreeList()
		UpdateInfoPanel()
	),
	
	----------------------------------------------------------------------------------------------------------------
	--HELP
	----------------------------------------------------------------------------------------------------------------
	
	fn DispatchHelpLink s e =
	(
		lodListInstance.HelpLink s e
	),
	
	--button to open browser
	fn HelpLink s e =
	(
		ShellLaunch "https://mp.rockstargames.com/index.php/LOD_Editor" ""
	),	
	
	----------------------------------------------------------------------------------------------------------------
	--MILO Help Window
	----------------------------------------------------------------------------------------------------------------	
	
	fn CreateMILOHelp =
	(
	),

	fn DispatchMILOHelp s e =
	(
		lodListInstance.MILOHelp s e
	),
	
	fn MILOHelp s e =
	(
		if (MILOHelpForm != undefined) then
		(
			MILOHelpForm.Close()
		)
		MILOHelpForm = dotNetObject "maxCustomControls.maxForm"
		MILOHelpForm.Size = dotNetObject "System.Drawing.Size" 490 660
		MILOHelpForm.Text = "R* MILO LOD Hierarchies"
		MILOHelpForm.startPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").manual
		MILOHelpForm.Location = dotNetObject "system.drawing.point" FormWidth 120
		MILOHelpForm.FormBorderStyle = (dotNetClass "System.Windows.Forms.FormBorderStyle").FixedToolWindow
		MILOHelpForm.BackgroundImage = (dotNetClass "System.Drawing.Image").FromFile("X:\\tools\\dcc\current\\max2009\\scripts\\Payne\\images\\MILO_LODs.jpg")
		MILOHelpForm.MaximumSize = dotNetObject "System.Drawing.Size" 490 660
		MILOHelpForm.ShowModeless()
-- 		MILOHelpForm.ShowModal()
	),
		
	----------------------------------------------------------------------------------------------------------------
	--USER INTERFACE
	----------------------------------------------------------------------------------------------------------------
	--BUTTONS
	----------------------------------------------------------------------------------------------------------------
	
	fn InitButtons =
	(
		buttonList = #()
		
		--List buttons
		listButton1 = dotNetObject "Button"
		listButton1.text = "Scene > List"
		append buttonList listButton1
		listPanel.Controls.Add listButton1 0 1
		dotNet.addEventHandler listButton1 "Click" DispatchSceneToList
		
		listButton2 = dotNetObject "Button"
		listButton2.text = "List > Scene"
		append buttonList listButton2
		listPanel.Controls.Add listButton2 0 2
		dotNet.addEventHandler listButton2 "Click" DispatchListToScene
		
		listButton3 = dotNetObject "Button"
		listButton3.text = "Clear Selection"
		append buttonList listButton3
		listPanel.Controls.Add listButton3 1 3
		dotNet.addEventHandler listButton3 "Click" DispatchClearList
		
		listButton4 = dotNetObject "Button"
		listButton4.text = "Expand List"
		append buttonList listButton4
		listPanel.Controls.Add listButton4 1 1
		dotNet.addEventHandler listButton4 "Click" DispatchExpand
		
		listButton5 = dotNetObject "Button"
		listButton5.text = "Contract List"
		append buttonList listButton5
		listPanel.Controls.Add listButton5 1 2
		dotNet.addEventHandler listButton5 "Click" DispatchContract
		
		listButton6 = dotNetObject "Button"
		listButton6.Text = "Select All"
		append buttonList listButton6
		listPanel.Controls.Add listButton6 0 3
		dotNet.addEventHandler listButton6 "Click" DispatchSelectAll
		
		--Parenting buttons
		parentingButton1 = dotNetObject "Button"
		parentingButton1.text = "Parent LOD"
		append buttonList parentingButton1
		parentingPanel.Controls.Add parentingButton1 0 1
		dotNet.addEventHandler parentingButton1 "Click" DispatchParentLod
		
		parentingButton2 = dotNetObject "Button"
		parentingButton2.text = "Orphan LOD"
		append buttonList parentingButton2
		parentingPanel.Controls.Add parentingButton2 0 2
		dotNet.addEventHandler parentingButton2 "Click" DispatchUnparentLod
		
		--Attribute buttons
		attributeButton1 = dotNetObject "Button"
		attributeButton1.text = "LOD Distance"
		append buttonList attributeButton1
		attributePanel.Controls.Add attributeButton1 0 1
		dotNet.addEventHandler attributeButton1 "Click" DispatchSetLODDistance
		
		attributeButton2 = dotNetObject "Button"
		attributeButton2.text = "TXD"
		append buttonList attributeButton2
		attributePanel.Controls.Add attributeButton2 0 2
		dotNet.addEventHandler attributeButton2 "Click" DispatchSetTXD
		
		--Splay buttons
		splayButton1 = dotNetObject "Button"
		splayButton1.text = "Along X-Axis"
		append buttonList splayButton1
		splayPanel.Controls.Add splayButton1 0 1
		dotNet.addEventHandler splayButton1 "Click" DispatchSplayX
		
		splayButton2 = dotNetObject "Button"
		splayButton2.text = "Along Y-Axis"
		append buttonList splayButton2
		splayPanel.Controls.Add splayButton2 0 2
		dotNet.addEventHandler splayButton2 "Click" DispatchSplayY
		
		splayButton3 = dotNetObject "Button"
		splayButton3.text = "Collapse"
		append buttonList splayButton3
		splayPanel.Controls.Add splayButton3 0 3
		dotNet.addEventHandler splayButton3 "Click" DispatchSplayCollapse
		
		--format buttons
		for this in buttonList do
		(
			this.Dock = DS_Fill
			this.Font = Font_Small
			this.FlatStyle = Button_Flat
			this.BackColor = RGB_Gainsboro
			this.FlatAppearance.MouseOverBackColor = RGB_OffWhite
			this.FlatAppearance.MouseDownBackColor = RGB_White
		)
	),
	
	----------------------------------------------------------------------------------------------------------------
	--INFO PANEL
	----------------------------------------------------------------------------------------------------------------
	
	--this panel initialises at the bottom if it isn't present
	fn InitInfoPanel =
	(
		infoPanel = dotnetobject "Label"
		infoPanel.Dock = DS_Fill
		infoPanel.TextAlign = infoPanel.TextAlign.MiddleCenter
		infoPanel.Name = "infoPanel"
		lodListTable.Controls.Add infoPanel 0 2
		case (currentMode) of
		(
			"scene": infoPanel.BackColor = RGB_Pink
			"drawable":	infoPanel.BackColor = RGB_BabyBlue
		)
	),
	
	
	----------------------------------------------------------------------------------------------------------------
	--ACTION PANEL
	----------------------------------------------------------------------------------------------------------------
	
	--this table is used for the txd and lod distance panels
	fn InitActionPanel =
	(
		actionPanel = dotNetObject "TableLayoutPanel"
		actionPanel.Dock = DS_Fill
		actionPanel.CellBorderStyle = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").none
		actionPanel.ColumnCount = 3
		actionPanel.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 60)
		actionPanel.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 25)
		actionPanel.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 15)
		actionPanel.RowCount = 1
		actionPanel.RowStyles.Add (RS_dotNetObject.rowStyleObject "percent" 100)
		lodListTable.Controls.Add actionPanel 0 2
	),
	
	----------------------------------------------------------------------------------------------------------------
	--INIT UI FUNCTIONS
	----------------------------------------------------------------------------------------------------------------
	--TEXTURE DICTIONARY PANEL
	----------------------------------------------------------------------------------------------------------------
	
	fn InitTxdPanel =
	(
		InitActionPanel()
		actionPanel.Name = "txdPanel"
		--get the txd of the first selected object as the default value
		newTxd = getAttr selectedObjects[1] (getattrindex "Gta Object" "TXD")
		
		txdLabel = dotNetObject "Label"
		txdLabel.Text = "Set new texture dictionary:"
		txdLabel.Dock = DS_Fill
		txdLabel.TextAlign = CA_Center
		actionPanel.Controls.Add txdLabel
		
		txdInput = dotNetObject "TextBox"
		txdInput.MaxLength = 12
		txdInput.Dock = DS_Fill
		txdInput.Text = newTxd
		actionPanel.Controls.Add txdInput
		
		txdButton = dotNetObject "Button"
		txdButton.Dock = DS_Fill
		txdButton.BackColor = RGB_YellowOrange
		txdButton.Text = "Apply"
		actionPanel.Controls.Add txdButton
		dotNet.addEventHandler txdButton "Click" DispatchApplyTXD
	),
	
	----------------------------------------------------------------------------------------------------------------
	--LOD DISTANCE PANEL
	----------------------------------------------------------------------------------------------------------------
	
	--this panel initialises at the bottom when the lod distance button is triggered
	fn InitLodDistancePanel =
	(
		InitActionPanel()
		actionPanel.Name = "lodDistancePanel"
		--get the lod distance of the first selected object as the default value
		newLodDistance = getAttr selectedObjects[1] (getattrindex "Gta Object" "LOD distance")
		
		lodDistanceLabel = dotNetObject "Label"
		lodDistanceLabel.Text = "Set new LOD distance:"
		lodDistanceLabel.Dock = DS_Fill
		lodDistanceLabel.TextAlign =CA_Center
		actionPanel.Controls.Add lodDistanceLabel
		
		lodDistanceInput = dotNetObject "NumericUpDown"
		lodDistanceInput.Minimum = 0
		lodDistanceInput.Maximum = 9999
		lodDistanceInput.Value = newLodDistance
		lodDistanceInput.Increment = 10
		lodDistanceInput.Dock = DS_Fill
		actionPanel.Controls.Add lodDistanceInput
		
		lodDistanceButton = dotNetObject "Button"
		lodDistanceButton.Dock = DS_Fill
		lodDistanceButton.BackColor = RGB_NeonGreen
		lodDistanceButton.Text = "Apply"
		actionPanel.Controls.Add lodDistanceButton
		dotNet.addEventHandler lodDistanceButton "Click" DispatchApplyLD
	),	
	
	----------------------------------------------------------------------------------------------------------------
	--TREE LIST
	----------------------------------------------------------------------------------------------------------------
	
	fn InitTreeList =
	--function sets up the initial tree list when the script is triggered
	--at the moment, both the scene lod tab and the drawable lod tab can use this same control
	--only one tab at a time can store the control
	(
		treeListPanel = dotNetObject "DevExpress.XtraTreeList.TreeList"
		treeListPanel.Dock = DS_Fill
		treeListPanel.OptionsSelection.MultiSelect = true
		treeListPanel.OptionsView.ShowRoot = true
		treeListPanel.OptionsView.ShowIndicator = false
		treeListPanel.OptionsBehavior.Editable = false 						-- set to true on right click...
		treeListPanel.OptionsView.EnableAppearanceEvenRow = true	--colours the rows alternately
		treeListPanel.OptionsView.EnableAppearanceOddRow = true	--colours the rows alternately
		
		treeListPanel.BeginUpdate()
		
		--first column for tree nodes
		treeListPanel.Columns.Add()
		treeListPanel.Columns.Item[0].Caption = "Object Tree"
		treeListPanel.Columns.Item[0].Name = "tree"
		treeListPanel.Columns.Item[0].FieldName = "tree"
		treeListPanel.Columns.Item[0].VisibleIndex = 0
		treeListPanel.Columns.Item[0].Width = 140
		treeListPanel.columns.item[0].sortorder = (dotNetClass "SortOrder").ascending
		
		--second column for LOD distances
		treeListPanel.Columns.Add()
		treeListPanel.Columns.Item[1].Caption = "LOD Distance"
		treeListPanel.Columns.Item[1].Name = "distance"
		treeListPanel.Columns.Item[1].VisibleIndex = 1
		treeListPanel.Columns.Item[1].Width = 25
		
		--third column for TXD
		treeListPanel.Columns.Add()
		treeListPanel.Columns.Item[2].Caption = "TXD"
		treeListPanel.Columns.Item[2].Name = "TXD"
		treeListPanel.Columns.Item[2].VisibleIndex = 2
		treeListPanel.Columns.Item[2].Width = 35
		
		treeListPanel.EndUpdate()
	),
	
	----------------------------------------------------------------------------------------------------------------
	--FORM, TABLE AND TABS
	----------------------------------------------------------------------------------------------------------------	
	
	fn InitLodList =
	(
		-- Form Setup
		
		UpdateObjectList()
		formHeight = borderHeight + (objectList.count * treeListRowHeight) + buttonPanelHeight + infoPanelHeight
		lodListForm = RS_dotNetUI.maxForm "LodTL" text:"RS LOD Editor - Scene LODs" size:[formWidth,formHeight] min:[formWidth,100] max:[formWidth,1024]
		lodListForm.sizeGripStyle = (dotNetClass "SizeGripStyle").Show
		lodListForm.StartPosition = lodListForm.StartPosition.Manual
		lodListForm.Location.X = 0
		lodListForm.Location.Y = 120
		lodListForm.FormBorderStyle  = lodListForm.FormBorderStyle.fixedToolWindow		
		
		--Table
		
		lodListTable = dotNetObject "TableLayoutPanel"
		lodListTable.Dock = DS_Fill
		lodListTable.CellBorderStyle = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").single
		lodListTable.ColumnCount = 1
		lodListTable.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 100)
		lodListTable.RowCount = 3
		lodListTable.RowStyles.Add (RS_dotNetObject.rowStyleObject "percent" 100)
		lodListTable.RowStyles.Add (RS_dotNetObject.rowStyleObject "absolute" buttonPanelHeight)
		lodListTable.RowStyles.Add (RS_dotNetObject.rowStyleObject "absolute" infoPanelHeight)
		lodListForm.Controls.Add lodListTable
		
		--Tab Panel
		
		tabPanel = dotNetObject "System.Windows.Forms.TabControl"
		tabPanel.Dock = DS_Fill
		tab1 = dotNetObject "System.Windows.Forms.TabPage"
		tab1.text = "Scene LODs"
		tab2 = dotNetObject "System.Windows.Forms.TabPage"
		tab2.text = "Drawable LODs"
		dotNet.AddEventHandler tabPanel "SelectedIndexChanged" DispatchTabClicked
		tabPanel.Controls.Add tab1
		tabPanel.Controls.Add tab2
		lodListTable.Controls.Add tabPanel 0 0
		if (currentMode == "scene") then
		(
			tabPanel.SelectTab tab1
		)
		else --currentMode == "drawable"
		(
			tabPanel.SelectTab tab2
		)
		
		--Tree List View
		
		InitTreeList()								--sets up treeListPanel with the XtraTreeList
		if (currentMode == "scene") then
		(
			tab1.Controls.Add treeListPanel		--set up tab1 with the tree list
		)
		else --currentMode == "drawable"
		(
			tab2.Controls.Add treeListPanel
		)
		--need to add the treeListPanel control to the other tab should that be selected
		UpdateTreeList()
		dotNet.AddEventHandler treeListPanel "Click" DispatchSetLodParent	--behaviour to track list selection of lod parent
		
		--Button Panel
		local titleHeight = 12

		buttonPanel = dotNetObject "TableLayoutPanel"
		buttonPanel.Dock = DS_Fill
		buttonPanel.BackColor = RGB_LightGrey
		buttonPanel.CellBorderStyle = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").none
		buttonPanel.ColumnCount = 1
		buttonPanel.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 100)
		buttonPanel.RowCount = 2
		buttonPanel.RowStyles.Add (RS_dotNetObject.rowStyleObject "percent" 80)
		buttonPanel.RowStyles.Add (RS_dotNetObject.rowStyleObject "percent" 20)
		lodListTable.Controls.Add buttonPanel 0 1
		
		--Button Strip: this is the top section of the button panel where the main function buttons are
		buttonStrip = dotNetObject "TableLayoutPanel"
		buttonStrip.Dock = DS_Fill
		buttonStrip.CellBorderStyle = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").Inset
		buttonStrip.ColumnCount = 4
		buttonStrip.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 40)
		buttonStrip.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 20)
		buttonStrip.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 20)
		buttonStrip.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 20)
		buttonStrip.RowCount = 1
		buttonStrip.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 100)
		buttonPanel.Controls.Add buttonStrip 0 0
		
		--List Buttons: these control the viewing of objects in the treelist
		listPanel = dotNetObject"TableLayoutPanel"
		listPanel.Dock = DS_Fill
		listPanel.CellBorderStyle = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").none
		listPanel.ColumnCount = 2
		listPanel.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 50)
		listPanel.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 50)
		listPanel.RowCount = 4
		listPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "absolute" titleHeight)
		listPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		listPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		listPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		buttonStrip.Controls.Add listPanel 0 0
		listLabel = dotNetObject "Label"
		listLabel.Text = "List Commands"
		listLabel.Font = Font_Small
		listLabel.Dock = DS_Fill
		listLabel.TextAlign = listLabel.TextAlign.MiddleCenter
		listPanel.Controls.Add listLabel 0 0
		listPanel.SetColumnSpan listLabel 2
		
		--Parenting Buttons: control the LOD hierarchies
		parentingPanel = dotNetObject "TableLayoutPanel"
		parentingPanel.Dock = DS_Fill
		parentingPanel.CellBorderStyle = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").none
		parentingPanel.ColumnCount = 1
		parentingPanel.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 100)
		parentingPanel.RowCount = 4
		parentingPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "absolute" titleHeight)
		parentingPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		parentingPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		parentingPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		buttonStrip.Controls.Add parentingPanel 1 0
		parentingLabel = dotNetObject "Label"
		parentingLabel.Text = "LOD Parenting"
		parentingLabel.Font = Font_Small
		parentingLabel.TextAlign = listLabel.TextAlign.MiddleCenter
		parentingPanel.Controls.Add parentingLabel 0 0
		
		--Attribute Buttons: control the LOD hierarchies
		attributePanel = dotNetObject "TableLayoutPanel"
		attributePanel.Dock = DS_Fill
		attributePanel.CellBorderStyle = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").none
		attributePanel.ColumnCount = 1
		attributePanel.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 100)
		attributePanel.RowCount = 4
		attributePanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "absolute" titleHeight)
		attributePanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		attributePanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		attributePanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		buttonStrip.Controls.Add attributePanel 2 0
		attributeLabel = dotNetObject "Label"
		attributeLabel.Text = "Set Attributes"
		attributeLabel.Font = Font_Small
		attributeLabel.TextAlign = listLabel.TextAlign.MiddleCenter
		attributePanel.Controls.Add attributeLabel 0 0
		
		--Splay Buttons: these control the position of the LOD objects in the scene, splaying them for easier viewing
		splayPanel = dotNetObject "TableLayoutPanel"
		splayPanel.Dock = DS_Fill
		splayPanel.CellBorderStyle = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").none
		splayPanel.ColumnCount = 1
		splayPanel.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 100)
		splayPanel.RowCount = 4
		splayPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "absolute" titleHeight)
		splayPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		splayPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		splayPanel.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 33)
		buttonStrip.Controls.Add splayPanel 3 0
		splayLabel = dotNetObject "Label"
		splayLabel.Text = "Expand LODs"
		splayLabel.Font = Font_Small
		splayLabel.TextAlign = listLabel.TextAlign.MiddleCenter
		splayPanel.Controls.Add splayLabel 0 0
		
		InitButtons()
		
		--the help strip contains checkboxes and help controls
		helpStrip = dotNetObject "TableLayoutPanel"
		helpStrip.Dock = DS_Fill
		helpStrip.CellBorderStyle = (dotNetClass "System.Windows.Forms.TableLayoutPanelCellBorderStyle").none
		
		helpStrip.ColumnCount = 3
		helpStrip.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 65)
		helpStrip.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 25)
		helpStrip.ColumnStyles.Add (RS_dotNetObject.columnStyleObject "percent" 10)
		helpStrip.RowCount = 1
		helpStrip.RowStyles.Add (RS_dotNetObject.RowStyleObject "percent" 100)
		buttonPanel.Controls.Add helpStrip 1 0
		showNonLODsCheckBox = dotNetObject "CheckBox"
		showNonLODsCheckBox.Dock = DS_Fill
		showNonLODsCheckBox.Text = "Show non-LOD objects"
		showNonLODsCheckBox.Checked = showNonLODObjects
		dotNet.addEventHandler showNonLODsCheckBox "CheckedChanged" DispatchToggleShowNonLODs
		helpStrip.Controls.Add showNonLODsCheckBox 0 0
		
		MILODiagram = dotNetObject "LinkLabel"
		MILODiagram.Dock = DS_Fill
		MILODiagram.Text = "MILO LOD diagram"
		MILODiagram.LinkBehavior = (dotNetClass "System.Windows.Forms.LinkBehavior").NeverUnderline
		MILODiagram.TextAlign = MILODiagram.TextAlign.MiddleRight
		dotNet.addEventHandler MILODiagram "LinkClicked" DispatchMILOHelp
		helpStrip.Controls.Add MILODiagram 1 0
		
		helpLabel = dotNetObject "Linklabel"
		helpLabel.Dock = DS_Fill
		helpLabel.Text = "help"
		helpLabel.LinkBehavior = (dotNetClass "System.Windows.Forms.LinkBehavior").NeverUnderline
		helpLabel.TextAlign = helpLabel.TextAlign.MiddleRight
		dotNet.addEventHandler helpLabel "LinkClicked" DispatchHelpLink
		helpStrip.Controls.Add helpLabel 2 0
		
		--informationPanel
		InitInfoPanel()		
		UpdateInfoPanel()
		
		--draw form
		lodListForm.showModeless()
		lodListForm
	)
)

----------------------------------------------------------------------------------------------------------------
--STARTUP OPERATIONS
----------------------------------------------------------------------------------------------------------------

if lodListInstance != undefined then
(
	lodListInstance.lodListForm.close()
)

lodListInstance = LodListStruct()
lodListInstance.InitLodList()

----------------------------------------------------------------------------------------------------------------
--END OF SCRIPT
----------------------------------------------------------------------------------------------------------------