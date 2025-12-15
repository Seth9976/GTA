
if getLODChildren == undefined then
(
	filein "gta\\utils\\gtautilityfunc.ms"
)

try (destroyDialog RSL_LOD_Baker) catch()

rollout RSL_LOD_Baker "R* LOD Baker" width:256
(
	local sizeArray = #([2048, 2048], [1024, 1024], [512, 512], [256, 256], [128, 128], [64, 64], [32, 32], [16, 16])
	local fileTypeArray = #(".bmp", ".tif")
	local outputDir
	
	local renderBitmap
	local bitMapArray = #()
	
	local bakeSourceArray = #()
	local decalSourceArray = #()
	
	local completeFile
	local diffuseFile
	local normalFile
	local specularFile
	local alphaFile
	
	local decalCompositer
	
	fn pickValidObject object =
	(--and (classOf object) != XrefObject)
		(getAttrClass object) == "Gta Object" and (findItem bakeSourceArray object) == 0 and (findItem decalSourceArray object) == 0
	)
	
	fn pickValidDecalObject object =
	(--and (classOf object) != XrefObject) 
		(getAttrClass object) == "Gta Object" and (findItem bakeSourceArray object) == 0
	)
	
	group "Bake Objects"
	(
		multiListBox mlbx_bakeObjects "Bake Sources"
		button btn_selected "From Selection" across:2 width:116 offset:[-2, 0]
		button btn_remove "Remove Selected" width:116 offset:[4, 0]
		pickbutton pkb_bakeObject "Pick Bake Object" width:238 filter:pickValidObject --autoDisplay:true
		multiListBox mlbx_bakeDecals "Decal Sources" height:4
		button btn_selectedDecals "From Selection" across:2 width:116 offset:[-2, 0]
		button btn_removeDecals "Remove Selected" width:116 offset:[4, 0]
		pickbutton pkb_bakeDecal "Pick Decal Object" width:238 filter:pickValidObject --autoDisplay:true
	)
	
	group "LOD Object"
	(
		dropdownlist ddl_LODType "LOD Type" items:#("LOD", "SLOD")
		checkBox chkb_LODbox "Box" across:3 checked:true
		checkBox chkb_LODCustom "Custom"
		checkBox chkb_LODBakeCopy "Bake Object"
		pickbutton pkb_LODCustom "Pick Custom LOD" width:238 enabled:false filter:pickValidObject autoDisplay:true
		checkBox chkb_flatten "Flatten UVs" enabled:false
		editText edt_LODname "LOD Name (\"_LOD\" is added automatically)" labelOnTop:true width:238 offset:[-4,0]
	)
	
	group "Bake Options"
	(
		label lbl_rayOffset "Ray Offset:" align:#left across:2
		spinner spn_rayOffset range:[0.0, 10000.0, 1.0]
		label lbl_padding "Padding:" align:#left across:2
		spinner spn_padding range:[0, 100, 2] type:#integer
		dropDownList ddl_hitType "Hit Type" items:#("Closest", "Furthest")
		checkBox chkb_complete "Complete Map" across:3 offset:[0,3]
		button btl_completeFile "..." width:68 offset:[16,0]
		colorPicker cpk_completeBack align:#right color:(color 255 127 255) fieldWidth:58 height:21 offset:[2,0]
		checkBox chkb_diffuse "Diffuse Map" checked:true across:3
		button btl_diffuseFile "..." width:68 offset:[16,0]
		colorPicker cpk_completeDiffuse align:#right color:(color 255 127 255) fieldWidth:58 height:21 offset:[2,0]
		checkBox chkb_normal "Normal Map" across:2
		button btl_normalFile "..." width:68 offset:[-42,0]
		checkBox chkb_specular "Specular Map" across:2
		button btl_specularFile "..." width:68 offset:[-42,0]
		checkBox chkb_alpha "Alpha Map" across:2
		button btl_alphaFile "..." width:68 offset:[-42,0]
		dropdownlist ddl_size "Size" items:(for entry in sizeArray collect (entry as string)) selection:2
		button btn_output "Pick Output Directory" width:238
		button btn_bake "Bake LOD" width:238 enabled:false
	)
	
	
	
	
	
	-- FUNCTIONS TO SAVE/LOAD USER SETTINGS		
	------------------------------------------------------------------------------------------------
	fn UpdateLocalConfigFileSave =
	(
		setINISetting (RsConfigGetWildWestDir() +"script/max/rockstar_london/config/user.ini") "LODBaker" "Output" (btn_output.text as string)
		setINISetting (RsConfigGetWildWestDir() +"script/max/rockstar_london/config/user.ini") "LODBaker" "chkb_LODbox" (chkb_LODbox.checked as string)
		setINISetting (RsConfigGetWildWestDir() +"script/max/rockstar_london/config/user.ini") "LODBaker" "chkb_LODCustom" (chkb_LODCustom.checked as string)
		setINISetting (RsConfigGetWildWestDir() +"script/max/rockstar_london/config/user.ini") "LODBaker" "chkb_LODBakeCopy" (chkb_LODBakeCopy.checked as string)
		setINISetting (RsConfigGetWildWestDir() +"script/max/rockstar_london/config/user.ini") "LODBaker" "cpk_completeDiffuse" (cpk_completeDiffuse.color as string)
	)
	
	fn UpdateLocalConfigFileLoad =
	(
		fPath = undefined
		try(
			fPath = getINISetting (RsConfigGetWildWestDir() +"script/max/rockstar_london/config/user.ini") "LODBaker" "Output" 
			chkb_LODbox.checked = getINISetting (RsConfigGetWildWestDir() +"script/max/rockstar_london/config/user.ini") "LODBaker" "chkb_LODbox" as BooleanClass
			chkb_LODCustom.checked = getINISetting (RsConfigGetWildWestDir() +"script/max/rockstar_london/config/user.ini") "LODBaker" "chkb_LODCustom" as BooleanClass
			chkb_LODBakeCopy.checked = getINISetting (RsConfigGetWildWestDir() +"script/max/rockstar_london/config/user.ini") "LODBaker" "chkb_LODBakeCopy" as BooleanClass
			cpk_completeDiffuse.color = execute (getINISetting (RsConfigGetWildWestDir() +"script/max/rockstar_london/config/user.ini") "LODBaker" "cpk_completeDiffuse")
		)
		catch()
		fPath;
	)
	
	
	
	
	
	----------------------------------------------------------------------------------------------
	-- Check to make sure the settings are valid before choosing bake
	------------------------------------------------------------------------------------------------
	
	fn validBakeNodes =
	(
		local result = true
		
		for object in bakeSourceArray do
		(
			if not (isValidNode object) then
			(
				result = false
			)
		)
		
		result
	)
	
	fn enableBake =
	(
		local result = false
		
		case of
		(
			(chkb_LODbox.checked and (validBakeNodes())):result = true --and (pkb_bakeObject.object.material != undefined)
			(chkb_LODCustom.checked and (isValidNode pkb_LODCustom.object) and (validBakeNodes())):result = true --and (pkb_bakeObject.object.material != undefined)
			(chkb_LODBakeCopy.checked and (validBakeNodes())):result = true -- and (pkb_bakeObject.object.material != undefined)
		)
		
		if not chkb_complete.checked and not chkb_diffuse.checked and not chkb_normal.checked and not chkb_specular.checked and not chkb_alpha then
		(
			result = false
		)
		
		if outputDir == undefined then
		(
			result = false
		)
		
		result
	)
	
	
	
	-------------------------------------------------------------------------------------------------------------------------------------------------
	--- Material COnversion Functions
	-------------------------------------------------------------------------------------------------------------------------------------------------------
	
	
	fn collectRageShaderAttributes rageShader = -- collects the variable names and values from the rage shader
	(
		local outArray = #(#(),#(),#())
		if (classOf rageShader) == Rage_Shader then
		(
			local count = RstGetVariableCount rageShader
			local isAlphaShader = RstGetIsAlphaShader rageShader
			
			append outArray[1] "Name"
			append outArray[2] "string"
			append outArray[3]  rageShader.name
			
			append outArray[1] "Shader"
			append outArray[2] "shaderList"
			append outArray[3]  (RstGetShaderName rageShader)
			
			local textureCount = 0
			
			--for i = 1 to count where (matchPattern (RstGetVariableType rageShader i) pattern:"Texmap") do textureCount += 1
			
			for i = 1 to count  do	(
				if (RstGetVariableType rageShader i) == "texmap" then textureCount += 1		
			)
			
			for i = 1 to count do
			(
				local name = (RstGetVariableName rageShader i)
				local variableType = (RstGetVariableType rageShader i)
				local variable = (RstGetVariable rageShader i)
				
				if (classOf variable) == float and variable < 0.01 then variable = 0.0
				
				append outArray[1] name
				append outArray[2] variableType
				append outArray[3] variable
				
				if name == "Diffuse Texture" and isAlphaShader == true then
				(
					local alphaTexture
					local subTexture = (getSubTexmap rageShader (textureCount + i))
					
					if subTexture != undefined then
					(
						alphaTexture = (getSubTexmap rageShader (textureCount + i)).filename
					)
					else
					(
						alphaTexture = ""
					)
					
					append outArray[1] "Alpha Texture"
					append outArray[2] "texmap"
					append outArray[3] alphaTexture
				)
			)
		)
		outArray
	)

	fn convertSpecularValues intensity fallOff = -- converts the glossiness and specular level values
	(
		local outPoint2 = [0,0]
		
		outPoint2.x = (fallOff / 2000) * 100
		outPoint2.y = 100.0 * intensity
		outPoint2
	)
	
	fn switchAlphaToVertex object =
	(
		if (polyop.getMapSupport object -2) then
		(
			convertToPoly object
			
			polyop.defaultMapFaces object 0
			
			local mapVertCount = polyop.getNumMapVerts object -2
			polyop.setNumMapVerts object 0 mapVertCount keep:false
			
			for face in object.faces do
			(
				local mapVertIndices = polyop.getMapFace object -2 face.index
				
				polyop.setMapFace object 0 face.index mapVertIndices
				
				local mapVertArray = for index in mapVertIndices collect (polyop.getMapVert object -2 index)
				
				for i = 1 to mapVertArray.count do
				(
					polyop.setMapVert object 0 mapVertIndices[i] mapVertArray[i]
				)
			)
		)
	)

	fn createStandardMaterial rageShaderProperties object =
	(
		local material = StandardMaterial()
		
		local isDecal = false
		
		for i = 1 to rageShaderProperties[1].count do
		(
			case (rageShaderProperties[1][i]) of
			(
				"Name":
				(
					material.name = rageShaderProperties[3][i]
				)
				"Shader":
				(
					isDecal = (matchPattern rageShaderProperties[3][i] pattern:"*decal*")
					
-- 					if isDecal then
-- 					(
-- 						switchAlphaToVertex object
-- 					)
				)
				"Diffuse Texture":
				(
					local diffuseAndSpecularColour = bitmaptexture filename:rageShaderProperties[3][i]
					diffuseAndSpecularColour.alphasource  = 2
					
					material.diffuseMap = diffuseAndSpecularColour
					material.specularMap = diffuseAndSpecularColour
				)
				"Alpha Texture":
				(
					if chkb_alpha.checked or isDecal then
					(
						local opacityTexure = bitmaptexture filename:rageShaderProperties[3][i]
						opacityTexure.alphasource = 2
						
						local opacityMap = opacityTexure
						
						if isDecal then
						(
							opacityMap = mix map2:opacityTexure mask:(VertexColor())
							
							material.opacityMap = opacityMap
						)
						else
						(
							if opacityMap.filename != "" then
							(
								material.opacityMap = opacityMap
							)
						)
					)
				)
				"Bump Texture":
				(
					local normal = Normal_Bump normal_map:(bitmaptexture filename:rageShaderProperties[3][i])
					
					material.bumpMap = normal
					material.bumpMapAmount = 100
				)
				"Specular Texture":
				(
					local specularLevelAndGlossiness = bitmaptexture filename:rageShaderProperties[3][i]
					specularLevelAndGlossiness.alphasource  = 2
					
					material.specularLevelMap = specularLevelAndGlossiness
					material.glossinessMap = specularLevelAndGlossiness
				)
				"specular map intensity mask color":
				(
					material.Specular = (rageShaderProperties[3][i] * 255) as color
				)
				"Specular Falloff":
				(
					material.specularLevel = (convertSpecularValues (rageShaderProperties[3][i] as float) (rageShaderProperties[3][i] as float)).x
				)
				"Specular Intensity":
				(
					material.glossiness = (convertSpecularValues (rageShaderProperties[3][i] as float) (rageShaderProperties[3][i] as float)).y
				)
				"Environment Texture":
				(
					local reflectionMap = bitmaptexture filename:rageShaderProperties[3][i]
					reflectionMap.alphasource  = 2
					
					material.reflectionMap = reflectionMap
				)
				"Reflectivity":
				(
					material.reflectionMapAmount = (rageShaderProperties[3][i] as float)
				)
				
-- 				default:
-- 				(
-- 					format "Name: % Type: % Variable: %\n" rageShaderProperties[1][i] rageShaderProperties[2][i] rageShaderProperties[3][i]
-- 				)
			)
		)
		
		material
	)
	
	fn detachDecal object ID =
	(
		local decalObject
		local faceArray = for face in object.faces where (polyop.getFaceMatID object face.index) == ID collect face.index
		
		if faceArray.count > 0 then
		(
			polyop.detachFaces object faceArray delete:true asNode:true name:"RSL_LOD_Bake_Detached"
			
			decalObject = getNodeByName "RSL_LOD_Bake_Detached" exact:true
			decalObject.name = "RSL_BAKE_DECAL"
		)
		
		decalObject
	)

	fn processMaterial object =
	(
		local material = object.material
		
		case (classOf material) of
		(
			rage_shader:
			(
				local shaderProps = collectRageShaderAttributes material
				object.material = (createStandardMaterial shaderProps object)
				object.material.name += "_SCV"
				
-- 				meditMaterials[activeMeditSlot] = object.material
			)
			MultiMaterial:
			(
				local newMulti = multimaterial numSubs:(material.materialList.count)
				newMulti.name = material.name + "_SCV"
				
				for i = 1 to material.MaterialList.count do
				(
					
					local subMaterial = material.MaterialList[i]
					
					if (classOf submaterial) ==  rage_shader then
					(
						local shaderProps = collectRageShaderAttributes submaterial
						local newMaterial = (createStandardMaterial shaderProps object)
						
						newMulti.MaterialList[i] = newMaterial
						
						local isDecal = (matchPattern shaderProps[3][2] pattern:"*decal*") or (matchPattern shaderProps[3][2] pattern:"cutout*") 
						
						if isDecal then
						(
							switchAlphaToVertex object
							
							local ID = material.MaterialIDList[i]
							
							local decalObject = detachDecal object ID
							
							if (isValidNode decalObject) then
							(
								decalObject.material = newMaterial
								
								append decalSourceArray decalObject
							)
						)
					)
					else
					(
						newMulti.MaterialList[i] = submaterial
					)
					
					if classOf material.names[i] == string then
					(
						newMulti.names[i] = material.names[i]
					)
					
					newMulti.MaterialIDList[i] = material.MaterialIDList[i]
				)
				
-- 				meditMaterials[activeMeditSlot] = newMulti
				
				object.material = newMulti
			)
		)
		
-- 		activeMeditSlot += 1
	)
	----------------------------------------------------------------------------------------------------------------------------------------------------
	--
	----------------------------------------------------------------------------------------------------------------------------------------------------
	
	fn generateBox object =
	(
		local bounds = nodeLocalBoundingBox object
		
		local position = object.position
		position.z = bounds[1].z
		
		local width = bounds[2].x - bounds[1].x
		local length = bounds[2].y - bounds[1].y
		local height = bounds[2].z - bounds[1].z
		
		local LODBox = box pos:position width:width length:length height:height name:(edt_LODname.text + "_" + ddl_LODType.selected)
		LODBox.pivot = object.pivot
		
		addModifier LODBox (push Push_Value:0.0001)
		
		resetXform LODBox
		convertToPoly LODBox
		
		LODBox
	)
	
	fn flattenUVMapping object bakeChannel flattenAngle flattenSpacing flattenRotate flattenFillHoles =
	(
		undo "Flatten Mapping" on
		(
			unwrapMod = unwrap_UVW()
			
			unwrapMod.setAlwaysEdit false
			unwrapMod.setTVSubObjectMode 3		-- Needed else the wholeObjectFlatten will not happen
			unwrapMod.setFlattenAngle flattenAngle 
			unwrapMod.setFlattenSpacing flattenSpacing 
			unwrapMod.setFlattenNormalize true
			unwrapMod.setFlattenRotate flattenRotate 
			unwrapMod.setFlattenFillHoles flattenFillHoles 
			unwrapMod.setApplyToWholeObject true
			unwrapMod.name = "Automatic Flatten UVs"
			
			addModifier object unwrapMod
			
			unwrapMod.setMapChannel bakeChannel
			
			unwrapMod.flattenMapByMatID \
				flattenAngle  \
				flattenSpacing  \
				true \
				0 \
				flattenRotate  \
				flattenFillHoles 
		)
	)
	
	fn createRageShader complete diffuse normal specular alpha =
	(
		local newRageShader = Rage_Shader()
		local diffuseTexture
		
		if complete != undefined then
		(
			diffuseTexture = complete
		)
		else
		(
			diffuseTexture = diffuse
		)
		
		local shaderName
		
		if complete != undefined then
		(
			shaderName = "default.sps"
		)
		else
		(
			case of
			(
				(normal != undefined):shaderName = "normal"
				(normal != undefined and specular != undefined):shaderName = "normal_spec"
			)
			
			if shaderName == undefined then
			(
				shaderName = "default"
				
				if alpha != undefined then
				(
					shaderName = "alpha"
				)
			)
			else
			(
				if alpha != undefined then
				(
					shaderName += "_alpha"
				)
			)
			
			shaderName += ".sps"
		)
		
		RstSetShaderName newRageShader shaderName
		
		local textureCount = getNumSubTexmaps newRageShader
		if (RstGetIsAlphaShader newRageShader) then
		(
			textureCount /= 2
		)
		
		for i = 1 to RstGetVariableCount newRageShader do
		(
			case of
			(
				((RstGetVariableName newRageShader i) == "Diffuse Texture"):
				(
					RstSetVariable newRageShader i diffuseTexture.bitmap.filename
					
					if alpha != undefined then
					(
						setSubTexmap newRageShader (i + textureCount) (bitmaptexture bitmap:alpha.bitmap)
					)
				)
				((RstGetVariableName newRageShader i) == "Bump Texture"):RstSetVariable newRageShader i normal.bitmap.filename
				((RstGetVariableName newRageShader i) == "Specular Texture"):RstSetVariable newRageShader i specular.bitmap.filename
			)
		)
		
		newRageShader
	)
	
	fn bakeDecals LODObject outputName projMod =
	(
		LODObject.material = Standardmaterial diffuse:cpk_completeDiffuse.color opacity:0.0 selfIllumAmount:100.0
		local bakeArray = #()
		
		for object in decalSourceArray do
		(
			local BakeObject = object
			
			if object.name != "RSL_BAKE_DECAL" then
			(
				BakeObject = copy object
				BakeObject.name = "RSL_BAKE_DECAL"
				processMaterial BakeObject
			)
			
			addModifier BakeObject (push Push_Value:0.01)
			convertTo BakeObject editable_poly
			
			append bakeArray BakeObject
		)
		
		for object in bakeArray do
		(
			projMod.addObjectNode object
		)
		
		local size = sizeArray[ddl_size.selection]
		local bakeProperties = LODObject.INodeBakeProperties
		bakeProperties.bakeChannel = 1
		bakeProperties.nDilations = 0
		bakeProperties.removeAllBakeElements()
		bakeProperties.bakeEnabled = true
		
		local bakeProjProperties = LODObject.INodeBakeProjProperties
		bakeProjProperties.projectionMod = projMod
		
		for i = 1 to (projMod.numGeomSels()) do
		(
			bakeProjProperties.projectionModTarget = projMod.getGeomSelName i
		)
		
		bakeProjProperties.hitWorkingModel = true --false
		bakeProjProperties.warnRayMiss = false
		bakeProjProperties.useCage = false
		bakeProjProperties.rayOffset = spn_rayOffset.value
		bakeProjProperties.hitResolveMode = #closest
		bakeProjProperties.cropAlpha = true
		bakeProjProperties.enabled = true
		
		local outputFile = (outputDir + "\\" +  outputName + "_Decal_D.bmp") 
		
		local diffuseMapRender = DiffuseMap outputSzX:size.x outputSzY:size.y
		diffuseMapRender.fileName = (getFilenameFile outputFile) 
		diffuseMapRender.fileType = outputFile
		diffuseMapRender.backgroundColor = cpk_completeDiffuse.color
		
		bakeProperties.addBakeElement diffuseMapRender
		
		outputFile = (outputDir + "\\" +  outputName + "_Decal_A.bmp") 
		
		local alphaMapRender = AlphaMap outputSzX:size.x outputSzY:size.y
		alphaMapRender.fileName = (getFilenameFile outputFile) 
		alphaMapRender.fileType = outputFile
		alphaMapRender.backgroundColor = black
		
		bakeProperties.addBakeElement alphaMapRender
		
		renderBitmap = bitmap size.x size.y
		render rendertype:#bakeSelected to: renderBitmap vfb:true ditherTrueColor:false
		close renderBitmap
		
		projMod.deleteAll()
		
		try (delete bakeArray) catch()
		
		for i = decalSourceArray.count to 1 by -1 do
		(
			if not (isValidNode decalSourceArray[i]) then
			(
				deleteItem decalSourceArray i
			)
		)
		
		dataPair diffuse:diffuseMapRender.bitmap alpha:alphaMapRender.bitmap
	)
	
	fn combineDecalRender source =
	(
		local width = source.diffuse.width
		local height = source.diffuse.height
		
		local result = bitmap width height
		
		progressStart "Compositing..."
		
		for h = 0 to height - 1 do 
		(
			local diffuseLine = getPixels source.diffuse [0, h] width
			local alphaLine = getPixels source.alpha [0, h] width
			
			local newLine = for i = 1 to diffuseLine.count collect
			(
				color diffuseLine[i].r diffuseLine[i].g diffuseLine[i].b alphaLine[i].r
			)
			
			setPixels result [0, h] newLine
			
			if (mod h 32) == 0.0 then display result
			
			progressUpdate ((h + 1) as float / height * 100.0)
		)
		
		progressEnd()
		
		undisplay result
		
		result
	)
	
	fn combineDiffuseAndDecal diffuse decal =
	(
		local width = diffuse.width
		local height = diffuse.height
		
		local result = bitmap width height
		
		progressStart "Compositing..."
		
		for h = 0 to height - 1 do 
		(
			local diffuseLine = getPixels diffuse [0, h] width
			local decalLine = getPixels decal [0, h] width
			
			local newLine = for i = 1 to diffuseLine.count collect
			(
				local a = decalLine[i].a / 255
				local r = (diffuseLine[i].r * (1 - a)) + (decalLine[i].r * a)
				local g = (diffuseLine[i].g * (1 - a)) + (decalLine[i].g * a)
				local b = (diffuseLine[i].b * (1 - a)) + (decalLine[i].b * a)
				
				color r g b (a * 255)
			)
			
			setPixels result [0, h] newLine
			
			if (mod h 32) == 0.0 then display result
			
			progressUpdate ((h + 1) as float / height * 100.0)
		)
		
		progressEnd()
		
		undisplay result
		
		result
	)
	
	fn LODMeshFromBake bakeArray = 
	(
		local result
		
		if bakeArray.count > 1 then
		(
			local center = [0,0,0]
			
			for obj in bakeArray do
			(
				center += obj.center
			)
			
			center /= bakeArray.count
			
			result = box pos:center
			convertToPoly result
			delete result.faces
			delete result.verts
			
			for obj in bakeArray do
			(
				local copyObj = convertToPoly (copy obj)
				copyObj.material = undefined
				polyop.setFaceMatID copyObj (for f in copyObj.faces collect f.index) 1
				
				polyop.attach result copyObj
			)
			
			update result
		)
		else
		(
			result = convertToPoly (copy bakeArray[1])
			result.material = undefined
			polyop.setFaceMatID result (for f in result.faces collect f.index) 1
		)
		
		convertToMesh result
		
		result
	)
	
	fn bakeLOD =
	(
		freeSceneBitmaps()
		gc()
		
		local LODObject
		local outputName = (edt_LODname.text + "_" + ddl_LODType.selected)
		
		local bakeArray = #()
		local LODChildArray = #()
		
		activeMeditSlot = 1
		
		for object in bakeSourceArray do
		(
			local BakeObject 
			
			if (classOf object) == XrefObject then
			(
				if doesFileExist object.filename then
				(
					if (stricmp object.name object.objectName) == 0 then
					(
						object.name = uniqueName object.objectName
					)
					
					local merged = mergeMAXFile object.filename #(object.objectName) #renameMtlDups quiet:true
					
					if merged then
					(
						BakeObject = getNodeByName object.objectName exact:true
						BakeObject.transform = object.transform
					)
				)
			)
			else
			(
				BakeObject = copy object
			)
			
			if BakeObject != undefined then
			(
				BakeObject.name = "RSL_BAKE_OBJECT"
				processMaterial BakeObject
				append bakeArray BakeObject
			)
		)
		
		if chkb_LODbox.checked then
		(
			LODObject = generateBox pkb_bakeObject.object
			
			select LODObject
			flattenUVMapping LODObject 1 45.0 0.001 true true
		)
		else
		(
			if chkb_LODCustom.checked then
			(
				outputName = pkb_LODCustom.object.name
				
				LODObject = pkb_LODCustom.object
				--LODObject.name = --edt_LODname.text + "_" + ddl_LODType.selected
				
				addModifier LODObject (push Push_Value:0.0001)
				convertTo LODObject editable_mesh
				select LODObject
				
				local LODChildren = getLODChildren LODObject
				
				for child in LODChildren do
				(			
					RsSceneLink.RemoveContainer LinkType_LOD child
					append LODChildArray child
				)
				
				if chkb_flatten.checked then
				(
					flattenUVMapping LODObject 1 45.0 0.001 true true
				)
			)
			else
			(
				LODObject = LODMeshFromBake bakeArray
				LODObject.name = outputName
				
				addModifier LODObject (push Push_Value:0.0001)
				convertTo LODObject editable_mesh
				
				select LODObject
				flattenUVMapping LODObject 1 45.0 0.001 true true
			)
		)
		
		local projMod = projection()
		addModifier LODObject projMod
		
		local decalPass
		
		if chkb_diffuse.checked and decalSourceArray.count > 0 then
		(
			decalPass = bakeDecals LODObject outputName projMod
		)
		
		for object in bakeArray do
		(
			projMod.addObjectNode object
		)
		
		local size = sizeArray[ddl_size.selection]
		local bakeProperties = LODObject.INodeBakeProperties
		bakeProperties.bakeChannel = 1
		bakeProperties.nDilations = spn_padding.value
		bakeProperties.removeAllBakeElements()
		bakeProperties.bakeEnabled = true
		
		local bakeProjProperties = LODObject.INodeBakeProjProperties
		bakeProjProperties.projectionMod = projMod
		
		for i = 1 to (projMod.numGeomSels()) do
		(
			bakeProjProperties.projectionModTarget = projMod.getGeomSelName i
		)
		
-- 		bakeProjProperties.projectionModTarget = projMod.getGeomSelName 1
		
		bakeProjProperties.hitWorkingModel = false
		bakeProjProperties.warnRayMiss = false
		bakeProjProperties.useCage = false
		bakeProjProperties.rayOffset = spn_rayOffset.value
		bakeProjProperties.hitResolveMode = ddl_hitType.selected as name --#furthest --#closest
		bakeProjProperties.enabled = true
		
		local completeMapRender
		local diffuseMapRender
		local normalMapRender
		local specularMapRender
		local alphaMapRender
		local skyLightObject
		local SceneRadiosityCurrent
		bitMapArray = #()
		
		if chkb_complete.checked then
		(
			local outputFile = completeFile
			if outputFile == undefined then
			(
				outputFile = (outputDir + "\\" + outputName + "_CP_D.bmp") 
			)
			
			if (doesFileExist outputFile) and (getFileAttribute outputFile #readOnly) then
			(
				messageBox (outputFile + " is read only. Complete map will not be rendered.") title:"Error..."
			)
			else
			(
				local completeMapRender = CompleteMap outputSzX:size.x outputSzY:size.y
				completeMapRender.fileName = (getFilenameFile outputFile) 
				completeMapRender.fileType = outputFile
				completeMapRender.backgroundColor = cpk_completeBack.color
				
				bakeProperties.addBakeElement completeMapRender
				
				for light in lights do
				(
					light.enabled = false
				)
				
				skyLightObject = skyLight color:white
				
				SceneRadiosityCurrent = SceneRadiosity.radiosity
				
				SceneRadiosity.radiosity = (LightTrace rays:100)
			)
		)
		
		if chkb_diffuse.checked then
		(
			local outputFile = diffuseFile
			if outputFile == undefined then
			(
				outputFile = (outputDir + "\\" +  outputName + "_D.bmp") 
			)
			
			if (doesFileExist outputFile) and (getFileAttribute outputFile #readOnly) then
			(
				messageBox (outputFile + " is read only. Diffuse map will not be rendered.") title:"Error..."
			)
			else
			(
				local diffuseMapRender = DiffuseMap outputSzX:size.x outputSzY:size.y
				diffuseMapRender.fileName = (getFilenameFile outputFile) 
				diffuseMapRender.fileType = outputFile
				diffuseMapRender.backgroundColor = cpk_completeDiffuse.color
				
				bakeProperties.addBakeElement diffuseMapRender
			)
		)
		
		if chkb_normal.checked then
		(
			local outputFile = normalFile
			if outputFile == undefined then
			(
				outputFile = (outputDir + "\\" +  outputName + "_N.bmp") 
			)
			
			if (doesFileExist outputFile) and (getFileAttribute outputFile #readOnly) then
			(
				messageBox (outputFile + " is read only. Normal map will not be rendered.") title:"Error..."
			)
			else
			(
				local normalMapRender = NormalsMap outputSzX:size.x outputSzY:size.y
				normalMapRender.fileName = (getFilenameFile outputFile) 
				normalMapRender.fileType = outputFile
				normalMapRender.backgroundColor = (COLOR 127 127 255)
				
				bakeProperties.addBakeElement normalMapRender
			)
		)
		
		if chkb_specular.checked then
		(
			local outputFile = normalFile
			if outputFile == undefined then
			(
				outputFile = (outputDir + "\\" +  outputName + "_N.bmp") 
			)
			
			if (doesFileExist outputFile) and (getFileAttribute outputFile #readOnly) then
			(
				messageBox (outputFile + " is read only. Specular map will not be rendered.") title:"Error..."
			)
			else
			(
				local specularMapRender = SpecularMap outputSzX:size.x outputSzY:size.y
				specularMapRender.fileName = (getFilenameFile outputFile) 
				specularMapRender.fileType = outputFile
				specularMapRender.backgroundColor = black
				
				bakeProperties.addBakeElement specularMapRender
			)
		)
		
		if chkb_alpha.checked then
		(
			local outputFile = alphaFile
			if outputFile == undefined then
			(
				outputFile = (outputDir + "\\" +  outputName + "_A.bmp") 
			)
			
			if (doesFileExist outputFile) and (getFileAttribute outputFile #readOnly) then
			(
				messageBox (outputFile + " is read only. Specular map will not be rendered.") title:"Error..."
			)
			else
			(
				print "adding alpha!"
				local alphaMapRender = AlphaMap outputSzX:size.x outputSzY:size.y
				alphaMapRender.fileName = (getFilenameFile outputFile) 
				alphaMapRender.fileType = outputFile
				alphaMapRender.backgroundColor = black
				
				bakeProperties.addBakeElement alphaMapRender
			)
		)
		
		if renderBitmap != undefined then
		(
			close renderBitmap
		)
		
		renderBitmap = bitmap size.x size.y
		
		render rendertype:#bakeSelected to:renderBitmap vfb:true ditherTrueColor:false
		
		if chkb_complete.checked then
		(
			if isValidNode skyLightObject then
			(
				delete skyLightObject
			)
			
			if SceneRadiosityCurrent != undefined then
			(
				SceneRadiosity.radiosity = SceneRadiosityCurrent
			)
			
			for light in lights do
			(
				light.enabled = true
			)
		)
		
		close renderBitmap
		
		try (delete bakeArray) catch()
		
		if completeMapRender != undefined then
		(
			display completeMapRender.bitmap
		)
		
		if diffuseMapRender != undefined then
		(
			local finalMap = diffuseMapRender.bitmap
			
			if decalPass != undefined then
			(
				decalCompositer.CompositeDecals decalPass.diffuse.filename decalPass.alpha.filename diffuseMapRender.bitmap.filename
				
-- 				local filename = diffuseMapRender.bitmap.filename
-- 				local decalMap = combineDecalRender decalPass
				
				finalMap = openBitmap diffuseMapRender.bitmap.filename
				
-- 				finalMap.filename = filename
-- 				save finalMap
			)
			
			display finalMap
		)
		
		if normalMapRender != undefined then
		(
			display normalMapRender.bitmap
		)
		
		if specularMapRender != undefined then
		(
			display specularMapRender.bitmap
		)
		
		if alphaMapRender != undefined then
		(
			print "displaying alpha!"
			display alphaMapRender.bitmap
		)
		
		LODObject.material = (createRageShader completeMapRender diffuseMapRender normalMapRender specularMapRender alphaMapRender)
		LODObject.material.name = LODObject.name
		
		showTextureMap LODObject.material true
		
		bakeProperties.bakeEnabled = false
		bakeProjProperties.enabled = false
		
		addModifier LODObject (push Push_Value:-0.0001)
		convertToPoly LODObject
		
		if LODChildArray.count > 0 then
		(
			for child in LODChildArray do
			(
				RsSceneLink.AddContainer LinkType_LOD child
				RsSceneLink.SetParent LinkType_LOD child LODObject
			)
		)
		
		freeSceneBitmaps()
		gc()
	)
	
	
	
	
--------------------------------------------------------------------------------------
-- EVENT HANDLERS
---------------------------------------------------------------------------------------	
	
	
	on btn_selected pressed do
	(
		local selectionArray = selection as array
		
		if selectionArray.count > 0 then
		(
			for object in selectionArray do
			(
				if (pickValidObject object) then
				(
					appendIfUnique bakeSourceArray object
				)
			)
			
			if bakeSourceArray.count == 0 then
			(
				messageBox "No objects were added. None of them are valid bake objects." title:"Error..."
			)
			else
			(
				mlbx_bakeObjects.items = for object in bakeSourceArray collect object.name
			)
		)
		else
		(
			messageBox "No objects selected." title:"Error..."
		)
		
		btn_bake.enabled = enableBake()
	)
	
	on btn_remove pressed do
	(
		for i = mlbx_bakeObjects.selection.count to 1 by -1 do
		(
			if mlbx_bakeObjects.selection[i] then
			(
				deleteItem bakeSourceArray i
			)
		)
		
		mlbx_bakeObjects.items = for object in bakeSourceArray collect object.name
		
		btn_bake.enabled = enableBake()
	)
	
	on pkb_bakeObject picked node do
	(
		append bakeSourceArray node
		
		mlbx_bakeObjects.items = for object in bakeSourceArray collect object.name
		
		if bakeSourceArray.count == 1 then
		(
			edt_LODname.text = node.name
		)
		else
		(
			edt_LODname.text = ""
		)
		
		btn_bake.enabled = enableBake()
	)
	
	-- mlbx_bakeDecals btn_selectedDecals btn_removeDecals pkb_bakeDecal
	
	on btn_selectedDecals pressed do
	(
		local selectionArray = selection as array
		
		if selectionArray.count > 0 then
		(
			for object in selectionArray do
			(
				if (pickValidObject object) then
				(
					appendIfUnique decalSourceArray object
				)
			)
			
			if decalSourceArray.count == 0 then
			(
				messageBox "No objects were added. None of them are valid bake objects." title:"Error..."
			)
			else
			(
				mlbx_bakeDecals.items = for object in decalSourceArray collect object.name
			)
		)
		else
		(
			messageBox "No objects selected." title:"Error..."
		)
		
-- 		btn_bake.enabled = enableBake()
	)
	
	on btn_removeDecals pressed do
	(
		for i = mlbx_bakeDecals.selection.count to 1 by -1 do
		(
			if mlbx_bakeDecals.selection[i] then
			(
				deleteItem decalSourceArray i
			)
		)
		
		mlbx_bakeDecals.items = for object in decalSourceArray collect object.name
		
-- 		btn_bake.enabled = enableBake()
	)
	
	-- mlbx_bakeDecals btn_selectedDecals btn_removeDecals pkb_bakeDecal
	
	on pkb_bakeDecal picked node do
	(
		append decalSourceArray node
		
		mlbx_bakeDecals.items = for object in decalSourceArray collect object.name
		
-- 		if decalSourceArray.count == 1 then
-- 		(
-- 			edt_LODname.text = node.name
-- 		)
-- 		else
-- 		(
-- 			edt_LODname.text = ""
-- 		)
-- 		
-- 		btn_bake.enabled = enableBake()
	)
	
	
	on chkb_LODbox changed state do
	(
		chkb_LODbox.checked = true
		edt_LODname.enabled = true
		
		chkb_LODBakeCopy.checked = false
		chkb_LODCustom.checked = false
		pkb_LODCustom.enabled = false
		pkb_LODCustom.object = undefined
		pkb_LODCustom.text = "Pick Custom LOD"
		chkb_flatten.enabled = false
		
		btn_bake.enabled = enableBake()
	)
	
	on chkb_LODCustom changed state do
	(
		chkb_LODCustom.checked = true
		pkb_LODCustom.enabled = true
		chkb_flatten.enabled = true
		
		chkb_LODbox.checked = false
		chkb_LODBakeCopy.checked = false
		edt_LODname.enabled = false
		
		btn_bake.enabled = enableBake()
	)
	
	on chkb_LODBakeCopy changed state do
	(
		chkb_LODBakeCopy.checked = true
		edt_LODname.enabled = true
		
		chkb_LODbox.checked = false
		chkb_LODCustom.checked = false
		pkb_LODCustom.enabled = false
		pkb_LODCustom.object = undefined
		pkb_LODCustom.text = "Pick Custom LOD"
		chkb_flatten.enabled = false
		
		btn_bake.enabled = enableBake()
	)
	
	on pkb_LODCustom picked node do
	(
		btn_bake.enabled = enableBake()
	)
	
	on chkb_complete changed state do
	(
		if state then
		(
			chkb_diffuse.checked = false
			chkb_diffuse.enabled = false
			chkb_normal.checked = false
			chkb_normal.enabled = false
			chkb_specular.checked = false
			chkb_specular.enabled = false
			chkb_alpha.checked = false
			chkb_alpha.enabled = false
		)
		else
		(
			chkb_diffuse.enabled = true
			chkb_normal.enabled = true
			chkb_specular.enabled = true
			chkb_alpha.enabled = true
		)
		
		btn_bake.enabled = enableBake()
	)
	
	on btl_completeFile pressed do
	(
		completeFile = getOpenFilename caption:"Pick Bitmap..." types:"Bmp(*.bmp)|*.bmp"
		
		if completeFile != undefined then
		(
			if (getFileAttribute completeFile #readOnly) then
			(
				messageBox ((filenameFromPath completeFile) + " is read only.") title:"Error..."
				
				completeFile = undefined
			)
			else
			(
				btl_completeFile.text = (getFilenameFile completeFile)
			)
		)
		else
		(
			btl_completeFile.text = "..."
		)
	)
	
	on chkb_diffuse changed state do
	(
		if state then
		(
			chkb_normal.enabled = true
			chkb_specular.enabled = true
			chkb_alpha.enabled = true
			
			chkb_complete.checked = false
		)
		
		btn_bake.enabled = enableBake()
	)
	
	on btl_diffuseFile pressed do
	(
		diffuseFile = getOpenFilename caption:"Pick Bitmap..." types:"Bmp(*.bmp)|*.bmp"
		
		if diffuseFile != undefined then
		(
			if (getFileAttribute diffuseFile #readOnly) then
			(
				messageBox ((filenameFromPath diffuseFile) + " is read only.") title:"Error..."
				
				diffuseFile = undefined
			)
			else
			(
				btl_diffuseFile.text = (getFilenameFile diffuseFile)
			)
		)
		else
		(
			btl_diffuseFile.text = "..."
		)
	)
	
	on chkb_normal changed state do
	(
		btn_bake.enabled = enableBake()
	)
	
	on btl_normalFile pressed do
	(
		normalFile = getOpenFilename caption:"Pick Bitmap..." types:"Bmp(*.bmp)|*.bmp"
		
		if normalFile != undefined then
		(
			if (getFileAttribute normalFile #readOnly) then
			(
				messageBox ((filenameFromPath normalFile) + " is read only.") title:"Error..."
				
				normalFile = undefined
			)
			else
			(
				btl_normalFile.text = (getFilenameFile normalFile)
			)
		)
		else
		(
			btl_normalFile.text = "..."
		)
	)
	
	on chkb_specular changed state do
	(
		btn_bake.enabled = enableBake()
	)
	
	on btl_specularFile pressed do
	(
		specularFile = getOpenFilename caption:"Pick Bitmap..." types:"Bmp(*.bmp)|*.bmp"
		
		if specularFile != undefined then
		(
			if (getFileAttribute specularFile #readOnly) then
			(
				messageBox ((filenameFromPath specularFile) + " is read only.") title:"Error..."
				
				specularFile = undefined
			)
			else
			(
				btl_specularFile.text = (getFilenameFile specularFile)
			)
		)
		else
		(
			btl_specularFile.text = "..."
		)
	)
	
	on chkb_alpha changed state do
	(
		btn_bake.enabled = enableBake()
	)
	
	on btl_alphaFile pressed do
	(
		alphaFile = getOpenFilename caption:"Pick Bitmap..." types:"Bmp(*.bmp)|*.bmp"
		
		if alphaFile != undefined then
		(
			if (getFileAttribute alphaFile #readOnly) then
			(
				messageBox ((filenameFromPath alphaFile) + " is read only.") title:"Error..."
				
				alphaFile = undefined
			)
			else
			(
				btl_alphaFile.text = (getFilenameFile specularFile)
			)
		)
		else
		(
			btl_alphaFile.text = "..."
		)
	)
	
	on btn_output pressed do
	(
		outputDir = getsavePath caption:"Pick Output Directory..." initialDir:(project.art + "\\textures\\Environments\\LOD\\")
		
		if outputDir != undefined then
		(
			outputDir = substituteString outputDir "\\" "\\\\"
			btn_output.text = outputDir
		)
		else
		(
			btn_output.text = "Pick Output Directory"
		)
		
		btn_bake.enabled = enableBake()
	)
	
	on btn_bake pressed do
	(
		SceneExposureControl.exposureControl = undefined
		
		local currentLayer = LayerManager.current
		local bakeLayer = LayerManager.newLayer()
		bakeLayer.setname "LOD Baker Layer"
		bakeLayer.current = true
		
		bakeLOD()
		
		currentLayer.current = true
		LayerManager.deleteLayerByName "LOD Baker Layer"
	)
	
		-- Load user settings
	on RSL_LOD_Baker open do
	(
		dotNet.loadAssembly (RsConfigGetWildWestDir()+"/script/max/rockstar_london/dll/RSL_ImageOps.dll")
		decalCompositer = dotNetObject "RSL_ImageOps.DecalCompositer"
		
		local fpath = UpdateLocalConfigFileLoad()
		if  fpath != undefined then
		(
			outputDir = fpath
			btn_output.text  = fpath
			btn_bake.enabled = enableBake()
		)
		
		pkb_LODCustom.enabled = chkb_LODCustom.checked
		chkb_flatten.enabled = chkb_LODCustom.checked
		edt_LODname.enabled = not chkb_LODCustom.checked
	)
	-- Save User settings
	on RSL_LOD_Baker close do
	(
		UpdateLocalConfigFileSave()
	)
)

createDialog RSL_LOD_Baker style:#(#style_toolwindow,#style_sysmenu)