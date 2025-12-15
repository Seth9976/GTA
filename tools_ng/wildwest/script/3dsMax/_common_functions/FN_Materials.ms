-- Shader functions
-- Provides useful functions for textures and shader
-- Rockstar North
-- Rick Stirling
-- Fix 17/05/10 by Stewart Wright.  Passing in arrays to make rage functions, fixed 1st run crash (hopefully).
-- Added 17/05/10 by Stewart Wright.  Added fresnel setting.
-- June 2011, Rick Stirling. Moved to Wildwest 2, massive rewrites 


-- Allan Hayburn
-- 1st October 2012,Added slate editor check to the kill and reset material functions. 
-- 4th October 2012. Added fn's to remove missing texture links
-- 11th october 2012. fixed a crash in the kill the texture fn when the texture is undefined.


-- Load data required for this script
filein pedShaderSettingsFile

mlib = meditmaterials

--define the shared dummy materials
dummyNormalMap = theProjectPedFolder + "Ped_Shared_Textures/PedSh_Generic/dummy_normal.tga"
dummySpecMap = theProjectPedFolder + "Ped_Shared_Textures/PedSh_Generic/dummy_spec.tga"

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Function to return an array of supported image files in a folder
-- Takes an optional search string
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn returnImageFiles inputFolder optionalFilter:"" = (
	theImageFiles = #()
	
	if optionalfilter == unsupplied then test = ""
		
	search_files = inputFolder  + optionalfilter
	
	-- Get array of image files in a given folder
	for ft = 1 to textureTypes.count do (
		tempfilelist = getfiles (search_files + textureTypes[ft])	
		join theImageFiles tempfilelist
	)
	
	theImageFiles -- return this.
)	




--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn doesTextureExist theTexture =
(
	textureExists = false
	dfe=#()
	if theTexture != undefined then dfe = getFiles theTexture
	if dfe.count != 0 then textureExists =  true
	
	textureExists
)


--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Create standard multisub materials to hold textures
-- Written for peds, could be extended.
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn create_ped_multi_component =
(
	for mat=1 to ped_standardMaterialSlotsToUse do
	(
		matname = ped_standardnameprefix + ((mat-1) as string)
		meditMaterials[mat].name = matname
		meditMaterials[mat] = Multimaterial numsubs:ped_totalSubIDsToInitialise -- It was using: ped_standardMaterialSlotsToUse
		for sub = 1 to ped_totalSubIDsToInitialise do 
		(
			meditMaterials[mat].names[sub] = (ped_fullComponentNamesByID[sub] as string)
			meditMaterials[mat].materialList[sub].name = ped_fullComponentNamesByID[sub]
		)
	)
)

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Teture folder is a path to textures
-- HowManyMaxMaterials is a number of standard max materials to construct (default 3)
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn fill_ped_multi_component textureFolder howmanymaxmaterials = 	
(
	-- Get a list of diffuse textures
	thefilter = "*diff*"	
	image_diff_files = returnImageFiles textureFolder optionalfilter:thefilter
	
	-- Build probable texture paths
	for mmloop = 1 to howmanymaxmaterials do
	(	
		for tloop = 1 to (meditMaterials[mmloop].numsubs) do 
		(
			-- If the diffuse exists, then create the material
			-- always use the ped_textureDefaultVariation 
			build_Diffuse_filename = (ped_textureprefix[tloop] + "_diff_00" + ((mmloop - 1) as string)  + ped_textureDefaultVariation)
			dtx = (returnImageFiles (textureFolder + build_Diffuse_filename))[1]

			if (doesTextureExist dtx) == true then
			(
				stx = (returnImageFiles (textureFolder + (ped_textureprefix[tloop] + "_spec_00" + ((mmloop - 1) as string))))[1]
				ntx = (returnImageFiles (textureFolder + (ped_textureprefix[tloop] + "_normal_00" + ((mmloop - 1) as string))))[1]
				
				try (meditMaterials[mmloop].materialList[tloop].diffuseMap = Bitmaptexture fileName:dtx ) catch()
				try (meditMaterials[mmloop].materialList[tloop].diffuseMap.alphaSource = 2) catch()
				try (meditMaterials[mmloop].materialList[tloop].specularLevelMap = Bitmaptexture fileName:stx) catch()
				try (meditMaterials[mmloop].materialList[tloop].specularLevelMap.alphaSource = 2) catch()
				
				try (meditMaterials[mmloop].materialList[tloop].bumpMap = Normal_Bump ()) catch()
				try (meditMaterials[mmloop].materialList[tloop].bumpMapAmount = 100) catch()
				try (meditMaterials[mmloop].materialList[tloop].bumpMap.normal_Map = Bitmaptexture fileName:ntx) catch()
				
				--settings for the renderer
				try (meditMaterials[mmloop].materialList[tloop].specularLevelMapAmount = 50) catch()
				try (meditMaterials[mmloop].materialList[tloop].glossinessMap = Bitmaptexture fileName:stx) catch()
				try (meditMaterials[mmloop].materialList[tloop].glossinessMapAmount = 50) catch()
				--alpha settings
				try (meditMaterials[mmloop].materialList[tloop].twoSided = on) catch()
				try (meditMaterials[mmloop].materialList[tloop].opacityMap = Bitmaptexture fileName:dtx ) catch()
				try (meditMaterials[mmloop].materialList[tloop].opacityMap.monoOutput = 1) catch()
				try (meditMaterials[mmloop].materialList[tloop].opacityMap.rgbOutput = 1) catch()
				try (meditMaterials[mmloop].materialList[tloop].opacityMap.alphaSource = 0) catch()					
			)
		
		) -- end sub material loop
	) -- End max material Loop
)


--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Create a multisub material
-- Takes a prop type, destination slot and number of subs per prop
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn create_ped_multi_prop proptype matSlot numsubmats = 
(
	proparray = #()
	
	-- Try to select any props of the spe
	try 
	(
		selectbywildcard proptype
		proparray = getcurrentselection()
		propcount= proparray.count
		
		-- Create array to hold suffix
		suffixarray =#()
		for p = 1 to propcount do (
			for s = 1 to numsubmats do (
				append suffixArray (p - 1)
			)
		)
		
		-- Create a new multisub material based on the number of props and slots per prop
		meditMaterials[matSlot].name = (proptype as string)
		meditMaterials[matSlot] = Multimaterial numsubs:(propcount * numsubmats )
		
		for subMat = 1 to (propcount * numsubmats) do (
			submatname = (proptype + "_00")+ (suffixarray[subMat] as string)
			meditMaterials[matSlot].names[submat] = submatname
			meditMaterials[matSlot].materialList[subMat].name = submatname
		)
	)
		
	catch 
	(
		messagebox ("Couldn't find any props of type " + proptype)
	)
)



--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn fill_ped_multi_prop textureFolder proptype matSlot numsubmats = 
(
	
	thefilter =  proptype + "*diff*"	
	image_diff_files = returnImageFiles textureFolder optionalfilter:thefilter
	
	-- how many props?
	propcount = (meditMaterials[matslot].numsubs)/numsubmats
	
	-- Create array to hold suffix
	suffixarray =#()
	for p = 1 to propcount do (
		for s = 1 to numsubmats do (
			append suffixArray (p - 1)
		)
	)
	
	-- Build the texture list
	for subMat= 1 to (propcount * numsubmats) do
	(
		-- Build probable texture paths
		
		build_Diffuse_filename = (proptype + "_diff_00" + (suffixarray[subMat] as string) + ped_textureDefaultVariation)
		build_Specular_filename = (proptype + "_spec_00" + (suffixarray[subMat] as string))
		build_normal_filename = (proptype + "_normal_00" + (suffixarray[subMat] as string))

		phd = (returnImageFiles (textureFolder + build_Diffuse_filename))[1]
		phs = (returnImageFiles (textureFolder + build_Specular_filename))[1]
		phn = (returnImageFiles (textureFolder + build_Normal_filename))[1]
		
		if (doesTextureExist phd) == true  then
		(
			--rejiggedsubMat = suffixarray[subMat]
			
			meditMaterials[matSlot].materialList[subMat].diffuseMap = Bitmaptexture fileName:phd
			meditMaterials[matSlot].materialList[subMat].diffuseMap.alphaSource = 2
			meditMaterials[matSlot].materialList[subMat].specularLevelMap = Bitmaptexture fileName:phs
			meditMaterials[matSlot].materialList[subMat].specularLevelMap.alphaSource = 2
			
			try (meditMaterials[matSlot].materialList[subMat].bumpMap = Normal_Bump ()) catch()
			try (meditMaterials[matSlot].materialList[subMat].bumpMapAmount = 100) catch()
			try (meditMaterials[matSlot].materialList[subMat].bumpMap.normal_Map = Bitmaptexture fileName:phn) catch()
				
			--settings for the renderer
			try (meditMaterials[matSlot].materialList[subMat].specularLevelMapAmount = 50) catch()
			try (meditMaterials[matSlot].materialList[subMat].glossinessMap = Bitmaptexture fileName:phs) catch()
			try (meditMaterials[matSlot].materialList[subMat].glossinessMapAmount = 50) catch()
				
			--alpha settings
			try (meditMaterials[matSlot].materialList[subMat].twoSided = on) catch()
			try (meditMaterials[matSlot].materialList[subMat].opacityMap = Bitmaptexture fileName:phd) catch()
			try (meditMaterials[matSlot].materialList[subMat].opacityMap.monoOutput = 1) catch()
			try (meditMaterials[matSlot].materialList[subMat].opacityMap.rgbOutput = 1) catch()
			try (meditMaterials[matSlot].materialList[subMat].opacityMap.alphaSource = 0) catch()		

		)
	)


	-- need to apply the material
	try 
	(
		selectbywildcard proptype
		proparray = getcurrentselection()
		$.material = meditMaterials[matSlot]
		
		for prop = 1 to proparray.count do
		(

			-- We need to set the correct material ID on each hat now
			theprop = getNodeByName (proptype + "_00" + (prop - 1) as string)
			select theprop
			subobjectLevel = 4
			numface = theprop.GetNumFaces()
			theprop.EditablePoly.SetSelection #Face #{1..numface}
			theprop.EditablePoly.setMaterialIndex (((prop - 1) * numsubmats) + 1) 0
			theprop.EditablePoly.SetSelection #Face #{}
			subobjectLevel = 0
		)
	
	) catch ()

	clearSelection()

)





--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- What does this do?
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn sortComponentArray compSoArray compSoName = 
(
	if compSoArray.count > 0 then 
	(
		append sortarrayn compSoArray.count
		append sortarrayl compSoName
		compSoArray = sort compSoArray 
	)
)



-- This function sets a map or shader variable in a rage shader
-- MatID and SubID should be obvious
-- slotype is a string describing the shader slot (like bumpiness) and slotvalue is an image+path or variable
-- fn RAGEsetV MatID SubID slottype slotvalue =(
-- 		
-- 	RageSlotNames =#()
-- 	RageSlotTypes =#()
-- 	
-- 	-- Need to know the shadertype
-- 	RageShaderName = RstGetShaderName meditMaterials[matid].materialList[subid]
-- 	RageShaderSlotCount = RstGetVariableCount meditMaterials[matid].materialList[subid] 
-- 	

-- 	for ss = 1 to RageShaderSlotCount do
-- 	(
-- 		append RageSlotNames (lowercase (RstGetVariableName meditMaterials[matid].materialList[subid] ss))
-- 		append RageSlotTypes (RstGetVariableType meditMaterials[matid].materialList[subid] ss)
-- 	)

-- 	-- Use a function to find the correct index for the varialbe
-- 	shaderslot = finditem RageSlotNames slottype

-- 	RstSetVariable meditMaterials[MatID].materialList[SubID] shaderslot slotvalue
-- )




-- THIS IS A BETTER VERSION OF THE ABOVE FUNCTION!!

-- ****************************************************************************************
-- Get or set a rage shader variables
-- Pass in the material and the slot type we are looking for, eg "bumpiness", "diffuse texture"
-- Pass in a value to set, "undefined" gets ignored
-- fn getSetRageV MatID SubID slottype setSlotValue =
-- (
-- 	-- Arrays for storing data
-- 	RageSlotNames =#()
-- 	RageSlotTypes =#()
-- 	
-- 	-- Need to know the shadertype, this dictates the slot we need
-- 	RageShaderName = RstGetShaderName mlib[matid].materialList[subid]
-- 	RageShaderSlotCount = RstGetVariableCount mlib[matid].materialList[subid] 
-- 	
-- 	-- Populate the arrays
-- 	for ss = 1 to RageShaderSlotCount do
-- 	(
-- 		append RageSlotNames (uppercase (RstGetVariableName mlib[matid].materialList[subid] ss))
-- 		append RageSlotTypes (RstGetVariableType mlib[matid].materialList[subid] ss)
-- 	)

-- 	-- Now we have a mapping, lets find the index of the slottype we are interested in.
-- 	shaderSlot = finditem RageSlotNames (uppercase slottype)

-- 	returnValue = undefined
-- 	
-- 	if setSlotValue == "" then
-- 	(
-- 		returnValue = RstGetVariable mlib[MatID].materialList[SubID] shaderslot
-- 	)
-- 	else
-- 	(
-- 		RstSetVariable mlib[MatID].materialList[SubID] shaderslot SetSlotValue
-- 	)
-- )

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Get or set a rage shader variables
-- Pass in the material and the slot type we are looking for, eg "bumpiness", "diffuse texture"
-- Pass in a value to set, "undefined" gets ignored
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn WW_RageShaderGetSet passedInMaterial slottype setSlotValue =
(
	if classof passedInMaterial == Rage_Shader then
	(
		-- Arrays for storing data
		RageSlotNames =#()
		RageSlotTypes =#()
		
		-- Need to know the shadertype, this dictates the slot we need
		RageShaderName = RstGetShaderName passedInMaterial
		RageShaderSlotCount = RstGetVariableCount passedInMaterial
		
		-- Populate the arrays
		for ss = 1 to RageShaderSlotCount do
		(
			append RageSlotNames (uppercase (RstGetVariableName passedInMaterial ss))
			append RageSlotTypes (RstGetVariableType passedInMaterial ss)
		)

		-- Now we have a mapping, lets find the index of the slottype we are interested in.
		shaderSlot = finditem RageSlotNames (uppercase slottype)

		returnValue = undefined
		
		if setSlotValue == "" then
		(
			returnValue = RstGetVariable passedInMaterial shaderslot
		)
		else
		(
			--print ((passedInMaterial as string)+" shaderslot: "+(shaderslot as string)+" setSlotValue "+(SetSlotValue as string))
			RstSetVariable passedInMaterial shaderslot SetSlotValue
		)
	)
	else
	(
		print "============="
		print ((passedInMaterial as string)+" Not a rage shader")
		print "*************"
	)
)


--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn setComponentMatID componentName MatID = (

	try
	(
		theComponent =  (getnodebyname componentname)
		modPanel.setCurrentObject theComponent.baseObject
		
		-- Add material modifier
		modPanel.addModToSelection (Materialmodifier ()) ui:on
		theComponentModifier = theComponent.modifiers[#Material]
		theComponentModifier.materialID = MatID

		modifierIndex = modPanel.getModifierIndex theComponent theComponentModifier

		maxOps.CollapseNodeTo theComponent modifierIndex off
	)
	catch ()
)	


--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Replace the textures ??
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn replaceTextures texturefolder thearray comBase shaderid subid matid image_files =
(


	
	for i = 1 to thearray.count do
	(
		-- This is name dependent
		-- I need to make this more generic some time
		tocheck = substring thearray[i] 6 3
		
		if (tocheck == shaderid) then
		(

			-- Build a filename string for the expected maps
			expdi = comBase + "_DIFF_" + shaderid + "_A_" -- we don't know the racial identifier
			expsp = comBase + "_SPEC_" + shaderid 
			expno = comBase + "_NORMAL_" + shaderid 

			-- Empty variables
			tempDiffMap = tempSpecMap = tempNormMap = ""
			
			-- We grabbed a list of all the filenames a long time ago
			-- cycle through the list of textures to find a match.
			for t = 1 to image_files.count do
			(
				-- Go one further in the count to catch wrinkle maps
				dtgacheck = substring image_files[t] 1 expdi.count 
				stgacheck = substring image_files[t] 1 expsp.count
				ntgacheck = substring image_files[t] 1 (expno.count + 1)
			
				
				if (dtgacheck == expdi) then tempDiffMap = (returnImageFiles textureFolder optionalfilter:image_files[t])[1]
				if (stgacheck == expsp) then tempSpecMap = (returnImageFiles textureFolder optionalfilter:image_files[t])[1]
				if (ntgacheck == expno) then tempNormMap = (returnImageFiles textureFolder optionalfilter:image_files[t])[1]
				
			)
			

			-- If we have found some textures, put them into the right place.
			if (tempDiffMap != "") then (
				WW_RageShaderGetSet mlib[MatID].materialList[SubID] "diffuse texture" (tempDiffMap)
			)
			
			else 	messagebox ("No image file found for " + expdi as string + shaderid + " - THIS IS BAD")
					
		
			if (tempSpecMap != "") then	(
				WW_RageShaderGetSet mlib[MatID].materialList[SubID] "specular texture" (tempSpecMap)
			)
			
			else
			(
				try--try and use the shared dummy textures
				(
					WW_RageShaderGetSet mlib[MatID].materialList[SubID] "specular texture" (dummySpecMap)
					messagebox ("No image file found for " + expsp as string + " - Using dummy texture")
				)
				catch(messagebox ("No image file found for " + expsp as string + " - OK if this is a dummy object"))
			)
			
			if (tempNormMap != "") then (
				WW_RageShaderGetSet mlib[matid].materialList[subid] "bump texture" (tempNormMap)	
			)
			
			else
			(
				try--try and use the shared dummy textures
				(
					WW_RageShaderGetSet mlib[matid].materialList[subid] "bump texture" (dummyNormalMap)
					messagebox ("No image file found for " + expno as string + " - Using dummy texture")
				)
				catch(messagebox ("No image file found for " + expsp as string + " - OK if this is a dummy object"))
			)
		)
	)
) -- End Function	


--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Material cleaning functions
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn clear_sme_views =
(
	theMode = MatEditor.mode
	sme.open()
	numViews = sme.GetNumViews() 
	if numviews > 0 then 
	(
		for i in 1 to numViews do sme.DeleteView i false
		clear_sme_views()
	)
	sme.close()
	MatEditor.mode = theMode
)
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn killTheTexture theTex= (
	if theTex.filename != undefined then 
	(
		if (doesfileexist theTex.fileName) == false then
		theTex.fileName = ""
	)
)

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn cleanStandardMaterial theMat = 
(
	if classof theMat == Standardmaterial then 
	(
		if theMat.diffusemap != undefined and theMat.diffusemap.filename != undefined then
		killTheTexture theMat.diffusemap
		if theMat.specularlevelmap != undefined and theMat.specularlevelmap.filename != undefined then
		killTheTexture theMat.specularlevelmap
		if theMat.glossinessmap != undefined and theMat.glossinessmap.filename != undefined then
		killTheTexture theMat.glossinessmap
		if theMat.opacitymap != undefined and theMat.opacitymap.filename != undefined then
		killTheTexture theMat.opacitymap
		if theMat.bumpmap != undefined then
		(
			if classof theMat.bumpmap == Normal_Bump then (
				if theMat.bumpmap.normal_map != undefined and theMat.bumpmap.normal_map.filename != undefined then	
					killTheTexture theMat.bumpmap.normal_map
			) else if classof theMat.bumpmap == Bitmaptexture then (
				
				if theMat.bumpmap.filename != undefined then killTheTexture theMat.bumpmap

			)
			
		)
	)
)

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn cleanMaterialsTexture theMat = 
(
	if classof theMat == Multimaterial then for allSubMats in 1 to theMat.count do
	(
		theSubMat = theMat[allSubMats]
		if classof theSubMat == Rage_Shader then
		(
			for i in 1 to 40 do
			(
				if theSubMat[i] != undefined then
				(
					isABitmap = hasproperty theSubMat[i] "fileName"
					if isABitmap != false then 
					(
						killTheTexture theSubMat[i]
					)	
				)
			)
		)else (
			if classof  theSubMat == Standardmaterial then 
			(
				cleanStandardMaterial theSubMat
			)
		)				
	) else if classof theMat == Standardmaterial then (
		cleanStandardMaterial theMat
	) 
)

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn removeBadTextureLinks = 
(
	clear_sme_views()
	local allObjs = objects as array
	local allSceneMats = #()
	for theObs in 1 to allObjs.count do
	(
		if allObjs[theObs].material != undefined then append allSceneMats allObjs[theObs].material
	)
	for allMats in 1 to allSceneMats.count do
	(
		cleanMaterialsTexture allSceneMats[allMats]
	)
	for allMats = 1 to meditMaterials.count do 
	(
		cleanMaterialsTexture meditMaterials[allMats]
	)
)

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn clear_all_materials = 
(
	removeBadTextureLinks()
	for i = 1 to meditMaterials.count do 
	(
		meditMaterials[i] = Standardmaterial ()
	)
	clear_sme_views()
)

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- sometimes bugs out with hidden objects so hides and unhides
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn kill_materials = 
(
	clear_all_materials()
	allObjs = objects as array
	for i in 1 to allObjs.count do
	(
		objHidden = false
		if  allObjs[i].ishidden == true then
		(
			allObjs[i].ishidden = false
			objHidden = true
		)
		if allObjs[i].material != undefined then allObjs[i].material = undefined
		if objHidden == true then
		(
			allObjs[i].ishidden = true
		)
	)
)

fn rsta_NukeMaterials query stripMaterialsState = 
(
	/**
	THIS WILL NUKE ALL MATERIALS WITH  or WITHOUT ASKING FOR CONFIRMATION
	**/
	rageMaterialsArray = #()
		
	if query == true then
	(

		if stripMaterialsState == true do 
		(
			format "Wiping Materials via rsta_NukeMaterials\n"
			
			for i = 1 to meditMaterials.count do 
			(
				thisData = #(
					#(),--mat
					#() --objs
					)
				rageMat = meditMaterials[i]
				append thisData[1] rageMat
				--also need to find which objects this materials applied to 

				for obj in objects do 
				(
					if obj.material == rageMat do 
					(
						append thisData[2] obj
					)
				)

				append rageMaterialsArray thisData
			)			
			kill_materials()				--appears to be an external generic script
		)		
	)
	else
	(
		if stripMaterialsState == true do
		(
			format "Wiping Materials\n"
			messagebox ("Nuking!")
			
			for i = 1 to meditMaterials.count do 
			(
				thisData = #(
					#(),--mat
					#() --objs
					)
				rageMat = meditMaterials[i]
				append thisData[1] rageMat

				for obj in objects do 
				(
					if obj.material == rageMat do 
					(
						append thisData[2] obj
					)
				)
				
				append rageMaterialsArray thisData	
			)
			kill_materials()	
		)
	)

	return rageMaterialsArray		
)


--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn populateRageShader meditindex matloop theDiffuseMap theNormalMap theSpecMap isplayer = 
(
		-- Make the sub id into a Rage Shader
		meditMaterials[meditindex].material[matLoop] = Rage_Shader ()

		-- And set it to the correct default shader for characters
		shadertoset = ped_default_shadertype
			
		-- Standard ped or player?
		checkindex = matloop
		if (isplayer == true) then checkindex =  (meditindex - ped_defaultPlayerRageshaderslot) + 1
	
		-- is it hair or decal?
		if ped_textureprefix[checkindex] == "hair" then  shadertoset = ped_default_hairshadertype
		if ped_textureprefix[checkindex] == "decl" then  shadertoset = ped_default_decal
			
			
		RstSetShaderName meditMaterials[meditindex].materialList[matLoop] shadertoset 
		RstSetShaderName meditMaterials[meditindex].materialList[matLoop] shadertoset 

		-- Scale should be 100% with new Rage shaders
		try(RstSetTextureScaleValue meditMaterials[meditindex].materialList[matLoop]  1.0)catch()
		
		-- enable the lighting too
		try(RstSetLightingMode meditMaterials[meditindex].materialList[matLoop]  true)catch()

		WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "bumpiness" normStrnVal
		WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "specular falloff" specFallVal
		WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "specular intensity" specStrnVal
		WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "specular fresnel" FresStrnVal
		WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "enveff+fat: max thickness" EnvEff_FatVal
		WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "wind: sclh/sclv/frqh/frqv" windVal
		WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "detail inten bump scale" detailVal

			
		try (WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "diffuse texture" theDiffuseMap) catch()
		try (WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "bump texture" theNormalMap) catch() 
		try (WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "specular texture" theSpecMap) catch()
	
	
		if ped_textureprefix[matloop] == "hair" then
		(
			WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "specular falloff" hairspecFallVal
			WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "specular intensity" hairspecStrnVal
			WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "specular fresnel" hairFresStrnVal
			
			WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "aniso intensities" Hair_anisotropic_intensities
			WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "aniso exponents" Hair_anisotropic_falloff
			WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "2nd aniso colour" Hair_anisotropic_colour
			WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "aniso uv scales" Hair_anisotropic_UV_scales
			
			try (WW_RageShaderGetSet mlib[meditindex].materialList[matLoop] "aniso noise map" ped_hair_anis_map) catch()
			
			RstSetIsTwoSided meditMaterials[meditindex].materialList[matLoop] true
		)	
)

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Convert a max material into a RAGE one for every component
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn CreateRageComponent textureFolder isplayer onlychildren =(

	-- Get all the image files for the model and store them in two arrays
	long_image_files= returnImageFiles textureFolder
	short_image_files = #()
	
	-- strip off the file extensions and convert to upper case
	for f in long_image_files do	
	(
		append short_image_files (uppercase(getfilenamefile f))	
	)

	
	-- I need arrays to store every possible component
	-- I'll use a predefined array of component names (ped_componenttypes)
	component_arrays=#()
	
	-- How many sub materials do we set up?
	-- It's based on the max material in slot maxshaderslot 
	howmanysubs = meditMaterials[ped_defaultmaxshaderslot].numsubs


	-- Create the base RAGE shader
	-- First create a multisub standard shader
	meditMaterials[ped_defaultRageshaderslot] = Multimaterial ()
	meditMaterials[ped_defaultRageshaderslot] = Multimaterial numsubs: howmanysubs
	meditMaterials[ped_defaultRageshaderslot].name = ped_shadernameprefix + (ped_shadernamevalue as string)

	-- Name each slot for easier identification
	for slotnum = 1 to howmanysubs do
	(
		meditMaterials[ped_defaultRageshaderslot].names[slotnum] = ped_fullComponentNamesByID[slotnum]
	)
	
	
	-- Loop through this new standard material
	-- Convert each sub material into a Rage shader and set up all the textures
	-- This are defined in the material set up by another function
	for matLoop = 1 to howmanysubs do
	(
		theDiffuseMap= ""
		theNormalMap= ""
		theSpecMap= ""
		
		-- The bump might be a bump map or a normal map, so check for both.
		try(theDiffuseMap = meditMaterials[ped_defaultmaxshaderslot].materialList[matLoop].diffuseMap.filename)catch()
		try(theNormalMap = meditMaterials[ped_defaultmaxshaderslot].materialList[matLoop].BumpMap.filename)catch()
		try(theNormalMap = meditMaterials[ped_defaultmaxshaderslot].materialList[matLoop].BumpMap.Normal_Map.filename)catch()
		try(theSpecMap = meditMaterials[ped_defaultmaxshaderslot].materialList[matLoop].specularLevelMap.filename)catch()
		
		-- I have predefined a material editor slot to use for the base shader.
		meditindex = ped_defaultRageshaderslot
		
		-- Call the function to setup the rage shader with this data.
		populateRageShader meditindex matloop theDiffuseMap theNormalMap theSpecMap isplayer
	)

	
	-- At this point I have a RAGE shader setup for the default ped components
	-- Now I want to find every component in the scene
	
	-- Lets get arrays of all the components
	allgeoNames = #()

	pedsceneroot = undefined

	try 
	(
		selectbywildcard "head_000_R"
		pedsceneroot = $[1].parent
	) catch (messagebox "Unable to identify a scene root - tried to find the parent of Head_000_R.")

	
	
	-- Create an array to hold ALL the valid components
	-- Use the onlychildren flag if requied
	for obj in geometry do
	(
		-- Get the name of every bit of geometry in the scene, and derive the shortname from it
		objname = uppercase obj.name
		shortname = substring objname 1 (ped_componenttypes[1].count)

		-- Loop through the array of allowable component types to see if the current object is valid
		for namecheck = 1 to ped_componenttypes.count do
		(	
			thecompname = ped_componenttypes[namecheck]
		
			-- If this is a valid component, store the name
			if (shortname == thecompname) then 
			(	
				-- need to do a parent check here
				-- Are we looking for children only? Common for player files with lots of old stuff in them,
				if onlychildren == true then
				(
					--only append this object if it's a child of the scene root 
					if obj.parent == pedsceneroot then append allgeoNames objname
				)

				-- We don't care if it's a child or not.
				else
				(		
					append allgeoNames objname
				)	
			)
			
			
		) -- End namecheck loop
	)-- end geo loop
	
	
	-- Sort this name array to make things a little easier
	allgeonames = sort allgeonames

	
	-- There is now a (possibly large) array holding all the possible components in the scene
	-- I'll split that large array into a 2d array of components by type
	
	-- Create the 2D array and fill it with empty arrays
	componentArrays = #()
	for ca = 1 to ped_componenttypes.count do componentArrays[ca] = #()
	
	-- Now filter the component names into it
	for x = 1 to allgeoNames.count do
	(
		shortname = substring allgeoNames[x] 1 (ped_componenttypes[1].count)
		
		-- find the short name in the array of component names
		for namecheck = 1 to ped_componenttypes.count do
		(	
			thecompname = ped_componenttypes[namecheck]
			if thecompname == shortname then append componentarrays[namecheck] allgeoNames[x]	
		)
	)
		

	-- What is the biggest array?
	-- I need to know this to know how many Rage materials I need.
	-- This could possible become a common array function?
	biggestSubArray =0
	biggestSubArrayCount = 0
	
	for b = 1 to ped_componenttypes.count do (
		if (componentarrays[b].count > biggestSubArrayCount) then (
			biggestSubArray = b
			biggestSubArrayCount = componentarrays[b].count
		)
	)	
	
	-- Copy the Base Rage shader until we have a new shader to cover 
	-- all possible components in the scene. After that I'll replace the
	-- textures in the duplicate shaders.

	-- Duplicate the base rage shader
	howmanyRage = biggestSubArrayCount - 1
	if isplayer == false then 
	(	
		for x = 1 to howmanyRage do
		(
			-- get the name and copy the base rage shader
			thename = ped_shadernameprefix + x as string
			meditMaterials[(ped_defaultRageshaderslot+x)] = copy meditMaterials[ped_defaultRageshaderslot]
			meditMaterials[(ped_defaultRageshaderslot+x)].name = thename
			
			-- what shader are we in?
			shaderid = "00" + x as string

			-- Update each slot with the correct materials		
			for c = 1 to ped_componenttypes.count do
			(
				if (componentarrays[c].count >= (x+1)) then 
				(	
					replaceTextures texturefolder componentarrays[c] ped_componenttypes[c] shaderid ped_componenttypesLOT[c]  (ped_defaultRageshaderslot+x) short_image_files 
				)
			)
		)
	)
	
	
	
	-- That has set up the shaders correctly for a standard ped
	-- We want to handle the player differently.
	if isplayer == true then
	(
		-- The player will get a material slot for each component type
		-- The sub ids will be the component variations
		-- Loop through all the component types
		for x = 1 to componentArrays.count do
		(
			-- set a player shader slot, this is different from the standard one. Increment it by the component
			PlayerRageShaderslot = (ped_defaultPlayerRageshaderslot - 1) + x
		
			-- how many sub ids will we need for each component of this type? We already know 
			howmanysubs = componentArrays[x].count
			
			-- Ok, set up a standard multisub with this information-
			meditMaterials[PlayerRageShaderslot] = Multimaterial ()
			meditMaterials[PlayerRageShaderslot] = Multimaterial numsubs: howmanysubs
			meditMaterials[PlayerRageShaderslot].name = (ped_fullComponentNamesByID[x] + "_RAGE")
			
			-- Now look through the sub materials
			for slotLoop= 1 to howmanysubs do
			(
				slotstring = (slotLoop - 1) as string
				slotsuffix = "00" + slotstring 
				if slotstring.count > 1 then slotsuffix = ("0"+ slotstring )
				
				-- Name each slot for easier identification
				meditMaterials[PlayerRageShaderslot].names[slotLoop] = (ped_componenttypes[x] + "_" + slotsuffix)
				
				-- Build a filename string for the expected maps
				-- We'll search the list of all files for a match
				expdi = ped_componenttypes[x] + "_DIFF_" + slotsuffix + "_A_" -- we don't know the racial identifier
				expsp = ped_componenttypes[x]+ "_SPEC_" + slotsuffix  
				expno = ped_componenttypes[x]+ "_NORMAL_" + slotsuffix  

				-- Create some emtpy variables to hold the map details
				tempDiffMap = tempSpecMap = tempNormMap = ""
				
				-- We grabbed a list of all the filenames a long time ago
				-- cycle through the list of textures to find a match.
				for t = 1 to short_image_files.count do
				(
					-- Go one further in the normal map count to catch wrinkle maps
					dtgacheck = substring short_image_files[t] 1 expdi.count 
					stgacheck = substring short_image_files[t] 1 expsp.count
					ntgacheck = substring short_image_files[t] 1 (expno.count + 1)
				
					if (dtgacheck == expdi) then tempDiffMap = (returnImageFiles textureFolder optionalfilter: short_image_files[t])[1]
					if (ntgacheck == expno) then tempNormMap = (returnImageFiles textureFolder optionalfilter: short_image_files[t])[1]
					if (stgacheck == expsp) then tempSpecMap = (returnImageFiles textureFolder optionalfilter: short_image_files[t])[1]
				)
				
				-- Populate the shader with these maps
				populateRageShader PlayerRageShaderslot slotLoop tempDiffMap tempNormMap tempSpecMap isplayer
			) -- end sub material loop
		) -- end component loop.	
	)	
		
	
	
	-- ********************
	-- hey kids, let's APPLY the shaders to the components in the scene!
	-- extra bonus points, pass go, collect £200
	
	if isplayer==false then
	(	
		for i = 0 to (biggestSubArrayCount - 1) do
		(
			-- what component are we applying?
			copyFromShader = "00" + i as string
			applyToShader = (ped_defaultRageshaderslot + i)
			
			for g = 1 to allgeoNames.count do
			(
				underbarSplit = filterstring allgeoNames[g] "_"
				thecom = underbarSplit [2] as string

				if (thecom == copyFromShader) then
				(
					applyto = getnodebyname (allgeonames[g])
					applyto.material = meditMaterials[ped_defaultRageshaderslot+i]
				)
			)
		)
	)
	
	
	
	if isplayer==true then
	(	
		-- Loop through the materials
		for i = 1 to componentArrays.count do
		(
			-- Start at the first player one.
			PlayerRageShaderslot = (ped_defaultPlayerRageshaderslot - 1) + i
			
			--there is a match between the materials and the component arrays
			for s = 1 to componentArrays[i].count do
			(
				-- select each scene object
				-- apply the material
				theComponent = componentArrays[i][s]
				selectbywildcard theComponent
				for obj in selection do
				(	
					obj.material = meditMaterials[PlayerRageShaderslot]
					setComponentMatID obj.name s
				)	
			)
		)
	)

	
)




--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn createSinglePlayerComponent textureFolder = (
	
	theSelection = getcurrentselection()
	if (theSelection.count > 0) do
	(
		selObj = theSelection[1]
			
		if superclassof selObj == GeometryClass then
		(		
			objName = selObj.name	-- the full name, including any suffix
			
			-- Check to see if this is a duplicate
			compName = uppercase (substring objName 1 10)

			-- check all objects in the scene for a duplicate.
			max create mode
			for agobj in geometry do
			(
				-- Get the name of every bit of geometry in the scene, and derive the shortname from it
				agobjname = uppercase agobj.name
				agshortname = substring agobjname 1 10
				
				-- If this matches the selected object it's possible a duplicate.
				if (agshortname == compName) then 
				(	
					print "Pound a possible duplicate - checking handles"
					compHandle = selObj.handle
					aghandle = agobj.handle
					print comphandle
					print aghandle
										
					if (compHandle != aghandle) then
					(
						messagebox "The selected component appears to be a duplicate of another component in the scene. Please check the names of the objects."
					)	
					
					else print "Just a false positive, I tested against myself. Move along."
				)
				
				-- Seems to be a unique object, create a new shader for it
				else
				(
					-- what type of object is it?
					compSplitAR = filterstring compName "_"
					compType = compSplitAR [1]
					compVar = compSplitAR [2]
					
					--check the name against the arrays to find the correct mat slot for it
					
				)
				
			)-- end all geo check loop
		) -- end is valid geo

	) --end checking the selected object
	
)	



--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
-- Copy prop shaders and convert the copies into Rage shader
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn createRageProps fromMaxSlot ToRageSlot alphasub= (
		
	howmanysubs = (meditMaterials[fromMaxslot].numsubs)
	
	alphasubarray=#()
	
	--do we need alpha?
	if alphasub != 0 then (
		for t = 0 to howmanysubs by alphasub do append alphasubarray t
	)
	
	-- Copy the multisub and name it
	thename = substring (meditMaterials[fromMaxslot].names[1]) 1 6
	meditMaterials[toRageSlot] = copy meditMaterials[fromMaxSlot]
	meditMaterials[toRageslot].name = thename
	
	for matloop = 1 to howmanysubs do
	(
		-- Convert this sub matieral into a Rage shader
		meditMaterials[toRageslot].material[matloop] = Rage_Shader () 
		RstSetShaderName meditMaterials[toRageSlot].materialList[matLoop] ped_default_shadertype
		
		-- Now we need to populate the shaders with the textures
		-- Scale should be 100% with new Rage shaders
		try(RstSetTextureScaleValue meditMaterials[toRageSlot].materialList[matLoop]  1)catch()
		
		-- enable the lighting too
		try(RstSetLightingMode meditMaterials[toRageSlot].materialList[matLoop]  true)catch()

		WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "bumpiness" normStrnVal
		WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "specular falloff" specFallVal
		WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "specular intensity" specStrnVal
		WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "specular fresnel" FresStrnVal
		WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "enveff+fat: max thickness" EnvEff_FatVal
		WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "wind: sclh/sclv/frqh/frqv" windVal
		WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "detail inten bump scale" detailVal
		
		try (WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "diffuse texture" meditMaterials[fromMaxSlot].materialList[matLoop].diffuseMap.filename) catch()
		try (WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "bump texture" meditMaterials[fromMaxSlot].materialList[matLoop].BumpMap.filename) catch() -- Bump Map
		try (WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "bump texture" meditMaterials[fromMaxSlot].materialList[matLoop].BumpMap.Normal_Map.filename) catch() -- Normal map
		try (WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "specular texture" meditMaterials[fromMaxSlot].materialList[matLoop].specularLevelMap.filename) catch()
		
		-- set to alpha?
		for x = 1 to alphasubarray.count do (
			print "read this"
			print alphasubarray[x]
			print toRageSlot
			print matLoop
			print "end"
			
			if matloop == alphasubarray[x] then 
			(
				RstSetShaderName meditMaterials[toRageSlot].materialList[matLoop] ped_default_alphashadertype
				WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "specular falloff" pGlassspecFallVal
				WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "specular intensity" pGlassspecStrnVal
				WW_RageShaderGetSet mlib[toRageSlot].materialList[matLoop] "specular fresnel" pGlassFresStrnVal	
				RstSetIsTwoSided meditMaterials[toRageSlot].materialList[matLoop] true
			)
		)
	)	-- End of creation loop
	
	if ToRageSlot == 11 do
	(
		select $p_ey*
		eyeProps = getCurrentSelection()	
		for applyMat = 1 to eyeProps.count do
		(
			applyto = eyeProps[applyMat]
			applyto.material = meditMaterials[ToRageSlot]
		)
	)
	if ToRageSlot == 12 do
	(
		select $p_he*
		headProps = getCurrentSelection()	
		for applyMat = 1 to headProps.count do
		(
			applyto = headProps[applyMat]
			applyto.material = meditMaterials[ToRageSlot]
		)
	)
)

--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--Collect the materials(default:Rage_Shader) dependent on the passed bitmaptexture
--Returns and array
--////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
fn getMaterialsFromBitmap bm classFilter:Rage_Shader = 
(
	--validation
	if bm == undefined or classOf bm != bitmaptexture then return undefined
		
	--return
	for m in (refs.dependents bm) where classOf m == classFilter collect m
	
)

struct RageShaderVariable
(
	Idx,
	Name,
	Type,
	Value,
	UpperLimit,
	LowerLimit,
	AlphaValue
)
	
/*------------------------------------------------------------------------------
Summary:
	Gets the hash code for the passed material. Makes for cleaner comparision of materials.
--------------------------------------------------------------------------------
Parameter [InputMaterial]:
	The Material to create a hash from.
--------------------------------------------------------------------------------
Parameter [Exact]:
	Specifys whether the hash should be exact. See 'GetMaterialString' for details.
*/------------------------------------------------------------------------------
fn GetMaterialHash InputMaterial Exact:True =
(
	MaterialString = DotNetObject "System.String" ( GetMaterialString InputMaterial WithValues:Exact )
	return( MaterialString.GetHashCode() )
)

/*------------------------------------------------------------------------------
Summary:
	Gets a formated string of the passed Material. Used mainly to create hashes
	but also useful for debugging purposes to look at values of a Rage_Shader
--------------------------------------------------------------------------------
Parameter [InputMaterial]:
	The Material to create a formated string from.
--------------------------------------------------------------------------------
Parameter [WithValues]:
	Specifys whether Variable values should be used in the creation of the hash.
	For example 'Specular Falloff' 'Bumpiness'. Useful when you are only interested
	in (for example) the shader type and texture maps but not the shader values.
*/------------------------------------------------------------------------------
fn GetMaterialString InputMaterial WithValues:True =
(	
	ReturnString = ""
	
	case (ClassOf InputMaterial) of
	(
		StandardMaterial:
		(
			--Not implemented yet
		)
		XRefMaterial:
		(
			--Not implemented yet
		)
		Rage_Shader:
		(
			NETString = DotNetClass "System.String"
			MaterialString = DotNetObject "System.Text.StringBuilder"
			
			ShaderType = RstGetShaderName InputMaterial
			MaterialString.AppendLine( ShaderType )
			
			VariableArray = RageShader_GetAllVariables InputMaterial
			for Variable in VariableArray do
			(
				if WithValues or MatchPattern Variable[1] Pattern:"*Texture*" then
				(
				VariableString = NETString.Format @"{0} | {1} | {2} | {3} | {4}" #( ToLower( Variable.Idx as String ), ToLower( Variable.Name as String ), ToLower( Variable.Type as String ), ToLower( Variable.Value as String ), ToLower( Variable.AlphaValue as String ) )
				MaterialString.AppendLine( VariableString )
				)
			)
			
			ReturnString = MaterialString.ToString()
		)
		RexBoundMtl:
		(
			ProcCullImmune = ToUpper( ( RexGetProcCullImmune InputMaterial ) as String )
			PopDensity = ToUpper( ( RexGetPopDensity InputMaterial) as String )
			CollisionFlags = ToUpper( ( RexGetCollisionFlags InputMaterial) as String )
			ProceduralType = ToUpper( RexGetProceduralName InputMaterial )
			if( ProceduralType == "" ) then ( ProceduralType = "NONE" )
			MaterialType = ToUpper( RexGetCollisionName InputMaterial )
			if( MaterialType == "" ) then ( MaterialType = "NONE" )
			
			ReturnString = "Surface:" + MaterialType + " Procedural:" + ProceduralType + " Flags:" + CollisionFlags + " PopDensity:" + PopDensity + " ProcCull:" + ProcCullImmune
		)
	)
		
	return ReturnString
)


/*------------------------------------------------------------------------------
Summary:
	Compares two different materials and returns true if they are equivalent. 
--------------------------------------------------------------------------------
Parameter [InputMaterial]:
	The Material to create a formated string from.
--------------------------------------------------------------------------------
Parameter [Exact]:
	Specifys whether Variable values should be used in the comparision.
	For example 'Specular Falloff' 'Bumpiness'. Useful when you are only interested
	in (for example) the shader type and texture maps but not the shader values.
*/------------------------------------------------------------------------------
fn MaterialsEquivalent MaterialA MaterialB Exact:True =
(
	if( MaterialA == MaterialB ) then
	(
		return True
	)
	
	if( ClassOf MaterialA != ClassOf MaterialB ) then
	(
		return False
	)
	
	if( ClassOf MaterialA == RexBoundMtl ) then
	(
		return RexAreMatsEqual MaterialA MaterialB
	)
	
	MaterialAHash = GetMaterialHash MaterialA Exact:Exact
	MaterialBHash = GetMaterialHash MaterialB Exact:Exact
	
	if( MaterialAHash == MaterialBHash) then
	(
		return true
	)
	else
	(
		return false
	)
)


/*------------------------------------------------------------------------------
Summary:
	Gets the value of the given Variable. Or undefined if that Variable doesn't
	exist on the shader.
--------------------------------------------------------------------------------
Parameter [InputRageShader]:
	The Rage_Shader to query against.
--------------------------------------------------------------------------------
Parameter [VariableName]:
	The Variable to fetch e.g. 'Diffuse Texture', 'Bump Texture', 'Specular Falloff'
*/------------------------------------------------------------------------------
fn RageShader_GetVariableValue InputRageShader VariableName =
(
	VariableIndex = RageShader_GetVariableIndex InputRageShader VariableName
	if( VariableIndex != Undefined ) then
	(
		VariableValue = RstGetVariable InputRageShader VariableIndex
		return VariableValue
	)
	
	return Undefined
)


/*------------------------------------------------------------------------------
Summary:
	Sets the value of the given Variable.
--------------------------------------------------------------------------------
Parameter [InputRageShader]:
	The Rage_Shader to alter.
--------------------------------------------------------------------------------
Parameter [VariableName]:
	The Variable to change e.g. 'Diffuse Texture', 'Bump Texture', 'Specular Falloff'
*/------------------------------------------------------------------------------
fn RageShader_SetVariableValue InputRageShader VariableName VariableValue =
(
	VariableIndex = RageShader_GetVariableIndex InputRageShader VariableName
	if( VariableIndex != Undefined ) then
	(
		RstSetVariable InputRageShader VariableIndex VariableValue
	)
)


/*------------------------------------------------------------------------------
Summary:
	Gets the Variable index for the passed VariableName
--------------------------------------------------------------------------------
Parameter [InputRageShader]:
	The Rage_Shader to query against.
--------------------------------------------------------------------------------
Parameter [VariableName]:
	The Variable to fetch the index of e.g. 'Diffuse Texture', 
	'Bump Texture', 'Specular Falloff'
*/------------------------------------------------------------------------------
fn RageShader_GetVariableIndex InputRageShader VariableName = 
(
	VariableCount = ( RstGetVariableCount InputRageShader )
	for i = 1 to VariableCount do
	(
		if ( VariableName == ( RstGetVariableName InputRageShader i ) ) then
			return i
	)
	
	return Undefined
)


/*------------------------------------------------------------------------------
Summary:
	Gets all the Variables that exist on the passed Rage_Shader.
--------------------------------------------------------------------------------
Parameter [InputRageShader]:
	The Rage_Shader to query against.
--------------------------------------------------------------------------------
Returns:
	An array of RageShaderVariables
*/------------------------------------------------------------------------------
fn RageShader_GetAllVariables InputRageShader = 
(
	ReturnVariableArray = #()
	HasAlpha = RstGetIsAlphaShader InputRageShader
	DiffuseIterator = 0
	
	VariableCount = ( RstGetVariableCount InputRageShader )
	for Idx = 1 to VariableCount do
	(
		CurrentVariable = RageShaderVariable()
		CurrentVariable.Idx = Idx
		CurrentVariable.Name = RstGetVariableName InputRageShader Idx
		CurrentVariable.Type = RstGetVariableType InputRageShader Idx
		CurrentVariable.Value = RstGetVariable InputRageShader Idx
		CurrentVariable.AlphaValue = "-"
		
		if( HasAlpha  ) then
		(
			if( CurrentVariable.Type == "texmap" ) then
			(
				AlphaIdx = DiffuseIterator + (GetNumSubTexmaps InputRageShader) / 2
				CurrentVariable.AlphaValue = GetSubTexMap InputRageShader AlphaIdx
				if( CurrentVariable.AlphaValue == Undefined ) then CurrentVariable.AlphaValue = ""
				DiffuseIterator += 1
			)
		)
		
-- 			HighValue = 1000000000000
-- 			if( CurrentVariable.Type == "float" ) then
-- 			(
-- 				RstSetVariable InputRageShader Idx HighValue
-- 				progressStart "TEST"
-- 				progressUpdate 0
-- 				progressEnd()
-- 				gc()
-- 				CurrentVariable.UpperLimit = RstGetVariable InputRageShader Idx
-- 				RstSetVariable InputRageShader Idx CurrentVariable.Value
-- 			)
-- 			if( CurrentVariable.Type == "vector3" ) then
-- 			(
-- 				HighVector = [HighValue, HighValue, HighValue]
-- 				RstSetVariable InputRageShader Idx HighVector
-- 				CurrentVariable.UpperLimit = RstGetVariable InputRageShader Idx
-- 				RstSetVariable InputRageShader Idx CurrentVariable.Value
-- 			)
		
		Append ReturnVariableArray CurrentVariable
	)
	
	return ReturnVariableArray
)


/*------------------------------------------------------------------------------
Summary:
	Searches for the exact material within a multimaterial and returns 
	the ID if found. Returns undefined if it doesn't.
--------------------------------------------------------------------------------
Parameter [InputMultiMat]:
	The MultiMaterial to query against.
--------------------------------------------------------------------------------
Parameter [QueryMaterial]:
	The Material to query with.
*/------------------------------------------------------------------------------
fn MultiMat_GetMaterialID InputMultiMat QueryMaterial =
(
	for MatID in InputMultiMat.MaterialIDList do
	(
		if( InputMultiMat[MatID] == QueryMaterial ) then
		(
			return MatID
		)
	)
	
	return Undefined
)

/*------------------------------------------------------------------------------
Summary:
	Searches for the material or an equivalent within a multimaterial and returns 
	the ID if found. Returns undefined if it doesn't.
--------------------------------------------------------------------------------
Parameter [InputMultiMat]:
	The MultiMaterial to query against.
--------------------------------------------------------------------------------
Parameter [QueryMaterial]:
	The Material to query with.
*/------------------------------------------------------------------------------
fn MultiMat_GetEquivalentMaterialID InputMultiMat QueryMaterial =
(
	for MatID in InputMultiMat.MaterialIDList do
	(
		if( MaterialsEquivalent InputMultiMat[MatID] QueryMaterial ) then
		(
			return MatID
		)
	)
	
	return Undefined
)

/*------------------------------------------------------------------------------
Summary:
	Checks the multimaterial for the passed ID. True if found false if not.
--------------------------------------------------------------------------------
Parameter [InputMultiMat]:
	The MultiMaterial to query against.
*/------------------------------------------------------------------------------
fn MultiMat_HasMatID InputMultiMat QueryID =
(
	for MatID in InputMultiMat.MaterialIDList do
	(
		if(MatID == QueryID) then
			(
			return true	
			)
	)
	
	return false
)

/*------------------------------------------------------------------------------
Summary:
	Returns the next available ID on the passed MultiMaterial
--------------------------------------------------------------------------------
Parameter [InputMultiMat]:
	The MultiMaterial to get the next ID on.
*/------------------------------------------------------------------------------
fn MultiMat_GetNextAvailableMatID InputMultiMat =
(
	for CurrentID = 1 to 65000 do
	(
		if not ( MultiMat_HasMatID InputMultiMat CurrentID )then
		(
			--Cast to integer (even though it already is one) fixes a random 
			--*system exception* bug seen on one persons machine
			return ( CurrentID as Integer )
		)
	)	
)

/*------------------------------------------------------------------------------
Summary:
	Adds and returns the next available slot on the passed multimaterial
--------------------------------------------------------------------------------
Parameter [InputMultiMat]:
	The MultiMaterial to add a new ID to.
*/------------------------------------------------------------------------------
fn MultiMat_AddNewMultiMaterialSlot InputMultiMat =
(
	NewSlotID = MultiMat_GetNextAvailableMatID InputMultiMat
	InputMultiMat.NumSubs = InputMultiMat.MaterialList.Count + 1
	InputMultiMat.MaterialIDList[InputMultiMat.MaterialList.Count] = NewSlotID
	return NewSlotID
)

/*------------------------------------------------------------------------------
Summary:
	Adds the passed material to the multimaterial and returns the new ID
--------------------------------------------------------------------------------
Parameter [InputMultiMat]:
	The MultiMaterial to add the material too.
--------------------------------------------------------------------------------
Parameter [NewMaterial]:
	The Material to add.
*/------------------------------------------------------------------------------
fn MultiMat_AddMaterial InputMultiMat NewMaterial =
(
	NewID = MultiMat_AddNewMultiMaterialSlot InputMultiMat
	InputMultiMat[NewID] = NewMaterial
	return NewID
)

/*------------------------------------------------------------------------------
Summary:
	Searchs for the exact material in a multimaterial and if it can't find it adds a new 
	entry to the multimaterial. Returns ID of new or existing material.
--------------------------------------------------------------------------------
Parameter [InputMultiMat]:
	The MultiMaterial to query against.
--------------------------------------------------------------------------------
Parameter [QueryMaterial]:
	The Material to query and/or add.
*/------------------------------------------------------------------------------
fn MultiMat_ResolveMaterialID InputMultiMat QueryMaterial =
(
	ReturnID = MultiMat_GetMaterialID InputMultiMat QueryMaterial

	if( ReturnID != undefined ) then
	(
		return ReturnID
	)

	ReturnID = MultiMat_AddMaterial InputMultiMat QueryMaterial

	return ReturnID
)

/*------------------------------------------------------------------------------
Summary:
	Searchs for a material in a multimaterial and if it can't find it adds a new 
	entry to the multimaterial. Returns ID of new or existing material.
--------------------------------------------------------------------------------
Parameter [InputMultiMat]:
	The MultiMaterial to query against.
--------------------------------------------------------------------------------
Parameter [QueryMaterial]:
	The Material to query and/or add.
*/------------------------------------------------------------------------------
fn MultiMat_ResolveEquivalentMaterialID InputMultiMat QueryMaterial =
(
	ReturnID = MultiMat_GetEquivalentMaterialID InputMultiMat QueryMaterial

	if( ReturnID != undefined ) then
	(
		return ReturnID
	)

	ReturnID = MultiMat_AddMaterial InputMultiMat QueryMaterial

	return ReturnID
)

/*------------------------------------------------------------------------------
Summary:
	Returns the first material that matches the passed name. Undefined if no material exists.
--------------------------------------------------------------------------------
Parameter [InputMultiMat]:
	The MultiMaterial to query against.
*/------------------------------------------------------------------------------
fn MultiMat_GetMaterialByName InputMultiMat QueryMaterialName =
(
	for MatID in InputMultiMat.MaterialIDList do
	(
		if InputMultiMat[MatID] != Undefined and InputMultiMat[MatID].Name == QueryMaterialName then
		(
			return InputMultiMat[MatID]
		)
	)
	
	return Undefined
)


/*------------------------------------------------------------------------------
Summary:
	Clones the whole multimaterial an all it's material sub Variables.
--------------------------------------------------------------------------------
Parameter [InputMultiMat]:
	The MultiMaterial to clone.
--------------------------------------------------------------------------------
Returns:
	The cloned MultiMaterial.
*/------------------------------------------------------------------------------
fn MultiMat_Clone InputMultiMat =
(
	ClonedMultiMat = Copy InputMultiMat
	for MatID in InputMultiMat.MaterialIDList do
	(
		ClonedMultiMat[MatID] = Copy InputMultiMat[MatID]
	)
	
	return ClonedMultiMat
)

/*------------------------------------------------------------------------------
Summary:
	Converts a single material into MultiMaterial with the single material as the 
	1st and only material
--------------------------------------------------------------------------------
Parameter [InputMaterial]:
	The Material to convert
*/------------------------------------------------------------------------------
fn MaterialToMultiMaterial InputMaterial =
(
	ReturnMultiMat = MultiMaterial Name:InputMaterial.Name NumSubs:1
	ReturnMultiMat[1] = InputMaterial
	return ReturnMultiMat
)

/*------------------------------------------------------------------------------
Summary:
	Makes all RageShaders that match the given shader pattern unique.
--------------------------------------------------------------------------------
Parameter [ShaderTypePattern]:
	A string to pattern check against to decide if the shader should be made unique.
*/------------------------------------------------------------------------------
fn RageShader_MakeShadersUnique ShaderTypePattern =
(
	RageShaderArray = GetClassInstances Rage_Shader
	
	for RageShader in RageShaderArray do
	(
		ShaderType = RstGetShaderName RageShader
		if( MatchPattern ShaderType Pattern:ShaderTypePattern ) then
		(
		RageShader = copy RageShader
		)
	)
)

/*------------------------------------------------------------------------------
Summary:
	Creates an invalid material. To be used on polys which are found to be wrong
	material type or out of range (so would flash in game)
*/------------------------------------------------------------------------------
fn CreateInvalidMaterial =
(
	ReturnMaterial = Rage_Shader Name:"INVALID - Out of range ID and/or invalid material"
	RstSetShaderName ReturnMaterial "default.sps"
	InvalidMapPath = theProjectRoot + "art/Textures/Checker.bmp"
	RageShader_SetVariableValue ReturnMaterial "Diffuse Texture" InvalidMapPath
	
	return ReturnMaterial
)

/*------------------------------------------------------------------------------
	struct for material functions
*/------------------------------------------------------------------------------
struct MaterialInfo
(
	material,
	faceList,
	shaderClass,
	rageType, 
	isLayered = false,
	diffuseMapList = #()
)

/*------------------------------------------------------------------------------
	returns an array of MaterialInfo objects
	GeoType: provides option to get material info by editable poly or editable mesh
	this has implications as the faceList data would be different between the two geometry types
*/------------------------------------------------------------------------------
fn RSGeometry_GetMaterialInfo InObject GeoType:"Poly" =
(
	local MaterialInfoList = #()
	local materialList = #()
	local mat = InObject.material
	local modAdded = false
	
	if (GeoType == "Poly") then
	(
		if (classOf InObject != Editable_Poly) then
		(
			addModifier InObject (Edit_Poly())
			modAdded = true
		)
	)
	else
	(
		if (classOf InObject != Editable_Mesh) then
		(
			addModifier InObject (Edit_Mesh())
			modAdded = true
		)
	)
	
	if (classOf InObject.material == MultiMaterial) then
	(	
		--get a list of each unique material id used on the object, and corresponding faces
		local faceCount = InObject.faces.count
		local matIDList = #()			--list of unique face ids
		local matIDFaceList = #()	--corresponding faces
		
		for face = 1 to faceCount do
		(
			local matID
			
			if (GeoType == "Poly") then
				matID = polyop.getFaceMatID InObject face
			else
				matID = getFaceMatID  InObject face
			
			local item = findItem matIDList matID
			
			if (item == 0) then
			(
				append matIDList matID
				append matIDFaceList #{face}
			)
			else
			(
				append matIDFaceList[item] face
			)
		)
		
		--work out the material corresponding to id's in the material id list
		for i = 1 to matIDList.count do
		(
			local thisMat = RSMaterials_GetMaterialFromMulti InObject.material matIDList[i]
			append materialList (dataPair material:thisMat faces:matIDFaceList[i])
		)
	)
	else
	(
		append materialList (dataPair material:InObject.Material faces:#{1..InObject.faces.count})
	)	

	clearListener()
	
	for item in materialList do
	(
		local shaderType = undefined
		local diffuseMaps = #()
		local isLayered = false
		
		if (classOf item.material == Rage_Shader) then
		(
			shaderType = RstGetShaderName item.material
			local variableCount = RstGetVariableCount item.material
			
			if (findString shaderType "terrain_cb_") != undefined then
			(
				isLayered = true
				
				local firstMap = 0
				
				for i = 1 to variableCount while firstMap == 0 do
				(
					if (RstGetVariableType item.material i) == "texmap" then
					(
						firstMap = i
					)
				)
				
				local thisIsNormalMap = false
				--maps alternate between diffuse and normal, use this logic operation to get alternate maps
				
				for i = firstMap to (firstMap + 7) do
				(
					if (thisIsNormalMap = not thisIsNormalMap) then
					(
						local bitmapPath = (RstGetVariable item.material i)
						
						-- if the bitmap path is relative (which can annoyingly happen), change to an absolute path
						if (getFilenamePath bitmapPath == "") then
						(
							RstSetVariable item.material i (maxFilePath + bitmapPath)
							bitmapPath = maxFilePath + bitmapPath
							macros.run "RS Utils" "SwitchSceneRageMats"
						)
						
						append diffuseMaps bitmapPath
					)
				)
			)
			else
			(
				local mapNotFound = true
				
				for i = 1 to variableCount while mapNotFound do
				(
					if (RstGetVariableType item.material i) == "texmap" then
					(
						mapNotFound = false
						
						local bitmapPath = (RstGetVariable item.material i)
						
						-- if the bitmap path is relative (which can annoyingly happen), change to an absolute path
						if (getFilenamePath bitmapPath == "") then
						(
							RstSetVariable item.material i (maxFilePath + bitmapPath)
							bitmapPath = maxFilePath + bitmapPath
							macros.run "RS Utils" "SwitchSceneRageMats"
						)
						
						append diffuseMaps bitmapPath
					)
				)
			)	
		)
		
		local newMaterialInfo = MaterialInfo()
		newMaterialInfo.material = item.material
		newMaterialInfo.faceList = item.faces
		newMaterialInfo.shaderClass = (classOf item.material)
		newMaterialInfo.rageType = shaderType
		newMaterialInfo.diffuseMapList = diffuseMaps
		newMaterialInfo.isLayered = isLayered
		append MaterialInfoList newMaterialInfo
	)
	
	if (modAdded) then
		deleteModifier InObject InObject.modifiers[1]
	
	MaterialInfoList
)

/*------------------------------------------------------------------------------
	function returns the shader layer Influences when passed the green and blue components of a map value
	InMapValue: send the value for map channel 9 to the function
	Returns: 4 part array with the influences of each of the four shaders
*/------------------------------------------------------------------------------
fn RSMaterial_Get2LayerShaderInfluences InMapValue =
(
	local G = InMapValue[2]	--green component of map value
	local B = InMapValue[3]	--blue component of map value
	local Influences = #()
	
	if (G > B) then
	(
		Influences[1] = 1 - G
		Influences[4] = B
	)
	else
	(
		Influences[1] = 1 - B
		Influences[4] = G
	)
	
	if (1 - G > B) then
	(
		Influences[2] = B
		Influences[3] = G
	)
	else
	(
		Influences[2] = 1 - G
		Influences[3] = 1 - B
	)
	
	return Influences
)

/*------------------------------------------------------------------------------
	returns a material from a multi-material when passed the id or undefined if nout found
*/------------------------------------------------------------------------------
fn RSMaterials_GetMaterialFromMulti inMulti inMatID =
(
	local outMaterial = undefined
	local notFound = true
	
	for i = 1 to inMulti.MaterialList.count while notFound do
	(
		if inMulti.MaterialIDList[i] == inMatID then
		(
			outMaterial = inMulti.MaterialList[i]
			notFound = false
		)
	)	
	
	return outMaterial
)

fn RSMaterials_GetMaterialIDFromMulti inMulti inMaterial =
(
	local numSubMats = inMulti.MaterialList.count
	local matID = undefined
	local matHandle = GetHandleByAnim inMaterial
	local found = false
	
	for i = 1 to numSubMats where not found do
	(
		local thisHandle = GetHandleByAnim inMulti.MaterialList[i]
		
		if (GetHandleByAnim inMulti.MaterialList[i]) == matHandle then
		(
			found = true
			matID = inMulti.MaterialIDList[i]
		)
	)
	
	return matID
)