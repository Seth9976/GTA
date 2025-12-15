-----------------------------------------------------------------------------------
-- Rockstar Material Functions
-- 	Providing generic methods for processing information about 
--	materials and texturemaps
--
-- Neal D Corbett 22/10/2013
-----------------------------------------------------------------------------------

-- This is defined later:
--global gRsMaterials = undefined

-----------------------------------------------------------------------------------
-- Struct used to describe a particular texturemap:
--   Use 'RsTexMapItem.DescribeTex Texmap' to generate instance
-----------------------------------------------------------------------------------
struct RsTexMapItem 
(
	Private
	ParentData, -- The 'RsMaterialItem' describing 'TexMap's parent-material
	
	Public
	
	-- TextureMap item:
	TexMap, 
	
	-- Descriptor for an alpha-texmap, accompanying diffuse-slot:
	--	(undefined if none/invalid)
	AlphaTexInfo,
	HasAlphaTexmap = False,
	
	-- Filename is TexMap's path-string:
	--	Filenames for Composite texmaps, or diffuse texmaps with separate alpha, are combined here:
	--	Composites use '>' token-separator.  Alphas use '+' as separator.
	Filename = "", 
	
	-- Filename with paths/extensions removed: 
	--	(retains token-separators)
	TexName = "", 
	
	-- TexMap's tcs-filename is put here by function 'SetTcsFilename'
	--	(Maps will get Local and Global versions of tcs-path, in order of preference)
	TcsFilenames,
	
	OutputFile = "",
	
	Filepaths = #(),	-- Array of paths used by TexMap
	
	MatId = -1, 	-- MatId of parent-material
	SlotNum = -1,	-- Texmap-slot id-number
	VarNum,	-- Shader's Variable Number for this texmap-slot

	SlotName = "",			-- Name of this TexMap's shader-slot
	MapType = "Default",	-- Type of map - usually same as SlotName, 
	Template = "Default",	-- TexMap's Template (loaded from tcs-file or 'Profile Template' attribute)
	TemplateConfig,
	
	-- Quick-access boolean flags:
	isDefault = True, isDiffuse = False, isSpec = False, isBump = False, isLightMap = False, isTintPal = False,
	
	MaxSize = 1024,
	ResizeExempt,
	
	-- UsageCount: (-1):infinite, (1):pack into drawable, (>1):txd
	--	('InfiniteUsage' textures will always be put into object's txd, not a common txd-file)
	usageCount = 0, infiniteusage = False,
	txdName = "",
	
	fn GetParentData = (ParentData),
	fn SetParentData par = (ParentData = par),
	
	-- Returns TexMap value (if set) or generates suitable texmap from Filename:
	fn GetTexMap ForceNew:False = 
	(
		if (TexMap != undefined) and (not ForceNew) do return TexMap
		if (Filename == undefined) or (Filename == "") do return undefined
		
		-- Filter out alpha-bits from 'Filename'
		local RgbFilename = (FilterString This.Filename "+")[1]
		
		-- Create new TextureMap object:
		--	(will not generate CompositeMap for '>' notation, but Presets aren't compatible with CompositeMaps anyway)
		TexMap = (BitmapTexture Filename:RgbFilename)
		
		return TexMap
	),
	-- Get/generate nested alpha-descriptor's texmap:
	fn GetAlphaTexMap ForceNew:False = 
	(
		if (not HasAlphaTexmap) do return undefined
		return (AlphaTexInfo.GetTexMap ForceNew:ForceNew)
	),
	
	----------------------------------------------------------------------------
	-- Sets flag values for given texmap-slot type:
	----------------------------------------------------------------------------
	fn SetTypeVals SetType = 
	(
		-- Get MatId from parent-material's descriptor:
		if (ParentData != undefined) do 
		(
			MatId = ParentData.MatId
		)
		
		if (isKindOf SetType String) do 
		(
			MapType = SetType
			
			case of 
			(
				(matchPattern SetType pattern:"LightMap"):
				(
					isLightMap = True
					isDiffuse = True
					
					--LightMaps always go in txd:
					infiniteUsage = True
				)
				(::RsIsTintPalette SetType):
				(
					isTintPal = True
				)
				(::RsIsDiffuseMap SetType):
				(
					isDiffuse = True
				)
				(::RsIsSpecMap SetType):
				(
					isSpec = True
				)
				(::RsIsBumpMap SetType):
				(
					isBump = True
				)
			)
		)
		
		isDefault = not (isDiffuse or isSpec or isBump or isTintPal)
		
		maxSize = case of 
		(
			isLightMap:1024
			isDiffuse:RsDiffuseTexMaxSize
			Default:RsOtherTexMaxSize
		)
		
		-- Get default Template name from rage-shader's texmap-slot name:
		if (VarNum != undefined) do 
		(
			-- Get default texture processing template for this texmap, from its material's shader-data:
			Template = RstGetTextureTemplate ParentData.Mat VarNum
			
			if (Template == "") do 
			(
				-- Get default texture processing template as relative path:
				Template = RstGetTextureTemplateRelative ParentData.Mat VarNum
			)
		)
		
		return OK
	),
	
	----------------------------------------------------------------------------
	-- Is this texture resize-exempt?
	----------------------------------------------------------------------------
	fn GetResizeExempt = 
	(
		if (ResizeExempt == undefined) do 
		(
			local Mat = if ParentData!=undefined then ParentData.Mat else undefined
			ResizeExempt = RsIsResizeExempt texmap mapType Mat
		)
		
		return ResizeExempt
	),
	
	--------------------------------------------------------------
	-- Get list of filenames used by a texturemap
	-- (CompositeTextureMaps can include multiple)
	--------------------------------------------------------------
	fn GetTexPaths thisTexMap pathList:#() = 
	(
		if (isKindOf thisTexMap DistanceAlphaMap) do 
		(
			thisTexMap = RsGetDistanceAlphaMapResultMap thisTexMap
		)
		
		case (classOf thisTexMap) of 
		(
			Bitmaptexture:
			(
				if (thisTexMap.filename != undefined) and (thisTexMap.filename != "") do 
				(
					append pathList (RsMakeSafeTextureName thisTexMap.filename)
				)
			)
			CompositeTexturemap:
			(
				for n = 1 to (getNumSubTexmaps thisTexMap) do 
				(
					RsTexMapItem.getTexPaths (getSubTexmap thisTexMap n) pathList:pathList
				)
			)
		)
		
		return pathList
	),
	
	----------------------------------------------------------------------------
	-- Add alpha-texmap to a diffuse-texmap's descriptor:
	--	(AlphaTex can be a texturemap, or a texmap's path)
	----------------------------------------------------------------------------
	fn addAlphaTex alphaTex = 
	(
		if not ((isKindOf alphaTex textureMap) or (isKindOf alphaTex String)) do return undefined
		
		-- Make temp descriptor for alpha-texmap:
		local alphaItem = RsTexMapItem.DescribeTex AlphaTex
		
		if (alphaItem != undefined) do 
		(
			-- Append alpha-tex name and filename(s) to current descriptor:
			join filepaths alphaItem.filepaths
			
			-- Don't concatenate filenames together if rgb-slot is empty:
			if (TexName != undefined) do 
			(
				TexName += ("+" + alphaItem.texName)
				Filename += ("+" + alphaItem.filename)
			)
			
			-- Keep reference to alpha-texmap descriptor:
			This.AlphaTexInfo = AlphaItem
			This.HasAlphaTexmap = True
		)
		
		return AlphaItem
	),
	
	----------------------------------------------------------------------------
	-- Create instance of struct to describe a specific textureMap
	--	(ThisTexMap can be a texturemap, or a texmap's path)
	----------------------------------------------------------------------------
	fn DescribeTex ThisTexMap ignoreEmptyTex:True = 
	(
		local NewItem = undefined
		
		local GetFilepaths = #()
		if (isKindOf ThisTexMap String) then 
		(
			GetFilepaths = #(ThisTexMap)
			ThisTexMap = undefined
		)
		else 
		(
			-- Returns empty array if texmap isn't a valid textureMap:
			GetFilepaths = RsTexMapItem.GetTexPaths ThisTexMap
		)
		
		if (GetFilepaths.Count == 0) then 
		(
			if (not ignoreEmptyTex) do 
			(
				NewItem = RsTexMapItem TexName:undefined Filepaths:#(undefined)
			)
		)
		else 
		(
			-- Extract texture-name from texturemap's filepath(s)
			local texNames = for thisPath in getFilepaths collect (getFilenameFile thisPath)
			
			local newTexName = texNames[1]
			local newFilename = getFilepaths[1]
			
			-- CompositeTextureMaps will combine multiple names:
			for n = 2 to texNames.count do 
			(
				-- Build composite Filename:
				newFilename += (">" + getFilepaths[n])
				-- Build composite TexName:
				newTexName += (">" + texNames[n])
			)
			
			NewItem = RsTexMapItem texMap:thisTexMap texName:newTexName filename:newFilename filepaths:getFilepaths
		)
		
		return newItem
	),
	
	------------------------------------------------------------------------------------------
	-- Returns list of 'LightMap' texture-descriptors, 
	--	if 'Obj' has lightmapped child-objects
	------------------------------------------------------------------------------------------
	fn GetObjLightTexItems Obj =
	(
		-- Abort for node-node objects, including trimeshes:
		if (not isValidNode Obj) do return #()
		
		local TexItems = #()
		
		-- Loop through object's direct children, looking for lights with lightmaps:
		for ChildObj in Obj.Children do 
		(
			-- If child-object is delegated object-type, get its delegate:
			local ThisNode = if (isProperty ChildObj #delegate) then ChildObj.Delegate else ChildObj
			-- Get lightmap if child-node supports this property:
			local LightShadowMap = undefined			
			if (isProperty ThisNode #shadowprojectormap) do 
			(
				LightShadowMap = ThisNode.Shadowprojectormap
			)
			
			-- Form a descriptor for texturemap, validating it in the process:
			local TexItem = RsTexMapItem.DescribeTex LightShadowMap

			if (TexItem != undefined) do  
			(
				-- Set appropriate descriptor values for LightMap:
				TexItem.SetTypeVals "LightMap"
				
				local idxTXD = getAttrIndex "Gta Object" "TXD"
				TexItem.txdName = RsLowercase (getattr Obj idxTXD)
				
				local TexFilename = TexItem.filename
				
				if not (doesFileExist TexFilename) do 
				(
					local msg = stringStream ""
					format "Texture % on light % couldn't be found!" texFilename childobj.name to:msg
					gRsUlog.LogWarning (msg as string) context:childobj
				)
				
				append TexItems TexItem
			)
		)
		
		return TexItems
	),
	
	------------------------------------------------------------------------------------------
	-- Finds Tcs-filename(s) for this texmap:
	--	Filenames are returned in order of priority - map-scope, global
	------------------------------------------------------------------------------------------
	fn SetTcsFilenames TexFolder:"Maps" SubFolder:"" = 
	(
		-- Reset Tcs filenames:
		TcsFilenames = #()
		
		-- Remove token-separators from TexName to get tcs filename:
		local OutFilename = ((RsStripTexturePath texName) + ".tcs")
		
		-- Build path up from common tcs-files folder:
		RsValidateProject()
		local OutPath = RsMakeSafeSlashes (gRsCoreBranch.Metadata + "/textures/")
		
		if (matchPattern TexFolder pattern:"Maps*") then 
		(
			if (not (GetResizeExempt())) then
			(
				-- Add 'maps/' to path, or whatever project is currently using - perhaps 'maps_half'?
				-- TexFolder = RsConfigGetTCMapsRootFolderName()
				local mapPathFile = OutPath + (TexFolder + "/") + (RsGetRelativeMapDir()) + OutFilename
				if RsFileExists mapPathFile then
				(
					OutPath += (TexFolder + "/") + (RsGetRelativeMapDir())
				)
				else
					OutPath += (TexFolder + "/")
			)
			else
			(
				-- Specialised Map-templates go in this subdirectory:
				OutPath += "Maps_Other/"
				
				-- Get subfolder for this speciality-texmap:
				case of
				(
					-- The CableMap is done using matchPattern as to find
					--	out if it is a CableMap template requires the material which we don't have at this stage.
					(matchPattern Template pattern:"*Cable*"):
					(
						OutPath += "cable_map/"
					)
					(RsIsDistanceMap MapType):
					(
						OutPath += "distance_map/"
					)
					(RsIsTintPalette MapType):
					(
						OutPath += "tint_pal/"
					)
					Default:
					(
						gRsUlog.LogWarning ("Texture is marked as resize-exempt but its type cannot be determined: " + TexName)
					)
				)
			)
			
			-- Set Tcs filename for global-templates folder:
			local TcsFileGlobal = (OutPath + OutFilename)
			
			-- Set Map-Scope filename for map named 'SubFolder' (if supplied)
			--	This overrides 'TcsFileGlobal' if file is found.
			if (SubFolder != "") do 
			(
				local TcsFileLocal = (OutPath + SubFolder + OutFilename)
				
				append TcsFilenames TcsFileLocal
			)
			
			append TcsFilenames TcsFileGlobal
		)
		else 
		(
			-- Non-map exports just use the one folder:
			local TcsFilename = (OutPath + TexFolder + "/")
			
			-- Append SubFolder, if supplied:
			if (SubFolder != "") do 
			(
				TcsFilename += (SubFolder + "/")
			)
			
			TcsFilename += OutFilename
			
			append TcsFilenames TcsFilename
		)
		
		return TcsFilenames
	),
	
	-- Returns TCS-path for texmap.
	--	If texmap has multiple possible tcs-paths (i.e. one for local, one for global) then local-path is returned if that file exists.
	fn GetTcsFilename TexFolder:"Maps" SubFolder:"" = 
	(
		-- Generate filename(s) if this hasn't already been done:
		if (TcsFilenames == undefined) do 
		(
			SetTcsFilenames TexFolder:TexFolder SubFolder:SubFolder
		)
		
		-- No need to test file-existence if file-path is singleton - just return that path:
		if (TcsFilenames.Count == 1) do return TcsFilenames[1]
		
		if (DoesFileExist TcsFilenames[1]) then 
		(
			-- Return existing local-scope filepath:
			return TcsFilenames[1]
		)
		else 
		(
			-- Return last filepath:
			return TcsFilenames[2]
		)
	),
	
	fn CountUsage texMapList = 
	(
		-- tint pals always go in drawable:
		if isTintPal then 
		(
			usageCount = 1
		)
		else 
		(
			-- otherwise, it could go into txd. count usage:
			usageCount = 1
			
			-- loop through other textures, count texs in the same txd but diff obj:
			for texLists in texMapList do 
			(
				-- texLists are grouped by obj:
				for tex in texLists do
				(
					if (tex.filename == filename) and (tex.txdName == txdName) do
					(
						--we have found the same texture in another object with the same txdname
						if not (tex.infiniteUsage or tex.isTintPal) do 
						(
							tex.usageCount += 1
							if tex.usageCount == 0 do
							(
								print tex
								print this
							)
						)
						usageCount += 1
					)
				)
			)
			
			if infiniteUsage do 
			(
				usageCount = -1
			)
		)
	)
)

-----------------------------------------------------------------------------------
-- Struct used to describe a particular material
--   Use 'RsMaterialItem.DescribeMat Mat' to generate instance
-----------------------------------------------------------------------------------
struct RsMaterialItem 
(
	Private 
	-- Material-hierarchy data:
	ParentData,  Children = #(), 
	
	Public
	Mat, MatId = -1, Obj, Faces = #{}, 
	ShaderName = "", PresetName = "", 
	SurfaceType = undefined,
	
	-- Set to True if describing a non combiner-material:
	isLeaf = False,
	
	isRageMat = False, isStandardMat = False, isCollisionMat = False, isAlphaShader = False, 
	
	-- List of descriptor's 'RsTexMapItem' children, and combined list for material's hierarchy:
	TexMaps, AllTexMaps,
	
	txdName = "",
	infiniteUsage = false,
	
	materialPresetPath = undefined, 
	
	fn GetParentData = (ParentData),
	fn SetParentData par = (ParentData = par),
	fn GetChildren = (Children),
	fn SetChildren child = (Children = child),
	-----------------------------------------------------------------------------------
	-- Sets up texMap lists for this material-descriptor:
	-----------------------------------------------------------------------------------
	fn GetTexMapList ignoreEmptyTex:True = 
	(
		TexMaps = #()
		AllTexMaps = #()
		
		-- Return empty list if material is undefined:
		if (not isKindOf Mat Material) do return #()
		
		-- Default texmap-count values:
		local NumTexMaps = getNumSubTexmaps mat
		local rgbEndIdx = numTexMaps
		
		-- Collect list of texmap slot-names from rage-shader:
		local SlotNames = #()
		local SlotVarNums = #()
		if isRageMat do 
		(
			-- Collect names/var-indices for named texmap-slots:
			--	(all other texmaps in material will be in alpha-slots)
			local numVars = RstGetVariableCount mat
			for varNum = 1 to numVars do 
			(
				local varType = RstGetVariableType mat varNum
				
				if (varType == "texmap") do 
				(
					append slotNames (RstGetVariableName mat varNum)
					append SlotVarNums varNum
				)
			)
			
			-- Override texmap-count values:
			rgbEndIdx = SlotNames.Count
			
			-- Refresh material if its internal texmap-count doesn't match up with the number of texmap-variables:
			local ExpectedTexCount = if This.isAlphaShader then (2 * rgbEndIdx) else rgbEndIdx
			if (ExpectedTexCount != NumTexMaps) do 
			(
				RstRefreshMtl Mat
				NumTexMaps = ExpectedTexCount
			)
		)
		
		-- Set length of texmaps-list
		--	(Don't collect items for alpha-texmaps - these will be bundled in with rgb-texmap descriptor)
		TexMaps.count = rgbEndIdx
		
		-- Process each of material's texture-slots in turn:
		for slotNum = 1 to numTexMaps do 
		(
			local subTexMap = getSubTexmap mat slotNum
			
			-- Validate DistanceAlphaMap if required:
			if (isKindOf subTexMap DistanceAlphaMap) do 
			(
				subTexMap = RsGetDistanceAlphaMapResultMap subTexMap
			)
			
			-- Is this is an alpha-slot, and which slot is its rgb-slot?
			local rgbSlotNum = slotNum
			case of 
			(
				isRageMat:
				(
					if (slotNum > rgbEndIdx) do 
					(
						rgbSlotNum = (slotNum - rgbEndIdx)
					)
				)
				isStandardMat:
				(
					if (slotNum == 7) do 
					(
						rgbSlotNum = 2
					)
				) 
			)
			
			local isAlphaSlot = (rgbSlotNum != slotNum)
			
			if isAlphaSlot then -- Alpha slot
			(
				-- Add this slot's texmap to rgb's descriptor:
				if (texMaps[rgbSlotNum] != undefined) do 
				(
					local AlphaItem = texMaps[rgbSlotNum].addAlphaTex subTexMap
					
					if (AlphaItem != undefined) do 
					(
						AlphaItem.SlotNum = SlotNum
					)
				)
			)
			else -- RGB slot
			(
				-- Initialise descriptor struct for this texmap:
				--   (item will be undefined if subTexMap was invalid, unless 'ignoreEmptyTex' is active)
				local texMapItem = RsTexMapItem.DescribeTex subTexMap ignoreEmptyTex:ignoreEmptyTex
				
				if (texmapItem != undefined) do 
				(
					TexMapItem.InfiniteUsage = This.InfiniteUsage
					
					-- Let texmap data know who its parent-item is, to allow backtracking:
					TexmapItem.SetParentData This
					
					-- Supply texture-slot number to the texMap descriptor: 
					TexmapItem.SlotNum = SlotNum
					
					-- Pass txdName down to texture
					TexmapItem.txdName = txdName
					
					-- Set slot-type based on texmap-slot name:
					local SlotName = undefined
					if isStandardMat then 
					(
						SlotName = case SlotNum of 
						(
							2:"Diffuse"
							4:"Specular"
							9:"Bump"
						)
					)
					else 
					(
						SlotName = SlotNames[SlotNum]
						
						-- 'VarNum' allows 'SetTypeVals' to get shader-slot's default 'Template' value:
						TexmapItem.VarNum = SlotVarNums[SlotNum]
					)
					
					-- Set slot-type based on texmap-slot name:
					TexmapItem.SetTypeVals slotNames[SlotNum]
					
					-- Add to material-descriptor's list of texmaps:
					TexMaps[SlotNum] = TexmapItem
				)
			)
		)
		
		-- Remove any undefined items:
		TexMaps = for item in texMaps where (item != undefined) collect item
		
		-- Collect list of texmaps used by this material and its children:
		join allTexMaps texMaps
		for childMat in children do 
		(
			join allTexMaps childMat.texMaps
		)
		
		return texMaps
	),
	
	-----------------------------------------------------------------------------------
	-- Used to add faceList-data to descriptors
	--  Child-material are marked as being used by parent material
	-----------------------------------------------------------------------------------
	fn AddFaceLists thisObj matIds faceLists = 
	(
		obj = thisObj
		faces = #{}
		
		local findNum = findItem matIds matId
		
		if (findNum != 0) do 
		(
			faces += faceLists[findNum]
		)
		
		-- Process sub-materials:
		for child in children do 
		(
			child.AddFaceLists obj matIds faceLists
			faces += child.faces
		)
		
		return OK
	),
	
	-------------------------------------------------------------------------------------
	-- True if described material, or submaterial, uses given shader-name
	-------------------------------------------------------------------------------------
	fn doesMatUseShader thisShaderName = 
	(
		local retVal = (isKindOf shaderName String) and (matchPattern shaderName pattern:thisShaderName)
		
		for child in children while (not retVal) do 
		(
			retVal = child.doesMatUseShader thisShaderName
		)
		
		return retVal
	),
	
	-----------------------------------------------------------------------------------
	-- Sets up descriptor-struct for a specific material.
	--   If 'matIds' array is supplied, non-matching matIds will be ignored.
	--	If 'getTexMaps' is True, texturemap data is collected.
	-----------------------------------------------------------------------------------
	fn DescribeMat thisMat obj: matId:-1 matIds: getTexMaps:False ignoreEmptyTex:True InfiniteUsage: ObjTxd: = 
	(
		-- Create new descriptor for 'ThisMat':
		local newItem = RsMaterialItem Mat:thisMat MatId:matId
		
		-- Get data from object, if not done already:
		if (isValidNode Obj) do 
		(
			NewItem.Obj = obj
			
			-- Only get Txd/InfiniteUsage values once per object:
			if (ObjTxd == unsupplied) do 
			(
				-- Default txd, for non-geometry objects:
				ObjTxd = ""
				
				-- Don't get for non-geometry objects:
				if (GetAttrClass Obj == "Gta Object") do 
				(
					-- Get txd from geometry:
					local idxTXD = GetAttrIndex "Gta Object" "TXD"
					ObjTxd = ToLower (Getattr Obj idxTXD)
				)
			)
			NewItem.TxdName = ObjTxd
			
			if (InfiniteUsage == unsupplied) do
			(
				InfiniteUsage = RsIsAnyLOD Obj SkipClassCheck:True
			)
		)
		
		if (InfiniteUsage != unsupplied) do 
		(
			NewItem.InfiniteUsage = InfiniteUsage
		)
		
		local MatClass = (classOf ThisMat)
		case MatClass of 
		(
			-- Generate child-material descriptors first:
			MultiMaterial:
			(
				local subMatList = thisMat.materialList
				local subMatIdList = thisMat.materialIdList
				
				-- Collect list of structs describing submaterials:
				childrenList = for i = 1 to subMatList.count collect 
				(
					RsMaterialItem.DescribeMat subMatList[i] obj:obj matId:subMatIdList[i] matIds:matIds getTexMaps:getTexMaps ignoreEmptyTex:ignoreEmptyTex ObjTxd:ObjTxd InfiniteUsage:InfiniteUsage
				)
					
				newItem.SetChildren childrenList
			)
			
			-- Lists like MultiMaterial, but uses single matId:
			CompositeMaterial:
			(
				newItem.childMatItems = for subMat in thisMat.materialList collect 
				(
					local subMatItem = RsMaterialItem.DescribeMat subMat obj:obj matId:matId matIds:matIds getTexMaps:getTexMaps ignoreEmptyTex:ignoreEmptyTex ObjTxd:ObjTxd InfiniteUsage:InfiniteUsage
					if (subMatItem == undefined) then dontCollect else subMatItem
				)
			)
			
			-- Generate descriptor for the xreffed material instead:
			XRef_Material:
			(
				local subMat = mat.getSrcItem()
				return (RsMaterialItem.DescribeMat subMat obj:obj matId:matId matIds:matIds getTexMaps:getTexMaps ignoreEmptyTex:ignoreEmptyTex ObjTxd:ObjTxd InfiniteUsage:InfiniteUsage)
			)
			
			-- We don't currently use these combined-material classes, but let's support them for now:
			Blend:
			(
				newItem.childMatItems = for subMat in #(thisMat.map1,thisMat.map2) collect 
				(
					local subMatItem = RsMaterialItem.DescribeMat subMat obj:obj matId:matId matIds:matIds getTexMaps:getTexMaps ignoreEmptyTex:ignoreEmptyTex ObjTxd:ObjTxd InfiniteUsage:InfiniteUsage
					if (subMatItem == undefined) then dontCollect else subMatItem
				)
			)
			DoubleSided:
			(
				newItem.childMatItems = for subMat in #(thisMat.material1,thisMat.material2) collect 
				(
					local subMatItem = RsMaterialItem.DescribeMat subMat obj:obj matId:matId matIds:matIds getTexMaps:getTexMaps ignoreEmptyTex:ignoreEmptyTex ObjTxd:ObjTxd InfiniteUsage:InfiniteUsage
					if (subMatItem == undefined) then dontCollect else subMatItem
				)
			)
			Shellac:
			(
				newItem.childMatItems = for subMat in #(thisMat.shellacMtl1,thisMat.shellacMtl2) collect 
				(
					local subMatItem = RsMaterialItem.DescribeMat subMat obj:obj matId:matId matIds:matIds getTexMaps:getTexMaps ignoreEmptyTex:ignoreEmptyTex ObjTxd:ObjTxd InfiniteUsage:InfiniteUsage
					if (subMatItem == undefined) then dontCollect else subMatItem
				)
			)
			TopBottom:
			(
				newItem.childMatItems = for subMat in #(thisMat.topMaterial,thisMat.bottomMaterial) collect 
				(
					local subMatItem = RsMaterialItem.DescribeMat subMat obj:obj matId:matId matIds:matIds getTexMaps:getTexMaps ignoreEmptyTex:ignoreEmptyTex ObjTxd:ObjTxd InfiniteUsage:InfiniteUsage
					if (subMatItem == undefined) then dontCollect else subMatItem
				)
			)
			Default:
			(
				-- This must be a leaf-material:
				newItem.isLeaf = True
				
				-- Return DontCollect if matId wasn't on matIds list:
				if (matIds != unsupplied) and (matId > 0) and (findItem matIds matId == 0) do 
				(
					return DontCollect
				)
			)
		)
		
		-- Set parent for child-material descriptors:
		for item in NewItem.GetChildren() do
		(
			item.SetParentData NewItem
		)
		
		-- We only need to do these things for leaf-materials:
		if NewItem.isLeaf do 
		(
			case MatClass of 
			(
				Rage_Shader:
				(
					-- This is a Rage Shader:
					NewItem.isRageMat = True
					
					-- Get shader-name:
					local GetShaderName = (RstGetShaderName thisMat)
					
					-- This may be an .sps shader, or a .mpt/.mps/.mpo preset's short-path:
					NewItem.PresetName = GetShaderName
					
					--	(Preset-functions aren't currently available for GTA5 tools)
					if (RstGetMaterialPresetShaderName != undefined) do 
					(
						-- Get shadername for material's preset, if used:
						NewItem.ShaderName = (RstGetMaterialPresetShaderName ThisMat)
						
						-- Get full preset-path:
						local PresetPath = (RstGetMaterialPresetPath ThisMat)
						if (PresetPath != undefined) do 
						(
							NewItem.MaterialPresetPath = (ToLower PresetPath)
						)
					)
					
					-- If not using a preset, use shadername with .sps extension removed:
					if (NewItem.ShaderName == undefined) do 
					(
						NewItem.ShaderName = (GetFilenameFile GetShaderName)
					)
					
					NewItem.isAlphaShader = (RstGetIsAlphaShader ThisMat)
				)
				RexBoundMtl:
				(
					-- This is a Collision material:
					NewItem.isCollisionMat = True
					
					NewItem.SurfaceType = (RexGetCollisionName ThisMat)
				)
				Standardmaterial:
				(
					NewItem.isStandardMat = True
					
					NewItem.PresetName = (RexStdMatShaderName ThisMat)
					NewItem.ShaderName = (GetFilenameFile NewItem.PresetName)
				)
			)
		)
		
		-- Get texturemap data, if requested
		if getTexMaps do 
		(
			newItem.getTexMapList ignoreEmptyTex:ignoreEmptyTex
		)
		
		return newItem
	)
)

--
struct RsMaterials 
(
	-----------------------------------------------------------------------------------
	-- Returns list of matIds used by an object
	--   Default matId '-1' is returned for non-multimaterials
	-- 	'mat' is used to supply object's material for non-node meshes
	-- 	If 'limitMatIds' is True, out-of-range matIds will be constrained to modulo of multimaterial size, as Max does.
	-- 	If 'matIdFaces'or 'matIdFaceCounts' arrays are supplied, per-matId face-data will be collected.
	--	If 'allGeom' is true, non-editable geometry will be examined too.
	-----------------------------------------------------------------------------------
	fn GetObjMatIds obj mat: limitMatIds:True allGeom:False matIdFaces: matIdFaceCounts: = 
	(
		local matIdList = #()
		
		-- Material is supplied for non-node meshes:
		if (mat == unsupplied) do 
		(
			mat = obj.material
		)
		
		local isMesh = False
		local isPoly = False
		
		-- Prepare for various input object-types:
		case of 
		(
			-- Get mesh-value for collision-meshes:
			(isKindOf obj col_mesh):
			(
				obj = getColMesh obj
				isMesh = True
			)
			((isKindOf obj Editable_Mesh) or (isKindOf obj TriMesh)):
			(
				isMesh = True
			)
			((isPoly = (isKindOf obj Editable_Poly)) or (isKindOf obj PolyMeshObject)):
			(
				-- Clear dead data for Editable_Poly objects:
				if isPoly do 
				(
					polyOp.collapseDeadStructs obj
				)
				
				isPoly = True
			)
			-- Get mesh-value for other-geometry mesh:
			(isKindOf obj geometryClass):
			(
				if allGeom then 
				(
					obj = obj.mesh
					isMesh = True
				)
				else 
				(
					return #()
				)
			)
			-- All other object-types are invalid:
			Default:
			(
				return #()
			)
		)
		
		local getMatFaces = (matIdFaces != unsupplied)
		local getMatFaceCounts = (matIdFaceCounts != unsupplied)
		
		if (isMesh or isPoly) do 
		(
			local faceCount = (getNumFaces obj)
			
			if (isKindOf mat multiMaterial) then 
			(
				-- Collect matIds as bitarray:
				matIdList = #{}
				
				-- Specific getFaceMatId command for this object:
				local objGetFaceMatId = if isMesh then getFaceMatId else polyop.getFaceMatId
				
				-- Used to constrain matIds to a particular count:
				local maxMatId = mat.numSubs
				
				-- Check faces in reverse order, so bitArrays for 'matIdFaces' will be initialised at their maximum size:
				for faceNum = faceCount to 1 by -1 do 
				(
					local matID = objGetFaceMatId obj faceNum
					
					if (matID != undefined) do 
					(
						-- Constrain matIds to within available range:
						if limitMatIds do 
						(
							if (matID > maxMatId) do 
							(
								matID = (mod matID maxMatId) as integer
								if (matID == 0) do (matID = maxMatId)
							)
						)
						
						-- Collect matId:
						matIdList[matID] = True
						
						if (getMatFaces or getMatFaceCounts) do 
						(
							if (getMatFaces and matIdFaces[matID] == undefined) or (getMatFaceCounts and matIdFaceCounts[matID] == undefined) do 
							(
								if (getMatFaces) do 
								(
									matIdFaces[matID] = #{}
								)
								if (getMatFaceCounts) do 
								(
									matIdFaceCounts[matID] = 0
								)
							)
							
							-- Add to matId's face-list:
							if (getMatFaces) do 
							(
								matIdFaces[matID][faceNum] = True
							)
							-- Increment matId's facecount:
							if (getMatFaceCounts) do 
							(
								matIdFaceCounts[matID] += 1
							)
						)
					)
				)
				
				-- Convert bitarray to array, and filter undefined values from face/count lists:
				matIdList = (matIdList as array)
				if (getMatFaces) do 
				(
					local newList = for matId in matIdList collect matIdFaces[matId]
					matIdFaces.count = 0
					join matIdFaces newList
				)			
				if (getMatFaceCounts) do 
				(
					local newList = for matId in matIdList collect matIdFaceCounts[matId]
					matIdFaceCounts.count = 0
					join matIdFaceCounts newList
				)
			)
			else 
			(
				-- Collect matId -1 for non-multimaterial:
				append matIdList -1
				
				if (getMatFaces) do 
				(
					local faces = #{}
					if (faceCount != 0) do 
					(
						faces = #{1..faceCount}
					)
					append matIdFaces faces
				)
				
				if (getMatFaceCounts) do 
				(
					append matIdFaceCounts faceCount
				)
			)
		)
		
		return matIdList
	),
	
	------------------------------------------------------------------------------------------------------------
	-- Returns list of descriptors for materials used by an object
	-- 	'mat' is used to supply object's material for non-node meshes
	--	'allGeom' tells function to examine non-editable geometry (i.e. refs)
	--	'flatList' makes function return flat list of leaf-material descriptors
	--		(instead of hierarchy of descriptors)
	--	If 'JustObjMatIds', function will ignore submaterials that aren't used on object faces
	------------------------------------------------------------------------------------------------------------
	fn GetObjMatData obj mat: getFaces:False getTexMaps:False allGeom:False ignoreEmptyTex:True JustObjMatIds:True flatList:False infiniteUsage: = 
	(
		-- Get object's material, if unsupplied:
		if (mat == unsupplied) do 
		(
			if (not isValidNode Obj) do 
			(
				-- Return default value:
				return (if FlatList then #() else (RsMaterialItem.DescribeMat Undefined GetTexMaps:GetTexMaps))
			)
			
			mat = obj.material
		)
		
		-- Get object's matIds, and (optionally) each matId's used faces:
		--	(unsupplied if we don't need to find matids or material-faces)
		local ObjMatIds = unsupplied
		local ObjMatIdFaces = unsupplied
		local GetMatIds = unsupplied
		if JustObjMatIds or GetFaces do 
		(
			if GetFaces do 
			(
				ObjMatIdFaces = #()
			)
			
			-- Get matIds/faces:
			ObjMatIds = getObjMatIds obj mat:mat matIdFaces:objMatIdFaces allGeom:allGeom
			
			-- Only pass this list to 'DescribeMat' if 'JustObjMatIds' is active:
			if JustObjMatIds do 
			(
				GetMatIds = ObjMatIds
			)
		)
		
		-- Return default value if query will definately not offer any materials:
		if (ObjMatIds != unsupplied) and (ObjMatIds.Count == 0) do 
		(
			-- Return default value:
			return (if FlatList then #() else (RsMaterialItem.DescribeMat Undefined GetTexMaps:GetTexMaps))
		)
		
		-- Get descriptors for object's material:
		--	If 'GetMatIds' is supplied, matids that aren't on the list will be ignored.
		local matInfo = RsMaterialItem.DescribeMat mat obj:obj matIds:GetMatIds getTexMaps:getTexMaps ignoreEmptyTex:ignoreEmptyTex infiniteUsage:infiniteUsage
		
		-- Add face-count data to descriptor:
		if getFaces do 
		(
			matInfo.addFaceLists obj objMatIds objMatIdFaces
		)
		
		local retVal = undefined
		
		-- Convert hierarchy to flat list, if requested:
		if flatList then 
		(
			retVal = #(matInfo)
			
			matNum = 0
			while (matNum < retVal.count) do 
			(
				matNum += 1
				
				join retVal (retVal[matNum].GetChildren())
			)
			
			-- Filter out non-leaf materials:
			retVal = for item in retVal where item.isLeaf collect item
		)
		else 
		(
			retVal = matInfo
		)
		
		return retVal
	),
	
	------------------------------------------------------------------------------------------
	-- Returns list of descriptors for texturemaps used by an object
	-- 	'mat' is used to supply object's material for non-node meshes
	--	'allGeom' tells function to examine non-editable geometry (i.e. refs)
	--	'getPacked' gets textures from objects that will be packed into the same file
	--		(Drawable-lod, Cloth, Shadow/Reflection proxy, frag-parts)
	--	If 'JustObjMatIds', function will ignore submaterials that aren't used on object faces
	------------------------------------------------------------------------------------------
	fn GetObjTexData Obj Mat: getPacked:False getFaces:False allGeom:False ignoreEmptyTex:True JustObjMatIds:True infiniteUsage: listUnique:false = 
	(
		-- Return blank array for non-mesh objects, as they won't have texturemaps:
		local isGeomObj = (isKindOf Obj GeometryClass) and (GetAttrClass Obj == "Gta Object")
		
		if not (isGeomObj or (isKindOf Obj TriMesh)) do return #()
		
		local TexItems = #()
		local Objs = #(Obj)
		
		-- Add objects to list that will be packed with this one:
		--	(Drawable-lod, Cloth, Shadow/Reflection proxy, frag-parts)
		if getPacked and isGeomObj do 
		(
			-- Sets to empty list if obj isn't valid export-object.
			--	(Don't bother checking parent-object class, we'll assume this has been done by calling function)
			Objs = RsGetPackedObjs Obj CheckParent:False
		)
		
		-- Recursively acquire texmaps from child-objects:
		for ThisObj in Objs do 
		(
			-- Get object-light texturemaps:
			if isGeomObj do 
			(
				local LightTexItems = (RsTexMapItem.GetObjLightTexItems ThisObj)
				join TexItems LightTexItems
			)
			
			-- Generate material and texmap descriptors for object:
			local matInfo = GetObjMatData ThisObj mat:mat getPacked:False getFaces:getFaces getTexMaps:True allGeom:allGeom ignoreEmptyTex:ignoreEmptyTex infiniteUsage:infiniteUsage JustObjMatIds:JustObjMatIds
			join TexItems matInfo.allTexMaps
		)
		
		if listUnique do
		(
			--remove dupe entires
			for i=TexItems.count to 1 by -1 do
			(
				local thisFilename = TexItems[i].filename
				local notFound = true
				for j=(i-1) to 1 by -1 while notFound do
				(
					local otherFilename = TexItems[j].filename
					if thisFilename==otherFilename do
					(
						deleteItem TexItems i 
						notFound = false
					)
				)
			)
		)
		
		return TexItems
	),
	
	------------------------------------------------------------------------------------------
	-- Returns list of descriptors for texturemaps used by a given material
	------------------------------------------------------------------------------------------
	fn GetMatTexData Mat MatIds: ignoreEmptyTex:True = 
	(
		local MatData = RsMaterialItem.DescribeMat Mat MatIds:MatIds GetTexMaps:True ignoreEmptyTex:ignoreEmptyTex
		return MatData.AllTexMaps
	),
	
	------------------------------------------------------------------------------------------
	-- Returns True if 'obj' uses 'shaderName' on any of its materials:
	--	'allGeom' tells function to examine non-editable geometry (i.e. refs)
	------------------------------------------------------------------------------------------
	fn DoesObjUseShader obj shaderName allGeom:False mat: = 
	(
		-- Non-geometry won't have shaders:
		if not ((isKindOf obj geometryClass) or (isKindOf obj triMesh)) do return False
		
		-- Generate material and texmap descriptors for object:
		local matInfo = GetObjMatData obj mat:mat getTexMaps:False allGeom:allGeom
		if (matInfo.mat == undefined) do return False
		
		-- Don't use shader-extension, if offered:
		shaderName = (getFilenameFile shaderName)
		
		local retVal = matInfo.doesMatUseShader shaderName
		
		return retVal
	),
	
	----------------------------------------------------------------------------------------
	-- Returns list of faces on obj that use given ShaderNames:
	--	Accepts string or array, accepts wildcards
	----------------------------------------------------------------------------------------
	fn GetObjFacesUsingShaders Obj ShaderNames = 
	(
		-- Convert non-array input to array:
		if (not isKindOf ShaderNames Array) do (ShaderNames = #(ShaderNames))
		
		local Faces = #{}
		
		-- Get material-list:
		local MatDataList = (GetObjMatData Obj GetFaces:True FlatList:True)
		
		-- Collect faces for matching materials on object:
		for MatData in MatDataList do 
		(
			for ShaderName in ShaderNames where (matchPattern MatData.ShaderName Pattern:ShaderName) do 
			(
				Faces += MatData.Faces
			)
		)
		
		return Faces
	)
)
gRsMaterials = RsMaterials()

fn RsGenerateMapTexExportInfoFromTxds txdlist allModels texInfoDict  =
(
	local idxTxd = getattrindex "Gta Object" "TXD"
	modelsin = for o in objects where (findItem txdlist (getattr model idxTxd) != 0) collect o
	RsGenerateMapTexExportInfo modelsin allModels texInfoDict
)

fn RsGenerateMapTexExportInfo models allModels texInfoDict =
(
	local genMapTexExportInfoMsg = "Generating Map Tex Export Info"
	gRsUlog.ProfileStart genMapTexExportInfoMsg
	
	
	local idxFragment = getattrindex "Gta Object" "Is Fragment"
	local idxTxd = getattrindex "Gta Object" "TXD"
	local idxPackTextures = getattrindex "Gta Object" "Pack Textures"
	local buildSuccess = true
	local inputObjList = #()
	local reducedobjlist = #()
	local textureList = #()
	local texObjMap = #()
	local tcsDir = RsConfigGetTCSMapsRoot()
	local txdsToAdd = #()
	local modelsToAdd = #()
	join modelsToAdd models
	
	rootfolder = RsConfigGetMapStreamDir() + "maps/" + RsMapName + "/"
	
	--collect list of txdnames used
	RsGetSortedTxdList modelsToAdd txdsToAdd
	
	local parentTxdStruct = ParentTxd()
	if ( RsProcessGTXDDependencies ) then
	(
		-- Resolve the promoted textures here so we are only doing it once for the geometry export and pass the 
		-- parentTxd structure into the follow two functions
		txdList = #()
		RsGetSortedTxdList allmodels txdlist -- All txds for give objects
		-- Create structure to load up the parent txd file and find promoted textures
		parentTxdStruct.Load (RsConfigGetAssetsDir core:true + "/maps/ParentTxds.xml") txdlist
	)
		
	-- Returns a list of objs without packed textured objects
	RsGetInputObjectList allModels inputObjList
	
	for obj in inputObjList do 
	(
		if classof obj != SpeedTree_4 then (
			append reducedobjlist obj
		)				
	)
	inputObjList = #()
	RsGetMapObjects reducedobjlist inputObjList
	for obj in inputObjList do
	(
		if (isKindOf obj Gta_MILO) then
		(
			for childobj in obj.children do 
			(
				if (not isRefObj childobj) and (not isInternalRef childobj) and (getattrclass childobj == "Gta Object") do 
				(
					local texData = gRsMaterials.GetObjTexData childobj getPacked:true infiniteUsage:false listUnique:true
					for tex in texData do
					(
						tex.CountUsage textureList	
						if findItem txdsToAdd tex.txdName != 0 do
						(
							appendIfUnique modelsToAdd obj
						)
					)
					append textureList texData
					append texObjMap obj
				)
			)
		)
		else if (not isRefObj obj) and (not isInternalRef obj) and (getattrclass obj == "Gta Object") do 
		(
			local texData = gRsMaterials.GetObjTexData obj getPacked:true listUnique:true
			for tex in texData do
			(
				--if frag parent, overide txds for proper counting
				if (getattr obj idxFragment) do
					tex.txdName = toLower (getattr obj idxTxd)
				tex.CountUsage textureList	
				if findItem txdsToAdd tex.txdName != 0 do
				(
					appendIfUnique modelsToAdd obj
				)
			)
			append textureList texData 
			append texObjMap obj
		)
		
		-- Get texmaps for root-bone (if obj has one) to collect light-textures for a skinned object:
		local skelObj = rexGetSkinRootBone obj
		if (skelObj != undefined) do 
		(
			local texData = gRsMaterials.GetObjTexData skelObj getPacked:true listUnique:true
			for tex in texData do
			(
				tex.CountUsage textureList	
				if findItem txdsToAdd tex.txdName != 0 do
				(
					appendIfUnique modelsToAdd obj
				)
			)
			append textureList texData 
			append texObjMap obj
		)
	)
	
	local correctTexpath = RsConfigGetTextureSourceDir()
	correctTexpath = RsMakeSafePath correctTexpath
	-- We also need to include any objects with the same txd name in this list
	for model in modelsToAdd while buildSuccess do
	(
		if getattrclass model == "Gta Object" then 
		(
			local texExportInfoList = #()
			local materialPresetList = #()
			local parenttexmaplist = #()
			
			local exportDir = rootfolder + model.name
			local packTextures = getattr model idxPackTextures
			
			local objTexList = #()
			if packTextures then
			(
				objTexList = #(gRsMaterials.getObjTexData model getPacked:true listUnique:true)
				for tex in objTexList[1] where not tex.isLightMap do
				(
					tex.usageCount = 1 -- pack into object
				)
			)
			else
			(
				local Idx = findItem texObjMap model
				if Idx==0 then
				(
					gRsULog.LogWarning ("Skipping model for tex export: " + model.name)
					print ("Skipping model for tex export: " + model.name)
					objTexList = #()
				)	
				else
				(
					objTexList = for i=Idx to texObjMap.count while texObjMap[i]==model collect textureList[i]
				)
			)
			
			if RsProcessGTXDDependencies == true then
			(
				if not packTextures do
				(
					-- Fetch our parent TXDs texture list
					for objTex in objTexList do 
					(
						for tex in objTex do
						(
							RsGetTxdParentTextureList tex.txdName parenttexmaplist
						)
					)
				)
				-- At this point we need to remove any textures from the above lists that have been promoted up.
				for i = 1 to parentTxdStruct.mapTxdList.count do
				(
					local txdName = getattr model idxTxd
					if ( parentTxdStruct.mapTxdList[i] == txdName ) do
					(
						format "[PTXD] TXD: %\n" txdName
						for j = 1 to parentTxdStruct.promotedTextureList[i].count do
						(
							local texsToRemove = #()
							for objTex in objTexList do
							(
								for tex in objTex do
								(
									if tex.texName == parentTxdStruct.promotedTextureList[i][j] do
									(
										append texToRemove tex
									)
								)
							)
							for tex in texToRemove do
							(
								format "\tPromoting the texture % from the model %\n" parentTxdStruct.promotedTextureList[i][j] model.name
								for objTex in objTexList do
								(
									local index = findItem objTex tex
									deleteItem objTex index
								)
							)
						)
					)
				)
			)
			
			for objTex in objTexList do
			(
				for tex in objTex do
				(
					local ParData = tex.GetParentData()
					if ParData != undefined and ParData.materialPresetPath != undefined and findItem materialPresetList ParData.materialPresetPath == 0 do
					(
						append materialPresetList ParData.materialPresetPath
					)
					
					local addToList = true
					
					if RsProcessGTXDDependencies == true and not packTextures then
					(
						if 0 != findItem parenttexmaplist tex.texName do 
						(
							addToList = false
						)
					)
					
					if addToList then 
					(
						local texmapname = tex.filename
						local extension = getFilenameType texmapname
						local outputFile = ""

						case extension of
						(
							RsMapExportTextureExtensionPassthrough:
								tex.outputFile = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(RsStripTexturePath tex.texName) + RsMapExportTextureExtensionPassthrough)
							default:
								tex.outputFile = (RsConfigGetMapsTexDir() + RsRemoveSpacesFromString(RsStripTexturePath tex.texName) + RsMapExportTextureExtension)	
						)			

						texmapname = RsMakeSafeTextureName texmapname
		
						-- If a texture doesnt reside under the correct texture root then add to misplaced texture list
						if not matchPattern (RsMakeSafeTextureName texmapname) pattern:(correctTexpath+"*") do 
						(
							gRsUlog.LogError ("texture "+texmapname+" not placed under correct texture root "+correctTexpath) context:texmapname

							-- If our path check is enabled (default) then 
							-- skip this texture export.
							if ( RsMapExportTexturePathCheck and RsMapPedantic ) then
								continue
						)		
						
						tex.TemplateConfig = (RsConfigGetEtcDir() + "texture/maptemplates.xml")
						
						append texExportInfoList tex
					)
				)
			)
			local texList = RsModelTextureInfoList model:model textureInfoList:texExportInfoList materialPresetList:materialPresetList
			append texInfoDict texList
		)
	)
	
	gRsUlog.ProfileEnd context:genMapTexExportInfoMsg
	return buildSuccess
)

-- TEST BITS
if FALSE DO 
(
	--RsGetMaterialsOnObjFaces $
	--gRsMaterials.GetObjMatData $ GetFaces:True FlatList:True JustObjMatIds:true
	--gRsMaterials.GetObjTexData $ GetFaces:True
	--gRsMaterials.GetObjMatData (copy $.mesh) Mat:$.Material GetFaces:True FlatList:True
	--gRsMaterials.GetObjMatData $ getTexMaps:true

	local TexItems = gRsMaterials.GetObjTexData $ ignoreEmptyTex:False
	--print ((for Item in TexItems collect (Item.GetTexMap ForceNew:True)) as string)
	--print ((for Item in TexItems collect (Item.GetAlphaTexMap ForceNew:True)) as string)
	print ((for Item in TexItems collect (Item.FilePaths)) as string)
	ok
)
