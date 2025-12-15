-- Procedural Painter --
-- Tool for editing procedural-object collision-data:
-- https://devstar.rockstargames.com/wiki/index.php/Collision_Paint

-- Clear away existing callbacks and rollout:
(
	callbacks.removeScripts id:#rsProcObjSelect
	callbacks.removeScripts id:#rsProcObjFileChange
	try (unregisterRedrawViewsCallback gRsCollPaintTool.procObjsViewportDraw) catch ()
	try (unregisterRedrawViewsCallback gRsCollPaintTool.procPaintViewPortDraw) catch ()
	try (destroyDialog ::RsCollisionMaterialPaintRoll) catch ()
	try (gRsCollPaintTool.toolIsOpen = False) catch ()
)

fileIn (::RsConfigGetWildWestDir() + "script/3dsMax/General_tools/Collision/ProcPainter_Live.ms")
fileIn (::RsConfigGetWildWestDir() + "script/3dsMax/General_tools/Collision/ProcPainter_Funcs.ms")

rollout RsCollisionMaterialPaintRoll "Procedural Painter" width:810
(
	-- Width is fixed, Height is limited:
	local minRolloutSize = [540, 389]
	
	local matListRowHeight = 36
	local btnWidth = 250
	
	-- Used to stop UI updating, for control by external functions:
	local disableUI  = false
	
	dotNetControl RsBannerPanel "Panel" pos:[4,4] height:32 width:btnWidth 
	local banner = makeRsBanner dn_Panel:RsBannerPanel wiki:"Collision_Paint" filename:(getThisScriptFilename())
	
	local smlBtnWidth = (btnWidth / 2) - 1
	checkbutton btnEdit "View/Edit data" width:btnWidth align:#left offset:[-9,-4]
	button btnApply "Apply Changes" width:smlBtnWidth pos:(btnEdit.pos + [0,23]) across:2 enabled:false
	button btnCancel "Discard Changes" width:smlBtnWidth pos:(btnApply.pos + [smlBtnWidth + 2, 0]) enabled:false across:2
	
	local toggleSize = 20
	local procBtnWidth = btnWidth - 13
	local procCtrlSpacing = (toggleSize * 2) + 2
	local procCtrlWidth = (procBtnWidth / 2) - procCtrlSpacing + 2
	
	local viewColourIcon = #("rs_collisionpaint_i.bmp", "rs_collisionpaint_a.bmp", 5, 3, 2, 1, 1, true)
	local paintIcon = #("rs_collisionpaint_i.bmp", "rs_collisionpaint_a.bmp", 5, 5, 4, 1, 1, true)
	
	groupBox grpProcMatCtrls "" width:btnWidth height:152 offset:[-9,-6]
	dropdownlist lstProcTypes "Procedural Type:" width:(procBtnWidth - toggleSize + 1) align:#left pos:(grpProcMatCtrls.pos + [6,9])
	checkButton btnPaintProcType "" tooltip:"Paint Procedural Type value to mesh" pos:(lstProcTypes.pos + [procBtnWidth - toggleSize + 1, 0]) width:toggleSize height:toggleSize images:paintIcon enabled:false

	local scaleXYitems = #("Minimum", ".", "..", "...", "....", ".....", "......", ".......", "Default", "........", ".........", "..........", "...........", "............", ".............",  "Maximum")
	dropDownList lstScaleXY "ScaleXY:" width:procCtrlWidth align:#left offset:[-3,-4] across:4 items:scaleXYitems
	checkButton btnViewScaleXY "" tooltip:"View Scale XYZ vert-colour data on mesh" pos:(lstScaleXY.pos + [procCtrlWidth, 0]) width:toggleSize height:toggleSize images:viewColourIcon enabled:false
	checkButton btnPaintScaleXY "" tooltip:"Paint Scale XYZ data to mesh" pos:(btnViewScaleXY.pos + [toggleSize, 0]) width:toggleSize height:toggleSize images:paintIcon enabled:false
	
	dropDownList lstScaleZ "ScaleZ:" width:procCtrlWidth pos:(lstScaleXY.pos + [procCtrlWidth + procCtrlSpacing + 1,-18]) items:#("Smallest","Smallerer","Smaller","Default")
	checkButton btnViewScaleZ "" tooltip:"View Scale Z vert-colour data on mesh" pos:(lstScaleZ.pos + [procCtrlWidth, 0]) width:toggleSize height:toggleSize images:viewColourIcon enabled:false
	checkButton btnPaintScaleZ "" tooltip:"Paint Scale Z data to mesh" pos:(btnViewScaleZ.pos + [toggleSize, 0]) width:toggleSize height:toggleSize images:paintIcon enabled:false
	
	local currentColour
	local defaultClrBmp = bitmap 1 1 color:white style:#bmp_center
	local indefClrBmp = bitmap 1 1 color:(255 * (colorMan.getColor #background )) style:#bmp_center
	
	dropDownList lstDensity "Density:" width:procCtrlWidth offset:[-3,-4] across:4 items:#("Fewest","Fewerer","Fewer","Default")
	checkButton btnViewDensity "" tooltip:"View Density vert-colour data on mesh" pos:(lstDensity.pos + [procCtrlWidth, 0]) width:toggleSize height:toggleSize images:viewColourIcon enabled:false
	checkButton btnPaintDensity "" tooltip:"Paint Density data to mesh" pos:(btnViewDensity.pos + [toggleSize, 0]) width:toggleSize height:toggleSize images:paintIcon enabled:false
	
	label lblUseTint "GroundTint:" align:#left pos:(lstDensity.pos + [procCtrlWidth + procCtrlSpacing + 1,-18])
	bitmap bmpTintBack "" width:(procCtrlWidth - 3) height:18 pos:(lblUseTint.pos + [2,19])
	imgTag btnTintColour "" width:(bmpTintBack.width - 4) height:(bmpTintBack.height - 4) bitmap:indefClrBmp pos:(bmpTintBack.pos + [2,2])
	checkButton btnViewTint "" tooltip:"View Tint data on mesh" pos:(bmpTintBack.pos + [procCtrlWidth - 3, -1]) width:toggleSize height:toggleSize images:viewColourIcon enabled:false
	checkButton btnPaintTint "" tooltip:"Paint Tint data to mesh" pos:(btnViewTint.pos + [toggleSize, 0]) width:toggleSize height:toggleSize images:paintIcon enabled:false
	
	checkbox chkDefaultTint "Default GroundTint" align:#left enabled:false offset:[-3,0]
	
	groupBox grpProcDisplay "" width:btnWidth height:36 offset:[-9,5]
	checkbox chkProcDisplay "Procedural Display:" align:#left pos:(grpProcDisplay.pos + [6,0]) checked:(gRsCollPaintTool.renderProcObjs)
	radioButtons chooseRenderLevel "" labels:#("Mesh", "Box", "Square", "Point") default:1 align:#left offset:[0,-6] enabled:false

	groupBox grpXferCtrls "Transfer Data:" align:#left offset:[-9,5] width:btnWidth height:68
	checkButton btnXferToColl 		"Geometry ->   Collision " tooltip:"Copy procedural data to selected collision-meshes from their parent geometry\n(or to selected geometry's colMeshes)" width:(btnWidth - 12) align:#left pos:(grpXferCtrls.pos + [6,16])
	checkButton btnXferFromColl 	" Collision   -> Geometry" tooltip:"Copy procedural data from selected collision-meshes to their parent geometry\n(or from selected geometry's colMeshes)" width:(btnWidth - 12) align:#left pos:(btnXferToColl.pos + [0, 24])
	
	groupBox grpLiveLinkCtrls "Live-Link:" align:#left offset:[-9,5] width:btnWidth height:43
	checkButton btnLiveLink "Live Link Enable" tooltip:"Activate this for changes to be transferred to the game, when 'Geometry -> Collision' button is pressed." width:(btnWidth - 12) align:#left pos:(grpLiveLinkCtrls.pos + [6,16])
	
	-- This timer is started by the dotnet "Paint" buttons, indirectly triggering the action:
	timer paintMatTicker "" active:false interval:0
	
	local viewColourCtrls = #(btnViewScaleZ, btnViewScaleXY, btnViewDensity, btnViewTint)
	local paintValueCtrls = #(btnPaintScaleZ, btnPaintScaleXY, btnPaintDensity, btnPaintTint, btnPaintProcType)
	local paintValueNames = #(#scaleZ, #scaleXY, #density, #tint, #procType)

	-- Used to let RsPaintProcMats tool know which Paint Value/Material button was pressed:
	local paintBtnPressed = #material
	
	-- RsPaintProcMats applies this material to the object (or parts of it, depending on value of paintBtnPressed)
	local paintMat
	
	local editMat, clickedMat

	local valueListCtrls = #(lstScaleZ, lstScaleXY, lstDensity)
	local procCtrls = #(lstProcTypes, lstScaleXY, lstScaleZ, lstDensity, lblUseTint, chkDefaultTint, btnTintColour, btnViewScaleXY, btnViewScaleZ, btnViewDensity, btnViewTint, btnPaintScaleZ, btnPaintScaleXY, btnPaintDensity, btnPaintTint, chooseRenderLevel)
	
	-- DotNet materials-list:
	groupBox grpMatInfo "" width:300 height:(RsBannerPanel.height + 6) pos:(RsBannerPanel.Pos + [RsBannerPanel.Width + 4, -6])
	label lblMatInfo "" width:300 height:(grpMatInfo.height - 15) pos:(grpMatInfo.Pos + [8,14])
	dotNetControl matListCtrl "RsCustomDataGridView" width:10 height:10 pos:[grpMatInfo.pos.X, RsBannerPanel.pos.Y + RsBannerPanel.Height + 4]
		
	------------------------------------------------------------------------------------
	-- DotNet values: 
	------------------------------------------------------------------------------------
	local textFont, textFontBold, wingDingFont, wingDing2Font, webDingFont, gridPen, thickerPen
	
	-- Column-indexes for different buttons:
	local dataEditColIdx, sendToListColIdx, dataDisplayColIdx, matUsedColIdx, matPaintColIdx, lockMatColIdx
	
	local DNknownColour = dotNetClass "system.Drawing.KnownColor"
	local DNcolour = dotNetClass "System.Drawing.Color"
	
	local selColour = DNcolour.fromKnownColor DNknownColour.MenuHighlight
	
	local textCol = (colorMan.getColor #windowText) * 255
	local windowCol = (colorMan.getColor #window) * 255
	local notLoadedCol = if (windowCol[1] < 128) then (windowCol * 1.5) else (windowCol * 0.85)
	
	local textColour = DNcolour.FromArgb textCol[1] textCol[2] textCol[3]
	
	local backColour = DNcolour.FromArgb windowCol[1] windowCol[2] windowCol[3]
	local notLoadedColour =DNcolour.FromArgb notLoadedCol[1] notLoadedCol[2] notLoadedCol[3]
	local halfSelColour = DNcolour.FromArgb ((backColour.r + selColour.r) / 2) ((backColour.g + selColour.g) / 2) ((backColour.b + selColour.b) / 2)

	local textBrush = dotNetObject "System.Drawing.SolidBrush" textColour
	local whiteBrush = dotNetObject "System.Drawing.SolidBrush" DNcolour.white
	local disabledBrush = dotNetObject "System.Drawing.SolidBrush" DNcolour.gray
	local selectBrush = dotNetObject "System.Drawing.SolidBrush" selColour
	local halfSelBrush = dotNetObject "System.Drawing.SolidBrush" halfSelColour
	local blankBrush = dotNetObject "System.Drawing.SolidBrush" backColour
	local notLoadedBrush = dotNetObject "System.Drawing.SolidBrush" notLoadedColour
	----------------------------- End of DotNet values -----------------------------
	
	-- Make sure controls match the tool-struct's current settings:
	fn updateCtrlsFromStruct = 
	(
		btnEdit.checked = gRsCollPaintTool.editIsActive
		#(btnApply, btnCancel).enabled = gRsCollPaintTool.hasPendingChanges
		
		chooseRenderLevel.state = case of 
		(
			(gRsCollPaintTool.showModels):1
			(gRsCollPaintTool.showBoxes):2
			(gRsCollPaintTool.showAsSquares):3
			(gRsCollPaintTool.showAsMarkers):4
		)
		
		OK
	)
	
	------------------------------------------------------------------------------------
	-- Update material-list control:
	------------------------------------------------------------------------------------
	fn updateMatListCtrl debugFuncSrc:"[undefined]" = 
	(
		if gRsCollPaintTool.debugPrint do 
			(format "[%] => RsCollisionMaterialPaintRoll.updateMatListCtrl\n" debugFuncSrc)
		
		-- ADD ITEMS --
		-- Remove existing items:
		if (not disableUI) do 
		(
			matListCtrl.rows.clear()
		)

		-- Update to the current object's materials:
		local matDefList = gRsCollPaintTool.updateMatDefList debugFuncSrc:"[RsCollisionMaterialPaintRoll.updateMatListCtrl]"

		chkDefaultTint.checked = gRsCollPaintTool.defaultTint
		
		local rowTooltips = 
		#(
			"Overwrite material with editor values", 
			"Edit this material", 
			"Material details (rightclick for options)", 
			"Material used on mesh?",
			"Paint material to object", 
			"Lock/Unlock material\nLocked materials are retained when object-selection changes, and can be saved to file"
		)
		local rowText = #(">", "Edit", "", "", "")
		
		local usedMats = 0

		-- Create list-row for each matDef:
		for matDef in matDefList do 
		(
			local isTopNone = ((matDef.procNum == 0) and (matDef.matNameIdx == 1))
			
			if (matDef.faces.numberSet != 0) do 
			(
				usedMats += 1
			)
			
			local newRowNum = matListCtrl.rows.add rowText
			local newRow = matListCtrl.rows.item[newRowNum]
			
			-- Add tooltips to row's cells:
			for colNum = 1 to rowTooltips.count do 
			(
				local setToolTip = copy rowTooltips[colNum]
				
				if isTopNone and (colNum == (sendToListColIdx + 1)) or (colNum == (dataEditColIdx + 1)) do 
				(
					setToolTip = "Editing disallowed for the null-material"
				)
				
				newRow.cells.item[colNum - 1].toolTipText = setToolTip
			)
			
			-- Set row-tag to material-def struct:
			newRow.tag = dotNetMXSValue matDef
		)
		
		-- Add "New" row:
		local newRowArray = #()
		newRowArray[dataEditColIdx + 1] = "New"
		newRowArray[matPaintColIdx + 1] = "Load"
		newRowArray[lockMatColIdx + 1] = "Save"

		local newRowNum = matListCtrl.rows.add newRowArray
		local newRowCells = matListCtrl.rows.item[newRowNum].cells
		newRowCells.item[dataEditColIdx].toolTipText = "Create new material definition from editor values"
		newRowCells.item[matPaintColIdx].toolTipText = "Load materials list from file"
		newRowCells.item[lockMatColIdx].toolTipText = "Save \"locked\" materials to file"
		
		-- Update info-text:
		local newInfoText = stringStream ""
		format "[%] - Procedural definitions used: %\n" gRsCollPaintTool.currentObj.name usedMats to:newInfoText
		lblMatInfo.text = newInfoText as string
		
		matListCtrl.ClearSelection()
		
		updateCtrlsFromStruct()
	)
	
	------------------------------------------------------------------------------------
	-- Draw cell-item:
	------------------------------------------------------------------------------------
	on matListCtrl CellPainting arg do
	(
		
		if (arg.RowIndex == -1) do return OK
		
		-- Draw "New" row:
		if arg.RowIndex == (matListCtrl.rows.count - 1) do 
		(
			local drawCols = #(dataEditColIdx, matPaintColIdx, lockMatColIdx)
			if (findItem drawCols arg.columnindex == 0) do 
			(
				arg.PaintBackground arg.CellBounds false
				arg.handled = true
			)
			
			return OK
		)
		
		local rowMatDef = matListCtrl.rows.item[arg.RowIndex].tag.value
		
		case arg.ColumnIndex of 
		(
			-- Don't show ">" send-to-list button for top None row:
			sendToListColIdx:
			(
				if (rowMatDef.procNum == 0) and (rowMatDef.matNameIdx == 1) do 
				(
					arg.handled = true
					arg.PaintBackground arg.CellBounds false
				)
			)
			-- Draw paintbrush Wingding for Paint button:
			matPaintColIdx:
			(
				arg.handled = true
				
				if (paintMat == rowMatDef) then 
				(
					arg.graphics.FillRectangle selectBrush arg.CellBounds
				)
				else 
				(
					arg.PaintBackground arg.CellBounds false
				)
				arg.PaintContent arg.CellBounds
				
				arg.graphics.drawString "#" wingDing2Font textBrush (arg.CellBounds.Left + 3) (arg.CellBounds.Top + 8)
			)
			-- Select Material Tickybox:
			lockMatColIdx:
			(
				arg.handled = true
				
				arg.PaintBackground arg.CellBounds false
				
				-- Don't show tickybox for materials with procNum 0
				if (rowMatDef.procNum != 0) do 
				(
					arg.PaintContent arg.CellBounds
					
					local picPos = [arg.CellBounds.Left + 2, arg.CellBounds.Top + 6]
					
					local wingDingString = if rowMatDef.isLocked then "Ï" else "Ð"
					
					arg.graphics.drawString wingDingString webDingFont textBrush picPos.x picPos.y
				)
			)
			-- Draw button for edit-material with selection-background:
			dataEditColIdx:
			(
				-- Don't show edit-buttons for top None row:
				if (rowMatDef.procNum == 0) and (rowMatDef.matNameIdx == 1) do 
				(
					arg.handled = true
					arg.PaintBackground arg.CellBounds false
				)
				
				if (rowMatDef == editMat) do 
				(
					arg.handled = true
				
					arg.graphics.FillRectangle selectBrush arg.CellBounds
					arg.PaintContent arg.CellBounds
				)
			)
			-- Shows if material is used on mesh:
			matUsedColIdx:
			(
				arg.handled = true
				arg.PaintBackground arg.CellBounds false
				
				local showChar, showClr
				
				if (rowMatDef.faces.numberSet == 0) then 
				(
					showChar = "¡"
					showClr = disabledBrush 
				)
				else 
				(
					showChar = "¤"
					showClr = textBrush
				)
				
				arg.graphics.drawString showChar wingDingFont showClr (arg.CellBounds.Left + 4) (arg.CellBounds.Top + 7)
			)
			dataDisplayColIdx:
			(
				arg.handled = true
				
				local itemLocation = arg.CellBounds.location
				
				-- Highlight row for currently-shown material:
				local backBrush = case of 
				(
					-- Highlight materials applied to selected faces:
					((rowMatDef.faces * gRsCollPaintTool.selFaces).numberSet != 0):selectBrush
					-- Don't highlight materials that aren't on object:
					(default):blankBrush
				)

				arg.graphics.FillRectangle backBrush arg.CellBounds
				
				local writePos = [itemLocation.x + 3, itemLocation.y + 3]
				
				-- Only write material-name for first of this name in list:
				if (rowMatDef.matNameIdx == 1) do 
				(
					arg.graphics.drawString rowMatDef.name textFontBold textBrush writePos.x writePos.y
				)
				
				local lineBranchPos = [arg.CellBounds.left + 10, arg.CellBounds.top + 25]
				local lineStart = if (rowMatDef.matNameIdx == 1) then (lineBranchPos - [0,7]) else [lineBranchPos.x, arg.CellBounds.top]
				local lineEnd = if (rowMatDef.matNameIdx == rowMatDef.matNameCount) then lineBranchPos else [lineBranchPos.x, arg.CellBounds.bottom]

				local hasDensity = (rowMatDef.densityIdx != 0)
				local hasScaleXY = (rowMatDef.scaleXYidx != 0)
				local hasScaleZ = (rowMatDef.scaleZidx != 0)
				local hasTint = (rowMatDef.tint != #NA)
				
				-- Draw tree-line to values (unless material has no alternative versions)
				arg.graphics.drawLine gridPen lineStart.x lineStart.y lineEnd.x lineEnd.y
				arg.graphics.drawLine gridPen lineBranchPos.x lineBranchPos.y (lineBranchPos.x + 8) lineBranchPos.y
				
				writePos += [16, 15]
				
				-- Draw face-count:
				(
					local labelText = "Faces:"
					local textWidth = (arg.graphics.measureString labelText textFont).width
					arg.graphics.drawString labelText textFont textBrush writePos.x writePos.y
					writePos += [textWidth - 1, 0]
					local labelText = (rowMatDef.faces.numberSet as string)
					arg.graphics.drawString labelText textFontBold textBrush writePos.x writePos.y
					writePos += [40, 0]
				)
				
				if hasDensity do 
				(
					local labelText = "Density:"
					local textWidth = (arg.graphics.measureString labelText textFont).width
					arg.graphics.drawString labelText textFont textBrush writePos.x writePos.y
					writePos += [textWidth - 1, 0]
					local labelText = (rowMatDef.densityIdx as string)
					arg.graphics.drawString labelText textFontBold textBrush writePos.x writePos.y
					writePos += [16, 0]
				)
				
				if hasScaleXY do 
				(
					local labelText = "Scale XYZ:"
					local textWidth = (arg.graphics.measureString labelText textFont).width
					arg.graphics.drawString labelText textFont textBrush writePos.x writePos.y
					writePos += [textWidth - 4, 0]
					local labelText = (rowMatDef.scaleXYidx as string)
					arg.graphics.drawString labelText textFontBold textBrush writePos.x writePos.y
					writePos += [20, 0]
				)
				
				if hasScaleZ do 
				(
					local labelText = "Scale Z:"
					local textWidth = (arg.graphics.measureString labelText textFont).width
					arg.graphics.drawString labelText textFont textBrush writePos.x writePos.y
					writePos += [textWidth - 4, 0]
					local labelText = (rowMatDef.scaleZidx as string)
					arg.graphics.drawString labelText textFontBold textBrush writePos.x writePos.y
					writePos += [16, 0]
				)
				
				if hasTint do 
				(
					local labelText = "GroundTint:"
					arg.graphics.drawString labelText textFont textBrush writePos.x writePos.y
					local textWidth = (arg.graphics.measureString labelText textFont).width
					writePos += [textWidth + 4, 0]
					
					local colourRect = dotNetObject "System.Drawing.Rectangle" writePos.x writePos.y 12 12

					local drawColour = DNcolour.FromArgb rowMatDef.tint[1] rowMatDef.tint[2] rowMatDef.tint[3]
					arg.graphics.FillRectangle (dotNetObject "System.Drawing.SolidBrush" drawColour) colourRect
					arg.graphics.DrawRectangle gridPen colourRect
					
					-- Draw X over colour-box if in Default Tint is active:
					if gRsCollPaintTool.defaultTint do 
					(
						arg.graphics.drawLine thickerPen colourRect.left colourRect.bottom colourRect.right colourRect.top
						arg.graphics.drawLine thickerPen colourRect.left colourRect.top colourRect.right colourRect.bottom
					)
				)
			)
		)
		
		-- Draw grid-lines if cell is user-painted:
		if arg.handled do 
		(
			-- Draw the grid lines (only the right and bottom lines, DataGridView takes care of the others).
			arg.Graphics.DrawLine gridPen arg.CellBounds.Left (arg.CellBounds.Bottom - 1) (arg.CellBounds.Right - 1) (arg.CellBounds.Bottom - 1)
			arg.Graphics.DrawLine gridPen (arg.CellBounds.Right - 1) arg.CellBounds.Top (arg.CellBounds.Right - 1) arg.CellBounds.Bottom
		)
	)
	
	fn setCtrlsToBlank blankMats:true = 
	(
		local defaultTint = true
		
		lstProcTypes.selection = 0
		valueListCtrls.selection = 0
		
		btnTintColour.bitmap = indefClrBmp
		
		currentColour = undefined

		--procCtrls.enabled = false
		viewColourCtrls.enabled = true
		paintValueCtrls.enabled = false
		btnPaintProcType.enabled = true
		
		if blankMats do 
		(
			if (not disableUI) do 
			(
				matListCtrl.rows.clear()
			)
			
			editMat = undefined
		)
		
		chkDefaultTint.checked = gRsCollPaintTool.defaultTint
		
		lblMatInfo.text = ""
		
		OK
	)
	
	fn setCtrlsToMat matDef = 
	(
		chkProcDisplay.checked = gRsCollPaintTool.renderProcObjs
		chooseRenderLevel.enabled = chkProcDisplay.checked
		procCtrls.enabled = true
		
		local setProcType = findItem lstProcTypes.items matDef.name
		lstProcTypes.selection = setProcType
		btnPaintProcType.enabled = true		
		
		lstScaleXY.selection = matDef.scaleXYidx
		btnPaintScaleXY.enabled = (lstScaleXY.selection != 0)

		lstScaleZ.selection = matDef.scaleZidx
		btnPaintScaleZ.enabled = (lstScaleZ.selection != 0)
		
		lstDensity.selection = matDef.densityIdx
		btnPaintDensity.enabled = (lstDensity.selection != 0)
		
		local tintVal = matDef.tint
		
		case tintVal of 
		(
			-- Tint-channel is turned off, but may be activated if required:
			undefined:
			(
				btnPaintTint.enabled = false
				btnTintColour.bitmap = indefClrBmp
			)
			-- Selected texture(s) aren't compatible with ground-tinting:
			#NA:
			(
				btnPaintTint.enabled = false
				btnTintColour.bitmap = indefClrBmp
			)
			-- One ground-tint value is used on selection
			default:
			(
				btnPaintTint.enabled = true
				currentColour = tintVal
				btnTintColour.bitmap = bitmap 1 1 color:tintVal
			)
		)
	)
	
	fn setCtrlsToMats = 
	(
		if (editMat != undefined) then 
		(
			setCtrlsToMat editMat
		)
		else 
		(
			setCtrlsToBlank()
		)

		-- Leave controls unset if edit-procedurals mode is not active:
		if (not gRsCollPaintTool.editIsActive) do return true

		updateMatListCtrl debugFuncSrc:"[setCtrlsToMats]"
	)
	
	-- Create ProcMatData instance from current control-settings:
	fn getMatFromCtrls allCtrls:false = 
	(
		local procNum = findItem RsProceduralTypeData.names lstProcTypes.selected
		
		local ctrlsMatDef = if (procNum == 0) then 
		(
			RsCollPaintProcMatData()
		)
		else 
		(
			gRsCollPaintTool.getDefaultProc lstProcTypes.selected
		)
		
		if allCtrls or (ctrlsMatDef.scaleXYidx != 0) do 
		(		
			ctrlsMatDef.scaleXYidx = lstScaleXY.selection
		)
		if allCtrls or (ctrlsMatDef.scaleZidx != 0) do 
		(
			ctrlsMatDef.scaleZidx = lstScaleZ.selection
		)
		if allCtrls or (ctrlsMatDef.densityIdx != 0) do 
		(
			ctrlsMatDef.densityIdx = lstDensity.selection
		)
		if allCtrls or (ctrlsMatDef.tint != #NA) do 
		(
			ctrlsMatDef.tint = currentColour
		)
		
		ctrlsMatDef.setDataHash()

		return ctrlsMatDef
	)
	
	------------------------------------------------------------------------------------
	-- initMatListCtrl: Initialise matListCtrl:
	------------------------------------------------------------------------------------
	fn initMatListCtrl = 
	(
		matListCtrl.ReadOnly = true
		matListCtrl.AllowUserToAddRows = false
		matListCtrl.AllowUserToDeleteRows = false
		matListCtrl.AllowUserToOrderColumns = true
		matListCtrl.AllowUserToResizeRows = false
		matListCtrl.AllowUserToResizeColumns = false
		matListCtrl.AllowDrop = false
		matListCtrl.MultiSelect = false
		
		matListCtrl.dock = matListCtrl.dock.fill
		matListCtrl.DefaultCellStyle.backColor = backColour
		
		textFont = matListCtrl.font
		wingDingFont = dotNetObject "System.Drawing.Font" "Wingdings" 16
		wingDing2Font = dotNetObject "System.Drawing.Font" "Wingdings 2" 16
		webDingFont = dotNetObject "System.Drawing.Font" "Webdings" 16
		textFontBold = dotNetObject "system.drawing.font" textFont (dotnetclass "system.drawing.fontstyle").bold
		gridPen = dotNetObject "System.Drawing.Pen" matListCtrl.gridColor 1
		thickerPen = dotNetObject "System.Drawing.Pen" matListCtrl.gridColor 2

		-- Add the button/display columns:
		
		local buttonCol = dotNetObject "System.Windows.Forms.DataGridViewButtonColumn"
		buttonCol.FlatStyle = buttonCol.FlatStyle.Popup
		buttonCol.DefaultCellStyle.ForeColor = textColour
		
		sendToListColIdx = matListCtrl.columnCount
		buttonCol.width = 24
		matListCtrl.columns.add (buttonCol.clone())

		dataEditColIdx = matListCtrl.columnCount
		buttonCol.width = 35
		matListCtrl.columns.add (buttonCol.clone())
			
		dataDisplayColIdx = matListCtrl.columnCount
		matListCtrl.columnCount += 1
		matListCtrl.columnHeadersVisible = false
		matListCtrl.RowTemplate.height = matListRowHeight
		matListCtrl.columns.item[dataDisplayColIdx].AutoSizeMode = (dotNetClass "System.Windows.Forms.DataGridViewAutoSizeColumnMode").Fill
			
		matUsedColIdx = matListCtrl.columnCount
		buttonCol.width = matListRowHeight
		matListCtrl.columns.add (buttonCol.clone())

		matPaintColIdx = matListCtrl.columnCount
		buttonCol.width = matListRowHeight
		matListCtrl.columns.add (buttonCol.clone())
			
		lockMatColIdx = matListCtrl.columnCount
		buttonCol.width = matListRowHeight
		matListCtrl.columns.add (buttonCol.clone())
	)
	
	fn setMatListSize size:[RsCollisionMaterialPaintRoll.width, RsCollisionMaterialPaintRoll.height] = 
	(
		if (size.x < minRolloutSize.x) do (size.x = RsCollisionMaterialPaintRoll.width = minRolloutSize.x)
		if (size.y < minRolloutSize.y) do (size.y = RsCollisionMaterialPaintRoll.height = minRolloutSize.y)
		
		local matListCtrlPadding = 4
		matListCtrl.width = size.x - matListCtrl.pos.x - matListCtrlPadding
		matListCtrl.height = size.y - matListCtrl.pos.y - matListCtrlPadding
		
		grpMatInfo.width = matListCtrl.width
	)
	
	fn activateEdit = 
	(
		gRsCollPaintTool.editIsActive = True
		gRsCollPaintTool.hasPendingChanges = False		
		
		gRsCollPaintTool.currentObj = undefined
		gRsCollPaintTool.currentObjOp = undefined
		
		gRsCollPaintTool.clearLists()
		gRsCollPaintTool.clearCallbacks()
		
		case of 
		(
			(selection.count > 1):
			(
				gRsCollPaintTool.editIsActive = false
				messageBox "Tool only works on one selected mesh at a time" title:"Error: Too many objects selection"
			)
			(selection.count == 0):
			(
				gRsCollPaintTool.editIsActive = false
				messageBox "Please select an object before running tool" title:"Error: No object selected"
			)
			(selection[1].modifiers.count != 0):
			(
				gRsCollPaintTool.editIsActive= false
				messageBox "Selected object has modifiers.\n\nThis tool only works on collapsed objects." title:"Error: Object has modifiers"
			)
			(not ((isKindof selection[1] Editable_Poly) or (isKindof selection[1] Editable_Mesh))):
			(
				gRsCollPaintTool.editIsActive = false
				messageBox "Selected is not Editable Poly/Mesh.\n\nThis tool only works on Poly/Mesh objects." title:"Error: Non-poly/mesh object"
			)
			default:
			(
				gRsCollPaintTool.storeObjState selection[1]
				
				RsProcObjDef.updateProcObjMeshes()
				
				-- Enable procedural-material editor-controls:
				procCtrls.enabled = true
				
				gRsCollPaintTool.copyProcStoreToWorkChans()
				setCtrlsToMats()
				gRsCollPaintTool.startProcDisplay()
			)
		)
		
		-- Make sure controls match the tool-struct's settings:
		updateCtrlsFromStruct()
	)
	
	--Stop the UI from appearing/updating:
	fn SetDisableUI disable =
	(
		disableUI = disable
	)
	
	fn deactivateEdit revert:True = 
	(
		if revert do 
		(
			gRsCollPaintTool.restoreObjState()
			gRsCollPaintTool.clearWorkChans()
		)
		
		gRsCollPaintTool.currentObj = undefined
		gRsCollPaintTool.currentObjOp = undefined
		
		gRsCollPaintTool.editIsActive = false
		
		procCtrls.enabled = false
		
		setCtrlsToBlank()
		
		matListCtrl.rows.clear()
		gRsCollPaintTool.clearCallbacks clearPreview:true
		
		viewColourCtrls.checked = paintValueCtrls.checked = false
		viewColourCtrls.enabled = paintValueCtrls.enabled = false
		
		updateCtrlsFromStruct()
	)
	
	-- Called when matListCtrl is double-clicked:
	on matListCtrl CellDoubleClick ev arg do 
	(
		matListCtrl.ClearSelection()
	)
	
	-- Called when mouse leaves a cell:
	on matListCtrl MouseLeave ev arg do 
	(
		matListCtrl.ClearSelection()
		
		-- Don't react if paint-mode is active:
		if (paintMat != undefined) do return OK

		gRsCollPaintTool.paintOutlineMat = undefined
		gRsCollPaintTool.paintOutlineFaces = #()
		completeRedraw()
	)
	
	-- Called when mouse enters a cell:
	on matListCtrl CellMouseEnter ev arg do 
	(
		-- Don't react if paint-mode is active:
		if (paintMat != undefined) do return OK
		
		local rowTag = matListCtrl.rows.item[arg.rowindex].tag
		
		if (rowTag == undefined) then 
		(
			gRsCollPaintTool.paintOutlineMat = undefined
			gRsCollPaintTool.paintOutlineFaces = #()
			completeRedraw()
			
			return OK
		)

		local rowMat = rowTag.value
		
		-- Don't refresh if paintOutlineMat isn't changing:
		if (gRsCollPaintTool.paintOutlineMat == rowTag) do return OK
		
		gRsCollPaintTool.paintOutlineMat = rowTag
		
		gRsCollPaintTool.paintOutlineFaces = #()
		gRsCollPaintTool.addMatFacesToOutlines rowMat

		registerRedrawViewsCallback gRsCollPaintTool.procPaintViewPortDraw
		completeRedraw()
	)

	-- Called when matListCtrl is clicked:
	on matListCtrl CellMouseUp ev arg do 
	(
		-- Don't react if paint-mode is active:
		if (paintMat != undefined) do 
		(
			return OK
		)
		
		local rightClick = arg.button.equals arg.button.right
		
		-- Clicks to bottom, "New", row:
		if arg.RowIndex == (matListCtrl.rows.count - 1) do 
		(
			if not rightClick do 
			(
				case arg.columnindex of 
				(
					-- "New" button:
					dataEditColIdx:
					(
						editMat = getMatFromCtrls()
						append gRsCollPaintTool.matDefList editMat
						updateMatListCtrl debugFuncSrc:"[dataEditCol]"
					)
					-- "Load" button:
					matPaintColIdx:
					(
						gRsCollPaintTool.loadMatsFromFile()
						updateMatListCtrl debugFuncSrc:"[matPaintCol]"
					)
					-- "Save" button:
					lockMatColIdx:
					(
						gRsCollPaintTool.saveMatsToFile()
					)
				)
				
				matListCtrl.ClearSelection()
			)
			
			return OK
		)
		
		local obj = gRsCollPaintTool.currentObj
		
		local rowData = matListCtrl.rows.item[arg.rowindex].tag.value
		
		clickedMat = rowData
		
		if (clickedMat == undefined) do (return false)
		
		if rightClick then 
		(
			-- Rightclick menu:
			rcmenu RSmenu_collPaint 
			(
				local matDef, obj, objOp
				
				fn filterMatIsUsed = (matDef.faces.numberSet != 0)
				fn filterMatNotTopNone = ((matDef.procNum != 0) or (matDef.matNameIdx != 1))				
				fn filterMatNotUsedNotNone = (filterMatIsUsed() and (matDef.procNum != 0))				
				fn filterShowRemoveSep = (filterMatNotTopNone() or filterMatNotUsedNotNone())
				
				menuItem itmName "" enabled:false
				separator sepName
				menuItem itmSelFaces "Select faces using this material"
				menuItem itmApplyToSel "Apply material to selected faces"
				menuItem itmFadeMat "Expand/Contract/Fade material edges"
				separator sepA
				menuItem itmDupeMat "Duplicate material"
				menuItem itmDelMat "Delete material"
				separator sepB
				menuItem itmRemMat "Remove material from faces"
				separator sepC
				menuItem itmLockMats "Lock all materials"
				menuItem itmUnlockMats "Unlock all materials"
				menuItem itmDelUnusedMats "Clear unused materials"
				
				on itmSelFaces picked do 
				(
					local curSelFaces = getFaceSelection obj
					
					if (modPanel.getCurrentObject() != obj) do 
					(
						setCommandPanelTaskMode #modify
						modPanel.setCurrentObject obj ui:true
					)
					
					if (getSelectionLevel obj) != #face do 
					(
						setSelectionLevel obj #face
					)
					
					local selFaces = case of 
					(
						-- If Shift or Ctrl is held down, add selection instead of replacing it:
						(keyboard.shiftPressed or keyboard.controlPressed):
						(
							curSelFaces + matDef.faces
						)
						-- If Alt is held down, remove these faces from the selection:
						(keyboard.altPressed):
						(
							curSelFaces - matDef.faces
						)
						-- Replace face-selection:
						default:
						(
							matDef.faces
						)
					)
					
					undo "select faces" on 
					(
						setFaceSelection obj selFaces
					)
					
					completeRedraw()
					RsCollisionMaterialPaintRoll.matListCtrl.ClearSelection()
				)

				on itmApplyToSel picked do 
				(
					RsCollisionMaterialPaintRoll.editMat = undefined
					
					local currentSel = getFaceSelection obj

					gRsCollPaintTool.applyMat matDef currentSel
					
					gRsCollPaintTool.hasPendingChanges = True
					RsCollisionMaterialPaintRoll.updateCtrlsFromStruct()
					
					RsCollisionMaterialPaintRoll.updateMatListCtrl debugFuncSrc:"[itmApplyToSel]"
				)
				
				on itmFadeMat picked do 
				(
					gRsCollPaintTool.expandContract matDef
					gRsCollPaintTool.hasPendingChanges = True
					RsCollisionMaterialPaintRoll.updateMatListCtrl debugFuncSrc:"[itmFadeMat]"
				)
				
				on itmDupeMat picked do 
				(
					editMat = gRsCollPaintTool.cloneMat matDef
					
					setCtrlsToMat editMat
					RsCollisionMaterialPaintRoll.updateMatListCtrl debugFuncSrc:"[itmDupeMat]"
				)
				
				on itmRemMat picked do 
				(
					-- Remove material from object:
					gRsCollPaintTool.applyMat (RsCollPaintProcMatData()) matDef.faces
					gRsCollPaintTool.hasPendingChanges = True
					
					-- Regenerate rollout's list:
					RsCollisionMaterialPaintRoll.updateMatListCtrl debugFuncSrc:"[itmRemMat]"
				)
				
				on itmDelMat picked do 
				(
					if (matDef == RsCollisionMaterialPaintRoll.editMat) do 
					(
						RsCollisionMaterialPaintRoll.editMat = undefined
					)
					
					-- Remove material from object:
					gRsCollPaintTool.applyMat (RsCollPaintProcMatData()) matDef.faces
					gRsCollPaintTool.hasPendingChanges = True

					-- Delete entry from main material list:
					local matDefNum = findItem gRsCollPaintTool.matDefList matDef
					if (matDefNum != 0) do 
					(
						deleteItem gRsCollPaintTool.matDefList matDefNum
					)
					
					-- Regenerate rollout's list:
					RsCollisionMaterialPaintRoll.updateMatListCtrl debugFuncSrc:"[itmDelMat]"
				)
				
				on itmDelUnusedMats picked do 
				(
					RsCollisionMaterialPaintRoll.editMat = undefined
					
					gRsCollPaintTool.matDefList = for mat in gRsCollPaintTool.matDefList where (mat.faces.numberSet != 0) collect mat
					
					-- Regenerate rollout's list:
					RsCollisionMaterialPaintRoll.updateMatListCtrl debugFuncSrc:"[itmDelUnusedMats]"
				)
				
				fn setLocked val = 
				(
					for matDef in gRsCollPaintTool.matDefList where (matDef.procNum != 0) do 
					(
						matDef.isLocked = val
					)
					
					RsCollisionMaterialPaintRoll.updateMatListCtrl debugFuncSrc:"[setLocked]"
				)
				
				on itmLockMats picked do 
				(
					setLocked true
				)
				
				on itmUnlockMats picked do 
				(
					setLocked false
				)
				
				on RSmenu_collPaint open do 
				(					
					matDef = RsCollisionMaterialPaintRoll.clickedMat
					obj = gRsCollPaintTool.currentObj
					objOp = gRsCollPaintTool.currentObjOp
					
					local newName = copy matDef.name

					if (matDef.matNameCount > 1) do 
					(
						append newName (" (" + matDef.matNameIdx as string + " of " + matDef.matNameCount as string + ")")
					)
					
					itmName.text = newName
					
					itmSelFaces.enabled = filterMatIsUsed()
					itmRemMat.enabled = filterMatNotUsedNotNone()
					itmDelMat.enabled = filterMatNotTopNone()
					itmFadeMat.enabled = filterMatIsUsed()
					
					-- Only enabled lock/unlock options if there are valid materials listed for these commands:
					local canUnlock = false
					local canLock = false
					for matDef in gRsCollPaintTool.matDefList where (matDef.procNum != 0) while not (canUnlock and canLock) do 
					(
						if matDef.isLocked then 
						(
							canUnlock = true
						)
						else 
						(
							canLock = true
						)
					)
					
					itmLockMats.enabled = canLock
					itmUnlockMats.enabled = canUnlock
					
					-- Clear viewport-outline data, otherwise it may stay up when mouse has moved:
					gRsCollPaintTool.paintOutlineMat = undefined
					gRsCollPaintTool.paintOutlineFaces = #()
				)
			)
			popUpMenu RSmenu_collPaint
		)
		else 
		(
			-- Ignore left-clicks to data-column:
			if (arg.columnindex == dataDisplayColIdx) do 
			(
				matListCtrl.ClearSelection()
				return false
			)
			
			case arg.columnindex of 
			(
				dataEditColIdx: -- "Edit"
				(
					-- Don't allow edit-clicks on top None row:
					if (rowData.procNum == 0) and (rowData.matNameIdx == 1) do 
					(
						return false
					)
					
					if (editMat == undefined) or (rowData.dataHash != editMat.dataHash) then 
					(
						editMat = rowData
						setCtrlsToMat rowData
					)
					else 
					(
						editMat = undefined
					)
					
					matListCtrl.ClearSelection()
					matListCtrl.invalidate()
				)
				sendToListColIdx: -- ">" (get material edits from controls, apply to this material)
				(
					-- Don't allow edits to top None row:
					if (rowData.procNum == 0) and (rowData.matNameIdx == 1) do 
					(
						return false
					)
					
					local getMat = getMatFromCtrls()
					
					local oldDataHash = rowData.dataHash
					
					rowData.replaceWith (getMatFromCtrls())

					matListCtrl.ClearSelection()
					
					if (rowData.dataHash != oldDataHash) do 
					(
						local applyThisMat = rowData
						local applyFaces = rowData.faces
						
						local matDefList = gRsCollPaintTool.matDefList
						local dataHashes = gRsCollPaintTool.dataHashes
						
						local oldMatNum = findItem dataHashes oldDataHash
						
						-- Update the list-material's hash:
						local newDataHash = rowData.setDataHash()
						
						-- Find material with same hash as edited material, and remove duplicate if found:
						local existingMatNum = findItem dataHashes newDataHash
						
						if (existingMatNum != 0) and (oldDataHash != newDataHash) and (oldMatNum != existingMatNum) do 
						(
							applyThisMat = matDefList[existingMatNum]
							applyFaces += applyThisMat.faces
							
							deleteItem matDefList oldMatNum
							deleteItem dataHashes oldMatNum
						)
						
						gRsCollPaintTool.applyMat applyThisMat rowData.faces
						gRsCollPaintTool.hasPendingChanges = True
						updateMatListCtrl debugFuncSrc:"[sendToListCol]"
						
						matListCtrl.invalidate()
					)
					
					editMat = rowData
				)
				matPaintColIdx: -- "Paint"
				(
					undo off 
					
					-- StartTool doesn't work right when triggered from this control, the user has to manually give viewport focus...
					-- This hacky method does so indirectly by activating a timer instead.
					paintMat = rowData
					paintMatTicker.active = true
				)
				lockMatColIdx: -- Select Material tickybox:
				(
					if (rowData.procNum != 0) do 
					(
						rowData.isLocked = not rowData.isLocked
					)
				)
			)
		)
	)
	
	fn startPaintProc = 
	(
		undo off
		
		-- Stop material-edit mode:
		if (editMat != undefined) do 
		(
			editMat = undefined
			matListCtrl.invalidate()
		)
		
		if gRsCollPaintTool.debugPrint do 
			(format "startPaintProc %\n" RsCollisionMaterialPaintRoll.paintBtnPressed)
		
		-- Define Paint Procedural tool:
		tool RsPaintProcMats 
		(
			local obj, isPoly, rayMesh, triToPolyList, getFaceFunc, getVertFunc
			local paintedFaces = #{}
			local setCtrlsToMats, saveToChanFunc
			local subChans = #{1..3}
			local dontSet = #{}
			local useSubObjLevel
			local fullChannel = true
			local paintMat
			
			on start do 
			(
				if gRsCollPaintTool.debugPrint do 
					(format "RsPaintProcMats START\n")
				
				obj = gRsCollPaintTool.currentObj
				
				suspendEditing()
				
				registerRedrawViewsCallback gRsCollPaintTool.procPaintViewPortDraw
				paintMat = RsCollisionMaterialPaintRoll.paintMat
				
				if isValidNode obj then 
				(
					isPoly = gRsCollPaintTool.isPoly
					triToPolyList = gRsCollPaintTool.triToPolyList
					
					getFaceFunc = gRsCollPaintTool.getFaceFunc
					getVertFunc = gRsCollPaintTool.getVertFunc
					
					useSubObjLevel = subobjectLevel
					
					setCtrlsToMats = RsCollisionMaterialPaintRoll.setCtrlsToMats

					local matMatchFunc
					
					case RsCollisionMaterialPaintRoll.paintBtnPressed of 
					(
						#procType:
						(
							matMatchFunc = fn matMatch v1 v2 = (v1.procNum == v2.procNum)
							saveToChanFunc = gRsCollPaintTool.saveToChanA
						)
						#scaleZ:
						(
							matMatchFunc = fn matMatch v1 v2 = (v1.scaleZIdx == v2.scaleZIdx)
							subChans = #{1}
							saveToChanFunc = gRsCollPaintTool.saveToChanB
						)
						#scaleXY:
						(
							matMatchFunc = fn matMatch v1 v2 = (v1.scaleXYIdx == v2.scaleXYIdx)
							subChans = #{2}
							saveToChanFunc = gRsCollPaintTool.saveToChanB
						)
						#density:
						(
							matMatchFunc = fn matMatch v1 v2 = (v1.densityIdx == v2.densityIdx)
							subChans = #{3}
							saveToChanFunc = gRsCollPaintTool.saveToChanB
						)
						#tint:
						(
							matMatchFunc = fn matMatch v1 v2 = (v1.tint == v2.tint)
							saveToChanFunc = gRsCollPaintTool.saveToChanC
						)
						default:
						(
							matMatchFunc = fn matMatch v1 v2 = (v1.dataHash == v2.dataHash)
							saveToChanFunc = gRsCollPaintTool.saveToChanABC
						)
					)
					
					gRsCollPaintTool.paintOutlineFaces = #()

					-- Add face-data for matching matDefs to face-highlight list, and the list of faces that don't need to be changed:
					for matDef in gRsCollPaintTool.matDefList where (matMatchFunc matDef paintMat) do 
					(
						paintedFaces += matDef.faces
						
						gRsCollPaintTool.addMatFacesToOutlines matDef
					)
					
					dontSet = (#{1,2,3} - subChans)
					
					rayMesh = RayMeshGridIntersect()
					rayMesh.initialize 10
					rayMesh.addNode obj
					rayMesh.buildGrid()
				)
				else #stop
			)
			
			local clicking = true
			local doUpdate = false
			
			fn updateView = 
			(
				--if doUpdate do 
				(
					gRsCollPaintTool.updateViewChannel()
					
					-- Ensure that model-changes have completed:
					if isPoly then 
					(
						polyOp.CollapseDeadStructs obj
					)
					else 
					(
						update obj.mesh
					)

					gRsCollPaintTool.genProcPreviewData updateData:true debugFuncSrc:"[updateView]" triToPolyList:triToPolyList
				)
			)

			on freeMove do 
			(
				if not isValidNode obj do #stop
			)
			
			on mouseMove clickNum do 
			(				
				if isValidNode obj then 
				(
					if mouse.buttonStates[1] do 
					(
						if (subobjectLevel != useSubObjLevel) do 
						(
							subobjectLevel = useSubObjLevel
						)
						
						local mouseRay = MapScreenToWorldRay Mouse.Pos
						rayMesh.IntersectRay mouseRay.pos mouseRay.dir false

						local triIdx = rayMesh.getClosestHit()
						local triFace = rayMesh.getHitFace triIdx
						
						if (triFace != 0) do 
						(
							local hitFace = if isPoly then triToPolyList[triFace] else triFace
							
							if not paintedFaces[hitFace] do 
							(
								paintedFaces[hitFace] = true
								
								-- Add face-data to face-highlight list:
								local faceVerts = getFaceFunc obj hitFace
								local vertPosList = for vertNum in faceVerts collect (getVertFunc obj vertNum)
								append gRsCollPaintTool.paintOutlineFaces vertPosList

								-- Uses the saveToChan function chosen by On Start.  Different functions will use different arguments from this set.
								saveToChanFunc faces:#{hitFace} updatePreview:false subChans:subChans dontSet:dontSet matDef:paintMat allowSuspend:false
								
								gRsCollPaintTool.hasPendingChanges = True
								updateCtrlsFromStruct()
							)
						)
						
						doUpdate = true
						
						updateView()
					)
				)
				else #stop
			)
			
			on mousePoint clickNum do 
			(
				if not isValidNode obj do 
				(
					#stop
				)
			)
			
			on stop do 
			(
				if gRsCollPaintTool.debugPrint do 
					(format "RsPaintProcMats STOP\n")
				
				unregisterRedrawViewsCallback gRsCollPaintTool.procPaintViewPortDraw
				
				gRsCollPaintTool.paintOutlineFaces = #()
				RsCollisionMaterialPaintRoll.paintMat = undefined
				RsCollisionMaterialPaintRoll.updateMatListCtrl debugFuncSrc:"[RsPaintProcMats STOP]"
				
				--updateView()				
				
				resumeEditing()
			)
		)
		
		gRsCollPaintTool.setupProcCallbacks()
		gRsCollPaintTool.updateCallback.enabled = false
		
		local edgeFacesWas = viewport.GetShowEdgeFaces()
		viewport.SetShowEdgeFaces true
		
		local subobjectLevelWas = subobjectLevel
		subobjectLevel = case gRsCollPaintTool.currentObjOp of 
		(
			polyOp:4
			meshOp:3
		)
		
		-- Start Paint Procedural tool:
		undo "paint procedurals" on 
		(
			startTool RsPaintProcMats
		)
		
		-- Clean up after tool finishes:
		if (viewport.GetShowEdgeFaces() != edgeFacesWas) do 
		(
			viewport.SetShowEdgeFaces edgeFacesWas
		)
		
		if (subobjectLevel != subobjectLevelWas) do 
		(
			subobjectLevel = subobjectLevelWas
		)
		
		if (gRsCollPaintTool.updateCallback == undefined) then 
		(
			gRsCollPaintTool.setupProcCallbacks()
		)
		else 
		(
			gRsCollPaintTool.updateCallback.enabled = true
		)
		
		clearUndoBuffer()
	)
	
	-- Starting this timer will trigger the material-paint:
	on paintMatTicker tick do 
	(
		paintMatTicker.active = false
		
		paintBtnPressed = #material
		startPaintProc()
	)
	
	fn applyChanges = 
	(
		gRsCollPaintTool.applyChanges()
		updateCtrlsFromStruct()
	)
	
	fn discardChanges = 
	(
		gRsCollPaintTool.discardChanges()
		updateCtrlsFromStruct()
	)
	
	fn objSelectionEvent = 
	(
		if RsCollisionMaterialPaintRoll.open then 
		(
			local deactivate = true
			
			local obj = gRsCollPaintTool.currentObj
			
			-- Set to true if changes have been made, or non-locked materials are listed:
			local unappliedChanges = gRsCollPaintTool.hasPendingChanges and (isValidNode obj)

			for n = 0 to (matListCtrl.rows.count - 1) while not unappliedChanges do 
			(
				local matTag = matListCtrl.rows.item[n].tag
				
				if (matTag != undefined) do 
				(
					local matDef = matTag.value
					
					if (matDef != undefined) and (matDef.procNum != 0) and (not matDef.isLocked) do 
					(
						unappliedChanges = true
					)
				)
			)
			
			-- Don't query if object is invalid:
			if (isValidNode obj) and unappliedChanges do 
			(
				if ((selection as array)[1] != obj) do 
				(
					local errorText = 
					
					if not (queryBox "Do you want to change object selection?\n\nThis will discard unapplied changes, and will clear any non-locked materials!" title:"Query: Discard changes?") do 
					(
						callbacks.removeScripts id:#rsProcObjSelect
						select obj
						deactivate = false
						callbacks.addscript #selectionSetChanged "RsCollisionMaterialPaintRoll.objSelectionEvent()" id:#rsProcObjSelect
					)
				)
			)
			
			if deactivate do 
			(
				deactivateEdit()
			)
		)			
		else  
		(
			callbacks.removeScripts id:#rsProcObjSelect
		)
	)
	
	fn fileSaveEvent params = 
	(
		-- Don't allow AutoBackup to trigger this:
		if (params[1] == 3) do return false
		
		if RsCollisionMaterialPaintRoll.open then 
		(
			local obj = gRsCollPaintTool.currentObj
			
			if gRsCollPaintTool.hasPendingChanges and (isValidNode obj) do 
			(
				if (queryBox "Do you want to apply Procedural Painter changes before saving?" title:"Query: Apply changes?") then 
				(
					applyChanges()
				)
				else 
				(
					deactivateEdit()
				)
			)
		)			
		else  
		(
			callbacks.removeScripts id:#rsProcObjFileChange
		)
	)
	
	fn fileChangeEvent = 
	(
		if RsCollisionMaterialPaintRoll.open then 
		(
			if gRsCollPaintTool.editIsActive do 
			(
				deactivateEdit revert:False
			)
		)			
		else  
		(
			callbacks.removeScripts id:#rsProcObjFileChange
		)
	)
	
	fn setEditState newState =
	(
		if newState then 
		(
			activateEdit()
		)
		else 
		(
			if (not gRsCollPaintTool.hasPendingChanges) or (queryBox "Are you sure?\n\nThis will discard unapplied changes!" title:"Query: Discard changes?") then 
			(
				deactivateEdit()
			)
			else (gRsCollPaintTool.editIsActive = true)
		)
		
		updateCtrlsFromStruct()
	)
	
	on btnEdit changed newState do 
	(
		setEditState newState
	)
	
	on btnApply pressed do 
	(
		applyChanges()
	)
	
	on btnCancel pressed do 
	(
		discardChanges()
	)
	
	on chkProcDisplay changed state do 
	(
		chooseRenderLevel.enabled = state
		gRsCollPaintTool.renderProcObjs = state
		
		if state then 
		(
			gRsCollPaintTool.startProcDisplay()
		)
		else 
		(
			gRsCollPaintTool.clearCallbacks clearPreview:true
		)
	)
	
	fn viewColourBtnChanged num state = 
	(
		if gRsCollPaintTool.debugPrint do 
			(format "viewColourBtnChanged % %\n" num state)
		
		viewColourCtrls.state = false
		
		if (num <= 4) do 
		(
			viewColourCtrls[num].state = state
		)
		
		gRsCollPaintTool.setVertColView num state
	)
	
	fn paintValueBtnChanged valName state = 
	(
		if gRsCollPaintTool.debugPrint do 
			(format "paintValueBtnChanged % %\n" valName state)

		paintValueCtrls.state = false
		btnPaintProcType.enabled = true
		
		local valNum = findItem paintValueNames valName
		paintValueCtrls[valNum].state = state
		
		local obj = gRsCollPaintTool.currentObj
		if not isValidNode obj do return false
			
		-- If a view-button is currently pressed, and it's not for the requested paint-mode, change to the relevant view-mode:
		local viewCtrlsActive = (for n = 1 to viewColourCtrls.count where viewColourCtrls[n].checked collect n) as bitarray
		if (viewCtrlsActive.numberSet != 0) do 
		(
			if not viewCtrlsActive[valNum] do 
			(
				viewColourBtnChanged valNum true
			)
		)
			
		if state do 
		(
			paintMat = getMatFromCtrls allCtrls:true
			paintBtnPressed = valName
			startPaintProc()
		)
		
		paintValueCtrls.state = false
	)
		
	on btnViewScaleZ 		changed state do (viewColourBtnChanged 1 state)
	on btnViewScaleXY	changed state do (viewColourBtnChanged 2 state)
	on btnViewDensity 		changed state do (viewColourBtnChanged 3 state)
	on btnViewTint 			changed state do (viewColourBtnChanged 4 state)
	
	on btnPaintProcType	changed state do (paintValueBtnChanged #procType state)
	on btnPaintScaleZ 		changed state do (paintValueBtnChanged #scaleZ state)
	on btnPaintScaleXY	changed state do (paintValueBtnChanged #scaleXY state)
	on btnPaintDensity 		changed state do (paintValueBtnChanged #density state)
	on btnPaintTint 			changed state do (paintValueBtnChanged #tint state)
	
	fn updateFromCtrlsIfEditing = 
	(
		local retVal = false
		
		-- Replace editMat with new settings, if they change anything:
		if (editMat != undefined) do 
		(
			local newMatDef = getMatFromCtrls()
			--format "% -> %\n" newMatDef.dataHash editMat.dataHash
			
			-- Are controls different to edit-material?
			if (newMatDef.dataHash != editMat.dataHash) do 
			(
				editMat.replaceWith newMatDef
				
				if (editMat.faces.numberSet == 0) then 
				(
					updateMatListCtrl debugFuncSrc:"[updateFromCtrlsIfEditing]"
				)
				else 
				(
					gRsCollPaintTool.saveToChanABC faces:editMat.faces matDef:editMat
					gRsCollPaintTool.updateViewChannel()
					
					gRsCollPaintTool.hasPendingChanges = True
					updateCtrlsFromStruct()
				)

				retVal = true
			)
		)
		
		return retVal
	)
	
	on lstProcTypes selected val do 
	(
		-- Set controls to defaults for new proctype:
		local newMatDef = gRsCollPaintTool.getDefaultProc lstProcTypes.selected
		setCtrlsToMat newMatDef
		
		if updateFromCtrlsIfEditing() do 
		(
			setFocus lstProcTypes
		)
	)
	
	fn changeViewChan num = 
	(
		if (gRsCollPaintTool.vertColViewState != 0) do 
		(
			viewColourBtnChanged num true
		)
	)

	fn valueChanBCtrlChanged num = 
	(
		paintValueCtrls[num].enabled = true
		
		if updateFromCtrlsIfEditing() do 
		(
			setFocus valueListCtrls[num]
		)
	)
	
	on lstScaleZ 		selected val do (valueChanBCtrlChanged 1)
	on lstScaleXY 	selected val do (valueChanBCtrlChanged 2)
	on lstDensity 		selected val do (valueChanBCtrlChanged 3)
	
	on btnTintColour click do 
	(
		local startColour = if (currentColour == undefined) then white else currentColour
		local newColour = colorPickerDlg startColour "Pick Tint Colour:"
		
		if (newColour != undefined) do 
		(
			btnPaintTint.enabled = true; 
			
			btnTintColour.bitmap = bitmap 1 1 color:newColour
			currentColour = (newColour as point3)
		)
		
		updateFromCtrlsIfEditing()
	)
	
	-- Turn tint-override channel on/off:
	on chkDefaultTint changed val do 
	(
		gRsCollPaintTool.defaultTint = val
		btnTintColour.enabled = not val
		
		if val then 
		(
			local baseObj = gRsCollPaintTool.currentObj.baseObject
			local objOp = gRsCollPaintTool.currentObjOp
			local tintChan = gRsCollPaintTool.workingChannels[3]
			
			-- Turn off tint-channel:
			objOp.setMapSupport baseObj tintChan false
			gRsCollPaintTool.hasPendingChanges = True
			
			setCtrlsToMats()
			gRsCollPaintTool.genProcPreviewData debugFuncSrc:"[chkDefaultTint changed (set default/turn off tint)]"
		)
		else 
		(
			-- This will default tint-channel to white:
			gRsCollPaintTool.saveToChanC matDef:(RsCollPaintProcMatData tint:(white as point3))
			gRsCollPaintTool.hasPendingChanges = True
			
			setCtrlsToMats()
			gRsCollPaintTool.genProcPreviewData getMatList:false debugFuncSrc:"[chkDefaultTint changed (not default/turn on tint)]"
		)
		
		updateCtrlsFromStruct()
	)
		
	on chooseRenderLevel changed val do 
	(
		gRsCollPaintTool.showModels = (val == 1)
		gRsCollPaintTool.showAsBoxes = (val == 2)
		gRsCollPaintTool.showAsSquares = (val == 3)
		gRsCollPaintTool.showAsMarkers = (val == 4)
		
		completeRedraw()
	)
	
	on btnXferToColl changed state do 
	(
		gRsCollPaintTool.applyGeometryToCollision selection		
		btnXferToColl.checked = false
		updateCtrlsFromStruct()
	)
	
	on btnXferFromColl changed state do 
	(
		gRsCollPaintTool.applyCollisionToGeometry selection		
		btnXferFromColl.checked = false
		updateCtrlsFromStruct()
	)
	
	on btnLiveLink changed state do
	(
		gRsCollPaintTool.liveLinkActive = state
		
		if state then
		(
			gRsCollPaintToolLive.OnConnect()
		)
		else
		(
			gRsCollPaintToolLive.OnDisconnect()
		)
	)
	
	on RsCollisionMaterialPaintRoll resized newSize do 
	(
		setMatListSize size:newSize
	)
	
	on RsCollisionMaterialPaintRoll open do 
	(
		banner.setup()
		
		gRsCollPaintTool.resetToolFlags()
		gRsCollPaintTool.toolIsOpen = True
		
		local sortedNames = deepCopy RsProceduralTypeData.names
		sort sortedNames
		
		lstProcTypes.items = sortedNames
		
		setCtrlsToMats()
		
		procCtrls.enabled = false
		
		setMatListSize()
		initMatListCtrl()
	)
	
	on RsCollisionMaterialPaintRoll close do 
	(
		gRsCollPaintTool.toolIsOpen = false
		
		if gRsCollPaintTool.hasPendingChanges and (isValidNode gRsCollPaintTool.currentObj) and (queryBox "Do you want to apply Procedural Painter changes before closing?" title:"Query: Apply changes?") then 
		(
			applyChanges()
		)
		
		-- Clear match-cache data:
		gRsCollPaintTool.clearCache()
		
		gRsCollPaintTool.restoreObjState()
		gRsCollPaintTool.clearCallbacks clearPreview:true
		gRsCollPaintToolLive.OnDisconnect()
		
		gRsCollPaintTool.resetToolFlags()
	)
)

-- Creates a Collision Paint window:
fn RsCreateCollMatPaintRoll = 
(
	try (destroyDialog ::RsCollisionMaterialPaintRoll) catch ()
	
	-- Load procedural data, reloading if previously loaded, to be sure data is clean:
	RsProcDataLoad reload:True
	
	-- Compile the custom dataGrid control, if required:
	RS_CustomDataGrid()
	
	try
	(
		createDialog RsCollisionMaterialPaintRoll style:#(#style_titlebar, #style_resizing, #style_sysmenu, #style_minimizebox, #style_maximizebox)
	)
	catch
	(
		RS_CustomDataGrid forceRecompile:true
		RsCreateCollMatPaintRoll()
	)
)

-- Open tool:
RsCreateCollMatPaintRoll()

if FALSE do 
(
	RsCollisionMaterialPaintRoll.activateEdit()
	pushprompt ""
)
