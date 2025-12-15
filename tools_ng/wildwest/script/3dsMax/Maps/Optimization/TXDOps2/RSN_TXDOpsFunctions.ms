-------------------------------------------------------------------------------------------------------------------------------------------
-- RSL_TXDOpsFunctions
-- By Paul Truss
-- Senior Technical Artist
-- Rockstar Games London
-- 15/10/2010
--
-- Structure containing functions used by TXD Ops and Map Export to optimise TXDs
-------------------------------------------------------------------------------------------------------------------------------------------

-- TXD Ops classes e.g. RSL_TextureObject
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSL_TXDOpsStructs.ms")
fileIn (RsConfigGetWildWestDir() + "script/max/Rockstar_London/helpers/RSL_TXDOpsError.ms")

filein (RsConfigGetWildWestDir()+"/script/max/rockstar_london/utils/RSL_dotNetClasses.ms")
filein (RsConfigGetWildWestDir() + "script\\max\\Rockstar_London\\utils\\RSL_dotNetUIOps.ms")

if RsMapSetupGlobals == undefined then
(
	fileIn "pipeline/export/maps/globals.ms"
)

-- global RSL_TXDOpsFunctions

struct RSL_TXDOpsFunctions
(
	---------------------------------------------------------------------------------------------------------------------------------------
	-- Struct variables
	---------------------------------------------------------------------------------------------------------------------------------------
	idxDontExport = getAttrIndex "Gta Object" "Dont Export", -- dont export attribute index
	idxDontAdd = getAttrIndex "Gta Object" "Dont Add To IPL", -- dont add to IPL attribute index
	idxTXD = getattrindex "Gta Object" "TXD", -- TXD attribute index
	idxLODdistance = getAttrIndex "Gta Object" "LOD distance", -- LOD distance attribute index
	idxFragment = getAttrIndex "Gta Object" "Is Fragment", -- Is Fragment attribute index
	
	intermediateRoot = RsConfigGetIndependentDir() + ("/intermediate/levels/"),
	
	textureSizeMultiplier = 0.5,
	memory1024 = 699192,
	memory1024Alpha = 1398256,
	
	structInstance,
	
	---------------------------------------------------------------------------------------------------------------------------------------
	--
	-- FUNCTIONS
	--
	---------------------------------------------------------------------------------------------------------------------------------------
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- UI variables
	---------------------------------------------------------------------------------------------------------------------------------------
	errorForm,errorListView,
	
	progressForm,mainLabel,mainProgress,secondaryLabel,secondaryProgress,
	
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createProgress() Creates a progress bar dialog used by the packing functions. The title variable is used to name the form.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createProgress title =
	(
		progressForm = RS_dotNetUI.maxForm "progressForm" text:title Size:[512,104] min:[512,104] borderStyle:RS_dotNetPreset.FB_FixedToolWindow
		progressForm.StartPosition = (dotNetClass "System.Windows.Forms.FormStartPosition").CenterScreen
		
		mainLabel = RS_dotNetUI.Label "mainLabel" text:(toUpper "") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Left 
		mainLabel.width = 512
		mainLabel.font = RS_dotNetPreset.FontStandard
		
		mainProgress = dotNetObject "progressBar"
		mainProgress.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		mainProgress.Style = (dotNetClass "System.Windows.Forms.ProgressBarStyle").Continuous
		mainProgress.BackColor = RS_dotNetClass.colourClass.DimGray
		mainProgress.ForeColor = RS_dotNetClass.colourClass.fromARGB 255 127.5 0
		
		secondaryLabel = RS_dotNetUI.Label "secondaryLabel" text:(toUpper "") \
												textAlign:RS_dotNetPreset.CA_MiddleLeft borderStyle:RS_dotNetPreset.BS_None \
												dockStyle:RS_dotNetPreset.DS_Left 
		secondaryLabel.width = 512
		secondaryLabel.font = RS_dotNetPreset.FontStandard
		
		secondaryProgress = dotNetObject "progressBar"
		secondaryProgress.Dock = (dotNetClass "System.Windows.Forms.DockStyle").Fill
		secondaryProgress.Style = (dotNetClass "System.Windows.Forms.ProgressBarStyle").Continuous
		secondaryProgress.BackColor = RS_dotNetClass.colourClass.DimGray
		secondaryProgress.ForeColor = RS_dotNetClass.colourClass.fromARGB 255 127.5 0
		
		progressTable = RS_dotNetUI.tableLayout "progressTable" text:"progressTable" collumns:#((dataPair type:"Percent" value:50)) \
															dockStyle:RS_dotNetPreset.DS_Fill --cellStyle:RS_dotNetPreset.CBS_Single
		progressTable.BackColor = RS_dotNetPreset.controlColour_Medium
		
		progressTable.RowCount = 4
		progressTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		progressTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		progressTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		progressTable.RowStyles.add (RS_dotNetObject.RowStyleObject "absolute" 20)
		
		progressTable.controls.add mainLabel 0 0
		progressTable.controls.add mainProgress 0 1
		progressTable.controls.add secondaryLabel 0 2
		progressTable.controls.add secondaryProgress 0 3
		
		progressForm.controls.add progressTable
		
		progressForm.showModeless()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isExported() Checks to see if the parsed object is exported and added to IPL
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isExported object =
	(
		not (getAttr object idxDontExport) and not (getAttr object idxDontAdd)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isUsedInObject() Checks the parsed object to see if the material ID is used in the object.
	-- Returns true if the ID and therefore the material is used.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isUsedInObject object ID =
	(
		-- create a temp mesh object so that we dont have to worry about object class when getting the material ID from the face
		local tempMesh = snapshotasmesh object
		local result = false
		
		for face in tempMesh.faces do
		(
			if (getFaceMatID tempMesh face.index) == ID then
			(
				result = true
				exit
			)
		)
		
		delete tempMesh
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isUniqueTexture() Checks the parsed array to see if the texture exists in the array.
	-- Checks by name.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isUniqueTexture texture array =
	(
		local result = true
		
		for entry in array do
		(
			if entry.name == texture.name then
			(
				result = false
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getScaleFromXML() Checks the parsed textureTagXML to see if a texture entry exists.
	-- If it does, it returns the scale. Otherwise it returns 1.0.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getScaleFromXML texture textureTagXML =
	(
		local result = 1.0
		
		if textureTagXML!= undefined then
		(
			for i = 0 to textureTagXML.document.DocumentElement.ChildNodes.Count - 1 do
			(
				local node = textureTagXML.document.DocumentElement.ChildNodes.Item[i]
				
				if (toLower texture) == (toLower node.name) then
				(
					result = node.Attributes.Item[0].value as float
				)
			)
		)
		
		result
	),
	
	
	fn calculateMemory size alpha =
	(
		if alpha then
		(
			ceil ((size.x * size.y) / (1024.0 * 1024.0) * memory1024Alpha) / 1024
		)
		else
		(
			ceil ((size.x * size.y) / (1024.0 * 1024.0) * memory1024) / 1024
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findError() Checks the parsed errorStringArray to see if the error already exists. Returns the index if it does
	-- or 0 if it doesn't.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findError error errorStringArray =
	(
		local result = 0
		
		for entry in errorStringArray do
		(
			if entry.error == error then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getType() Returns the variable type the parse index is in the parsed material which must be a rage_shader
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getType material index =
	(
		local result
		local count = RstGetVariableCount material
		local tCount = 0
		
		if count != undefined and count > 0 then
		(
			for i = 1 to count do
			(
				if RstGetVariableType material i == "texmap" then
				(
					tCount += 1
					
					if tCount == index then
					(
						result = (RstGetVariableName material i)
					)
				)
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isLODObject() Checks the parsed object for a LodAttributes custom attribute. If found, the object is a LOD object.
	-- Returns true or false.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isLODObject object =
	(
		local result = false
		local dependents = refs.dependents object
		
		for entry in dependents where not (isdeleted entry) do
		(
			if (classOf entry) == LodAttributes then
			(
				result = true
				
				exit
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- recurseMaterialForTextures() Recursively goes through the parsed material gathering all the textures. Textures are 
	-- appended to the parsed textureArray and any errors found are appended the to parsed errorStringArray.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn recurseMaterialForTextures material object errorStringArray textureTagXML &textureArray =
	(
		local TXD = toLower (getAttr object idxTXD)
		local isLOD = isLODObject object
		
-- 		format "Object:% TXD:%\n" object.name TXD
		
		case (classOf material) of
		(
			default: -- Any material that falls into here is neither a Rage Shader, Standard Material, DirectX Material nor Xref Material and is therefore invalid
			(
				local error = ("-- Data error: Material is not a Rage Shader/Standard/DirectX/Xref Material: " + material.name + " Class: " + (classOf material) as string)
				
				if (findError error errorStringArray) == 0 then
				(
					appendIfUnique errorStringArray (dataPair error:error data:material)
				)
			)
			StandardMaterial:
			(
				local subTextureMap = getSubTexmap material 1
				local isAlpha = false
				
				if subTextureMap == undefined then
				(
					isAlpha = true
					subTextureMap = getSubTexmap material 2
				)
				
				local texture = RSL_TXDTexture()
				texture.isLOD = isLOD
				texture.TXD = TXD
				texture.realTXD = TXD
				append texture.objectArray object
				
				if (classOf subTextureMap) == Bitmaptexture then
				(
					try -- Uses a try catch to handle missing bitmaps. The catch appends getCurrentException() to the errorStringArray
					(
						if subTextureMap.filename != "" then
						(
							texture.name = toLower (getFilenameFile subTextureMap.filename)
							texture.size = [subTextureMap.bitmap.width, subTextureMap.bitmap.height]
							
							append texture.textures subTextureMap.filename
							
							if isAlpha then
							(
								local alphaTextureMap = getSubTexmap material 7
								
								if (classof alphaTextureMap) == Bitmaptexture and alphaTextureMap.filename != "" then
								(
									texture.name += (toLower (getFilenameFile alphaTextureMap.filename))
									
									append texture.textures alphaTextureMap.filename
									
									texture.alpha = isAlpha
								)
							)
						)
					)
					catch
					(
						texture = RSL_TXDTexture() -- reset the texture variable to an empty RSL_TXDTexture so that it dose not get added to the textureArray
						append errorStringArray (dataPair error:(getCurrentException()) data:subTextureMap)
					)
				)
				
				-- If the texture has a name set and it's unique to the textureArray then calculate the memory and append
				if texture.name != "" and (isUniqueTexture texture textureArray) then
				(
					texture.type = "Diffuse Texture"
					texture.memory = calculateMemory ((texture.size * textureSizeMultiplier) * (getScaleFromXML texture.name textureTagXML)) texture.alpha
					append textureArray texture
				)
				
				for i = 1 to (getNumSubTexmaps material) where i != 2 and i != 7 do
				(
					local subTextureMap = getSubTexmap material i
					local texture = RSL_TXDTexture()
					texture.isLOD = isLOD
					texture.TXD = TXD
					texture.realTXD = TXD
					append texture.objectArray object
					
					if (classOf subTextureMap) == Bitmaptexture then
					(
						try
						(
							if subTextureMap.filename != "" then
							(
								texture.name = toLower (getFilenameFile subTextureMap.filename)
								texture.size = [subTextureMap.bitmap.width, subTextureMap.bitmap.height]
								
								append texture.textures subTextureMap.filename
							)
						)
						catch
						(
							texture = RSL_TXDTexture() -- reset the texture variable to an empty RSL_TXDTexture so that it dose not get added to the textureArray
							append errorStringArray (dataPair error:(getCurrentException()) data:subTextureMap)
						)
					)
					
					if texture.name != "" and (isUniqueTexture texture textureArray) then
					(
						texture.type = "Specular Texture"
						
						if i == 9 then
						(
							texture.type = "Bump Texture"
						)
						
						texture.memory = calculateMemory ((texture.size * textureSizeMultiplier) * (getScaleFromXML texture.name textureTagXML)) texture.alpha
						append textureArray texture
					)
				)
			)
			Rage_Shader:
			(
				local textureCount = getNumSubTexmaps material
				local isAlpha = false
				
				if (RstGetIsAlphaShader material) then
				(
					textureCount /= 2
					isAlpha = true
				)
				
				for i = 1 to textureCount do
				(
					local subTextureMap = getSubTexmap material i
					local texture = RSL_TXDTexture()
					texture.isLOD = isLOD
					texture.TXD = TXD
					texture.realTXD = TXD
					append texture.objectArray object
					
					case (classof subTextureMap) of
					(
						Bitmaptexture:
						(
							try -- Uses a try catch to handle missing bitmaps. The catch appends getCurrentException() to the errorStringArray
							(
								if subTextureMap.filename != "" then
								(
									texture.name = toLower (getFilenameFile subTextureMap.filename)
									texture.size = [subTextureMap.bitmap.width, subTextureMap.bitmap.height]
									
									append texture.textures subTextureMap.filename
								)
								
								if isAlpha then
								(
									local alphaTextureMap = getSubTexmap material (i + textureCount)
									
									if (classof alphaTextureMap) == Bitmaptexture and alphaTextureMap.filename != "" then
									(
										texture.name += (toLower (getFilenameFile alphaTextureMap.filename))
										texture.alpha = true
										
										append texture.textures alphaTextureMap.filename
									)
								)
							)
							catch
							(
								texture = RSL_TXDTexture()
								append errorStringArray (dataPair error:(getCurrentException()) data:subTextureMap)
							)
						)
						CompositeTexturemap:
						(
							texture.composite = true
							local compositeCount = getNumSubTexmaps subTextureMap
							
							for c = 1 to compositeCount do
							(
								local compTextureMap = getSubTexmap subTextureMap c
								
								try -- Uses a try catch to handle missing bitmaps. The catch appends getCurrentException() to the errorStringArray
								(
									if (classof compTextureMap) == Bitmaptexture and compTextureMap.filename != "" then
									(
										texture.name += toLower (getFilenameFile compTextureMap.filename)
										
										append texture.textures compTextureMap.filename
										
										local compSize = [compTextureMap.bitmap.width, compTextureMap.bitmap.height]
										if (length texture.size) < (length compSize) then
										(
											texture.size = compSize
										)
									)
								)
								catch
								(
									texture = RSL_TXDTexture()
									append errorStringArray (dataPair error:(getCurrentException()) data:compTextureMap)
								)
							)
						)
					)
					
					-- If the texture has a name set and it's unique to the textureArray then calculate the memory and append
					if texture.name != "" and (isUniqueTexture texture textureArray) then
					(
						texture.type = getType material i
						texture.memory = calculateMemory ((texture.size * textureSizeMultiplier) * (getScaleFromXML texture.name textureTagXML)) texture.alpha
						append textureArray texture
					)
				)
			)
			DirectX_9_Shader:
			(
				-- Take the renderMaterial which should be a rage shader and run the function on that
				if material.renderMaterial != undefined then
				(
					recurseMaterialForTextures material.renderMaterial object errorStringArray textureTagXML &textureArray
				)
				else
				(
					append errorStringArray (dataPair error:("-- Data error: DirectX_9_Shader has no Rage Shader: " + material.name) data:material)
				)
			)
			multimaterial:
			(
				for i = 1 to material.materialList.count do
				(
					local subMaterial = material.materialList[i]
					
					if subMaterial != undefined then
					(
						-- Make sure the subMaterial is actually used on the object then run the function on the subMaterial
						if (isUsedInObject object material.materialIDList[i]) then
						(
							recurseMaterialForTextures subMaterial object errorStringArray textureTagXML &textureArray
						)
					)
				)
			)
			XRef_Material:
			(
				local xrefSource = material.GetSrcItem()
				
				-- Get the source material for the Xref and run the function on that
				if xrefSource != undefined then
				(
					recurseMaterialForTextures xrefSource object errorStringArray textureTagXML &textureArray
				)
				else
				(
					append errorStringArray (dataPair error:("-- Data error: Xref Material unable to get source, unresolved?: " + material.name) data:material)
				)
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getRSLTexturesFromObject() Runs the recurseMaterialForTextures function on the object's material and returns an 
	-- array of all the textures
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getRSLTexturesFromObject object textureTagXML errorStringArray =
	(
		local result = #()
		
		local material = object.material
		
		if material != undefined then
		(
			recurseMaterialForTextures material object errorStringArray textureTagXML &result
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createTextureObjects() Creates RSL_TextureObject classes for each valid object and appends them to the parsed textureObjectArray.
	-- This is the start point for optimising TXDs
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createTextureObjects textureObjectArray errorStringArray =
	(
		-- setup the globals so that we know which level we're on
		rsMapLevel = ""
		local maps = RsMapGetMapContainers()
		if maps[1] != undefined do 
		(
			RsMapSetupGlobals maps[1]
		)
		
		if (gRsPerforce.connected()) then
		(
			-- snych to perforce and get the intermediate data for the level
			gRsPerforce.connect()
			local depotFiles =gRsPerforce.local2depot (getFiles (RsConfigGetIndependentDir() + "/intermediate/levels/" + rsMapLevel + "/*.*")	)
			gRsPerforce.sync depotFiles
			gRsPerforce.disconnect()
		)
		else
		(
			messageBox "You are not connected to perforce.\nNo files will be synched" title:"Warning..."
		)
		
		local XMLFile = intermediateRoot + rsMapLevel + "\\" + (getFilenameFile maxFilename) + "_TextureTag.xml"
		local textureTagXML
		
		-- Load the textureTag xml file if it exists
		if (doesFileExist XMLFile) then
		(
			textureTagXML= XmlDocument()
			textureTagXML.init()
			textureTagXML.load XMLFile
		)
		
		progressStart "Creating Texture Objects..."
		
		-- get only the valid objects
		local objectArray = for object in objects where (getAttrClass object) == "Gta Object" and (classOf object) != XrefObject and (isExported object) collect object
		
		for i = 1 to objectArray.count do
		(
			local object = objectArray[i]
			
			-- assign an edit mesh modifier if the object is neither an editable_mesh nor an editable_poly so that it can be interogated for it's textures
			if (classOf object) != Editable_mesh and (classOf object) != Editable_Poly then
			(
				addModifier object (Edit_Mesh())
			)
			
			local textureArray = getRSLTexturesFromObject object textureTagXML errorStringArray
			
			append textureObjectArray (RSL_TextureObject TXD:(getattr object idxTXD) name:object.name object:object textures:textureArray)
			
			progressUpdate ((i as float) / objectArray.count * 100.0)
		)
		
		progressEnd()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isGlobal() Checks to see if any of the TXDs the texture is assigned to is in a parent TXD containing the texture.
	-- Returns true if found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isGlobal texture localTXDArray globalTXDArray =
	(
		local result = #(false, texture.TXD)
		
		-- If localTXDArray has entries, the texture might be in a parent TXD.
		if localTXDArray.count > 0 then
		(
			-- check to see if any of the TXDs the texture is assigned to is linked to a global parent
			for entry in localTXDArray while not result[1] do 
			(
				if (toLower texture.TXD) == (toLower entry.name) then
				(
					-- if the entry TXD has a parent, find the parent and check it's textures for the parsed texture.name
					if entry.parent != "none" then
					(
						for parent in globalTXDArray while not result[1] do 
						(
							if parent.name == entry.parent then
							(
								if (toLower texture.name) == "bbq_sign_01_dm" then
								(
									print parent.textureArray
									print (findItem parent.textureArray (toLower texture.name))
								)
								
								-- if the texture is found, it is a global texture
								if (findItem parent.textureArray (toLower texture.name)) > 0 then
								(
									result = #(true, parent.name)
								)
							)
						)
					)
				)
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getTexturesFromScene() Creates an array of RSL_TXDTextures used on all the valid objects in the scene.
	-- Used in texture tagger v2.0
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getTexturesFromScene localArray globalArray structInst =
	(
		local result = #()
		local textureArray = #()
		local errorStringArray = #()
		local objectArray = for object in objects where (getAttrClass object) == "Gta Object" and (classOf object) != XrefObject collect object
		
		createProgress "Collecting Textures"
		
		for i = 1 to objectArray.count do
		(
			local object = objectArray[i]
			-- used to tell if an edit_mesh modifier has needed to be added to the object so that it can be interrogated properly for it's textures
			local editMod = false
			
			mainLabel.text = object.name
			
			-- assign an edit mesh modifier if the object is neither an editable_mesh nor an editable_poly so that it can be interogated for it's textures
			if (classOf object) != Editable_mesh and (classOf object) != Editable_Poly then
			(
				addModifier object (Edit_Mesh())
				editMod = true
			)
			
			textureArray += getRSLTexturesFromObject object undefined errorStringArray
			
			-- if we added an edit_mesh modifier to the object, we remove it after we've got the textures
			if editMod then
			(
				deleteModifier object 1
			)
			
			progressUpdate ((i as float) / objectArray.count * 100.0)
			mainProgress.value = ((i as float) / objectArray.count * 100.0)
		)
		
		-- go through the textures weeding out duplcate textures
		for entry in textureArray do
		(
			local unique = true
			-- check to see if the texture is assigned to a global parent TXD.
			local globalTXD = isGlobal entry localArray globalArray 
			
			-- if it is, we set isGlobal to true and set the realTXD to the global parent TXD
			if globalTXD[1] then
			(
				entry.isGlobal = true
				entry.realTXD = globalTXD[2]
			)
			
			-- loop through the textures already in result to see if we have a duplicate
			for texture in result do
			(
				-- In texture tagging terms, a duplicate texture is one that has the same name and the same TXD or, the same name and neither are in a global parent TXD.
				-- This is because textures are exported to the same directory. I have split the export process for textures into two.
				-- Parent TXD textures are exported just before we export the parent TXD and we use a different level specific TextureTag xml file to set the scale for these textures.
				-- Textures exported when you export a map file use the map file specific TextureTag xml file.
				if (texture.name == entry.name and (toLower texture.realTXD) == (toLower entry.realTXD)) or (texture.name == entry.name and (not texture.isGlobal and not entry.isGlobal)) then
				(
					-- we've found a texture tag duplicate texture so we add all it's objects to the objectArray and set unique to false
					unique = false
					
					for object in entry.objectArray do 
					(
						appendIfUnique texture.objectArray object
					)
				)
				
				if (texture.name == entry.name and (toLower texture.realTXD) != (toLower entry.realTXD)) and (texture.isGlobal and not entry.isGlobal) then
				(
					entry.tagDuplicate = true
				)
			)
			
			-- if the texture is unique in terms of the texture tagger, we can append it to the result array variable
			if unique then
			(
				append result entry
			)
		)
		
		-- if any of the textures could not be gotten e.g. missing texture, an error report will appear listing all the errors.
		if errorStringArray.count > 0 then
		(
-- 			errorReport errorStringArray structInst
			RSL_TXDOpsErrorReport.errorReport errorStringArray
		)
		
		progressForm.close()
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- temporaryTXD() Returns a combined RSL_TXD from the two parsed this/other TXDs
	---------------------------------------------------------------------------------------------------------------------------------------
	fn temporaryTXD this other =
	(
		local tempTXD = RSL_TXD name:this.name objectArray:((for o in this.objectArray collect o) + (for o in other.objectArray collect o))
		tempTXD.initialise()
		
-- 		if tempTXD.textureArray.count == 0 then
-- 		(
-- 			tempTXD.initialise single:true
-- 		)
		
		tempTXD
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getSameTextureCount() Returns the amount of shared texture between the two parsed this/other TXDs
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getSameTextureCount this other =
	(
		local result = 0
		
		local thisArray = for t in this.textureArray collect t
		for array in this.UniqueTextureArray do
		(
			thisArray += (for t in array collect t)
		)
		
		local otherArray = for t in other.textureArray collect t
		for array in other.UniqueTextureArray do
		(
			otherArray += (for t in array collect t)
		)
		
		for thisTexture in thisArray do
		(
			for otherTexture in otherArray do
			(
				if (toLower thisTexture.name) == (toLower otherTexture.name) then
				(
					result += 1
				)
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- recurseGetParent() Traverses the parent tree of the parsed object and assigns the top most parent to the parsed result
	-- variable.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn recurseGetParent object &result =
	(
		if object.parent != undefined and (getAttrClass object.parent) == "Gta Object" then
		(
			result = object.parent
			
			recurseGetParent object.parent &result 
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- isFragChild() Checks to see if the parsed object is a fragment child by getting the top most parent object and checking
	-- that for the Is Fragment attribute.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn isFragChild object =
	(
		local result = false
		
		local parent
		recurseGetParent object.object &parent
		
		if parent != undefined then
		(
			result = getAttr parent idxFragment
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getTextureObject() Checks the parsed textureObjectArray for an object with the parsed name. Returns the object or
	-- undefined if not found.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getTextureObject textureObjectArray name =
	(
		local result
		
		for entry in textureObjectArray do 
		(
			if entry.name == name then
			(
				result = entry
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- recurseGetFragChildren() Gets all the children and sub children of the parsed object and appends them to the parsed
	-- result array.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn recurseGetFragChildren object textureObjectArray &result =
	(
		for child in object.children do 
		(
			if (getAttrClass child) == "Gta Object" and (isExported child) then
			(
				local textureObject = getTextureObject textureObjectArray child.name
				append result textureObject
				
				recurseGetFragChildren child textureObjectArray &result 
			)
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sortByTextureCount() Sorts the array by texture count, largest first
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sortByTextureCount v1 v2 =
	(
		case of
		(
			(v1.textures.count > v2.textures.count):-1
			(v2.textures.count > v1.textures.count):1
			default:0
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sortByCenter() Sorts the array by the length of the centerPoint, largest first.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sortByCenter v1 v2 =
	(
		case of
		(
			((length v1.centerPoint) < (length v2.centerPoint)):-1
			((length v1.centerPoint) > (length v2.centerPoint)):1
			default:0
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sortByTextureAndDistance() Sorts the parsed texture objects into RSL_TXDs based on shared textures and TXD distances.
	-- Objects with shared textures and TXD distances within the parsed distanceLimit will be packed together so long as they
	-- are also within the memory limit of the parsed memoryLimit.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sortByTextureAndDistance textureObjectArray distanceLimit memoryLimit packType =
	(
		createProgress "Texture Pack"
		
		if RSL_TXDOps != undefined then
		(
			RSL_TXDOps.toLog "sortByTextureAndDistance()\r\n"
		)
		
		-- THIS IS COMMENTED OUT BECAUSE IT WAS APPEARING TO MAKE THE PACK FUNCTION PACK LESS OPTIMISED
		-- sort the texture object array so that objects with the most textures are compared and packed first
-- 		qsort textureObjectArray sortByTextureCount
		
		-- Create a tempTXDArray from the textureObjectArray. Make sure fragment objects are handled so that children are packed together
		-- with the parent.
		local tempTXDArray = #()
		
-- 		progressStart "Initialising Array..."
		
		mainLabel.text = "Initialising Array..."
		
		for i = 1 to textureObjectArray.count do
		(
			-- make sure it's not a fragment object child
			if not (isFragChild textureObjectArray[i]) then
			(
				local objectArray = #(textureObjectArray[i])
				
				-- if the object is a fragment object, collect all it's children.
				if (getAttr textureObjectArray[i].object idxFragment) then
				(
					recurseGetFragChildren textureObjectArray[i].object textureObjectArray &objectArray
				)
				
				-- create a new TXD
				local newTXD = RSL_TXD name:textureObjectArray[i].name objectArray:objectArray
				newTXD.initialise single:true
				
				append tempTXDArray newTXD
			)
			
			mainProgress.value = (i as float / textureObjectArray.count * 100.0)
			
			progressUpdate (i as float / textureObjectArray.count * 100.0)
		)
		
		qsort tempTXDArray sortByCenter
		
-- 		progressEnd()
		
		local finished = false
		
-- 		progressStart "Sorting By Textures"
		
		local newCount = 1
		
		while not finished do
		(
			finished = true
			
			for i = 1 to tempTXDArray.count do
			(
				local thisTXD = tempTXDArray[i]
				local newTXD = undefined
				local finalCount = 0
				local finalDistance = 999999999999999
				local thisLOD = false
				local otherLOD = false
				local index = 0
				
				if thisTXD != undefined then
				(
					mainLabel.text = (toUpper thisTXD.name)
					
					-- check to see if this is a LOD TXD
					thisLOD = isLODObject thisTXD.objectArray[1].object
					
					if RSL_TXDOps != undefined and thisLOD then
					(
						RSL_TXDOps.toLog ("This : " + thisTXD.name + "\r\n")
					)
					
					for s = 1 to tempTXDArray.count do
					(
						local otherTXD = tempTXDArray[s]
						
						if otherTXD != undefined then
						(
							-- Make sure they're not the same TXD
							if thisTXD.name != otherTXD.name then
							(
								secondaryLabel.text = (toUpper otherTXD.name)
								
								-- Check to see if other is a LOD TXD
								otherLOD = isLODObject otherTXD.objectArray[1].object
								
								-- So long as they are both LOD TXDs or both non LOD TXDs, we can check to see if they can be packed together
								if ((thisLOD and otherLOD) or (not thisLOD and not otherLOD)) then
								(
									-- get the shared texture cound between the two TXDs
									local count = getSameTextureCount thisTXD otherTXD
									
									-- get the distance between the two TXDs. The center point of a TXD is the average center of the objects in the TXD
									local TXDDistance = distance (thisTXD.getCenterPoint()) (otherTXD.getCenterPoint())
									
									if RSL_TXDOps != undefined and count > 0 and otherLOD then
									(
										RSL_TXDOps.toLog ("\t" + otherTXD.name + " Count:" + count as string + " Distance:" + TXDDistance as string + "\r\n")
									)
									
									local meetsRequirements = (count > finalCount or (count == finalCount and TXDDistance < finalDistance)) and TXDDistance <= distanceLimit
									
									if packType == #nearestNeighbor then
									(
										meetsRequirements = ((count > 0 and TXDDistance < finalDistance) or (count > finalCount and ((abs (TXDDistance - finalDistance)) < 4.0))) and TXDDistance <= distanceLimit
									)
									
									-- if the shared texture count is higher than finalCount and the distance btween the two TXDs is within the distanceLimit
									-- we've found a TXD than can be packed with thisTXD
									--if ((count > finalCount and TXDDistance <= finalDistance) or (count == finalCount and TXDDistance < finalDistance)) and TXDDistance <= distanceLimit then --(decimalToFloat distanceLimitNumeric)
									--if ((count > 0 and TXDDistance < finalDistance) or (count > finalCount and ((abs (TXDDistance - finalDistance)) < 4.0))) and TXDDistance <= distanceLimit then
									if meetsRequirements then
									(
										if RSL_TXDOps != undefined and otherLOD then
										(
											RSL_TXDOps.toLog "\tPassed Count and Distance!\r\n"
										)
										
										-- create a temp TXD so that we can test the memory and also use it as the new TXD if it passes all the tests
										local tempTXD = temporaryTXD thisTXD otherTXD
										
										-- if the memory for the temp TXD is within the memory limit we can pack the two TXD into one
										if tempTXD.memory <= memoryLimit then --(decimalToFloat memoryLimitNumeric)
										(
											finalDistance = TXDDistance
											finalCount = count
											newTXD = tempTXD
											index = s
											
											if RSL_TXDOps != undefined and otherLOD then
											(
												RSL_TXDOps.toLog "\tPassed Memory!\r\n"
											)
										)
										else
										(
											if RSL_TXDOps != undefined and otherLOD then
											(
												RSL_TXDOps.toLog "\tFailed Memory!\r\n"
											)
										)
									)
								)
							)
						)
						
						progressUpdate (s as float / tempTXDArray.count * 100.0)
						
						secondaryProgress.value = (s as float / tempTXDArray.count * 100.0)
					)
					
					-- If newTXD is not undefined, we found a match and can pack them together
					if newTXD != undefined then
					(
						-- make sure that we only pack LOD object TXDs with other LOD object TXDs and vice versa
-- 						local okToContinue = (thisLOD and otherLOD) or (not thisLOD and not otherLOD)
						
						-- Moved the LOD check into the s loop so that we never test positive for LOD and non LOD objects
						local okToContinue = true
						
						if okToContinue then
						(
							-- set finished to false so that we continue running the while loop because we've found two TXDs that can be combined.
							-- Once we manage to go though the entire loop without being able to combine any TXDs, we're finished!
							finished = false
							
							-- set the temporary name for the new TXD. This includes thisLOD so that we can tell what kind of TXD it is in the debug log window
							newTXD.name = "multiTXD_" + thisLOD as string + "_" + newCount as string
							
							if RSL_TXDOps != undefined and thisLOD then
							(
								RSL_TXDOps.toLog "\tPACKED!!!\r\n"
							)
							
							-- append the new TXD to the end of our tempTXDArray and set the TXD entries we've combined to undefined so that
							-- they are no longer considered separately
							append tempTXDArray newTXD
							tempTXDArray[i] = undefined
							tempTXDArray[index] = undefined
							
							newCount += 1
						)
					)
				)
				
				mainProgress.value = (i as float / tempTXDArray.count * 100.0)
			)
		)
		
-- 		progressEnd()
		
		progressForm.close()
		
		local TXDArray = for entry in tempTXDArray where entry != undefined collect
		(
			entry.initialise()
			entry
		)
		
		tempTXDArray = undefined
		
		if RSL_TXDOps != undefined then
		(
			RSL_TXDOps.toLog "Finished\r\n\r\n"
		)
		
		TXDArray -- return the final TXDArray
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- averageLODDistance() Calculates the average LOD distance for the TXDObjects in the parsed array.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn averageLODDistance array =
	(
		local result = 0
		
		for entry in array do 
		(
			result += getAttr entry.object idxLODdistance
		)
		
		result /= array.count
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- averageLODDistance() Returns the difference between the average LOD distances for the the parsed TXDs, this and other.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getAverageLODDistance this other =
	(
		local thisAverage = averageLODDistance this.objectArray
		local otherAverage = averageLODDistance other.objectArray
		
		(abs (thisAverage - otherAverage))
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sortByTextureAndLOD() Sorts the texture objects into RSL_TXDs based on shared textures and LOD distances.
	-- Objects with shared textures and LOD distances within the parsed LODThreshold will be packed together so long as they
	-- are also within the memory limit of the parsed memoryLimit.
	-- This is an experimental function for prop files.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sortByTextureAndLOD textureObjectArray LODThreshold memoryLimit =
	(
		-- sort the texture object array so that objects with the most textures are compared and packed first
		qsort textureObjectArray sortByTextureCount
		-- Create a tempTXDArray from the textureObjectArray. Make sure fragment objects are handled so that children are packed together
		-- with the parent.
		local tempTXDArray = for i = 1 to textureObjectArray.count collect
		(
			-- make sure it's not a fragment object child
			if not (isFragChild textureObjectArray[i]) then
			(
				local objectArray = #(textureObjectArray[i])
				
				-- if the object is a fragment object, collect all it's children.
				if (getAttr textureObjectArray[i].object idxFragment) then
				(
					recurseGetFragChildren textureObjectArray[i].object textureObjectArray &objectArray
				)
				
				-- create a new TXD
				local newTXD = RSL_TXD name:("NewTXD" + i as string) objectArray:objectArray
				newTXD.initialise single:true
				
				newTXD
			)
		)
		
		local finished = false
		
		progressStart "Sorting By Textures"
		
		while not finished do
		(
			finished = true
			
			for i = 1 to tempTXDArray.count do
			(
				local thisTXD = tempTXDArray[i]
				local newTXD = undefined
				local finalCount = 0
				local otherLOD
				local index = 0
				
				if thisTXD != undefined then
				(
					local thisLOD = isLODObject thisTXD.objectArray[1].object
					
					for s = 1 to tempTXDArray.count do
					(
						local otherTXD = tempTXDArray[s]
						
						if otherTXD != undefined then
						(
							if thisTXD.name != otherTXD.name then
							(
								-- get the shared texture cound between the two TXDs
								local count = getSameTextureCount thisTXD otherTXD
								
								-- get the difference in LOD distance between the two TXDs
								local LODDistance  = getAverageLODDistance thisTXD otherTXD
								
								-- if the shared texture count is higher than finalCount and the LODDistance is less than or equal to LODThreshold we've found
								-- a TXD that can be packed with thisTXD
								if count > finalCount and LODDistance <= LODThreshold then --(decimalToFloat LODThresholdNumeric)
								(
									-- create a temporary TXD from the two
									local tempTXD = temporaryTXD thisTXD otherTXD
									
									-- if the memory for the temp TXD is within the memory limit we can pack the two TXD into one
									if tempTXD.memory <= memoryLimit then --(decimalToFloat memoryLimitNumeric)
									(
										finalCount = count
										newTXD = tempTXD
										otherLOD = isLODObject otherTXD.objectArray[1].object
										index = s
									)
									else
									(
										
									)
								)
							)
						)
					)
					
					-- If newTXD is not undefined, we found a match and can pack them together
					if newTXD != undefined then
					(
						-- make sure that we only pack LOD object TXDs with other LOD object TXDs and vice versa
						local okToContinue = (thisLOD and otherLOD) or (not thisLOD and not otherLOD)
						
						if okToContinue then
						(
							-- set finished to false so that we continue running the while loop
							finished = false
							
							-- append the new TXD to the end of our tempTXDArray and set the TXD entries we've combined to undefined so that they
							-- are no longer considered separately
							append tempTXDArray newTXD
							tempTXDArray[i] = undefined
							tempTXDArray[index] = undefined
						)
					)
				)
				
				progressUpdate (i as float / tempTXDArray.count * 100.0)
			)
		)
		
		progressEnd()
		
		TXDArray = for entry in tempTXDArray where entry != undefined collect
		(
			entry.initialise()
			entry
		)
		
		tempTXDArray = undefined
		
		TXDArray -- return the final TXDArray
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- compareMemory() Used to sort the TXDArray so that the largest memory objects are at the start of the array
	---------------------------------------------------------------------------------------------------------------------------------------
	fn compareMemory v1 v2 =
	(
		case of
		(
			(v1.memory < v2.memory):1
			(v2.memory < v1.memory):-1
			default:0
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- sortMemoryAndDistance() Sorts the texture objects into RSL_TXDs based on memory and TXD distance.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn sortMemoryAndDistance TXDArray distanceLimit memoryLimit =
	(
		createProgress "Memory Pack"
		
		qsort TXDArray compareMemory
		
		local finished = false
		
		mainLabel.text = "Sorting By Memory"
		
-- 		progressStart "Sorting By Memory"
		
		while not finished do
		(
			finished = true
			
			for i = 1 to TXDArray.count do
			(
				local thisTXD = TXDArray[i]
				local newTXD = undefined
				local nearest = 99999999999999999999999
				local thisLOD
				local otherLOD
				local index = 0
				
				if thisTXD != undefined and thisTXD.textureArray.count > 0 then
				(
					mainLabel.text = (toUpper thisTXD.name)
					
					thisLOD = isLODObject thisTXD.objectArray[1].object
					
					for s = 1 to TXDArray.count do
					(
						local otherTXD = TXDArray[s]
						
						if otherTXD != undefined and otherTXD.textureArray.count > 0 then
						(
							if thisTXD.name != otherTXD.name then
							(
								otherLOD = isLODObject otherTXD.objectArray[1].object
								
								secondaryLabel.text = (toUpper otherTXD.name)
								
								if (thisLOD and otherLOD) or (not thisLOD and not otherLOD) then
								(
									-- get the distance between the two TXDs. The center point of a TXD is the average center of the objects in the TXD
									local TXDDistance = distance (thisTXD.getCenterPoint()) (otherTXD.getCenterPoint())
									
									-- If the TXDDistance is less than the nearest and the TXDDistance is within the distanceLimit, we've found a TXD that
									-- can be packed with thisTXD
									if TXDDistance < nearest and TXDDistance <= distanceLimit then --(decimalToFloat distanceLimitNumeric)
									(
										-- create a temporary TXD from the two
										local tempTXD = temporaryTXD thisTXD otherTXD
										
										-- if the memory for the temp TXD is within the memory limit we can pack the two TXD into one
										if tempTXD.memory <= memoryLimit then --(decimalToFloat memoryLimitNumeric)
										(
											nearest = TXDDistance
											newTXD = tempTXD
	-- 										otherLOD = isLODObject otherTXD.objectArray[1].object
											index = s
										)
									)
								)
							)
						)
						
						progressUpdate (s as float / TXDArray.count * 100.0)
						
						secondaryProgress.value = (s as float / TXDArray.count * 100.0)
					)
					
					-- If newTXD is not undefined, we found a match and can pack them together
					if newTXD != undefined then
					(
						-- make sure that we only pack LOD object TXDs with other LOD object TXDs and vice versa
						local okToContinue = true --(thisLOD and otherLOD) or (not thisLOD and not otherLOD)
						
						if okToContinue then
						(
							-- set finished to false so that we continue running the while loop
							finished = false
							
							-- append the new TXD to the end of our tempTXDArray and set the TXD entries we've combined to undefined so that they
							-- are no longer considered separately
							append TXDArray newTXD
							TXDArray[i] = undefined
							TXDArray[index] = undefined
						)
					)
				)
				
-- 				progressUpdate (i as float / TXDArray.count * 100.0) -- tempTXDArray
				
				mainProgress.value = (i as float / TXDArray.count * 100.0)
			)
		)
		
-- 		progressEnd()
		progressForm.close()
-- 		messageBox "Finished Memory Packing!" title:"Debug Report..."
		
		TXDArray = for entry in TXDArray where entry != undefined collect
		(
			entry.initialise()
			entry
		)
		
		TXDArray -- return the final TXDArray
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- packUnique() Packs all the TXDs with only one object into a single unique TXD so that we don't end up with a large
	-- amount of TXDs. The game does have a limit on the number of TXDs
	---------------------------------------------------------------------------------------------------------------------------------------
	fn packUnique TXDArray =
	(
		local tempTXDArray = #()
		local uniqueArray = #()
		local uniqueLODArray = #()
		
		for entry in TXDArray do
		(
			-- if the TXD has more than one object, append it to the tempTXDArray
			if entry.objectArray.count > 1 then
			(
				append tempTXDArray entry
			)
			else
			(
				-- check to see if the fisrt object in the array is a LOD object
				local entryLOD = isLODObject entry.objectArray[1].object
				
				if entryLOD then
				(
					-- this is a LOD TXd so we append it to the uniqueLODArray
					append uniqueLODArray entry
				)
				else
				(
					-- this is a single object TXD and is not a LOD TXD so we append it to the uniqueArray
					append uniqueArray entry
				)
			)
		)
		
		-- if the uniqueArray has more than one object we need to pack them all together
		if uniqueArray.count > 1 then
		(
			-- create a new object array from all the objects in the TXDs in uniqueArray
			local objectArray = #()
			for entry in uniqueArray do
			(
				append objectArray entry.objectArray[1]
			)
			
			-- create a new TXD with the objects from the objectArray
			local uniqueTXD = RSL_TXD name:"UniqueTXD" objectArray:objectArray
			uniqueTXD.initialise()
			
			append tempTXDArray uniqueTXD
		)
		else
		(
			if uniqueArray.count == 1 then
			(
				append tempTXDArray uniqueArray[1]
			)
		)
		
		-- do the same for the unique object LOD TXDs as we did for the unique object TXDs
		if uniqueLODArray.count > 1 then
		(
			-- create a new object array from all the objects in the TXDs in uniqueLODArray
			local objectArray = #()
			for entry in uniqueLODArray do
			(
				append objectArray entry.objectArray[1]
			)
			
			-- create a new TXD with the objects from the objectArray
			local uniqueLODTXD = RSL_TXD name:"LOD_TXD" objectArray:objectArray
			uniqueLODTXD.initialise()
			
			append tempTXDArray uniqueLODTXD
		)
		else
		(
			if uniqueLODArray.count == 1 then
			(
				append tempTXDArray uniqueLODArray[1]
			)
		)
		
		tempTXDArray
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- loadXMLWrite() Loads the TXDList xml for the map file and returns the XML doccument if it can. If the file does not
	-- exist, it creates a new file. If the max file is not considered a valid map file, it returns false
	---------------------------------------------------------------------------------------------------------------------------------------
	fn loadXMLWrite quiet:false =
	(
		local result = false
		local map = getFilenameFile maxFilename --levelConfig.level
		
		if rsMapLevel != undefined then
		(
			-- Make the directory if it doesn't already exist.
			makeDir (intermediateRoot + rsMapLevel)
			
			local XMLFile = intermediateRoot + rsMapLevel + "\\" + map + "_TXDList.xml"
			
			if (doesFileExist XMLFile) then
			(
				local readOnly = getFileAttribute XMLFile #readOnly
				local okToContinue = true
				
				if readOnly then -- if the file is read only, attempt to get the latest verison and check it out
				(
					if (gRsPerforce.connected()) then
					(
						-- Let the user decide if they want to synch, if they don't, the function will return false and the xml will not be saved
						if not quiet then
						(
							okToContinue = queryBox "About to sync and check out. Ok?" title:"Warning..."
						)
						
						if okToContinue then
						(
							-- Synch and check out the xml file
							gRsPerforce.connect()
							local depotFiles = gRsPerforce.local2depot (getFiles (RsConfigGetIndependentDir() + "/intermediate/levels/" + rsMapLevel + "/*.*"))
							gRsPerforce.sync depotFiles
							depotFiles = gRsPerforce.local2depot (RsConfigGetIndependentDir() + "/intermediate/levels/" + rsMapLevel + "/" + (filenameFromPath XMLFile))
							gRsPerforce.edit depotFiles
							gRsPerforce.disconnect()
						)
					)
					else
					(
						messageBox "You are not connected to perforce.\nNo files will be synched." title:"Warning..."
					)
				)
				
				-- If we ok to continue, open the file, overwite the data and then load the file as an XML doccument
				if okToContinue then
				(
					local file = openFile XMLFile mode:"w"
					format "<?xml version=\"1.0\"?>\n<TXDS>\n</TXDS>" to:file
					flush file
					close file
					
					result = XmlDocument()
					result.init()
					result.load XMLFile
				)
			)
			else
			(
				-- The file does not exist so we need to make a new file
				local newXML = createFile XMLFile
				
				format "<?xml version=\"1.0\"?>\n<TXDS>\n</TXDS>" to:newXML
				
				flush newXML
				close newXML
				
				if (gRsPerforce.connected()) then
				(
					-- Add the new file to perforce
					gRsPerforce.connect()
					local depotFiles = gRsPerforce.local2depot (RsConfigGetIndependentDir() + "/intermediate/levels/" + rsMapLevel + "/" + (filenameFromPath XMLFile))
					gRsPerforce.add depotFiles
					gRsPerforce.disconnect()
				)
				else
				(
					messageBox "You are not connected to perforce.\nNo files will be added." title:"Warning..."
				)
				
				result = XmlDocument()
				result.init()
				result.load XMLFile
			)
		)
		else
		(
			result = false
			messageBox "This is not a level file" title:"Error..."
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- hasLOD() Checks to see if any of the objects assigned to the TXD are LOD objects. If they are, the textures assigned
	-- to the TXD are exported to the cache LOD directory.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn hasLOD TXD =
	(
		local result = false
		
		for object in TXD.objectArray do 
		(
			if (isLODObject object.object) then
			(
				result = true
				exit
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- getFinalTextureArray() Returns the combined textureArray and uniqueTextureArray for the parsed TXD
	---------------------------------------------------------------------------------------------------------------------------------------
	fn getFinalTextureArray TXD =
	(
		local result = TXD.textureArray
		
		for array in TXD.uniqueTextureArray do 
		(
			result += array
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- writeTXDList() Writes each TXD from the parsed TXDArray to the TXDXMLFile and returns true on success.
	-- If TXDXMLFile is undefined, no save happens and we return false.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn writeTXDList TXDArray quiet:false =
	(
		local result = false
		local TXDXMLFile = loadXMLWrite quiet:quiet -- Get the XML doccument
		
		if TXDXMLFile != false then
		(
			local XMLFile = intermediateRoot + rsMapLevel + "\\" + (getFilenameFile maxFilename) + "_TXDList.xml"
			
			if not (getFileAttribute XMLFile #readOnly) then
			(
				for entry in TXDArray do
				(
					-- Create an element for the TXD
					local TXDNode = TXDXMLFile.createelement (toLower entry.name)
					
					local finalTextureArray = getFinalTextureArray entry
					
					for texture in finalTextureArray do
					(
						-- Create an entry for each texture and append it to the TXD element. Size and estimated memory are written as attributes for each texture.
						local textureEntry = TXDXMLFile.createelement "texture"
						local nameAttr = TXDXMLFile.createattribute "name"
						nameAttr.value = (toLower texture.name)
						textureEntry.Attributes.Append (nameAttr)
						
						local sizeAttr = TXDXMLFile.createattribute "size"
						sizeAttr.value = (toLower (texture.size as string))
						textureEntry.Attributes.Append (sizeAttr)
						
						local memAttr = TXDXMLFile.createattribute "memory"
						memAttr.value = (toLower (texture.memory as string))
						textureEntry.Attributes.Append (memAttr)
						
						local typeAttr = TXDXMLFile.createattribute "type"
						typeAttr.value = (toLower (texture.type as string))
						textureEntry.Attributes.Append (typeAttr)
						
						local lodAttr = TXDXMLFile.createattribute "islod"
						lodAttr.value = (toLower (texture.isLOD as string))
						textureEntry.Attributes.Append (lodAttr)
						
						for subTexture in texture.textures do
						(
							local subTextureEntry = TXDXMLFile.createelement "subtexture"
							local fileAttr = TXDXMLFile.createattribute "file"
							fileAttr.value = (toLower subTexture)
							subTextureEntry.Attributes.Append (fileAttr)
							
							textureEntry.AppendChild (subTextureEntry)
						)
						
						TXDNode.AppendChild (textureEntry)
					)
					
					TXDXMLFile.document.DocumentElement.AppendChild (TXDNode)
				)
				
				TXDXMLFile.save XMLFile
				
				result = true
			)
			else
			(
				messageBox "The file is read only and cannot be saved." title:"Error..."
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- findTXD() Searches the struct variable TXDArray for the parsed TXD which is a name. Returns the index or 0 if not found
	---------------------------------------------------------------------------------------------------------------------------------------
	fn findTXD TXD TXDArray = 
	(
		local result = 0
		
		for i = 1 to TXDArray.count do
		(
			if TXDArray[i].name == TXD then
			(
				result = i
			)
		)
		
		result
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- createTXDs() Creates RSL_TXDs from RSL_TextureObjects in the textureObjectArray
	---------------------------------------------------------------------------------------------------------------------------------------
	fn createTXDs textureObjectArray &TXDArray =
	(
		if textureObjectArray.count > 0 then
		(
			progressStart "Collecting TXDs..."
			
			for i = 1 to textureObjectArray.count do
			(
				local textureObject = textureObjectArray[i]
				-- check to see if the TXD already exists in the TXDArray
				local TXDidx = findTXD textureObject.TXD TXDArray
				
				if TXDidx > 0 then
				(
					local TXD = TXDArray[TXDidx]
					append TXD.objectArray textureObject
				)
				else
				(
					local newTXD = RSL_TXD name:textureObject.TXD objectArray:#(textureObject)
					append TXDArray newTXD
				)
				
				progressUpdate (i as float / textureObjectArray.count * 100.0)
			)
			
			progressEnd()
			
			for entry in TXDArray do
			(
				entry.initialise()
			)
		)
		else
		(
			messageBox "No texture objects in textureObjectArray. Run RSL_TXDOps.createTextureObjects() first." title:"Error..."
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setTXD() Sets the TXD for the RSL_TXD and the objects in the objectArray to the parsed name
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setTXD TXD name =
	(
		TXD.name = name
		
		for entry in TXD.objectArray do
		(
			entry.TXD = name
			setAttr entry.object idxTXD name
		)
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- setTXDName() Sets the TXD name for all the objects assigned to each TXd in the parsed TXDArray.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn setTXDName TXDArray =
	(
		local TXDCount = 0
		local uniCount = 0
		local totalMemory = 0.0
		
		progressStart "Setting TXD Names..."
		
		for i = 1 to TXDArray.count do
		(
			local entry = TXDArray[i]
			
			-- check to see if the first object in objectArray is a LOD object and sets the isLOD variable accordingly
			local isLOD = "_"
			if (isLODObject entry.objectArray[1].object) then
			(
				isLOD = "_L"
			)
			
			if entry.textureArray.count == 0 then
			(
				uniCount += 1
				-- create a TXD name 
				local TXDName = ((getfilenamefile maxFilename) + isLOD + "uni" + uniCount as string) --(getfilenamefile maxFilename)
				
				-- if the character count of the name is higher than 18, we must make a reduced character name
				if TXDName.count > 18 then
				(
					-- first we takle out the _ character from the (getfilenamefile maxFilename) UI item
					local subName = substituteString (getfilenamefile maxFilename) "_" --(getfilenamefile maxFilename)
					local shortName = (subName + isLOD + "uni" + uniCount as string)
					
					-- if the character count of the shortName is still over 18 characters long, we must shorten it more
					if shortName.count > 18 then
					(
						-- Get the amount of characters we are allowed to have
						local sCount = subName.count - (shortName.count - 18)
						shortName = ""
						
						-- build the shortName string with only the characters that the count allows us
						for i = 1 to sCount do 
						(
							shortName += subName[i]
						)
						
						shortName +=  isLOD + "uni" + uniCount as string
					)
					
					TXDName = shortName
				)
				
				-- set the new name on the TXD and its objects
				setTXD entry TXDName
			)
			else
			(
				TXDCount += 1
				
				-- create a TXD name 
				local TXDName = ((getfilenamefile maxFilename) + isLOD + "TXD" + TXDCount as string)
				
				-- if the character count of the name is higher than 18, we must make a reduced character name
				if TXDName.count > 18 then
				(
					-- first we takle out the _ character from the (getfilenamefile maxFilename) UI item
					local subName = (substituteString (getfilenamefile maxFilename) "_" "")
					local shortName = subName + isLOD + "TXD" + count as string
					
					-- if the character count of the shortName is still over 18 characters long, we must shorten it more
					if shortName.count > 18 then
					(
						-- Get the amount of characters we are allowed to have
						local sCount = subName.count - (shortName.count - 18)
						shortName = ""
						
						-- build the shortName string with only the characters that the count allows us
						for i = 1 to sCount do 
						(
							shortName += subName[i]
						)
						
						shortName += isLOD + "TXD" + (TXDCount as string)
					)
					
					TXDName = shortName
				)
				
				-- set the new name on the TXD and its objects
				setTXD entry TXDName
			)
			
			totalMemory += entry.memory + entry.uniqueMemory
			
			progressUpdate (i as float / TXDArray.count * 100.0)
		)
		
		progressEnd()
	),
	
	---------------------------------------------------------------------------------------------------------------------------------------
	-- autoPack() Runs a full pack on the loaded scene.
	---------------------------------------------------------------------------------------------------------------------------------------
	fn autoPack packType distance:1000.0 memory:6000 = 
	(
		local textureObjectArray = #()
		local errorStringArray = #()
		local TXDArray = #()
		
		createTextureObjects textureObjectArray errorStringArray
		
		createTXDs textureObjectArray &TXDArray
		
		TXDArray = sortByTextureAndDistance textureObjectArray distance memory packType
		TXDArray = sortMemoryAndDistance TXDArray distance memory
		TXDArray = packUnique TXDArray
		
		setTXDName TXDArray
		
		if (writeTXDList TXDArray quiet:true) then
		(
			true
		)
		else
		(
			false
		)
	)
)

-- RSL_TXDOpsFunctions = RSL_TXDOpsFunctions()

-- RSL_TXDOpsFunctions.autoPack #bestMatch
