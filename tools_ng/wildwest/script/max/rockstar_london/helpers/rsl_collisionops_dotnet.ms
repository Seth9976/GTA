global init_RSL_CollisionOps
filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetUIOps.ms")
dotnet.loadAssembly (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\dll\\RGLExportHelpers.dll")


struct RSL_OBB
(
	size = [0,0,0],
	matrix
)

-- struct RSL_RexBoundFaceGroup
-- (
-- 	surfaceType,
-- 	faceArray
-- )

struct RSL_CollisionOps
(
	--=-=-=-=-=-=-=-=-=-=-=-=-= general variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	helpLink = "https://mp.rockstargames.com/index.php/Collision_Operations",
	localConfigINI = (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\helpers\\CollisionForm.ini"),
	rsNorthAttFile = (getdir #plugCfg + "rsnorth.att"),
	globalINIfile =  (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\config\\tex2col\\global.ini"),
	attributeDefinition = #("Name","Type"),
	attributeObjectArray = #(),
	rexBoundDefinition = #("Name"),
	rexBoundMaterialDefinition = #("Name","Type"),
	rexBoundObjectArray = #(),
	rexBoundMaterialArray = #(),
	collisionTypeAttributeArray = #(),
	currentTool,
	currentCreateControls,
	currentBoxPaddingControls,
	boxParameterArray = #(),
	percentPaddingArray = #(),
	newCollisionMesh,
	newCollisionMeshArray = #(),
	theObjects,
	rexbound = false,
	
	defaultRexBoundType = "CONCRETE",
	surfaceTextureArray = #(),
	
	changeType = "DEFAULT",
	attrIndex = getattrindex "Gta Collision" "Coll Type",
	attributeArray = #(),
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= dotNet control variables =-=-=-=-=-=-=-=-=-=-=-=-=--
	CollisionForm,mainTableLayout,
	createCheckButton,surfaceCheckButton,attributeCheckButton,rexBoundCheckButton,
	
	createTableLayout,createParametersGroup,statusLabel,
	boxTypeCheckButton,meshTypeCheckButton,sphereTypeCheckButton,cylinderTypeCheckButton,
	
	boxParametersTableLayout,bestAlignButton,useShortestAxis,offsetTypeCheckButton,percentTypeCheckButton,lockAxesButton,
	XPadding, YPadding, ZPadding,
	
	currentAttributeButton,selectAttributeForm,selectAttributeListView,makeCollisionButton,
	
	ignoreOpenEdgeCheckButton,convertToCollisionCheckButton,
	
	radiusNumeric,
	angleNumeric,
	paddingNumeric,
	
	textureList,surfaceList,
	
	attributeListView,attributeTypeLabel,attributeParentLabel,changeAttributeButton,selectColMeshButton,convertToRexBoundButton,
	changeForm,changeListBox,assignAttributeButton,
	
	convertToRexForm,rexBasicCheckButton,rexAdvancedCheckButton,
	
	rexBoundListView,rexBoundParentLabel,convertToAttributeButton,rexBoundMaterialLabel,RexBoundMaterialListView,changeRexAttribute,
	
	--=-=-=-=-=-=-=-=-=-=-=-=-= Script Start =-=-=-=-=-=-=-=-=-=-=-=-=--
	fn loadProgress =
	(
		processForm = dotNetObject "MaxCustomControls.MaxForm"
		processForm.Size = dotNetObject "System.Drawing.Size" 138 20
		processForm.MinimumSize = dotNetObject "System.Drawing.Size" 139 20
		processForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		processForm.FormBorderStyle = (dotNetClass "System.Windows.Forms.FormBorderStyle").None--FixedToolWindow
		processForm.Name = "loadProgress"
		processForm.Text = "Collecting Textures"
		processForm.ShowInTaskbar = False
		processForm.UseWaitCursor = true
		processForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		processForm.Location = dotNetObject "System.Drawing.Point" (CollisionForm.location.x + 2) (CollisionForm.location.y + (CollisionForm.height - 21))
		
		progress1 = dotNetObject "progressBar"
		progress1.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		progress1.Style = (dotNetClass "System.Windows.Forms.ProgressBarStyle").Continuous
		progress1.BackColor = controlColour_dark2
		progress1.ForeColor = (DotNetClass "System.Drawing.Color").YellowGreen
		progress1.Margin = dotNetObject "System.Windows.Forms.Padding" 0
		
		processForm.Controls.Add progress1
		
		processForm.ShowModeless()
		
		progress1.Value = 0.0
		
	),
	
	fn readLocalConfigINI =
	(
		local INIFile = getFiles localConfigINI
		
		if INIFile.count > 0 then
		(
			local formPosition = readValue ((getINISetting localConfigINI "Main" "Position") as stringStream)
			
			CollisionForm.location.x = formPosition.x
			CollisionForm.location.y = formPosition.y
		)
	),
	
	fn writeLocalConfigINI =
	(
		local INIFile = getFiles localConfigINI
		
		if INIFile.count == 0 then
		(
			local newFile = createFile localConfigINI
			close newFile
		)
		
		setINISetting localConfigINI "Main" "Position" ([CollisionForm.location.x,CollisionForm.location.y] as string)
	),
	
	fn readMaterialDat =
	(
		local dataStream = openFile rsNorthAttFile
		
		if dataStream != undefined then
		(
			skipToString dataStream "startui \"Gta Collision\" #editing \"Gta Collision\""
			skipToString dataStream "tlist 367 \""
			
			local line = (readDelimitedString dataStream "\"")
			
			collisionTypeAttributeArray = filterString line ","
			
			sort collisionTypeAttributeArray
		)
	),
	
	fn getCollisionTypeAttribute object =
	(
		local result = getattr object attrIndex
	),
	
	fn getCollisionTypeRexBound material =
	(
		local result = RexGetCollisionName material
	),

	fn initListView lv attributeDefinition header:undefined = -- initialises the dotNet list view and sets up the layout based on the items in the attributeDefinition array
	(
		lv.columns.Clear()
		
		if header == undefined then
		(
			lv.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable --Nonclickable
		)
		else
		(
			lv.HeaderStyle = header
		)
		lv.view = (dotNetClass "System.Windows.Forms.View").Details
		lv.fullRowSelect = true
		lv.HideSelection = false
		
		for definition in attributeDefinition do
		(
			lv.columns.add definition (lv.width - 4)
		)
	),
	
	fn getRexBoundMaterial object =
	(
		local result = "NO        "
		
		if (classOf object) == Col_Mesh then
		(
			if (classOf object.material) == RexBoundMtl then
			(
				result = "YES        "
			)
		)
		else
		(
			result = "NULL       "
		)
		
		result
	),
	
	fn populateListView lv array = -- populates the dotNet list view using items from the surfaceTypes array
	(
		lv.Items.Clear()
		
		local listViewRange = #()
		local width1 = 0
		local width2 = 0
		local width3 = 0
		
		for i = 1 to array.count do
		(
			local name = array[i].name
			local parent = array[i].parent
			local type = (getCollisionTypeAttribute array[i])
			local material = (getRexBoundMaterial array[i])
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			listItem.Tag = dotNetMXSValue array[i]
			
-- 			local subItem = listItem.SubItems.add parent.name
-- 			subItem.Tag = dotNetMXSValue parent
			
			local subItem = listItem.SubItems.add type
			
			local subItem = listItem.SubItems.add material
			
			append listViewRange listItem
			
			local nameWidth = (GetTextExtent name).x
			if nameWidth > width1 then width1 = nameWidth
-- 			
-- 			local parentWidth = (GetTextExtent parent.name).x
-- 			if parentWidth > width2 then width2 = parentWidth
-- 			
-- 			local typeWidth = (GetTextExtent type).x
-- 			if typeWidth > width3 then width3 = typeWidth
		)
		
		lv.columns.Item[0].width = width1 + ((width1 as float) * 0.20)
		
		if attributeCheckButton.checked then
		(
			lv.columns.Item[1].width = (lv.width - lv.columns.Item[0].width) - 4
		)
-- 		lv.columns.Item[2].width = width3 + ((width2 as float) * 0.20)
-- 		lv.columns.Item[3].width = (lv.width - (lv.columns.Item[0].width + lv.columns.Item[1].width + lv.columns.Item[2].width)) - 4
		
		lv.Items.AddRange listViewRange
	),
	
	fn populateMaterialListView lv array = -- populates the dotNet list view using items from the surfaceTypes array
	(
		lv.Items.Clear()
		
		local listViewRange = #()
		local width1 = 0
		
		for i = 1 to array.count do
		(
			local name = array[i].name
			local type = (getCollisionTypeRexBound array[i])
			
			local listItem = dotNetObject "System.Windows.Forms.ListViewItem" name
			listItem.Tag = dotNetMXSValue array[i]
			
			local subItem = listItem.SubItems.add type
			
			append listViewRange listItem
			
			local nameWidth = (GetTextExtent name).x
			if nameWidth > width1 then width1 = nameWidth
		)
		
		lv.columns.Item[0].width = width1 + ((width1 as float) * 0.20)
		lv.columns.Item[1].width = (lv.width - lv.columns.Item[0].width) - 4
		
		lv.Items.AddRange listViewRange
	),
	
	fn isRexbound material =
	(
		case (classOf material) of
		(
			default:(rexbound = false)
			multimaterial:
			(
				for i = 1 to material.materialList.count do
				(
					local subMaterial = material.materialList[i]
					
					isRexBound subMaterial
				)
			)
			RexBoundMtl:
			(
				rexbound = true
			)
		)
		
		rexbound
	),
	
	mapped fn gatherAttributeObjects object =
	(
		rexbound = false
		
		if (getAttrClass object) == "Gta Collision" and not (isRexbound object.material) then
		(
			append attributeObjectArray object 
		)
	),
	
	mapped fn gatherRexBoundObjects object =
	(
		rexbound = false
		
		if (getAttrClass object) == "Gta Collision" and (isRexbound object.material) then
		(
			append rexBoundObjectArray object 
		)
	),
	
	fn gatherRexBoundMaterials material =
	(
		case (classOf material) of
		(
			default:
			(
				print (classOf material)
			)
			rexBoundMtl:
			(
				append rexBoundMaterialArray material
			)
			multiMaterial:
			(
				for i = 1 to material.materialList.count do
				(
					local subMaterial = material.materialList[i]
					
					gatherRexBoundMaterials subMaterial
				)
			)
		)
	),
	
	mapped fn gatherTypes object =
	(
		local type = getAttr object attrIndex
		
		appendIfUnique attributeArray type
	),
	
	fn compareTypeAttribute v1 v2 =
	(
		n1 = (getAttr v1 attrIndex) as name
		n2 =  (getAttr v2 attrIndex) as name
		
		case of
		(
			(n1 > n2): 1
			(n1 < n2): -1
			default:0
		)
	),
	
	fn compareTypeRex v1 v2 =
	(
		n1 = (RexGetCollisionName v1) as name
		n2 =  (RexGetCollisionName v2) as name
		
		case of
		(
			(n1 > n2): 1
			(n1 < n2): -1
			default:0
		)
	),	
	fn isColMesh object:undefined array:undefined =
	(
		local result = true
		
		if object != undefined then
		(
			result = classOf object == col_mesh
		)
		
		if array != undefined then
		(
			for item in array do
			(
				if (classOf item) != col_mesh then
				(
					result = false
				)
			)				
		)
		
		result
	),
	
	fn convertToRexBoundBasic object type =
	(
		local index = findItem collisionTypeAttributeArray (toUpper type)
		local okToContinue = true
		
		if index == 0 then
		(
			okToContinue = queryBox ((toUpper type) + " has not been found in the att file. The collision type will be set to DEFAULT. Do you want to continue?") title:"Warning..."
			
			type = "DEFAULT"
		)
		
		if okToContinue then
		(
			col2Mesh object
			
			local newRexBoundMaterial = rexBoundMtl()
			
			RexSetCollisionName newRexBoundMaterial (toUpper type)
			
			object.material = newRexBoundMaterial
			
			mesh2Col object
			
			attributeObjectArray = #()
			gatherAttributeObjects objects
			
			attributeListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
			populateListView attributeListView attributeObjectArray
		)
	),
	
	fn findTypeInGroups surfaceType groupArray =
	(
		local result = 0
		
		for i = 1 to groupArray.count do 
		(
			if (stricmp groupArray[i].surfaceType surfaceType) == 0 then
			(
				result = i
			)
		)
		
		result
	),
	
	fn getDiffuseTexture material =
	(
		local result
		local diffuseTexture
		
		case (classOf material) of
		(
			Rage_Shader:
			(
				diffuseTexture = getSubTexmap material 1
			)
			Standardmaterial:
			(
				diffuseTexture = getSubTexmap material 2
			)
		)
		
		if diffuseTexture != undefined and diffuseTexture.filename != undefined then
		(
			result = getFilenameFile diffuseTexture.filename
		)
		
		result
	),
	
	fn getTypeByTexture name =
	(
		local result = getINISetting globalINIfile "match" Name
		
		format "% : %\n" name result
		
		if result == "" then result = defaultRexBoundType
		
		result
	),
	
	fn getFaceGroups object =
	(
		local result = #()
		local material = object.parent.material
		
		case (classOf material) of
		(
			Rage_Shader:
			(
				local texture = getDiffuseTexture material
				local surfaceType = defaultRexBoundType
				
				if texture != undefined then
				(
					local surfaceType = getTypeByTexture texture
				)
				
				append result (dataPair surfaceType:surfaceType faceArray:(for face in object.faces collect face.index))
			)
			Multimaterial:
			(
				local teshMesh = convertToMesh (copy object.parent)
				
				for face in object.faces do 
				(
					local surfaceType = defaultRexBoundType
					
					local normal = getFaceNormal object face.index
					local pos = (meshop.getFaceCenter object face.index) + (normal * 10)
					local dir = -normal
					local fRay = ray pos dir
					
					local hitTest = IntersectRayEx teshMesh fRay
					
					if hitTest != undefined then
					(
						local tIndex = hitTest[2]
						local ID = getFaceMatID teshMesh tIndex
						local mIndex = findItem material.materialIDList ID
						
						local texture = getDiffuseTexture material.materialList[mIndex]
						
						if texture != undefined then
						(
							surfaceType = getTypeByTexture texture
						)
					)
					
					local index = findTypeInGroups surfaceType result
					
					if index > 0 then
					(
						append result[index].faceArray face.index
					)
					else
					(
						append result (dataPair surfaceType:surfaceType faceArray:#(face.index))
					)
				)
				
				delete teshMesh
			)
		)
		
		result
	),
	
	fn convertToRexBoundAdvanced object =
	(
		if object.parent != undefined and (isValidNode object.parent) then
		(
			col2Mesh object
			
			
			local faceGroups = getFaceGroups object
			
			print faceGroups
			
			mesh2Col object
		)
	),
	
	fn getFacesByID object ID =
	(
		local result = #()
		
		for face in object.faces do
		(
			if (getFaceMatID object face.index) == ID then
			(
				append result face.index
			)
		)
		
		result
	),
	
	fn getMostUsedType object =
	(
		local result =  "DEFAULT"
		local material = object.material
		
		case (classOf material) of
		(
			default:
			(
				result =  "DEFAULT"
			)
			rexBoundMtl:
			(
				result = RexGetCollisionName material
			)
			multimaterial:
			(
				local IDArray = material.materialIDList
				local largestArea = 0
				local largestType = "DEFAULT"
				
				for i = 1 to material.materialList.count do
				(
					local subMaterial = material.materialList[i]
					local ID = IDArray[i]
					local currentType = "DEFAULT"
					local currentArea = 0
					
					if (classOf subMaterial) == rexBoundMtl then
					(
						currentType = RexGetCollisionName subMaterial
					)
					
					currentArea = meshop.getFaceArea object (getFacesByID object ID)
					
					if currentArea > largestArea then
					(
						largestArea = currentArea
						largestType = currentType
					)
				)
				
				result = largestType
			)
		)
		
		result
	),
	
	fn convertToAttribute object =
	(
		col2Mesh object
		
		local newType = toUpper (getMostUsedType object)
		local index = findItem collisionTypeAttributeArray newType
		local okToContinue = true
		
		if index == 0 then
		(
			okToContinue = queryBox (newType + " has not been found in the att file. The collision type will be set to DEFAULT. Do you want to continue?") title:"Warning..."
			
			newType = "DEFAULT"
		)
		
		if okToContinue then
		(
			object.material = undefined
			mesh2Col object
			
			setAttr object (getattrindex "Gta Collision" "Coll Type") newType
			
			rexBoundObjectArray = #()
			gatherRexBoundObjects objects
			initListView RexBoundListView rexBoundDefinition header:(dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
			populateListView RexBoundListView rexBoundObjectArray
			
			RexBoundMaterialListView.Clear()
		)
		else
		(
			mesh2Col object
		)
	),
	
	mapped fn calculateMaxMin pos &maximum &minimum =
	(
		if pos.x > maximum.x then maximum.x = pos.x
		if pos.y > maximum.y then maximum.y = pos.y
		if pos.z > maximum.z then maximum.z = pos.z
		
		if pos.x < minimum.x then minimum.x = pos.x
		if pos.y < minimum.y then minimum.y = pos.y
		if pos.z < minimum.z then minimum.z = pos.z
	),

	fn OBBFromAngle vertPositions rotation =
	(
		local maximum = [-999999999,-999999999,-999999999]
		local minimum = [999999999,999999999,999999999]
		
		calculateMaxMin vertPositions maximum minimum
		
		local size = (maximum - minimum)
		local center = ((maximum + minimum) * 0.5) * rotation
		local matrix = rotation as matrix3
		matrix.translation = center
		
		RSL_OBB size:size matrix:matrix
	),


	fn gatherVertextPositions object faceSelection =
	(
		local result
		
		case (classOf object.baseObject) of
		(
			editable_mesh:
			(
				result = for index in (meshOp.getVertsUsingFace object faceSelection) collect object.verts[index].pos
			)
			editable_poly:
			(
				result = for index in (polyOp.getVertsUsingFace object faceSelection) collect object.verts[index].pos
			)
		)
		
		result
	),

	fn findOBB object faceSelection angleStep maximumAngle baseMatrix =
	(
		local vertPositions = gatherVertextPositions object faceSelection
		local firstOBB = OBBFromAngle vertPositions (eulerToQuat (eulerAngles 0 0 0))
		
		local smallestOBB = firstOBB
		local smallestSize = smallestOBB.size.x + smallestOBB.size.y + smallestOBB.size.z
		
		for x = -maximumAngle to maximumAngle by angleStep do
		(
			for y = -maximumAngle to maximumAngle by angleStep do
			(
				for z = -maximumAngle to maximumAngle by angleStep do
				(
					local baseEuler = (baseMatrix as eulerAngles)
					local euler = eulerAngles x y z
					
					euler.x += baseEuler.x
					euler.y += baseEuler.y
					euler.z += baseEuler.z
					
					local quatRotation = eulerToQuat euler
					local currentVertPositions = (for pos in vertPositions collect (pos * (inverse quatRotation)))
					
					local currentOBB = (OBBFromAngle currentVertPositions quatRotation)
					local currentSize = currentOBB.size.x + currentOBB.size.y + currentOBB.size.z
					
					if currentSize < smallestSize then
					(
						smallestOBB = currentOBB
						smallestSize = currentSize
					)
				)
			)
		)
		
		smallestOBB
	),
	
	mapped fn plotBounds v object maxBounds minBounds =
	(
		if object.verts[v].pos.x > maxBounds.x then
		(
			maxBounds.x =  object.verts[v].pos.x
		)
		if  object.verts[v].pos.y > maxBounds.y then
		(
			maxBounds.y =  object.verts[v].pos.y
		)
		if  object.verts[v].pos.z > maxBounds.z then
		(
			maxBounds.z =  object.verts[v].pos.z
		)
		
		if  object.verts[v].pos.x < minBounds.x then
		(
			minBounds.x =  object.verts[v].pos.x
		)
		if  object.verts[v].pos.y < minBounds.y then
		(
			minBounds.y =  object.verts[v].pos.y
		)
		if  object.verts[v].pos.z < minBounds.z then
		(
			minBounds.z =  object.verts[v].pos.z
		)
	),
	
	fn decimalToFloat control =
	(
		local dValue = getProperty control #value asDotNetObject:true
		local fValue = (dotNetClass "System.Decimal").ToSingle dValue
	),
	
	fn makeBox object faceSelection =
	(
		local okToContinue = true
		local bound
		
		local paddingX = 0
		local paddingY = 0
		local paddingZ = 0
		
		local offsetX = 0
		local offsetY = 0
		local offsetZ = 0
		
		if offsetTypeCheckButton.checked then
		(
			paddingX = ((decimalToFloat boxParameterArray[1]) + (decimalToFloat boxParameterArray[2]))
			paddingY = ((decimalToFloat boxParameterArray[3]) + (decimalToFloat boxParameterArray[4]))
			paddingZ = ((decimalToFloat boxParameterArray[5]) + (decimalToFloat boxParameterArray[6]))
			
			offsetX = ((decimalToFloat boxParameterArray[2]) + -(decimalToFloat boxParameterArray[1])) * 0.5
			offsetY = ((decimalToFloat boxParameterArray[4]) + -(decimalToFloat boxParameterArray[3])) * 0.5
			offsetZ = ((decimalToFloat boxParameterArray[6]) + -(decimalToFloat boxParameterArray[5])) * 0.5
		)
		
		if bestAlignButton.checked then
		(
			bound = findOBB object faceSelection 10.0 90.0 (matrix3 1)
			bound = findOBB object faceSelection 2.0 10.0 bound.matrix
			bound = findOBB object faceSelection 0.5 2.0 bound.matrix
			
			if percentTypeCheckButton.checked then
			(
				bound.size.x = bound.size.x * (decimalToFloat percentPaddingArray[1]) / 100.0
				bound.size.y = bound.size.y * (decimalToFloat percentPaddingArray[2]) / 100.0
				bound.size.z = bound.size.z * (decimalToFloat percentPaddingArray[3]) / 100.0
			)
			else
			(
				bound.size.x += paddingX
				bound.size.y += paddingY
				bound.size.z += paddingZ
			)
			
			bound.matrix.row4 += [offsetX,offsetY,offsetZ]
		)
		else
		(
			local maxBounds = [-999999999999,-999999999999,-999999999999]
			local minBounds = [999999999999,999999999999,999999999999]
			local vertexArray
			
			case classOf object of
			(
				editable_mesh:
				(
					vertexArray = (meshOp.getVertsUsingFace object faceSelection) as array
				)
				editable_poly:
				(
					vertexArray = (polyOp.getVertsUsingFace object faceSelection) as array
				)
			)
			
			plotBounds vertexArray object maxBounds minBounds
			
			if percentTypeCheckButton.checked then
			(
				bound = RSL_OBB size:[(abs (maxBounds.x - minBounds.x)) * (decimalToFloat percentPaddingArray[1]) / 100.0, \
												(abs (maxBounds.y - minBounds.y)) * (decimalToFloat percentPaddingArray[2]) / 100.0, \
												(abs (maxBounds.z - minBounds.z)) * (decimalToFloat percentPaddingArray[3]) / 100.0]
				bound.matrix = transMatrix (((maxBounds + minBounds) * 0.5) + [offsetX,offsetY,offsetZ])
			)
			else
			(
				bound = RSL_OBB size:[(abs (maxBounds.x - minBounds.x)) + paddingX, (abs (maxBounds.y - minBounds.y)) + paddingY, (abs (maxBounds.z - minBounds.z)) + paddingZ]
				bound.matrix = transMatrix (((maxBounds + minBounds) * 0.5) + [offsetX,offsetY,offsetZ])
				
				if bound.size.x < 0 or bound.size.y < 0 or bound.size.z < 0 then
				(
					local errorString = stringStream ""
					
					format "One or more of the padding values is too high and the resulting mesh cannot be created.\n\n" to:errorString
					
					if bound.size.x < 0 then
					(
						format "Width (X) is:%. Change either +X or -X so that the width is greater than 0\n" boxWidth to:errorString
					)
					if bound.size.y < 0 then
					(
						format "Length (y) is:%. Change either +Y or -Y so that the length is greater than 0\n" boxLength to:errorString
					)
					if bound.size.z < 0 then
					(
						format "Height (Z) is:%. Change either +Z or -Z so that the height is greater than 0\n" boxHeight to:errorString
					)
					
					messageBox errorString title:"Error..."
					
					okToContinue = false
				)
			)
		)
		
		if okToContinue then
		(
			newCollisionMesh = Col_Box name:(uniqueName (object.name + " - colBox"))
			newCollisionMesh.wireColor = orange
			
			newCollisionMesh.transform = bound.matrix
			
			newCollisionMesh.length = bound.size.x * 0.5
			newCollisionMesh.width = bound.size.y * 0.5
			newCollisionMesh.height = bound.size.z * 0.5
			
			newCollisionMesh.parent = object
			
			setAttr newCollisionMesh attrIndex currentAttributeButton.Text
			
			append newCollisionMeshArray newCollisionMesh
		)
	),
	
	fn makeMesh object faceSelection =
	(
		case (classOf object) of
		(
			Editable_mesh:
			(
				newCollisionMesh = Editable_mesh name:(uniqueName (object.name + " - colMesh"))
				newCollisionMesh.transform = object.transform
				newCollisionMesh.mesh = meshOp.detachFaces object faceSelection delete:false asMesh:true
				
			)
			Editable_poly:
			(
				local name = (uniqueName (object.name + " - colMesh"))
				polyOp.detachFaces object faceSelection delete:false asNode:true name:name
				newCollisionMesh = getNodeByName name
			)
		)
		
		newCollisionMesh.material = undefined
		newCollisionMesh.showVertexColors = false
		newCollisionMesh.wireColor = orange
		
		newCollisionMesh.pivot = object.pivot
		newCollisionMesh.parent = object
		
		resetXForm newCollisionMesh
		convertTo newCollisionMesh Editable_poly
		
		local edgeArray = #()
		local currentAngle = (decimalToFloat angleNumeric)
		
		for edge in newCollisionMesh.edges do
		(
			local edgeFaces = (polyOp.getFacesUsingEdge newCollisionMesh edge) as array
			
			if edgeFaces.count == 2 then
			(
				local face1Normal = polyOp.getFaceNormal newCollisionMesh edgeFaces[1]
				local face2Normal = polyOp.getFaceNormal newCollisionMesh edgeFaces[2]
				
				local angle = acos (dot face1Normal face2Normal)
				
				if angle < currentAngle then
				(
					append edgeArray edge.index
				)
			)
		)
		
		polyOp.setEdgeSelection newCollisionMesh edgeArray
		
		newCollisionMesh.Remove selLevel:#Edge
		
		local vertArray = #()
		
		for vert in newCollisionMesh.verts do
		(
			local edges = (polyOp.getEdgesUsingVert newCollisionMesh vert) as array
			
			if edges.count == 2 then
			(
				local edge1Verts = (polyOp.getVertsUsingEdge newCollisionMesh edges[1]) as array
				local edge2Verts = (polyOp.getVertsUsingEdge newCollisionMesh edges[2]) as array
				
				local edge1Vector = normalize (newCollisionMesh.verts[edge1Verts[1]].pos - newCollisionMesh.verts[edge1Verts[2]].pos)
				local edge2Vector = normalize (newCollisionMesh.verts[edge2Verts[1]].pos - newCollisionMesh.verts[edge2Verts[2]].pos)
				
				local angle = acos (abs (dot edge1Vector edge2Vector))
				
				if angle < currentAngle then
				(
					append vertArray vert.index
				)
			)
		)
		
		polyOp.setVertSelection newCollisionMesh vertArray
		
		newCollisionMesh.Remove selLevel:#Vertex
		
		local okToConvert = true
		
		if not ignoreOpenEdgeCheckButton.checked then
		(
			local openEdges = (polyop.getOpenEdges newCollisionMesh) as array
			
			if openEdges.count > 0 then
			(
				local warningStream = stringStream ""
				
				format "There are holes in the collision mesh (open edges). This could be a problem for dynamic objects.\n" to:warningStream
				format "Do you want to continue? Pressing no will leave the new collision object as an editable poly." to:warningStream
				
				okToConvert = queryBox warningStream title:"Warning..."
				
				if not okToConvert then
				(
					convertToCollisionCheckButton.checked = false
					
					select newCollisionMesh
				)
			)
		)
		
		append newCollisionMeshArray newCollisionMesh
		
		if convertToCollisionCheckButton.checked and okToConvert then
		(
			mesh2col newCollisionMesh
			
			setAttr newCollisionMesh attrIndex currentAttributeButton.Text
		)
	),
	
	fn makeSphere object faceSelection =
	(
		local maxBounds = [-999999999999,-999999999999,-999999999999]
		local minBounds = [999999999999,999999999999,999999999999]
		local vertexArray
		
		case classOf object of
		(
			editable_mesh:
			(
				vertexArray = (meshOp.getVertsUsingFace object faceSelection) as array
			)
			editable_poly:
			(
				vertexArray = (polyOp.getVertsUsingFace object faceSelection) as array
			)
		)
		
		plotBounds vertexArray object maxBounds minBounds
		
		local bound = (maxBounds - minBounds) * 0.5
		local paddingR = (decimalToFloat radiusNumeric)
		local radius = bound.x
		
		if radius < bound.y then radius = bound.y
		if radius < bound.z then radius = bound.z
		
		radius += paddingR
		
		if radius < 0.0 then
		(
			messageBox "The radius is less than zero. Reduce the R Padding and try again." title:"Error..."
		)
		else
		(
			newCollisionMesh = Col_Sphere name:(uniqueName (object.name + " - ColSph"))
			
			newCollisionMesh.wireColor = orange
			
			newCollisionMesh.pos = (maxBounds + minBounds) * 0.5
			
			newCollisionMesh.radius = radius
			
			newCollisionMesh.parent = object
			
			setAttr newCollisionMesh attrIndex currentAttributeButton.Text
			
			append newCollisionMeshArray newCollisionMesh
		)
	),
	
	fn makeCylinder object faceSelection =
	(
		local okToContinue = true
		local bound
		local paddingFloat = (decimalToFloat paddingNumeric)
		
		if bestAlignButton.checked then
		(
			bound = findOBB object faceSelection 10.0 45.0 (matrix3 1)
			bound = findOBB object faceSelection 4.0 10.0 bound.matrix
			bound = findOBB object faceSelection 1.0 4.0 bound.matrix
			
			bound.size += paddingFloat
		)
		else
		(
			local maxBounds = [-999999999999,-999999999999,-999999999999]
			local minBounds = [999999999999,999999999999,999999999999]
			local vertexArray
			
			case classOf object of
			(
				editable_mesh:
				(
					vertexArray = (meshOp.getVertsUsingFace object faceSelection) as array
				)
				editable_poly:
				(
					vertexArray = (polyOp.getVertsUsingFace object faceSelection) as array
				)
			)
			
			plotBounds vertexArray object maxBounds minBounds
			
			bound = RSL_OBB size:[(abs (maxBounds.x - minBounds.x)) + paddingFloat, (abs (maxBounds.y - minBounds.y)) + paddingFloat, (abs (maxBounds.z - minBounds.z)) + paddingFloat]
			bound.matrix = transMatrix ((maxBounds + minBounds) * 0.5)
			
			if bound.size.x < 0 or bound.size.y < 0 or bound.size.z < 0 then
			(
				local errorString = stringStream ""
				
				format "The padding value is too high and the resulting mesh cannot be created. Increase or reduce the padding value." to:errorString
				
				messageBox errorString title:"Error..."
				
				okToContinue = false
			)
		)
		
		if okToContinue then
		(
			newCollisionMesh = Col_Cylinder name:(uniqueName (object.name + " - ColCylinder"))
			
			newCollisionMesh.wireColor = orange
			
			newCollisionMesh.transform = bound.matrix
			
			local radius
			local length
			
			if bestAlignButton.Checked and useShortestAxis.checked then
			(
				radius = (amax #(bound.size.x, bound.size.y, bound.size.z)) * 0.5
				length = amin #(bound.size.x, bound.size.y, bound.size.z)
				
				case of
				(
					(bound.size.x < bound.size.y and bound.size.x < bound.size.z): (in coordsys local rotate newCollisionMesh (eulerangles 0 0 90))
					(bound.size.z < bound.size.x and bound.size.z < bound.size.y): (in coordsys local rotate newCollisionMesh (eulerangles 90 0 0))
				)
			)
			else
			(
				radius = (amin #(bound.size.x, bound.size.y, bound.size.z)) * 0.5
				length = amax #(bound.size.x, bound.size.y, bound.size.z)
				
				case of
				(
					(bound.size.x > bound.size.y and bound.size.x > bound.size.z): (in coordsys local rotate newCollisionMesh (eulerangles 0 0 90))
					(bound.size.z > bound.size.x and bound.size.z > bound.size.y): (in coordsys local rotate newCollisionMesh (eulerangles 90 0 0))
				)
			)
			
			newCollisionMesh.radius = radius
			
			newCollisionMesh.length = length
			
			newCollisionMesh.parent = object
			
			setAttr newCollisionMesh attrIndex currentAttributeButton.Text
			
			append newCollisionMeshArray newCollisionMesh
		)
	),
	
	fn checkSelection =
	(
		local result = selection.count > 0
		
		if result then
		(
			theObjects = selection as array
			
			for object in theObjects do
			(
				local attrClass = getAttrClass object
				
				if attrClass != "Gta Object" then
				(
					result = false
				)
			)
		)
		
		result
	),
	
	fn cb_CollisionOpsSelectionChanged =
	(
		try (init_RSL_CollisionOps.changeForm.Close()) catch()
		try (init_RSL_CollisionOps.convertToRexForm.Close()) catch()
		try (init_RSL_CollisionOps.selectAttributeForm.Close()) catch()
		
		if (checkSelection()) then
		(
			if theObjects.count == 1 then
			(
				try (statusLabel.text = "  SELECTED OBJECTS: " + (toUpper theObjects[1].name)) catch()
			)
			else
			(
				try (statusLabel.text = "  SELECTED OBJECTS: MULTIPLE") catch()
			)
			
			try (makeCollisionButton.enabled = true) catch()
		)
		else
		(
			if selection.count == 0 then
			(
				try (statusLabel.text = "  SELECTED OBJECTS: NONE") catch()
			)
			else
			(
				try (statusLabel.text = "  SELECTED OBJECTS: INVALID SELECTION") catch()
			)
			
			try (makeCollisionButton.enabled = false) catch()
			theObjects = undefined
		)
	),
	
	fn recurseGetDiffuseTextures material =
	(
		local diffuseTexture
		
		case (classOf material) of
		(
			Rage_Shader:
			(
				diffuseTexture = getSubTexmap material 1
			)
			Standardmaterial:
			(
				diffuseTexture = getSubTexmap material 2
			)
			Multimaterial:
			(
				for i = 1 to material.materialList.count do 
				(
					recurseGetDiffuseTextures material.materialList[i]
				)
			)
		)
		
		if diffuseTexture != undefined and diffuseTexture.filename != undefined then
		(
			appendIfUnique surfaceTextureArray (toLower (getFilenameFile diffuseTexture.filename))
		)
	),
	
	fn cb_CollisionOpsSurfaceSelectionChanged =
	(
		surfaceTextureArray = #()
		
		for object in (selection as array) where (isValidNode object) and (getAttrClass object) == "Gta Object" do 
		(
			recurseGetDiffuseTextures object.material
		)
		
-- 		print surfaceTextureArray
	),
	
	fn canConvertToRex object =
	(
		(classOf object) == Col_Mesh
	),
	
	
	
	
	
	
	
	
	
	
	
	
	
	

	
	
	
	fn disableAccelerators s e =
	(
		enableAccelerators = false
	),
	
	fn dispatchOnchangeFormClosing s e =
	(
		init_RSL_CollisionOps.changeFormClosing s e
	),
	
	fn changeFormClosing s e =
	(
		CollisionForm.enabled = true
	),
	
	fn dispatchchangeListBoxClick s e =
	(
		init_RSL_CollisionOps.changeListBoxClick s e
	),
	
	fn changeListBoxClick s e =
	(
		if changeListBox.SelectedItems.count == 1 then
		(
			changeType = s.SelectedItems.Item[0].Text
		)
	),
	
	fn dispatchChangeListBoxDoubleClick s e =
	(
		init_RSL_CollisionOps.changeListBoxDoubleClick s e
	),
	
	fn changeListBoxDoubleClick s e =
	(
		if changeListBox.SelectedItems.count == 1 then
		(
			if attributeCheckButton.checked then
			(
				for i = 0 to attributeListView.SelectedItems.count - 1 do
				(
					local object = attributeListView.SelectedItems.Item[i].Tag.Value
					
					setAttr object attrIndex changeType
				)
				
				populateListView attributeListView attributeObjectArray
			)
			
			if rexBoundCheckButton.checked then
			(
				for i = 0 to RexBoundMaterialListView.SelectedItems.count - 1 do
				(
					local material = RexBoundMaterialListView.SelectedItems.Item[i].Tag.Value
					
					RexSetCollisionName material changeType
				)
				
				populateMaterialListView RexBoundMaterialListView rexBoundMaterialArray
			)
			
			changeForm.Close()
		)
	),
	
	fn changeAttributeForm =
	(
		CollisionForm.enabled = false
		
		changeForm = RS_dotNetUI.maxForm "changeForm" text:"Attributes..." size:[192,CollisionForm.height] \
										min:[192,CollisionForm.height] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
		changeForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		local xLoc = (CollisionForm.location.x - changeForm.width)
		
		if xLoc < 0 then
		(
			xLoc = (CollisionForm.location.x + CollisionForm.width)
		)
		
		local yLoc = CollisionForm.location.y
		
		if yLoc < 0 then
		(
			yLoc = 0
		)
		
		changeForm.location = dotNetObject "System.Drawing.Point" xLoc yLoc
		
		dotnet.addEventHandler changeForm "FormClosing" dispatchOnchangeFormClosing
		
		changeTableLayout = RS_dotNetUI.tableLayout "changeTableLayout" \
												collumns:#((dataPair type:"Percent" value:50)) \
												rows:#((dataPair type:"Absolute" value:24), (dataPair type:"Percent" value:30)) dockStyle:RS_dotNetPreset.DS_Fill
		
		changeTypeLabel = RS_dotNetUI.Label "changeTypeLabel" text:(toUpper " Surface Type:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 		
		
		
		changeListBox = RS_dotNetUI.listView "changeListBox" dockStyle:RS_dotNetPreset.DS_Fill
		changeListBox.MultiSelect = false
		dotnet.addEventHandler changeListBox "Enter" disableAccelerators
		
		local listViewArray = #()
		listViewArray.count = collisionTypeAttributeArray.count
		
		changeListBox.columns.add "Surface Types" 149
		changeListBox.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
		
		for i = 1 to collisionTypeAttributeArray.count do
		(
			local item = dotNetObject "ListViewItem" collisionTypeAttributeArray[i]
			item.font = RS_dotNetPreset.FontStandard
			
			listViewArray[i] = item
		)
		changeListBox.Items.AddRange listViewArray
		
		dotnet.addEventHandler changeListBox "click" dispatchchangeListBoxClick
		dotnet.addEventHandler changeListBox "DoubleClick" dispatchchangeListBoxDoubleClick
		
		changeTableLayout.Controls.Add changeTypeLabel 0 0
		changeTableLayout.Controls.Add changeListBox 0 1
		
		changeForm.Controls.Add changeTableLayout
		
		changeForm.ShowModeless()
	),	
	
	fn dispatchRexBoundListViewClick s e =
	(
		init_RSL_CollisionOps.rexBoundListViewClick s e
	),
	
	fn rexBoundListViewClick s e =
	(
		if rexBoundListView.SelectedItems.count > 0 then
		(
			local selectedItems = for i = 0 to s.SelectedItems.count - 1 collect s.SelectedItems.Item[i]
			
			if selectedItems.count == 1 then
			(
				local parentName
				
				if selectedItems[1].Tag.Value.Parent != undefined then
				(
					parentName = selectedItems[1].Tag.Value.Parent.name
				)
				else
				(
					parentName = "Undefined"
				)
				
				rexBoundParentLabel.Text = toUpper (" Parent: " + parentName)
				
				rexBoundMaterialLabel.Text = toUpper (" Material:" + selectedItems[1].Tag.Value.Material.name)
				
				rexBoundMaterialArray = #()
				gatherRexBoundMaterials selectedItems[1].Tag.Value.Material
				
				initListView RexBoundMaterialListView rexBoundMaterialDefinition header:(dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Clickable
				populateMaterialListView RexBoundMaterialListView rexBoundMaterialArray
				
				convertToAttributeButton.enabled = true
			)
			else
			(
				rexBoundParentLabel.Text = toUpper " Parent: Multiple Selection"
				
				rexBoundMaterialLabel.Text = toUpper " Material: Multiple Selection"
				
				RexBoundMaterialListView.Clear()
			)
		)
		else
		(
			rexBoundParentLabel.Text = toUpper " Parent:"
			
			rexBoundMaterialLabel.Text = toUpper " Material:"
			
			convertToAttributeButton.enabled = false
			
			RexBoundMaterialListView.Clear()
		)
		
	),
	
	fn dispatchRexBoundListViewDoubleClick s e =
	(
		init_RSL_CollisionOps.rexBoundListViewDoubleClick s e
	),
	
	fn rexBoundListViewDoubleClick s e =
	(
		if rexBoundListView.SelectedItems.count > 0 then
		(
			local selectedItem = s.SelectedItems.Item[0]
			
			select selectedItem.Tag.Value
		)
	),
	
	fn dispatchConvertToAttributePressed s e =
	(
		init_RSL_CollisionOps.convertToAttributePressed s e
	),
	
	fn convertToAttributePressed s e =
	(
		for i = 0 to rexBoundListView.SelectedItems.count - 1 do
		(
			local item = rexBoundListView.SelectedItems.Item[i]
			
			convertToAttribute item.Tag.Value
-- 			convertToRexBoundBasic item.Tag.Value item.SubItems.Item[1].Text
		)
	),
	
	fn dispatchRexBoundMaterialListViewClick s e =
	(
		init_RSL_CollisionOps.RexBoundMaterialListViewClick s e
	),
	
	fn RexBoundMaterialListViewClick s e =
	(
		-----------------------------------------------
		if RexBoundMaterialListView.selectedItems.count > 0 then
		(
			changeRexAttribute.enabled = true
		)
		else
		(
			changeRexAttribute.enabled = false
		)
	),
	
	fn dispatchRexBoundMaterialListViewDoubleClick s e =
	(
		init_RSL_CollisionOps.RexBoundMaterialListViewDoubleClick  s e
	),
	
	fn RexBoundMaterialListViewDoubleClick  s e =
	(
		-----------------------------------------------
	),
	
	fn dispatchRexBoundMaterialListViewColumnClick s e =
	(
		init_RSL_CollisionOps.rexBoundMaterialListViewColumnClick s e
	),
	
	fn rexBoundMaterialListViewColumnClick s e =
	(
		if RexBoundListView.selectedItems.count == 1 then
		(
			local selectedItem = RexBoundListView.selectedItems.Item[0]
			local column = RexBoundMaterialListView.Columns.Item[e.Column].Text
			
			case column of
			(
				default:print column
				"Name":
				(
					rexBoundMaterialArray = #()
					gatherRexBoundMaterials selectedItem.Tag.Value.Material
					
					RexBoundMaterialListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
					populateMaterialListView RexBoundMaterialListView rexBoundMaterialArray
				)
				"Type":
				(
					rexBoundMaterialArray = #()
					gatherRexBoundMaterials selectedItem.Tag.Value.Material
					qSort rexBoundMaterialArray compareTypeRex
					
					RexBoundMaterialListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
					populateMaterialListView RexBoundMaterialListView rexBoundMaterialArray
				)
			)
		)
	),
	
	fn dispatchChangeRexAttributePressed s e =
	(
		init_RSL_CollisionOps.changeRexAttributePressed s e
	),
	
	fn changeRexAttributePressed s e =
	(
		changeAttributeForm()
	),
	
	fn createRexBoundForm =
	(
		local rowArray = #((dataPair type:"Absolute" value:24),(dataPair type:"Percent" value:24),(dataPair type:"Absolute" value:24) \
								,(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24),(dataPair type:"Percent" value:24) \
								,(dataPair type:"Absolute" value:24))
		RexBoundTableLayout = RS_dotNetUI.tableLayout "RexBoundTableLayout" \
												collumns:#((dataPair type:"Percent" value:50)) \
												rows:rowArray dockStyle:RS_dotNetPreset.DS_Fill
		
		RexBoundObjectsLabel = RS_dotNetUI.Label "RexBoundObjectsLabel" text:(toUpper "  Rex Bound Objects") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 		
		
		RexBoundListView = RS_dotNetUI.listView "RexBoundListView" dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler RexBoundListView "SelectedIndexChanged" dispatchRexBoundListViewClick
-- 		dotnet.addEventHandler RexBoundListView "DoubleClick" dispatchRexBoundListViewDoubleClick
		dotnet.addEventHandler RexBoundListView "Enter" disableAccelerators
		
		rexBoundParentLabel = RS_dotNetUI.Label "rexBoundParentLabel" text:(toUpper "  Parent:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 		
		
		convertToAttributeButton = RS_dotNetUI.Button "convertToAttributeButton" text:(toUpper "Convert to Attribute") \
												dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 3)
		convertToAttributeButton.enabled = false
		dotnet.addEventHandler convertToAttributeButton "click" dispatchConvertToAttributePressed
		
		rexBoundMaterialLabel = RS_dotNetUI.Label "rexBoundMaterialLabel" text:(toUpper "  Material:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 		
		
		RexBoundMaterialListView = RS_dotNetUI.listView "RexBoundMaterialListView" dockStyle:RS_dotNetPreset.DS_Fill
		RexBoundMaterialListView.MultiSelect = true
		dotnet.addEventHandler RexBoundMaterialListView "SelectedIndexChanged" dispatchRexBoundMaterialListViewClick
		dotnet.addEventHandler RexBoundMaterialListView "DoubleClick" dispatchRexBoundMaterialListViewDoubleClick
		dotnet.addEventHandler RexBoundMaterialListView "ColumnClick" dispatchRexBoundMaterialListViewColumnClick
		dotnet.addEventHandler RexBoundMaterialListView "Enter" disableAccelerators
		
		changeRexAttribute = RS_dotNetUI.Button "changeRexAttribute" text:(toUpper "Change Collision Type Attribute") \
												dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 3)
		changeRexAttribute.enabled = false
		
		dotnet.addEventHandler changeRexAttribute "click" dispatchChangeRexAttributePressed
		
		RexBoundTableLayout.Controls.Add RexBoundObjectsLabel 0 0
		RexBoundTableLayout.Controls.Add RexBoundListView 0 1
		RexBoundTableLayout.Controls.Add rexBoundParentLabel 0 2
		RexBoundTableLayout.Controls.Add convertToAttributeButton 0 3
		RexBoundTableLayout.Controls.Add rexBoundMaterialLabel 0 4
		RexBoundTableLayout.Controls.Add RexBoundMaterialListView 0 5
		RexBoundTableLayout.Controls.Add changeRexAttribute 0 6
		
		rexBoundObjectArray = #()
		gatherRexBoundObjects objects
		initListView RexBoundListView rexBoundDefinition header:(dotNetClass "System.Windows.Forms.ColumnHeaderStyle").None
		populateListView RexBoundListView rexBoundObjectArray
		
		RexBoundTableLayout
	),
	
	fn dispatchattributeListViewClick s e =
	(
		init_RSL_CollisionOps.attributeListViewClick s e
	),
	
	fn attributeListViewClick s e =
	(
		if attributeListView.SelectedItems.count > 0 then
		(
			convertToRexBoundButton.enabled = true
			
			local selectedItems = for i = 0 to s.SelectedItems.count - 1 collect s.SelectedItems.Item[i]
			
			if selectedItems.count == 1 then
			(
				local parentName
				
				if selectedItems[1].Tag.Value.Parent != undefined then
				(
					parentName = selectedItems[1].Tag.Value.Parent.name
				)
				else
				(
					parentName = "Undefined"
				)
				
				attributeParentLabel.Text = toUpper (" Parent: " + parentName)
			)
			else
			(
				attributeParentLabel.Text = toUpper " Parent: Multiple Selection"
			)
			
-- 			if (isColMesh array:(for item in selectedItems collect item.Tag.Value)) then
-- 			(
-- 				convertToRexBoundButton.enabled = true
-- 			)
-- 			else
-- 			(
-- 				convertToRexBoundButton.enabled = false
-- 			)
			
			changeAttributeButton.enabled = true
		)
		else
		(
			attributeParentLabel.Text = toUpper " Parent:"
			
			changeAttributeButton.enabled = false
			
			convertToRexBoundButton.enabled = false
		)
	),
	
	fn dispatchattributeListViewDoubleClick s e =
	(
		init_RSL_CollisionOps.attributeListViewDoubleClick s e
	),
	
	fn attributeListViewDoubleClick s e =
	(
		if attributeListView.SelectedItems.count == 1 then
		(
			local selectedItem = s.SelectedItems.Item[0]
			
			select selectedItem.Tag.Value
		)
	),
	
	fn dispatchAttributeListViewColumnClick s e =
	(
		init_RSL_CollisionOps.attributeListViewColumnClick s e
	),
	
	fn attributeListViewColumnClick s e =
	(
		local column = attributeListView.Columns.Item[e.Column].Text
		
		case column of
		(
			default:print column
			"Name":
			(
				attributeObjectArray = #()
				gatherAttributeObjects objects
				
				attributeListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
				populateListView attributeListView attributeObjectArray
			)
			"Type":
			(
				attributeObjectArray = #()
				gatherAttributeObjects objects
				qSort attributeObjectArray compareTypeAttribute
				
				attributeListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").None
				populateListView attributeListView attributeObjectArray
			)
		)
	),
	
	fn dispatchChangeAttributePressed s e =
	(
		init_RSL_CollisionOps.changeAttributePressed s e
	),
	
	fn changeAttributePressed s e =
	(
		changeAttributeForm()
	),
	
	fn dispatchSelectColMeshPressed s e =
	(
		init_RSL_CollisionOps.selectColMeshPressed s e
	),
	
	fn selectColMeshPressed s e =
	(
		local colMeshArray = #()
		
		for i = 0 to attributeListView.items.count - 1 do 
		(
			if (canConvertToRex attributeListView.items.Item[i].tag.value) then
			(
				append colMeshArray attributeListView.items.Item[i].tag.value
			)
		)
		
		select colMeshArray
		
		max zoomext sel 
	),
	
	fn dispatchOnConvertToRexFormClosing s e =
	(
		init_RSL_CollisionOps.convertToRexFormClosing s e
	),
	
	fn convertToRexFormClosing s e =
	(
		CollisionForm.enabled = true
	),
	
	fn dispatchConvertToRexTypeClicked s e =
	(
		init_RSL_CollisionOps.convertToRexTypeClicked s e
	),
	
	fn convertToRexTypeClicked s e =
	(
		case s.name of
		(
			default:print s.name
			"rexBasicCheckButton":
			(
				rexAdvancedCheckButton.Checked = false
			)
			"rexAdvancedCheckButton":
			(
				rexBasicCheckButton.Checked = false
			)
		)
	),
	
	fn dispatchOnConvertRexClicked s e =
	(
		init_RSL_CollisionOps.convertRexClicked s e
	),
	
	fn convertRexClicked s e =
	(
		if rexBasicCheckButton.Checked then
		(
			local selectedItems = for i = 0 to attributeListView.SelectedItems.count - 1 collect attributeListView.SelectedItems.Item[i]
			
			for item in selectedItems do
			(
				convertToRexBoundBasic item.Tag.Value item.SubItems.Item[1].Text
			)
		)
		
		if rexAdvancedCheckButton.Checked then
		(
			
		)
		
		convertToRexForm.Close()
	),
	
	fn dispatchConvertToRexBoundPressed s e =
	(
		init_RSL_CollisionOps.convertToRexBoundPressed s e
	),
	
	fn convertToRexBoundPressed s e =
	(
		local selectedItems = #()
		
		for i = 0 to attributeListView.SelectedItems.count - 1 do 
		(
			local canConvert = (canConvertToRex attributeListView.SelectedItems.Item[i].tag.value)
			
-- 			format "% : %\n" attributeListView.SelectedItems.Item[i].text canConvert
			
			if canConvert then
			(
-- 				append selectedItems attributeListView.SelectedItems.Item[i].tag.value
				append selectedItems attributeListView.SelectedItems.Item[i]
			)
		)
		
-- 		print selectedItems.count
		
		progressStart "Converting to RexBound..."
		
		for i = 1 to selectedItems.count do
		(
			local item = selectedItems[i]
			
-- 			convertToRexBoundAdvanced item
			convertToRexBoundBasic item.tag.value item.subItems.item[1].text
			
			progressUpdate (i as float / selectedItems.count * 100.0)
		)
		
		progressEnd()
		
		attributeObjectArray = #()
		gatherAttributeObjects objects
		
		attributeListView.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
		populateListView attributeListView attributeObjectArray
	),
	
	fn createAttributeControls =
	(
		local rowArray = #((dataPair type:"Absolute" value:24),(dataPair type:"percent" value:24) \
								,(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24) \
								,(dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:24))
		
		attributeTableLayout = RS_dotNetUI.tableLayout "attributeTableLayout" \
												collumns:#((dataPair type:"Percent" value:50)) \
												rows:rowArray dockStyle:RS_dotNetPreset.DS_Fill
		
		attributeObjectsLabel = RS_dotNetUI.Label "attributeObjectsLabel" text:(toUpper "Attribute Objects") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 		
		
		attributeListView = RS_dotNetUI.listView "attributeListView" dockStyle:RS_dotNetPreset.DS_Fill
		attributeListView.MultiSelect = true
		dotnet.addEventHandler attributeListView "SelectedIndexChanged" dispatchattributeListViewClick
		dotnet.addEventHandler attributeListView "DoubleClick" dispatchattributeListViewDoubleClick
		dotnet.addEventHandler attributeListView "ColumnClick" dispatchAttributeListViewColumnClick
		dotnet.addEventHandler attributeListView "Enter" disableAccelerators
		
		attributeParentLabel = RS_dotNetUI.Label "attributeParentLabel" text:(toUpper " Parent:") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		selectColMeshButton = RS_dotNetUI.Button "selectColMeshButton" text:(toUpper "Select Collision Meshes") \
											dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 3)
-- 		selectColMeshButton.enabled = false
		dotnet.addEventHandler selectColMeshButton "click" dispatchSelectColMeshPressed
		
		changeAttributeButton = RS_dotNetUI.Button "changeAttributeButton" text:(toUpper "Change Collision Type Attribute") \
											dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 3)
		changeAttributeButton.enabled = false
		dotnet.addEventHandler changeAttributeButton "click" dispatchChangeAttributePressed
		
		convertToRexBoundButton = RS_dotNetUI.Button "convertToRexBoundButton" text:(toUpper "Convert to Rex Bound") \
												dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 3)
-- 		convertToRexBoundButton.enabled = false
		dotnet.addEventHandler convertToRexBoundButton "click" dispatchConvertToRexBoundPressed
		
		attributeTableLayout.Controls.Add attributeObjectsLabel 0 0
		attributeTableLayout.Controls.Add attributeListView 0 1
		attributeTableLayout.Controls.Add attributeParentLabel 0 2
		attributeTableLayout.Controls.Add changeAttributeButton 0 3
		attributeTableLayout.Controls.Add selectColMeshButton 0 4
		attributeTableLayout.Controls.Add convertToRexBoundButton 0 5
		
		attributeObjectArray = #()
		gatherAttributeObjects objects
		initListView attributeListView attributeDefinition header:(dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Clickable
		populateListView attributeListView attributeObjectArray
		
		attributeTableLayout
	),
	
	fn surfaceTypeControls =
	(
		cb_CollisionOpsSurfaceSelectionChanged()
		
		textureList = RS_dotNetUI.listView "textureList" dockStyle:RS_dotNetPreset.DS_Fill
		textureList.view = (dotNetClass "System.Windows.Forms.View").LargeIcon --List --Details
-- 		textureList.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
		textureList.HideSelection = false
		textureList.scrollable = true
		textureList.fullRowSelect = true
		textureList.backColor = RS_dotNetPreset.controlColour_Medium
		dotnet.addEventHandler textureList "Enter" disableAccelerators
		
		surfaceList = RS_dotNetUI.listView "surfaceList" dockStyle:RS_dotNetPreset.DS_Fill
		surfaceList.view = (dotNetClass "System.Windows.Forms.View").LargeIcon --List --Details
-- 		surfaceList.Sorting = (dotNetClass "System.Windows.Forms.SortOrder").Ascending
		surfaceList.HideSelection = false
		surfaceList.scrollable = true
		surfaceList.fullRowSelect = true
		surfaceList.backColor = RS_dotNetPreset.controlColour_Medium
		dotnet.addEventHandler surfaceList "Enter" disableAccelerators
		
		surfaceTableLayout = RS_dotNetUI.tableLayout "attributeTableLayout" \
												collumns:#((dataPair type:"Percent" value:50), (dataPair type:"Percent" value:50)) \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		surfaceTableLayout.rowCount = 2
		
		surfaceTableLayout.RowStyles.add (RS_dotNetObject.RowStyleObject "percent" 50)
		surfaceTableLayout.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 256)
		
		surfaceTableLayout.controls.add textureList 0 0
		surfaceTableLayout.controls.add surfaceList 1 0
		
		surfaceTableLayout
	),
	
	fn offsetPaddingControls =
	(
		offsetPaddingTableLayout = RS_dotNetUI.tableLayout "offsetPaddingTableLayout" \
												collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
												rows:(for i = 1 to 6 collect (dataPair type:"Absolute" value:24)) \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		xPaddingLabel = RS_dotNetUI.Label "xPaddingLabel" text:(toUpper "  X Padding (-X +X)") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Fill 
		
		minusXPadding = RS_dotNetUI.Numeric "minusXPadding" value:0.0 range:#(100.0, -100.0, 0.001, 3) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler minusXPadding "Enter" disableAccelerators
		plusXPadding = RS_dotNetUI.Numeric "plusXPadding" value:0.0 range:#(100.0, -100.0, 0.001, 3) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler plusXPadding "Enter" disableAccelerators
													
		yPaddingLabel = RS_dotNetUI.Label "yPaddingLabel" text:(toUpper "  Y Padding (-Y +Y)") textAlign:RS_dotNetPreset.CA_MiddleLeft \
												borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
		
		minusYPadding = RS_dotNetUI.Numeric "minusYPadding" value:0.0 range:#(100.0, -100.0, 0.001, 3) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler minusYPadding "Enter" disableAccelerators
		plusYPadding = RS_dotNetUI.Numeric "plusYPadding" value:0.0 range:#(100.0, -100.0, 0.001, 3) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler plusYPadding "Enter" disableAccelerators
		
		zPaddingLabel = RS_dotNetUI.Label "zPaddingLabel" text:(toUpper "  Z Padding (-Z +Z)") textAlign:RS_dotNetPreset.CA_MiddleLeft \
												borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
		
		minusZPadding = RS_dotNetUI.Numeric "minusZPadding" value:0.0 range:#(100.0, -100.0, 0.001, 3) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler minusZPadding "Enter" disableAccelerators
		plusZPadding = RS_dotNetUI.Numeric "plusZPadding" value:0.0 range:#(100.0, -100.0, 0.001, 3) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler plusZPadding "Enter" disableAccelerators
		
		offsetPaddingTableLayout.Controls.Add xPaddingLabel 0 0
		offsetPaddingTableLayout.Controls.Add minusXPadding 0 1
		offsetPaddingTableLayout.Controls.Add plusXPadding 1 1
		offsetPaddingTableLayout.Controls.Add yPaddingLabel 0 2
		offsetPaddingTableLayout.Controls.Add minusYPadding 0 3
		offsetPaddingTableLayout.Controls.Add plusYPadding 1 3
		offsetPaddingTableLayout.Controls.Add zPaddingLabel 0 4
		offsetPaddingTableLayout.Controls.Add minusZPadding 0 5
		offsetPaddingTableLayout.Controls.Add plusZPadding 1 5
		
		boxParameterArray = #(plusXPadding,minusXPadding,plusYPadding,minusYPadding,plusZPadding,minusZPadding)
		
		offsetPaddingTableLayout
	),
	
	fn dispatchLockAxesCheck s e =
	(
		init_RSL_CollisionOps.lockAxesCheck s e
	),
	
	fn lockAxesCheck s e =
	(
		if lockAxesButton.checked then
		(
			local floatValue = decimalToFloat percentPaddingArray[1]
			
			for i = 2 to percentPaddingArray.count where entry != s do
			(
				percentPaddingArray[i].value = floatValue
			)
		)
	),
	
	fn dispatchPercentPaddingValueChanged s e =
	(
		init_RSL_CollisionOps.percentPaddingValueChanged s e
	),
	
	fn percentPaddingValueChanged s e =
	(
		if lockAxesButton.checked then
		(
			local floatValue = decimalToFloat s
			
			for entry in percentPaddingArray where entry != s do
			(
				entry.value = floatValue
			)
		)
	),
	
	fn percentPaddingControls =
	(
		percentPaddingTableLayout = RS_dotNetUI.tableLayout "percentPaddingTableLayout" \
												collumns:#((dataPair type:"Percent" value:50),(dataPair type:"Percent" value:50)) \
												rows:(for i = 1 to 4 collect (dataPair type:"Absolute" value:24)) \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		lockAxesButton = RS_dotNetUI.checkBox "bestAlignButton" text:(toUpper "Lock Axes") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleRight \
								dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler lockAxesButton "click" dispatchLockAxesCheck
		
		XLabel = RS_dotNetUI.Label "XLabel" text:(toUpper "  X Percent:") textAlign:RS_dotNetPreset.CA_MiddleLeft \
					borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 

		XPadding = RS_dotNetUI.Numeric "XPadding" value:100.0 range:#(1000.0, 0, 0.1, 1) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler XPadding "ValueChanged" dispatchPercentPaddingValueChanged
		dotnet.addEventHandler XPadding "Enter" disableAccelerators 
													
		YLabel = RS_dotNetUI.Label "YLabel" text:(toUpper "  Y Percent:") textAlign:RS_dotNetPreset.CA_MiddleLeft \
					borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
		
		YPadding = RS_dotNetUI.Numeric "YPadding" value:100.0 range:#(1000.0, 0, 0.1, 1) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler YPadding "ValueChanged" dispatchPercentPaddingValueChanged
		dotnet.addEventHandler YPadding "Enter" disableAccelerators 
													
		ZLabel = RS_dotNetUI.Label "ZLabel" text:(toUpper "  Z Percent:") textAlign:RS_dotNetPreset.CA_MiddleLeft \
					borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill
		
		ZPadding = RS_dotNetUI.Numeric "ZPadding" value:100.0 range:#(1000.0, 0, 0.1, 1) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler ZPadding "ValueChanged" dispatchPercentPaddingValueChanged
		dotnet.addEventHandler ZPadding "Enter" disableAccelerators 
		
		percentPaddingTableLayout.Controls.Add lockAxesButton 0 0
		percentPaddingTableLayout.Controls.Add XLabel 0 1
		percentPaddingTableLayout.Controls.Add XPadding 1 1
		percentPaddingTableLayout.Controls.Add YLabel 0 2
		percentPaddingTableLayout.Controls.Add YPadding 1 2
		percentPaddingTableLayout.Controls.Add ZLabel 0 3
		percentPaddingTableLayout.Controls.Add ZPadding 1 3
		
		percentPaddingTableLayout.SetColumnSpan lockAxesButton 2
		
		percentPaddingArray = #(XPadding, YPadding, ZPadding)
		
		percentPaddingTableLayout
	),
	
	fn dispatchBoxPaddingTypeCheck s e =
	(
		init_RSL_CollisionOps.boxPaddingTypeCheck s e
	),
	
	fn boxPaddingTypeCheck s e =
	(
		s.checked = true
		
		case s.name of
		(
			default:print s.name
			"offsetTypeCheckButton":
			(
				percentTypeCheckButton.checked = false
				
				if currentBoxPaddingControls != undefined then
				(
					currentBoxPaddingControls.dispose()
				)
				
				currentBoxPaddingControls = offsetPaddingControls()
				
				boxParametersTableLayout.Controls.Add currentBoxPaddingControls 0 2
				boxParametersTableLayout.SetColumnSpan currentBoxPaddingControls 2
				
				createTableLayout.RowStyles.Item[1].Height = 196
				CollisionForm.Height = 474
			)
			"percentTypeCheckButton":
			(
				offsetTypeCheckButton.checked = false
				
				if currentBoxPaddingControls != undefined then
				(
					currentBoxPaddingControls.dispose()
				)
				
				currentBoxPaddingControls = percentPaddingControls()
				
				boxParametersTableLayout.Controls.Add currentBoxPaddingControls 0 2
				boxParametersTableLayout.SetColumnSpan currentBoxPaddingControls 2
				
				createTableLayout.RowStyles.Item[1].Height = 172
				CollisionForm.Height = 450
			)
		)
	),
	
	fn createBoxTypeControls =
	(
		boxParametersTableLayout = RS_dotNetUI.tableLayout "boxParametersTableLayout" \
												collumns:#((dataPair type:"Percent" value:50), (dataPair type:"Percent" value:50)) \
												rows:#((dataPair type:"Absolute" value:24), (dataPair type:"Absolute" value:24), (dataPair type:"Absolute" value:24)) \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		bestAlignButton = RS_dotNetUI.checkBox "bestAlignButton" text:(toUpper "Align To Selection") \
								textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleRight \
								dockStyle:RS_dotNetPreset.DS_Fill
-- 		dotnet.addEventHandler bestAlignButton "click" dispatchBestAlignCheck
		
		offsetTypeCheckButton = RS_dotNetUI.checkBox "offsetTypeCheckButton" text:(toUpper "Offset") appearance:RS_dotNetPreset.AC_Button
		dotnet.addEventHandler offsetTypeCheckButton "click" dispatchBoxPaddingTypeCheck
		offsetTypeCheckButton.checked = true
		
		percentTypeCheckButton = RS_dotNetUI.checkBox "percentTypeCheckButton" text:(toUpper "Percent") appearance:RS_dotNetPreset.AC_Button
		dotnet.addEventHandler percentTypeCheckButton "click" dispatchBoxPaddingTypeCheck
		
		boxParametersTableLayout.SetColumnSpan bestAlignButton 2
		
		boxParametersTableLayout.Controls.Add bestAlignButton 0 0
		boxParametersTableLayout.Controls.Add offsetTypeCheckButton 1 0
		boxParametersTableLayout.Controls.Add percentTypeCheckButton 1 1
		
		boxPaddingTypeCheck offsetTypeCheckButton ""
		
		boxParametersTableLayout
	),
	
	fn createMeshTypeControls =
	(
		meshParametersTableLayout = RS_dotNetUI.tableLayout "meshParametersTableLayout" \
												collumns:#((dataPair type:"Percent" value:50)) \
												rows:(for i = 1 to 3 collect (dataPair type:"Absolute" value:24)) \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		ignoreOpenEdgeCheckButton = RS_dotNetUI.checkBox "ignoreOpenEdgeCheckButton" text:(toUpper "Ignore Open Edges") \
													textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleRight \
													dockStyle:RS_dotNetPreset.DS_Fill
		
		convertToCollisionCheckButton = RS_dotNetUI.checkBox "convertToCollisionCheckButton" text:(toUpper "Convert to Collision Mesh") \
													textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleRight \
													dockStyle:RS_dotNetPreset.DS_Fill
		convertToCollisionCheckButton.Checked = true
		
		angleTableLayout = RS_dotNetUI.tableLayout "angleTableLayout" \
												collumns:#((dataPair type:"Percent" value:50), (dataPair type:"Percent" value:50)) \
												rows:#((dataPair type:"Absolute" value:24)) \
												dockStyle:RS_dotNetPreset.DS_Fill
													
		angleLabel = RS_dotNetUI.Label "angleLabel" text:(toUpper "  Angle") textAlign:RS_dotNetPreset.CA_MiddleLeft \
												borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
													
		
		angleNumeric = RS_dotNetUI.Numeric "angleNumeric" value:0.0 range:#(45.0, 0.0, 0.1, 1) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler angleNumeric "Enter" disableAccelerators 
		
		angleTableLayout.Controls.Add angleLabel 0 0
		angleTableLayout.Controls.Add angleNumeric 1 0
		
		meshParametersTableLayout.Controls.Add ignoreOpenEdgeCheckButton 0 0
		meshParametersTableLayout.Controls.Add convertToCollisionCheckButton 0 1
		meshParametersTableLayout.Controls.Add angleTableLayout 0 2
		
		meshParametersTableLayout
	),

	fn createSphereTypeControls =
	(
		sphereParametersTableLayout = RS_dotNetUI.tableLayout "sphereParametersTableLayout" \
													collumns:#((dataPair type:"Percent" value:50)) \
													rows:#((dataPair type:"Absolute" value:24)) \
													dockStyle:RS_dotNetPreset.DS_Fill
		
		radiusPaddingTableLayout = RS_dotNetUI.tableLayout "radiusPaddingTableLayout" \
													collumns:#((dataPair type:"Percent" value:50), (dataPair type:"Percent" value:50)) \
													rows:#((dataPair type:"Absolute" value:24)) \
													dockStyle:RS_dotNetPreset.DS_Fill
		
		radiusLabel = RS_dotNetUI.Label "radiusLabel" text:(toUpper "  Radius Padding") textAlign:RS_dotNetPreset.CA_MiddleLeft \
													borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill
		
		radiusNumeric = RS_dotNetUI.Numeric "radiusNumeric" value:0.0 range:#(100.0, -100.0, 0.001, 3) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler radiusNumeric "Enter" disableAccelerators 
		
		radiusPaddingTableLayout.Controls.Add radiusLabel 0 0
		radiusPaddingTableLayout.Controls.Add radiusNumeric 1 0
		
		sphereParametersTableLayout.Controls.Add radiusPaddingTableLayout 0 0
		
		sphereParametersTableLayout
	),
	
	fn dispatchBestAlignCheck s e =
	(
		init_RSL_CollisionOps.bestAlignCheck s e
	),
	
	fn bestAlignCheck s e =
	(
		useShortestAxis.enabled = bestAlignButton.Checked
	),
	
	fn createCylinderTypeControls =
	(
		cylinderParametersTableLayout = RS_dotNetUI.tableLayout "cylinderParametersTableLayout" \
												collumns:#((dataPair type:"Percent" value:50)) \
												rows:(for i = 1 to 3 collect (dataPair type:"Absolute" value:24)) \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		bestAlignButton = RS_dotNetUI.checkBox "bestAlignButton" text:(toUpper "Align To Selection") \
													textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleRight \
													dockStyle:RS_dotNetPreset.DS_Fill
		bestAlignButton.Checked = true
		dotnet.addEventHandler bestAlignButton "click" dispatchBestAlignCheck
													
		useShortestAxis = RS_dotNetUI.checkBox "useShortestAxis" text:(toUpper "Align to Shortest Axis") \
													textAlign:RS_dotNetPreset.CA_MiddleLeft checkAlign:RS_dotNetPreset.CA_MiddleRight \
													dockStyle:RS_dotNetPreset.DS_Fill
		useShortestAxis.enabled = bestAlignButton.Checked
		
		cylinderPaddingTableLayout = RS_dotNetUI.tableLayout "cylinderPaddingTableLayout" \
													collumns:#((dataPair type:"Percent" value:50), (dataPair type:"Percent" value:50)) \
													rows:#((dataPair type:"Absolute" value:24)) \
													dockStyle:RS_dotNetPreset.DS_Fill
		
		paddingLabel = RS_dotNetUI.Label "paddingLabel" text:(toUpper "  Padding") textAlign:RS_dotNetPreset.CA_MiddleLeft \
													borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill
		
		paddingNumeric = RS_dotNetUI.Numeric "paddingNumeric" value:0.0 range:#(100.0, -100.0, 0.001, 3) dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler paddingNumeric "Enter" disableAccelerators 
		
		cylinderPaddingTableLayout.Controls.Add paddingLabel 0 0
		cylinderPaddingTableLayout.Controls.Add paddingNumeric 1 0
		
		cylinderParametersTableLayout.Controls.Add bestAlignButton 0 0
		cylinderParametersTableLayout.Controls.Add useShortestAxis 0 1
		cylinderParametersTableLayout.Controls.Add cylinderPaddingTableLayout 0 2
		
		cylinderParametersTableLayout
	),
	
	fn dispatchCreateTypeCheck s e =
	(
		init_RSL_CollisionOps.createTypeCheck s e
	),
	
	fn createTypeCheck s e =
	(
		s.Checked = true
		
		case s.name of
		(
			default:print s.name
			"boxTypeCheckButton":
			(
				meshTypeCheckButton.Checked = false
				sphereTypeCheckButton.Checked = false
				cylinderTypeCheckButton.Checked = false
				
				if currentCreateControls != undefined then currentCreateControls.Dispose()
				currentCreateControls = createBoxTypeControls()
				
				createParametersGroup.Controls.Add currentCreateControls
				
				createTableLayout.RowStyles.Item[1].Height = 196
				
				CollisionForm.Height = 474
			)
			"meshTypeCheckButton":
			(
				boxTypeCheckButton.Checked = false
				sphereTypeCheckButton.Checked = false
				cylinderTypeCheckButton.Checked = false
				
				if currentCreateControls != undefined then currentCreateControls.Dispose()
				currentCreateControls = createMeshTypeControls()
				
				createParametersGroup.Controls.Add currentCreateControls
				
				createTableLayout.RowStyles.Item[1].Height = 102
				
				CollisionForm.Height = 378
			)
			"sphereTypeCheckButton":
			(
				boxTypeCheckButton.Checked = false
				cylinderTypeCheckButton.Checked = false
				meshTypeCheckButton.Checked = false
				
				if currentCreateControls != undefined then currentCreateControls.Dispose()
				currentCreateControls = createSphereTypeControls()
				
				createParametersGroup.Controls.Add currentCreateControls
				
				createTableLayout.RowStyles.Item[1].Height = 51
				
				CollisionForm.Height = 329
			)
			"cylinderTypeCheckButton":
			(
				boxTypeCheckButton.Checked = false
				sphereTypeCheckButton.Checked = false
				meshTypeCheckButton.Checked = false
				
				if currentCreateControls != undefined then currentCreateControls.Dispose()
				currentCreateControls = createCylinderTypeControls()
				
				createParametersGroup.Controls.Add currentCreateControls
				
				createTableLayout.RowStyles.Item[1].Height = 99
				
				CollisionForm.Height = 377
			)
		)
	),
	
	fn dispatchOnSelectAttributeFormClosing s e =
	(
		init_RSL_CollisionOps.selectAttributeFormClosing s e
	),
	
	fn selectAttributeFormClosing s e =
	(
		CollisionForm.enabled = true
	),
	
	fn dispatchselectAttributeListViewDoubleClick s e =
	(
		init_RSL_CollisionOps.selectAttributeListViewDoubleClick s e
	),
	
	fn selectAttributeListViewDoubleClick s e =
	(
		if selectAttributeListView.SelectedItems.count == 1 then
		(
			currentAttributeButton.Text = selectAttributeListView.SelectedItems.Item[0].text
			
			selectAttributeForm.Close()
		)
	),
	
	fn createSelectAttributeForm =
	(
		CollisionForm.enabled = false
		
		selectAttributeForm = RS_dotNetUI.maxForm "selectAttributeForm" text:"Attributes..." size:[192,CollisionForm.height] \
										min:[192,CollisionForm.height] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
		selectAttributeForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		local xLoc = (CollisionForm.location.x - selectAttributeForm.width)
		
		if xLoc < 0 then
		(
			xLoc = (CollisionForm.location.x + CollisionForm.width)
		)
		
		local yLoc = CollisionForm.location.y
		
		if yLoc < 0 then
		(
			yLoc = 0
		)
		
		selectAttributeForm.location = dotNetObject "System.Drawing.Point" xLoc yLoc
		dotnet.addEventHandler selectAttributeForm "FormClosing" dispatchOnSelectAttributeFormClosing
		
		selectAttributeListView = RS_dotNetUI.listView "selectAttributeListView" dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler selectAttributeListView "DoubleClick" dispatchselectAttributeListViewDoubleClick
		dotnet.addEventHandler selectAttributeListView "Enter" disableAccelerators 
		
		local listViewArray = #()
		listViewArray.count = collisionTypeAttributeArray.count
		
		selectAttributeListView.columns.add "Surface Types" 155
		selectAttributeListView.HeaderStyle = (dotNetClass "System.Windows.Forms.ColumnHeaderStyle").Nonclickable
		
		for i = 1 to collisionTypeAttributeArray.count do
		(
			local item = dotNetObject "ListViewItem" collisionTypeAttributeArray[i]
			item.font = RS_dotNetPreset.FontStandard
			
			listViewArray[i] = item
		)
		selectAttributeListView.Items.AddRange listViewArray
		
		selectAttributeForm.Controls.Add selectAttributeListView
		
		selectAttributeForm.ShowModeless()
		
		selectAttributeForm
	),
	
	fn dispatchCurrentAttributeButtonPressed s e =
	(
		init_RSL_CollisionOps.currentAttributeButtonPressed s e
	),
	
	fn currentAttributeButtonPressed s e =
	(
		createSelectAttributeForm()
	),
	
	fn dispatchMakeCollisionButtonPressed s e =
	(
		init_RSL_CollisionOps.makeCollisionButtonPressed s e
	),
	
	fn makeCollisionButtonPressed s e =
	(
		local faceSelection
		newCollisionMeshArray = #()
		
		if theObjects.count == 1 then
		(
			faceSelection = for face in theObjects[1].faces collect face.index
			local modify = getCommandPanelTaskMode() == #modify
			local faceMode = subObjectLevel == 4 or subObjectLevel == 5
			local selectedCount = theObjects[1].SelectedFaces.count
			
			if modify and faceMode and selectedCount > 0 then
			(
				faceSelection = for face in theObjects[1].selectedFaces collect face.index
			)
		)
		
		for object in theObjects do
		(
			if theObjects.count > 1 then
			(
				faceSelection = for face in object.faces collect face.index
			)
			
			if boxTypeCheckButton.Checked then
			(
				makeBox object faceSelection
			)
			
			if meshTypeCheckButton.Checked then
			(
				makeMesh object faceSelection
			)
			
			if sphereTypeCheckButton.Checked then
			(
				makeSphere object faceSelection
			)
			
			if cylinderTypeCheckButton.Checked then
			(
				makeCylinder object faceSelection
			)
		)
	),
	
	fn dispatchDeleteLastButtonPressed s e =
	(
		init_RSL_CollisionOps.deleteLastButtonPressed s e
	),
	
	fn deleteLastButtonPressed s e =
	(
		try (delete newCollisionMeshArray) catch()
	),
	
	fn createCreateControls =
	(
		local rowArray = #((dataPair type:"Absolute" value:24), (dataPair type:"Absolute" value:24) \
								, (dataPair type:"Absolute" value:55), (dataPair type:"Absolute" value:85) \
								, (dataPair type:"Absolute" value:24))
		createTableLayout = RS_dotNetUI.tableLayout "createTableLayout" text:"createTableLayout" \
									collumns:#((dataPair type:"Percent" value:50)) rows:rowArray \
									dockStyle:RS_dotNetPreset.DS_Fill
		
		local columnArray = for i = 1 to 4 collect (dataPair type:"Percent" value:50)
		collisionTypeTableLayout = RS_dotNetUI.tableLayout "collisionTypeTableLayout" text:"collisionTypeTableLayout" \
											collumns:columnArray rows:#((dataPair type:"Absolute" value:24)) \
											dockStyle:RS_dotNetPreset.DS_Fill
		
		boxTypeCheckButton = RS_dotNetUI.checkBox "boxTypeCheckButton" text:(toUpper "Box") appearance:RS_dotNetPreset.AC_Button
		dotnet.addEventHandler boxTypeCheckButton "click" dispatchCreateTypeCheck
		
		sphereTypeCheckButton = RS_dotNetUI.checkBox "sphereTypeCheckButton" text:(toUpper "Sphere") appearance:RS_dotNetPreset.AC_Button
		dotnet.addEventHandler sphereTypeCheckButton "click" dispatchCreateTypeCheck
		
		cylinderTypeCheckButton = RS_dotNetUI.checkBox "cylinderTypeCheckButton" text:(toUpper "Cylinder") appearance:RS_dotNetPreset.AC_Button
		dotnet.addEventHandler cylinderTypeCheckButton "click" dispatchCreateTypeCheck
		
		meshTypeCheckButton = RS_dotNetUI.checkBox "meshTypeCheckButton" text:(toUpper "Mesh") appearance:RS_dotNetPreset.AC_Button
		dotnet.addEventHandler meshTypeCheckButton "click" dispatchCreateTypeCheck
		
		collisionTypeTableLayout.Controls.Add boxTypeCheckButton 0 0
		collisionTypeTableLayout.Controls.Add sphereTypeCheckButton 1 0
		collisionTypeTableLayout.Controls.Add cylinderTypeCheckButton 2 0
		collisionTypeTableLayout.Controls.Add meshTypeCheckButton 3 0
		
		createParametersGroup = RS_dotNetUI.GroupBox "createParametersGroup" Text:"Parameters" dockStyle:RS_dotNetPreset.DS_Fill
		
		createAttributeGroup = RS_dotNetUI.GroupBox "createAttributeGroup" Text:"Attribute" dockStyle:RS_dotNetPreset.DS_Fill
		
		createAttributeTableLayout = RS_dotNetUI.tableLayout "createAttributeTableLayout" text:"mainTable" \
												collumns:#((dataPair type:"Percent" value:50)) rows:#((dataPair type:"Absolute" value:30)) \
												dockStyle:RS_dotNetPreset.DS_Fill
		
		currentAttributeButton = RS_dotNetUI.Button "currentAttributeButton" text:(toUpper "DEFAULT") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 3)
		dotnet.addEventHandler currentAttributeButton "click" dispatchCurrentAttributeButtonPressed
		
		createAttributeTableLayout.Controls.Add currentAttributeButton 0 0
		
		createAttributeGroup.Controls.Add createAttributeTableLayout
		
		createCreateGroup = RS_dotNetUI.GroupBox "createCreateGroup" Text:"Create" dockStyle:RS_dotNetPreset.DS_Fill
		
		createGroupTableLayout = RS_dotNetUI.tableLayout "createGroupTableLayout" text:"createGroupTableLayout" \
											collumns:#((dataPair type:"Percent" value:50)) rows:#((dataPair type:"Absolute" value:30),(dataPair type:"Absolute" value:30)) \
											dockStyle:RS_dotNetPreset.DS_Fill
		
		makeCollisionButton = RS_dotNetUI.Button "makeCollisionButton" text:(toUpper "Make Collision Object") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 3)
		dotnet.addEventHandler makeCollisionButton "click" dispatchMakeCollisionButtonPressed
		
		deleteLastButton = RS_dotNetUI.Button "deleteLastButton" text:(toUpper "Delete Last") dockStyle:RS_dotNetPreset.DS_Fill margin:(RS_dotNetObject.paddingObject 3)
		dotnet.addEventHandler deleteLastButton "click" dispatchDeleteLastButtonPressed
		
		createGroupTableLayout.Controls.Add makeCollisionButton 0 0
		createGroupTableLayout.Controls.Add deleteLastButton 0 1
		
		createCreateGroup.Controls.Add createGroupTableLayout
		
		statusLabel = RS_dotNetUI.Label "statusLabel" text:"  SELECTED OBJECT:" textAlign:RS_dotNetPreset.CA_MiddleLeft \
							borderStyle:RS_dotNetPreset.BS_None dockStyle:RS_dotNetPreset.DS_Fill 
		
		createTableLayout.Controls.Add collisionTypeTableLayout 0 0
		createTableLayout.Controls.Add createParametersGroup 0 1
		createTableLayout.Controls.Add createAttributeGroup 0 2
		createTableLayout.Controls.Add createCreateGroup 0 3
		createTableLayout.Controls.Add statusLabel 0 4
		
		createTypeCheck boxTypeCheckButton ""
		
		cb_CollisionOpsSelectionChanged()
		
		createTableLayout
	),
	
	fn dispatchOnFormClosing s e =
	(
		init_RSL_CollisionOps.onFormClosing s e
	),
	
	fn onFormClosing s e =
	(
		writeLocalConfigINI()
		
		try (init_RSL_CollisionOps.changeForm.Close()) catch()
		try (init_RSL_CollisionOps.convertToRexForm.Close()) catch()
		try (init_RSL_CollisionOps.selectAttributeForm.Close()) catch()
	),
	
	fn dispatchOnFormShown s e =
	(
		init_RSL_CollisionOps.onFormShown s e
	),
	
	fn onFormShown s e =
	(
		
	),
	
	fn dispatchOnFormResize s e =
	(
		init_RSL_CollisionOps.formResize s e
	),
	
	fn formResize s e =
	(
		if attributeCheckButton.checked then
		(
			attributeListView.columns.Item[1].width = (attributeListView.width - attributeListView.columns.Item[0].width) - 4
		)
		
		if rexBoundCheckButton.checked then
		(
			if RexBoundMaterialListView.columns.Count > 0 then
			(
				RexBoundMaterialListView.columns.Item[1].width = (RexBoundMaterialListView.width - RexBoundMaterialListView.columns.Item[0].width) - 4
			)
		)
	),
	
	fn dispatchModeCheck s e =
	(
		init_RSL_CollisionOps.modeCheck s e
	),
	
	fn modeCheck s e =
	(
		if s.Checked then
		(
			case s.name of
			(
				default:print s.name
				"createCheckButton":
				(
					callbacks.addScript #selectionSetChanged "init_RSL_CollisionOps.cb_CollisionOpsSelectionChanged()" id:#RSL_CollisionOps_createCallBacks
					
					surfaceCheckButton.checked = false
					attributeCheckButton.checked = false
					rexBoundCheckButton.checked = false
					
					if currentTool != undefined then currentTool.Dispose()
					currentTool = createCreateControls()
					
					mainTableLayout.Controls.Add currentTool 0 2
					
					CollisionForm.Height = 474
				)
				"surfaceCheckButton":
				(
					callbacks.addScript #selectionSetChanged "init_RSL_CollisionOps.cb_CollisionOpsSurfaceSelectionChanged()" id:#RSL_CollisionOps_surfaceCallBacks
					
					rexBoundCheckButton.checked = false
					createCheckButton.checked = false
					attributeCheckButton.checked = false
					
					if currentTool != undefined then currentTool.Dispose()
					currentTool = surfaceTypeControls()
					
					mainTableLayout.Controls.Add currentTool 0 2
					
					CollisionForm.Height = 768
				)
				"attributeCheckButton":
				(
					callbacks.removeScripts id:#RSL_CollisionOps_createCallBacks
					callbacks.removeScripts id:#RSL_CollisionOps_surfaceCallBacks
					
					surfaceCheckButton.checked = false
					rexBoundCheckButton.checked = false
					createCheckButton.checked = false
					
					if currentTool != undefined then currentTool.Dispose()
					currentTool = createAttributeControls()
					
					mainTableLayout.Controls.Add currentTool 0 2
					
					CollisionForm.Height = 394
				)
				"rexBoundCheckButton":
				(
					callbacks.removeScripts id:#RSL_CollisionOps_createCallBacks
					callbacks.removeScripts id:#RSL_CollisionOps_surfaceCallBacks
					
					surfaceCheckButton.checked = false
					attributeCheckButton.checked = false
					createCheckButton.checked = false
					
					if currentTool != undefined then currentTool.Dispose()
					currentTool = createRexBoundForm()
					
					mainTableLayout.Controls.Add currentTool 0 2
					
					CollisionForm.Height = 512
				)
			)
		)
		else
		(
			callbacks.removeScripts id:#RSL_CollisionOps_createCallBacks
			
			if currentTool != undefined then currentTool.Dispose()
			CollisionForm.Height = 58
		)
	),
	
	fn dispatchHelpButtonPressed s e =
	(
		init_RSL_CollisionOps.helpButtonPressed s e
	),
	
	fn helpButtonPressed s e =
	(
		ShellLaunch helpLink ""
	),
	
	fn createForm =
	(
		clearListener()
		
		--Set the parent of the form to be Max. 
		--Get the max handle pointer.
		local maxHandlePointer=(Windows.GetMAXHWND())

		--Convert the HWND handle of Max to a dotNet system pointer
		local sysPointer = DotNetObject "System.IntPtr" maxHandlePointer

		--Create a dotNet wrapper containing the maxHWND
		local maxHwnd = DotNetObject "MaxCustomControls.Win32HandleWrapper" sysPointer
		
-- 		CollisionForm = RS_dotNetUI.maxForm "CollisionForm" text:" R* Collision Operations V1.2" size:[250, 90] min:[250, 90] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
-- 		CollisionForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		CollisionForm = RS_dotNetUI.form "CollisionForm" text:" R* Collision Operations V1.2" size:[320, 90] min:[250, 90] borderStyle:RS_dotNetPreset.FB_SizableToolWindow
		CollisionForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").Manual
		
		dotnet.addEventHandler CollisionForm "FormClosing" dispatchOnFormClosing
		dotnet.addEventHandler CollisionForm "Shown" dispatchOnFormShown
		dotnet.addEventHandler CollisionForm "Resize" dispatchOnFormResize
		dotnet.addEventHandler CollisionForm "Enter" disableAccelerators 
		
		local rowArray = #((dataPair type:"Absolute" value:24),(dataPair type:"Absolute" value:32),(dataPair type:"Absolute" value:24))
		mainTableLayout = RS_dotNetUI.tableLayout "mainTableLayout" text:"mainTableLayout" collumns:#((dataPair type:"Absolute" value:32)) \
									rows:rowArray dockStyle:RS_dotNetPreset.DS_Fill
		
		local columnArray = for i = 1 to 3 collect (dataPair type:"Percent" value:50)
		modeButtonsTableLayout = RS_dotNetUI.tableLayout "modeButtonsTableLayout" text:"modeButtonsTableLayout" \
											collumns:columnArray rows:#((dataPair type:"Percent" value:50)) dockStyle:RS_dotNetPreset.DS_Fill
		
		createCheckButton = RS_dotNetUI.checkBox "createCheckButton" text:(toUpper "Create") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler createCheckButton "click" dispatchModeCheck
		
		surfaceCheckButton = RS_dotNetUI.checkBox "surfaceCheckButton" text:(toUpper "Surface Type Editor") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler surfaceCheckButton "click" dispatchModeCheck
		
		attributeCheckButton = RS_dotNetUI.checkBox "attributeCheckButton" text:(toUpper "Attribute Editor") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler attributeCheckButton "click" dispatchModeCheck
		
		rexBoundCheckButton = RS_dotNetUI.checkBox "rexBoundCheckButton" text:(toUpper "RexBound Editor") appearance:RS_dotNetPreset.AC_Button dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler rexBoundCheckButton "click" dispatchModeCheck
		
		helpButton = RS_dotNetUI.Button "helpButton" text:(toUpper "Help") dockStyle:RS_dotNetPreset.DS_Fill
		dotnet.addEventHandler helpButton "click" dispatchHelpButtonPressed
		
		modeButtonsTableLayout.Controls.Add createCheckButton 0 0
-- 		modeButtonsTableLayout.Controls.Add surfaceCheckButton 1 0
		modeButtonsTableLayout.Controls.Add attributeCheckButton 1 0
		modeButtonsTableLayout.Controls.Add rexBoundCheckButton 2 0
		
		mainTableLayout.Controls.Add helpButton 0 0
		mainTableLayout.Controls.Add modeButtonsTableLayout 0 1
		
		readLocalConfigINI()
		readMaterialDat()
		
		CollisionForm.Controls.Add mainTableLayout
		
		CollisionForm.Show (maxHwnd)
		
-- 		CollisionForm.height = 1024
		
		CollisionForm
	)
)

if init_CollisionOps_form != undefined then
(
	init_CollisionOps_form.Close()
	try (init_RSL_CollisionOps.processForm.Close()) catch()
	try (init_RSL_CollisionOps.changeForm.Close()) catch()
	try (init_RSL_CollisionOps.convertToRexForm.Close()) catch()
	try (init_RSL_CollisionOps.selectAttributeForm.Close()) catch()
)

init_RSL_CollisionOps = RSL_CollisionOps()

init_CollisionOps_form = init_RSL_CollisionOps.createForm()