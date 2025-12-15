--
-- File:: coll_toolkit.ms
-- Description:: Collision Toolkit
--
-- Author:: Marissa Warner-Wu <marissa.warner-wu@rockstarnorth.com>
-- Date:: 16 March 2010
--
-----------------------------------------------------------------------------
-- HISTORY
--
-- 19/08/2009
-- by Luke Openshaw <luke.openshaw@rockstarnorth.com>
-- Rockstar Ground Painter
--
-----------------------------------------------------------------------------

try (destroyDialog RsCollToolkitRoll) catch()
callbacks.removeScripts id:#RsCollToolkitCallback

-----------------------------------------------------------------------------
-- Uses
-----------------------------------------------------------------------------

filein "pipeline/util/content.ms"
filein "pipeline/export/maps/globals.ms"
filein (RsConfigGetWildWestDir() + "script/3dsMax/General_tools/Collision/coll_painter.ms")
filein (RsConfigGetWildWestDir() + "script/3dsMax/General_tools/Collision/matconvert.ms")
filein (RsConfigGetWildWestDir() + "script/3dsMax/Maps/Materials/BakeTextureToCPV.ms")
filein (RsConfigGetWildWestDir() + "script/3dsMax/General_tools/Collision/Collision_Edit_UI.ms")
filein (RsConfigGetWildWestDir() + "script/3dsMax/General_tools/Collision/Collision_Create_UI.ms")
filein (RsConfigGetWildWestDir() + "script/3dsMax/General_tools/Collision/Collision_Convert_UI.ms")

-----------------------------------------------------------------------------
-- Rollouts
-----------------------------------------------------------------------------

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--------------------------------- COLLISION HELPERS
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

--////////////////////////////////////////////////////////////////////
--	STRUCTS
--////////////////////////////////////////////////////////////////////
Struct RsDeepCollisionMaterialStruct
(
	minDepth = 0.03,	--go deep
	maxDepth = 0.2, --too deep
	deepMaterialExchange = #(	
								DataPair shallow:"MARSH" deep:"MARSH_DEEP",
								DataPair shallow:"MUD_SOFT" deep:"MUD_DEEP",
								DataPair shallow:"GRAVEL_SMALL" deep:"GRAVEL_DEEP",
								DataPair shallow:"SAND_DRY" deep:"SAND_DRY_DEEP",
								DataPair shallow:"SAND_WET" deep:"SAND_WET_DEEP",
								DataPair shallow:"SNOW_LOOSE" deep:"SNOW_DEEP"
							),

	--////////////////////////////////////////////
	--mover?
	--////////////////////////////////////////////
	fn isMoverCollision obj =
	(
		getUserProp obj "mover"
	),
		
	--////////////////////////////////////////////
	--weapon?
	--////////////////////////////////////////////	
	fn isWeaponCollision obj =
	(
		getUserProp obj "weapons"
	),
	

	--////////////////////////////////////////////
	-- valid collision selection check
	--////////////////////////////////////////////
	fn selectionCheck =
	(
		local isFirstSelectedMover = isMoverCollision selection[1]
		local isFirstSelectedWeapons = isWeaponCollision selection[1]
		local isSecondSelectedMover = isMoverCollision selection[2]
		local isSecondSelectedWeapons = isWeaponCollision selection[2]
		
		--Check for undefined collision
		if isFirstSelectedMover == undefined and isFirstSelectedWeapons == undefined then
		(
			messageBox ("The first object selection " + selection[1].name + " is an undefined collision type") title:"Undefined Collision"
			return false
		)
		
		if isSecondSelectedMover == undefined and isSecondSelectedWeapons == undefined then
		(
			messageBox ("The first object selection " + selection[2].name + " is an undefined collision type") title:"Undefined Collision"
			return false
		)
		
		if isFirstSelectedMover and (not isFirstSelectedWeapons) and (not isSecondSelectedMover) and isSecondSelectedWeapons then
		(
			--do that thang
			return true
		)
		else	--sort yer selection aaht
		(
			messagebox "Pick a mover collision mesh then a weapons collision mesh"
			return false
		)
	),
	
	--////////////////////////////////////////////
	-- Convert to mesh
	--////////////////////////////////////////////	
	fn toMesh inMesh =
	(
		case (classOf inMesh) of
		(
			Col_Mesh: col2mesh inMesh
			Editable_Poly: convertToMesh inMesh
		)
	),
	
	--////////////////////////////////////////////
	-- Basic face subdivision method
	-- to provide sample points for mesh face
	-- distances between mover and weapon meshes
	--////////////////////////////////////////////
	fn subdivideEdges face &vertList &faceList levels:1 =
	(
		if levels == 0 then return faceVerts
		
		local faceVerts = #(vertList[face[1]], vertList[face[2]], vertList[face[3]])
		
		--divide up the edges
		local A = faceVerts[2] + (0.5 * (faceVerts[1] - faceVerts[2]))
		append vertList A
		local A_Idx = vertList.count
		
		local B = faceVerts[3] + (0.5 * (faceVerts[2] - faceVerts[3]))
		append vertList B
		local B_Idx = vertList.count
		
		local C = faceVerts[1] + (0.5 * (faceVerts[3] - faceVerts[1]))
		append vertList C
		local C_Idx = vertList.count
		
		--now build faceVert lists, theres going to be 4
		append faceList #(face[1], C_Idx, A_Idx)	--face1
		append faceList #(face[2], A_Idx, B_Idx) 	--face2
		append faceList #(face[3], B_Idx, C_Idx)	--face3
		append faceList #(A_Idx, C_Idx, B_Idx)		--face4
		
		if levels != 0 then
		(
			for i=faceList.count to (faceList.count - 4) by -1 do
			(
				subdivideEdges faceList[i] &vertList &faceList levels:(levels-1)
			)
		)
	),
	
	fn createDeepCollisionMat =
	(
		local newIdx = (moverMaterial.count + 1)
		moverMaterial.materialList.count = newIdx
		local newMat = RexBoundMtl()
		RexSetCollisionName newMat deepName
		moverMaterial[newIdx] = newMat
		moverMaterial[newIdx].name = deepName
		
		--assign it to the face
		setFaceMatID moverMesh f newIdx
	),
	
	--///////////////////////////////////////////////////////
	-- Take a mover material that is just a single
	-- RexBoundMtl and make it a child of a new Multimaterial
	-- and apply it back to the mesh
	--///////////////////////////////////////////////////////
	fn singleMatToMulti inMaterial moverMesh collisionName =
	(
		local tempMat = inMaterial
		local moverMaterial = Multimaterial()
		moverMaterial.name = moverMesh.name
		moverMaterial.materialList.count = 2
		moverMesh.material = moverMaterial
		moverMaterial.materialList[1] = tempMat	--populate id[1]
		moverMaterial.materialList[2] = tempMat	--same to id[2]
		RexSetCollisionName moverMaterial[2] collisionName
		
		--return
		moverMaterial
	),
	
	--///////////////////////////////////////////////////////
	-- Select verts on the mover mesh
	-- that are out of distance tolerance from the weapon mesh
	--///////////////////////////////////////////////////////
	fn selectTooDeepMoverVerts moverMesh weaponMesh mode: =
	(
		--convert to mesh if not already
		toMesh moverMesh
		toMesh weaponMesh
		
		local rm = RayMeshGridIntersect()
		rm.Initialize 10
		rm.addNode weaponMesh
		rm.buildGrid()
		
		local selectFaces = #{}
		
		progressStart "Analysing.."
		local numFaces = getNumFaces moverMesh
		for f=1 to numFaces do
		(
			--each face create sample points
			local faceVerts = (meshop.getVertsUsingFace moverMesh f) as Array
			local faceArea = meshop.getFaceArea moverMesh f
			
			local subDivLevels = 1 + floor(log10 faceArea) as Integer
			if subDivLevels < 0 then subDivLevels = 0
			
			local raySamplePts = (for v in faceVerts collect meshop.getVert moverMesh v)
			local subDivFaceList = #(#(1, 2, 3))
			
			--Start subdividing
			subdivideEdges #(1, 2, 3) &raySamplePts &subDivFaceList levels:subDivLevels
			
			--get a face normal for the sample points
			local faceN = normalize(getFaceNormal moverMesh f)
			
			local averageDist = 0.0	--to store the average mover->weapon surface distance fomr the ray sample points
			for pt in raySamplePts do
			(
				--fire a ray per sample point and get distance
				local hits = rm.intersectRay pt -faceN true
				if hits == 0 then --maybe the mover is below the weapon mesh lets see if we get a hit firing the ray the opposite way
				(
					hits = rm.intersectRay pt faceN true
					
					if hits > 0 do
					(
						--format "HIT %\n" f
						--get the face hit
						local theIndex = rm.getClosestHit() --get the index of the closest hit by the ray
						averageDist -= rm.getHitDist theIndex
					)
				)
				else	--above
				(
					local theIndex = rm.getClosestHit() --get the index of the closest hit by the ray
					averageDist += rm.getHitDist theIndex
				)
			)
			--average distance
			averageDist /= raySamplePts.count
			--print averageDist
			
			case mode of
			(
				#above: if averageDist > 0 and averageDist > minDepth then append selectFaces f
				#below: if averageDist < 0 and averageDist < -maxDepth then append selectFaces f
			)
			
			progressUpdate (100.0 * ( f / numFaces as Float ))
		)
		progressEnd()
		
		select movermesh
		moverMesh.selectedFaces = selectFaces
		subobjectLevel = 3
	),
	
	--///////////////////////////////////////////////////////
	-- Assign deep materials types based on 
	-- difference in distance tolerance between
	-- mover and weapon mesh.
	--///////////////////////////////////////////////////////
	fn processMoverMesh moverMesh weaponMesh =
	(
		--convert to mesh if not already
		toMesh moverMesh
		toMesh weaponMesh
		
		local rm = RayMeshGridIntersect()
		rm.Initialize 10
		rm.addNode weaponMesh
		rm.buildGrid()
		
		if moverMesh.material == undefined then
		(
			messageBox "The mover mesh doesnt have a material" title:"Missing Material"
			return false
		)
		
		local moverMaterial = copy moverMesh.material
		--if classOf moverMaterial != MultiMaterial then moverMaterial = #(moverMaterial)
		
		local overDeep = #{}
		
		--get faces
		local numFaces = getNumFaces moverMesh
		progressStart "Probing surface:"
		for f=1 to numFaces do
		(
			--print f
			--get the mover face material
			local faceCollMatId = getFaceMatID moverMesh f
			local faceCollMat
			if classOf moverMaterial == Multimaterial then faceCollMat = moverMaterial[faceCollMatId] else faceCollMat = moverMaterial
			local faceCollMatName = RexGetCollisionName faceCollMat
			
			--each face create sample points
			local faceVerts = (meshop.getVertsUsingFace moverMesh f) as Array
			local faceArea = meshop.getFaceArea moverMesh f
			
			local subDivLevels = floor(log10 faceArea) as Integer
			if subDivLevels < 0 then subDivLevels = 0
			
			local raySamplePts = for v in faceVerts collect meshop.getVert moverMesh v
			local subDivFaceList = #(#(1, 2, 3))
			
			--Start subdividing
			subdivideEdges #(1, 2, 3) &raySamplePts &subDivFaceList levels:subDivLevels
			
			--get a face normal for the sample points
			local faceN = normalize(getFaceNormal moverMesh f)
			
			local averageDist = 0.0	--to store the average mover->weapon surface distance fomr the ray sample points
			for pt in raySamplePts do
			(
				--fire a ray per sample point and get distance
				local hits = rm.intersectRay pt faceN true
				
				if hits > 0 do
				(
					--format "HIT %\n" f
					--get the face hit
					local theIndex = rm.getClosestHit() --get the index of the closest hit by the ray
					averageDist += rm.getHitDist theIndex
				)
			)
			
			--average distance
			averageDist /= raySamplePts.count

			--now we have the average distance, what material should we assign to this mover face?
			if averageDist > maxDepth then
			(
				--mark that poly as being too far from the weapon mesh
				--format "OVERDEEP\n"
				append overDeep f
			)
			else if averageDist > minDepth then	--this needs ot have a deep material
			(
				--format "DEEP\n"
				-- if the material name does not have "DEEP" in it
				if MatchPattern faceCollMatName pattern:"*_DEEP" == false then
				(
					
					local deepName = (for it in deepMaterialExchange where it.shallow == faceCollMatName collect it.deep)[1]
					
					if deepName == undefined then continue
					
					if classOf moverMaterial == Multimaterial then
					(
						--check through mover multsub for faceCollMatName + "_DEEP"
						local deepMatIdx = for m=1 to moverMaterial.count where RexGetCollisionName moverMaterial[m] == deepName collect m
						if deepMatIdx != undefined then
						(
							if deepMatIdx.count >= 1 then --we found one
							(
								RexSetCollisionName moverMaterial[deepMatIdx[1]] deepName
								setFaceMatID moverMesh f deepMatIdx[1]
							)
							else	--we didnt find one, we need to create it and assign it
							(
								--create material
								local newIdx = (moverMaterial.count + 1)
								moverMaterial.materialList.count = newIdx
								local newMat = RexBoundMtl()
								RexSetCollisionName newMat deepName
								moverMaterial[newIdx] = newMat
								moverMaterial[newIdx].name = deepName
								
								--assign it to the face
								setFaceMatID moverMesh f newIdx
							)
						)
					)
					else	--we need to make this a multimaterial now
					(
						--convert to Multimaterial with the original as a child
						local newMat = singleMatToMulti moverMaterial moverMesh deepName
						moverMaterial = newMat
						
						--assign it to the face
						setFaceMatID moverMesh f 2
					)
				)
			)
			else if averageDist < minDepth then --check the material
			(
				--format "SHALLOW\n"
				local collisionMatNames = RexGetCollisionList()
				--if the material name has "DEEP" in it then we need to switch it to a non deep variant
				if MatchPattern faceCollMatName pattern:"*_DEEP" == true then
				(
					--find me the shallow version
					local shallowName = (for it in deepMaterialExchange where it.deep == faceCollMatName collect it.shallow)[1]
					if shallowName == undefined then continue
						
					if classOf moverMaterial == Multimaterial then
					(
						local shallowMatIdx = for m=1 to moverMaterial.count where RexGetCollisionName moverMaterial[m] == shallowName collect m
						if shallowMatIdx != undefined then
						(
							if shallowMatIdx.count >= 1 then --we found one
							(
								setFaceMatID moverMesh f shallowMatIdx[1]
							)
							else	--we didnt find one, we need to create it and assign it
							(
								--create material
								local newIdx = (moverMaterial.count + 1)
								moverMaterial.materialList.count = newIdx
								local newMat = RexBoundMtl()
								RexSetCollisionName newMat shallowName
								moverMaterial[newIdx] = newMat
								moverMaterial[newIdx].name = shallowName
								
								--assign it to the face
								setFaceMatID moverMesh f newIdx
							)
						)
					)
					else
					(
						--convert to Multimaterial with the original as a child
						local newMat = singleMatToMulti moverMaterial moverMesh shallowName
						moverMaterial = newMat
						--assign it to the face
						setFaceMatID moverMesh f 2
					)
				)--_DEEP 
			)--avgDist < minDepth
			progressUpdate (100.0 * (f as float / numFaces))
		)--face
		progressEnd()
		
		--any overdeep, then select
		if overDeep.count != 0 then
		(
			select moverMesh
			subobjectlevel = 3
			select moverMesh.faces[overDeep]
			
			messageBox ("Selected faces that are deeper than " + (maxDepth as String) + "m on mover mesh") title:"OverDeep Faces"
		)
		
	)--processMoverMesh
)

Struct RsMeshCollisionMaterialStruct
(
	obj,
	material,
	matIds = #(),
	getFaceMatIDFunc,
	setFaceMatIDFunc,
	state,
	
	fn storeMatIds =
	(
		for f=1 to obj.faces.count do
		(
			append matIds (getFaceMatIDFunc obj f)
		)
	),
	
	fn restoreMatIds = 
	(
		--remove any modifiers first
		for m in obj.modifiers where classof m == EmptyModifier do deleteModifier obj m
		
		--restore mat ids
		for f=1 to obj.faces.count do
		(
			setFaceMatIDFunc obj f matIds[f]
		)
	)
)

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--------------------------------- Collision Tools
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout RsCollToolsRoll "Tools"
(
	local ctrlWidth = 190
	local pedDensityVisMeshes = #()
	local pedDensityVisMaterial = undefined
	local pedDensityMatMeshes = #()
	
	local ChangeColSizeWidthSign = true
	local ChangeColSizeLengthSign = true
	local ChangeColSizeHeightSign = true
	
	hyperlink lnkHelp "Help?" offset:[6,0] align:#right address:"https://devstar.rockstargames.com/wiki/index.php/Collision_Toolkit#Collision_Edit" color:Blue hoverColor:Blue visitedColor:Blue
	button btnCollSelector "Collision Selector" offset:[0,-22] width:ctrlWidth tooltip:"Open Collision Selector tool"
	button btnFixSmallColPrims "Enlarge small collision-primitives" offset:[0,-3] width:ctrlWidth tooltip:("Find collision-primitives with dimensions <" + (RsMinCollSize as string) + ", increase their size, then select them")
	button btnRenameCollision "Rename collision objects" offset:[0,-3] width:ctrlWidth tooltip:"Rename all collision-objects to match their parents"
	button btnFixMirroredCols "Fix Mirrored Collision" offset:[0,-3] width:ctrlWidth tooltip:"Fix scaling on collision-objects that have been mirrored"
	button btnConvertObsTypes "Convert obsolete surface-types" width:ctrlWidth offset:[-1,-3] tooltip:"Convert obsolete collision-types to new types\nfor selected objects and their materials"
	button btnClearProcTypes "Clear Procedural Types" width:ctrlWidth offset:[-1,-3] tooltip:"Clear Procedural Type values on selected objects' materials"
	button btnPopulateDisplayLayers "WM Collision Display Layers" width:ctrlWidth offset:[-1,-3] tooltip:"Populate display layers for weapons and mover collision"
	button btnMoverDensityVis "Mover Density Visualisation"  width:ctrlWidth offset:[0,-3] tooltip:"Colour the mesh to show the mover face density, similar to the RAG visualisation"
	
	group "Invalid Collision Type data:"
	(
		button btnFindBadFlags "Find Objects" width:124 offset:[-2, 0] align:#right across:2 toolTip:"Find all collision-objects whose flag-data (in User Defined Properties) doesn't exactly match an acceptable combination."
		button btnFixBadFlags "Fix All Objects" width:124 offset:[2, 0] align:#left toolTip:"Find all collision-objects whose flag-data doesn't exactly match an acceptable combination, and apply fix."
		checkbox chkIgnoreDefault "Ignore blank data (assume defaults)" tooltip:"Ignore objects with empty\nUser Defined Properties.\n\n(the exporter automatically\n gives these default flags)" pos:(btnFindBadFlags.pos + [0,24]) checked:True
	)
	
	group "Deep Collision Assignment"
	(
		spinner spnShallow "Shallow:" range:[0.01, 0.5, 0.03] scale:0.01 type:#float across:2
		spinner spnDeep "Deep:" range:[0.1, 0.75, 0.2] scale:0.01 type:#float offset:[-30, 0]
		
		button btnDeepMaterials "Assign"  width:ctrlWidth tooltip:"Check the mover mesh with a weapon mesh and assign deep collision"
	)
	
	group "Cover"
	(
		spinner spnMinCoverObjSize "Minimum cover-object height:" range:[0,10,1] width:100 offset:[29,-4]
		button btnFindSmallCover "Select small-object Cover collision" tooltip:"Select non-\"Does Not Provide Cover\" collision on small objects (which probably shouldn't provide cover)"
	)
	
	group "Mover Weapon Mesh Disparity"
	(
		spinner spnAbove "Above:" range:[0.001, 0.5, 0.001] scale:0.001 type:#float across:2
		button btnAboveMVDisparity "Check" width:100 tooltip:"Check the distance between Mover and Weapon meshes and select verts"
		spinner spnOverDeep "Over Deep:" range:[0.01, 0.75, 0.2] scale:0.01 type:#float across:2
		button btnBelowMVDisparity "Check" width:100 tooltip:"Check the distance between Mover and Weapon meshes and select verts"
	)
	
	group "Ped Density Visualisation"
	(
		button btnCreateVis "Show Density" tooltip:"Create the Ped Density visualisation meshes" width:100 offset:[20,0] across:2
		checkbox chkCollisionMode "Collision Colours" offset:[0, 3]
		button btnToggle "Toggle Ped Display" tooltip:"Will switch materials\non non collision meshes\n to show ped density"
		button btnCleanVis "Clean Scene" tooltip:"Clean away any Ped Density Visualisation meshes" width:(ctrlWidth - 10)
	)
	
	group "Change collision size"
	(
		--Label lblWidth "Width (y):" across:3 
		spinner spn_ChangeSize_Width "Width: "   across:2 range: [-10000,10000,0]
		button btn_ChangeSize_WidthSign "+ / -" height: 16 offset:[-50,0]
		
		spinner spn_ChangeSize_Length "Length: " across:2 range: [-10000,10000,0]
		button btn_ChangeSize_LengthSign "+ / -" height: 16 offset:[-50,0]
		
		spinner spn_ChangeSize_Height "Height: " across:2 range: [-10000,10000,0]
		button btn_ChangeSize_HeightSign "+ / -" height: 16 offset:[-50,0]
		
		button btn_ChangeSize_CommitChanges "Extend collision box" width: 225 offset:[-25,10]
	)	
	
	--///////////////////////////////////////////////////////
	-- FUNCTIONS
	--///////////////////////////////////////////////////////
	
	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	fn clamp val vmin vmax =
	(
		case of
		(
			(val < vmin):vmin
			(val > vmax):vmax
			default:val
		)
	)

	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	fn lerp vmin vmax val =
	(
		vmin + val * (vmax - vmin)
	)
	
	--///////////////////////////////////////////////////////
	-- Parse the materialfx.dat to scrape the collision colour values of those that are specified there
	--///////////////////////////////////////////////////////
	fn parseMaterialFxDat =
	(
		materialFxDatPath = RsProjectGetCommonDir() + "/data/effects/materialfx.dat"
		
		local materialDefs = #()
		
		--scrape the collision material colours
		local fh = openfile materialFxDatPath
		
		--jump to start of the material table
		skipToString fh "MTLFX_TABLE_START"
				
		local terminator = ""
		
		while terminator != "MTLFX_TABLE_END" do
		(
			thisLine = readLine fh
			local bits = FilterString thisLine " \t"
			--print bits[1]
			if bits[1] == "MTLFX_TABLE_END" then terminator = "MTLFX_TABLE_END"
			if bits.count > 4 and bits[1] != "#" then
			(
				local colour = color (bits[2] as Float) (bits[3] as Float) (bits[4] as Float)
				local name = bits[1]
				append materialDefs (DataPair name:name colour:colour)
			)		
		)
		close fh
		
		--return
		materialDefs
	)
	
	--//////////////////////////////////////////////////////////////////
	--Create Ped density materials for visualisation
	--//////////////////////////////////////////////////////////////////
	fn createPedDensityVisMaterials =
	(
		local multimat = MultiMaterial name:"Ped Density Visualisation"
		local maps = getFiles (RsConfigGetWildWestDir() + "etc/config/general/PedDensityVis/*.bmp")
		if maps.count != 9 then	--missing files, try to sync them
		(
			gRsPerforce.sync (RsConfigGetWildWestDir() + "etc/config/general/PedDensityVis/...")
		)
		
		--setup ped density level materials
		for p=1 to 9 do
		(
			local bmTex = BitmapTexture()
			bmTex.filename = maps[p]
			multimat.material[p] = StandardMaterial diffuseMap:bmTex ShowInViewport:true faceted:true
		)
		
		pedDensityVisMaterial = multimat
	)
	
	--//////////////////////////////////////////////////////////////////
	-- Clean away any stored vis meshes
	--//////////////////////////////////////////////////////////////////
	fn doCleanVisMeshes = 
	(
		for item in pedDensityVisMeshes where isValidNode item.clone do delete item.clone
		free pedDensityVisMeshes
		clearSelection()
	)
	
	fn restoreMeshes =
	(
		for item in pedDensityMatMeshes do
		(
			item.obj.material = item.material
			item.restoreMatIds()
			for m in item.obj.modifiers where classof m == EmptyModifier do deleteModifier item.obj m
		)
		
	)
	
	--//////////////////////////////////////////////////////////////////
	--Resizes collision box but not from the center
	--//////////////////////////////////////////////////////////////////
	fn moveResizeColisionBox changeValue directionPlus switch = 
	(	
		for colibox in selection where (classof colibox == Col_Box)do
		(
			case (switch) of
			(
				#width:
				(
					if (directionPlus) then in coordsys #local colibox.pos.y += changeValue
					else in coordsys #local colibox.pos.y -= changeValue
						
					colibox.width += changeValue
				)	
				
				#length:
				(
					if (directionPlus) then in coordsys #local colibox.pos.x += changeValue
					else in coordsys #local colibox.pos.x -= changeValue

					colibox.length += changeValue
				)
				
				#height:
				(
					if (directionPlus) then in coordsys #local colibox.pos.z += changeValue
					else in coordsys #local colibox.pos.z -= changeValue
						
					colibox.height += changeValue
				)
			)
		)
	)
	
	--///////////////////////////////////////////////////////
	--	EVENTS
	--///////////////////////////////////////////////////////
	on btn_ChangeSize_WidthSign pressed do
	(
		ChangeColSizeWidthSign = not ChangeColSizeWidthSign
	)
	
	on btn_ChangeSize_LengthSign pressed do
	(
		ChangeColSizeLengthSign = not ChangeColSizeLengthSign
	)
	
	on btn_ChangeSize_HeightSign pressed do
	(
		ChangeColSizeHeightSign = not ChangeColSizeHeightSign
	)
	
	on btn_ChangeSize_CommitChanges pressed do
	(
		undo "Resize Collision Box" on
		(
			moveResizeColisionBox spn_ChangeSize_Width.value ChangeColSizeWidthSign #width
			moveResizeColisionBox spn_ChangeSize_Length.value ChangeColSizeLengthSign #length
			moveResizeColisionBox spn_ChangeSize_Height.value ChangeColSizeHeightSign #height
		)
	)	
	
	on btnFindBadFlags pressed do 
	(
		local selObjs = gRsCollTypes.findBadFlagObjs objects fix:False ignoreEmpties:chkIgnoreDefault.state
		clearSelection()
		select selObjs
		
		if (selObjs.count != 0) do 
		(
			local msg = stringStream ""
			format "% objects have inappropriate Collision Type flags\n(stored in User Defined Properties)\n\nThey may have conflicting flags, or be missing some flags that are required to be set." selObjs.count to:msg

			messageBox (msg as string) title:"Found Bad Collision Type Flags"
		)
	)
	on btnFixBadFlags pressed do 
	(
		local selObjs = gRsCollTypes.findBadFlagObjs objects fix:True ignoreEmpties:chkIgnoreDefault.state
		
		clearSelection()
		select selObjs
		
		if (selObjs.count != 0) do 
		(
			local msg = stringStream ""
			format "Applied fixes to % objects with inappropriate Collision Type flag-data." selObjs.count to:msg

			messageBox (msg as string) title:"Fixed Bad Collision Type Flags"
		)
	)
	
	-- Open "Collision" tab in Selector tool:
	on btnCollSelector pressed do 
	(
		filein (RsConfigGetWildWestDir() + "script/3dsMax/General_tools/selector.ms")
		
		local findTab = true		
		for tabNum = 1 to ::RsSelToolRoll.rolloutPages.count while findTab do 
		(
			if (matchPattern RsSelToolRoll.rolloutPages[tabNum].name pattern:"Collision") do 
			(
				RsSelToolRoll.SetPage tabNum
				RsSelToolRoll.dnTabs.SelectedIndex = (tabNum - 1)
				
				findTab = false
			)
		)
	)
	
	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	on btnFixSmallColPrims pressed do 
	(
		undo "fix small collision-primitives" on 
		(
			local fixedList = #()
			
			local dimNames = #("width", "length", "height", "radius")
			
			for obj in objects where (GetAttrClass obj == "Gta Collision") do 
			(
				for dimName in dimNames do 
				(
					local fixObj = false
					
					if (isProperty obj dimName) do 
					(
						local val = getProperty obj dimName
						
						if (val < RsMinCollSize) do 
						(
							fixObj = true
							setProperty obj dimName RsMinCollSize
						)
					)
					
					if fixObj do 
					(
						append fixedList obj
					)
				)
			)
			
			clearSelection()
			select fixedList
			
			messagebox ((fixedList.count as string) + " collision-objects expanded to minimum sizes (selected)")
		)
		OK
	)
	
	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	on btnRenameCollision pressed do 
	(
		undo "rename collision" on 
		(
			for obj in objects where (GetAttrClass obj == "Gta Collision") do 
			(
				obj.name = if (obj.parent == undefined) then 
				(uniqueName ((classOf obj) as string)) else 
				(uniqueName (obj.parent.name + "_" + ((classOf obj) as string)))
			)
		)
	)
	
	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	on btnFixMirroredCols pressed do 
	(
		local mirrorCols = for obj in objects where (getAttrClass obj == "Gta Collision") and (distance obj.scale [1,1,1] > 0.0001) collect obj 
		
		for obj in mirrorCols do 
		(
			obj.transform = preScale obj.transform obj.scale
			obj.scale = [1,1,1]
		)
		
		clearSelection()
		select mirrorCols
		
		if (mirrorCols.count == 0) then 
		(
			messageBox ("No mirrored collision was found") title:"Nothing to fix" beep:false
		)
		else 
		(
			messageBox (mirrorCols.count as string + " mirrored collision-objects (selected) have been fixed") title:"Fix completed"
		)
	)
	
	--------------------------------------------------------------
	-- Convert obsolete surface-types to newer equivalents
	--------------------------------------------------------------	
	on btnConvertObsTypes pressed do 
	(
		local collObjs = for obj in selection where (GetAttrClass obj == "Gta Collision") collect obj
		
		if (collObjs.count == 0) do 
		(
			messageBox "No collision objects selected." title:"Error: No collision selected"
			return false
		)
		
		local filename = ( RsConfigGetCommonDir() + "data/materials/mtl_convert.txt" )
		
		if not ( RsLoadConvertFile filename ) then
		(
			ss = stringStream ""
			format "Error: loading %." filename to:ss
			messagebox ("Error loading " + filename) title:"Error loading mtl_convert.txt"
			return false
		)
		
		for obj in collObjs do 
		(
			local oldType = ( GetAttr obj RsIdxCollType )
			RsConvertCollisionOnObject obj
			local newType = ( GetAttr obj RsIdxCollType )
			
			if (oldType != newType) do 
			(
				format "% collision type from % to %\n" obj.name oldtype newtype
			)
		)
		
		format "Surface-type conversion completed\n"
	)
	
	--------------------------------------------------------------
	-- Clear Procedural Type values on selected objects' materials
	--------------------------------------------------------------	
	on btnClearProcTypes pressed do 
	(
		-- Collect materials from selected objects:
		local allMats = #()
		for obj in (getCurrentSelection()) where (isProperty obj #material) do 
		(
			if (isKindOf obj.material multimaterial) then 
			(
				join allMats obj.material.materialList
			)
			else 
			(
				append allMats obj.material
			)
		)
		
		-- Filter to collision-materials:
		local collMats = makeUniqueArray (for mat in allMats where (isKindOf mat RexBoundMtl) collect mat)
		
		-- Set Procedural Type to blank:
		for mat in collMats do 
		(
			RexSetProceduralName mat ""
		)
	)
	
	--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	-- Populate display layers for Weapons and mover collision based on scene content
	-- Creates the display layers if they do not already exist
	--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	on btnPopulateDisplayLayers pressed do
	(
		local collisionLayerNames = #("Collision_W", "Collision_M", "Collision_WM")
		local collisionLayers = #()

		for ln in collisionLayerNames do
		(
			if LayerManager.getLayerFromName ln == undefined then
			(
				Layermanager.newLayerFromName ln
				append collisionLayers (LayerManager.getLayerFromName ln)
			)
			else append collisionLayers (LayerManager.getLayerFromName ln)
		)

		for obj in objects where getAttrClass obj == "Gta Collision" do
		(
			local mover = if (getuserprop obj "mover") == undefined then true else getuserprop obj "mover"
			local weapons = if (getuserprop obj "weapons") == undefined then true else getuserprop obj "weapons"
			local weapons_Mover = if mover and weapons then true else false
			
			case of
			(
				weapons_Mover:collisionLayers[3].addNode obj
				mover:collisionLayers[2].addNode obj
				weapons:collisionLayers[1].addNode obj
			)		
		)
	)
	
	--////////////////////////////////////////////////////////////////////////////////
	-- Colour the selected collision meshes based on the 
	-- triangle face density calculation.
	--////////////////////////////////////////////////////////////////////////////////
	on btnMoverDensityVis pressed do
	(
		local minArea = 0.001 -- "SmallPolygonArea" in rag, maps to 0 density
		local midArea = 1.8 -- "MediumPolygonArea" in rag, maps to 0.5 density
		local maxArea = 10.0 -- "LargePolygonArea" in rag, maps to 1 density
		local midpt = 0.08 -- "ColorMidPoint" in rag
		local inv_midpt = 1.0 - midpt
		local colourAtZero = [0.4, 0.0, 0.6] -- purple
		local colourAtMid = [inv_midpt, midpt, 0.0]
		local colourAtOne = [0.0, 1.0, 0.0] -- green
		local faceAreaFn = meshop.getFaceArea
		
		local collObjs = for obj in selection where classof obj == Col_Mesh collect obj
		
		--convert to a mesh
		for obj in collObjs do col2mesh obj
		
		--get the face densities
		
		for obj in collObjs do
		(
			progressStart "Analysing..."
			progressUpdate 1
			
			local numFaces = getNumFaces obj
			for face=1 to numFaces do
			(
				local faceArea = faceAreaFn obj face

				local a = clamp faceArea minArea maxArea

				local density = clamp (a*a*(-0.021698) + a*0.317010 + (-0.000317)) 0.0 1.0 -- [0..1]
				--format "face: % density: % \n" face density
					
				--calculate face colour
				local colour
				if (density < midpt) then
				(
					local t = density/midpt -- [0..1]
					colour = lerp colourAtZero colourAtMid t
				)
				else
				(
					local t = (density - midpt)/inv_midpt -- [0..1]
					colour = lerp colourAtMid colourAtOne t
				)
				
				--for display - Channel 5
				meshop.setFaceColor obj 5 face (color (colour.x * 255) (colour.y * 255) (colour.z * 255))
				
				--for simplygon use - Channel 6
				meshop.setFaceColor obj 6 face (color 0 (colour.y * 255) 0)
				--format "colour: % \n" colour
					
				progressUpdate (100.0 * (face / numFaces as float))
			)
			
			obj.vertexColorType = 5
			obj.vertexColorMapChannel = 5
			obj.showVertexColors = on
				
			progressEnd()
			
			CompleteRedraw()
		)
	)
	
	--///////////////////////////////////////////////////////
	-- Evaluate a mover mesh against a weapon mesh and assign
	-- deep collision material type where the distance between the two
	-- is between threshold values.
	--///////////////////////////////////////////////////////
	on btnDeepMaterials pressed do
	(
		--check we have a selection first
		if selection.count != 2 then
		(
			messageBox "You need a mover collision mesh and a weapon collision mesh selected" title:"Bad Selection"
			return false
		)
		
		deepCollMat = RsDeepCollisionMaterialStruct()
		deepCollMat.minDepth = spnShallow.value
		deepCollMat.maxDepth = spnDeep.value
		
		local good = deepCollMat.selectionCheck()
		if good then
		(
			--do that thang
			deepCollMat.processMoverMesh selection[1] selection[2]
		)
	)
	
	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	on btnFindSmallCover pressed do 
	(
		local smallHeight = spnMinCoverObjSize.value
		local idxDoesntProvideCover = getattrindex "Gta Collision" "Does Not Provide Cover"
		
		local smallGeoms = for obj in geometry where (getAttrClass obj == "Gta Object") and (obj.children.count != 0) and ((obj.max.Z - obj.min.Z) < smallHeight) collect obj
		
		local smallGeomCoverObjs = #()
		
		for obj in smallGeoms do 
		(
			local coverObjs = for childObj in obj.children where (getAttrClass childObj == "Gta Collision") and not (getAttr childObj idxDoesntProvideCover) collect childObj
			join smallGeomCoverObjs coverObjs
		)
		
		clearSelection()
		select smallGeomCoverObjs
		redrawViews()
	)
	
	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	on btnAboveMVDisparity pressed do
	(
		--check we have a selection first
		if selection.count != 2 then
		(
			messageBox "You need a mover collision mesh and a weapon collision mesh selected" title:"Bad Selection"
			return false
		)
		
		deepCollMat = RsDeepCollisionMaterialStruct()
		deepCollMat.minDepth = spnAbove.value
		deepCollMat.maxDepth = spnOverDeep.value
		
		local good = deepCollMat.selectionCheck()
		if good then
		(
			--do that thang
			deepCollMat.selectTooDeepMoverVerts selection[1] selection[2] mode:#above
		)
	)
	
	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	on btnBelowMVDisparity pressed do
	(
		--check we have a selection first
		if selection.count != 2 then
		(
			messageBox "You need a mover collision mesh and a weapon collision mesh selected" title:"Bad Selection"
			return false
		)
		
		deepCollMat = RsDeepCollisionMaterialStruct()
		deepCollMat.minDepth = spnAbove.value
		deepCollMat.maxDepth = spnOverDeep.value
		
		local good = deepCollMat.selectionCheck()
		if good then
		(
			--do that thang
			deepCollMat.selectTooDeepMoverVerts selection[1] selection[2] mode:#below
		)
	)
	
	--///////////////////////////////////////////////////////
	-- Check that the spinner does not conflict with the Deep spinner value
	--///////////////////////////////////////////////////////
	on spnShallow changed arg do
	(
		if arg >= spnDeep.value then spnShallow.value = spnDeep.value - 0.001
	)
	
	--///////////////////////////////////////////////////////
	-- Check that the spinner does not conflict with the Shallow spinner value
	--///////////////////////////////////////////////////////
	on spnDeep changed arg do
	(
		if arg <= spnShallow.value then spnDeep.value = spnShallow.value + 0.001
	)
	
	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	on btnCreateVis pressed do
	(
		if selection.count == 0 then
		(
			messagebox "Nothing selected"
			return false
		)
		
		local theSelection = for obj in selection where classOf obj == Col_Mesh collect obj
			
		if theSelection.count == 0 then
		(
			messageBox "No collision meshes selected" title:"Pick some collision meshes"
			return false
		)
		
		--clean away any existing vis meshes
		doCleanVisMeshes()
		
		--Parse collision colours
		local collisionColours = parseMaterialFxDat()
		
		if pedDensityVisMaterial == undefined then createPedDensityVisMaterials()
		
		--set the vis material textures to be alpha as gray if collision colours checkbox is on
		if chkCollisionMode.checked then
		(
			for mat=1 to 9 do
			(
				local thisMaterial = pedDensityVisMaterial[mat]
				thisMaterial.diffusemap.rgbOutput = 1
			)
		)
		else
		(
			for mat=1 to 9 do
			(
				local thisMaterial = pedDensityVisMaterial[mat]
				thisMaterial.diffusemap.rgbOutput = 0
			)
		)
		
		progressStart "Visualising"
		progressUpdate 1
		local counter = 0
		for obj in theSelection do
		(
			--clone it
			local colCopy = copy obj
			
			move colCopy [0, 0, 1]
			
			--convert to mesh
			col2mesh colCopy
			
			--no export - incase it doesnt get cleared away
			setAttr colCopy (GetAttrIndex "Gta Object" "Dont Export") true
			
			--flush vc
			meshop.setMapSupport colCopy 0 true
			for v in colCopy.vertices do
			(
				setVertColor colCopy v.index (color 0 0 0)
			)
			
			--add it to pedDensityVisMeshes to clean away later
			append pedDensityVisMeshes (DataPair original:obj clone:colCopy)
			
			--clone material is the vis material
			colCopy.material = pedDensityVisMaterial
			
			--this is the material from the original collision mesh
			local colMat = obj.material
			
			--iterate faces getting material and then ped density
			for f=1 to colCopy.faces.count do
			(
				local matId = getFaceMatID colCopy f
				local mat = colMat[matId]
				
				--Collision colours?
				if chkCollisionMode.checked then
				(
					--get the collision colour
					local collisionType = RexGetCollisionName mat
					local collisionColour = for item in collisionColours where item.name == collisionType collect item.colour
					if collisionColour.count > 0 then collisionColour = collisionColour[1] else collisionColour = (color 255 0 255)
					
					--set the face colour
					meshop.setFaceColor colCopy 0 f collisionColour
				)
				
				--set the ped density material
				local density = RexGetPopDensity mat
				local pathSet = if (bit.and (RexGetCollisionFlags mat) 32) == 32 then true else false
				
				local matIdx = undefined
				if pathSet and density == 0 then matIdx = 9 else matIdx = density+1
				--density+1 because density is 0 based but material 1 based
				setFaceMatID colCopy f matIdx
			)
			
			--add a uv map so we see numbers for ped density
			addModifier colCopy (UVWMap utile:20 vtile:20 realWorldMapSize:true)
			
			--if showing collision colours
			if chkCollisionMode.checked then
			(
				colCopy.showvertexcolors = true
				colCopy.vertexColorsShaded = false
			)
			
			progressUpdate (100.0 * (counter as Float / theSelection.count))
			counter += 1
		)
		
		progressEnd()
	)
	
	--//////////////////////////////////////////////////////////////////////////////////////////////
	-- For editing, toggle the material between ped vis and applied
	--//////////////////////////////////////////////////////////////////////////////////////////////
	on btnToggle pressed do
	(
		if selection.count == 0 then
		(
			messagebox "Nothing selected"
			return false
		)
		
		local theSelection = for obj in selection where classOf obj.baseobject == Editable_mesh or classof obj.baseobject == Editable_Poly collect obj
			
		if theSelection.count == 0 then
		(
			messageBox "No meshes selected" title:"Pick some meshes"
			return false
		)
		
		--ped material
		if pedDensityVisMaterial == undefined then createPedDensityVisMaterials()
		
		local getFaceMatIDFunction = undefined
		local setFaceMatIDFunction = undefined
		
		undo "PED Visualisation" on
		(
			for obj in theSelection do
			(
				local objState = undefined
				
				--add this object to the list if its not there already
				local stored = for item in pedDensityMatMeshes where item.obj == obj collect item
					
				if stored.count == 0 then --create one
				(
					case classof obj of
					(
						Editable_mesh:
						(
							getFaceMatIDFunction = getFaceMatID
							setFaceMatIDFunction = setFaceMatID
						)
						Editable_Poly:
						(
							getFaceMatIDFunction = polyop.getFaceMatID
							setFaceMatIDFunction = polyop.setFaceMatID
						)
					)
					
					local objStore = RsMeshCollisionMaterialStruct()
					objStore.obj = obj
					objStore.material = obj.material
					objStore.getFaceMatIdFunc = getFaceMatIDFunction
					objStore.setFaceMatIdFunc = setFaceMatIDFunction
					objStore.storeMatIds()
					objStore.state = 0
					append pedDensityMatMeshes objStore
					objState = 0
					stored = objStore
				)
				else
				(
					stored = stored[1]
					objState = stored.state
				)
				--break()
				if objState == 0 then
				(
					print "ped density display"
					--iterate faces getting material and then ped density
					for f=1 to obj.faces.count do
					(
						local matID = getFaceMatIDFunction obj f
						local mat = obj.material[matID]
						
						--set the ped density material
						local density = RexGetPopDensity mat
						local pathSet = if (bit.and (RexGetCollisionFlags mat) 32) == 32 then true else false
						
						local matIdx = undefined
						if pathSet and density == 0 then matIdx = 9 else matIdx = density+1
						--density+1 because density is 0 based but material 1 based
						setFaceMatIDFunction obj f matIdx
					)
					
					--object material is the vis material
					obj.material = pedDensityVisMaterial
					stored.state = 1
					
					--Add a dummy modifier to avoid accidental editing
					addModifier obj (EmptyModifier name:"PED VISUALISATION")
				)
				else if objState == 1 then
				(
					print "restore original"
					stored.restoreMatIds()
					
					--object material is the vis material
					obj.material = stored.material
					
					--remove the object from the list
					--rather remove it like this incase its geometry changes and we need an updated matFaceId array
					local itemIndex = for i=1 to pedDensityMatMeshes.count where pedDensityMatMeshes[i].obj == obj collect i
					if itemindex.count != 0 then deleteItem pedDensityMatMeshes itemindex[1]
					objState = 0
					--stored.state = 0
					
					--remove the dummy modifier
					for m in obj.modifiers where classof m == EmptyModifier do deleteModifier obj m
				)
			)
		)
	)
	
	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	on btnCleanVis pressed do
	(
		doCleanVisMeshes()
	)
	
	--///////////////////////////////////////////////////////
	--
	--///////////////////////////////////////////////////////
	on RsCollToolsRoll rolledUp down do 
	(
		RsSettingWrite "RsCollToolsRoll" "rollup" (not down)
	)
)

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--------------------------------- PAINTING
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout RsPaintingRoll "Painting"
(
	-----------------------------------------------------------------------------
	-- Global
	-----------------------------------------------------------------------------
	global CollSurfaceObj 
	global OrigObject
	--////////////////////////////////////////////////////////////
	-- interface
	--////////////////////////////////////////////////////////////
	hyperlink lnkHelp		"Help?" address:"https://devstar.rockstargames.com/wiki/index.php/Collision_Toolkit#Painting" align:#right color:Blue hoverColor:Blue visitedColor:Blue
	
	group "1: Start - convert to mesh:"
	(

		button btnInitialise "Initialise" width:120 align:#left
	)
	
	group "Visibility"
	(
		radiobuttons objectVis "Objects' Visibility:" labels:#("only collision mesh","only original mesh","both") default:1 align:#left
		checkbox hideWorld "Hide World" checked:true align:#left
	)
	
	group "2: Alter - Paint"
	(
		label lblSurface "Second Surface:" align:#left across:2
		label lblGround "Ground Painting:" align:#right offset:[-40,0]
		
		button btnBeginPaintScnd "Start Painting" width:120 align:#left across:2

-- 		dropDownList cboColours "Colour:" width:150
-- 		button btnApplyColourToPolys "Apply" width:70
		
		button btnAverage "Average map colours" width:120 align:#right
		button btnBeginPaintGrnd "Start Painting" width:120 align:#right
	)

	group "3: End - Convert Back To Collision:"
	(
		button btnCollapseToCol "Collapse'n'convert" width:120 align:#left
	)
	
	--////////////////////////////////////////////////////////////
	-- methods
	--////////////////////////////////////////////////////////////
	--------------------------------------------------------------
	-- Ground Painting
	--------------------------------------------------------------
	local GROUND_PAINT_CHANNEL = 11
	local ColourPalette = #()
	
	struct ColourEntry (name, value)
	
	fn StringToColour colasstring = (
		tokens = filterstring colasstring ","
		return (color (tokens[1] as integer) (tokens[2] as integer) (tokens[3] as integer))
	)
	
	fn FindColour colourlist colourname = (
		
		for colour in colourlist do (
			if colour.name == colourname then (
				colasstring = colour.value
				return StringToColour colasstring
			)
		)
		undefined 
	)
	
	fn VerifySelection = (
		
		sel = selection as array
		if sel.count != 1 then (
			messagebox "Please select one mesh only"
			return false
		) 
		local tempobj = sel[1]
		if undefined==tempobj.parent then(
			messagebox "Not linked to anything. please reassure I'm a child before trying to collisionate me."
			return false
		)
		if "Gta Object"!=(getattrclass tempobj.parent) then(
			messagebox "you're supposed to have selected a converted collision here."
			return false
		)
		if Editable_mesh!=(classof tempobj) then(
			messagebox "Convert to editable mesh first by pressing initialize."
			return false
		)
		CollSurfaceObj = tempobj
			
		return true
	)

	--
	-- name: setLevelPalette
	-- desc: Setup the palette for the specified level name.
	--
	fn setLevelPalette levelName = (
		
		xmlDocPath = RsConfigGetProjBinConfigDir() + "/maps/" + levelname + "/ground_palette.xml"
		format "Setup level palette: %\n" xmlDocPath
		
		if ( ( getFiles xmlDocPath ).count != 0 ) then (
			
			xmlDoc = XmlDocument()	
			xmlDoc.init()
			xmlDoc.load xmlDocPath

			tempcolourarray = #()

			xmlRoot = xmlDoc.document.DocumentElement
			if xmlRoot != undefined then (
				attrelems = xmlRoot.childnodes
				for i = 0 to ( attrelems.Count - 1 ) do (	
					attrelem = attrelems.itemof(i)
					if attrelem != undefined then (
						nameattr = attrelem.Attributes.ItemOf( "name" )
						valueattr = attrelem.Attributes.ItemOf( "value" )

						colentry = ColourEntry nameattr.value valueattr.value
						append ColourPalette colentry
						append tempcolourarray nameattr.value
					)
				)
			)

--			cboColours.items = tempcolourarray
		)
		else
		(
			messagebox ("Could not find " + xmlDocPath + ".  Check there is a colour template file for this level.")
			cboColours.items = #()
		)
	)
	
	--////////////////////////////////////////////////////////////
	-- events
	--////////////////////////////////////////////////////////////
	
	--
	-- event: lstPaletteLevel item selected
	-- desc:
	--
	on lstPaletteLevel selected index do (
		
		local levelName = ( lstPaletteLevel.items[index] )
		setLevelPalette levelName
	)
	
	--------------------------------------------------------------
	-- Second Surface Painting
	--------------------------------------------------------------
	on btnBeginPaintScnd pressed do (
		if VerifySelection() == true then ConvertAndApplyModifier #SecondSurface
	)
	
	on btnAverage pressed do
	(
		if VerifySelection() == true then
		(
			RsBakeTexturesToCPVForObject CollSurfaceObj.parent toModel:CollSurfaceObj mapChannel:11
		)
	)
	
	on btnBeginPaintGrnd pressed do (
		if VerifySelection() == true then ConvertAndApplyModifier #GroundPaint
	)
	
	--------------------------------------------------------------
	-- Ground Painting
	--------------------------------------------------------------
	on btnInitialise pressed do (
		if selection.count != 1 then (
			messagebox "Select an object"
			return false
		)

		obj = selection[1]
		
		if (classof obj)!=Col_Mesh then
		(
			messagebox "Ground painting works on collision meshes, select the right object."
			return false
		)
		if undefined==obj.parent then(
			messagebox "Not linked to anything. please reassure I'm a child before trying to collision'alise me."
			return false
		)
		
		col2Mesh obj
		
		CollSurfaceObj = obj
		OrigObject = obj.parent
		print CollSurfaceObj
		print OrigObject
		selectionsets["collisionToolSelection"] = CollSurfaceObj
		hide objects
		unhide CollSurfaceObj

		-- First nuke the colour to default on every face
		--numfaces = getnumfaces obj
		--for i =1 to numfaces do (
		--	meshop.setFaceColor obj.mesh GROUND_PAINT_CHANNEL i (StringToColour ColourPalette[1].value)
		-- )
		
		obj.showvertexcolors = true
		obj.vertexColorType = #color
--		obj.vertexColorMapChannel = GROUND_PAINT_CHANNEL
	)
	
	on btnApplyColourToPolys pressed do (
		if selection.count != 1 then (
			messagebox "Select an object"
			return false
		)
		
		obj = selection[1]

		-- Get the face selection and set to the selected colour
		faceidxs = getfaceselection obj
		meshop.setFaceColor obj.mesh GROUND_PAINT_CHANNEL faceidxs (findcolour ColourPalette cboColours.selected)
		
		update obj
	)
	
	on btnCollapseToCol pressed do (
		if selection.count != 1 then (
			messagebox "Select an object"
			return false
		)
		
		obj = selection[1]
		
		if classof obj == Editable_Mesh or classof obj == Editable_Poly then (
			CollapseStack obj
			mesh2col obj
		)
		unhide objects
		selectionsets["collisionToolSelection"] = #()
	)
	
	on RsPaintingRoll open do (
		
-- 		local levels = ( RsContentGetLevels() )
-- 		local levelName = levels[2]
-- 		lstPaletteLevel.items = levels
-- 		setLevelPalette levelName
	)
	
	on objectVis changed val do
	(
		if undefined==CollSurfaceObj or undefined==OrigObject then
		(
			print CollSurfaceObj
			print OrigObject
			messagebox "You must first initialise with converting a collision mesh."
			return false
		)
		case val of
		(
			1:(unhide CollSurfaceObj; hide OrigObject; selectionsets["collisionToolSelection"] = CollSurfaceObj)
			2:(hide CollSurfaceObj; unhide OrigObject; selectionsets["collisionToolSelection"] = OrigObject)
			3:(unhide CollSurfaceObj; unhide OrigObject; selectionsets["collisionToolSelection"] = #(OrigObject, CollSurfaceObj))
		)
		select selectionsets["collisionToolSelection"]
	)
	
	on hideWorld changed val do 
	(
		if val then 
		(
			hide objects
			unhide selectionsets["collisionToolSelection"]
		)
		else  unhide objects
	)
	
	on RsPaintingRoll rolledUp down do 
	(
		RsSettingWrite "RsPaintingRoll" "rollup" (not down)
	)
)

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
--------------------------------- TETGEN EXPORT
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout RsCollTetGen "TetGen Export" 
(
	-- LOCALS --------------------------------------------
	local vtkFile
	-- FUCNTONS -------------------------------------------
	fn writeLine str = 
	(
		format "%\n" str to:vtkFile	
	)
	----------------------------------------------------------------
	fn Export obj = 
	(
		if (classof obj == Col_Mesh) do 
		(
			-- MAKE VTK FILE 
			fileName =  obj.name + ".vtk"
			local filePath = RsCollTetGen.edt_path.text
			if (filePath[filePath.count] != "/" OR filePath[filePath.count] != "\\") do filePath += "/"
			
			makeDir filePath
			vtkFile = createfile (filePath + fileName)
			writeLine "ASCII"	
			
			-- COPY AND MOVE MESH 
			local meshCopy = copy obj 
			col2mesh meshCopy	
			meshCopy.mat = obj.mat
			meshCopy.pos = [0,0,0]	
			
			-- DO VERTS  
			local vtxCount = meshCopy.numverts
			writeLine ("POINTS " + vtxCount as string)
			for v = 1 to vtxCount do
			(
				local vert = getVert meshCopy v
				writeLine (vert[1] as string + " " + vert[2] as string + " " + vert[3] as string + " " )
			)
			
			-- DO FACES 
			local fCount = meshCopy.numfaces
			writeLine ""
			writeLine ("POLYGONS " + fCount as string)
			
			for f = 1 to fCount do
			(
				local face = getFace meshCopy f					
				local mat = meshCopy.mat 				
				
				if (classof mat == Multimaterial) do 
				(
					local mapID = getFaceMatID meshCopy f
					local matIdx = findItem mat.materialIDList mapID
					local faceMat = mat.materialList[matIdx]
					local RexID = findItem (RexGetCollisionList()) (RexGetCollisionName faceMat)
					-- SET TO ZERO BASE
					RexID -= 1
				)
				break;				
				
				local str = "3 "
				str += (face[1] as integer) as string + " "
				str += (face[2] as integer) as string + " "
				str += (face[3] as integer) as string + " "
				str += RexID as string
				
				writeLine str
			)
			
			-- CLEAN UP 
			delete meshCopy
			close vtkFile
		)
	)
	-- CONTROLS 
	editText edt_path "Export Path : "
	button btn_export "Export Selected" across:2 width:160 align:#left
	button btn_show "Show Files" width:160 align:#right
	
	-- EVENTS	
	on RsCollTetGen open do 
	(
		edt_path.text = "x:/TetGen/"
	)
	-----------------------------------------------
	on btn_export pressed do 		
	(
		if (selection.count != 0) do
		(
			for obj in selection do Export obj
		)		
	)	
	-----------------------------------------------
	on btn_show pressed do 
	(
		shellLaunch "explorer.exe" (RsConfigMakeBackSlashes(RsCollTetGen.edt_path.text))
	)
)

--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
---------------------------------ROCK BORDER COLLISION 
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
rollout RsCollRockBorderRoll "Rock Border Collision"
(
	-- LOCALS 
	local rockObjs = #()
	local groundObj = undefined
	local rockMesh  = undefined
	local groundMesh = undefined
	local theSpline = undefined
	
	-- FUNCTIONS 
	fn get_RunUp startPos vect runup:1 =
	(
		return (startPos + (vect * [-runup,-runup,-runup])) 
	)
	----------------------------------------------------------
	fn do_ray startPos vect testMesh debug:false =
	(
		local theRay = ray startPos vect
		local hitdata =  intersectRayEx testMesh theRay
		
		-- DEBUG
		if (debug) do 
		(
			if (hitdata != undefined) then vDebug.add_ray theRay h:hitdata[1]
			else vDebug.add_ray theRay h:undefined
		)
		
		return hitdata
	)
	----------------------------------------------------------
	fn add_rocks =
	(
		rockObjs =  for i in selection where (classof_array #(Editable_Poly,Editable_Mesh, RSrefObject) i) collect i 
		if (rockObjs.count == 0) then RsCollRockBorderRoll.edt_rockCount.text = "Nothing set yet" 
		else RsCollRockBorderRoll.edt_rockCount.text = (" " + rockObjs.count as string + " Objects Set")
	)
	----------------------------------------------------------
	fn add_ground =
	(
		if (selection.count != 0) then
		(
			if (classof_array #(Editable_Poly,Editable_Mesh, RSrefObject) selection[1]) then
			(
				groundObj = selection[1]
				RsCollRockBorderRoll.edt_groundObj.text = " " + groundObj.name
			)
			else messageBox "Selected Object is not a poly, mesh or rsRef!"
			
		)			
		else 
		(
			groundObj = undefined
			RsCollRockBorderRoll.edt_groundObj.text = "Nothing set yet"
		)
	)
	----------------------------------------------------------
	fn make_tempRocks =
	(
		if (rockObjs.count != 0) do 
		(
			for i=1 to rockObjs.count do 
			(
				local rock = convertToMesh(copy rockObjs[i])
				if (i==1) then rockMesh = rock
				else (meshop.attach rockMesh rock)			
			)
			hide rockMesh
			return true
		)
		return false
	)
	----------------------------------------------------------
	fn make_tempGround =
	(
		if (groundObj != undefined) do 
		(
			groundMesh = convertToMesh (copy groundObj)
			hide groundMesh
			return true
		)
		return false
	)
	----------------------------------------------------------
	fn make_tempMesh =
	(
		local ground = make_tempGround()
		local rocks = make_tempRocks()
		return (ground AND rocks)
	)	
	----------------------------------------------------------
	fn get_cross obj idx_a idx_b idx_c idx_d =
	(
		local v1 = (polyop.getVert obj idx_a) - (polyop.getVert obj idx_b)
		local v2  = (polyop.getVert obj idx_c) - (polyop.getVert obj idx_d)
		return (cross v2 v1)
	)
	----------------------------------------------------------
	fn clean_up = 
	(
		if (rockMesh != undefined) do delete rockMesh
		rockMesh = undefined
		if (groundMesh != undefined) do delete groundMesh	
		groundMesh = undefined
	)
	----------------------------------------------------------
	fn snap_to_ground = 
	(
		for knot = 1 to (numKnots theSpline 1) do
		(
			local knotPos = getKnotPoint theSpline 1 knot	
			local hitData = do_ray (get_RunUp knotPos [0,0,-1] runup:5) [0,0,-1] groundMesh debug:false					
			if (hitdata != undefined) do setKnotPoint theSpline 1 knot hitdata[1].pos
			setKnotType theSpline 1 knot #corner
		)
	)
	----------------------------------------------------------
	fn get_bottomTop obj idx_a idx_b = 
	(
		local bottomTop = dataPair top:undefined bottom:undefined
		if ((polyop.getvert obj idx_a).z > (polyop.getvert obj idx_b).z) then 
		(
			bottomTop.top = idx_a
			bottomTop.bottom = idx_b
		)
		else 
		(
			bottomTop.top = idx_b
			bottomTop.bottom = idx_a
		)
		return bottomTop
	)
	----------------------------------------------------------
	fn make_nGon sides:RsCollRockBorderRoll.spn_NumbLoops.value =
	(
		local bBox = rockMesh.Max - rockMesh.Min
		local width = if (bBox.x > bBox.y) then bBox.x else bBox.y
		
		theSpline = Ngon radius:(width/2) cornerRadius:0 nsides:sides circular:off scribe:1 pos:rockMesh.center
		convertToSplineShape theSpline	
	)
	----------------------------------------------------------
	fn make_bordermesh =
	(
		if (make_tempMesh()) then 
		(
			--MAKE MESH 		
			make_nGon()

			snap_to_ground()			
			
			-- MOVE KNOTS INWARDS 
			for knot = 1 to (numKnots theSpline 1) do
			(
				local offsets = #(0,0.5,1,1.5,2)
				local minValueDist
				local minValuePos
				
				local knotPos = getKnotPoint theSpline 1 knot
				for i in offsets do 
				(	
					local startPos = (knotPos + [0,0,i]) 
					local vect =  (theSpline.center + [0,0,i]) - startPos	
					local hitData = do_ray startPos vect rockMesh debug:false						
					if (hitdata != undefined) do 	
					(
						local dist = distance startPos hitdata[1].pos
						if (minValueDist == undefined OR minValueDist > dist) do
						(
							minValueDist = dist
							minValuePos = hitdata[1].pos
						)
					)	
				)
				
				if (minValuePos != undefined) do setKnotPoint theSpline 1 knot [minValuePos.x, minValuePos.y, knotPos.z]
				setKnotType theSpline 1 knot #corner
			)			

			snap_to_ground()	
			
			-- EXTRUDE 
			select theSpline
			local mod_extrude = Extrude()	
			addModifier theSpline mod_extrude
			mod_extrude.capStart = off
			mod_extrude.capEnd = off
			mod_extrude.output = 1
			mod_extrude.amount = RsCollRockBorderRoll.spn_maxHeight.value
			
			-- PUSH 	
			local mod_push = Push()	
			modPanel.addModToSelection mod_push
			mod_push.Push_Value = RsCollRockBorderRoll.spn_push.value
			
			convertToPoly theSpline	
			theSpline.EditablePoly.SetSelection #Edge #{4}
			theSpline.EditablePoly.SelectEdgeRing ()
			
			clean_up()
		)	
		else messagebox "Please set the rocks and ground source objects first"	
		
	)	
	----------------------------------------------------------
	fn snap_to_height = 
	(
		if (make_tempMesh()) then 
		(
			local obj = selection[1]
			local edges = polyOp.getEdgeSelection obj
			if not(edges.isEmpty) do
			(				
				for idx_a in edges do 
				(
					-- GET THE VERTS
					local verts_a = polyop.getEdgeVerts obj idx_a				
					-- WHICH ON IS TOP 
					local bottomTop = get_bottomTop obj verts_a[1] verts_a[2]	
					
					-- SNAP TO FLOOR AGAIN 
					local bVertPos = polyop.getVert obj bottomTop.Bottom
					local hitdata = do_ray (get_RunUp bVertPos [0,0,-1]) [0,0,-1] groundMesh	
					if (hitdata != undefined) do 
					(
						local offset = bVertPos - hitdata[1].pos
						polyop.setVert obj bottomTop.bottom ((polyop.getvert obj bottomTop.bottom) - offset)
						polyop.setVert obj bottomTop.top ((polyop.getvert obj bottomTop.top) - offset)
					)
					
					-- GET EACH EDGE AND VERTS 			
					local adjoiningEdges = (polyop.getEdgesUsingVert obj bottomTop.bottom) - #{idx_a}
					-- EDGE 1 
					local vertIdx = polyop.getEdgeVerts obj (adjoiningEdges as array)[1]			
					local vect_1 = get_cross obj vertIdx[2] vertIdx[1] bottomTop.top bottomTop.bottom
					-- EDGE 2
					vertIdx = polyop.getEdgeVerts obj (adjoiningEdges as array)[2]			
					local vect_2 = get_cross obj vertIdx[2] vertIdx[1] bottomTop.top bottomTop.bottom
					-- AVERAGE
					local average =  (vect_1 + vect_2) * 0.5

					-- GET DISTANCE 
					local steps = 21
					local dist = RsCollRockBorderRoll.spn_maxHeight.value/steps		
						
					local minDistance = undefined
					local currentHeight = [0,0,0]
						
					for i=1 to (steps) do 
					(
						local startPos = ((polyop.getvert obj bottomTop.bottom) + [0,0,(dist*i)])
						local hitData = do_ray (get_RunUp startPos average) average rockMesh	
						if (hitData != undefined) do 
						(
							local hitDistance = distance startPos hitData[1].pos
							if (minDistance == undefined OR hitDistance < minDistance + RsCollRockBorderRoll.spn_threshold.value) do 
							(
								minDistance = hitDistance
								currentHeight = [0,0,(dist*i)]							
							)
						)
					)	
					-- SET THE NEW HEIGHT
					polyop.setVert obj bottomTop.top ((polyop.getvert obj bottomTop.bottom) + currentHeight)
				)
			)
			
			clean_up()
			subobjectLevel = 2
		)
		else messagebox "Please set the rocks and ground source objects first"
	)
	----------------------------------------------------------
	fn convert_to_Collision =
	(
		objs = for obj in (getCurrentSelection()) where (classof_array #(editable_poly, editable_mesh) obj) collect obj
		-- COLL 
		if (RsCollRockBorderRoll.cbx_CovertToCol.checked) do 
		(
			for obj in objs do 
			(
				mesh2col obj
				if (RsCollRockBorderRoll.cbx_CoverOnly.checked) do gRsCollTypes.setObjCollTypeFlags obj "cover"
			)
		)
		-- LAYER 
		if (RsCollRockBorderRoll.cbx_AddToLayer.checked) do 
		(
			local layerName = RsCollRockBorderRoll.edt_LayerName.text
			local layer = layerManager.getLayerFromName layerName
			if (layer == undefined) do layer = layerManager.newLayerFromName layerName
			for obj in objs do layer.addNode obj
		)
	)
	----------------------------------------------------------
	fn sel_rocks = 
	(
		if (rockObjs.count != 0) do select rockObjs
	)
	----------------------------------------------------------
	fn sel_ground = 
	(
		if (groundObj != undefined) do select groundObj
	)
	----------------------------------------------------------
	fn snapKnot knot ss =
	(
		local knotPos = getKnotPoint ss 1 knot
		local hitData = do_ray (get_RunUp knotPos [0,0,-1] runup:100) [0,0,-1] groundMesh debug:false					
		if (hitdata != undefined) do setKnotPoint ss 1 knot hitdata[1].pos
		setKnotType ss 1 knot #corner
	)
	-----------------------------------------------------------
	fn drawSpline = 
	(
		if (make_tempRocks()) then make_nGon sides:8	
		else messageBox "Set some rocks in the source objects section first."
		clean_up()
	)
	------------------------------------------------------------
	-- UI 
	------------------------------------------------------------
	group "Source Objects"
	(
		button btn_setRocks "Rocks >>" width:100 across:3 align:#left
		edittext edt_rockCount "" text:"Nothing set yet" width:170 enabled:false align:#right offset:[60,2]
		button btn_selectRocks "Sel" width:40 align:#right
		
		button btn_setGround "Ground >>" width:100 across:3 align:#left
		edittext edt_groundObj "" text:"Nothing set yet" width:170 enabled:false align:#right offset:[60,2]
		button btn_selectGround "Sel" width:40 align:#right
	)
	
	/*
	group "Manual Border Mesh"
	(
		button btn_drawSpline "Draw Spline" width:160 across:2 align:#left
		button btn_extrude "Extrude And Place" width:160 align:#right
	)
	*/
	
	group "Auto Border Mesh"
	(
		spinner spn_maxHeight "Max Height : " width:80 across:3 align:#left range:[0,100,2] 
		spinner spn_NumbLoops "Loop Count : " width:80  align:#right type:#integer range:[3,100,32]
		spinner spn_push "Push : " width:80  align:#right type:#float range:[-100,100,0.2]	
		
		button btn_makeBorderMesh "Make Border Mesh" width:322 align:#left 
	)
	
	group "Snap Height (Works on edge selection)"
	(
		
		spinner spn_threshold "Distance Threshold : " width:100 align:#left range:[0,100,0.1] across:2 offset:[0,2]
		button btn_snapToHeight "Snap Border Mesh To Height" width:170 align:#right offset:[0,0]
	)
	
	group "Convert And Attributes"
	(
		checkbox cbx_CovertToCol "Convert Selected To ColMesh" align:#left checked:true
		checkbox cbx_CoverOnly "Cover Only Collision Type On Selected" align:#left checked:true
		--checkbox cbx_DoNotCover "Do Not Provide Cover Attribute On Rocks" align:#left checked:true
		checkbox cbx_AddToLayer "Add Selected To Layer :" across:2 align:#left offset:[0,0] checked:true
		editText edt_LayerName "" Text:"Cover" width:170 align:#right

		button btn_apply "Apply To Selected & Rocks" width:322 align:#right
	)
	
	-- EVENTS 
	on btn_setRocks pressed do add_rocks()
	on btn_setGround pressed do add_ground()
	on btn_selectRocks pressed do sel_rocks()
	on btn_selectGround pressed do sel_ground()
	on btn_drawSpline pressed do drawSpline()
	on btn_makeBorderMesh pressed do make_bordermesh()
	on btn_snapToHeight pressed do snap_to_height()
	
	on btn_apply pressed do convert_to_Collision()
)

--////////////////////////////////////////////////////////////
-- Collision Colour tools
--////////////////////////////////////////////////////////////
rollout RsCollColourRoll "Collision Colour" width:288
(
	group "Set Colour on Selected Collision:"
	(
		button btnColourByType "Set by Collision Type" width:((RsCollColourRoll.width / 2) - 12) offset:[-2,-3] align:#right across:2 tooltip:"Set selected collision-object colours based on Collision Type flags" enabled:(not gRsCollTypes.autoColourSet)
		button btnResetColours "Reset to Standard" width:((RsCollColourRoll.width / 2) - 12) offset:[2,-3] align:#left tooltip:"Reset selected collision-object colours to standard" enabled:(not gRsCollTypes.autoColourSet)
	)
	
	checkBox chkAutoColour "Auto-Colour by Collision Type" align:#center checked:(gRsCollTypes.autoColourSet)

	on btnColourByType pressed do 
	(
		local collObjs = for obj in selection where (getAttrClass obj == "Gta Collision") collect obj
		gRsCollTypes.setCollColours collObjs
	)
	on btnResetColours pressed do 
	(
		local collObjs = for obj in selection where (getAttrClass obj == "Gta Collision") collect obj
		gRsCollTypes.setCollColours collObjs reset:True
	)
	on chkAutoColour changed state do 
	(
		btnColourByType.enabled = btnResetColours.enabled = (not state)
		gRsCollTypes.setAutoColourSet state
	)
	
	on RsCollColourRoll rolledUp down do 
	(
		RsSettingWrite "RsCollColourRoll" "rollup" (not down)
	)
)



--////////////////////////////////////////////////////////////
-- MAIN COLLISION TOOLKIT ROLLOUT
--////////////////////////////////////////////////////////////
rollout RsCollToolkitRoll "R* Collision Toolkit" width:360 height:700
(
	-- Tab-names, and rollouts (or rollout-generation options)
	local tabItems = 
	#(
		dataPair name:"Create/Edit" rollouts:#(RsCollCreateRoll, RsCollEditRoll, RsCollColourRoll, RsCollEditAttrRollDef),
		dataPair name:"Converter" rollouts:#(RsCollisionConverterTool),
		dataPair name:"Tools" rollouts:#(RsCollToolsRoll, RsPaintingRoll, RsCollRockBorderRoll ) -- RsCollTetGen 
	)
	
	local generatedRolls = #()
	local rollGenerators = #()

	local oldRollSize
	local nodes, showClassName
	
	-- Remembers control-states when tab is changed:
	local lodViewStates
	
	-- Used to remember scroll-positions for tabs:
	local scrollPosNames = #()
	local scrollPosList = #()

	dotNetControl RsBannerPanel "Panel" pos:[0,0] height:32 width:RsCollToolkitRoll.width
	local bannerStruct = makeRsBanner dn_Panel:RsBannerPanel versionNum:1.21 versionName:"Secret Mitten" wiki:"Collision_Toolkit" filename:(getThisScriptFilename())
		
	--button btntest "TEST" pos:[0,0]; on btntest pressed do (filein (getThisScriptFilename()))
	
	dotNetControl 	dnTabs "system.windows.forms.tabControl"  width:(RsCollToolkitRoll.width + 2) height:25 align:#left pos:[-1, (RsBannerPanel.height + 2)]
	subRollout 		theSubRollout width:(RsCollToolkitRoll.width + 1) pos:[-1, dnTabs.pos.y + dnTabs.height]
	
	-- Store the current scroll-position:
	fn storeScrollPos = 
	(
		if (theSubRollout.rollouts.count != 0) do 
		(
			local roll = theSubRollout.rollouts[1]
			local findNum = findItem scrollPosNames roll.name
			
			if (findNum == 0) do 
			(
				append scrollPosNames roll.name
				findNum = scrollPosNames.count
			)
			
			scrollPosList[findNum] = roll.scrollPos
		)
	)
	
	-- Reload stored scroll-position for top rollout:
	fn restoreScrollPos = 
	(
		if (theSubRollout.rollouts.count != 0) do 
		(
			local roll = theSubRollout.rollouts[1]
			local findNum = findItem scrollPosNames roll.name
			
			if (findNum != 0) do 
			(
				roll.scrollPos = scrollPosList[findNum]
			)
		)
	)
	
	fn setPage idx = 
	(
		if ( idx <= tabItems.count ) then
		(
			storeScrollPos()
			
			-- Remove existing rollouts from subrollout:
			for roll in theSubRollout.rollouts do
			(
				removeSubRollout theSubRollout roll
			)
	
			local tabItem = tabItems[idx]
			local tabRolls = #()
			
			generatedRolls = #()
			rollGenerators = #()
			
			for item in tabItem.rollouts do 
			(
				-- Generate rollouts if rollout-generator options are found:
				if (isKindOf item RsCreateObjEditRollDef) then 
				(
					local genRolls = (RsCreateObjEditRoll selection optionStruct:item)
					join tabRolls genRolls
					join generatedRolls genRolls
					append rollGenerators item
				)
				else 
				(
					append tabRolls item
				)
			)
			
			for roll in tabRolls do
			(
				-- Set new sub-rollout as rolled-up, if the user has previously rolled it up:
				rolledUp = RsSettingsReadBoolean roll.name "rollup" false
				
				addSubRollout theSubRollout roll rolledUp:rolledUp
			)
			
			restoreScrollPos()
		)
		else
		(
			MessageBox "Internal Error.  Tabs misconfigured.  Contact tools."
		)
	)
	
	-- Update generated rollouts if selection changes:
	-- (they're assumed to be at the bottom of their tab's rolls, below any non-generated rollouts...)
	fn selectChanged = 
	(
		if (generatedRolls.count != 0) do 
		(
			storeScrollPos()
			
			-- Remove current generated rollouts:
			for roll in generatedRolls do 
			(
				removeSubRollout theSubRollout roll
			)
			generatedRolls = #()
			
			for item in rollGenerators do 
			(
				local genRolls = (RsCreateObjEditRoll selection optionStruct:item)
				join generatedRolls genRolls
				
				for roll in generatedRolls do
				(
					-- Set new sub-rollout as rolled-up, if the user has previously rolled it up:
					rolledUp = RsSettingsReadBoolean roll.name "rollup" false
					
					addSubRollout theSubRollout roll rolledUp:rolledUp
				)
			)
			
			restoreScrollPos()
		)
	)

	on dnTabs Click do
	(
		local tabNum = dnTabs.SelectedIndex + 1
		local tabName = tabItems[tabNum].name
		
		RsSettingWrite "rsCollToolkit" "lastTab" tabName
		
		SetPage tabNum
	)
	
	fn arrangeCtrls = 
	(
		theSubRollout.height = RsCollToolkitRoll.height - theSubRollout.pos.y - theSubRollout.pos.x
	)
	
	on RsCollToolkitRoll resized newSize do 
	(
		-- Ignore changes made before initial values have been set up:
		if (oldRollSize == undefined) do return false 
		
		-- Don't allow rollout width to be changed:
		if (newSize.x != oldRollSize.x) do 
		(
			RsCollToolkitRoll.width = oldRollSize.x
		)
		
		arrangeCtrls()
		
		-- Save new rollout-height:
		if (newSize.y != rolloutHeight) do 
		(
			rolloutHeight = newSize.y
			RsSettingWrite "rsCollToolkit" "height" newSize.y
		)
	)
	
	-- Save window-position out to file:
	on RsCollToolkitRoll moved newPos do
	(
		-- Ignore changes made before initial values have been set up:
		if (oldRollSize == undefined) do return false 
		
		RsSettingWrite "rsCollToolkit" "pos" newPos
	)
	
	on RsCollToolkitRoll open do 
	(
		-- Initialise tech-art banner:
		bannerStruct.setup()
		
		-- Load last-saved rollout-height/position:
		local rollSize = [RsCollToolkitRoll.width, RsSettingsReadInteger "rsCollToolkit" "height" RsCollToolkitRoll.height]
		local rollPos = RsSettingReadScreenPos "rsCollToolkit" "pos" windowSize:rollSize
		
		RsCollToolkitRoll.height = rollSize.y
		SetDialogPos RsCollToolkitRoll rollPos
		
		oldRollSize = rollsize
		arrangeCtrls()
	
		-- Add tabs:
		for item in tabItems do 
		(
			dnTabs.tabPages.add item.name
		)
		
		-- Get last-used tab-number:
		local lastTabName = RsSettingsReadString "rsCollToolkit" "lastTab" undefined
		local tabNames = for item in tabItems collect item.name
		local tabNum = findItem tabNames lastTabName

		if (tabNum == 0) or (tabNum > dnTabs.tabPages.count) do 
		(
			tabNum = 1
		)
		
		dnTabs.SelectedIndex = (tabNum - 1)
		SetPage tabNum
		
		callbacks.removeScripts id:#RsCollToolkitCallback
		callbacks.addscript #selectionSetChanged "RsCollToolkitRoll.selectChanged()" id:#RsCollToolkitCallback
	)
	on RsCollToolkitRoll close do 
	(
		callbacks.removeScripts id:#RsCollToolkitCallback
		
		--clean up and collision visualisation meshes
		if RsCollToolsRoll.pedDensityVisMeshes.count != 0 then RsCollToolsRoll.doCleanVisMeshes()
		--restore any meshes that have ped density visualisation set
		if RsCollToolsRoll.pedDensityMatMeshes.count != 0 then RsCollToolsRoll.restoreMeshes()
		
	)
)

createDialog RsCollToolkitRoll style:#(#style_titlebar, #style_resizing, #style_sysmenu)

-- pipeline/helpers/collision/coll_toolkit.ms
